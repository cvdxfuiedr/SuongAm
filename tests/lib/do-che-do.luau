-- Đo tỉ lệ thắng của Sương Đặc, Vật Tế: luau tests/lib/do-che-do.luau -a kho <số người> <bậc> [bossDau thử]   |   -a te <số người> [dau thử] [nghi thử]
-- Trung bình 10 boss đêm. Người né đúng 70% và né tốt (90% với kho, 80% với te), chỉ số theo NightConfig.who
local a = { ... }
local S, D, C = require("./sim-boss"), require("../../src/shared/DoKhoLogic"), require("../../src/shared/CoQuanLogic")
local B, N = require("../../src/shared/BossConfig"), require("../../src/shared/NightConfig")
local n = tonumber(a[2])
local BOSS = { { 1, "KeGacChuong" }, { 1, "CapChoXich" }, { 2, "CoThuTro" }, { 2, "QuyDaBao" }, { 2, "LaoLaiDoChim" }, { 3, "NuHoangGuong" }, { 3, "MeDamLay" }, { 3, "VuaSuong" }, { 3, "LaoTuong" }, { 3, "ChuaNaiBaBong" } }
local H = { "TienPhong", "ThoSan", "ThoKhacAn", "KichSi" }
local dau
if a[1] == "kho" then
	if a[4] then D.BAC[tonumber(a[3])].bossDau = tonumber(a[4]) end
	dau = D.at(tonumber(a[3])).bossDau
else
	if a[3] then C.TE.dau = tonumber(a[3]) end
	if a[4] then C.TE.nghi = tonumber(a[4]) end
	dau = C.TE.dau
end
local dong, tong, giay, nang = {}, { 0, 0 }, 0, 0
for _, x in BOSS do
	for _, d in B.get(x[2]).ATTACKS do nang = math.max(nang, (d.damage or 0) * dau / N[x[1]].who.hpMax) end
	local w, t, w9 = 0, 0, 0
	if a[1] == "kho" then
		for h = 1, 4 do
			local hs = {}
			for j = 1, n do hs[j] = H[(h + j - 2) % 4 + 1] end
			local w1, t1 = S.rate(x[1], 0.7, n, { heroes = hs, runs = 12, kho = tonumber(a[3]), boss = x[2], selfWake = true })
			w9 += S.rate(x[1], 0.9, n, { heroes = hs, runs = 4, kho = tonumber(a[3]), boss = x[2], selfWake = true }) / 4
			w += w1 / 4; t += t1 / 4
		end
	else
		w, t = S.rate(x[1], 0.7, n, { boss = x[2], te = true, runs = 60 })
		w9 = S.rate(x[1], 0.8, n, { boss = x[2], te = true, runs = 60 })
	end
	tong[1] += w / #BOSS; tong[2] += w9 / #BOSS; giay += t / #BOSS
	table.insert(dong, ("%s %.0f/%.0f"):format(x[2], w * 100, w9 * 100))
end
print(("%s | %d người | bậc %s | dau %.2f nghi " .. tostring(C.TE.nghi) .. " | né 70%%: %.0f%% | né tốt: %.0f%% | %.0f giây | đòn nặng nhất %.0f%% máu | %s"):format(a[1], n, a[1] == "kho" and a[3] or "-", dau, tong[1] * 100, tong[2] * 100, giay, nang * 100, table.concat(dong, ", ")))
