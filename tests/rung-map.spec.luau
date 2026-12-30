-- Bản đồ và mốc Map 2: đủ số, mỗi trận bốc 3 sân khác nhau, trong vòng sương, miền và đường vẽ được. Chạy: luau tests/rung-map.spec.luau
local B = table.clone(require("../src/shared/BoCucLogic"))
local G = require("../src/shared/RungMap")
local M = require("../src/shared/MobConfig")
local L = require("../src/shared/MobLogic")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
G.apply(B)
local n, ten, boss = {}, {}, {}
for _, m in G.moc() do
	n[m.loai] = (n[m.loai] or 0) + 1
	check("tên mốc không trùng " .. m.ten, not ten[m.ten])
	ten[m.ten] = true
	if math.max(math.abs(m.x), math.abs(m.z)) > B.HALF - 60 then check("mốc nằm trong map: " .. m.ten, false) end
	if m.loai == "BossNho" then boss[m.at.Loai] = true end
	if m.loai == "Trai" then
		local loai = L.loai(function(k) return m.at[k] end)
		local so = 0
		for _, x in loai or {} do so += x.so end
		check("trại nào cũng ra được quái: " .. m.ten, so >= 2 and so <= 6, so)
	end
end
for k, v in { SanBoss = 6, XuatPhat = 6, TamBanDo = 1, Trai = 40, BossNho = 6, Ruong = 54, TruChuong = 16, NhaNguyen = 7, LaiBuon = 5, LoRen = 1 } do
	check("đủ mốc " .. k, n[k] == v, n[k])
end
for k in boss do
	local that = M.KINDS[k] or M.KINDS[M.THAY[k]]
	check("boss nhỏ có trong game (hoặc có con thay): " .. k, that ~= nil and that.big == true)
end
local xp, san, ok = {}, {}, true
for seed = 1, 300 do
	local p, q = B.plan(seed), B.plan(seed)
	local a, b, c = p.sanBoss[1].i, p.sanBoss[2].i, p.sanBoss[3].i
	ok = ok and a ~= b and b ~= c and a ~= c and q.sanBoss[1].i == a and q.xuatPhat.i == p.xuatPhat.i
	xp[p.xuatPhat.i], san[a] = true, true
end
check("300 trận: ba sân khác nhau, cùng seed ra y nhau", ok)
check("chỗ xuất phát nào, sân nào cũng từng bốc trúng", #xp == 6 and #san == 6)
local kinds = {}
for _, d in B.NET do kinds[d[6]] = (kinds[d[6]] or 0) + 1 end
check("bản đồ có đường, suối, khe, lưng rễ và không quá nhiều đoạn", kinds.duong and kinds.suoi and kinds.khe and kinds.re and #B.NET < 220, #B.NET)
check("miền đúng chỗ", G.vung(150, -1200) == "nui" and G.vung(760, 520) == "rung" and G.vung(-1000, 1080) == "dong", G.vung(150, -1200) .. " " .. G.vung(760, 520) .. " " .. G.vung(-1000, 1080))
print(("%d PASS, %d FAIL"):format(pass, fail))
