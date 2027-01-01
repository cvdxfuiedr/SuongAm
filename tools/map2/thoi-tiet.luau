-- Thời tiết Map 2, chạy trên máy người chơi. Ba vùng ba kiểu trời:
--   bắc (Rừng Sừng): tro trắng rơi như tuyết, gió mạnh; đông nam (rừng rêu): hơi ẩm là là, tán cây nhỏ giọt, ít tro; tây nam (than cháy): tro sẫm, đốm than, lốc tro ở xa
-- Tro chỉ làm mù khi đứng thấp; lên lưng rễ, đỉnh sọ, sàn quạ thì trời quang.
-- Sự kiện Gió Đổi Chiều: server đặt workspace:SetAttribute("GioDoi", workspace:GetServerTimeNow()), mọi máy tự chạy cùng nhịp:
--   0-10 giây báo (gió nín, rừng rít) | 10-55 tro dồn xuống rừng, quạ bay trên rễ, đốm than chỉ chỗ có đồ | 55-95 mưa đen rửa tro | 95-185 trời quang | tới 205 về như cũ
--   Dừng ngang: SetAttribute("GioDoi", nil). Script ghi pha đang chạy vào workspace "TroPha" (bao, gio, mua, quang, hoặc rỗng) ở máy mình để giao diện đọc
-- Chỉnh: "Tro" 0 đến 1 | "TroMu" false tắt phần mù | "Chop" false tắt chớp | "GioDoiTu" = số giây: tự lặp sự kiện, chỉ để xem thử, game thật đừng đặt
-- Mỗi trận một kiểu trời: server đặt workspace:SetAttribute("TroiKieu", tên), bỏ trống thì như cũ. Ba vùng và Gió Đổi Chiều vẫn chạy, chồng lên kiểu của trận
--   lua (Rừng Âm Ỉ): tro dày, than hồng bay khắp nơi, trời nâu đỏ sẫm | am (Rừng Ẩm): mưa đen lất phất, hơi ẩm là là khắp map, trời lục xám, ít tro | thoang (Gió Lùa): gió mạnh quét tro ngang, mây rách, sáng và nhìn xa nhất
-- Mắt Than đã dập: đặt thuộc tính DaDap = true trên Model Map2_MatThan thì tro quanh đó mỏng đi
--@json moc.json | MOC
local NGUON = [==[
if not game:IsLoaded() then game.Loaded:Wait() end -- mây và Terrain có thể tới sau script
local W, RS, UIS, CS = workspace, game:GetService("RunService"), game:GetService("UserInputService"), game:GetService("CollectionService") local V, CF = Vector3.new, CFrame.new
local LUOI, RUONG = "@LUOI@", {@RUONG@} -- vùng theo ô 100 stud (b, d, t); chỗ có rương để đốm than chỉ đường
local cam = W.CurrentCamera local kho = Instance.new("Folder") kho.Name = "ThoiTiet" kho.Parent = W
local PX, KHOI = "rbxasset://textures/AvatarEditorImages/LightPixel.png", "rbxasset://textures/particles/smoke_main.dds"
local cam_ung = UIS.PreferredInput == Enum.PreferredInput.Touch local nhe = cam_ung and 0.5 or 1
local function TAM(s) local p = Instance.new("Part") p.Size, p.Transparency, p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = s, 1, true, false, false, false, false p.Parent = kho return p end
local function PHUN(p, t) local e = Instance.new("ParticleEmitter") for k, v in t do e[k] = v end e.Rate = 0 e.Parent = p return e end
local function SO(a, b) return NumberRange.new(a, b or a) end
local function CHUOI(...) local l, r = {...}, {} for i = 1, #l, 2 do table.insert(r, NumberSequenceKeypoint.new(l[i], l[i + 1])) end return NumberSequence.new(r) end
local RGB = Color3.fromRGB local function MAU(r, g, b) return ColorSequence.new(RGB(r, g, b)) end local XOAY = Vector2.new(180, 180)
local function EM(a, b, x) local k = math.clamp((x - a) / (b - a), 0, 1) return k * k * (3 - 2 * k) end
local ptro, phoi, pbien = TAM(V(80, 26, 80)), TAM(V(110, 2, 110)), TAM(V(420, 4, 420))
-- vảy tro sáng, vảy tro sẫm, đốm than, hơi là là, giọt nhỏ từ tán cây, biển tro nhìn từ trên rễ
local tro = PHUN(ptro, {Texture = KHOI, Color = MAU(142, 134, 126), LightInfluence = 1, Transparency = CHUOI(0, 1, 0.15, 0.05, 0.85, 0.1, 1, 1), Size = CHUOI(0, 0.24, 1, 0.16), Squash = NumberSequence.new(0.6), Lifetime = SO(7, 10), Speed = SO(0.3, 1), SpreadAngle = XOAY, Rotation = SO(0, 360), RotSpeed = SO(-80, 80), Drag = 0.8, WindAffectsDrag = true, Acceleration = V(0, -1.7, 0)})
local tro2 = PHUN(ptro, {Texture = KHOI, Color = MAU(48, 44, 42), LightInfluence = 1, Transparency = CHUOI(0, 1, 0.15, 0, 0.85, 0.1, 1, 1), Size = CHUOI(0, 0.3, 1, 0.2), Squash = NumberSequence.new(-0.5), Lifetime = SO(6, 9), Speed = SO(0.3, 1.2), SpreadAngle = XOAY, Rotation = SO(0, 360), RotSpeed = SO(-110, 110), Drag = 0.7, WindAffectsDrag = true, Acceleration = V(0, -2.2, 0)})
local than = PHUN(ptro, {Texture = PX, Color = MAU(255, 126, 52), LightEmission = 0.8, LightInfluence = 0, Transparency = CHUOI(0, 1, 0.2, 0.1, 0.7, 0.4, 1, 1), Size = CHUOI(0, 0.11, 1, 0.03), Lifetime = SO(3, 5), Speed = SO(0.6, 2), SpreadAngle = XOAY, Drag = 0.6, WindAffectsDrag = true, Acceleration = V(0, 1.6, 0)})
local hoi = PHUN(phoi, {Texture = KHOI, Color = MAU(132, 124, 116), LightInfluence = 1, Transparency = CHUOI(0, 1, 0.4, 0.9, 0.7, 0.92, 1, 1), Size = CHUOI(0, 11, 1, 19), Lifetime = SO(7, 10), Speed = SO(0.2, 0.9), Rotation = SO(0, 360), RotSpeed = SO(-6, 6), Drag = 0.5, WindAffectsDrag = true})
local bien = PHUN(pbien, {Texture = KHOI, Color = MAU(128, 118, 108), LightInfluence = 1, Transparency = CHUOI(0, 1, 0.3, 0.45, 0.75, 0.5, 1, 1), Size = CHUOI(0, 55, 1, 85), Lifetime = SO(9, 13), Speed = SO(0.5, 2), SpreadAngle = XOAY, Rotation = SO(0, 360), RotSpeed = SO(-5, 5), Drag = 0.4, WindAffectsDrag = true})
-- mưa: lưới 3x3 ô, mỗi ô tự dò mái. Dùng cho cả giọt nhỏ rừng rêu lẫn mưa đen
local O, CAO, o = 24, 24, {} for x = -1, 1 do for z = -1, 1 do local p = TAM(V(O, 0.4, O)) local c = {Texture = PX, LightInfluence = 1, Lifetime = SO(0.6, 0.72), EmissionDirection = Enum.NormalId.Bottom, SpreadAngle = Vector2.new(2, 2), Orientation = Enum.ParticleOrientation.VelocityParallel, Drag = 0}
	c.Color, c.Transparency, c.Size, c.Squash, c.Speed, c.Acceleration = MAU(34, 32, 34), CHUOI(0, 1, 0.12, 0.35, 0.85, 0.45, 1, 1), NumberSequence.new(0.13), NumberSequence.new(-3.2), SO(56, 64), V(-7, 0, -3) local den = PHUN(p, c)
	c.Color, c.Transparency, c.Size, c.Squash, c.Speed, c.Acceleration, c.Lifetime = MAU(150, 160, 150), CHUOI(0, 1, 0.15, 0.4, 0.85, 0.5, 1, 1), NumberSequence.new(0.08), NumberSequence.new(-1.6), SO(26, 32), V(0, -14, 0), SO(0.9, 1) local giot = PHUN(p, c)
	table.insert(o, {p = p, den = den, giot = giot, x = x * O, z = z * O, ho = false}) end end
-- màn tro: hai vòng khói đứng quanh người, che phần rừng ở xa; trong vòng vẫn thấy rõ đòn đánh. Không đụng Atmosphere vì FogView (sương dâng) giữ nó
local pman, MAN = TAM(V(1, 1, 1)), {} for v, c in cam_ung and {{66, 7, 0.95}} or {{56, 9, 0.8}, {84, 10, 0.95}, {120, 11, 1}} do for i = 1, c[2] do local a = (i + v * 0.5) / c[2] * math.pi * 2 local x, z = math.cos(a) * c[1], math.sin(a) * c[1]
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment") a0.Position, a1.Position = V(x, -26 - c[1] * 0.2, z), V(x, 40 + c[1] * 0.35, z) a0.Parent, a1.Parent = pman, pman local b = Instance.new("Beam") b.Attachment0, b.Attachment1, b.Texture, b.TextureMode, b.TextureLength = a0, a1, KHOI, Enum.TextureMode.Stretch, 1.4
	b.Width0 = c[1] * math.pi * 2 / c[2] * 1.7 b.Width1, b.Segments, b.FaceCamera, b.LightInfluence, b.Color, b.TextureSpeed, b.Enabled = b.Width0, 4, true, 1, MAU(122, 112, 102), 0.05 + i % 3 * 0.03, false b.Parent = pman table.insert(MAN, {b = b, k = c[3]}) end end
local manCu = 0 local function DATMAN(k) if math.abs(k - manCu) < 0.015 and (k > 0.01 or manCu == 0) then return end if k <= 0.01 then k = 0 end manCu = k for _, m in MAN do m.b.Enabled = k > 0 local t = 1 - k * m.k m.b.Transparency = CHUOI(0, 1, 0.12, t, 0.7, t, 1, 1) end end
-- đốm than chỉ chỗ có đồ: sáu cột đốm vàng nhạt bay lên, ZOffset để lộ qua màn tro
local DOM = {} for i = 1, cam_ung and 4 or 6 do local p = TAM(V(3, 1, 3)) DOM[i] = {p = p, e = PHUN(p, {Texture = PX, Color = MAU(255, 214, 140), LightEmission = 1, LightInfluence = 0, Transparency = CHUOI(0, 1, 0.1, 0, 0.7, 0.2, 1, 1), Size = CHUOI(0, 0.34, 1, 0.1), Lifetime = SO(2.5, 4), Speed = SO(2, 4), SpreadAngle = Vector2.new(14, 14), Drag = 0.2, ZOffset = 45, Acceleration = V(0, 1.5, 0)})} end
local function CHODO() local ds = {} local the = CS:GetTagged("Map2_DomThan") if #the > 0 then for _, m in the do if m:IsA("PVInstance") and m:IsDescendantOf(W) then table.insert(ds, m:GetPivot().Position) end end else for i = 1, #RUONG, 3 do table.insert(ds, V(RUONG[i], RUONG[i + 1], RUONG[i + 2])) end end
	for _, t in {"Map2_VongDayLeo", "Map2_ToQuaTreo"} do for _, m in CS:GetTagged(t) do if m:IsDescendantOf(W) and m:GetAttribute("DaDung") ~= true then table.insert(ds, m.WorldPivot.Position) end end end return ds end
-- quạ bay trên lưng rễ lúc gió đổi
local QUA = {} local function LAMQUA() for i = 1, cam_ung and 5 or 11 do local q = {a = i * 2.4, r = 26 + i * 37 % 40, y = 16 + i * 13 % 22, v = 0.34 + i % 4 * 0.06, c = {}} for j = 1, 3 do local s = Instance.new("WedgePart") s.Size, s.Color, s.Material = if j == 1 then V(0.7, 0.6, 2.6) else V(0.12, 3, 1.5), RGB(22, 20, 22), Enum.Material.Slate s.Anchored, s.CanCollide, s.CanTouch, s.CanQuery, s.CastShadow = true, false, false, false, false s.Parent = kho q.c[j] = s end QUA[i] = q end end
local function BAYQUA(tam, t) local p, c = {}, {} for _, q in QUA do local a = q.a + t * q.v local g = CFrame.lookAt(V(tam.X + math.cos(a) * q.r, tam.Y + q.y + math.sin(t * 0.8 + q.a) * 3, tam.Z + math.sin(a) * q.r), V(tam.X + math.cos(a + 0.05) * q.r, tam.Y + q.y, tam.Z + math.sin(a + 0.05) * q.r)) local d = math.sin(t * 9 + q.a) * 0.7
	table.insert(p, q.c[1]) table.insert(c, g) for s = -1, 1, 2 do table.insert(p, q.c[if s < 0 then 2 else 3]) table.insert(c, g * CF(s * 0.3, 0.1, 0) * CFrame.Angles(0, 0, -s * (math.pi / 2 - d)) * CF(0, 1.5, 0)) end end W:BulkMoveTo(p, c, Enum.BulkMoveMode.FireCFrameChanged) end
-- tiếng: Pro Sound Effects có sẵn trên Creator Store, đi chung nhóm "Tieng" (nút âm lượng) của game nếu có
local SS = game:GetService("SoundService") local loa = Instance.new("Folder") loa.Name = "TiengThoiTiet" loa.Parent = SS local function LOA(ten, id, lap, cao) local a = Instance.new("Sound") a.Name, a.SoundId, a.Volume, a.Looped, a.SoundGroup = ten, "rbxassetid://" .. id, 0, lap, SS:FindFirstChild("Tieng") local b = Instance.new("EqualizerSoundEffect") b.HighGain, b.MidGain, b.LowGain = cao, 0, 0 b.Parent = a a.Parent = loa return a, b end
SS.ChildAdded:Connect(function(g) if g.Name == "Tieng" and g:IsA("SoundGroup") then for _, a in loa:GetChildren() do a.SoundGroup = g end end end)
local trit, tmua, sam, lrit, lmua = nil, nil, nil, nil, nil trit, lrit = LOA("RungRit", 9114625552, true, 0) tmua, lmua = LOA("MuaDen", 9112857054, true, -6) sam = LOA("SamXa", 9120021541, false, -30)
local function TO(a, v) a.Volume += (v - a.Volume) * 0.08 if a.Volume > 0.01 and not a.IsPlaying then a:Play() elseif a.Volume <= 0.01 and v == 0 and a.IsPlaying then a:Stop() end end
-- màu mù và chớp khô: chớp nằm trong mây khói, không có tia, sáng ấm lên rồi tắt một lần
local lop = Instance.new("ColorCorrectionEffect") lop.Name = "TroMau" local chop = 0 local may = W.Terrain:FindFirstChildOfClass("Clouds") local mayGoc = may and may.Color
task.spawn(function() local ng = Random.new() while true do task.wait(if W:GetAttribute("TroPha") == "gio" or W:GetAttribute("TroPha") == "mua" then ng:NextNumber(9, 18) else ng:NextNumber(40, 90)) if W:GetAttribute("Chop") == false then continue end task.delay(ng:NextNumber(1.5, 3.5), function() sam.PlaybackSpeed, sam.Volume = ng:NextNumber(0.55, 0.7), 0.4 sam:Play() end) for i = 1, 5 do chop = i / 5 task.wait(0.04) end for i = 14, 0, -1 do chop = i / 14 task.wait(0.05) end end end)
-- lốc tro: cột xoáy ở xa trong vùng than cháy, chỉ để nhìn
local ploc = TAM(V(2, 1, 2)) local loc = PHUN(ploc, {Texture = KHOI, Color = MAU(66, 58, 54), LightInfluence = 1, Transparency = CHUOI(0, 1, 0.1, 0.35, 0.7, 0.6, 1, 1), Size = CHUOI(0, 3, 1, 9), Lifetime = SO(2.2, 2.8), Speed = SO(15, 19), SpreadAngle = Vector2.new(5, 5), Rotation = SO(0, 360), RotSpeed = SO(120, 200)}) local locAt, locTu, locDen = nil, V(0, 0, 0), V(0, 0, 0)
local LI = game:GetService("Lighting") local KIEU = {
	[""] = {tro = 1, than = 0, hoi = 0, mua = 0, gio = 1, mo = 1, sang = 0, mau = RGB(255, 255, 255)},
	lua = {tro = 1.6, than = 16, hoi = 0, mua = 0, gio = 0.8, mo = 1, sang = -0.2, mau = RGB(255, 212, 184), phu = 0.95, may = RGB(88, 50, 38)},
	am = {tro = 0.3, than = 0, hoi = 13, mua = 0.4, gio = 0.6, mo = 0.8, sang = -0.12, mau = RGB(216, 238, 224), phu = 0.92, may = RGB(66, 74, 70)},
	thoang = {tro = 0.8, than = 0, hoi = 0, mua = 0, gio = 3, mo = 0.15, sang = 0.14, mau = RGB(255, 250, 240), phu = 0.5, may = RGB(128, 122, 116)}}
local sangGoc, phuGoc = LI.ExposureCompensation, may and may.Cover or 0 mayGoc = mayGoc or RGB(84, 78, 74) local lopTroi = Instance.new("ColorCorrectionEffect") lopTroi.Name = "TroiKieu" local kt, lan = table.clone(KIEU[""]), 0 kt.phu, kt.may = phuGoc, mayGoc
local function DOIKIEU() local q = KIEU[W:GetAttribute("TroiKieu") or ""] or KIEU[""] local b = if lan == 0 then 1 else 0.06 lan += 1 for t, v in kt do local m = q[t] or (if t == "phu" then phuGoc else mayGoc) kt[t] = if typeof(v) == "Color3" then v:Lerp(m, b) else v + (m - v) * b end
	LI.ExposureCompensation, lopTroi.TintColor, lopTroi.Parent = sangGoc + kt.sang, kt.mau, cam if may then may.Cover = kt.phu end end
local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Exclude local me = game:GetService("Players").LocalPlayer
local function VUNG(p) local x, z = math.clamp((p.X + 1800) // 100, 0, 35), math.clamp((p.Z + 1800) // 100, 0, 35) return LUOI:sub(z * 36 + x + 1, z * 36 + x + 1) end
local tam, bay, giay = cam.CFrame.Position, 0, 0
RS.RenderStepped:Connect(function() cam = W.CurrentCamera local c = cam.CFrame.Position local n = V(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z) local t = c + n * 18 ptro.CFrame, phoi.CFrame, pbien.CFrame, pman.CFrame = CF(t.X, c.Y + 5, t.Z), CF(t.X, c.Y - 6, t.Z), CF(c.X, 21, c.Z), CF(tam)
	for _, q in o do q.p.CFrame = CF(t.X + q.x, c.Y + CAO, t.Z + q.z) end if bay > 0.02 then BAYQUA(V(tam.X, tam.Y + (1 - bay) * 60, tam.Z), giay) end
	if locAt then local k = (os.clock() - locAt) / 22 if k >= 1 then locAt = nil loc.Rate = 0 else local g, a = locTu:Lerp(locDen, k), os.clock() * 11 ploc.CFrame = CF(g.X + math.cos(a) * 3.5, g.Y, g.Z + math.sin(a) * 3.5) loc.Rate = 34 * nhe * math.min(1, k * 8, (1 - k) * 8) end end end)
local wb, wd, wt, mu, man, nho, huong, i, dem, mai, goc, hLoc, cho, coQua = 0, 0, 0, 0, 0, 0, 0, 0, 0, false, nil, os.clock() + 12, {}, false
local function DO(p, len) return W:Raycast(p, V(0, len, 0), rp) ~= nil end
while true do DOIKIEU() local gio0 = W:GetServerTimeNow() giay = gio0 % 100000 local c = cam.CFrame.Position local nv = me.Character and me.Character:FindFirstChild("HumanoidRootPart") local d = nv and nv.Position or c tam = d dem += 1 rp.FilterDescendantsInstances = {kho, me.Character, W:FindFirstChild("Map2") and W.Map2:FindFirstChild("Rung")} -- tán cây không tính là mái
	-- pha của sự kiện
	local T0, tu = W:GetAttribute("GioDoi"), W:GetAttribute("GioDoiTu") if type(T0) ~= "number" then T0 = nil if type(tu) == "number" and tu > 0 then goc = goc or gio0 + 15 if gio0 >= goc then T0 = goc + (gio0 - goc) // (tu + 205) * (tu + 205) end end end
	local u = T0 and gio0 - T0 or -1 if u < 0 or u > 205 then u = -1 end local bao, gio, mua, quang = 0, 0, 0, 0 if u >= 0 then bao, gio, mua, quang = EM(0, 4, u) * (1 - EM(9, 12, u)), EM(9, 14, u) * (1 - EM(53, 62, u)), EM(53, 60, u) * (1 - EM(86, 97, u)), EM(70, 97, u) * (1 - EM(185, 205, u)) end
	local pha = if u < 0 or u > 185 then "" elseif u < 10 then "bao" elseif u < 55 then "gio" elseif u < 95 then "mua" else "quang" if W:GetAttribute("TroPha") ~= pha then W:SetAttribute("TroPha", pha) end
	-- vùng, chuyển dần
	local vg = VUNG(d) wb += ((if vg == "b" then 1 else 0) - wb) * 0.05 wd += ((if vg == "d" then 1 else 0) - wd) * 0.05 wt += ((if vg == "t" then 1 else 0) - wt) * 0.05
	local thap = math.clamp((32 - d.Y) / 16, 0, 1) if dem % 3 == 1 then mai = DO(d, 60) end nho += ((if mai then 1 else 0) - nho) * 0.12
	local dap = 1 if dem % 10 == 1 then cho.dap = 1 for _, m in CS:GetTagged("Map2_MatThan") do if m:GetAttribute("DaDap") and (m:GetPivot().Position - d).Magnitude < 900 then cho.dap = 0.35 end end end dap = cho.dap or 1
	local n = (W:GetAttribute("Tro") or 0.7 + 0.3 * math.sin(giay / 29)) * dap * (1 - 0.9 * quang) * kt.tro local k = mai and 0 or nhe * n local tn = 0.35 + 0.65 * thap
	-- tro, đốm than, hơi, giọt
	tro.Rate = (34 * (1 - 0.65 * wd - 0.7 * wt) + 16 * wb) * k * tn * (1 - 0.7 * bao) + (if mai then 0 else 70 * gio * thap * nhe * dap) tro2.Rate = (20 * (1 - 0.8 * wb - 0.6 * wd) + 16 * wt) * k * tn * (1 - 0.7 * bao) + (if mai then 0 else 45 * gio * thap * nhe * dap)
	if dem % 10 == 1 then tro.Color = ColorSequence.new(RGB(142, 134, 126):Lerp(RGB(196, 192, 188), wb)) hoi.Color = ColorSequence.new(RGB(132, 124, 116):Lerp(RGB(126, 136, 122), wd)) end
	than.Rate = if mai then 0 elseif d.Y < -12 then 9 * nhe else (5 * wt + kt.than * thap) * nhe * (1 - mua) * (1 - 0.7 * quang) hoi.Rate = if mai then 0 else ((8 + 7 * wd) * math.max(n, 0.5 * wd * (1 - quang)) + kt.hoi * (1 - quang)) * nhe * thap bien.Rate = if mai then 0 else 13 * nhe * gio * dap * (1 - thap)
	i = i % 9 + 1 local q = o[i] q.ho = not mai and not DO(q.p.Position - V(0, CAO, 0), 90) local muaT = math.max(mua, kt.mua * (1 - bao) * (1 - gio) * (1 - quang)) for _, r in o do local h = r.ho and not mai r.den.Rate = h and 130 * nhe * muaT or 0 r.giot.Rate = h and 5 * nhe * wd * thap * (1 - mua) or 0 if mai and muaT > 0 then r.den:Clear() end end
	-- màn tro và màu
	local bat = W:GetAttribute("TroMu") ~= false man += ((if bat and not mai then gio * thap * dap else 0) - man) * 0.12 DATMAN(man) mu += ((if bat then thap * math.max(math.min(n, 1) * math.min(kt.mo, 1), gio * dap) else 0) - mu) * 0.08
	local toi = 0.05 * mua * (1 - nho) lop.Parent = cam lop.Contrast, lop.Saturation, lop.Brightness = -0.12 * mu + 0.01 * quang, -0.1 * mu + 0.12 * quang, 0.012 * mu - toi + 0.045 * quang + 0.03 * chop * (1 - nho) lop.TintColor = Color3.new(1, 1, 1):Lerp(RGB(232, 220, 206), mu):Lerp(RGB(214, 218, 224), 0.6 * mua):Lerp(RGB(255, 226, 196), 0.5 * chop * (1 - nho)) if may then may.Color = kt.may:Lerp(RGB(46, 42, 42), 0.7 * math.max(gio, mua)):Lerp(RGB(214, 134, 80), 0.7 * chop) end
	-- gió: thường thổi về đông, vùng bắc mạnh hơn; báo thì nín, tới sự kiện thì quay ngược và mạnh gấp ba
	huong = EM(8, 13, u) * (1 - EM(185, 205, u)) if u < 0 then huong = 0 end local g = math.pi * huong + 0.46 local s = (5 + 3 * math.sin(giay / 11) + 2 * math.sin(giay / 4.3)) * (1 + 0.5 * wb) * kt.gio * (1 - 0.9 * bao) + 22 * gio + 6 * mua W.GlobalWind = V(math.cos(g) * s, 0, math.sin(g) * s)
	-- tiếng
	TO(trit, (0.5 * bao + 0.75 * gio) * (1 - 0.55 * nho)) TO(tmua, 1.5 * muaT * (1 - 0.5 * nho)) lrit.HighGain, lmua.HighGain = -20 * nho, -6 - 18 * nho
	-- đốm than chỉ chỗ có đồ
	if dem % 10 == 2 then if gio > 0.05 and thap > 0.3 then local l = {} for _, p in CHODO() do local x = (p - d).Magnitude if x < 170 then table.insert(l, {x, p}) end end table.sort(l, function(a, b) return a[1] < b[1] end) for j, m in DOM do local x = l[j] if x then m.p.CFrame = CF(x[2] + V(0, 1, 0)) end m.e.Rate = x and 9 * gio or 0 end else for _, m in DOM do m.e.Rate = 0 end end end
	-- quạ
	bay += ((if gio > 0.3 and d.Y > 36 and not mai then 1 else 0) - bay) * 0.05 if bay > 0.02 and not coQua then coQua = true LAMQUA() elseif bay <= 0.02 and coQua then coQua = false for _, x in QUA do for _, s in x.c do s:Destroy() end end table.clear(QUA) end
	-- lốc tro
	if os.clock() > hLoc then hLoc = os.clock() + math.random(45, 90) if not locAt and vg == "t" and u < 0 and d.Y > -12 then local a = math.atan2(cam.CFrame.LookVector.Z, cam.CFrame.LookVector.X) + math.random() - 0.5 local p = d + V(math.cos(a), 0, math.sin(a)) * math.random(110, 160) local h = W:Raycast(V(p.X, 140, p.Z), V(0, -240, 0), rp) if h and VUNG(p) == "t" then locTu = h.Position - V(0, 1, 0) locDen = locTu + V(-math.sin(a), 0, math.cos(a)) * 50 locAt = os.clock() end end end
	task.wait(0.1) end
]==]
local g, r = {}, {} for z = 0, 35 do for x = 0, 35 do table.insert(g, ({bac = "b", dong = "d", tay = "t"})[MIEN(x * 100 - 1750, z * 100 - 1750)]) end end for _, m in MOC do if m.loai == "Ruong" then for _, v in {m.x, m.cao or m.y, m.z} do table.insert(r, tostring(math.round(v))) end end end
NGUON = NGUON:gsub("@LUOI@", (table.concat(g))):gsub("@RUONG@", (table.concat(r, ",")))
local sp = game:GetService("StarterPlayer").StarterPlayerScripts local cu = sp:FindFirstChild("ThoiTiet") if cu then cu:Destroy() end
local s = Instance.new("LocalScript") s.Name, s.Source, s.Parent = "ThoiTiet", NGUON, sp print("thời tiết xong", #NGUON, "ô vùng", #g, "chỗ rương", #r / 3)
