-- Lão Lái Đò Chìm ở trận ngắn (trùm Map 3): cùng mốc với tran-ngan-boss.spec.
require("../src/shared/BossConfig").theoMap(3) -- máu bản Map 3
local S = require("./lib/sim-boss")
local N = require("../src/shared/NightConfig")
local T = require("../src/shared/TranNganLogic")
local fail, pass = 0, 0
local H = { "TienPhong", "ThoKhacAn", "KichSi" }
local khai = T.khai({ MapSo = 3, NganBoss = "LaoLaiDoChim" }, require("../src/shared/BossConfig").LIST)
for _, id in khai.boss do
	N[4] = { boss = id, hp = khai.hp[id], who = T.who }
	for n = 1, 3 do
		local w, t = S.rate(4, 0.7, n, { heroes = table.move(H, 1, n, 1, {}), runs = 40, boss = id, selfWake = true })
		local w2 = S.rate(4, 0.5, n, { heroes = table.move(H, 1, n, 1, {}), runs = 40, boss = id, selfWake = true })
		local ok = w >= 0.9 and t >= 65 and t <= 125 and w2 >= 0.6
		if ok then pass += 1 else fail += 1 end
		print(("%s | %s đội %d: thắng %.0f%% trong %.0f giây, đánh dở thắng %.0f%%"):format(ok and "PASS" or "FAIL", id, n, w * 100, t, w2 * 100))
	end
end
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
