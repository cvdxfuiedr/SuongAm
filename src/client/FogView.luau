-- Sương phía client: tường sương, viền màn hình, mũi tên, đồng hồ, chuông báo. Bản đồ ở BanDoView.
-- Server chỉ gửi kế hoạch + giờ bắt đầu, mọi thứ ở đây tự tính theo giờ chung.
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local Logic = require(game:GetService("ReplicatedStorage").Shared.FogLogic)
local BanDoView = require(script.Parent.BanDoView)
local BanDo = require(game:GetService("ReplicatedStorage").Shared.BanDoLogic)

local V = {}

-- màu riêng của phần sương (RGB)
local COLD = { 158, 186, 204 } -- mép sương, vòng hiện tại
local DEEP = { 34, 52, 66 } -- viền màn hình

local WALL_H = 70 -- tường sương cao bao nhiêu, tính từ chỗ đất cao nhất dưới tấm đó
local FOOT = 8 -- chân khói cắm xuống dưới chỗ đất thấp nhất chừng này
local SLOW = 1 / 15 -- việc không cần chạy mỗi khung
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"

local ctx, ui
local plan, startAt = nil, 0
local shown = false
local lastKey: string? = nil
local soaked, haze = 0, 0 -- số giây đứng trong sương, độ đậm hiệu ứng 0..1
local slowAt = 0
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
		a.Position, b.Position = Vector3.new(0, -FOOT, o.out), Vector3.new(0, o.top, o.out)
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
	wall = { folder = folder, parts = {}, beams = {}, rots = {}, dirs = {}, cfs = {}, feet = {}, tops = {}, chord = 0, src = src.Size, half = math.tan(math.pi / n) }
	for i = 1, n do
		local a = (i - 1) / n * math.pi * 2
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local p = src:Clone()
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		local list = {}
		for _, d in p:GetDescendants() do
			if d:IsA("Beam") then
				local a, b = d.Attachment0, d.Attachment1
				table.insert(list, { beam = d, w0 = d.Width0, w1 = d.Width1, hide = 0, a = a, b = b, low = a and a.Position or Vector3.zero, top = b and b.Position or Vector3.zero })
				if own then -- lệch nhịp nhau cho khỏi thấy lặp
					d.TextureSpeed = 0.035 + (i * 7 % 5) * 0.012
				end
			end
		end
		wall.parts[i], wall.beams[i], wall.dirs[i] = p, list, dir
		wall.rots[i] = CFrame.lookAt(Vector3.zero, -dir) -- mặt trước quay vào vùng sáng
		wall.cfs[i], wall.feet[i], wall.tops[i] = CFrame.identity, 0, 0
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
	-- đất cao thấp: tấm đặt theo đất ở giữa, chân khói thả tới chỗ thấp nhất dưới tấm, đỉnh kéo lên theo chỗ cao nhất
	for i, dir in wall.dirs do
		local x, z = st.x + dir.X * st.r, st.z + dir.Z * st.r
		local y = BanDo.cao(x, z)
		local low, top = y, y
		for k = -2, 2 do
			if k ~= 0 then
				local h = BanDo.cao(x - dir.Z * chord * k / 4, z + dir.X * chord * k / 4)
				low, top = math.min(low, h), math.max(top, h)
			end
		end
		low, top = low - y, top - y
		if math.abs(low - wall.feet[i]) > 0.5 or math.abs(top - wall.tops[i]) > 0.5 then
			wall.feet[i], wall.tops[i] = low, top
			for _, b in wall.beams[i] do
				if b.a and b.b then
					b.a.Position, b.b.Position = b.low + Vector3.new(0, low, 0), b.top + Vector3.new(0, top, 0)
				end
			end
		end
		wall.cfs[i] = wall.rots[i] + Vector3.new(x, y + wall.src.Y / 2, z)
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
	wisp.CFrame = CFrame.lookAt(Vector3.zero, -dir) + Vector3.new(st.x, pos.Y + 3, st.z) + dir * (st.r + 6)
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

---------------------------------------------------------------- màu đêm boss
-- Trời Map 1 là chiều âm u. Đêm boss chỉ ngả xanh lạnh, tối đi rất ít: phải đọc được đòn đánh và vòng báo dưới đất
local demMau, dem = nil, 0
local function stepNight(on: boolean, dt: number)
	local goal = on and 1 or 0
	if dem == goal then
		return
	end
	dem = math.clamp(dem + (on and dt or -dt) / 3, 0, 1)
	if not demMau then
		demMau = Instance.new("ColorCorrectionEffect")
		demMau.Name = "DemMau"
		demMau.Parent = Lighting
	end
	demMau.Enabled = dem > 0
	demMau.TintColor = Color3.new(1, 1, 1):Lerp(rgb({ 196, 212, 246 }), dem)
	demMau.Contrast, demMau.Brightness = 0.06 * dem, -0.02 * dem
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
function V.toggleMap()
	if ui and shown then
		BanDoView.set(not BanDoView.zoomed)
	end
end

local function buildUi()
	local Hud, Theme = ctx.Hud, ctx.Theme
	local root = Hud.root
	ui = {}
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
	local clock = Hud.new("Frame", { Name = "DongHo", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 6), Size = UDim2.new(0.42, 0, 0, 44) }, ui.box)
	Hud.G.da(clock, "KhungDongHo")
	ui.stage = Hud.text({ Size = UDim2.new(1, 0, 0, 18), Text = "", TextScaled = true }, clock)
	Hud.new("UITextSizeConstraint", { MaxTextSize = 15, MinTextSize = 9 }, ui.stage)
	ui.time = Hud.G.chu(Hud.text({ Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 26), Text = "", TextSize = 24 }, clock), "ChuDongHo")

	-- mũi tên quanh nhân vật
	ui.arrow = Hud.nhon(ui.box, 34, "MuiTenSuong")
	ui.arrow.Visible = false
	ui.dist = Hud.text({ AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(70, 20), Text = "", TextSize = 16, TextStrokeTransparency = 0.3, Visible = false }, ui.box)

	ui.warn = Hud.say(Hud.text({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.86), Size = UDim2.new(0.4, 0, 0, 34), TextScaled = true, TextColor3 = rgb(COLD), TextStrokeTransparency = 0.3, Visible = false }, ui.box), "FOG_HURT")
	Hud.new("UITextSizeConstraint", { MaxTextSize = 18, MinTextSize = 10 }, ui.warn)

	BanDoView.start(ctx, ui.box)
end

-- trên bản đồ có lò rèn ("lo") còn dùng được không
function V.spot(kind: string): boolean
	return BanDoView.spot(kind)
end

---------------------------------------------------------------- bật / tắt
local function show()
	shown = true
	ringKey, slowAt, lastKey, soaked = nil, 0, nil, 0
	if not wall then
		buildWall()
		buildWisp()
	end
	wall.folder.Parent = workspace
	BanDoView.show(plan)
	ui.box.Visible = true
end

local function hide()
	shown, haze, soaked = false, 0, 0
	bellTurn += 1
	restoreAir()
	if wall then
		wispEmitter.Enabled = false
		wall.folder.Parent = nil
	end
	ui.box.Visible, ui.edge.Visible, ui.arrow.Visible, ui.dist.Visible, ui.warn.Visible = false, false, false, false, false
	BanDoView.hide()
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
	ctx.Hud.G.nhuom(ui.arrow, color)
	if ui.dist.TextColor3 ~= color then
		ui.dist.TextColor3 = color
	end
end

local function stepSlow(st, pos: Vector3?, cam: Camera, now: number)
	stepClock(st)
	fadeWall(cam.CFrame.Position)
	moveWisp(st, pos)
	BanDoView.step(pos, cam, now)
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
	stepNight(workspace:GetAttribute("CoBoss") == true, dt)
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
		ringKey = nil
	end
	if st.stage == "shrink" or ringKey ~= key then
		ringKey = key
		setWall(st)
		BanDoView.rings(st)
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

-- cho autotest: ép tường sương về vòng st, trả về từng tấm { x, y, z, chân, đỉnh } và mất mấy ms
function V.thuTuong(st)
	if not wall then
		buildWall()
		buildWisp()
	end
	local t0 = os.clock()
	setWall(st)
	local ms, out = (os.clock() - t0) * 1000, {}
	for i, cf in wall.cfs do
		local low, top = math.huge, -math.huge
		for _, b in wall.beams[i] do
			if b.a and b.b then
				low, top = math.min(low, b.a.Position.Y), math.max(top, b.b.Position.Y)
			end
		end
		out[i] = { x = cf.X, z = cf.Z, low = cf.Y + low, top = cf.Y + top, dx = -wall.dirs[i].Z, dz = wall.dirs[i].X, wide = 2 * st.r * wall.half }
	end
	return out, ms
end

-- cho autotest và các phần khác xem
function V.info()
	return { shown = shown, zoomed = BanDoView.zoomed, haze = haze, plan = plan, startAt = startAt, map = BanDoView.map, clock = ui and ui.time, arrow = ui and ui.arrow }
end

return V
