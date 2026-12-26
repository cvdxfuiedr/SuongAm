-- Luật kỹ năng 4 nhân vật: thứ đặt dưới đất, ai trúng, ai được che. Hàm thuần, server cầm nhịp (server/PhepNhanVat).
-- foe = { x, y, z, radius, ref, boss = là boss đêm, big = tinh nhuệ }   |   ally = { key, f, x, y, z }
-- Trả về 2 danh sách: hits = { { foe, damage, poise, by, kind = "skill" | "ult" | "tick", slow = giây, stun = quái thường choáng luôn } }, ev = tin cho client vẽ.
local H = script and require(script.Parent.NhanVat) or require("./NhanVat")
local L = {}

function L.new()
	return { zones = {}, nextId = 1 }
end

local function fwd(yaw: number): (number, number)
	return -math.sin(yaw), -math.cos(yaw)
end

local function gap(foe, x: number, z: number): number
	return math.sqrt((foe.x - x) ^ 2 + (foe.z - z) ^ 2) - foe.radius
end

-- địch trong tầm và trong góc nhìn, gần nhất đứng đầu
function L.ahead(foes, who, range: number, dot: number)
	local fx, fz = fwd(who.yaw)
	local out = {}
	for _, foe in foes do
		local dx, dz = foe.x - who.x, foe.z - who.z
		local d = math.sqrt(dx * dx + dz * dz)
		local wide = math.asin(math.min(1, foe.radius / math.max(d, 0.01)))
		local ang = math.acos(math.clamp((dx * fx + dz * fz) / math.max(d, 0.01), -1, 1))
		if d - foe.radius <= range and math.abs(foe.y - who.y) < 14 and (d < 1 or ang - wide <= math.acos(dot)) then
			table.insert(out, { foe = foe, d = d - foe.radius })
		end
	end
	table.sort(out, function(a, b)
		return a.d < b.d
	end)
	for i, e in out do
		out[i] = e.foe
	end
	return out
end

-- chỗ nhắm: địch gần nhất phía trước, không có thì một khoảng trước mặt
local function aim(foes, who, range: number, far: number): (number, number, number, any)
	local t = L.ahead(foes, who, range, 0.35)[1]
	if t then
		return t.x, t.y, t.z, t
	end
	local fx, fz = fwd(who.yaw)
	return who.x + fx * far, who.y, who.z + fz * far, nil
end

local function put(w, z, ev)
	z.id = w.nextId
	w.nextId += 1
	table.insert(w.zones, z)
	table.insert(ev, L.show(z))
	return z
end

-- gói tin vẽ của một thứ đang nằm dưới đất
function L.show(z)
	return { op = "dat", id = z.id, type = z.type, kind = z.kind, x = z.x, y = z.y, z = z.z, yaw = z.yaw, r = z.r, from = z.from, till = z.till }
end

local function drop(w, i: number, ev)
	table.insert(ev, { op = "mat", id = w.zones[i].id })
	table.remove(w.zones, i)
end

function L.seals(w, owner): { any }
	local out = {}
	for _, z in w.zones do
		if z.type == "an" and z.owner == owner then
			table.insert(out, z)
		end
	end
	return out
end

local cast = {}

function cast.TienPhong_skill(w, h, who, foes, now, hits)
	local a = h.Quat
	for i, foe in L.ahead(foes, who, a.range, a.dot) do
		if i > a.targets then
			break
		end
		table.insert(hits, { foe = foe, damage = a.damage, poise = a.poise, stun = true })
	end
end

function cast.TienPhong_ult(w, h, who, foes, now, hits, ev)
	local a = h.Khien
	put(w, { type = "khien", owner = who.key, x = who.x, y = who.y, z = who.z, yaw = who.yaw, r = a.r, from = now, till = now + a.secs }, ev)
	for _, foe in foes do
		if gap(foe, who.x, who.z) <= a.r then
			table.insert(hits, { foe = foe, damage = a.damage, poise = a.poise })
		end
	end
end

function cast.ThoSan_skill(w, h, who, foes, now, hits, ev)
	local a = h.Day
	local fx, fz = fwd(who.yaw)
	for i = #w.zones, 1, -1 do -- mỗi người một dây
		if w.zones[i].type == "day" and w.zones[i].owner == who.key then
			drop(w, i, ev)
		end
	end
	put(w, { type = "day", owner = who.key, dmg = who.dmg, x = who.x + fx * a.ahead, y = who.y, z = who.z + fz * a.ahead, yaw = who.yaw, r = a.half, from = now, till = now + a.secs, left = a.hits, was = {}, tripped = {} }, ev)
end

function cast.ThoSan_ult(w, h, who, foes, now, hits, ev)
	local a = h.Mua
	local x, y, z = aim(foes, who, a.range, a.ahead)
	put(w, { type = "mua", owner = who.key, dmg = who.dmg, x = x, y = y, z = z, r = a.r, from = now, till = now + a.secs, next = now + a.tick }, ev)
end

function cast.ThoKhacAn_skill(w, h, who, foes, now, hits, ev)
	local a = h.An
	local mine = L.seals(w, who.key)
	if #mine >= a.max then
		drop(w, table.find(w.zones, mine[1]) :: number, ev) -- ấn cũ nhất nhường chỗ
	end
	who.f.seal = (who.f.seal or 0) % #a.order + 1
	local x, y, z = aim(foes, who, a.range, a.ahead)
	put(w, { type = "an", kind = a.order[who.f.seal], owner = who.key, dmg = who.dmg, x = x, y = y, z = z, r = a.r, from = now, till = now + a.secs, next = now + a.tick }, ev)
end

function cast.ThoKhacAn_ult(w, h, who, foes, now, hits, ev, allies)
	local a = h.An
	for _, z in L.seals(w, who.key) do
		local k, r = a[z.kind], z.r * a.wide
		for _, foe in foes do
			if gap(foe, z.x, z.z) <= r then
				table.insert(hits, { foe = foe, damage = k.no, poise = k.poise, slow = k.hold })
			end
		end
		if k.stamina then
			for _, m in allies do
				if (m.x - z.x) ^ 2 + (m.z - z.z) ^ 2 <= r * r then
					m.f.stamina = math.min(100, m.f.stamina + k.stamina)
					m.f.told = nil -- báo lại cho máy người chơi
				end
			end
		end
		z.till = now + a.secs -- ấn mọc lại ngay
		table.insert(ev, { op = "no", id = z.id, till = z.till, type = "an", kind = z.kind, x = z.x, y = z.y, z = z.z, r = r })
	end
end

function cast.KichSi_skill() end -- mặt nạ đổi ngay lúc bấm, trong CombatLogic

function cast.KichSi_ult(w, h, who, foes, now, hits, ev)
	local a = h.Bong
	local x, y, z = aim(foes, who, a.range, a.ahead)
	put(w, { type = "bong", owner = who.key, dmg = who.dmg, x = x, y = y, z = z, yaw = who.yaw, r = a.ring, from = now, till = now + a.secs, next = now + a.tick, key = { UserId = 0 } }, ev)
end

-- tung kỹ năng ("skill") hoặc chiêu cuối ("ult"). who = { key, f, x, y, z, yaw, dmg = hệ số sát thương }
function L.cast(w, id: string, which: string, who, foes, allies, now: number)
	local hits, ev = {}, {}
	cast[id .. "_" .. which](w, H.LIST[id], who, foes, now, hits, ev, allies)
	for _, e in hits do
		e.by, e.kind = who.key, which -- chiêu cuối trúng thì không tự nạp lại chính nó
		e.damage = math.floor(e.damage * who.dmg + 0.5)
	end
	return hits, ev
end

-- một mũi tên của Thợ Săn: trúng địch gần đường ngắm nhất. Đủ 3 mũi trúng liền từ xa thì mũi này xuyên cả hàng.
-- see(foe) = không bị che. Trả { hits = con trúng (đích đứng đầu), pierce } và đếm chuỗi vào f.focus
function L.shoot(who, f, foes, see: (any) -> boolean)
	local b = H.LIST.ThoSan.Ban
	local fx, fz = fwd(who.yaw)
	local best, score, far = nil, math.huge, 0
	for _, foe in L.ahead(foes, who, b.range, b.dot) do
		local dx, dz = foe.x - who.x, foe.z - who.z
		local d = math.sqrt(dx * dx + dz * dz) - foe.radius
		local s = d + math.abs(dx * fz - dz * fx) * 2 -- lệch khỏi đường ngắm thì kém ưu tiên
		if s < score and see(foe) then
			best, score, far = foe, s, d
		end
	end
	if not best then
		f.focus = 0
		return { hits = {}, pierce = false }
	end
	local hits = { best }
	if f.focus < b.need then
		f.focus += far >= b.far and 1 or 0
		return { hits = hits, pierce = false }
	end
	f.focus = 0
	local dx, dz = best.x - who.x, best.z - who.z
	local m = math.max(0.01, math.sqrt(dx * dx + dz * dz))
	dx, dz = dx / m, dz / m
	for _, foe in foes do
		local ox, oz = foe.x - who.x, foe.z - who.z
		local along = ox * dx + oz * dz
		if foe.ref ~= best.ref and along > 0 and along <= b.range and math.abs(foe.y - who.y) < 14 and math.abs(ox * dz - oz * dx) <= b.wide + foe.radius and see(foe) then
			table.insert(hits, foe)
		end
	end
	return { hits = hits, pierce = true }
end

-- ba bóng múa đang đứng đâu. Client dùng chung công thức này để vẽ
function L.dancers(z, now: number)
	local a, out = H.LIST.KichSi.Bong, {}
	for i = 1, a.count do
		local t = (i / a.count) * 2 * math.pi + (now - z.from) * a.spin
		out[i] = { x = z.x + math.sin(t) * z.r, y = z.y, z = z.z + math.cos(t) * z.r, yaw = t }
	end
	return out
end

-- mục tiêu giả cho boss và quái
function L.decoys(w, now: number)
	local out = {}
	for _, z in w.zones do
		if z.type == "bong" and now < z.till then
			for i, p in L.dancers(z, now) do
				p.key = i == 1 and z.key or z["key" .. i] or { UserId = 0 }
				if i > 1 then
					z["key" .. i] = p.key
				end
				table.insert(out, p)
			end
		end
	end
	return out
end

local function inside(z, m): boolean
	return (m.x - z.x) ^ 2 + (m.z - z.z) ^ 2 <= z.r * z.r and math.abs(m.y - z.y) < 14
end

local tick = {}

function tick.day(w, z, now, foes, hits)
	local a = H.LIST.ThoSan.Day
	local fx, fz = fwd(z.yaw)
	for _, foe in foes do
		local dx, dz = foe.x - z.x, foe.z - z.z
		local along, side = dx * fx + dz * fz, dx * fz - dz * fx
		local was = z.was[foe.ref]
		z.was[foe.ref] = along
		-- đang nằm đè lên dây, hoặc vừa bước qua dây
		local cross = math.abs(along) <= foe.radius or was ~= nil and was * along < 0
		if cross and math.abs(side) <= z.r + foe.radius and math.abs(foe.y - z.y) < 8 and z.left > 0 and now >= (z.tripped[foe.ref] or 0) then
			z.tripped[foe.ref] = now + (foe.boss and 5 or 3)
			z.left -= foe.boss and 2 or 1
			table.insert(hits, { foe = foe, damage = a.damage, poise = a.poise, slow = a.slow, stun = true, kind = "skill" })
		end
	end
	return z.left > 0
end

function tick.mua(w, z, now, foes, hits)
	local a = H.LIST.ThoSan.Mua
	if now >= z.next then
		z.next += a.tick
		for _, foe in foes do
			if gap(foe, z.x, z.z) <= z.r then
				table.insert(hits, { foe = foe, damage = a.damage, poise = a.poise, kind = "tick" })
			end
		end
	end
	return true
end

function tick.an(w, z, now, foes, hits)
	local a = H.LIST.ThoKhacAn.An
	if now >= z.next then
		z.next += a.tick
		local k = a[z.kind]
		for _, foe in foes do
			if (k.damage or k.slow) and gap(foe, z.x, z.z) <= z.r then
				table.insert(hits, { foe = foe, damage = k.damage or 0, poise = 0, slow = k.slow, kind = "tick", chat = z.kind == "lua" and "lua" or nil })
			end
		end
	end
	return true
end

function tick.bong(w, z, now, foes, hits)
	local a = H.LIST.KichSi.Bong
	if now >= z.next then
		z.next += a.tick
		local best, near = nil, a.reach
		for _, foe in foes do
			local d = gap(foe, z.x, z.z)
			if d <= near then
				best, near = foe, d
			end
		end
		if best then
			table.insert(hits, { foe = best, damage = a.damage, poise = a.poise, kind = "tick" })
		end
	end
	return true
end

-- một nhịp. Gắn cờ che chở lên từng người, trả về hits, ev và danh sách người có cờ vừa đổi (phải báo cho máy họ)
function L.step(w, now: number, foes, allies)
	local hits, ev, told = {}, {}, {}
	for i = #w.zones, 1, -1 do
		local z = w.zones[i]
		local n = #hits
		local fn = tick[z.type]
		if now >= z.till or fn and not fn(w, z, now, foes, hits) then
			drop(w, i, ev)
		end
		for k = n + 1, #hits do
			hits[k].by, hits[k].damage = z.owner, math.floor(hits[k].damage * z.dmg + 0.5)
		end
	end
	for _, m in allies do
		local f, h = m.f, H.LIST[m.f.mods.hero]
		local shield, rain, wind, mine = false, false, false, 0
		for _, z in w.zones do
			shield = shield or z.type == "khien" and inside(z, m)
			rain = rain or z.type == "mua" and inside(z, m)
			wind = wind or z.type == "an" and z.kind == "gio" and inside(z, m)
			mine += z.type == "an" and z.owner == m.key and 1 or 0
		end
		local crowd = 0
		if h and h.firm then
			for _, foe in foes do
				crowd += gap(foe, m.x, m.z) <= h.firm.range and 1 or 0
			end
		end
		f.shield = shield
		f.firm = h ~= nil and h.firm ~= nil and crowd >= h.firm.count
		f.regen = 1 + (h and h.regen or 0) * mine + (wind and H.LIST.ThoKhacAn.An.gio.regen or 0)
		if rain then
			f.rainAt = now
		end
		f.haste = f.rainAt ~= nil and now - f.rainAt < 0.4 -- máy người chơi biết mình ra khỏi mưa sớm hơn, server nới một chút
		local sign = ("%s|%s|%s|%.2f"):format(tostring(shield), tostring(rain), tostring(f.firm), f.regen)
		if sign ~= f.told then
			f.told = sign
			table.insert(told, { key = m.key, haste = rain })
		end
	end
	return hits, ev, told
end

return L
