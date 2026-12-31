-- Bản đồ: nhỏ ở góc (quanh mình), to thì thấy cả map, kéo, phóng, chạm để cắm dấu. FogView gọi, luật ở Shared/BanDoLogic.
-- Mọi thứ vẽ một lần rồi chỉ dời: ba tờ "giấy" (nền, đường, dấu) to đúng bằng cả map, khung nhìn cắt bớt.
-- Nét nằm trọn trong khung thì đi theo tờ giấy, khỏi đụng tới. Nét bị mép khung cắt ngang phải tự cắt vì Roblox không cắt khung xoay.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage").Shared
local M = require(Shared.BanDoLogic)
local B = require(Shared.BoCucLogic)
local Chat = require(Shared.ChatLogic)
local Lang = require(Shared.Lang)
local Theme = require(Shared.Theme)
local Touch = require(Shared.TouchLayout)
local CaiDat = require(script.Parent.CaiDat)
local SuKienView = require(script.Parent.SuKienView)
local BuonRongView = require(script.Parent.BuonRongView)
local LootView = require(script.Parent.LootView)
local MayQuay = require(script.Parent.MayQuay)
local RunView = require(script.Parent.RunView)
local MAP = require(Shared.RunConfig).MAP

local V = { zoomed = false }

local GAP = Touch.MAP_GAP
local COLD = { 158, 186, 204 }
local LIT = { 98, 96, 88 } -- trong vòng sáng
local FOG = { 38, 47, 56 } -- ngoài vòng
-- màu vùng, nửa trong nửa đục để còn thấy vòng sáng ở dưới. { màu, độ trong }
local VUNG = {
	thanh = { { 96, 84, 92 }, 0.3 }, dong = { { 84, 80, 66 }, 0.5 }, nui = { { 88, 94, 106 }, 0.5 }, rung = { { 54, 68, 52 }, 0.45 }, lang = { { 112, 80, 56 }, 0.5 },
	ngoai = { { 16, 17, 22 }, 0 },
	dam = { { 74, 82, 66 }, 0.45 }, de = { { 122, 112, 92 }, 0.25 }, chim = { { 44, 74, 80 }, 0.25 }, nong = { { 70, 98, 92 }, 0.35 }, go = { { 88, 90, 70 }, 0.4 }, con = { { 92, 92, 76 }, 0.3 }, -- Map 3
}
-- nét trên bản đồ: màu, độ trong, dày ít nhất (px), lớp
local LINE = {
	nuoc = { { 72, 112, 136 }, 0.1, 2, 1 }, mon = { { 146, 130, 102 }, 0.5, 1, 2 }, lat = { { 170, 156, 126 }, 0.3, 1.5, 3 },
	cau = { { 150, 158, 176 }, 0.15, 2, 4 }, tuong = { { 206, 196, 180 }, 0, 2, 5 }, vien = { { 138, 134, 126 }, 0.35, 1.5, 6 },
	khe = { { 30, 24, 24 }, 0.25, 2, 1 }, suoi = { { 72, 112, 136 }, 0.25, 2, 1 }, duong = { { 150, 134, 104 }, 0.25, 1.5, 3 }, re = { { 176, 116, 72 }, 0.25, 2, 4 }, -- Map 2
	cauvan = { { 186, 158, 116 }, 0.1, 2, 4 }, loiday = { { 104, 140, 140 }, 0.55, 1, 2 }, -- Map 3: cầu ván, lối dưới đáy
}
local COLOR = {
	TruChuong = { 236, 196, 108 }, NhaNguyen = { 240, 238, 230 }, Trai = { 226, 128, 108 }, BossNho = { 255, 148, 92 }, LaiBuon = { 150, 206, 150 },
	LoRen = { 255, 142, 74 }, BossMap = { 246, 84, 74 },
}
local CART = { 190, 140, 255 }
local BUON = { 255, 206, 96 } -- lái buôn đi rong (Map 2)
local MATE = { { 126, 190, 140 }, { 122, 176, 240 }, { 222, 150, 220 } } -- màu dấu của đồng đội

local ctx, net, ui
local plan, center = nil, nil -- plan: kế hoạch sương, center: tâm map
local seed = nil -- seed của bố cục đang vẽ
local icons = {} -- [id] = { f, loai, x, z, done, show }
local names = nil -- tên khu, tên chỗ nhỏ: { list, wide, f, s, code }
local view = { cx = 0, cz = 0, s = 0.1, w = 100, h = 100 }
local fresh = true -- khung nhìn vừa đổi, phải đặt lại
local doneAt = 0
local flags = {} -- [player] = { pin, arrow, bill, text }

local function rgb(t): Color3
	return Color3.fromRGB(t[1], t[2], t[3])
end

local function circle(z: number, color, solid: boolean)
	local f = ctx.Hud.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = rgb(LIT), BackgroundTransparency = solid and 0 or 1, BorderSizePixel = 0, ZIndex = z }, solid and ui.base or ui.top)
	ctx.Hud.new("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
	return f, ctx.Hud.new("UIStroke", { Color = rgb(color), Thickness = 2 }, f)
end

-- chỗ thế giới (đo từ tâm map) thành tỉ lệ trên tờ giấy
local function at(x: number, z: number): UDim2
	return UDim2.fromScale(x / (2 * M.HALF) + 0.5, z / (2 * M.HALF) + 0.5)
end

-- biểu tượng: miếng nền tối + ảnh của người vẽ (chưa có thì hình 7 x 7), tất cả theo tỉ lệ nên đổi cỡ chỉ cần đổi một khung
local function icon(parent, loai: string, color, z: number, plate: boolean)
	local f = ctx.Hud.new("Frame", { Name = loai, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = z }, parent)
	if plate then
		ctx.Hud.G.da(f, "NenDauBanDo")
	end
	local anh = ctx.Hud.G.icon(f, "DiaDiem_" .. loai)
	if anh then
		if loai == "Dau" then
			anh.ImageColor3 = rgb(color) -- dấu của ai màu người đó
		end
		return f
	end
	for _, r in M.rects(M.ICON[loai]) do
		ctx.Hud.new("Frame", { Name = "Net", Position = UDim2.fromScale((r.x + 1) / 9, (r.y + 1) / 9), Size = UDim2.fromScale(r.w / 9, r.h / 9), BackgroundColor3 = rgb(color), BorderSizePixel = 0 }, f)
	end
	return f
end

-- chấm màu ở góc: đồ trong đó hay mang chất này. Bản đồ to thì ghi tên chất ngay dưới hình
local function chatDot(f, chat: string)
	local c = rgb(Chat.MAU[chat])
	local dot = ctx.Hud.new("Frame", { Name = "ChamChat", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.95, 0.08), Size = UDim2.fromScale(0.42, 0.42), BackgroundColor3 = c, BorderSizePixel = 0 }, f)
	ctx.Hud.new("UICorner", { CornerRadius = UDim.new(1, 0) }, dot)
	ctx.Hud.new("UIStroke", { Color = rgb(Theme.NEN), Thickness = 1 }, dot)
	return ctx.Hud.text({ Name = "ChuChat", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 0), Size = UDim2.fromOffset(46, 13), Text = Lang.get("CH_" .. chat), TextSize = 11, TextColor3 = c, Visible = false }, f)
end

-- chỗ đã xong thì mờ đi
local function fade(f, done: boolean)
	local k = done and 0.72 or 0
	ctx.Hud.G.mo(f, done and 0.625 or 0) -- miếng nền: 0,2 thành 0,7
	for _, c in f:GetChildren() do
		if c.Name == "Net" then
			c.BackgroundTransparency = k
		elseif c.Name == "Icon" then
			c.ImageTransparency = k
		end
	end
end

---------------------------------------------------------------- khung
-- chú thích xếp liền nhau, loại nào trận này không có thì không chừa chỗ trống
local function listRows()
	local l, n = ui.layout, 0
	for _, r in l and ui.rows or {} do
		if r.Visible then
			r.Position, r.Size = UDim2.fromOffset(6, 5 + n * l.row), UDim2.fromOffset(l.key - 10, l.row)
			n += 1
		end
	end
end

local function place()
	local s = ctx.Hud.root.AbsoluteSize
	if s.X < 1 then
		return
	end
	ui.map.Parent.ZIndex = V.zoomed and 30 or 1 -- bản đồ to phủ lên thanh máu, nút chiêu. Túi đồ (40) vẫn nằm trên
	if V.zoomed then
		local l = M.layout(s.X, s.Y)
		ui.map.AnchorPoint, ui.map.Position, ui.map.Size, ui.map.ZIndex = Vector2.zero, UDim2.fromOffset(l.x, l.y), UDim2.fromOffset(l.w, l.h), 30
		ui.view.Position, ui.view.Size = UDim2.fromOffset(l.view.x, l.view.y), UDim2.fromOffset(l.view.w, l.view.h)
		view.w, view.h = l.view.w, l.view.h
		for name, y in l.btn do
			ui.btn[name].Position = UDim2.new(1, -M.BTN - 5, 0, y)
		end
		ui.layout = l
		listRows()
		M.clamp(view)
	else
		local wide, high = Touch.mapSize(s.X, s.Y)
		local an = not CaiDat.to.banDo
		if an then -- tắt bản đồ nhỏ: còn một ô bé vừa ngón tay để chạm mở bản đồ to
			wide, high = Touch.MIN, Touch.MIN
		end
		ui.map.AnchorPoint, ui.map.Position, ui.map.Size, ui.map.ZIndex = Vector2.new(1, 0), UDim2.new(1, -GAP, 0, GAP), UDim2.fromOffset(wide, high), 5
		ui.view.Position, ui.view.Size = UDim2.new(), UDim2.fromScale(1, 1)
		view.w, view.h, view.s = wide, high, high / 2 / M.NEAR
	end
	ui.side.Visible = V.zoomed
	ctx.Hud.G.da(ui.map, V.zoomed and "BanDoTo" or "BanDoNho") -- mẫu bản đồ to để nền kín: che hẳn thanh máu, dòng phím ở dưới
	fresh = true
end

function V.set(on: boolean)
	if not ui or V.zoomed == on then
		return
	end
	V.zoomed = on
	if on then
		view.cx, view.cz, view.s = 0, 0, 0
	end
	-- con lăn chuột để phóng bản đồ, không cho máy quay lùi theo
	local me = Players.LocalPlayer
	if on then
		local cam = workspace.CurrentCamera
		local far = MayQuay.near and MayQuay.far or cam and (cam.CFrame.Position - cam.Focus.Position).Magnitude or 12 -- đang bị tường ép vào thì lấy khoảng cách thật
		V.camera = V.camera or { me.CameraMinZoomDistance, me.CameraMaxZoomDistance }
		far = math.clamp(far, V.camera[1], V.camera[2])
		me.CameraMaxZoomDistance, me.CameraMinZoomDistance = far, far
	elseif V.camera then
		me.CameraMaxZoomDistance, me.CameraMinZoomDistance = V.camera[2], V.camera[1]
		V.camera = nil
	end
	place()
end

local function spot(x: number, y: number): (number, number) -- chỗ chạm (toạ độ màn) thành px trong khung nhìn
	local p = ui.view.AbsolutePosition
	return x - p.X, y - p.Y
end

local function zoom(k: number, px: number?, py: number?)
	M.zoom(view, k, px or view.w / 2, py or view.h / 2)
	fresh = true
end

-- chạm: cắm dấu, chạm đúng dấu của mình thì nhổ
function V.tap(px: number, py: number)
	if not center then
		return
	end
	local mine = ctx.me:GetAttribute("Dau")
	if mine then
		local x, y = M.toView(view, mine.X - center.X, mine.Z - center.Z)
		if math.abs(x - px) < 16 and math.abs(y - 8 - py) < 18 then
			net.send("dau")
			return
		end
	end
	local x, z = M.toWorld(view, px, py)
	if math.abs(x) <= M.HALF and math.abs(z) <= M.HALF then
		net.send("dau", center.X + x, center.Z + z)
	end
end

local function listen()
	local held, count, moved, last, wide = {}, 0, 0, nil, nil -- ngón tay đang đặt trên bản đồ
	local function middle(): (Vector2, number?)
		local a, b
		for _, p in held do
			a, b = p, a
		end
		return b and (a + b) / 2 or a, b and (a - b).Magnitude
	end
	ui.view.InputBegan:Connect(function(i)
		if not V.zoomed or i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		if count == 0 then
			moved = 0
		end
		held[i], count = Vector2.new(i.Position.X, i.Position.Y), count + 1
		last, wide = middle()
	end)
	UserInputService.InputChanged:Connect(function(i)
		if not V.zoomed then
			return
		end
		if i.UserInputType == Enum.UserInputType.MouseWheel then
			local x, y = spot(i.Position.X, i.Position.Y)
			if x >= 0 and y >= 0 and x <= view.w and y <= view.h then
				zoom(i.Position.Z > 0 and 1.25 or 0.8, x, y)
			end
			return
		end
		local key = i
		if i.UserInputType == Enum.UserInputType.MouseMovement then
			key = nil
			for k in held do
				key = k.UserInputType == Enum.UserInputType.MouseButton1 and k or key
			end
		end
		if not key or not held[key] or not last then
			return
		end
		held[key] = Vector2.new(i.Position.X, i.Position.Y)
		local now, gap = middle()
		local d = now - last
		moved += d.Magnitude
		if moved > M.TAP or gap then
			view.cx -= d.X / view.s
			view.cz -= d.Y / view.s
			if gap and wide and wide > 10 then
				moved = 99
				local x, y = spot(now.X, now.Y)
				M.zoom(view, gap / wide, x, y)
			end
			M.clamp(view)
			fresh = true
		end
		last, wide = now, gap
	end)
	UserInputService.InputEnded:Connect(function(i)
		if not held[i] then
			return
		end
		local tapped = count == 1 and moved <= M.TAP
		held[i], count = nil, count - 1
		last, wide = middle()
		if tapped and V.zoomed then
			V.tap(spot(i.Position.X, i.Position.Y))
		end
	end)
	UserInputService.InputBegan:Connect(function(i, typing)
		if not typing and i.KeyCode == Enum.KeyCode.M and V.shown then
			V.set(not V.zoomed)
		end
	end)
	UserInputService.WindowFocusReleased:Connect(function()
		table.clear(held)
		count, last, wide = 0, nil, nil
	end)
end

-- nhổ dấu của người đã rời hoặc đã gỡ dấu. all: nhổ hết để dựng lại
local function dropFlags(all: boolean)
	for p, r in flags do
		if all or not p.Parent or not p:GetAttribute("Dau") then
			for _, k in { "pin", "arrow", "bill", "part" } do
				r[k]:Destroy()
			end
			flags[p] = nil
		end
	end
end

function V.start(c, parent)
	ctx = c
	net = ctx.Net.channel("DiChuyen")
	local Hud = ctx.Hud
	ui = { rows = {}, btn = {}, lines = {}, mates = {} }
	ui.map = Hud.new("Frame", { Name = "BanDoNho", Active = true }, parent)
	-- nút phủ cả khung nhìn: nhỏ thì chạm để mở, to thì giữ cho cú chạm không lọt xuống game
	ui.view = Hud.new("TextButton", { Name = "KhungNhin", Text = "", AutoButtonColor = false, BackgroundColor3 = rgb(FOG), BorderSizePixel = 0, ClipsDescendants = true }, ui.map)
	ui.base = Hud.new("Frame", { Name = "Nen", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, ZIndex = 1 }, ui.view)
	ui.roads = Hud.new("Frame", { Name = "Duong", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, ZIndex = 2 }, ui.view)
	ui.top = Hud.new("Frame", { Name = "Dau", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, ZIndex = 3 }, ui.view)

	ui.now = circle(1, COLD, true)
	local function mang(r, v, z: number)
		return Hud.new("Frame", { Name = "Vung", Position = at(r.x, r.z), Size = UDim2.fromScale(r.w / (2 * M.HALF), r.h / (2 * M.HALF)), BackgroundColor3 = rgb(v[1]), BackgroundTransparency = v[2], BorderSizePixel = 0, ZIndex = z }, ui.base)
	end
	for _, r in M.bands(60) do
		mang(r, VUNG[r.vung] or VUNG.dong, 2)
	end
	if MAP == 1 then
		Hud.new("UICorner", { CornerRadius = UDim.new(1, 0) }, mang({ x = -M.THANH, z = -M.THANH, w = 2 * M.THANH, h = 2 * M.THANH }, VUNG.thanh, 2))
	end
	for _, r in M.ngoai(45) do
		r.h += 10 -- chờm lên dải dưới cho khỏi hở một vạch khi làm tròn điểm ảnh
		mang(r, VUNG.ngoai, 3)
	end
	local H = M.HALF
	for _, r in { { -4 * H, -4 * H, 8 * H, 3 * H }, { -4 * H, H, 8 * H, 3 * H }, { -4 * H, -H, 3 * H, 2 * H }, { H, -H, 3 * H, 2 * H } } do -- ngoài hẳn tờ giấy
		mang({ x = r[1], z = r[2], w = r[3], h = r[4] }, VUNG.ngoai, 3)
	end
	for _, r in M.nen() do -- chỗ cao sáng lên, chỗ trũng tối đi
		local f = Hud.new("Frame", { Name = "Nen", AnchorPoint = Vector2.new(0.5, 0.5), Position = at(r.x, r.z), Size = UDim2.fromScale(r.w / (2 * M.HALF), r.h / (2 * M.HALF)), BackgroundColor3 = rgb(r.cao > 0 and { 150, 142, 140 } or { 20, 22, 28 }), BackgroundTransparency = 0.55, BorderSizePixel = 0, ZIndex = 3 }, ui.base)
		Hud.new("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
	end
	ui.ring = circle(2, COLD, false)
	ui.nextRing = circle(3, Theme.KET_LIEU, false)
	for _, l in M.lines() do
		local k = LINE[l[6]]
		local f = Hud.new("Frame", { Name = l[6], AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = rgb(k[1]), BackgroundTransparency = k[2], BorderSizePixel = 0, Visible = false, ZIndex = k[4], Rotation = math.deg(math.atan2(l[4] - l[2], l[3] - l[1])) }, ui.roads)
		table.insert(ui.lines, { f = f, l = l, thin = k[3], at = 0 }) -- at: tỉ lệ lúc đặt cỡ trọn nét, 0 = đang bị cắt hoặc ẩn
	end
	names = { list = M.names(), wide = {}, f = {}, s = 0, code = nil }
	for i, n in names.list do
		names.f[i] = Hud.text({ Name = "Ten", AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(150, 16), Text = "", TextSize = n.to and 13 or 11, TextColor3 = rgb(n.to and Theme.CHU or { 188, 186, 178 }), TextStrokeTransparency = 0.25, Visible = false, ZIndex = 7 }, ui.top)
	end

	ui.cart = Hud.new("Frame", { Name = "DauXeTang", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(11, 11), Visible = false, ZIndex = 7 }, ui.top)
	Hud.G.da(ui.cart, "DauXeTang")
	ui.buon = Hud.new("Frame", { Name = "DauBuonRong", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(11, 11), Visible = false, ZIndex = 7 }, ui.top)
	Hud.G.da(ui.buon, "DauXeTang")
	Hud.G.nhuom(ui.buon, rgb(BUON))
	ui.prey = Hud.new("Frame", { Name = "DauBiSan", AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, ZIndex = 6 }, ui.top)
	Hud.G.da(ui.prey, "VongBiSan")
	ui.me = Hud.nhon(ui.view, 15, "DauToi")
	ui.me.Name, ui.me.ZIndex = "Toi", 9

	-- hai cột hai bên bảng to
	ui.side = Hud.new("Frame", { Name = "BangTo", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 2 }, ui.map)
	local function legend(r, loai: string, color)
		local old = r:FindFirstChild(loai)
		if old then
			old:Destroy()
		end
		local f = icon(r, loai, color, 1, false)
		f.AnchorPoint, f.Position, f.Size = Vector2.new(0, 0.5), UDim2.fromScale(0, 0.5), UDim2.fromOffset(15, 15)
	end
	local function row(name: string, key: string?, loai: string?, color)
		local r = Hud.new("Frame", { Name = name, BackgroundTransparency = 1 }, ui.side)
		if loai then
			legend(r, loai, color)
		end
		local t = Hud.text({ Name = "Chu", Position = UDim2.fromOffset(loai and 20 or 0, 0), Size = UDim2.new(1, loai and -20 or 0, 1, 0), Text = "", TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left }, r)
		if key then
			Hud.say(t, key)
		end
		table.insert(ui.rows, r)
		return r, t
	end
	for _, l in M.LEGEND do
		row("CT_" .. l[1], l[2], l[1], COLOR[l[1]])
	end
	ui.eventRow, ui.eventText = row("CT_SuKien")
	ui.eventText.Name = "ChuSuKien"
	local _, hint = row("CT_Dau", "BD_DAU")
	hint.TextColor3 = rgb(Theme.KET_LIEU)

	for _, b in { { "Dong", "X" }, { "To", "+" }, { "Nho", "-" }, { "Toi" } } do
		local f = Hud.text({ Name = "Nut" .. b[1], Size = UDim2.fromOffset(M.BTN, M.BTN), TextSize = b[2] and 24 or 15, Text = b[2] or "" }, ui.side, "TextButton")
		Hud.G.da(f, "NutBanDo")
		if not b[2] then
			Hud.say(f, "BD_TOI")
		end
		ui.btn[b[1]] = f
	end
	ui.btn.Dong.Activated:Connect(function()
		V.set(false)
	end)
	ui.btn.To.Activated:Connect(function()
		zoom(1.5)
	end)
	ui.btn.Nho.Activated:Connect(function()
		zoom(1 / 1.5)
	end)
	ui.btn.Toi.Activated:Connect(function()
		local root = ctx.root()
		if root and center then
			view.cx, view.cz = root.Position.X - center.X, root.Position.Z - center.Z
			view.s = math.max(view.s, M.base(view.w, view.h) * 2.5)
			M.clamp(view)
			fresh = true
		end
	end)
	ui.view.Activated:Connect(function()
		if not V.zoomed then
			V.set(true)
		end
	end)
	listen()
	Hud.G.nghe(function() -- có thêm icon địa điểm: vẽ lại hết ở nhịp sau
		seed = nil
		for _, l in M.LEGEND do
			legend(ui.side["CT_" .. l[1]], l[1], COLOR[l[1]])
		end
		dropFlags(true)
	end)
	Hud.root:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
	CaiDat.listen(function(key)
		if key == "banDo" then
			place()
		end
	end)
	place()
	V.map = ui.map
end

---------------------------------------------------------------- nội dung
local function putRing(f, ring)
	f.Position = at(ring.x - center.X, ring.z - center.Z)
	f.Size = UDim2.fromScale(ring.r / M.HALF, ring.r / M.HALF)
end

function V.show(newPlan)
	plan = newPlan
	center = Vector3.new(plan.map.x, 0, plan.map.z)
	V.shown, seed, fresh = true, nil, true
end

function V.hide()
	V.shown = false
	V.set(false)
	for _, r in flags do
		r.arrow.Visible, r.bill.Enabled = false, false
	end
end

function V.rings(st)
	putRing(ui.now, st)
	putRing(ui.ring, st)
	ui.nextRing.Visible = st.next ~= nil
	if st.next then
		putRing(ui.nextRing, st.next)
	end
end

-- dựng biểu tượng theo bố cục của trận
local function build(newSeed: number)
	seed = newSeed
	for _, r in icons do
		r.f:Destroy()
	end
	table.clear(icons)
	local sites = M.sites(B.plan(newSeed))
	M.canh(names.list, sites)
	names.s = names.s ~= 0 and -1 or 0
	for i, n in names.list do
		names.f[i].Position = at(n.x, n.z) - UDim2.fromOffset(0, n.to and 14 or 8) -- nằm trên hình dấu
	end
	for _, s in sites do
		icons[s.id] = { f = icon(ui.top, s.loai, COLOR[s.loai], M.CO[s.loai] and 4 or 5, not M.CO[s.loai]), loai = s.loai, x = s.x, z = s.z, show = true }
		icons[s.id].f.Position = at(s.x, s.z)
		if s.chat then
			icons[s.id].chu, icons[s.id].chat = chatDot(icons[s.id].f, s.chat), s.chat
		end
	end
	fresh, doneAt = true, 0
end

-- mốc nào đã dọn (server/BoCuc ghi ở BanDo.TrangThai), nhà nguyện nào mình đã dùng
local function readMarks()
	local map = workspace:FindFirstChild("BanDo")
	local book = map and map:FindFirstChild("TrangThai")
	if not book or not seed then
		return
	end
	local left, any = {}, {}
	for mark, v in book:GetAttributes() do
		local o, xong = v:match("^[^|]+"), v:find("|x", 1, true) ~= nil
		any[o] = true
		left[o] = left[o] or not (xong or mark:match("^NhaNguyen") and LootView.usedChapel(mark))
	end
	for id, r in icons do
		local done = any[id] == true and not left[id]
		if r.done ~= done then
			r.done = done
			fade(r.f, done)
		end
		local show = r.loai ~= "BossMap" or RunView.day >= 2
		if r.show ~= show then
			r.show = show
			fresh = true
		end
	end
	for _, r in ui.rows do -- chưa có trên bản đồ thì khỏi ghi chú thích
		local loai = r.Name:match("^CT_(%a+)$")
		if M.ICON[loai] and loai ~= "Dau" then -- dòng "Dau" là câu chỉ cách cắm dấu: luôn hiện
			local has = false
			for _, k in icons do
				has = has or k.loai == loai and k.show
			end
			r.Visible = has
		end
	end
	listRows()
end

-- còn lò rèn ("lo") dùng được không
function V.spot(kind: string): boolean
	local loai = kind == "lo" and "LoRen"
	for _, r in icons do
		if r.loai == loai and not r.done then
			return true
		end
	end
	return false
end

-- tên khu: chỉ trên bản đồ to, tên nào đè tên đã xếp thì ẩn. Chỉ tính lại khi đổi tỉ lệ, đổi tiếng, bật tắt bản đồ to
local function stepNames()
	if not V.zoomed then
		if names.s ~= 0 then
			names.s = 0
			for _, f in names.f do
				f.Visible = false
			end
		end
		return
	end
	if names.code ~= Lang.code then
		names.code, names.s = Lang.code, 0
		for i, n in names.list do
			names.f[i].Text = Lang.get(n.chu)
			names.wide[i] = names.f[i].TextBounds.X
		end
		for _, r in icons do
			if r.chu then
				r.chu.Text = Lang.get("CH_" .. r.chat)
			end
		end
	end
	if math.abs(names.s - view.s) > 1e-6 then
		names.s = view.s
		for i, on in M.fit(names.list, names.wide, 14, view.s, view.s >= M.base(view.w, view.h) * M.TEN_NHO) do
			names.f[i].Visible = on
		end
	end
end

-- đặt lại tờ giấy, đường, cỡ biểu tượng theo khung nhìn
local function redraw()
	fresh = false
	local px, py = M.toView(view, 0, 0)
	local side = 2 * M.HALF * view.s
	for _, f in { ui.base, ui.roads, ui.top } do
		f.Position, f.Size = UDim2.fromOffset(px, py), UDim2.fromOffset(side, side)
	end
	for _, r in ui.lines do
		local l = r.l
		local x0, y0 = M.toView(view, l[1], l[2])
		local x1, y1 = M.toView(view, l[3], l[4])
		if math.min(x0, x1) > 3 and math.max(x0, x1) < view.w - 3 and math.min(y0, y1) > 3 and math.max(y0, y1) < view.h - 3 then
			if r.at ~= view.s then
				r.at = view.s
				local wide = math.max(r.thin, l[5] * view.s)
				r.f.Position = at((l[1] + l[3]) / 2, (l[2] + l[4]) / 2)
				r.f.Size = UDim2.fromOffset(math.sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2) + wide * 0.6, wide)
				r.f.Visible = true
			end
			continue
		end
		local a, b, c, d = M.clip(x0, y0, x1, y1, view.w, view.h)
		if a then
			local wide = math.max(r.thin, l[5] * view.s)
			local x, z = M.toWorld(view, (a + c) / 2, (b + d) / 2)
			r.f.Position = at(x, z)
			r.f.Size = UDim2.fromOffset(math.sqrt((c - a) ^ 2 + (d - b) ^ 2), wide)
			r.f.Visible = true
		elseif r.at ~= -1 then
			r.f.Visible = false
		end
		r.at = a and 0 or -1
	end
	local size = V.zoomed and math.clamp(10 + 5 * view.s / M.base(view.w, view.h), 15, 26) or math.clamp(view.h / 11, 12, 20)
	for _, r in icons do
		local s = size * (M.CO[r.loai] or 1)
		local x, y = M.toView(view, r.x, r.z)
		r.f.Size = UDim2.fromOffset(s, s)
		r.f.Visible = r.show and x > -20 and y > -20 and x < view.w + 20 and y < view.h + 20
		if r.chu then
			r.chu.Visible = V.zoomed and not r.done
		end
	end
	stepNames()
end

-- thứ biết đi: đặt theo khung nhìn, ra ngoài khung thì dính vào mép
local function put(f, pos: Vector3, edge: number, up: number?)
	local x, y = M.toView(view, pos.X - center.X, pos.Z - center.Z)
	x, y = math.clamp(x, edge, view.w - edge), math.clamp(y - (up or 0), edge, view.h - edge)
	f.Position = UDim2.fromOffset(x, y)
end

local function rootOf(p: Player): BasePart?
	return p.Character and p.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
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
			local root = rootOf(p)
			local f = ui.mates[p]
			if root then
				if not f then
					f = ctx.Hud.G.da(ctx.Hud.new("Frame", { Name = "DongDoi", AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 7 }, ui.view), "DauDongDoi")
					ui.mates[p] = f
				end
				-- đang gục chờ cứu: chấm to, nháy, nằm trên các chấm khác. Chết hẳn: chấm đỏ tối
				local down = p:GetAttribute("ChoCuu") == true
				local color = down and (now % 0.7 < 0.35 and Theme.CHU or Theme.GUC) or p:GetAttribute("Guc") == true and Theme.MAU or Theme.DONG_DOI
				local size = down and (V.zoomed and 16 or 11) or V.zoomed and 10 or 7
				ctx.Hud.G.nhuom(f, color)
				f.Size, f.ZIndex = UDim2.fromOffset(size, size), down and 8 or 7
				put(f, root.Position, 5)
			end
			if f then
				f.Visible = root ~= nil
			end
		end
	end
end

local function stepEvent(now: number)
	local s = SuKienView.state
	local cart = SuKienView.cartAt(now)
	local p = s and s.kind == "kesan" and Players:GetPlayerByUserId(s.userId)
	local root = p and rootOf(p) or nil -- p có thể là false, mà false ~= nil
	ui.cart.Visible, ui.prey.Visible = cart ~= nil, root ~= nil
	if cart then
		ui.cart.Position = at(cart.X - center.X, cart.Z - center.Z)
	end
	local buon = BuonRongView.at(now)
	ui.buon.Visible = buon ~= nil
	if buon then
		ui.buon.Position = at(buon.X - center.X, buon.Z - center.Z)
	end
	if root then
		ui.prey.Position = at(root.Position.X - center.X, root.Position.Z - center.Z)
		local size = (V.zoomed and 24 or 15) + (now % 0.8 < 0.4 and 3 or 0) -- nháy to nhỏ
		ui.prey.Size = UDim2.fromOffset(size, size)
	end
	local key = cart and "FOG_MAP_CART" or root and "FOG_MAP_PREY" or nil
	ui.eventText.Visible = key ~= nil
	if ui.eventRow.Visible ~= (key ~= nil) then
		ui.eventRow.Visible = key ~= nil
		listRows()
	end
	if key then
		ui.eventText.Text = ctx.Lang.get(key)
		ui.eventText.TextColor3 = rgb(cart and CART or ctx.Theme.GUC)
	end
end

---------------------------------------------------------------- dấu của mỗi người
local function flagColor(p: Player)
	if p == ctx.me then
		return ctx.Theme.KET_LIEU
	end
	local ids = {}
	for _, q in Players:GetPlayers() do
		if q ~= ctx.me then
			table.insert(ids, q.UserId)
		end
	end
	table.sort(ids)
	return MATE[((table.find(ids, p.UserId) or 1) - 1) % #MATE + 1]
end

local function newFlag(p: Player)
	local Hud = ctx.Hud
	local color = flagColor(p)
	local r = { pin = icon(ui.view, "Dau", color, 8, false), arrow = Hud.arrow("MuiTenDau", color, 4) }
	r.pin.Name, r.pin.Size = "Dau_" .. p.UserId, UDim2.fromOffset(20, 20)
	r.part = Hud.new("Part", { Name = "DauBanDo", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one }, workspace)
	r.bill = Hud.new("BillboardGui", { Name = "DauBanDo", Size = UDim2.fromOffset(70, 44), StudsOffsetWorldSpace = Vector3.new(0, 9, 0), AlwaysOnTop = true, MaxDistance = 5000, Adornee = r.part, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, Hud.gui)
	local i = icon(r.bill, "Dau", color, 1, false)
	i.Position, i.Size = UDim2.new(0.5, 0, 0, 11), UDim2.fromOffset(22, 22)
	r.text = Hud.text({ Position = UDim2.fromOffset(0, 22), Size = UDim2.new(1, 0, 0, 18), TextSize = 14, TextStrokeTransparency = 0.3, TextColor3 = rgb(color), Text = "" }, r.bill)
	flags[p] = r
	return r
end

local function stepFlags(pos: Vector3?, cam: Camera, now: number)
	dropFlags(false)
	for _, p in Players:GetPlayers() do
		local to = p:GetAttribute("Dau")
		if to then
			local r = flags[p] or newFlag(p)
			put(r.pin, to, 8, 8)
			local far = pos and (Vector3.new(to.X - pos.X, 0, to.Z - pos.Z)).Magnitude or 0
			r.part.Position = Vector3.new(to.X, far < 200 and to.Y or pos and pos.Y or to.Y, to.Z) -- xa thì nằm ngang tầm mắt cho dễ thấy
			local seen, on = cam:WorldToViewportPoint(r.part.Position + Vector3.new(0, 9, 0))
			on = on and seen.Z > 0
			r.bill.Enabled = pos ~= nil and on and not V.zoomed
			r.text.Text = ctx.Lang.get("FOG_DIST", math.ceil(far))
			if pos and not on and not V.zoomed then
				local right = cam.CFrame.RightVector
				local d = Vector3.new(to.X - pos.X, 0, to.Z - pos.Z)
				ctx.Hud.point(r.arrow, math.atan2(d:Dot(right), d:Dot(Vector3.yAxis:Cross(right))), now)
			else
				ctx.Hud.point(r.arrow, nil, now)
			end
		end
	end
end

-- FogView gọi khoảng 15 lần mỗi giây khi đang chạy sương
function V.step(pos: Vector3?, cam: Camera, now: number)
	local want = workspace:GetAttribute("BoCuc")
	if type(want) == "number" and want ~= seed then
		build(want)
	end
	if now >= doneAt then
		doneAt = now + 0.5
		readMarks()
	end
	if pos and not V.zoomed then
		local x, z = pos.X - center.X, pos.Z - center.Z
		if math.abs(x - view.cx) + math.abs(z - view.cz) > 1.5 then
			view.cx, view.cz, fresh = x, z, true
		end
	end
	if fresh then
		redraw()
	end
	stepMates(now)
	stepEvent(now)
	stepFlags(pos, cam, now)
	ui.me.Visible = pos ~= nil
	if pos then
		put(ui.me, pos, 6)
		local ahead = Vector3.yAxis:Cross(cam.CFrame.RightVector)
		ui.me.Rotation = math.deg(math.atan2(ahead.X, -ahead.Z))
	end
end

-- cho bài test
function V.debug()
	return { view = view, icons = icons, ui = ui, flags = flags, seed = seed, zoom = zoom }
end

return V
