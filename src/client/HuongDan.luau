-- Gợi ý cho người mới: đo tình hình quanh mình rồi hỏi HuongDanLogic lúc này hiện câu nào. Làm được thì tắt, nhớ luôn (CaiDat gửi server cất).
-- Khung chỉ để đọc, không chặn ngón tay hay chuột. Chỗ đặt ở TouchLayout.tip.
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage").Shared
local L = require(Shared.HuongDanLogic)
local Loot = require(Shared.LootLogic)
local Level = require(Shared.LevelLogic)
local Fog = require(Shared.FogLogic)
local Dung = require(Shared.DoDungLogic)
local Touch = require(Shared.TouchLayout)
local CaiDat = require(script.Parent.CaiDat)

local V = { device = "phim", cur = nil, log = {} } -- log: các câu đã hiện, autotest xem
local SLOW, SAY = 0.15, 1.1 -- nhịp đo, và "Tốt lắm!" hiện bao lâu
local CASTLE = 160 -- nửa bề ngang lâu đài ở giữa map
local ctx, frame, label, edge
local st = L.new()
local nextAt, praiseTill, placed, lastStage = 0, 0, "", nil
V.force, V.boss = nil, nil -- autotest: ép hiện câu này, ép đặt chỗ như đang (true) / không (false) đánh boss

-- ===== tên nút =====
local function nut(name: string): string
	local Lang, Hud = ctx.Lang, ctx.Hud
	if name == "Mo" then
		if V.device == "cham" then
			return Lang.get("GY_CHAM", Lang.get("PHIM_O"))
		end
	elseif name == "DungDo" and V.device == "cham" then
		return Lang.get("GY_CHAM", Lang.get("PHIM_DO"))
	elseif V.device == "cham" then
		local b = Hud.buttons[name]
		local word = b and b:FindFirstChild("Chu") -- 2 nút nhân vật đổi chữ theo ấn, mặt nạ
		local str = word and word.Text:match("%a") and word.Text or Lang.get("BTN_" .. name)
		return Lang.get("GY_CHAM", (str:gsub("\n", " ")))
	end
	local pad = V.device == "tay"
	local keys = name == "Mo" and { Enum.KeyCode.E, Enum.KeyCode.ButtonX } or name == "DungDo" and { Enum.KeyCode.One, Enum.KeyCode.DPadLeft } or ctx.Controls.MAP[name]
	local key = keys[pad and 2 or 1]
	local ps = pad and UserInputService:GetStringForKeyCode(Enum.KeyCode.ButtonA) == "ButtonCross"
	local str = L.key(key and key.Name or "MouseLeftButton", ps)
	return Lang.get("GY_BAM", str:sub(1, 5) == "PHIM_" and Lang.get(str) or str)
end

local function sentence(id: string): string
	local args = {}
	for _, name in L.BY[id].nut do
		table.insert(args, nut(name))
	end
	local str = ctx.Lang.get("GY_" .. id, table.unpack(args))
	return (str:gsub("^%l", string.upper):gsub("! %l", string.upper))
end

-- ===== tình hình =====
local function gap(pos: Vector3, to: Vector3): number
	return ((to - pos) * Vector3.new(1, 0, 1)).Magnitude
end

local function look(now: number)
	local Boss, stage = ctx.Boss, ctx.RunView.stage
	local f, root = ctx.f(), ctx.root()
	local hud = ctx.Hud.bannerLabel
	local s = {
		stage = stage, dead = f.dead, hp = f.hp / f.hpMax, flasks = f.flasks,
		busy = stage == "lobby" and (workspace:GetAttribute("CongTrong") or 0) > 0 -- có người đứng ở cổng: nhường dòng đếm giây của sảnh
			or ctx.BagUi.isOpen() or ctx.FogView.info().zoomed == true or hud.TextTransparency < 1 and hud.Text ~= "" or root == nil,
	}
	if s.busy or s.dead or not root then
		return s
	end
	local pos = root.Position
	s.boss = Boss.state ~= "none" and Boss.state ~= "dead"
	s.stagger = s.boss and Boss.state == "stagger" and not Boss.finished
	if s.boss then
		for _, k in Boss.targets() do
			s.foe = math.min(s.foe or math.huge, math.max(0, gap(pos, k.pos) - Boss.cfg.RADIUS))
		end
		local e = Boss.attack()
		s.threat = e ~= nil and now < e.hitAt and s.foe ~= nil and s.foe < 40
	elseif stage == "lobby" then
		local straw = ctx.SanhView.straw()
		s.foe = straw and gap(pos, straw.pos)
	else
		local m = ctx.MobView.nearest(pos, 40)
		s.foe = m and gap(pos, m.pos)
		s.threat = ctx.MobView.nextHit(now) ~= nil
	end
	s.mate = ctx.MateView.nearestDown(pos, 90) ~= nil
	local hero = ctx.hero()
	s.skill, s.ult = hero ~= nil and f.skillAt <= now, hero ~= nil and f.ult >= 100
	local bag = ctx.BagUi.state()
	if bag and stage ~= "lobby" then
		s.level = Level.afford(bag.level, bag.souls) > 0
		s.key = bag.keys > 0 and ctx.FogView.spot("ham")
		for i in bag.weapons do
			local cost = Loot.forgeCost(bag, i)
			s.forge = s.forge or cost ~= nil and cost <= bag.stones and ctx.FogView.spot("lo")
		end
	end
	if bag and stage == "day" then
		local mid = workspace:FindFirstChild("BanDo")
		mid = mid and mid:GetAttribute("Tam")
		if mid and math.abs(pos.X - mid.X) < CASTLE and math.abs(pos.Z - mid.Z) < CASTLE then
			s.castle = bag.level < 5
		elseif V.cur == "laudai" then
			s.castle = false -- nghe lời, đi ra rồi
		end
		local world = workspace:FindFirstChild("DiaDiem")
		world = world and world:FindFirstChild("KhamPha")
		for _, m in world and world:GetChildren() or {} do
			if m:GetAttribute("Loai") == "thung" and m:IsA("Model") and (m:GetPivot().Position - pos).Magnitude < 16 then
				s.crate = true
				break
			end
		end
	end
	for _, x in bag and bag.dung or {} do
		s.item = s.item or not Dung.KINDS[x.id].tu
	end
	local fog = ctx.FogView.info()
	if stage == "day" and fog.plan then
		local at = Fog.at(fog.plan, now - fog.startAt)
		local goal = at.next or (at.ring > 0 and at or nil)
		if goal then
			s.fogOut = Fog.outside(goal, pos.X, pos.Z) > 0
		end
	end
	return s
end

-- ===== vẽ =====
local function put(i: Instance, prop: string, v: any)
	if (i :: any)[prop] ~= v then
		(i :: any)[prop] = v
	end
end

local box = nil -- ô đang nằm (T.tip), nil = đang trùm dòng của sảnh
local function place()
	local size, Hud = ctx.Hud.root.AbsoluteSize, ctx.Hud
	-- ở sảnh thì nằm trùm kín dòng "bước vào vòng sáng" (SanhView): mỗi lúc chỉ đọc 1 câu
	local strip = V.boss == nil and ctx.RunView.stage == "lobby" and Hud.root:FindFirstChild("DongSanh")
	put(frame, "BackgroundTransparency", strip and 0 or 0.2)
	if strip then
		-- chép nguyên UDim2: đổi ra số chấm thì bị làm tròn, dòng dưới ló ra 1 chấm
		put(frame, "AnchorPoint", strip.AnchorPoint)
		put(frame, "Position", strip.Position)
		put(frame, "Size", strip.Size)
		placed, box, V.below = "", nil, nil
		return
	end
	local boss = ctx.Boss.state ~= "none"
	if V.boss ~= nil then
		boss = V.boss
	end
	local key = ("%d|%d|%s|%s|%s"):format(size.X, size.Y, tostring(Hud.touch), tostring(boss), tostring(Hud.hasMates == true))
	if key ~= placed then
		placed = key
		frame.AnchorPoint = Vector2.zero
		local r = Touch.tip(size.X, size.Y, Hud.touch, boss, Hud.hasMates == true)
		frame.Position, frame.Size = UDim2.fromOffset(r.x, r.y), UDim2.fromOffset(r.w, r.h)
		box, V.below = r, r.x == Touch.MATES.x and r.y + r.h + 4 or nil
	end
end

local function show(text: string?, good: boolean?)
	put(frame, "Visible", text ~= nil)
	if text then
		place()
		local color = ctx.Hud.rgb(good and ctx.Theme.DONG_DOI or ctx.Theme.DIEM_TRU)
		put(label, "Text", text)
		put(label, "TextColor3", good and color or ctx.Hud.rgb(ctx.Theme.CHU))
		put(edge, "Color", color)
	end
	ctx.Hud.tipBox = text and box or nil
	ctx.Hud.tipEnd = text and V.below or nil -- khung nằm bên trái thì dòng báo đồ (BagUi) lùi xuống
end

-- vừa làm được việc này
function V.did(id: string?)
	if not ctx or not id then
		return
	end
	local shown = V.cur == id
	if L.done(st, id, ctx.now()) then
		CaiDat.learn(id)
		if shown then
			V.cur, praiseTill, nextAt = nil, os.clock() + SAY, 0
		end
	end
end

function V.step(now: number)
	if not frame then
		return
	end
	if os.clock() < nextAt then
		return
	end
	nextAt = os.clock() + SLOW
	local stage = ctx.RunView.stage
	if stage ~= lastStage then
		if lastStage == "lobby" and stage == "day" then
			V.did("cong")
		end
		lastStage = stage
	end
	if V.force then
		show(sentence(V.force))
		return
	end
	if not CaiDat.to.goiY then
		V.cur = nil
		show(nil)
		return
	end
	local s = look(now)
	local id, learned = L.step(st, s, now)
	if learned then
		CaiDat.learn(learned)
		praiseTill = os.clock() + SAY
	end
	if id and id ~= V.cur then
		table.insert(V.log, id)
	end
	V.cur = id
	if id then
		show(sentence(id))
	elseif os.clock() < praiseTill and not s.busy and not s.dead then
		show(ctx.Lang.get("GY_XONG"), true)
	else
		show(nil)
	end
end

local function reload()
	-- giữ số lần đã nhắc, chỉ chép lại phần đã học
	if next(CaiDat.learned) == nil then
		L.forget(st)
	else
		for id in CaiDat.learned do
			L.done(st, id, ctx.now())
		end
	end
	nextAt = 0
end

function V.start(c)
	ctx = c
	local Hud, Theme = c.Hud, c.Theme
	V.device = Hud.touch and "cham" or L.device(UserInputService:GetLastInputType().Name, "phim")
	UserInputService.LastInputTypeChanged:Connect(function(kind)
		V.device = L.device(kind.Name, V.device)
	end)
	frame = Hud.new("Frame", { Name = "GoiY", Active = false, Visible = false, BackgroundColor3 = Hud.rgb(Theme.NEN), BackgroundTransparency = 0.2, BorderSizePixel = 0, ZIndex = 6 }, Hud.root)
	Hud.new("UICorner", { CornerRadius = UDim.new(0, 6) }, frame) -- bằng góc của dòng sảnh, vì có lúc phải trùm kín dòng đó
	edge = Hud.new("UIStroke", { Color = Hud.rgb(Theme.DIEM_TRU), Transparency = 0.25, Thickness = 1.5 }, frame)
	label = Hud.text({ Name = "ChuGoiY", Position = UDim2.fromOffset(10, 3), Size = UDim2.new(1, -20, 1, -6), TextScaled = true, TextWrapped = true, Text = "", ZIndex = 6 }, frame)
	Hud.new("UITextSizeConstraint", { MaxTextSize = 17, MinTextSize = 10 }, label)
	CaiDat.start(c, reload)
	if c.roaming then
		c.Net.channel("DoCap").on(function(name, d)
			if name == "ren" then
				V.did("lo")
			elseif name == "da dung" then
				V.did("dodung")
			elseif name == "fx" and d.kind == "vo" and d.what ~= "an" then
				local root = c.root()
				if root and gap(root.Position, Vector3.new(d.x, d.y, d.z)) < 14 then
					V.did("thung")
				end
			elseif name == "fx" and d.kind == "cap" and d.userId == c.me.UserId then
				V.did("tru")
			elseif name == "fx" and d.kind == "ham" then
				local root, world = c.root(), workspace:FindFirstChild("DiaDiem")
				local m = world and world:FindFirstChild(d.name)
				if root and m and gap(root.Position, m:GetPivot().Position) < 30 then
					V.did("ham")
				end
			end
		end)
	end
end

-- cho autotest xem
function V.info()
	return { cur = V.cur, visible = frame ~= nil and frame.Visible, frame = frame, label = label, device = V.device, st = st }
end
function V.look()
	return look(ctx.now())
end
V.sentence = sentence

return V
