-- Kỹ năng 4 nhân vật phía server: gọi luật ở NhanVatLogic, gây sát thương qua Fight, báo client bằng tin "phep".
local Shared = game:GetService("ReplicatedStorage").Shared
local H = require(Shared.NhanVat)
local HL = require(Shared.NhanVatLogic)
local L = require(Shared.CombatLogic)

local Phep = {}
local Fight
local world = HL.new()

local function tell(ev)
	for _, e in ev do
		Fight.toAll("phep", e)
	end
end

function Phep.init(fight)
	Fight = fight
end

-- hết trận, sang chặng khác, dời sân: dọn sạch
function Phep.clear()
	if #world.zones > 0 then
		world = HL.new()
		Fight.toAll("phep", { op = "xoa" })
	end
end

-- người vừa vào: thấy luôn những thứ đang nằm dưới đất
function Phep.show(p: Player)
	for _, z in world.zones do
		Fight.to(p, "phep", HL.show(z))
	end
end

function Phep.decoys(now: number)
	return HL.decoys(world, now)
end

local function apply(hits, now: number)
	local mobs = {} -- [player][kind] = các con quái trúng, gom lại gửi 1 lần
	for _, h in hits do
		local d = Fight.fighter(h.by)
		local got = Fight.strikeFoe(h.by, h, now)
		if got and d and h.kind == "skill" then
			L.charge(d.f, "skill")
		end
		if type(got) == "table" then
			local key = h.by.UserId .. h.kind
			mobs[key] = mobs[key] or { userId = h.by.UserId, kind = h.kind, hits = {} }
			table.insert(mobs[key].hits, got)
		end
	end
	for _, m in mobs do
		Fight.toAll("mobHit", m)
	end
end

local function whoOf(p: Player, d, a)
	local pos, look = d.root.Position, a.look or d.root.CFrame.LookVector
	return { key = p, f = d.f, x = pos.X, y = pos.Y - d.restY, z = pos.Z, yaw = math.atan2(-look.X, -look.Z), dmg = d.f.mods.dmg }
end

-- kỹ năng / chiêu cuối tới lúc có tác dụng
function Phep.cast(p: Player, d, a, now: number)
	local id = d.f.mods.hero
	local who = whoOf(p, d, a)
	local hits, ev = HL.cast(world, id, a.kind, who, Fight.foes(), Fight.allies(), now)
	Fight.toAll("phep", { op = "cast", id = id, what = a.kind, userId = p.UserId, x = who.x, y = who.y, z = who.z, yaw = who.yaw, mask = d.f.mask })
	tell(ev)
	apply(hits, now)
	Fight.sync(p)
end

-- mũi tên: trúng địch gần hướng nhắm nhất. Đủ 3 mũi trúng từ xa thì mũi này xuyên cả hàng
function Phep.shoot(p: Player, d, a, now: number)
	local h = H.LIST[d.f.mods.hero]
	local b = h.Ban
	local who = whoOf(p, d, a)
	local fx, fz = -math.sin(who.yaw), -math.cos(who.yaw)
	local best, score, gap = nil, math.huge, 0
	for _, foe in HL.ahead(Fight.foes(), who, b.range, b.dot) do
		local dx, dz = foe.x - who.x, foe.z - who.z
		local far = math.sqrt(dx * dx + dz * dz)
		local s = far - foe.radius + math.abs(dx * fz - dz * fx) * 2 -- lệch khỏi đường ngắm thì kém ưu tiên
		if s < score and Fight.see(who.x, who.y, who.z, foe) then
			best, score, gap = foe, s, far - foe.radius
		end
	end
	local pierce = best ~= nil and d.f.focus >= b.need
	local hits = {}
	if best then
		table.insert(hits, best)
		if pierce then
			local dx, dz = (best.x - who.x), (best.z - who.z)
			local m = math.max(0.01, math.sqrt(dx * dx + dz * dz))
			dx, dz = dx / m, dz / m
			for _, foe in Fight.foes() do
				local ox, oz = foe.x - who.x, foe.z - who.z
				local along = ox * dx + oz * dz
				if foe.ref ~= best.ref and along > 0 and along <= b.range and math.abs(ox * dz - oz * dx) <= b.wide + foe.radius and Fight.see(who.x, who.y, who.z, foe) then
					table.insert(hits, foe)
				end
			end
		end
	end
	local k = pierce and b.pierce or 1
	local list = {}
	for _, foe in hits do
		table.insert(list, { foe = foe, damage = math.floor(a.damage * k + 0.5), poise = a.poise * k, by = p, kind = pierce and "xuyen" or "shot" })
	end
	if pierce or not best then
		d.f.focus = 0
	elseif gap >= b.far then
		d.f.focus += 1
	end
	local to = best and { best.x, best.y + 3.2, best.z } or { who.x + fx * b.range, who.y + 3, who.z + fz * b.range }
	Fight.toAll("phep", { op = "ban", userId = p.UserId, x = to[1], y = to[2], z = to[3], xuyen = pierce })
	apply(list, now)
	if best then
		L.charge(d.f, "shot")
	end
	Fight.sync(p)
end

function Phep.step(now: number)
	local allies = Fight.allies()
	local hits, ev, told = HL.step(world, now, #world.zones > 0 and Fight.foes() or Fight.foesNear(allies), allies)
	tell(ev)
	apply(hits, now)
	for _, t in told do
		local d = Fight.fighter(t.key)
		if d then
			d.rain = t.haste
			Fight.sync(t.key)
		end
	end
end

function Phep.debug()
	return world
end

return Phep
