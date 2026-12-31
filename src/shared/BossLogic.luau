-- Bộ não boss + hình học đòn đánh. Số của boss đang đánh nằm trong b.cfg (BossConfig hoặc Boss/*). Hàm thuần (toạ độ x, z là số), test được bằng luau CLI.
-- Quy ước hướng: yaw = 0 nhìn về -Z, giống CFrame.Angles(0, yaw, 0).
local B = script and require(script.Parent.BossConfig) or require("./BossConfig")
local L = {}

function L.forward(yaw: number): (number, number)
	return -math.sin(yaw), -math.cos(yaw)
end

function L.yawTo(dx: number, dz: number): number
	return math.atan2(-dx, -dz)
end

function L.angleDiff(a: number, b: number): number
	return (b - a + math.pi) % (2 * math.pi) - math.pi
end

function L.new(x: number, z: number, yaw: number, players: number, now: number, cfg: any?)
	local c = cfg or B
	local hp = c.HP * c.HP_MULT[math.clamp(players, 1, #c.HP_MULT)]
	local mate = nil
	if c.PAIR then -- hai con thật: con thứ hai nằm trong clones, mỗi con giữ nửa máu (own)
		mate = { { id = 1, x = x + c.PAIR.apart, z = z, yaw = yaw, own = hp / 2 } }
		x -= c.PAIR.apart
	end
	return {
		own = c.PAIR and hp / 2 or nil, fallen = false,
		cfg = c, x = x, z = z, yaw = yaw, hp = hp, maxHp = hp, poise = c.POISE, lastHitAt = -1e9,
		phase = 1, roarDue = false, state = "wake", untilT = now + c.WAKE,
		atk = nil, last = nil, repeats = 0, seq = 0,
		zones = {}, later = {}, -- lửa đang cháy trên đất | đòn hẹn giờ nổ (mảnh gương vỡ)
		clones = mate, actor = nil, splitTill = 0, splitAt = 0, -- hình giả { x, z, yaw, id, gone } | hình giả đang ra đòn (nil = hình thật)
	}
end

function L.windupOf(b, name: string, base: number?): number
	local c = b.cfg or B
	return math.max(c.MIN_WINDUP, (base or c.ATTACKS[name].windup) * c.PHASE_SPEED[b.phase])
end

function L.choose(b, dist: number, rand: () -> number, rows: any?): string?
	local row
	for _, r in rows or b.cfg.CHOICES do
		if dist <= r.upTo then
			row = r
			break
		end
	end
	if not row then
		return nil
	end
	local names, total = {}, 0
	local alone = b.cfg.PAIR and #L.bodies(b) < 2
	for name, a in b.cfg.ATTACKS do
		local w = (row :: any)[name]
		if a.both and alone or a.alone and not alone or a.pha and a.pha ~= b.phase or a.tu and b.phase < a.tu or a.ba and (not b.clones or b.ban) then
			w = nil
		end
		if w and not (name == b.last and b.repeats >= 2) then
			table.insert(names, name)
		end
	end
	table.sort(names)
	for _, n in names do
		total += (row :: any)[n]
	end
	local r = rand() * total
	for _, n in names do
		r -= (row :: any)[n]
		if r <= 0 then
			return n
		end
	end
	return names[#names]
end

local function nearest(o, targets)
	local best, bd
	local lure = false -- có bóng của Kịch Sĩ thì chỉ thấy bóng
	for _, t in targets do
		lure = lure or t.decoy == true
	end
	for _, t in targets do
		if lure and not t.decoy then
			continue
		end
		local d = math.sqrt((t.x - o.x) ^ 2 + (t.z - o.z) ^ 2)
		if not bd or d < bd then
			best, bd = t, d
		end
	end
	return best, bd
end

local function clampArena(c, o)
	local r = math.sqrt(o.x * o.x + o.z * o.z)
	if r > c.ARENA_RADIUS - c.RADIUS then
		local k = (c.ARENA_RADIUS - c.RADIUS) / r
		o.x *= k
		o.z *= k
	end
end

local function turn(c, o, t, dt: number)
	local d = L.angleDiff(o.yaw, L.yawTo(t.x - o.x, t.z - o.z))
	o.yaw += math.clamp(d, -c.TURN * dt, c.TURN * dt)
end

-- các vạch tỏa từ hình o: xòe quanh hướng nhắm, hoặc chia đều cả vòng
local function rays(a, phase: number, aim: number)
	local n, out = a.count[phase], {}
	for i = 1, n do
		out[i] = aim + (a.spread and (i - (n + 1) / 2) * a.spread or (i - 1) / n * 2 * math.pi)
	end
	return out
end

-- vòng tròn trên đất: mỗi người một vòng, thêm vài vòng rải quanh sân
local function spots(c, a, b, targets, rand)
	local out = {}
	for _, t in targets do
		table.insert(out, { x = t.x, z = t.z })
	end
	for _ = 1, a.extra[b.phase] do
		local yaw, r = rand() * 2 * math.pi, 9 + rand() * 20
		local p = { x = b.x + math.sin(yaw) * r, z = b.z + math.cos(yaw) * r }
		clampArena(c, p)
		table.insert(out, p)
	end
	return out
end

-- bắt đầu báo đòn. base: giờ báo trước riêng khi nối đòn. targets, rand: cho đòn nhắm xuống đất
function L.begin(b, name: string, now: number, base: number?, targets: any?, rand: any?)
	local a, o = b.cfg.ATTACKS[name], b.actor or b
	local w = L.windupOf(b, name, base)
	b.repeats = b.last == name and b.repeats + 1 or 1
	b.last = name
	b.seq += 1
	b.state, b.untilT = a.hide and "hidden" or "windup", now + w
	local e = { type = "attack", name = name, startAt = now, hitAt = now + w, endAt = now + w + a.recover, seq = b.seq, by = o.id }
	if a.shape == "rays" then
		local t = nearest(o, targets or {})
		if a.toMate then -- dọc sợi xích, tới tận chỗ con kia
			t = o == b and b.clones[1] or b
			e.len = math.sqrt((t.x - o.x) ^ 2 + (t.z - o.z) ^ 2)
		end
		e.x, e.z, e.yaws = o.x, o.z, rays(a, b.phase, t and L.yawTo(t.x - o.x, t.z - o.z) or o.yaw)
	elseif a.shape == "spots" then
		e.spots = spots(b.cfg, a, b, targets or {}, rand or math.random)
	end
	b.atk = { name = name, startAt = now, hitAt = now + w, seq = b.seq, by = o.id, x = e.x, z = e.z, yaws = e.yaws, spots = e.spots, len = e.len }
	return e
end

-- đòn vừa đánh để lại tiếng vọng: đúng đòn đó, đúng chỗ đó, lặp lại sau một nhịp. Client nhận tin "echo" để vẽ dấu trước
local function echo(b, e, ev)
	local k = b.cfg.ECHO
	if not k or not b.cfg.ATTACKS[e.name].echo then
		return
	end
	for i = 1, k.times[b.phase] do
		local at = e.t + k.delay * i
		table.insert(b.later, { type = "strike", name = e.name, t = at, x = e.x, z = e.z, yaw = e.yaw, yaws = e.yaws, spots = e.spots, seq = e.seq, echo = true })
		table.insert(ev, { type = "echo", name = e.name, startAt = at - k.delay, hitAt = at, x = e.x, z = e.z, yaw = e.yaw, yaws = e.yaws, spots = e.spots })
	end
end

-- sát thương gốc của một cú đánh: hình giả và tiếng vọng đánh nhẹ hơn
function L.damageOf(b, e): number
	return b.cfg.ATTACKS[e.name].damage * (e.by and (b.cfg.SPLIT or b.cfg.BONG or {}).weak or 1) * (e.echo and b.cfg.ECHO.weak or 1) * (b.cfg.DAU or 1) -- DAU: theo bậc Sương Đặc
end

-- các hình giả tan hết
local function unsplit(b, now: number)
	if b.clones and b.cfg.SPLIT then
		b.clones, b.actor = nil, nil
		b.splitAt = now + b.cfg.SPLIT.every[b.phase]
	end
end

-- hết trận giữa chừng: hiện hình lại, dọn hình giả, lửa, đòn hẹn giờ
function L.calm(b)
	b.actor, b.atk = b.fallen and b.clones[1] or nil, nil
	if not b.cfg.PAIR and not b.cfg.BONG then
		b.clones = nil
	end
	L.thoiBong(b)
	table.clear(b.zones)
	table.clear(b.later)
	if b.state ~= "dead" then
		b.state, b.untilT = "chase", 0
	end
end

-- ===== bóng thật (cfg.BONG): chung máu, ở lại tới hết trận =====
-- bỏ hết đòn phụ và cú lao dở
function L.thoiBong(b)
	b.lao, b.giu, b.ban = nil, nil, nil
	for _, k in b.clones or {} do
		k.lao, k.giu = nil, nil
	end
end

-- chém trúng thân này thì ăn mấy phần sát thương
function L.chiu(b, who: any?): number
	if b.cfg.DOI_DANG and b.state == "roar" then
		return 0
	end
	return b.cfg.BONG and who and who ~= b and b.cfg.BONG.chiu or 1
end

local function goiBong(b, now: number)
	b.clones = {}
	for i = 1, b.cfg.BONG.count do
		local fx, fz = L.forward(b.yaw + (i % 2 * 2 - 1) * math.rad(100))
		local o = { id = i, x = b.x + fx * 6, z = b.z + fz * 6, yaw = b.yaw, roi = now + b.cfg.ROAR + 2 + i * 1.5 }
		clampArena(b.cfg, o)
		b.clones[i] = o
	end
	return L.splitEvent(b)
end

-- một con đánh phụ, nhắm thẳng chỗ người đang đứng lúc bắt đầu báo rồi giữ nguyên hướng. Không đụng tới đòn chính (b.atk)
local function phu(b, k, name: string, t, now: number, w: number, ev)
	local a = b.cfg.ATTACKS[name]
	local yaw, hitAt = L.yawTo(t.x - k.x, t.z - k.z), now + w
	k.yaw = yaw
	k.giu = hitAt + (a.shape == "lane" and a.range / a.speed or 0) + a.recover
	if a.shape == "lane" then
		k.lao = { t = hitAt, x = k.x, z = k.z, yaw = yaw, range = a.range, speed = a.speed }
	end
	table.insert(b.later, { type = "strike", name = name, t = hitAt, x = k.x, z = k.z, yaw = yaw, yaws = a.shape == "rays" and { yaw } or nil, seq = 0, by = k.id, phu = true })
	table.insert(ev, { type = "phu", name = name, startAt = now, hitAt = hitAt, endAt = k.giu, x = k.x, z = k.z, yaw = yaw, yaws = { yaw }, by = k.id })
end

-- mấy con không cầm đòn chính: đang lao thì lao tiếp, rảnh thì đi vòng quanh người, đông người thì đánh phụ
local function buocBong(b, o, targets, now: number, dt: number, rand, ev)
	local c, g = b.cfg, b.cfg.BONG
	local dung = b.state == "stagger" or b.state == "roar" or b.state == "wake" or b.state == "daze"
	local all, ranh = { b, table.unpack(b.clones) }, 0
	b.ban = false
	for _, k in all do
		if k.giu and now >= k.giu then
			k.giu, k.lao = nil, nil
		end
		b.ban = b.ban or k.giu ~= nil
		ranh += k.giu and 1 or 0
	end
	local slot = 0
	for _, k in all do
		if k == o and not k.giu then
			continue
		end
		slot += 1
		if k.lao then
			if now >= k.lao.t then
				local fx, fz = L.forward(k.lao.yaw)
				local gone = math.min(k.lao.range, (now - k.lao.t) * k.lao.speed)
				k.x, k.z = k.lao.x + fx * gone, k.lao.z + fz * gone
				clampArena(c, k)
			end
			continue
		end
		local t = nearest(o, targets)
		if k.giu or dung or not t then
			continue
		end
		turn(c, k, t, dt)
		-- đi theo cung tròn quanh người, không cắt ngang qua người. Ba con chia đều ba phía
		local dx, dz = k.x - t.x, k.z - t.z
		local r = math.max(0.5, math.sqrt(dx * dx + dz * dz))
		local at, want = L.yawTo(dx, dz), L.yawTo(o.x - t.x, o.z - t.z) + (slot == 1 and 1 or -1) * math.rad(115)
		local off = L.angleDiff(at, want)
		at += math.clamp(off, -g.speed * dt / r, g.speed * dt / r)
		r += math.clamp(g.xa - r, -g.speed * dt, g.speed * dt)
		local fx, fz = L.forward(at)
		k.x, k.z = t.x + fx * r, t.z + fz * r
		clampArena(c, k)
		-- đội từ 2 người: nhắm người đang ở xa con cầm đòn nhất. Đội mấy người thì cùng lúc nhiều nhất (số người - 1) đòn phụ
		local n, far, fd = 0, nil, nil
		for _, q in targets do
			if not q.decoy then
				n += 1
				local d = (q.x - o.x) ^ 2 + (q.z - o.z) ^ 2
				if not fd or d > fd then
					far, fd = q, d
				end
			end
		end
		if k ~= b and n > 1 and now >= k.roi and ranh < n - 1 and not (b.atk and c.ATTACKS[b.atk.name].ba) then
			local name = g.phu[1 + math.floor(rand() * #g.phu)]
			k.roi = now + g.every[math.max(1, b.phase - g.tu + 1)] * (0.8 + 0.4 * rand())
			ranh += 1
			phu(b, k, name, far, now, L.windupOf(b, name), ev)
		end
	end
end

-- những hình đang chém tới được: { x, z, id = nil là hình thật }. Đang biến mất thì không có gì
function L.bodies(b)
	if b.state == "hidden" then
		return {}
	end
	local out = b.fallen and {} or { b }
	for _, k in b.clones or {} do
		if not k.gone and not k.fallen then
			table.insert(out, k)
		end
	end
	return out
end

-- hiện ra bên hông hoặc sau lưng (so với chỗ cũ của boss) người gần nhất
local function appear(b, t, rand)
	local yaw = L.yawTo(b.x - t.x, b.z - t.z) + (rand() < 0.5 and -1 or 1) * math.rad(80 + rand() * 100)
	local fx, fz = L.forward(yaw)
	b.x, b.z = t.x + fx * b.cfg.CLOSE, t.z + fz * b.cfg.CLOSE
	clampArena(b.cfg, b)
	b.yaw = L.yawTo(t.x - b.x, t.z - b.z)
end

local function split(b, t, now: number, rand)
	local c, s = b.cfg, b.cfg.SPLIT
	local cx, cz = t and t.x or b.x, t and t.z or b.z
	local far, top = math.sqrt(cx * cx + cz * cz), c.ARENA_RADIUS - c.RADIUS - s.ring
	if far > top then
		cx, cz = cx * top / far, cz * top / far
	end
	local turn0, real = rand() * 2 * math.pi, math.floor(rand() * (s.count + 1))
	b.clones, b.actor, b.atk = {}, nil, nil
	for i = 0, s.count do
		local yaw = turn0 + i / (s.count + 1) * 2 * math.pi
		local fx, fz = L.forward(yaw)
		local o = i == real and b or { id = #b.clones + 1 }
		o.x, o.z, o.yaw = cx - fx * s.ring, cz - fz * s.ring, yaw
		if o ~= b then
			table.insert(b.clones, o)
		end
	end
	b.splitTill = now + s.secs
	b.state, b.untilT = "chase", now + s.wait
	return L.splitEvent(b)
end

function L.splitEvent(b)
	local figs = {}
	for i, k in b.clones do
		figs[i] = { x = k.x, z = k.z, yaw = k.yaw, gone = k.gone, fallen = k.fallen }
	end
	if b.cfg.BONG then
		return { type = "bong", x = b.x, z = b.z, yaw = b.yaw, figs = figs }
	end
	if b.cfg.PAIR then
		return { type = "pair", x = b.x, z = b.z, yaw = b.yaw, fallen = b.fallen, figs = figs }
	end
	return { type = "split", t = b.splitTill - b.cfg.SPLIT.secs, x = b.x, z = b.z, yaw = b.yaw, figs = figs }
end

-- hình giả bị chém: vỡ ngay, một nhịp sau mảnh gương bắn ra thành vòng
function L.shatter(b, id: number, now: number)
	local k = b.clones and b.clones[id]
	if not k or k.gone then
		return {}
	end
	k.gone = true
	local at = now + b.cfg.ATTACKS.VoGuong.windup
	table.insert(b.later, { type = "strike", name = "VoGuong", t = at, x = k.x, z = k.z, yaw = 0, seq = 0 })
	if b.actor == k then -- đang ra đòn dở thì mất đòn
		b.actor, b.atk = nil, nil
		b.state, b.untilT = "recover", now + 0.4
	end
	if #L.bodies(b) == 1 then
		unsplit(b, now)
	end
	return { { type = "shatter", id = id, x = k.x, z = k.z, hitAt = at } }
end

-- hình nào ra đòn kế
local function pickActor(b, rand)
	local all = L.bodies(b)
	if b.cfg.PAIR and #all > 1 and rand() < b.cfg.PAIR.swap then
		b.last2 = b.last2 == 1 and 2 or 1 -- thay phiên
		b.actor = all[b.last2] ~= b and all[b.last2] or nil
		return
	end
	if b.cfg.BONG then -- con đang đánh phụ dở thì thôi
		for i = #all, 1, -1 do
			if all[i].giu then
				table.remove(all, i)
			end
		end
		if #all == 0 or not b.giu and rand() < b.cfg.BONG.that then
			b.actor = nil
			return
		end
	end
	local o = all[math.min(#all, 1 + math.floor(rand() * #all))]
	b.actor = o ~= b and o or nil
end

-- giữ con rình trong tầm xích (con kia lao đi thì bị kéo theo), không đứng chồng lên con kia
local function leash(c, p, k, o)
	local dx, dz = k.x - o.x, k.z - o.z
	local d = math.sqrt(dx * dx + dz * dz)
	if d < 0.1 then
		dx, dz, d = 0.1, 0, 0.1
	end
	local want = math.clamp(d, 2 * c.RADIUS, p.chain)
	if d < want then -- đang húc vào con kia: lách dần sang bên, không thì đứng khựng sau đuôi nó
		dx, dz = dx - dz * 0.06, dz + dx * 0.06
		d = math.sqrt(dx * dx + dz * dz)
	end
	k.x, k.z = o.x + dx / d * want, o.z + dz / d * want
	clampArena(c, k)
end

-- con đang rình: lượn sau lưng người, không xa con kia quá sợi xích
local function prowl(b, o, targets, dt: number)
	local c, p = b.cfg, b.cfg.PAIR
	for _, k in L.bodies(b) do
		local t = k ~= o and nearest(k, targets)
		if t then
			turn(c, k, t, dt)
			-- chỗ muốn tới: phía đối diện con đang đánh, qua đầu người
			local ax, az = t.x - o.x, t.z - o.z
			local m = math.max(0.1, math.sqrt(ax * ax + az * az))
			local gx, gz = t.x + ax / m * p.prowl, t.z + az / m * p.prowl
			local far = math.sqrt((gx - o.x) ^ 2 + (gz - o.z) ^ 2)
			if far > p.chain then
				gx, gz = o.x + (gx - o.x) * p.chain / far, o.z + (gz - o.z) * p.chain / far
			end
			local dx, dz = gx - k.x, gz - k.z
			local d = math.sqrt(dx * dx + dz * dz)
			-- không chạy xuyên qua người: đang ở cùng phía thì vòng ngang
			local tx, tz = t.x - k.x, t.z - k.z
			local near = math.sqrt(tx * tx + tz * tz)
			if near < p.prowl * 0.8 and dx * tx + dz * tz > 0 and near > 0.1 then
				local side = dx * tz - dz * tx > 0 and 1 or -1
				dx, dz, d = tz / near * side - tx / near * 0.6, -tx / near * side - tz / near * 0.6, 1.2
			end
			if d > 1 then
				local step = math.min(d, p.speed * dt)
				k.x += dx / d * step
				k.z += dz / d * step
			end
		end
		if k ~= o and not o.fallen then
			leash(c, p, k, o)
		end
	end
end

-- phần vòng đứng đánh quanh boss (0..1) không bị vũng nào phủ. more: các vũng sắp thêm
function L.dryShare(b, more: any?, radius: number?): number
	local r, free = b.cfg.RADIUS + 4, 0
	local function under(x, z, list, size)
		for _, p in list or {} do
			if (x - p.x) ^ 2 + (z - p.z) ^ 2 <= size * size then
				return true
			end
		end
		return false
	end
	for i = 1, 48 do
		local x, z = b.x + math.sin(i / 48 * 2 * math.pi) * r, b.z + math.cos(i / 48 * 2 * math.pi) * r
		local wet = under(x, z, more, radius or 0)
		for _, k in b.zones do
			wet = wet or under(x, z, k.spots, b.cfg.ATTACKS[k.name].radius)
		end
		free += wet and 0 or 1
	end
	return free / 48
end

-- chỗ nổ nào đọng lại thành vũng: bỏ vũng làm vòng đánh quanh boss còn khô ít hơn c.DRY
local function settle(b, list, radius: number)
	local out = {}
	for _, p in list do
		table.insert(out, p)
		if L.dryShare(b, out, radius) < b.cfg.DRY then
			table.remove(out)
		end
	end
	return out
end

-- một nhịp. targets: { {x, z} } còn sống. Trả về danh sách sự kiện
function L.step(b, targets, now: number, dt: number, rand: () -> number)
	local ev, c = {}, b.cfg
	if b.state == "dead" then
		return ev
	end
	for i = #b.later, 1, -1 do
		if now >= b.later[i].t then
			table.insert(ev, table.remove(b.later, i))
		end
	end
	for i = #b.zones, 1, -1 do
		if now >= b.zones[i].till then
			table.remove(b.zones, i)
		end
	end
	if now - b.lastHitAt > c.POISE_DELAY and b.state ~= "stagger" then
		b.poise = math.min(c.POISE, b.poise + c.POISE_REGEN * dt)
	end
	local o = b.actor or b -- hình đang ra đòn
	local t, dist = nearest(o, targets)
	if c.PAIR and b.state ~= "stagger" and b.state ~= "roar" and b.state ~= "wake" and not (b.atk and c.ATTACKS[b.atk.name].toMate) then
		prowl(b, o, targets, dt)
	end
	if c.BONG and b.clones then
		buocBong(b, o, targets, now, dt, rand, ev)
		if o.giu then -- hình thật còn đang lao dở mà không còn con nào rảnh: chờ
			return ev
		end
	end
	if b.state == "hidden" then
		local a = b.atk
		if not a.marked and now >= a.hitAt - c.MARK_BEFORE then
			a.marked = true
			if t then
				appear(b, t, rand)
			end
			table.insert(ev, { type = "mark", name = a.name, x = b.x, z = b.z, yaw = b.yaw, showAt = a.hitAt - c.SHOW_BEFORE })
		end
		if now >= a.hitAt - c.SHOW_BEFORE then
			b.state = "windup"
		end
	elseif b.state == "windup" then
		local a = b.atk
		local cfg = c.ATTACKS[a.name]
		if t and now < a.hitAt - c.LOCK_BEFORE_HIT and not cfg.toMate then
			turn(c, o, t, dt)
			if cfg.glide and dist > c.CLOSE then
				local step = math.min(dist - c.CLOSE, cfg.glide * dt)
				o.x += (t.x - o.x) / dist * step
				o.z += (t.z - o.z) / dist * step
				clampArena(c, o)
			end
		end
		if now >= a.hitAt then
			if cfg.shape == "split" then
				table.insert(ev, split(b, t, now, rand))
				return ev
			end
			table.insert(ev, { type = "strike", name = a.name, t = a.hitAt, x = a.x or o.x, z = a.z or o.z, yaw = o.yaw, seq = a.seq, by = a.by, yaws = a.yaws, spots = a.spots, len = a.len })
			echo(b, ev[#ev], ev)
			if cfg.burn and b.phase >= (cfg.burnPhase or 2) and #b.zones < (type(c.FIRES) == "table" and c.FIRES[b.phase] or c.FIRES) then
				local from = a.hitAt + (cfg.speed and cfg.range / cfg.speed or 0) + 0.3
				local z = { type = "fire", name = a.name, x = a.x, z = a.z, yaws = a.yaws, spots = c.DRY and settle(b, a.spots, cfg.radius) or a.spots, from = from, till = from + cfg.burn }
				table.insert(b.zones, z)
				table.insert(ev, z)
			end
			if cfg.shape == "lane" then
				b.state, b.untilT = "charge", a.hitAt + cfg.range / cfg.speed
				b.fromX, b.fromZ = o.x, o.z
			elseif cfg.comboTo and (o == b or c.PAIR) and b.phase >= (cfg.comboPhase or 2) and rand() < (cfg.comboChance or c.COMBO_CHANCE) then
				table.insert(ev, L.begin(b, cfg.comboTo, now, cfg.comboWindup, targets, rand))
			else
				b.state, b.untilT = "recover", a.hitAt + cfg.recover
			end
		end
	elseif b.state == "charge" then
		local cfg = c.ATTACKS[b.atk.name]
		local fx, fz = L.forward(o.yaw)
		local gone = math.min(cfg.range, (now - b.atk.hitAt) * cfg.speed)
		o.x, o.z = b.fromX + fx * gone, b.fromZ + fz * gone
		clampArena(c, o)
		if now >= b.untilT then
			b.state, b.untilT = "recover", now + cfg.recover
		end
	elseif now >= b.untilT then
		if b.state == "stagger" then
			b.poise = c.POISE
			table.insert(ev, { type = "staggerEnd" })
		end
		if b.roarDue then
			unsplit(b, now)
			b.roarDue, b.phase = false, b.phase + 1
			b.actor, b.atk = b.fallen and b.clones[1] or nil, nil
			b.splitAt = now -- sang pha mới thì tách hình ngay
			b.state, b.untilT = "roar", now + c.ROAR
			table.insert(ev, { type = "roar", untilT = b.untilT, phase = b.phase })
			if c.BONG and not b.clones and b.phase >= c.BONG.tu then
				table.insert(ev, goiBong(b, now))
			end
			return ev
		end
		if b.state ~= "chase" then
			b.state, b.untilT = "chase", now + c.REST[b.phase]
			b.atk, b.actor = nil, nil
			if b.clones then
				pickActor(b, rand)
			end
			return ev
		end
		if b.clones and c.SPLIT and now >= b.splitTill then
			unsplit(b, now)
			table.insert(ev, { type = "merge" })
			return ev
		end
		if t then
			turn(c, o, t, dt)
			local name = "TachHinh"
			if not c.SPLIT or b.clones or b.phase < c.SPLIT.phase or now < b.splitAt then
				name = L.choose(b, dist, rand, c.SPLIT and b.clones and c.SPLIT.CHOICES or nil)
			end
			local off = math.abs(L.angleDiff(o.yaw, L.yawTo(t.x - o.x, t.z - o.z)))
			if name and off < math.rad(50) then
				table.insert(ev, L.begin(b, name, now, nil, targets, rand))
				if c.ATTACKS[name].ba then
					local i = 0
					for _, k in { b, table.unpack(b.clones) } do
						if k ~= o then
							i += 1
							phu(b, k, name, t, now, b.atk.hitAt - now + c.BONG.cach * i, ev)
						end
					end
				end
				return ev
			end
		end
	end
	if b.state == "chase" and t then
		if b.clones and c.SPLIT then -- đang tách: đứng tại chỗ, hình nào cũng quay theo người gần nó
			for _, k in L.bodies(b) do
				turn(c, k, nearest(k, targets), dt)
			end
			return ev
		end
		if now < b.untilT then
			turn(c, o, t, dt)
		end
		if dist > c.CLOSE then
			local step = math.min(dist - c.CLOSE, c.SPEED[b.phase] * (now < (b.slowTill or 0) and 0.45 or 1) * dt)
			o.x += (t.x - o.x) / dist * step
			o.z += (t.z - o.z) / dist * step
			clampArena(c, o)
		end
	end
	return ev
end

-- chuông của Kẻ Gác Chuông đang nằm ở đâu (toạ độ sân). nil: lúc này đánh không tới, hoặc đã hết lượt ngân
function L.bell(b, now: number): (number?, number?)
	local g, a = b.cfg.CHUONG, b.atk
	if not g or not a or a.name ~= g.don or b.state ~= "recover" or now > a.hitAt + g.mo or (b.bellRung or 0) >= g.lan then
		return nil, nil
	end
	local fx, fz = L.forward(b.yaw)
	return b.x + fx * g.truoc - fz * g.phai, b.z + fz * g.truoc + fx * g.phai
end
-- gõ trúng chuông một cái (người gọi đã xét tầm, hướng). Đủ số lần thì ngân, boss choáng
function L.ringBell(b, now: number)
	local g = b.cfg.CHUONG
	b.bellHits = (b.bellHits or 0) + 1
	local e = { type = "chuong", n = b.bellHits, vang = b.bellHits >= g.can }
	if e.vang then
		b.bellHits, b.bellRung = 0, (b.bellRung or 0) + 1
		b.state, b.untilT, b.atk = "daze", now + g.choang, nil
		e.untilT = b.untilT
	end
	return { e }
end

-- đổi máu theo số người giữa trận
function L.scale(b, k: number)
	b.maxHp *= k
	b.hp *= k
	for _, o in b.cfg.PAIR and { b, b.clones[1] } or {} do
		o.own *= k
	end
end

-- hình thật trúng đòn (damage = 0: bị đỡ chuẩn, chỉ mất điểm trụ). who: trúng con nào (cặp chó), không nói thì con đang đứng
-- quiet: độc ăn dần, không tính là vừa bị đánh
function L.hurt(b, damage: number, poise: number, now: number, who: any?, quiet: boolean?)
	local ev, c = {}, b.cfg
	if b.state == "dead" or c.DOI_DANG and b.state == "roar" then -- đang đổi dạng: đánh không ăn
		return ev
	end
	if c.PAIR then
		local k, mate = who or L.bodies(b)[1], b.clones[1]
		if not k or k.fallen then
			return ev
		end
		k.own = math.max(0, k.own - damage)
		local other = k == b and mate or b
		if c.PAIR.fallAt and not other.fallen and k.own > 0 and k.own <= c.PAIR.fallAt * b.maxHp then -- Sương Đặc bậc cao: con đầu ngã sớm, máu còn lại dồn cho con kia
			other.own += k.own
			k.own = 0
		end
		b.hp = b.own + mate.own
		if k.own <= 0 and b.hp > 0 then -- một con ngã: con kia nổi điên
			k.fallen, b.roarDue = true, true
			local cut = b.atk and c.ATTACKS[b.atk.name].both -- đang giật xích dở: đòn cần đủ hai con
			if ((b.actor or b) == k or cut) and b.state ~= "stagger" and b.state ~= "roar" then
				b.atk = nil
				b.state, b.untilT = "recover", now + 0.5
			end
			table.insert(ev, { type = "fallen", id = k.id })
		end
	else
		b.hp = math.max(0, b.hp - damage)
	end
	b.lastHitAt = quiet and b.lastHitAt or now
	if b.hp <= 0 then
		L.calm(b)
		b.state = "dead"
		if c.BONG then
			b.clones = nil
		end
		table.insert(ev, { type = "bossDead" })
		return ev
	end
	local at = c.PHASE_AT[b.phase]
	if at and b.hp <= b.maxHp * at then
		b.roarDue = true
	end
	if b.state ~= "stagger" and b.state ~= "roar" and b.state ~= "wake" then
		b.poise = math.max(0, b.poise - poise)
		if b.poise <= 0 then
			unsplit(b, now)
			b.state, b.untilT, b.atk = "stagger", now + c.STAGGER, nil
			b.finished = false
			if c.ECHO or c.BONG then
				table.clear(b.later) -- phá thế thì tiếng vọng, đòn phụ của bóng tắt hết
			end
			if c.BONG then
				L.thoiBong(b)
				b.actor = nil
			end
			table.insert(ev, { type = "stagger", untilT = b.untilT })
		elseif b.clones and c.SPLIT and damage > 0 then -- tìm đúng hình thật: cả đám tan, cô choáng ngắn
			unsplit(b, now)
			b.state, b.untilT, b.atk = "daze", now + c.SPLIT.daze, nil
			table.insert(ev, { type = "reveal", untilT = b.untilT })
		end
	end
	return ev
end

-- người ở (px, pz) nằm trên vạch nào không: trả về quãng từ gốc vạch
local function onRay(s, a, px: number, pz: number): number?
	local dx, dz = px - s.x, pz - s.z
	local range = s.len or a.range
	for _, yaw in s.yaws do
		local fx, fz = L.forward(yaw)
		local along = dx * fx + dz * fz
		if along >= -1 and along <= range and math.abs(dx * fz - dz * fx) <= a.half then
			return math.max(0, along)
		end
	end
	return nil
end

local function onSpot(s, a, px: number, pz: number): boolean
	for _, p in s.spots do
		if (px - p.x) ^ 2 + (pz - p.z) ^ 2 <= a.radius ^ 2 then
			return true
		end
	end
	return false
end

-- đang đứng trong lửa thì mất bao nhiêu phần máu tối đa mỗi giây (0 = không cháy)
function L.burning(b, px: number, pz: number, now: number): number
	for _, z in b.zones do
		local a = b.cfg.ATTACKS[z.name]
		if now >= z.from and now < z.till and (z.yaws and onRay(z, a, px, pz) ~= nil or z.spots and onSpot(z, a, px, pz)) then
			return b.cfg.BURN
		end
	end
	return 0
end

-- một đòn đã tung đang chạy tới mốc evalT có chạm người ở (px, pz) không?
-- "wait" chưa tới | "miss" hết cơ hội | "jump" nhảy qua | "hit"
-- Trả về kết quả + ĐÚNG lúc đòn chạm người (server có khựng thì vẫn chấm theo lúc chạm, không theo lúc xét).
-- prevT: lần xét trước, để đòn lao không nhảy cóc qua người. fromX, fromZ: chỗ bắt đầu né (đang bất tử):
-- sóng quét qua chỗ đó là tính né xong, không thì né lùi sẽ bị sóng bám theo tới lúc hết bất tử.
function L.testStrike(s, evalT: number, px: number, pz: number, airborne: boolean, prevT: number?, fromX: number?, fromZ: number?): (string, number)
	local a = s.cfg or B.ATTACKS[s.name] -- quái và boss mới mang số đòn trong s.cfg
	if evalT < s.t then
		return "wait", evalT
	end
	local dx, dz = px - s.x, pz - s.z
	local dist = math.sqrt(dx * dx + dz * dz)
	if a.shape == "cone" then
		if dist > a.range then
			return "miss", s.t
		end
		if dist > 1.5 and math.abs(L.angleDiff(s.yaw, L.yawTo(dx, dz))) > a.half then
			return "miss", s.t
		end
		return "hit", s.t
	elseif a.shape == "spots" then
		return onSpot(s, a, px, pz) and "hit" or "miss", s.t
	elseif a.shape == "rays" then
		local along = onRay(s, a, px, pz)
		local from = along and fromX and fromZ and onRay(s, a, fromX, fromZ)
		along = along and from and math.min(along, from) or along
		local front, before = (evalT - s.t) * a.speed, prevT and math.max(0, (prevT - s.t) * a.speed) or 0
		if along and along <= front and along >= before - 2 then -- bước vào vạch sau khi mũi đã qua thì không sao
			return "hit", s.t + along / a.speed
		end
		return before > a.range and "miss" or "wait", evalT
	elseif a.shape == "ring" then
		if a.inner and dist <= a.inner then
			return "miss", s.t -- đứng sát gốc thì sóng bắt đầu từ ngoài lưng
		end
		if fromX and fromZ then
			dist = math.min(dist, math.sqrt((fromX - s.x) ^ 2 + (fromZ - s.z) ^ 2))
		end
		local front = (evalT - s.t) * a.speed
		if dist > a.range and front > a.range then
			return "miss", evalT
		end
		if front < dist then
			return "wait", evalT
		end
		return airborne and "jump" or "hit", s.t + dist / a.speed
	end
	local gone = (evalT - s.t) * a.speed
	local before = prevT and math.max(0, (prevT - s.t) * a.speed) or gone
	if before > a.range + 3 then
		return "miss", evalT
	end
	local fx, fz = L.forward(s.yaw)
	local along, side = dx * fx + dz * fz, math.abs(dx * fz - dz * fx)
	if side <= a.half and along >= math.min(before, a.range) - 5 and along <= math.min(gone, a.range) + 4 then
		-- lúc mép trước của boss chạm tới người
		return "hit", math.clamp(s.t + math.max(0, along - 4) / a.speed, math.min(prevT or evalT, evalT), evalT)
	end
	return "wait", evalT
end

return L
