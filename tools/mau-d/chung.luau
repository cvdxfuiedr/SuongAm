-- thư viện chung cho ba mẫu. Góc xoay tính bằng độ. Mặt trước của mọi món nhìn về -Z trừ khi ghi khác
local L, T, W = game:GetService("Lighting"), workspace.Terrain, workspace
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local M = Enum.Material
local rad = math.rad
local function G(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end
local cu = W:FindFirstChild("Mau") if cu then cu:Destroy() end
local KHO = Instance.new("Model") KHO.Name = "Mau"
local dem = 0
-- khối: P(cha, Vector3 cỡ, CFrame, màu, vật liệu, {lop="WedgePart"/"CornerWedgePart"/"Part", hinh="Cylinder"/"Ball", trong=độ trong, bong=false tắt bóng, va=false không chặn, phan=độ phản chiếu})
local function P(cha, s, cf, mau, vl, o)
	o = o or {}
	local p = Instance.new(o.lop or "Part")
	if o.hinh then p.Shape = Enum.PartType[o.hinh] end
	p.Anchored, p.Size, p.CFrame, p.Color, p.Material = true, s, cf, mau, vl or M.Slate
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Transparency, p.CastShadow, p.CanCollide, p.Reflectance = o.trong or 0, o.bong ~= false, o.va ~= false, o.phan or 0
	p.Parent = cha or KHO
	dem += 1
	return p
end
-- thanh nối hai điểm: day = bề dày (số hoặc {rộng, dày})
local function THANH(cha, a, b, day, mau, vl, o)
	local r, d = type(day) == "table" and day[1] or day, type(day) == "table" and day[2] or day
	local l = (b - a).Magnitude
	local up = math.abs((b - a).Unit.Y) > 0.99 and V(1, 0, 0) or V(0, 1, 0)
	return P(cha, V(r, d, l), CFrame.lookAt((a + b) / 2, b, up), mau, vl, o)
end
local function NHOM(ten, cha) local m = Instance.new("Model") m.Name = ten m.Parent = cha or KHO return m end
-- gộp khối (CSG). Chỉ dùng cho món cần khoét lỗ hoặc vát. them = {khối}, bot = {khối}; trả về union giữ màu của khối đầu
local function CSG(cha, them, bot)
	local a = table.remove(them, 1)
	local u = a
	if #them > 0 then u = a:UnionAsync(them) end
	if bot and #bot > 0 then u = u:SubtractAsync(bot) end
	u.UsePartColor, u.Color, u.Material, u.Anchored = true, a.Color, a.Material, true
	for _, p in them do p:Destroy() end
	for _, p in bot or {} do p:Destroy() end
	u.Parent = cha or KHO
	if u ~= a then a:Destroy() end
	return u
end
local function DEN(p, mau, tam, manh, bong) local l = Instance.new("PointLight") l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = mau, tam, manh, bong or false, p return l end
local function CHOI(p, mau, tam, manh, goc, mat) local l = Instance.new("SpotLight") l.Color, l.Range, l.Brightness, l.Angle, l.Face, l.Shadows, l.Parent = mau, tam, manh, goc, mat or Enum.NormalId.Bottom, true, p return l end
-- hạt có sẵn của Roblox: lửa, khói, bụi. anh ví dụ "rbxasset://textures/particles/smoke_main.dds", "fire_main.dds", "sparkles_main.dds"
local function TRANGSANG(t) for k, v in t do local ok, e = pcall(function() (L :: any)[k] = v end) if not ok then print("sang", k, e) end end end
local function HIEUUNG(cls, t, cha) local e = Instance.new(cls) for k, v in t do (e :: any)[k] = v end e.Parent = cha or L return e end
for _, e in L:GetChildren() do e:Destroy() end
for _, e in T:GetChildren() do e:Destroy() end
T:Clear()
L.FogEnd, L.FogStart = 100000, 0
local NGAU = Random.new(7)
