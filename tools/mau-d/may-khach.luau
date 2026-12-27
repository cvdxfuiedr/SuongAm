-- Chỉ để đi thử mẫu C: Shift chạy nhanh, phím 1-7 hoặc bấm nút để tới từng chỗ, góc trái hiện số khung hình
local Players, UIS, RS = game:GetService("Players"), game:GetService("UserInputService"), game:GetService("RunService")
local me, V = Players.LocalPlayer, Vector3.new
local KHU = {
	{ "Đầu đường", V(0, 5, -100), V(0, 12, 0) }, { "Sân đấu boss", V(0, 5, -18), V(14, 8, 18) },
	{ "Cổng lớn", V(0, 12, 46), V(0, 14, 100) }, { "Trong sảnh", V(0, 11, 74), V(0, 12, 110) },
	{ "Tượng nữ hoàng", V(-10, 5, -56), V(-22, 12, -38) }, { "Nhà hoang", V(-28, 6, -26), V(-48, 12, -10) },
	{ "Bàn vật phẩm", V(78, 5, -92), V(78, 6, -70) },
}
me.CameraMaxZoomDistance = 40
local function toi(i)
	local c, k = me.Character, KHU[i]
	if not (c and c.PrimaryPart and k) then return end
	local dat = workspace:Raycast(k[2] + V(0, 6, 0), V(0, -40, 0))
	local p = V(k[2].X, (dat and dat.Position.Y or k[2].Y - 3) + 3.2, k[2].Z)
	c:PivotTo(CFrame.lookAt(p, V(k[3].X, p.Y, k[3].Z)))
	c.PrimaryPart.AssemblyLinearVelocity = Vector3.zero
	local h = (V(k[3].X, p.Y, k[3].Z) - p).Unit
	workspace.CurrentCamera.CFrame = CFrame.lookAt(p - h * 13 + V(0, 4, 0), p + V(0, 2, 0))
end
local gui = Instance.new("ScreenGui") gui.Name, gui.ResetOnSpawn = "ChayThu", false
local khung = Instance.new("Frame") khung.Size, khung.Position, khung.BackgroundTransparency, khung.Parent = UDim2.fromOffset(170, 0), UDim2.fromOffset(12, 60), 1, gui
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
