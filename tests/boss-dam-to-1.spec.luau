-- Mô phỏng Mẹ Đầm Lầy (trùm cuối), một người. Cách mô phỏng: lib/sim-boss.luau Bản to của Map 3 (MeDamLay.toRa).
require("../src/shared/BossConfig").theoMap(3)
require("./lib/sim-boss").report(3, 1, { 0.8, 1, 90, 220 }, 300, nil, "MeDamLay")
