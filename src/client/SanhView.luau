-- Sảnh, bình minh, trại nghỉ, lò kính trên máy người chơi: dòng trên đầu màn, biển chỉ chỗ, bảng "lo" và "bia" (vẽ bằng BagUi).
-- Server gửi kênh "Sanh"; số người trong vòng cổng và ai đã sẵn sàng nằm ở thuộc tính của workspace / Player.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Shared = game:GetService("ReplicatedStorage").Shared
local K = require(Shared.KinhLogic)
local BagUi = require(script.Parent.BagUi)
local RunView = require(script.Parent.RunView)

local V = {}
local ctx, Hud, Lang, Theme, channel
local kho = { state = "tai", xu = 0, kinh = {}, deo = {}, kl = { tran = 0, xa = 0, trum = 0 } } -- gói "kho" mới nhất
local strip, hint, goBtn, dawn, coins
local signs = {} -- { chữ, key }
local prompts = {} -- { ProximityPrompt, tên key }
local board -- 3 dòng trên bia đá
local lang, slowAt, demo = nil, 0, nil
local listY = 0 -- chỗ đang cuộn của danh sách mảnh

local COLOR = { ["do"] = { 226, 86, 84 }, lam = { 104, 152, 238 }, luc = { 104, 196, 132 }, vang = { 240, 186, 84 } }
local STRIP = { y = 6, h = 44 } -- chỗ của đồng hồ sương, lúc này đang tắt

local FAKE = { state = "tam", xu = 99999, kinh = {}, deo = { 1, 2, 3 }, kl = { tran = 9999, xa = 3, trum = 9999 } }
for i = 1, 8 do
	FAKE.kinh[i] = { i = i, f = { { "giap", 2 }, { "theluc", 1 }, { "nere", 1 } } }
end

-- chỉ gán khi đổi
local function set(i: Instance, prop: string, v: any)
	if (i :: any)[prop] ~= v then
		(i :: any)[prop] = v
	end
end

local function fxLine(m): string
	local out = {}
	for _, e in K.fx(m) do
		table.insert(out, BagUi.fxText(e.fx, e.val))
	end
	return table.concat(out, "  ·  ")
end

-- ===== bảng lò kính =====
local function drawForge(panel, w: number, h: number, isDemo: boolean?)
	local d = isDemo and FAKE or kho
	local lab, btn, box = BagUi.lab, BagUi.btn, BagUi.box
	local function send(...)
		if not isDemo then
			channel.send(...)
		end
	end
	lab(panel, w - 52 - 138, 4, 130, 44, Lang.get("XU", d.xu), 16, Theme.DIEM_TRU, Enum.TextXAlignment.Right)
	local top, sw = 54, 216
	local bh = h - top - 8
	local left = box(panel, 8, top, sw, bh)
	if d.state == "tai" then
		lab(left, 10, 10, sw - 20, 60, Lang.get("LO_DANG_TAI"), 14)
		return
	end
	-- trái: 3 ô đang đeo (hiệu ứng đọc ở danh sách, mảnh đang đeo xếp trên cùng) + nút thổi
	lab(left, 8, 3, sw - 16, 18, Lang.get("LO_DEO", #d.deo, K.WORN), 13)
	for i = 1, K.WORN do
		local m = K.find(d, d.deo[i])
		local y = 23 + (i - 1) * 47
		if m then
			local b = btn(left, "ODeo" .. i, 8, y, sw - 16, 44, Lang.get("KINH_" .. K.color(m)), "thuong", function()
				send("deo", m.i)
			end)
			b.TextColor3 = Hud.rgb(COLOR[K.color(m)])
		else
			local e = box(left, 8, y, sw - 16, 44)
			lab(e, 6, 0, sw - 28, 44, Lang.get("LO_O_TRONG"), 13, nil, Enum.TextXAlignment.Center)
		end
	end
	local full, short = #d.kinh >= K.MAX, K.FORGE - d.xu
	btn(left, "Thoi", 8, bh - 56, sw - 16, 48, full and Lang.get("LO_DAY", K.MAX) or short > 0 and Lang.get("LO_THIEU", short) or Lang.get("LO_THOI", K.FORGE), (full or short > 0) and "tat" or "chinh", function()
		listY = 0 -- mảnh mới nằm trên cùng
		send("thoi")
	end)
	-- phải: danh sách mảnh, đang đeo xếp trước rồi tới mảnh mới nhất
	local x, lw = 16 + sw, w - sw - 24
	local y, lh = top, bh
	if d.state == "tam" then
		lab(panel, x, top, lw, 20, Lang.get("LO_TAM"), 13, Theme.MAU_CHU)
		y, lh = top + 22, bh - 22
	end
	if #d.kinh == 0 then
		lab(panel, x + 6, y + 10, lw - 12, 80, Lang.get("LO_CHUA_CO"), 15)
		return
	end
	local list = table.clone(d.kinh)
	table.sort(list, function(a, b)
		local wa, wb = table.find(d.deo, a.i) ~= nil, table.find(d.deo, b.i) ~= nil
		if wa ~= wb then
			return wa
		end
		return a.i > b.i
	end)
	local rowH = 56
	local scroll = Hud.new("ScrollingFrame", {
		Name = "DanhSach", Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(lw, lh), CanvasSize = UDim2.fromOffset(0, #list * rowH - 6), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 6, ScrollBarImageColor3 = Hud.rgb(Theme.VIEN), ScrollingDirection = Enum.ScrollingDirection.Y,
	}, panel)
	scroll.CanvasPosition = Vector2.new(0, listY)
	scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		listY = scroll.CanvasPosition.Y
	end)
	local bw = 76
	local tw = lw - 10 - bw * 2 - 32
	for n, m in list do
		local worn, color = table.find(d.deo, m.i) ~= nil, COLOR[K.color(m)]
		local f = box(scroll, 1, (n - 1) * rowH + 1, lw - 10, rowH - 7, worn and Theme.DIEM_TRU or nil)
		Hud.new("Frame", { Position = UDim2.fromOffset(5, 6), Size = UDim2.fromOffset(5, rowH - 19), BackgroundColor3 = Hud.rgb(color), BorderSizePixel = 0 }, f)
		lab(f, 16, 2, tw, 16, Lang.get("KINH_" .. K.color(m)), 14, color)
		lab(f, 16, 18, tw, 30, fxLine(m), 13)
		local can = worn or #d.deo < K.WORN
		btn(f, "Deo" .. m.i, lw - 10 - bw * 2 - 10, 2.5, bw, 44, Lang.get(worn and "N_THAO" or can and "N_DEO" or "N_DU", K.WORN), can and (worn and "thuong" or "chinh") or "tat", function()
			send("deo", m.i)
		end)
		local sure = 0
		btn(f, "Nau" .. m.i, lw - 10 - bw - 5, 2.5, bw, 44, Lang.get("N_NAU", K.meltValue(m)), worn and "tat" or "thuong", function(b)
			if os.clock() < sure then
				sure = 0
				send("nau", m.i)
				return
			end
			sure = os.clock() + 2.5
			b.Text = Lang.get("N_NAU_CHAC") -- nấu là mất: phải bấm lần nữa
			task.delay(2.5, function()
				if b.Parent and os.clock() >= sure then
					b.Text = Lang.get("N_NAU", K.meltValue(m))
				end
			end)
		end)
	end
end

local function forgeSign(isDemo: boolean?): string
	local d = isDemo and FAKE or kho
	local t = { d.state, d.xu, table.concat(d.deo, ",") }
	for _, m in d.kinh do
		table.insert(t, m.i)
	end
	return table.concat(t, "|")
end

-- ===== bia đá =====
local function records(d)
	return {
		{ Lang.get("KL_TRAN"), tostring(d.kl.tran) },
		{ Lang.get("KL_XA"), Lang.get("KL_XA_SO", d.kl.xa) },
		{ Lang.get("KL_TRUM"), Lang.get("KL_LAN", d.kl.trum) },
	}
end

local function drawStele(panel, w: number, _h: number, isDemo: boolean?)
	for i, r in records(isDemo and FAKE or kho) do
		local f = BagUi.box(panel, 12, 54 + (i - 1) * 50, w - 24, 44)
		BagUi.lab(f, 12, 0, w * 0.55, 44, r[1], 16)
		BagUi.lab(f, w * 0.55 + 16, 0, w * 0.45 - 52, 44, r[2], 18, Theme.DIEM_TRU, Enum.TextXAlignment.Right)
	end
end

-- ===== dựng 1 lần =====
local function buildStrip()
	strip = Hud.new("Frame", { Name = "DongSanh", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, STRIP.y), Size = UDim2.new(0.42, 0, 0, STRIP.h), BackgroundColor3 = Hud.rgb(Theme.NEN), BackgroundTransparency = 0.3, BorderSizePixel = 0, Visible = false }, Hud.root)
	Hud.new("UICorner", { CornerRadius = UDim.new(0, 6) }, strip)
	hint = BagUi.lab(strip, 8, 2, 10, STRIP.h - 4, "", 17, Theme.KET_LIEU, Enum.TextXAlignment.Center)
	hint.Name = "ChuSanh"
	goBtn = BagUi.btn(strip, "DiLuon", 0, 0, 108, 44, "", "chinh", function()
		if not demo then
			channel.send("di")
		end
	end)
	goBtn.AnchorPoint, goBtn.Position = Vector2.new(1, 0), UDim2.fromScale(1, 0)
	goBtn.Visible = false
	-- lúc bình minh tên boss vừa hạ còn nằm trên đầu màn: dòng này nằm ngay dưới
	dawn = BagUi.lab(Hud.root, 0, 53, 10, 21, "", 16, Theme.KET_LIEU, Enum.TextXAlignment.Center)
	dawn.Name = "ChuBinhMinh"
	dawn.AnchorPoint, dawn.Position, dawn.Size = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 53), UDim2.new(0.42, 0, 0, 21)
	dawn.Visible = false
	coins = BagUi.lab(Hud.root, 12, 74, 200, 24, "", 16, Theme.DIEM_TRU) -- ở sảnh dòng cấp + TÚI đang ẩn
	coins.Name = "XuSanh"
	coins.Visible = false
end

local function sign(at: CFrame, up: number, key: string, color)
	local part = Hud.new("Part", { Name = "Bien", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one, CFrame = at + Vector3.new(0, up, 0) }, workspace)
	local g = Hud.new("BillboardGui", { Size = UDim2.fromOffset(170, 26), MaxDistance = 75, LightInfluence = 0, Adornee = part }, part)
	local t = Hud.text({ Size = UDim2.fromScale(1, 1), TextScaled = true, TextColor3 = Hud.rgb(color or Theme.CHU) }, g)
	Hud.new("UITextSizeConstraint", { MaxTextSize = 19 }, t)
	table.insert(signs, { t, key })
end

local function decorate()
	local model = workspace:WaitForChild("Sanh", 10)
	local moc = model and model:WaitForChild("Moc", 5)
	local function mark(name: string): CFrame?
		local p = moc and moc:FindFirstChild(name)
		return p and p:IsA("BasePart") and p.CFrame or nil
	end
	for _, s in { { "CongTran", 8, "S_BIEN_CONG", Theme.KET_LIEU }, { "LoKinh", 9, "S_BIEN_LO" }, { "NguoiRom", 8.5, "S_BIEN_ROM" }, { "BiaDa", 12.4, "S_BIEN_BIA" } } do
		local at = mark(s[1])
		if at then
			sign(at, s[2], s[3], s[4])
		end
	end
	local face = model and model:FindFirstChild("MatBia", true)
	if face and face:IsA("BasePart") then
		local g = Hud.new("SurfaceGui", { Name = "ChuBia", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 40, LightInfluence = 0.2 }, face)
		board = {}
		for i = 1, 3 do
			board[i] = Hud.text({ Position = UDim2.fromScale(0.06, 0.05 + (i - 1) * 0.31), Size = UDim2.fromScale(0.88, 0.28), TextScaled = true, TextWrapped = true, TextColor3 = Hud.rgb(Theme.DIEM_TRU) }, g)
			Hud.new("UITextSizeConstraint", { MaxTextSize = 30 }, board[i])
		end
	end
	local fog = model and model:FindFirstChild("ManSuong", true) or nil
	for _, d in model and model:GetDescendants() or {} do
		fog = fog or d.Name:match("^ManSuong_") and d:IsA("BasePart") and d or nil
	end
	if fog then -- màn sương ở cổng thở nhẹ
		TweenService:Create(fog, TweenInfo.new(2.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.68 }):Play()
	end
	lang = nil -- có thêm chữ cần điền
end

local function relabel()
	lang = Lang.code
	for _, s in signs do
		s[1].Text = Lang.get(s[2])
	end
	for _, p in prompts do
		p[1].ActionText, p[1].ObjectText = Lang.get(p[2]), Lang.get(p[2] .. "_TEN")
	end
	if board then
		for i, r in records(kho) do
			board[i].Text = r[1] .. "\n" .. r[2]
		end
	end
end

local function ready()
	if RunView.stage == "camp" and not demo and UserInputService:GetFocusedTextBox() == nil then
		channel.send("di")
	end
end

function V.start(c)
	ctx, Hud, Lang, Theme = c, c.Hud, c.Lang, c.Theme
	buildStrip()
	BagUi.add("lo", { 760, 420 }, "T_LO", drawForge, forgeSign)
	BagUi.add("bia", { 420, 214 }, "T_BIA", drawStele, function(isDemo)
		return table.concat({ isDemo and "demo" or "", kho.kl.tran, kho.kl.xa, kho.kl.trum }, "|")
	end)
	task.spawn(decorate)
	for name, key in { NeoLoKinh = "P_LO", NeoBiaDa = "P_BIA" } do
		task.spawn(function()
			local neo = workspace:WaitForChild(name, 20)
			local pr = neo and neo:WaitForChild("ProximityPrompt", 5)
			if pr then
				table.insert(prompts, { pr, key })
				lang = nil
			end
		end)
	end
	local action = Instance.new("InputContext")
	action.Name = "SanSang"
	local a = Instance.new("InputAction")
	a.Name, a.Type = "SanSang", Enum.InputActionType.Bool
	for _, key in { Enum.KeyCode.G, Enum.KeyCode.DPadLeft } do
		local b = Instance.new("InputBinding")
		b.KeyCode, b.Parent = key, a
	end
	a.Pressed:Connect(function()
		if not BagUi.isOpen() then
			ready()
		end
	end)
	a.Parent = action
	action.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	channel = c.Net.channel("Sanh")
	channel.on(function(what, d)
		if what == "kho" then
			kho = d
			lang = nil
			if BagUi.isOpen() then
				BagUi.refresh()
			end
		elseif what == "moi" then
			BagUi.toast(Lang.get("TB_KINH", Lang.get("KINH_" .. K.color(d)), fxLine(d)), COLOR[K.color(d)])
		elseif what == "nau" then
			BagUi.toast(Lang.get("TB_NAU", d), Theme.DIEM_TRU)
		elseif what == "mo" and ctx.me:GetAttribute("Guc") ~= true then
			listY = 0
			BagUi.open(d)
		end
	end)
	channel.send("san sang")
end

-- ===== mỗi nhịp =====
local function show(text: string?, button: string?, on: boolean?)
	set(strip, "Visible", text ~= nil)
	if not text then
		return
	end
	set(hint, "Text", text)
	set(goBtn, "Visible", button ~= nil)
	set(hint, "Size", UDim2.new(1, button and -124 or -16, 0, STRIP.h - 4))
	if button then
		set(goBtn, "Text", button)
		set(goBtn, "BackgroundColor3", Hud.rgb(on and Theme.NUT or Theme.NUT_CHINH))
	end
end

local function goText(on: boolean): string
	return Lang.get(on and "S_THOI" or Hud.touch and "S_DI" or "S_DI_PHIM")
end

function V.step(now: number, _dt: number)
	if not channel or now < slowAt then
		return
	end
	slowAt = now + 0.1
	if lang ~= Lang.code then
		relabel()
	end
	local stage = demo or RunView.stage
	local left = math.max(0, math.ceil((RunView.nextAt or now) - now))
	set(dawn, "Visible", stage == "dawn")
	set(coins, "Visible", stage == "lobby")
	if demo then
		return
	end
	if stage == "lobby" then
		set(coins, "Text", Lang.get(kho.state == "tai" and "LO_DANG_TAI" or "XU", kho.xu))
		local n, total, till = workspace:GetAttribute("CongTrong") or 0, workspace:GetAttribute("CongTong") or 1, workspace:GetAttribute("CongLuc") or 0
		if n > 0 and till > 0 then
			show(Lang.get(n >= total and "S_TRONG" or "S_CHO", n, total, math.max(0, math.ceil(till - now))))
		else
			show(Lang.get("S_MOI"))
		end
	elseif stage == "camp" then
		local all, n = Players:GetPlayers(), 0
		for _, p in all do
			n += p:GetAttribute("SanSang") == true and 1 or 0
		end
		local mine = ctx.me:GetAttribute("SanSang") == true
		show(#all > 1 and Lang.get("S_TRAI_NHOM", left, n, #all) or Lang.get("S_TRAI", left), goText(mine), mine)
	else
		show(nil)
		if stage == "dawn" then
			set(dawn, "Text", Lang.get("S_BINH_MINH", left))
		end
	end
end

-- autotest: name = "lobby" | "camp" | "dawn" với chữ dài nhất, nil = thôi. Bảng thì gọi BagUi.demo("lo" | "bia" | "buon")
function V.demo(name: string?)
	demo = name
	slowAt = 0
	show(nil)
	set(dawn, "Visible", name == "dawn")
	set(coins, "Visible", name == "lobby")
	if name == "lobby" then
		show(Lang.get("S_CHO", 2, 3, 30))
		coins.Text = Lang.get("LO_DANG_TAI")
	elseif name == "camp" then
		show(Lang.get("S_TRAI_NHOM", 90, 2, 3), goText(true), true)
	elseif name == "dawn" then
		dawn.Text = Lang.get("S_BINH_MINH", 12)
	end
end

-- cho autotest đọc
function V.debug()
	return { kho = kho, strip = strip, hint = hint, go = goBtn, dawn = dawn, coins = coins }
end

return V
