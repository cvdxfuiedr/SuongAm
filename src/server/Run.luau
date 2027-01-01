-- Nhịp một trận: sảnh -> 2 ngày farm, mỗi đêm 1 boss -> trại nghỉ -> trùm cuối -> tổng kết -> sảnh. Bảng chặng ở docs/hop-dong-buoc-4.md.
-- Phần đánh đấm ở Fight, sương ở Fog, quái ở Mobs, đồ ở Loot, sảnh ở Sanh, lưu trữ ở Kho.
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local Shared = game:GetService("ReplicatedStorage").Shared
local R = require(Shared.RunConfig)
local FogLogic = require(Shared.FogLogic)
local Fog = require(script.Parent.Fog)
local Mobs = require(script.Parent.Mobs)
local Loot = require(script.Parent.Loot)
local BoCuc = require(script.Parent.BoCuc)
local Sanh = require(script.Parent.Sanh)
local Kho = require(script.Parent.Kho)
local Dat = require(script.Parent.DatDung)
local VongSan = require(script.Parent.VongSan)
local Nuoc = require(script.Parent.Nuoc) -- nước lên xuống của Map 3, map khác thì không làm gì
local Night = require(Shared.NightConfig)
local K = require(Shared.KinhLogic)
local DoKho = require(Shared.DoKhoLogic)
local MatDat = require(Shared.MatDat)
local CQ = require(Shared.CoQuanLogic)
local Ngan = require(Shared.TranNganLogic)
local ChonTran = require(script.Parent.ChonTran)
local VaoLai = require(script.Parent.VaoLai)
-- hầm mộ, lò rèn (DiaDiem), sự kiện trong ngày (SuKien), cột gió và trèo gờ (DiChuyenMap), cơ quan trong map (CoQuan): file nào chưa có thì ngày vẫn chạy, chỉ thiếu phần đó
local EXTRA = {}
for _, name in { "DiaDiem", "SuKien", "DiChuyenMap", "CoQuan" } do
	local file = script.Parent:FindFirstChild(name)
	if file then
		EXTRA[name] = require(file)
	end
end
local function extras(what: string, ...: any)
	for _, mod in EXTRA do
		if mod[what] then
			mod[what](...)
		end
	end
end

-- stage: wait | lobby | day | dusk | night | dawn | camp | result. day: 1..3, đêm n thuộc ngày n
-- seed: của trận, startAt: đầu ngày, beganAt: đầu trận, sites: sân boss của từng ngày
-- bac: bậc Sương Đặc, chốt lúc rời sảnh. forceKho: bài test ép bậc
-- ngan: đang đi trận ngắn (1 ngày, 1 đêm), chốt lúc rời sảnh. Số ở shared/TranNganLogic
-- skipLobby = true: không qua sảnh, hết trận vào luôn trận mới (autotest)
local Run = { stage = "wait", ngan = false, bac = 0, forceKho = nil, day = 1, seed = 0, startAt = 0, beganAt = 0, plan = nil, site = nil, sites = {}, skipLobby = false }
local Fight, api, moc
local stageAt, nextAt = 0, 0
local respawn = {} -- [player] = { at = lúc dậy, x, z = chỗ chết }
local nights = {} -- [UserId] = có mặt lúc hạ boss mấy đêm. Rời ra vào lại vẫn còn
local gateAt = 0
local gate = {} -- { part, transparency, collide }
local RIENG = R.RIENG
local DUSK = 0.7 -- màn hình tối đi rồi mới dời người
local CALM = 1.5 -- sảnh, trại: mất nhân vật thì chừng này giây sau dậy lại, không bị phạt

local down = RaycastParams.new()
down.FilterType = Enum.RaycastFilterType.Include
down.RespectCanCollide, down.IgnoreWater = true, true
-- from: dò từ độ cao này xuống. Bỏ trống thì từ trên ngọn tháp, coi chừng trúng mái nhà
local function ground(x: number, z: number, from: number?): CFrame
	down.FilterDescendantsInstances = MatDat.list()
	local hit = workspace:Raycast(Vector3.new(x, from or Dat.CAO, z), Vector3.new(0, -Dat.SAU, 0), down)
	return CFrame.new(x, hit and hit.Position.Y or 0, z)
end

local function inFog(x: number, z: number): boolean
	local s = Fog.state(api.clock())
	return s ~= nil and FogLogic.outside(s, x, z) > 0
end

local lastMsg = nil
local function setStage(s: string, info)
	Run.stage, stageAt = s, api.clock()
	local msg = info or {}
	msg.stage, msg.day, msg.ngan = s, Run.day, Run.ngan or nil
	lastMsg = msg
	Fight.toAll("run", msg)
	if Run.onStage then -- DoLuong nghe
		Run.onStage(s, msg)
	end
end

local function team(): { any }
	return api.players()
end

-- ban ngày sân boss mở toang, đêm xuống thì vòng sương khép lại (VongSan). gate: song sắt của SanDau cũ, map có sân dựng sẵn thì không còn
local function setGate(open: boolean)
	VongSan.set(not open)
	for _, g in gate do
		g[1].CanCollide = not open and g[3]
		g[1].Transparency = open and 1 or g[2]
	end
	if EXTRA.CoQuan then
		local rao = {}
		for _, g in gate do
			table.insert(rao, g[1])
		end
		EXTRA.CoQuan.gate(not open, workspace.SanDau.TamSan.Position, rao)
	end
end

-- dời các mốc luật của sân (TamSan, DiemBoss, DiemNguoi, vòng sương) tới sân của đêm đó, xoay phía +Z của sân về giữa map theo góc vuông:
-- người đứng phía giữa map, trại nghỉ cũng ở phía đó
local function moveArena(site: BasePart)
	local san = workspace.SanDau
	local to = moc.TamBanDo.Position - site.Position
	local yaw = (to * Vector3.new(1, 0, 1)).Magnitude > 1 and math.round(math.atan2(to.X, to.Z) / (math.pi / 2)) * math.pi / 2 or 0
	local offset = san.TamSan.CFrame:ToObjectSpace(san:GetPivot())
	san:PivotTo(CFrame.new(site.Position) * CFrame.Angles(0, yaw, 0) * offset)
	Fight.setArena()
end

local function altar()
	if EXTRA.CoQuan then
		EXTRA.CoQuan.altar(workspace.SanDau.TamSan.CFrame, function(cf)
			return ground(cf.X, cf.Z, cf.Y + 12) * cf.Rotation
		end)
	end
end

-- Map 1 dựng sẵn cảnh 6 sân: bỏ hết hình và khối chặn của SanDau cũ, chỉ giữ ba mốc luật, thêm vòng sương
local RULE = { TamSan = true, DiemBoss = true, DiemNguoi = true }
local function findGate()
	local san = workspace.SanDau
	local at = san.TamSan.Position
	if workspace:FindFirstChild("Map1") then
		for _, p in san:GetDescendants() do
			if RULE[p.Name] and p:IsA("BasePart") then
				p.Parent = san
				p.Transparency, p.CanCollide, p.CanQuery, p.CanTouch = 1, false, false, false
			end
		end
		for _, p in san:GetChildren() do
			if not RULE[p.Name] then
				p:Destroy()
			end
		end
		VongSan.build(san, san.TamSan)
	end
	for _, p in san:GetDescendants() do
		if p:IsA("BasePart") then
			local d = p.Position - at
			-- Map 2, Map 3 đã giấu cảnh sân cũ: cả bốn hàng rào vô hình đều mở lúc ban ngày
			if RIENG and p.Name:match("^RaoVoHinh") or not RIENG and (p.Name:match("^SongSat") or p.Name:match("^RaoVoHinh") and d.Z > 40 and math.abs(d.X) < 5) then
				table.insert(gate, { p, p.Transparency, p.CanCollide })
			end
		end
	end
end

-- ngày 1: chỗ bắt đầu của bố cục. Các ngày sau: ngay sân vừa hạ boss đêm trước
local function startCF(i: number): CFrame
	local last = Run.day > 1 and Run.sites[Run.day - 1]
	local mark = last or BoCuc.plan and moc:FindFirstChild("XuatPhat" .. BoCuc.plan.xuatPhat.i) or moc:FindFirstChild("XuatPhat1") or moc.TamBanDo
	local at = ground(mark.Position.X + (i % 3 - 1) * 5, mark.Position.Z, mark.Position.Y + (RIENG and 6 or 12)).Position
	local mid = moc.TamBanDo.Position
	if math.abs(mid.X - at.X) + math.abs(mid.Z - at.Z) < 1 then
		return CFrame.new(at) -- nhìn vào đúng chỗ đang đứng thì hướng thành NaN, engine xóa luôn nhân vật
	end
	return CFrame.lookAt(at, Vector3.new(mid.X, at.Y, mid.Z))
end

-- túi của người chết: mặt sàn ngay dưới chân, đúng tầng đang đứng (đáy mỏ, lầu, nóc tháp). Dò từ chỗ chết xuống, đừng dò từ trên trời: sẽ trúng mái
local function bagAt(pos: Vector3): Vector3
	local mid = moc.TamBanDo.Position
	if pos.Y > mid.Y + Dat.DAY and Dat.vien(pos.X, pos.Z) > 0 then
		local y = Dat.duoi(pos.X, pos.Y, pos.Z, 420)
		if y then
			return Vector3.new(pos.X, y, pos.Z)
		end
	end
	return Dat.gan(pos.X, pos.Z) or ground(mid.X, mid.Z).Position -- lọt khỏi map: để ở chỗ gần nhất nhặt được
end

-- chỗ đứng ngoài trời trong vòng sáng, gần tâm vòng nhất. Tránh trong thành (quái khó), mái nhà, vách, chỗ vướng cây đá
local CASTLE = RIENG and 0 or 640 -- tường thành xa tâm nhất khoảng 600
local function outdoor(s, wide: number?): CFrame? -- wide: chỗ trống phải rộng chừng này
	local mid = moc.TamBanDo.Position
	local function find(far: number)
		return Dat.gan(s.x, s.z, function(x, z)
			return (x - mid.X) ^ 2 + (z - mid.Z) ^ 2 > far ^ 2 and FogLogic.outside(s, x, z) < -6
		end, 0, 1300, wide)
	end
	local at = find(CASTLE) or find(0) -- cả vòng sáng nằm gọn trong thành thì đành đứng trong đó, còn hơn ra giữa sương
	return at and CFrame.new(at)
end
Run.outdoor = outdoor -- cho autotest

-- chỗ dậy: trụ chuông gần nhất còn trong vùng sáng, không có thì giữa vòng
local function wakeCF(x: number, z: number): CFrame
	local s = Fog.state(api.clock())
	local bell = Loot.nearestBell(x, z, function(bx, bz)
		return not s or FogLogic.outside(s, bx, bz) < -12
	end)
	if bell and R.MAP == 2 then -- trụ của rừng có cái nằm trên lưng rễ, dưới lòng chảo: đứng đúng tầng của nó
		return ground(bell.x + 7, bell.z, bell.y + 8)
	elseif bell then -- cạnh trụ, ngoài bệ đá
		local at = Dat.gan(bell.x, bell.z, nil, 14, 60)
		if at then
			return CFrame.lookAt(at, Vector3.new(bell.x, at.Y, bell.z))
		end
	end
	return s and outdoor(s) or startCF(1)
end

-- chỗ trong trại nghỉ, đo theo sân boss (R.CAMP), chân chạm mặt đất
local function campCF(at, yaw: number): CFrame
	local p = workspace.SanDau.TamSan.CFrame * CFrame.new(at.x, 0, at.z)
	return ground(p.X, p.Z, p.Y + 12) * p.Rotation * CFrame.Angles(0, math.rad(yaw), 0)
end

local function campSpawn(i: number): CFrame
	local n = R.CAMP.NGUOI
	return campCF({ x = n.x + ((i - 1) % 3 - 1) * 4, z = n.z + (i - 1) // 3 * 4 }, 0)
end

-- dọn những gì chỉ có ban ngày
local function endDay()
	Fog.stop()
	extras("stop")
	Mobs.clear()
end

-- map nạp dần quanh người: xin trước chỗ sắp tới, không đợi
local function preload(at: Vector3)
	for _, p in Players:GetPlayers() do
		task.spawn(function()
			pcall(p.RequestStreamAroundAsync, p, at, 8)
		end)
	end
end

-- dọn mọi thứ của chặng trước, mode: "lobby" | "camp" | nil (ngày thường)
local function rest(mode: string?)
	endDay()
	table.clear(respawn)
	Fight.mobs = mode and Sanh or Mobs
	Sanh.setMode(mode)
	Fight.roam()
end

function Run.toLobby()
	Run.day, Run.bac, Fight.bac = 1, 0, 0
	table.clear(nights)
	rest("lobby")
	Loot.clear()
	Sanh.undress()
	Fight.setCharge(100) -- ở sảnh cho thử chiêu cuối với người rơm, dùng xong lại đầy (Fight.topUp)
	setStage("lobby")
	preload(Sanh.spawnCF(1).Position)
	for i, m in team() do
		Fight.revive(m.player, Sanh.spawnCF(i))
	end
end

-- Dựng trận, dựng ngày nặng tới cả trăm mili giây: chia ra nhiều nhịp cho khỏi khựng. Trong lúc đó Run.step đứng chờ, chặng cũ giữ nguyên.
-- Gọi thẳng Run.startMatch (bài test, bảng thử) thì vẫn làm xong ngay trong một nhịp
Run.loading = false
local NHIP = 0.008 -- mỗi nhịp làm nhiều nhất chừng này giây rồi nhường
local busy = 0
local function breathe()
	if Run.loading and os.clock() - busy > NHIP then
		task.wait()
		busy = os.clock()
	end
end
local function load(work: () -> ())
	Run.loading = true
	task.spawn(function()
		local ok, err = pcall(work)
		Run.loading = false
		if not ok then
			error(err, 0)
		end
	end)
end

-- map chưa đặt mốc chuông lớn: ngày 1 tự đặt một cái ở chỗ trống ngoài trời, gần giữa vòng sáng thứ nhất. Cả trận một chỗ
local bellMark: Part?
local function ownBell(n: number)
	if n > 1 then
		return
	end
	if bellMark then
		bellMark:Destroy()
		bellMark = nil
	end
	if Run.forceSeed and not EXTRA.CoQuan.force then
		return -- place test: bài nào cần thì tự đặt
	end
	for _, x in CollectionService:GetTagged(CQ.THE.ChuongLon) do
		if x:IsDescendantOf(workspace) then
			return
		end
	end
	local c = Run.plan.rings[1]
	local at = outdoor({ x = c.x, z = c.z, r = c.r }, 16)
	if at then
		local mark = Instance.new("Part")
		local mid = moc.TamBanDo.Position
		mark.Name, mark.Anchored, mark.Size = "MocChuongLon", true, Vector3.new(9, 11, 3)
		mark.CFrame = CFrame.lookAt(at.Position, Vector3.new(mid.X, at.Y, mid.Z + 0.1)) * CFrame.new(0, 5.5, 0)
		CollectionService:AddTag(mark, CQ.THE.ChuongLon)
		mark.Parent, bellMark = workspace.DiaDiem, mark
	end
end

local function startDay(n: number)
	local seed = R.daySeed(Run.seed, n)
	Run.day, Run.site = n, Run.sites[n]
	moveArena(Run.site)
	setGate(true)
	Run.startAt = api.clock()
	Nuoc.ngay(n, Run.ngan, Run.startAt)
	rest(nil)
	breathe()
	Loot.start(seed, moc, n)
	breathe()
	Mobs.start(seed, moc, Fight.count(), n, Run.bac)
	local mid = moc.TamBanDo.Position
	local plan = FogLogic.plan(seed, { x = mid.X, z = mid.Z }, { x = Run.site.Position.X, z = Run.site.Position.Z })
	Run.plan = DoKho.fog(Run.ngan and Ngan.plan(plan, ChonTran.map()) or plan, Run.bac)
	Fog.start(Run.plan, Run.startAt)
	if EXTRA.DiaDiem then
		breathe()
		EXTRA.DiaDiem.start(seed, n, Fight.count())
		breathe()
	end
	if EXTRA.SuKien and (not Run.forceSeed or EXTRA.SuKien.force) then -- place test: bài nào cần sự kiện thì tự ép, bài khác khỏi bị chen ngang
		EXTRA.SuKien.start(Run.seed, n, Fight.count(), Run.plan, Run.bac) -- seed của TRẬN: cả trận chỉ có một sự kiện, Sương Đặc bậc cao thì mỗi ngày một
	end
	if EXTRA.DiChuyenMap then
		EXTRA.DiChuyenMap.start()
	end
	if EXTRA.CoQuan then
		breathe()
		ownBell(n)
		EXTRA.CoQuan.start(n)
		altar()
	end
	setStage("day")
	preload(startCF(1).Position)
	for i, m in team() do
		Fight.revive(m.player, startCF(i))
	end
end

-- trận mới, vào thẳng ngày 1
function Run.startMatch(seed: number?)
	Run.seed = seed or math.floor(api.rand() * 1e6)
	Run.beganAt = api.clock()
	Run.bac = Sanh.lock(Run.forceKho)
	Fight.bac = Run.bac
	Run.ngan = ChonTran.lock()
	Loot.dom, Loot.ruong = Run.ngan and Ngan.DOM or 1, Run.ngan and Ngan.RUONG or 0
	Loot.dom *= Nuoc.tran(Run.seed, Run.forceSeed ~= nil)
	Fight.setCharge(0)
	table.clear(nights)
	VaoLai.moi()
	-- cả trận một bố cục, 3 ngày 3 sân khác nhau
	if Run.loading then
		endDay() -- mốc cũ sắp bị dọn, đừng để thứ gì của ngày trước còn chạy
	end
	moc = BoCuc.build(Run.seed, breathe) or moc
	breathe()
	for d, s in BoCuc.plan.sanBoss do
		Run.sites[d] = moc["SanBoss" .. s.i]
	end
	startDay(1)
end

local function toCamp()
	Run.day, Run.site = R.CAMP_DAY, Run.sites[R.CAMP_DAY]
	moveArena(Run.site)
	setGate(false)
	Nuoc.doi("rut")
	rest("camp")
	Loot.camp(R.daySeed(Run.seed, Run.day), Run.day, campCF(R.CAMP.TRU, R.CAMP.TRU.yaw), campCF(R.CAMP.XE, R.CAMP.XE.yaw))
	altar()
	nextAt = api.clock() + R.CAMP_SECS
	setStage("camp", { nextAt = nextAt })
	preload(Run.site.Position)
	for i, m in team() do
		Fight.revive(m.player, campSpawn(i))
	end
end

function Run.toNight()
	if Run.stage == "day" or Run.stage == "camp" then
		Fight.dusk()
		preload(Run.site.Position)
		setStage("dusk")
	end
end

-- hết bình minh: ngày kế, hoặc trại nghỉ
local function nextDay()
	if Run.day + 1 == R.CAMP_DAY then
		toCamp()
	else
		startDay(Run.day + 1)
	end
end

local function night()
	endDay()
	table.clear(respawn)
	Fight.mobs = Mobs
	Sanh.setMode(nil)
	setGate(false)
	Nuoc.dem(Run.day, Run.ngan)
	Run.te = EXTRA.CoQuan ~= nil and EXTRA.CoQuan.te
	setStage("night", { te = Run.te or nil })
	local khai = Run.ngan and ChonTran.map()
	Run.boss = khai and Ngan.pick(Run.seed, khai, Run.forceBoss) or Night.pick(Run.day, Run.seed, Run.forceBoss or workspace:GetAttribute("TrumCuoi"), workspace:GetAttribute("MapSo"))
	Fight.start(khai and khai.hp[Run.boss] or Night[Run.day].hp, Run.boss, Run.te)
end

local function result(won: boolean)
	local rows, now = {}, api.clock()
	local function thuong(uid: number)
		local dem = nights[uid] or 0
		if Run.ngan then
			return Ngan.award(Run.seed, uid, won and dem > 0 and ChonTran.du(uid, now - Run.beganAt), Run.bac, Run.te)
		end
		return K.award(Run.seed, uid, dem, Run.bac, won and Run.te and CQ.TE.kinh or 0)
	end
	for _, p in Players:GetPlayers() do
		local s, a = Loot.summary(p), thuong(p.UserId)
		a.trum = won and not Run.ngan -- trận ngắn không tính là hạ trùm cuối: không mở bậc Sương Đặc
		Kho.award(p, a)
		table.insert(rows, { name = p.DisplayName, userId = p.UserId, level = s.level, kills = s.kills, xu = a.xu, kinh = a.kinh })
	end
	VaoLai.cat(thuong) -- người đang rớt mạng: cất lại, vào lại thì nhận
	nextAt = now + R.RESULT_SECS
	preload(Sanh.spawnCF(1).Position) -- lát nữa về sảnh
	setStage("result", { won = won, night = won and Run.day or Run.day - 1, secs = math.floor(now - Run.beganAt), rows = rows, nextAt = nextAt })
end

local function finish(how: string)
	if Run.stage ~= "night" then
		return
	end
	if how ~= "won" then
		result(false)
		return
	end
	for _, p in Players:GetPlayers() do
		nights[p.UserId] = (nights[p.UserId] or 0) + 1
	end
	if Run.ngan or Run.day >= #Night then
		result(true)
		return
	end
	workspace:SetAttribute("CoBoss", false) -- boss chết rồi: cho mở bảng chọn thưởng
	nextAt = api.clock() + R.DAWN_SECS
	setStage("dawn", { boss = Run.boss, nextAt = nextAt })
	if Run.day == 1 then
		Nuoc.doi("lui") -- cạn dần cho kịp đầu ngày 2
	end
	Loot.nightWon(Run.day, Run.te)
end

-- người chết ban ngày, hoặc mất nhân vật ở sảnh / trại
local function wakeUp(now: number)
	for p, r in respawn do
		if now >= r.at and Fight.hasBody(p) then -- mất nhân vật thì chờ nạp xong
			respawn[p] = nil
			local cf = Run.stage == "lobby" and Sanh.spawnCF(1) or Run.stage == "camp" and campSpawn(1) or wakeCF(r.x, r.z)
			Fight.revive(p, cf)
			Fight.to(p, "run", { stage = "wake" })
		end
	end
end

local function again()
	if Run.skipLobby then
		Run.startMatch()
	else
		Run.toLobby()
	end
end

-- xóa trận: không còn ai, hoặc trận đang giữ cho người khác
local function xoa(now: number)
	endDay()
	Loot.clear()
	Sanh.setMode(nil)
	table.clear(nights)
	Run.stage, Run.day, stageAt = "wait", 1, now
end

-- VaoLai: trận vừa đứng yên (cả đội vắng), dời mọi mốc giờ. vang(stageAt) = đứng yên mấy giây. Trả về số giây đó
function Run.doi(vang: (number) -> number): number
	local dt = vang(stageAt)
	Run.startAt += dt
	Run.beganAt += dt
	stageAt += dt
	nextAt += dt
	if lastMsg and lastMsg.nextAt then
		lastMsg.nextAt += dt
	end
	if Run.stage == "day" then
		Fog.start(Run.plan, Run.startAt)
	end
	Nuoc.dich(dt)
	return dt
end

function Run.step(dt: number)
	if Run.loading then
		return
	end
	local now = api.clock()
	local list = team()
	if #list == 0 then
		if VaoLai.giu(now) then
			return -- cả đội rớt mạng: trận đứng yên chờ họ
		end
		-- cả đội đang nạp lại nhân vật ở chặng có giờ: chờ có người rồi mới đi tiếp
		if #Players:GetPlayers() > 0 and Run.stage ~= "wait" and not Fight.idle() then
			return -- vẫn còn người, chỉ là đang nạp lại nhân vật: đừng xóa trận
		end
		stageAt = now -- phòng chờ tính giờ từ lúc có người
		if Run.stage ~= "wait" then
			xoa(now)
		end
		return
	end
	if Run.stage == "wait" then
		if not Run.skipLobby then
			Run.toLobby()
		elseif now - stageAt > (Run.forceSeed and 1.5 or #list >= 3 and 1 or R.GATHER) then
			load(function()
				Run.startMatch(Run.forceSeed)
			end)
		end
	elseif Run.stage == "lobby" then
		wakeUp(now)
		if now >= gateAt then
			gateAt = now + 0.2
			Fight.topUp()
			local till = Sanh.gate(now, Fight.count())
			if till and now >= till then
				load(function()
					Run.startMatch(Run.forceSeed)
				end)
			end
		end
	elseif Run.stage == "camp" then
		wakeUp(now)
		if now >= nextAt or Sanh.allReady() then
			Run.toNight()
		end
	elseif Run.stage == "dawn" then
		if now >= nextAt then
			load(nextDay)
		end
	elseif Run.stage == "day" then
		Fog.step(now, dt)
		Mobs.step(now, dt)
		Loot.step(now, dt)
		Nuoc.step(now)
		wakeUp(now)
		if now - Run.startAt >= Run.plan.day[#Run.plan.day].at then
			Run.toNight()
		else
			extras("step", now, dt) -- để cuối: lỗi ở đây cũng không chặn được trời tối
		end
	elseif Run.stage == "dusk" then
		if now - stageAt >= DUSK then
			night()
		end
	elseif Run.stage == "result" then
		if now >= nextAt then
			load(again)
		end
	end
end

function Run.init(fight)
	Fight = fight
	moc = workspace.BanDo.Moc
	workspace.BanDo:SetAttribute("Tam", moc.TamBanDo.Position) -- client đọc chỗ này: mốc ở xa thì máy khách không có
	for _, name in { "SanDau", "Sanh" } do -- ở xa thì máy khách khỏi giữ, sắp dời người tới thì preload
		local m = workspace:FindFirstChild(name)
		if m and m:IsA("Model") then
			m.ModelStreamingMode = Enum.ModelStreamingMode.Nonatomic
		end
	end
	findGate()
	Fight.auto, Fight.mobs = false, Mobs
	Fight.onEnd = finish
	VaoLai.init(Fight, Run)
	Fight.onJoin = function(p)
		if VaoLai.vao(p) then
			xoa(api.clock())
		end
		Loot.join(p)
		Sanh.join(p)
		VaoLai.nhan(p)
		ChonTran.join(p)
		if Run.stage == "day" then
			Mobs.setTeam(Fight.count())
		end
		if lastMsg and Run.stage ~= "wait" then
			Fight.to(p, "run", lastMsg)
		end
	end
	Fight.onLeave = function(p)
		respawn[p] = nil
		extras("leave", p)
		Loot.leave(p)
		Sanh.leave(p)
		if Run.stage == "day" then
			Mobs.setTeam(Fight.count())
		end
	end
	Fight.onSwap = Loot.nextWeapon
	Fight.inFog = inFog
	Loot.onBell = Fight.clearDowns
	Fight.onDeath = function(p, pos)
		if Run.stage == "day" then
			if pos ~= pos then -- NaN
				pos = moc.TamBanDo.Position
			end
			respawn[p] = { at = Fight.clock() + R.RESPAWN, x = pos.X, z = pos.Z }
			local bag = bagAt(pos)
			Loot.died(p, bag.X, bag.Y, bag.Z)
		elseif Run.stage == "lobby" or Run.stage == "camp" then
			respawn[p] = { at = Fight.clock() + CALM, x = 0, z = 0 }
		end
	end
	Fight.onDev = function(_, what)
		if what == "toboss" then
			if Run.stage == "lobby" then
				Run.startMatch()
			elseif Run.stage == "dawn" then
				nextDay()
			end
			Run.toNight()
		elseif Run.stage ~= "wait" and api.clock() - stageAt > 2 then
			again()
		end
	end
	Fight.spawnAt = function(p)
		if Run.stage == "night" or Run.stage == "dawn" or Run.stage == "result" then
			return nil
		elseif Run.stage == "lobby" or Run.stage == "wait" and not Run.skipLobby then
			return Sanh.spawnCF(math.max(1, #team()))
		elseif Run.stage == "camp" then
			return campSpawn(math.max(1, #team()))
		elseif Run.stage == "day" then
			local cu, x, z = VaoLai.choCu(p)
			if x then -- vừa vào lại: chỗ an toàn gần nơi đã rời đi, đúng tầng
				return cu and not Nuoc.sau(cu.Y - 3) and cu or wakeCF(x, z)
			end
			local mates, mate = team(), nil
			for _, m in mates do
				if m.player ~= p and not m.dead then
					mate = m
					break
				end
			end
			if api.clock() - Run.startAt < 15 then
				return startCF(math.max(1, #mates)) -- mới vào trận: đứng cùng chỗ xuất phát
			end
			return mate and wakeCF(mate.x, mate.z) or wakeCF(moc.TamBanDo.Position.X, moc.TamBanDo.Position.Z)
		end
		return startCF(1)
	end
	Mobs.onDead = Loot.mobDead
	Mobs.onGay = Loot.gay
	Mobs.onHit = function(d)
		Fight.toAll("mobHit", d)
	end
	Mobs.onBay = function(p, secs)
		Fight.cham(p, api.clock() + secs)
	end
	Mobs.onDay = require(script.Parent.ChongHack).day
	fight.onKeo = Mobs.dayRa
	Mobs.onDoc = function(p)
		Loot.say(p, "TB_PHI_TIEU")
	end
	Mobs.onTo = function(p)
		Loot.say(p, "TB_TO_HONG")
	end
	-- remote phải có đủ trước khi client vào
	Fight.beforePlayers = function(net)
		api = Fight.api(net)
		Fog.init(api)
		Mobs.init(api)
		Loot.init(api)
		Nuoc.init(api)
		extras("init", api)
		Sanh.init(api)
		ChonTran.init(api, Run)
		-- sàn tàng hình dưới sảnh thì máy nào cũng giữ: về sảnh mà hình chưa tới kịp vẫn có chỗ đứng
		local floor, foot = Instance.new("Model"), Instance.new("Part")
		floor.Name, floor.ModelStreamingMode = "NenSanh", Enum.ModelStreamingMode.Persistent
		foot.Name, foot.Anchored, foot.Transparency, foot.CastShadow, foot.Size = "Nen", true, 1, false, Vector3.new(130, 4, 130)
		foot.Position = Sanh.spawnCF(1).Position - Vector3.new(0, 2.15, 0)
		foot.Parent = floor
		floor.Parent = workspace
		stageAt = api.clock()
	end
end

return Run
