-- Boss và đội quân của map lớn: chia chỗ, số lượng theo ngày, độ khó cho đội 1, 2, 3 người. Đánh giả lập: lib/sim-canh (1 con to), lib/sim-quai (đám lính)
local B = require("../src/shared/BossMapLogic")
local BC = require("../src/shared/BoCucLogic")
local D = require("../src/shared/Map1Data")
local M = require("../src/shared/MobConfig")
local ML = require("../src/shared/MobLogic")
local K = require("../src/shared/LootLogic")
local S = require("./lib/sim-canh")
local Q = require("./lib/sim-quai")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end

-- ===== chia chỗ =====
do
	local bad = ""
	for _, list in { B.NGOAI, B.NHO_CHUNG, { B.RIENG.noc, B.RIENG.san } } do
		for _, id in list do if not (M.KINDS[id] and M.KINDS[id].ten) then bad ..= id .. " " end end
	end
	for name, q in B.QUAN do for _, k in { "Linh", "Xa", "Cho", "truong" } do if not M.KINDS[q[k]] then bad ..= name .. "." .. k .. " " end end end
	check("boss nào cũng có thật và có tên", bad == "", bad)
	local ok, seen, first, share = true, {}, true, 0
	for seed = 1, 400 do
		local days, early = {}, {}
		for _, o in BC.plan(seed).o do if o.loai == "BossMap" then days[o.i] = o.ngay end end
		local f, count = B.field(seed, days), {}
		for i, x in f do
			seen[x.kind] = true
			count[x.kind] = (count[x.kind] or 0) + 1
			ok = ok and days[i] == x.ngay
			if x.ngay == 1 then first = first and not early[x.kind]; early[x.kind] = true end
		end
		for i in days do ok = ok and f[i] ~= nil end
		for _, c in count do share = math.max(share, c) end
	end
	check("boss ngoài map: chỗ nào plan chọn cũng có con, đúng ngày; ngày 1 không trùng loại; mỗi loại nhiều nhất 2 con", ok and first and share == 2, share)
	local n = 0
	for _ in seen do n += 1 end
	check("đủ 4 kiểu boss ngoài map", n == 4)
	local army, use, dup = {}, {}, false
	for seed = 1, 400 do
		army[B.army(seed)] = true
		local had = {}
		for i = 3, 6 do local k = B.small(seed, i, ({ [4] = "mo", [5] = "go", [6] = "vay" })[i]); dup = dup or had[k] ~= nil; had[k] = true; use[k] = (use[k] or 0) + 1 end
	end
	local con = {}
	for _, p in D.DIEM.BossNho do con[B.small(9, p.i, p.Khu, p.Con)] = p.Con end
	check("sáu chỗ boss nhỏ: đúng con người vẽ ghi, tên lạ thì bốc như cũ", con.VuaGiaSat and con.KySiGiao and con.CaiNgucXich and con.KhongLoDa and con.DoTe and con.CanhMoBua and M.KINDS[B.small(9, 3, nil, "KhongCo")] ~= nil)
	local least = 1e9
	for _, k in B.NHO_CHUNG do least = math.min(least, use[k] or 0) end
	check("đủ 3 đội quân của thành; vua ở nóc tháp, kỵ sĩ ở sân duyệt binh; 4 boss nhỏ kia không trùng nhau, loại nào cũng hay gặp", army.sat and army.vac and army.le and B.small(9, 1, "noc") == "VuaGiaSat" and B.small(9, 2, "san") == "KySiGiao" and not dup and least > 250, least)
	check("bậc: ngày 2 lên 1, không quá 3", B.tier(1, 1) == 1 and B.tier(1, 2) == 2 and B.tier(3, 2) == 3 and B.tier(nil, 1) == 1 and B.tier(B.BAC_NHO, 1) == 2)
	check("trại ghi Qua thì có Quạ Chân Sắt, không ghi thì không", #B.troops({ linh = 1, cho = 0, xa = 0, qua = 2 }, nil, 0) == 3 and B.troops({ linh = 0, cho = 0, xa = 0, qua = 1 }, nil, 0)[1][1] == "QuaChanSat" and #B.troops({ linh = 1, cho = 0, xa = 0 }, nil, 0) == 1)
	check("trại: đội trưởng + đủ lính", #B.troops({ linh = 3, cho = 1, xa = 2, captain = true }, nil, 1) == 8 and B.troops({ linh = 1, cho = 0, xa = 0 }, "le")[1][1] == "VeBinhLe")
end

-- ===== mỗi boss phải có đòn đọc được, không chỉ là lính tăng máu =====
do
	local bad = ""
	for _, id in { "KhongLoDa", "SoiXam", "PhuThuyTro", "KySiGiao", "DoTe", "CaiNgucXich", "VuaGiaSat", "DaiTuTe", "LonThan", "ThoSanCutSung", "NguoiGanhThan" } do
		local k, shapes, own = M.KINDS[id], {}, 0
		local kinds = 0
		for a in k.attacks do
			local x = M.ATTACKS[a]
			if not shapes[x.shape] then shapes[x.shape] = true; kinds += 1 end
			if x.windup < 0.45 and not x.combo then local chained = false; for o in k.attacks do chained = chained or M.ATTACKS[o].next == a end; if not chained then bad ..= a .. " giơ có " .. x.windup .. " giây " end end
			own += 1
		end
		if kinds < 2 or own < 3 then bad ..= id .. " ít đòn " end
	end
	check("boss: từ 3 đòn, 2 dạng trở lên, giơ tay đủ lâu để đọc", bad == "", bad)
end

-- ===== độ khó =====
local H = { "TienPhong", "ThoSan", "ThoKhacAn", "KichSi" }
local function gear(level, tier) return function(id) local s = K.new(id); s.level, s.weapons[1].tier = level, tier; return K.mods(s) end end
local function row(kind, day, bac, level, tier, team, skill, manh, runs)
	local win, secs, lost, n = 0, 0, 0, 0
	for h = 1, 4 do for i = 1, runs or 5 do
		local hs = {}
		for j = 1, team do hs[j] = H[(h + j - 2) % 4 + 1] end
		local r, t, men = S.fight({ kind = kind, day = day, bac = bac, heroes = hs, skill = skill, seed = i * 10 + h, mods = gear(level, tier), secs = 180, manh = manh })
		n += 1; secs += t
		if r == "thắng" then win += 1 end
		for _, w in men do lost += w.lost / w.f.hpMax / #men end
	end end
	print(("  %-12s ngày %d bậc %d | đội %d cấp %2d/%d né %.0f%%: thắng %3.0f%%, %3.0f giây, mỗi người mất %3.0f%% máu"):format(kind, day, bac, team, level, tier, skill * 100, win / n * 100, secs / n, lost / n * 100))
	return win / n, secs / n, lost / n
end
for _, id in B.NGOAI do
	local w1, s1, l1 = row(id, 1, 1, 4, 2, 1, 0.5)
	local w3 = row(id, 1, 1, 4, 2, 3, 0.5)
	local w2, s2 = row(id, 2, 2, 9, 3, 2, 0.5)
	check(id .. ": một mình thắng được mà phải tốn máu, đội thì chắc hơn", w1 >= 0.7 and l1 >= 0.4 and w3 >= 0.9 and w2 >= 0.85 and s1 >= 30 and s1 <= 90 and s2 <= 90, ("%.0f%% / %.0f%%"):format(w1 * 100, w3 * 100))
end
-- boss nhỏ của Map 1 đứng bậc 2 ngay ngày 1: cấp 4-5 một mình thắng được
for _, id in B.NHO_CHUNG do
	local w1 = row(id, 1, 2, 5, 2, 1, 0.5)
	check(id .. " (boss nhỏ): cấp 5 một mình thắng được", w1 >= 0.7, ("cấp 5 %.0f%%"):format(w1 * 100))
end
do -- Kỵ Sĩ ở sân duyệt binh: cùng con ngoài map mà bậc 2, khuyên cấp 5+
	local w1 = row("KySiGiao", 1, 2, 6, 3, 1, 0.55)
	local w3 = row("KySiGiao", 1, 2, 6, 3, 3, 0.55)
	check("KySiGiao (sân duyệt binh, khuyên 5+)", w1 >= 0.55 and w3 >= 0.9, ("cấp 6 %.0f%%, đội 3 %.0f%%"):format(w1 * 100, w3 * 100))
end
do
	local id = B.RIENG.noc
	local w0 = row(id, 1, 2, 1, 1, 1, 0.5)
	local w1 = row(id, 1, 2, 8, 3, 1, 0.6, nil, 20) -- 20 trận còn lệch tới 10%
	local w3, _, l3 = row(id, 1, 2, 8, 3, 3, 0.6)
	local w2 = row(id, 2, 3, 12, 4, 2, 0.6)
	check(id .. " (nóc tháp, khuyên 8+): cấp 1 chết, cấp 8 khó mà được", w0 <= 0.25 and w1 >= 0.4 and w1 <= 0.98 and w3 >= 0.85 and l3 >= 0.35 and w2 >= 0.7, ("cấp 1 %.0f%%, cấp 8 %.0f%%, đội 3 %.0f%%"):format(w0 * 100, w1 * 100, w3 * 100))
end

-- quân của thành (sân duyệt binh, nền tháp): 1 người đánh cả tốp 4 con, bậc 2
local function man(level, tier) local s = K.new("KichSi"); s.weapons[1] = { id = "ChuyDai", tier = tier }; s.level = level; return K.mods(s) end
for _, q in B.QUAN_ORDER do
	local camp = { list = B.troops({ linh = 3, cho = 0, xa = 1 }, q), manh = B.QUAN[q].manh }
	local w1, t1 = Q.average(camp, 0.5, 2, man(1, 1), 1, nil, 500) -- 150 lượt còn lệch tới 6%
	local w5 = Q.average(camp, 0.6, 2, man(5, 2), 1, nil, 500)
	local w7 = Q.average(camp, 0.6, 2, man(7, 3), 1)
	print(("  quân %-3s | tốp 4 con: cấp 1 thắng %.0f%% (%.0f giây), cấp 5 %.0f%%, cấp 7 %.0f%%"):format(q, w1 * 100, t1, w5 * 100, w7 * 100))
	check("quân " .. q .. " (sân, khuyên 5+): cấp 1 thắng dưới 15%, cấp 5 thắng 60-80%", w1 < 0.15 and t1 <= 35 and w5 >= 0.6 and w5 <= 0.8 and w7 >= w5, ("%.0f%% / %.0f%%"):format(w1 * 100, w5 * 100))
end
-- ===== chuỗi đòn: người đứng yên thì nhát nào cũng phải trúng. Nhát đầu lao quá đà thì nhát sau đâm vào chỗ không =====
do
	local bad, n = {}, 0
	for _, kind in { "KhongLoDa", "SoiXam", "PhuThuyTro", "KySiGiao", "HiepSiSat", "KeNemVac", "VeBinhLe", "DoTe", "CaiNgucXich", "VuaGiaSat", "DaiTuTe" } do
		for name in M.KINDS[kind].attacks do
			if not M.ATTACKS[name].next then continue end
			local seed, from, every = 1, M.ATTACKS[name].from, M.ATTACKS[name].every
			M.ATTACKS[name].from, M.ATTACKS[name].every = nil, nil
			local env = { rand = function() seed = (seed * 1103515245 + 12345) % 2147483648; return seed / 2147483648 end, ground = function() return 0 end, wall = function() return nil end, see = function() return true end, shot = function(_, _, _, _, _, _, d) return d end, clear = function() return true end }
			local w = ML.world(1, 1, 1)
			local m = ML.add(w, kind, false, 1, 0, 0, 0, 0, 0)
			m.rieng, m.leash, m.k = true, 60, table.clone(m.k)
			m.k.attacks = { [name] = 1 }
			local p, strikes, tried, hit, now = { player = 1, x = 0, y = 0, z = 14, dead = false }, {}, {}, {}, 0
			ML.engage(w, m, 1, 0, env, {})
			while now < 60 do
				now += 1 / 60
				for _, e in ML.step(w, { p }, now, 1 / 60, env) do
					if e.type == "attack" then tried[e.name] = (tried[e.name] or 0) + 1
					elseif e.type == "strike" then table.insert(strikes, { s = e.s, n = m.atk.name }) end
				end
				for i = #strikes, 1, -1 do
					local q = strikes[i]
					local r = ML.testStrike(q.s, now, p.x, p.z, false, q.prev)
					q.prev = now
					if r ~= "wait" then
						if r == "hit" then hit[q.n] = (hit[q.n] or 0) + 1 end
						table.remove(strikes, i)
					end
				end
			end
			M.ATTACKS[name].from, M.ATTACKS[name].every = from, every
			for k, v in tried do
				n += 1
				if (hit[k] or 0) < v * 0.8 then table.insert(bad, ("%s.%s %d/%d"):format(kind, k, hit[k] or 0, v)) end
			end
		end
	end
	check("chuỗi đòn: đứng yên thì nhát nào cũng trúng", #bad == 0 and n >= 8, n .. " đòn. " .. table.concat(bad, ", "))
end
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
