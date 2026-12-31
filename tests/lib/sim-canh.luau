-- Mô phỏng 1-3 người đánh 1 kẻ canh mộ / kẻ săn bằng code luật thật (MobLogic + CombatLogic + NhanVatLogic), có kỹ năng, chiêu cuối, bình máu.
-- Người giả: né đúng với xác suất skill, thấy sắp trúng thì thôi vung, thấy vòng lửa thì bước ra (cũng theo skill). Bắn xa thì giữ khoảng cách.
local M = require("../../src/shared/MobConfig")
local ML = require("../../src/shared/MobLogic")
local C = require("../../src/shared/CombatConfig")
local L = require("../../src/shared/CombatLogic")
local H = require("../../src/shared/NhanVat")
local HL = require("../../src/shared/NhanVatLogic")
local K = require("../../src/shared/LootLogic")
L.HEROES, L.WEAPONS = H.TABLE, require("../../src/shared/Weapons")
local DK = require("../../src/shared/DoKhoLogic")
local S = {}
local DT = 1 / 60

-- hành trang của người đi đúng tầm. ngày 1: xuống hầm giữa ngày, cấp 4, chưa có đồ xịn. ngày 2: cấp 8, vũ khí Bạc.
-- Mốc cuối ngày ở NightConfig.who là 417 máu x1,33 và 510 máu x1,9, nên giữa ngày phải thấp hơn một chút
S.GEAR = { { level = 4, tier = 2 }, { level = 8, tier = 3 } }
function S.mods(id: string, day: number)
	local s = K.new(id)
	s.level, s.weapons[1].tier = S.GEAR[day].level, S.GEAR[day].tier
	return K.mods(s)
end

local PLAN = { TienPhong = { "light", "light", "light", "heavy" }, ThoSan = { "shot" }, ThoKhacAn = { "light", "light", "light", "heavy" }, KichSi = { "light", "light", "light", "heavy" } }

-- o = { kind, day, heroes = { tên... }, skill, seed, secs }. Trả về kết quả, giây, { máu mất / máu tối đa của từng người }, số liệu thêm
function S.fight(o)
	local s = o.seed * 7919 + 13
	local env = {}
	function env.rand() s = (s * 1103515245 + 12345) % 2147483648; return s / 2147483648 end
	local rand = env.rand
	function env.ground() return 0 end
	function env.wall() return nil end
	function env.see() return true end
	function env.shot(_, _, _, _, _, _, dist) return dist end
	function env.clear() return true end
	local n = #o.heroes
	local w = ML.world(n, 1, o.day, o.kho)
	local m = ML.add(w, o.kind, false, o.bac or math.min(3, o.day + 1), 0, 0, 0, 0, 0, o.manh) -- bac: ép bậc, manh: gắt hơn chừng này (boss bước 9)
	m.rieng, m.leash = true, 46
	if o.ban then -- boss đi cặp: đánh xong con này mới sang con kia
		local b = ML.add(w, o.ban, false, m.bac, 6, 0, 3, 0, 0, o.manh)
		b.rieng, b.leash, b.ban, m.ban = true, 46, m, b
	end
	local hw, men, people = HL.new(), {}, {}
	for i, id in o.heroes do
		local mods = o.mods and o.mods(id) or S.mods(id, o.day)
		mods.flasks = DK.flasks(mods.flasks, o.kho or 0)
		local a = i / n * 2 * math.pi
		local p = { player = i, x = math.sin(a) * 14, y = 0, z = -math.cos(a) * 14, dead = false }
		men[i] = { key = i, id = id, f = L.new(0, mods), dmg = mods.dmg, p = p, x = 0, y = 0, z = 0, yaw = 0, n = 0, lost = 0, far = id == "ThoSan", plans = {}, flee = {}, roll = nil, dir = rand() < 0.5 and 1 or -1 }
		people[i] = p
	end
	ML.engage(w, m, 1, 0, env, {})
	m.cool = 1.5
	local foe = { x = 0, y = 0, z = 0, radius = m.radius, ref = m, big = true }
	local foes = { foe }
	local strikes, now, info = {}, 0, { used = {}, stagger = 0, guard = 0, melee = 0 }
	local function see(ev)
		for _, e in ev do
			if e.type == "stagger" then info.stagger += 1 elseif e.type == "guard" then info.guard += 1 end
		end
	end
	local function land(hits)
		local fed = {}
		for _, h in hits do
			if m.state ~= "dead" then
				local who = men[h.by]
				if h.slow then m.slowTill = math.max(m.slowTill or 0, now + h.slow) end
				if h.damage > 0 or h.poise > 0 then
					local _, ev = ML.hurt(w, m, h.damage, h.poise, now, h.by, who and who.x, who and who.z, env)
					see(ev)
				end
				if h.kind == "skill" and who and not fed[h.by] then fed[h.by] = true; L.charge(who.f, "skill") end
			end
		end
	end
	while now < (o.secs or 120) do
		now += DT
		local decoys = {}
		for i, p in people do decoys[i] = p end
		for _, z in HL.decoys(hw, now) do table.insert(decoys, { player = z.key, x = z.x, y = z.y, z = z.z, dead = false, decoy = true }) end
		for _, e in ML.step(w, decoys, now, DT, env) do
			if e.type == "strike" then
				table.insert(strikes, { s = e.s, damage = e.damage, prev = {}, done = {}, parry = e.melee })
			elseif e.type == "fire" then
				for _, q in e.list do
					table.insert(strikes, { s = q, damage = e.damage, prev = {}, done = {} })
					for _, who in men do
						if rand() < o.skill then table.insert(who.flee, q) end
					end
				end
			elseif e.type == "to" then
				men[e.to.key].chay = rand() < o.skill
			elseif e.type == "toTan" then
				local who = men[e.to.key]
				who.chay = false
				if e.siet and not who.f.dead then
					local before = who.f.hp
					local res = L.takeHit(who.f, e.to.damage, now, false)
					who.lost += before - who.f.hp
					if res == "dead" then who.p.dead = true end
				end
			elseif e.type == "attack" then
				info.used[e.name] = (info.used[e.name] or 0) + 1
				local a = M.ATTACKS[e.name]
				if a.shape ~= "lua" and a.shape ~= "to" then
					for _, who in men do
						if rand() < o.skill then table.insert(who.plans, { at = e.hitAt, a = a }) end
					end
				end
			end
		end
		foe.x, foe.z = m.x, m.z
		for i = #strikes, 1, -1 do
			local r0, waiting = strikes[i], false
			for _, who in men do
				local f = who.f
				if not r0.done[who.key] and not f.dead then
					local rolling = now >= f.dodgeAt and now <= f.dodgeAt + C.DODGE.iframe
					local r, t = ML.testStrike(r0.s, now, who.x, who.z, false, r0.prev[who.key], rolling and who.fromX or nil, rolling and who.fromZ or nil)
					r0.prev[who.key] = now
					if r == "wait" then waiting = true else
						r0.done[who.key] = true
						if r == "hit" then
							local before = f.hp
							local res = L.takeHit(f, r0.damage, rolling and math.max(t, f.dodgeAt) or t, false)
							who.lost += before - f.hp
							if res == "dead" then who.p.dead = true end
						end
					end
				end
			end
			if not waiting or now - r0.s.t > 3 then table.remove(strikes, i) end
		end
		local alive = 0
		for _, who in men do alive += who.f.dead and 0 or 1 end
		if alive == 0 then return "chết", now, men, info end
		local allies = {}
		for _, who in men do if not who.f.dead then table.insert(allies, who) end end
		land((HL.step(hw, now, foes, allies)))
		for _, who in men do
			local f, p = who.f, who.p
			if f.dead then continue end
			local dx, dz = m.x - who.x, m.z - who.z
			local d = math.max(0.01, math.sqrt(dx * dx + dz * dz))
			who.yaw = math.atan2(-dx, -dz)
			-- né: canh đúng lúc đòn chạm tới mình
			local danger = math.huge
			for i = #who.plans, 1, -1 do
				local q = who.plans[i]
				local due = q.at + (q.a.speed and math.max(0, d - (q.a.front or 0)) / q.a.speed or 0)
				if m.state == "stagger" or m.state == "flinch" or now > due + 0.2 then table.remove(who.plans, i)
				elseif d <= q.a.range + 3 then
					danger = math.min(danger, due)
					if now >= due - 0.16 and L.start(f, "dodge", now) then
						local side = who.far and 0 or (rand() < 0.5 and 1 or -1) * 1.2
						local a = math.atan2(-dz, -dx) + side + (who.far and rand() - 0.5 or 0)
						who.roll, who.fromX, who.fromZ = { math.cos(a), math.sin(a) }, who.x, who.z
						table.remove(who.plans, i)
					end
				end
			end
			local out = nil -- đang đứng trong vòng lửa: bước ra
			for i = #who.flee, 1, -1 do
				local q = who.flee[i]
				local ox, oz = who.x - q.x, who.z - q.z
				local od = math.sqrt(ox * ox + oz * oz)
				if now > q.t then table.remove(who.flee, i)
				elseif now > q.from + 0.3 and od < q.cfg.range + 0.8 then out = od > 0.1 and { ox / od, oz / od } or { 1, 0 } end
			end
			if who.chay then out = { -dx / d, -dz / d } end
			local a = f.act
			local free = now >= f.stunUntil and not (a and now < a.freeAt)
			if a and a.kind == "dodge" and now < a.startAt + 0.45 and who.roll then
				who.x += who.roll[1] * C.DODGE.distance / 0.45 * DT; who.z += who.roll[2] * C.DODGE.distance / 0.45 * DT
			elseif free then
				if f.hp < f.hpMax * 0.4 and f.flasks > 0 and m.state ~= "windup" then L.start(f, "heal", now) end
				local kit = L.kit(f)
				local want = who.far and 24 or (kit.range.light - 1.2) + m.radius - 3
				local vx, vz = 0, 0
				if out then vx, vz = out[1], out[2]
				elseif d > want + (who.far and 8 or 0) then vx, vz = dx / d, dz / d
				elseif who.far and d < 15 then vx, vz = -dx / d + dz / d * who.dir * 0.7, -dz / d - dx / d * who.dir * 0.7 end
				local home = math.sqrt(who.x * who.x + who.z * who.z)
				if who.far and not out and home > 30 then vx, vz = -who.x / home - who.z / home * who.dir, -who.z / home + who.x / home * who.dir end -- vòng quanh sân, không kéo nó khỏi chỗ canh
				local v = math.sqrt(vx * vx + vz * vz)
				if v > 0 then who.x += vx / v * C.WALK_SPEED * DT; who.z += vz / v * C.WALK_SPEED * DT end
				local kind = PLAN[who.id][who.n % #PLAN[who.id] + 1]
				if f.ult >= 100 and (who.id ~= "ThoKhacAn" or #HL.seals(hw, who.key) >= 2) and (who.far or d < 12) then kind = "ult" elseif now >= f.skillAt and d < 12 then kind = "skill" end
				local mv = L.moveOf(f, kind, now)
				local near = kind == "shot" and d < 44 or d - m.radius < kit.range.light + (kind == "light" and 0.5 or 0) or kind == "ult" and who.far
				if not out and mv and near and now + mv.cancel < danger - 0.16 and f.stamina >= mv.cost + L.dodgeCost(f) and rand() < 0.14 then -- tay người: trễ chừng 0,1 giây
					if L.start(f, kind, now) and mv.damage and kind ~= "skill" and kind ~= "ult" then who.n += 1 end
				end
			end
			p.x, p.z = who.x, who.z
			L.tickHeal(f, now)
			a = f.act
			if a and not a.done and now >= a.hitAt then
				if a.kind == "skill" or a.kind == "ult" then
					a.done = true
					land((HL.cast(hw, who.id, a.kind, who, foes, allies, now)))
				elseif a.kind == "shot" then
					a.done = true
					local shot = HL.shoot(who, f, foes, function() return true end)
					local k = shot.pierce and H.LIST.ThoSan.Ban.pierce or 1
					for _ in shot.hits do land({ { damage = math.floor(a.damage * k + 0.5), poise = a.poise * k, by = who.key, kind = "shot" } }) end
					if #shot.hits > 0 then L.charge(f, "shot") end
				elseif a.move.damage then
					a.done = true
					local kit = L.kit(f)
					if #HL.ahead(foes, who, kit.range[a.kind], kit.dot[a.kind]) > 0 then
						land({ { damage = math.floor(a.damage * L.power(f, now) + 0.5), poise = a.poise, by = who.key, kind = a.kind } })
						L.charge(f, a.kind)
						info.melee += 1
					end
				end
			end
		end
		if o.log and math.floor(now) ~= math.floor(now - DT) then o.log(now, men[1], m) end
		if m.state == "dead" and m.ban and m.ban.state ~= "dead" then
			m = m.ban
			foe.x, foe.z, foe.radius, foe.ref = m.x, m.z, m.radius, m
		end
		if m.state == "dead" then return "thắng", now, men, info end
	end
	return "hết giờ", now, men, info
end

-- trung bình nhiều lượt: tỉ lệ thắng, giây, phần máu mất mỗi người (đã tính cả phần hồi bằng bình), số liệu đòn
function S.average(kind: string, day: number, heroes: { string }, skill: number, runs: number?, kho: number?)
	local count = runs or 40
	local win, secs, lost, used, more = 0, 0, 0, {}, { stagger = 0, guard = 0 }
	for i = 1, count do
		local r, t, men, info = S.fight({ kind = kind, day = day, heroes = heroes, skill = skill, seed = i, kho = kho })
		if r == "thắng" then win += 1 end
		secs += t / count
		for _, who in men do lost += who.lost / who.f.hpMax / #men / count end
		for k, v in info.used do used[k] = (used[k] or 0) + v end
		more.stagger += info.stagger / count
		more.guard += info.guard / count
	end
	return win / count, secs, lost, used, more
end

return S
