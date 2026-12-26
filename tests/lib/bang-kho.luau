-- Bảng thắng thua theo bậc Sương Đặc cho một đội, dùng cho các do-kho-*.spec (mỗi đội 1 file, chạy song song cho nhanh).
-- Mỗi dòng: người né đúng 70% và 90%, từng đêm. Chỉ số người theo NightConfig.who (farm vừa phải), không tính mảnh kính. Một mình thì được tự dậy 1 lần.
local S = require("./sim-boss")
local D = require("../../src/shared/DoKhoLogic")
local NIGHTS = { { 1 }, { 2 }, { 3 }, { 1, "CapChoXich" }, { 3, "MeDamLay" }, { 2, "QuyDaBao" }, { 3, "VuaSuong" } }

return function(team: { string }, runs: number)
	local fail = 0
	local function check(name, ok, d)
		if not ok then fail += 1 end
		print(("%s | %s | %s"):format(ok and "PASS" or "FAIL", name, d))
	end
	local who = table.concat(team, " + ")
	print(("\n%s, mỗi ô %d trận: thắng / giây\n  bậc | né   | Gác Chuông | Cổ Thụ Tro | Nữ Hoàng   | Cặp Chó    | Mẹ Đầm Lầy | Quỷ Đá Bão | Vua Sương"):format(who, runs))
	local sum = {}
	for kho = 0, D.MAX do
		sum[kho] = {}
		for _, skill in { 0.7, 0.9 } do
			if skill == 0.9 and kho > 0 and kho < D.MAX - 1 then continue end -- bậc 1-3 né tốt thì gần như luôn thắng, bỏ cho nhanh
			local cells, total, low = {}, 0, 1
			for i, x in NIGHTS do
				if i > 3 and kho > 0 and kho < D.MAX then -- các con thay phiên chỉ đo ở bậc đầu và bậc cuối
					table.insert(cells, "     -    ")
					continue
				end
				local w, t = S.rate(x[1], skill, #team, { heroes = team, runs = runs, kho = kho, boss = x[2], selfWake = true })
				table.insert(cells, ("%3.0f%% / %3.0f"):format(w * 100, t))
				total += i <= 3 and w / 3 or 0
				low = math.min(low, w)
			end
			sum[kho][skill] = { total, low }
			print(("  %d   | %.0f%%  | %s"):format(kho, skill * 100, table.concat(cells, " | ")))
		end
	end
	local a, z = sum[0], sum[D.MAX]
	check("bậc 0: né 70% là qua được mọi boss", a[0.7][2] >= 0.75, ("đêm khó nhất %.0f%%"):format(a[0.7][2] * 100))
	check("bậc 5: né 70% thì khó hơn hẳn", z[0.7][1] <= a[0.7][1] - 0.15, ("trung bình 3 đêm %.0f%% -> %.0f%%"):format(a[0.7][1] * 100, z[0.7][1] * 100))
	check("bậc 5: né tốt (90%) vẫn hạ được mọi boss", z[0.9][2] >= 0.6, ("đêm khó nhất %.0f%%"):format(z[0.9][2] * 100))
	local smooth = true
	for kho = 1, D.MAX do smooth = smooth and sum[kho][0.7][1] <= sum[kho - 1][0.7][1] + 0.08 end
	check("càng lên bậc càng khó", smooth, "sai số 8% vì số trận có hạn")
	if fail > 0 then error("có test FAIL") end
end
