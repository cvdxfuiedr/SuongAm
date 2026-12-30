-- Autotest trận ngắn, vào lại, đo người chơi trên Map 2 thật (hai tầng, đất Terrain). Chạy: tools\autotest.ps1 -Phan chayMap2N -TimeoutSec 400
-- Cần art hoặc tmp/m2 có Map2_*.rbxm như chayMap2A
local Shared = game:GetService("ReplicatedStorage").Shared
local T = require(Shared.TranNganLogic)
local B = require(Shared.BossConfig)
local R = require(Shared.RunConfig)
local Nen = require(Shared.Nen)
local FogLogic = require(Shared.FogLogic)
local Fog = require(script.Parent.Fog)
local DoLuong = require(script.Parent.DoLuong)
local ChonTran = require(script.Parent.ChonTran)

return function(t)
	local check, until_, Fight, Run, p = t.check, t.until_, t.Fight, t.Run, t.p
	local log = {}
	DoLuong.gui.suKien = function(_, ten, so, o) table.insert(log, ("%s|%s|%s"):format(ten, o[1], o[2])) end
	local function me() return (Fight.debug())[p] end
	local function boss() local _, b = Fight.debug() return b end
	local function stage(s, secs) return until_(function() return Run.stage == s end, secs) end
	check("vào ngày trên Map 2", stage("day", 90) and R.MAP == 2, Run.stage)

	-- ===== trận ngắn =====
	workspace:SetAttribute(T.CO, true)
	Run.forceBoss = nil
	Run.startMatch(7)
	check("trận ngắn: sương đúng cỡ Map 2", stage("day", 30) and Run.ngan and Run.plan.ngan and Run.plan.map.half == 1800 and Run.plan.rings[1].r == R.R0 and Run.plan.rings[2].r == R.R1, Run.plan and Run.plan.rings[1].r)
	check("không khai tên thì lấy số map", ChonTran.map().ten == "Map 2", ChonTran.map().ten)

	-- ===== vào lại =====
	Fight.inCombat = function() return false end -- không tính lần rời lúc nguy hiểm, đang đo chỗ đứng
	local ray, over = RaycastParams.new(), OverlapParams.new()
	ray.FilterType, ray.RespectCanCollide, ray.FilterDescendantsInstances = Enum.RaycastFilterType.Include, true, Nen.list()
	over.FilterType, over.RespectCanCollide, over.FilterDescendantsInstances = Enum.RaycastFilterType.Include, true, Nen.list()
	local function dat(x: number, y: number, z: number, xuong: number): number?
		local h = workspace:Raycast(Vector3.new(x, y, z), Vector3.new(0, -xuong, 0), ray)
		if h and h.Normal.Y >= 0.7 and #workspace:GetPartBoundsInBox(CFrame.new(x, h.Position.Y + 4, z), Vector3.new(2.5, 5, 2.5), over) == 0 and not workspace:Raycast(h.Position + Vector3.yAxis * 0.5, Vector3.yAxis * 6, ray) then
			return h.Position.Y
		end
		return nil
	end
	local function thu(x: number, y: number, z: number): (boolean, string)
		pcall(p.RequestStreamAroundAsync, p, Vector3.new(x, y, z), 4)
		me().f.invulnUntil = math.huge
		p.Character:PivotTo(CFrame.new(x, y + 3.2, z))
		task.wait(0.5)
		local truoc = p.Character.PrimaryPart.Position
		if math.abs(truoc.Y - 3 - y) > 4 then
			return false, ("chưa đứng yên ở chỗ thử: %d %d %d thành %d"):format(x, y, z, truoc.Y)
		end
		Fight.leave(p)
		task.wait(0.3)
		Fight.enter(p)
		until_(function() return me() ~= nil and me().ready and p.Character and p.Character.PrimaryPart ~= nil end, 10)
		task.wait(0.8)
		local q = p.Character.PrimaryPart.Position
		local s = Fog.state(Fight.clock())
		local ok = math.abs(q.Y - truoc.Y) < 14 and dat(q.X, q.Y, q.Z, 7) ~= nil and (not s or FogLogic.outside(s, q.X, q.Z) < 0)
		return ok, ("(%d, %d, %d) về (%d, %d, %d)"):format(x, y, z, q.X, q.Y - 3, q.Z)
	end
	local function loat(ten: string, cho, it: number)
		local xau = {}
		for _, c in cho do
			local ok, d = thu(c[1], c[2], c[3])
			if not ok then table.insert(xau, d) end
		end
		check(("%s: %d chỗ"):format(ten, #cho), #xau == 0 and #cho >= it, table.concat(xau, "; "))
	end
	local tru = {}
	for _, m in workspace.BanDo.Moc:GetChildren() do
		if m.Name:match("^TruChuong") then
			for i = 0, 7 do
				local x, z = m.Position.X + math.cos(i * math.pi / 4) * 14, m.Position.Z + math.sin(i * math.pi / 4) * 14
				local y = dat(x, m.Position.Y + 5, z, 12)
				if y then table.insert(tru, { x, y, z }) break end
			end
		end
	end
	loat("rời gần trụ chuông: về đúng tầng, đứng trên đất, trong vòng sáng", tru, 8)
	local duoi, tren = {}, {} -- cùng x, z: một tầng ở sàn rừng, một tầng trên lưng rễ
	for x = -1300, 1300, 50 do
		for z = -1300, 1300, 50 do
			local y1, y2 = dat(x, 26, z, 34), dat(x, 50, z, 14)
			if y1 and y2 and y2 - y1 > 20 and #duoi < 200 then
				table.insert(duoi, { x, y1, z })
				table.insert(tren, { x, y2, z })
			end
		end
	end
	local function vai(list) -- chừng 6 chỗ rải đều
		local out = {}
		for i = 1, #list, math.max(1, #list // 6) do table.insert(out, list[i]) end
		return out
	end
	print("[AUTOTEST] GHI | chỗ có hai tầng chồng nhau: " .. #duoi)
	loat("rời ở sàn rừng, ngay dưới lưng rễ", vai(duoi), 4)
	loat("rời ở trên lưng rễ", vai(tren), 4)

	-- ===== trùm, đo =====
	Run.toNight()
	until_(function() return Run.stage == "night" and boss() ~= nil end, 15)
	local k = ChonTran.map()
	check("trùm theo danh sách của map, đúng máu", k.hp[Run.boss] ~= nil and math.abs(boss().maxHp - B.get(Run.boss).HP * k.hp[Run.boss] * B.get(Run.boss).HP_MULT[1]) < 2, Run.boss)
	until_(function() return me() ~= nil and me().ready end, 5)
	task.wait(0.5)
	local b = boss()
	if b.cfg.PAIR then b.own, b.clones[1].own, b.clones[1].fallen = 5, 0, true end
	Fight.strikeFoe(p, { foe = { boss = true, ref = b, x = 0, y = 0, z = 0 }, damage = 1e7, poise = 0, kind = "light" }, Fight.clock())
	check("thắng sau một đêm", stage("result", 10), Run.stage)
	check("sự kiện đo kèm tên map", table.find(log, "KetTran|Tran ngan - Map 2|Thang") ~= nil, table.concat(log, " ; "))
end
