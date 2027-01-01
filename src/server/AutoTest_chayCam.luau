-- Autotest hình trên tay: cầm, vung, ném các món riêng của Map 1, 2, 3. Phần "server" chạy được lúc máy khóa màn hình, phần "màn hình" thì không.
-- Chạy: tools\autotest.ps1 -Phan chayCam -TimeoutSec 200 -Chup (ảnh ra tmp\chupchayCam). Tay mắt phía máy khách: tools/Autotest_chayCam.client.luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Do = require(ReplicatedStorage.Shared.DoDungLogic)

return function(t)
	local check, until_, ask, Fight, Run, Mobs, Loot, p = t.check, t.until_, t.ask, t.Fight, t.Run, t.Mobs, t.Loot, t.p
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "ThuCam", ReplicatedStorage
	local Fog = require(script.Parent.Fog)
	local function me() return (Fight.debug())[p] end
	local function hoi(...)
		local ok, r = pcall(rf.InvokeClient, rf, p, ...)
		return ok and r or { loi = tostring(r) }
	end
	local function chup(ten) print("[AUTOTEST] CHUP " .. ten) task.wait(1.2) end
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 30), Run.stage)
	task.wait(1)
	Run.startAt = Fight.clock() + 9e4
	Fog.stop()
	local tam = Run.site.Position
	pcall(p.RequestStreamAroundAsync, p, tam, 4)
	Fight.revive(p, CFrame.new(tam + Vector3.new(0, 0.5, 0)))
	Fight.refill(p)
	task.wait(1)
	for _, m in table.clone(Mobs.list()) do Mobs.remove(m) end
	local s = Loot.state(p)
	local function cam(id)
		s.weapons[1], s.equip = { id = id, tier = 1 }, 1
		Loot.changed(p)
		until_(function() return me().f.mods.weapon == id end, 2)
		task.wait(0.6)
		return p.Character:FindFirstChild("VuKhi")
	end
	local HAI = { KhienGuom = "Khien", RiuDoi = "Riu2" }
	-- lệch giữa chỗ khối cầm đang ở và chỗ đáng lẽ phải ở
	local TAY = CFrame.new(0, -0.15, 0) * CFrame.Angles(math.rad(-90), 0, 0)
	local function lech(tay, khoi)
		local h = p.Character:FindFirstChild(tay)
		return h and khoi and ((h.CFrame * TAY).Position - khoi.Position).Magnitude or 99
	end
	for id, mon in HAI do
		local w = cam(id)
		local trai = w and w:FindFirstChild("CamTrai", true)
		check(id .. ": món thứ hai nằm trong tay trái, món chính trong tay phải", w and lech("LeftHand", trai) < 0.1 and lech("RightHand", w.Cam) < 0.1, ("trái lệch %.2f, phải lệch %.2f"):format(lech("LeftHand", trai), lech("RightHand", w and w:FindFirstChild("Cam"))))
		local roi, dem = 0, 0
		for _, x in w[mon]:GetDescendants() do
			if x:IsA("BasePart") then
				dem += 1
				if x.AssemblyRootPart ~= p.Character.HumanoidRootPart.AssemblyRootPart then roi += 1 end
			end
		end
		check(id .. ": không khối nào rời khỏi người", dem > 5 and roi == 0, ("%d khối, rời %d"):format(dem, roi))
	end
	-- Roblox thay bàn tay lúc ngoại hình tải xong
	local w = cam("KhienGuom")
	local cu = p.Character.LeftHand
	local moi = cu:Clone()
	for _, x in moi:GetChildren() do if x:IsA("Weld") or x:IsA("WeldConstraint") then x:Destroy() end end
	cu.Name = "TayCu"
	moi.Parent = p.Character
	task.wait(0.3)
	check("bàn tay trái bị thay thì khiên theo bàn tay mới", w.Khien.CamTrai.HanTay.Part0 == moi)
	moi:Destroy()
	cu.Name = "LeftHand"
	w.Khien.CamTrai.HanTay.Part0 = cu
	-- ===== màn hình =====
	for _, id in { "KhienGuom", "RiuDoi", "BuaXich" } do
		cam(id)
		me().root.CFrame = CFrame.lookAt(tam + Vector3.new(0, 3.2, 0), tam + Vector3.new(0, 3.2, -20))
		task.wait(0.5)
		local yen = hoi("do", 0.8)
		check(id .. ": đứng yên không chìm đất", (yen.khung or 0) > 5 and yen.thap > -0.15, ("thấp nhất %.2f, %d khung hình"):format(yen.thap or 0, yen.khung or 0))
		chup(id .. "-cam")
		for _, don in { { "nhẹ", 0.03 }, { "nặng", 0.6 } } do
			Fight.refill(p)
			local kq
			task.spawn(function() kq = hoi("do", 1.6) end)
			task.wait(0.1)
			ask("tap", "Danh", don[2])
			until_(function() return kq ~= nil end, 4)
			check(id .. ": đòn " .. don[1] .. " có vung, tay không tuột món", kq and (kq.khung or 0) > 20 and kq.quang > 2 and kq.lech < 0.2, kq and ("quãng %.1f, lệch %.2f, thấp nhất %.2f, rìu bay %d khung, xoay %d độ, %d khung hình %s"):format(kq.quang or 0, kq.lech or 0, kq.thap or 0, kq.riu or 0, math.deg(kq.xoay or 0), kq.khung or 0, kq.loi or ""))
			if id == "RiuDoi" and don[1] == "nặng" then
				check("Rìu Đôi: thấy rìu thật bay ra, xoay vòng", kq and (kq.riu or 0) > 5 and kq.xoay > math.pi)
			end
		end
		ask("tap", "Danh")
		task.wait(0.15)
		chup(id .. "-vung")
	end
	cam("KhienGuom")
	Fight.refill(p)
	task.spawn(ask, "tap", "Do", 2)
	task.wait(0.6)
	chup("KhienGuom-do")
	task.wait(1.5)
	-- ===== đồ dùng =====
	s.dung = {}
	Loot.use(p, "tuva", 1)
	Loot.use(p, "phaotep", 2)
	Loot.changed(p)
	task.wait(0.6)
	for _, id in { "tuva", "phaotep", "giaidoc" } do
		local r = hoi("hinh", id)
		check(id .. ": ô đồ dùng có hình 3D, không phải chữ cái", r.lop == "ViewportFrame" and r.khoi > 5, ("%s, %d khối %s"):format(tostring(r.lop), r.khoi or 0, r.loi or ""))
	end
	chup("o-do-dung")
	local kq
	task.spawn(function() kq = hoi("bay", "phaotep", 1.5) end)
	task.wait(0.1)
	require(script.Parent.DoDung).thu(p, "phaotep", 0)
	until_(function() return kq ~= nil end, 4)
	check("Pháo Tép: ném ra đúng hình thật", kq and (kq.khung or 0) > 5 and kq.khoi > 5 and Do.count(s, "phaotep") == 1, kq and ("%d khung, %d khối %s"):format(kq.khung or 0, kq.khoi or 0, kq.loi or ""))
end
