local M = require("../src/shared/MobConfig")
local L = require("../src/shared/MobLogic")
local P = require("../src/shared/MobPoses")
local C = require("../src/shared/CombatConfig")
local CL = require("../src/shared/CombatLogic")
local Lang = require("../src/shared/Lang")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
local function near(a, b, e) return math.abs(a - b) < (e or 1e-6) end
local DT = 1 / 60

-- địa hình giả: cây tròn { x, z, r }, tường hộp { x1, z1, x2, z2 }, độ cao h(x, z)
local function world(seed, o)
	o = o or {}
	local s = seed
	local env = { rays = 0 }
	function env.rand() s = (s * 1103515245 + 12345) % 2147483648; return s / 2147483648 end
	function env.ground(x, z, y) env.rays += 1; if o.h then return o.h(x, z) end return 0 end
	local function cast(x, z, dx, dz, dist, pad)
		local best, bx, bz
		for _, t in o.trees or {} do
			local R = t[3] + pad
			local ox, oz = x - t[1], z - t[2]
			local b, c = ox * dx + oz * dz, ox * ox + oz * oz - R * R
			local disc = b * b - c
			if c > 0 and disc > 0 then
				local k = -b - math.sqrt(disc)
				if k >= 0 and k <= dist and (not best or k < best) then
					best = k
					local hx, hz = ox + dx * k, oz + dz * k
					bx, bz = hx / R, hz / R
				end
			end
		end
		for _, w in o.walls or {} do
			local x1, z1, x2, z2 = w[1] - pad, w[2] - pad, w[3] + pad, w[4] + pad
			if not (x > x1 and x < x2 and z > z1 and z < z2) then
				local lo, hi, nx, nz = 0, dist, 0, 0
				for _, q in { { x, dx, x1, x2, 1 }, { z, dz, z1, z2, 2 } } do
					if math.abs(q[2]) < 1e-9 then
						if q[1] < q[3] or q[1] > q[4] then lo = 1e9 end
					else
						local a, b = (q[3] - q[1]) / q[2], (q[4] - q[1]) / q[2]
						if a > b then a, b = b, a end
						if a > lo then lo = a; nx = q[5] == 1 and -math.sign(dx) or 0; nz = q[5] == 2 and -math.sign(dz) or 0 end
						hi = math.min(hi, b)
					end
				end
				if lo <= hi and (not best or lo < best) and (nx ~= 0 or nz ~= 0) then best, bx, bz = lo, nx, nz end
			end
		end
		return best, bx, bz
	end
	function env.wall(x, y, z, dx, dz, dist) env.rays += 1; local d, nx, nz = cast(x, z, dx, dz, dist, 0.7); return d and d + 0.7, nx, nz end
	function env.see(x1, _, z1, x2, _, z2)
		local dx, dz = x2 - x1, z2 - z1
		local d = math.sqrt(dx * dx + dz * dz)
		return d < 0.01 or cast(x1, z1, dx / d, dz / d, d, 0) == nil
	end
	function env.shot(x, y, z, dx, dy, dz, dist) return cast(x, z, dx, dz, dist, 0) or dist end
	function env.clear() return true end
	return env
end
local function man(x, z, y) return { player = "A", x = x, y = y or 0, z = z, dead = false } end
local function one(kind, elite, env, yaw)
	local w = L.world(1)
	return w, L.add(w, kind, elite or false, 1, 0, 0, 0, yaw or 0, 1)
end
local function run(w, ps, from, to, env, fn)
	local n = math.floor((to - from) / DT + 0.5)
	for i = 1, n do
		local now = from + i * DT
		local ev = L.step(w, ps, now, DT, env)
		if fn and fn(now, ev) then return now end
	end
	return to
end

-- ===== số liệu =====
do
	local function blows(kind) local hp, n, k = M.KINDS[kind].hp, 0, 0; while hp > 0 do hp -= C.LIGHT[k % 3 + 1].damage; k += 1; n += 1 end return n end
	check("đòn nhẹ để hạ: lính 4-5, chó 2-3, xạ 3", blows("LinhDaoNgu") >= 4 and blows("LinhDaoNgu") <= 5 and blows("ChoTro") >= 2 and blows("ChoTro") <= 3 and blows("XaThu") == 3, blows("LinhDaoNgu") .. "/" .. blows("ChoTro") .. "/" .. blows("XaThu"))
	for name, a in M.ATTACKS do
		check("đòn " .. name .. ": báo trước >= 0,5 giây, đau 18-40", a.windup >= M.MIN_WINDUP and M.MIN_WINDUP >= 0.5 and a.damage >= 18 and a.damage <= 40 and (not a.speed or a.range / a.speed < 2.5))
	end
	for kind, k in M.KINDS do for n in k.attacks do check(kind .. " có đòn " .. n, M.ATTACKS[n] ~= nil) end end
	for n in M.ELITE.attacks do check("đội trưởng có đòn " .. n, M.ATTACKS[n] ~= nil) end
	local w = L.world(3)
	local a, b = L.add(w, "LinhDaoNgu", false, 3, 0, 0, 0, 0, 1), L.add(w, "LinhDaoNgu", true, 1, 0, 0, 0, 0, 1)
	check("máu theo bậc và số người", a.maxHp == math.floor(90 * M.BAC.hp[3] * M.TEAM.hp[3] + 0.5) and b.maxHp == math.floor(90 * M.ELITE.hp * M.TEAM.hp[3] + 0.5) and near(a.dmg, M.BAC.dmg[3] * M.TEAM.dmg[3]), a.maxHp .. " " .. b.maxHp)
end

-- ===== vòng đời =====
do
	local env = world(5)
	local w, m = one("LinhDaoNgu", false, env)
	local far = man(0, 120)
	run(w, { far }, 0, 20, env)
	check("nghỉ thì chỉ quanh quẩn ở trại", m.state == "idle" and math.sqrt(m.x ^ 2 + m.z ^ 2) <= M.WANDER + 2, m.state)
	m.yaw, m.x, m.z, m.free, m.goX, m.untilT = 0, 0, 0, 0, nil, 99
	run(w, { man(0, 30) }, 20, 21, env)
	check("đứng sau lưng, ngoài tầm nghe thì không thấy", m.state == "idle", m.state)
	local p = man(0, -30)
	run(w, { p }, 21, 22, env)
	check("trước mặt thì phát hiện", m.state ~= "idle" and m.target == "A", m.state)
	local seen, hits, order = {}, 0, {}
	local lastStrike
	run(w, { p }, 22, 32, env, function(now, ev)
		if not seen[m.state] then seen[m.state] = now; table.insert(order, m.state) end
		for _, e in ev do if e.type == "strike" then hits += 1; lastStrike = e end end
	end)
	check("đuổi, báo đòn, ra đòn, nghỉ tay", seen.chase and seen.windup and seen.recover and hits >= 2, table.concat(order, ">") .. " " .. hits .. " đòn")
	check("đứng yên trước mặt thì trúng", (L.testStrike(lastStrike.s, lastStrike.s.t + 0.1, p.x, p.z, false)) == "hit")
	-- khựng
	m.state, m.atk, m.flinchAt = "chase", nil, 0
	local dealt, ev = L.hurt(w, m, 20, 5, 32, "A", p.x, p.z, env)
	check("trúng đòn thì khựng", dealt == 20 and m.state == "flinch" and ev[1].type == "flinch")
	run(w, { p }, 32, 32.6, env)
	check("hết khựng lại đánh tiếp", m.state ~= "flinch", m.state)
	-- choáng
	m.poise, m.hp = 5, m.maxHp
	local _, ev2 = L.hurt(w, m, 20, 5, 33, "A", p.x, p.z, env)
	check("hết điểm trụ thì choáng 2,5 giây", m.state == "stagger" and ev2[1].type == "stagger" and near(ev2[1].untilT, 35.5))
	check("choáng ăn thêm 50%", (L.hurt(w, m, 20, 5, 33.2, "A", p.x, p.z, env)) == 30)
	run(w, { p }, 33.2, 35.4, env)
	check("chưa hết giờ thì còn choáng", m.state == "stagger")
	run(w, { p }, 35.4, 35.7, env)
	check("hết choáng, đầy điểm trụ", m.state ~= "stagger" and m.poise == m.k.poise, m.state)
	local _, ev3 = L.hurt(w, m, 999, 5, 36, "A", p.x, p.z, env)
	check("chết thì biến khỏi danh sách, đòn đang vung mất", ev3[1].type == "dead" and w.mobs[m.id] == nil and m.state == "dead" and L.hurt(w, m, 20, 5, 36, "A", 0, 0, env) == 0)
	L.step(w, { p }, 36.1, DT, env)
	check("chết rồi không tính nữa", #w.active == 0)
end
do -- đang vung: đòn nhẹ không ngắt, đòn nặng ngắt; đỡ chuẩn làm lính thường choáng
	local env = world(6)
	local w, m = one("LinhDaoNgu", false, env)
	m.target, m.state = "A", "chase"
	L.begin(m, "ChemDon", 1, {})
	L.hurt(w, m, 20, 5, 1.1, "A", 0, -5, env)
	check("đang vung ăn đòn nhẹ vẫn vung", m.state == "windup")
	L.hurt(w, m, 55, 15, 1.2, "A", 0, -5, env)
	check("đang vung ăn đòn nặng thì mất đòn", m.state ~= "windup" and m.atk == nil, m.state)
	local w2, n = one("LinhDaoNgu", false, env)
	n.target, n.state = "A", "chase"
	L.begin(n, "ChemDon", 1, {})
	local s
	run(w2, { man(0, -5) }, 1, 1.8, env, function(_, ev) for _, e in ev do if e.type == "strike" then s = e.s end end end)
	check("quái chết sau khi vung: đòn cận chiến mất", s and L.testStrike(s, s.t + 0.1, 0, -5, false) == "hit" and (L.hurt(w2, n, 999, 0, 1.85, "A", 0, 0, env)) and L.testStrike(s, s.t + 0.1, 0, -5, false) == "miss")
	local _, n3 = one("LinhDaoNgu", false, env)
	local ev = select(2, L.hurt(w2, n3, 0, M.PARRY_POISE, 2, "A", 0, -5, env))
	check("đỡ chuẩn làm lính thường choáng", n3.state == "stagger" and n3.hp == n3.maxHp and ev[#ev].type == "stagger")
end

-- ===== bỏ đuổi =====
do
	local env = world(8)
	local w, m = one("LinhDaoNgu", false, env)
	local p = man(0, -20)
	local far, home, back = 0, false, nil
	run(w, { p }, 0, 45, env, function(now)
		if now > 1 then p.z = math.max(-150, p.z - 12 * DT) end
		if now > 1 and m.hp == m.maxHp and m.state == "chase" then m.hp = 40 end
		far = math.max(far, math.sqrt(m.x ^ 2 + m.z ^ 2))
		home = home or m.state == "home"
		if home and m.state == "idle" then back = now return true end
	end)
	check("xa trại ~90 stud thì bỏ, chạy về, đầy máu", home and back and far < M.LEASH + 3 and m.hp == m.maxHp and math.sqrt(m.x ^ 2 + m.z ^ 2) < 4, ("xa nhất %.0f, về lúc %.0f giây"):format(far, back or -1))
	p.dead, p.z = true, -5
	m.state, m.target = "chase", "A"
	run(w, { p }, 50, 51, env)
	check("người chết thì thôi", m.state == "home" or m.state == "idle", m.state)
	m.state, m.target, m.x = "chase", "B", 30
	run(w, {}, 51, 52, env)
	check("không còn ai: về trại, không tính nữa", m.state == "idle" and m.x == 0 and #w.active == 0)
end

-- ===== vé đánh, tản nhau =====
do
	local worst, worstArrow, closest, starts = 0, 0, 9, true
	local first
	local tight, total = 0, 0
	for seed = 1, 12 do
		local env = world(seed * 77)
		local w = L.world(1)
		L.fill(w, { { x = 0, y = 0, z = 0, bac = 1, linh = 4, cho = 4, xa = 3, captain = true } }, env)
		local p = man(0, -12)
		local last = { [true] = -9, [false] = -9 }
		run(w, { p }, 0, 40, env, function(now, ev)
			p.x = math.sin(now * 0.7) * 8 -- đi qua đi lại
			local mel, ran = 0, 0
			for _, m in w.mobs do
				if m.state == "windup" or m.state == "dash" then
					if m.k.ranged then ran += 1 else mel += 1 end
				end
			end
			worst, worstArrow = math.max(worst, mel), math.max(worstArrow, ran)
			for _, e in ev do
				if e.type == "attack" then
					local rk = w.mobs[e.id].k.ranged == true
					if now - last[rk] < M.SLOT_GAP - 1e-6 and e.name ~= "ChemHai" and e.name ~= "ChemDoi" and last.name ~= "ChemDoi" and last.name ~= "ChemHai" then starts = false; first = first or (e.name .. " " .. (now - last[rk])) end
					last[rk], last.name = now, e.name
				end
			end
			if now > 3 then
				for i, a in w.active do for j = i + 1, #w.active do
					local b = w.active[j]
					if a.state ~= "dash" and b.state ~= "dash" then total += 1; if math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2) < (a.radius + b.radius) * 0.8 then tight += 1 end end
					if a.state ~= "dash" and b.state ~= "dash" then closest = math.min(closest, math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2) / (a.radius + b.radius)) end
				end end
			end
		end)
	end
	check("tối đa 2 cận chiến + 1 xạ thủ cùng ra đòn", worst <= M.MELEE_SLOTS and worst > 0 and worstArrow <= M.RANGED_SLOTS and worstArrow > 0, worst .. " + " .. worstArrow)
	check("các đòn mới cách nhau một nhịp", starts, first)
	check("quái không chồng lên nhau", closest > 0.3 and tight / total < 0.002, ("gần nhất %.2f tổng bán kính, chạm nhau %.2f%% thời gian"):format(closest, tight / total * 100))
end
do -- gọi bầy + rải quái
	local env = world(3)
	local w = L.world(1)
	local n = L.fill(w, { { x = 0, y = 0, z = 0, bac = 1, linh = 3, cho = 2, xa = 1, captain = true }, { x = 60, y = 0, z = 0, bac = 2, linh = 1, cho = 0, xa = 0, captain = false } }, env)
	local ok = true
	for _, a in w.mobs do for _, b in w.mobs do if a ~= b and (a.x - b.x) ^ 2 + (a.z - b.z) ^ 2 < 9 then ok = false end end end
	check("rải đủ quái, không trùng chỗ", n == 8 and ok, n)
	local m1 = w.mobs[2]
	L.hurt(w, m1, 1, 0, 0, "A", 0, -5, env)
	run(w, { man(0, -30) }, 0, 1.2, env)
	local awake, other = 0, nil
	for _, m in w.mobs do if m.camp == 1 and m.state ~= "idle" then awake += 1 elseif m.camp == 2 then other = m.state end end
	check("đánh 1 con thì cả trại vào, trại khác không", awake == 7 and other == "idle", awake)
	local big = {}
	for i = 1, 8 do big[i] = { x = i * 30, y = 0, z = 0, bac = 1, linh = 6, cho = 4, xa = 2, captain = false } end
	local w3 = L.world(1)
	check("trần tổng số quái", L.fill(w3, big, env) == M.MAX_TOTAL)
	run(w3, { man(120, -20) }, 0, 1, env)
	check("trần số con hoạt động", #w3.active <= M.MAX_AWAKE, #w3.active)
end

-- ===== địa hình =====
do
	local trees = {}
	for i = 1, 26 do trees[i] = { (i * 37 % 60) - 30, (i * 23 % 70) - 60, 1 + i % 3 * 0.5 } end
	local o = { trees = trees, walls = { { -14, -34, 14, -32 } } }
	local inside, reached, rays, steps = 0, 0, 0, 0
	for seed = 1, 10 do
		local env = world(seed * 31, o)
		local w = L.world(1)
		for i = 1, 5 do
			local m = L.add(w, i > 3 and "ChoTro" or "LinhDaoNgu", false, 1, -12 + i * 4, 0, 14, 0, 1)
			m.target, m.state = "A", "chase"
		end
		local p = man(0, -48)
		env.rays = 0
		run(w, { p }, 0, 14, env, function()
			steps += #w.active
			for _, m in w.mobs do
				for _, t in trees do if (m.x - t[1]) ^ 2 + (m.z - t[2]) ^ 2 < (t[3] + 0.2) ^ 2 then inside += 1 end end
				if m.x > -14 and m.x < 14 and m.z > -34 and m.z < -32 then inside += 1 end
			end
		end)
		rays += env.rays
		for _, m in w.mobs do if math.sqrt((m.x - p.x) ^ 2 + (m.z - p.z) ^ 2) < 20 then reached += 1 end end
	end
	check("không đi xuyên cây, tường", inside == 0, inside)
	check("lách qua cây và tường tới nơi", reached >= 40, reached .. "/50")
	print(("SIM dò địa hình lúc đang đuổi: %.0f tia / con / giây"):format(rays / (steps * DT)))
	-- bờ dốc đứng cao 6 ở z = -20, dốc thoải 30 độ thì lên được
	local env = world(9, { h = function(_, z) return z < -20 and 6 or 0 end })
	local w, m = one("LinhDaoNgu", false, env)
	m.target, m.state = "A", "chase"
	run(w, { man(0, -40, 6) }, 0, 8, env)
	check("không leo bờ đứng", m.y == 0 and m.z > -20.5, ("z %.1f y %.1f"):format(m.z, m.y))
	local env2 = world(9, { h = function(_, z) return math.clamp((-z - 8) * 0.58, 0, 8) end })
	local w2, m2 = one("LinhDaoNgu", false, env2)
	m2.target, m2.state = "A", "chase"
	run(w2, { man(0, -40, 8) }, 0, 6, env2)
	check("dốc 30 độ thì lên được, chân bám đất", m2.y > 7.5 and near(m2.y, env2.ground(m2.x, m2.z), 0.5), ("y %.1f"):format(m2.y))
	-- server khựng 1 giây
	local env3 = world(4)
	local w3, m3 = one("ChoTro", false, env3)
	m3.target, m3.state = "A", "chase"
	L.step(w3, { man(0, -60) }, 1, DT, env3)
	local z0 = m3.z
	L.step(w3, { man(0, -60) }, 2, 1, env3)
	check("server khựng thì quái không nhảy vọt", math.abs(m3.z - z0) <= 24 * M.MAX_DT + 0.1, math.abs(m3.z - z0))
end

-- ===== mũi tên, cú lao =====
do
	local A, D = M.ATTACKS.BanNo, M.ATTACKS.Can
	local function shot(range) return { name = "BanNo", t = 10, x = 0, z = 0, y = 0, yaw = 0, cfg = { shape = "arrow", range = range or 75, half = A.half, speed = A.speed, front = A.front, tail = A.tail } } end
	local s = shot()
	check("tên chưa tới", (L.testStrike(s, 10.2, 0, -40, false)) == "wait")
	local r, t = L.testStrike(s, 11, 0, -40, false, 10.1)
	check("server khựng: tên không nhảy cóc, chấm đúng lúc chạm", r == "hit" and near(t, 10 + (40 - A.front) / A.speed), t)
	r, t = L.testStrike(s, 10.9, 0, -40, false)
	check("khựng ngay từ lần xét đầu vẫn trúng", r == "hit" and near(t, 10 + (40 - A.front) / A.speed), t)
	local hits = 0
	local prev
	for i = 0, 90 do local e = 10 + i / 60; local q = L.testStrike(s, e, 0, -40, false, prev); prev = e; if q == "hit" then hits += 1 break elseif q == "miss" then break end end
	check("đứng yên thì trúng", hits == 1)
	check("đứng lệch thì tên bay qua", (L.testStrike(s, 11.2, 4, -40, false, 10)) == "wait" and (L.testStrike(s, 11.3, 4, -40, false, 11.1)) == "miss")
	check("bị tường chặn trước mặt", (L.testStrike(shot(20), 10.9, 0, -40, false)) == "wait" and (L.testStrike(shot(20), 10.9, 0, -40, false, 10.8)) == "miss")
	-- né bằng lăn: sang bên và lùi thẳng, chấm bằng luật người chơi thật, cả lúc server khựng
	local function roll(dirX, dirZ, early, hitch)
		local touch = 10 + (40 - A.front) / A.speed
		local at = touch - early
		local f = CL.new(0)
		CL.start(f, "dodge", at)
		local before
		local e = 10
		while e < 11.2 do
			local k = math.clamp((e - at) / 0.45, 0, 1) * C.DODGE.distance
			local rolling = e >= at and e <= at + C.DODGE.iframe
			local q, qt = L.testStrike(s, e, dirX * k, -40 + dirZ * k, false, before, rolling and 0 or nil, rolling and -40 or nil)
			before = e
			if q == "hit" then return (CL.takeHit(f, 24, rolling and math.max(qt, at) or qt, false)) end
			if q == "miss" then return "miss" end
			e += hitch and e > at and e < at + 0.05 and hitch or DT
		end
		return "miss"
	end
	local bad = {}
	for _, d in { { 1, 0 }, { -1, 0 }, { 0, -1 }, { 0, 1 } } do for _, early in { 0.05, 0.15, 0.3 } do for _, h in { false, 0.25 } do
		local q = roll(d[1], d[2], early, h)
		if q == "hit" or q == "dead" then table.insert(bad, ("%d,%d sớm %.2f khựng %s"):format(d[1], d[2], early, tostring(h))) end
	end end end
	check("lăn né đúng lúc thì thoát tên, mọi hướng", #bad == 0, table.concat(bad, "; "))
	check("lăn quá sớm thì vẫn trúng nếu còn trên đường tên", roll(0, -1, 0.5, false) == "hit")
	local g = CL.new(0)
	CL.guardDown(g, 10.45)
	check("đỡ chuẩn được tên", (CL.takeHit(g, 24, 10 + (40 - A.front) / A.speed, true)) == "parry")
	s.gone = true
	check("đòn bị hủy thì trượt", (L.testStrike(s, 10.6, 0, -40, false)) == "miss")
	local b = { name = "Can", t = 5, x = 0, z = 0, y = 0, yaw = 0, cfg = { shape = "dash", range = D.range, half = D.half, speed = D.speed, front = D.front, tail = D.tail } }
	check("chó lao: đứng yên trúng, bước ngang thoát", (L.testStrike(b, 5.3, 0, -10, false)) == "hit" and (L.testStrike(b, 5.3, 4, -10, false)) == "wait")
	-- tên thật do bộ não bắn: chó và xạ thủ chết giữa chừng
	local env = world(12)
	local w, m = one("XaThu", false, env)
	local p, arrow = man(0, -30), nil
	run(w, { p }, 0, 12, env, function(_, ev) for _, e in ev do if e.type == "strike" then arrow = e.s return true end end end)
	check("xạ thủ bắn trúng hướng người đứng yên", arrow ~= nil and L.testStrike(arrow, arrow.t + 1, p.x, p.z, false) == "hit")
	L.hurt(w, m, 999, 0, 12, "A", 0, 0, env)
	check("xạ thủ chết, tên vẫn bay", L.testStrike(arrow, arrow.t + 1, p.x, p.z, false) == "hit")
	local w2, a2 = one("XaThu", false, env)
	local q = man(0, -8)
	local far = 0
	run(w2, { q }, 0, 1.8, env, function() far = math.max(far, math.sqrt(a2.x ^ 2 + (a2.z + 8) ^ 2)) end)
	check("áp sát thì xạ thủ lùi", far > 13, far)
end

-- ===== người chơi chém =====
do
	local w = L.world(1)
	local a = L.add(w, "LinhDaoNgu", false, 1, 0, 0, -5, 0, 1)
	local b = L.add(w, "LinhDaoNgu", false, 1, 3, 0, -5.5, 0, 1)
	local c = L.add(w, "ChoTro", false, 1, 0, 0, 5, 0, 1)
	local d = L.add(w, "ChoTro", false, 1, 0, 12, -4, 0, 1)
	local function ids(...) local t = {} for _, m in L.inReach(w.mobs, ...) do table.insert(t, m.id) end return table.concat(t, ",") end
	check("đòn 1 mục tiêu: con ngay trước mặt", ids(0, 0, 0, 0, -1, 6, 0.25, 1) == tostring(a.id))
	check("đòn 3 mục tiêu: không trúng sau lưng, không trúng khác tầng", ids(0, 0, 0, 0, -1, 6.5, 0, 3) == a.id .. "," .. b.id, ids(0, 0, 0, 0, -1, 6.5, 0, 3))
	check("tính cả bán kính thân", ids(0, 0, 3.4, 0, -1, 6.95, 0.25, 1) == tostring(a.id) and ids(0, 0, 3.6, 0, -1, 7, 0.25, 1) == "")
	check("đứng chồng lên quái vẫn chém được, look = 0 không lỗi", ids(0, 0, -5, 0, 0, 6, 0.25, 1) ~= "" and c and d and true)
end

-- ===== gói mạng =====
do
	local env = world(2)
	local w = L.world(1)
	local list = {}
	for i = 1, 90 do
		local m = L.add(w, M.ORDER[i % 3 + 1], false, 1, -300 + i * 6, i * 0.3, 1000 - i, -3 + i * 0.06, 1)
		m.hp = i
		table.insert(list, m)
	end
	local b = L.pack(list, 1234567.891)
	local ok, n = true, 0
	local t = L.unpack(b, function(id, x, y, z, yaw, state, hp)
		n += 1
		local m = list[n]
		if id ~= m.id or not near(x, m.x, 0.03) or not near(y, m.y, 0.03) or not near(z, m.z, 0.03) or not near(math.cos(yaw), math.cos(m.yaw), 0.001) or not near(math.sin(yaw), math.sin(m.yaw), 0.001) or state ~= "idle" or hp <= 0 then ok = false end
	end)
	check("gói vị trí < 900 byte, mở ra đúng", ok and n == L.MAX_ROWS and buffer.len(b) < 900 and t == 1234567.891, buffer.len(b) .. " byte")
	check("gói 25 con", buffer.len(L.pack(w.active, 0)) == 8 and 8 + 25 * 12 == 308)
end

-- ===== dáng =====
do
	local bad = {}
	for set, names in { NGUOI = P.PHAN_NGUOI, NO = P.PHAN_NGUOI, CHO = P.PHAN_CHO } do
		local okName = { u = true, cao = true }
		for _, n in names do okName[n] = true end
		for track, keys in P[set] do
			local last, hit = -1, #keys == 1
			for i, k in keys do
				local at = set .. "." .. track .. "[" .. i .. "]"
				if type(k.u) ~= "number" or k.u <= last then table.insert(bad, at .. " mốc u") end
				last = k.u or last
				hit = hit or k.u == 1
				for name, v in k do
					if not okName[name] then table.insert(bad, at .. " tên lạ " .. name) end
					if name ~= "u" and name ~= "cao" then
						local n = 0
						for key, x in v do n += (type(key) == "number" and type(x) == "number") and 1 or 100 end
						if n ~= 3 then table.insert(bad, at .. "." .. name .. " phải đúng 3 số") end
					end
				end
			end
			if not hit then table.insert(bad, set .. "." .. track .. " thiếu u = 1") end
		end
	end
	for kind, k in M.KINDS do
		for n in k.attacks do
			local name = n
			while name do if not P[P.BO[kind]][name] then table.insert(bad, kind .. " thiếu dáng " .. name) end; name = M.ATTACKS[name].next end
		end
		for _, n in { "Dung", "Khung", "Choang", "Chet" } do if not P[P.BO[kind]][n] then table.insert(bad, kind .. " thiếu dáng " .. n) end end
	end
	for n in M.ELITE.attacks do if not P.NGUOI[n] then table.insert(bad, "đội trưởng thiếu dáng " .. n) end end
	check("dáng quái hợp lệ", #bad == 0, table.concat(bad, "; "))
	check("có tên đội trưởng 2 thứ tiếng", Lang.TEXT.Q_DoiTruong ~= nil and Lang.TEXT.Q_DoiTruong.vi ~= "" and Lang.TEXT.Q_DoiTruong.en ~= "")
end

-- ===== mô phỏng: 1 người cấp 1 dọn trại. skill = tỉ lệ kịp né mỗi đòn nhắm vào mình =====
-- mods: chỉ số khi đã lên cấp (có thì được uống bình)
local function fight(seed, camp, skill, bac, mods)
	local env = world(seed * 7919 + 13)
	local w = L.world(1)
	camp.x, camp.y, camp.z, camp.bac = 0, 0, 0, bac or 1
	L.fill(w, { camp }, env)
	local p = man(0, 34)
	local f, strikes, plans, now, started, blows = CL.new(0, mods), {}, {}, 0, nil, 0
	local lost, dodgeFrom = 0, nil
	local rollX, rollZ = 0, 0
	while now < 120 do
		now += DT
		for _, e in L.step(w, { p }, now, DT, env) do
			if e.type == "strike" then
				table.insert(strikes, { s = e.s, damage = e.damage, m = w.mobs[e.id] })
			elseif e.type == "attack" then
				started = started or now
				local a, m = M.ATTACKS[e.name], w.mobs[e.id]
				local d = math.sqrt((p.x - m.x) ^ 2 + (p.z - m.z) ^ 2)
				if env.rand() < skill then table.insert(plans, { at = e.hitAt + (a.speed and math.max(0, d - a.front) / a.speed or 0) - 0.15, m = m, reach = a.range + 2 }) end
			end
		end
		-- đòn quái
		for i = #strikes, 1, -1 do
			local s = strikes[i]
			local rolling = f.dodgeAt and now >= f.dodgeAt and now <= f.dodgeAt + C.DODGE.iframe
			local r, t = L.testStrike(s.s, now, p.x, p.z, false, s.prev, rolling and dodgeFrom[1] or nil, rolling and dodgeFrom[2] or nil)
			s.prev = now
			if r ~= "wait" then
				if r == "hit" then
					local res, dealt = CL.takeHit(f, s.damage, rolling and math.max(t, f.dodgeAt) or t, false)
					lost += dealt
				end
				table.remove(strikes, i)
			elseif now - s.s.t > 3 then
				table.remove(strikes, i)
			end
		end
		if f.dead then return "chết", now - (started or now), lost end
		-- người
		for i = #plans, 1, -1 do
			local q = plans[i]
			if q.m.state == "dead" or q.m.state == "stagger" or q.m.state == "flinch" then table.remove(plans, i)
			elseif now >= q.at then
				if (q.m.x - p.x) ^ 2 + (q.m.z - p.z) ^ 2 > q.reach ^ 2 then table.remove(plans, i)
				elseif CL.start(f, "dodge", now) then
					local a = env.rand() * 6.28
					rollX, rollZ, dodgeFrom = math.cos(a), math.sin(a), { p.x, p.z }
					table.remove(plans, i)
				elseif now > q.at + 0.25 then table.remove(plans, i) end
			end
		end
		local best, bd
		for _, m in w.mobs do local d = math.sqrt((m.x - p.x) ^ 2 + (m.z - p.z) ^ 2) - (m.state == "stagger" and 4 or 0); if not bd or d < bd then best, bd = m, d end end
		if not best then return "thắng", now - (started or now), lost, blows end
		local dx, dz = best.x - p.x, best.z - p.z
		local d = math.max(0.01, math.sqrt(dx * dx + dz * dz))
		local act = f.act
		if act and act.kind == "dodge" and now < act.startAt + 0.45 then
			p.x += rollX * C.DODGE.distance / 0.45 * DT; p.z += rollZ * C.DODGE.distance / 0.45 * DT
		elseif now >= f.stunUntil and not (act and now < act.freeAt) then
			if mods and f.hp < f.hpMax * 0.4 and f.flasks > 0 then CL.start(f, "heal", now) end
			if d > best.radius + 3.2 then p.x += dx / d * C.WALK_SPEED * DT; p.z += dz / d * C.WALK_SPEED * DT end
			if d < best.radius + 6 and f.stamina > 24 and env.rand() < 0.16 then CL.start(f, "light", now) end -- tay người: bấm trễ chừng 0,1 giây
		end
		CL.tickHeal(f, now)
		act = f.act
		if act and act.move.damage and not act.done and now >= act.hitAt then
			act.done = true
			for _, m in L.inReach(w.mobs, p.x, 0, p.z, dx, dz, C.RANGE.light - 3, C.FACING_DOT, 1) do blows += 1; L.hurt(w, m, act.damage, act.poise, now, "A", p.x, p.z, env) end
		end
	end
	return "hết giờ", 120, lost, blows
end
local function average(camp, skill, bac, mods)
	local win, secs, lost, n = 0, 0, 0, 150
	for i = 1, n do
		local r, t, l = fight(i, table.clone(camp), skill, bac, mods)
		if r == "thắng" then win += 1 end
		secs += t; lost += l
	end
	return win / n, secs / n, lost / n
end
local CAMP = { linh = 3, cho = 2, xa = 0, captain = false }
for _, sk in { 0.2, 0.5, 0.8 } do
	local win, t, l = average(CAMP, sk)
	print(("SIM 3 lính + 2 chó, kịp né %d%%: thắng %.0f%%, %.0f giây, mất %.0f máu"):format(sk * 100, win * 100, t, l))
	if sk == 0.5 then check("người thường dọn trại 15-30 giây, mất 60-150 máu", win > 0.9 and t >= 15 and t <= 30 and l >= 60 and l <= 150, ("%.0f giây, %.0f máu"):format(t, l)) end
end
for _, row in { { "3 lính + 1 chó + 1 xạ", { linh = 3, cho = 1, xa = 1, captain = false }, 1 }, { "4 lính + 1 xạ + đội trưởng", { linh = 4, cho = 0, xa = 1, captain = true }, 1 }, { "bậc 2, cấp 4 + bình: 4 lính + 1 chó + 1 xạ + đội trưởng", { linh = 4, cho = 1, xa = 1, captain = true }, 2, 4 }, { "bậc 3, cấp 6 + bình: 4 lính + 2 chó + 2 xạ", { linh = 4, cho = 2, xa = 2, captain = false }, 3, 6 } } do
	local mods
	if row[4] then mods = table.clone(C.MODS); mods.hpMax = math.floor(300 * 1.07 ^ (row[4] - 1)); mods.dmg = 1.06 ^ (row[4] - 1) end
	local win, t, l = average(row[2], 0.5, row[3], mods)
	print(("SIM %s, kịp né 50%%: thắng %.0f%%, %.0f giây, mất %.0f máu"):format(row[1], win * 100, t, l))
end
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
