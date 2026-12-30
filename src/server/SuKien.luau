-- Sự kiện trong ngày: đoàn xe tang, mưa tàn lửa, kẻ săn. Trận nào có gì, giờ nào thì shared/SuKienLogic tính theo seed trận.
-- Run gọi init / start / step / stop / leave. Quái do Mobs giữ (Mobs.spawn), thưởng do Loot phát.
-- Gửi client: "tt" = cả trạng thái (nil = không có gì), "lua" = tàn lửa sắp rơi, "nhat" = đốm vừa được nhặt, "bao" = chữ giữa màn.
local Shared = game:GetService("ReplicatedStorage").Shared
local S = require(Shared.SuKienLogic)
local R = require(Shared.RunConfig)
local FogLogic = require(Shared.FogLogic)
local DoKho = require(Shared.DoKhoLogic)
local TranNgan = require(Shared.TranNganLogic)
local Fog = require(script.Parent.Fog)
local Mobs = require(script.Parent.Mobs)
local Loot = require(script.Parent.Loot)

local SuKien = { force = nil } -- force: bài test ép { kind, day, at }
local api, remote: RemoteEvent
local cur = nil -- sự kiện của ngày đang chạy: { kind, at, seed, day, stage = "cho" | ..., rand, ... }
local startAt, plan = 0, nil
local bacKho = 0 -- bậc Sương Đặc của trận
local askedAt = {} -- [player] = lần xin trạng thái gần nhất
local CAMP = 900 -- số trại chung của lính đi theo xe: đánh 1 con là cả đoàn quay lại
local NIGHT = R.DAY[#R.DAY].at

local function cm(v: number): number
	return math.round(v * 100) / 100
end

local function mid(): Vector3
	return workspace.BanDo.Moc.TamBanDo.Position
end

-- ===== gửi client =====
local function snapshot()
	local e = cur
	if not e or e.stage == "cho" or e.stage == "xong" then
		return nil
	elseif e.kind == "xetang" then
		return { kind = e.kind, stage = e.stage, route = e.route, x = mid().X, y = mid().Y, z = mid().Z, gone = cm(e.gone), t = e.movedAt, moving = e.moving, speed = S.XE.speed, left = #e.guards }
	elseif e.kind == "tanlua" then
		local live = {}
		for _, o in e.fires do
			table.insert(live, o.row)
		end
		return { kind = e.kind, stage = e.stage, from = e.from, till = e.till, live = live }
	end
	return { kind = e.kind, stage = e.stage, userId = e.preyId, from = e.from, till = e.till, mob = e.mob and e.mob.id or nil }
end

local function tell(...: any)
	remote:FireAllClients(...)
end

local function sync()
	tell("tt", snapshot())
end

local function finish(key: string?, ...: any)
	if cur then
		cur.stage = "xong"
	end
	sync()
	if key then
		tell("bao", key, ...)
	end
end

local function team(): { any }
	local out = api.players()
	for _, m in out do
		m.id = m.player.UserId
	end
	return out
end

local function dry(x: number, z: number, pad: number): boolean -- còn trong vùng sáng, cách mép sương pad stud
	local s = Fog.state(api.clock())
	return s == nil or FogLogic.outside(s, x, z) < -pad
end

-- phát thưởng cho người trong tầm, kể cả bạn đang gục ở đó và người vừa hạ con cuối
local function winners(x: number, z: number, range: number, killer: Player?): { Player }
	local out = {}
	for _, m in team() do
		if m.player == killer or (m.x - x) ^ 2 + (m.z - z) ^ 2 <= range ^ 2 then
			table.insert(out, m.player)
		end
	end
	return out
end

-- ===== đoàn xe tang =====
local run = {}

local function cartAt(e): (number, number, number, number, boolean)
	local x, z, _, over = S.along(e.route, e.gone)
	local c = mid()
	local y = Mobs.env.ground(c.X + x, c.Z + z, e.y) or e.y
	return c.X + x, y, c.Z + z, S.heading(e.route, e.gone), over
end

local function lead(e)
	local x, y, z, yaw = cartAt(e)
	e.y = y
	local fx, fz = -math.sin(yaw), -math.cos(yaw)
	for _, g in e.guards do
		local side, front = g.spot[2], g.spot[3]
		Mobs.lead(g.m, x + fx * front - fz * side, y, z + fz * front + fx * side, yaw)
	end
	return x, y, z, yaw
end

local function setMoving(e, on: boolean, now: number)
	if e.moving ~= on then
		e.moving, e.movedAt = on, now
		sync()
	end
end

function run.xetang(e, now: number, dt: number)
	if e.stage == "cho" then
		local c = mid()
		local ring = plan and plan.rings[2] or { x = c.X, z = c.Z, r = 0 }
		e.route = S.route(e.seed, { x = ring.x - c.X, z = ring.z - c.Z, r = ring.r })
		e.gone, e.y, e.guards, e.moving, e.movedAt, e.stage = 0, c.Y, {}, true, now, "di"
		e.size = S.length(e.route)
		local x, y, z, yaw = cartAt(e)
		local fx, fz = -math.sin(yaw), -math.cos(yaw)
		local bac = math.min(3, e.day + 1)
		for _, spot in S.LINH[math.clamp(#team(), 1, #S.LINH)] do
			local m = Mobs.spawn(spot[1], x + fx * spot[3] - fz * spot[2], y, z + fz * spot[3] + fx * spot[2], {
				bac = bac, march = true, camp = CAMP, leash = 60, yaw = yaw, quiet = true,
				onDead = function(m, info)
					if cur ~= e or e.stage ~= "di" then
						return
					end
					for i, g in e.guards do
						if g.m == m then
							table.remove(e.guards, i)
							break
						end
					end
					e.killer = info.by or e.killer
					if #e.guards > 0 then
						sync()
					end
				end,
			})
			if m then
				table.insert(e.guards, { m = m, spot = spot })
			end
		end
		if #e.guards == 0 then -- map chật kín quái: thôi, không có xe không người canh
			finish()
			return
		end
		lead(e)
		sync()
		tell("bao", "B_SK_XE_DI")
		return
	end
	local x, y, z = lead(e)
	if #e.guards == 0 then
		local list = winners(x, z, S.XE.range, e.killer)
		Loot.chest(x, y, z, S.XE.bac)
		for _, p in list do
			Loot.stone(p, S.XE.stones)
		end
		finish("B_SK_XE_XONG")
		return
	end
	-- có lính đang đánh nhau thì xe đứng lại đợi, đánh xong lính về chỗ rồi mới đi tiếp
	local busy = false
	for _, g in e.guards do
		busy = busy or g.m.state ~= "idle"
	end
	if e.moving then
		e.gone = math.min(e.size, e.gone + S.XE.speed * dt)
	end
	local over = e.gone >= e.size
	setMoving(e, not busy and not over, now)
	if over and not busy then
		e.overAt = e.overAt or now
	else
		e.overAt = nil
	end
	if not busy and (e.overAt and now - e.overAt > S.XE.rest or not dry(x, z, -S.XE.fog)) then
		for _, g in e.guards do
			Mobs.remove(g.m)
		end
		table.clear(e.guards)
		finish("B_SK_XE_TAN")
	end
end

-- ===== mưa tàn lửa =====
local function pay(e, now: number, all: boolean?) -- gom lại rồi phát mỗi 2 giây, khỏi tràn dòng báo
	if e.owed > 0 and (all or now >= e.payAt) then
		for _, m in team() do
			Loot.souls(m.player, e.owed)
		end
		e.owed, e.payAt = 0, now + 2
	end
end

function run.tanlua(e, now: number)
	local M = S.MUA
	if e.stage == "cho" then
		e.stage, e.from = "roi", now + M.warn
		e.till, e.next, e.fires, e.count, e.owed, e.payAt = e.from + M.secs, e.from, {}, 0, 0, 0
		e.rand = S.rng(e.seed, 4)
		sync()
		tell("bao", "B_SK_LUA_SAP")
		return
	end
	local people = team()
	if now >= e.next and now < e.till - M.tell and #people > 0 then
		e.next = now + M.every * M.faster[math.clamp(#people, 1, #M.faster)]
		local y
		local x, z = S.ember(e.rand, people, function(px, pz)
			if not dry(px, pz, M.r) then
				return false
			end
			for _, o in e.fires do
				if now < o.t and (o.x - px) ^ 2 + (o.z - pz) ^ 2 < (M.r * 1.5) ^ 2 then
					return false
				end
			end
			y = nil
			for _, p in people do
				if (p.x - px) ^ 2 + (p.z - pz) ^ 2 < 40 ^ 2 then
					y = y or Mobs.env.ground(px, pz, p.y)
				end
			end
			return y ~= nil and Mobs.env.clear(px, y, pz, 1.2)
		end)
		if x then
			e.count += 1
			local o = { id = e.count, x = x, y = y, z = z, t = now + M.tell, stone = table.find(M.stones, e.count) ~= nil }
			o.row = { o.id, cm(x), cm(y), cm(z), now, o.t, o.stone }
			o.s = { name = "TanLua", t = o.t, x = x, z = z, y = y, yaw = 0, cfg = { shape = "cone", range = M.r, half = math.pi, anyDir = true } }
			api.addStrike({
				s = o.s, damage = M.damage * DoKho.at(bacKho).quaiDau, world = true,
				test = function(s, evalT, px, pz) -- sự kiện dọn rồi thì thôi
					if o.gone then
						return "miss", s.t
					elseif evalT < s.t then
						return "wait", evalT
					end
					return (px - s.x) ^ 2 + (pz - s.z) ^ 2 <= M.r ^ 2 and "hit" or "miss", s.t
				end,
			})
			table.insert(e.fires, o)
			tell("lua", o.row)
		end
	end
	-- nhặt: đi vào là được, cả đội cùng nhận Đốm Sáng, đá mài thì riêng người nhặt
	for i = #e.fires, 1, -1 do
		local o = e.fires[i]
		if now > o.t + 0.5 then
			for _, p in people do
				if not p.dead and (p.x - o.x) ^ 2 + (p.z - o.z) ^ 2 <= M.reach ^ 2 and math.abs(p.y - o.y) < 8 and api.trust(p.player) then
					table.remove(e.fires, i)
					e.owed += M.souls
					if o.stone then
						Loot.stone(p.player, 1)
					end
					tell("nhat", o.id, p.player.UserId)
					break
				end
			end
			if e.fires[i] == o and now > o.t + M.keep then
				table.remove(e.fires, i)
			end
		end
	end
	pay(e, now)
	if now >= e.till and e.stage == "roi" then
		e.stage = "tan" -- hết rơi, đốm còn nằm lại cho nhặt nốt
		sync()
	end
	if e.stage == "tan" and #e.fires == 0 then
		pay(e, now, true)
		finish()
	end
end

-- ===== kẻ săn =====
local function setPrey(e, m)
	e.prey, e.preyId = m.player, m.player.UserId
	if e.mob then
		e.mob.only, e.mob.target, e.mob.slot, e.mob.retargetAt = m.player, nil, nil, 0
	end
end

local function leave(e, key: string)
	Mobs.remove(e.mob)
	finish(key)
end

-- chỗ đứng cách người này from..to stud: tốt nhất là nhìn thấy nhau và trong vùng sáng, không có thì chỗ nào đứng được cũng lấy
-- (con mồi trèo nóc nhà, nép sau vách). nil = quanh đây không có chỗ nào, lát nữa thử lại
local function lurk(e, m): (number?, number?, number?)
	local W = S.SAN
	local bx, by, bz
	for _ = 1, 16 do
		local a, r = e.rand() * 2 * math.pi, W.from[1] + e.rand() * (W.from[2] - W.from[1])
		local x, z = m.x + math.cos(a) * r, m.z + math.sin(a) * r
		local y = Mobs.env.ground(x, z, m.y)
		if y and math.abs(y - m.y) < 13 and Mobs.env.clear(x, y, z, 2) then
			local fine = math.abs(y - m.y) < 6 and Mobs.env.see(x, y, z, m.x, m.y, m.z)
			if fine and dry(x, z, 2) then
				return x, y, z
			elseif fine or not bx then
				bx, by, bz = x, y, z
			end
		end
	end
	return bx, by, bz
end

function run.kesan(e, now: number)
	local W = S.SAN
	local people = team()
	if e.stage == "cho" then
		local m = S.hunted(e.seed, people)
		if not m then
			if now - startAt > e.at + 25 then -- cả đội đang nằm mãi: bỏ
				finish()
			end
			return
		end
		e.rand = S.rng(e.seed, 5)
		e.stage, e.from = "bao", now + W.warn
		e.till = math.min(e.from + W.secs, startAt + NIGHT)
		setPrey(e, m)
		sync()
		tell("bao", "B_SK_SAN_SAP", m.player.UserId)
		return
	end
	local prey = nil
	for _, m in people do
		if m.player == e.prey and not m.dead then
			prey = m
		end
	end
	if e.stage == "bao" then
		if not prey then -- người bị nhắm vừa gục hay rời trong 5 giây báo: chọn người khác, đếm lại từ đầu
			local m = S.hunted(e.seed + 1, people)
			if not m then
				finish()
				return
			end
			setPrey(e, m)
			e.from = now + W.warn
			e.till = math.min(e.from + W.secs, startAt + NIGHT)
			sync()
			tell("bao", "B_SK_SAN_SAP", m.player.UserId)
			return
		end
		if now >= e.from then
			if now < (e.tryAt or 0) then
				return
			end
			local x, y, z = lurk(e, prey)
			e.mob = x and Mobs.spawn("KeSan", x, y, z, {
				bac = math.min(3, e.day + 1), only = e.prey,
				onDead = function(mob, info)
					if cur ~= e or e.stage ~= "san" then
						return
					end
					local list = winners(mob.x, mob.z, W.range, info.by)
					Loot.reward(list, e.seed, W.bac)
					for _, p in list do
						Loot.souls(p, W.souls)
						Loot.stone(p, W.stones)
					end
					finish("B_SK_SAN_HA")
				end,
			})
			if not e.mob then -- hết chỗ đứng hoặc map chật quái: 1 giây sau thử lại, mãi không được thì nó bỏ đi
				e.tryAt = now + 1
				if now - e.from > W.tries then
					finish("B_SK_SAN_NO")
				end
				return
			end
			e.stage = "san"
			sync()
		end
		return
	end
	if not Mobs.has(e.mob) then -- bị dọn từ ngoài
		finish()
		return
	end
	if now >= e.till then
		leave(e, "B_SK_SAN_DI")
		return
	end
	if not prey then
		local m = S.nextPrey(e.mob.x, e.mob.z, people)
		if not m then
			leave(e, "B_SK_SAN_NO")
			return
		end
		setPrey(e, m)
		sync()
		tell("bao", "B_SK_SAN_SAP", m.player.UserId)
		return
	end
	-- con mồi chạy mất hút: nó hiện ra gần đó
	local far = (prey.x - e.mob.x) ^ 2 + (prey.z - e.mob.z) ^ 2 > W.lost ^ 2 or math.abs(prey.y - e.mob.y) > 16
	e.lostAt = far and (e.lostAt or now) or nil
	if e.lostAt and now - e.lostAt > 1.2 and e.mob.state == "chase" or e.lostAt and now - e.lostAt > 4 then
		local x, y, z = lurk(e, prey)
		if x and Mobs.jump(e.mob, x, y, z) then
			e.lostAt = nil
			e.mob.cool = math.max(e.mob.cool, now + 1)
		else
			e.lostAt = now - 3 -- chưa có chỗ: 1 giây sau thử lại
		end
	end
end

-- ===== nhịp ngày =====
function SuKien.init(a)
	api = a
	remote = Instance.new("RemoteEvent")
	remote.Name, remote.Parent = S.TIN, api.net
	remote.OnServerEvent:Connect(function(p, what)
		local now = os.clock()
		if what == "san sang" and now - (askedAt[p] or -10) >= 1 then
			askedAt[p] = now
			remote:FireClient(p, "tt", snapshot())
		end
	end)
end

-- dọn sạch: hết ngày, hết trận, cả đội rời. Gọi bao nhiêu lần cũng được
function SuKien.stop()
	local e = cur
	cur = nil
	if not e then
		return
	end
	for _, g in e.guards or {} do
		Mobs.remove(g.m)
	end
	Mobs.remove(e.mob)
	for _, o in e.fires or {} do
		o.gone = true
	end
	if e.owed and e.owed > 0 then
		pay(e, 0, true) -- Đốm Sáng đã nhặt mà chưa kịp phát
	end
	tell("tt", nil)
end

-- seed của TRẬN (không phải của ngày). fogPlan: kế hoạch sương của ngày, để xe tang chọn chiều đi. kho: bậc Sương Đặc
-- bài test: tua giờ của sự kiện tới trước chừng này giây
function SuKien.tua(secs: number)
	startAt -= secs
end

function SuKien.start(seed: number, day: number, _teamSize: number?, fogPlan, kho: number?)
	SuKien.stop()
	plan, bacKho = fogPlan, kho or 0
	startAt = api.clock()
	NIGHT = fogPlan.day[#fogPlan.day].at
	for _, e in SuKien.force and { SuKien.force } or TranNgan.suKien(S.list(seed, bacKho), fogPlan) do
		if e.day == day then
			cur = { kind = e.kind, at = e.at, day = day, seed = seed, stage = "cho" }
		end
	end
end

-- VaoLai: trận vừa đứng yên dt giây
function SuKien.doi(dt: number)
	startAt += dt
	for _, k in cur and { "from", "till", "next", "payAt", "tryAt", "overAt", "lostAt", "movedAt" } or {} do
		cur[k] = cur[k] and cur[k] + dt
	end
	for _, o in cur and cur.fires or {} do
		o.t += dt
	end
end

function SuKien.step(now: number, dt: number)
	local e = cur
	if e and e.stage ~= "xong" and (e.stage ~= "cho" or now - startAt >= e.at) then
		run[e.kind](e, now, dt)
	end
end

function SuKien.leave(p: Player)
	askedAt[p] = nil
end

-- cho autotest
function SuKien.debug()
	return cur
end

return SuKien
