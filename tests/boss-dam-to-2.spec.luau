-- Mô phỏng Mẹ Đầm Lầy, hai người. Cách mô phỏng: lib/sim-boss.luau Bản to của Map 3 (MeDamLay.toRa).
require("../src/shared/BossConfig").get("MeDamLay").toRa()
require("./lib/sim-boss").report(3, 2, { 0.55, 0.8, 150, 300 }, 150, nil, "MeDamLay")
