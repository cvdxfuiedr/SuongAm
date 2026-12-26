-- Các kiểu đi lại của map lớn phía client: cột gió hất lên rồi lượn, bám dây gió sang vùng khác, trèo gờ, rơi vực.
-- Bay ngay tại máy cho mượt, server cấp phép riêng (server/DiChuyenMap). Số liệu ở DiChuyenLogic (GIO, DAY, TREO).
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local M = require(Shared.DiChuyenLogic)
local B = require(Shared.BoCucLogic)

local Di = {}
Di.kind = nil :: string? -- "gio" | "day" | "treo" | nil: đang đi kiểu nào

local ctx, net
local winds, ropes = {}, {}
local go: any = nil
local standAt, standOn = 0, nil -- đứng dưới khung dây từ lúc nào
local coolTill = 0
local floorY: number? = nil -- mặt đất lần cuối còn đứng
local BUSY = { "Climbing", "Swimming", "Seated", "Dead" }

local solid = RaycastParams.new()
solid.FilterType = Enum.RaycastFilterType.Include
solid.RespectCanCollide = true

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

function Di.start(c)
	ctx = c
	net = ctx.Net.channel("DiChuyen")
	net.on(function(what)
		if what == "vuc" then
			go, Di.kind = nil, nil
			ctx.Hud.banner(ctx.Lang.get("B_VUC"), 2, ctx.Theme.MAU_CHU)
		end
	end)
	task.spawn(function()
		local map = workspace:WaitForChild("BanDo")
		while not map:GetAttribute("Tam") do
			map:GetAttributeChangedSignal("Tam"):Wait()
		end
		local mid = map:GetAttribute("Tam") -- mốc xa thì máy mình không có, nên tính chỗ từ bố cục
		for _, w in B.COT_GIO do
			table.insert(winds, mid + Vector3.new(w[1], 0, w[2]))
		end
		for i, d in B.DAY_GIO do
			ropes[i] = { a = mid + Vector3.new(d[1][1], 0, d[1][2]), b = mid + Vector3.new(d[2][1], 0, d[2][2]) }
		end
		solid.FilterDescendantsInstances = { workspace.BanDo, workspace:WaitForChild("SanDau", 10) }
	end)
end

-- gờ trước mặt trèo được: trả về chỗ đứng trên gờ
local function ledge(root: BasePart, dir: Vector3, feet: number): Vector3?
	local T = M.TREO
	local hit
	for _, up in { -1.5, 0.5, 2 } do -- dò 3 độ cao: gờ thấp thì chỉ chân chạm
		hit = workspace:Raycast(root.Position + Vector3.new(0, up, 0), dir * T.reach, solid)
		if hit then
			break
		end
	end
	if not hit or math.abs(hit.Normal.Y) > 0.35 or hit.Normal:Dot(dir) > -0.35 then
		return nil
	end
	local over = flat(hit.Position) - flat(hit.Normal).Unit * 1.4
	local from = (floorY or feet) + T.high + 0.4
	local top = workspace:Raycast(Vector3.new(over.X, from, over.Z), Vector3.new(0, -(T.high + 0.4 - T.low), 0), solid)
	if not top or top.Normal.Y < 0.7 or top.Position.Y - feet < 1 then
		return nil
	end
	-- phía trên đầu mình và trên gờ phải trống
	local head = root.Position + Vector3.new(0, 1.5, 0)
	local high = top.Position.Y + 5 - head.Y
	if high > 0 and workspace:Raycast(head, Vector3.new(0, high, 0), solid) or workspace:Raycast(top.Position + Vector3.new(0, 0.3, 0), Vector3.new(0, 4.8, 0), solid) then
		return nil
	end
	return top.Position
end

local function finish(now: number)
	go, Di.kind = nil, nil
	coolTill = now + 0.4
end

-- Main.client gọi mỗi khung, sau khi tính WalkSpeed. free = không bận đòn, choáng, gục. Trả về true khi đang bay: khỏi xoay người theo mục tiêu
function Di.step(now: number, dt: number, root: BasePart, hum: Humanoid, free: boolean): boolean
	local state = hum:GetState()
	local rest = hum.HipHeight + root.Size.Y / 2
	local pos = root.Position
	local feet = pos.Y - rest
	local onGround = hum.FloorMaterial ~= Enum.Material.Air
	if onGround and (not go or go.kind ~= "treo") then
		floorY = feet
	end
	if go and hum.Health <= 0 or go and go.root ~= root then
		finish(now)
	end

	if go and go.kind == "gio" then
		local t = now - go.at
		if t > 0.5 and onGround or t > M.GIO.most or not free then
			finish(now)
			return false
		end
		local v = root.AssemblyLinearVelocity
		local want = hum.MoveDirection * M.GIO.speed
		local h = flat(v):Lerp(want, 1 - math.exp(-4 * dt))
		root.AssemblyLinearVelocity = Vector3.new(h.X, t < M.GIO.rise and M.GIO.up or math.clamp(v.Y, -M.GIO.fall, 10), h.Z)
		return true
	elseif go and go.kind == "day" then
		local x, y, z, done = M.ride(go.a, go.b, now - go.at)
		if done or not free then
			root.AssemblyLinearVelocity = go.dir * 20
			finish(now)
			coolTill = now + 2.5 -- khỏi bám ngược lại ngay
			return false
		end
		root.CFrame = CFrame.lookAlong(Vector3.new(x, go.y + y, z), go.dir)
		root.AssemblyLinearVelocity = go.dir * M.DAY.speed
		return true
	elseif go and go.kind == "treo" then
		local k = math.clamp((now - go.at) / M.TREO.secs, 0, 1)
		if k >= 1 or not free then
			root.AssemblyLinearVelocity = Vector3.zero
			finish(now)
			return false
		end
		local up, fwd = math.min(1, k / 0.65), math.max(0, (k - 0.55) / 0.45) -- lên trước, tới sau
		local x, z = go.from.X + (go.to.X - go.from.X) * fwd, go.from.Z + (go.to.Z - go.from.Z) * fwd
		root.CFrame = CFrame.lookAlong(Vector3.new(x, go.from.Y + (go.to.Y + rest + 0.2 - go.from.Y) * up, z), go.dir)
		root.AssemblyLinearVelocity = Vector3.zero
		return true
	end

	if not free or now < coolTill or table.find(BUSY, state.Name) then
		standOn = nil
		return false
	end
	-- cột gió
	for _, w in winds do
		if flat(pos - w).Magnitude < M.GIO.r and math.abs(feet - w.Y) < 5 then
			go, Di.kind = { kind = "gio", at = now, root = root }, "gio"
			hum:ChangeState(Enum.HumanoidStateType.Freefall)
			ctx.Fx.play("NeBui", w)
			return true
		end
	end
	-- dây gió: đứng dưới khung một lát thì bám
	local under
	for i, r in ropes do
		for side, at in r do
			if flat(pos - at).Magnitude < M.DAY.r and math.abs(feet - at.Y) < 6 then
				under = i .. side
				if standOn ~= under then
					standOn, standAt = under, now
				elseif now - standAt > M.DAY.hold and r.a and r.b then
					local to = side == "a" and r.b or r.a
					go = { kind = "day", at = now, root = root, a = { x = at.X, z = at.Z }, b = { x = to.X, z = to.Z }, y = at.Y, dir = flat(to - at).Unit }
					Di.kind, standOn = "day", nil
					net.send("day", i, side)
					ctx.Fx.play("NeBui", at)
					return true
				end
			end
		end
	end
	if not under then
		standOn = nil
	end
	-- trèo gờ: đang ở trên không mà đẩy vào tường
	if not onGround and hum.MoveDirection.Magnitude > 0.3 and (state == Enum.HumanoidStateType.Jumping or state == Enum.HumanoidStateType.Freefall) then
		local dir = flat(hum.MoveDirection).Unit
		local to = ledge(root, dir, feet)
		if to then
			go = { kind = "treo", at = now, root = root, from = pos, to = to, dir = dir }
			Di.kind = "treo"
			net.send("treo", to)
			return true
		end
	end
	return false
end

return Di
