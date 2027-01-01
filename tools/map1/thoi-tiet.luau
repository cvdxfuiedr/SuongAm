-- Thời tiết: mưa phùn, tro bay theo gió, thỉnh thoảng chớp ở xa. Chạy trên máy người chơi, không đụng ánh sáng chung.
-- Chỗ nào có mái che thì không mưa. Đổi độ nặng mưa lúc chơi: workspace:SetAttribute("Mua", 0 đến 1); tắt chớp: SetAttribute("Chop", false)
-- Mỗi trận một kiểu trời: server đặt workspace:SetAttribute("TroiKieu", tên), bỏ trống thì như cũ. Độ mù xa (Atmosphere) để yên cho FogView
--   giong (Đêm Giông): mưa nặng quất xiên, gió giật, chớp dày, trời sẫm | hoang (Hoàng Hôn Đỏ): tạnh, mây rách, nắng đỏ đồng, tàn lửa bay | trang (Trăng Lạnh): tạnh, xanh bạc, hơi đất là là, gần như lặng gió
local NGUON = [==[
if not game:IsLoaded() then game.Loaded:Wait() end -- mây và Terrain có thể tới sau script
local W, RS, UIS = workspace, game:GetService("RunService"), game:GetService("UserInputService") local V, CF = Vector3.new, CFrame.new
local cam = W.CurrentCamera local kho = Instance.new("Folder") kho.Name = "ThoiTiet" kho.Parent = W
local PX, KHOI = "rbxasset://textures/AvatarEditorImages/LightPixel.png", "rbxasset://textures/particles/smoke_main.dds"
local nhe = UIS.PreferredInput == Enum.PreferredInput.Touch and 0.5 or 1
local function TAM(s) local p = Instance.new("Part") p.Size, p.Transparency, p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = s, 1, true, false, false, false, false p.Parent = kho return p end
local function PHUN(p, t) local e = Instance.new("ParticleEmitter") for k, v in t do e[k] = v end e.Parent = p return e end
local function SO(a, b) return NumberRange.new(a, b or a) end
local function CHUOI(...) local l = {...} local r = {} for i = 1, #l, 2 do table.insert(r, NumberSequenceKeypoint.new(l[i], l[i+1])) end return NumberSequence.new(r) end
-- mưa: lưới 3x3 ô quanh máy quay, mỗi ô tự dò xem trên đầu có mái không
local O, CAO, o = 26, 26, {} for x = -1, 1 do for z = -1, 1 do local p = TAM(V(O,0.4,O))
	local e = PHUN(p, {Texture=PX, Color=ColorSequence.new(Color3.fromRGB(138,144,154)), LightInfluence=1, Transparency=CHUOI(0,1,0.12,0.66,0.85,0.72,1,1), Size=NumberSequence.new(0.14), Squash=NumberSequence.new(-3.2), Lifetime=SO(0.62,0.74), Speed=SO(58,66), EmissionDirection=Enum.NormalId.Bottom, SpreadAngle=Vector2.new(2,2), Orientation=Enum.ParticleOrientation.VelocityParallel, Rate=0, Drag=0, Acceleration=V(6,0,3)})
	table.insert(o, {p=p, e=e, x=x*O, z=z*O, ho=true}) end end
-- tro: bay chậm, trôi theo gió
local ptro = TAM(V(70,22,70)) local tro = PHUN(ptro, {Texture=PX, Color=ColorSequence.new(Color3.fromRGB(74,70,67)), LightInfluence=1, Transparency=CHUOI(0,1,0.2,0.25,0.8,0.3,1,1), Size=CHUOI(0,0.1,1,0.06), Lifetime=SO(5,8), Speed=SO(0.4,1.4), SpreadAngle=Vector2.new(180,180), Rotation=SO(0,360), RotSpeed=SO(-90,90), Drag=0.6, WindAffectsDrag=true, Acceleration=V(0,-0.7,0), Rate=16*nhe})
-- hơi mưa là là mặt đất, rất nhạt
local phoi = TAM(V(90,1,90)) local hoi = PHUN(phoi, {Texture=KHOI, Color=ColorSequence.new(Color3.fromRGB(150,152,156)), LightInfluence=1, Transparency=CHUOI(0,1,0.4,0.94,0.7,0.95,1,1), Size=CHUOI(0,9,1,16), Lifetime=SO(6,9), Speed=SO(0.2,0.8), Rotation=SO(0,360), RotSpeed=SO(-6,6), Drag=0.5, WindAffectsDrag=true, Rate=3*nhe})
local LI, RGB = game:GetService("Lighting"), Color3.fromRGB local KIEU = {
	[""] = {mua = 1, san = 0, xien = 6, gio = 1, tro = 1, hoi = 1, chop = 1, sang = 0, mau = RGB(255,255,255), bay = RGB(74,70,67), ruc = 0},
	giong = {mua = 2.1, san = 0.6, xien = 34, gio = 2.4, tro = 0.2, hoi = 1.6, chop = 3.2, sang = -0.2, mau = RGB(220,228,244), bay = RGB(74,70,67), ruc = 0, phu = 0.97, may = RGB(50,52,60)},
	hoang = {mua = 0, san = 0, xien = 6, gio = 1.3, tro = 1.7, hoi = 0.6, chop = 0, sang = 0.02, mau = RGB(255,214,178), bay = RGB(255,122,54), ruc = 1, phu = 0.58, may = RGB(150,84,62)},
	trang = {mua = 0, san = 0, xien = 6, gio = 0.35, tro = 0.25, hoi = 3, chop = 0, sang = -0.08, mau = RGB(196,218,255), bay = RGB(150,166,190), ruc = 0, phu = 0.62, may = RGB(92,104,128)}}
local may = W.Terrain:FindFirstChildOfClass("Clouds") local sangGoc, phuGoc, mayGoc = LI.ExposureCompensation, may and may.Cover or 0, may and may.Color or RGB(80,80,84)
local lop = Instance.new("ColorCorrectionEffect") lop.Name = "TroiKieu" local k, lan = table.clone(KIEU[""]), 0 k.phu, k.may = phuGoc, mayGoc
local function DOIKIEU() local q = KIEU[W:GetAttribute("TroiKieu") or ""] or KIEU[""] local b = if lan == 0 then 1 else 0.03 lan += 1 for t, v in k do local m = q[t] or (if t == "phu" then phuGoc else mayGoc) k[t] = if typeof(v) == "Color3" then v:Lerp(m, b) else v+(m-v)*b end
	LI.ExposureCompensation, lop.TintColor, lop.Parent = sangGoc+k.sang, k.mau, cam if may then may.Cover, may.Color = k.phu, k.may end
	if lan%10 == 1 then tro.Color, tro.LightEmission, tro.LightInfluence, tro.Rate = ColorSequence.new(k.bay), 0.7*k.ruc, 1-k.ruc, 16*nhe*k.tro for _, r in o do r.e.Acceleration = V(k.xien,0,k.xien*0.5) end end end
local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Exclude
RS.RenderStepped:Connect(function() cam = W.CurrentCamera local c = cam.CFrame.Position local t = c+cam.CFrame.LookVector*V(1,0,1)*14 for _, q in o do q.p.CFrame = CF(t.X+q.x, c.Y+CAO, t.Z+q.z) end ptro.CFrame = CF(t.X,c.Y+4,t.Z) phoi.CFrame = CF(t.X,c.Y-7,t.Z) end)
-- tiếng: bộ Pro Sound Effects có sẵn trên Creator Store. Dùng Sound để đi chung nhóm "Tieng" (nút âm lượng) của game nếu có
local SS = game:GetService("SoundService") local loa = Instance.new("Folder") loa.Name = "TiengThoiTiet" loa.Parent = SS
local function LOA(ten, id, cao, giua) local a = Instance.new("Sound") a.Name, a.SoundId, a.Volume = ten, "rbxassetid://"..id, 0 a.SoundGroup = SS:FindFirstChild("Tieng") local b = Instance.new("EqualizerSoundEffect") b.HighGain, b.MidGain, b.LowGain = cao, giua, 0 b.Parent = a a.Parent = loa return a, b end
local tmua, locmua = LOA("Mua", 9112857054, -4, 0) tmua.Looped = true tmua:Play()
local SAM = {} for i, q in {{9120021541,0.65,0.8},{9113169432,3,0.6}} do local a = LOA("Sam"..i, q[1], -20, -5) SAM[i] = {a, q[2], q[3]} end
SS.ChildAdded:Connect(function(g) if g.Name == "Tieng" and g:IsA("SoundGroup") then for _, a in loa:GetChildren() do a.SoundGroup = g end end end)
-- mái dựng bằng khối gộp không chặn được tia dò: bảy nhà nguyện, hai tháp cổng Cầu Thu Phí {x, z, bán kính}
local MAI = {{-355,-313,20},{1010,1529,20},{-837,-1490,20},{1518,-205,20},{-1181,505,20},{437,-950,20},{61,1484,20},{748,1300,9},{917,1275,9}}
local function CHE(p) for _, m in MAI do if (p.X-m[1])^2+(p.Z-m[2])^2 < m[3]^2 then return true end end return W:Raycast(p, V(0,90,0), rp) ~= nil end
local me = game:GetService("Players").LocalPlayer local goc = os.clock()
task.spawn(function() local i, trong = 0, false while true do DOIKIEU() i = i%9+1 local t = os.clock()-goc local nang = W:GetAttribute("Mua") or math.max(0.55+0.45*math.sin(t/37), k.san)*k.mua
	rp.FilterDescendantsInstances = {me.Character, kho} local q = o[i] local d = q.p.Position-V(0,CAO,0) if i%3 == 1 then trong = CHE(cam.CFrame.Position) or (me.Character and me.Character:FindFirstChild("Head") ~= nil and CHE(me.Character.Head.Position)) for _, k in o do if trong and k.e.Rate > 0 then k.e.Rate = 0 k.e:Clear() end end end q.ho = not trong and not CHE(d) q.e.Rate = q.ho and 150*nhe*math.max(0,nang) or 0
	-- vào chỗ có mái thì tiếng mưa nhỏ và đục đi
	local muon = 2.8*math.clamp(nang,0,1)^0.6*(trong and 0.5 or 1) tmua.Volume += (muon-tmua.Volume)*0.06 locmua.HighGain += ((trong and -24 or -4)-locmua.HighGain)*0.06 locmua.MidGain += ((trong and -8 or 0)-locmua.MidGain)*0.06
	hoi.Rate = 3*nhe*(if k.mua > 0.05 then math.max(0,nang)/math.max(k.mua,1) else 0.6)*k.hoi local gio = 7+4*math.sin(t/11)+3*math.sin(t/4.3) gio *= k.gio W.GlobalWind = V(gio,0,gio*0.45) task.wait(0.05) end end)
-- chớp: một tia mảnh ở xa phía sau núi, trời sáng lên nhẹ rồi tắt; mỗi lần chỉ nháy hai cái cho đỡ chói mắt
local CC = Instance.new("ColorCorrectionEffect") CC.Name = "ChopSang" CC.Brightness = 0 CC.Parent = cam
local ng = Random.new() local function CHOP(giu) local a, c = giu and math.atan2(cam.CFrame.LookVector.Z,cam.CFrame.LookVector.X) or ng:NextNumber(0,6.28), cam.CFrame.Position local p = V(c.X+math.cos(a)*620, 430, c.Z+math.sin(a)*620) local tia = {} local ngang = V(-math.sin(a),0,math.cos(a))
	local function DOAN(p1, p2, w) local s = TAM(V(w,w,(p2-p1).Magnitude)) s.Material, s.Color, s.CFrame = Enum.Material.Neon, Color3.fromRGB(214,222,255), CFrame.lookAt((p1+p2)/2, p2) table.insert(tia, s) end
	for i = 1, 9 do local n = p+V(0,-ng:NextNumber(26,44),0)+ngang*ng:NextNumber(-22,22) DOAN(p, n, 2.4-i*0.16) if i%3 == 0 then DOAN(n, n+V(0,-30,0)+ngang*ng:NextNumber(-46,46), 0.9) end p = n end
	local function SANG(m) for _, s in tia do s.Transparency = 1-m*0.8 end CC.Brightness = m*0.07 CC.TintColor = Color3.new(1-m*0.04,1-m*0.02,1) end
	-- chớp trước, vài giây sau mới nghe sấm
	task.delay(ng:NextNumber(1.6,3.6), function() local q = SAM[ng:NextInteger(1,#SAM)] q[1].PlaybackSpeed, q[1].Volume = q[3]*ng:NextNumber(0.86,1.12), q[2]*ng:NextNumber(0.75,1) q[1]:Play() end)
	SANG(1) task.wait(0.07) SANG(0.15) task.wait(0.13) SANG(0.8) if giu then task.wait(giu) end for k = 8, 0, -1 do SANG(k/10) task.wait(0.05) end SANG(0) for _, s in tia do s:Destroy() end end
-- xem thử: SetAttribute("ThuChop", số giây giữ tia) cho chớp ngay trước mặt
W:GetAttributeChangedSignal("ThuChop"):Connect(function() task.spawn(CHOP, tonumber(W:GetAttribute("ThuChop"))) end)
while true do local doi = ng:NextNumber(28,70) while doi > 0 do task.wait(0.5) doi -= 0.5*math.max(k.chop,0.2) end if k.chop > 0.5 and W:GetAttribute("Chop") ~= false and (W:GetAttribute("Mua") or 1) > 0.05 then CHOP() end end
]==]
local sp = game:GetService("StarterPlayer").StarterPlayerScripts local cu = sp:FindFirstChild("ThoiTiet") if cu then cu:Destroy() end
local s = Instance.new("LocalScript") s.Name, s.Source, s.Parent = "ThoiTiet", NGUON, sp print("thời tiết xong", #NGUON)
