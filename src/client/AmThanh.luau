-- Âm thanh: nhạc nền theo chặng + mọi tiếng trong game. Mẫu lấy theo TÊN trong art/AmThanh.rbxm (tên ở ArtNames.AM_THANH), thiếu thì im.
-- Nhạc: đều đặn tính lại "lúc này phải là bài nào" từ trạng thái trận, nên hồi sinh hay vào giữa trận vẫn đúng bài. Một lúc chỉ 1 bài kêu.
-- Tiếng: mỗi tên có vài cái loa dựng một lần rồi dùng lại mãi, không tạo Sound mới theo từng đòn.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")
local ArtNames = require(ReplicatedStorage.Shared.ArtNames)
local FogLogic = require(ReplicatedStorage.Shared.FogLogic)
local CaiDat = require(script.Parent.CaiDat)

local A = { to = { Nhac = CaiDat.to.nhac, Tieng = CaiDat.to.tieng }, groups = {}, played = 0, last = nil, skipped = 0 } -- to: âm lượng người chơi chọn, 0..1
A.LIVE = 18 -- tối đa chừng này tiếng kêu cùng lúc
A.EACH = 3 -- tối đa chừng này loa cho 1 Sound mẫu
local GAP = 0.05 -- một đòn trúng 3 con thì chỉ nghe 1 tiếng
-- tiếng phải nghe được dù đang đông: báo đòn, đỡ chuẩn, mình trúng đòn, chiêu đầy, nút
local KEY = { BaoDon = true, QuaiGio = true, DoChuan = true, VoThe = true, TrungMinh = true, NgaXuong = true, ChieuDay = true, NutBam = true, MoBang = true, UongBinh = true }
-- bài chưa có thì mượn bài này
local THAY = { NhacBoss2 = "NhacBoss", NhacSuong = "NhacNgay" }
local NOI = { NhacBoss2 = "NhacBoss" } -- cùng một bản, đoạn sau dồn hơn: nối đúng chỗ đang nghe
local NHO = { NhacNgay = true, NhacSuong = true } -- đổi qua đổi lại trong ngày: lần sau nghe tiếp, không phát lại từ đầu

for _, name in { "Nhac", "Tieng" } do
	local g = Instance.new("SoundGroup")
	g.Name, g.Volume, g.Parent = name, A.to[name], SoundService
	A.groups[name] = g
end

local holder = Instance.new("Part") -- chỗ gắn loa 3D, mỗi loa là 1 Attachment dời tới nơi phát
holder.Name, holder.Anchored, holder.CanCollide, holder.CanQuery, holder.CanTouch, holder.CastShadow = "LoaAmThanh", true, false, false, false, false
holder.Transparency, holder.Size, holder.Parent = 1, Vector3.one * 0.2, workspace
local box = Instance.new("Folder") -- nhạc và tiếng 2D
box.Name, box.Parent = "AmThanh", SoundService

local tunes = {} -- [tên] = { s, vol }
local kits = {} -- [tên] = { { mau, loa = {} }, ..., most = số loa tối đa mỗi mẫu }, nhiều mẫu thì mỗi lần bốc một
local live = {} -- loa đang kêu, cũ đứng trước
local lastAt = {}

-- ===== nạp mẫu =====
local function addKit(name: string, src: Instance?)
	local kit = { most = (name:match("^Gio_") or name:match("^Gam_")) and 1 or A.EACH } -- boss giơ đòn mới thì cắt tiếng đòn cũ, chuông ngân dài khỏi chồng nhau
	for _, s in src and (src:IsA("Sound") and { src } or src:GetChildren()) or {} do
		if s:IsA("Sound") then
			table.insert(kit, { mau = s, loa = {} })
		end
	end
	if #kit > 0 then
		kits[name] = kit
	end
end

-- more: các file hình có thư mục Tieng riêng (DiaDiem, SuKien). Tên nào trong đó cũng nạp, trùng tên thì bản ở art/AmThanh được giữ
function A.load(folder: Instance?, more: { Instance }?)
	for _, t in tunes do
		t.s:Destroy()
	end
	for _, kit in kits do
		for _, m in ipairs(kit) do
			for _, v in m.loa do
				(v.spot or v.s):Destroy()
			end
		end
	end
	table.clear(tunes)
	table.clear(kits)
	table.clear(live)
	A.cur, A.want, A.has = nil, nil, folder ~= nil
	local nhac, tieng = folder and folder:FindFirstChild("Nhac"), folder and folder:FindFirstChild("Tieng")
	for _, name in ArtNames.AM_THANH.NHAC do
		local src = nhac and nhac:FindFirstChild(name)
		if src and src:IsA("Sound") then
			local s = src:Clone()
			s.Looped, s.SoundGroup, s.Volume, s.Parent = true, A.groups.Nhac, 0, box
			tunes[name] = { s = s, vol = src.Volume }
		end
	end
	for _, name in ArtNames.AM_THANH.TIENG do
		addKit(name, tieng and tieng:FindFirstChild(name))
	end
	for _, file in more or {} do
		local list = file:FindFirstChild("Tieng")
		for _, src in list and list:GetChildren() or {} do
			if not kits[src.Name] then
				addKit(src.Name, src)
			end
		end
	end
	for name, from in ArtNames.AM_THANH.MUON do
		kits[name] = kits[name] or kits[from]
	end
	for part, names in { Nhac = ArtNames.AM_THANH.NHAC, Tieng = ArtNames.AM_THANH.TIENG } do
		local miss = ArtNames.missing(folder and folder:FindFirstChild(part), names)
		if folder and #miss > 0 then
			warn(("[DO HOA] art/AmThanh.rbxm, thư mục %s thiếu: %s"):format(part, table.concat(miss, ", ")))
		end
	end
	if not folder then
		warn("[DO HOA] thiếu art/AmThanh.rbxm: không có nhạc nền")
	end
end

-- ===== tiếng =====
local function speaker(m, flat: boolean)
	local s = m.mau:Clone()
	s.SoundGroup, s.Looped = A.groups.Tieng, false
	local v = { s = s, vol = m.mau.Volume, speed = m.mau.PlaybackSpeed, at = 0 }
	if flat then
		s.Parent = box
	else
		v.spot = Instance.new("Attachment")
		s.Parent, v.spot.Parent = v.spot, holder
	end
	table.insert(m.loa, v)
	return v
end

local function sweep()
	local now = os.clock()
	for i = #live, 1, -1 do
		local v = live[i]
		if not v.s.IsPlaying or now - v.at > 12 then -- 12 giây: tiếng tải mãi không về thì đừng chiếm chỗ
			v.s:Stop()
			table.remove(live, i)
		end
	end
end

-- phát tiếng. pos = nil: nghe ngay bên tai (giao diện). Trả về false nếu không có mẫu tên này
function A.play(name: string, pos: Vector3?, loud: number?): boolean
	local kit = kits[name]
	if not kit then
		return false
	end
	local now = os.clock()
	if now - (lastAt[name] or 0) < GAP then
		return true
	end
	local m = kit[math.random(#kit)]
	local cam = workspace.CurrentCamera
	if pos and cam and (cam.CFrame.Position - pos).Magnitude > m.mau.RollOffMaxDistance then
		return true -- xa quá, khỏi tốn loa
	end
	sweep()
	if #live >= A.LIVE then
		local drop = nil
		for i, v in live do
			if not v.key then
				drop = i
				break
			end
		end
		if not KEY[name] or not drop then
			A.skipped += 1
			return true
		end
		table.remove(live, drop).s:Stop()
	end
	local use, old = nil, nil
	for _, v in m.loa do
		if (v.spot == nil) == (pos == nil) then
			if not v.s.IsPlaying then
				use = v
				break
			end
			old = (not old or v.at < old.at) and v or old
		end
	end
	use = use or (#m.loa < kit.most and speaker(m, pos == nil)) or old
	if not use then
		return true
	end
	local i = table.find(live, use)
	if i then
		table.remove(live, i)
	end
	if pos then
		use.spot.WorldPosition = pos
	end
	use.key, use.at = KEY[name], now
	use.s.Volume = use.vol * (loud or 1)
	use.s.PlaybackSpeed = use.speed * (pos and 0.95 + math.random() * 0.1 or 1) -- lệch cao độ chút cho đỡ nhàm
	use.s.TimePosition = 0
	use.s:Play()
	table.insert(live, use)
	lastAt[name] = now
	A.played += 1
	A.last = name
	if A.log then -- autotest
		A.log[name] = (A.log[name] or 0) + 1
	end
	return true
end

-- Sound nằm ngoài art/AmThanh (tiếng trong mẫu hiệu ứng, bước chân của Roblox, chuông báo sương): cho nghe theo thanh Tiếng
function A.adopt(s: Instance)
	if s:IsA("Sound") then
		s.SoundGroup = A.groups.Tieng
	end
end

-- Fx đưa cho phần khác: đổi tên hiệu ứng sang tên tiếng riêng của phần đó. false = để im, chỗ khác phát rồi
function A.fx(Fx, rename)
	return setmetatable({
		play = function(name: string, pos: Vector3, say)
			local to = rename[name]
			if to == nil then
				to = rename.other
			end
			if to == nil then
				to = say
			end
			Fx.play(name, pos, to)
		end,
	}, { __index = Fx })
end

-- ===== tiếng của người chơi =====
local waits = {} -- [người] = { at, name, act }: tiếng vung đợi tới sát lúc trúng mới kêu
local SWING = { light = { "VungNhe", 0.12 }, heavy = { "VungNang", 0.18 }, finish = { "VungNang", 0.15 }, dodge = { "Ne", 9 }, heal = { "UongBinh", 9 } }
local function rootOf(p: Player): BasePart?
	return p.Character and p.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
end
function A.act(p: Player, act)
	local def = SWING[act.kind]
	waits[p] = def and { at = act.hitAt and act.hitAt - def[2] or 0, name = def[1], act = act } or nil
end
function A.hush(p: Player)
	waits[p] = nil
end

-- ===== nhạc =====
-- s = { stage, won, boss = boss còn sống, late = boss đã sang pha sau, fog = sương đang thu }
function A.pick(s): string?
	if s.stage == "result" then
		return s.won and "NhacThang" or "NhacThua"
	elseif s.stage == "lobby" then
		return "NhacSanh"
	elseif s.stage == "camp" or s.stage == "dawn" then
		return "NhacTrai"
	elseif s.stage == "day" then
		return s.fog and "NhacSuong" or "NhacNgay"
	elseif s.boss then -- đêm, hoặc trận boss riêng
		return s.late and "NhacBoss2" or "NhacBoss"
	end
	return nil
end

local ctx
local function state()
	local Boss, Run, info = ctx.Boss, ctx.RunView, ctx.FogView.info()
	local fog = false
	if Run.stage == "day" and info.shown and info.plan then
		local st = FogLogic.at(info.plan, ctx.now() - info.startAt).stage
		fog = st == "warn" or st == "shrink"
	end
	return { stage = Run.stage, won = Run.won, boss = Boss.state ~= "none" and Boss.state ~= "dead", late = Boss.late(), fog = fog }
end

local mark = {} -- [bài] = đang nghe tới đâu
local askAt = 0
local function music(dt: number)
	dt = math.min(dt, 0.1) -- máy khựng một nhịp thì nhạc vẫn lên từ từ
	askAt -= dt
	if askAt <= 0 then
		askAt = 0.2
		local want = A.pick(state())
		A.want = want and (tunes[want] and want or THAY[want] and tunes[THAY[want]] and THAY[want]) or nil
	end
	local now = A.cur and tunes[A.cur]
	local quick = A.want ~= nil and (NOI[A.want] == A.cur or NOI[A.cur or ""] == A.want)
	if A.cur ~= A.want then
		if now and now.s.Volume > 0 then -- bài cũ nhỏ dần, tắt hẳn rồi bài mới mới lên
			now.s.Volume = math.max(0, now.s.Volume - now.vol * dt / (quick and 0.35 or 1.2))
			return
		end
		local from = nil
		if now then
			from = quick and now.s.TimePosition or nil
			if NHO[A.cur] then
				mark[A.cur] = now.s.TimePosition
			end
			now.s:Stop()
		end
		A.cur, A.quick = A.want, quick
		local new = A.cur and tunes[A.cur]
		if new then
			new.s.Volume, new.s.TimePosition = 0, from or mark[A.cur] or 0
			new.s:Play()
		end
	elseif now and now.s.Volume < now.vol then
		now.s.Volume = math.min(now.vol, now.s.Volume + now.vol * dt / (A.quick and 0.25 or 1.5))
	end
end

-- mỗi khung. act: đòn mình đang làm (đòn bị ngắt thì thôi tiếng vung)
function A.step(now: number, dt: number, act)
	for p, w in waits do
		if p == ctx.me and w.act ~= act then
			waits[p] = nil
		elseif now >= w.at then
			waits[p] = nil
			local root = rootOf(p)
			if root then
				A.play(w.name, root.Position, p == ctx.me and 1 or 0.6)
			end
		end
	end
	music(dt)
end

-- ===== bảng cài đặt: 2 thanh âm lượng ở đây, các nút còn lại ở CaiDat =====
local shown = {} -- [Nhac / Tieng] = { fill, knob, num, track } của bảng đang mở
local drag = nil -- { which, input }
local function paint(which: string)
	local u, v = shown[which], A.to[which]
	if u and u.fill.Parent then
		u.fill.Size, u.knob.Position = UDim2.fromScale(v, 1), UDim2.fromScale(v, 0.5)
		u.num.Text = ("%d%%"):format(math.floor(v * 100 + 0.5))
	end
end
local function apply(which: string, v: number)
	A.to[which] = v
	A.groups[which].Volume = v
	paint(which)
end
CaiDat.listen(function(key, v) -- mình kéo, hoặc server gửi về cài đặt lần trước
	if key == "nhac" or key == "tieng" then
		apply(key == "nhac" and "Nhac" or "Tieng", v)
	end
end)
function A.set(which: string, v: number)
	CaiDat.set(which:lower(), v) -- làm tròn 0,05 ở KinhLogic
	apply(which, CaiDat.to[which:lower()])
end
-- ngón tay / chuột đang ở x (trên màn)
function A.pull(which: string, x: number)
	local u = shown[which]
	if u and u.track.AbsoluteSize.X > 0 then
		A.set(which, (x - u.track.AbsolutePosition.X) / u.track.AbsoluteSize.X)
	end
end

local ROWS, STEP = { { "Nhac", "AM_NHAC" }, { "Tieng", "AM_TIENG" } }, 47 -- 4 hàng nút 44 vừa khít điện thoại thấp nhất
local function draw(panel: Frame, w: number)
	local U, Hud, Theme, Lang = ctx.BagUi, ctx.Hud, ctx.Theme, ctx.Lang
	for i, r in ROWS do
		local which, y = r[1], 54 + (i - 1) * STEP
		U.lab(panel, 14, y, 84, 44, Lang.get(r[2]), 16)
		U.btn(panel, which .. "Giam", 102, y, 48, 44, "-", "thuong", function()
			A.set(which, A.to[which] - 0.1)
		end)
		U.btn(panel, which .. "Tang", w - 62 - 48, y, 48, 44, "+", "thuong", function()
			A.set(which, A.to[which] + 0.1)
		end)
		local num = U.lab(panel, w - 58, y, 50, 44, "", 15, nil, Enum.TextXAlignment.Center)
		-- cả ô cao 44 đều kéo được, vạch nhìn thấy thì mảnh
		local track = Hud.new("TextButton", { Name = which .. "Thanh", Text = "", AutoButtonColor = false, Selectable = false, BackgroundTransparency = 1, Position = UDim2.fromOffset(168, y), Size = UDim2.fromOffset(w - 110 - 18 - 168, 44) }, panel)
		local bar = Hud.new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 8), BackgroundColor3 = Hud.rgb(Theme.NUT), BorderSizePixel = 0 }, track)
		Hud.new("UICorner", { CornerRadius = UDim.new(1, 0) }, bar)
		Hud.new("UIStroke", { Color = Hud.rgb(Theme.VIEN), Transparency = 0.5 }, bar)
		local fill = Hud.new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Hud.rgb(Theme.DIEM_TRU), BorderSizePixel = 0 }, bar)
		Hud.new("UICorner", { CornerRadius = UDim.new(1, 0) }, fill)
		local knob = Hud.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = Hud.rgb(Theme.CHU), BorderSizePixel = 0 }, bar)
		Hud.new("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)
		shown[which] = { fill = fill, knob = knob, num = num, track = track }
		track.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				drag = { which = which, input = input }
				A.pull(drag.which, input.Position.X)
			end
		end)
		paint(which)
	end
	CaiDat.rows(U, panel, w, 54 + #ROWS * STEP, STEP)
end

function A.toggle()
	local U = ctx.BagUi
	if U.showing() == "am" then
		U.close()
	else
		U.close()
		U.open("am")
	end
end

local function buildUi()
	local U, Hud = ctx.BagUi, ctx.Hud
	U.add("am", { 560, 246 }, "T_AM", draw, CaiDat.sign, true)
	-- nút nằm trên thanh đầu màn của Roblox, chỗ còn trống bên phải: không đụng nút nào của game
	local gui = Hud.new("ScreenGui", { Name = "NutAm", ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets, DisplayOrder = 2 }, ctx.me:WaitForChild("PlayerGui"))
	local b = U.btn(gui, "NutMoAm", 0, 0, Hud.touch and 84 or 112, 44, "", "thuong", A.toggle)
	b.AnchorPoint, b.Position, b.Selectable = Vector2.new(1, 0.5), UDim2.new(1, -8, 0.5, 0), false
	Hud.say(b, Hud.touch and "DO_AM" or "DO_AM_PHIM")
	A.button = b
	U.action("MoAm", 900, { Enum.KeyCode.N }, function()
		if UserInputService:GetFocusedTextBox() == nil then
			A.toggle()
		end
	end)
	-- tay cầm: giữ cần trái 0,4 giây, bấm nhầm một cái thì không mở
	local turn = 0
	U.action("MoAmTayCam", 900, { Enum.KeyCode.ButtonL3 }, function()
		turn += 1
		local mine = turn
		task.wait(0.4)
		if mine == turn then
			A.toggle()
		end
	end, function()
		turn += 1
	end)
	UserInputService.InputChanged:Connect(function(input)
		if drag and (input == drag.input or drag.input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
			A.pull(drag.which, input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if drag and (input == drag.input or input.UserInputType == Enum.UserInputType.MouseButton1) then
			drag = nil
			A.play("NutBam")
		end
	end)
end

-- ===== nghe các phần khác =====
local LOOT = {
	ruong = "MoRuong", nguyen = "CauNguyen", chuong = "ThapChuong", mua = "MuaDo", tui = "NhatDo", cap = "LenCap",
	ham = "MoHam", ren = "LoRen", chia = "NhatChia", da = "NhatDa", dodung = "NhatDo", nem = "NemDo",
}
local EVENT = { B_SK_XE_DI = "SK_XeTang", B_SK_LUA_SAP = "SK_TanLua" } -- câu báo của sự kiện. Kẻ săn thì kêu theo hiệu ứng HienRa (đổi tên ở Main)
local function onLoot(d)
	local at = d.x and Vector3.new(d.x, d.y + 2, d.z)
	if d.kind == "cap" or d.kind == "da" or d.kind == "dodung" then -- đá mài, đồ dùng: server gửi riêng cho người nhận
		local p = d.kind ~= "cap" and ctx.me or Players:GetPlayerByUserId(d.userId)
		local root = p and rootOf(p)
		at = root and root.Position
	elseif not at and d.name then
		local world = workspace:FindFirstChild(d.kind == "ham" and "DiaDiem" or "DoTranDau")
		local m = world and world:FindFirstChild(d.name)
		at = m and m:IsA("Model") and m:GetPivot().Position
	end
	if at and LOOT[d.kind] then
		A.play(LOOT[d.kind], at)
	end
end

local function body(char: Model)
	local root = char:WaitForChild("HumanoidRootPart", 10)
	if root then
		root.ChildAdded:Connect(A.adopt)
		for _, s in root:GetChildren() do
			A.adopt(s)
		end
	end
end
local function watch(p: Player)
	p.CharacterAdded:Connect(body)
	if p.Character then
		task.spawn(body, p.Character)
	end
end

function A.start(c)
	ctx = c
	for _, s in SoundService:GetChildren() do
		A.adopt(s)
	end
	SoundService.ChildAdded:Connect(A.adopt)
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(A.hush)
	for _, p in Players:GetPlayers() do
		watch(p)
	end
	if c.roaming then
		buildUi()
		c.Net.channel("DoCap").on(function(name, d)
			if name == "fx" then
				onLoot(d)
			end
		end)
		c.Net.channel(require(ReplicatedStorage.Shared.SuKienLogic).TIN).on(function(name, key)
			if name == "bao" and EVENT[key] then
				A.play(EVENT[key])
			end
		end)
		c.Net.channel(require(ReplicatedStorage.Shared.MobConfig).TIN).on(function(name, id)
			local m = name == "gat" and c.MobView.get(id)
			if m then
				A.play("GatDon", m.pos)
			end
		end)
	end
	task.spawn(function() -- tải sẵn: tiếng báo đòn mà đợi tải thì kêu muộn
		local list = {}
		for _, name in { "AmThanh", "DiaDiem", "SuKien" } do
			local folder = ReplicatedStorage.DoHoa:FindFirstChild(name)
			for _, s in folder and folder:GetDescendants() or {} do
				if s:IsA("Sound") then
					table.insert(list, s)
				end
			end
		end
		if #list > 0 then
			game:GetService("ContentProvider"):PreloadAsync(list)
		end
	end)
end

-- autotest
function A.debug()
	local n, full, on = 0, 0, {}
	for name, kit in kits do
		for _, m in ipairs(ArtNames.AM_THANH.MUON[name] and {} or kit) do -- tên đi mượn thì chung loa, đừng đếm 2 lần
			n += #m.loa
			full += kit.most
		end
	end
	for name, t in tunes do
		if t.s.IsPlaying then
			table.insert(on, name)
		end
	end
	sweep()
	local now = A.cur and tunes[A.cur]
	return { loa = n, day = full, keu = #live, nhac = on, cur = A.cur, vol = now and now.s.Volume or 0, played = A.played }
end

local art = ReplicatedStorage:WaitForChild("DoHoa")
A.load(art:FindFirstChild("AmThanh"), { art:FindFirstChild("DiaDiem"), art:FindFirstChild("SuKien") })

return A
