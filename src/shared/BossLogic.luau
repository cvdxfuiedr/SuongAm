-- Bộ não boss + hình học đòn đánh. Số của boss đang đánh nằm trong b.cfg (BossConfig hoặc Boss/*). Hàm thuần (toạ độ x, z là số), test được bằng luau CLI.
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

function L.new(x: number, z: number, yaw: number, players: number, now: number, cfg: any?)
	local c = cfg or B
	local hp = c.HP * c.HP_MULT[math.clamp(players, 1, #c.HP_MULT)]
	return {
		cfg = c, x = x, z = z, yaw = yaw, hp = hp, maxHp = hp, poise = c.POISE, lastHitAt = -1e9,
		phase = 1, roarDue = false, state = "wake", untilT = now + c.WAKE,
		atk = nil, last = nil, repeats = 0, seq = 0,
		zones = {}, later = {}, -- lửa đang cháy trên đất | đòn hẹn giờ nổ (mảnh gương vỡ)
		clones = nil, actor = nil, splitTill = 0, splitAt = 0, -- hình giả { x, z, yaw, id, gone } | hình giả đang ra đòn (nil = hình thật)
	}
end

function L.windupOf(b, name: string, base: number?): number
	local c = b.cfg or B
	return math.max(c.MIN_WINDUP, (base or c.ATTACKS[name].windup) * c.PHASE_SPEED[b.phase])
end

function L.choose(b, dist: number, rand: () -> number, rows: any?): string?
	local row
	for _, r in rows or b.cfg.CHOICES do
		if dist <= r.upTo then
			row = r
			break
		end
	end
	if not row then
		return nil
	end
	local names, total = {}, 0
	for name in b.cfg.ATTACKS do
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

local function nearest(o, targets)
	local best, bd
	for _, t in targets do
		local d = math.sqrt((t.x - o.x) ^ 2 + (t.z - o.z) ^ 2)
		if not bd or d < bd then
			best, bd = t, d
		end
	end
	return best, bd
end

local function clampArena(c, o)
	local r = math.sqrt(o.x * o.x + o.z * o.z)
	if r > c.ARENA_RADIUS - c.RADIUS then
		local k = (c.ARENA_RADIUS - c.RADIUS) / r
		o.x *= k
		o.z *= k
	end
end

local function turn(c, o, t, dt: number)
	local d = L.angleDiff(o.yaw, L.yawTo(t.x - o.x, t.z - o.z))
	o.yaw += math.clamp(d, -c.TURN * dt, c.TURN * dt)
end

-- các vạch tỏa từ hình o: xòe quanh hướng nhắm, hoặc chia đều cả vòng
local function rays(a, phase: number, aim: number)
	local n, out = a.count[phase], {}
	for i = 1, n do
		out[i] = aim + (a.spread and (i - (n + 1) / 2) * a.spread or (i - 1) / n * 2 * math.pi)
	end
	return out
end

-- vòng tròn trên đất: mỗi người một vòng, thêm vài vòng rải quanh sân
local function spots(c, a, b, targets, rand)
	local out = {}
	for _, t in targets do
		table.insert(out, { x = t.x, z = t.z })
	end
	for _ = 1, a.extra[b.phase] do
		local yaw, r = rand() * 2 * math.pi, 9 + rand() * 20
		local p = { x = b.x + math.sin(yaw) * r, z = b.z + math.cos(yaw) * r }
		clampArena(c, p)
		table.insert(out, p)
	end
	return out
end

-- bắt đầu báo đòn. base: giờ báo trước riêng khi nối đòn. targets, rand: cho đòn nhắm xuống đất
function L.begin(b, name: string, now: number, base: number?, targets: any?, rand: any?)
	local a, o = b.cfg.ATTACKS[name], b.actor or b
	local w = L.windupOf(b, name, base)
	b.repeats = b.last == name and b.repeats + 1 or 1
	b.last = name
	b.seq += 1
	b.state, b.untilT = a.hide and "hidden" or "windup", now + w
	local e = { type = "attack", name = name, startAt = now, hitAt = now + w, endAt = now + w + a.recover, seq = b.seq, by = o.id }
	if a.shape == "rays" then
		local t = nearest(o, targets or {})
		e.x, e.z, e.yaws = o.x, o.z, rays(a, b.phase, t and L.yawTo(t.x - o.x, t.z - o.z) or o.yaw)
	elseif a.shape == "spots" then
		e.spots = spots(b.cfg, a, b, targets or {}, rand or math.random)
	end
	b.atk = { name = name, startAt = now, hitAt = now + w, seq = b.seq, by = o.id, x = e.x, z = e.z, yaws = e.yaws, spots = e.spots }
	return e
end

-- sát thương gốc của một cú đánh: hình giả đánh nhẹ hơn
function L.damageOf(b, e): number
	return b.cfg.ATTACKS[e.name].damage * (e.by and b.cfg.SPLIT.weak or 1)
end

-- các hình giả tan hết
local function unsplit(b, now: number)
	if b.clones then
		b.clones, b.actor = nil, nil
		b.splitAt = now + b.cfg.SPLIT.every[b.phase]
	end
end

-- hết trận giữa chừng: hiện hình lại, dọn hình giả, lửa, đòn hẹn giờ
function L.calm(b)
	b.clones, b.actor, b.atk = nil, nil, nil
	table.clear(b.zones)
	table.clear(b.later)
	if b.state ~= "dead" then
		b.state, b.untilT = "chase", 0
	end
end

-- những hình đang chém tới được: { x, z, id = nil là hình thật }. Đang biến mất thì không có gì
function L.bodies(b)
	if b.state == "hidden" then
		return {}
	end
	local out = { b }
	for _, k in b.clones or {} do
		if not k.gone then
			table.insert(out, k)
		end
	end
	return out
end

-- hiện ra bên hông hoặc sau lưng (so với chỗ cũ của boss) người gần nhất
local function appear(b, t, rand)
	local yaw = L.yawTo(b.x - t.x, b.z - t.z) + (rand() < 0.5 and -1 or 1) * math.rad(80 + rand() * 100)
	local fx, fz = L.forward(yaw)
	b.x, b.z = t.x + fx * b.cfg.CLOSE, t.z + fz * b.cfg.CLOSE
	clampArena(b.cfg, b)
	b.yaw = L.yawTo(t.x - b.x, t.z - b.z)
end

local function split(b, t, now: number, rand)
	local c, s = b.cfg, b.cfg.SPLIT
	local cx, cz = t and t.x or b.x, t and t.z or b.z
	local far, top = math.sqrt(cx * cx + cz * cz), c.ARENA_RADIUS - c.RADIUS - s.ring
	if far > top then
		cx, cz = cx * top / far, cz * top / far
	end
	local turn0, real = rand() * 2 * math.pi, math.floor(rand() * (s.count + 1))
	b.clones, b.actor, b.atk = {}, nil, nil
	for i = 0, s.count do
		local yaw = turn0 + i / (s.count + 1) * 2 * math.pi
		local fx, fz = L.forward(yaw)
		local o = i == real and b or { id = #b.clones + 1 }
		o.x, o.z, o.yaw = cx - fx * s.ring, cz - fz * s.ring, yaw
		if o ~= b then
			table.insert(b.clones, o)
		end
	end
	b.splitTill = now + s.secs
	b.state, b.untilT = "chase", now + s.wait
	return L.splitEvent(b)
end

function L.splitEvent(b)
	local figs = {}
	for i, k in b.clones do
		figs[i] = { x = k.x, z = k.z, yaw = k.yaw, gone = k.gone }
	end
	return { type = "split", t = b.splitTill - b.cfg.SPLIT.secs, x = b.x, z = b.z, yaw = b.yaw, figs = figs }
end

-- hình giả bị chém: vỡ ngay, một nhịp sau mảnh gương bắn ra thành vòng
function L.shatter(b, id: number, now: number)
	local k = b.clones and b.clones[id]
	if not k or k.gone then
		return {}
	end
	k.gone = true
	local at = now + b.cfg.ATTACKS.VoGuong.windup
	table.insert(b.later, { type = "strike", name = "VoGuong", t = at, x = k.x, z = k.z, yaw = 0, seq = 0 })
	if b.actor == k then -- đang ra đòn dở thì mất đòn
		b.actor, b.atk = nil, nil
		b.state, b.untilT = "recover", now + 0.4
	end
	if #L.bodies(b) == 1 then
		unsplit(b, now)
	end
	return { { type = "shatter", id = id, x = k.x, z = k.z, hitAt = at } }
end

-- hình nào ra đòn kế
local function pickActor(b, rand)
	local all = L.bodies(b)
	local o = all[math.min(#all, 1 + math.floor(rand() * #all))]
	b.actor = o ~= b and o or nil
end

-- một nhịp. targets: { {x, z} } còn sống. Trả về danh sách sự kiện
function L.step(b, targets, now: number, dt: number, rand: () -> number)
	local ev, c = {}, b.cfg
	if b.state == "dead" then
		return ev
	end
	for i = #b.later, 1, -1 do
		if now >= b.later[i].t then
			table.insert(ev, table.remove(b.later, i))
		end
	end
	for i = #b.zones, 1, -1 do
		if now >= b.zones[i].till then
			table.remove(b.zones, i)
		end
	end
	if now - b.lastHitAt > c.POISE_DELAY and b.state ~= "stagger" then
		b.poise = math.min(c.POISE, b.poise + c.POISE_REGEN * dt)
	end
	local o = b.actor or b -- hình đang ra đòn
	local t, dist = nearest(o, targets)
	if b.state == "hidden" then
		local a = b.atk
		if not a.marked and now >= a.hitAt - c.MARK_BEFORE then
			a.marked = true
			if t then
				appear(b, t, rand)
			end
			table.insert(ev, { type = "mark", x = b.x, z = b.z, yaw = b.yaw, showAt = a.hitAt - c.SHOW_BEFORE })
		end
		if now >= a.hitAt - c.SHOW_BEFORE then
			b.state = "windup"
		end
	elseif b.state == "windup" then
		local a = b.atk
		local cfg = c.ATTACKS[a.name]
		if t and now < a.hitAt - c.LOCK_BEFORE_HIT then
			turn(c, o, t, dt)
			if cfg.glide and dist > c.CLOSE then
				local step = math.min(dist - c.CLOSE, cfg.glide * dt)
				o.x += (t.x - o.x) / dist * step
				o.z += (t.z - o.z) / dist * step
				clampArena(c, o)
			end
		end
		if now >= a.hitAt then
			if cfg.shape == "split" then
				table.insert(ev, split(b, t, now, rand))
				return ev
			end
			table.insert(ev, { type = "strike", name = a.name, t = a.hitAt, x = a.x or o.x, z = a.z or o.z, yaw = o.yaw, seq = a.seq, by = a.by, yaws = a.yaws, spots = a.spots })
			if cfg.burn and b.phase >= 2 and #b.zones < c.FIRES then
				local from = a.hitAt + (cfg.speed and cfg.range / cfg.speed or 0) + 0.3
				local z = { type = "fire", name = a.name, x = a.x, z = a.z, yaws = a.yaws, spots = a.spots, from = from, till = from + cfg.burn }
				table.insert(b.zones, z)
				table.insert(ev, z)
			end
			if cfg.shape == "lane" then
				b.state, b.untilT = "charge", a.hitAt + cfg.range / cfg.speed
				b.fromX, b.fromZ = o.x, o.z
			elseif cfg.comboTo and o == b and b.phase >= (cfg.comboPhase or 2) and rand() < (cfg.comboChance or c.COMBO_CHANCE) then
				table.insert(ev, L.begin(b, cfg.comboTo, now, cfg.comboWindup, targets, rand))
			else
				b.state, b.untilT = "recover", a.hitAt + cfg.recover
			end
		end
	elseif b.state == "charge" then
		local cfg = c.ATTACKS[b.atk.name]
		local fx, fz = L.forward(o.yaw)
		local gone = math.min(cfg.range, (now - b.atk.hitAt) * cfg.speed)
		o.x, o.z = b.fromX + fx * gone, b.fromZ + fz * gone
		clampArena(c, o)
		if now >= b.untilT then
			b.state, b.untilT = "recover", now + cfg.recover
		end
	elseif now >= b.untilT then
		if b.state == "stagger" then
			b.poise = c.POISE
			table.insert(ev, { type = "staggerEnd" })
		end
		if b.roarDue then
			unsplit(b, now)
			b.roarDue, b.phase = false, b.phase + 1
			b.splitAt = now -- sang pha mới thì tách hình ngay
			b.state, b.untilT = "roar", now + c.ROAR
			table.insert(ev, { type = "roar", untilT = b.untilT, phase = b.phase })
			return ev
		end
		if b.state ~= "chase" then
			b.state, b.untilT = "chase", now + c.REST[b.phase]
			b.atk, b.actor = nil, nil
			if b.clones then
				pickActor(b, rand)
			end
			return ev
		end
		if b.clones and now >= b.splitTill then
			unsplit(b, now)
			table.insert(ev, { type = "merge" })
			return ev
		end
		if t then
			turn(c, o, t, dt)
			local name = "TachHinh"
			if not c.SPLIT or b.clones or b.phase < c.SPLIT.phase or now < b.splitAt then
				name = L.choose(b, dist, rand, b.clones and c.SPLIT.CHOICES)
			end
			local off = math.abs(L.angleDiff(o.yaw, L.yawTo(t.x - o.x, t.z - o.z)))
			if name and off < math.rad(50) then
				table.insert(ev, L.begin(b, name, now, nil, targets, rand))
				return ev
			end
		end
	end
	if b.state == "chase" and t then
		if b.clones then -- đang tách: đứng tại chỗ, hình nào cũng quay theo người gần nó
			for _, k in L.bodies(b) do
				turn(c, k, nearest(k, targets), dt)
			end
			return ev
		end
		if now < b.untilT then
			turn(c, b, t, dt)
		end
		if dist > c.CLOSE then
			local step = math.min(dist - c.CLOSE, c.SPEED[b.phase] * dt)
			b.x += (t.x - b.x) / dist * step
			b.z += (t.z - b.z) / dist * step
			clampArena(c, b)
		end
	end
	return ev
end

-- hình thật trúng đòn (damage = 0: bị đỡ chuẩn, chỉ mất điểm trụ)
function L.hurt(b, damage: number, poise: number, now: number)
	local ev, c = {}, b.cfg
	if b.state == "dead" then
		return ev
	end
	b.hp = math.max(0, b.hp - damage)
	b.lastHitAt = now
	if b.hp <= 0 then
		L.calm(b)
		b.state = "dead"
		table.insert(ev, { type = "bossDead" })
		return ev
	end
	local at = c.PHASE_AT[b.phase]
	if at and b.hp <= b.maxHp * at then
		b.roarDue = true
	end
	if b.state ~= "stagger" and b.state ~= "roar" and b.state ~= "wake" then
		b.poise = math.max(0, b.poise - poise)
		if b.poise <= 0 then
			unsplit(b, now)
			b.state, b.untilT, b.atk = "stagger", now + c.STAGGER, nil
			b.finished = false
			table.insert(ev, { type = "stagger", untilT = b.untilT })
		elseif b.clones and damage > 0 then -- tìm đúng hình thật: cả đám tan, cô choáng ngắn
			unsplit(b, now)
			b.state, b.untilT, b.atk = "daze", now + c.SPLIT.daze, nil
			table.insert(ev, { type = "reveal", untilT = b.untilT })
		end
	end
	return ev
end

-- người ở (px, pz) nằm trên vạch nào không: trả về quãng từ gốc vạch
local function onRay(s, a, px: number, pz: number): number?
	local dx, dz = px - s.x, pz - s.z
	for _, yaw in s.yaws do
		local fx, fz = L.forward(yaw)
		local along = dx * fx + dz * fz
		if along >= -1 and along <= a.range and math.abs(dx * fz - dz * fx) <= a.half then
			return math.max(0, along)
		end
	end
	return nil
end

local function onSpot(s, a, px: number, pz: number): boolean
	for _, p in s.spots do
		if (px - p.x) ^ 2 + (pz - p.z) ^ 2 <= a.radius ^ 2 then
			return true
		end
	end
	return false
end

-- đang đứng trong lửa thì mất bao nhiêu phần máu tối đa mỗi giây (0 = không cháy)
function L.burning(b, px: number, pz: number, now: number): number
	for _, z in b.zones do
		local a = b.cfg.ATTACKS[z.name]
		if now >= z.from and now < z.till and (z.yaws and onRay(z, a, px, pz) ~= nil or z.spots and onSpot(z, a, px, pz)) then
			return b.cfg.BURN
		end
	end
	return 0
end

-- một đòn đã tung đang chạy tới mốc evalT có chạm người ở (px, pz) không?
-- "wait" chưa tới | "miss" hết cơ hội | "jump" nhảy qua | "hit"
-- Trả về kết quả + ĐÚNG lúc đòn chạm người (server có khựng thì vẫn chấm theo lúc chạm, không theo lúc xét).
-- prevT: lần xét trước, để đòn lao không nhảy cóc qua người. fromX, fromZ: chỗ bắt đầu né (đang bất tử):
-- sóng quét qua chỗ đó là tính né xong, không thì né lùi sẽ bị sóng bám theo tới lúc hết bất tử.
function L.testStrike(s, evalT: number, px: number, pz: number, airborne: boolean, prevT: number?, fromX: number?, fromZ: number?): (string, number)
	local a = s.cfg or B.ATTACKS[s.name] -- quái và boss mới mang số đòn trong s.cfg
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
	elseif a.shape == "spots" then
		return onSpot(s, a, px, pz) and "hit" or "miss", s.t
	elseif a.shape == "rays" then
		local along = onRay(s, a, px, pz)
		local from = along and fromX and fromZ and onRay(s, a, fromX, fromZ)
		along = along and from and math.min(along, from) or along
		local front, before = (evalT - s.t) * a.speed, prevT and math.max(0, (prevT - s.t) * a.speed) or 0
		if along and along <= front and along >= before - 2 then -- bước vào vạch sau khi mũi đã qua thì không sao
			return "hit", s.t + along / a.speed
		end
		return before > a.range and "miss" or "wait", evalT
	elseif a.shape == "ring" then
		if a.inner and dist <= a.inner then
			return "miss", s.t -- đứng sát gốc thì sóng bắt đầu từ ngoài lưng
		end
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
