-- Cân bằng Lão Lái Đò Chìm, 1 người. Số tạm (Boss/LaoLaiDoChim.luau), chờ chơi thử.
require("../src/shared/BossConfig").theoMap(3) -- máu bản Map 3
require("./lib/sim-boss").report(2, 1, { 0.8, 1, 75, 200 }, 300, nil, "LaoLaiDoChim")
