-- Sương phía client: tường sương, viền màn hình, mũi tên, đồng hồ, bản đồ nhỏ, chuông báo.
-- Server chỉ gửi kế hoạch + giờ bắt đầu, mọi thứ ở đây tự tính theo giờ chung.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")
local Logic = require(game:GetService("ReplicatedStorage").Shared.FogLogic)
local Touch = require(game:GetService("ReplicatedStorage").Shared.TouchLayout)
local SuKienView = require(script.Parent.SuKienView)

local V = {}

-- màu riêng của phần sương (RGB)
local COLD = { 158, 186, 204 } -- mép sương, vòng hiện tại
local DEEP = { 34, 52, 66 } -- viền màn hình
local GROUND = { 30, 33, 40 } -- vùng sáng trên bản đồ nhỏ
local OUTSIDE = { 74, 92, 108 } -- vùng sương trên bản đồ nhỏ

local WALL_H = 70 -- tường sương cao bao nhiêu
local MAP_SIZE, MAP_GAP, MAP_BIG = 100, 8, 460
local SLOW = 1 / 15 -- việc không cần chạy mỗi khung
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"

local ctx, ui
local plan, startAt = nil, 0
local shown = false
local lastKey: string? = nil
local soaked, haze = 0, 0 -- số giây đứng trong sương, độ đậm hiệu ứng 0..1
local slowAt, marksAt = 0, 0
local zoomed = false
local ringKey = nil

local function rgb(t): Color3
	return Color3.fromRGB(t[1], t[2], t[3])
end

---------------------------------------------------------------- tường sương
-- Số tấm cố định xếp quanh vòng, mỗi tấm trượt thẳng vào tâm khi vòng thu.
local wall = nil -- { folder, parts, beams, rots, cfs, chord, baseW }

local function seq(...): NumberSequence
	local keys = {}
	for i, k in { ... } do
		keys[i] = NumberSequenceKeypoint.new(k[1], k[2])
	end
	return NumberSequence.new(keys)
end

-- mẫu mặc định khi art/HieuUng.rbxm chưa có TuongSuong: vạch sáng dưới đất + 2 lớp khói bốc lên
local function defaultPanel(): BasePart
	local p = Instance.new("Part")
	p.Name, p.Size = "TuongSuong", Vector3.new(10, 0.6, 0.8)
	p.Material, p.Color, p.Transparency = Enum.Material.Neon, rgb(COLD), 0.45
	for i, o in {
		{ out = 5, width = 19, top = WALL_H * 0.6, loops = 1.2, low = 0.1, mid = 0.45 },
		{ out = 14, width = 25, top = WALL_H, loops = 1.7, low = 0.2, mid = 0.35 },
	} do
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Name, b.Name = "Chan" .. i, "Dinh" .. i
		a.Position, b.Position = Vector3.new(0, -3, o.out), Vector3.new(0, o.top, o.out)
		a.Parent, b.Parent = p, p
		local beam = Instance.new("Beam")
		beam.Name = "Khoi" .. i
		beam.Attachment0, beam.Attachment1 = a, b
		beam.Texture, beam.TextureMode, beam.TextureLength = SMOKE, Enum.TextureMode.Stretch, o.loops
		beam.Width0, beam.Width1, beam.Segments, beam.FaceCamera = o.width, o.width * 1.15, 6, true
		beam.LightInfluence, beam.LightEmission = 0, 0.1
		beam.Color = ColorSequence.new(rgb({ 164, 190, 206 }), rgb({ 92, 110, 130 }))
		beam.Transparency = seq({ 0, o.low }, { 0.35, o.mid * 0.7 }, { 0.65, 0.35 + o.mid }, { 1, 1 })
		beam.Parent = p
	end
	return p
end

local function buildWall()
	local n = ctx.Hud.touch and 32 or 44
	local base = ctx.Fx.template("TuongSuong")
	local own = not (base and base:IsA("BasePart"))
	local src: BasePart = own and defaultPanel() or base
	local folder = Instance.new("Folder")
	folder.Name = "TuongSuong"
	wall = { folder = folder, parts = {}, beams = {}, rots = {}, dirs = {}, cfs = {}, chord = 0, src = src.Size, half = math.tan(math.pi / n) }
	for i = 1, n do
		local a = (i - 1) / n * math.pi * 2
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local p = src:Clone()
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		local list = {}
		for _, d in p:GetDescendants() do
			if d:IsA("Beam") then
				table.insert(list, { beam = d, w0 = d.Width0, w1 = d.Width1, hide = 0 })
				if own then -- lệch nhịp nhau cho khỏi thấy lặp
					d.TextureSpeed = 0.035 + (i * 7 % 5) * 0.012
				end
			end
		end
		wall.parts[i], wall.beams[i], wall.dirs[i] = p, list, dir
		wall.rots[i] = CFrame.lookAt(Vector3.zero, -dir) -- mặt trước quay vào vùng sáng
		wall.cfs[i] = CFrame.identity
		p.Parent = folder
	end
	if own then
		src:Destroy()
	end
end

local function setWall(st)
	local chord = 2 * st.r * wall.half
	if math.abs(chord - wall.chord) > wall.chord * 0.03 then
		wall.chord = chord
		local k = chord / math.max(0.1, wall.src.X)
		for i, p in wall.parts do
			p.Size = Vector3.new(chord * 1.04, wall.src.Y, wall.src.Z)
			for _, b in wall.beams[i] do
				b.beam.Width0, b.beam.Width1 = b.w0 * k, b.w1 * k
			end
		end
	end
	local mid = Vector3.new(st.x, wall.src.Y / 2, st.z)
	for i, dir in wall.dirs do
		wall.cfs[i] = wall.rots[i] + (mid + dir * st.r)
	end
	workspace:BulkMoveTo(wall.parts, wall.cfs, Enum.BulkMoveMode.FireCFrameChanged)
end

-- tấm nào sát máy quay thì làm mờ, đứng gần mép không bị khói che mắt
local function fadeWall(cam: Vector3)
	local slack = wall.chord / 2
	for i, cf in wall.cfs do
		local dx, dz = cf.X - cam.X, cf.Z - cam.Z
		local hide = 1 - math.clamp((math.sqrt(dx * dx + dz * dz) - slack - 6) / 22, 0, 1)
		for _, b in wall.beams[i] do
			if math.abs(b.hide - hide) > 0.04 or (b.hide ~= hide and (hide == 0 or hide == 1)) then
				b.hide = hide
				b.beam.LocalTransparencyModifier = hide
			end
		end
	end
end

-- 1 khối phun khói duy nhất: bám mép sương gần người chơi, hoặc quanh người khi đứng trong sương
local wisp, wispEmitter
local function buildWisp()
	wisp = Instance.new("Part")
	wisp.Name, wisp.Transparency, wisp.Size = "HoiSuong", 1, Vector3.new(60, 12, 8)
	wisp.Anchored, wisp.CanCollide, wisp.CanQuery, wisp.CanTouch, wisp.CastShadow = true, false, false, false, false
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.Rate, e.Lifetime = SMOKE, ctx.Hud.touch and 7 or 14, NumberRange.new(3, 5)
	e.Size = seq({ 0, 7 }, { 1, 15 })
	e.Transparency = seq({ 0, 1 }, { 0.3, 0.72 }, { 0.7, 0.78 }, { 1, 1 })
	e.Speed, e.SpreadAngle = NumberRange.new(0.6, 2.4), Vector2.new(180, 180)
	e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-14, 14)
	e.Color, e.LightInfluence = ColorSequence.new(rgb({ 140, 164, 180 })), 0
	e.Enabled = false
	e.Parent = wisp
	wispEmitter = e
	wisp.Parent = wall.folder
end

local function moveWisp(st, pos: Vector3?)
	local d = pos and Logic.outside(st, pos.X, pos.Z)
	local on = d ~= nil and d > -90
	if wispEmitter.Enabled ~= on then
		wispEmitter.Enabled = on
	end
	if not on then
		return
	end
	if d > 12 then
		wisp.CFrame = CFrame.new(pos.X, pos.Y + 4, pos.Z)
		return
	end
	local dir = Vector3.new(pos.X - st.x, 0, pos.Z - st.z)
	dir = dir.Magnitude > 0.1 and dir.Unit or Vector3.xAxis
	wisp.CFrame = CFrame.lookAt(Vector3.zero, -dir) + Vector3.new(st.x, 6, st.z) + dir * (st.r + 6)
end

---------------------------------------------------------------- sương dày + đổi màu khi đứng trong sương
local tint: ColorCorrectionEffect? = nil
local air = nil -- { it, own, density, haze, color, decay }: số cũ để trả lại

local function restoreAir()
	if air then
		if air.own then
			air.it:Destroy()
		elseif air.it.Parent then
			air.it.Density, air.it.Haze, air.it.Color, air.it.Decay = air.density, air.haze, air.color, air.decay
		end
		air = nil
	end
	if tint then
		tint.Enabled = false
	end
end

local function setHaze(k: number)
	if k <= 0.005 then
		restoreAir()
		return
	end
	if air and not air.it.Parent then
		air = nil
	end
	if not air then
		local it = Lighting:FindFirstChildOfClass("Atmosphere")
		local own = it == nil
		if not it then
			it = Instance.new("Atmosphere")
			it.Name, it.Density, it.Haze = "SuongKhongKhi", 0, 0
			it.Parent = Lighting
		end
		air = { it = it, own = own, density = it.Density, haze = it.Haze, color = it.Color, decay = it.Decay }
	end
	air.it.Density = air.density + math.max(0, 0.6 - air.density) * k
	air.it.Haze = air.haze + math.max(0, 5 - air.haze) * k
	air.it.Color = air.color:Lerp(rgb({ 108, 128, 144 }), k)
	air.it.Decay = air.decay:Lerp(rgb({ 42, 56, 68 }), k)
	if not tint then
		tint = Instance.new("ColorCorrectionEffect")
		tint.Name = "SuongMau"
		tint.Parent = Lighting
	end
	tint.Enabled = true
	tint.TintColor = Color3.new(1, 1, 1):Lerp(rgb({ 160, 194, 214 }), k)
	tint.Saturation, tint.Brightness = -0.4 * k, -0.05 * k
end

---------------------------------------------------------------- chuông
local bells, bellOnce, bellTurn = nil, false, 0

local function loadBells()
	bells = {}
	local base = ctx.Fx.template("ChuongBao")
	if base then
		local list = base:GetDescendants()
		table.insert(list, base)
		for _, s in list do
			if s:IsA("Sound") then
				table.insert(bells, s:Clone())
			end
		end
	end
	bellOnce = #bells > 0
	if not bellOnce then
		-- tiếng "ting" có sẵn, hạ thật trầm thành chuông: 1 tiếng gõ, 1 tiếng ngân lệch nhẹ, 1 tiếng nền
		for _, o in { { 0.32, 1.2 }, { 0.235, 1 }, { 0.16, 0.9 } } do
			local s = Instance.new("Sound")
			s.SoundId, s.PlaybackSpeed, s.Volume = "rbxasset://sounds/volume_slider.ogg", o[1], o[2]
			table.insert(bells, s)
		end
	end
	for _, s in bells do
		s.Name, s.Looped = "ChuongBao", false
		s.Parent = SoundService
	end
end

local function toll(times: number)
	bellTurn += 1
	local turn = bellTurn
	for i = 0, (bellOnce and 1 or times) - 1 do
		task.delay(i * 2.4, function()
			if turn == bellTurn and shown then
				for _, s in bells do
					s.TimePosition = 0
					s:Play()
				end
			end
		end)
	end
end

---------------------------------------------------------------- giao diện
-- mũi tên hình chữ V ngược bằng 2 thanh, khỏi cần ảnh
local function chevron(parent, size: number, thick: number, color)
	local Hud = ctx.Hud
	local f = Hud.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1 }, parent)
	local bars = {}
	for i, side in { -1, 1 } do
		local b = Hud.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5 + side * 0.22, 0.5), Size = UDim2.fromOffset(size * 0.72, thick),
			Rotation = side * 48, BackgroundColor3 = rgb(color), BorderSizePixel = 0,
		}, f)
		Hud.new("UICorner", { CornerRadius = UDim.new(1, 0) }, b)
		Hud.new("UIStroke", { Color = rgb(ctx.Theme.NEN), Transparency = 0.35 }, b)
		bars[i] = b
	end
	return f, bars
end

local function circle(parent, z: number, color, stroke: number)
	local Hud = ctx.Hud
	local f = Hud.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = rgb(GROUND), BorderSizePixel = 0, ZIndex = z }, parent)
	Hud.new("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
	Hud.new("UIStroke", { Color = rgb(color), Thickness = stroke }, f)
	return f
end

local function dot(color, size: number, z: number, square: boolean?)
	local Hud = ctx.Hud
	local f = Hud.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(size, size), BackgroundColor3 = rgb(color), BorderSizePixel = 0, ZIndex = z }, ui.map)
	if not square then
		Hud.new("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
	end
	return f
end

local function layoutMap()
	local m = ui.map
	if zoomed then
		local s = ctx.Hud.root.AbsoluteSize
		local side = math.clamp(math.min(s.X, s.Y) - MAP_GAP * 2, MAP_SIZE, MAP_BIG)
		m.AnchorPoint, m.Position, m.Size, m.ZIndex = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(side, side), 30
	else
		local side = Touch.mapSide(ctx.Hud.root.AbsoluteSize.Y)
		m.AnchorPoint, m.Position, m.Size, m.ZIndex = Vector2.new(1, 0), UDim2.new(1, -MAP_GAP, 0, MAP_GAP), UDim2.fromOffset(side, side), 5
	end
	ui.legend.Visible = zoomed
end

function V.toggleMap()
	if ui and shown then
		zoomed = not zoomed
		layoutMap()
	end
end

local CART = { 190, 140, 255 }
local SPOT = { ham = { 134, 224, 186 }, lo = { 255, 142, 74 } } -- hầm mộ, lò rèn: ô vuông xoay chéo

local function buildUi()
	local Hud, Theme = ctx.Hud, ctx.Theme
	local root = Hud.root
	ui = { mates = {}, marks = {}, spots = {} }
	ui.box = Hud.new("Frame", { Name = "Suong", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, root)

	-- viền màn hình, tràn ra ngoài 60 px để phủ cả thanh trên
	local edge = Hud.new("Frame", { Name = "VienSuong", Position = UDim2.fromOffset(-60, -60), Size = UDim2.new(1, 120, 1, 120), BackgroundTransparency = 1, Visible = false, ZIndex = -10 }, root)
	ui.edge, ui.edges = edge, {}
	for i, e in {
		{ UDim2.fromScale(0, 0), UDim2.new(0.2, 60, 1, 0), 0 },
		{ UDim2.new(0.8, -60, 0, 0), UDim2.new(0.2, 60, 1, 0), 180 },
		{ UDim2.fromScale(0, 0), UDim2.new(1, 0, 0.2, 60), 90 },
		{ UDim2.new(0, 0, 0.8, -60), UDim2.new(1, 0, 0.2, 60), 270 },
	} do
		local f = Hud.new("Frame", { Position = e[1], Size = e[2], BackgroundColor3 = rgb(DEEP), BackgroundTransparency = 1, BorderSizePixel = 0 }, edge)
		Hud.new("UIGradient", { Rotation = e[3], Transparency = seq({ 0, 0 }, { 0.35, 0.25 }, { 0.7, 0.75 }, { 1, 1 }) }, f)
		ui.edges[i] = f
	end

	-- đồng hồ
	local clock = Hud.new("Frame", { Name = "DongHo", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 6), Size = UDim2.new(0.42, 0, 0, 44), BackgroundTransparency = 1 }, ui.box)
	ui.stage = Hud.text({ Size = UDim2.new(1, 0, 0, 18), Text = "", TextScaled = true }, clock)
	Hud.new("UITextSizeConstraint", { MaxTextSize = 15, MinTextSize = 9 }, ui.stage)
	ui.time = Hud.text({ Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 26), Text = "", TextSize = 24 }, clock)

	-- mũi tên quanh nhân vật
	ui.arrow, ui.arrowBars = chevron(ui.box, 34, 8, Theme.CHU)
	ui.arrow.Visible = false
	ui.dist = Hud.text({ AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(70, 20), Text = "", TextSize = 16, TextStrokeTransparency = 0.3, Visible = false }, ui.box)

	ui.warn = Hud.say(Hud.text({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.86), Size = UDim2.new(0.4, 0, 0, 34), TextScaled = true, TextColor3 = rgb(COLD), TextStrokeTransparency = 0.3, Visible = false }, ui.box), "FOG_HURT")
	Hud.new("UITextSizeConstraint", { MaxTextSize = 18, MinTextSize = 10 }, ui.warn)

	-- bản đồ nhỏ: nền là sương, hình tròn đặc là vùng sáng
	ui.map = Hud.new("TextButton", { Name = "BanDoNho", Text = "", AutoButtonColor = false, BackgroundColor3 = rgb(OUTSIDE), BackgroundTransparency = 0.15, BorderSizePixel = 0, ClipsDescendants = true }, ui.box)
	Hud.new("UIStroke", { Color = rgb(Theme.VIEN), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, ui.map)
	ui.now = circle(ui.map, 1, COLD, 2)
	ui.now.BackgroundTransparency = 0.1
	ui.nextRing = circle(ui.map, 2, Theme.KET_LIEU, 2)
	ui.nextRing.BackgroundTransparency = 1
	ui.me = chevron(ui.map, 13, 4, Theme.CHU)
	ui.me.ZIndex = 6

	ui.legend = Hud.new("Frame", { Position = UDim2.new(1, -104, 0, 6), Size = UDim2.fromOffset(98, 78), BackgroundColor3 = rgb(Theme.NEN), BackgroundTransparency = 0.35, BorderSizePixel = 0, Visible = false, ZIndex = 8 }, ui.map)
	for i, row in { { "FOG_MAP_BELL", Theme.DIEM_TRU }, { "FOG_MAP_CHAPEL", Theme.CHU }, { "DD_BD_HAM", SPOT.ham }, { "DD_BD_LO", SPOT.lo }, { "FOG_MAP_CLOSE" } } do
		local y = (i - 1) * 15 + 1
		if row[2] then
			Hud.new("Frame", { Position = UDim2.fromOffset(6, y + 4), Size = UDim2.fromOffset(8, 8), Rotation = row[1]:match("^DD_") and 45 or 0, BackgroundColor3 = rgb(row[2]), BorderSizePixel = 0 }, ui.legend)
		end
		Hud.say(Hud.text({ Position = UDim2.fromOffset(row[2] and 19 or 6, y), Size = UDim2.fromOffset(row[2] and 78 or 90, 15), TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left }, ui.legend), row[1])
	end
	-- sự kiện trong ngày: ô tím là xe tang, vòng đỏ quanh chấm của người đang bị săn. Dòng chú thích thứ 6 chỉ hiện lúc đang có
	ui.cart = dot(CART, 10, 5, true)
	ui.cart.Name = "DauXeTang"
	Hud.new("UIStroke", { Color = rgb(Theme.CHU), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, ui.cart)
	ui.prey = dot(Theme.GUC, 17, 4)
	ui.prey.Name, ui.prey.BackgroundTransparency = "DauBiSan", 1
	Hud.new("UIStroke", { Color = rgb(Theme.GUC), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, ui.prey)
	ui.eventKey = Hud.new("Frame", { Position = UDim2.fromOffset(6, 80), Size = UDim2.fromOffset(8, 8), BorderSizePixel = 0 }, ui.legend)
	ui.eventText = Hud.text({ Name = "ChuSuKien", Position = UDim2.fromOffset(19, 76), Size = UDim2.fromOffset(78, 15), TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left }, ui.legend)
	ui.cart.Visible, ui.prey.Visible, ui.eventKey.Visible, ui.eventText.Visible = false, false, false, false
	layoutMap()
	ui.map.Activated:Connect(V.toggleMap)
	UserInputService.InputBegan:Connect(function(i, typing)
		if not typing and i.KeyCode == Enum.KeyCode.M then
			V.toggleMap()
		end
	end)
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutMap)
end

local function onMap(x: number, z: number): (number, number)
	local m = plan.map
	return (x - m.x) / (2 * m.half) + 0.5, (z - m.z) / (2 * m.half) + 0.5
end

local function putRing(f, ring)
	local u, v = onMap(ring.x, ring.z)
	local s = ring.r / plan.map.half
	f.Position, f.Size = UDim2.fromScale(u, v), UDim2.fromScale(s, s)
end

local function put(f, x: number, z: number)
	local u, v = onMap(x, z)
	f.Position = UDim2.fromScale(math.clamp(u, 0.03, 0.97), math.clamp(v, 0.03, 0.97))
end

local function clearMarks()
	for _, m in ui.marks do
		m:Destroy()
	end
	table.clear(ui.marks)
end

local function findMarks()
	local map = workspace:FindFirstChild("BanDo")
	local moc = map and map:FindFirstChild("Moc")
	for _, p in moc and moc:GetChildren() or {} do
		if p:IsA("BasePart") then
			local bell, chapel = string.match(p.Name, "^TruChuong%d+$"), string.match(p.Name, "^NhaNguyen%d+$")
			if bell or chapel then
				local f = dot(bell and ctx.Theme.DIEM_TRU or ctx.Theme.CHU, 6, 3, true)
				put(f, p.Position.X, p.Position.Z)
				table.insert(ui.marks, f)
			end
		end
	end
end

-- hầm mộ, lò rèn đổi chỗ mỗi ngày nên dò lại mãi. Hầm đã lấy xong thì bỏ khỏi bản đồ
local spotKey, spotsAt = "", 0
local function findSpots()
	local world, list, key = workspace:FindFirstChild("DiaDiem"), {}, ""
	for _, m in world and world:GetChildren() or {} do
		local kind = m:GetAttribute("Loai")
		local neo = SPOT[kind] and m:GetAttribute("TrangThai") ~= "xong" and m:FindFirstChild("Neo")
		if neo then
			table.insert(list, { kind, neo.Position })
			key ..= ("%s%d,%d "):format(kind, neo.Position.X, neo.Position.Z)
		end
	end
	if key == spotKey then
		return
	end
	spotKey = key
	for _, f in ui.spots do
		f:Destroy()
	end
	table.clear(ui.spots)
	for _, s in list do
		local f = dot(SPOT[s[1]], 8, 4, true)
		f.Name, f.Rotation = "Dau_" .. s[1], 45
		ctx.Hud.new("UIStroke", { Color = rgb(ctx.Theme.NEN), Transparency = 0.2 }, f)
		put(f, s[2].X, s[2].Z)
		table.insert(ui.spots, f)
	end
end

-- trên bản đồ có hầm mộ ("ham") hay lò rèn ("lo") còn dùng được không
function V.spot(kind: string): boolean
	return spotKey:find(kind, 1, true) ~= nil
end

local function stepMates(now: number)
	for p, f in ui.mates do
		if not p.Parent then
			f:Destroy()
			ui.mates[p] = nil
		end
	end
	for _, p in Players:GetPlayers() do
		if p ~= ctx.me then
			local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			local f = ui.mates[p]
			if root then
				if not f then
					f = dot(ctx.Theme.DONG_DOI, 7, 5)
					ui.mates[p] = f
				end
				put(f, root.Position.X, root.Position.Z)
				-- đang gục chờ cứu: chấm to, nháy, nằm trên các chấm khác. Chết hẳn: chấm đỏ tối
				local down = p:GetAttribute("ChoCuu") == true
				local blink = down and now % 0.7 < 0.35
				local color = rgb(down and (blink and ctx.Theme.CHU or ctx.Theme.GUC) or p:GetAttribute("Guc") == true and ctx.Theme.MAU or ctx.Theme.DONG_DOI)
				local size = UDim2.fromOffset(down and (zoomed and 16 or 11) or 7, down and (zoomed and 16 or 11) or 7)
				if f.BackgroundColor3 ~= color then
					f.BackgroundColor3 = color
				end
				if f.Size ~= size then
					f.Size, f.ZIndex = size, down and 7 or 5
				end
			end
			if f then
				f.Visible = root ~= nil
			end
		end
	end
end

local function stepEvent(now: number)
	local s = SuKienView.state
	local at = SuKienView.cartAt(now)
	local p = s and s.kind == "kesan" and Players:GetPlayerByUserId(s.userId)
	local root = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart") or nil -- p có thể là false, mà false ~= nil
	ui.cart.Visible, ui.prey.Visible = at ~= nil, root ~= nil
	if at then
		put(ui.cart, at.X, at.Z)
	end
	if root then
		put(ui.prey, root.Position.X, root.Position.Z)
		local size = (zoomed and 24 or 15) + (now % 0.8 < 0.4 and 3 or 0) -- nháy to nhỏ
		ui.prey.Size = UDim2.fromOffset(size, size)
	end
	local key = at and "FOG_MAP_CART" or root and "FOG_MAP_PREY" or nil
	ui.eventKey.Visible, ui.eventText.Visible = key ~= nil, key ~= nil
	ui.legend.Size = UDim2.fromOffset(98, key and 93 or 78)
	if key then
		ui.eventText.Text = ctx.Lang.get(key)
		ui.eventKey.BackgroundColor3 = rgb(at and CART or ctx.Theme.GUC)
	end
end

---------------------------------------------------------------- bật / tắt
local function show()
	shown = true
	ringKey, slowAt, marksAt, lastKey, soaked = nil, 0, 0, nil, 0
	if not wall then
		buildWall()
		buildWisp()
	end
	wall.folder.Parent = workspace
	clearMarks()
	spotKey, spotsAt = "", 0
	ui.box.Visible = true
end

local function hide()
	shown, zoomed, haze, soaked = false, false, 0, 0
	bellTurn += 1
	restoreAir()
	if wall then
		wispEmitter.Enabled = false
		wall.folder.Parent = nil
	end
	ui.box.Visible, ui.edge.Visible, ui.arrow.Visible, ui.dist.Visible, ui.warn.Visible = false, false, false, false, false
	layoutMap()
end

local function announce(st, pos: Vector3?)
	local Hud, Lang, Theme = ctx.Hud, ctx.Lang, ctx.Theme
	if st.stage == "warn" then
		toll(st.last and 3 or 2)
		Hud.banner(Lang.get(st.last and "B_FOG_WARN_LAST" or "B_FOG_WARN"), 3.5, Theme.KET_LIEU)
	elseif st.stage == "shrink" then
		local safe = pos and Logic.outside(st.next, pos.X, pos.Z) <= 0
		Hud.banner(Lang.get(safe and "B_FOG_SAFE" or "B_FOG_RUN"), 3, safe and Theme.CHU or COLD)
	end
end

local function stageKey(st): string
	if st.stage == "hold" and st.last then
		return "FOG_LAST"
	end
	return "FOG_" .. string.upper(st.stage)
end

local function stepClock(st)
	local Theme = ctx.Theme
	local secs = math.ceil(st.till)
	ui.stage.Text = ctx.Lang.get(stageKey(st))
	ui.time.Text = st.stage == "night" and "" or ("%d:%02d"):format(secs // 60, secs % 60)
	local color = Theme.CHU
	if st.stage == "warn" then
		-- 5 giây cuối thì nháy
		color = secs <= 5 and secs % 2 == 1 and Theme.CHU or Theme.KET_LIEU
	elseif st.stage == "shrink" then
		color = COLD
	elseif st.stage == "hold" and st.last and secs <= 10 then
		color = Theme.KET_LIEU
	end
	ui.time.TextColor3, ui.stage.TextColor3 = rgb(color), rgb(color)
end

local function stepArrow(st, pos: Vector3?, cam: Camera, now: number, hurting: boolean)
	local goal = st.next or st
	local d = pos and Logic.outside(goal, pos.X, pos.Z) or 0
	local on = pos ~= nil and d > 0
	ui.arrow.Visible, ui.dist.Visible = on, on
	if not on then
		return
	end
	local right = cam.CFrame.RightVector
	local ahead = Vector3.yAxis:Cross(right)
	local to = Vector3.new(goal.x - pos.X, 0, goal.z - pos.Z)
	local a = math.atan2(to:Dot(right), to:Dot(ahead))
	local size = ctx.Hud.root.AbsoluteSize
	local far = math.clamp(math.min(size.X, size.Y) * 0.27, 60, 170) + math.sin(now * 5) * 3
	local x, y = math.sin(a), -math.cos(a)
	ui.arrow.Position = UDim2.new(0.5, x * far, 0.5, y * far)
	ui.arrow.Rotation = math.deg(a)
	ui.dist.Position = UDim2.new(0.5, x * (far - 30), 0.5, y * (far - 26))
	ui.dist.Text = ctx.Lang.get("FOG_DIST", math.ceil(d))
	local color = rgb(hurting and COLD or ctx.Theme.KET_LIEU)
	if ui.arrowBars[1].BackgroundColor3 ~= color then
		ui.arrowBars[1].BackgroundColor3, ui.arrowBars[2].BackgroundColor3, ui.dist.TextColor3 = color, color, color
	end
end

local function stepSlow(st, pos: Vector3?, cam: Camera, now: number)
	stepClock(st)
	fadeWall(cam.CFrame.Position)
	moveWisp(st, pos)
	stepMates(now)
	stepEvent(now)
	if #ui.marks == 0 and now >= marksAt then
		marksAt = now + 2 -- map tới trễ thì thử lại, thiếu mốc thì thôi
		findMarks()
	end
	if now >= spotsAt then
		spotsAt = now + 0.5
		findSpots()
	end
	ui.me.Visible = pos ~= nil
	if pos then
		put(ui.me, pos.X, pos.Z)
		local ahead = Vector3.yAxis:Cross(cam.CFrame.RightVector)
		ui.me.Rotation = math.deg(math.atan2(ahead.X, -ahead.Z))
	end
end

function V.start(c)
	if ctx then
		return
	end
	ctx = c
	buildUi()
	loadBells()
	local channel = ctx.Net.channel("Suong")
	channel.on(function(what, newPlan, at)
		if what == "plan" and type(newPlan) == "table" and type(at) == "number" then
			plan, startAt = newPlan, at
			if shown then
				hide() -- trận mới: dựng lại từ đầu
			end
		elseif what == "stop" then
			plan = nil
		end
	end)
	channel.send("san sang")
end

function V.step(now: number, dt: number)
	if not ui then
		return
	end
	local cam = workspace.CurrentCamera
	if not plan or not cam or workspace:GetAttribute("CoBoss") then
		if shown then
			hide()
		end
		return
	end
	if not shown then
		show()
	end
	local st = Logic.at(plan, now - startAt)
	local root = ctx.root()
	local pos: Vector3? = root and root.Position or nil

	-- sang chặng mới. Vào giữa chừng thì không báo lại chuyện cũ
	local key = st.stage .. st.ring
	if key ~= lastKey then
		lastKey = key
		if st.since < 1.5 then
			announce(st, pos)
		end
		ui.nextRing.Visible = st.next ~= nil
		if st.next then
			putRing(ui.nextRing, st.next)
		end
		ringKey = nil
	end
	if st.stage == "shrink" or ringKey ~= key then
		ringKey = key
		setWall(st)
		putRing(ui.now, st)
	end

	local alive = (ctx.me:GetAttribute("Mau") or 1) > 0
	-- đang gục mà nằm trong sương thì giờ chờ cứu chạy nhanh: vẫn hiện sương quanh màn cho biết
	local hurting = pos ~= nil and (alive or ctx.me:GetAttribute("ChoCuu") == true) and now >= startAt and Logic.outside(st, pos.X, pos.Z) > 0
	soaked = hurting and soaked + dt or 0
	local want = hurting and 0.55 + 0.45 * math.min(1, soaked / 25) or 0
	if haze ~= want then
		haze += (want - haze) * (1 - math.exp(-3 * dt))
		if math.abs(haze - want) < 0.005 then
			haze = want
		end
		setHaze(haze)
	end
	ui.edge.Visible = haze > 0
	if haze > 0 then
		local see = 1 - haze * (0.86 + 0.1 * math.sin(now * 3))
		for _, f in ui.edges do
			f.BackgroundTransparency = see
		end
	end
	ui.warn.Visible = hurting and alive
	stepArrow(st, alive and pos or nil, cam, now, hurting)

	if now >= slowAt then
		slowAt = now + SLOW
		stepSlow(st, pos, cam, now)
	end
end

-- cho autotest và các phần khác xem
function V.info()
	return { shown = shown, zoomed = zoomed, haze = haze, plan = plan, startAt = startAt, map = ui and ui.map, clock = ui and ui.time, arrow = ui and ui.arrow }
end

return V
