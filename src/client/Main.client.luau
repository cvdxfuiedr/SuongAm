-- Client: bấm nút -> chạy luật ngay tại máy cho mượt -> gửi server. Server trả kết quả thật.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local C = require(Shared.CombatConfig)
local L = require(Shared.CombatLogic)
local B = require(Shared.BossConfig)
local Theme = require(Shared.Theme)
local Lang = require(Shared.Lang)
local Net = require(script.Parent.Net)
local Fx = require(script.Parent.Fx)
local Boss = require(script.Parent.BossView)
local View = require(script.Parent.PlayerView)
local Hud = require(script.Parent.Hud)
local Controls = require(script.Parent.Controls)

local me = Players.LocalPlayer
local f = L.new(Net.now())
local buffer = nil -- { kind, till }
local held = {}
local locked = true
local dash = nil -- { dir, startAt, till, speed }
local heavyFor = nil

local function parts()
	local c = me.Character
	local r, h = c and c:FindFirstChild("HumanoidRootPart"), c and c:FindFirstChildOfClass("Humanoid")
	return r, h
end
-- tắt trạng thái ngã: lăn mạnh vào tường mà bị ngã là văng đi, mất điều khiển
local function steady(char: Model)
	local hum = char:WaitForChild("Humanoid", 10)
	if hum and hum:IsA("Humanoid") then
		hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
		hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
	end
end
me.CharacterAdded:Connect(steady)
if me.Character then
	task.spawn(steady, me.Character)
end

-- lực đẩy khi né / nhích tới: dùng LinearVelocity để đi đúng quãng đường ở mọi mức khung hình
local pusher: LinearVelocity? = nil
local function push(root: BasePart, v: Vector3?)
	if not pusher or pusher.Parent ~= root then
		local lv = Instance.new("LinearVelocity")
		lv.Name = "DayNguoi"
		lv.Attachment0 = root:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", root)
		lv.RelativeTo = Enum.ActuatorRelativeTo.World
		lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
		lv.PrimaryTangentAxis, lv.SecondaryTangentAxis = Vector3.xAxis, Vector3.zAxis
		lv.MaxForce, lv.Enabled, lv.Parent = root.AssemblyMass * 1200, false, root -- đủ để bật đi ngay, không đủ để húc văng khi vướng tường
		pusher = lv
	end
	local lv = pusher :: LinearVelocity
	if v then
		lv.PlaneVelocity = Vector2.new(v.X, v.Z)
	end
	lv.Enabled = v ~= nil
end

local function toBoss(root)
	local v = Boss.pos - root.Position
	return Vector3.new(v.X, 0, v.Z)
end
local function bossUp()
	return Boss.state ~= "none" and Boss.state ~= "dead"
end

local function try(kind: string): boolean
	local root, hum = parts()
	if not root or not hum then
		return false
	end
	local now = Net.now()
	local away = toBoss(root)
	if (kind == "light" or kind == "heavy") and Boss.state == "stagger" and not Boss.finished and away.Magnitude <= C.RANGE.finish then
		kind = "finish"
	end
	local act, why = L.start(f, kind, now)
	if not act then
		return why ~= "busy" and why ~= "stun"
	end
	Net.send("act", kind, now)
	View.hold(me, nil)
	View.play(me, act)
	if kind == "dodge" then
		local dir = hum.MoveDirection
		if dir.Magnitude < 0.1 then
			dir = -root.CFrame.LookVector
		end
		dir = Vector3.new(dir.X, 0, dir.Z).Unit
		dash = { dir = dir, startAt = now, till = now + 0.45, speed = C.DODGE.distance / 0.45 }
		Fx.play("NeBui", root.Position - Vector3.new(0, 2.5, 0))
	elseif act.move.damage and bossUp() and away.Magnitude < 15 then
		-- tự hướng về boss, nhích tới một chút nếu còn xa
		root.CFrame = CFrame.lookAt(root.Position, root.Position + away)
		if away.Magnitude > 6.5 then
			dash = { dir = away.Unit, startAt = now, till = act.hitAt, speed = math.min(18, (away.Magnitude - 6) / math.max(0.1, act.hitAt - now)) }
		end
	end
	return true
end

local function press(kind: string)
	if not try(kind) then
		buffer = { kind = kind, till = Net.now() + C.BUFFER }
	end
end

local function guard(down: boolean)
	local now = Net.now()
	if down then
		if L.guardDown(f, now) then
			View.stop(me)
			View.hold(me, "guard")
			Net.send("guard", true, now)
			return true
		end
		return false
	end
	if f.guard then
		L.guardUp(f, now)
		Net.send("guard", false, now)
	end
	View.hold(me, nil)
	return true
end

local function onDown(name: string)
	held[name] = Net.now()
	if name == "Danh" then
		press("light")
		heavyFor = Net.now() -- còn giữ khi đòn nhẹ xong thì nối đòn nặng
	elseif name == "Nang" then
		press("heavy")
	elseif name == "Ne" then
		press("dodge")
	elseif name == "Binh" then
		press("heal")
	elseif name == "Khoa" then
		locked = not locked
	end
end
local function onUp(name: string)
	held[name] = nil
	if name == "Danh" then
		heavyFor = nil
	elseif name == "Do" then
		guard(false)
	end
end
Controls.start(Hud.buttons, onDown, onUp)

local function again()
	Net.send("again")
end
if Net.dev then
	Hud.devPanel(Net.setLag, again)
end

local RESULT = { dodge = "R_dodge", parry = "R_parry", block = "R_block", guardbreak = "R_guardbreak" }
Net.onEvent(function(name, d)
	local root = parts()
	if name == "boss" then
		Boss.event(d)
		if d.type == "stagger" then
			Hud.banner(Lang.get("B_stagger"), 1.6, Theme.KET_LIEU)
		elseif d.type == "roar" then
			Hud.banner(Lang.get("B_roar"), 1.6, Theme.KET_LIEU)
		end
	elseif name == "fight" then
		Boss.reset(d.maxHp)
	elseif name == "me" then
		f.hp, f.flasks, f.dead = d.hp, d.flasks, d.dead
		if d.reset then
			f = L.new(Net.now())
			View.stop(me)
			View.hold(me, nil)
			buffer, dash = nil, nil
		elseif d.rejected then
			f.stamina = d.stamina
			if d.rejected == "guard" then
				f.guard = false
				View.hold(me, nil)
			else
				f.act = nil
				View.stop(me)
			end
		elseif d.result then
			f.stamina = d.stamina
			if root then
				local word = RESULT[d.result]
				if word then
					Fx.number(root.Position + Vector3.new(0, 4, 0), Lang.get(word), d.result == "parry" and Theme.KET_LIEU or Theme.CHU, d.result == "parry")
				end
				local hitFx = d.result == "parry" and "DoChuan" or d.result == "block" and "DoThuong" or nil
				if hitFx then
					Fx.play(hitFx, root.Position + root.CFrame.LookVector * 2)
				end
			end
			if d.result == "parry" then
				Fx.kick(0.4)
				Boss.freezeUntil = Net.now() + 0.08
			elseif d.result == "hit" or d.result == "guardbreak" or d.result == "dead" then
				f.act, f.guard, buffer, dash, f.stunUntil = nil, false, nil, nil, math.max(d.stunUntil, Net.now() + 0.1)
				View.stop(me)
				Fx.kick(0.7)
				if root then
					Fx.number(root.Position + Vector3.new(0, 3, 0), "-" .. d.dealt, Theme.MAU)
				end
				if d.result == "dead" then
					Hud.banner(Lang.get("B_dead"), 2.5, Theme.MAU)
				end
			end
		elseif d.healed and root then
			Fx.play("HoiMau", root.Position)
		end
	elseif name == "bossHit" then
		local at = Boss.pos + Vector3.new(0, 6, 0)
		Fx.number(at, tostring(d.dealt), d.kind == "finish" and Theme.KET_LIEU or nil, d.kind == "finish")
		local toward = root and (root.Position - Boss.pos) or Vector3.zero
		toward = toward.Magnitude > 0.1 and toward.Unit * 2.5 or Vector3.zero
		Fx.play(d.kind == "finish" and "KetLieu" or "TrungDon", at + toward - Vector3.new(0, 2, 0))
		if d.userId == me.UserId then
			Boss.freezeUntil = Net.now() + (d.kind == "light" and 0.03 or 0.07)
			Fx.kick(d.kind == "finish" and 0.9 or d.kind == "heavy" and 0.35 or 0.12)
		end
	elseif name == "act" then
		local p = Players:GetPlayerByUserId(d.userId)
		if p then
			local m = d.kind == "light" and C.LIGHT[d.step] or C[string.upper(d.kind)]
			View.play(p, { kind = d.kind, step = d.step, startAt = d.startAt, hitAt = d.startAt + (m.hit or 0), freeAt = d.startAt + m.free })
		end
	elseif name == "won" then
		Hud.banner(Lang.get("B_won"), 6, Theme.KET_LIEU)
	end
end)
Net.onBeat(Boss.beat)

-- người khác đang đỡ
local function watch(p: Player)
	if p ~= me then
		p:GetAttributeChangedSignal("Do"):Connect(function()
			View.hold(p, p:GetAttribute("Do") and "guard" or nil)
		end)
	end
end
Players.PlayerAdded:Connect(watch)
for _, p in Players:GetPlayers() do
	watch(p)
end

local function step(dt: number)
	local now = Net.now()
	L.settle(f, now)
	if buffer then
		if now > buffer.till or try(buffer.kind) then
			buffer = nil
		end
	end
	if held.Do and not f.guard and not f.dead then
		guard(true)
	end
	if heavyFor and held.Danh and now - heavyFor > 0.3 and not L.block(f, "heavy", now) then
		heavyFor = nil
		try("heavy")
	end
	local stunned = now < f.stunUntil
	if f.dead then
		View.hold(me, "dead")
	elseif stunned then
		View.hold(me, "stun")
	elseif not f.guard then
		View.hold(me, nil)
	end

	local root, hum = parts()
	if root and hum then
		local a = f.act
		local speed = C.WALK_SPEED
		if f.dead or stunned then
			speed = 0
		elseif a and now < a.freeAt then
			speed = a.kind == "heal" and C.HEAL_SPEED or 4
		elseif f.guard then
			speed = C.GUARD_SPEED
		end
		hum.WalkSpeed = speed
		local away = toBoss(root)
		local rolling = a and a.kind == "dodge" and now < a.freeAt
		local face = locked and bossUp() and not f.dead and not rolling
		hum.AutoRotate = not face and not f.dead and not stunned
		if face and away.Magnitude > 1 then
			local goal = CFrame.lookAt(root.Position, root.Position + away)
			root.CFrame = root.CFrame:Lerp(goal, 1 - math.exp(-16 * dt))
		elseif rolling and dash then
			root.CFrame = CFrame.lookAt(root.Position, root.Position + dash.dir)
		end
		if dash then
			if now >= dash.till then
				dash = nil
			end
		end
		if dash then
			push(root, dash.dir * dash.speed)
		elseif pusher and pusher.Enabled then
			push(root, nil)
			root.AssemblyLinearVelocity *= Vector3.new(0.3, 1, 0.3)
		end
		-- thân boss đẩy nhẹ ra (lúc né thì lách qua được)
		if bossUp() and not rolling and away.Magnitude < B.RADIUS + 0.6 and away.Magnitude > 0.05 then
			root.CFrame += -away.Unit * math.min(B.RADIUS + 0.6 - away.Magnitude, 24 * dt)
		end
	end
	Boss.step(now, dt)
	Hud.lock(locked and bossUp() and Boss.pos + Vector3.new(0, 7, 0) or nil)
	Hud.update(f, Boss)
end
RunService:BindToRenderStep("SuongAmLuat", Enum.RenderPriority.Character.Value - 1, step)

local ray = RaycastParams.new()
ray.FilterType = Enum.RaycastFilterType.Exclude
RunService:BindToRenderStep("SuongAmMay", Enum.RenderPriority.Camera.Value + 1, function(dt)
	local cam = workspace.CurrentCamera
	local root = parts()
	if root and locked and bossUp() then
		local away = toBoss(root)
		if away.Magnitude > 1 then
			local dir = away.Unit
			local side = dir:Cross(Vector3.yAxis)
			local focus = root.Position + Vector3.new(0, 2.5, 0)
			local want = -dir * 13 + side * 2.2 + Vector3.new(0, 4.5, 0)
			ray.FilterDescendantsInstances = { me.Character, workspace:FindFirstChild("Boss"), workspace:FindFirstChild("HieuUngTam") }
			local hit = workspace:Raycast(focus, want, ray)
			local at = hit and focus + want.Unit * math.max(3, hit.Distance - 0.8) or focus + want
			local goal = CFrame.lookAt(at, root.Position:Lerp(Boss.pos + Vector3.new(0, 4.5, 0), 0.55))
			cam.CFrame = cam.CFrame:Lerp(goal, 1 - math.exp(-10 * dt))
		end
	end
	if Fx.shake > 0.01 then
		local s = Fx.shake * Fx.shake * 0.6
		cam.CFrame *= CFrame.new((math.random() - 0.5) * s, (math.random() - 0.5) * s, 0)
		Fx.shake = math.max(0, Fx.shake - dt * 2.4)
	end
end)

if ReplicatedStorage:WaitForChild("Mang"):GetAttribute("AutoTest") then
	require(script.Parent.AutoTestClient).start({
		press = onDown, release = onUp, Net = Net, Boss = Boss, Hud = Hud, Controls = Controls, View = View, Fx = Fx,
		f = function() return f end,
		lock = function(v) locked = v end,
	})
end
