-- Mô phỏng boss đêm bằng code luật thật (BossLogic + CombatLogic + DownLogic). doi-*.spec và boss-*.spec dùng chung.
-- Người chơi giả: né đúng với xác suất skill, đánh lúc boss hở, ai không nằm trong đường đòn thì cứ đánh, có người gục thì người đứng
-- gần nhất chạy tới đánh dậy. Boss mới: đi khỏi vạch / vòng báo, ra khỏi lửa, đoán đúng hình thật với xác suất GUESS.
-- o.stand: "chum" cả đội dồn một phía (đòn nào cũng dính cả), còn lại mỗi người vào từ một hướng ngẫu nhiên. Người thật nằm giữa hai kiểu này.
-- o.selfWake: chơi một mình được tự dậy 1 lần. o.revive = false: gục là nằm luôn.
-- o.kho: bậc Sương Đặc. o.heroes = { tên... }: đánh bằng nhân vật thật (vũ khí riêng, kỹ năng, chiêu cuối), chỉ số vẫn theo NightConfig.who.
local C = require("../../src/shared/CombatConfig")
local L = require("../../src/shared/CombatLogic")
local B = require("../../src/shared/BossConfig")
local BL = require("../../src/shared/BossLogic")
local D = require("../../src/shared/DownLogic")
local N = require("../../src/shared/NightConfig")
local DK = require("../../src/shared/DoKhoLogic")
local CQ = require("../../src/shared/CoQuanLogic")
local H = require("../../src/shared/NhanVat")
local HL = require("../../src/shared/NhanVatLogic")
local K = require("../../src/shared/LootLogic")
local S = {}

local GUESS = 0.6 -- đoán đúng hình thật
local SEE, REACT, HOT = 0.8, 0.35, 0.5 -- giây: tìm hình thật | nhận ra dấu báo rồi mới đi | đứng trong lửa rồi mới nhận ra
local SLIP = 0.12 -- đang đi quanh vũng nước: mỗi giây chừng này phần khả năng lỡ chân bước xuống

function S.with(t)
	local m = table.clone(C.MODS)
	for k, v in t do m[k] = v end
	return m
end

-- đánh thường xen đòn nặng. Thợ Săn bắn từ xa
local PLAN = { TienPhong = { "light", "light", "light", "heavy" }, ThoSan = { "shot" }, ThoKhacAn = { "light", "light", "light", "heavy" }, KichSi = { "light", "light", "light", "heavy" } }
local function heroMods(id, who)
	local m = K.mods(K.new(id))
	m.hpMax, m.dmg, m.flasks = math.floor(m.hpMax * who.hpMax / C.HP + 0.5), m.dmg * who.dmg, who.flasks
	return m
end

function S.sim(night, seed, skill, n, o)
	local s = seed
	local function rand() s = (s * 1103515245 + 12345) % 2147483648; return s / 2147483648 end
	local kho, team0 = o.kho or 0, o.heroes
	local base = B.get(o.boss or N[night].boss)
	local cfg, mods = DK.boss(base, kho, n), S.with(o.mods or N[night].who)
	if o.te then -- đêm đã dâng Vật Tế
		cfg = CQ.offered(cfg, n)
	end
	local te = o.te and CQ.TE.mau or 1
	mods.flasks = DK.flasks(mods.flasks, kho)
	if team0 then
		L.HEROES, L.WEAPONS = H.TABLE, require("../../src/shared/Weapons")
	end
	local hw = team0 and HL.new()
	local pair, bong = cfg.PAIR ~= nil, cfg.BONG ~= nil
	local old = base == B and not team0 -- Kẻ Gác Chuông: giữ nguyên cách tính từ bước 3 để so được với số cũ
	local b, now, dt = BL.new(0, 0, 0, n, 0, cfg), 0, 1 / 60
	b.maxHp *= te * N[night].hp * (o.mult and o.mult / cfg.HP_MULT[n] or 1)
	b.hp = b.maxHp
	if pair and not team0 then -- phần máu riêng từng con cũng phải nhân (trước bước 9 quên, nên bài đo ra yếu hơn trong game)
		b = BL.new(0, 0, 0, n, 0, cfg)
		BL.scale(b, te * N[night].hp * (o.mult and o.mult / cfg.HP_MULT[n] or 1))
	end
	if team0 then -- giống Fight.start: cặp chó thì phần máu riêng từng con cũng phải nhân
		b = BL.new(0, 0, 0, n, 0, cfg)
		BL.scale(b, te * N[night].hp * DK.at(kho).bossMau)
	end
	local team, strikes, stat = {}, {}, { downs = 0, saves = 0, took = {}, splits = 0, found = 0 }
	for i = 1, n do
		local a = (i - 1) / n * 2 * math.pi
		if n > 1 then a = o.stand == "chum" and i * 0.4 or rand() * 2 * math.pi end
		local id = team0 and team0[(i - 1) % #team0 + 1]
		local own = mods
		if id then
			own = heroMods(id, N[night].who)
			own.flasks = DK.flasks(own.flasks, kho)
		end
		team[i] = { f = L.new(0, own), x = math.sin(a) * 12, z = math.cos(a) * 12, downs = 0, id = id, key = i, dmg = own.dmg, y = 0, yaw = 0, n = 0, far = id == "ThoSan", dir = i % 2 * 2 - 1 }
	end
	local function took(name, v) stat.took[name] = (stat.took[name] or 0) + v end
	local function fell(m)
		m.downs += 1; stat.downs += 1
		m.plan, m.plan2, m.flee, m.hot, m.list = nil, nil, nil, nil, nil
		m.down = D.new(m.downs, now, false)
	end
	-- lúc bấm né: đúng thì ngay trước đòn, sai thì sớm quá
	local function plan(m, at)
		at -= rand() < skill and 0.15 or 0.7
		if cfg.ECHO then -- tiếng vọng chen giữa các đòn: nhớ hết, tới lượt nào né lượt đó
			m.list = m.list or {}
			table.insert(m.list, at)
			table.sort(m.list)
			m.plan, m.plan2 = m.list[1], m.list[2]
		elseif old or not m.plan then m.plan = at else m.plan2 = at end
	end
	local function gap(m, p) return math.sqrt((m.x - p.x) ^ 2 + (m.z - p.z) ^ 2) end
	local function live(p) if pair then return not p.fallen end return p == b or b.clones ~= nil and b.clones[p.id] == p and not p.gone end
	-- hướng ngắn nhất để bước ra khỏi vạch hoặc vòng
	local function out(m, e, a)
		if e.spots then
			for _, p in e.spots do
				local d = gap(m, p)
				if d <= a.radius + 0.5 then
					if d < 0.1 then local r = rand() * 6.28; return math.sin(r), math.cos(r) end
					return (m.x - p.x) / d, (m.z - p.z) / d
				end
			end
		end
		if a.shape == "cone" then -- tiếng vọng của nhát chém: bước ngang ra khỏi đường chém
			local fx, fz = BL.forward(e.yaw)
			local dx, dz = m.x - e.x, m.z - e.z
			local d = math.sqrt(dx * dx + dz * dz)
			if d <= a.range + 0.5 and (d <= 2 or math.abs(BL.angleDiff(e.yaw, BL.yawTo(dx, dz))) <= a.half + 0.1) then
				local k = dx * fz - dz * fx < 0 and -1 or 1
				return fz * k, -fx * k
			end
			return nil, nil
		end
		for _, yaw in e.yaws or {} do
			local fx, fz = BL.forward(yaw)
			local dx, dz = m.x - e.x, m.z - e.z
			local side = dx * fz - dz * fx
			if math.abs(side) <= a.half + 0.5 and dx * fx + dz * fz >= -1 then
				local k = side < 0 and -1 or 1
				return fz * k, -fx * k
			end
		end
		return nil, nil
	end
	local function pick(m, wait)
		local all = BL.bodies(b)
		if bong then -- Chúa Nai: hình thật ở gần thì đánh nó, không thì chém bóng gần nhất
			m.pick = nil
			for _, k in all do if not m.pick or gap(m, k) < gap(m, m.pick) then m.pick = k end end
			if gap(m, b) < 16 then m.pick = b end
			m.look = now
			return
		end
		if pair then -- cặp chó: đánh con gần nhất
			m.pick = nil
			for _, k in all do if not m.pick or gap(m, k) < gap(m, m.pick) then m.pick = k end end
			m.look = now
			return
		end
		if b.clones and #all > 1 then
			m.pick = rand() < GUESS and b or all[2 + math.floor(rand() * (#all - 1))]
			m.look = now + wait
		else
			m.pick = nil
		end
	end
	-- Mẹ Đầm Lầy: nước nằm lại 10-20 giây và ngập đúng chỗ đang đứng đánh, nên phải biết đi vòng và đổi chỗ đứng.
	-- (lửa của Cổ Thụ tắt sau 5-6 giây: vẫn dùng cách cũ, đứng chờ ngoài mép)
	local function wet(x, z, pad)
		for _, k in b.zones do
			local r = cfg.ATTACKS[k.name].radius + pad
			for _, p in k.spots or {} do
				if (x - p.x) ^ 2 + (z - p.z) ^ 2 <= r * r then return true end
			end
		end
		return false
	end
	-- hướng tới chỗ khô gần nhất, quanh foe thì ưu tiên chỗ còn với tới foe
	local function dry(m, foe, stop)
		local best, bx, bz
		for r = 2, 18, 2 do
			for i = 0, 15 do
				local a = i / 16 * 2 * math.pi
				local x, z = m.x + math.sin(a) * r, m.z + math.cos(a) * r
				if not wet(x, z, 0.4) and x * x + z * z < 43 ^ 2 then
					local cost = r + math.max(0, math.sqrt((x - foe.x) ^ 2 + (z - foe.z) ^ 2) - stop) * 0.5
					if not best or cost < best then best, bx, bz = cost, math.sin(a), math.cos(a) end
				end
			end
		end
		return bx, bz
	end
	-- đi tới goal mà không lội: chỗ đứng khô quanh goal gần mình nhất, bị chắn thì lách dần sang hai bên
	local function skirt(m, goal, stop, step)
		local gx, gz, best = goal.x, goal.z, nil
		for i = 0, 23 do
			local a = i / 24 * 2 * math.pi
			local x, z = goal.x + math.sin(a) * (stop - 0.3), goal.z + math.cos(a) * (stop - 0.3)
			local d = math.sqrt((x - m.x) ^ 2 + (z - m.z) ^ 2)
			if not wet(x, z, 0.4) and x * x + z * z < 43 ^ 2 and (not best or d < best) then best, gx, gz = d, x, z end
		end
		local to = BL.yawTo(gx - m.x, gz - m.z)
		local side = m.side or 1
		for _, off in { 0, 0.4, -0.4, 0.8, -0.8, 1.2, -1.2, 1.7, -1.7, 2.2 } do
			local fx, fz = BL.forward(to + off * side)
			if not wet(m.x + fx * 1.2, m.z + fz * 1.2, 0) then
				if math.abs(off) > 0.1 then m.side = off * side < 0 and -1 or 1 end
				return fx * step, fz * step
			end
		end
		return 0, 0
	end
	local up = {}
	-- chém trúng một thân của boss. Trả về true nếu boss chết
	local function strike(foe, damage, poise)
		local evs
		if pair or bong then
			local chiu = BL.chiu(b, foe)
			evs = BL.hurt(b, damage * chiu, poise * chiu, now, foe)
		elseif foe ~= b then
			evs = BL.shatter(b, foe.id, now)
			for _, e in evs do
				for _, q in up do
					local g = gap(q, e)
					if not q.f.dead and g < cfg.ATTACKS.VoGuong.range + 1 then plan(q, e.hitAt + g / cfg.ATTACKS.VoGuong.speed) end
				end
			end
		else
			evs = BL.hurt(b, damage, poise, now)
		end
		for _, e in evs do
			if e.type == "bossDead" then return true end
			if e.type == "reveal" then stat.found += 1 end
		end
		return false
	end
	-- kỹ năng, chiêu cuối của nhân vật trúng boss (như Fight.strikeFoe)
	local function land(hits)
		local fed = {}
		for _, h in hits do
			local ref, who = h.foe.ref, team[h.by]
			if b.state == "dead" or b.state == "hidden" or not live(ref) or ref ~= b and not pair and not bong and h.kind == "tick" then continue end
			if h.slow then b.slowTill = math.max(b.slowTill or 0, now + h.slow) end
			if h.kind == "skill" and not fed[h.by] then fed[h.by] = true; L.charge(who.f, "skill") end
			if (h.damage > 0 or h.poise > 0 or ref ~= b) and strike(ref, h.damage, h.poise) then return true end
		end
		return false
	end
	while now < 900 do
		now += dt
		up = {}
		for _, m in team do if not m.f.dead then table.insert(up, m) end end
		local targets, foes, lure = up, nil, false
		if hw then
			foes = {}
			for _, k in BL.bodies(b) do table.insert(foes, { x = k.x, y = 0, z = k.z, radius = cfg.RADIUS, ref = k, boss = true }) end
			local fake = HL.decoys(hw, now)
			if #fake > 0 then
				lure, targets = true, table.clone(up)
				for _, p in fake do table.insert(targets, { x = p.x, z = p.z, decoy = true }) end
			end
			if land((HL.step(hw, now, foes, up))) then return "thắng", now, stat, 0 end
		end
		for _, e in BL.step(b, targets, now, dt, rand) do
			local a = cfg.ATTACKS[e.name or ""]
			if e.type == "strike" then
				if not old then e.cfg = a end
				table.insert(strikes, { e = e, done = {}, prev = {} })
			elseif e.type == "split" then
				stat.splits += 1
				for _, m in up do pick(m, SEE) end
			elseif e.type == "mark" then
				for _, m in up do
					if gap(m, e) < cfg.CLOSE + 1 then
						plan(m, e.showAt + cfg.SHOW_BEFORE); m.busy = e.showAt + cfg.SHOW_BEFORE
					end
				end
			elseif e.type == "echo" then -- tiếng vọng: ai còn đứng trong vùng cũ thì phải né thêm lần nữa
				for _, m in up do
					if a.shape == "ring" then
						plan(m, e.hitAt + math.sqrt((m.x - e.x) ^ 2 + (m.z - e.z) ^ 2) / a.speed)
					elseif out(m, e, a) and rand() < skill then
						m.flee = { from = now + REACT, till = e.hitAt + 0.1, e = e, a = a }
					end
				end
			elseif e.type == "phu" then -- một con khác lao tới hay nổi gạc: bước ra khỏi vạch, đang bận tránh vạch khác thì né
				for _, m in up do
					if out(m, e, a) and rand() < 0.3 + 0.7 * skill then
						if m.flee and now < m.flee.till then plan(m, e.hitAt + math.sqrt((m.x - e.x) ^ 2 + (m.z - e.z) ^ 2) / a.speed)
						else m.flee = { from = now + REACT, till = e.hitAt + 0.6, e = e, a = a } end
					end
				end
			elseif e.type == "attack" and (a.shape == "spots" or a.shape == "rays" and not a.spread) then
				for _, m in up do
					m.busy = nil
					if out(m, e, a) and rand() < skill then m.flee = { from = e.startAt + REACT, till = e.hitAt + 0.8, e = e, a = a } end
				end
			elseif e.type == "attack" and not a.hide and a.shape ~= "split" then
				local w = e.by and b.clones[e.by] or b
				local aim, best = w.yaw, nil
				for _, m in targets do
					local d = gap(m, w)
					if (not lure or m.decoy) and (not best or d < best) then best, aim = d, BL.yawTo(m.x - w.x, m.z - w.z) end
				end
				for _, m in up do
					local dx, dz = m.x - w.x, m.z - w.z
					local d, off = math.sqrt(dx * dx + dz * dz), math.abs(BL.angleDiff(aim, BL.yawTo(dx, dz)))
					local danger = a.shape == "ring" or a.shape == "cone" and off < a.half + 0.3 or a.shape == "lane" and off < 1.5 and math.sin(off) * d < a.half + 2
					if a.half == math.pi then danger = d < a.range + 1
					elseif a.inner then danger = d > a.inner
					elseif a.shape == "rays" then danger = off < a.spread * a.count[b.phase] / 2 + 0.1 end
					if danger then plan(m, e.hitAt + ((a.shape == "ring" or a.shape == "rays") and d / a.speed or 0)) end
					m.busy = danger and e.hitAt or nil
				end
			end
		end
		for _, m in up do
			if m.plan and now >= m.plan and (L.start(m.f, "dodge", now) or now > m.plan + C.BUFFER) then
				if m.list then table.remove(m.list, 1); m.plan, m.plan2 = m.list[1], m.list[2] else m.plan, m.plan2 = m.plan2, nil end
			end
		end
		for i = #strikes, 1, -1 do
			local k, waiting = strikes[i], false
			for _, m in up do
				if not k.done[m] and not m.f.dead then
					local r = BL.testStrike(k.e, now, m.x, m.z, false, k.e.yaws and k.prev[m])
					k.prev[m] = now
					if r == "wait" then
						waiting = true
					else
						k.done[m] = true
						if r == "hit" then
							local res, dealt = L.takeHit(m.f, BL.damageOf(b, k.e), now, true)
							took(k.e.echo and "TiengVong" or k.e.phu and k.e.name .. "(phu)" or k.e.name, dealt)
							if res == "dead" then fell(m) end
						end
					end
				end
			end
			if not waiting then table.remove(strikes, i) end
		end
		for _, m in up do
			local hot = not m.f.dead and BL.burning(b, m.x, m.z, now) or 0
			m.hot = hot > 0 and (m.hot or now) or nil
			if hot > 0 and now >= m.f.invulnUntil then
				took("lua", hot * m.f.hpMax * dt)
				if L.drain(m.f, hot * m.f.hpMax * dt) then fell(m) end
			end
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
		local open = b.state == "recover" or b.state == "stagger" or b.state == "roar" or b.state == "daze"
		for _, m in team do
			local f = m.f
			if not f.dead then
				if (pair or bong) and rand() < 0.03 or pair and not m.pick or m.pick and not live(m.pick) then pick(m, 0.5) end
				if not b.clones then m.pick = nil end
				local foe = m.pick or b
				local goal, stop = foe, cfg.RADIUS + 4
				if m == saver then goal, stop = fallen, D.reach(C.RANGE.light) - 1 elseif m.far then stop = 30 end
				local dx, dz = goal.x - m.x, goal.z - m.z
				local d = math.sqrt(dx * dx + dz * dz)
				local fx, fz
				if m.flee then
					if now > m.flee.till then m.flee = nil
					elseif now >= m.flee.from then fx, fz = out(m, m.flee.e, m.flee.a) end
				elseif m.hot and now > m.hot + HOT and cfg.POOL then
					if not (m == saver and wet(goal.x, goal.z, 0)) then fx, fz = dry(m, foe, cfg.RADIUS + 4) end -- bạn nằm trong nước thì chịu lội vào cứu
				elseif m.hot and now > m.hot + HOT then
					for _, z in b.zones do if not fx then fx, fz = out(m, z, cfg.ATTACKS[z.name]) end end
				end
				local speed = C.WALK_SPEED * (m.id and f.mods.speed or 1)
				local walk = speed * dt
				m.yaw = BL.yawTo(foe.x - m.x, foe.z - m.z)
				if m.far and m ~= saver and not fx and d < 16 and not (f.act and now < f.act.freeAt) then -- Thợ Săn lùi vòng quanh sân, không để bị áp sát
					local home, vx, vz = math.sqrt(m.x * m.x + m.z * m.z), -dx / d + dz / d * m.dir, -dz / d - dx / d * m.dir
					if home > 34 then vx, vz = -m.x / home - m.z / home * m.dir, -m.z / home + m.x / home * m.dir end
					local v = math.sqrt(vx * vx + vz * vz)
					local x, z = m.x + vx / v * walk, m.z + vz / v * walk
					if BL.burning(b, x, z, now) == 0 and not (m.flee and out({ x = x, z = z }, m.flee.e, m.flee.a)) then m.x, m.z = x, z else m.dir = -m.dir end
				end
				if fx then
					if not (f.act and now < f.act.freeAt) then m.x += fx * walk; m.z += fz * walk end
				elseif cfg.POOL and not m.hot and not (m == saver and wet(goal.x, goal.z, 0)) then
					if d > stop then
						local slip = rand() < SLIP * dt -- lỡ chân bước xuống nước
						local sx, sz = skirt(m, goal, stop, walk)
						if slip then sx, sz = dx / d * 1.5, dz / d * 1.5 end
						local x, z = m.x + sx, m.z + sz
						if not (m.flee and out({ x = x, z = z }, m.flee.e, m.flee.a)) then m.x, m.z = x, z end
					end
				elseif d > stop and not (m.look and now < m.look) then
					local nx, nz = m.x + dx / d * speed * dt, m.z + dz / d * speed * dt
					-- đang chạy lại gần thì không bước vào chỗ sắp nổ hay đang cháy
					local block = m.flee and out({ x = nx, z = nz }, m.flee.e, m.flee.a)
					if not old and not block and not m.hot then block = BL.burning(b, nx, nz, now) > 0 and rand() < 0.97 end
					if not block then m.x, m.z = nx, nz end
				end
				L.tickHeal(f, now)
				local free = not fx and (open or (b.state ~= "chase" and not m.plan and not (m.busy and now < m.busy + 0.3))) -- boss đang bận với người khác
				if cfg.ECHO and m.plan and now > m.plan - 0.7 then free = false end -- sắp phải né thì không ham chém
				local close = d < stop + 1.5 and (m == saver or b.state ~= "hidden") and not (m.look and now < m.look)
				if free and f.hp * 417 < 130 * f.hpMax and f.flasks > 0 then L.start(f, "heal", now)
				elseif m ~= saver and close and b.state == "stagger" and not b.finished then if L.start(f, "finish", now) then b.finished = true end
				elseif m.id and m ~= saver then
					if not fx and not (m.look and now < m.look) and b.state ~= "hidden" and not (f.act and now < f.act.freeAt) then
						local list = PLAN[m.id]
						local kind = list[m.n % #list + 1]
						if kind == "heavy" and not open then kind = "light" end
						if f.ult >= 100 and (m.id ~= "ThoKhacAn" or #HL.seals(hw, m.key) >= 2) and (m.far or d < 13) then kind = "ult"
						elseif now >= f.skillAt and (d < 14 or m.id == "KichSi") then kind = "skill" end
						local go = m.far and (free or b.state == "chase") and rand() < 0.14 or close and (free and (open or rand() < 0.05) or b.state == "chase" and rand() < 0.05)
						if go and f.stamina > (m.far and 28 or 35) and L.start(f, kind, now) and kind ~= "skill" and kind ~= "ult" then m.n += 1 end
					end
				elseif close and f.stamina > 35 and not fx and (free and (open or rand() < 0.05) or (b.state == "chase" and rand() < 0.05)) then
					local a = L.start(f, "light", now)
					if a then a.save = m == saver and fallen or nil end
				end
				local a = f.act
				if a and m.id and not a.done and now >= a.hitAt and (a.kind == "skill" or a.kind == "ult" or a.kind == "shot") then
					a.done = true
					if a.kind == "shot" then
						local shot = HL.shoot(m, f, foes, function() return true end)
						local k, list = shot.pierce and H.LIST.ThoSan.Ban.pierce or 1, {}
						for _, x in shot.hits do table.insert(list, { foe = x, damage = math.floor(a.damage * k + 0.5), poise = a.poise * k, by = m.key, kind = "shot" }) end
						if #list > 0 then L.charge(f, "shot") end
						if land(list) then return "thắng", now, stat, 0 end
					elseif land((HL.cast(hw, m.id, a.kind, m, foes, up, now))) then
						return "thắng", now, stat, 0
					end
				elseif a and a.move.damage and not a.done and now >= a.hitAt then
					a.done = true
					if a.save then
						if a.save.f.dead and D.hit(a.save.down, a.kind, now) then
							stat.saves += 1
							L.wake(a.save.f, now, D.WAKE_HP, D.WAKE_INVULN)
						end
					elseif old or b.state ~= "hidden" and gap(m, foe) <= (m.id and L.kit(f).range[a.kind] or C.RANGE[a.kind]) + cfg.RADIUS - B.RADIUS + 0.5 then
						local damage = a.damage
						if m.id then damage = math.floor(damage * L.power(f, now) + 0.5); L.charge(f, a.kind) end
						if strike(foe, damage, a.poise) then return "thắng", now, stat, 0 end
					end
				end
			end
		end
	end
	return "hết giờ", now, stat, b.hp / b.maxHp
end

-- trả về tỉ lệ thắng, trận thắng dài bao lâu, số lần gục, số lần cứu, chi tiết
function S.rate(night, skill, n, o)
	o = o or {}
	local runs, win, tsum, downs, saves, more = o.runs or 150, 0, 0, 0, 0, { took = {}, splits = 0, found = 0, left = 0 }
	for i = 1, runs do
		local r, t, st, left = S.sim(night, i * 7919, skill, n, o)
		if r == "thắng" then win += 1; tsum += t end
		downs += st.downs; saves += st.saves
		more.left += left; more.splits += st.splits; more.found += st.found
		for k, v in st.took do more.took[k] = (more.took[k] or 0) + v end
	end
	return win / runs, win > 0 and tsum / win or 0, downs / runs, saves / runs, more
end

-- chạy và chấm một cỡ đội. want = { thắng ít nhất, nhiều nhất, trận ngắn nhất, dài nhất, true: đội có thể không ai gục }. Đội 2-3 người: trung bình của dồn một phía và tản ra,
-- hoặc chỉ một kiểu nếu truyền only (tách 2 file cho nhanh)
function S.report(night, n, want, runs, only, boss)
	local id, fail = boss or N[night].boss, 0
	local function check(name, ok, d)
		if not ok then fail += 1 end
		print(("%s | %s: %s | %s"):format(ok and "PASS" or "FAIL", id, name, d))
	end
	local wins, count = 0, 0
	for _, stand in n == 1 and { "" } or only and { only } or { "chum", "tản" } do
		local w, t, d, s, m = S.rate(night, 0.7, n, { stand = stand, runs = runs, boss = boss })
		wins += w; count += 1
		print(("ĐỘI %d người%s | %s: thắng %.0f%% / %.0f giây | gục %.1f, cứu %.1f, tách hình %.1f, trúng hình thật %.1f lần mỗi trận"):format(n, stand == "" and "" or " " .. stand, id, w * 100, t, d, s, m.splits / runs, m.found / runs))
		local hurts = {}
		for k, v in m.took do table.insert(hurts, ("%s %.0f"):format(k, v / runs)) end
		table.sort(hurts)
		print("  mất máu mỗi trận: " .. table.concat(hurts, ", "))
		check(("trận %d-%d giây"):format(want[3], want[4]), t >= want[3] and t <= want[4], ("%.0f"):format(t))
		if n > 1 and not want[5] then check("có gục và có cứu được", d > 0 and s > 0, ("%.1f / %.1f"):format(d, s)) end
	end
	local win = wins / count
	check(("né đúng 70%% thì thắng %d-%d%%"):format(want[1] * 100, want[2] * 100), win >= want[1] and win <= want[2], ("%.1f%%"):format(win * 100))
	if fail > 0 then error("có test FAIL") end
end

return S
