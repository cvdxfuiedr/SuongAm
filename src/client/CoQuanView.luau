-- Cơ quan trong map phía người chơi: cửa trượt, cần gạt, phiến đá lún, tên bay, đèn cháy và những thứ nó soi ra, dấu nghi ngờ trên đầu lính canh,
-- sương cửa cuộn, trời và tiếng nền theo khu. Server dựng khối trong workspace.DiaDiem.CoQuan, ở đây chỉ làm cho nó động.
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = require(ReplicatedStorage.Shared.CoQuanLogic)
local AmThanh = require(script.Parent.AmThanh)
local DatNen = require(script.Parent.DatNen)

local V = {}
local ctx, world, MobView
local items = {} -- [Model] = { kind, hinh, home, u = 0..1 đang động tới đâu, prompts }
local arrows = {} -- { part, from, dir, t, range }
local eyes = {} -- [id quái] = { muc, seen, at, gui }
local marks = {} -- [Model hay hình quái] = Highlight, thứ đang được đèn soi ra
local keys, te, lang, slowAt = 0, 0, nil, 0
local posts, line, arrow = {}, nil, nil -- vòng cọc sáng quanh chuông đang giữ, dòng đếm, mũi tên chỉ chuông
local MARKS = 12 -- Roblox chỉ vẽ được chừng 30 viền sáng một lúc
local SOI = { BanDap = Color3.fromRGB(255, 120, 80), LoTen = Color3.fromRGB(255, 120, 80), TuongNut = Color3.fromRGB(150, 220, 255), BaoDong = Color3.fromRGB(255, 80, 80) }

-- ===== lời nhắc =====
local function label(m: Model, r)
	local L = ctx.Lang
	local root = ctx.root()
	for _, pr in r.prompts do
		if r.kind == "CuaTat" then
			local inside = pr.Parent.Name == "NeoTrong"
			local at, look = r.home.Position, r.home.LookVector
			local side = root and C.side(root.Position.X - at.X, root.Position.Z - at.Z, look.X, look.Z)
			pr.Enabled = not m:GetAttribute("Mo") and side == (inside and "trong" or "ngoai") -- chỉ hiện lời nhắc ở phía mình đang đứng
			pr.ObjectText = L.get("P_CUATAT_TEN")
			pr.ActionText = inside and L.get("P_CUATAT") or keys >= C.CUA.chia and L.get("P_CUATAT_CHIA", keys) or L.get("P_CUATAT_KHOA")
		elseif r.kind == "CanGat" then
			pr.ActionText, pr.ObjectText = L.get("P_GAT"), L.get("P_GAT_TEN")
		elseif r.kind == "DenTru" then
			pr.ActionText, pr.ObjectText = L.get("P_DEN"), L.get("P_DEN_TEN")
			pr.Enabled = not m:GetAttribute("Sang")
		elseif r.kind == "ChuongLon" then
			pr.ActionText, pr.ObjectText = L.get("P_CHUONG"), L.get("P_CHUONG_TEN")
			pr.Enabled = not m:GetAttribute("Xong") and m:GetAttribute("Giu") == nil
		elseif r.kind == "BanTho" then
			pr.ActionText, pr.ObjectText = te > 0 and L.get("P_TE") or L.get("P_TE_THIEU"), L.get("P_TE_TEN")
			pr.Enabled = not m:GetAttribute("Sang")
		end
	end
end

-- ===== hình động =====
-- đích của từng loại: 1 = đã mở / đã gạt / đã lún
local function goal(m: Model, r): number
	if r.kind == "CuaTat" or r.kind == "Cua" then
		return m:GetAttribute("Mo") and 1 or 0
	elseif r.kind == "CanGat" then
		return m:GetAttribute("Gat") and 1 or 0
	elseif r.kind == "BanDap" then
		return (m:GetAttribute("Lun") or m:GetAttribute("Tat")) and 1 or 0
	end
	return 0
end
local SPEED = { CuaTat = 0.9, Cua = 1.4, CanGat = 3, BanDap = 9 }

local function pose(m: Model, r, now: number)
	local u = r.u
	if r.kind == "CuaTat" or r.kind == "Cua" then
		local shake = (u > 0 and u < 1 or m:GetAttribute("Sap")) and math.sin(now * 50) * 0.05 or 0 -- sắp đóng thì rung lên báo trước
		r.hinh:PivotTo(CFrame.new(shake, -(r.high + 0.3) * u * u, 0) * r.pivot)
	elseif r.kind == "CanGat" and r.can then
		r.can:PivotTo(r.canHome * CFrame.Angles(math.rad(-35 + 70 * u), 0, 0))
	elseif r.kind == "BanDap" then
		r.hinh:PivotTo(CFrame.new(0, -r.high * 0.6 * u, 0) * r.pivot)
	end
end

local function lamp(m: Model, r)
	local fire = r.hinh:FindFirstChild("Lua", true)
	local on = m:GetAttribute("Sang") == true
	if not fire then
		return
	elseif fire:IsA("BasePart") and on then
		fire.Material, fire.Color = Enum.Material.Neon, Color3.fromRGB(255, 190, 100)
	end
	for _, d in fire:GetDescendants() do
		if d:IsA("Light") or d:IsA("ParticleEmitter") then
			d.Enabled = on
		end
	end
	if on and not fire:FindFirstChildWhichIsA("Light", true) then
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness, l.Shadows = Color3.fromRGB(255, 190, 110), C.DEN.sang, 2, false
		l.Parent = fire:IsA("BasePart") and fire or fire:FindFirstChildWhichIsA("BasePart", true)
	end
end

local function add(m: Instance)
	if not m:IsA("Model") or items[m] then
		return
	end
	local kind = m:GetAttribute("Loai")
	local hinh = kind ~= "BaoDong" and m:WaitForChild("Hinh", 5)
	if not m.Parent or items[m] or kind ~= "BaoDong" and not hinh then
		return
	end
	local r: any = { kind = kind, hinh = hinh, prompts = {}, u = 0 }
	if hinh then
		local cf, size = hinh:GetBoundingBox()
		local chan = m:FindFirstChild("Chan")
		r.home, r.high, r.pivot = chan and chan.CFrame or cf, size.Y, hinh:GetPivot()
		r.can = hinh:FindFirstChild("Can", true)
		r.canHome = r.can and r.can:GetPivot()
		r.chuong = kind == "ChuongLon" and hinh:FindFirstChild("Chuong", true)
		r.chuongHome = r.chuong and r.chuong:GetPivot()
		for _, d in m:GetDescendants() do
			if d:IsA("ProximityPrompt") then
				table.insert(r.prompts, d)
			end
		end
	end
	items[m] = r
	r.u = goal(m, r)
	if hinh then
		pose(m, r, 0)
	end
	if kind == "DenTru" or kind == "BanTho" then
		lamp(m, r)
	end
	m.AttributeChanged:Connect(function(key)
		if not items[m] then
			return
		elseif key == "Sang" then
			lamp(m, r)
		end
		label(m, r)
	end)
	label(m, r)
end

-- ===== chuông lớn =====
local COC = 28
local cocRay: RaycastParams? = nil
local function ringOff()
	for _, p in posts do
		p:Destroy()
	end
	table.clear(posts)
end

local function ringOn(at: Vector3, tam: number)
	cocRay = cocRay or DatNen.ray(true)
	local ray = cocRay
	for i = 1, COC do
		local a = i / COC * 2 * math.pi
		local x, z = at.X + math.cos(a) * tam, at.Z + math.sin(a) * tam
		local hit = workspace:Raycast(Vector3.new(x, at.Y + 6, z), Vector3.new(0, -24, 0), ray)
		if hit then -- chỗ hụt chân (mép mái, vực) thì khỏi cắm cọc
			local p = Instance.new("Part")
			p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = "CocChuong", true, false, false, false, false
			p.Material, p.Color, p.Transparency, p.Size = Enum.Material.Neon, Color3.fromRGB(255, 206, 120), 0.25, Vector3.new(0.3, 3, 0.3)
			p.CFrame = CFrame.new(hit.Position + Vector3.new(0, 1.5, 0))
			p.Parent = workspace.Terrain
			table.insert(posts, p)
		end
	end
end

local function bells(now: number)
	local on, turn = nil, nil
	for m, r in items do
		if r.kind == "ChuongLon" and r.chuong then
			local quick = now - (r.lac or -99)
			local giu = m:GetAttribute("Giu")
			if quick < 8 then
				r.chuong:PivotTo(r.chuongHome * CFrame.Angles(math.rad(24) * math.exp(-quick * 0.45) * math.sin(quick * 3.4), 0, 0))
			elseif r.lac then
				r.chuong:PivotTo(r.chuongHome)
				r.lac = nil
			end
			if giu then
				on = m
				local base = r.pivot.Position
				if r.vong ~= true then
					r.vong = true
					ringOff()
					local box, size = r.hinh:GetBoundingBox()
					ringOn(Vector3.new(box.X, box.Y - size.Y / 2, box.Z), m:GetAttribute("Tam") or C.CHUONG.tam)
				end
				local left, dot, trong = C.CHUONG.secs - giu, m:GetAttribute("Dot") or 0, m:GetAttribute("Trong")
				line.Text = trong and ctx.Lang.get("CQ_GIU_BO", trong) or dot == 0 and ctx.Lang.get("CQ_GIU_SAP") or ctx.Lang.get("CQ_GIU", left, dot, #C.CHUONG.luc)
				line.TextColor3 = ctx.Hud.rgb(trong and ctx.Theme.MAU_CHU or ctx.Theme.KET_LIEU)
				for _, p in posts do
					p.Color = trong and Color3.fromRGB(255, 90, 70) or Color3.fromRGB(255, 206, 120)
				end
				local cam = workspace.CurrentCamera
				local _, seen = cam:WorldToViewportPoint(base + Vector3.new(0, 4, 0))
				local to = (base - cam.CFrame.Position) * Vector3.new(1, 0, 1)
				if not seen and to.Magnitude > 1 then
					local right = cam.CFrame.RightVector
					turn = math.atan2(to:Dot(right), to:Dot(Vector3.yAxis:Cross(right)))
				end
			elseif r.vong then
				r.vong = nil
				ringOff()
			end
		end
	end
	if V.demoing then
		return
	end
	if line.Visible ~= (on ~= nil) then
		line.Visible = on ~= nil
		ctx.Hud.giuChuong = on ~= nil -- khung gợi ý nhường chỗ (HuongDan)
		if not on then
			ringOff()
		end
	end
	ctx.Hud.point(arrow, turn, now)
end

local function nameOf(id: number): string
	local p = game:GetService("Players"):GetPlayerByUserId(id)
	return p and p.DisplayName or "?"
end

-- ===== đèn soi =====
local function lit(want)
	for what, h in marks do
		if not want[what] or not what.Parent then
			h:Destroy()
			marks[what] = nil
		end
	end
	for what, color in want do
		if not marks[what] then
			local h = Instance.new("Highlight")
			h.Name, h.Adornee, h.FillTransparency, h.OutlineColor, h.FillColor = "SoiRa", what, 0.8, color, color
			h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			h.Parent = what
			marks[what] = h
		end
	end
end

local function reveal(pos: Vector3?)
	local lamps, list = {}, {}
	for m, r in items do
		if r.kind == "DenTru" and m:GetAttribute("Sang") then
			table.insert(lamps, r.home.Position)
		end
	end
	for m, r in pos and #lamps > 0 and items or {} do
		local what, at = nil, nil
		if r.kind == "BaoDong" then
			local mob = MobView.get(m:GetAttribute("Con") or -1)
			what, at = mob and MobView.model(mob.id), mob and mob.pos
		elseif SOI[r.kind] and not m:GetAttribute("Tat") then
			what, at = r.hinh, r.home.Position
		end
		for _, l in what and at and lamps or {} do
			if (l - at).Magnitude <= C.DEN.soi then
				table.insert(list, { what, SOI[r.kind], (at - pos).Magnitude })
				break
			end
		end
	end
	table.sort(list, function(a, b)
		return a[3] < b[3]
	end)
	local want = {}
	for i = 1, math.min(MARKS, #list) do
		if list[i][3] < 120 then
			want[list[i][1]] = list[i][2]
		end
	end
	lit(want)
end

-- ===== lính canh nghi ngờ =====
local function gauge()
	local gui, back, fill = Instance.new("BillboardGui"), Instance.new("Frame"), Instance.new("Frame")
	gui.Name, gui.Size, gui.AlwaysOnTop, gui.LightInfluence, gui.MaxDistance = "NghiNgo", UDim2.fromOffset(12, 46), true, 0, 140
	back.Size, back.BackgroundColor3, back.BackgroundTransparency, back.BorderSizePixel = UDim2.fromScale(1, 1), Color3.new(0, 0, 0), 0.4, 0
	fill.AnchorPoint, fill.Position, fill.BorderSizePixel = Vector2.new(0, 1), UDim2.fromScale(0, 1), 0
	fill.Parent, back.Parent = back, gui
	gui.Parent = workspace.Terrain
	local spot = Instance.new("Attachment")
	spot.Parent = workspace.Terrain
	gui.Adornee = spot
	return { gui = gui, fill = fill, spot = spot }
end

V.gauge = gauge -- CoQuanRungView dùng cho quạ canh

local function eyeOff(id)
	local e = eyes[id]
	if e then
		eyes[id] = nil
		e.g.gui:Destroy()
		e.g.spot:Destroy()
	end
end

-- ===== tên bay =====
local function shoot(d)
	for i = 1, d.n do
		local p = ctx.Fx.take("MuiTen")
		local side = Vector3.new(-d.dz, 0, d.dx) * ((i - (d.n + 1) / 2) * 0.35)
		table.insert(arrows, { part = p, from = Vector3.new(d.x, d.y, d.z) + side, dir = Vector3.new(d.dx, 0, d.dz), t = d.t + (i - 1) * C.TEN.cach, range = d.range, shot = false })
	end
end

local function onFx(d)
	local at = d.x and Vector3.new(d.x, d.y, d.z)
	if d.kind == "cq_lun" then
		AmThanh.play("CQ_Lun", at)
	elseif d.kind == "cq_ten" then
		shoot(d)
	elseif d.kind == "cq_cua" then
		AmThanh.play(d.mo and "CQ_CuaMo" or "CQ_CuaDong", at)
		ctx.Fx.play("NeBui", at, false)
	elseif d.kind == "cq_gat" then
		AmThanh.play("CQ_Gat", at)
	elseif d.kind == "cq_den" then
		AmThanh.play("CQ_Den", at)
		ctx.Fx.play("DoChuan", at + Vector3.new(0, 4, 0), false)
	elseif d.kind == "cq_chuong" then
		for m, r in items do
			if m.Name == d.name then
				r.lac = ctx.now()
			end
		end
		AmThanh.play("CQ_ChuongLon", at)
		ctx.Fx.play("SongDat", at, false)
		ctx.Hud.banner(ctx.Lang.get("B_CHUONG", nameOf(d.userId)), 3, ctx.Theme.KET_LIEU)
	elseif d.kind == "cq_dot" then
		AmThanh.play("CQ_ChuongDot", at)
	elseif d.kind == "cq_xong" then
		for m, r in items do
			if m.Name == d.name then
				r.lac = ctx.now()
			end
		end
		AmThanh.play("CQ_ChuongLon", at)
		AmThanh.play("CQ_ChuongXong", at)
		ctx.Fx.play("SongDat", at, false)
		ctx.Fx.play("DoChuan", at, false)
		ctx.Hud.banner(ctx.Lang.get("B_CHUONG_XONG"), 3.5, ctx.Theme.KET_LIEU)
	elseif d.kind == "cq_hong" then
		AmThanh.play("CQ_ChuongHong", at)
		ctx.Hud.banner(ctx.Lang.get("B_CHUONG_HONG"), 2.5, ctx.Theme.MAU_CHU)
	elseif d.kind == "cq_te" then
		AmThanh.play("CQ_Te", at)
		ctx.Fx.play("HienRa", at + Vector3.new(0, 2, 0), false)
		ctx.Hud.banner(ctx.Lang.get("B_TE", nameOf(d.userId)), 3.5, ctx.Theme.GUC)
	elseif d.kind == "cq_me" then
		ctx.Fx.play("TrungDon", at)
		ctx.Fx.play("NeBui", at, "VoThung")
	elseif d.kind == "cq_nghi" then
		eyeOff(d.id)
		eyes[d.id] = { muc = 0, up = true, g = gauge() }
		AmThanh.play("CQ_Nghi", at)
	elseif d.kind == "cq_quen" then
		if eyes[d.id] then
			eyes[d.id].up = false
		end
	elseif d.kind == "cq_lai" then
		if eyes[d.id] then
			eyes[d.id].up = true
		end
	elseif d.kind == "cq_thoi" then
		eyeOff(d.id)
	elseif d.kind == "cq_bao" then
		eyeOff(d.id)
		MobView.thoiTu(d.id, ctx.now() + 1.4)
		AmThanh.play("CQ_Bao", at)
		ctx.Fx.play("SongDat", at, false)
		local root = ctx.root()
		if root and (root.Position - at).Magnitude < d.r then
			ctx.Hud.banner(ctx.Lang.get("B_BAODONG"), 2, ctx.Theme.GUC)
			ctx.Fx.kick(0.3)
		end
	end
end

-- ===== trời, tiếng theo khu =====
local NEN = { -- tiếng nền làm sẵn: { mã âm thanh công khai của Roblox, độ to }. Thuộc tính Tieng ghi tên trong bảng này, hoặc ghi thẳng rbxassetid://
	-- bộ ProSoundEffects của Roblox, ai cũng dùng được. Chọn theo mô tả, tai người nên nghe lại
	gio = { "rbxassetid://9114057128", 2.1 }, -- gió rít, 92 giây. Bản thu rất nhỏ nên để số to: đo ra vẫn nhỏ hơn mưa của map
	Nen_Tro = { "rbxassetid://9114057104", 2.1 }, -- gió nhẹ cuốn cát
	Nen_Chuong = { "rbxassetid://9119462999", 0.25 }, -- gió xoáy, hơi vang
	Nen_Ham = { "rbxassetid://9119409849", 0.25 }, -- ù trầm, kim loại cọt kẹt
}
local zones, tint = {}, nil
local sky = { 1, 1, 1, 0 } -- màu nhuộm và độ mờ đang hiện
local hums = {} -- [tên tiếng] = { s = Sound, base, to }

local function readZones()
	local text = world:GetAttribute("Khu")
	local ok, list = pcall(HttpService.JSONDecode, HttpService, text or "[]")
	zones = ok and list or {}
end

local function hum(name: string)
	if hums[name] == nil then
		local src = NEN[name] or name:match("^rbxasset") and { name, 0.3 }
		if src then
			local s = Instance.new("Sound")
			s.Name, s.SoundId, s.Looped, s.Volume = "NenKhu", src[1], true, 0
			s.Parent = game:GetService("SoundService")
			AmThanh.adopt(s)
			hums[name] = { s = s, base = src[2], v = 0 }
		else
			hums[name] = false -- chưa có tiếng này
		end
	end
	return hums[name]
end

local function weather(dt: number)
	local cam = workspace.CurrentCamera
	local root = ctx.root()
	local pos = root and root.Position or cam and cam.CFrame.Position
	local k = pos and C.khuAt(zones, pos.X, pos.Y, pos.Z)
	V.khu = k
	local want = { k and k.troi[1] or 1, k and k.troi[2] or 1, k and k.troi[3] or 1, k and k.suong or 0 }
	local changed = false
	for i, v in want do
		local new = C.ease(sky[i], v, 1, dt * (i < 4 and 0.4 or 0.6)) -- màu lệch ít nên đi chậm cho đủ mấy giây
		changed = changed or new ~= sky[i]
		sky[i] = new
	end
	if changed then
		if not tint then
			tint = Instance.new("ColorCorrectionEffect")
			tint.Name, tint.Parent = "KhuMau", Lighting -- tầng riêng, chồng lên màu sương của FogView chứ không giành nhau
		end
		tint.TintColor = Color3.new(sky[1], sky[2], sky[3])
		tint.Contrast, tint.Saturation = -0.12 * sky[4], -0.5 * sky[4]
		tint.Enabled = sky[1] < 0.999 or sky[2] < 0.999 or sky[3] < 0.999 or sky[4] > 0.001
	end
	if k and k.tieng then
		hum(k.tieng)
	end
	for name, h in hums do
		if h then
			h.v = C.ease(h.v, k and k.tieng == name and k.to or 0, 1, dt)
			h.s.Volume = h.base * h.v
			if h.v > 0 and not h.s.IsPlaying then
				h.s:Play()
			elseif h.v <= 0 and h.s.IsPlaying then
				h.s:Stop()
			end
		end
	end
end

-- bài đo màn hình: hiện dòng đếm dài nhất
function V.demo(on: boolean)
	V.demoing = on or nil
	line.Text, line.Visible = ctx.Lang.get("CQ_GIU", 60, 3, 3), on
	ctx.Hud.giuChuong = on
end

-- ===== nhịp =====
function V.start(c)
	ctx = c
	MobView = require(script.Parent.MobView)
	line = ctx.Hud.text({ Name = "GiuChuong", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 76), Size = UDim2.new(0.42, 0, 0, 22), TextScaled = true, Text = "", Visible = false }, ctx.Hud.root)
	ctx.Hud.new("UITextSizeConstraint", { MaxTextSize = 17, MinTextSize = 9 }, line)
	arrow = ctx.Hud.arrow("MuiTenChuong", ctx.Theme.KET_LIEU, 4)
	ctx.Net.channel("DoCap").on(function(name, d)
		if name == "fx" then
			onFx(d)
		elseif name == "tt" and (keys ~= (d.keys or 0) or te ~= (d.te or 0)) then
			keys, te, slowAt = d.keys or 0, d.te or 0, 0
		end
	end)
	task.spawn(function()
		local home = workspace:WaitForChild("DiaDiem", 30)
		world = home and home:WaitForChild("CoQuan", 30)
		local fogs = home and home:WaitForChild("SuongCua", 30)
		if not world or not fogs then
			return
		end
		for _, f in { world, fogs } do
			f.ChildAdded:Connect(add)
			f.ChildRemoved:Connect(function(m)
				items[m] = nil
			end)
			for _, m in f:GetChildren() do
				task.spawn(add, m)
			end
		end
		world:GetAttributeChangedSignal("Khu"):Connect(readZones)
		readZones()
	end)
end

function V.step(now: number, dt: number)
	if not ctx or not world then
		return
	end
	for m, r in items do
		local want = goal(m, r)
		if r.kind == "SuongCua" then
			for i, p in r.hinh:GetChildren() do
				if p:IsA("BasePart") then
					p.Transparency = 0.38 + math.sin(now * 1.3 + i) * 0.1
				end
			end
		elseif r.u ~= want or m:GetAttribute("Sap") then
			local s = SPEED[r.kind] * dt
			r.u = r.u < want and math.min(want, r.u + s) or math.max(want, r.u - s)
			pose(m, r, now)
		end
	end
	bells(now)
	for i = #arrows, 1, -1 do
		local a = arrows[i]
		local far = (now - a.t) * C.TEN.speed
		if far >= a.range then
			ctx.Fx.give(a.part)
			table.remove(arrows, i)
		elseif far >= 0 then
			if not a.shot then
				a.shot = true
				AmThanh.play("CQ_Ten", a.from)
			end
			a.part.CFrame = CFrame.lookAt(a.from + a.dir * far, a.from + a.dir * (far + 1))
		end
	end
	for id, e in eyes do
		local m = MobView.get(id)
		e.muc = math.clamp(e.muc + (e.up and dt or -dt * C.BAO.quen), 0, C.BAO.secs)
		if not m then
			eyeOff(id)
		else
			local u = e.muc / C.BAO.secs
			if e.up then
				MobView.thoiTu(id, now + 0.2)
			end
			e.g.spot.WorldPosition = m.pos + Vector3.new(0, 10, 0) -- trên đầu lá cờ sau lưng nó
			e.g.fill.Size, e.g.fill.BackgroundColor3 = UDim2.fromScale(1, u), Color3.fromRGB(255, 210, 90):Lerp(Color3.fromRGB(255, 60, 50), u)
		end
	end
	weather(dt)
	if now >= slowAt or slowAt > now + 1 then
		slowAt = now + 0.25
		local root = ctx.root()
		reveal(root and root.Position)
		for m, r in items do
			if r.kind == "CuaTat" or r.kind == "BanTho" or lang ~= ctx.Lang.code then
				label(m, r)
			end
		end
		lang = ctx.Lang.code
	end
end

-- có cơ quan loại này còn hoạt động trong tầm không (HuongDan hỏi). Cửa lối tắt đã mở, bẫy đã khóa thì không tính
function V.near(kind: string, pos: Vector3, tam: number): boolean
	for m, r in items do
		if r.kind == kind and r.home and not m:GetAttribute("Mo") and not m:GetAttribute("Tat") and (r.home.Position - pos).Magnitude < tam then
			return true
		end
	end
	return false
end

-- có lính canh đang thấy mình, dấu nghi ngờ đang đầy lên
function V.spied(pos: Vector3): boolean
	for id, e in eyes do
		local m = e.up and MobView.get(id)
		if m and (m.pos - pos).Magnitude < 70 then
			return true
		end
	end
	return false
end

-- cho autotest
function V.debug()
	return items, arrows, eyes, marks, sky, hums
end

return V
