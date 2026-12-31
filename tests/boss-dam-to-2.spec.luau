-- Mô phỏng Mẹ Đầm Lầy, hai người. Cách mô phỏng: lib/sim-boss.luau Bản to của Map 3 (MeDamLay.toRa).
require("../src/shared/BossConfig").theoMap(3)
require("./lib/sim-boss").report(3, 2, { 0.85, 1, 90, 220 }, 150, nil, "MeDamLay")
