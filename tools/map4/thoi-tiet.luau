-- Trời Map 4, chạy trên máy từng người. Hai việc:
-- 1. Hai bờ hai trời: Bờ Thật ban ngày xám, Bờ Gương đêm trăng xanh. Đi bộ qua hồ thì mặt trời lặn dần, bước qua cổng thì đổi ngay. Trận đang là đêm thì hai bờ đều đêm
-- 2. Mỗi trận một kiểu trời: server đặt workspace:SetAttribute("TroiKieu", tên), bỏ trống thì tuyết lất phất
--   quang (Trăng Quang): tạnh, trong nhất, bụi tuyết lấp lánh, Bờ Gương có cực quang | lang (Tuyết Lặng): bông to rơi thẳng, dày, êm | bao (Bão Băng): tuyết tạt ngang dọc hồ, trời sẫm
--   Kiểu nào cũng chỉ làm dày ở xa trên 18 stud và không hạ sáng quá 0,16, để vòng báo đòn dưới đất luôn rõ
-- Không đụng Atmosphere vì FogView (sương dâng) giữ nó
local NGUON = [==[
if not game:IsLoaded() then game.Loaded:Wait() end
local W, L, RS, V, CF, RGB = workspace, game:GetService("Lighting"), game:GetService("RunService"), Vector3.new, CFrame.new, Color3.fromRGB
local NX, NZ = math.sin(math.rad(20)), math.cos(math.rad(20)) local GIO = V(NZ, 0, -NX) -- hướng gió dọc hồ
local nhe = if game:GetService("UserInputService").PreferredInput == Enum.PreferredInput.Touch then 0.5 else 1 local kho = Instance.new("Folder") kho.Name = "ThoiTiet" kho.Parent = W
local function TAM(s) local p = Instance.new("Part") p.Size, p.Transparency, p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = s, 1, true, false, false, false, false p.Parent = kho return p end
local function CHUOI(...) local l, r = {...}, {} for i = 1, #l, 2 do table.insert(r, NumberSequenceKeypoint.new(l[i], l[i + 1])) end return NumberSequence.new(r) end
local function PHUN(p, t) local e = Instance.new("ParticleEmitter") for k, v in t do e[k] = v end e.Rate = 0 e.Parent = p return e end
local KHOI = "rbxasset://textures/particles/smoke_main.dds" local ME = CHUOI(0, 1, 0.12, 0.25, 0.85, 0.3, 1, 1)
-- bông rơi: lưới 3 x 3 ô quanh người, ô nào có mái thì thôi. Tuyết tạt: tấm đứng đầu gió, cách người 40 stud
local O, CAO, o = 26, 24, {} for x = -1, 1 do for z = -1, 1 do local p = TAM(V(O, 0.4, O)) o[#o + 1] = {p = p, x = x * O, z = z * O, ho = true, e = PHUN(p, {Texture = KHOI, LightInfluence = 0.6, Color = ColorSequence.new(RGB(236, 242, 250)), Transparency = ME, Size = NumberSequence.new(0.28), Lifetime = NumberRange.new(5, 6), Speed = NumberRange.new(4, 6), Acceleration = GIO * 0.5, EmissionDirection = Enum.NormalId.Bottom, SpreadAngle = Vector2.new(16, 16), RotSpeed = NumberRange.new(-60, 60)})} end end
local pta = TAM(V(130, 46, 1)) local tat = PHUN(pta, {Texture = KHOI, LightInfluence = 0.6, Color = ColorSequence.new(RGB(226, 236, 248)), Transparency = CHUOI(0, 1, 0.15, 0.45, 0.8, 0.5, 1, 1), Size = NumberSequence.new(0.36), Squash = NumberSequence.new(-1.8), Lifetime = NumberRange.new(1.5, 1.9), Speed = NumberRange.new(58, 74), EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(5, 5), Orientation = Enum.ParticleOrientation.VelocityParallel})
-- tuyết là là sát đất chạy theo gió; bụi lấp lánh lúc trời quang
local pla = TAM(V(120, 1, 120)) local la = PHUN(pla, {Texture = KHOI, LightInfluence = 1, Color = ColorSequence.new(RGB(214, 224, 238)), Transparency = CHUOI(0, 1, 0.3, 0.86, 0.7, 0.9, 1, 1), Size = CHUOI(0, 5, 1, 12), Squash = NumberSequence.new(-1), Lifetime = NumberRange.new(2.4, 3.4), Speed = NumberRange.new(18, 28), EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(6, 1)})
local pbu = TAM(V(70, 18, 70)) local bui = PHUN(pbu, {Texture = "rbxasset://textures/particles/sparkles_main.dds", LightEmission = 0.8, Color = ColorSequence.new(RGB(190, 214, 244)), Transparency = CHUOI(0, 1, 0.4, 0.35, 0.6, 0.45, 1, 1), Size = NumberSequence.new(0.16), Lifetime = NumberRange.new(2, 4), Speed = NumberRange.new(0.3, 1), SpreadAngle = Vector2.new(180, 180)})
-- cực quang: ba dải sáng cao trên hồ, chỉ hiện ở trời đêm quang
local dai = {} for i = 1, 3 do local p = TAM(V(1, 1, 1)) local a, b = Instance.new("Attachment"), Instance.new("Attachment") a.Position, b.Position = V(0, 0, 0), V(0, 0, 0) a.Parent, b.Parent = p, p local m = Instance.new("Beam") m.Attachment0, m.Attachment1, m.FaceCamera, m.LightEmission, m.LightInfluence, m.Brightness, m.Segments, m.Width0, m.Width1 = a, b, true, 1, 0, 5, 24, 210, 160 m.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, RGB(40, 120, 110)), ColorSequenceKeypoint.new(0.5, if i == 2 then RGB(86, 70, 150) else RGB(50, 150, 120)), ColorSequenceKeypoint.new(1, RGB(60, 70, 140))}) m.Transparency = NumberSequence.new(1) m.Texture, m.TextureMode, m.TextureLength = KHOI, Enum.TextureMode.Stretch, 1 m.Parent = p dai[i] = {p = p, a = a, b = b, m = m} end
-- kiểu trời: roi (bông rơi), co (cỡ bông), tat, la, bui, sang, tuong, mau, phu và may (mây), quang (cực quang), gio (tiếng gió)
local KIEU = {[""] = {roi = 0.35, co = 1, tat = 0, la = 0.4, bui = 0, sang = 0, tuong = 0, mau = RGB(255, 255, 255), phu = 0.86, may = 1, quang = 0, gio = 0.2},
	quang = {roi = 0, co = 1, tat = 0, la = 0.15, bui = 1, sang = 0.12, tuong = 0.05, mau = RGB(250, 252, 255), phu = 0.42, may = 1.15, quang = 1, gio = 0.08},
	lang = {roi = 1.7, co = 1.7, tat = 0, la = 0, bui = 0, sang = -0.04, tuong = -0.03, mau = RGB(246, 248, 255), phu = 0.9, may = 1.05, quang = 0, gio = 0},
	bao = {roi = 0.2, co = 0.9, tat = 1, la = 1.8, bui = 0, sang = -0.16, tuong = 0.05, mau = RGB(226, 236, 252), phu = 0.98, may = 0.62, quang = 0, gio = 1}}
local k = table.clone(KIEU[""]) local may = W.Terrain:FindFirstChildOfClass("Clouds") local mayGoc = may and may.Color or RGB(128, 130, 138)
-- số nền của game: ai đổi từ ngoài thì nhận số mới làm nền
local GOC, DAT_ = {}, {} local function NEN(t) local v = L[t] local d = DAT_[t] local khac = d == nil or (if typeof(v) == "Color3" then math.abs(v.R - d.R) + math.abs(v.G - d.G) + math.abs(v.B - d.B) > 0.01 else math.abs(v - d) > 0.01) if khac then GOC[t] = v end return GOC[t] end
local function GHI(t, v) L[t] = v DAT_[t] = L[t] end
local mau = Instance.new("ColorCorrectionEffect") mau.Name = "TroiBang" mau.Parent = L
local tieng = Instance.new("Sound") tieng.Name, tieng.SoundId, tieng.Looped, tieng.Volume = "GioHo", "rbxassetid://9114057128", true, 0 tieng.Parent = game:GetService("SoundService") if tieng.SoundId ~= "" then tieng:Play() end
local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Exclude local me = game:GetService("Players").LocalPlayer
local bo, lan, i, mai, dem = nil, 0, 0, false, 0
RS.RenderStepped:Connect(function() local c = W.CurrentCamera.CFrame.Position local n = W.CurrentCamera.CFrame.LookVector local x, z = c.X + n.X * 14, c.Z + n.Z * 14 for _, q in o do q.p.CFrame = CF(x + q.x, c.Y + CAO, z + q.z) end
	pta.CFrame = CFrame.lookAlong(c - GIO * 58 + V(0, 8, 0), GIO) pbu.CFrame = CF(c.X + n.X * 26, c.Y, c.Z + n.Z * 26) end)
while true do local cam = W.CurrentCamera local c = cam.CFrame.Position rp.FilterDescendantsInstances = {kho, me.Character} local q = KIEU[W:GetAttribute("TroiKieu") or ""] or KIEU[""] local b = if lan == 0 then 1 else 0.06 lan += 1 for t, v in k do k[t] = if typeof(v) == "Color3" then v:Lerp(q[t], b) else v + (q[t] - v) * b end
	-- bờ: 0 là Thật, 1 là Gương, đổi dần trong 160 stud giữa hồ; nhảy xa (qua cổng) thì đổi ngay
	local s = math.clamp((80 - (c.X * NX + c.Z * NZ)) / 160, 0, 1) s = s * s * (3 - 2 * s) if not bo or math.abs(s - bo) > 0.5 then bo = s else bo += (s - bo) * 0.2 end
	local gio = NEN("ClockTime") local ngay = gio > 6 and gio < 18 if ngay then GHI("ClockTime", (gio + (24.5 - gio) * bo) % 24) end
	GHI("Brightness", NEN("Brightness") * (1 + ((if ngay then 0.72 else 1) - 1) * bo)) GHI("Ambient", NEN("Ambient"):Lerp(if ngay then RGB(112, 118, 136) else RGB(116, 122, 142), if ngay then bo else 1)) GHI("OutdoorAmbient", NEN("OutdoorAmbient"):Lerp(if ngay then RGB(124, 132, 156) else RGB(128, 134, 154), if ngay then bo else 1)) GHI("ExposureCompensation", NEN("ExposureCompensation") + k.sang + (if ngay then 0.5 * bo else 0.5))
	local xanh = RGB(255, 255, 255):Lerp(RGB(236, 241, 255), bo) mau.TintColor, mau.Contrast, mau.Saturation = Color3.new(xanh.R * k.mau.R, xanh.G * k.mau.G, xanh.B * k.mau.B), k.tuong, -0.18 * bo
	if may then may.Cover = k.phu * (1 - 0.35 * bo) local m = mayGoc:Lerp(RGB(74, 84, 116), bo) may.Color = Color3.new(math.min(m.R * k.may, 1), math.min(m.G * k.may, 1), math.min(m.B * k.may, 1)) end
	dem += 1 if dem % 3 == 0 then mai = W:Raycast(c, V(0, 60, 0), rp) ~= nil end i = i % 9 + 1 local r = o[i] r.ho = W:Raycast(r.p.Position - V(0, CAO, 0), V(0, 60, 0), rp) == nil
	for _, r in o do r.e.Rate = if r.ho and not mai then 26 * nhe * k.roi else 0 r.e.Size = NumberSequence.new(0.28 * k.co) end tat.Rate = if mai then 0 else 700 * nhe * k.tat bui.Rate = if mai then 0 else 30 * nhe * k.bui
	local d = W:Raycast(c, V(0, -60, 0), rp) la.Rate = if d and not mai then 16 * nhe * k.la else 0 if d then pla.CFrame = CFrame.lookAlong(V(c.X, d.Position.Y + 1.4, c.Z) - GIO * 30, GIO) end
	local sang = k.quang * bo local t = os.clock() for j, e in dai do e.m.Enabled = sang > 0.03 if e.m.Enabled then local lech = (j - 2) * 260 local g = c * V(1, 0, 1) - V(NX, 0, NZ) * (620 + lech) + V(0, 270 + j * 60, 0) e.p.CFrame = CFrame.lookAlong(g, GIO) e.a.WorldPosition, e.b.WorldPosition = g - GIO * (900 + j * 80), g + GIO * (900 - j * 60) e.m.CurveSize0, e.m.CurveSize1 = 260 * math.sin(t * 0.06 + j), 260 * math.cos(t * 0.05 + j * 2) local mo = 1 - sang * (0.72 + 0.12 * math.sin(t * 0.3 + j * 2)) e.m.Transparency = CHUOI(0, 1, 0.25, mo, 0.7, mo, 1, 1) end end
	tieng.Volume = 2.1 * k.gio * (if mai then 0.4 else 1) W:SetAttribute("BoGuong", bo) task.wait(0.1) end
]==]
local sp = game:GetService("StarterPlayer").StarterPlayerScripts local cu = sp:FindFirstChild("ThoiTiet") if cu then cu:Destroy() end
local s = Instance.new("LocalScript") s.Name, s.Source, s.Parent = "ThoiTiet", NGUON, sp print("thời tiết xong", #NGUON)
-- hai việc trên máy người chơi: giữ máy quay không chui tường, và nhà xa. Nhà ngoài 14 nhà gần nhất và xa hơn 200 stud, hoặc xa hơn 420 stud, đổi sang bản đơn giản (khuôn nhà ở nha-moi.luau gắn sẵn hai nhãn NhaGan, NhaXa). Thiếu script này thì nhà vẫn hiện đủ, chỉ nặng hơn
local XA = [==[
local CS, W = game:GetService("CollectionService"), workspace local dang = setmetatable({}, {__mode = "k"})
-- máy quay: khối chặn trong suốt nên máy quay mặc định của Roblox bỏ qua và chui vào tường. Dò từ đầu nhân vật ra máy quay, vướng tường thì kéo máy quay lại trước mặt tường. Cột mảnh dưới 3 stud thì bỏ qua cho khỏi giật
local rp = RaycastParams.new() rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, {W:WaitForChild("Map4")} local lui = nil
-- mấy khối mảnh đứng sát nhau thì vẫn là tường
local op = OverlapParams.new() op.FilterType, op.FilterDescendantsInstances = Enum.RaycastFilterType.Include, {W.Map4} local function DAY(v) local n = 0 for _, p in W:GetPartBoundsInRadius(v, 2.4, op) do if p.Name == "Chan" and p.CanCollide and p.Size.Y > 3 then n += 1 end end return n >= 2 end
game:GetService("RunService"):BindToRenderStep("MayQuayTuong", Enum.RenderPriority.Camera.Value + 1, function(dt) local k = W.CurrentCamera if k.CameraType ~= Enum.CameraType.Custom then lui = nil return end
	local a, b = k.Focus.Position, k.CFrame.Position local d = (b - a).Magnitude if d < 1.5 then lui = nil return end local u, p, xa = (b - a) / d, a, d
	for i = 1, 8 do local con = d - (p - a).Magnitude if con < 0.1 then break end local h = if i == 1 then W:Spherecast(p, 0.4, u * con, rp) else W:Raycast(p, u * con, rp) if not h then break end local q = h.Instance if q.Name == "Chan" and q.CanCollide and (math.max(q.Size.X, q.Size.Z) >= 3 or DAY(h.Position)) then xa = math.max(1, (p - a).Magnitude + h.Distance - 0.2) break end p += u * (h.Distance + 0.05) end
	lui = if not lui or xa < lui then xa else math.min(xa, lui + dt * 30) if lui < d - 0.05 then k.CFrame = k.CFrame.Rotation + a + u * lui end end)
while true do local c = W.CurrentCamera.CFrame.Position
	-- D: ngưỡng đổi. Phố đông thì chỉ 14 nhà gần nhất vẽ kỹ (không đổi khi còn gần hơn 200 stud); phố thưa thì 420 stud
	local ds = {} for _, p in CS:GetTagged("NhaXa") do if p.Material ~= Enum.Material.Neon then ds[#ds + 1] = (p.Position - c).Magnitude end end table.sort(ds) local D = math.clamp(ds[15] or 420, 200, 420)
	for _, p in CS:GetTagged("NhaXa") do local h = (p.Position - c).Magnitude > D - (if dang[p] then 35 else 20) if dang[p] ~= h then dang[p] = h p.Transparency = if h then 0 else 1 end end
	for _, p in CS:GetTagged("NhaGan") do local h = (p.Position - c).Magnitude > D - (if dang[p] then 15 else 0) if dang[p] ~= h then dang[p] = h p.LocalTransparencyModifier = if h then 1 else 0 end end
	-- đồ lặt vặt (nhãn DoNho): xa thì chỉ còn vài chấm, ẩn cho bớt lượt vẽ
	for _, p in CS:GetTagged("DoNho") do local h = (p.Position - c).Magnitude > 420 if dang[p] ~= h then dang[p] = h p.LocalTransparencyModifier = if h then 1 else 0 end end
	task.wait(0.25) end
]==]
local nho = 0 for _, p in workspace.Map4:GetDescendants() do if p:IsA("BasePart") and p.Transparency < 1 and p.Material ~= Enum.Material.Neon and math.max(p.Size.X, p.Size.Y, p.Size.Z) < 9 and not p:HasTag("NhaGan") and not p:HasTag("NhaXa") then p:AddTag("DoNho") nho += 1 end end print("đồ nhỏ ẩn khi xa", nho)
local cx = sp:FindFirstChild("NhaXa") if cx then cx:Destroy() end local x = Instance.new("LocalScript") x.Name, x.Source, x.Parent = "NhaXa", XA, sp
