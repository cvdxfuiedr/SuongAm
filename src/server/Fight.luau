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

local Fight = {
	DEV = true, -- bật bảng thử (trễ giả, chơi lại, tới boss). Tắt trước khi mở công khai
	paused = false,
	auto = true, -- tự vào trận boss và tự đánh lại. Run tắt cái này để tự cầm nhịp
	-- Run gán vào:
	mobs = nil, -- server/Mobs
	onDeath = nil, -- (player, vị trí)
	onEnd = nil, -- ("won" | "wiped")
	onDev = nil, -- (player, lệnh)
	onSwap = nil, -- (player)
	onJoin = nil, onLeave = nil, -- (player)
	spawnAt = nil, -- (player) -> CFrame?
	beforePlayers = nil, -- tạo remote của các phần khác, trước khi nhận người chơi
}
local KINDS = { light = true, heavy = true, finish = true, dodge = true, heal = true }
local Weapons = Shared:FindFirstChild("Weapons")
if Weapons then
	L.WEAPONS = require(Weapons)
end

local fighters = {} -- [player] = { f, root, hum, restY, lag, tokens, tokenAt, deadAt, seen }
local strikes = {}
local boss, state, stateAt = nil, "wait", 0 -- wait | roam (farm ban ngày) | fight | won | wiped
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

function Fight.toAll(...)
	evEvent:FireAllClients(...)
end
function Fight.to(p: Player, ...)
	evEvent:FireClient(p, ...)
end

local function sync(p: Player, d, extra)
	local f = d.f
	local msg = extra or {}
	msg.hp, msg.stamina, msg.flasks, msg.stunUntil, msg.dead = f.hp, f.stamina, f.flasks, f.stunUntil, f.dead
	evEvent:FireClient(p, "me", msg)
	p:SetAttribute("Mau", f.hp)
	p:SetAttribute("Guc", f.dead)
end

-- hồi sinh / vào trận: người mới tinh theo chỉ số đang có
local function renew(p: Player, d)
	d.f = L.new(clock(), d.mods)
	d.deadAt, d.dodgeX = nil, nil
	sync(p, d, { reset = true, mods = d.mods })
end

local function die(p: Player, d, now: number)
	d.deadAt = now
	p:SetAttribute("Do", false)
	if Fight.onDeath and d.root then
		Fight.onDeath(p, d.root.Position)
	end
end

local function place(d, i: number)
	if d.root and d.root.Parent then
		d.root.Parent:PivotTo(playerMark * CFrame.new((i - 1) * 5, 3.2, 0))
	end
end

local function living()
	local out = {}
	for _, d in fighters do
		if d.root and d.root.Parent and not d.f.dead and d.root.Position == d.root.Position then -- NaN thì bỏ
			local pos = d.root.Position
			table.insert(out, { x = pos.X - origin.X, z = pos.Z - origin.Z })
		end
	end
	return out
end

-- mọi người đều đã gục? Người đang nạp lại nhân vật thì chưa tính là gục
local function allDown(): boolean
	for _, d in fighters do
		if d.root and not d.f.dead then
			return false
		end
	end
	return true
end

-- có người vào / rời giữa trận: máu boss đổi theo số người, giữ nguyên phần trăm
local function rescale()
	if not boss or state ~= "fight" or boss.state == "dead" then
		return
	end
	local n = 0
	for _, d in fighters do
		n += d.root and 1 or 0
	end
	local top = #B.HP_MULT
	n = math.clamp(n, 1, top)
	local k = B.HP_MULT[n] / B.HP_MULT[math.clamp(boss.team, 1, top)]
	if k ~= 1 then
		boss.maxHp *= k
		boss.hp *= k
		boss.team = n
		toAll("bossMax", boss.maxHp)
	end
end

function Fight.start(hpMult: number?)
	local n, now = 0, clock()
	for p, d in fighters do
		if d.root and d.root.Parent then
			n += 1
			renew(p, d)
			place(d, n)
		end
	end
	if n == 0 then
		state = "wait"
		return
	end
	table.clear(strikes)
	local m = bossMark.Position - origin
	boss = BL.new(m.X, m.Z, math.pi, n, now)
	boss.team = n
	boss.maxHp *= hpMult or 1
	boss.hp = boss.maxHp
	workspace:SetAttribute("CoBoss", true)
	state, stateAt = "fight", now
	toAll("fight", { maxHp = boss.maxHp })
end

local function setState(s: string)
	state, stateAt = s, clock()
	toAll(s)
	if Fight.onEnd and (s == "won" or s == "wiped") then
		task.defer(Fight.onEnd, s)
	end
end

-- ban ngày: không có boss, đánh quái tự do
function Fight.roam()
	boss = nil
	table.clear(strikes)
	state, stateAt = "roam", clock()
	workspace:SetAttribute("CoBoss", false)
	toAll("roam")
end

function Fight.revive(p: Player, cf: CFrame?)
	local d = fighters[p]
	if d and d.root and d.root.Parent then
		renew(p, d)
		if cf then
			d.root.Parent:PivotTo(cf * CFrame.new(0, 3.2, 0))
		end
	end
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

local function facing(d, x: number, z: number, need: number, dir: Vector3?): boolean -- x, z thế giới
	local pos, look = d.root.Position, dir or d.root.CFrame.LookVector
	local dx, dz = x - pos.X, z - pos.Z
	local m = math.sqrt(dx * dx + dz * dz)
	local lm = math.sqrt(look.X * look.X + look.Z * look.Z)
	return m < 0.5 or lm < 0.01 or (dx * look.X + dz * look.Z) / (m * lm) >= need
end

function Fight.act(p: Player, kind: string, t: number, yaw: any)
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
	-- hướng đánh do máy người chơi gửi: nhắm vào đâu là quyền của họ, tầm đánh vẫn đo ở server
	if type(yaw) == "number" and yaw == yaw and math.abs(yaw) < 10 then
		act.look = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
	end
	act.kit = L.kit(d.f) -- đổi vũ khí giữa lúc vung thì đòn này vẫn theo vũ khí cũ
	p:SetAttribute("Do", false)
	if kind == "dodge" then
		d.dodgeX, d.dodgeZ = d.root.Position.X, d.root.Position.Z
	end
	if kind == "finish" then
		boss.finished = true
		boss.untilT = math.max(boss.untilT, act.freeAt)
	end
	for other in fighters do
		if other ~= p then
			evEvent:FireClient(other, "act", { userId = p.UserId, kind = kind, step = act.step, startAt = act.startAt, hitAt = act.hitAt, freeAt = act.freeAt })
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

local function onAction(p: Player, name: any, a: any, t: any, yaw: any)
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
		Fight.act(p, a, L.clampTime(t, now), yaw)
	elseif name == "guard" and type(a) == "boolean" then
		Fight.guard(p, a, L.clampTime(t, now))
	elseif name == "sprint" and type(a) == "boolean" then
		L.setSprint(d.f, a, L.clampTime(t, now))
	elseif name == "swap" then
		if Fight.onSwap and not d.f.dead and not L.block(d.f, "guard", now) then
			Fight.onSwap(p)
		end
	elseif (name == "toboss" or name == "again") and Fight.onDev and Fight.DEV then
		Fight.onDev(p, name)
	elseif name == "again" and Fight.auto and (state ~= "fight" or Fight.DEV) then
		if now - stateAt > 1 then
			Fight.start()
		end
	elseif name == "lag" and Fight.DEV and type(a) == "number" and a == a then
		d.lag = math.clamp(a, 0, 0.4)
	end
end

-- đang nhảy? đo từ mặt đất ngay dưới chân (map có gò cao thấp)
local down = RaycastParams.new()
down.FilterType = Enum.RaycastFilterType.Exclude
local function offGround(d): boolean
	local pos = d.root.Position
	down.FilterDescendantsInstances = { d.root.Parent }
	return workspace:Raycast(pos, Vector3.new(0, -(d.restY + 1.2), 0), down) == nil
end

-- đòn của quái. rec = { s, test, damage, world = true, onParry }
function Fight.addStrike(rec)
	rec.done, rec.prev = {}, {}
	table.insert(strikes, rec)
end

local function resolveStrikes(now: number)
	for i = #strikes, 1, -1 do
		local rec = strikes[i]
		local s, waiting = rec.s, false
		local ox, oz = rec.world and 0 or origin.X, rec.world and 0 or origin.Z
		local test = rec.test or BL.testStrike
		for p, d in fighters do
			if not rec.done[p] and d.root and d.root.Parent and not d.f.dead then
				-- lùi theo độ trễ: chờ nút né / đỡ bấm đúng lúc trên máy người chơi kịp tới server
				local evalT = now - L.grace(p:GetNetworkPing() + d.lag)
				local pos = d.root.Position
				local air
				if rec.world then
					air = s.cfg ~= nil and s.cfg.shape == "ring" and offGround(d) -- chỉ sóng đất mới nhảy qua được
				else
					air = pos.Y - origin.Y > d.restY + 1.2
				end
				local far = s.y ~= nil and math.abs(pos.Y - d.restY - s.y) > 7 -- khác tầng cao thấp thì không trúng
				local rolling = d.dodgeX and evalT >= d.f.dodgeAt and evalT <= d.f.dodgeAt + C.DODGE.iframe
				local r, t = test(s, evalT, pos.X - ox, pos.Z - oz, air, rec.prev[p], rolling and d.dodgeX - ox or nil, rolling and d.dodgeZ - oz or nil)
				rec.prev[p] = evalT
				if rolling then
					t = math.max(t, d.f.dodgeAt)
				end
				if r == "hit" and far then
					r = s.cfg and s.cfg.speed and "wait" or "miss"
				end
				if r == "wait" then
					waiting = true
				else
					rec.done[p] = true
					if r == "hit" then
						local front = facing(d, s.x + ox, s.z + oz, 0.1)
						local res, dealt = L.takeHit(d.f, rec.damage or B.ATTACKS[s.name].damage, t, front)
						d.hitAt = now
						if res == "parry" then
							if rec.onParry then
								rec.onParry(p, now)
							elseif boss and not rec.world then
								bossEvents(BL.hurt(boss, 0, C.PARRY_POISE, now))
							end
						end
						if res == "dead" then
							die(p, d, now)
						elseif res == "hit" or res == "guardbreak" then
							p:SetAttribute("Do", false)
						end
						sync(p, d, { result = res, dealt = dealt })
						toAll("hurt", { userId = p.UserId, result = res, dealt = dealt })
						Fight.lastResult = { player = p, result = res, attack = s.name, dealt = dealt, lateRaw = d.lateRaw, facing = front, guardAgo = t - d.f.guardAt, waited = now - t, hitch = evalT - t }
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
		local kit = a and a.kit or L.kit(d.f)
		if L.tickHeal(d.f, now) then
			sync(p, d, { healed = true })
		elseif a and a.move.damage and not a.done and now >= a.hitAt then
			a.done = true
			local dot = kit.dot and kit.dot[a.kind] or C.FACING_DOT
			if boss and state == "fight" and boss.state ~= "dead" and d.root and d.root.Parent then
				if flatDist(d) <= (kit.range[a.kind] or C.RANGE[a.kind]) + 0.5 and facing(d, boss.x + origin.X, boss.z + origin.Z, dot, a.look) then
					bossEvents(BL.hurt(boss, a.damage, a.poise, now))
					toAll("bossHit", { userId = p.UserId, dealt = a.damage, kind = a.kind })
				end
			elseif state == "roam" and Fight.mobs and d.root and d.root.Parent then
				-- tầm của vũ khí đo tới tâm boss (thân dày 3,5), với quái thì tính từ mép thân
				local pos, look = d.root.Position, a.look or d.root.CFrame.LookVector
				local reach = (kit.range[a.kind] or C.RANGE.light) - B.RADIUS
				local hits = Fight.mobs.hit(p, pos.X, pos.Y - d.restY, pos.Z, look.X, look.Z, reach + 0.5, dot, a.damage, a.poise, now, kit.targets[a.kind] or 1)
				if #hits > 0 then
					toAll("mobHit", { userId = p.UserId, kind = a.kind, hits = hits })
				end
			end
		end
	end
end

local beat, slow = 0, 0
local function step(dt: number)
	if Fight.paused then
		return
	end
	local now = clock()
	slow += dt
	if slow >= 0.25 then
		slow = 0
		for p, d in fighters do
			p:SetAttribute("GiaoTranh", Fight.inCombat(p))
			if d.root and d.root.Parent and d.root.Position.Y < origin.Y - 60 then -- lọt khỏi map
				local cf = Fight.spawnAt and Fight.spawnAt(p)
				if cf then
					d.root.AssemblyLinearVelocity = Vector3.zero
					d.root.Parent:PivotTo(cf * CFrame.new(0, 3.2, 0))
				else
					place(d, 1)
				end
			end
		end
	end
	if state == "wait" then
		if Fight.auto and next(fighters) and now - stateAt > 1 then
			Fight.start()
		end
		return
	end
	if state == "roam" then
		resolveStrikes(now)
	elseif state == "fight" then
		local alive = living()
		bossEvents(BL.step(boss, alive, now, math.min(dt, 0.1), Fight.rand))
		resolveStrikes(now)
		if allDown() then
			setState("wiped")
		else
			for p, d in fighters do
				if d.f.dead and d.deadAt and now - d.deadAt > C.RESPAWN + 5 then
					renew(p, d)
					place(d, 1)
				end
			end
		end
	elseif Fight.auto and state == "wiped" and now - stateAt > C.RESPAWN then
		Fight.start()
	elseif Fight.auto and state == "won" and now - stateAt > 12 then
		Fight.start()
	end
	resolveAttacks(now)
	beat += dt
	if boss and beat >= 0.05 then
		beat = 0
		evBeat:FireAllClients(now, boss.x, boss.z, boss.yaw, boss.state, boss.hp, boss.poise, boss.finished == true)
	end
end

local function giveWeapon(char: Model, id: string)
	local art, src = ReplicatedStorage.DoHoa, nil
	for _, name in { id, ArtNames.VU_KHI[1] } do
		for _, file in { "VuKhi", "VuKhiMoi" } do
			local kit = art:FindFirstChild(file)
			src = src or (kit and kit:FindFirstChild(name))
		end
	end
	local hand = char:WaitForChild("RightHand", 10) or char:FindFirstChild("Right Arm")
	if not src or not hand then
		return
	end
	local old = char:FindFirstChild("VuKhi")
	if old then
		old:Destroy()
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
	d.f = L.new(clock(), d.mods)
	-- nhân vật chết kiểu Roblox (reset, rơi khỏi map) cũng tính là gục, không thì được hồi đầy máu miễn phí
	hum.Died:Connect(function()
		if fighters[p] == d and d.root == root and not d.f.dead then
			L.drain(d.f, math.huge)
			die(p, d, clock())
			sync(p, d, { drain = "reset" })
		end
	end)
	task.spawn(giveWeapon, char, d.mods.weapon)
	-- ngoại hình tải xong thì Roblox thay cả bàn tay: bàn tay cũ mất, vũ khí hàn vào đó rơi xuống đất
	char.ChildAdded:Connect(function(x)
		if x.Name == "RightHand" then
			task.defer(giveWeapon, char, d.mods.weapon)
		end
	end)
	task.wait(0.2)
	d.restY = hum.HipHeight + root.Size.Y / 2
	local cf = Fight.spawnAt and Fight.spawnAt(p)
	if cf then
		char:PivotTo(cf * CFrame.new(0, 3.2, 0))
	else
		place(d, 1)
	end
	renew(p, d)
	if boss and state ~= "wait" then
		rescale()
		evEvent:FireClient(p, "fight", { maxHp = boss.maxHp })
	end
end

local function onPlayer(p: Player)
	fighters[p] = { f = L.new(clock()), mods = C.MODS, root = nil, hum = nil, restY = 3, lag = 0, tokens = C.ACTIONS_PER_SEC, tokenAt = clock() }
	stateAt = state == "wait" and clock() or stateAt
	p.CharacterAdded:Connect(function(c)
		onCharacter(p, c)
	end)
	if p.Character then
		task.spawn(onCharacter, p, p.Character)
	end
	if Fight.onJoin then
		Fight.onJoin(p)
	end
end

function Fight.inCombat(p: Player): boolean
	local d = fighters[p]
	if not d or d.f.dead then
		return false
	end
	return state == "fight" or clock() - (d.hitAt or -1e9) < C.COMBAT_HOLD or (state == "roam" and Fight.mobs ~= nil and Fight.mobs.engaged(p))
end

-- các hàm cho Fog, Mobs, Loot dùng (xem docs/hop-dong-buoc-2.md)
function Fight.api(net: Folder)
	local api = { net = net, clock = clock, rand = Fight.rand, addStrike = Fight.addStrike, inCombat = Fight.inCombat }
	function api.players()
		local out = {}
		for p, d in fighters do
			if d.root and d.root.Parent and d.root.Position == d.root.Position then
				local pos = d.root.Position
				table.insert(out, { player = p, root = d.root, x = pos.X, y = pos.Y - d.restY, z = pos.Z, dead = d.f.dead, f = d.f })
			end
		end
		return out
	end
	function api.fighter(p)
		return fighters[p] and fighters[p].f
	end
	function api.hurt(p, amount: number, why: string?)
		local d = fighters[p]
		if d and not d.f.dead then
			if L.drain(d.f, amount) then
				die(p, d, clock())
			end
			sync(p, d, { drain = why or "suong" })
		end
	end
	function api.heal(p, amount: number)
		local d = fighters[p]
		if d and not d.f.dead then
			d.f.hp = math.min(d.f.hpMax, d.f.hp + amount)
			sync(p, d)
		end
	end
	function api.setFlasks(p, n: number)
		local d = fighters[p]
		if d then
			d.f.flasks = n
			sync(p, d)
		end
	end
	function api.setMods(p, mods)
		local d = fighters[p]
		if d then
			local was = d.mods.weapon
			d.mods = mods
			L.setMods(d.f, mods)
			sync(p, d, { mods = mods })
			if was ~= mods.weapon and p.Character then
				task.spawn(giveWeapon, p.Character, mods.weapon)
			end
		end
	end
	return api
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
	renew(p, d)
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

-- sân boss vừa được dời chỗ thì gọi lại
function Fight.setArena()
	origin = mark("TamSan", Vector3.zero).Position
	bossMark = mark("DiemBoss", Vector3.new(0, 0, -18))
	playerMark = mark("DiemNguoi", Vector3.new(0, 0, 26))
	workspace:SetAttribute("TamSan", origin)
end

function Fight.init()
	Fight.setArena()
	local net = Instance.new("Folder")
	net.Name = "Mang"
	evAction, evEvent, evBeat = Instance.new("RemoteEvent"), Instance.new("RemoteEvent"), Instance.new("UnreliableRemoteEvent")
	evAction.Name, evEvent.Name, evBeat.Name = "HanhDong", "SuKien", "NhipBoss"
	evAction.Parent, evEvent.Parent, evBeat.Parent = net, net, net
	evAction.OnServerEvent:Connect(onAction)
	net:SetAttribute("Dev", Fight.DEV)
	net:SetAttribute("AutoTest", RunService:IsStudio() and game:GetService("ServerStorage"):FindFirstChild("AutoTestRequest") ~= nil)
	net:SetAttribute("ChaySuong", Fight.beforePlayers ~= nil)
	if Fight.beforePlayers then
		Fight.beforePlayers(net)
	end
	net.Parent = ReplicatedStorage
	Players.PlayerAdded:Connect(onPlayer)
	Players.PlayerRemoving:Connect(function(p)
		if Fight.onLeave then
			Fight.onLeave(p)
		end
		fighters[p] = nil
		if not next(fighters) then
			state, boss = "wait", nil
		end
		rescale()
	end)
	RunService.Heartbeat:Connect(step)
	for _, p in Players:GetPlayers() do
		onPlayer(p)
	end
end

return Fight
