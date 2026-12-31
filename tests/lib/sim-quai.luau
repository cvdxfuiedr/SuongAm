-- Địa hình giả + mô phỏng 1 người dọn trại, dùng chung cho mobs.spec và các mobs-*.spec (mỗi spec 1 tiến trình cho nhanh).
local M = require("../../src/shared/MobConfig")
local L = require("../../src/shared/MobLogic")
local C = require("../../src/shared/CombatConfig")
local CL = require("../../src/shared/CombatLogic")
local S = {}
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

-- ===== mô phỏng: 1 người cấp 1 dọn trại. skill = tỉ lệ kịp né mỗi đòn nhắm vào mình =====
-- mods: chỉ số khi đã lên cấp (có thì được uống bình)
local function fight(seed, camp, skill, bac, mods, day, kho)
	local env = world(seed * 7919 + 13)
	local w = L.world(1, 1, day, kho)
	camp.x, camp.y, camp.z, camp.bac = 0, 0, 0, bac or 1
	local dot = camp.dot -- { { lúc ra, { { loại, đội trưởng } } } }: quái ra từng đợt, sống tới camp.toi là thắng (chuông lớn)
	if not dot then
		L.fill(w, { camp }, env)
	end
	local toiDot = 1
	local p = man(0, 34)
	local f, strikes, plans, now, started, blows = CL.new(0, mods), {}, {}, 0, nil, 0
	local lost, dodgeFrom = 0, nil
	local rollX, rollZ = 0, 0
	while now < 120 do
		now += DT
		if dot and dot[toiDot] and now >= dot[toiDot][1] then
			for _, q in dot[toiDot][2] do
				local a = env.rand() * 6.28
				local m = L.add(w, q[1], q[2] == true, bac or 1, p.x + math.cos(a) * 24, 0, p.z + math.sin(a) * 24, 0, 1)
				L.engage(w, m, "A", now, env, {})
				m.cool = now + 1.4
			end
			toiDot += 1
		end
		if dot and now >= camp.toi then
			return "thắng", now, lost, blows
		end
		for _, e in L.step(w, { p }, now, DT, env) do
			if e.type == "strike" then
				table.insert(strikes, { s = e.s, damage = e.damage, m = w.mobs[e.id] })
			elseif e.type == "attack" and w.mobs[e.id] then
				started = started or now
				local a, m = M.ATTACKS[e.name], w.mobs[e.id]
				local d = math.sqrt((p.x - m.x) ^ 2 + (p.z - m.z) ^ 2)
				if env.rand() < skill then table.insert(plans, { at = e.hitAt + (a.speed and math.max(0, d - (a.front or 0)) / a.speed or 0) - 0.15, m = m, reach = a.range + 2 }) end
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
		if not best and not dot then return "thắng", now - (started or now), lost, blows end
		best = best or { x = p.x, z = p.z - 1, radius = 1, state = "idle" }
		local rong = next(w.mobs) == nil
		local dx, dz = best.x - p.x, best.z - p.z
		local d = math.max(0.01, math.sqrt(dx * dx + dz * dz))
		local act = f.act
		if act and act.kind == "dodge" and now < act.startAt + 0.45 then
			p.x += rollX * C.DODGE.distance / 0.45 * DT; p.z += rollZ * C.DODGE.distance / 0.45 * DT
		elseif now >= f.stunUntil and not (act and now < act.freeAt) then
			if mods and f.hp < f.hpMax * 0.4 and f.flasks > 0 then CL.start(f, "heal", now) end
			if d > best.radius + 3.2 then p.x += dx / d * C.WALK_SPEED * DT; p.z += dz / d * C.WALK_SPEED * DT end
			if not rong and d < best.radius + 6 and f.stamina > 24 and env.rand() < 0.16 then CL.start(f, "light", now) end -- tay người: bấm trễ chừng 0,1 giây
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
local function average(camp, skill, bac, mods, day, kho, runs)
	local win, secs, lost, n = 0, 0, 0, runs or 150
	for i = 1, n do
		local r, t, l = fight(i, table.clone(camp), skill, bac, mods, day, kho)
		if r == "thắng" then win += 1 end
		secs += t; lost += l
	end
	return win / n, secs / n, lost / n
end
S.world, S.man, S.average = world, man, average

-- người cấp n mang theo bình
function S.level(n: number)
	local mods = table.clone(C.MODS)
	mods.hpMax = math.floor(300 * 1.07 ^ (n - 1))
	mods.dmg = 1.06 ^ (n - 1)
	return mods
end

-- chạy 1 dòng, in kết quả
function S.row(name: string, camp, skill: number, bac: number?, mods: any?, day: number?)
	local win, t, l = average(camp, skill, bac, mods, day)
	print(("SIM %s, kịp né %d%%: thắng %.0f%%, %.0f giây, mất %.0f máu"):format(name, skill * 100, win * 100, t, l))
	return win, t, l
end

return S
