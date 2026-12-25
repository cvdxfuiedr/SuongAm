-- Trận đấu: server quyết định sát thương, máu, thể lực, boss. Client chỉ gửi ý định + mốc giờ bấm.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage.Shared
local C = require(Shared.CombatConfig)
local L = require(Shared.CombatLogic)
local B = require(Shared.BossConfig)
local BL = require(Shared.BossLogic)
local ArtNames = require(Shared.ArtNames)

local Fight = { DEV = true, paused = false } -- DEV: bật bảng thử (trễ giả, chơi lại). Tắt trước khi mở công khai
local KINDS = { light = true, heavy = true, finish = true, dodge = true, heal = true }

local fighters = {} -- [player] = { f, root, hum, restY, lag, tokens, tokenAt, deadAt, seen }
local strikes = {}
local boss, state, stateAt = nil, "wait", 0 -- wait | fight | won | wiped
local origin, bossMark, playerMark
local evAction, evEvent, evBeat
local rng = Random.new()
Fight.rand = function()
	return rng:NextNumber()
end

local function clock(): number
	return workspace:GetServerTimeNow()
end
Fight.clock = clock

local function mark(name: string, fallback: Vector3): CFrame
	local san = workspace:FindFirstChild("SanDau")
	local p = san and san:FindFirstChild(name, true)
	return p and p:IsA("BasePart") and p.CFrame or CFrame.new(fallback)
end

local function toAll(...)
	evEvent:FireAllClients(...)
end

local function sync(p: Player, d, extra)
	local f = d.f
	local msg = extra or {}
	msg.hp, msg.stamina, msg.flasks, msg.stunUntil, msg.dead = f.hp, f.stamina, f.flasks, f.stunUntil, f.dead
	evEvent:FireClient(p, "me", msg)
	p:SetAttribute("Mau", f.hp)
end

local function place(d, i: number)
	if d.root and d.root.Parent then
		d.root.Parent:PivotTo(playerMark * CFrame.new((i - 1) * 5, 3.2, 0))
	end
end

local function living()
	local out = {}
	for _, d in fighters do
		if d.root and d.root.Parent and not d.f.dead then
			local pos = d.root.Position
			table.insert(out, { x = pos.X - origin.X, z = pos.Z - origin.Z })
		end
	end
	return out
end

function Fight.start()
	local n, now = 0, clock()
	for p, d in fighters do
		if d.root and d.root.Parent then
			n += 1
			d.f = L.new(now)
			place(d, n)
			sync(p, d, { reset = true })
		end
	end
	if n == 0 then
		state = "wait"
		return
	end
	table.clear(strikes)
	local m = bossMark.Position - origin
	boss = BL.new(m.X, m.Z, math.pi, n, now)
	state, stateAt = "fight", now
	toAll("fight", { maxHp = boss.maxHp })
end

local function setState(s: string)
	state, stateAt = s, clock()
	toAll(s)
end

local function bossEvents(list)
	for _, e in list do
		if e.type == "strike" then
			table.insert(strikes, { s = e, done = {}, prev = {} })
		elseif e.type == "bossDead" then
			table.clear(strikes)
			setState("won")
		end
		toAll("boss", e)
	end
end

local function flatDist(d): number
	local pos = d.root.Position
	return math.sqrt((pos.X - origin.X - boss.x) ^ 2 + (pos.Z - origin.Z - boss.z) ^ 2)
end

local function facingBoss(d, x: number, z: number, need: number): boolean
	local pos, look = d.root.Position, d.root.CFrame.LookVector
	local dx, dz = x + origin.X - pos.X, z + origin.Z - pos.Z
	local m = math.sqrt(dx * dx + dz * dz)
	local lm = math.sqrt(look.X * look.X + look.Z * look.Z)
	return m < 0.5 or lm < 0.01 or (dx * look.X + dz * look.Z) / (m * lm) >= need
end

function Fight.act(p: Player, kind: string, t: number)
	local d = fighters[p]
	if not d or not d.root or state == "wait" then
		return
	end
	if kind == "finish" then
		if not boss or boss.state ~= "stagger" or boss.finished or flatDist(d) > C.RANGE.finish + 2 then
			kind = "light"
		end
	end
	local act, why = L.start(d.f, kind, t)
	if not act then
		sync(p, d, { rejected = kind, why = why })
		return
	end
	if kind == "dodge" then
		d.dodgeX, d.dodgeZ = d.root.Position.X - origin.X, d.root.Position.Z - origin.Z
	end
	if kind == "finish" then
		boss.finished = true
		boss.untilT = math.max(boss.untilT, act.freeAt)
	end
	for other in fighters do
		if other ~= p then
			evEvent:FireClient(other, "act", { userId = p.UserId, kind = kind, step = act.step, startAt = act.startAt })
		end
	end
end

function Fight.guard(p: Player, down: boolean, t: number)
	local d = fighters[p]
	if not d then
		return
	end
	if down then
		local ok, why = L.guardDown(d.f, t)
		if not ok then
			sync(p, d, { rejected = "guard", why = why })
			return
		end
	else
		L.guardUp(d.f, t)
	end
	p:SetAttribute("Do", down)
end

local function onAction(p: Player, name: any, a: any, t: any)
	local d = fighters[p]
	if not d then
		return
	end
	local now = clock()
	d.tokens = math.min(C.ACTIONS_PER_SEC, d.tokens + (now - d.tokenAt) * C.ACTIONS_PER_SEC)
	d.tokenAt = now
	d.lateRaw = type(t) == "number" and now - t or 0 -- bấm xong bao lâu thì tới server
	if d.tokens < 1 then
		return
	end
	d.tokens -= 1
	if name == "act" and type(a) == "string" and KINDS[a] then
		Fight.act(p, a, L.clampTime(t, now))
	elseif name == "guard" and type(a) == "boolean" then
		Fight.guard(p, a, L.clampTime(t, now))
	elseif name == "again" and (state ~= "fight" or Fight.DEV) then
		if now - stateAt > 1 then
			Fight.start()
		end
	elseif name == "lag" and Fight.DEV and type(a) == "number" and a == a then
		d.lag = math.clamp(a, 0, 0.4)
	end
end

local function resolveStrikes(now: number)
	for i = #strikes, 1, -1 do
		local rec = strikes[i]
		local s, waiting = rec.s, false
		for p, d in fighters do
			if not rec.done[p] and d.root and d.root.Parent and not d.f.dead then
				-- lùi theo độ trễ: chờ nút né / đỡ bấm đúng lúc trên máy người chơi kịp tới server
				local evalT = now - L.grace(p:GetNetworkPing() + d.lag)
				local pos = d.root.Position
				local air = pos.Y - origin.Y > d.restY + 1.2
				local rolling = d.dodgeX and evalT >= d.f.dodgeAt and evalT <= d.f.dodgeAt + C.DODGE.iframe
				local r, t = BL.testStrike(s, evalT, pos.X - origin.X, pos.Z - origin.Z, air, rec.prev[p], rolling and d.dodgeX or nil, rolling and d.dodgeZ or nil)
				rec.prev[p] = evalT
				if rolling then
					t = math.max(t, d.f.dodgeAt)
				end
				if r == "wait" then
					waiting = true
				else
					rec.done[p] = true
					if r == "hit" then
						local cfg = B.ATTACKS[s.name]
						local res, dealt = L.takeHit(d.f, cfg.damage, t, facingBoss(d, s.x, s.z, 0.1))
						if res == "parry" then
							bossEvents(BL.hurt(boss, 0, C.PARRY_POISE, now))
						end
						if res == "dead" then
							d.deadAt = now
							p:SetAttribute("Do", false)
						elseif res == "hit" or res == "guardbreak" then
							p:SetAttribute("Do", false)
						end
						sync(p, d, { result = res, dealt = dealt })
						toAll("hurt", { userId = p.UserId, result = res, dealt = dealt })
						Fight.lastResult = { player = p, result = res, attack = s.name, dealt = dealt, lateRaw = d.lateRaw, facing = facingBoss(d, s.x, s.z, 0.1), guardAgo = t - d.f.guardAt, waited = now - t, hitch = evalT - t }
					end
				end
			end
		end
		if not waiting or now - s.t > 3 then
			table.remove(strikes, i)
		end
	end
end

local function resolveAttacks(now: number)
	for p, d in fighters do
		local a = d.f.act
		if L.tickHeal(d.f, now) then
			sync(p, d, { healed = true })
		elseif a and a.move.damage and not a.done and now >= a.hitAt then
			a.done = true
			if boss and state == "fight" and boss.state ~= "dead" and d.root and d.root.Parent then
				if flatDist(d) <= C.RANGE[a.kind] + 0.5 and facingBoss(d, boss.x, boss.z, C.FACING_DOT) then
					bossEvents(BL.hurt(boss, a.move.damage, a.move.poise, now))
					toAll("bossHit", { userId = p.UserId, dealt = a.move.damage, kind = a.kind })
				end
			end
		end
	end
end

local beat = 0
local function step(dt: number)
	if Fight.paused then
		return
	end
	local now = clock()
	if state == "wait" then
		if next(fighters) and now - stateAt > 1 then
			Fight.start()
		end
		return
	end
	if state == "fight" then
		local alive = living()
		bossEvents(BL.step(boss, alive, now, math.min(dt, 0.1), Fight.rand))
		resolveStrikes(now)
		if #living() == 0 then
			setState("wiped")
		else
			for p, d in fighters do
				if d.f.dead and d.deadAt and now - d.deadAt > C.RESPAWN + 5 then
					d.f = L.new(now)
					place(d, 1)
					sync(p, d, { reset = true })
				end
			end
		end
	elseif state == "wiped" and now - stateAt > C.RESPAWN then
		Fight.start()
	elseif state == "won" and now - stateAt > 12 then
		Fight.start()
	end
	resolveAttacks(now)
	beat += dt
	if boss and beat >= 0.05 then
		beat = 0
		evBeat:FireAllClients(now, boss.x, boss.z, boss.yaw, boss.state, boss.hp, boss.poise, boss.finished == true)
	end
end

local function giveWeapon(char: Model)
	local kit = ReplicatedStorage.DoHoa:FindFirstChild("VuKhi")
	local src = kit and kit:FindFirstChild(ArtNames.VU_KHI[1])
	local hand = char:WaitForChild("RightHand", 10) or char:FindFirstChild("Right Arm")
	if not src or not hand then
		return
	end
	local w = src:Clone()
	w.Name = "VuKhi"
	local cam = w:FindFirstChild(ArtNames.CAM, true) or w:FindFirstChildWhichIsA("BasePart", true)
	if not cam then
		return
	end
	for _, x in w:GetDescendants() do
		if x:IsA("BasePart") then
			x.Anchored, x.CanCollide, x.CanQuery, x.CanTouch, x.Massless = false, false, false, false, true
			if x ~= cam then
				local j = Instance.new("WeldConstraint")
				j.Part0, j.Part1, j.Parent = cam, x, cam
			end
		end
	end
	local grip = Instance.new("Weld")
	grip.Part0, grip.Part1 = hand, cam
	grip.C0 = CFrame.new(0, -0.15, 0) * CFrame.Angles(math.rad(-90), 0, 0)
	grip.Parent = cam
	w.Parent = char
end

local function onCharacter(p: Player, char: Model)
	local hum = char:WaitForChild("Humanoid", 10)
	local root = char:WaitForChild("HumanoidRootPart", 10)
	if not hum or not root then
		return
	end
	hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
	local d = fighters[p]
	if not d then
		return
	end
	d.hum, d.root = hum, root
	d.f = L.new(clock())
	task.spawn(giveWeapon, char)
	task.wait(0.2)
	d.restY = hum.HipHeight + root.Size.Y / 2
	place(d, 1)
	sync(p, d, { reset = true })
	if boss and state ~= "wait" then
		evEvent:FireClient(p, "fight", { maxHp = boss.maxHp })
	end
end

local function onPlayer(p: Player)
	fighters[p] = { f = L.new(clock()), root = nil, hum = nil, restY = 3, lag = 0, tokens = C.ACTIONS_PER_SEC, tokenAt = clock() }
	stateAt = state == "wait" and clock() or stateAt
	p.CharacterAdded:Connect(function(c)
		onCharacter(p, c)
	end)
	if p.Character then
		task.spawn(onCharacter, p, p.Character)
	end
end

function Fight.debug()
	return fighters, boss, strikes, state
end

function Fight.setBoss(fields)
	for k, v in fields do
		boss[k] = v
	end
end

-- cho autotest: hồi đầy, đứng yên, ép ra đúng 1 đòn
function Fight.refill(p: Player)
	local d = fighters[p]
	d.f = L.new(clock())
	sync(p, d, { reset = true })
	return d.f
end

function Fight.hold()
	boss.state, boss.untilT, boss.atk = "recover", clock() + 999, nil
	boss.poise, boss.finished = B.POISE, false
	table.clear(strikes)
end

function Fight.force(p: Player, name: string, dist: number)
	local pos = fighters[p].root.Position - origin
	boss.x, boss.z, boss.yaw = pos.X, pos.Z - dist, BL.yawTo(0, 1)
	Fight.lastResult = nil
	bossEvents({ BL.begin(boss, name, clock()) })
end

function Fight.clearStrikes()
	table.clear(strikes)
end

function Fight.init()
	origin = mark("TamSan", Vector3.zero).Position
	bossMark = mark("DiemBoss", Vector3.new(0, 0, -18))
	playerMark = mark("DiemNguoi", Vector3.new(0, 0, 26))
	workspace:SetAttribute("TamSan", origin)
	local net = Instance.new("Folder")
	net.Name = "Mang"
	evAction, evEvent, evBeat = Instance.new("RemoteEvent"), Instance.new("RemoteEvent"), Instance.new("UnreliableRemoteEvent")
	evAction.Name, evEvent.Name, evBeat.Name = "HanhDong", "SuKien", "NhipBoss"
	evAction.Parent, evEvent.Parent, evBeat.Parent = net, net, net
	evAction.OnServerEvent:Connect(onAction)
	Players.PlayerAdded:Connect(onPlayer)
	Players.PlayerRemoving:Connect(function(p)
		fighters[p] = nil
		if not next(fighters) then
			state, boss = "wait", nil
		end
	end)
	for _, p in Players:GetPlayers() do
		onPlayer(p)
	end
	net:SetAttribute("Dev", Fight.DEV)
	net:SetAttribute("AutoTest", RunService:IsStudio() and game:GetService("ServerStorage"):FindFirstChild("AutoTestRequest") ~= nil)
	net.Parent = ReplicatedStorage
	RunService.Heartbeat:Connect(step)
end

return Fight
