-- Autotest đồ riêng và kiểu trời của Map 1, Map 2. Không cần máy khách tự đánh. Đồ riêng Map 3: chayMap3V.
-- Chạy: tools\autotest.ps1 -Phan chayDoRieng -TimeoutSec 150 (place thử là Map 1; món của Map 2 thì đưa thẳng vào tay)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local VK = require(Shared.Weapons)
local Do = require(Shared.DoDungLogic)
local Troi = require(Shared.TroiKieu)
local C = require(Shared.CombatConfig)
local K = require(Shared.LootLogic)

return function(t)
	local check, until_, Fight, Run, Mobs, Loot, p = t.check, t.until_, t.Fight, t.Run, t.Mobs, t.Loot, t.p
	local Nuoc, Fog, ChongHack, DoDung = require(script.Parent.Nuoc), require(script.Parent.Fog), require(script.Parent.ChongHack), require(script.Parent.DoDung)
	local function me() return (Fight.debug())[p] end
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 30), Run.stage)
	task.wait(1)
	Run.startAt = Fight.clock() + 9e4
	Fog.stop()
	local tam = Run.site.Position
	pcall(p.RequestStreamAroundAsync, p, tam, 4)
	Fight.revive(p, CFrame.new(tam + Vector3.new(0, 0.5, 0)))
	Fight.refill(p)
	task.wait(0.6)
	for _, m in table.clone(Mobs.list()) do Mobs.remove(m) end
	local function at() return me().root.Position end
	local s = Loot.state(p)
	local function cam(id, luat)
		s.weapons[1], s.equip, s.luat = { id = id, tier = 1 }, 1, luat
		Loot.changed(p)
		until_(function() return me().f.mods.weapon == id and me().f.mods.luat == luat end, 2)
		task.wait(0.2)
	end
	-- ===== hình =====
	for _, id in { "KhienGuom", "RiuDoi" } do
		cam(id)
		local w = p.Character:FindFirstChild("VuKhi")
		check("cầm " .. id .. ": đúng hình trên tay", w and w:GetAttribute("Ten") == id and w:FindFirstChild(id == "KhienGuom" and "Khien" or "Luoi0") ~= nil)
	end
	check("có hình rìu bay", ReplicatedStorage.DoHoa.VuKhiMap12:FindFirstChild("RiuBay") ~= nil)
	-- ===== Rìu Đôi: ném xa =====
	local function dat(kind, xa)
		local m = Mobs.spawn(kind, tam.X, tam.Y, tam.Z - xa, { quiet = true })
		m.x, m.z, m.state, m.untilT = tam.X, tam.Z - xa, "stagger", Fight.clock() + 9
		return m
	end
	local L = require(Shared.CombatLogic)
	local function vung(id, kind, xa) -- server tự ra đòn, Fight tự chấm lúc hitAt
		cam(id)
		me().root.CFrame = CFrame.lookAt(tam + Vector3.new(0, 3.2, 0), tam + Vector3.new(0, 3.2, -20))
		task.wait(0.3)
		local m = dat("LinhDaoNgu", xa)
		local hp = m.hp
		Fight.refill(p)
		local f = me().f
		f.stunUntil = 0
		local a, why = L.start(f, kind, Fight.clock())
		if a then a.look = nil end
		task.wait(1.1)
		local d = hp - math.max(0, m.hp)
		Mobs.remove(m)
		return d, why
	end
	local gan, xa, khac, nhe = vung("RiuDoi", "heavy", 7), vung("RiuDoi", "heavy", 17), vung("KiemBan", "heavy", 17), vung("RiuDoi", "light", 17)
	check("rìu đôi: đòn nặng trúng con cách 17 stud, đòn nhẹ và vũ khí khác thì không", gan > 0 and xa > 0 and khac == 0 and nhe == 0, ("gần %d, xa %d, kiếm bản %d, nhẹ %d"):format(gan, xa, khac, nhe))
	-- có tường chắn thì không trúng
	local tuong = Instance.new("Part")
	tuong.Name, tuong.Anchored, tuong.Size, tuong.Position, tuong.Parent = "TuongThu", true, Vector3.new(30, 24, 2), tam + Vector3.new(0, 6, -9), workspace.BanDo.Hinh
	task.wait(0.3)
	local sau = vung("RiuDoi", "heavy", 17)
	tuong:Destroy()
	check("rìu đôi: không ném xuyên tường", sau == 0, sau)
	-- ===== Khiên Gươm =====
	cam("KhienGuom")
	Fight.refill(p)
	local f = me().f
	f.invulnUntil = 0
	L.guardDown(f, Fight.clock() - 1)
	local api = Fight.api(Instance.new("Folder"))
	local ke = dat("LinhDaoNgu", 5)
	local kq = L.takeHit(f, 30, Fight.clock(), true)
	L.guardUp(f, Fight.clock())
	f.guardEnd = 0
	local a = L.start(f, "light", Fight.clock() + 0.02)
	check("khiên gươm: server cho đâm trả mạnh hơn", kq == "block" and a and a.tra == true and a.damage > VK.KhienGuom.LIGHT[1].damage * 1.3, a and a.damage)
	Mobs.remove(ke)
	-- ===== Tù Và, Pháo Tép =====
	task.wait(0.8)
	s.dung = {}
	Loot.use(p, "tuva", 1)
	check("túi nhận Tù Và", Do.count(s, "tuva") == 1)
	local linh = {}
	for i = 1, 4 do
		local g = i * math.pi / 2
		local m = Mobs.spawn("LinhDaoNgu", tam.X + math.cos(g) * 70, tam.Y, tam.Z + math.sin(g) * 70, { quiet = true })
		if m then m.state, m.rieng = "idle", nil table.insert(linh, m) end
	end
	local xaNhat = Mobs.spawn("LinhDaoNgu", tam.X + 130, tam.Y, tam.Z, { quiet = true })
	if xaNhat then xaNhat.state, xaNhat.rieng = "idle", nil end
	DoDung.thu(p, "tuva")
	local den = 0
	for _, m in linh do if m.goX and (m.goX - at().X) ^ 2 + (m.goZ - at().Z) ^ 2 < 12 ^ 2 then den += 1 end end
	check("Tù Và: lính đang rảnh quanh đó kéo tới chỗ mình, con ở xa thì không", #linh == 4 and den == 4 and (not xaNhat or xaNhat.goX == nil) and Do.count(s, "tuva") == 0, den .. " con")
	for _, m in table.clone(Mobs.list()) do Mobs.remove(m) end
	Loot.use(p, "phaotep", 2)
	local cho, nguoi = Mobs.spawn("ChoTro", tam.X + 3, tam.Y, tam.Z - 28, { quiet = true }), Mobs.spawn("LinhDaoNgu", tam.X - 3, tam.Y, tam.Z - 28, { quiet = true })
	task.wait(0.8)
	DoDung.thu(p, "phaotep", 0)
	local giat = until_(function() return cho.state == "stagger" end, 2)
	local con = cho.untilT - Fight.clock()
	check("Pháo Tép: thú giật mình đứng im, người thì không", giat and con > 1 and con < 2 and nguoi.state ~= "stagger" and Do.count(s, "phaotep") == 1, ("%.1f giây, người: %s"):format(con, nguoi.state))
	for _, m in table.clone(Mobs.list()) do Mobs.remove(m) end
	-- ===== vào lại trận =====
	cam("RiuDoi", "rangsoi")
	Fight.leave(p)
	task.wait(1)
	Fight.enter(p)
	local lai = until_(function() return me() ~= nil and me().ready and Loot.state(p) ~= nil end, 10)
	task.wait(1)
	local s2 = Loot.state(p)
	check("rớt mạng vào lại: còn vũ khí, bùa, đồ dùng", lai and s2.weapons[1].id == "RiuDoi" and s2.luat == "rangsoi" and Do.count(s2, "phaotep") == 1)
	-- ===== kiểu trời =====
	check("trận thử ghim seed thì trời như cũ", workspace:GetAttribute("TroiKieu") == nil, workspace:GetAttribute("TroiKieu"))
	Nuoc.tran(4242, false)
	local kieu = workspace:GetAttribute("TroiKieu")
	check("trận thật: server đặt đúng một trong ba kiểu trời của map", table.find(Troi.ORDER[1], kieu) ~= nil and kieu == Troi.pick(1, 4242) and workspace:GetAttribute("DamKieu") == nil, kieu)
	check("đang chạy bằng bảng đồ của Map 1", K.MAP == 1)
end
