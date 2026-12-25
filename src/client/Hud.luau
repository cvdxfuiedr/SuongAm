-- Giao diện: máu, thể lực, bình, thanh boss, nút cảm ứng, bảng thử. Màu ở Shared/Theme.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Theme = require(Shared.Theme)
local Touch = require(Shared.TouchLayout)
local C = require(Shared.CombatConfig)
local Lang = require(Shared.Lang)
Lang.code = Lang.pick(game:GetService("LocalizationService").RobloxLocaleId, Players.LocalPlayer.LocaleId)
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
-- chữ cố định: nhớ lại để đổi được thứ tiếng
local labels = {}
local function say(t, key: string)
	labels[t] = key
	t.Text = Lang.get(key)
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

H.rgb, H.new, H.text, H.say, H.bar, H.FONT = rgb, new, text, say, bar, FONT -- cho các phần giao diện khác dùng chung

local gui = new("ScreenGui", { Name = "Hud", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, Players.LocalPlayer:WaitForChild("PlayerGui"))
H.gui = gui
local root = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Name = "Goc" }, gui)
H.root = root

local _, hp = bar(root, UDim2.fromOffset(12, 10), UDim2.new(0.24, 0, 0, 16), Theme.MAU)
local _, st = bar(root, UDim2.fromOffset(12, 32), UDim2.new(0.2, 0, 0, 10), Theme.THE_LUC)
local flask = text({ Position = UDim2.fromOffset(12, 46), Size = UDim2.new(0.24, 0, 0, 20), TextXAlignment = Enum.TextXAlignment.Left, TextSize = 15 }, root)

local bossBox = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 6), Size = UDim2.new(0.42, 0, 0, 44), BackgroundTransparency = 1 }, root)
local bossName = text({ Size = UDim2.new(1, 0, 0, 18), TextSize = 15, Text = "" }, bossBox)
local _, bhp = bar(bossBox, UDim2.fromOffset(0, 20), UDim2.new(1, 0, 0, 14), Theme.BOSS)
local _, bpo = bar(bossBox, UDim2.new(0.15, 0, 0, 38), UDim2.new(0.7, 0, 0, 5), Theme.DIEM_TRU)

local banner = text({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.34), Size = UDim2.new(0.7, 0, 0, 54), TextScaled = true, TextTransparency = 1, TextStrokeTransparency = 1 }, root)
new("UITextSizeConstraint", { MaxTextSize = 32, MinTextSize = 16 }, banner)
H.bannerLabel = banner
-- H.hasMates: MateView báo đang có khung đồng đội
function H.placeBanner()
	local s = root.AbsoluteSize
	local b = Touch.banner(s.X, s.Y, H.hasMates == true)
	banner.Position, banner.Size = UDim2.fromOffset(b.x + b.w / 2, b.y + b.h / 2), UDim2.fromOffset(b.w, b.h)
end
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
for _, name in { "Danh", "Ne", "Do", "Khoa", "Binh", "Doi" } do
	local b = text({ Name = name, AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 0.25, BackgroundColor3 = rgb(name == "Danh" and Theme.NUT_CHINH or Theme.NUT), AutoButtonColor = true, TextSize = 14, Visible = false }, root, "TextButton")
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, b)
	new("UIStroke", { Color = rgb(Theme.VIEN), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
	H.buttons[name] = say(b, "BTN_" .. name)
end
-- gợi ý phím trên PC
local keys = say(text({ Name = "GoiYPhim", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8), Size = UDim2.new(0.94, 0, 0, 20), TextScaled = true, TextTransparency = 0.2 }, root), "KEYS")
new("UITextSizeConstraint", { MaxTextSize = 14, MinTextSize = 8 }, keys)
function H.layout(w: number, h: number)
	keys.Visible = not H.touch and not H.hideKeys
	H.placeBanner()
	for name, r in Touch.layout(w, h) do
		local b = H.buttons[name]
		b.Position, b.Size, b.Visible = UDim2.fromOffset(r.x, r.y), UDim2.fromOffset(r.size, r.size), H.touch and not H.hideKeys
	end
end
local function relayout()
	H.layout(root.AbsoluteSize.X, root.AbsoluteSize.Y)
end
root:GetPropertyChangedSignal("AbsoluteSize"):Connect(relayout)
relayout()
-- bảng tổng kết hiện thì cất nút đánh đi
function H.showKeys(on: boolean)
	H.hideKeys = not on
	relayout()
end

-- bảng thử: trễ giả + chơi lại
function H.devPanel(onLag, onAgain, onBoss)
	-- thu lại thành 1 nút cạnh bản đồ nhỏ, bấm mới mở ra
	local open = text({ Name = "MoBangThu", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -116, 0, 6), Size = UDim2.fromOffset(44, 44), Text = "DEV", TextSize = 13, BackgroundTransparency = 0.5, BackgroundColor3 = rgb(Theme.NUT) }, root, "TextButton")
	new("UICorner", { CornerRadius = UDim.new(0, 8) }, open)
	local box = new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -116, 0, 54), Size = UDim2.fromOffset(118, 140), BackgroundTransparency = 1, Visible = false, ZIndex = 15 }, root)
	open.Activated:Connect(function()
		box.Visible = not box.Visible
	end)
	new("UIListLayout", { Padding = UDim.new(0, 4), HorizontalAlignment = Enum.HorizontalAlignment.Right }, box)
	local function btn(label)
		local b = text({ Size = UDim2.fromOffset(118, 44), Text = label, TextSize = 14, BackgroundTransparency = 0.35, BackgroundColor3 = rgb(Theme.NUT) }, box, "TextButton")
		new("UICorner", { CornerRadius = UDim.new(0, 8) }, b)
		return b
	end
	local steps, i = { 0, 80, 150, 250 }, 1
	local lag, again, toBoss = btn(Lang.get("DEV_LAG", 0)), say(btn(""), "DEV_AGAIN"), say(btn(""), "DEV_BOSS")
	toBoss.Activated:Connect(onBoss)
	lag.Activated:Connect(function()
		i = i % #steps + 1
		lag.Text = Lang.get("DEV_LAG", steps[i])
		onLag(steps[i] / 1000)
	end)
	again.Activated:Connect(onAgain)
	H.dev = box
	H.lagText = function()
		lag.Text = Lang.get("DEV_LAG", steps[i])
	end
end

function H.setLang(code: string)
	Lang.code = code
	for t, key in labels do
		t.Text = Lang.get(key)
	end
	if H.lagText then
		H.lagText()
	end
end

function H.update(f, boss)
	hp.Size = UDim2.fromScale(math.clamp(f.hp / f.hpMax, 0, 1), 1)
	st.Size = UDim2.fromScale(math.clamp(f.stamina / C.STAMINA, 0, 1), 1)
	flask.Text = Lang.get("FLASKS", f.flasks)
	bhp.Size = UDim2.fromScale(math.clamp(boss.hp / boss.maxHp, 0, 1), 1)
	bpo.Size = UDim2.fromScale(math.clamp(boss.poise / boss.cfg.POISE, 0, 1), 1)
	if labels[bossName] ~= "BOSS_" .. boss.id then
		say(bossName, "BOSS_" .. boss.id)
	end
	bossBox.Visible = boss.state ~= "none"
end

return H
