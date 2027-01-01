-- Đồ dùng một lần. Client chỉ gửi "dùng ô này, tôi đang thấy món kia, tôi đang nhìn hướng này". Còn lại server tự kiểm và tự tính.
-- Luật ở shared/DoDungLogic, túi nằm trong trạng thái của Loot (s.dung), tác dụng trên người do Fight giữ.
local Shared = game:GetService("ReplicatedStorage").Shared
local D = require(Shared.DoDungLogic)
local CoQuan = require(Shared.CoQuanLogic)
local Fight = require(script.Parent.Fight)
local Loot = require(script.Parent.Loot)
local Mobs = require(script.Parent.Mobs)

local DoDung = {}
local HAND = 3.6 -- món ném bay ra từ độ cao này
local nextAt = setmetatable({}, { __mode = "k" }) -- [player] = lúc dùng được món kế

local function land(p: Player, id: string, x: number, y: number, z: number, mult: number)
	local k, now, stage = D.KINDS[id], Fight.clock(), Fight.stage()
	if not p.Parent or stage ~= "roam" and stage ~= "fight" then
		return
	end
	if id == "sanh" or id == "dau" then
		if stage == "roam" and Fight.mobs == Mobs then
			if id == "sanh" then
				CoQuan.noise(Mobs.list(), x, z, k.r, now)
			else
				Mobs.bait(x, y, z, k.tam, k.moi, now)
			end
			Loot.fx({ kind = id, x = x, y = y, z = z, secs = k.moi })
		end
		return
	end
	if id == "phaotep" then
		if stage == "roam" and Fight.mobs == Mobs then
			Loot.fx({ kind = "no", x = x, y = y, z = z, r = k.r * 0.6 })
			CoQuan.noise(Mobs.list(), x, z, k.r * 2, now)
		end
	end
	local foes, hit = Fight.foes(), {}
	if id == "phaotep" then
		hit = D.blast(id, x, y, z, foes)
	elseif id == "bom" then
		hit = D.blast(id, x, y, z, foes)
		Loot.fx({ kind = "no", x = x, y = y, z = z, r = k.r })
		if Fight.onSwing and stage == "roam" then
			Fight.onSwing(p, { x = x, y = y, z = z, lx = 0, lz = 1, reach = k.r, dot = -2, kind = "bom" }, now)
		end
	else -- dao: con gần chỗ cắm nhất, lách ra kịp thì trượt
		local best = math.huge
		for _, e in foes do
			local far = math.sqrt((e.x - x) ^ 2 + (e.z - z) ^ 2) - e.radius
			if far < k.half and far < best and math.abs(e.y - y) < 9 then
				best, hit[1] = far, e
			end
		end
	end
	local rows = {}
	for _, e in hit do
		local r = Fight.strikeFoe(p, { foe = e, damage = math.floor(k.damage * mult + 0.5), poise = k.poise, kind = "nem", chat = id == "bom" and "lua" or nil }, now)
		if type(r) == "table" then
			table.insert(rows, r)
		end
	end
	if id == "phaotep" and stage == "roam" and Fight.mobs == Mobs then -- thú giật mình: sau khi trừ máu, kẻo đòn trừ trụ đè mất
		for _, m in table.clone(Mobs.list()) do
			if (m.k.thu or D.THU[m.kind]) and not m.k.big and not m.elite and m.state ~= "dead" and (m.x - x) ^ 2 + (m.z - z) ^ 2 <= k.r * k.r and math.abs(m.y - y) < 12 then
				Mobs.snare(m, k.giat, now)
			end
		end
	end
	if #rows > 0 then
		Fight.toAll("mobHit", { userId = p.UserId, kind = "nem", hits = rows })
	end
end

local function throw(p: Player, d, id: string, yaw: number)
	local pos = d.root.Position
	local x, y, z = pos.X, pos.Y - d.restY, pos.Z
	local seen = {}
	for _, e in Fight.foes() do
		if e.boss or Fight.see(x, y, z, e) then
			table.insert(seen, e)
		end
	end
	local tx, ty, tz, foe = D.aim(id, x, y, z, yaw, seen)
	if D.KINDS[id].thang and Fight.stage() == "roam" then -- vướng tường thì rơi ngay chân tường, rơi xuống đúng mặt đất
		local fx, fz, far = -math.sin(yaw), -math.cos(yaw), D.KINDS[id].far
		far = math.max(1, math.min(far, Mobs.env.shot(x, y, z, fx, 0, fz, far) - 1))
		tx, tz = x + fx * far, z + fz * far
		ty = Mobs.env.ground(tx, tz, y) or y
	end
	local far = math.sqrt((tx - x) ^ 2 + (tz - z) ^ 2)
	local secs = math.max(0.12, far / D.KINDS[id].speed)
	if foe and foe.ref and foe.ref.vx then -- đón đầu một chút
		tx += foe.ref.vx * secs * 0.6
		tz += foe.ref.vz * secs * 0.6
	end
	Loot.fx({ kind = "nem", id = id, userId = p.UserId, x = x, y = y + HAND, z = z, tx = tx, ty = ty + (id == "dao" and 3 or 0.4), tz = tz, secs = secs })
	if Fight.onThrow and Fight.stage() == "roam" then
		Fight.onThrow(p, { x = x, y = y, z = z }, { x = tx, z = tz }, secs * 0.6)
	end
	task.delay(secs, land, p, id, tx, ty, tz, d.f.mods.dmg)
end

local function use(p: Player, st, slot: any, seen: any, yaw: any)
	local d, now, stage = Fight.fighter(p), Fight.clock(), Fight.stage()
	if not d or not d.root or not d.root.Parent or d.f.dead or stage ~= "roam" and stage ~= "fight" or now < (nextAt[p] or 0) then
		Loot.sync(p)
		return
	end
	if now < d.f.stunUntil or d.f.act and now < d.f.act.freeAt then
		Loot.say(p, "DU_BAN")
		return
	end
	local id, why = D.check(st.s, slot, seen, { ult = d.f.ult, hero = d.f.mods.hero })
	if not id then
		if why ~= "doi" then
			Loot.say(p, why == "tu" and "DU_TU" or "DU_DAY")
		end
		Loot.sync(p)
		return
	end
	if D.KINDS[id].ngay and (stage ~= "roam" or Fight.mobs ~= Mobs) then
		Loot.say(p, "DU_NGAY")
		Loot.sync(p)
		return
	end
	nextAt[p] = now + D.COOL
	if id == "bom" or id == "dao" then
		Fight.unveil(p) -- ném vũ khí là lộ
	end
	D.take(st.s, id)
	if D.KINDS[id].nem then
		local look = d.root.CFrame.LookVector
		throw(p, d, id, type(yaw) == "number" and yaw == yaw and math.abs(yaw) < 10 and yaw or math.atan2(-look.X, -look.Z))
	else
		if id == "tuva" then
			CoQuan.noise(Mobs.list(), d.root.Position.X, d.root.Position.Z, D.KINDS.tuva.r, now)
		end
		Fight.buff(p, id)
		Loot.fx({ kind = "uong", id = id, userId = p.UserId })
	end
	Loot.tell(p, "da dung", id)
	Loot.sync(p)
end

-- bài thử: dùng thẳng một món đang có trong túi, qua đúng đường của lệnh thật
function DoDung.thu(p: Player, id: string, yaw: number?)
	local s = Loot.state(p)
	for i, x in s.dung do
		if x.id == id then
			nextAt[p] = nil
			use(p, { s = s }, i, id, yaw)
			return
		end
	end
end

function DoDung.start()
	Loot.command("dung", use)
	Fight.selfCharm = function(p: Player): boolean
		local s = Loot.state(p)
		if not s or s.luat == "cucdo" or not D.take(s, "hoisinh") then
			return false
		end
		Loot.say(p, "DU_HOISINH_NO")
		Loot.sync(p)
		return true
	end
end

return DoDung
