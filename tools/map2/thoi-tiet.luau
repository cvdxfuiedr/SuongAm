-- Thời tiết Map 2: tro rơi và mù thấp dưới rừng. Chạy trên máy người chơi.
-- Tro chỉ làm mù khi đứng thấp (dưới tán, dưới khe); lên lưng rễ, đỉnh sọ, sàn quạ thì trời quang, nhìn được xa.
-- Chỉnh lúc chơi: workspace:SetAttribute("Tro", 0 đến 1); chỉ tắt phần mù: SetAttribute("TroMu", false)
local NGUON = [==[
local W, RS, UIS, L = workspace, game:GetService("RunService"), game:GetService("UserInputService"), game:GetService("Lighting") local V, CF = Vector3.new, CFrame.new
local cam = W.CurrentCamera local kho = Instance.new("Folder") kho.Name = "ThoiTiet" kho.Parent = W
local PX, KHOI = "rbxasset://textures/AvatarEditorImages/LightPixel.png", "rbxasset://textures/particles/smoke_main.dds"
local nhe = UIS.PreferredInput == Enum.PreferredInput.Touch and 0.5 or 1
local function TAM(s) local p = Instance.new("Part") p.Size, p.Transparency, p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = s, 1, true, false, false, false, false p.Parent = kho return p end
local function PHUN(p, t) local e = Instance.new("ParticleEmitter") for k, v in t do e[k] = v end e.Rate = 0 e.Parent = p return e end
local function SO(a, b) return NumberRange.new(a, b or a) end
local function CHUOI(...) local l, r = {...}, {} for i = 1, #l, 2 do table.insert(r, NumberSequenceKeypoint.new(l[i], l[i + 1])) end return NumberSequence.new(r) end
local function MAU(r, g, b) return ColorSequence.new(Color3.fromRGB(r, g, b)) end
local ptro, phoi = TAM(V(80, 26, 80)), TAM(V(110, 2, 110))
-- vảy tro sáng, vảy tro sẫm, đốm than (chỉ dưới khe), hơi mù là là
local tro = PHUN(ptro, {Texture = KHOI, Color = MAU(142, 134, 126), LightInfluence = 1, Transparency = CHUOI(0, 1, 0.15, 0.05, 0.85, 0.1, 1, 1), Size = CHUOI(0, 0.24, 1, 0.16), Squash = NumberSequence.new(0.6), Lifetime = SO(7, 10), Speed = SO(0.3, 1), SpreadAngle = Vector2.new(180, 180), Rotation = SO(0, 360), RotSpeed = SO(-80, 80), Drag = 0.8, WindAffectsDrag = true, Acceleration = V(0, -1.7, 0)})
local tro2 = PHUN(ptro, {Texture = KHOI, Color = MAU(48, 44, 42), LightInfluence = 1, Transparency = CHUOI(0, 1, 0.15, 0, 0.85, 0.1, 1, 1), Size = CHUOI(0, 0.3, 1, 0.2), Squash = NumberSequence.new(-0.5), Lifetime = SO(6, 9), Speed = SO(0.3, 1.2), SpreadAngle = Vector2.new(180, 180), Rotation = SO(0, 360), RotSpeed = SO(-110, 110), Drag = 0.7, WindAffectsDrag = true, Acceleration = V(0, -2.2, 0)})
local than = PHUN(ptro, {Texture = PX, Color = MAU(255, 126, 52), LightEmission = 0.8, LightInfluence = 0, Transparency = CHUOI(0, 1, 0.2, 0.1, 0.7, 0.4, 1, 1), Size = CHUOI(0, 0.11, 1, 0.03), Lifetime = SO(3, 5), Speed = SO(0.6, 2), SpreadAngle = Vector2.new(180, 180), Drag = 0.6, WindAffectsDrag = true, Acceleration = V(0, 1.6, 0)})
local hoi = PHUN(phoi, {Texture = KHOI, Color = MAU(132, 124, 116), LightInfluence = 1, Transparency = CHUOI(0, 1, 0.4, 0.9, 0.7, 0.92, 1, 1), Size = CHUOI(0, 11, 1, 19), Lifetime = SO(7, 10), Speed = SO(0.2, 0.9), Rotation = SO(0, 360), RotSpeed = SO(-6, 6), Drag = 0.5, WindAffectsDrag = true})
RS.RenderStepped:Connect(function() cam = W.CurrentCamera local c = cam.CFrame.Position local t = c + cam.CFrame.LookVector * V(1, 0, 1) * 18 ptro.CFrame = CF(t.X, c.Y + 5, t.Z) phoi.CFrame = CF(t.X, c.Y - 6, t.Z) end)
local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Exclude local me = game:GetService("Players").LocalPlayer
local troi = L:WaitForChild("Atmosphere", 10) local goc, mu, t0 = troi and troi.Density or 0.27, 0, os.clock()
while true do local t, y = os.clock() - t0, cam.CFrame.Position.Y local n = W:GetAttribute("Tro") or 0.7 + 0.3 * math.sin(t / 29) rp.FilterDescendantsInstances = {me.Character, kho}
	-- trong nhà, trong hầm, trong hốc cây: có mái cứng ngay trên đầu thì không có tro rơi
	local tr = W:Raycast(cam.CFrame.Position, V(0, 60, 0), rp) ~= nil local thap = math.clamp((32 - y) / 16, 0, 1) local k = tr and 0 or nhe * n
	tro.Rate, tro2.Rate, than.Rate, hoi.Rate = 34 * k * (0.35 + 0.65 * thap), 20 * k * (0.35 + 0.65 * thap), if y < -12 and not tr then 9 * nhe else 0, if tr then 0 else 4 * k * thap
	mu += ((if W:GetAttribute("TroMu") == false then 0 else thap * math.min(n, 1)) - mu) * 0.08 if troi then troi.Density = goc + 0.075 * mu end
	local gio = 5 + 3 * math.sin(t / 11) + 2 * math.sin(t / 4.3) W.GlobalWind = V(gio, 0, gio * 0.5) task.wait(0.1) end
]==]
local sp = game:GetService("StarterPlayer").StarterPlayerScripts local cu = sp:FindFirstChild("ThoiTiet") if cu then cu:Destroy() end
local s = Instance.new("LocalScript") s.Name, s.Source, s.Parent = "ThoiTiet", NGUON, sp print("tro rơi xong", #NGUON)
