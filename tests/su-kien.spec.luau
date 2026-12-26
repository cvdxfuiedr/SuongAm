-- Sự kiện trong ngày, quái gọi riêng, kẻ canh mộ. Chạy: D:\tools\luau\luau.exe tests\su-kien.spec.luau
local S = require("../src/shared/SuKienLogic")
local F = require("../src/shared/FogLogic")
local R = require("../src/shared/RunConfig")
local B = require("../src/shared/BoCucLogic")
local M = require("../src/shared/MobConfig")
local L = require("../src/shared/MobLogic")
local Q = require("./lib/sim-quai")
local Sim = require("./lib/sim-canh")
local world, man = Q.world, Q.man
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
local DT = 1 / 60
local NIGHT = R.DAY[#R.DAY].at
local function run(w, ps, from, to, env, fn)
	for i = 1, math.floor((to - from) / DT + 0.5) do
		local now = from + i * DT
		local ev = L.step(w, ps, now, DT, env)
		if fn then fn(now, ev) end
	end
end
local function many(ev, t) local n = 0; for _, e in ev do if e.type == t then n += 1 end end return n end

-- ===== chọn sự kiện =====
do
	local n, kinds, days, lua, same = 0, {}, {}, {}, true
	for seed = 1, 20000 do
		local a, b = S.pick(seed), S.pick(seed)
		same = same and (a == nil and b == nil or a ~= nil and b ~= nil and a.kind == b.kind and a.day == b.day and a.at == b.at)
		if a then
			n += 1
			kinds[a.kind] = (kinds[a.kind] or 0) + 1
			days[a.day] = (days[a.day] or 0) + 1
			if a.kind == "tanlua" then lua[a.at] = (lua[a.at] or 0) + 1 end
		end
	end
	check("cùng seed thì cùng sự kiện", same)
	check("khoảng 70% số trận có sự kiện", math.abs(n / 20000 - 0.7) < 0.015, n / 200 .. "%")
	local even = true
	for _, k in S.ORDER do even = even and math.abs((kinds[k] or 0) / n - 1 / 3) < 0.02 end
	check("3 loại đều nhau", even, ("%d %d %d"):format(kinds.xetang, kinds.tanlua, kinds.kesan))
	check("ngày 1 và ngày 2 đều nhau, không có ngày khác", math.abs(days[1] / n - 0.5) < 0.02 and days[1] + days[2] == n, days[1] .. "/" .. days[2])
	check("mưa tàn lửa rơi vào cả hai lúc", lua[S.MUA.at[1]] > 500 and lua[S.MUA.at[2]] > 500)
	check("seed 0, âm, lẻ, rất lớn không lỗi", pcall(function() for _, s in { 0, -5, 3.7, 2 ^ 40, 1e15 } do S.pick(s); S.route(s, { x = 0, z = 0, r = R.R1 }) end end))
	-- mọi sự kiện kết thúc trước khi đêm xuống
	local mua = S.MUA.at[2] + S.MUA.warn + S.MUA.secs + S.MUA.keep
	check("mưa tàn lửa xong trước đêm", mua < NIGHT, mua)
	check("kẻ săn bỏ đi trước đêm", S.SAN.at + S.SAN.warn + S.SAN.secs < NIGHT, S.SAN.at + S.SAN.warn + S.SAN.secs)
	-- lúc báo thì sương đang đứng yên, để không vừa chạy sương vừa bị săn
	local function still(at, secs)
		for _, e in R.DAY do
			if e.till and at < e.till and at + secs > e.at then return false end
		end
		return true
	end
	check("kẻ săn, tàn lửa: 45 giây đầu sương không thu", still(S.SAN.at, S.SAN.warn + 40) and still(S.MUA.at[1], 4 + 33) and still(S.MUA.at[2], S.MUA.warn + S.MUA.secs - 4))
end

-- ===== xe tang =====
do
	local worst, short, jump, turn = 0, 1e9, 0, 0
	for _, route in S.DUONG do
		local len = S.length(route)
		short, worst = math.min(short, len), math.max(worst, len)
		local px, pz = S.along(route, 0)
		for g = 0.5, len, 0.5 do
			local x, z = S.along(route, g)
			jump = math.max(jump, math.abs(math.sqrt((x - px) ^ 2 + (z - pz) ^ 2) - 0.5))
			px, pz = x, z
			local d = math.abs(S.heading(route, g) - S.heading(route, g - 0.5)) % (2 * math.pi)
			turn = math.max(turn, math.min(d, 2 * math.pi - d))
		end
		local _, _, _, over = S.along(route, len + 1)
		check("đi hết đường thì dừng ở cuối", over and select(1, S.along(route, 1e6)) == route[#route][1])
	end
	check("xe đi đều, không nhảy", jump < 0.26, jump)
	check("xe quay từ từ ở khúc cua", math.deg(turn) < 25, ("%.0f độ mỗi nửa stud"):format(math.deg(turn)))
	check("xe đi hết đường trước khi sương vòng 1 khép", S.XE.at + worst / S.XE.speed < 450, ("%.0f giây, đường %.0f-%.0f stud"):format(S.XE.at + worst / S.XE.speed, short, worst))
	-- xe chọn chiều theo vòng sương: tính xem được bao lâu trong vùng sáng
	local SAN = B.SAN_BOSS
	local lit, seenAt, low = 0, 0, 1e9
	local N = 600
	for seed = 1, N do
		local site = SAN[seed % #SAN + 1]
		local plan = F.plan(R.daySeed(seed, 1), { x = 0, z = 0 }, { x = site[1], z = site[2] })
		local route = S.route(seed, plan.rings[2])
		local out = nil
		for t = S.XE.at, 445 do
			local st = F.at(plan, t)
			local x, z = S.along(route, (t - S.XE.at) * S.XE.speed)
			if F.outside(st, x, z) > S.XE.fog then out = t; break end
		end
		local secs = (out or 445) - S.XE.at
		lit += secs
		low = math.min(low, secs)
		if secs >= 240 then seenAt += 1 end
	end
	check("xe tang ở trong vùng sáng đủ lâu để tìm và đánh", low >= 180 and seenAt / N > 0.95, ("trung bình %.0f giây, ít nhất %.0f, %.0f%% trận trên 240 giây"):format(lit / N, low, seenAt / N * 100))
end

-- ===== tàn lửa, kẻ săn chọn chỗ =====
do
	local function out(seed)
		local rand, list = S.rng(seed, 4), {}
		for _ = 1, 30 do
			local x, z = S.ember(rand, { { x = 0, z = 0 }, { x = 100, z = 0, dead = true } }, function(px, pz) return pz < 15 end)
			table.insert(list, { x, z })
		end
		return list
	end
	local a, b, same, inside = out(5), out(5), true, true
	for i, p in a do
		same = same and p[1] == b[i][1] and p[2] == b[i][2]
		inside = inside and (p[1] == nil or p[2] < 15 and math.sqrt(p[1] ^ 2 + p[2] ^ 2) <= S.MUA.near + 0.01)
	end
	check("tàn lửa: cùng seed cùng chỗ, chỉ rơi quanh người còn sống, đúng vùng cho phép", same and inside)
	check("không còn ai đứng thì không rơi", S.ember(S.rng(1, 4), { { x = 0, z = 0, dead = true } }, function() return true end) == nil)
	check("không có chỗ hợp lệ thì thôi", S.ember(S.rng(1, 4), { { x = 0, z = 0 } }, function() return false end) == nil)
	check("vòng báo đủ thời gian bước ra", S.MUA.r / 14 < S.MUA.tell * 0.6, S.MUA.r / 14)
	local p1, p2, p3 = { id = 11, x = 0, z = 0 }, { id = 7, x = 50, z = 0 }, { id = 30, x = 200, z = 0 }
	local ok, who = true, {}
	for seed = 1, 300 do
		local x, y = S.hunted(seed, { p1, p2, p3 }), S.hunted(seed, { p3, p1, p2 })
		ok = ok and x == y
		who[x.id] = (who[x.id] or 0) + 1
	end
	check("kẻ săn: thứ tự vào game không đổi người bị nhắm, ai cũng có thể bị", ok and who[11] > 60 and who[7] > 60 and who[30] > 60)
	p2.dead = true
	check("không nhắm người đã gục", S.hunted(3, { p2 }) == nil and S.hunted(3, { p1, p2 }) == p1)
	check("con mồi gục: đổi sang đồng đội gần, xa quá thì bỏ đi", S.nextPrey(0, 0, { p1, p2, p3 }) == p1 and S.nextPrey(400, 0, { p1, p2, p3 }) == nil and S.nextPrey(0, 0, { p2 }) == nil)
end

-- ===== quái gọi riêng: chỗ đứng, trần số lượng =====
do
	local env = world(3)
	local x, y, z = L.spot(0, 0, 0, 2, env)
	check("chỗ trống thì đứng đúng chỗ", x == 0 and y == 0 and z == 0)
	function env.clear(px, _, pz, r) return math.abs(px) > 6 + r or math.abs(pz) > 6 + r end
	x, y, z = L.spot(0, 0, 0, 2, env)
	check("kẹt trong tường thì dời ra ngoài", x ~= nil and (math.abs(x) > 8 or math.abs(z) > 8), x and ("%.1f %.1f"):format(x, z))
	function env.clear() return false end
	check("quanh đó toàn tường thì không gọi", L.spot(0, 0, 0, 2, env) == nil)
	local env2 = world(4, { walls = { { -40, 4, 40, 5 } } })
	function env2.clear(px, _, pz) return pz > 5 end
	check("chỉ bên kia tường mới trống thì không gọi", L.spot(0, 0, 0, 2, env2) == nil)

	local e3 = world(9)
	local w = L.world(1)
	local camps = {}
	for i = 1, 12 do table.insert(camps, { x = i * 60, y = 0, z = 0, bac = 1, linh = 5, cho = 2, xa = 1 }) end
	local n = L.fill(w, camps, e3)
	local people = { man(0, 0) }
	local ok, gone = L.makeRoom(w, people)
	local total = 0
	for _ in w.mobs do total += 1 end
	check("map đã đủ 60: bớt 1 con đang nghỉ ở xa rồi mới gọi", n == M.MAX_TOTAL and ok and gone and gone.x > 60 and total == M.MAX_TOTAL - 1, total)
	-- gọi thêm 20 con riêng: không bao giờ quá 60
	local top = 0
	for i = 1, 20 do
		if L.makeRoom(w, people) then
			local m = L.add(w, "CanhMoBua", false, 2, 20 + i, 0, 30, 0, -i)
			m.rieng = true
		end
		local c = 0
		for _ in w.mobs do c += 1 end
		top = math.max(top, c)
	end
	check("gọi riêng không phá trần 60 con", top <= M.MAX_TOTAL, top)
	local most, mine = 0, 0
	run(w, people, 0, 3, e3, function()
		most = math.max(most, #w.active)
		mine = 0
		for _, m in w.active do if m.rieng then mine += 1 end end
	end)
	check("không quá 25 con thức, quái gọi riêng luôn được thức", most <= M.MAX_AWAKE and mine == 20, most .. ", riêng " .. mine)
	for _, m in table.clone(w.mobs) do L.remove(w, m) end
	check("bỏ hết thì sạch, bỏ lần nữa không lỗi", next(w.mobs) == nil and not L.remove(w, { id = 1 }))
	-- toàn quái ở sát người thì không cho con nào biến mất trước mắt
	local w2 = L.world(1)
	for i = 1, M.MAX_TOTAL do L.add(w2, "LinhDaoNgu", false, 1, i % 8, 0, i // 8, 0, 1) end
	check("không có con nào ở xa để bớt thì từ chối", (L.makeRoom(w2, people)) == false)
end

-- ===== kẻ canh mộ =====
do
	local names = { "CanhMoBua", "CanhMoKiem", "CanhMoDen" }
	for _, kind in names do
		local n, slow = 0, 1e9
		for a in M.KINDS[kind].attacks do
			local name = a
			while name do
				n += 1
				slow = math.min(slow, M.ATTACKS[name].windup)
				name = M.ATTACKS[name].next
			end
		end
		check(kind .. ": 3-5 đòn, báo trước ít nhất 0,55 giây", n >= 3 and n <= 5 and slow >= 0.55, n .. " đòn, nhanh nhất " .. slow)
	end
	-- đỡ chuẩn thì mất 20 điểm trụ, đủ số lần thì phá thế, choáng 3 giây
	for _, kind in names do
		local env = world(6)
		local w = L.world(1)
		local m = L.add(w, kind, false, 2, 0, 0, 0, 0, 1)
		m.rieng, m.leash = true, 46
		local t, n = 0, 0
		while m.state ~= "stagger" and n < 10 do
			t += 0.5; n += 1
			L.hurt(w, m, 0, M.PARRY_POISE, t, "A", 0, -5, env)
		end
		check(kind .. ": đỡ chuẩn " .. math.ceil(M.KINDS[kind].poise / M.PARRY_POISE) .. " lần thì phá thế", n == math.ceil(M.KINDS[kind].poise / M.PARRY_POISE) and math.abs(m.untilT - t - M.BIG_STAGGER) < 0.01, n)
		check(kind .. ": đang choáng thì ăn thêm 50%", (L.hurt(w, m, 20, 0, t + 0.1, "A", 0, -5, env)) == 30)
	end
	-- kẻ cầm kiếm gạt đòn nhẹ phía trước, không gạt đòn nặng, đòn sau lưng, tên từ xa
	do
		local function try(poise, x, z)
			local env = world(2)
			function env.rand() return 0 end -- luôn muốn gạt
			local w = L.world(1)
			local m = L.add(w, "CanhMoKiem", false, 1, 0, 0, 0, 0, 1)
			m.state, m.target = "chase", "A"
			local dealt, ev = L.hurt(w, m, 20, poise, 50, "A", x, z, env)
			return dealt, many(ev, "guard")
		end
		local cut = 20 * (1 - M.KINDS.CanhMoKiem.block.cut)
		local d1, g1 = try(5, 0, -6)
		local d2, g2 = try(16, 0, -6)
		local d3, g3 = try(5, 0, 6)
		local d4, g4 = try(5, 0, -30)
		check("gạt đòn nhẹ trước mặt", g1 == 1 and math.abs(d1 - cut) < 0.01, d1)
		check("đòn nặng, đánh sau lưng, bắn từ xa thì không gạt được", g2 == 0 and g3 == 0 and g4 == 0 and d2 == 20 and d3 == 20 and d4 == 20, ("%g %g %g"):format(d2, d3, d4))
	end
	-- kẻ cầm đèn: vòng lửa báo trước, đứng yên thì trúng, bước ra thì thoát, có đòn khi bị áp sát
	do
		local env = world(8)
		local w = L.world(1)
		local m = L.add(w, "CanhMoDen", false, 2, 0, 0, 0, 0, 1)
		m.rieng, m.leash = true, 46
		local p = man(0, -20)
		local fires, late, hit, lead = 0, 1e9, 0, 1e9
		run(w, { p }, 0, 40, env, function(now, ev)
			for _, e in ev do
				if e.type == "fire" then
					fires += 1
					for _, s in e.list do
						lead = math.min(lead, s.t - now)
						if L.testStrike(s, s.t, p.x, p.z, false) == "hit" then hit += 1 end
						late = math.min(late, s.t - s.from)
					end
				end
			end
		end)
		check("thả lửa: vòng báo ít nhất 0,9 giây, đứng yên thì trúng", fires >= 3 and late >= 0.9 and lead >= 0.9 and hit >= fires, ("%d lượt, báo %.2f giây, trúng %d"):format(fires, late, hit))
	end
	-- canh một chỗ: kéo ra xa thì quay về, đầy máu
	do
		local env = world(12)
		local w = L.world(1)
		local m = L.add(w, "CanhMoBua", false, 2, 0, 0, 0, 0, 1)
		m.rieng, m.leash = true, 46
		local p = man(0, -20)
		local far = 0
		run(w, { p }, 0, 3, env)
		L.hurt(w, m, 200, 0, 3, "A", p.x, p.z, env)
		run(w, { p }, 3, 40, env, function() p.z -= 11 * DT; far = math.max(far, math.sqrt(m.x ^ 2 + m.z ^ 2)) end)
		check("kéo ra khỏi sân thì bỏ, về chỗ, hồi đầy máu", far < 46 + 4 and m.hp == m.maxHp and math.sqrt(m.x ^ 2 + m.z ^ 2) < 14, ("xa nhất %.0f"):format(far))
	end
end

-- ===== kẻ săn chỉ bám 1 người, lính hộ tống chỉ đánh khi bị đánh =====
do
	local env = world(21)
	local w = L.world(2)
	local m = L.add(w, "KeSan", false, 2, 0, 0, 0, 0, 1)
	m.rieng, m.only = true, "B"
	local a, b = man(6, 0), man(0, -70)
	a.player, b.player = "A", "B"
	local wrong = false
	run(w, { a, b }, 0, 12, env, function() wrong = wrong or m.target == "A" end)
	check("kẻ săn bỏ qua người đứng sát, tìm đúng con mồi", not wrong and m.target == "B" and math.sqrt((m.x - b.x) ^ 2 + (m.z - b.z) ^ 2) < 16)
	b.z = -200 -- xa hơn M.AWAKE thì nó ngủ, server/SuKien đưa nó nhảy tới gần
	run(w, { a, b }, 12, 40, env)
	check("con mồi chạy xa 130 stud vẫn đuổi, không quay về", m.z < -180 and m.hp == m.maxHp, ("%.0f"):format(m.z))
	b.dead = true
	run(w, { a, b }, 40, 44, env, function() wrong = wrong or m.target == "A" end)
	check("con mồi gục thì đứng lại đợi lệnh, không tự nhắm người khác", not wrong and m.target ~= "A")

	local env2 = world(22)
	local w2 = L.world(1)
	local guards = {}
	for i = -1, 1 do
		local g = L.add(w2, "LinhDaoNgu", false, 2, i * 5, 0, 0, 0, 900)
		g.rieng, g.march, g.leash, g.hyaw = true, true, 60, 0
		table.insert(guards, g)
	end
	local p = man(4, -20)
	local z, calm, lag = 0, true, 0
	local function ride(now)
		z -= S.XE.speed * DT
		for i, g in guards do g.hx, g.hz = (i - 2) * 5, z end
		for _, g in guards do lag = math.max(lag, math.sqrt((g.x - g.hx) ^ 2 + (g.z - g.hz) ^ 2)) end
	end
	run(w2, { p }, 0, 10, env2, function(now)
		ride(now)
		p.z = z - 12 -- đi ngay trước xe
		for _, g in guards do calm = calm and g.state == "idle" end
	end)
	check("lính hộ tống đi theo xe, không gây sự", calm and lag < 6, ("lệch nhiều nhất %.1f stud"):format(lag))
	L.hurt(w2, guards[1], 5, 1, 10, p.player, p.x, p.z, env2)
	run(w2, { p }, 10, 11.5, env2)
	local up = 0
	for _, g in guards do if g.state ~= "idle" then up += 1 end end
	check("đánh 1 lính thì cả đoàn quay lại", up == 3, up)
	p.x = 300
	run(w2, { p }, 11.5, 40, env2)
	local back = true
	for _, g in guards do back = back and g.state == "idle" and math.sqrt((g.x - g.hx) ^ 2 + (g.z - g.hz) ^ 2) < 4 end
	check("người bỏ chạy thì lính về lại bên xe", back)
	-- xe ở xa mọi người: lính vẫn theo kịp dù không được tính
	run(w2, { p }, 40, 60, env2, ride)
	p.x, p.z = 2000, 2000
	run(w2, { p }, 60, 80, env2, ride)
	local off = 0
	for _, g in guards do off = math.max(off, math.sqrt((g.x - g.hx) ^ 2 + (g.z - g.hz) ^ 2)) end
	check("không ai ở gần thì lính vẫn đi theo xe", off < 6, ("%.1f"):format(off))
end

-- ===== cân bằng: 1 kẻ canh mộ, người né đúng 70% =====
do
	local TEAMS = { { "TienPhong" }, { "ThoSan" }, { "ThoKhacAn" }, { "KichSi" }, { "KichSi", "TienPhong" }, { "KichSi", "ThoSan", "ThoKhacAn" } }
	for _, kind in { "CanhMoBua", "CanhMoKiem", "CanhMoDen", "KeSan" } do
		for day = 1, 2 do
			local out, ok = {}, true
			for _, team in TEAMS do
				local win, secs, lost = Sim.average(kind, day, team, 0.7, 24)
				table.insert(out, ("%.0f"):format(secs) .. (win < 1 and ("(thua %.0f%%)"):format(100 - win * 100) or ""))
				-- kẻ săn chỉ ở lại 60 giây nên cho dài hơn một chút
				ok = ok and win >= 0.95 and secs >= (kind == "KeSan" and 23 or 25) - 0.5 and secs <= (kind == "KeSan" and 45 or 40) + 0.5 and lost > 0.04 and lost < 0.6
			end
			check(("%s ngày %d, né 70%%: 25-40 giây"):format(kind, day), ok, table.concat(out, " ") .. " giây (4 nhân vật, 2 người, 3 người)")
		end
	end
end

print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
