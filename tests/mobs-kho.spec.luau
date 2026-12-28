-- Mô phỏng 1 người dọn trại (150 lượt mỗi dòng). Xem lib/sim-quai.luau.
local S = require("./lib/sim-quai")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
S.row("bậc 2, cấp 4 + bình: 4 lính + 1 chó + 1 xạ + đội trưởng", { linh = 4, cho = 1, xa = 1, captain = true }, 0.5, 2, S.level(4))
S.row("bậc 3, cấp 6 + bình: 4 lính + 2 chó + 2 xạ", { linh = 4, cho = 2, xa = 2, captain = false }, 0.5, 3, S.level(6))
-- giữ chuông lớn một mình: quái ra từng đợt, sống đủ 60 giây là được
do
	local C = require("../src/shared/CoQuanLogic")
	local camp = { dot = {}, toi = C.CHUONG.secs }
	for i, t in C.CHUONG.luc do camp.dot[i] = { t, C.bellTroops(1, i) } end
	local w1 = S.row("chuông lớn, một mình, ngày 1, bậc 2, cấp 4 + bình", camp, 0.5, 2, S.level(4), 1)
	local w2 = S.row("chuông lớn, một mình, ngày 2, bậc 3, cấp 7 + bình", camp, 0.5, 3, S.level(7), 2)
	check("một mình vẫn giữ được chuông lớn, nhưng không chắc ăn", w1 >= 0.6 and w2 >= 0.6 and w2 < 0.98, ("%.0f%% %.0f%%"):format(w1 * 100, w2 * 100))
end
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
