-- Mô phỏng Mẹ Đầm Lầy, ba người. Cách mô phỏng: lib/sim-boss.luau Bản to của Map 3 (MeDamLay.toRa).
require("../src/shared/BossConfig").theoMap(3)
require("./lib/sim-boss").report(3, 3, { 0.85, 1, 90, 220 }, 120, nil, "MeDamLay")
