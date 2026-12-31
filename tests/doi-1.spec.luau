-- Mô phỏng boss đêm 1 (Kẻ Gác Chuông), một người. Cách mô phỏng: lib/sim-boss.luau
local S = require("./lib/sim-boss")
S.report(1, 1, { 0.8, 1, 75, 200 }, 150)
print(("có 1 lần tự dậy: thắng %.0f%%"):format(S.rate(1, 0.7, 1, { selfWake = true }) * 100))
