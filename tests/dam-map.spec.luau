-- Bản đồ và mốc Map 3: đủ số, mỗi trận bốc 3 sân khác nhau, tầng đất đúng chỗ, đường xe tang trên đất khô. Chạy: luau tests/dam-map.spec.luau
local B = table.clone(require("../src/shared/BoCucLogic"))
local G = require("../src/shared/DamMap")
local D = require("../src/shared/BanDoDam")
local S = require("../src/shared/SuKienLogic")
local M = require("../src/shared/MobConfig")
local L = require("../src/shared/MobLogic")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
G.apply(B)
local n, ten, ngap = {}, {}, 0
for _, m in G.moc() do
	n[m.loai] = (n[m.loai] or 0) + 1
	if ten[m.ten] then check("tên mốc không trùng " .. m.ten, false) end
	ten[m.ten] = true
	local trong, V = false, D.VIEN -- nằm trong viền map
	for i, a in V do
		local b = V[i % #V + 1]
		if (a[2] > m.z) ~= (b[2] > m.z) and m.x < (b[1] - a[1]) * (m.z - a[2]) / (b[2] - a[2]) + a[1] then trong = not trong end
	end
	if not trong then check("mốc nằm trong map: " .. m.ten, false) end
	if m.loai ~= "TamBanDo" and (m.at.Ngap == true) ~= (m.y < 1) then check("mốc dưới đáy phải ghi Ngap: " .. m.ten, false, m.y) end
	ngap += m.at.Ngap and 1 or 0
	if m.loai == "BossNho" then
		local k = M.KINDS[M.CAP[m.at.Loai] and M.CAP[m.at.Loai][1] or m.at.Loai] or M.KINDS[M.THAY[m.at.Loai]]
		check("boss nhỏ có trong game: " .. tostring(m.at.Loai), k ~= nil and k.big == true)
	elseif m.loai == "Trai" then
		local loai, la = L.loai(function(k) return m.at[k] end)
		local so = 0
		for _, x in loai or {} do so += x.so end
		if la or so < (m.at.Lon and 7 or 3) or so > (m.at.Lon and 8 or 5) then check("trại đủ quái, loại nào game cũng có: " .. m.ten, false, tostring(la) .. " " .. so) end
	end
end
check("có mốc dưới đáy", ngap >= 16, ngap)
for k, v in { SanBoss = 6, XuatPhat = 6, TamBanDo = 1, Trai = 48, BossNho = 5, Ruong = 63, TruChuong = 16, NhaNguyen = 7, LaiBuon = 5, LoRen = 1 } do
	check("đủ mốc " .. k, n[k] == v, n[k])
end
local ok = true
for seed = 1, 300 do
	local p, q = B.plan(seed), B.plan(seed)
	local a, b, c = p.sanBoss[1].i, p.sanBoss[2].i, p.sanBoss[3].i
	ok = ok and a ~= b and b ~= c and a ~= c and q.sanBoss[1].i == a and q.xuatPhat.i == p.xuatPhat.i
end
check("300 trận: ba sân khác nhau, cùng seed ra y nhau", ok)
check("tầng đất: đê 26, Phố Chìm -30, kênh cũ nay nông 2,5, bãi trại 5, sân boss khô 8", G.cao(-60, -610) == 26 and G.cao(400, 850) == -30 and G.cao(1010, 990) == 8 and G.cao(560, 380) == -30 and G.cao(605, 1500) == 2.5 and G.cao(300, -900) == 5)
check("bản đồ tô nước nông, bãi gò khác đất khô", B.RIENG.vung(605, 1500) == "nong" and B.RIENG.vung(300, -900) == "go")
for i, d in D.XE do
	local dai = S.length(d)
	check(("đường xe tang %d dài vừa (đất khô, không vướng: đã dò trong Studio)"):format(i), dai > 1300 and dai < 2400, dai)
end
check("bản đồ không quá nhiều nét", #B.NET < 300, #B.NET)
print(("%d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("FAIL") end
