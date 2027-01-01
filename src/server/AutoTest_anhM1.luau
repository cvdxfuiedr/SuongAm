-- Chụp hình Map 1 trong game: bản đồ, cổng thành, phố, tháp, sân boss đêm, tường sương, cỡ điện thoại.
-- tools\autotest.ps1 -Phan anhM1 -TimeoutSec 400, rồi node tools/xem-canh.mjs anhM1 (ảnh dựng lại ở tmp\canh)
local Shared = game:GetService("ReplicatedStorage").Shared
local B = require(Shared.BoCucLogic)

return function(t)
	local check, until_, Run, p = t.check, t.until_, t.Run, t.p
	local Fog = require(script.Parent.Fog)
	local may, dung = require(script.Parent.AutoTest_chayBD).nghe(t)
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 60), Run.stage)
	task.wait(5)
	require(script.Parent.CanhGac).NEAR = 0
	t.Mobs.clear()
	local function chup(ten)
		task.wait(0.8)
		print("[AUTOTEST] CHUP " .. ten) -- Studio chạy ẩn thì ảnh này trống phần 3D, chỉ dùng được khi mở Studio trên màn hình thật
		task.wait(3)
		t.shot(ten) -- còn đây là cảnh in ra log, dựng lại bằng: node tools/xem-canh.mjs anhM1
	end
	chup("1-xuat-phat")
	may("banDo", true)
	chup("2-ban-do-to")
	may("tieng", "en")
	may("banDo", true, 3)
	chup("3-ban-do-phong-en")
	may("tieng", "vi")
	may("banDo", false)
	-- cổng thành, phố, tháp: nhìn như lúc chơi
	for _, c in { { "4-cong-thanh", 0, 640, 0, -8, 60 }, { "5-pho", 8, 440, 0, -10, 12 }, { "6-chan-thap", 0, 150, 0, 8, 60 }, { "7-noc-thap", 11, -18, 180, -14, 215 }, { "8-mo-da", 930, -600, 0, -14, 10 }, { "9-go", -905, -90, 0, -8, 60 } } do
		dung(c[2], c[3], c[6])
		may("sau", c[4], c[5], 13)
		chup(c[1])
		may("tha")
	end
	-- vòng sương qua mỏ đá và qua thành
	-- đứng trong vòng, cách màn sương 70: vòng 1 đã thu xong
	local L = require(Shared.FogLogic)
	local st = L.at(Run.plan, 700)
	for i, goc in { 0, 1.6, 3.2 } do
		local x, z = st.x + math.cos(goc) * (st.r - 70), st.z + math.sin(goc) * (st.r - 70)
		dung(x, z, 60)
		Fog.start(Run.plan, t.Fight.clock() - 700)
		may("sau", math.deg(math.atan2(-math.cos(goc), -math.sin(goc))) + 25, -4, 13)
		chup("10-tuong-suong-" .. i)
		may("tha")
	end
	-- mỏ đá: máy quay sát vách
	dung(930, -560, 10)
	local q = may("quay", 13)
	print(("[AUTOTEST] sát vách mỏ (930,-560): %d/%d khung máy quay sau tường, gần nhất %.1f. %s"):format(q.xau, q.khung, q.gan, q.noi))
	local root = p.Character.HumanoidRootPart
	print("[AUTOTEST] đứng ở " .. tostring(root.Position))
	for _, d in workspace:GetPartBoundsInRadius(root.Position, 9) do
		if not d:IsDescendantOf(p.Character) then
			print("[AUTOTEST] khối gần: " .. d:GetFullName() .. " va chạm " .. tostring(d.CanCollide) .. " cỡ " .. tostring(d.Size) .. " ở " .. tostring(d.Position))
		end
	end
	Fog.start(Run.plan, t.Fight.clock() - 300)
	task.wait(1)
	chup("11-dang-chay-suong")
	-- sân boss ban đêm
	local san = B.plan(Run.seed).sanBoss[1]
	dung(san.x, san.z + 40, 60)
	workspace:SetAttribute("CoBoss", true)
	may("sau", 0, -10, 14)
	task.wait(3.5)
	chup("12-san-boss-mau-dem")
	workspace:SetAttribute("CoBoss", nil)
	may("tha")
	Run.toNight()
	until_(function() return workspace:GetAttribute("CoBoss") end, 30)
	task.wait(6)
	chup("13-dem-boss-that")
	-- lưng sát màn sương, đang khóa boss
	local tam = workspace.SanDau.TamSan.Position
	t.Fight.revive(p, CFrame.new(tam + Vector3.new(0, 0, require(script.Parent.VongSan).R - 1.6)))
	task.wait(1)
	chup("15-lung-sat-man-suong")
	-- cỡ điện thoại
	may("coMan", 667, 317, true)
	chup("14-dien-thoai-667-dem")
	check("chụp xong", p.Parent ~= nil)
end
