-- Bước 3: gục, cứu, dậy (DownLogic + CombatLogic.wake), quái theo số người, và mô phỏng boss đêm với 1 / 2 / 3 người.
local C = require("../src/shared/CombatConfig")
local L = require("../src/shared/CombatLogic")
local B = require("../src/shared/BossConfig")
local BL = require("../src/shared/BossLogic")
local D = require("../src/shared/DownLogic")
local R = require("../src/shared/RunConfig")
local M = require("../src/shared/MobConfig")
local ML = require("../src/shared/MobLogic")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
local function near(a, b, e) return math.abs(a - b) < (e or 1e-6) end
local function with(t)
	local m = table.clone(C.MODS)
	for k, v in t do m[k] = v end
	return m
end

-- ===== điểm cứu =====
do
	local function hits(count, kind)
		local r, n = D.new(count, 0, false), 0
		repeat n += 1 until D.hit(r, kind, n * 0.4) or n > 99
		return n
	end
	check("đòn nhẹ cần để gọi dậy: 6 / 12 / 22", hits(1, "light") == 6 and hits(2, "light") == 12 and hits(3, "light") == 22 and hits(9, "light") == 22)
	check("đòn nặng cần để gọi dậy: 3 / 6 / 10", hits(1, "heavy") == 3 and hits(2, "heavy") == 6 and hits(3, "heavy") == 10)
	local r = D.new(1, 0, false)
	check("né, uống bình không cộng điểm", not D.hit(r, "dodge", 1) and not D.hit(r, "heal", 1) and r.points == 0)
	for i = 1, 3 do D.hit(r, "light", i) end
	D.step(r, 3 + D.HOLD, false)
	check("ngừng chưa quá 4 giây thì giữ điểm", r.points == 30 and near(D.frac(r), 0.5), r.points)
	D.step(r, 3 + D.HOLD + 1, false)
	check("quá 4 giây thì tụt 10 điểm mỗi giây", near(r.points, 20), r.points)
	D.step(r, 90, false)
	check("tụt không xuống dưới 0", r.points == 0)
	local q = D.new(1, 0, false)
	D.hit(q, "heavy", 0)
	D.step(q, D.HOLD + 1, false) -- server khựng: 1 nhịp dài 5 giây chỉ tụt 1 giây
	check("khựng server không tụt điểm oan", near(q.points, D.GAIN.heavy - D.DECAY), q.points)
end
-- ===== giờ chờ cứu =====
do
	local function last(timed, fog)
		local r, t = D.new(1, 100, timed), 100
		while t < 200 do t += 0.2; if D.step(r, t, fog) then return t - 100 end end
		return nil
	end
	check("ban ngày chờ được 20 giây", near(last(true, false), D.SECS, 0.21), last(true, false))
	check("nằm trong sương thì còn một nửa", near(last(true, true), D.SECS / D.FOG_MULT, 0.21), last(true, true))
	check("ban đêm không đếm giờ", last(false, true) == nil)
	local r = D.new(1, 0, true)
	D.step(r, 10, false); D.step(r, 14, true)
	check("vào sương giữa chừng thì chỉ phần sau chạy nhanh", near(r.left, D.SECS - 10 - 8), r.left)
	-- đủ điểm đúng lúc hết giờ: Fight chấm đòn trước rồi mới đếm giờ nên vẫn kịp
	local k = D.new(1, 0, true)
	for _ = 1, 5 do D.hit(k, "light", D.SECS - 1) end
	check("đòn cuối trúng đúng lúc hết giờ thì vẫn đủ điểm", D.hit(k, "light", D.SECS) and D.frac(k) == 1)
end
check("tầm cứu: với tới người nằm, không xa hơn tầm đánh boss", D.reach(C.RANGE.light) > 6 and D.reach(C.RANGE.light) <= C.RANGE.light, D.reach(C.RANGE.light))

-- ===== dậy tại chỗ =====
do
	local f = L.new(0, with({ hpMax = 417, flasks = 4, cut = 0.2 }))
	f.flasks = 1
	L.start(f, "light", 1)
	L.setSprint(f, true, 2)
	local r = L.takeHit(f, 9999, 5, false)
	check("hết máu thì không đứng, không làm gì được", r == "dead" and f.dead and select(2, L.start(f, "light", 9)) == "dead" and not L.guardDown(f, 9))
	check("đang nằm thì không trúng đòn, không uống bình", (L.takeHit(f, 50, 9, true)) == "none" and select(2, L.start(f, "heal", 9)) == "dead")
	L.wake(f, 10, D.WAKE_HP, D.WAKE_INVULN)
	check("dậy với nửa máu, giữ bình và chỉ số", not f.dead and f.hp == 209 and f.flasks == 1 and f.mods.cut == 0.2 and f.hpMax == 417, f.hp)
	check("dậy thì thể lực đầy, hết choáng, không còn việc dở", f.stamina == C.STAMINA and f.act == nil and not f.guard and not f.sprint and f.stunUntil <= 10)
	check("vừa dậy không trúng đòn trong 1,5 giây", (L.takeHit(f, 60, 11.49, false)) == "invuln" and (L.takeHit(f, 60, 11.51, false)) == "hit")
	-- đòn chấm lùi giờ (trễ mạng) rơi vào trước lúc dậy cũng không được tính
	local g = L.new(0)
	L.drain(g, 1e9)
	L.wake(g, 10, D.WAKE_HP, D.WAKE_INVULN)
	check("đòn cũ chấm muộn không trúng người vừa dậy", (L.takeHit(g, 60, 9.9, false)) == "invuln")
	local a = L.start(g, "light", 10.05)
	check("dậy là đánh được ngay, từ đòn 1", a and a.step == 1)
	L.settle(g, 12)
	check("không được cộng dồn thể lực lúc nằm", g.stamina <= C.STAMINA)
	L.drain(g, 1e9)
	check("gục lại được", g.dead)
end

-- ===== quái theo số người, đổi giữa ngày =====
do
	local w = ML.world(1)
	local a, b, c = ML.add(w, "LinhDaoNgu", false, 2, 0, 0, 0, 0, 1), ML.add(w, "LinhDaoNgu", true, 1, 0, 0, 0, 0, 1), ML.add(w, "ChoTro", false, 1, 0, 0, 0, 0, 1)
	local a1, b1, dmg1 = a.maxHp, b.maxHp, b.dmg
	b.hp = b.maxHp * 0.25
	c.state, c.hp = "dead", 0
	ML.setTeam(w, 3)
	local fresh = ML.add(ML.world(3), "LinhDaoNgu", false, 2, 0, 0, 0, 0, 1)
	check("thêm người: máu và sát thương bằng con sinh ra lúc đủ người", a.maxHp == fresh.maxHp and a.hp == a.maxHp and near(a.dmg, fresh.dmg) and a.maxHp > a1, a1 .. " -> " .. a.maxHp)
	check("con đang bị thương giữ phần trăm máu", near(b.hp / b.maxHp, 0.25) and near(b.dmg / dmg1, M.TEAM.dmg[3]))
	check("con đã chết không sống lại", c.hp == 0)
	ML.setTeam(w, 1)
	check("bớt người thì về như cũ", a.maxHp == a1 and b.maxHp == b1 and near(b.dmg, dmg1) and near(b.hp / b.maxHp, 0.25))
	ML.setTeam(w, 7)
	check("đông hơn bảng thì dùng số cuối", a.maxHp == fresh.maxHp)
end

-- ===== mô phỏng boss đêm =====
-- Giống tests/combat.spec.luau (né đúng với xác suất skill, đánh lúc boss hở), thêm: boss nhắm người gần nhất, ai không nằm trong
-- đường đòn thì cứ đánh, có người gục thì người đứng gần nhất chạy tới đánh dậy. o.revive = false: gục là nằm luôn.
-- o.stand: "chum" cả đội dồn một phía (đòn nào cũng dính cả), còn lại mỗi người vào từ một hướng ngẫu nhiên. Người thật nằm giữa hai kiểu này.
local FARM = with({ hpMax = 417, dmg = 1.33, flasks = 4 }) -- người farm vừa phải
local function sim(seed, skill, n, o)
	local s = seed
	local function rand() s = (s * 1103515245 + 12345) % 2147483648; return s / 2147483648 end
	local b, now, dt = BL.new(0, 0, 0, n, 0), 0, 1 / 60
	b.maxHp *= R.BOSS_HP * (o.mult and o.mult / B.HP_MULT[n] or 1)
	b.hp = b.maxHp
	local team, strikes, stat = {}, {}, { downs = 0, saves = 0 }
	for i = 1, n do
		local a = (i - 1) / n * 2 * math.pi
		if n > 1 then a = o.stand == "chum" and i * 0.4 or rand() * 2 * math.pi end
		team[i] = { f = L.new(0, FARM), x = math.sin(a) * 12, z = math.cos(a) * 12, downs = 0 }
	end
	while now < 900 do
		now += dt
		local up = {}
		for _, m in team do if not m.f.dead then table.insert(up, m) end end
		for _, e in BL.step(b, up, now, dt, rand) do
			if e.type == "strike" then
				table.insert(strikes, { e = e, done = {} })
			elseif e.type == "attack" then
				local a, aim, best = B.ATTACKS[e.name], b.yaw, nil
				for _, m in up do
					local d = math.sqrt((m.x - b.x) ^ 2 + (m.z - b.z) ^ 2)
					if not best or d < best then best, aim = d, BL.yawTo(m.x - b.x, m.z - b.z) end
				end
				for _, m in up do
					local dx, dz = m.x - b.x, m.z - b.z
					local d, off = math.sqrt(dx * dx + dz * dz), math.abs(BL.angleDiff(aim, BL.yawTo(dx, dz)))
					local danger = a.shape == "ring" or a.shape == "cone" and off < a.half + 0.3 or a.shape == "lane" and off < 1.5 and math.sin(off) * d < a.half + 2
					if danger then m.plan = e.hitAt + (a.shape == "ring" and d / a.speed or 0) - (rand() < skill and 0.15 or 0.7) end
					m.busy = danger and e.hitAt or nil
				end
			end
		end
		for _, m in up do
			if m.plan and now >= m.plan and (L.start(m.f, "dodge", now) or now > m.plan + C.BUFFER) then m.plan = nil end
		end
		for i = #strikes, 1, -1 do
			local k, waiting = strikes[i], false
			for _, m in up do
				if not k.done[m] and not m.f.dead then
					local r = BL.testStrike(k.e, now, m.x, m.z, false)
					if r == "wait" then
						waiting = true
					else
						k.done[m] = true
						if r == "hit" and L.takeHit(m.f, B.ATTACKS[k.e.name].damage, now, true) == "dead" then
							m.downs += 1; stat.downs += 1
							m.plan, m.down = nil, D.new(m.downs, now, false)
						end
					end
				end
			end
			if not waiting then table.remove(strikes, i) end
		end
		local standing, fallen = 0, nil
		for _, m in team do
			if m.f.dead then
				D.step(m.down, now, false)
				if o.selfWake and n == 1 and not m.used then m.used, m.wakeAt = true, now + D.SELF_WAKE end
				if m.wakeAt and now >= m.wakeAt then m.wakeAt = nil; L.wake(m.f, now, D.WAKE_HP, D.WAKE_INVULN) end
				if not fallen or D.frac(m.down) > D.frac(fallen.down) then fallen = m end
			end
			if not m.f.dead or m.wakeAt then standing += 1 end
		end
		if standing == 0 then return "thua", now, stat, b.hp / b.maxHp end
		if fallen and (not fallen.f.dead or o.revive == false) then fallen = nil end
		local saver, sd = nil, nil
		if fallen then
			for _, m in team do
				local d = (m.x - fallen.x) ^ 2 + (m.z - fallen.z) ^ 2
				if not m.f.dead and (not sd or d < sd) then saver, sd = m, d end
			end
		end
		local open = b.state == "recover" or b.state == "stagger" or b.state == "roar"
		for _, m in team do
			local f = m.f
			if not f.dead then
				local goal, stop = b, 7.5
				if m == saver then goal, stop = fallen, D.reach(C.RANGE.light) - 1 end
				local dx, dz = goal.x - m.x, goal.z - m.z
				local d = math.sqrt(dx * dx + dz * dz)
				if d > stop then m.x += dx / d * C.WALK_SPEED * dt; m.z += dz / d * C.WALK_SPEED * dt end
				L.tickHeal(f, now)
				local free = open or (b.state ~= "chase" and not m.plan and not (m.busy and now < m.busy + 0.3)) -- boss đang bận với người khác
				local close = d < stop + 1.5
				if free and f.hp < 130 and f.flasks > 0 then L.start(f, "heal", now)
				elseif m ~= saver and close and b.state == "stagger" and not b.finished then if L.start(f, "finish", now) then b.finished = true end
				elseif close and f.stamina > 35 and (free and (open or rand() < 0.05) or (b.state == "chase" and rand() < 0.05)) then
					local a = L.start(f, "light", now)
					if a then a.save = m == saver and fallen or nil end
				end
				local a = f.act
				if a and a.move.damage and not a.done and now >= a.hitAt then
					a.done = true
					if a.save then
						if a.save.f.dead and D.hit(a.save.down, a.kind, now) then
							stat.saves += 1
							L.wake(a.save.f, now, D.WAKE_HP, D.WAKE_INVULN)
						end
					else
						for _, e in BL.hurt(b, a.damage, a.poise, now) do if e.type == "bossDead" then return "thắng", now, stat, 0 end end
					end
				end
			end
		end
	end
	return "hết giờ", now, stat, b.hp / b.maxHp
end
local function rate(skill, n, o)
	o = o or {}
	local runs, win, tsum, downs, saves = o.runs or 150, 0, 0, 0, 0
	for i = 1, runs do
		local r, t, st = sim(i * 7919, skill, n, o)
		if r == "thắng" then win += 1; tsum += t end
		downs += st.downs; saves += st.saves
	end
	return win / runs, win > 0 and tsum / win or 0, downs / runs, saves / runs
end
do
	local w, t = rate(0.7, 1)
	print(("ĐỘI 1 người: thắng %.0f%%, %.0f giây"):format(w * 100, t))
	check("một mình: độ khó như bước 2 (khoảng 70%)", w >= 0.6 and w <= 0.8, w)
	print(("ĐỘI 1 người, có 1 lần tự dậy: thắng %.0f%%"):format(rate(0.7, 1, { selfWake = true }) * 100))
	for n = 2, 3 do
		local w1, t1, d1, s1 = rate(0.7, n, { stand = "chum" })
		local w2, t2, d2, s2 = rate(0.7, n)
		local win = (w1 + w2) / 2
		print(("ĐỘI %d người: dồn một phía thắng %.0f%% / %.0f giây, tản ra thắng %.0f%% / %.0f giây | gục %.1f, cứu %.1f lần mỗi trận"):format(n, w1 * 100, t1, w2 * 100, t2, (d1 + d2) / 2, (s1 + s2) / 2))
		check(n .. " người cùng trình: thắng 65-85%", win >= 0.65 and win <= 0.85, win)
		check(n .. " người: trận 100-200 giây", t1 >= 100 and t1 <= 200 and t2 >= 100 and t2 <= 200)
		check(n .. " người: có gục và có cứu được", s1 + s2 > 0 and d1 + d2 > 0)
	end
end

print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
