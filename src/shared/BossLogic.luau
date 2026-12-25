-- Bộ não Kẻ Gác Chuông + hình học đòn đánh. Hàm thuần (toạ độ x, z là số), test được bằng luau CLI.
-- Quy ước hướng: yaw = 0 nhìn về -Z, giống CFrame.Angles(0, yaw, 0).
local B = script and require(script.Parent.BossConfig) or require("./BossConfig")
local L = {}

function L.forward(yaw: number): (number, number)
	return -math.sin(yaw), -math.cos(yaw)
end

function L.yawTo(dx: number, dz: number): number
	return math.atan2(-dx, -dz)
end

function L.angleDiff(a: number, b: number): number
	return (b - a + math.pi) % (2 * math.pi) - math.pi
end

function L.new(x: number, z: number, yaw: number, players: number, now: number)
	local hp = B.HP * B.HP_MULT[math.clamp(players, 1, #B.HP_MULT)]
	return {
		x = x, z = z, yaw = yaw, hp = hp, maxHp = hp, poise = B.POISE, lastHitAt = -1e9,
		phase = 1, roarDue = false, state = "wake", untilT = now + B.WAKE,
		atk = nil, last = nil, repeats = 0, seq = 0,
	}
end

function L.windupOf(b, name: string, isCombo: boolean?): number
	local a = B.ATTACKS[name]
	local w = a.windup
	if isCombo then
		w = B.ATTACKS.QuetVong.comboWindup
	end
	if b.phase == 2 then
		w *= B.PHASE2_SPEED
	end
	return math.max(B.MIN_WINDUP, w)
end

function L.choose(b, dist: number, rand: () -> number): string?
	local row
	for _, r in B.CHOICES do
		if dist <= r.upTo then
			row = r
			break
		end
	end
	if not row then
		return nil
	end
	local names, total = {}, 0
	for name in B.ATTACKS do
		local w = (row :: any)[name]
		if w and not (name == b.last and b.repeats >= 2) then
			table.insert(names, name)
		end
	end
	table.sort(names)
	for _, n in names do
		total += (row :: any)[n]
	end
	local r = rand() * total
	for _, n in names do
		r -= (row :: any)[n]
		if r <= 0 then
			return n
		end
	end
	return names[#names]
end

local function begin(b, name: string, now: number, isCombo: boolean?)
	local w = L.windupOf(b, name, isCombo)
	b.repeats = b.last == name and b.repeats + 1 or 1
	b.last = name
	b.seq += 1
	b.state, b.untilT = "windup", now + w
	b.atk = { name = name, startAt = now, hitAt = now + w, seq = b.seq, isCombo = isCombo or false }
	return { type = "attack", name = name, startAt = now, hitAt = now + w, endAt = now + w + B.ATTACKS[name].recover, seq = b.seq }
end

L.begin = begin

local function nearest(b, targets)
	local best, bd
	for _, t in targets do
		local d = math.sqrt((t.x - b.x) ^ 2 + (t.z - b.z) ^ 2)
		if not bd or d < bd then
			best, bd = t, d
		end
	end
	return best, bd
end

local function clampArena(b)
	local r = math.sqrt(b.x * b.x + b.z * b.z)
	if r > B.ARENA_RADIUS - B.RADIUS then
		local k = (B.ARENA_RADIUS - B.RADIUS) / r
		b.x *= k
		b.z *= k
	end
end

local function turn(b, t, dt: number)
	local d = L.angleDiff(b.yaw, L.yawTo(t.x - b.x, t.z - b.z))
	b.yaw += math.clamp(d, -B.TURN * dt, B.TURN * dt)
end

-- một nhịp. targets: { {x, z} } còn sống. Trả về danh sách sự kiện
function L.step(b, targets, now: number, dt: number, rand: () -> number)
	local ev = {}
	if b.state == "dead" then
		return ev
	end
	if now - b.lastHitAt > B.POISE_DELAY and b.state ~= "stagger" then
		b.poise = math.min(B.POISE, b.poise + B.POISE_REGEN * dt)
	end
	local t, dist = nearest(b, targets)
	if b.state == "windup" then
		local a = b.atk
		if t and now < a.hitAt - B.LOCK_BEFORE_HIT then
			turn(b, t, dt)
		end
		if now >= a.hitAt then
			local cfg = B.ATTACKS[a.name]
			table.insert(ev, { type = "strike", name = a.name, t = a.hitAt, x = b.x, z = b.z, yaw = b.yaw, seq = a.seq })
			if cfg.shape == "lane" then
				b.state, b.untilT = "charge", a.hitAt + cfg.range / cfg.speed
				b.fromX, b.fromZ = b.x, b.z
			elseif cfg.comboTo and b.phase == 2 and rand() < B.COMBO_CHANCE then
				table.insert(ev, begin(b, cfg.comboTo, now, true))
			else
				b.state, b.untilT = "recover", a.hitAt + cfg.recover
			end
		end
	elseif b.state == "charge" then
		local cfg = B.ATTACKS.LaoVai
		local fx, fz = L.forward(b.yaw)
		local gone = math.min(cfg.range, (now - b.atk.hitAt) * cfg.speed)
		b.x, b.z = b.fromX + fx * gone, b.fromZ + fz * gone
		clampArena(b)
		if now >= b.untilT then
			b.state, b.untilT = "recover", now + cfg.recover
		end
	elseif now >= b.untilT then
		if b.state == "stagger" then
			b.poise = B.POISE
			table.insert(ev, { type = "staggerEnd" })
		end
		if b.roarDue then
			b.roarDue, b.phase = false, 2
			b.state, b.untilT = "roar", now + B.ROAR
			table.insert(ev, { type = "roar", untilT = b.untilT })
			return ev
		end
		if b.state ~= "chase" then
			b.state, b.untilT = "chase", now + B.REST[b.phase]
			b.atk = nil
			return ev
		end
		if t then
			turn(b, t, dt)
			local name = L.choose(b, dist, rand)
			local off = math.abs(L.angleDiff(b.yaw, L.yawTo(t.x - b.x, t.z - b.z)))
			if name and off < math.rad(50) then
				table.insert(ev, begin(b, name, now))
				return ev
			end
		end
	end
	if b.state == "chase" and t then
		if now < b.untilT then
			turn(b, t, dt)
		end
		if dist > B.CLOSE then
			local step = math.min(dist - B.CLOSE, B.SPEED[b.phase] * dt)
			b.x += (t.x - b.x) / dist * step
			b.z += (t.z - b.z) / dist * step
			clampArena(b)
		end
	end
	return ev
end

function L.hurt(b, damage: number, poise: number, now: number)
	local ev = {}
	if b.state == "dead" then
		return ev
	end
	b.hp = math.max(0, b.hp - damage)
	b.lastHitAt = now
	if b.hp <= 0 then
		b.state, b.atk = "dead", nil
		table.insert(ev, { type = "bossDead" })
		return ev
	end
	if b.phase == 1 and b.hp <= b.maxHp * B.PHASE2_AT then
		b.roarDue = true
	end
	if b.state ~= "stagger" and b.state ~= "roar" and b.state ~= "wake" then
		b.poise = math.max(0, b.poise - poise)
		if b.poise <= 0 then
			b.state, b.untilT, b.atk = "stagger", now + B.STAGGER, nil
			b.finished = false
			table.insert(ev, { type = "stagger", untilT = b.untilT })
		end
	end
	return ev
end

-- một đòn đã tung đang chạy tới mốc evalT có chạm người ở (px, pz) không?
-- "wait" chưa tới | "miss" hết cơ hội | "jump" nhảy qua | "hit"
-- Trả về kết quả + ĐÚNG lúc đòn chạm người (server có khựng thì vẫn chấm theo lúc chạm, không theo lúc xét).
-- prevT: lần xét trước, để đòn lao không nhảy cóc qua người. fromX, fromZ: chỗ bắt đầu né (đang bất tử):
-- sóng quét qua chỗ đó là tính né xong, không thì né lùi sẽ bị sóng bám theo tới lúc hết bất tử.
function L.testStrike(s, evalT: number, px: number, pz: number, airborne: boolean, prevT: number?, fromX: number?, fromZ: number?): (string, number)
	local a = s.cfg or B.ATTACKS[s.name] -- quái mang số đòn riêng trong s.cfg
	if evalT < s.t then
		return "wait", evalT
	end
	local dx, dz = px - s.x, pz - s.z
	local dist = math.sqrt(dx * dx + dz * dz)
	if a.shape == "cone" then
		if dist > a.range then
			return "miss", s.t
		end
		if dist > 1.5 and math.abs(L.angleDiff(s.yaw, L.yawTo(dx, dz))) > a.half then
			return "miss", s.t
		end
		return "hit", s.t
	elseif a.shape == "ring" then
		if fromX and fromZ then
			dist = math.min(dist, math.sqrt((fromX - s.x) ^ 2 + (fromZ - s.z) ^ 2))
		end
		local front = (evalT - s.t) * a.speed
		if dist > a.range and front > a.range then
			return "miss", evalT
		end
		if front < dist then
			return "wait", evalT
		end
		return airborne and "jump" or "hit", s.t + dist / a.speed
	end
	local gone = (evalT - s.t) * a.speed
	local before = prevT and math.max(0, (prevT - s.t) * a.speed) or gone
	if before > a.range + 3 then
		return "miss", evalT
	end
	local fx, fz = L.forward(s.yaw)
	local along, side = dx * fx + dz * fz, math.abs(dx * fz - dz * fx)
	if side <= a.half and along >= math.min(before, a.range) - 5 and along <= math.min(gone, a.range) + 4 then
		-- lúc mép trước của boss chạm tới người
		return "hit", math.clamp(s.t + math.max(0, along - 4) / a.speed, math.min(prevT or evalT, evalT), evalT)
	end
	return "wait", evalT
end

return L
