-- Nhịp một trận: ban ngày farm trong sương -> đêm xuống, đánh boss -> tổng kết -> trận mới.
-- Phần đánh đấm ở Fight, sương ở Fog, quái ở Mobs, đồ ở Loot.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage").Shared
local R = require(Shared.RunConfig)
local FogLogic = require(Shared.FogLogic)
local Fog = require(script.Parent.Fog)
local Mobs = require(script.Parent.Mobs)
local Loot = require(script.Parent.Loot)

local Run = { stage = "wait", seed = 0, startAt = 0, plan = nil, site = nil } -- wait | day | dusk | night | result
local Fight, api, moc
local stageAt, nextAt = 0, 0
local respawn = {} -- [player] = { at = lúc dậy, x, z = chỗ chết }
local gate = {} -- { part, transparency, collide }
local NIGHT = R.DAY[#R.DAY].at
local DUSK = 0.7 -- màn hình tối đi rồi mới dời người

local down = RaycastParams.new()
down.FilterType = Enum.RaycastFilterType.Include
local function ground(x: number, z: number): CFrame
	down.FilterDescendantsInstances = { workspace.BanDo, workspace.SanDau }
	local hit = workspace:Raycast(Vector3.new(x, 250, z), Vector3.new(0, -400, 0), down)
	return CFrame.new(x, hit and hit.Position.Y or 0, z)
end

local function inFog(x: number, z: number): boolean
	local s = Fog.state(api.clock())
	return s ~= nil and FogLogic.outside(s, x, z) > 0
end

local lastMsg = nil
local function setStage(s: string, info)
	Run.stage, stageAt = s, api.clock()
	local msg = info or {}
	msg.stage = s
	lastMsg = msg
	Fight.toAll("run", msg)
end

local function team(): { any }
	return api.players()
end

-- ban ngày cổng sân boss mở toang, đêm xuống thì đóng lại
local function setGate(open: boolean)
	for _, g in gate do
		g[1].CanCollide = not open and g[3]
		g[1].Transparency = open and 1 or g[2]
	end
end

-- dời sân tới mốc, xoay cổng (phía +Z của sân) về giữa map để ai cũng tới thẳng được cửa.
-- Xoay theo góc vuông cho vừa nền. tests/ban-do.mjs tính y như vậy
local function moveArena(site: BasePart)
	local san = workspace.SanDau
	local to = moc.TamBanDo.Position - site.Position
	local yaw = (to * Vector3.new(1, 0, 1)).Magnitude > 1 and math.round(math.atan2(to.X, to.Z) / (math.pi / 2)) * math.pi / 2 or 0
	local offset = san.TamSan.CFrame:ToObjectSpace(san:GetPivot())
	san:PivotTo(CFrame.new(site.Position) * CFrame.Angles(0, yaw, 0) * offset)
	Fight.setArena()
end

local function findGate()
	local san = workspace.SanDau
	local at = san.TamSan.Position
	for _, p in san:GetDescendants() do
		if p:IsA("BasePart") then
			local d = p.Position - at
			if p.Name:match("^SongSat") or (p.Name:match("^RaoVoHinh") and d.Z > 40 and math.abs(d.X) < 5) then
				table.insert(gate, { p, p.Transparency, p.CanCollide })
			end
		end
	end
end

local function startCF(i: number): CFrame
	local rng = Random.new(Run.seed + 77)
	local mark = moc:FindFirstChild("XuatPhat" .. rng:NextInteger(1, 4)) or moc.TamBanDo
	local at = ground(mark.Position.X + (i - 1) * 5, mark.Position.Z).Position
	local mid = moc.TamBanDo.Position
	return CFrame.lookAt(at, Vector3.new(mid.X, at.Y, mid.Z))
end

-- chỗ dậy: trụ chuông gần nhất còn trong vùng sáng, không có thì giữa vòng
local function wakeCF(x: number, z: number): CFrame
	local s = Fog.state(api.clock())
	local bell = Loot.nearestBell(x, z, function(bx, bz)
		return not s or FogLogic.outside(s, bx, bz) < -12
	end)
	if bell then
		return ground(bell.x + 7, bell.z)
	end
	return s and ground(s.x, s.z + 5) or startCF(1)
end

function Run.startDay(seed: number?)
	Run.seed = seed or math.floor(api.rand() * 1e6)
	local rng = Random.new(Run.seed)
	Run.site = moc["SanBoss" .. rng:NextInteger(1, 3)]
	moveArena(Run.site)
	setGate(true)
	table.clear(respawn)
	Run.startAt = api.clock()
	Fight.roam()
	Loot.start(Run.seed, moc)
	Mobs.clear()
	local list = team()
	Mobs.start(Run.seed, moc, Fight.count())
	local mid = moc.TamBanDo.Position
	Run.plan = FogLogic.plan(Run.seed, { x = mid.X, z = mid.Z }, { x = Run.site.Position.X, z = Run.site.Position.Z })
	Fog.start(Run.plan, Run.startAt)
	setStage("day")
	for i, m in list do
		Fight.revive(m.player, startCF(i))
	end
end

function Run.toNight()
	if Run.stage == "day" then
		Fight.dusk()
		setStage("dusk")
	end
end

local function night()
	Fog.stop()
	Mobs.clear()
	setGate(false)
	table.clear(respawn)
	setStage("night")
	Fight.start(R.BOSS_HP)
end

local function finish(how: string)
	if Run.stage ~= "night" then
		return
	end
	local rows = {}
	for _, m in team() do
		local s = Loot.summary(m.player)
		table.insert(rows, { name = m.player.DisplayName, level = s.level, kills = s.kills })
	end
	nextAt = api.clock() + R.RESULT_SECS
	setStage("result", { won = how == "won", secs = math.floor(api.clock() - Run.startAt), rows = rows, nextAt = nextAt })
end

function Run.step(dt: number)
	local now = api.clock()
	local list = team()
	if #list == 0 then
		if #Players:GetPlayers() > 0 and Run.stage ~= "wait" and not Fight.idle() then
			return -- vẫn còn người, chỉ là đang nạp lại nhân vật: đừng xóa trận
		end
		stageAt = now -- phòng chờ tính giờ từ lúc có người
		if Run.stage ~= "wait" then
			Fog.stop()
			Mobs.clear()
			Loot.clear()
			Run.stage, stageAt = "wait", now
		end
		return
	end
	if Run.stage == "wait" then
		if now - stageAt > (Run.forceSeed and 1.5 or #list >= 3 and 1 or R.GATHER) then
			Run.startDay(Run.forceSeed)
		end
	elseif Run.stage == "day" then
		Fog.step(now, dt)
		Mobs.step(now, dt)
		Loot.step(now, dt)
		for p, r in respawn do
			if now >= r.at and Fight.hasBody(p) then -- mất nhân vật thì chờ nạp xong
				respawn[p] = nil
				Fight.revive(p, wakeCF(r.x, r.z))
				Fight.to(p, "run", { stage = "wake" })
			end
		end
		if now - Run.startAt >= NIGHT then
			Run.toNight()
		end
	elseif Run.stage == "dusk" then
		if now - stageAt >= DUSK then
			night()
		end
	elseif Run.stage == "result" then
		if now >= nextAt then
			Run.startDay()
		end
	end
end

function Run.init(fight)
	Fight = fight
	moc = workspace.BanDo.Moc
	findGate()
	Fight.auto, Fight.mobs = false, Mobs
	Fight.onEnd = finish
	Fight.onJoin = function(p)
		Loot.join(p)
		if Run.stage == "day" then
			Mobs.setTeam(Fight.count())
		end
		if lastMsg and Run.stage ~= "wait" then
			Fight.to(p, "run", lastMsg)
		end
	end
	Fight.onLeave = function(p)
		respawn[p] = nil
		Loot.leave(p)
		if Run.stage == "day" then
			Mobs.setTeam(Fight.count())
		end
	end
	Fight.onSwap = Loot.nextWeapon
	Fight.inFog = inFog
	Loot.onBell = Fight.clearDowns
	Fight.onDeath = function(p, pos)
		if Run.stage == "day" then
			if pos ~= pos then -- NaN
				pos = moc.TamBanDo.Position
			end
			respawn[p] = { at = Fight.clock() + R.RESPAWN, x = pos.X, z = pos.Z }
			local floor = moc.TamBanDo.Position.Y - 15
			Loot.died(p, pos.X, pos.Y < floor and ground(pos.X, pos.Z).Position.Y or pos.Y - 3, pos.Z) -- rơi khỏi map: túi nằm lại trên mặt đất
		end
	end
	Fight.onDev = function(_, what)
		if what == "toboss" then
			Run.toNight()
		elseif api.clock() - Run.startAt > 2 then
			Run.startDay()
		end
	end
	Fight.spawnAt = function(p)
		if Run.stage == "night" or Run.stage == "result" then
			return nil
		elseif Run.stage == "day" then
			local mates, mate = team(), nil
			for _, m in mates do
				if m.player ~= p and not m.dead then
					mate = m
					break
				end
			end
			if api.clock() - Run.startAt < 15 then
				return startCF(math.max(1, #mates)) -- mới vào trận: đứng cùng chỗ xuất phát
			end
			return mate and wakeCF(mate.x, mate.z) or wakeCF(moc.TamBanDo.Position.X, moc.TamBanDo.Position.Z)
		end
		return startCF(1)
	end
	Mobs.onDead = Loot.mobDead
	-- remote phải có đủ trước khi client vào
	Fight.beforePlayers = function(net)
		api = Fight.api(net)
		Fog.init(api)
		Mobs.init(api)
		Loot.init(api)
		stageAt = api.clock()
	end
end

return Run
