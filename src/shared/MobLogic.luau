-- Bộ não quái ban ngày. Hàm thuần: raycast, số ngẫu nhiên được truyền vào qua env nên chạy được bằng luau CLI.
-- env = {
--   rand() -> 0..1
--   ground(x, z, y) -> y mặt đất gần độ cao y, nil nếu không có chỗ đứng
--   wall(x, y, z, dx, dz, dist) -> khoảng từ tâm tới mặt tường, nx, nz (pháp tuyến). nil nếu trống
--   see(x1, y1, z1, x2, y2, z2) -> bool (y là chân)
--   shot(x, y, z, dx, dy, dz, dist) -> mũi tên bay được bao xa
--   clear(x, y, z, r) -> bool, chỗ này không vướng đồ
-- }
-- players: { { player = khóa bất kỳ, x, y = chân, z, dead } }. Hướng: yaw = 0 nhìn về -Z như BossLogic.
local M = script and require(script.Parent.MobConfig) or require("./MobConfig")
local DoKho = script and require(script.Parent.DoKhoLogic) or require("./DoKhoLogic")
local BL = script and require(script.Parent.BossLogic) or require("./BossLogic")
local L = {}

local forward, yawTo, angleDiff = BL.forward, BL.yawTo, BL.angleDiff

-- trạng thái: thứ tự này là mã gửi qua mạng
L.STATES = { "idle", "chase", "windup", "dash", "recover", "flinch", "stagger", "home", "guard", "day" }
local CODE = {}
for i, s in L.STATES do
	CODE[s] = i
end

local kinds = {} -- số liệu đã gộp phần tinh nhuệ
for name, k in M.KINDS do
	local e = table.clone(k)
	for key, v in M.ELITE do
		if key ~= "own" and (key ~= "attacks" or not k.own) then
			e[key] = v
		end
	end
	e.hp, e.poise, e.radius, e.height = k.hp * M.ELITE.hp, k.poise * M.ELITE.poise, k.radius * M.ELITE.scale, k.height * M.ELITE.scale
	e.close, e.startAt = (k.close or 0) * M.ELITE.reach, k.startAt * M.ELITE.reach
	if k.own then
		e.hp, e.dmg = k.hp * M.ELITE.own.hp, k.dmg * M.ELITE.own.dmg
	end
	kinds[name] = { [false] = k, [true] = e }
end
function L.kind(name: string, elite: boolean?)
	return kinds[name][elite == true]
end

local function at(t, i: number)
	return t[math.clamp(i, 1, #t)]
end

-- kho: bậc Sương Đặc của trận
function L.world(team: number, nextId: number?, day: number?, kho: number?)
	return { mobs = {}, active = {}, bay = {}, bayId = 0, no = {}, to = {}, team = team, day = day or 1, kho = DoKho.clamp(kho), nextId = nextId or 1, pickAt = -1e9, track = {} }
end

-- máu tối đa và hệ số sát thương theo bậc trại, số người trong đội, ngày thứ mấy, bậc Sương Đặc.
-- manh: chỗ này gắt hơn thường mấy lần (quân lâu đài), sát thương ăn đủ, máu ăn một nửa phần dư
local function might(w, k, elite: boolean, bac: number, manh: number): (number, number)
	local kho = DoKho.at(w.kho)
	return math.floor(k.hp * at(M.BAC.hp, bac) * at(k.team or M.TEAM.hp, w.team) * at(M.DAY.hp, w.day) * kho.quaiMau * (1 + (manh - 1) / 2) + 0.5), (k.dmg or 1) * at(M.BAC.dmg, bac) * at(M.TEAM.dmg, w.team) * at(M.DAY.dmg, w.day) * kho.quaiDau * manh
end

-- số người đổi giữa ngày: mọi con còn sống đổi theo, giữ nguyên phần trăm máu
function L.setTeam(w, team: number)
	if team == w.team then
		return
	end
	w.team = team
	for _, m in w.mobs do
		if m.state ~= "dead" then
			local frac = m.hp / m.maxHp
			m.maxHp, m.dmg = might(w, m.k, m.elite, m.bac, m.manh)
			m.dmg *= m.dut and m.k.ong.dau or 1
			m.hp = m.maxHp * frac
		end
	end
end

function L.add(w, kind: string, elite: boolean, bac: number, x: number, y: number, z: number, yaw: number, camp: number, manh: number?)
	local k = L.kind(kind, elite)
	local hp, dmg = might(w, k, elite, bac, manh or 1)
	local m = {
		id = w.nextId, kind = kind, elite = elite, bac = bac, manh = manh or 1, camp = camp, k = k, radius = k.radius,
		hp = hp, maxHp = hp, poise = k.poise, dmg = dmg, sot = k.sot and #k.sot.phan or nil,
		x = x, y = y, z = z, yaw = yaw, hx = x, hy = y, hz = z,
		state = "idle", untilT = 0, target = nil, slot = nil, slotUntil = 0, cool = 0, begunAt = -1e9, victim = nil,
		atk = nil, strike = nil, seq = 0, lastHitAt = -1e9, flinchAt = -1e9, senseAt = 0, retargetAt = 0,
		side = w.nextId % 2 == 0 and 1 or -1, sideAt = 0, backing = 0,
		vx = 0, vz = 0, cx = 0, cz = 0, kx = 0, kz = 0, free = 0, rx = 0, rz = 0, nx = 0, nz = 0, ty = y, slideT = -1e9, sx = 0, sz = 0,
	}
	w.nextId += 1
	w.mobs[m.id] = m
	return m
end

-- bỏ 1 con khỏi thế giới, không tính là hạ. Đòn đang vung thì thôi, tên và lửa đã thả thì vẫn rơi
function L.remove(w, m)
	if w.mobs[m.id] ~= m then
		return false
	end
	if m.strike and m.strike.cfg.shape ~= "arrow" then
		m.strike.gone = true
	end
	m.strike, m.slot, m.atk, m.target, m.state = nil, nil, nil, nil, "dead"
	w.mobs[m.id] = nil
	return true
end

-- đưa con vừa bị L.remove (còn sống) trở lại chỗ canh: giữ nguyên máu, thế, bộ phận đã gãy. Nước rút thì boss dưới đáy đầm hiện lại bằng hàm này
function L.tra(w, m)
	local frac = m.hp / m.maxHp
	m.maxHp, m.dmg = might(w, m.k, m.elite, m.bac, m.manh) -- đội có thể vừa thêm, bớt người
	for _ = 1, m.sot and #m.k.sot.phan - m.sot or 0 do
		m.dmg *= m.k.sot.bot
	end
	if m.ban and not m.dut and m.ban.hp <= 0 then -- lúc đang bị cất thì người đi cùng gục: ống đã đứt
		m.dut, m.nhanh = true, m.k.ong.nhanh
	end
	m.dmg *= m.dut and m.k.ong.dau or 1
	m.hp, m.state, m.untilT = m.maxHp * frac, "idle", 0
	m.x, m.y, m.z, m.ty = m.hx, m.hy, m.hz, m.hy
	m.kx, m.kz, m.cx, m.cz, m.vx, m.vz, m.free = 0, 0, 0, 0, 0, 0, 0
	m.wakeAt, m.goX, m.chat, m.grudge, m.victim = nil, nil, nil, nil, nil
	w.mobs[m.id] = m
	w.pickAt = -1e9
end

-- chừa chỗ cho quái gọi riêng: đang đủ M.MAX_TOTAL thì bỏ con thường đang nghỉ, xa người nhất.
-- Trả về đủ chỗ hay không, và con vừa bỏ
function L.makeRoom(w, players): (boolean, any)
	local total, best, far = 0, nil, -1
	for _, m in w.mobs do
		total += 1
		if m.state == "idle" and not m.rieng and not m.elite then
			local near = math.huge
			for _, p in players do
				near = math.min(near, (p.x - m.x) ^ 2 + (p.z - m.z) ^ 2)
			end
			if near > far or near == far and m.id < best.id then
				best, far = m, near
			end
		end
	end
	if total < M.MAX_TOTAL then
		return true, nil
	elseif not best or far < 60 ^ 2 then -- còn trong tầm mắt thì không cho biến mất
		return false, nil
	end
	L.remove(w, best)
	return true, best
end

-- chỗ trống gần (x, y, z) cho thân bán kính r: thử ngay chỗ đó rồi rộng dần ra. nil nếu quanh đây toàn vật cản
function L.spot(x: number, y: number, z: number, r: number, env, reach: number?): (number?, number?, number?)
	for ring = 0, math.floor((reach or 14) / 2) do
		local n = ring == 0 and 1 or 5 + ring
		for i = 1, n do
			local a = i / n * 2 * math.pi + ring * 0.7
			local px, pz = x + math.cos(a) * ring * 2, z + math.sin(a) * ring * 2
			local py = env.ground(px, pz, y)
			if py and math.abs(py - y) < 6 and env.clear(px, py, pz, r) and (ring == 0 or env.see(x, y, z, px, py, pz)) then
				return px, py, pz
			end
		end
	end
	return nil
end

-- chỗ đứng cho cả nhóm quanh (c.x, c.y, c.z). list: { { loại, tinh nhuệ, gần nhất, xa nhất } }. Trả về { { x, y, z } } theo đúng thứ tự
function L.scatter(c, list, env)
	local spots = {}
	for _, one in list do
		local px, py, pz
		for try = 1, 30 do
			local a, r = env.rand() * math.pi * 2, one[3] + env.rand() * (one[4] - one[3])
			local x, z = c.x + math.cos(a) * r, c.z + math.sin(a) * r
			local y = env.ground(x, z, c.y)
			if y and math.abs(y - c.y) < 7 and (try > 20 or env.clear(x, y, z, 1.6)) then
				local ok = true
				for _, s in spots do
					if (s[1] - x) ^ 2 + (s[3] - z) ^ 2 < (try > 20 and 9 or 22) then
						ok = false
						break
					end
				end
				if ok then
					px, py, pz = x, y, z
					break
				end
			end
		end
		if not px then
			px, py, pz = c.x + #spots * 0.7, c.y, c.z
		end
		table.insert(spots, { px, py, pz })
	end
	return spots
end

-- con loại này đứng cách giữa trại bao xa
function L.quanh(kind: string): { number }
	return M.KINDS[kind].ranged and { 9, 16 } or { 4, 13 }
end

-- mốc trại ghi Quai1, So1, Quai2, So2 (bản đồ mới, mỗi map một bộ quái): { { kind, so } }, không ghi thì nil. la: tên game chưa có
function L.loai(get: (string) -> any): (any, string?)
	local list, la = {}, nil
	for i = 1, 2 do
		local kind, so = get("Quai" .. i), get("So" .. i)
		if type(kind) == "string" and kind ~= "" then
			if not M.KINDS[kind] then
				la = kind
				kind = M.THAY[kind]
			end
			if not M.KINDS[kind] or M.KINDS[kind].big then
				la = la or kind
			elseif type(so) == "number" and so >= 1 then
				table.insert(list, { kind = kind, so = math.min(12, math.floor(so)) })
			end
		end
	end
	return #list > 0 and list or nil, la
end

-- rải quái quanh từng trại. camps: { { x, y, z, bac, manh, list = như L.scatter, hoặc linh, cho, xa, captain, them = mấy đội trưởng thêm } }
function L.fill(w, camps, env)
	local total = 0
	for i, c in camps do
		local list = c.list
		if not list then
			list = {}
			for k = 1, (c.captain and 1 or 0) + (c.them or 0) do
				table.insert(list, { c.loai and c.loai[1].kind or "LinhDaoNgu", true, 0, k == 1 and c.captain and 5 or 7 })
			end
			for _, row in { { "LinhDaoNgu", c.linh, 4, 12 }, { "ChoTro", c.cho, 5, 14 }, { "XaThu", c.xa, 9, 16 }, { "QuaChanSat", c.qua or 0, 8, 16 } } do
				for _ = 1, row[2] do
					table.insert(list, { row[1], false, row[3], row[4] })
				end
			end
			for _, one in c.loai or {} do
				for _ = 1, one.so do
					table.insert(list, { one.kind, false, table.unpack(L.quanh(one.kind)) })
				end
			end
		end
		for k, at in L.scatter(c, list, env) do
			if total >= M.MAX_TOTAL then
				return total
			end
			L.add(w, list[k][1], list[k][2], c.bac, at[1], at[2], at[3], env.rand() * math.pi * 2 - math.pi, i, c.manh)
			total += 1
		end
	end
	return total
end

-- ===== đi lại =====

local function probe(m, dx: number, dz: number, len: number, env)
	local look = math.max(M.PROBE, len + 0.1)
	local hit, nx, nz = env.wall(m.x, m.y, m.z, dx, dz, look + m.radius)
	local free = hit and math.max(0, hit - m.radius) or look
	m.nx, m.nz = nx or -dx, nz or -dz
	if free > 0.05 then
		local gy = env.ground(m.x + dx * free, m.z + dz * free, m.y)
		if not gy or gy - m.y > free * M.CLIMB + 0.4 or m.y - gy > M.DROP then
			free, m.nx, m.nz = 0, -dx, -dz
		else
			m.ty = gy
		end
	end
	m.free, m.rx, m.rz = free, dx, dz
end

local function advance(m, dx: number, dz: number, len: number): number
	if len <= 0 then
		return 0
	end
	m.x += dx * len
	m.z += dz * len
	m.y += (m.ty - m.y) * math.clamp(len / math.max(m.free, len), 0, 1)
	m.free -= len
	return len
end

-- đi len stud theo hướng (dx, dz) đã chuẩn hóa. Vướng thì trượt dọc tường. Trả về quãng đi được
local function travel(m, dx: number, dz: number, len: number, now: number, env, noSlide: boolean?): number
	if len < 1e-4 then
		return 0
	end
	if not noSlide and now < m.slideT and m.free >= len and m.sx == m.rx and m.sz == m.rz and dx * m.sx + dz * m.sz > -0.2 then
		return advance(m, m.sx, m.sz, len)
	end
	if m.free < len or dx * m.rx + dz * m.rz < 0.97 then
		probe(m, dx, dz, len, env)
	end
	-- luôn đi đúng trên đường đã dò (không theo hướng muốn đi lệch vài độ), nhờ vậy không bao giờ lấn vào tường
	if m.free >= len then
		return advance(m, m.rx, m.rz, len)
	end
	if noSlide then
		return advance(m, m.rx, m.rz, m.free)
	end
	local nx, nz = m.nx, m.nz
	local into = dx * nx + dz * nz
	local tx, tz = dx - nx * into, dz - nz * into
	local tl = math.sqrt(tx * tx + tz * tz)
	if tl < 0.35 then -- đâm thẳng: chọn hẳn một bên mà lách
		tx, tz, tl = -nz * m.side, nx * m.side, 1
	end
	tx, tz = tx / tl, tz / tl
	probe(m, tx, tz, len, env)
	if m.free < len then
		m.side, m.slideT = -m.side, -1e9
		return 0
	end
	m.sx, m.sz, m.slideT = tx, tz, now + 0.35
	return advance(m, tx, tz, len)
end

local function turn(m, yaw: number, dt: number)
	local step = m.k.turn * dt
	m.yaw = angleDiff(0, m.yaw + math.clamp(angleDiff(m.yaw, yaw), -step, step))
end

local function go(m, dx: number, dz: number, speed: number)
	speed *= (m.slowK or 1) * (m.nhanh or 1)
	m.vx, m.vz = dx * speed, dz * speed
end

-- ===== trạng thái =====

local function drop(m)
	m.slot, m.atk = nil, nil
end

local function set(m, state: string, untilT: number)
	m.state, m.untilT = state, untilT
end

local function goHome(m, now: number)
	drop(m)
	if m.only then -- kẻ săn không có nhà: đứng đợi con mồi
		m.target = nil
		set(m, "idle", now + 0.5)
		return
	end
	m.target = nil
	set(m, "home", now + M.HOME_MAX)
end

local function settleHome(m, now: number)
	drop(m)
	m.x, m.y, m.z, m.ty, m.free = m.hx, m.hy, m.hz, m.hy, 0
	m.hp, m.poise, m.target, m.wakeAt, m.goX = m.maxHp, m.k.poise, nil, nil, nil
	m.chat = nil -- hết độc, hết điểm tích (ChatLogic)
	m.kx, m.kz, m.cx, m.cz = 0, 0, 0, 0
	set(m, "idle", now + 1)
end

-- ống thở của Cặp Thợ Lặn đứt (đánh vỡ bễ sau lưng người nhẹ, hoặc một người gục): người nặng gục thở dốc rồi yếu hẳn, người nhẹ nhanh hơn
local function dutOng(w, m, now: number, ev)
	for _, o in { m, m.ban or m } do
		local s = o.k.ong
		if not o.dut and w.mobs[o.id] == o then
			o.dut = true
			if s.guc then
				o.dmg *= s.dau
				for _, e in L.snare(w, o, s.guc, now) do
					table.insert(ev, e)
				end
			else
				o.nhanh = s.nhanh
			end
		end
	end
	table.insert(ev, { type = "ong", id = m.id })
end

function L.engage(w, m, key, now: number, env, ev)
	local nam = m.k.day and m.state == "idle"
	m.target, m.wakeAt, m.goX = key, nil, nil
	m.cool = math.max(m.cool, now + (m.k.rinh and m.state == "idle" and 0 or 0.3 + env.rand() * 0.9)) -- đang rình thì vồ liền
	m.retargetAt = now + 1
	set(m, "chase", 0)
	if nam then -- đang nằm: đứng dậy đã, chưa đánh được
		m.cool = now + m.k.day
		set(m, "day", m.cool)
	end
	table.insert(ev, { type = "alert", id = m.id })
	if m.ban and m.ban.state == "idle" and w.mobs[m.ban.id] == m.ban then -- đi cặp: một người bị đánh thì người kia vào luôn
		L.engage(w, m.ban, key, now, env, ev)
	end
	for _, o in w.mobs do
		if o ~= m and o.camp == m.camp and o.state == "idle" and not o.wakeAt and (not o.k.rinh or o.k.nghe) and (o.x - m.x) ^ 2 + (o.z - m.z) ^ 2 <= M.CALL ^ 2 then
			o.wakeAt, o.wakeKey = now + 0.25 + env.rand() * 0.5, key
		end
	end
end

local function begin(m, name: string, now: number, ev)
	local a = M.ATTACKS[name]
	local windup = math.max(M.MIN_WINDUP, a.windup)
	m.seq += 1
	m.begunAt, m.victim, m.backing = now, m.target, 0
	if a.every then
		m.ready = m.ready or {}
		m.ready[name] = now + a.every * (a.gay and (m.sot or 0) < #m.k.sot.phan and a.gay or 1)
	end
	m.atk = { name = name, startAt = now, hitAt = now + windup, endAt = now + windup + a.recover, seq = m.seq }
	if a.shape == "dash" then
		m.atk.endAt += a.range / a.speed
	end
	set(m, "windup", m.atk.hitAt)
	table.insert(ev, { type = "attack", id = m.id, name = name, startAt = now, hitAt = m.atk.hitAt, endAt = m.atk.endAt })
end
L.begin = begin
local engage = L.engage

-- vừa có con cùng loại ra đòn vào người này xong thì chờ một nhịp
local function tooSoon(w, m, now: number): boolean
	for _, o in w.mobs do
		if o ~= m and o.victim == m.target and now - o.begunAt < M.SLOT_GAP and (o.k.ranged == true) == (m.k.ranged == true) then
			return true
		end
		if m.k.deu and o ~= m and o.kind == m.kind and o.camp == m.camp and now - o.begunAt < m.k.deu then
			return true
		end
	end
	return false
end

-- vé đánh: mỗi người chỉ bị một số con ra đòn cùng lúc
local function askSlot(w, m, now: number): boolean
	if m.slot then
		return true
	end
	if now < m.cool then
		return false
	end
	local ranged = m.k.ranged == true
	local n = 0
	for _, o in w.mobs do
		if o ~= m and o.slot == m.target and (o.k.ranged == true) == ranged then
			n += 1
		end
	end
	if n >= (ranged and M.RANGED_SLOTS or M.MELEE_SLOTS) then
		return false
	end
	m.slot, m.slotUntil = m.target, now + M.SLOT_HOLD
	return true
end

-- cách d stud thì đòn này dùng được không
local function fits(m, n: string, d: number, now: number): boolean
	local a = M.ATTACKS[n]
	return not a.sau and (a.can ~= "sot" or (m.sot or 0) > 0) and (a.can ~= "ken" or not m.daThoi) and d >= (a.from or 0) and d <= (a.to or m.k.startAt) and (not a.every or now >= (m.ready and m.ready[n] or 0))
end

local function canReach(m, d: number, now: number): boolean
	for n in m.k.attacks do
		if fits(m, n, d, now) then
			return true
		end
	end
	return false
end

local function chooseAttack(m, d: number, now: number, rand: () -> number): string
	local names, total = {}, 0
	for n, wt in m.k.attacks do
		if fits(m, n, d, now) then
			table.insert(names, n)
			total += wt
		end
	end
	table.sort(names)
	local r = rand() * total
	for _, n in names do
		r -= m.k.attacks[n]
		if r <= 0 then
			return n
		end
	end
	return names[#names]
end

-- đầu lâu mồi (p.xuong) chỉ lừa được lính thường
local function fooled(m, p): boolean
	return not p.xuong or not (m.k.big or m.elite or m.only or m.kind == "HiepSiSat")
end

local function chooseTarget(m, players, now: number)
	local best, score, lure = nil, nil, false
	for _, p in players do
		if m.only and p.player == m.only and not p.dead and not lure then
			best, score = p, math.huge -- kẻ săn: chỉ người này (hoặc bóng của Kịch Sĩ ở gần)
		elseif not p.dead and (p.decoy or not lure and not m.only) and fooled(m, p) then
			local d = math.sqrt((p.x - m.x) ^ 2 + (p.z - m.z) ^ 2 + (p.y - m.y) ^ 2)
			local home = math.sqrt((p.x - m.hx) ^ 2 + (p.z - m.hz) ^ 2)
			if d <= (p.tam or m.only and 40 or M.LOSE) and (m.only or home <= (m.leash or M.LEASH) + 12) then
				if p.player == m.target then
					d *= 0.75
				end
				if p.decoy and not lure then
					best, score, lure = nil, nil, true -- có bóng của Kịch Sĩ trong tầm thì chỉ nhắm bóng
				end
				if p.player == m.grudge and now - m.lastHitAt < 4 then
					d *= 0.6
				end
				if not score or d < score then
					best, score = p, d
				end
			end
		end
	end
	return best
end

local function rest(m, now: number, rand: () -> number)
	drop(m)
	m.cool = now + m.k.cool[1] + rand() * (m.k.cool[2] - m.k.cool[1])
	set(m, "chase", 0)
end

local think = {}

-- bọ đeo bùa: thấy người thì chạy ra xa, chạy tới rìa chỗ ở thì vòng lại, không bao giờ đi hẳn
local function flee(m, players, now: number, dt: number, env)
	local best, bd
	for _, p in players do
		local d = math.sqrt((p.x - m.x) ^ 2 + (p.z - m.z) ^ 2)
		if not p.dead and not p.decoy and d < math.min(bd or math.huge, m.k.sight * (p.kin and p.kin.thay or 1)) and math.abs(p.y - m.y) <= M.EYE_UP then
			best, bd = p, d
		end
	end
	if not best then
		return false
	end
	local dx, dz = (m.x - best.x) / math.max(0.1, bd), (m.z - best.z) / math.max(0.1, bd)
	local hx, hz = m.hx - m.x, m.hz - m.z
	local h = math.sqrt(hx * hx + hz * hz)
	local pull = math.clamp((h - 16) / 14, 0, 1.6)
	if h > 0.1 then
		dx, dz = dx + hx / h * pull, dz + hz / h * pull
	end
	-- lạng sang một bên cho khó đuổi, đổi bên bất chợt
	if now >= m.sideAt then
		m.sideAt = now + 0.7 + env.rand() * 1.1
		m.side = env.rand() < 0.5 and -m.side or m.side
	end
	dx, dz = dx - dz * 0.55 * m.side, dz + dx * 0.55 * m.side
	local l = math.max(0.05, math.sqrt(dx * dx + dz * dz))
	go(m, dx / l, dz / l, bd > 20 and m.k.run * 0.55 or m.k.run)
	turn(m, yawTo(dx, dz), dt)
	m.goX, m.untilT = nil, now + 1
	return true
end

function think.idle(w, m, players, by, now, dt, env, ev)
	if m.k.flee then
		m.wakeAt = nil
		if flee(m, players, now, dt, env) then
			return
		end
	end
	if m.only then
		local t = chooseTarget(m, players, now)
		if t then
			engage(w, m, t.player, now, env, ev)
		end
		return
	end
	if m.wakeAt and now >= m.wakeAt then
		local t = by[m.wakeKey]
		m.wakeAt = nil
		if t and not t.dead and fooled(m, t) then
			engage(w, m, m.wakeKey, now, env, ev)
			return
		end
	end
	if m.gac and m.gac(m, players, now, dt, env) then -- kẻ báo động (server/CoQuan): đứng canh theo luật riêng
		return
	end
	if m.march then -- hộ tống: đi theo chỗ của mình bên xe, không ai đánh thì không gây sự
		local dx, dz = m.hx - m.x, m.hz - m.z
		local d = math.sqrt(dx * dx + dz * dz)
		if d > 0.8 then
			go(m, dx / d, dz / d, math.min(m.k.run, d * 2.5))
		end
		turn(m, m.hyaw or m.yaw, dt * 0.6)
		return
	end
	if now >= m.senseAt and not m.k.flee then
		m.senseAt = now + M.SENSE_EVERY * (0.8 + env.rand() * 0.4)
		for _, p in players do
			local dx, dz = p.x - m.x, p.z - m.z
			local d = math.sqrt(dx * dx + dz * dz)
			local kin = p.kin -- đang ngậm kẹo lặng
			if not p.dead and d <= m.k.sight * (kin and kin.thay or 1) * (env.mu and env.mu(p) or 1) and math.abs(p.y - m.y) <= M.EYE_UP and fooled(m, p) then
				if d <= (kin and kin.nghe or M.HEAR) or (math.abs(angleDiff(m.yaw, yawTo(dx, dz))) <= M.VIEW and env.see(m.x, m.y, m.z, p.x, p.y, p.z)) then
					engage(w, m, p.player, now, env, ev)
					return
				end
			end
		end
	end
	if m.goX then
		local dx, dz = m.goX - m.x, m.goZ - m.z
		local d = math.sqrt(dx * dx + dz * dz)
		if d < 1 or now >= m.untilT then
			m.goX = nil
			m.untilT = now + 2 + env.rand() * 5
		else
			go(m, dx / d, dz / d, m.k.walk)
			turn(m, yawTo(dx, dz), dt * 0.5)
		end
	elseif now >= m.untilT and not m.k.rinh then
		local a, r = env.rand() * math.pi * 2, env.rand() * M.WANDER
		m.goX, m.goZ, m.untilT = m.hx + math.cos(a) * r, m.hz + math.sin(a) * r, now + 5
	end
end

function think.chase(w, m, players, by, now, dt, env, ev)
	local k = m.k
	if k.flee then
		m.target = nil
		set(m, "idle", now)
		return
	end
	local t = by[m.target]
	if not t or t.dead or now >= m.retargetAt or w.lure and not t.decoy and now >= (m.lureAt or 0) then
		m.lureAt = now + 0.3
		m.retargetAt = now + 1
		t = chooseTarget(m, players, now)
		if t and t.player ~= m.target then
			m.target, m.slot = t.player, nil
		end
	end
	if not t or (m.x - m.hx) ^ 2 + (m.z - m.hz) ^ 2 > (m.leash or M.LEASH) ^ 2 and not m.only then
		goHome(m, now)
		return
	end
	local dx, dz = t.x - m.x, t.z - m.z
	local d = math.max(0.05, math.sqrt(dx * dx + dz * dz))
	local ux, uz, want = dx / d, dz / d, yawTo(dx, dz)
	local level = math.abs(t.y - m.y) < 6
	if m.slot and now > m.slotUntil then
		m.slot, m.cool = nil, now + 0.6
	end
	if now >= m.sideAt then
		m.sideAt = now + 2 + env.rand() * 3
		if env.rand() < 0.5 then
			m.side = -m.side
		end
	end
	local face = want
	local aligned = math.abs(angleDiff(m.yaw, want)) < math.rad(35)

	-- có người sau lưng: đá hậu, khỏi quay lại
	if level and now >= m.cool and math.abs(angleDiff(m.yaw, want)) > math.rad(120) then
		for n in k.attacks do
			local a = M.ATTACKS[n]
			if a.sau and d <= a.to and now >= (m.ready and m.ready[n] or 0) and askSlot(w, m, now) then
				begin(m, n, now, ev)
				return
			end
		end
	end

	-- nhảy sang chỗ khác quanh chỗ canh khi bị áp sát
	local doi = k.doi
	if doi and d < doi.gan and now >= (m.doiAt or 0) and now >= m.cool - 0.6 then
		m.doiAt = now + 1.5 -- chưa tìm được chỗ thì lát thử lại
		for _ = 1, 8 do
			local a = env.rand() * 2 * math.pi
			local x, z = m.hx + math.cos(a) * doi.xa, m.hz + math.sin(a) * doi.xa
			local y = env.ground(x, z, m.hy)
			if y and math.abs(y - m.hy) < 6 and (x - t.x) ^ 2 + (z - t.z) ^ 2 > 18 ^ 2 and env.clear(x, y, z, m.radius) and env.see(m.hx, m.hy, m.hz, x, y, z) then
				drop(m)
				m.x, m.y, m.z, m.ty, m.free, m.kx, m.kz, m.cx, m.cz = x, y, z, y, 0, 0, 0, 0, 0
				m.doiAt, m.cool, m.backing = now + doi.every, now + 0.9, 0
				table.insert(ev, { type = "nhay", id = m.id })
				return
			end
		end
	end

	if k.ranged then
		if d < k.near and m.backing < k.backFor and not (k.chem and d <= k.chem and now >= m.cool) then
			m.backing += dt
			if k.bay and now >= (m.bayAt or 0) then
				m.bayAt = now + k.bay.every
				L.datBay(w, m, now, ev)
			end
			local bx, bz = -ux, -uz
			if m.leash then -- canh một chỗ: càng xa chỗ canh thì càng lùi vòng về, không để bị dồn ra khỏi sân
				local hx, hz = m.hx - m.x, m.hz - m.z
				local h = math.sqrt(hx * hx + hz * hz)
				local pull = math.clamp((h - 8) / 8, 0, 2.5)
				if h > 0.1 then
					bx, bz = bx + hx / h * pull, bz + hz / h * pull
				end
				if bx * -ux + bz * -uz < 0 then -- đường về nằm sau lưng người: lách ngang qua
					local side = hx * -uz + hz * ux >= 0 and 1 or -1
					bx, bz = -uz * side, ux * side
				end
				local l = math.max(0.05, math.sqrt(bx * bx + bz * bz))
				bx, bz = bx / l, bz / l
			end
			go(m, bx, bz, k.back)
		else
			m.backing = math.max(0, m.backing - dt * 0.6)
			local open = false
			if d <= k.startAt and now >= m.cool then
				if now >= (m.seeAt or 0) then
					m.seeAt, m.sees = now + 0.25, env.see(m.x, m.y, m.z, t.x, t.y, t.z)
				end
				open = m.sees == true
				if open and aligned and canReach(m, d, now) and askSlot(w, m, now) and not tooSoon(w, m, now) then
					begin(m, chooseAttack(m, d, now, env.rand), now, ev)
					return
				end
			end
			if d > k.far or (now >= m.cool and d <= k.startAt and not open) then
				go(m, ux, uz, k.run)
			else
				go(m, -uz * m.side, ux * m.side, k.strafe)
			end
		end
	elseif askSlot(w, m, now) then
		if canReach(m, d, now) and level and aligned and not tooSoon(w, m, now) and env.see(m.x, m.y, m.z, t.x, t.y, t.z) then
			begin(m, chooseAttack(m, d, now, env.rand), now, ev)
			return
		end
		if d > k.close then
			go(m, ux, uz, k.run)
		end
	elseif d > k.ring + 2.5 then
		go(m, ux, uz, k.run)
	else -- chưa tới lượt: vờn quanh
		local out = math.clamp((d - k.ring) * 1.5, -k.strafe, k.strafe)
		m.vx, m.vz = -uz * m.side * k.strafe + ux * out, ux * m.side * k.strafe + uz * out
		if m.kind == "ChoTro" then
			face = yawTo(m.vx, m.vz)
		end
	end
	turn(m, face, dt)
end

-- gài một cái bẫy ngay dưới chân. Quá số thì cái cũ nhất tự gỡ
function L.datBay(w, m, now: number, ev)
	local b = m.k.bay
	local n, old = 0, nil
	for id, o in w.bay do
		if o.chu == m.id then
			n += 1
			old = old and old < id and old or id
		end
	end
	if n >= b.max then
		w.bay[old] = nil
		table.insert(ev, { type = "bayTan", bay = old })
	end
	w.bayId += 1
	local one = { id = w.bayId, chu = m.id, x = m.x, y = m.y, z = m.z, len = now + b.len, till = now + b.song, k = b, damage = math.floor(b.damage * m.dmg + 0.5) }
	w.bay[one.id] = one
	table.insert(ev, { type = "bay", who = m, bay = one })
end

-- bẫy đang há: ai giẫm trước thì dính. Chủ bẫy cũng dính nếu k.bay.chu
local function stepBay(w, players, now: number, ev)
	for id, o in w.bay do
		local sap, who = false, nil
		if now >= o.till then
			w.bay[id] = nil
			table.insert(ev, { type = "bayTan", bay = id })
			continue
		elseif now < o.len then
			continue
		end
		for _, p in players do
			if not p.dead and not p.decoy and math.abs(p.y - o.y) < 2.5 and (p.x - o.x) ^ 2 + (p.z - o.z) ^ 2 <= o.k.r ^ 2 then
				sap, who = true, p.player
				break
			end
		end
		for _, m in sap and {} or w.active do
			if m.state ~= "dead" and m.state ~= "idle" and m.state ~= "home" and (m.id ~= o.chu or o.k.chu and now >= o.len + 1.5) and math.abs(m.y - o.y) < 3 and (m.x - o.x) ^ 2 + (m.z - o.z) ^ 2 <= o.k.r ^ 2 then
				sap = true
				for _, e in L.snare(w, m, o.k.quai, now) do
					e.who = m
					table.insert(ev, e)
				end
				break
			end
		end
		if sap then
			w.bay[id] = nil
			table.insert(ev, { type = "baySap", bay = o, player = who })
		end
	end
end

-- xác Thợ Đốt Than tới giờ nổ: quái đứng trong vòng cũng dính (người thì server xét như vòng lửa)
local function stepNo(w, now: number, env, ev)
	for i = #w.no, 1, -1 do
		local o = w.no[i]
		if now >= o.t then
			table.remove(w.no, i)
			local near = {}
			for _, m in w.mobs do
				if (m.x - o.x) ^ 2 + (m.z - o.z) ^ 2 <= (o.r + m.radius * 0.5) ^ 2 and math.abs(m.y - o.y) < 7 then
					table.insert(near, m)
				end
			end
			for _, m in near do
				local _, list = L.hurt(w, m, o.damage, 16, now, nil, o.x, o.z, env)
				for _, e in list do
					e.who, e.by = m, o.by
					table.insert(ev, e)
				end
			end
		end
	end
end

-- tơ hồng: chạy ra xa quá dut, bà mối choáng hay gục thì đứt. Hết giờ mà còn buộc thì siết
local function stepTo(w, by, now: number, ev)
	for i = #w.to, 1, -1 do
		local o = w.to[i]
		local m, p = w.mobs[o.id], by[o.key]
		local d = m and p and math.sqrt((p.x - m.x) ^ 2 + (p.z - m.z) ^ 2) or math.huge
		if not m or m.state == "stagger" or m.state == "home" or not p or p.dead or d > o.cfg.dut then
			table.remove(w.to, i)
			table.insert(ev, { type = "toTan", id = o.id, to = o })
		elseif now >= o.till then
			table.remove(w.to, i)
			table.insert(ev, { type = "toTan", id = o.id, to = o, siet = { x = p.x, y = p.y, z = p.z } })
		end
	end
end

-- thả lửa: chỗ đầu đón đầu người đang chạy, các chỗ sau rải quanh. Mỗi chỗ là một đòn riêng, đã thả là rơi
local function dropFire(w, m, t, now: number, env, ev)
	local a = M.ATTACKS[m.atk.name]
	set(m, "recover", m.atk.hitAt + a.recover)
	if not t then
		return
	end
	local v = w.track[m.target] or { vx = 0, vz = 0 }
	local list = {}
	for i = 1, a.spots do
		local at = m.atk.hitAt + a.fall + (i - 1) * a.gap
		local lead = (at - now) * 0.55
		local x, z = t.x + v.vx * lead, t.z + v.vz * lead
		if a.hang then -- một vệt cháy dài ra trước mặt
			local fx, fz = forward(m.yaw)
			x, z = m.x + fx * a.hang * i, m.z + fz * a.hang * i
		elseif a.quat then -- xòe hình quạt
			local fx, fz = forward(m.yaw + (i - (a.spots + 1) / 2) * math.rad(26))
			x, z = m.x + fx * a.quat, m.z + fz * a.quat
		elseif i > 1 then
			local ang, r = env.rand() * 2 * math.pi, a.range * (0.9 + env.rand() * 0.7)
			x, z = x + math.cos(ang) * r, z + math.sin(ang) * r
		end
		local y = env.ground(x, z, (a.hang or a.quat) and m.y or t.y)
		if y then
			table.insert(list, { name = m.atk.name, id = m.id, seq = m.atk.seq * 4 + i, t = at, from = now, x = x, y = y, z = z, yaw = 0, cfg = { shape = "cone", range = a.range, half = math.pi, anyDir = true } })
		end
	end
	table.insert(ev, { type = "fire", id = m.id, list = list, damage = math.floor(a.damage * m.dmg + 0.5), don = a })
end

local function cutStrike(m)
	if m.strike and m.strike.cfg.shape ~= "arrow" and m.strike.cfg.shape ~= "ring" then -- tên đã bắn, sóng đã nện thì vẫn chạy
		m.strike.gone = true
	end
	m.strike = nil
end

-- đứng dậy khỏi chỗ nằm
function think.day(w, m, players, by, now, dt)
	local t = by[m.target]
	if t then
		turn(m, yawTo(t.x - m.x, t.z - m.z), dt * 0.5)
	end
	if now >= m.untilT then
		set(m, "chase", 0)
	end
end

local function release(w, m, t, now: number, env, ev)
	local name = m.atk.name
	local a = M.ATTACKS[name]
	if a.shape == "lua" then
		dropFire(w, m, t, now, env, ev)
		return
	end
	if a.shape == "ken" then
		set(m, "recover", m.atk.hitAt + a.recover)
		m.daThoi = true
		local n = 0
		for _, o in w.mobs do
			if o ~= m and o.state == "idle" and not o.wakeAt and not o.k.big and not o.k.rinh and not o.k.flee and not o.rieng and (o.x - m.x) ^ 2 + (o.z - m.z) ^ 2 <= a.range ^ 2 then
				o.wakeAt, o.wakeKey = now + 0.3 + n % 5 * 0.2, m.target
				n += 1
			end
		end
		table.insert(ev, { type = "ken", id = m.id, n = n, goi = math.max(0, a.goi - n), key = m.target })
		return
	end
	if a.shape == "to" then
		set(m, "recover", m.atk.hitAt + a.recover)
		if t and not t.decoy and (t.x - m.x) ^ 2 + (t.z - m.z) ^ 2 <= a.range ^ 2 and env.see(m.x, m.y, m.z, t.x, t.y, t.z) then
			local one = { id = m.id, key = m.target, seq = m.atk.seq, from = now, till = now + a.secs, cfg = a, damage = math.floor(a.damage * m.dmg + 0.5) }
			table.insert(w.to, one)
			table.insert(ev, { type = "to", id = m.id, to = one })
		end
		return
	end
	local reach = m.elite and M.ELITE.reach or 1
	local cfg = {
		shape = a.shape, range = a.shape == "cone" and a.range * reach or a.range, half = a.half,
		speed = a.speed, front = a.front, tail = a.tail,
	}
	local s = { name = name, id = m.id, seq = m.atk.seq, t = m.atk.hitAt, x = m.x, z = m.z, y = m.y, yaw = a.sau and angleDiff(0, m.yaw + math.pi) or a.lech and angleDiff(0, m.yaw + a.lech) or m.yaw, cfg = cfg }
	local fx, fz = forward(m.yaw)
	if a.shape == "cone" or a.shape == "ring" then
		set(m, "recover", m.atk.hitAt + a.recover)
	elseif a.shape == "arrow" and a.fan then -- bắn cả chùm: mỗi viên một đòn riêng, viên giữa nhắm thẳng
		local slope = 0
		if t then
			slope = math.clamp((t.y - m.y) / math.max(6, math.sqrt((t.x - m.x) ^ 2 + (t.z - m.z) ^ 2)), -0.6, 0.6)
		end
		for i = 1, a.fan do
			local yaw = m.yaw + (i - (a.fan + 1) / 2) * a.spread
			local ax, az = forward(yaw)
			local c = table.clone(cfg)
			c.range = math.max(1, env.shot(m.x, m.y, m.z, ax, slope, az, a.range))
			local one = { name = name, id = m.id, seq = m.atk.seq * 16 + i, t = m.atk.hitAt, x = m.x, z = m.z, y = t and t.y or m.y, yaw = yaw, cfg = c, fromY = m.y, dy = slope }
			table.insert(ev, { type = "strike", id = m.id, s = one, damage = math.floor(a.damage * m.dmg + 0.5), melee = false })
		end
		set(m, "recover", m.atk.hitAt + a.recover)
		return
	elseif a.shape == "dash" then
		local hit = env.wall(m.x, m.y, m.z, fx, fz, a.range + m.radius)
		if hit then
			cfg.range = math.max(0.5, hit - m.radius)
			m.dam = a.truCay
		else
			m.dam = nil
		end
		m.gone = 0
		set(m, "dash", s.t + cfg.range / a.speed)
	else
		local dy = 0
		if t then
			dy = math.clamp((t.y - m.y) / math.max(6, math.sqrt((t.x - m.x) ^ 2 + (t.z - m.z) ^ 2)), -0.6, 0.6)
			s.y = t.y -- chấm chênh cao theo chỗ người bị nhắm
		end
		s.fromY, s.dy = m.y, dy
		cfg.range = math.max(1, env.shot(m.x, m.y, m.z, fx, dy, fz, a.range))
		set(m, "recover", s.t + a.recover)
	end
	m.strike = s
	table.insert(ev, { type = "strike", id = m.id, s = s, damage = math.floor(a.damage * m.dmg + 0.5), melee = a.shape ~= "arrow" })
end

function think.windup(w, m, players, by, now, dt, env, ev)
	local a, atk = M.ATTACKS[m.atk.name], m.atk
	local t = by[m.target]
	if t and t.dead then
		if m.k.tha then
			drop(m)
			m.cool = now + 1
			set(m, "flinch", now + 0.3)
			table.insert(ev, { type = "flinch", id = m.id, untilT = m.untilT })
			return
		end
		t = nil
	end
	if t and now < atk.hitAt - M.LOCK and not a.sau then
		local dx, dz = t.x - m.x, t.z - m.z
		local d = math.sqrt(dx * dx + dz * dz)
		if a.shape == "arrow" then
			local v = w.track[m.target]
			if v then
				local lead = (d / a.speed + M.LOCK) * M.LEAD
				dx += v.vx * lead
				dz += v.vz * lead
			end
		end
		turn(m, yawTo(dx, dz), dt)
		if a.step and d > m.k.close * 0.8 then
			local fx, fz = forward(m.yaw)
			go(m, fx, fz, a.step)
		end
	end
	if now >= atk.hitAt then
		release(w, m, t, now, env, ev)
	end
end

function think.dash(w, m, players, by, now, dt, env, ev)
	local s = m.strike
	if not s then
		rest(m, now, env.rand)
		return
	end
	local want = math.min(s.cfg.range, (now - s.t) * s.cfg.speed)
	local len = math.min(6, want - m.gone)
	local fx, fz = forward(s.yaw)
	local did = len > 0 and travel(m, fx, fz, len, now, env, true) or 0
	m.gone += did
	if m.gone >= s.cfg.range - 0.05 or did < len - 0.01 or now > m.untilT + 0.5 then
		if m.dam then -- húc trúng cây, tường: choáng. Giữ nguyên đòn vừa lao để ai đứng sát cây vẫn dính
			drop(m)
			m.strike, m.dam = nil, nil
			set(m, "stagger", now + M.ATTACKS[s.name].truCay)
			table.insert(ev, { type = "stagger", id = m.id, untilT = m.untilT })
			return
		end
		set(m, "recover", math.max(now, s.t) + M.ATTACKS[s.name].recover)
	end
end

function think.recover(w, m, players, by, now, dt, env, ev)
	if now < m.untilT then
		return
	end
	local follow = m.atk and M.ATTACKS[m.atk.name].next
	local t = by[m.target]
	if follow and t and not t.dead and (t.x - m.x) ^ 2 + (t.z - m.z) ^ 2 < (m.k.startAt + 5) ^ 2 then
		begin(m, follow, now, ev)
		return
	end
	rest(m, now, env.rand)
end

function think.flinch(w, m, players, by, now)
	if now >= m.untilT then
		set(m, "chase", 0)
	end
end

-- vừa gạt được đòn: hạ kiếm xuống là đánh trả ngay
function think.guard(w, m, players, by, now, dt)
	local t = by[m.target]
	if t then
		turn(m, yawTo(t.x - m.x, t.z - m.z), dt)
	end
	if now >= m.untilT then
		m.cool = math.min(m.cool, now)
		set(m, "chase", 0)
	end
end

function think.stagger(w, m, players, by, now)
	if now >= m.untilT then
		m.poise = m.k.poise
		m.cool = now + 0.5
		set(m, "chase", 0)
	end
end

function think.home(w, m, players, by, now, dt)
	local dx, dz = m.hx - m.x, m.hz - m.z
	local d = math.sqrt(dx * dx + dz * dz)
	m.hp = math.min(m.maxHp, m.hp + m.maxHp * M.HOME_REGEN * dt)
	if d < 2.5 then
		m.hp, m.poise, m.chat = m.maxHp, m.k.poise, nil
		set(m, "idle", now + 1)
	elseif now >= m.untilT then
		settleHome(m, now)
	else
		go(m, dx / d, dz / d, M.HOME_SPEED)
		turn(m, yawTo(dx, dz), dt)
	end
end

-- chọn con nào được tính: có người ở gần, con đang đánh nhau được ưu tiên
local function pick(w, players, now: number)
	local near = {}
	for _, m in w.mobs do
		local best = math.huge
		for _, p in players do
			best = math.min(best, (p.x - m.x) ^ 2 + (p.z - m.z) ^ 2)
		end
		if best <= M.AWAKE ^ 2 then
			m.rank = math.sqrt(best) - (m.rieng and 2000 or m.state ~= "idle" and 1000 or 0) -- quái gọi riêng luôn được thức
			table.insert(near, m)
		elseif m.state ~= "idle" then
			settleHome(m, now) -- không còn ai quanh đây: về trại luôn
		elseif m.march then
			m.x, m.y, m.z, m.ty, m.free = m.hx, m.hy, m.hz, m.hy, 0
		end
	end
	table.sort(near, function(a, b)
		if a.rank == b.rank then
			return a.id < b.id
		end
		return a.rank < b.rank
	end)
	for i = #near, M.MAX_AWAKE + 1, -1 do
		local m = near[i]
		if m.state ~= "idle" then
			drop(m)
			set(m, "chase", 0)
		end
		near[i] = nil
	end
	w.active = near
end

local FIXED = { windup = true, dash = true, stagger = true, guard = true, day = true }

-- tản ra: cộng thêm lực đẩy khỏi con bên cạnh và khỏi người
local function spread(list, players)
	for _, m in list do
		m.px, m.pz = 0, 0
	end
	for i, a in list do
		for j = i + 1, #list do
			local b = list[j]
			local dx, dz = a.x - b.x, a.z - b.z
			local need = a.radius + b.radius + M.GAP + 1.4
			local d2 = dx * dx + dz * dz
			if d2 < need * need and math.abs(a.y - b.y) < 6 then
				local d = math.sqrt(d2)
				if d < 0.05 then -- trùng khít: tách theo id cho chắc
					local ang = a.id * 2.4
					dx, dz, d = math.cos(ang) * 0.05, math.sin(ang) * 0.05, 0.05
				end
				local f = (need - d) * 5
				local fa = FIXED[a.state] and 0 or FIXED[b.state] and f * 1.6 or f
				local fb = FIXED[b.state] and 0 or FIXED[a.state] and f * 1.6 or f
				a.px += dx / d * fa
				a.pz += dz / d * fa
				b.px -= dx / d * fb
				b.pz -= dz / d * fb
			end
		end
		if not FIXED[a.state] then
			for _, p in players do
				local dx, dz = a.x - p.x, a.z - p.z
				local need = a.radius + 2
				local d = math.sqrt(dx * dx + dz * dz)
				if not p.dead and d < need and d > 0.05 and math.abs(a.y - p.y) < 5 then
					a.px += dx / d * (need - d) * 7
					a.pz += dz / d * (need - d) * 7
				end
			end
		end
	end
end

-- một nhịp. Trả về sự kiện: alert | attack | strike { s, damage, melee }
function L.step(w, players, now: number, dt: number, env)
	local ev = {}
	dt = math.clamp(dt, 0, M.MAX_DT) -- server khựng thì quái không nhảy vọt
	local by, track = {}, {}
	w.lure = false -- đang có bóng của Kịch Sĩ: con nào đang nhắm người thì chọn lại ngay
	for _, p in players do
		by[p.player] = p
		w.lure = w.lure or p.decoy == true
		local o = w.track[p.player]
		local vx, vz = 0, 0
		if o and now - o.t > 1e-3 then
			-- lọc mượt, bỏ qua cú dịch chuyển (hồi sinh)
			local a = math.clamp((now - o.t) * 8, 0, 1)
			local nx, nz = (p.x - o.x) / (now - o.t), (p.z - o.z) / (now - o.t)
			if nx * nx + nz * nz < 60 * 60 then
				vx, vz = o.vx + (nx - o.vx) * a, o.vz + (nz - o.vz) * a
			end
		elseif o then
			vx, vz = o.vx, o.vz
		end
		track[p.player] = { x = p.x, z = p.z, t = now, vx = vx, vz = vz }
	end
	w.track = track
	if now >= w.pickAt then
		w.pickAt = now + M.PICK_EVERY
		pick(w, players, now)
	end
	local list = w.active
	for i = #list, 1, -1 do
		if list[i].state == "dead" then
			table.remove(list, i)
		end
	end
	for _, m in list do
		m.vx, m.vz = 0, 0
		m.slowK = now < (m.slowTill or 0) and 0.4 or 1 -- dính dây bẫy, ấn Trói
		if m.state ~= "stagger" and now - m.lastHitAt > M.POISE_DELAY then
			m.poise = math.min(m.k.poise, m.poise + M.POISE_REGEN * dt)
		end
		think[m.state](w, m, players, by, now, dt, env, ev)
	end
	stepBay(w, players, now, ev)
	stepNo(w, now, env, ev)
	stepTo(w, by, now, ev)
	spread(list, players)
	local fade, ease = math.exp(-10 * dt), 1 - math.exp(-12 * dt)
	for _, m in list do
		if m.state ~= "dash" then
			-- đổi hướng từ từ: đi mềm hơn và đỡ phải dò lại địa hình
			m.cx += (m.vx + m.px - m.cx) * ease
			m.cz += (m.vz + m.pz - m.cz) * ease
			local vx, vz = m.cx + m.kx, m.cz + m.kz
			local v = math.sqrt(vx * vx + vz * vz)
			if v > 0.6 then
				travel(m, vx / v, vz / v, math.min(v, 30) * dt, now, env)
			end
		else
			m.cx, m.cz = 0, 0
		end
		m.kx *= fade
		m.kz *= fade
	end
	return ev
end

-- kiếm sĩ gạt đòn: chỉ đòn nhẹ từ phía trước, lúc nó đang rảnh tay
local function blocks(m, poise: number, now: number, fromX: number?, fromZ: number?, env): boolean
	local b = m.k.block
	if b and b.luon then -- khiên tháp: che suốt, chỉ hở lúc choáng, giật mình, vừa đánh xong
		return fromX ~= nil and fromZ ~= nil and poise < b.heavy and m.state ~= "stagger" and m.state ~= "flinch" and m.state ~= "recover" and m.state ~= "dash" and math.abs(angleDiff(m.yaw, yawTo(fromX - m.x, fromZ - m.z))) <= b.goc
	end
	if not b or not fromX or not fromZ or poise <= 0 or poise >= b.heavy or (fromX - m.x) ^ 2 + (fromZ - m.z) ^ 2 > b.near ^ 2 or math.abs(angleDiff(m.yaw, yawTo(fromX - m.x, fromZ - m.z))) > math.rad(70) then
		return false
	elseif m.state == "guard" then
		return true
	end
	if m.state ~= "chase" or now < (m.blockAt or 0) or env.rand() >= b.chance then
		return false
	end
	m.blockAt = now + b.every
	return true
end

-- người đứng bên hông yếu của nó không
function L.hong(m, fromX: number?, fromZ: number?): boolean
	local h = m.k.hong
	if not h or not fromX or not fromZ then
		return false
	end
	local a = angleDiff(m.yaw, yawTo(fromX - m.x, fromZ - m.z))
	return a >= h.tu and a <= h.den
end

-- người chơi (key) đánh trúng, đứng ở (fromX, fromZ). Trả về sát thương thật, sự kiện: dead | stagger | flinch | guard | alert
-- quiet: độc ăn dần, chỉ mất máu chứ không giật mình, không lộ chỗ người đánh
function L.hurt(w, m, damage: number, poise: number, now: number, key: any, fromX: number?, fromZ: number?, env, quiet: boolean?)
	local ev = {}
	if m.state == "dead" then
		return 0, ev
	end
	local k = m.k
	local block = damage > 0 and not quiet and blocks(m, poise, now, fromX, fromZ, env)
	local mult = m.state == "stagger" and M.STAGGER_MULT or block and 1 - k.block.cut or 1
	if damage > 0 and not quiet and L.hong(m, fromX, fromZ) then
		mult *= k.hong.k
	end
	local goc = fromX and fromZ and math.abs(angleDiff(m.yaw, yawTo(fromX - m.x, fromZ - m.z))) or 0
	if k.lung and not quiet and goc >= k.lung.tu and m.state ~= "stagger" then -- lưng đeo cánh cửa cống: đỡ bớt
		mult *= k.lung.k
	end
	local dealt = damage > 0 and math.max(1, math.floor(damage * mult + 0.5)) or 0
	m.hp = math.max(0, m.hp - dealt)
	if not quiet then
		m.lastHitAt, m.grudge = now, key
	end
	if m.hp <= 0 then
		cutStrike(m)
		drop(m)
		m.state, m.target = "dead", nil
		w.mobs[m.id] = nil
		table.insert(ev, { type = "dead", id = m.id })
		if m.ban and not m.dut then
			dutOng(w, m, now, ev)
		end
		local no = k.no
		if no and not (env and env.tat and env.tat(m.x, m.z)) then -- gục thì nổ
			local t = now + no.secs
			local list = {}
			for i = 0, (no.lan or 1) - 1 do -- lan: đám bào tử còn lơ lửng, hại thêm mấy nhịp nữa
				local at = t + i * (no.nhip or 0)
				table.insert(w.no, { t = at, x = m.x, y = m.y, z = m.z, r = no.range, damage = no.quai, by = key })
				table.insert(list, { name = "No", id = m.id, seq = m.seq * 4 + 9 + i * 1000, t = at, from = i == 0 and now or at - no.nhip, x = m.x, y = m.y, z = m.z, yaw = 0, cfg = { shape = "cone", range = no.range, half = math.pi, anyDir = true } })
			end
			table.insert(ev, { type = "fire", id = m.id, damage = math.floor(no.damage * m.dmg + 0.5), list = list, don = no })
		end
		return dealt, ev
	end
	-- Cá Nuốt Chuông: đánh trúng sườn thì chuông trong bụng kêu, đủ số lần thì nó choáng. Choáng đủ lượt thì chuông rơi ra
	local ch = k.chuong
	if ch and m.sot > 0 and dealt > 0 and not quiet and m.state ~= "stagger" and now >= (m.keuAt or 0) and goc >= ch.tu and goc <= ch.den then
		m.keuAt, m.keu = now + ch.nghi, (m.keu or 0) + 1
		table.insert(ev, { type = "keu", id = m.id, n = m.keu })
		if m.keu >= ch.can then
			m.keu, m.luot = 0, (m.luot or 0) + 1
			if m.luot >= ch.lan then
				m.sot = 0
				table.insert(ev, { type = "vo", id = m.id, con = 0 })
			end
			for _, e in L.snare(w, m, ch.choang, now) do
				table.insert(ev, e)
			end
		end
	end
	-- vỡ sọt than: đếm máu mất từ những đòn đánh vào lưng
	local sot = k.sot
	if sot and sot.mau and m.sot > 0 and fromX and fromZ and dealt > 0 and math.abs(angleDiff(m.yaw, yawTo(fromX - m.x, fromZ - m.z))) * (sot.truoc and -1 or 1) > math.rad(sot.truoc and -70 or 95) then
		m.lung = (m.lung or 0) + dealt
		if m.lung >= m.maxHp * sot.mau then
			m.lung, m.sot = 0, m.sot - 1
			m.dmg *= sot.bot
			table.insert(ev, { type = "vo", id = m.id, con = m.sot })
			for _, e in L.snare(w, m, sot.khuyu, now) do
				table.insert(ev, e)
			end
			if k.ong then
				dutOng(w, m, now, ev)
			end
			local list = {} -- than đổ: mỗi đám cháy theo nhịp, đám nào cũng có vòng báo trước
			for i = 1, sot.dom do
				local a = m.yaw + math.pi + (i - (sot.dom + 1) / 2) * math.rad(50)
				local fx, fz = forward(a)
				local x, z = m.x + fx * sot.xa, m.z + fz * sot.xa
				local y = env.ground(x, z, m.y)
				for j = 1, y and sot.lan or 0 do
					table.insert(list, { name = "ThanDo", id = m.id, seq = 5e5 + m.sot * 100 + i * 10 + j, t = now + j * sot.nhip, from = now + (j - 1) * sot.nhip, x = x, y = y, z = z, yaw = 0, cfg = { shape = "cone", range = sot.r, half = math.pi, anyDir = true } })
				end
			end
			if #list > 0 then
				table.insert(ev, { type = "fire", id = m.id, list = list, damage = math.floor(sot.damage * m.dmg + 0.5) })
			end
		end
	end
	if quiet then
		return dealt, ev
	end
	if key ~= nil then
		local near = (m.x - m.hx) ^ 2 + (m.z - m.hz) ^ 2 < ((m.leash or M.LEASH) * 0.7) ^ 2
		if not k.flee and (m.state == "idle" or (m.state == "home" and near)) then
			engage(w, m, key, now, env, ev)
		end
	end
	w.pickAt = math.min(w.pickAt, now)
	if m.state == "stagger" or m.state == "home" then
		return dealt, ev
	end
	if block then
		if m.state ~= "guard" and (not k.block.luon or m.state == "chase") then
			drop(m)
			set(m, "guard", now + k.block.secs)
			table.insert(ev, { type = "guard", id = m.id, untilT = m.untilT })
		end
		return dealt, ev
	end
	m.poise -= poise
	local busy = m.state == "windup" or m.state == "dash"
	local moved = true
	if m.poise <= 0 then
		m.poise = 0
		cutStrike(m)
		drop(m)
		set(m, "stagger", now + (k.big and M.BIG_STAGGER or M.STAGGER))
		table.insert(ev, { type = "stagger", id = m.id, untilT = m.untilT })
	elseif damage > 0 and (now >= m.flinchAt and (not busy or poise >= k.armor) or m.state == "windup" and M.ATTACKS[m.atk.name].ngat) then -- ngat: đang quay cống, trúng đòn nào cũng đứt
		m.flinchAt = now + k.flinchEvery
		if busy then
			cutStrike(m)
		end
		drop(m)
		m.cool = math.max(m.cool, now + k.flinch + 0.2 + env.rand() * 0.6)
		set(m, "flinch", now + k.flinch)
		table.insert(ev, { type = "flinch", id = m.id, untilT = m.untilT })
	else
		moved = not busy
	end
	if moved and fromX and fromZ then
		local dx, dz = m.x - fromX, m.z - fromZ
		local d = math.sqrt(dx * dx + dz * dz)
		if d > 0.05 then
			local push = (poise >= 12 and 17 or 10) * (k.big and 0.15 or m.elite and 0.3 or 1)
			m.kx, m.kz = dx / d * push, dz / d * push
		end
	end
	return dealt, ev
end

-- vướng võng, sụp hố: đứng im secs giây như đang choáng, con to cũng vậy. Đang kẹt lâu hơn thì giữ nguyên
function L.snare(w, m, secs: number, now: number)
	local ev = {}
	if w.mobs[m.id] ~= m or m.state == "stagger" and m.untilT >= now + secs then
		return ev
	end
	cutStrike(m)
	drop(m)
	m.kx, m.kz, m.cx, m.cz, m.goX = 0, 0, 0, 0, nil
	set(m, "stagger", now + secs)
	table.insert(ev, { type = "stagger", id = m.id, untilT = m.untilT })
	return ev
end

-- ===== hình học =====

-- đòn quái chấm trúng người. Cùng kiểu BossLogic.testStrike. Không nhảy cóc: quét cả đoạn từ lần xét trước,
-- lần xét đầu thì quét từ lúc tung đòn. s.gone = quái chết / choáng giữa chừng.
function L.testStrike(s, evalT: number, px: number, pz: number, airborne: boolean?, prevT: number?, fromX: number?, fromZ: number?): (string, number)
	if s.gone then
		return "miss", s.t
	end
	local a = s.cfg
	if a.shape ~= "dash" and a.shape ~= "arrow" then
		return BL.testStrike(s, evalT, px, pz, airborne == true, prevT, fromX, fromZ)
	end
	if evalT < s.t then
		return "wait", evalT
	end
	local start = math.max(s.t, prevT or s.t)
	local before, gone = (start - s.t) * a.speed, math.min(a.range, (evalT - s.t) * a.speed)
	if before >= a.range and prevT then
		return "miss", evalT
	end
	local fx, fz = forward(s.yaw)
	local function touch(x: number, z: number): number?
		local dx, dz = x - s.x, z - s.z
		local along, side = dx * fx + dz * fz, math.abs(dx * fz - dz * fx)
		if side <= a.half and along >= before - a.tail and along <= gone + a.front then
			return math.clamp(s.t + math.max(0, along - a.front) / a.speed, math.min(start, evalT), evalT)
		end
		return nil
	end
	local t = (fromX and fromZ and touch(fromX, fromZ)) or touch(px, pz)
	if t then
		return "hit", t
	end
	return "wait", evalT
end

-- người ở (x, y chân, z) chém: những con trúng đòn, gần và ngay trước mặt xếp trước.
-- range tính từ người tới MÉP thân quái
function L.inReach(mobs, x: number, y: number, z: number, lookX: number, lookZ: number, range: number, minDot: number, maxTargets: number)
	local out = {}
	local lm = math.sqrt(lookX * lookX + lookZ * lookZ)
	local cone = math.acos(math.clamp(minDot, -1, 1))
	for _, m in mobs do
		local dx, dz = m.x - x, m.z - z
		if m.k.dai then -- thân dài: lấy chỗ gần nhất trên đoạn dọc thân
			local fx, fz = forward(m.yaw)
			local u = math.clamp(-(dx * fx + dz * fz), -m.k.dai, m.k.dai)
			dx, dz = dx + fx * u, dz + fz * u
		end
		local d = math.sqrt(dx * dx + dz * dz)
		local gap = math.sqrt(math.max(0, d - m.radius) ^ 2 + math.max(0, math.abs(m.y - y) - 3) ^ 2)
		if m.state ~= "dead" and gap <= range then
			local off = 0
			if lm > 0.01 and d > 0.3 then
				local ang = math.acos(math.clamp((dx * lookX + dz * lookZ) / (d * lm), -1, 1))
				off = math.max(0, ang - math.asin(math.min(1, m.radius / d)))
			end
			if off <= cone then
				table.insert(out, { m = m, score = gap + off * 2 })
			end
		end
	end
	table.sort(out, function(a, b)
		if a.score == b.score then
			return a.m.id < b.m.id
		end
		return a.score < b.score
	end)
	local list = {}
	for i = 1, math.min(#out, maxTargets) do
		list[i] = out[i].m
	end
	return list
end

-- ===== gói mạng: 8 byte giờ + 8 byte gốc toạ độ + 12 byte mỗi con =====
-- map to và nằm xa gốc thế giới (tới hơn 3.000 stud) nên số 16 bit không chứa nổi toạ độ thật: gửi kèm gốc, mỗi con chỉ ghi phần lệch
local SCALE = 24
local ROW, HEAD = 12, 16
L.MAX_ROWS = 73 -- 16 + 73 * 12 = 892 byte

local function put(b: buffer, o: number, v: number)
	buffer.writei16(b, o, math.clamp(math.round(v * SCALE), -32768, 32767))
end

function L.pack(list, now: number): buffer
	local n = math.min(#list, L.MAX_ROWS)
	local b = buffer.create(HEAD + n * ROW)
	local ox, oz = n > 0 and math.round(list[1].x) or 0, n > 0 and math.round(list[1].z) or 0
	buffer.writef64(b, 0, now)
	buffer.writef32(b, 8, ox)
	buffer.writef32(b, 12, oz)
	for i = 1, n do
		local m, o = list[i], HEAD + (i - 1) * ROW
		buffer.writeu16(b, o, m.id % 65536)
		put(b, o + 2, m.x - ox)
		put(b, o + 4, m.y)
		put(b, o + 6, m.z - oz)
		buffer.writeu16(b, o + 8, math.round((m.yaw % (2 * math.pi)) / (2 * math.pi) * 65535))
		buffer.writeu8(b, o + 10, CODE[m.state] or 1)
		buffer.writeu8(b, o + 11, math.clamp(math.ceil(m.hp / m.maxHp * 255), 0, 255))
	end
	return b
end

-- each(id, x, y, z, yaw, state, hp 0..1)
function L.unpack(b: buffer, each): number
	local now, ox, oz = buffer.readf64(b, 0), buffer.readf32(b, 8), buffer.readf32(b, 12)
	for o = HEAD, buffer.len(b) - ROW, ROW do
		each(
			buffer.readu16(b, o), ox + buffer.readi16(b, o + 2) / SCALE, buffer.readi16(b, o + 4) / SCALE, oz + buffer.readi16(b, o + 6) / SCALE,
			buffer.readu16(b, o + 8) / 65535 * 2 * math.pi, L.STATES[buffer.readu8(b, o + 10)] or "idle", buffer.readu8(b, o + 11) / 255
		)
	end
	return now
end

return L
