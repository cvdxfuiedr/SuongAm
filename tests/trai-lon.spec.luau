-- Trại lớn, quân thêm theo số người, Lính Khiên Tháp, Kẻ Thổi Kèn (shared/TraiLon, MobConfig).
local M = require("../src/shared/MobConfig")
local L = require("../src/shared/MobLogic")
local B = require("../src/shared/BossMapLogic")
local C = require("../src/shared/CoQuanLogic")
local T = require("../src/shared/TraiLon")
local D = { require("../src/shared/Map1Data"), require("../src/shared/BanDoRung"), require("../src/shared/BanDoDam") }
local S = require("./lib/sim-quai")
local world, man = S.world, S.man
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
local DT = 1 / 60

-- mọi trại của một map: { i, x, z, c }
local function trai(map)
	local out = {}
	if map == 1 then
		for _, p in D[1].DIEM.Trai do
			table.insert(out, { i = p.i, x = p.x, z = p.z, doi = p.Doi, goc = { linh = p.Linh or 0, cho = p.Cho or 0, xa = p.Xa or 0, qua = p.Qua or 0, captain = p.TinhNhue } })
		end
	else
		for _, p in D[map].MOC do
			if p[1] == "Trai" then
				table.insert(out, { i = #out + 1, x = p[2], z = p[4], goc = { linh = 0, cho = 0, xa = 0, qua = 0, loai = L.loai(function(n) return p[5][n] end) }, lon = p[5].Lon })
			end
		end
	end
	for _, t in out do t.c = T.sua(map, t.i, t.goc, t.lon) end
	return out
end
for map = 1, 3 do
	local lon, sai, doi, them = {}, {}, {}, true
	for _, t in trai(map) do
		local n, cu = #B.troops(t.c), #B.troops(t.goc)
		if t.c.lon then
			table.insert(lon, t)
			if n < 7 or n > 8 then table.insert(sai, t.i .. ":" .. n) end
		elseif n ~= cu then
			table.insert(doi, t.i .. ":" .. cu .. ">" .. n)
		end
		them = them and #B.them(t.c, nil, 1) == 0 and #B.them(t.c, nil, 2) == 1 and #B.them(t.c, nil, 3) == 2
		for _, q in B.them(t.c, nil, 3) do them = them and not M.KINDS[q[1]].big and M.KINDS[q[1]].hp < 200 and q[1] ~= "KeThoiKen" end
	end
	check(("map %d: 4 tới 6 trại lớn, mỗi trại 7 hoặc 8 con"):format(map), #lon >= 4 and #lon <= 6 and #sai == 0, #lon .. " | " .. table.concat(sai, " "))
	check(("map %d: trại nhỏ giữ nguyên số con"):format(map), #doi == 0, table.concat(doi, " "))
	check(("map %d: hai người thêm 1, ba người thêm 2, một người giữ như cũ"):format(map), them)
	local gan = 1e9
	for a = 1, #lon do for b = a + 1, #lon do gan = math.min(gan, math.sqrt((lon[a].x - lon[b].x) ^ 2 + (lon[a].z - lon[b].z) ^ 2)) end end
	check(("map %d: hai trại lớn không nằm sát nhau"):format(map), gan > 350, gan)
	local san, sat, ai = {}, 1e9, nil
	if map == 1 then
		for _, q in D[1].DIEM.SanBoss do table.insert(san, { q.x, q.z }) end
	else
		for _, q in D[map].MOC do if q[1] == "SanBoss" then table.insert(san, { q[2], q[4] }) end end
	end
	for _, t in lon do for _, q in san do local r = math.sqrt((t.x - q[1]) ^ 2 + (t.z - q[2]) ^ 2) if r < sat then sat, ai = r, t.i end end end
	check(("map %d: trại lớn nằm ngoài vòng 140 stud của mọi sân boss"):format(map), #san >= 4 and sat > 140, ("gần nhất Trai%s, %.0f"):format(tostring(ai), sat))
	-- số quái có thể hiện cùng lúc: ba người đứng ba nơi
	local all, tong, max, qua = trai(map), 0, 0, 0
	local function dem(x, z, team) local n = 0 for _, t in all do if (t.x - x) ^ 2 + (t.z - z) ^ 2 < 260 ^ 2 then n += #B.troops(t.c) + T.so(team) end end return n end
	local mot = {}
	for _, t in all do table.insert(mot, dem(t.x, t.z, 3)) end
	table.sort(mot, function(a, b) return a > b end)
	print(("  map %d: một người ở một trại thì quanh đó có %d (nhiều nhất), %d (giữa) con; ba người ở ba nơi đông nhất %d con"):format(map, mot[1], mot[#mot // 2], mot[1] + mot[2] + mot[3]))
end

-- ===== Lính Khiên Tháp =====
local function one(kind, z) local w = L.world(1); local m = L.add(w, kind, false, 1, 0, 0, 0, 0, 1); m.state, m.target, m.rieng, m.leash = "chase", "A", true, 60; return w, m, man(0, z) end
do
	local w, m = one("LinhKhienThap", -8)
	local a = L.hurt(w, m, 100, 5, 1, "A", 0, -8, world(1))
	local w2, m2 = one("LinhKhienThap", -8)
	local b = L.hurt(w2, m2, 40, 5, 1, "A", 0, 8, world(1))
	local w3, m3 = one("LinhKhienThap", -8)
	local c = L.hurt(w3, m3, 40, 14, 1, "A", 0, -8, world(1))
	local w4, m4 = one("LinhKhienThap", -8)
	local d = L.hurt(w4, m4, 40, 5, 1, "A", 0, -60, world(1))
	check("khiên: đánh nhẹ, bắn từ trước mặt chỉ còn 15%, từ sau lưng hay đòn nặng thì ăn đủ", a == 15 and d == 6 and b == 40 and c == 40, a .. " " .. d .. " " .. b .. " " .. c)
	check("khiên: đang choáng thì hết che", (function() m.state = "stagger" return L.hurt(w, m, 10, 5, 2, "A", 0, -8, world(1)) end)() == 15)
	-- chạy vòng 24 stud/giây ở bán kính 8: có vòng được ra sau lưng không
	local w5, m5, p = one("LinhKhienThap", -8)
	local env, best, hit = world(3), 0, false
	for i = 1, 60 * 6 do
		local now = i * DT
		local g = -math.pi / 2 + now * 24 / 8
		p.x, p.z = m5.x + math.cos(g) * 8, m5.z + math.sin(g) * 8
		L.step(w5, { p }, now, DT, env)
		local y = math.atan2(-(p.x - m5.x), -(p.z - m5.z))
		best = math.max(best, math.abs((y - m5.yaw + math.pi) % (2 * math.pi) - math.pi))
	end
	check("khiên: chạy vòng quanh thì hở lưng", best > math.rad(100), math.deg(best))
end
-- ===== Kẻ Thổi Kèn =====
do
	local function chay(danhLuc)
		local w, m, p = one("KeThoiKen", -20)
		local ban = L.add(w, "LinhDaoNgu", false, 1, 50, 0, 0, 0, 2)
		local xa = L.add(w, "LinhDaoNgu", false, 1, 0, 0, 160, 0, 3)
		local env, bat, ken, lan = world(5), nil, nil, 0
		for i = 1, 60 * 14 do
			local now = i * DT
			for _, e in L.step(w, { p }, now, DT, env) do
				if e.type == "attack" and e.name == "ThoiKen" then bat = bat or now end
				if e.type == "ken" then ken = ken or now; lan += 1; w.goi = e.goi - C.goi(w.mobs, m, m.x, m.z, e.tam, now, e.key) end
			end
			if danhLuc and bat and now >= bat + danhLuc and m.state == "windup" and m.atk.name == "ThoiKen" then L.hurt(w, m, 1, 1, now, "A", p.x, p.z, env); return ken, m.state, m end
		end
		return ken, bat, m, ban, xa, lan, w.goi
	end
	local ken, bat, _, ban, xa, lan, goi = chay(nil)
	check("kèn: báo trước hơn hai giây rồi mới vang", ken and bat and ken - bat >= 2.1, ken and ken - bat)
	check("kèn: lính trong tầm kéo tới, lính ở xa thì không, thiếu thì gọi thêm cho đủ hai", ban.state ~= "idle" and xa.state == "idle" and goi == 1, goi)
	check("kèn: mỗi con chỉ thổi trọn một lần", lan == 1, lan)
	local k2, st = chay(1)
	check("kèn: đánh nhẹ một cái lúc đang thổi là đứt", k2 == nil and st ~= "windup", st)
end

-- ===== một người dọn trại lớn: thắng được, không quá dễ =====
print("  trại lớn, một người | cấp 4 vũ khí thường | cấp 7")
local yeu, kha = S.level(4), S.level(7)
for map = 1, 3 do
	for _, t in trai(map) do
		if t.c.lon then
			local bac = map == 1 and D[1].DIEM.Trai[t.i].Bac or 1
			local r = {}
			for k, mods in { yeu, kha } do
				r[k] = S.average({ list = B.troops(t.c) }, 0.5, bac, mods, nil, nil, 30)
				if r[k] > 1 then r[k] /= 100 end
			end
			print(("  map %d trại %d (bậc %d): %.0f%% | %.0f%%"):format(map, t.i, bac, r[1] * 100, r[2] * 100))
			check(("map %d trại lớn %d: cấp 7 một mình dọn được"):format(map, t.i), r[2] >= 0.6, r[2])
		end
	end
end
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
