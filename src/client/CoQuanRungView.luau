-- Cơ quan của rừng phía người chơi: thân cây lắc, hố lá sụp, sàn chạy, tổ quạ và quạ rơi, tro mỏng đi quanh Mắt Than đã dập, chữ trên lời nhắc.
-- Server (CoQuanRung) dựng khối và quyết định hết, gửi giờ qua thuộc tính của Model, ở đây chỉ tính hình theo giờ đó.
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = require(ReplicatedStorage.Shared.CoQuanLogic)
local R = require(ReplicatedStorage.Shared.RungLogic)
local AmThanh = require(script.Parent.AmThanh)

local V = {}
local ctx, world, gauge
local items = {} -- [Model] = { kind, hinh, ... }
local eyes = {} -- mọi Mắt Than trên map { x, z, tat }, kể cả cái ở xa chưa nạp tới máy
local slowAt, lang = 0, nil
local troCu, troDat = nil, false -- tro lúc chưa chạm vào, và mình có đang đặt tro không

local function label(m: Model, r)
	local L = ctx.Lang
	for _, pr in r.prompts do
		if r.kind == "MatThan" then
			pr.ActionText, pr.ObjectText = L.get("P_MAT"), L.get("P_MAT_TEN")
			pr.Enabled = not m:GetAttribute("Tat")
		elseif r.kind == "SanKeo" then
			local len = m:GetAttribute("Den") or 0 -- sàn đang ở hay sắp tới đầu nào
			local here = (pr.Parent.Name == "NeoTren") == (len > 0)
			local long = m:GetAttribute("Long")
			pr.ActionText, pr.ObjectText = L.get(long and not m:GetAttribute("MoLong") and "P_LONG" or here and "P_SAN" or "P_SAN_GOI"), L.get(long and "P_LONG_TEN" or "P_SAN_TEN")
		elseif r.kind == "NhuaSong" then
			local id = R.NHUA[tonumber(pr.Parent.Name:match("%d+")) or 1]
			pr.ActionText, pr.ObjectText = L.get("P_NHUA"), L.get("NHUAM_" .. id)
			pr.Enabled = not m:GetAttribute("Chon")
		end
	end
end

-- ===== hình theo giờ. Trả về true nếu đã đứng yên, khỏi tính nữa =====
local function drop(what: Instance?)
	if what then
		what:Destroy()
	end
end

local function ghost(m: Instance) -- rơi xuống rồi thì đừng chặn ai
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide, d.CanQuery = false, false
		end
	end
end

local POSE = {}
function POSE.CayTreo(m, r, now: number): boolean
	local t0 = m:GetAttribute("Roi")
	if not t0 or not r.than or not r.truc then
		return true
	end
	if r.day then
		drop(r.day)
		r.day = nil
	end
	local dau, u = m:GetAttribute("Dau") or 1, (now - t0) / R.CAY.secs
	if u < 0 then -- sắp rơi: vạch đỏ dưới đất, thân cây rung
		if not r.vach then
			local p = Instance.new("Part")
			p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = "VachCay", true, false, false, false, false
			p.Material, p.Color, p.Transparency = Enum.Material.Neon, Color3.fromRGB(255, 70, 50), 0.7
			p.Size = Vector3.new(r.vung.Size.X, 0.2, r.vung.Size.Z)
			p.CFrame = r.vung.CFrame * CFrame.new(0, 0.25 - r.vung.Size.Y / 2, 0)
			p.Parent = m
			r.vach = p
		end
		r.than:PivotTo(CFrame.new(math.sin(now * 60) * 0.12, 0, 0) * r.home)
		return false
	end
	drop(r.vach)
	r.vach = nil
	if not r.vut then
		r.vut = true
		if u < 1 then
			AmThanh.play("R_CayQuet", r.truc.Position)
		end
	end
	local a = u > 9 and 0 or R.CAY.goc * dau * math.cos(math.pi * u) * math.exp(-math.max(0, u - 1) * 0.6)
	local g = r.truc.CFrame
	r.than:PivotTo(g * CFrame.Angles(R.CAY.goc * dau - a, 0, 0) * g:Inverse() * r.home)
	return u > 9
end

function POSE.HoLa(m, r, now: number): boolean
	local t0 = m:GetAttribute("Roi")
	if not t0 then
		return true
	end
	local t = now - t0
	if t < 0 then
		r.hinh:PivotTo(CFrame.new(0, math.sin(now * 55) * 0.12, 0) * r.pivot)
		return false
	end
	if not r.ho then -- lòng hố tối lộ ra, từ giờ ai cũng thấy mà tránh
		local p = Instance.new("Part")
		p.Name, p.Shape, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = "LongHo", Enum.PartType.Cylinder, true, false, false, false, false
		p.Material, p.Color = Enum.Material.Slate, Color3.fromRGB(14, 12, 11)
		p.Size = Vector3.new(0.3, R.HO.r * 2, R.HO.r * 2)
		p.CFrame = CFrame.new(r.vung.Position - Vector3.new(0, 1.6, 0)) * CFrame.Angles(0, 0, math.pi / 2)
		p.Parent = m
		r.ho = p
		if t < 1 then
			ctx.Fx.play("NeBui", r.vung.Position, "R_HoSup")
		end
	end
	local u = math.clamp(t / 0.25, 0, 1)
	r.hinh:PivotTo(CFrame.new(0, -2.5 * u * u, 0) * r.pivot)
	return u >= 1
end

function POSE.SanKeo(m, r, now: number): boolean
	local luc = m:GetAttribute("Luc")
	if not luc or not r.san then
		return true
	end
	local di = { tu = m:GetAttribute("Tu") or 0, den = m:GetAttribute("Den") or 0, luc = luc }
	local h, done = R.san(di, now)
	r.san:PivotTo(CFrame.new(0, h, 0) * r.home)
	if r.can then
		r.can:PivotTo(CFrame.new(0, h, 0) * r.canHome)
	end
	local v = Vector3.new(0, (done or now < luc) and 0 or (di.den > di.tu and R.SAN.speed or -R.SAN.speed), 0)
	if r.chan and r.chan.AssemblyLinearVelocity ~= v then
		r.chan.AssemblyLinearVelocity = v -- người đứng trên được mang theo, không giật
	end
	return done
end

local function fall(m, r, what: Model?, secs: number, now: number): boolean
	local t0 = m:GetAttribute("Roi")
	if not t0 or not what then
		return true
	end
	if not r.roi then
		r.roi = true
		ghost(what)
		drop(r.day)
	end
	local u = math.clamp((now - t0) / secs, 0, 1)
	what:PivotTo(CFrame.new(0, -r.cao * u * u, 0) * r.home * CFrame.Angles(u * 0.5, 0, u * r.lan))
	if u >= 1 and now - t0 < secs + 1 then
		ctx.Fx.play("NeBui", what:GetPivot().Position, "R_Roi")
	end
	return u >= 1
end
function POSE.ToQua(m, r, now: number): boolean
	return fall(m, r, r.to, R.TO.roi, now)
end
function POSE.HinhQua(m, r, now: number): boolean
	if m:GetAttribute("Roi") then
		return fall(m, r, r.hinh, 0.7, now)
	elseif now >= (r.ngoAt or 0) or r.vo and now < r.vo then -- nghiêng đầu ngó, đang nghi thì nhìn chằm chằm, kêu thì vỗ người
		r.ngoAt = now + 0.05
		local nghi = m:GetAttribute("Nghi")
		local yaw = nghi and 0 or math.sin(now * 2 * math.pi / C.BAO.nhip) * C.BAO.quet
		local vo = r.vo and now < r.vo and math.sin(now * 30) * 0.35 or 0
		r.hinh:PivotTo(r.home * CFrame.Angles(vo, yaw, nghi and 0.12 or 0))
	end
	return false
end

local function add(m: Instance)
	if not m:IsA("Model") or items[m] or not R.THE[m:GetAttribute("Loai") or ""] then
		return
	end
	local hinh = m:WaitForChild("Hinh", 5)
	if not hinh or not m.Parent or items[m] then
		return
	end
	local kind = m:GetAttribute("Loai")
	local r: any = { kind = kind, hinh = hinh, pivot = hinh:GetPivot(), prompts = {}, vung = hinh:FindFirstChild("Vung") }
	if kind == "CayTreo" then
		r.than, r.truc, r.day = hinh:FindFirstChild("Than"), hinh:FindFirstChild("Truc"), hinh:FindFirstChild("Day")
		r.home = r.than and r.than:GetPivot()
	elseif kind == "SanKeo" then
		r.san, r.can = hinh:FindFirstChild("San") or hinh:FindFirstChild("Long"), hinh:FindFirstChild("Can")
		r.chan = r.san and r.san:FindFirstChild("Chan")
		-- server dời cả sàn khi tới nơi, nên chỗ gốc phải trừ độ cao lúc này
		local h = 0
		if r.san and r.vung then
			h = math.round((r.san:GetBoundingBox().Position.Y - (r.vung.Position.Y - r.vung.Size.Y / 2)) / 4) * 4
			h = h > 6 and (m:GetAttribute("Den") or 0) > 0 and m:GetAttribute("Den") or h > 6 and (m:GetAttribute("Tu") or 0) or 0
		end
		r.home = r.san and CFrame.new(0, -h, 0) * r.san:GetPivot()
		r.canHome = r.can and CFrame.new(0, -h, 0) * r.can:GetPivot()
	elseif kind == "ToQua" then
		r.to, r.day = hinh:FindFirstChild("To"), hinh:FindFirstChild("Day")
		r.home, r.cao, r.lan = r.to and r.to:GetPivot(), 12.4, 0.35
	elseif kind == "HinhQua" then
		r.home, r.cao, r.lan = r.pivot, 9.4, 2.4
	end
	local function prompt(d)
		if d:IsA("ProximityPrompt") and not table.find(r.prompts, d) then
			table.insert(r.prompts, d)
			label(m, r)
		end
	end
	items[m] = r
	m.DescendantAdded:Connect(prompt)
	for _, d in m:GetDescendants() do
		prompt(d)
	end
	m.AttributeChanged:Connect(function()
		r.xong = nil
		label(m, r)
	end)
end

local function nameOf(id: number): string
	local p = game:GetService("Players"):GetPlayerByUserId(id)
	return p and p.DisplayName or "?"
end

local function onFx(d)
	local at = d.x and Vector3.new(d.x, d.y, d.z)
	local L, T = ctx.Lang, ctx.Theme
	if d.kind == "cq_mat" then
		AmThanh.play("R_MatTat", at)
		ctx.Fx.play("BaoDon", at, false)
		ctx.Fx.play("NeBui", at, false)
		ctx.Hud.banner(L.get("B_MAT", nameOf(d.userId), d.n, d.all), 3, T.KET_LIEU)
		if d.n >= d.all then
			task.delay(3.2, function()
				AmThanh.play("CQ_ChuongXong", at)
				ctx.Hud.banner(L.get("B_MAT_DU"), 4, T.KET_LIEU)
			end)
		end
	elseif d.kind == "cq_nhua" then
		AmThanh.play("CQ_ChuongXong", at)
		ctx.Fx.play("DoChuan", at, false)
		ctx.Hud.banner(L.get("B_NHUA", nameOf(d.userId), L.get("NHUA_" .. d.id)), 4, T.KET_LIEU)
	elseif d.kind == "cq_vong" then
		AmThanh.play("R_Vong", at)
		ctx.Fx.play("NeBui", at, false)
		local root = ctx.root()
		if root and (root.Position - at).Magnitude < 60 then
			ctx.Hud.banner(L.get("R_VONG"), 1.6, T.KET_LIEU)
		end
	elseif d.kind == "cq_cay" then
		AmThanh.play("R_CayDay", at)
	elseif d.kind == "cq_ho" then
		AmThanh.play("R_La", at)
	elseif d.kind == "cq_san" then
		AmThanh.play("CQ_Gat", at)
	elseif d.kind == "cq_quanghi" then
		AmThanh.play("CQ_Nghi", at)
	elseif d.kind == "cq_quakeu" then
		AmThanh.play("R_QuaKeu", at)
		for m, r in items do
			if m.Name == d.name then
				r.vo = ctx.now() + 1.4
			end
		end
		local root = ctx.root()
		if root and (root.Position - at).Magnitude < d.r then
			ctx.Hud.banner(L.get("R_QUA"), 2, T.GUC)
			ctx.Fx.kick(0.3)
		end
	elseif d.kind == "cq_quarot" then
		AmThanh.play("R_QuaRot", at)
	end
end

-- tro mỏng đi quanh Mắt Than đã dập. Script thời tiết của map đọc thuộc tính Tro, đặt ở máy nào chỉ máy đó thấy
local function ash()
	local root = ctx.root()
	local want = root and R.tro(R.vung(eyes, root.Position.X, root.Position.Z), typeof(workspace:GetAttribute("GioDoi")) == "number")
	if want then
		if not troDat then
			troCu, troDat = workspace:GetAttribute("Tro"), true
		end
		if workspace:GetAttribute("Tro") ~= want then
			workspace:SetAttribute("Tro", want)
		end
	elseif troDat then
		troDat = false
		workspace:SetAttribute("Tro", troCu)
	end
end

local function readEyes()
	local ok, list = pcall(HttpService.JSONDecode, HttpService, world:GetAttribute("MatThan") or "[]")
	eyes = ok and list or {}
end

-- thanh nghi ngờ trên đầu quạ
local function stare(m, r, dt: number)
	local nghi = m:GetAttribute("Nghi") == true
	r.muc = math.clamp((r.muc or 0) + (nghi and dt or -dt * C.BAO.quen), 0, C.BAO.secs)
	if r.muc > 0 and not m:GetAttribute("Roi") and (nghi or not (r.vo and ctx.now() < r.vo)) then
		r.g = r.g or gauge()
		local u = r.muc / C.BAO.secs
		r.g.spot.WorldPosition = r.home.Position + Vector3.new(0, 4, 0)
		r.g.fill.Size, r.g.fill.BackgroundColor3 = UDim2.fromScale(1, u), Color3.fromRGB(255, 210, 90):Lerp(Color3.fromRGB(255, 60, 50), u)
	else
		if r.vo and ctx.now() < r.vo then
			r.muc = 0
		end
		if r.g then
			r.g.gui:Destroy()
			r.g.spot:Destroy()
			r.g = nil
		end
	end
end

function V.start(c)
	ctx = c
	gauge = require(script.Parent.CoQuanView).gauge
	ctx.Net.channel("DoCap").on(function(name, d)
		if name == "fx" then
			onFx(d)
		end
	end)
	task.spawn(function()
		local home = workspace:WaitForChild("DiaDiem", 30)
		local w = home and home:WaitForChild("CoQuan", 30)
		if not w then
			return
		end
		world = w
		w.ChildAdded:Connect(add)
		w.ChildRemoved:Connect(function(m)
			local r = items[m]
			items[m] = nil
			if r and r.g then
				r.g.gui:Destroy()
				r.g.spot:Destroy()
			end
		end)
		for _, m in w:GetChildren() do
			task.spawn(add, m)
		end
		w:GetAttributeChangedSignal("MatThan"):Connect(readEyes)
		readEyes()
	end)
end

function V.step(now: number, dt: number)
	if not ctx or not world then
		return
	end
	for m, r in items do
		local fn = POSE[r.kind]
		if fn and not r.xong then
			r.xong = fn(m, r, now)
		end
		if r.kind == "HinhQua" and (r.g or r.muc ~= 0 or m:GetAttribute("Nghi")) then
			stare(m, r, dt)
		end
	end
	if now >= slowAt or slowAt > now + 1 then
		slowAt = now + 0.5
		ash()
		if lang ~= ctx.Lang.code then
			lang = ctx.Lang.code
			for m, r in items do
				label(m, r)
			end
		end
	end
end

function V.debug()
	return items, eyes
end

return V
