-- Đêm đã dâng Vật Tế, 1 người: khó hẳn lên nhưng đánh giỏi thì vẫn qua. Số ở CoQuanLogic.TE
local S = require("./lib/sim-boss")
local fail = 0
for _, r in { { 2, "QuyDaBao" }, { 3, "VuaSuong" } } do
	local kha = S.rate(r[1], 0.7, 1, { boss = r[2], te = true, runs = 100 })
	local gioi = S.rate(r[1], 0.8, 1, { boss = r[2], te = true, runs = 100 })
	local ok = kha >= 0.2 and kha <= 0.55 and gioi >= 0.6
	if not ok then fail += 1 end
	print(("%s | Vật Tế, %s: né 70%% thắng %.0f%%, né 80%% thắng %.0f%%"):format(ok and "PASS" or "FAIL", r[2], kha * 100, gioi * 100))
end
if fail > 0 then error("có test FAIL") end
