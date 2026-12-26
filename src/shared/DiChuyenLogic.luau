-- Luật chống hack di chuyển: hàm thuần, server chấm (server/ChongHack). Mỗi người 1 bản ghi r.
-- Nguyên tắc: không đo "vận tốc lúc này" mà giữ một quỹ quãng đường. Quỹ nạp dần theo tốc độ được phép, đi bao nhiêu trừ bấy nhiêu.
-- Mạng khựng rồi dồn gói thì vị trí nhảy một khúc, nhưng khúc đó vẫn nằm trong quỹ. Chạy nhanh hơn phép thì quỹ cạn dần.
local C = script and require(script.Parent.CombatConfig) or require("./CombatConfig")
local Down = script and require(script.Parent.DownLogic) or require("./DownLogic")
local M = {}

M.EVERY = 0.1 -- nhịp kiểm (giây)
M.SLACK = 12 -- stud: luôn cho lệch chừng này
M.BURST = 0.7 -- quỹ chứa tối đa chừng này giây chạy: gói dồn sau khi mạng khựng
M.OVER = 1.08 -- nạp quỹ nhanh hơn tốc độ thật một chút
M.HOLD = 0.5 -- tốc độ được phép vừa bị hạ (trúng đòn, giơ đỡ, gục) thì còn tính mức cũ thêm chừng này + độ trễ
M.PUSH = 24 -- boss đẩy người ra khỏi thân: thêm chừng này stud/giây (khớp Main.client)
M.LUNGE = 26 -- nhích tới lúc vung, nhanh nhất khi vung cứu đồng đội (khớp Main.client)
M.DODGE = C.DODGE.distance / 0.45 -- khớp Main.client
M.SLIDE = 0.6 -- đang tụt xuống dốc / rơi: mỗi stud tụt cho đi ngang thêm chừng này
M.JUMP = 7.2 + 2.5 -- nhảy cao nhất + sai số
M.FLOAT = 1.1 -- rời đất chừng này giây (+ độ trễ) là phải đang rơi rồi
M.GRAVITY = 196.2
M.WALL = 0.4 -- kẹt bên kia tường quá chừng này giây (+ độ trễ) thì kéo về
M.SETTLE = 1 -- vừa được server dời chỗ: chừng này giây (+ độ trễ) máy người chơi còn gửi vị trí cũ
M.SETTLE_PULL = 0.6 -- như trên, khi bị kéo về vì hack
M.FAR = 1e5 -- toạ độ xa hơn thế này là số bậy

-- tốc độ đi ngang tối đa theo trạng thái server đang giữ (khớp phần WalkSpeed ở Main.client).
-- s = { f = bảng CombatLogic, crawl = đang gục chờ cứu, fighting = thuộc tính GiaoTranh client đang thấy }
function M.cap(s, now: number): number
	local f = s.f
	if f.dead then
		return s.crawl and Down.CRAWL or 2
	elseif now < f.stunUntil then
		return 4
	end
	local a = f.act
	if a and now < a.freeAt then
		if a.kind == "dodge" then
			return M.DODGE
		elseif a.kind == "heal" then
			return C.HEAL_SPEED
		end
		return now < a.hitAt and M.LUNGE or 9
	elseif f.guard then
		return C.GUARD_SPEED
	end
	return ((s.fighting and not f.sprint) and C.WALK_SPEED or C.RUN_SPEED) * f.mods.speed
end

function M.new(now: number, x: number, y: number, z: number)
	return {
		at = now, x = x, y = y, z = z, -- mẫu hợp lệ gần nhất
		sx = x, sy = y, sz = z, safeAt = now, -- chỗ sẽ kéo về
		cx = x, cy = y, cz = z, stuckAt = nil, -- chỗ cuối còn nhìn thông được, lúc bắt đầu kẹt sau tường
		gx = x, gy = y, gz = z, airAt = nil, -- chỗ đứng trên đất gần nhất, lúc rời đất
		credit = M.SLACK + C.RUN_SPEED * M.BURST, full = M.SLACK + C.RUN_SPEED * M.BURST, caps = {}, -- quỹ còn lại, quỹ lúc đầy
		move = nil, -- vừa bị server dời: { at, pull = kéo về vì hack }
		trail = {}, -- các chỗ cũ, chỗ mới của những lần dời gần đây { x, z, lúc }: gói tới muộn có thể nằm ở bất kỳ đoạn nào
		falling = false, -- nhịp trước đang đi xuống
	}
end

-- mức cao nhất trong khoảng giữ
local function held(r, now: number, cap: number, secs: number): number
	local best, list = cap, r.caps
	for i = #list, 1, -1 do
		if now - list[i][1] > secs then
			table.remove(list, i)
		else
			best = math.max(best, list[i][2])
		end
	end
	table.insert(list, { now, cap })
	return best
end

local function flat(ax: number, az: number, bx: number, bz: number): number
	return math.sqrt((ax - bx) ^ 2 + (az - bz) ^ 2)
end

-- cách đoạn thẳng a-b bao xa. Engine có thể trượt dần từ chỗ cũ sang chỗ mới nên nằm trên đường nối cũng coi là bình thường
local function toLine(x: number, z: number, ax: number, az: number, bx: number, bz: number): number
	local dx, dz = bx - ax, bz - az
	local len = dx * dx + dz * dz
	local k = len > 0 and math.clamp(((x - ax) * dx + (z - az) * dz) / len, 0, 1) or 0
	return flat(x, z, ax + dx * k, az + dz * k)
end

-- đi từ a tới b được không: nhìn thẳng, không thì vòng qua 1 điểm (góc tường, đỉnh dốc, mép vực) mà không dài quá reach.
-- clear(ax, ay, az, bx, by, bz) -> bool: không có tường chắn giữa 2 điểm
local SIDE, MID, LIFT = { 2.5, -2.5, 5, -5, 8, -8, 12, -12 }, { 0.5, 0.15, 0.85 }, { 0, 4 }
function M.path(ax: number, ay: number, az: number, bx: number, by: number, bz: number, reach: number, clear): boolean
	if clear(ax, ay, az, bx, by, bz) then
		return true
	end
	local function via(x: number, y: number, z: number): boolean
		return flat(ax, az, x, z) + flat(x, z, bx, bz) <= reach and clear(ax, ay, az, x, y, z) and clear(x, y, z, bx, by, bz)
	end
	if via(bx, math.max(ay, by) + 1, bz) or via(ax, math.max(ay, by) + 1, az) then
		return true -- rơi khỏi mép, leo lên mép
	end
	local dx, dz = bx - ax, bz - az
	local d = math.sqrt(dx * dx + dz * dz)
	local nx, nz = d > 0.01 and -dz / d or 1, d > 0.01 and dx / d or 0
	for _, up in LIFT do
		for _, k in MID do
			for _, s in SIDE do
				if via(ax + dx * k + nx * s, ay + (by - ay) * k + up, az + dz * k + nz * s) then
					return true
				end
			end
		end
	end
	return false
end

-- server vừa dời người từ (ox, oy, oz) tới (x, y, z)
function M.move(r, now: number, ox: number, oy: number, oz: number, x: number, y: number, z: number, pull: boolean?)
	if not r.move then
		table.clear(r.trail)
	end
	r.move = { at = now, pull = pull == true }
	if ox == ox and oz == oz then
		table.insert(r.trail, { ox, oz, now })
	end
	table.insert(r.trail, { x, z, now })
	r.x, r.y, r.z, r.sx, r.sy, r.sz, r.cx, r.cy, r.cz, r.gx, r.gy, r.gz = x, y, z, x, y, z, x, y, z, x, y, z
	r.at, r.safeAt, r.stuckAt, r.airAt = now, now, nil, nil
end

-- gói cũ tới muộn: nằm gần đường nối giữa 2 chỗ bất kỳ vừa bị dời
local function onTrail(r, x: number, z: number, reach: number): boolean
	local list = r.trail
	for i = 2, #list do
		for k = 1, i - 1 do
			if toLine(x, z, list[k][1], list[k][2], list[i][1], list[i][2]) <= reach then
				return true
			end
		end
	end
	return false
end

function M.steady(r): boolean
	return r.credit > r.full * 0.5
end

-- 1 nhịp. i = { cap, push (cộng thêm vì bị đẩy), late = độ trễ đi + về (giây), clear = xem M.path,
--   ground = "dat" | "tua" (chỉ chạm mép) | "gan" (ngay trên mặt đất, trong tầm nhảy; gap = cách bao nhiêu) | nil }
-- Trả về nil nếu ổn, không thì lý do kéo về: "so" số bậy | "dich" dịch chuyển | "nhanh" | "bay" | "tuong" | "ly" không chịu về chỗ server đặt
function M.step(r, now: number, x: number, y: number, z: number, i): string?
	if x ~= x or y ~= y or z ~= z or math.abs(x) > M.FAR or math.abs(y) > M.FAR or math.abs(z) > M.FAR then
		return "so"
	end
	local dt = math.max(0, now - r.at)
	r.at = now
	local v = held(r, now, i.cap, M.HOLD + i.late) + (i.push or 0)
	local m = r.move
	if m then
		local age = now - m.at
		local reach = M.SLACK + v * M.OVER * age
		local gone = flat(x, z, r.x, r.z)
		local there = gone <= reach and y <= r.y + M.JUMP + gone
		if age < (m.pull and M.SETTLE_PULL or M.SETTLE) + i.late then
			while r.trail[3] and now - r.trail[1][3] > M.SETTLE + i.late + 0.5 do
				table.remove(r.trail, 1)
			end
			local lost = not there and not onTrail(r, x, z, reach)
			local again = lost and m.lost -- lạc 2 nhịp liền mới tính
			m.lost = lost
			return again and "dich" or nil
		end
		-- bị kéo về mà lợi dụng lúc này để qua tường thì vẫn tính là không chịu về
		if not there or (m.pull and not M.path(r.x, r.y, r.z, x, y, z, gone * 1.5 + M.SLACK, i.clear)) then
			return "ly"
		end
		r.move = nil
		r.x, r.y, r.z, r.cx, r.cy, r.cz = x, y, z, x, y, z
		r.credit = M.SLACK + v * M.BURST
		r.full = r.credit
		return nil
	end

	-- quãng đường
	local dy, d = y - r.y, flat(x, z, r.x, r.z)
	local full = M.SLACK + v * M.BURST
	local credit = math.min(r.credit, full) + v * M.OVER * dt
	local cost = dy < 0 and math.max(0, d + dy * M.SLIDE) or d
	if cost > credit then
		return d > full and "dich" or "nhanh"
	end
	r.credit, r.full = math.min(full, credit - cost), full
	r.x, r.y, r.z = x, y, z

	-- bay
	if i.ground == "dat" then
		r.gx, r.gy, r.gz, r.airAt = x, y, z, nil
		r.falling = false
	else
		if i.ground == "tua" then
			r.gy = math.min(r.gy, y)
		elseif i.ground == "gan" then
			if y - i.gap > r.gy then -- nhảy lên chỗ cao hơn. Đất tụt xuống dưới chân thì vẫn tính từ chỗ bật nhảy
				r.gx, r.gy, r.gz = x, y - i.gap, z
			end
			if dy > 0.2 and r.falling then
				r.airAt = nil -- đang rơi mà bật lên lại: vừa chạm đất giữa 2 nhịp (nhảy liên tục)
			end
		end
		r.falling = dy < 0 or dy <= 0.2 and r.falling
		r.airAt = i.ground ~= "tua" and (r.airAt or now) or nil
		local top = r.gy + M.JUMP + math.min(14, flat(x, z, r.gx, r.gz)) -- gói dồn lúc đang chạy lên dốc rồi nhảy
		if r.airAt then
			local t = now - r.airAt - M.FLOAT - i.late
			top -= t > 0 and 0.5 * M.GRAVITY * t * t or 0
		end
		if y > top then
			return "bay"
		end
	end

	-- tường
	if d > 0.01 or r.stuckAt then
		local gone = flat(x, z, r.cx, r.cz)
		local reach = gone * 1.3 + M.SLACK
		if M.path(r.cx, r.cy, r.cz, x, y, z, reach, i.clear) then
			r.cx, r.cy, r.cz, r.stuckAt = x, y, z, nil
		else
			r.stuckAt = r.stuckAt or now
			if now - r.stuckAt > M.WALL + i.late then
				return "tuong"
			end
		end
	end

	if i.ground == "dat" and not r.stuckAt and M.steady(r) then
		r.sx, r.sy, r.sz, r.safeAt = x, y, z, now
	end
	return nil
end

-- chỗ đang đứng có đáng tin không (dùng trước khi nhận lệnh cần đứng gần).
-- Quỹ vừa cạn quá nửa = vừa đi một khúc dài trong nháy mắt: chưa đủ để kéo về, nhưng cũng chưa đủ để tin. Đứng yên nửa giây là đầy lại
function M.trusted(r, x: number, z: number): boolean
	if r.stuckAt or not r.move and not M.steady(r) then
		return false
	end
	return r.move == nil or flat(x, z, r.x, r.z) <= M.SLACK + C.RUN_SPEED * (r.at - r.move.at)
end

return M
