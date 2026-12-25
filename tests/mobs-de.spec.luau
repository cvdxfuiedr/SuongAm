-- Mô phỏng 1 người dọn trại (150 lượt mỗi dòng). Xem lib/sim-quai.luau.
local S = require("./lib/sim-quai")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
local CAMP = { linh = 3, cho = 2, xa = 0, captain = false }
for _, sk in { 0.2, 0.5, 0.8 } do
	local win, t, l = S.row("3 lính + 2 chó", CAMP, sk)
	if sk == 0.5 then check("người thường dọn trại 15-30 giây, mất 60-150 máu", win > 0.9 and t >= 15 and t <= 30 and l >= 60 and l <= 150, ("%.0f giây, %.0f máu"):format(t, l)) end
end
S.row("3 lính + 1 chó + 1 xạ", { linh = 3, cho = 1, xa = 1, captain = false }, 0.5, 1)
S.row("4 lính + 1 xạ + đội trưởng", { linh = 4, cho = 0, xa = 1, captain = true }, 0.5, 1)
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
