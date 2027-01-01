-- Đồ dùng một lần ở máy mình: thanh 4 ô (PC, phím 1-4), một nút dùng + một nút đổi (điện thoại, tay cầm), đồng hồ tác dụng, hình bom và dao bay.
-- Bấm chỉ là gửi ý muốn, server quyết định (server/DoDung). Túi nằm trong gói trạng thái của BagUi (S.dung). BagUi gọi start.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage.Shared
local D = require(Shared.DoDungLogic)
local Chat = require(Shared.ChatLogic)
local Touch = require(Shared.TouchLayout)
local RunView = require(script.Parent.RunView)

local V = {}
local ctx, U, Hud, Lang, Theme, channel
local bar, slots, useBtn, swapBtn, buffBox = nil, {}, nil, nil, nil
local current = nil -- món đang chọn cho nút dùng (theo tên, túi đổi chỗ vẫn đúng)
local coolTill, sign = 0, ""
local flying = {} -- { model, from, to, t0, secs, arc }

local COLOR = { theluc = { 120, 190, 110 }, bom = { 236, 120, 60 }, dao = { 186, 196, 210 }, mo = { 240, 170, 70 }, bui = { 170, 150, 255 }, suong = { 130, 200, 220 }, hoisinh = { 255, 226, 150 }, sanh = { 200, 150, 110 }, keo = { 150, 170, 200 }, giaidoc = { 120, 196, 150 }, tuva = { 196, 160, 96 }, phaotep = { 214, 70, 58 }, riu = { 196, 200, 206 }, dau = { 230, 225, 205 } }
V.COLOR = COLOR
local KEYS = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four }
for _, id in D.MO do
	COLOR[id] = Chat.MAU[D.KINDS[id].chat]
end

local function art(id: string): Model?
	local lib = ReplicatedStorage:FindFirstChild("DoHoa")
	lib = lib and lib:FindFirstChild("DoVat9")
	for _, file in { "Map3_Do", "VuKhiMap12" } do -- đồ riêng từng map
		local rieng = ReplicatedStorage.DoHoa:FindFirstChild(file)
		local x = rieng and rieng:FindFirstChild("Du_" .. id)
		if x and x:IsA("Model") then
			return x
		end
	end
	local m = lib and (lib:FindFirstChild("Du_" .. id) or lib:FindFirstChild("Du_" .. id:gsub("_.*", "")))
	return m and m:IsA("Model") and m or nil
end

-- hình của món trong khung vuông: icon trong art/GiaoDien, chưa có thì chụp mẫu 3D trong art, thiếu nốt thì chữ cái đầu
function V.icon(parent: Instance, id: string, x: number, y: number, size: number): GuiObject
	local ve = Hud.G.icon(parent, "Du_" .. id, { Name = "Hinh", Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(size, size) })
	if ve then
		return ve
	end
	local src = art(id)
	if not src then
		local t = Hud.text({ Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(size, size), Text = string.upper(string.sub(id, 1, 1)), TextSize = size * 0.6, TextColor3 = Hud.rgb(COLOR[id] or Theme.CHU) }, parent)
		t.Name = "Hinh"
		return t
	end
	local f = Hud.new("ViewportFrame", { Name = "Hinh", Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, Ambient = Color3.fromRGB(150, 150, 165), LightColor = Color3.fromRGB(255, 240, 220), LightDirection = Vector3.new(-1, -1.4, -0.8) }, parent)
	local m, cam = src:Clone(), Instance.new("Camera")
	for _, d in D.KINDS[id].chat and m:GetDescendants() or {} do -- 6 lọ mỡ chung một hình, khác màu mỡ
		if d:IsA("BasePart") and d.Material == Enum.Material.Neon then
			d.Color = Hud.rgb(COLOR[id])
		end
	end
	m.Parent = f
	local cf, box = m:GetBoundingBox()
	local r = math.max(box.X, box.Y, box.Z)
	cam.FieldOfView = 30
	cam.CFrame = CFrame.lookAt(cf.Position + Vector3.new(0.55, 0.35, -1).Unit * r * 2.1, cf.Position)
	cam.Parent = f
	f.CurrentCamera = cam
	return f
end

local function bag()
	local s = U.state()
	return s and s.dung or {}
end

local function show(): boolean
	return RunView.stage ~= "lobby" and RunView.stage ~= "result" and not Hud.hideKeys and ctx.me:GetAttribute("Guc") ~= true
end

local function yaw(): number
	local look = workspace.CurrentCamera.CFrame.LookVector
	return math.atan2(-look.X, -look.Z)
end

local function use(i: number)
	local x = bag()[i]
	if not x or not show() or U.isOpen() or os.clock() < coolTill then
		return
	end
	coolTill = os.clock() + 0.25 -- chờ server trả lời, khỏi gửi dồn
	channel.send("dung", i, x.id, yaw())
end

local function slotOf(id: string?): number?
	for i, x in bag() do
		if x.id == id then
			return i
		end
	end
	return nil
end

-- món đang chọn: hết thì nhảy sang món đầu tiên bấm được
local function pick(): number?
	local i = slotOf(current)
	if i then
		return i
	end
	for k, x in bag() do
		if not D.KINDS[x.id].tu then
			current = x.id
			return k
		end
	end
	current = bag()[1] and bag()[1].id
	return bag()[1] and 1 or nil
end

local function cycle()
	local list, i = bag(), pick()
	if not i then
		return
	end
	for k = 1, #list do
		local x = list[(i + k - 1) % #list + 1]
		if not D.KINDS[x.id].tu then
			current = x.id
			break
		end
	end
	sign = ""
end

local function fill(b: GuiObject, x, size: number)
	for _, c in b:GetChildren() do
		if c.Name == "Hinh" or c.Name == "So" then
			c:Destroy()
		end
	end
	if x then
		V.icon(b, x.id, 3, 3, size - 6)
		local n = Hud.text({ Name = "So", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -3, 1, -1), Size = UDim2.fromOffset(24, 16), Text = tostring(x.n), TextSize = 15, TextXAlignment = Enum.TextXAlignment.Right, TextStrokeTransparency = 0.2, ZIndex = 3 }, b)
		n.Visible = true
	end
end

local function button(name: string, round: boolean): TextButton
	local b = Hud.text({ Name = name, Text = "", AutoButtonColor = true, TextSize = 13, Visible = false, Selectable = false }, Hud.root, "TextButton")
	return Hud.G.da(b, round and "NutDoDung" or "ODoDung")
end

local PCS = 46
local function build()
	for i = 1, D.SLOTS do
		local b = button("DoDung" .. i, false)
		b.Size = UDim2.fromOffset(PCS, PCS)
		Hud.text({ Name = "Phim", Position = UDim2.fromOffset(3, 0), Size = UDim2.fromOffset(14, 15), Text = tostring(i), TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3 }, b)
		b.Activated:Connect(function()
			use(i)
		end)
		slots[i] = b
	end
	useBtn, swapBtn = button("DungDo", true), button("DoiDo", true)
	useBtn.Activated:Connect(function()
		local i = pick()
		if i then
			use(i)
		end
	end)
	Hud.say(swapBtn, "DU_DOI")
	swapBtn.Activated:Connect(cycle)
	buffBox = Hud.new("Frame", { Name = "TacDung", BackgroundTransparency = 1, Size = UDim2.fromOffset(150, 20) }, Hud.root)
end

local function layout()
	local w, h = Hud.root.AbsoluteSize.X, Hud.root.AbsoluteSize.Y
	if w < 10 then
		return
	end
	for i, b in slots do
		b.Position = UDim2.fromOffset(w - 12 - (D.SLOTS - i + 1) * (PCS + 4) + 4, h - 120 - PCS) -- ngay trên 2 ô kỹ năng, chiêu cuối
	end
	local r = Touch.items(w, h)
	for _, x in { { useBtn, r.use }, { swapBtn, r.swap } } do
		x[1].AnchorPoint = Vector2.new(0.5, 0.5)
		x[1].Position, x[1].Size = UDim2.fromOffset(x[2].x, x[2].y), UDim2.fromOffset(x[2].size, x[2].size)
	end
	if Hud.touch then
		buffBox.AnchorPoint, buffBox.Position = Vector2.new(0, 1), UDim2.fromOffset(math.floor(r.use.x - r.use.size / 2), math.floor(r.use.y - r.use.size / 2 - 3))
	else
		buffBox.AnchorPoint, buffBox.Position = Vector2.new(1, 1), UDim2.fromOffset(w - 12, h - 124 - PCS)
	end
end

local function refresh()
	local list, on = bag(), show()
	local parts = { tostring(on), tostring(Hud.touch), tostring(current) }
	for _, x in list do
		table.insert(parts, x.id .. x.n)
	end
	local s = table.concat(parts, "|")
	if s == sign then
		return
	end
	sign = s
	layout()
	for i, b in slots do
		b.Visible = on and not Hud.touch and list[i] ~= nil
		fill(b, list[i], PCS)
	end
	local i = pick()
	local many = 0
	for _, x in list do
		many += D.KINDS[x.id].tu and 0 or 1
	end
	useBtn.Visible = on and Hud.touch and i ~= nil
	swapBtn.Visible = on and Hud.touch and many > 1
	fill(useBtn, i and list[i], useBtn.Size.X.Offset)
	sign = table.concat({ s }, "") -- pick có thể vừa đổi món, lần sau vẽ lại cũng không sao
end

-- đồng hồ của món đang có tác dụng: chấm màu + số giây
local function buffs()
	local now, n = ctx.now(), 0
	for _, id in D.BUFFS do
		local till = ctx.me:GetAttribute("Dung_" .. id)
		local left = till and till - now or 0
		local t = buffBox:FindFirstChild(id)
		if left > 0 and RunView.stage ~= "lobby" then
			if not t then
				t = Hud.text({ Name = id, Size = UDim2.fromOffset(46, 20), TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Hud.rgb(COLOR[id]), TextStrokeTransparency = 0.2 }, buffBox)
				V.icon(t, id, 0, 0, 20)
				Hud.new("UIPadding", { PaddingLeft = UDim.new(0, 0) }, t)
				local num = Hud.text({ Name = "Giay", Position = UDim2.fromOffset(21, 0), Size = UDim2.fromOffset(26, 20), TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Hud.rgb(COLOR[id]), TextStrokeTransparency = 0.2 }, t)
				num.Text = ""
				t.Text = ""
			end
			t.Position = UDim2.fromOffset(n * 50, 0)
			t.Giay.Text = tostring(math.ceil(left))
			n += 1
		elseif t then
			t:Destroy()
		end
	end
end

-- ===== hình trên map =====
local function bodyOf(userId: number): BasePart?
	local p = Players:GetPlayerByUserId(userId)
	local root = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
	return root and root:IsA("BasePart") and root or nil
end

local function loose(id: string): Model?
	local src = art(id)
	if id == "riu" then -- rìu đang bay của Rìu Đôi
		local kho = ReplicatedStorage.DoHoa:FindFirstChild("VuKhiMap12")
		src = kho and kho:FindFirstChild("RiuBay")
	end
	local m = src and src:Clone()
	if not m then
		m = Instance.new("Model")
		local p = Instance.new("Part")
		p.Size, p.Color, p.Material, p.Parent = Vector3.new(0.8, 0.8, 0.8), Hud.rgb(COLOR[id]), Enum.Material.Neon, m
	end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow = true, false, false, false, false
		end
	end
	return m
end

local function burst(d)
	local at = Vector3.new(d.x, d.y + 1, d.z)
	ctx.Fx.play("SongDat", at, false)
	ctx.Fx.play("LuaRoi", at, "BomNo")
	local ball = Instance.new("Part")
	ball.Shape, ball.Anchored, ball.CanCollide, ball.CanQuery, ball.CanTouch, ball.CastShadow = Enum.PartType.Ball, true, false, false, false, false
	ball.Material, ball.Color, ball.Position = Enum.Material.Neon, Color3.fromRGB(255, 140, 60), at
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Parent = ball.Color, 28, 4, ball
	ball.Parent = workspace
	task.spawn(function()
		local t0 = os.clock()
		while true do
			local u = (os.clock() - t0) / 0.38
			if u >= 1 then
				break
			end
			local s = 2 + (d.r * 2 - 2) * (1 - (1 - u) ^ 3)
			ball.Size, ball.Transparency, light.Brightness = Vector3.one * s, 0.25 + 0.75 * u, 4 * (1 - u)
			task.wait()
		end
		ball:Destroy()
	end)
	local root = ctx.root()
	if root and (root.Position - at).Magnitude < 40 then
		ctx.Fx.kick(0.3)
	end
end

-- đầu lâu mồi nằm dưới đất: nảy nhẹ, có quầng sáng cho biết còn tác dụng
local function bait(d)
	local at = Vector3.new(d.x, d.y + 0.8, d.z)
	local m = loose("dau")
	local ring = ctx.Fx.ring(Vector3.new(d.x, d.y, d.z), 3)
	m.Parent = workspace
	ctx.Fx.play("DoThuong", at, "DauLau")
	task.spawn(function()
		local t0 = os.clock()
		while os.clock() - t0 < d.secs do
			local t = os.clock() - t0
			m:PivotTo(CFrame.new(at + Vector3.new(0, math.abs(math.sin(t * 7)) * 0.7, 0)) * CFrame.Angles(0, t * 3, 0))
			ctx.Fx.ringAt(ring, Vector3.new(d.x, d.y, d.z), 3, 1 - t / d.secs)
			task.wait()
		end
		ctx.Fx.ringOff(ring)
		m:Destroy()
	end)
end

local function onFx(d)
	if d.kind == "nem" then
		local m = loose(d.id)
		if m then
			m.Parent = workspace
			table.insert(flying, { m = m, from = Vector3.new(d.x, d.y, d.z), to = Vector3.new(d.tx, d.ty, d.tz), t0 = os.clock(), secs = d.secs, arc = (d.id == "dao" or d.id == "riu") and 0 or 5, xoay = d.id == "riu" and math.pi * 2 or nil })
		end
	elseif d.kind == "no" then
		burst(d)
	elseif d.kind == "sanh" then
		ctx.Fx.play("NeBui", Vector3.new(d.x, d.y + 1, d.z), "VoSanh")
	elseif d.kind == "dau" then
		bait(d)
	elseif d.kind == "uong" then
		local root = bodyOf(d.userId)
		if root then
			ctx.Fx.play(d.id == "suong" and "DoThuong" or "HoiMau", root.Position, d.id ~= "suong" and "UongBinh" or nil)
		end
	end
end

local function fly()
	for i = #flying, 1, -1 do
		local f = flying[i]
		local u = (os.clock() - f.t0) / f.secs
		if u >= 1 or not f.m.Parent then
			f.m:Destroy()
			table.remove(flying, i)
		else
			local at = f.from:Lerp(f.to, u) + Vector3.new(0, f.arc * 4 * u * (1 - u), 0)
			local cf = CFrame.lookAt(at, at + (f.to - f.from))
			f.m:PivotTo(f.xoay and cf * CFrame.Angles(-u * f.xoay, 0, 0) or f.arc > 0 and cf * CFrame.Angles(-u * 9, 0, 0) or cf * CFrame.Angles(math.rad(-90), 0, 0))
		end
	end
end

function V.start(c, bagUi)
	ctx, U, Hud, Lang, Theme = c, bagUi, c.Hud, c.Lang, c.Theme
	channel = c.Net.channel("DoCap")
	build()
	for i, key in KEYS do
		U.action("DungDo" .. i, 850, { key }, function()
			if game:GetService("UserInputService"):GetFocusedTextBox() == nil then
				use(i)
			end
		end)
	end
	-- tay cầm: DPad trái dùng, DPad phải đổi món
	U.action("DungDoTay", 850, { Enum.KeyCode.DPadLeft }, function()
		local i = pick()
		if i then
			use(i)
		end
	end)
	U.action("DoiDoTay", 850, { Enum.KeyCode.DPadRight }, function()
		if not U.isOpen() then
			cycle()
		end
	end)
	channel.on(function(name, d)
		if name == "fx" then
			onFx(d)
		elseif name == "da dung" then
			coolTill = os.clock() + D.COOL - 0.1
		end
	end)
	Hud.root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		sign = ""
	end)
	Hud.G.nghe(function()
		sign = ""
	end)
	local tick = 0
	RunService.Heartbeat:Connect(function(dt)
		fly()
		tick += dt
		if tick >= 0.1 then
			tick = 0
			refresh()
			buffs()
			local dim = os.clock() < coolTill and 7 / 15 or 0 -- chờ dùng lại: nền trong 0,25 thành 0,6
			for _, b in slots do
				Hud.G.mo(b, dim)
			end
			Hud.G.mo(useBtn, dim)
		end
	end)
end

-- cho autotest
function V.debug()
	return { slots = slots, use = useBtn, swap = swapBtn, buffs = buffBox, press = use, cycle = cycle, current = function() return current end }
end

return V
