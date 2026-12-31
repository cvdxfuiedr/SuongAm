-- Tiếng nền Map 3, script TiengMap trên máy từng người: gió, sóng vỗ khi gần nước, ếch ở bờ đầm, nước nhỏ giọt dưới mái và trong hầm, gỗ rền, nước ào khi đang dâng hoặc rút.
-- Tiếng của Pro Sound Effects có sẵn trên Creator Store, đi chung nhóm âm lượng "Tieng" của game như Map 1, Map 2. Tắt: workspace:SetAttribute("TiengMap", false)
local NGUON = [==[
local W, SS, V = workspace, game:GetService("SoundService"), Vector3.new local mat = W:WaitForChild("Map3"):WaitForChild("Nuoc"):WaitForChild("MatNuoc1")
local loa = Instance.new("Folder") loa.Name = "TiengMap" loa.Parent = SS local kho = Instance.new("Folder") kho.Name = "TiengMap" kho.Parent = W local DS = {}
local function LOA(ten, id, lap, cha) local a = Instance.new("Sound") a.Name, a.SoundId, a.Volume, a.Looped, a.SoundGroup = ten, "rbxassetid://" .. id, 0, lap, SS:FindFirstChild("Tieng") a.Parent = cha or loa table.insert(DS, a) return a end
SS.ChildAdded:Connect(function(g) if g.Name == "Tieng" and g:IsA("SoundGroup") then for _, a in DS do a.SoundGroup = g end end end)
local gio, song, ech, ao = LOA("Gio", 9113286969, true), LOA("Song", 9120572579, true), LOA("Ech", 9125615469, true), LOA("NuocAo", 9118187543, true) for _, a in {gio, song, ech, ao} do a:Play() end
local loc = Instance.new("EqualizerSoundEffect") loc.HighGain, loc.MidGain, loc.LowGain = 0, 0, 0 loc.Parent = gio
local GIOT, GO = {9126190654, 9126190492, 9126190343, 9126190246}, {9126282474, 9126239755, 9126238879}
-- tiếng lẻ ở một hướng quanh người
local function LE(ds, to, gan, xa, cao) local c = W.CurrentCamera.CFrame.Position local p = Instance.new("Part") p.Size, p.Transparency, p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = V(1, 1, 1), 1, true, false, false, false, false local g, x = math.random() * 6.28, math.random(gan, xa) p.Position = c + V(math.cos(g) * x, cao, math.sin(g) * x) p.Parent = kho
	local a = LOA("Le", ds[math.random(#ds)], false, p) a.RollOffMode, a.RollOffMinDistance, a.RollOffMaxDistance, a.Volume, a.PlaybackSpeed = Enum.RollOffMode.InverseTapered, gan, xa * 4, to, 0.85 + math.random() * 0.25 a:Play() task.delay(14, function() local i = table.find(DS, a) if i then table.remove(DS, i) end p:Destroy() end) end
local ter = RaycastParams.new() ter.FilterType = Enum.RaycastFilterType.Include ter.FilterDescendantsInstances = {W.Terrain} local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Exclude local me = game:GetService("Players").LocalPlayer
local gan, nho, hGiot, hGo, j, thay = 0, 0, 0, os.clock() + 20, 0, table.create(8, 0)
while true do local c, t = W.CurrentCamera.CFrame.Position, os.clock() local y = mat.Position.Y + 0.5 local bat = if W:GetAttribute("TiengMap") == false then 0 else 1 rp.FilterDescendantsInstances = {me.Character, kho, W:FindFirstChild("ThoiTiet")}
	-- gần nước cỡ nào: dò tám hướng, mỗi nhịp một hướng, ở 16 và 45 stud
	j += 1 if j > 8 then j = 1 end local g = j * math.pi / 4 local v = 0 for _, r in {45, 16} do local h = W:Raycast(V(c.X + math.cos(g) * r, y + 60, c.Z + math.sin(g) * r), V(0, -130, 0), ter) if h and h.Position.Y < y - 1.5 then v = if r == 16 then 1 else 0.55 end end thay[j] = v local s = 0 for _, x in thay do s += x end
	gan += (math.clamp(s / 3, 0, 1) * math.clamp(1 - (c.Y - y - 12) / 60, 0, 1) - gan) * 0.1 nho += ((if W:Raycast(c, V(0, 40, 0), rp) then 1 else 0) - nho) * 0.12 local cao = math.clamp((c.Y - 15) / 70, 0, 1)
	local chay = math.clamp(math.abs(W:GetAttribute("NuocChay") or 0) / 1.6, 0, 1) loc.HighGain, loc.MidGain = -24 * nho, -8 * nho
	local function DEN(a, to) a.Volume += (to * bat - a.Volume) * 0.12 end DEN(gio, (0.16 + 0.26 * cao + 0.04 * math.sin(t / 8)) * (1 - 0.6 * nho)) DEN(song, 0.42 * gan * (1 - 0.6 * nho)) DEN(ech, 0.16 * math.min(1, gan * 1.5 + 0.15) * (1 - 0.7 * nho) * (1 - chay) * (1 - cao)) DEN(ao, 0.75 * chay * (1 - 0.35 * nho) * (1 - 0.5 * cao))
	if t > hGiot then hGiot = t + math.random(6, 14) if nho > 0.6 and bat == 1 then LE(GIOT, 0.4, 8, 24, 3) end end if t > hGo then hGo = t + math.random(25, 55) if gan > 0.3 and nho < 0.5 and bat == 1 then LE(GO, 0.35, 35, 70, 6) end end
	task.wait(0.1) end
]==]
local sp = game:GetService("StarterPlayer").StarterPlayerScripts local cu = sp:FindFirstChild("TiengMap") if cu then cu:Destroy() end
local s = Instance.new("LocalScript") s.Name, s.Source, s.Parent = "TiengMap", NGUON, sp print("tiếng xong", #NGUON)
