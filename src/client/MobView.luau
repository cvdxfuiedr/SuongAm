-- Hình quái ban ngày trên máy người chơi: ráp từ DoHoa.Quai theo tên bộ phận, diễn dáng theo MobPoses, báo đòn, tên bay.
-- Vị trí thật do server giữ, ở đây chỉ nội suy cho mượt. Tin nhận: ds them tan hien don ban lao lua gat het khung choang mau chet (xem server/Mobs).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local M = require(Shared.MobConfig)
local Chat = require(Shared.ChatLogic)
local ML = require(Shared.MobLogic)
local MP = require(Shared.MobPoses)
local Poses = require(Shared.Poses)
local DT = require(Shared.DongTacLogic) -- động tác trong art/DongTac.rbxm, có thì thắng MobPoses
local BL = require(Shared.BossLogic)
local ArtNames = require(Shared.ArtNames)
local MAP = require(Shared.RunConfig).MAP -- hình đầm chỉ dùng ở Map 3: Xạ Thủ, Khổng Lồ, Kẻ Cầm Đèn trùng tên với hình Map 1
local Kho = require(Shared.KhoHinhLogic)
local AmThanh = require(script.Parent.AmThanh)

local V = { unseen = 30, moved = 0 } -- unseen: ngoài khung nhìn mà xa hơn chừng này thì diễn thưa. moved: số khối vừa dời khung này (bài đo tải đọc)
local SHOW, HIDE = 170, 185 -- xa hơn thì cất hình đi
local WARN = 0.45 -- loé báo đòn trước lúc trúng chừng này
local CHEST = 3.4
local FALL, FADE = 0.5, 1.1 -- ngã rồi tan
local MANH = 20 -- nanh, gạc gãy nằm dưới đất chừng này giây
local AIM_COLOR = Color3.fromRGB(255, 96, 50)
local ZERO = { 0, 0, 0 }

local ctx = nil
local mobs = {} -- [id] = bản ghi
local protos, pool = {}, {} -- theo khóa "loại" hoặc "loại+" (tinh nhuệ)
local arrows, arrowPool, ballPool, stripPool = {}, {}, {}, {}
local waves = {} -- sóng đất đang loang: { t, at, range, speed, parts }
local WAVE = 26 -- số mảnh của một vòng sóng
local fires = {} -- vòng lửa đang chờ nổ: { at, r, from, t, ring }
local bays = {} -- [id] = { at, len, till, model, ham } bẫy sắt đang gài
local frame = 0
local moveParts, moveCFs = {}, {}
local shotRay = require(script.Parent.DatNen).ray(true) -- hình của map không chặn tia, khối va chạm tàng hình mới chặn

local folder = Instance.new("Folder")
folder.Name = "QuaiTam"
folder.Parent = workspace

-- ===== hình =====
local function quiet(p: BasePart)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
end

local function greybox(kind: string): Model
	local model = Instance.new("Model")
	local function piece(name: string, size: Vector3, at: Vector3, pivot: Vector3)
		local m = Instance.new("Model")
		m.Name = name
		local p, k = Instance.new("Part"), Instance.new("Part")
		p.Size, p.Position, p.Color = size, at, Color3.fromRGB(96, 96, 104)
		k.Name, k.Size, k.Position, k.Transparency = ArtNames.KHOP, Vector3.one * 0.2, pivot, 1
		p.Parent, k.Parent, m.Parent = m, m, model
	end
	if MP.THU[MP.BO[kind]] then
		piece("Than", Vector3.new(1.6, 1.5, 4), Vector3.new(0, 2, 0.4), Vector3.new(0, 2, 0))
		piece("Dau", Vector3.new(1.1, 1.1, 1.8), Vector3.new(0, 2.5, -2.4), Vector3.new(0, 2.4, -1.6))
	else
		piece("Than", Vector3.new(2, 4.6, 1.2), Vector3.new(0, 2.3, 0), Vector3.new(0, 2.4, 0))
		piece("Dau", Vector3.new(1.2, 1.2, 1.4), Vector3.new(0, 5.3, -0.1), Vector3.new(0, 4.6, 0))
	end
	return model
end

local VO = 0.5 -- boss nhỏ còn chừng này phần máu thì đổi sang hình vỡ giáp (số tạm)
local CAT = CFrame.new(0, -300, 0) -- khối của trạng thái khác: cất đi
local warned = {}
local TAM = { LinhKhienThap = "HiepSiSat", KeThoiKen = "LinhCanh" }
local protoOf
function protoOf(kind: string, elite: boolean)
	local key = elite and kind .. "+" or kind
	if protos[key] then
		return protos[key]
	end
	local src = nil
	for _, name in Kho.quai(MAP) do -- thứ tự kho ở shared/KhoHinhLogic: bản vẽ lại thắng bản cũ cùng tên
		local kit = ReplicatedStorage.DoHoa:FindFirstChild(name)
		src = src or kit and kit:FindFirstChild(kind)
	end
	if not src and TAM[kind] then -- chưa có hình riêng: mượn hình con khác, có hình là tự thay
		local muon = protoOf(TAM[kind], false).model
		src = muon:FindFirstChild("Than") and muon
	end
	local set = MP.BO[kind]
	local names, dads = MP.boPhan(set)
	local model: Model
	if src and src:IsA("Model") and src:FindFirstChild("Than") then
		model = src:Clone()
	else
		if not warned[kind] then
			warned[kind] = true
			warn("[DO HOA] Quai, SuKien, QuaiMoi thiếu mẫu " .. kind .. ", dùng khối xám")
		end
		model = greybox(kind)
	end
	model.Name = kind
	local shift = Vector3.zero
	if elite then
		-- phóng to quanh gốc toạ độ (chân), không phải quanh pivot của model
		local ref = model:FindFirstChildWhichIsA("BasePart", true)
		local was = ref and ref.Position or Vector3.zero
		model:ScaleTo(model:GetScale() * M.ELITE.scale)
		shift = ref and was * M.ELITE.scale - ref.Position or shift
	end
	local function pivotOf(m: Instance): Vector3
		local khop = m:FindFirstChild(ArtNames.KHOP)
		return (khop and khop:IsA("BasePart") and khop.Position or (m :: Model):GetPivot().Position) + shift
	end
	-- mẫu lỡ đặt lệch khỏi gốc toạ độ thì kéo về giữa
	local mid = pivotOf(model:FindFirstChild("Than") :: Instance)
	if math.abs(mid.X) + math.abs(mid.Z) > 4 then
		shift -= Vector3.new(mid.X, 0, mid.Z)
	end
	local proto = { key = key, set = set, model = model, groups = {} }
	local index = {}
	for _, name in names do
		local m = model:FindFirstChild(name)
		if m and m:IsA("Model") then
			local pivot = CFrame.new(pivotOf(m))
			local khop = m:FindFirstChild(ArtNames.KHOP)
			if khop then
				khop:Destroy()
			end
			local g = { name = name, pivot = pivot, dad = nil, link = pivot, offs = {} }
			local up = dads[name] and index[dads[name]]
			if up then
				g.dad, g.link = up, proto.groups[up].pivot:ToObjectSpace(pivot)
			end
			for _, p in m:GetDescendants() do
				if p:IsA("BasePart") then
					quiet(p)
					p.CastShadow = name == "Than" and p.CastShadow
					table.insert(g.offs, pivot:ToObjectSpace(p.CFrame + shift))
				end
			end
			table.insert(proto.groups, g)
			index[name] = #proto.groups
		end
	end
	for _, c in model:GetChildren() do -- món thừa không thuộc bộ phận nào thì không đi theo người được
		if not index[c.Name] then
			c:Destroy()
		end
	end
	protos[key] = proto
	return proto
end

local function makeBody(kind: string, elite: boolean)
	local proto = protoOf(kind, elite)
	local model = proto.model:Clone()
	local body = { proto = proto, model = model, parts = {}, clear = {}, all = {}, hien = nil }
	for i, g in proto.groups do
		local list = {}
		for _, p in (model:FindFirstChild(g.name) :: Instance):GetDescendants() do
			if p:IsA("BasePart") then
				table.insert(list, p)
				table.insert(body.all, p)
				table.insert(body.clear, p.Transparency)
				local hien = p:GetAttribute("Hien") -- khối chỉ có ở một trạng thái: lanh | vo (docs/map1-boss-vo.md)
				if hien then
					body.hien = body.hien or {}
					body.hien[p] = hien
				end
			end
		end
		body.parts[i] = list
	end
	local Hud = ctx.Hud
	local gui = Instance.new("BillboardGui")
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Name, gui.AlwaysOnTop, gui.LightInfluence, gui.MaxDistance, gui.Enabled = "Mau", true, 0, 110, false
	local k = ML.kind(kind, elite)
	local title = k.ten or elite and "Q_DoiTruong"
	gui.Size = UDim2.fromOffset(k.ten and 170 or elite and 90 or 54, title and 26 or 6)
	local anchor = nil -- thanh máu bám vào khối lúc nào cũng hiện
	for _, p in body.parts[1] or {} do
		anchor = anchor or not (body.hien and body.hien[p]) and p or nil
	end
	anchor = anchor or body.parts[1] and body.parts[1][1]
	gui.StudsOffsetWorldSpace = Vector3.new(0, k.height + 0.9 - (anchor and proto.groups[1].pivot.Y or 0), 0)
	gui.Adornee, gui.Parent = anchor, model
	local back = Instance.new("Frame")
	back.AnchorPoint, back.Position, back.Size = Vector2.new(0, 1), UDim2.fromScale(0, 1), UDim2.new(1, 0, 0, 6)
	back.Parent = gui
	local fill = Instance.new("Frame")
	fill.Size, fill.Parent = UDim2.fromScale(1, 1), back
	Hud.G.da(back, "ThanhQuai", { day = fill })
	if title then
		Hud.say(Hud.text({ Size = UDim2.new(1, 0, 0, 18), TextSize = 15 }, gui), title)
	end
	body.gui, body.fill = gui, fill
	return body
end

-- bộ phận đã bị đánh gãy (sọt, nanh, gạc) thì ẩn. r.sot: còn mấy món
local function hideSot(r, b)
	if not r.sot then
		return
	end
	for i, g in b.proto.groups do
		local thu = r.k.sot and table.find(r.k.sot.phan, g.name)
		if thu then
			local mat = r.sot < thu
			for _, p in b.parts[i] do
				p.LocalTransparencyModifier = mat and 1 or 0
				for _, c in p:GetDescendants() do
					if c:IsA("ParticleEmitter") or c:IsA("Light") or c:IsA("Fire") or c:IsA("Smoke") then
						c.Enabled = not mat
					end
				end
			end
		end
	end
end

local function takeBody(r)
	local list = pool[r.key]
	local b = list and table.remove(list) or makeBody(r.kind, r.elite)
	b.model.Parent = folder
	hideSot(r, b)
	r.body, r.bar, r.fade = b, nil, nil
end

local function giveBody(r)
	local b = r.body
	if not b then
		return
	end
	r.body = nil
	if r.fade then
		for i, p in b.all do
			p.Transparency = b.clear[i]
		end
	end
	b.gui.Enabled = false
	b.model.Parent = nil
	pool[r.key] = pool[r.key] or {}
	table.insert(pool[r.key], b)
end

-- ===== vạch báo, mũi tên =====
local function takeStrip(): BasePart
	local s = table.remove(stripPool)
	if not s then
		s = ctx.Fx.clone("VachLao")
		if not s then
			s = Instance.new("Part")
			s.Material, s.Color, s.CastShadow = Enum.Material.Neon, AIM_COLOR, false
			quiet(s)
		end
	end
	s.Parent = folder
	return s
end
local function giveStrip(r)
	for _, s in r.strips or {} do
		s.Parent = nil
		table.insert(stripPool, s)
	end
	r.strips = nil
end

local function takeArrow(): BasePart
	local p = table.remove(arrowPool)
	if not p then
		p = Instance.new("Part")
		p.Name, p.Size, p.Color, p.Material, p.CastShadow = "MuiTen", Vector3.new(0.24, 0.24, 3.4), Color3.fromRGB(196, 178, 150), Enum.Material.Wood, false
		quiet(p)
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Position, b.Position, a.Parent, b.Parent = Vector3.new(0, 0.2, 1.4), Vector3.new(0, -0.2, 1.4), p, p
		local t = Instance.new("Trail")
		t.Attachment0, t.Attachment1, t.Lifetime, t.LightEmission, t.FaceCamera = a, b, 0.16, 0.6, true
		t.Color, t.Transparency = ColorSequence.new(Color3.fromRGB(255, 190, 130)), NumberSequence.new(0.35, 1)
		t.Parent = p
	end
	return p
end
-- vật bay có hình riêng (rìu, quạ): khối nào cũng đi theo một khung chung
local hinhPool = {}
local HINH_CO = { QuaChanSat = 0.5 }
local function takeHinh(name: string)
	local list = hinhPool[name]
	local h = list and table.remove(list)
	if h then
		return h
	end
	local kit = ReplicatedStorage.DoHoa:FindFirstChild("Map2_Quai")
	local trum = ReplicatedStorage.DoHoa:FindFirstChild("Map3_Trum")
	local src = kit and kit:FindFirstChild(name) or trum and trum:FindFirstChild(name) or M.KINDS[name] and protoOf(name, false).model
	if not src then
		return nil
	end
	local model = src:Clone()
	model:ScaleTo(model:GetScale() * (HINH_CO[name] or 1))
	local khop = model:FindFirstChild(ArtNames.KHOP, true)
	local giua = CFrame.new(khop and khop:IsA("BasePart") and khop.Position or (model:GetBoundingBox()).Position)
	h = { model = model, parts = {}, offs = {} }
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") and p ~= khop then
			quiet(p)
			p.CastShadow = false
			table.insert(h.parts, p)
			table.insert(h.offs, giua:ToObjectSpace(p.CFrame))
		end
	end
	if khop then
		khop:Destroy()
	end
	return h
end
-- cầu lửa của kẻ cầm đèn
local function takeBall(): BasePart
	local p = table.remove(ballPool)
	if not p then
		p = Instance.new("Part")
		p.Name, p.Shape, p.Size, p.Color, p.Material, p.CastShadow = "CauLua", Enum.PartType.Ball, Vector3.one * 1.9, Color3.fromRGB(255, 132, 52), Enum.Material.Neon, false
		quiet(p)
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Position, b.Position, a.Parent, b.Parent = Vector3.new(0, 0.8, 0), Vector3.new(0, -0.8, 0), p, p
		local t = Instance.new("Trail")
		t.Attachment0, t.Attachment1, t.Lifetime, t.LightEmission, t.FaceCamera = a, b, 0.3, 0.8, true
		t.Color, t.Transparency = ColorSequence.new(Color3.fromRGB(255, 150, 70), Color3.fromRGB(120, 30, 20)), NumberSequence.new(0.2, 1)
		t.Parent = p
	end
	return p
end
local function giveArrow(key: string)
	local a = arrows[key]
	if a then
		arrows[key] = nil
		if a.hinh then
			a.hinh.model.Parent = nil
			hinhPool[a.ten] = hinhPool[a.ten] or {}
			table.insert(hinhPool[a.ten], a.hinh)
			return
		end
		a.part.Parent = nil
		table.insert(a.ball and ballPool or arrowPool, a.part)
	end
end

-- ===== nhận tin =====
local function dropRing(r)
	if r.ring then
		ctx.Fx.ringOff(r.ring)
		r.ring = nil
	end
end
local function calm(r) -- bỏ đòn đang diễn
	r.atk, r.dash = nil, nil
	giveStrip(r)
	dropRing(r)
end

local function remove(id: number)
	local r = mobs[id]
	if r then
		calm(r)
		giveBody(r)
		mobs[id] = nil
	end
end

local function add(row)
	local id, kindNo, elite, x, y, z, yaw, hp = table.unpack(row, 1, 8)
	local sot = row[10]
	local kind = M.ORDER[kindNo]
	if not kind then
		return
	end
	local k = ML.kind(kind, elite)
	local pos = Vector3.new(x, y, z)
	mobs[id] = {
		id = id, kind = kind, elite = elite, key = elite and kind .. "+" or kind, k = k, set = MP.BO[kind], thu = MP.THU[MP.BO[kind]] == true,
		pos = pos, goal = pos, vel = Vector3.zero, yaw = yaw, goalYaw = yaw, seenT = 0, state = "idle", hp = hp, sot = sot,
		phase = id * 1.7, speed = 0, cur = {}, lag = 0, flinchTill = 0, stunTill = 0, freezeTill = 0, guardTill = 0,
		out = { id = id, pos = pos, radius = k.radius, height = k.height, elite = elite, dead = false },
	}
end

local on = {}
local giveBay, boFire, boOng -- viết ở dưới

function on.ds(rows)
	local keep = {}
	for _, row in rows do
		keep[row[1]] = true
		if not mobs[row[1]] then
			add(row)
		else
			mobs[row[1]].hp = row[8]
		end
	end
	for id, r in mobs do
		if not keep[id] and not r.dead then
			remove(id)
		end
	end
	if #rows == 0 then
		for key in arrows do
			giveArrow(key)
		end
		for i = #fires, 1, -1 do
			boFire(i)
		end
		boOng()
		for _, w in waves do
			for _, p in w.parts do
				ctx.Fx.give(p)
			end
		end
		table.clear(waves)
		for id in bays do
			giveBay(id)
		end
	end
end

-- 1 con gọi riêng vừa hiện ra giữa ngày
function on.them(row, show)
	if mobs[row[1]] and mobs[row[1]].dead then -- vừa cất đi đã hiện lại (nước đánh dạt boss về chỗ): bỏ bản đang tan
		remove(row[1])
	end
	if not mobs[row[1]] then
		add(row)
		local r = mobs[row[1]]
		if r and show then
			ctx.Fx.play("HienRa", r.pos + Vector3.new(0, r.k.height / 2, 0))
		end
	end
end

-- bỏ đi, không phải bị hạ: tan tại chỗ, không ngã
function on.tan(id)
	local r = mobs[id]
	if r and not r.dead then
		calm(r)
		r.dead, r.gone, r.out.dead, r.deadAt, r.vel = true, true, true, ctx.now() - FALL, Vector3.zero
		if r.body then
			r.body.gui.Enabled = false
		end
	end
end

-- nhảy tới chỗ khác ngay (kẻ săn)
function on.hien(id, x, y, z)
	local r = mobs[id]
	if r and not r.dead then
		calm(r)
		ctx.Fx.play("TanBien", r.pos + Vector3.new(0, r.k.height / 2, 0))
		r.pos = Vector3.new(x, y, z)
		r.goal, r.vel, r.seenT = r.pos, Vector3.zero, ctx.now()
		ctx.Fx.play("HienRa", r.pos + Vector3.new(0, r.k.height / 2, 0))
	end
end

-- lửa sắp rơi xuống đất: mỗi chỗ { x, y, z, bán kính, lúc hiện vòng, lúc nổ, hiệu ứng lúc nổ, vật bay tới đó }
function on.lua(id, spots)
	local r = mobs[id]
	for _, s in spots do
		local o = { at = Vector3.new(s[1], s[2], s[3]), r = s[4], from = s[5], t = s[6], hieu = s[7], ten = s[8] }
		o.hinh = r and o.ten and takeHinh(o.ten) or nil
		if o.hinh then
			o.tu = r.pos + Vector3.new(0, r.k.height * 0.8, 0)
			o.hinh.model.Parent = folder
		end
		table.insert(fires, o)
	end
end
function boFire(i: number)
	local o = table.remove(fires, i)
	if o.ring then
		ctx.Fx.ringOff(o.ring)
	end
	if o.hinh then
		o.hinh.model.Parent = nil
		hinhPool[o.ten] = hinhPool[o.ten] or {}
		table.insert(hinhPool[o.ten], o.hinh)
	end
end

-- bị đẩy lùi hay hút lại
function on.day(dx, dz, nhanh, giay)
	if ctx.day then
		ctx.day(Vector3.new(dx, 0, dz), nhanh, giay)
	end
end

-- chuông trong bụng cá kêu
function on.keu(id)
	local r = mobs[id]
	if r then
		r.keuAt = ctx.now()
		ctx.Fx.play("ChuongKeu", r.pos + Vector3.new(0, r.k.height * 0.6, 0), "ThapChuong")
	end
end

-- ống thở nối hai thợ lặn: mỗi mắt ống một khối, võng giữa hai NoiOng. Chỉ máy mình vẽ
local ong = nil -- { mat = { { model, parts, offs } }, a = id người nặng, b = id người nhẹ }
function boOng()
	for _, h in ong and ong.mat or {} do
		h.model:Destroy()
	end
	ong = nil
end
function on.ong(id)
	if ong and (ong.a == id or ong.b == id) then
		for _, i in { ong.a, ong.b } do
			local r = mobs[i]
			if r then
				r.dut = true
				ctx.Fx.play("NeBui", r.pos + Vector3.new(0, r.k.height * 0.7, 0))
			end
		end
		boOng()
	end
end
local MAT_ONG = 14
local function dau(r): BasePart?
	local b = r and r.body
	if b and b.noi == nil then
		b.noi = b.model:FindFirstChild("NoiOng", true) or false
	end
	return b and b.noi or nil
end
local function stepOng(count: number): number
	if not ong then
		local a, b = nil, nil
		for _, r in mobs do
			if r.body and not r.dead and not r.dut then
				a = r.kind == "ThoLanNang" and r or a
				b = r.kind == "ThoLanNhe" and (r.sot or 0) > 0 and r or b
			end
		end
		local trum = a and b and dau(a) and dau(b) and ReplicatedStorage.DoHoa:FindFirstChild("Map3_Trum")
		local mau = trum and trum:FindFirstChild("OngTho")
		if not mau then
			return count
		end
		ong = { mat = {}, a = a.id, b = b.id }
		for i = 1, MAT_ONG do
			local m = mau:Clone()
			local h = { model = m, parts = {}, offs = {} }
			local giua = CFrame.new((m:GetBoundingBox()).Position)
			for _, p in m:GetDescendants() do
				if p:IsA("BasePart") then
					quiet(p)
					p.CastShadow = false
					if p.Name ~= ArtNames.KHOP then
						table.insert(h.parts, p)
						table.insert(h.offs, giua:ToObjectSpace(p.CFrame))
					end
				end
			end
			m.Parent = folder
			ong.mat[i] = h
		end
	end
	local a, b = mobs[ong.a], mobs[ong.b]
	local na, nb = dau(a), dau(b)
	if not na or not nb or a.dead or b.dead then
		boOng()
		return count
	end
	local p, q = na.Position, nb.Position
	local san, vong = math.min(a.pos.Y, b.pos.Y) + 0.4, math.clamp((24 - (p - q).Magnitude) * 0.35, 0.6, 7)
	local function diem(u: number): Vector3
		local v = p:Lerp(q, u) - Vector3.new(0, vong * 4 * u * (1 - u), 0)
		return Vector3.new(v.X, math.max(san, v.Y), v.Z)
	end
	for i, h in ong.mat do
		local x, y = diem((i - 1) / MAT_ONG), diem(i / MAT_ONG)
		local d = (y - x).Magnitude
		local cf = d > 0.01 and CFrame.lookAt((x + y) / 2, y) or CFrame.new(x)
		for j, part in h.parts do
			local size = part:GetAttribute("DaiGoc") or part.Size.Z
			part:SetAttribute("DaiGoc", size)
			if math.abs(part.Size.Z - size * math.max(1, d * 1.1)) > 0.05 then
				part.Size = Vector3.new(part.Size.X, part.Size.Y, size * math.max(1, d * 1.1))
			end
			count += 1
			moveParts[count], moveCFs[count] = part, cf * h.offs[j]
		end
	end
	return count
end

-- giơ kiếm gạt đòn
function on.gat(id, untilT)
	local r = mobs[id]
	if r and not r.dead then
		r.guardTill = untilT
	end
end

-- ===== bẫy sắt của Kẻ Gài Bẫy =====
local bayMau = nil
local function makeBay(): Model
	if not bayMau then
		local kit = ReplicatedStorage.DoHoa:FindFirstChild("Map2_Quai")
		local src = kit and kit:FindFirstChild("BaySat")
		if src and src:IsA("Model") then
			bayMau = src:Clone()
		else
			bayMau = Instance.new("Model")
			local p = Instance.new("Part")
			p.Shape, p.Size, p.CFrame, p.Color, p.Material = Enum.PartType.Cylinder, Vector3.new(0.3, 3, 3), CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(110, 60, 50), Enum.Material.Metal
			p.Parent = bayMau
		end
		for _, p in bayMau:GetDescendants() do
			if p:IsA("BasePart") then
				quiet(p)
			end
		end
		bayMau.PrimaryPart = nil
		bayMau.WorldPivot = CFrame.identity -- khung đo theo hướng của pivot: phải dựng thẳng trước
		local khung, co = bayMau:GetBoundingBox()
		bayMau.WorldPivot = CFrame.new(khung.Position - Vector3.new(0, co.Y / 2, 0)) -- tâm ngay dưới đế, mẫu đặt đâu cũng được
	end
	return bayMau:Clone()
end

-- u: 0 há răng, 1 sập
local function hamBay(o, u: number)
	for name, goc in o.ham do
		o.model[name]:PivotTo(goc * CFrame.Angles(0, 0, math.rad(82) * u * (name == "HamTrai" and -1 or 1)))
	end
end

-- ===== tơ hồng của Bà Mối Tổ Quạ: sợi đỏ nối bà với người bị buộc, sắp siết thì dày lên =====
local tos = {}
function on.to(id, userId, t, till)
	local p = Instance.new("Part")
	p.Name, p.Material, p.Color, p.CastShadow = "ToHong", Enum.Material.Neon, Color3.fromRGB(214, 36, 62), false
	quiet(p)
	p.Parent = folder
	table.insert(tos, { id = id, who = userId, t = t, till = till, part = p })
end
local function boTo(i: number)
	tos[i].part:Destroy()
	table.remove(tos, i)
end
function on.toTan(id, t)
	for i = #tos, 1, -1 do
		if tos[i].id == id and tos[i].t == t then
			ctx.Fx.play("NeBui", tos[i].part.Position)
			boTo(i)
		end
	end
end
local function stepTo(now: number)
	for i = #tos, 1, -1 do
		local o = tos[i]
		local r = mobs[o.id]
		local who = game:GetService("Players"):GetPlayerByUserId(o.who)
		local root = who and who.Character and who.Character.PrimaryPart
		if not r or not root or now > o.till + 1 then
			boTo(i)
		else
			local a, b = r.pos + Vector3.new(0, r.k.height * 0.55, 0), root.Position
			local w = 0.12 + 0.3 * math.clamp((now - o.t) / (o.till - o.t), 0, 1)
			o.part.Size = Vector3.new(w, w, math.max(0.1, (b - a).Magnitude))
			o.part.CFrame = CFrame.lookAt((a + b) / 2, b)
		end
	end
end

function giveBay(id: number)
	local o = bays[id]
	if o then
		bays[id] = nil
		o.model:Destroy()
		if o.ring then
			ctx.Fx.ringOff(o.ring)
		end
	end
end

function on.bay(d)
	giveBay(d[1])
	local at = Vector3.new(d[2], d[3], d[4])
	local model = makeBay()
	model:PivotTo(CFrame.new(at) * CFrame.Angles(0, d[1] * 1.3, 0))
	local o = { at = at, len = d[5], till = d[6], model = model, ham = {}, u = 1 }
	for _, name in { "HamTrai", "HamPhai" } do
		local h = model:FindFirstChild(name)
		if h and h:IsA("Model") then
			local khop = h:FindFirstChild(ArtNames.KHOP)
			if khop and khop:IsA("BasePart") then
				h.PrimaryPart = khop -- xoay quanh bản lề
			end
			o.ham[name] = h:GetPivot()
		end
	end
	hamBay(o, 1)
	model.Parent = folder
	bays[d[1]] = o
	ctx.Fx.play("NeBui", at + Vector3.new(0, 0.5, 0))
end
function on.bayTan(id)
	giveBay(id)
end
function on.baySap(id)
	local o = bays[id]
	if o then
		hamBay(o, 1)
		o.sap = ctx.now()
		ctx.Fx.play("BunNo", o.at + Vector3.new(0, 1, 0), "BunNo")
	end
end

local function stepBays(now: number)
	for id, o in bays do
		if o.sap and now > o.sap + 1.6 or now > o.till + 1 then
			giveBay(id)
		elseif not o.sap then
			local u = 1 - math.clamp((now - o.len + 0.6) / 0.6, 0, 1) -- từ từ há răng, há hết là bắt đầu ăn
			if u ~= o.u then
				o.u = u
				hamBay(o, u)
			end
			local root = ctx.root()
			local gan = root and (root.Position - o.at).Magnitude < 34
			if gan and not o.ring then
				o.ring = ctx.Fx.ring(o.at, 1.7)
				ctx.Fx.ringAt(o.ring, o.at, 1.7, 0.4)
			elseif not gan and o.ring then
				ctx.Fx.ringOff(o.ring)
				o.ring = nil
			end
		elseif o.ring then
			ctx.Fx.ringOff(o.ring)
			o.ring = nil
		end
	end
end

function on.don(id, name, startAt, hitAt, endAt, userId)
	local r = mobs[id]
	if r and not r.dead and M.ATTACKS[name] then
		calm(r)
		r.flinchTill = 0
		r.atk = { name = name, startAt = startAt, hitAt = hitAt, endAt = endAt, userId = userId, warned = false }
		if M.ATTACKS[name].shape == "ken" then
			AmThanh.play("CQ_Bao", r.goal)
		end
	end
end

-- kèn thổi trọn: vòng tiếng loang ra, lính sắp tới
function on.ken(id, _n)
	local r = mobs[id]
	local root = ctx.root()
	if r and not r.dead and root then
		ctx.Fx.play("SongDat", r.goal, false)
		if (root.Position - r.goal).Magnitude < 90 then
			ctx.Hud.banner(ctx.Lang.get("B_KEN"), 2, ctx.Theme.GUC)
		end
	end
end

-- nện đất: vòng sóng loang ra, nhảy hoặc lăn qua
function on.song(id, t, d)
	local r = mobs[id]
	local at = Vector3.new(d[1], d[2], d[3])
	local eye = workspace.CurrentCamera
	if not r or eye and (eye.CFrame.Position - at).Magnitude > SHOW then
		return
	end
	local parts = {}
	for i = 1, WAVE do
		parts[i] = ctx.Fx.take("VongSong")
	end
	table.insert(waves, { t = t, at = at + Vector3.new(0, 0.4, 0), range = d[4], speed = d[5], parts = parts })
	ctx.Fx.play("SongDat", at + Vector3.new(0, 0.5, 0))
	local root = ctx.root()
	if root and (root.Position - at).Magnitude < 40 then
		ctx.Fx.kick(0.25)
	end
end

function on.lao(id, t, d)
	local r = mobs[id]
	if r and not r.dead then
		local fx, fz = BL.forward(d[3])
		r.dash = { t = t, from = Vector3.new(d[1], r.goal.Y, d[2]), dir = Vector3.new(fx, 0, fz), yaw = d[3], range = d[4], speed = d[5], till = t + d[4] / d[5] }
	end
end

function on.ban(id, seq, t, d)
	local key = id .. ":" .. seq
	giveArrow(key)
	local fx, fz = BL.forward(d[4])
	local ball = d[7] ~= nil and d[7] ~= "BanNo" and d[7] ~= "CungManh" and d[7] ~= "CungBa"
	local cfg = M.ATTACKS[d[7]] or M.ATTACKS.BanNo
	local hinh = cfg.hinh and takeHinh(cfg.hinh) or nil
	local r = mobs[id]
	if r and cfg.hinh == "RiuNem" then
		r.tayTill = t + cfg.recover * 0.8 -- vừa ném xong: tay không, một lát sau rút cây khác
	end
	ball = ball and not cfg.hinh
	arrows[key] = { hinh = hinh, ten = cfg.hinh, xoay = cfg.xoay, part = not hinh and (ball and takeBall() or takeArrow()) or nil, ball = ball, speed = cfg.speed, full = cfg.range, t = t, from = Vector3.new(d[1], d[2] + CHEST, d[3]), dir = Vector3.new(fx, d[5], fz), range = d[6], fresh = true }
end

function on.het(id, seq)
	giveArrow(id .. ":" .. seq)
end

function on.khung(id, untilT)
	local r = mobs[id]
	if r and not r.dead then
		calm(r)
		r.flinchTill = untilT
	end
end

function on.choang(id, untilT)
	local r = mobs[id]
	if r and not r.dead then
		calm(r)
		r.stunTill = untilT
		ctx.Fx.play("Choang", r.pos + Vector3.new(0, r.k.height, 0))
	end
end

-- nanh, gạc vừa gãy: chép đúng bộ phận đó ra, văng lên rồi rơi nằm dưới đất một lúc
local manh = {}
local function roiMon(r)
	for i, g in r.body.proto.groups do
		if table.find(r.k.sot.phan, g.name) == r.sot + 1 and #r.body.parts[i] > 0 then -- đúng món vừa gãy
			local m = Instance.new("Model")
			m.Name = "ManhGay"
			for _, p in r.body.parts[i] do
				local c = p:Clone()
				c.LocalTransparencyModifier = 0
				quiet(c)
				c.Parent = m
			end
			local khung = m:GetBoundingBox()
			m.WorldPivot = khung
			m.Parent = folder
			local a = r.yaw + math.pi / 2 -- văng sang bên trái đầu
			table.insert(manh, { model = m, cf = khung, t = ctx.now(), vx = -math.sin(a) * 9, vz = -math.cos(a) * 9, san = r.pos.Y + 0.35 })
		end
	end
end
local function stepManh(now: number)
	for i = #manh, 1, -1 do
		local o = manh[i]
		local t = now - o.t
		if t > MANH + 2 then
			o.model:Destroy()
			table.remove(manh, i)
		elseif not o.nam or t > MANH then
			local cao = o.cf.Position.Y - o.san
			local roi = (16 + math.sqrt(256 + 140 * math.max(0, cao))) / 70 -- lúc chạm đất: lên 16, rơi 35 t^2
			local u = math.min(t, roi)
			local lun = math.max(0, t - MANH) * 0.6 -- hết giờ thì lún xuống tro
			local at = o.cf.Position + Vector3.new(o.vx * u, 16 * u - 35 * u * u - lun, o.vz * u)
			o.model:PivotTo(CFrame.new(at) * CFrame.Angles(0, u * 3, u / roi * math.pi * 1.5) * o.cf.Rotation)
			if t >= roi and not o.nam then
				o.nam = true
				ctx.Fx.play("NeBui", at)
			end
		end
	end
end

function on.vo(id, con)
	local r = mobs[id]
	if r then
		r.sot = con
		local roi = r.k.sot.truoc or r.k.sot.roi
		if roi then
			r.gayTill = ctx.now() + r.k.sot.khuyu + 0.3
			if r.body then
				roiMon(r)
			end
		end
		if r.body then
			hideSot(r, r.body)
			ctx.Fx.play(roi and "GuongVo" or "BunNo", r.pos + Vector3.new(0, r.k.height * 0.7, 0))
		end
	end
end

function on.mau(id, hp)
	local r = mobs[id]
	if r then
		r.hp = hp
	end
end

function on.chet(id)
	local r = mobs[id]
	if not r or r.dead then
		return
	end
	calm(r)
	r.dead, r.out.dead, r.deadAt, r.hp, r.vel = true, true, ctx.now(), 0, Vector3.zero
	if r.body then
		r.body.gui.Enabled = false
	end
end

local function onBeat(b: buffer)
	if typeof(b) ~= "buffer" then
		return
	end
	local t = buffer.readf64(b, 0)
	ML.unpack(b, function(id, x, y, z, yaw, state, hp)
		local r = mobs[id]
		if not r or r.dead or t <= r.seenT then -- gói tới lộn thứ tự thì bỏ
			return
		end
		local at = Vector3.new(x, y, z)
		local gap = t - r.seenT
		local v = gap < 0.4 and (at - r.goal) / gap or Vector3.zero
		r.vel = v.Magnitude < 45 and v or Vector3.zero
		r.goal, r.goalYaw, r.seenT, r.state, r.hp = at, yaw, t, state, hp
	end)
end

-- ===== API cho phần khác =====
-- hình của một con đang vẽ ở đâu (bài thử)
function V.hinh(id: number): (Model?, Vector3?)
	local r = mobs[id]
	return r and r.body and r.body.model, r and r.pos
end

function V.get(id: number)
	local r = mobs[id]
	return r and r.out or nil
end

-- lính canh đưa tù và lên miệng tới lúc till (CoQuanView gọi khi nó nghi, khi nó thổi)
function V.thoiTu(id: number, till: number)
	local r = mobs[id]
	if r then
		r.thoiTill = till
	end
end

-- hình của con này đang dựng ở máy mình, chưa dựng thì nil (CoQuanView vẽ viền lính canh)
function V.model(id: number): Model?
	local r = mobs[id]
	return r and r.body and r.body.model or nil
end

-- đang giả làm gốc cây, chưa ai đánh trúng: khóa mục tiêu không được lộ nó ra
local function dangRinh(r): boolean
	return r.k.rinh == true and r.state == "idle" and r.hp > 0.999
end

-- con gần nhất. Có look: chỉ tính con phía trước mặt, ưu tiên con nằm giữa hướng nhìn
function V.nearest(pos: Vector3, range: number, look: Vector3?)
	local best, score
	local lx, lz = look and look.X or 0, look and look.Z or 0
	local lm = math.sqrt(lx * lx + lz * lz)
	for _, r in mobs do
		if not r.dead and not dangRinh(r) then
			local dx, dz = r.pos.X - pos.X, r.pos.Z - pos.Z
			local d = math.sqrt(dx * dx + dz * dz)
			if d <= range and math.abs(r.pos.Y - pos.Y) < 16 then
				local s = d
				if lm > 0.01 and d > 0.5 then
					local dot = (dx * lx + dz * lz) / (d * lm)
					s = dot > 0.25 and d * (1.8 - dot) or math.huge
				end
				if s < (score or math.huge) then
					best, score = r, s
				end
			end
		end
	end
	return best and best.out or nil
end

-- vừa chém trúng: khựng hình một nhịp cho đã tay
-- đang trúng độc / đóng băng thì thanh máu đổi màu cho tới lúc hết
function V.setChat(id: number, chat: string, now: number)
	local r, secs = mobs[id], Chat.NO[chat].secs
	if r and secs then
		r.chat, r.chatTill = chat, now + secs
	end
end

function V.flinch(id: number, now: number)
	local r = mobs[id]
	if r and not r.dead then
		r.freezeTill = now + 0.05
		if not r.atk and now >= r.stunTill then
			r.flinchTill = math.max(r.flinchTill, now + 0.16)
		end
	end
end

-- lúc đòn quái gần nhất sẽ chạm mình, nil nếu không có đòn nào nhắm tới (autotest dùng)
-- đòn sắp trúng mình sớm nhất: lúc trúng, con đang đánh
function V.nextHit(now: number): (number?, any)
	local root = ctx and ctx.root()
	if not root then
		return nil
	end
	local best, who
	for _, r in mobs do
		local a = r.atk
		if a and not r.dead and a.userId == ctx.me.UserId then
			local cfg = M.ATTACKS[a.name]
			local d = ((root.Position - r.pos) * Vector3.new(1, 0, 1)).Magnitude
			local due = a.hitAt + (cfg.speed and math.max(0, d - (cfg.front or 0)) / cfg.speed or 0)
			local reach = cfg.shape == "lua" and -1 or cfg.range * (r.elite and M.ELITE.reach or 1) + 3 -- đòn thả lửa thì xem vòng dưới đất
			if due > now and d <= reach and (not best or due < best) then
				best, who = due, r
			end
		end
	end
	for _, o in fires do
		local d = ((root.Position - o.at) * Vector3.new(1, 0, 1)).Magnitude
		if o.t > now and d <= o.r and (not best or o.t < best) then
			best, who = o.t, nil
		end
	end
	return best, who
end

-- ===== mỗi khung hình =====
-- dáng giữ: động tác mới thì chạy từ lúc vào dáng rồi đứng ở mốc cuối
local function held(r, name: string, now: number)
	local clip = DT.lay(r.kind, name)
	if r.heldName ~= name then
		r.heldName, r.heldAt = name, now
	end
	return clip and DT.theoGiay(clip, now - r.heldAt) or Poses.eval(MP[r.set][name], 0)
end
local function wantPose(r, now: number)
	local set = MP[r.set]
	if set.Rinh then -- vừa trồi lên khỏi đất
		local rinh = dangRinh(r)
		if r.nap and not rinh then
			ctx.Fx.play("NeBui", r.pos + Vector3.new(0, 0.5, 0))
		end
		r.nap = rinh
	end
	if r.gone then
		return held(r, "Dung", now), 9
	elseif r.dead then
		return held(r, "Chet", now), 9
	elseif now < r.stunTill then
		return held(r, set.Gay and now < (r.gayTill or 0) and "Gay" or "Choang", now), 10
	elseif now < r.flinchTill then
		return held(r, "Khung", now), 38
	end
	if r.state == "day" then -- đang lồm cồm đứng dậy: từ thế nằm về thế đứng, chậm
		return held(r, "Dung", now), 2.6
	end
	local a = r.atk
	if a then
		if now <= a.endAt then
			local u
			if now < a.hitAt then
				u = (now - a.startAt) / math.max(0.01, a.hitAt - a.startAt)
			else
				u = 1 + (now - a.hitAt) / math.max(0.01, a.endAt - a.hitAt)
			end
			r.heldName = nil
			local clip = DT.lay(r.kind, a.name)
			return clip and DT.theoU(clip, math.clamp(u, 0, 2)) or Poses.eval(set[a.name], math.clamp(u, 0, 2)), 36
		end
		r.atk = nil
	end
	if now < r.guardTill and set.Do then
		return held(r, "Do", now), 30
	end
	if r.thoiTill and now < r.thoiTill and set.ThoiTu then
		local goc, p = held(r, "ThoiTu", now), { dongTac = true }
		for _, g in r.body.proto.groups do
			local d = MP.DOI_THOI_TU[g.name]
			p[g.name] = (d and CFrame.new(d[1], d[2], d[3]) or CFrame.identity) * DT.xoay(goc[g.name] or ZERO)
		end
		return p, 12
	end
	if set.Rinh and dangRinh(r) and r.speed <= 1 then
		return held(r, "Rinh", now), 14
	end
	r.heldName = nil
	if DT.co(r.kind) then
		local di, dung = DT.lay(r.kind, "Di"), DT.lay(r.kind, "Dung")
		if di and r.speed > 1 then
			return DT.theoVong(di, r.phase / (2 * math.pi)), 18
		elseif dung then
			local p = DT.theoGiay(dung, now + r.id * 0.37, true) -- cả bầy đứng thở lệch nhịp nhau
			if r.speed > 1 and not di then -- chưa có động tác đi thì mượn nhịp chân cũ
				DT.themGoc(p, MP.gait(r.set, {}, r.phase, math.clamp((r.speed - 3) / (r.k.run - 3), 0, 1)))
			end
			return p, 18
		end
	end
	local p = Poses.eval(set.Dung, 0)
	if r.speed > 1 then
		p = MP.gait(r.set, p, r.phase, math.clamp((r.speed - 3) / (r.k.run - 3), 0, 1))
	else
		p.cao = (p.cao or 0) + math.sin(now * 2.2 + r.id) * 0.05 -- thở
	end
	return p, 18
end

local function moveRecord(r, now: number, dt: number)
	local goal, rate, yaw = r.goal, 15, r.goalYaw
	local d = r.dash
	if d then
		if r.seenT >= d.till or now > d.till + 0.6 then
			r.dash = nil
		else
			goal = d.from + d.dir * math.clamp((now - d.t) * d.speed, 0, d.range)
			goal = Vector3.new(goal.X, r.goal.Y, goal.Z)
			rate, yaw = 32, d.yaw
		end
	elseif not r.dead then
		goal += r.vel * math.clamp(now - r.seenT, 0, 0.18)
	end
	local before = r.pos
	if (goal - before).Magnitude > 28 then
		r.pos = goal
	else
		r.pos = before:Lerp(goal, 1 - math.exp(-rate * dt))
	end
	r.yaw += BL.angleDiff(r.yaw, yaw) * (1 - math.exp(-16 * dt))
	local dx, dz = r.pos.X - before.X, r.pos.Z - before.Z
	local run = math.sqrt(dx * dx + dz * dz)
	if run < 6 and dt > 0 then
		r.speed += (run / dt - r.speed) * (1 - math.exp(-12 * dt))
		local fx, fz = BL.forward(r.yaw)
		r.phase += run * (r.thu and 0.72 or 1.0) / (r.elite and M.ELITE.scale or 1) * (dx * fx + dz * fz < 0 and -1 or 1)
	end
	r.out.pos = r.pos
end

-- xếp dáng, đưa các khối vào danh sách dời chung. Trả về khung của đầu
local function place(r, now: number, dt: number, count: number): (number, CFrame)
	local b = r.body
	local cur = r.cur
	if now >= r.freezeTill then
		local want, rate = wantPose(r, now)
		local a = 1 - math.exp(-rate * dt)
		for _, g in b.proto.groups do
			local w, c = want[g.name], cur[g.name]
			if not c then
				c = { 0, 0, 0 }
				cur[g.name] = c
			end
			if want.dongTac or c.cf then
				DT.khop(c, w, want.dongTac, a)
			else
				w = w or ZERO
				c[1] += (w[1] - c[1]) * a
				c[2] += (w[2] - c[2]) * a
				c[3] += (w[3] - c[3]) * a
			end
		end
		DT.caNguoi(cur, want, a)
	end
	local big = r.elite and M.ELITE.scale or 1
	local base
	if cur.CaNguoi then
		base = CFrame.new(r.pos) * CFrame.Angles(0, r.yaw, 0) * DT.khung(cur.CaNguoi, big)
	else
		base = CFrame.new(r.pos + Vector3.new(0, (cur.cao or 0) * big, 0)) * CFrame.Angles(0, r.yaw, 0)
	end
	local hien, the = b.hien, nil
	if hien then
		the = (r.hp or 1) <= VO and "vo" or "lanh"
		if r.the and r.the ~= the and the == "vo" and not r.dead then
			ctx.Fx.play("ReNo", r.pos + Vector3.new(0, r.k.height * 0.6, 0), "VoSanh")
		end
		r.the = the
	end
	local world, head = b.world or {}, base
	b.world = world
	local tayKhong = r.tayTill and now < r.tayTill
	for i, g in b.proto.groups do
		local c = cur[g.name] or ZERO
		local cf = (g.dad and world[g.dad] or base) * g.link * DT.khung(c, big)
		world[i] = cf
		if g.name == "Dau" then
			head = cf
		end
		local offs = g.offs
		if tayKhong and g.name == "VuKhi" then
			cf = CAT
		end
		for j, p in b.parts[i] do
			count += 1
			moveParts[count] = p
			moveCFs[count] = hien and hien[p] and hien[p] ~= the and CAT or cf * offs[j]
		end
	end
	return count, head
end

local function showBar(r)
	local b = r.body
	local chat = r.chat and ctx.now() < r.chatTill and r.chat or nil
	if b.chat ~= chat then
		b.chat, b.mau = chat, b.mau or b.fill.BackgroundColor3
		b.fill.BackgroundColor3 = chat and Color3.fromRGB(table.unpack(Chat.MAU[chat])) or b.mau
	end
	local show = r.hp < 0.999 and not r.dead
	if b.gui.Enabled ~= show then
		b.gui.Enabled = show
	end
	if show and r.bar ~= r.hp then
		r.bar = r.hp
		b.fill.Size = UDim2.fromScale(math.clamp(r.hp, 0, 1), 1)
	end
end

local function warnAttack(r, now: number, head: CFrame)
	local a = r.atk
	if not a or now >= a.hitAt or r.dead then
		giveStrip(r)
		dropRing(r)
		return
	end
	local cfg = M.ATTACKS[a.name]
	if not a.warned and a.hitAt - now < WARN then
		a.warned = true
		ctx.Fx.play("BaoDon", (head * CFrame.new(0, r.thu and 0.6 or 1, -1)).Position)
	end
	if cfg.shape == "ring" or cfg.shape == "cone" and cfg.half >= math.pi then -- đòn quanh mình, nện đất: vòng dưới đất, ruột đầy là lúc trúng (sóng: lúc bắt đầu loang)
		r.ring = r.ring or ctx.Fx.ring(r.pos, cfg.range)
		ctx.Fx.ringAt(r.ring, r.pos, cfg.range, (now - a.startAt) / (a.hitAt - a.startAt))
	end
	if cfg.shape == "cone" or cfg.shape == "lua" or cfg.shape == "ring" then
		return
	end
	if not r.strips then
		r.strips = {}
		for i = 1, cfg.fan or 1 do
			r.strips[i] = takeStrip()
		end
	end
	local s = r.strips[1]
	local u = math.clamp((now - a.startAt) / (a.hitAt - a.startAt), 0, 1)
	if cfg.shape == "dash" then
		-- vạch dưới đất: chó sẽ lao dọc theo đây. Dài đúng tới chỗ mõm, mũi giáo còn trúng (range + front)
		local dai = cfg.range + (cfg.front or 0)
		s.Size = Vector3.new(cfg.half * 2, 0.1, dai)
		s.CFrame = CFrame.new(r.pos + Vector3.new(0, 0.14, 0)) * CFrame.Angles(0, r.yaw, 0) * CFrame.new(0, 0, -dai / 2)
		s.Transparency = 0.85 - 0.35 * u
	else
		-- tia ngắm ngang ngực, càng sắp bắn càng rõ
		if not a.seeAt or now >= a.seeAt then
			a.seeAt = now + 0.1
			local fx, fz = BL.forward(r.yaw)
			local slope = 0
			local who = game:GetService("Players"):GetPlayerByUserId(a.userId or 0)
			local body = who and who.Character and who.Character.PrimaryPart
			if body then
				local v = body.Position - r.pos
				slope = math.clamp((v.Y - 3) / math.max(6, math.sqrt(v.X * v.X + v.Z * v.Z)), -0.6, 0.6)
			end
			local dir = Vector3.new(fx, slope, fz) * cfg.range
			local hit = workspace:Raycast(r.pos + Vector3.new(0, CHEST, 0), dir, shotRay)
			a.slope, a.len = slope, math.max(2, hit and hit.Distance or dir.Magnitude)
		end
		local w = 0.12 + 0.2 * u
		for i, one in r.strips do -- bắn chùm: mỗi viên một tia, đứng giữa hai tia là né được
			local len = cfg.fan and math.min(a.len, 34) or a.len
			one.Size = Vector3.new(w, w, len)
			one.CFrame = CFrame.new(r.pos + Vector3.new(0, CHEST, 0)) * CFrame.Angles(0, r.yaw + (cfg.fan and (i - (cfg.fan + 1) / 2) * cfg.spread or 0), 0) * CFrame.Angles(math.atan(a.slope), 0, 0) * CFrame.new(0, 0, -len / 2)
			one.Transparency = a.hitAt - now < M.LOCK and 0.1 or 0.75 - 0.4 * u -- khóa hướng rồi thì sáng hẳn
		end
	end
end

local function stepArrows(now: number, count: number): number
	for key, a in arrows do
		local gone = (now - a.t) * a.speed
		local over = gone - a.range
		if over > (not a.ball and a.range < a.full - 0.5 and a.speed * 1.5 or 0) then -- tên cắm vào tường thì để lại 1,5 giây, cầu lửa thì nổ
			if a.ball then
				ctx.Fx.play("LuaRoi", a.from + a.dir * a.range)
			end
			giveArrow(key)
		else
			local at = a.from + a.dir * math.clamp(gone, 0, a.range)
			local cf = CFrame.lookAt(at, at + a.dir)
			if a.fresh then
				a.fresh = false
				if a.hinh then
					a.hinh.model.Parent = folder
				end
			end
			if a.hinh then
				cf *= a.xoay and CFrame.Angles(-gone * 0.45, 0, 0) or CFrame.Angles(0, 0, math.sin(gone * 0.5) * 0.35)
				for i, p in a.hinh.parts do
					count += 1
					moveParts[count], moveCFs[count] = p, cf * a.hinh.offs[i]
				end
				continue
			end
			if a.part.Parent ~= folder then
				a.part.CFrame = cf
				a.part.Parent = folder
				local trail = a.part:FindFirstChildOfClass("Trail")
				if trail then
					trail:Clear()
				end
			end
			count += 1
			moveParts[count] = a.part
			moveCFs[count] = cf
		end
	end
	return count
end

local function stepFires(now: number)
	for i = #fires, 1, -1 do
		local o = fires[i]
		if o.hinh then -- lưới bay vòng cung tới chỗ rơi, nằm lại một lúc
			local u = math.clamp((now - o.from) / (o.t - o.from), 0, 1)
			local cf = CFrame.new(o.tu:Lerp(o.at + Vector3.new(0, 0.4, 0), u) + Vector3.new(0, 16 * u * (1 - u), 0)) * CFrame.Angles(0, u * 4, 0)
			for j, p in o.hinh.parts do
				p.CFrame = cf * o.hinh.offs[j]
			end
		end
		if now >= o.t then
			if now - o.t < 0.5 and not o.xong then
				ctx.Fx.play(o.hieu or "LuaRoi", o.at + Vector3.new(0, 1, 0))
			end
			if o.ring then
				ctx.Fx.ringOff(o.ring)
				o.ring = nil
			end
			o.xong = true
			if not o.hinh or now - o.t > 1.2 then
				boFire(i)
			end
		elseif now >= o.from then
			o.ring = o.ring or ctx.Fx.ring(o.at, o.r)
			ctx.Fx.ringAt(o.ring, o.at, o.r, (now - o.from) / (o.t - o.from))
		end
	end
end

local function stepWaves(now: number, count: number): number
	for i = #waves, 1, -1 do
		local w = waves[i]
		local gone = (now - w.t) * w.speed
		if gone > w.range then
			for _, p in w.parts do
				ctx.Fx.give(p)
			end
			table.remove(waves, i)
		else
			gone = math.max(1, gone)
			for j, p in w.parts do
				p.Size = Vector3.new(math.max(0.5, gone * 0.22), p.Size.Y, p.Size.Z)
				count += 1
				moveParts[count] = p
				moveCFs[count] = CFrame.new(w.at) * CFrame.Angles(0, j / WAVE * math.pi * 2, 0) * CFrame.new(0, 0, -gone)
			end
		end
	end
	return count
end

local function dissolve(r, now: number): boolean -- true = tan hết
	local t = now - r.deadAt
	if not r.fade then
		r.fade = 0
		local name = r.gone and "TanBien" or (r.elite or r.k.big) and "BossChet" or ctx.Fx.template("TanTro") and "TanTro" or "NeBui"
		ctx.Fx.play(name, r.pos + Vector3.new(0, r.k.height * 0.4, 0))
	end
	local a = math.clamp((t - FALL) / FADE, 0, 1)
	if a - r.fade > 0.07 or (a >= 1 and r.fade < 1) then
		r.fade = a
		for i, p in r.body.all do
			p.Transparency = r.body.clear[i] + (1 - r.body.clear[i]) * a
		end
	end
	return a >= 1
end

function V.step(now: number, dt: number)
	if not ctx then
		return
	end
	frame += 1
	local cam = workspace.CurrentCamera
	local eye, look = cam and cam.CFrame.Position or Vector3.zero, cam and cam.CFrame.LookVector or Vector3.zAxis
	local count, built = 0, 0
	for id, r in mobs do
		local to = r.pos - eye
		local dist = to.Magnitude
		r.lag += dt
		local every = dist > 130 and 4 or dist > 75 and 2 or 1 -- ở xa thì diễn thưa hơn
		-- ngoài khung nhìn, không sát bên, không đang ra đòn: khỏi diễn kỹ. Đang ra đòn thì vẫn đủ nhịp để báo đòn đúng lúc
		if dist > V.unseen and not r.atk and not r.dash and to:Dot(look) < dist * 0.3 then
			every = 4
		end
		if every == 1 or (frame + id) % every == 0 then
			local step = r.lag
			r.lag = 0
			moveRecord(r, now, step)
			if r.body and dist > HIDE then
				giveStrip(r)
				dropRing(r)
				giveBody(r)
			elseif not r.body and dist < SHOW and built < 2 and not r.dead then
				built += 1
				takeBody(r)
			end
			if r.body then
				local head
				count, head = place(r, now, step, count)
				showBar(r)
				warnAttack(r, now, head)
				if r.dead and dissolve(r, now) then
					remove(id)
				end
			elseif r.dead then
				remove(id)
			end
		end
	end
	count = stepArrows(now, count)
	count = stepWaves(now, count)
	stepFires(now)
	stepBays(now)
	stepTo(now)
	stepManh(now)
	count = stepOng(count)
	V.moved = count
	for i = #moveParts, count + 1, -1 do
		moveParts[i], moveCFs[i] = nil, nil
	end
	if count > 0 then
		workspace:BulkMoveTo(moveParts, moveCFs, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

function V.start(theCtx)
	if ctx then
		return
	end
	ctx = theCtx
	local co = {}
	for _, name in Kho.quai(MAP) do
		local kit = ReplicatedStorage.DoHoa:FindFirstChild(name)
		for _, m in kit and kit:GetChildren() or {} do
			co[m.Name] = true
		end
	end
	for _, kind in M.ORDER do -- dựng sẵn mẫu để lúc gặp quái không khựng. Chỉ những con map này có: hình con khác server đã cất (server/KhoHinh)
		if co[kind] or TAM[kind] then
			protoOf(kind, false)
		end
	end
	protoOf("LinhDaoNgu", true)
	local tin, nhip = ctx.Net.channel(M.TIN), ctx.Net.channel(M.NHIP)
	tin.on(function(name, ...)
		local fn = on[name]
		if fn then
			fn(...)
		end
	end)
	nhip.on(onBeat)
	tin.send("san sang")
end

return V
