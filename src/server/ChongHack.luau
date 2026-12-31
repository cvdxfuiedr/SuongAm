-- Chống hack di chuyển phía server: theo dõi vị trí từng người, thấy dịch chuyển, chạy quá nhanh, bay, xuyên tường thì kéo về
-- chỗ hợp lệ cuối. Không kick, không ban. Luật ở shared/DiChuyenLogic, Fight cầm nhịp.
-- Mọi chỗ server dời người thì gọi ChongHack.place. Lỡ quên (hoặc bài test gọi thẳng PivotTo) thì vẫn nhận ra: tín hiệu
-- đổi CFrame trên server chỉ bắn khi script của SERVER gán, máy người chơi tự dời thì không bắn (AutoTest_chayHack kiểm việc này).
local Shared = game:GetService("ReplicatedStorage").Shared
local M = require(Shared.DiChuyenLogic)
local MatDat = require(Shared.MatDat)
local BL = require(Shared.BossLogic)
local L = require(Shared.CombatLogic)
local Rung = require(Shared.RungLogic)

local ChongHack = { on = true, onPull = nil } -- onPull(player, lý do): cho bài test đếm
local MANY, WITHIN = 3, 10 -- bị kéo chừng này lần trong chừng này giây thì server giữ luôn nhân vật một lúc
local LOCK, LOCK_MAX, FORGET = 1.5, 12, 60 -- giữ lần đầu 1,5 giây, tái phạm thì gấp đôi dần. Ngoan chừng FORGET giây thì tính lại từ đầu

local Fight
local watched = {} -- [player] = { r, d = bảng của Fight, root, con, pulls = giờ các lần kéo, total, why, lockTill, lock, lockedAt, ownAt = lúc soát lại quyền cầm nhân vật, overlap }

-- ===== địa hình =====
local wall = RaycastParams.new()
wall.FilterType = Enum.RaycastFilterType.Include
wall.RespectCanCollide = true
wall.IgnoreWater = true

local function clear(ax: number, ay: number, az: number, bx: number, by: number, bz: number): boolean
	local a = Vector3.new(ax, ay, az)
	return workspace:Raycast(a, Vector3.new(bx, by, bz) - a, wall) == nil
end

local NARROW, WIDE = Vector3.new(0.9, 3, 0.9), Vector3.new(4, 3, 4)
local DOWN = Vector3.new(0, -M.JUMP - 3, 0)
local DAT, SIDES = 1.8, { Vector3.new(2, 0, 0), Vector3.new(-2, 0, 0), Vector3.new(0, 0, 2), Vector3.new(0, 0, -2) }
-- xem i.ground của DiChuyenLogic.step. Trả thêm khoảng cách từ chân tới đất khi "gan"
local function ground(w, pos: Vector3): (string?, number?)
	local up = w.d.restY
	local feet = CFrame.new(pos - Vector3.new(0, up + 0.3, 0))
	if #workspace:GetPartBoundsInBox(feet, NARROW, w.overlap) > 0 then
		return "dat", nil
	elseif #workspace:GetPartBoundsInBox(feet, WIDE, w.overlap) > 0 then
		return "tua", nil
	end
	-- hộp dò ở trên chỉ thấy khối, không thấy Terrain: đất Terrain dò bằng tia, cũng tính tới 1,8 stud dưới chân như hộp
	local hit = workspace:Raycast(pos, DOWN, wall)
	local gap = hit and hit.Distance - up or math.huge
	if hit and hit.Instance == workspace.Terrain and gap <= DAT then
		return "dat", nil
	end
	for _, side in SIDES do
		local by = workspace:Raycast(pos + side, DOWN, wall)
		if by and by.Instance == workspace.Terrain and by.Distance - up <= DAT then
			return "tua", nil
		end
	end
	if gap <= M.JUMP then
		return "gan", gap
	end
	return nil, nil
end

-- boss đẩy người ra khỏi thân (Main.client): sát thân boss thì cho đi nhanh hơn
local function pushed(pos: Vector3): number
	local _, boss, _, state = Fight.debug()
	if not boss or state ~= "fight" or boss.state == "dead" then
		return 0
	end
	local at = workspace:GetAttribute("TamSan") or Vector3.zero
	for _, k in BL.bodies(boss) do
		if (pos.X - at.X - k.x) ^ 2 + (pos.Z - at.Z - k.z) ^ 2 < (boss.cfg.RADIUS + 6) ^ 2 then
			return M.PUSH
		end
	end
	return 0
end

-- ===== dời người =====
-- server đã đặt người ở `to`. from: chỗ máy người chơi còn đang gửi
local function moved(w, to: Vector3, pull: boolean?)
	M.move(w.r, os.clock(), w.last.X, w.last.Y, w.last.Z, to.X, to.Y, to.Z, pull)
	w.last = to
end

ChongHack.CHO_DAT = 7 -- giây, client/DoiDat chờ 6
-- dời 1 người tới cf (vị trí của HumanoidRootPart). Mọi phần của server dùng hàm này thay cho PivotTo
function ChongHack.place(p: Player, cf: CFrame)
	local char = p.Character
	local w = watched[p]
	if w and w.root.Parent then
		if (cf.Position - w.last).Magnitude > 40 then
			w.den, w.denTill = cf.Position, os.clock() + ChongHack.CHO_DAT
		end
		moved(w, cf.Position)
		w.root.Parent:PivotTo(cf)
	elseif char then
		char:PivotTo(cf)
	end
end

-- quái vừa đẩy (hút) người này nhanh chừng v trong giay giây: cho đi nhanh thêm đúng chừng đó, dư ra một lúc cho đường truyền
function ChongHack.day(p: Player, v: number, giay: number)
	local w = watched[p]
	if w then
		w.dayV, w.dayTill = v, os.clock() + giay + 0.6
	end
end

-- map cho người này một kiểu đi lại riêng (cột gió, dây gió, trèo gờ): xem DiChuyenLogic.grant
function ChongHack.grant(p: Player, g)
	local w = watched[p]
	if w then
		M.grant(w.r, os.clock(), g)
	end
end

-- mặt đất lần cuối người này đứng
function ChongHack.floor(p: Player): number?
	local w = watched[p]
	return w and w.r.gy - w.d.restY
end

local function unlock(p: Player, w)
	if w.lockTill then
		w.lockTill = nil
		moved(w, Vector3.new(w.r.x, w.r.y, w.r.z), true) -- tính lại từ chỗ đang giữ, kẻo quãng chờ lúc khóa nạp đầy quỹ
		pcall(function()
			w.root:SetNetworkOwner(p)
		end)
	end
end

local function pull(p: Player, w, why: string, now: number)
	local r = w.r
	w.total += 1
	w.why = why
	if ChongHack.onPull then
		ChongHack.onPull(p, why)
	end
	local at = Vector3.new(r.sx, r.sy, r.sz)
	moved(w, at, true)
	w.root.AssemblyLinearVelocity = Vector3.zero
	w.root.CFrame = CFrame.new(at) -- gán thẳng, không PivotTo: vị trí NaN thì phép dời tương đối cũng ra NaN
	-- máy đó cứ lờ lệnh kéo: server cầm nhân vật một lúc, client hết tự dời được
	table.insert(w.pulls, now)
	while w.pulls[1] and now - w.pulls[1] > WITHIN do
		table.remove(w.pulls, 1)
	end
	if #w.pulls >= MANY and not w.lockTill then
		w.lock = now - w.lockedAt > FORGET and LOCK or math.min(LOCK_MAX, w.lock * 2)
		w.lockTill, w.lockedAt = now + w.lock, now
		table.clear(w.pulls)
		pcall(function()
			w.root:SetNetworkOwner(nil)
		end)
	end
end

-- đang khóa: gói máy đó gửi trước lúc bị khóa vẫn tới được sau, đặt nhân vật ở chỗ hack rồi nằm luôn đó. Giữ đúng chỗ hợp lệ
local HOLD = 3
local function hold(w)
	local pos, r = w.root.Position, w.r
	if w.root.Parent and not ((pos.X - r.x) ^ 2 + (pos.Z - r.z) ^ 2 <= HOLD * HOLD) then -- viết ngược để NaN cũng tính là lệch
		local at = Vector3.new(r.x, r.y, r.z)
		moved(w, at, true)
		w.root.AssemblyLinearVelocity = Vector3.zero
		w.root.CFrame = CFrame.new(at)
	end
end

-- ===== nhịp =====
local function check(p: Player, w, now: number)
	local d, root = w.d, w.root
	if not root.Parent or root.Anchored then
		return
	end
	local pos = root.Position
	-- vừa bị dời xa: máy đó chưa tải kịp đất thì tự neo tại chỗ (client/DoiDat). Đứng yên đúng chỗ server đặt thì không phải bay
	if w.den and now < w.denTill and (pos - w.den).Magnitude < 1.5 then -- chỗ khác thì vẫn dò như thường
		w.r.at, w.r.safeAt, w.r.airAt = now, now, nil
		w.last = pos
		return
	end
	local kind, gap
	if pos == pos then -- NaN thì khỏi dò
		kind, gap = ground(w, pos)
	end
	if d.wantRun and not d.f.sprint then
		-- máy người chơi đang chạy nhanh mà lúc xin thì server còn bận (lệch vài phần trăm giây): xin lại, kẻo bên trừ thể lực bên không
		L.setSprint(d.f, true, workspace:GetServerTimeNow())
	end
	local why = M.step(w.r, now, pos.X, pos.Y, pos.Z, {
		cap = M.cap({ f = d.f, crawl = d.down ~= nil, cham = workspace:GetServerTimeNow() < (d.chamTill or 0) and Rung.HO.k or nil, fighting = p:GetAttribute("GiaoTranh") == true }, workspace:GetServerTimeNow()),
		push = pushed(pos) + (now < (w.dayTill or 0) and w.dayV or 0), late = math.clamp(p:GetNetworkPing() * 2 + d.lag, 0, 0.6),
		ground = kind, gap = gap, clear = clear,
	})
	if why then
		pull(p, w, why, now)
	else
		w.last = pos
	end
end

-- máy người chơi gửi vị trí NaN thì engine tự lấy lại quyền cầm nhân vật và không trả: người đó đứng im mãi. Trả lại giúp
local function giveBack(p: Player, w)
	pcall(function()
		if w.root.Parent and not w.root.Anchored and w.root:GetNetworkOwner() ~= p then
			w.root:SetNetworkOwner(p)
		end
	end)
end

local nextAt = 0
function ChongHack.step()
	local now = os.clock()
	if now < nextAt or not ChongHack.on then
		return
	end
	nextAt = now + M.EVERY
	for p, w in watched do
		if w.lockTill and now >= w.lockTill then
			unlock(p, w)
		end
		if not w.lockTill and now >= w.ownAt then
			w.ownAt = now + 2
			giveBack(p, w)
		end
		if w.lockTill then
			hold(w)
		else
			check(p, w, now)
		end
	end
end

-- trước khi nhận lệnh cần đứng gần (mở rương, mua, lên cấp): kiểm ngay vị trí lúc này, khỏi chờ nhịp sau
function ChongHack.trust(p: Player): boolean
	local w = watched[p]
	if not w or not ChongHack.on then
		return true
	end
	if w.lockTill then
		return false
	end
	local n = w.total
	check(p, w, os.clock())
	return w.total == n and M.trusted(w.r, w.root.Position.X, w.root.Position.Z)
end

-- nhân vật vừa dựng xong: theo dõi từ đây. d: bảng của Fight (f, root, restY, lag, down)
function ChongHack.watch(p: Player, d)
	ChongHack.leave(p)
	local pos = d.root.Position
	local overlap = OverlapParams.new()
	overlap.FilterType = Enum.RaycastFilterType.Exclude
	overlap.RespectCanCollide = true
	overlap.FilterDescendantsInstances = { d.root.Parent }
	local w = { r = M.new(os.clock(), pos.X, pos.Y, pos.Z), d = d, root = d.root, last = pos, pulls = {}, total = 0, why = nil, lockTill = nil, lock = LOCK, lockedAt = -FORGET * 2, ownAt = os.clock() + 2, overlap = overlap }
	w.con = d.root:GetPropertyChangedSignal("CFrame"):Connect(function()
		local m, r, at = w.r.move, w.r, w.root.Position
		if m and os.clock() - m.at < 0.05 and (at - Vector3.new(r.x, r.y, r.z)).Magnitude < 0.5 then
			return -- chính place / pull vừa gọi, đã ghi rồi
		end
		moved(w, at)
	end)
	watched[p] = w
end

function ChongHack.leave(p: Player)
	local w = watched[p]
	if w then
		w.con:Disconnect()
		watched[p] = nil
	end
end

function ChongHack.debug()
	return watched
end

function ChongHack.init(fight)
	Fight = fight
	wall.FilterDescendantsInstances = MatDat.list({ "Sanh", "NenSanh", "GiaAo", "DoTranDau" })
end

return ChongHack
