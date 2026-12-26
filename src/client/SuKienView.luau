-- Sự kiện trong ngày trên máy người chơi: dòng báo dưới đồng hồ, xe tang, tàn lửa rơi, dấu trên người bị săn.
-- Server gửi trạng thái (xem server/SuKien), xe tang ở đây tự chạy theo công thức chung nên không cần gửi mỗi nhịp.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local S = require(Shared.SuKienLogic)
local Lang = require(Shared.Lang)
local ArtNames = require(Shared.ArtNames)
local V = { state = nil, embers = 0 } -- state: trạng thái đang có (autotest đọc)
local ctx, line, arrow, mark
local cart = nil -- { model, wheels, y, goalY, lookAt }
local fires = {} -- [số] = { at, from, t, stone, ring, drop, orb }
local pool = {} -- [tên] = các khối đang rảnh
local folder = Instance.new("Folder")
folder.Name = "SuKienTam"
folder.Parent = workspace
local ray = RaycastParams.new()
ray.FilterType, ray.RespectCanCollide = Enum.RaycastFilterType.Include, true
local HIGH, FALL = 70, 0.55 -- tàn lửa rơi từ độ cao này, trong chừng này giây cuối
local FAR = 200 -- xa hơn thì khỏi vẽ

-- ===== đồ dùng lại =====
local function quiet(p: BasePart)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
end

-- hình trong art/SuKien.rbxm, thiếu thì khối trơn
local function clone(name: string): Model?
	local kit = ReplicatedStorage.DoHoa:FindFirstChild("SuKien")
	local src = kit and kit:FindFirstChild(name)
	if not src or not src:IsA("Model") then
		return nil
	end
	local m = src:Clone()
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			quiet(p)
		end
	end
	m.WorldPivot = CFrame.new() -- mẫu vẽ quanh gốc toạ độ, chân ở y = 0
	return m
end

local COLOR = { SaoRoi = Color3.fromRGB(255, 170, 84), DomLua = Color3.fromRGB(255, 190, 96), DomDa = Color3.fromRGB(150, 196, 232) }
local function take(name: string): Model
	local m = pool[name] and table.remove(pool[name])
	if not m then
		m = clone(name)
		if not m then
			m = Instance.new("Model")
			local p = Instance.new("Part")
			quiet(p)
			p.Name, p.Material, p.Color = "Khoi", Enum.Material.Neon, COLOR[name]
			p.Size = name == "SaoRoi" and Vector3.new(0.9, 9, 0.9) or Vector3.one * 1.1
			p.CFrame = name == "SaoRoi" and CFrame.new(0, 4.5, 0) or CFrame.new(0, 1.4, 0) * CFrame.Angles(math.rad(45), 0, math.rad(35))
			p.Parent = m
			if name ~= "SaoRoi" then -- cột sáng mảnh cho dễ thấy từ xa
				local b = Instance.new("Part")
				quiet(b)
				b.Name, b.Material, b.Color, b.Transparency = "CotSang", Enum.Material.Neon, COLOR[name], 0.7
				b.Size, b.CFrame, b.Parent = Vector3.new(0.25, 9, 0.25), CFrame.new(0, 5, 0), m
			end
			m.WorldPivot = CFrame.new()
		end
		m.Name = name
	end
	m.Parent = folder
	return m
end
local function give(m: Model)
	m.Parent = nil
	pool[m.Name] = pool[m.Name] or {}
	table.insert(pool[m.Name], m)
end

local function nameOf(id: number): string
	local p = Players:GetPlayerByUserId(id)
	return p == ctx.me and Lang.get("SK_BAN") or p and p.DisplayName or "?"
end

-- ===== tàn lửa =====
local function dropFire(id: number)
	local o = fires[id]
	if o then
		fires[id] = nil
		if o.ring then
			ctx.Fx.ringOff(o.ring)
		end
		if o.drop then
			give(o.drop)
		end
		if o.orb then
			give(o.orb)
		end
	end
end

local function addFire(row)
	local id = row[1]
	if not fires[id] then
		fires[id] = { at = Vector3.new(row[2], row[3], row[4]), from = row[5], t = row[6], stone = row[7] }
	end
end

local function stepFires(now: number, eye: Vector3)
	local n = 0
	for id, o in fires do
		n += 1
		local near = (o.at - eye).Magnitude < FAR
		if now < o.t then
			if near then
				o.ring = o.ring or ctx.Fx.ring(o.at, S.MUA.r)
				ctx.Fx.ringAt(o.ring, o.at, S.MUA.r, (now - o.from) / (o.t - o.from))
				local u = (o.t - now) / FALL
				if u < 1 then
					o.drop = o.drop or take("SaoRoi")
					o.drop:PivotTo(CFrame.new(o.at + Vector3.new(HIGH * 0.25 * u, HIGH * u, 0)) * CFrame.Angles(0, 0, math.rad(-14)))
				end
			end
		else
			if o.ring then
				ctx.Fx.ringOff(o.ring)
				o.ring = nil
				if now - o.t < 0.5 then
					ctx.Fx.play("LuaRoi", o.at + Vector3.new(0, 1, 0))
				end
			end
			if o.drop then
				give(o.drop)
				o.drop = nil
			end
			if now > o.t + S.MUA.keep then
				dropFire(id)
			elseif near then
				local fresh = o.orb == nil
				o.orb = o.orb or take(o.stone and "DomDa" or "DomLua")
				if fresh or (o.at - eye).Magnitude < 70 then -- gần thì xoay, nhấp nhô; xa thì đứng yên cho nhẹ
					o.orb:PivotTo(CFrame.new(o.at + Vector3.new(0, 0.3 + math.sin(now * 2.4 + id) * 0.25, 0)) * CFrame.Angles(0, now * 1.6 + id, 0))
				end
			elseif o.orb then
				give(o.orb)
				o.orb = nil
			end
		end
	end
	V.embers = n
end

-- ===== xe tang =====
local function dropCart(show: boolean)
	if cart then
		if show then
			ctx.Fx.play("TanBien", cart.model:GetPivot().Position + Vector3.new(0, 3, 0))
		end
		cart.model:Destroy()
		cart = nil
	end
end

local function buildCart()
	local m = clone("XeTang")
	if not m then
		m = Instance.new("Model")
		local p = Instance.new("Part")
		quiet(p)
		p.Size, p.CFrame, p.Color, p.Material, p.Parent = Vector3.new(5, 4, 10), CFrame.new(0, 3.4, 0), Color3.fromRGB(46, 40, 42), Enum.Material.WoodPlanks, m
		m.WorldPivot = CFrame.new()
	end
	local wheels = {}
	for _, w in m:GetChildren() do -- Model Banh...: khối Khop ở giữa trục, quay quanh trục X
		local hub = w:IsA("Model") and w.Name:sub(1, 4) == "Banh" and w:FindFirstChild(ArtNames.KHOP)
		if hub then
			w.WorldPivot = CFrame.new(hub.Position)
			table.insert(wheels, { m = w, at = hub.Position, r = math.max(0.5, hub.Position.Y) })
			hub:Destroy()
		end
	end
	local mid, far = nil, math.huge -- bảng tên gắn vào khối gần tâm xe nhất, không thì lệch hẳn sang một bên
	for _, p in m:GetDescendants() do
		local d = p:IsA("BasePart") and (p.Position * Vector3.new(1, 0, 1)).Magnitude or math.huge
		if d < far then
			mid, far = p, d
		end
	end
	local gui = Instance.new("BillboardGui")
	gui.Name, gui.AlwaysOnTop, gui.LightInfluence, gui.MaxDistance = "Ten", true, 0, 260
	gui.Size, gui.StudsOffsetWorldSpace, gui.Adornee, gui.Parent = UDim2.fromOffset(150, 22), Vector3.new(0, 11 - (mid and mid.Position.Y or 0), 0), mid, m
	ctx.Hud.say(ctx.Hud.text({ Size = UDim2.fromScale(1, 1), TextSize = 16, TextColor3 = ctx.Hud.rgb(ctx.Theme.KET_LIEU) }, gui), "SK_XE_TEN")
	m.Name = "XeTang"
	return { model = m, wheels = wheels, y = nil, lookAt = 0, yaw = nil }
end

-- chỗ xe đang đứng, tính theo giờ chung
function V.cartAt(now: number): (Vector3?, number, number)
	local s = V.state
	if not s or s.kind ~= "xetang" then
		return nil, 0, 0
	end
	local gone = s.gone + (s.moving and math.max(0, now - s.t) * s.speed or 0)
	local x, z = S.along(s.route, gone)
	return Vector3.new(s.x + x, cart and cart.y or s.y, s.z + z), S.heading(s.route, gone), gone
end

local function stepCart(now: number, dt: number, eye: Vector3)
	local at, yaw, gone = V.cartAt(now)
	if not at then
		dropCart(false)
		return
	end
	cart = cart or buildCart()
	if now >= cart.lookAt then
		cart.lookAt = now + 0.15
		local hit = workspace:Raycast(at + Vector3.new(0, 12, 0), Vector3.new(0, -40, 0), ray)
		cart.goalY = hit and hit.Position.Y or cart.goalY or at.Y
	end
	cart.y = cart.y and cart.y + (cart.goalY - cart.y) * (1 - math.exp(-8 * dt)) or cart.goalY
	at = Vector3.new(at.X, cart.y, at.Z)
	local near = (at - eye).Magnitude < FAR
	cart.model.Parent = near and folder or nil
	if near then
		-- lắc nhẹ theo đường xóc
		local rock = V.state.moving and math.sin(gone * 1.3) * 1.2 or 0
		local base = CFrame.new(at) * CFrame.Angles(0, yaw, math.rad(rock))
		cart.model:PivotTo(base)
		for _, w in cart.wheels do
			w.m:PivotTo(base * CFrame.new(w.at) * CFrame.Angles(-gone / w.r, 0, 0))
		end
	end
end

-- ===== người bị săn =====
local function markOn(id: number?)
	local p = id and Players:GetPlayerByUserId(id)
	local head = p and p.Character and p.Character:FindFirstChild("Head")
	mark.Adornee = head
	mark.Enabled = head ~= nil and p ~= ctx.me -- trên đầu mình thì chỉ tổ vướng mắt
end

-- ===== dòng báo =====
local function show(now: number)
	local s = V.state
	local text, hot = "", false
	if s and s.kind == "xetang" then
		text = Lang.get("SK_XE", s.left)
	elseif s and s.kind == "tanlua" then
		if now < s.from then
			text = Lang.get("SK_LUA_CHO", math.ceil(s.from - now))
		else
			text = now < s.till and Lang.get("SK_LUA", math.ceil(s.till - now)) or Lang.get("SK_LUA_HET")
		end
		hot = now < s.till
	elseif s and s.kind == "kesan" then
		hot = s.userId == ctx.me.UserId
		if s.stage == "bao" then
			text = Lang.get("SK_SAN_CHO", nameOf(s.userId), math.max(0, math.ceil(s.from - now)))
		else
			text = Lang.get("SK_SAN", nameOf(s.userId), math.max(0, math.ceil(s.till - now)))
		end
	end
	if line.Text ~= text then
		line.Text = text
		line.TextColor3 = ctx.Hud.rgb(hot and ctx.Theme.MAU_CHU or ctx.Theme.KET_LIEU)
	end
	line.Visible = text ~= ""
end

local on = {}
function on.tt(s)
	local old = V.state
	V.state = s
	if old and old.kind == "xetang" and not s then
		dropCart(true)
	end
	if not s or s.kind ~= "tanlua" then
		for id in fires do
			dropFire(id)
		end
	else
		for _, row in s.live do
			addFire(row)
		end
	end
	markOn(s and s.kind == "kesan" and s.userId or nil)
end
function on.lua(row)
	addFire(row)
end
function on.nhat(id, userId)
	local o = fires[id]
	if o then
		ctx.Fx.play(o.stone and "DoChuan" or "DoThuong", o.at + Vector3.new(0, 2, 0), "NhatDo")
		dropFire(id)
	end
	V.taken = userId
end
function on.bao(key, userId)
	local mine = userId ~= nil and userId == ctx.me.UserId
	local text = mine and Lang.get("B_SK_SAN_MINH") or userId and Lang.get(key, nameOf(userId)) or Lang.get(key)
	ctx.Hud.banner(text, userId and 4 or 3.5, mine and ctx.Theme.GUC or ctx.Theme.KET_LIEU)
	local root = ctx.root()
	if userId and root then
		ctx.Fx.play("HienRa", root.Position + Vector3.new(0, 6, 0))
	end
end

function V.step(now: number, dt: number)
	if not ctx then
		return
	end
	local s = V.state
	if not s and not line.Visible and not cart and next(fires) == nil then
		if arrow.Visible then
			arrow.Visible = false
		end
		return
	end
	local cam = workspace.CurrentCamera
	local eye = cam and cam.CFrame.Position or Vector3.zero
	if not V.demoing then
		show(now)
	end
	stepFires(now, eye)
	stepCart(now, dt, eye)
	-- mũi tên ở mép màn: xe tang, hoặc đồng đội đang bị săn, khi nằm ngoài khung nhìn
	local goal: Vector3? = nil
	if s and s.kind == "xetang" then
		goal = (V.cartAt(now))
	elseif s and s.kind == "kesan" and s.userId ~= ctx.me.UserId then
		local p = Players:GetPlayerByUserId(s.userId)
		if not mark.Adornee or not mark.Adornee:IsDescendantOf(workspace) then
			markOn(s.userId)
		end
		goal = p and p.Character and p.Character:GetPivot().Position
	end
	local turn = nil
	if goal and cam then
		local _, seen = cam:WorldToViewportPoint(goal + Vector3.new(0, 3, 0))
		local to = (goal - eye) * Vector3.new(1, 0, 1)
		if not seen and to.Magnitude > 1 then
			local right = cam.CFrame.RightVector
			turn = math.atan2(to:Dot(right), to:Dot(Vector3.yAxis:Cross(right)))
		end
	end
	ctx.Hud.point(arrow, turn, now)
end

-- autotest: hiện dòng dài nhất để đo tràn chữ
function V.demo(show_: boolean)
	V.demoing = show_
	line.Text = show_ and Lang.get("SK_SAN", "NguoiChoiTenRatDai20", 60) or ""
	line.Visible = show_
end

function V.start(theCtx)
	if ctx then
		return
	end
	ctx = theCtx
	local solid = {}
	local map = workspace:FindFirstChild("BanDo")
	for _, x in { map or false, workspace:FindFirstChild("SanDau") or false } do
		if x then
			table.insert(solid, x)
		end
	end
	ray.FilterDescendantsInstances = solid
	local Hud, Theme = ctx.Hud, ctx.Theme
	line = Hud.text({ Name = "SuKien", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 52), Size = UDim2.new(0.42, 0, 0, 22), TextScaled = true, Text = "", Visible = false }, Hud.root)
	Hud.new("UITextSizeConstraint", { MaxTextSize = 17, MinTextSize = 9 }, line)
	arrow = Hud.arrow("MuiTenSuKien", Theme.DIEM_TRU, 4)
	mark = Hud.new("BillboardGui", { Name = "BiSan", AlwaysOnTop = true, LightInfluence = 0, Size = UDim2.fromOffset(110, 40), StudsOffsetWorldSpace = Vector3.new(0, 3.4, 0), Enabled = false, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, Hud.gui)
	Hud.say(Hud.text({ Size = UDim2.new(1, 0, 0, 20), TextSize = 15, TextColor3 = Hud.rgb(Theme.GUC) }, mark), "SK_MOI")
	Hud.nhon(Hud.new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1 }, mark), 18, "DauBiSan", 180)
	local tin = ctx.Net.channel(S.TIN)
	tin.on(function(name, ...)
		local fn = on[name]
		if fn then
			fn(...)
		end
	end)
	tin.send("san sang")
end

return V
