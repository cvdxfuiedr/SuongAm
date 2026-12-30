-- Mô phỏng Mẹ Đầm Lầy (trùm cuối), một người. Cách mô phỏng: lib/sim-boss.luau Bản to của Map 3 (MeDamLay.toRa).
require("../src/shared/BossConfig").get("MeDamLay").toRa()
require("./lib/sim-boss").report(3, 1, { 0.5, 0.65, 150, 300 }, 300, nil, "MeDamLay")
