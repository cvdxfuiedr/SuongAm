-- Giao diện: máu, thể lực, bình, thanh boss, nút cảm ứng, bảng thử. Màu ở Shared/Theme.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Theme = require(Shared.Theme)
local Touch = require(Shared.TouchLayout)
local C = require(Shared.CombatConfig)
local B = require(Shared.BossConfig)
local H = { buttons = {}, touch = UserInputService.TouchEnabled }
local FONT = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold)

local function rgb(t)
	return Color3.fromRGB(t[1], t[2], t[3])
end
local function new(class, props, parent)
	local i = Instance.new(class)
	for k, v in props do
		i[k] = v
	end
	i.Parent = parent
	return i
end
local function text(props, parent, class)
	local t = new(class or "TextLabel", { BackgroundTransparency = 1, FontFace = FONT, TextColor3 = rgb(Theme.CHU), TextSize = 16, TextStrokeTransparency = 0.6 }, parent)
	for k, v in props do
		t[k] = v
	end
	return t
end
local function bar(parent, pos, size, color)
	local f = new("Frame", { Position = pos, Size = size, BackgroundColor3 = rgb(Theme.NEN), BackgroundTransparency = 0.25, BorderSizePixel = 0 }, parent)
	new("UICorner", { CornerRadius = UDim.new(0, 4) }, f)
	new("UIStroke", { Color = rgb(Theme.VIEN), Transparency = 0.4 }, f)
	local fill = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(color), BorderSizePixel = 0 }, f)
	new("UICorner", { CornerRadius = UDim.new(0, 4) }, fill)
	return f, fill
end

local gui = new("ScreenGui", { Name = "Hud", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, Players.LocalPlayer:WaitForChild("PlayerGui"))
H.gui = gui
local root = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Name = "Goc" }, gui)
H.root = root

local _, hp = bar(root, UDim2.fromOffset(12, 10), UDim2.new(0.24, 0, 0, 16), Theme.MAU)
local _, st = bar(root, UDim2.fromOffset(12, 32), UDim2.new(0.2, 0, 0, 10), Theme.THE_LUC)
local flask = text({ Position = UDim2.fromOffset(12, 46), Size = UDim2.new(0.24, 0, 0, 20), TextXAlignment = Enum.TextXAlignment.Left, TextSize = 15 }, root)

local bossBox = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 6), Size = UDim2.new(0.42, 0, 0, 44), BackgroundTransparency = 1 }, root)
text({ Size = UDim2.new(1, 0, 0, 18), Text = B.NAME, TextSize = 15 }, bossBox)
local _, bhp = bar(bossBox, UDim2.fromOffset(0, 20), UDim2.new(1, 0, 0, 14), Theme.BOSS)
local _, bpo = bar(bossBox, UDim2.new(0.15, 0, 0, 38), UDim2.new(0.7, 0, 0, 5), Theme.DIEM_TRU)

local banner = text({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.34), Size = UDim2.new(0.6, 0, 0, 54), TextSize = 32, TextTransparency = 1, TextStrokeTransparency = 1 }, root)
local bannerId = 0
function H.banner(msg: string, secs: number, color)
	bannerId += 1
	local id = bannerId
	banner.Text, banner.TextColor3 = msg, rgb(color or Theme.CHU)
	banner.TextTransparency, banner.TextStrokeTransparency = 0, 0.4
	task.delay(secs, function()
		if id == bannerId then
			banner.TextTransparency, banner.TextStrokeTransparency = 1, 1
		end
	end)
end

local lockDot = new("BillboardGui", { Size = UDim2.fromOffset(14, 14), AlwaysOnTop = true, Enabled = false }, gui)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(Theme.CHU), BorderSizePixel = 0 }, lockDot))
local lockPart = new("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one }, workspace)
lockDot.Adornee = lockPart
function H.lock(pos: Vector3?)
	lockDot.Enabled = pos ~= nil
	if pos then
		lockPart.CFrame = CFrame.new(pos)
	end
end

-- nút cảm ứng (gắn với hành động trong Controls)
local LABEL = { Danh = "ĐÁNH", Ne = "NÉ", Do = "ĐỠ", Khoa = "KHÓA", Binh = "BÌNH" }
for name, label in LABEL do
	local b = text({ Name = name, AnchorPoint = Vector2.new(0.5, 0.5), Text = label, BackgroundTransparency = 0.25, BackgroundColor3 = rgb(name == "Danh" and Theme.NUT_CHINH or Theme.NUT), AutoButtonColor = true, TextSize = 14, Visible = false }, root, "TextButton")
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, b)
	new("UIStroke", { Color = rgb(Theme.VIEN), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
	H.buttons[name] = b
end
function H.layout(w: number, h: number)
	for name, r in Touch.layout(w, h) do
		local b = H.buttons[name]
		b.Position, b.Size, b.Visible = UDim2.fromOffset(r.x, r.y), UDim2.fromOffset(r.size, r.size), H.touch
	end
end
local function relayout()
	H.layout(root.AbsoluteSize.X, root.AbsoluteSize.Y)
end
root:GetPropertyChangedSignal("AbsoluteSize"):Connect(relayout)
relayout()

-- gợi ý phím trên PC
if not H.touch then
	text({ AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8), Size = UDim2.new(0.9, 0, 0, 20), TextSize = 14, TextTransparency = 0.2,
		Text = "Chuột trái: đánh (giữ: đòn nặng)  ·  Shift: né  ·  F: đỡ  ·  R: bình máu  ·  Q: khóa mục tiêu  ·  Cách: nhảy" }, root)
end

-- bảng thử: trễ giả + chơi lại
function H.devPanel(onLag, onAgain)
	local box = new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 6), Size = UDim2.fromOffset(118, 94), BackgroundTransparency = 1 }, root)
	new("UIListLayout", { Padding = UDim.new(0, 4), HorizontalAlignment = Enum.HorizontalAlignment.Right }, box)
	local function btn(label)
		local b = text({ Size = UDim2.fromOffset(118, 44), Text = label, TextSize = 14, BackgroundTransparency = 0.35, BackgroundColor3 = rgb(Theme.NUT) }, box, "TextButton")
		new("UICorner", { CornerRadius = UDim.new(0, 8) }, b)
		return b
	end
	local steps, i = { 0, 80, 150, 250 }, 1
	local lag, again = btn("Trễ giả: 0 ms"), btn("Đánh lại")
	lag.Activated:Connect(function()
		i = i % #steps + 1
		lag.Text = ("Trễ giả: %d ms"):format(steps[i])
		onLag(steps[i] / 1000)
	end)
	again.Activated:Connect(onAgain)
	H.dev = box
end

function H.update(f, boss)
	hp.Size = UDim2.fromScale(math.clamp(f.hp / C.HP, 0, 1), 1)
	st.Size = UDim2.fromScale(math.clamp(f.stamina / C.STAMINA, 0, 1), 1)
	flask.Text = ("Bình máu: %d"):format(f.flasks)
	bhp.Size = UDim2.fromScale(math.clamp(boss.hp / boss.maxHp, 0, 1), 1)
	bpo.Size = UDim2.fromScale(math.clamp(boss.poise / B.POISE, 0, 1), 1)
	bossBox.Visible = boss.state ~= "none"
end

return H
