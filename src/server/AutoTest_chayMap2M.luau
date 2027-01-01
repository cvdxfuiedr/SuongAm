-- Autotest bản đồ của Map 2: đủ dấu, đủ nét, điện thoại, chụp hình.
-- tools\autotest.ps1 -Phan chayMap2M -TimeoutSec 300, rồi node tools/xem-canh.mjs chayMap2M
local B = require(game:GetService("ReplicatedStorage").Shared.BoCucLogic)

return function(t)
	local check, until_, Run = t.check, t.until_, t.Run
	local may = require(script.Parent.AutoTest_chayBD).nghe(t)
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 60), Run.stage)
	task.wait(3)
	local co, sai = {}, {}
	for _, o in B.plan(Run.seed).o do co[o.loai] = (co[o.loai] or 0) + 1 end
	local nho = may("banDo", false)
	check("bản đồ nhỏ: có nét quanh mình", nho.hien > 0, ("%d khung, %d/%d nét"):format(nho.khung, nho.hien, nho.net))
	t.shot("1-ban-do-nho")
	local to = may("banDo", true)
	for _, loai in { "TruChuong", "NhaNguyen", "Trai", "BossNho", "LoRen" } do
		if co[loai] and to.loai[loai] ~= co[loai] then table.insert(sai, ("%s %s/%d"):format(loai, tostring(to.loai[loai]), co[loai])) end
	end
	check("bản đồ to: đủ dấu trụ, nhà nguyện, trại, boss nhỏ, lò rèn", #sai == 0 and (co.BossNho or 0) > 0 and (co.Trai or 0) > 0, table.concat(sai, ", "))
	check("bản đồ to: đủ nét, dưới 900 khung", to.hien > 100 and to.khung < 900, ("%d khung, %d/%d nét"):format(to.khung, to.hien, to.net))
	t.shot("2-ban-do-to")
	may("banDo", true, 3)
	t.shot("3-phong-gan")
	may("banDo", false)
	local v1, v2 = may("veLai", false, 200), may("veLai", true, 100)
	check("vẽ lại bản đồ nhỏ dưới 2 ms", v1.tb < 2, ("nhỏ %.2f ms, to đang phóng %.2f ms"):format(v1.tb, v2.tb))
	for _, z in { { 667, 317, "vi" }, { 844, 332, "en" } } do
		local r = may("dienThoai", z[1], z[2], z[3])
		check(("bản đồ to trên điện thoại %dx%d %s"):format(z[1], z[2], z[3]), r.xau == "", ("%s khung nhìn %dx%d"):format(r.xau, r.w, r.h))
	end
end
