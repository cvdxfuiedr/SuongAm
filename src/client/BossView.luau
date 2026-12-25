-- Hình Kẻ Gác Chuông trên máy người chơi: ráp từ art/KeGacChuong.rbxm theo tên bộ phận, diễn dáng theo Poses.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local ArtNames = require(Shared.ArtNames)
local Poses = require(Shared.Poses)
local B = require(Shared.BossConfig)
local BL = require(Shared.BossLogic)
local Fx = require(script.Parent.Fx)

local V = { state = "none", hp = 1, maxHp = 1, poise = B.POISE, finished = false, pos = Vector3.zero, yaw = 0, freezeUntil = 0, built = 0 }
local groups, order = {}, {} -- groups[name] = { pivot = CFrame (gốc model), parts, offs }
local target = { x = 0, z = 0, yaw = 0 }
local cur, attack, model = {}, nil, nil
local warned, lane, rings, ringAt = nil, nil, {}, nil
local walk = 0

function V.origin(): Vector3
	return workspace:GetAttribute("TamSan") or Vector3.zero
end

function V.build()
	if model then
		model:Destroy()
	end
	table.clear(groups)
	table.clear(order)
	local src = ReplicatedStorage.DoHoa:FindFirstChild("KeGacChuong")
	model = src and src:Clone() or Instance.new("Model")
	model.Name = "Boss"
	if not src then -- thiếu file: khối xám để vẫn chơi được
		local m = Instance.new("Model")
		m.Name = "Than"
		local p = Instance.new("Part")
		p.Size, p.CFrame, p.Parent, m.Parent = Vector3.new(5, 11, 3), CFrame.new(0, 5.5, 0), m, model
	end
	for _, name in ArtNames.BO_PHAN do
		local m = model:FindFirstChild(name)
		if m then
			local khop = m:FindFirstChild(ArtNames.KHOP)
			local pivot = khop and CFrame.new(khop.Position) or CFrame.new(m:GetPivot().Position)
			local g = { name = name, pivot = pivot, parts = {}, offs = {} }
			for _, p in m:GetDescendants() do
				if p:IsA("BasePart") then
					p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
					table.insert(g.parts, p)
					table.insert(g.offs, pivot:ToObjectSpace(p.CFrame))
				end
			end
			groups[name] = g
			table.insert(order, name)
			V.built += #g.parts
		end
	end
	model.Parent = workspace
end

function V.attack()
	return attack
end

function V.beat(_t, x, z, yaw, st, hp, poise, finished)
	if not model then
		return -- chưa vào trận boss, hoặc gói tới muộn sau khi đã hết trận
	end
	target.x, target.z, target.yaw = x, z, yaw
	if V.state == "none" then
		V.pos, V.yaw = V.origin() + Vector3.new(x, 0, z), yaw
	end
	V.state, V.hp, V.poise, V.finished = st, hp, poise, finished
end

local function clearMarks()
	if lane then
		lane:Destroy()
		lane = nil
	end
	for _, r in rings do
		r:Destroy()
	end
	table.clear(rings)
	ringAt = nil
end

function V.reset(maxHp: number)
	V.maxHp, V.hp, V.state, attack, V.freezeUntil = maxHp, maxHp, "none", nil, 0
	clearMarks()
	V.build()
end

-- ban ngày: cất boss đi
function V.clear()
	V.state, attack = "none", nil
	clearMarks()
	if model then
		model:Destroy()
		model = nil
	end
end

function V.event(e)
	if e.type == "attack" then
		attack, warned = e, false
	elseif e.type == "strike" then
		local at = V.origin() + Vector3.new(e.x, 0, e.z)
		if e.name == "DamChan" then
			Fx.play("SongDat", at + Vector3.new(0, 0.5, 0))
			Fx.kick(0.9)
			clearMarks()
			ringAt = { t = e.t, at = at }
			for i = 1, 28 do
				rings[i] = Fx.clone("VongSong")
			end
		elseif e.name == "BoChuy" then
			local fx, fz = BL.forward(e.yaw)
			Fx.play("SongDat", at + Vector3.new(fx * 8, 0.5, fz * 8))
			Fx.kick(0.8)
		end
	elseif e.type == "stagger" then
		attack = nil
		clearMarks()
		Fx.play("Choang", V.pos + Vector3.new(0, 10, 0))
		Fx.kick(0.6)
	elseif e.type == "roar" then
		attack = nil
		Fx.play("SongDat", V.pos + Vector3.new(0, 1, 0))
		Fx.kick(1.1)
	elseif e.type == "bossDead" then
		attack = nil
		V.state = "dead"
		clearMarks()
		Fx.play("BossChet", V.pos + Vector3.new(0, 5, 0))
		Fx.kick(1.2)
	end
end

local function wantPose(now: number)
	if attack and now <= attack.endAt then
		local u
		if now < attack.hitAt then
			u = (now - attack.startAt) / (attack.hitAt - attack.startAt)
		else
			u = 1 + (now - attack.hitAt) / (attack.endAt - attack.hitAt)
		end
		return Poses.eval(Poses.BOSS[attack.name], math.clamp(u, 0, 2)), 34
	end
	if V.state == "stagger" then
		return Poses.eval(Poses.BOSS.Choang, 0), 9
	elseif V.state == "roar" or V.state == "wake" then
		return Poses.eval(Poses.BOSS.Gam, 0), 8
	elseif V.state == "dead" then
		return Poses.eval(Poses.BOSS.Nga, 0), 5
	end
	local p = Poses.eval(Poses.BOSS.Dung, 0)
	local s = math.sin(walk * 1.1)
	p.ChanTrai, p.ChanPhai = { s * 26, 0, 0 }, { -s * 26, 0, 0 }
	p.cao = math.abs(s) * 0.25
	return p, 12
end

function V.step(now: number, dt: number)
	if not model or V.state == "none" then
		return
	end
	local goal = V.origin() + Vector3.new(target.x, 0, target.z)
	local k = 1 - math.exp(-18 * dt)
	local before = V.pos
	V.pos = V.pos:Lerp(goal, k)
	V.yaw += BL.angleDiff(V.yaw, target.yaw) * k
	walk += (V.pos - before).Magnitude
	if now >= V.freezeUntil then
		local want, rate = wantPose(now)
		local a = 1 - math.exp(-rate * dt)
		for _, n in order do
			local w, c = want[n] or { 0, 0, 0 }, cur[n] or { 0, 0, 0 }
			cur[n] = { c[1] + (w[1] - c[1]) * a, c[2] + (w[2] - c[2]) * a, c[3] + (w[3] - c[3]) * a }
		end
		cur.cao = (cur.cao or 0) + ((want.cao or 0) - (cur.cao or 0)) * a
	end
	local base = CFrame.new(V.pos + Vector3.new(0, cur.cao or 0, 0)) * CFrame.Angles(0, V.yaw, 0)
	local world, parts, cfs = {}, {}, {}
	for _, n in order do
		local g, r = groups[n], cur[n] or { 0, 0, 0 }
		local dad = ArtNames.CHA[n]
		local up = dad and world[dad]
		local cf = (up and up * groups[dad].pivot:ToObjectSpace(g.pivot) or base * g.pivot) * CFrame.Angles(math.rad(r[1]), math.rad(r[2]), math.rad(r[3]))
		world[n] = cf
		for i, p in g.parts do
			table.insert(parts, p)
			table.insert(cfs, cf * g.offs[i])
		end
	end
	workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)

	-- báo đòn: mắt loé + tiếng, thêm vạch đất cho đòn lao
	if attack and now < attack.hitAt then
		local cfg = B.ATTACKS[attack.name]
		if not warned and attack.hitAt - now < 0.45 then
			warned = true
			local head = world.Dau or base
			Fx.play("BaoDon", (head * CFrame.new(0, 1.4, -1.4)).Position)
		end
		if cfg.shape == "lane" then
			lane = lane or Fx.clone("VachLao")
			if lane then
				lane.Size = Vector3.new(cfg.half * 2, lane.Size.Y, cfg.range)
				lane.CFrame = CFrame.new(V.pos + Vector3.new(0, 0.12, 0)) * CFrame.Angles(0, V.yaw, 0) * CFrame.new(0, 0, -cfg.range / 2)
			end
		end
	elseif lane then
		lane:Destroy()
		lane = nil
	end
	if ringAt then
		local cfg = B.ATTACKS.DamChan
		local r = (now - ringAt.t) * cfg.speed
		if r > cfg.range then
			clearMarks()
		else
			for i, p in rings do
				local a = i / #rings * math.pi * 2
				p.CFrame = CFrame.new(ringAt.at) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0.4, -math.max(1, r))
				p.Size = Vector3.new(math.max(0.5, r * 0.2), p.Size.Y, p.Size.Z)
			end
		end
	end
end

return V
