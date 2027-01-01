-- Trời Map 3, chạy trên máy từng người: mưa phùn lúc nước đầy, mù là là sát mặt nước, nước rút thì mưa thưa và có nắng xiên yếu.
-- Đọc độ cao Map3.Nuoc.MatNuoc1 nên tự khớp với nước, không cần server báo. Không đụng Atmosphere vì FogView (sương dâng) giữ nó.
-- Mỗi trận một kiểu trời: đọc workspace.DamKieu, chồng lên việc đổi theo nước. Bỏ trống thì như cũ
--   tang (Đêm Đưa Tang): mù là là dày, gần như không mưa, trời tối | dia (Mùa Đỉa): mưa to, giọt nảy vòng trên mặt nước, sóng nhanh | trong (Nước Trong): tạnh, quang, sáng nhất
--   Độ mù ở xa (Atmosphere) do NuocView nhân theo DamKieu.luau, ở đây không đụng. Script ghi "SongManh" 0 tới 1 ở máy mình cho NuocDep đọc
-- Chỉnh: workspace "Mua" 0 tới 1 (bỏ trống thì tự theo nước) | "MuNuoc" false tắt mù
local NGUON = [==[
if not game:IsLoaded() then game.Loaded:Wait() end -- mây và Terrain có thể tới sau script
local W, RS, SS, V, CF, RGB = workspace, game:GetService("RunService"), game:GetService("SoundService"), Vector3.new, CFrame.new, Color3.fromRGB
local cam = W.CurrentCamera local mat = W:WaitForChild("Map3"):WaitForChild("Nuoc"):WaitForChild("MatNuoc1")
local kho = Instance.new("Folder") kho.Name = "ThoiTiet" kho.Parent = W local nhe = if game:GetService("UserInputService").PreferredInput == Enum.PreferredInput.Touch then 0.5 else 1
local function TAM(s) local p = Instance.new("Part") p.Size, p.Transparency, p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = s, 1, true, false, false, false, false p.Parent = kho return p end
local function CHUOI(...) local l, r = {...}, {} for i = 1, #l, 2 do table.insert(r, NumberSequenceKeypoint.new(l[i], l[i + 1])) end return NumberSequence.new(r) end
local function PHUN(p, t) local e = Instance.new("ParticleEmitter") for k, v in t do e[k] = v end e.Rate = 0 e.Parent = p return e end
-- mưa phùn: lưới 3 x 3 ô quanh người, ô nào có mái thì không rơi
local O, CAO, o = 24, 22, {} for x = -1, 1 do for z = -1, 1 do local p = TAM(V(O, 0.4, O)) table.insert(o, {p = p, x = x * O, z = z * O, ho = false, e = PHUN(p, {Texture = "rbxasset://textures/AvatarEditorImages/LightPixel.png", LightInfluence = 1, Color = ColorSequence.new(RGB(168, 180, 176)), Transparency = CHUOI(0, 1, 0.15, 0.55, 0.85, 0.62, 1, 1), Size = NumberSequence.new(0.07), Squash = NumberSequence.new(-2.4), Lifetime = NumberRange.new(0.8, 0.95), Speed = NumberRange.new(30, 36), Acceleration = V(-3, -8, -2), EmissionDirection = Enum.NormalId.Bottom, SpreadAngle = Vector2.new(4, 4), Orientation = Enum.ParticleOrientation.VelocityParallel})}) end end
local pmu = TAM(V(170, 1, 170)) local mu = PHUN(pmu, {Texture = "rbxasset://textures/particles/smoke_main.dds", LightInfluence = 1, Color = ColorSequence.new(RGB(142, 154, 146)), Transparency = CHUOI(0, 1, 0.35, 0.9, 0.7, 0.92, 1, 1), Size = CHUOI(0, 10, 1, 20), Squash = NumberSequence.new(-0.9), Lifetime = NumberRange.new(8, 12), Speed = NumberRange.new(0.2, 0.8), Rotation = NumberRange.new(-8, 8), RotSpeed = NumberRange.new(-3, 3), SpreadAngle = Vector2.new(180, 10)})
-- giọt mưa nảy vòng trên mặt nước, chỉ lúc mưa to
local pno = TAM(V(90, 0.2, 90)) local no = PHUN(pno, {Texture = "rbxasset://textures/particles/smoke_main.dds", LightInfluence = 1, Color = ColorSequence.new(RGB(196, 208, 202)), Transparency = CHUOI(0, 0.35, 0.5, 0.6, 1, 1), Size = CHUOI(0, 0.25, 1, 1.9), Lifetime = NumberRange.new(0.35, 0.55), Speed = NumberRange.new(0.05), Orientation = Enum.ParticleOrientation.VelocityPerpendicular, Rotation = NumberRange.new(0, 360)})
-- kiểu trời: mua, giot (cỡ giọt), mu (mù là là), sang (phơi sáng), tuong (tương phản), mau (ánh màu), phu và may (mây)
local LI = game:GetService("Lighting") local KIEU = {
	[""] = {mua = 1, giot = 1, mu = 1, sang = 0, tuong = 0, mau = RGB(255, 255, 255), song = 0},
	tang = {mua = 0.12, giot = 1, mu = 2.8, sang = -0.42, tuong = 0.05, mau = RGB(208, 216, 236), phu = 0.96, may = RGB(56, 54, 60), song = 0},
	dia = {mua = 3.4, giot = 1.25, mu = 0.7, sang = -0.14, tuong = 0.02, mau = RGB(226, 240, 230), phu = 0.94, may = RGB(66, 66, 64), song = 1},
	trong = {mua = 0, giot = 1, mu = 0.25, sang = 0.1, tuong = 0.06, mau = RGB(255, 250, 240), phu = 0.55, may = RGB(112, 116, 118), song = 0}}
local may = W.Terrain:FindFirstChildOfClass("Clouds") local sangGoc, phuGoc, mayGoc = LI.ExposureCompensation, may and may.Cover or 0, may and may.Color or RGB(84, 78, 74)
local k = {mua = 1, giot = 1, mu = 1, sang = 0, tuong = 0, mau = RGB(255, 255, 255), song = 0, phu = phuGoc, may = mayGoc} local lan = 0
local function DOIKIEU() local q = KIEU[W:GetAttribute("DamKieu") or ""] or KIEU[""] local b = if lan == 0 then 1 else 0.06 lan += 1 for t, v in k do local m = q[t] or (if t == "phu" then phuGoc else mayGoc) k[t] = if typeof(v) == "Color3" then v:Lerp(m, b) else v + (m - v) * b end
	LI.ExposureCompensation = sangGoc + k.sang if may then may.Cover, may.Color = k.phu, k.may end W:SetAttribute("SongManh", math.round(k.song * 20) / 20) end
local mau = Instance.new("ColorCorrectionEffect") mau.Name = "TroiDam" mau.Parent = game:GetService("Lighting")
local tieng = Instance.new("Sound") tieng.Name, tieng.SoundId, tieng.Looped, tieng.Volume, tieng.SoundGroup = "MuaPhun", "rbxassetid://9112852668", true, 0, SS:FindFirstChild("Tieng") local loc = Instance.new("EqualizerSoundEffect") loc.MidGain, loc.LowGain = 0, 0 loc.Parent = tieng tieng.Parent = SS SS.ChildAdded:Connect(function(g) if g.Name == "Tieng" and g:IsA("SoundGroup") then tieng.SoundGroup = g end end) tieng:Play()
local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Exclude local me = game:GetService("Players").LocalPlayer
RS.RenderStepped:Connect(function() cam = W.CurrentCamera local c, n = cam.CFrame.Position, cam.CFrame.LookVector local x, z = c.X + n.X * 16, c.Z + n.Z * 16 for _, q in o do q.p.CFrame = CF(x + q.x, c.Y + CAO, z + q.z) end pmu.CFrame = CF(c.X, mat.Position.Y + 2.2, c.Z) pno.CFrame = CF(c.X + n.X * 30, mat.Position.Y + 0.62, c.Z + n.Z * 30) end)
local i, nho, rut, dem, mai = 0, 0, 0, 0, false local mua = 0
while true do DOIKIEU() local c = cam.CFrame.Position local y = mat.Position.Y + 0.5 dem += 1 rp.FilterDescendantsInstances = {kho, me.Character} local t = os.clock()
	rut += (math.clamp((4 - y) / 33, 0, 1) - rut) * 0.04 if dem // 3 * 3 == dem then mai = W:Raycast(c, V(0, 60, 0), rp) ~= nil end nho += ((if mai then 1 else 0) - nho) * 0.12
	mua = W:GetAttribute("Mua") or (0.75 + 0.25 * math.sin(t / 23)) * (1 - 0.75 * rut) * k.mua
	i += 1 if i > 9 then i = 1 end local q = o[i] q.ho = W:Raycast(q.p.Position, V(0, 70, 0), rp) == nil and W:Raycast(q.p.Position - V(0, CAO, 0), V(0, CAO, 0), rp) == nil for _, r in o do r.e.Rate = if r.ho and not mai and c.Y > y then 34 * nhe * mua else 0 r.e.Size = NumberSequence.new(0.07 * k.giot) end no.Rate = if k.song > 0.05 and not mai and c.Y > y and c.Y < y + 45 then 260 * nhe * k.song * math.min(mua / 2, 1) else 0
	mu.Rate = if W:GetAttribute("MuNuoc") ~= false and not mai and c.Y > y - 1 and c.Y < y + 60 then 7 * nhe * (1 - 0.5 * rut) * k.mu else 0
	local am = Color3.new(1, 1, 1):Lerp(RGB(255, 241, 218), rut * (1 - nho)) mau.TintColor, mau.Brightness, mau.Contrast = Color3.new(am.R * k.mau.R, am.G * k.mau.G, am.B * k.mau.B), 0.02 * rut * (1 - nho), k.tuong tieng.Volume = 0.34 * math.min(mua, 2.4) * (1 - 0.45 * nho) loc.HighGain = -5 - 17 * nho
	task.wait(0.1) end
]==]
local sp = game:GetService("StarterPlayer").StarterPlayerScripts local cu = sp:FindFirstChild("ThoiTiet") if cu then cu:Destroy() end
local s = Instance.new("LocalScript") s.Name, s.Source, s.Parent = "ThoiTiet", NGUON, sp print("thời tiết xong", #NGUON)
