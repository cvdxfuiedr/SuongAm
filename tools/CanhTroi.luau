--!strict
-- Đổi cảnh trời: đêm trăng, ban ngày, mưa ngày, mưa đêm. Bên code chép file này vào game thật là dùng được.
--   CanhTroi.doi(thuMuc)  đặt ánh sáng theo một file ánh sáng của map (bốn file mẫu của Map 1 cũ còn trong lịch sử git, commit b094efe) (gọi ở máy chủ hay máy người chơi đều được)
--   CanhTroi.mua(muc)     mưa quanh camera, 0 là tạnh, 1 là mưa to (chỉ gọi ở máy người chơi)
--   CanhTroi.matQuenToi() vào thánh đường thì sáng dần lên (gọi một lần ở máy người chơi)
-- Mưa chỉ là hình: không khối nào chặn người, trong nhà và dưới mái không có mưa.
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local Terrain = workspace.Terrain
local V = Vector3.new

local CanhTroi = {}

local THUOC_TINH = { -- attribute trong file ánh sáng = thuộc tính của Lighting
	GioTrongNgay = "ClockTime",
	DoSang = "Brightness",
	MauMoiTruong = "OutdoorAmbient",
	MauTrongNha = "Ambient",
	MauNang = "ColorShift_Top",
	ViDo = "GeographicLatitude",
	PhoiSang = "ExposureCompensation",
	PhanChieu = "EnvironmentSpecularScale",
	AnhTroi = "EnvironmentDiffuseScale",
	BongMem = "ShadowSoftness",
	SuongGan = "FogStart",
	SuongXa = "FogEnd",
	MauSuong = "FogColor",
}

function CanhTroi.doi(thuMuc: Instance)
	for a, p in THUOC_TINH do
		local v = thuMuc:GetAttribute(a)
		if v ~= nil then
			(Lighting :: any)[p] = v
		end
	end
	if not thuMuc:FindFirstChildOfClass("Atmosphere") then -- cảnh ngày và mưa không dùng Atmosphere (nó che mất FogColor)
		for _, x in Lighting:GetChildren() do
			if x:IsA("Atmosphere") then
				x:Destroy()
			end
		end
	end
	for _, c in thuMuc:GetChildren() do
		for _, x in Lighting:GetChildren() do -- mỗi loại hiệu ứng chỉ giữ một, trừ SuongMau là của bo sương (FogView)
			if x.ClassName == c.ClassName and x.Name ~= "SuongMau" then
				x:Destroy()
			end
		end
		c:Clone().Parent = Lighting
	end
	local may = Terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds") -- mây ghi bằng attribute, Roblox chỉ cho mây nằm trong Terrain
	may.Cover = thuMuc:GetAttribute("MayChe") or may.Cover
	may.Density = thuMuc:GetAttribute("MayDay") or may.Density
	may.Color = thuMuc:GetAttribute("MauMay") or may.Color
	may.Parent = Terrain
	Lighting:SetAttribute("PhoiGoc", Lighting.ExposureCompensation) -- để máy người chơi biết mức gốc cả khi máy chủ đổi cảnh
end

---------------------------------------------------------------- mưa
local O, CAO, SO = 17, 30, 5 -- lưới 5x5 ô, mỗi ô 17 stud, rơi từ trên camera 30 stud
local RONG_TOE = 42 -- giọt toé hiện trong khoảng này quanh camera
local TIENG = "rbxassetid://9112855479" -- tiếng mưa miễn phí trên Creator Store (Pro Sound Effects)
local muc = 0
local bo: { folder: Folder, o: { { p: Part, e: ParticleEmitter } }, toe: { { a: Attachment, e: ParticleEmitter } }, loa: AudioPlayer }? = nil
local noi: RBXScriptConnection? = nil
local mauKho: { [Enum.Material]: Color3 } = {}
local DAT = { "Grass", "LeafyGrass", "Ground", "Mud", "Rock", "Slate", "Basalt", "Cobblestone", "Sand", "Limestone", "Pavement" }
local tia = RaycastParams.new()
tia.IgnoreWater = true

local function dung()
	local f = Instance.new("Folder")
	f.Name = "Mua"
	local os = {}
	for i = 1, SO * SO do
		local p = Instance.new("Part")
		p.Name, p.Size, p.Transparency = "ONuoc" .. i, V(O, 1, O), 1
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		local e = Instance.new("ParticleEmitter")
		e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.EmissionDirection, e.Orientation = Enum.NormalId.Bottom, Enum.ParticleOrientation.VelocityParallel
		e.Speed, e.Lifetime, e.SpreadAngle = NumberRange.new(80, 96), NumberRange.new(0.55, 0.7), Vector2.new(1.5, 1.5)
		e.Acceleration = V(9, 0, 5) -- gió thổi xiên nhẹ
		e.Size, e.Squash = NumberSequence.new(0.6), NumberSequence.new(-3)
		e.Color, e.LightInfluence, e.LightEmission = ColorSequence.new(Color3.fromRGB(196, 202, 212)), 0.7, 0.15
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.12, 0.5), NumberSequenceKeypoint.new(0.9, 0.55), NumberSequenceKeypoint.new(1, 1) })
		e.Rate, e.Enabled, e.Parent = 0, false, p
		p.Parent = f
		table.insert(os, { p = p, e = e })
	end
	local toe = {}
	for i = 1, 16 do
		local a = Instance.new("Attachment")
		a.Name = "GiotToe" .. i
		local e = Instance.new("ParticleEmitter")
		e.Texture = "rbxasset://textures/particles/explosion01_shockwave_main.dds" -- vòng nước nằm phẳng trên đất
		e.Orientation, e.EmissionDirection = Enum.ParticleOrientation.VelocityPerpendicular, Enum.NormalId.Top
		e.Speed, e.Lifetime, e.SpreadAngle = NumberRange.new(0.05), NumberRange.new(0.25, 0.4), Vector2.zero
		e.Size = NumberSequence.new(0.15, 1.1)
		e.Transparency = NumberSequence.new(0.45, 1)
		e.Color, e.LightInfluence, e.LightEmission = ColorSequence.new(Color3.fromRGB(200, 206, 216)), 0.8, 0.1
		e.Rate, e.Enabled, e.Parent = 0, false, a
		a.Parent = Terrain
		table.insert(toe, { a = a, e = e })
	end
	local loa = Instance.new("AudioPlayer")
	loa.Asset, loa.Looping, loa.Volume, loa.Parent = TIENG, true, 0, f
	local ra = Instance.new("AudioDeviceOutput")
	ra.Parent = f
	local day = Instance.new("Wire")
	day.SourceInstance, day.TargetInstance, day.Parent = loa, ra, f
	f.Parent = workspace
	bo = { folder = f, o = os, toe = toe, loa = loa }
	loa:Play()
end

local function trongVung(p: Vector3): boolean -- trong thánh đường: mái vòm không cản tia dò nên có khối vô hình đánh dấu vùng
	for _, x in CollectionService:GetTagged("CheMua") do
		local d = (x :: BasePart).CFrame:PointToObjectSpace(p)
		local s = (x :: BasePart).Size / 2
		if math.abs(d.X) < s.X and math.abs(d.Y) < s.Y and math.abs(d.Z) < s.Z then
			return true
		end
	end
	return false
end
local function cheTren(p: Vector3): boolean -- có mái phía trên không
	return trongVung(p) or workspace:Raycast(p, V(0, 140, 0), tia) ~= nil
end

local GOC = { V(0, 0, 0), V(-O / 2, 0, -O / 2), V(O / 2, 0, -O / 2), V(-O / 2, 0, O / 2), V(O / 2, 0, O / 2) }
local function oBiChe(g: Vector3): boolean -- giữa ô có mái, hoặc hai góc có mái, hoặc ô chạm vào thánh đường
	local n = 0
	for i, d in GOC do
		if trongVung(g + d) then
			return true
		elseif workspace:Raycast(g + d, V(0, 140, 0), tia) then
			n += if i == 1 then 2 else 1
		end
	end
	return n >= 2
end

local GIOT, GIOT_GAN = NumberSequence.new(0.6), NumberSequence.new(0.16)
local luot, demToe, soToe, trongNha = 0, 0, 0, false
local function nhip(dt: number)
	local b, cam = bo, workspace.CurrentCamera
	if not b or not cam then
		return
	end
	local c = cam.CFrame.Position
	local n = cam.CFrame.LookVector * V(1, 0, 1)
	local tam = c + (if n.Magnitude > 0.05 then n.Unit * 21 else Vector3.zero)
	luot = (luot + 1) % 6 -- mỗi khung hình chỉ xét một phần sáu số ô cho nhẹ máy
	if luot == 0 then
		trongNha = cheTren(c)
	end
	for i, o in b.o do
		local x, z = ((i - 1) % SO - 2) * O, (math.floor((i - 1) / SO) - 2) * O
		local g = V(tam.X + x, c.Y, tam.Z + z)
		o.p.CFrame = CFrame.new(g + V(0, CAO, 0))
		if i % 6 == luot then
			local che = oBiChe(g) or trongNha and math.abs(g.X - c.X) < O and math.abs(g.Z - c.Z) < O -- đứng dưới mái thì quanh người cũng tạnh
			o.e.Enabled = not che
			o.e.Size = if math.abs(g.X - c.X) < O and math.abs(g.Z - c.Z) < O then GIOT_GAN else GIOT -- giọt sát ống kính mà to thì thành cột sáng
			if che then
				o.e:Clear()
			end
		end
	end
	local to = muc * (if trongNha then 0.16 else 0.5)
	b.loa.Volume += (to - b.loa.Volume) * math.min(1, dt * 3)
	demToe += dt * 70 * muc
	for _ = 1, math.min(4, math.floor(demToe)) do
		demToe -= 1
		local g = V(tam.X + (math.random() * 2 - 1) * RONG_TOE, c.Y + CAO, tam.Z + (math.random() * 2 - 1) * RONG_TOE)
		local h = workspace:Raycast(g, V(0, -CAO - 70, 0), tia)
		if h and h.Normal.Y > 0.75 and not cheTren(h.Position + V(0, 0.1, 0)) then
			soToe = soToe % #b.toe + 1
			local t = b.toe[soToe]
			t.a.CFrame = CFrame.new(h.Position + h.Normal * 0.06)
			t.e:Emit(1)
		end
	end
	demToe = math.min(demToe, 4)
end

function CanhTroi.mua(m: number)
	muc = math.clamp(m, 0, 1)
	for _, ten in DAT do -- đất ướt thì sẫm lại
		local vl = (Enum.Material :: any)[ten]
		mauKho[vl] = mauKho[vl] or Terrain:GetMaterialColor(vl)
		Terrain:SetMaterialColor(vl, mauKho[vl]:Lerp(Color3.new(0, 0, 0), 0.2 * muc))
	end
	if muc == 0 then
		if noi then
			noi:Disconnect()
			noi = nil
		end
		if bo then
			for _, t in bo.toe do
				t.a:Destroy()
			end
			bo.folder:Destroy()
			bo = nil
		end
		return
	end
	if not bo then
		dung()
	end
	if bo then
		for _, o in bo.o do
			o.e.Rate = 58 * muc
		end
	end
	noi = noi or RunService.RenderStepped:Connect(nhip)
end

-- mắt quen tối: vào thánh đường lúc ban ngày thì sáng dần lên, ra ngoài thì về như cũ (chỉ gọi một lần ở máy người chơi)
local PHOI_TRONG = 1.15
function CanhTroi.matQuenToi(): RBXScriptConnection
	return RunService.RenderStepped:Connect(function(dt)
		local cam = workspace.CurrentCamera
		if cam then
			local goc: number = Lighting:GetAttribute("PhoiGoc") or Lighting.ExposureCompensation
			local to = if trongVung(cam.CFrame.Position) then math.max(goc, PHOI_TRONG) else goc
			local nay = Lighting.ExposureCompensation
			if math.abs(to - nay) > 0.005 then
				Lighting.ExposureCompensation = nay + (to - nay) * math.min(1, dt * 3)
			end
		end
	end)
end

return CanhTroi
