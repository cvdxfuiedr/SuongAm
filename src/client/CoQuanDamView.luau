-- Cơ quan Map 3 phía người chơi: nước bể cống tụt, cửa kéo lên, bè chạy theo dây, ván mục rung rồi rơi, chuông câm, thùng nổi, Thuyền Tang trôi, bánh xe nước quay, chữ trên lời nhắc.
-- Server (CoQuanDam) quyết định hết, gửi giờ qua thuộc tính của Model. Chỗ của vật nổi hai bên cùng tính bằng shared/DamCoQuan.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local K = require(ReplicatedStorage.Shared.DamCoQuan)
local N = require(ReplicatedStorage.Shared.NuocLogic)
local R = require(ReplicatedStorage.Shared.RungLogic)
local AmThanh = require(script.Parent.AmThanh)

local V = {}
local CO = require(ReplicatedStorage.Shared.RunConfig).MAP == 3
local ctx, world, lang, nhan
local items = {} -- [Model] = { kind, hinh, ... }
local slowAt = 0
local XA = 700 -- món ở xa hơn chừng này thì cập nhật thưa

local function muc(now: number): number
	return N.muc(workspace:GetAttribute(N.KIEU) or "cao", now - (workspace:GetAttribute(N.TU) or 0))
end
local function yen(now: number): boolean
	local d, con = N.sap(workspace:GetAttribute(N.KIEU) or "cao", now - (workspace:GetAttribute(N.TU) or 0))
	return d == nil or con > 0
end

local function dat(m: Model, ref: BasePart, cf: CFrame)
	m:PivotTo(cf * ref.CFrame:Inverse() * m:GetPivot())
end
local function keu(m: Instance?, name: string)
	local at = m and m:IsA("Model") and m:GetBoundingBox().Position or m and m:IsA("BasePart") and m.Position
	if at then
		AmThanh.play(name, at)
	end
end
local function an(m: Instance, on: boolean) -- cất hình đi mà không xóa
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.LocalTransparencyModifier = on and 1 or 0
		elseif d:IsA("Light") or d:IsA("ParticleEmitter") then
			d.Enabled = not on
		end
	end
end

local function label(m: Model, r)
	local L = ctx.Lang
	for _, pr in r.prompts do
		if r.kind == "BeCong" then
			pr.ActionText, pr.ObjectText = L.get("P_CONG"), L.get("P_CONG_TEN")
			pr.Enabled = m:GetAttribute("Mo") == nil
		elseif r.kind == "BeKeo" then
			local day = (m:GetAttribute("Den") or 0) == (pr.Parent.Name == "NeoB" and 1 or 0)
			pr.ActionText, pr.ObjectText = L.get(day and "P_BE" or "P_BE_GOI"), L.get("P_BE_TEN")
		elseif r.kind == "ThuyenTang" then
			local i = pr.Name:match("%d")
			pr.ActionText, pr.ObjectText = L.get("P_TANG"), L.get("P_TANG_TEN")
			pr.Enabled = m:GetAttribute("Hien") == true and not m:GetAttribute("Den" .. i) and m:GetAttribute("Mo") == nil
		end
	end
end

local POSE = {}
function POSE.BeCong(m, r, now: number): boolean
	local t0 = m:GetAttribute("Mo")
	if not t0 then
		return true
	end
	local t = now - t0
	local nuoc, cua = K.cong(t)
	if r.nuoc then
		r.nuoc.CFrame = r.nuocCF * CFrame.new(0, -(1 - nuoc) * r.rut, 0)
		r.nuoc.Transparency = nuoc <= 0 and 1 or 0.35
	end
	if r.cua then
		r.cua:PivotTo(CFrame.new(0, cua * r.len, 0) * r.cuaCF)
	end
	if r.can and t < 1.2 then
		r.can:PivotTo(r.canCF * CFrame.Angles(0, t * 4, 0))
	end
	if t < K.BE_CONG.xa and not r.xa then
		r.xa = true
		keu(r.nuoc, "NuocXa")
		for _, v in r.hinh:GetChildren() do
			if v.Name == "Voi" and ctx.Fx then
				ctx.Fx.play("NeBui", v.Position, false)
			end
		end
	elseif cua > 0 and cua < 1 and not r.keo then
		r.keo = true
		keu(r.cua, "CQ_Gat")
	end
	return cua >= 1
end

local function dungTren(chan: BasePart, v: Vector3, w: number)
	if chan.AssemblyLinearVelocity ~= v then
		chan.AssemblyLinearVelocity = v
	end
	local g = Vector3.new(0, w, 0)
	if chan.AssemblyAngularVelocity ~= g then
		chan.AssemblyAngularVelocity = g
	end
end

function POSE.BeKeo(m, r, now: number, dt: number): boolean
	local s = { tu = m:GetAttribute("Tu") or 0, den = m:GetAttribute("Den") or 0, luc = m:GetAttribute("Luc") or 0 }
	local dai = m:GetAttribute("Dai") or 1
	local f = K.be(s, now, dai)
	local a, b = r.aCF, r.bCF
	local p = a.Position:Lerp(b.Position, f)
	local d0, d1 = m:GetAttribute("Day0") or -99, m:GetAttribute("Day1") or -99
	local y = K.noi(muc(now), m:GetAttribute("Noi") or 3.2, d0 + (d1 - d0) * f)
	local at = Vector3.new(p.X, y, p.Z)
	local v = r.cu and dt > 0 and (at - r.cu) / dt or Vector3.zero
	r.cu = at
	dat(r.be, r.chan, a.Rotation * CFrame.new(0, -0.7, 0) + at)
	dungTren(r.chan, v.Magnitude < 40 and v or Vector3.zero, 0)
	return false
end

function POSE.CauMuc(m, r, now: number): boolean
	local dung = true
	for i, v in r.van do
		local t0 = m:GetAttribute("Roi" .. i)
		if not t0 then
			if v.dang then
				v.dang = nil
				v.m:PivotTo(v.cf)
				an(v.m, false)
			end
		else
			local t = now - t0
			if t < 0 then
				dung = false
				if not v.dang then
					v.dang = "rung"
					keu(v.m, "VanRang")
				end
				v.m:PivotTo(v.cf * CFrame.new(math.sin(now * 70) * 0.1, -0.12 + math.sin(now * 53) * 0.06, 0) * CFrame.Angles(0, 0, math.sin(now * 45) * 0.03))
			elseif v.dang ~= "het" then
				if v.dang ~= "roi" then
					v.dang = "roi"
					if t < 1 then
						keu(v.m, "R_Roi")
					end
				end
				local u = math.min(1, t / K.VAN.roi)
				v.m:PivotTo(v.cf * CFrame.new(0, -14 * u * u, 0) * CFrame.Angles(u * 0.7, 0, u * 0.4))
				if u >= 1 then
					v.dang = "het"
					an(v.m, true)
				else
					dung = false
				end
			end
		end
	end
	return dung
end

function POSE.ChuongTau(m, r, now: number): boolean
	if m:GetAttribute("Cam") then
		if not r.cam and r.chuong then
			r.cam = true
			r.chuong:PivotTo(r.chuongCF * CFrame.Angles(0, 0, math.rad(38))) -- quai gãy, chuông vẹo hẳn: nhìn là biết đã câm
		end
		return true
	end
	local t = now - (m:GetAttribute("Keu") or -99)
	if t < 0 or t > 3 or not r.chuong then
		return true
	end
	if r.keu ~= m:GetAttribute("Keu") then
		r.keu = m:GetAttribute("Keu")
		keu(r.chuong, "ThapChuong")
	end
	r.chuong:PivotTo(r.chuongCF * CFrame.Angles(math.sin(t * 9) * 0.6 * (1 - t / 3), 0, 0))
	return false
end

function POSE.ThungNoi(m, r, now: number): boolean
	local t0 = m:GetAttribute("Vo")
	if t0 then
		if not r.vo then
			r.vo = true
			an(r.hinh, true)
			if now - t0 < 2 then
				keu(r.khung, "BunNo")
				ctx.Fx.play("NeBui", r.khung.Position, false)
			end
		end
		return true
	end
	local y = K.noi(muc(now), m:GetAttribute("Noi") or 0.6, m:GetAttribute("Day0") or -99)
	local noi = y > (m:GetAttribute("Day0") or -99) + 0.1
	local nhip = noi and math.sin(now * 1.3 + r.pha) * 0.22 or 0
	r.hinh:PivotTo((r.goc * CFrame.Angles(nhip * 0.3, 0, nhip * 0.2)) + Vector3.new(0, y + nhip - r.khungY, 0))
	return false
end

function POSE.ThuyenTang(m, r, now: number, dt: number): boolean
	local on = m:GetAttribute("Hien") == true
	if on ~= r.hien then
		r.hien = on
		an(r.hinh, not on)
		r.cu = nil
	end
	if not on or not r.lo then
		return true
	end
	local x, z, yaw = K.thuyen(r.lo, m:GetAttribute("Dung") or now - (m:GetAttribute("Luc") or now))
	local y = muc(now) + (m:GetAttribute("Noi") or -2.1) + math.sin(now * 0.8) * 0.12
	local at = Vector3.new(x, y, z)
	dat(r.hinh, r.chan, CFrame.new(at) * CFrame.Angles(0, yaw, 0) * CFrame.new(0, 2.86, 0))
	local v, w = Vector3.zero, 0
	if r.cu and dt > 0 then
		v = (at - r.cu.at) / dt
		w = ((yaw - r.cu.yaw + math.pi) % (2 * math.pi) - math.pi) / dt
	end
	r.cu = { at = at, yaw = yaw }
	dungTren(r.chan, v.Magnitude < 40 and v or Vector3.zero, math.clamp(w, -1, 1))
	for i, den in r.den do
		local tat = m:GetAttribute("Den" .. i) == true
		if tat ~= den.tat then
			den.tat = tat
			for _, d in den.m:GetDescendants() do
				if d:IsA("Light") then
					d.Enabled = not tat
				elseif d.Name == "Lua" and d:IsA("BasePart") then
					d.Material, d.Color = tat and Enum.Material.Slate or Enum.Material.Neon, tat and Color3.fromRGB(40, 42, 44) or den.mau
				end
			end
		end
	end
	local mo = m:GetAttribute("Mo")
	if mo and r.nap then -- nắp quan tài trượt sang bên
		local u = math.clamp((now - mo) / 2, 0, 1)
		local them = CFrame.new(-3.4 * u, -0.8 * u * u, 0) * CFrame.Angles(0, 0, 0.5 * u)
		local g = r.chan.CFrame
		r.nap:PivotTo(g * them * r.napCF)
	end
	return false
end

local function add(m: Instance)
	local kind = m:IsA("Model") and m:GetAttribute("Loai")
	if items[m] or not kind or not (POSE[kind] or kind == "SanKeo") then
		return
	end
	local h = m:WaitForChild("Hinh", 5)
	if not h or not m.Parent or items[m] then
		return
	end
	local r: any = { kind = kind, hinh = h, prompts = {}, pha = math.random() * 6 }
	if kind == "BeCong" then
		r.nuoc, r.cua, r.can = h:FindFirstChild("Nuoc"), h:FindFirstChild("Cua"), h:FindFirstChild("Can")
		r.nuocCF, r.cuaCF, r.canCF = r.nuoc and r.nuoc.CFrame, r.cua and r.cua:GetPivot(), r.can and r.can:GetPivot()
		r.rut, r.len = h:GetAttribute("Rut") or 8.6, h:GetAttribute("MoLen") or 8.4
	elseif kind == "BeKeo" then
		r.a, r.b, r.be = h:WaitForChild("BenA", 5), h:WaitForChild("BenB", 5), h:WaitForChild("Be", 5)
		r.chan = r.be and r.be:WaitForChild("Chan", 5)
		if not (r.a and r.b and r.chan) then
			return
		end
		r.aCF = r.a:IsA("Attachment") and r.a.WorldCFrame or r.a.CFrame
		r.bCF = r.b:IsA("Attachment") and r.b.WorldCFrame or r.b.CFrame
	elseif kind == "CauMuc" then
		r.van = {}
		for i = 1, 9 do
			local v = h:FindFirstChild("Van" .. i)
			if v then
				r.van[i] = { m = v, cf = v:GetPivot() }
			end
		end
	elseif kind == "ChuongTau" then
		r.chuong = h:FindFirstChild("Chuong")
		r.chuongCF = r.chuong and r.chuong:GetPivot()
	elseif kind == "ThungNoi" then
		r.khung = h:WaitForChild("Khung", 5)
		if not r.khung then
			return
		end
		r.goc, r.khungY = h:GetPivot(), r.khung.Position.Y
	elseif kind == "ThuyenTang" then
		r.chan, r.nap = h:WaitForChild("Chan", 5), h:FindFirstChild("Nap")
		if not r.chan then
			return
		end
		r.napCF = r.nap and r.chan.CFrame:ToObjectSpace(r.nap:GetPivot())
		local ok, moc = pcall(HttpService.JSONDecode, HttpService, m:GetAttribute("Lo") or "")
		r.lo = ok and type(moc) == "table" and K.lo(moc, m:GetAttribute("TocDo") or 11) or nil
		r.den = {}
		for i = 1, 4 do
			local d = h:FindFirstChild("Den" .. i)
			local lua = d and d:FindFirstChild("Lua")
			if d then
				r.den[i] = { m = d, tat = false, mau = lua and lua.Color or Color3.fromRGB(110, 220, 190) }
			end
		end
	elseif kind == "SanKeo" then
		r.banh, r.san = h:FindFirstChild("Banh"), h:FindFirstChild("San")
		if not r.banh then
			return -- sàn của map khác, CoQuanRungView lo hết
		end
		r.banhCF = r.banh:GetPivot()
	end
	local function prompt(d)
		if d:IsA("ProximityPrompt") and kind ~= "SanKeo" and not table.find(r.prompts, d) then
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

-- bánh xe nước lăn theo sàn
function POSE.SanKeo(m, r, now: number): boolean
	local luc = m:GetAttribute("Luc")
	if not luc then
		return true
	end
	local cao, xong = R.san({ tu = m:GetAttribute("Tu") or 0, den = m:GetAttribute("Den") or 0, luc = luc }, now)
	r.banh:PivotTo(r.banhCF * CFrame.Angles(cao / 6.6, 0, 0))
	return xong
end

local function onFx(d)
	local L, T = ctx.Lang, ctx.Theme
	local at = d.x and Vector3.new(d.x, d.y, d.z)
	local root = ctx.root()
	local gan = root and at and ((root.Position - at) * Vector3.new(1, 0, 1)).Magnitude < 160
	if d.kind == "cq_be" then
		AmThanh.play("CQ_Gat", at)
	elseif d.kind == "cq_chuongcam" then
		AmThanh.play("CQ_Nghi", at)
	elseif d.kind == "cq_den" then
		local p = Players:GetPlayerByUserId(d.userId)
		AmThanh.play("R_MatTat", at)
		if gan then
			ctx.Hud.banner(L.get("B_TANG_DEN_TAT", p and p.DisplayName or "?", d.n), 2, T.KET_LIEU)
		end
	elseif d.kind == "cq_giu" and gan then
		ctx.Hud.banner(L.get("B_TANG_GIU"), 4, T.GUC)
	elseif d.kind == "cq_leo" then
		AmThanh.play("BunNo", at)
	elseif d.kind == "cq_tang" then
		ctx.Hud.banner(L.get(d.loi), 4, d.loi == "B_TANG_XONG" and T.KET_LIEU or T.CHU)
		if d.loi == "B_TANG_XONG" then
			AmThanh.play("CQ_ChuongXong", at)
		end
	end
end

function V.start(c)
	ctx = c
	if not CO then
		return
	end
	nhan = ctx.Hud.text({ Name = "GiuThuyen", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 74), Size = UDim2.new(0.4, 0, 0, 20), Text = "", TextScaled = true, TextStrokeTransparency = 0.3, Visible = false }, ctx.Hud.root)
	ctx.Hud.new("UITextSizeConstraint", { MaxTextSize = 17, MinTextSize = 10 }, nhan)
	ctx.Net.channel("DoCap").on(function(name, d)
		if name == "fx" then
			onFx(d)
		end
	end)
	task.spawn(function()
		local home = workspace:WaitForChild("DiaDiem", 30)
		world = home and home:WaitForChild("CoQuan", 30)
		if not world then
			return
		end
		world.ChildAdded:Connect(add)
		world.ChildRemoved:Connect(function(m)
			items[m] = nil
		end)
		for _, m in world:GetChildren() do
			task.spawn(add, m)
		end
	end)
end

function V.step(now: number, dt: number)
	if not CO or not world then
		return
	end
	local root = ctx.root()
	local at = root and root.Position
	local cham = now >= slowAt or slowAt > now + 1
	if cham then
		slowAt = now + 0.25
	end
	local chay, giu = not yen(now), nil
	for m, r in items do
		if r.kind == "ThuyenTang" then
			local g = m:GetAttribute("Giu")
			local x = r.chan.Position
			giu = g and at and ((at - x) * Vector3.new(1, 0, 1)).Magnitude < 120 and g or giu
		end
		if not r.xong or chay then
			local p = r.chan or r.khung
			-- vật nổi ở xa: vẽ thưa cho nhẹ máy
			if cham or not p or not at or (p.Position - at).Magnitude < XA then
				r.xong = POSE[r.kind](m, r, now, math.min(now - (r.luc or now), 0.5))
				r.luc = now
			end
		end
	end
	nhan.Visible = giu ~= nil
	if giu then
		nhan.Text = ctx.Lang.get("TANG_CON", math.max(0, K.THUYEN.giu - giu))
	end
	if lang ~= ctx.Lang.code then
		lang = ctx.Lang.code
		for m, r in items do
			label(m, r)
		end
	end
end

function V.debug()
	return items
end

return V
