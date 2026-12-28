-- SINH TỰ ĐỘNG bởi tach-nguoi.mjs. Đồ để đi thử map, không phải code của game
local NGUON_CHU, NGUON_KHACH = [==[-- Chỉ để đi thử: mặc bộ giáp hiệp sĩ mẫu C lên nhân vật R15
local Players, kho = game:GetService("Players"), game:GetService("ReplicatedStorage"):WaitForChild("GiapThu")
local CHA = { LowerTorso = { "HumanoidRootPart", "Root" }, UpperTorso = { "LowerTorso", "Waist" }, Head = { "UpperTorso", "Neck" } }
for _, b in { "Left", "Right" } do
	CHA[b .. "UpperArm"], CHA[b .. "LowerArm"], CHA[b .. "Hand"] = { "UpperTorso", b .. "Shoulder" }, { b .. "UpperArm", b .. "Elbow" }, { b .. "LowerArm", b .. "Wrist" }
	CHA[b .. "UpperLeg"], CHA[b .. "LowerLeg"], CHA[b .. "Foot"] = { "LowerTorso", b .. "Hip" }, { b .. "UpperLeg", b .. "Knee" }, { b .. "LowerLeg", b .. "Ankle" }
end
local function mac(char)
	local hum = char:WaitForChild("Humanoid") for t in CHA do char:WaitForChild(t) end char:WaitForChild("HumanoidRootPart")
	local nghi = { HumanoidRootPart = CFrame.new() } -- tư thế đứng thẳng của từng bộ phận so với gốc
	local function tu(t) if nghi[t] then return nghi[t] end local c = CHA[t] local r = c[2] .. "RigAttachment" nghi[t] = tu(c[1]) * char[c[1]]:WaitForChild(r).CFrame * char[t]:WaitForChild(r).CFrame:Inverse() return nghi[t] end
	local day = tu("LeftFoot").Position.Y - char.LeftFoot.Size.Y / 2
	for t in CHA do char[t].Transparency = 1 end
	for _, d in char.Head:GetChildren() do if d:IsA("Decal") then d:Destroy() end end
	local m = Instance.new("Model") m.Name = "Giap"
	for _, x in kho:GetChildren() do local p = x:Clone() local t = p:GetAttribute("Khop") local b = char[t]
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, false, true
		local cf = tu(t):Inverse() * CFrame.new(0, day, 0) * p:GetAttribute("Cho") p.CFrame = b.CFrame * cf
		local w = Instance.new("Weld") w.Part0, w.Part1, w.C0, w.Parent = b, p, cf, p p.Parent = m end
	m.Parent = char
end
local function vao(p)
	local function tai() local d = Instance.new("HumanoidDescription") d.WidthScale, d.DepthScale, d.HeadScale = 0.75, 0.75, 0.95 p:LoadCharacterWithHumanoidDescription(d) end
	p.CharacterAdded:Connect(function(c) mac(c) c:WaitForChild("Humanoid").Died:Once(function() task.wait(2) if p.Parent then tai() end end) end) tai()
end
Players.PlayerAdded:Connect(vao) for _, p in Players:GetPlayers() do task.spawn(vao, p) end
]==], [==[-- Chỉ để đi thử Map 1: Shift chạy nhanh, phím 1-7 hoặc bấm nút để tới từng chỗ, góc trái hiện số khung hình
local Players, UIS, RS = game:GetService("Players"), game:GetService("UserInputService"), game:GetService("RunService")
local me, V = Players.LocalPlayer, Vector3.new
local KHU = {
	{ "Đường lên thành", V(18, 40, 880), V(0, 20, 572) }, { "Trước cổng", V(0, 40, 680), V(0, 30, 572) },
	{ "Phố trong cổng", V(0, 14, 500), V(0, 30, 0) }, { "Lối vào sân boss", V(500, 40, 875), V(637, 10, 867) },
	{ "Trước mặt boss", V(600, 14, 867), V(637, 10, 867) }, { "Quảng trường", V(0, 9, 410), V(0, 30, 0) }, { "Trước tháp chuông", V(0, 46, 150), V(0, 60, 0) },
	{ "Trong lòng tháp", V(-20, 46, -20), V(-29, 60, -60) }, { "Sân nóc tháp", V(16, 203, -20), V(-30, 203, -40) }, { "Gian thờ", V(0, 45, -170), V(0, 50, -60) }, { "Xác tháp đổ", V(-338, 9, 70), V(-250, 9, 15) },
	{ "Phố đông", V(420, 9, 20), V(388, 9, -173) }, { "Sân tập", V(300, 9, -225), V(345, 9, -275) }, { "Nghĩa địa", V(-290, 9, -268), V(-355, 16, -313) },
	{ "Cổng phụ tây bắc", V(-409, 9, -357), V(-433, 16, -381) }, { "Tường vỡ phía đông", V(480, 9, -17), V(560, 16, -17) },
	{ "Sân boss 1", V(-1236, 9, -1178), V(-1264, 12, -1264) }, { "Sân boss 2", V(1270, 9, -1178), V(1294, 12, -1264) }, { "Sân boss 3", V(1202, 9, 1261), V(1264, 12, 1323) },
	{ "Sân boss 4", V(-1201, 9, 83), V(-1289, 12, 86) }, { "Sân boss 5", V(164, 9, -1440), V(88, 12, -1484) },
	{ "Đồi Tro, đầu map", V(-176, 80, 1640), V(0, 60, 0) }, { "Làng Cháy", V(-900, 12, 1430), V(-970, 14, 1485) }, { "Đồn Canh", V(1014, 12, -1400), V(1014, 30, -1520) }, { "Mỏ Đá", V(905, 8, -470), V(930, -20, -640) },
	{ "Gò Giá Treo Cổ", V(-905, 40, -90), V(-905, 30, -150) }, { "Trại Vây Thành", V(-720, 12, 770), V(-800, 12, 760) }, { "Cầu Dẫn Nước", V(-160, 12, -940), V(-250, 20, -960) }, { "Cầu Thu Phí", V(715, 12, 1305), V(835, 14, 1287) },
	{ "Vườn Quả Chết", V(905, 12, 170), V(928, 8, 328) }, { "Cối Xay Đông", V(1330, 12, 976), V(1420, 40, 976) }, { "Vòng Đá Cổ", V(-1230, 12, -530), V(-1165, 8, -560) }, { "Nhà Nguyện Nam", V(1000, 12, 1440), V(1010, 14, 1535) },
}
me.CameraMaxZoomDistance = 40
local function toi(i)
	local c, k = me.Character, KHU[i]
	if k then pcall(function() me:RequestStreamAroundAsync(k[2], 5) end) end
	if not (c and c.PrimaryPart and k) then return end
	local dat = workspace:Raycast(k[2] + V(0, 6, 0), V(0, -200, 0))
	local p = V(k[2].X, (dat and dat.Position.Y or k[2].Y - 3) + 3.2, k[2].Z)
	c:PivotTo(CFrame.lookAt(p, V(k[3].X, p.Y, k[3].Z)))
	c.PrimaryPart.AssemblyLinearVelocity = Vector3.zero
	local h = (V(k[3].X, p.Y, k[3].Z) - p).Unit
	workspace.CurrentCamera.CFrame = CFrame.lookAt(p - h * 13 + V(0, 4, 0), p + V(0, 2, 0))
end
local gui = Instance.new("ScreenGui") gui.Name, gui.ResetOnSpawn = "ChayThu", false
local khung = Instance.new("ScrollingFrame") khung.AutomaticCanvasSize, khung.CanvasSize, khung.ScrollBarThickness, khung.BorderSizePixel = Enum.AutomaticSize.Y, UDim2.new(), 5, 0 khung.Size, khung.Position, khung.BackgroundTransparency, khung.Parent = UDim2.new(0, 180, 1, -80), UDim2.fromOffset(12, 60), 1, gui
local xep = Instance.new("UIListLayout") xep.Padding, xep.Parent = UDim.new(0, 4), khung
local function nut(chu, lam)
	local b = Instance.new("TextButton") b.Size, b.Text, b.TextSize, b.Font = UDim2.fromOffset(170, 30), chu, 15, Enum.Font.GothamMedium
	b.TextColor3, b.BackgroundColor3, b.BackgroundTransparency, b.BorderSizePixel, b.TextXAlignment = Color3.fromRGB(236, 224, 200), Color3.fromRGB(24, 21, 18), 0.35, 0, Enum.TextXAlignment.Left
	local d = Instance.new("UIPadding") d.PaddingLeft, d.Parent = UDim.new(0, 8), b
	b.Parent = khung if lam then b.Activated:Connect(lam) end return b
end
local dong = nut("...") for i, k in KHU do nut(i .. "   " .. k[1], function() toi(i) end) end
local giu, khoa = false, false
local chay chay = nut("Shift   Chạy nhanh", function() khoa = not khoa chay.Text = khoa and "Shift   Đang chạy nhanh" or "Shift   Chạy nhanh" end)
gui.Parent = me:WaitForChild("PlayerGui")
local PHIM = { "One", "Two", "Three", "Four", "Five", "Six", "Seven" }
UIS.InputBegan:Connect(function(i, da) if da then return end if i.KeyCode == Enum.KeyCode.LeftShift then giu = true end local n = table.find(PHIM, i.KeyCode.Name) if n then toi(n) end end)
UIS.InputEnded:Connect(function(i) if i.KeyCode == Enum.KeyCode.LeftShift then giu = false end end)
local dem, luc = 0, os.clock()
RS.RenderStepped:Connect(function()
	dem += 1
	local h = me.Character and me.Character:FindFirstChildOfClass("Humanoid") if h then h.WalkSpeed = (giu or khoa) and 40 or 28 end
	if os.clock() - luc >= 1 then dong.Text = "Khung hình: " .. math.floor(dem / (os.clock() - luc) + 0.5) dem, luc = 0, os.clock() end
end)
]==]
for _, x in {{"ChuThu", "Script", game:GetService("ServerScriptService"), NGUON_CHU}, {"KhachThu", "LocalScript", game:GetService("StarterPlayer").StarterPlayerScripts, NGUON_KHACH}} do local c = x[3]:FindFirstChild(x[1]) if c then c:Destroy() end local i = Instance.new(x[2]) i.Name, i.Source, i.Parent = x[1], x[4], x[3] end
game:GetService("Players").CharacterAutoLoads = false local sp = game:GetService("StarterPlayer") sp.CharacterWalkSpeed = 28 sp.EnableMouseLockOption = false pcall(function() sp.GameSettingsAvatar = Enum.GameAvatarType.R15 end)
local g = MOI("DiemVao") local d = P0(g, V(6, 1, 6), CF(18, H(18, 880) + 1, 880), S.nga, M.Slate, {lop = "SpawnLocation", trong = 1, va = false, bong = false}) d.Duration = 0 print("chơi thử xong")
