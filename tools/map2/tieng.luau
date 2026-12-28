-- Tiếng nền Map 2: gió, lửa cháy, gỗ rền, quạ kêu. LocalScript TiengMap trong StarterPlayerScripts, chạy riêng trên máy từng người.
-- Tiếng của Pro Sound Effects có sẵn trên Creator Store. Dùng Sound để đi chung nhóm âm lượng "Tieng" của game, giống Map 1.
-- Tắt: workspace:SetAttribute("TiengMap", false)
local NGUON = [==[
local W, SS, V = workspace, game:GetService("SoundService"), Vector3.new local cam = W.CurrentCamera
local GIO, LUA, GO, QUA = 9113286969, 9112780462, {9126282474, 9126239755, 9126238879}, {9118066001, 9118066014, 9118067220}
local loa = Instance.new("Folder") loa.Name = "TiengMap" loa.Parent = SS local kho = Instance.new("Folder") kho.Name = "TiengMap" kho.Parent = W
local DS = {} local function LOA(ten, id, cha) local a = Instance.new("Sound") a.Name, a.SoundId, a.Volume, a.SoundGroup = ten, "rbxassetid://" .. id, 0, SS:FindFirstChild("Tieng") a.Parent = cha table.insert(DS, a) return a end
SS.ChildAdded:Connect(function(g) if g.Name == "Tieng" and g:IsA("SoundGroup") then for _, a in DS do a.SoundGroup = g end end end)
local function CHO() local p = Instance.new("Part") p.Size, p.Transparency, p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = V(1, 1, 1), 1, true, false, false, false, false p.Parent = kho return p end
local gio = LOA("Gio", GIO, loa) gio.Looped = true local loc = Instance.new("EqualizerSoundEffect") loc.HighGain, loc.MidGain, loc.LowGain = 0, 0, 0 loc.Parent = gio gio:Play()
-- lửa: ba cái loa dời tới ba đống lửa gần nhất. Lửa là đèn màu cam sát đất, hoặc cam đậm (lò, bễ); đèn lồng treo cao thì không kêu
local LO = {} for i = 1, 3 do local p = CHO() local a = LOA("Lua" .. i, LUA, p) a.Looped, a.RollOffMode, a.RollOffMinDistance, a.RollOffMaxDistance = true, Enum.RollOffMode.InverseTapered, 7, 70 a.TimePosition = i * 9 a:Play() LO[i] = {p = p, a = a} end
local LUADEN = {} local function LA(d) if d:IsA("PointLight") and d.Color.R > 0.85 and d.Color.B < 0.5 and d.Parent and d.Parent:IsA("BasePart") then LUADEN[d] = d.Parent.Position end end
local M = W:WaitForChild("Map2") M.DescendantAdded:Connect(LA) M.DescendantRemoving:Connect(function(d) LUADEN[d] = nil end) for _, d in M:GetDescendants() do LA(d) end
-- tiếng lẻ: kêu ở một hướng bất kỳ quanh người
local function LE(ds, to, cao) local p = CHO() local g, x = math.random() * 6.28, math.random(45, 90) p.Position = cam.CFrame.Position + V(math.cos(g) * x, cao, math.sin(g) * x) local a = LOA("Le", ds[math.random(#ds)], p) a.RollOffMode, a.RollOffMinDistance, a.RollOffMaxDistance, a.Volume, a.PlaybackSpeed = Enum.RollOffMode.InverseTapered, 30, 260, to, 0.8 + math.random() * 0.25 a:Play()
	task.delay(12, function() local i = table.find(DS, a) if i then table.remove(DS, i) end p:Destroy() end) end
local me = game:GetService("Players").LocalPlayer local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Exclude
local hGo, hQua, nho, dem = os.clock() + 15, os.clock() + 8, 0, 0
while true do cam = W.CurrentCamera local c, t = cam.CFrame.Position, os.clock() local bat = W:GetAttribute("TiengMap") ~= false rp.FilterDescendantsInstances = {me.Character, W:FindFirstChild("ThoiTiet"), kho}
	local mai = W:Raycast(c, V(0, 60, 0), rp) ~= nil local cao = math.clamp((c.Y - 10) / 80, 0, 1)
	nho += ((if mai then 1 else 0) - nho) * 0.15 loc.HighGain, loc.MidGain = -26 * nho, -9 * nho
	gio.Volume = if bat then (0.22 + 0.3 * cao + 0.06 * math.sin(t / 7)) * (1 - 0.6 * nho) else 0
	dem += 1 if dem % 5 == 1 then local g = {} for d, p in LUADEN do local x = (p - c).Magnitude if x < 75 and (d.Color.B < 0.3 or W:Raycast(p, V(0, -5.5, 0), rp)) then table.insert(g, {x, p}) end end table.sort(g, function(a, b) return a[1] < b[1] end)
		for i, l in LO do local n = g[i] if n then l.p.Position = n[2] end l.a.Volume = if bat and n then 0.5 else 0 end end
	if t > hGo then hGo = t + math.random(25, 60) if bat and cao < 0.6 and not mai then LE(GO, 0.45, 30) end end
	if t > hQua then hQua = t + math.random(14, 40) if bat and not mai then for i = 1, math.random(1, 3) do LE(QUA, 0.4, 45) task.wait(0.25 + math.random() * 0.4) end end end
	task.wait(0.1) end
]==]
local sp = game:GetService("StarterPlayer").StarterPlayerScripts local cu = sp:FindFirstChild("TiengMap") if cu then cu:Destroy() end
local s = Instance.new("LocalScript") s.Name, s.Source, s.Parent = "TiengMap", NGUON, sp print("tiếng xong", #NGUON)
