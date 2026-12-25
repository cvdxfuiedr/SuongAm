-- Đồng đội: khung tên + máu bên trái, dấu và mũi tên chỉ người đang gục, bảng của chính mình lúc gục.
-- Chỉ đọc thuộc tính server đặt trên Player (docs/hop-dong-buoc-3.md). Thiếu thuộc tính thì coi như đang đứng, đầy máu.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage").Shared
local Touch = require(Shared.TouchLayout)
local D = require(Shared.DownLogic)
local RunView = require(script.Parent.RunView)

local V = {}
local SLOTS = 2 -- đội tối đa 3 người nên có 2 đồng đội
local SLOW = 0.1 -- chữ, thanh máu: 10 lần / giây
local MARK_UP = 3 -- dấu nằm trên người gục bao nhiêu stud
local WARN = 5 -- còn chừng này giây thì nháy

local ctx, ui
local mates = {} -- [Player] = trạng thái đọc gần nhất
local list = {} -- các đồng đội đang hiện, theo thứ tự khung
local slowAt = 0
local demo = nil
local plates = {} -- [Humanoid] = kiểu hiện tên cũ, trả lại khi họ dậy
local edges, edgeKey = nil, ""

-- chỉ gán khi giá trị đổi
local was = {}
local function set(i: Instance, prop: string, v: any)
	local c = was[i]
	if not c then
		c = {}
		was[i] = c
	end
	if c[prop] ~= v then
		c[prop] = v;
		(i :: any)[prop] = v
	end
end

-- ===== đọc trạng thái =====
local function read(p: Player, r, now: number)
	local max = p:GetAttribute("MauMax")
	local hp = p:GetAttribute("Mau")
	r.name = p.DisplayName
	r.hp = type(hp) == "number" and type(max) == "number" and max > 0 and math.clamp(hp / max, 0, 1) or 1
	r.level = p:GetAttribute("Cap")
	r.down = p:GetAttribute("ChoCuu") == true
	r.dead = not r.down and p:GetAttribute("Guc") == true
	r.frac = math.clamp(p:GetAttribute("CuuDiem") or 0, 0, 1)
	local till = p:GetAttribute("CuuHet") or 0
	r.left = till > 0 and math.max(0, math.ceil(till - now)) or nil
end

local function rootOf(p: Player?): BasePart?
	local c = p and p.Character
	local r = c and c:FindFirstChild("HumanoidRootPart")
	return r and r:IsA("BasePart") and r or nil
end

-- đồng đội đang gục gần nhất trong tầm (cho Main: bấm Đánh thì xoay về họ)
function V.nearestDown(pos: Vector3, range: number): (BasePart?, number)
	local best, gap = nil, range
	for _, p in Players:GetPlayers() do
		local root = ctx and p ~= ctx.me and p:GetAttribute("ChoCuu") == true and rootOf(p) or nil
		if root then
			local d = root.Position - pos
			local flat = math.sqrt(d.X * d.X + d.Z * d.Z)
			if flat <= gap and math.abs(d.Y) <= D.HIGH then
				best, gap = root, flat
			end
		end
	end
	return best, gap
end

-- ===== dựng giao diện =====
local function chevron(parent, size: number, thick: number, color, turn: number?)
	local Hud = ctx.Hud
	local f = Hud.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, Rotation = turn or 0 }, parent)
	for _, side in { -1, 1 } do
		local b = Hud.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5 + side * 0.22, 0.5), Size = UDim2.fromOffset(size * 0.72, thick),
			Rotation = side * 48, BackgroundColor3 = Hud.rgb(color), BorderSizePixel = 0,
		}, f)
		Hud.new("UICorner", { CornerRadius = UDim.new(1, 0) }, b)
	end
	return f
end

local function fitted(parent, props, max: number, min: number): TextLabel
	local t = ctx.Hud.text(props, parent)
	t.TextScaled = true
	ctx.Hud.new("UITextSizeConstraint", { MaxTextSize = max, MinTextSize = min }, t)
	return t
end

local function buildRow(i: number)
	local Hud, Theme, M = ctx.Hud, ctx.Theme, Touch.MATES
	local f = Hud.new("Frame", {
		Name = "DongDoi" .. i, Position = UDim2.fromOffset(M.x, M.y + (i - 1) * (M.row + M.gap)), Size = UDim2.fromOffset(M.w, M.row),
		BackgroundColor3 = Hud.rgb(Theme.NEN), BackgroundTransparency = 0.4, BorderSizePixel = 0, Active = false, Visible = false,
	}, Hud.root)
	Hud.new("UICorner", { CornerRadius = UDim.new(0, 4) }, f)
	local edge = Hud.new("UIStroke", { Color = Hud.rgb(Theme.GUC), Thickness = 1, Enabled = false }, f)
	local name = Hud.text({ Name = "Ten", Position = UDim2.fromOffset(6, 1), Size = UDim2.new(1, -72, 0, 15), Text = "", TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, f)
	local side = fitted(f, { Name = "Phu", Position = UDim2.new(1, -64, 0, 1), Size = UDim2.fromOffset(58, 15), Text = "", TextXAlignment = Enum.TextXAlignment.Right }, 13, 9)
	local _, fill = Hud.bar(f, UDim2.fromOffset(6, 17), UDim2.new(1, -12, 0, 6), Theme.MAU)
	return { box = f, edge = edge, name = name, side = side, fill = fill }
end

-- dấu trên đầu: khung vẽ ở nửa trên, chân dấu nằm đúng điểm neo
local function buildMark(i: number)
	local Hud, Theme = ctx.Hud, ctx.Theme
	local g = Hud.new("BillboardGui", { Name = "DauGuc" .. i, Size = UDim2.fromOffset(120, 124), AlwaysOnTop = true, LightInfluence = 0, MaxDistance = math.huge, StudsOffsetWorldSpace = Vector3.new(0, MARK_UP, 0), Active = false, Enabled = false }, Hud.gui)
	local f = Hud.new("Frame", { Name = "KhungDauGuc" .. i, Size = UDim2.new(1, 0, 0.5, 0), BackgroundTransparency = 1, Visible = false }, g)
	local name = Hud.text({ Size = UDim2.new(1, 0, 0, 14), Text = "", TextSize = 13, TextStrokeTransparency = 0.3, TextTruncate = Enum.TextTruncate.AtEnd }, f)
	local side = fitted(f, { Position = UDim2.fromOffset(0, 14), Size = UDim2.new(1, 0, 0, 20), Text = "", TextColor3 = Hud.rgb(Theme.GUC), TextStrokeTransparency = 0.2 }, 18, 10)
	local _, fill = Hud.bar(f, UDim2.new(0.5, -36, 0, 36), UDim2.fromOffset(72, 8), Theme.DIEM_TRU)
	local tip = Hud.new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 46), Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1 }, f)
	chevron(tip, 16, 5, Theme.GUC, 180)
	return { gui = g, box = f, name = name, side = side, fill = fill }
end

local function buildArrow(i: number)
	local Hud, Theme = ctx.Hud, ctx.Theme
	local f = Hud.new("Frame", { Name = "MuiTenGuc" .. i, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(Touch.ARROW, Touch.ARROW), BackgroundColor3 = Hud.rgb(Theme.GUC), BorderSizePixel = 0, Active = false, Visible = false, ZIndex = 4 }, Hud.root)
	Hud.new("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
	chevron(f, 15, 4, Theme.NEN)
	return f
end

local function buildMine()
	local Hud, Theme = ctx.Hud, ctx.Theme
	local f = Hud.new("Frame", { Name = "MinhGuc", BackgroundColor3 = Hud.rgb(Theme.NEN), BackgroundTransparency = 0.35, BorderSizePixel = 0, Active = false, Visible = false, ZIndex = 3 }, Hud.root)
	Hud.new("UICorner", { CornerRadius = UDim.new(0, 6) }, f)
	local title = fitted(f, { Name = "Chu", Position = UDim2.fromOffset(8, 3), Size = UDim2.new(1, -74, 0, 22), Text = "", TextColor3 = Hud.rgb(Theme.MAU_CHU), TextXAlignment = Enum.TextXAlignment.Left }, 17, 10)
	local side = fitted(f, { Name = "Giay", Position = UDim2.new(1, -66, 0, 3), Size = UDim2.fromOffset(58, 22), Text = "", TextXAlignment = Enum.TextXAlignment.Right }, 18, 10)
	local _, fill = Hud.bar(f, UDim2.fromOffset(8, 28), UDim2.new(1, -16, 0, 10), Theme.DIEM_TRU)
	local hint = fitted(f, { Name = "Nhac", Position = UDim2.fromOffset(6, 41), Size = UDim2.new(1, -12, 0, 16), Text = "" }, 13, 8)
	return { box = f, title = title, side = side, fill = fill, hint = hint }
end

local function layout()
	local s, touch = ctx.Hud.root.AbsoluteSize, ctx.Hud.touch
	local key = ("%d|%d|%s"):format(s.X, s.Y, tostring(touch))
	if key == edgeKey or s.X < 1 or s.Y < 1 then
		return
	end
	edgeKey, edges = key, Touch.edges(s.X, s.Y, touch)
	local b = Touch.fallen(s.X, s.Y, touch)
	set(ui.mine.box, "Position", UDim2.fromOffset(b.x, b.y))
	set(ui.mine.box, "Size", UDim2.fromOffset(b.w, b.h))
end

-- ===== vẽ =====
local function fillTo(f: Frame, x: number)
	set(f, "Size", UDim2.fromScale(math.floor(x * 100 + 0.5) / 100, 1))
end

local function leftText(r): string
	return r.left and ctx.Lang.get("DOI_GIAY", r.left) or ctx.Lang.get("DOI_CHO")
end

local function hurry(r, now: number): boolean -- sắp hết giờ: nháy
	return r.left ~= nil and r.left <= WARN and now % 0.5 < 0.25
end

local function drawRow(i: number, r, now: number)
	local w, Hud, Theme, Lang = ui.rows[i], ctx.Hud, ctx.Theme, ctx.Lang
	set(w.box, "Visible", r ~= nil)
	if not r then
		return
	end
	set(w.name, "Text", r.name)
	set(w.name, "TextColor3", Hud.rgb(r.down and Theme.GUC or r.dead and Theme.VIEN or Theme.CHU))
	set(w.side, "Text", r.down and leftText(r) or r.dead and Lang.get("DOI_CHET") or r.level and Lang.get("DO_CAP", r.level) or "")
	set(w.side, "TextColor3", Hud.rgb(r.down and (hurry(r, now) and Theme.CHU or Theme.GUC) or r.dead and Theme.MAU_CHU or Theme.VIEN))
	set(w.fill, "BackgroundColor3", Hud.rgb(r.down and Theme.DIEM_TRU or Theme.MAU))
	fillTo(w.fill, r.down and r.frac or r.dead and 0 or r.hp)
	set(w.edge, "Enabled", r.down)
end

local function drawMark(i: number, r, now: number)
	local w, Theme = ui.marks[i], ctx.Theme
	local on = r ~= nil and r.down and r.root ~= nil
	set(w.gui, "Enabled", on)
	set(w.box, "Visible", on)
	if on then
		set(w.name, "Text", r.name)
		set(w.side, "Text", leftText(r))
		set(w.side, "TextColor3", ctx.Hud.rgb(hurry(r, now) and Theme.CHU or Theme.GUC))
		fillTo(w.fill, r.frac)
	end
	set(w.gui, "Adornee", on and r.root or nil)
end

local mine = {}
local function drawMine(now: number, off: boolean)
	local w, Theme, Lang = ui.mine, ctx.Theme, ctx.Lang
	if demo then
		mine.down, mine.left, mine.frac = true, 20, 0.45
	else
		read(ctx.me, mine, now)
	end
	local on = mine.down and not off
	set(w.box, "Visible", on)
	if on then
		set(w.title, "Text", Lang.get("DOI_GUC"))
		set(w.side, "Text", mine.left and Lang.get("DOI_GIAY", mine.left) or "")
		set(w.side, "TextColor3", ctx.Hud.rgb(hurry(mine, now) and Theme.GUC or Theme.CHU))
		set(w.hint, "Text", Lang.get((demo or #Players:GetPlayers() > 1) and "DOI_NHAC" or "DOI_NHAC_MOT"))
		fillTo(w.fill, mine.frac)
	end
end

-- dấu của mình đã có tên rồi: giấu bảng tên mặc định của Roblox trên đầu người đang gục
local function stepPlates()
	local keep = {}
	for _, r in list do
		local hum = r.down and r.root and r.root.Parent and r.root.Parent:FindFirstChildOfClass("Humanoid")
		if hum then
			keep[hum] = true
			if not plates[hum] then
				plates[hum] = hum.DisplayDistanceType
				hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			end
		end
	end
	for hum, kind in plates do
		if not keep[hum] then
			plates[hum] = nil
			hum.DisplayDistanceType = kind
		end
	end
end

local function refresh(now: number)
	local off = RunView.stage == "result" and not demo -- bảng tổng kết đang chiếm chỗ
	table.clear(list)
	if demo then
		list[1], list[2] = demo[1], demo[2]
	elseif not off then
		local meUp = ctx.me:GetAttribute("Guc") ~= true
		for _, p in Players:GetPlayers() do
			if p ~= ctx.me then
				local r = mates[p]
				local fresh = r == nil
				if not r then
					r = { id = p.UserId }
					mates[p] = r
				end
				local old = r.down
				read(p, r, now)
				r.root = rootOf(p)
				if r.down and not old and not fresh and meUp then
					ctx.Hud.banner(ctx.Lang.get("B_DOI_GUC", r.name), 3, ctx.Theme.MAU_CHU)
				end
				table.insert(list, r)
			end
		end
		-- thứ tự cố định theo UserId cho khung khỏi nhảy; đông hơn số khung thì ưu tiên người đang gục
		local crowd = #list > SLOTS
		table.sort(list, function(a, b)
			if crowd and a.down ~= b.down then
				return a.down
			end
			return a.id < b.id
		end)
		for i = #list, SLOTS + 1, -1 do
			list[i] = nil
		end
	end
	for i = 1, SLOTS do
		drawRow(i, list[i], now)
		drawMark(i, list[i], now)
	end
	drawMine(now, off)
	stepPlates()
	-- dòng báo đồ (BagUi) và banner nhường chỗ cho khung đồng đội
	local some = #list > 0
	if ctx.Hud.hasMates ~= some then
		ctx.Hud.hasMates, ctx.Hud.toastY = some, some and 182 or 122
		ctx.Hud.placeBanner()
	end
end

local function drawArrow(i: number, r, cam: Camera, now: number)
	local f = ui.arrows[i]
	local a = nil
	if r and r.down and edges then
		if r.angle then
			a = r.angle -- cảnh thử
		elseif r.root and r.root.Parent then
			local at = r.root.Position + Vector3.new(0, MARK_UP, 0)
			local _, seen = cam:WorldToViewportPoint(at)
			if not seen then
				-- hướng nhìn từ trên xuống, giống mũi tên sương: lên = phía trước máy quay
				local right = cam.CFrame.RightVector
				local to = at - cam.CFrame.Position
				a = math.atan2(to:Dot(right), to:Dot(Vector3.yAxis:Cross(right)))
			end
		end
	end
	set(f, "Visible", a ~= nil)
	if a then
		local x, y = edges(a)
		set(f, "Position", UDim2.fromOffset(math.floor(x + 0.5), math.floor(y + 0.5)))
		set(f, "Rotation", math.floor(math.deg(a) + 0.5))
		set(f, "BackgroundTransparency", now % 0.8 < 0.4 and 0 or 0.35)
	end
end

-- ===== gọi từ ngoài =====
-- d = { userId, by, done }, kind = đòn của mình (để hiện số điểm). quiet: đang có chữ thắng trận, đừng đè lên
function V.rescued(d, kind: string?, quiet: boolean?)
	local p = Players:GetPlayerByUserId(d.userId)
	local root = rootOf(p)
	local Fx, Theme, Lang = ctx.Fx, ctx.Theme, ctx.Lang
	if root then
		if d.done then
			if p ~= ctx.me then -- mình dậy thì Main lo hiệu ứng này
				Fx.play("HoiMau", root.Position)
			end
			Fx.play("DoChuan", root.Position)
			Fx.number(root.Position + Vector3.new(0, 4, 0), Lang.get("R_DOI_DAY"), Theme.KET_LIEU, true)
		else
			Fx.play("DoThuong", root.Position - Vector3.new(0, 1, 0))
			local gain = d.by == ctx.me.UserId and D.GAIN[kind or "light"]
			if gain then
				Fx.number(root.Position + Vector3.new(0, 1, 0), "+" .. gain, Theme.DIEM_TRU)
			end
		end
	end
	if d.by == ctx.me.UserId then
		Fx.kick(d.done and 0.35 or 0.12)
	elseif d.userId == ctx.me.UserId then
		Fx.kick(0.2)
	end
	if d.done and p and p ~= ctx.me and not quiet then
		ctx.Hud.banner(Lang.get("B_DOI_DAY", p.DisplayName), 2, Theme.KET_LIEU)
	end
end

function V.start(c)
	if ctx then
		return
	end
	ctx = c
	ui = { rows = {}, marks = {}, arrows = {}, mine = buildMine() }
	for i = 1, SLOTS do
		ui.rows[i], ui.marks[i], ui.arrows[i] = buildRow(i), buildMark(i), buildArrow(i)
	end
	layout()
	Players.PlayerRemoving:Connect(function(p)
		mates[p] = nil
		slowAt = 0
	end)
end

function V.step(now: number, _dt: number)
	if not ui then
		return
	end
	if now >= slowAt then
		slowAt = now + SLOW
		layout()
		refresh(now)
	end
	local cam = workspace.CurrentCamera
	for i = 1, SLOTS do
		drawArrow(i, list[i], cam, now)
	end
end

-- autotest: cảnh xấu nhất để đo tràn chữ. 2 đồng đội tên dài, 1 người đang gục ngoài khung hình, mình cũng đang gục
function V.demo(on: boolean)
	if not ui then
		return
	end
	demo = on and {
		{ id = 1, name = "NguoiChoiTenRatDai20", hp = 0.6, level = 15, down = false, dead = false, frac = 0 },
		{ id = 2, name = "NguoiChoiTenRatDai20", hp = 0, level = 15, down = true, dead = false, frac = 0.45, left = 20, angle = -math.pi / 2 },
	} or nil
	slowAt = 0
	V.step(ctx.now(), 0)
end

-- cho autotest xem
function V.info()
	return { mates = list, rows = ui and ui.rows, marks = ui and ui.marks, arrows = ui and ui.arrows, mine = ui and ui.mine }
end

return V
