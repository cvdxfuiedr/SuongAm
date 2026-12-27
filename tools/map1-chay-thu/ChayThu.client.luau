-- Chỉ dùng trong XemMap1.rbxlx: Shift chạy nhanh, phím 1-0 hoặc bấm nút để tới từng khu, N đổi ngày/đêm, M bật/tắt mưa, góc trái trên hiện số khung hình mỗi giây.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local me = Players.LocalPlayer
local THUONG, NHANH = 28, 40 -- bằng tốc độ chạy thường và chạy nhanh trong game (CombatConfig)
local V = Vector3.new
local KHU = { -- tên, chỗ đứng, nhìn về
	{ "Cổng thành", V(10, 5, 640), V(0, 20, 480) },
	{ "Cầu thang lớn", V(0, 5, 300), V(0, 40, 100) },
	{ "Sân tháp", V(0, 44, 150), V(0, 60, 0) },
	{ "Thánh đường", V(0, 44, -88), V(0, 46, -140) },
	{ "Đỉnh tháp", V(9, 201, -40), V(0, 205, 0) },
	{ "Sân duyệt binh", V(283, 6, -225), V(247, 14, -271) },
	{ "Nghĩa địa", V(-250, 5, -215), V(-296, 12, -262) },
	{ "Làng cháy", V(-625, 6, 985), V(-662, 8, 1010) },
	{ "Đồn canh", V(690, 6, -950), V(690, 20, -1040) },
	{ "Sân boss", V(-860, 6, -780), V(-860, 8, -860) },
}
local khuKhac = workspace:GetAttribute("Khu") -- map khác Map 1: tools/mo-map1.mjs ghi danh sách khu vào đây
if khuKhac then
	table.clear(KHU)
	for _, k in game:GetService("HttpService"):JSONDecode(khuKhac) do
		table.insert(KHU, { k[1], V(table.unpack(k[2])), V(table.unpack(k[3])) })
	end
end
local PHIM = { "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", "Zero" }
me.CameraMaxZoomDistance = 60

local function toi(i: number)
	local char = me.Character
	if char and char.PrimaryPart then
		local k = KHU[i]
		local dich = CFrame.lookAt(k[2], V(k[3].X, k[2].Y, k[3].Z))
		char.PrimaryPart.Anchored = true -- chờ nơi đến tải xong mới thả, không thì rơi xuyên đất
		pcall(function()
			me:RequestStreamAroundAsync(k[2], 5)
		end)
		char:PivotTo(dich)
		char.PrimaryPart.Anchored = false
		char.PrimaryPart.AssemblyLinearVelocity = Vector3.zero
		local cam = workspace.CurrentCamera
		cam.CFrame = CFrame.lookAt(k[2] - dich.LookVector * 14 + V(0, 6, 0), k[2] + V(0, 2, 0))
	end
end

-- vỏ mô hình tháp, nhà nguyện có cánh cửa đóng và màng sáng ManCua che nó: camera vào trong thì ẩn đi, bên trong đã có tường riêng (game thật cũng cần đoạn này)
local vo: { [any]: boolean } = {}
local map = workspace:WaitForChild("Map1")
local function xetVo(x: Instance)
	if x:IsA("BasePart") and (x.Name:find("^ManCua%d") or x.Name:find("_thapchuong$") or x.Name:find("_nhanguyen$") and math.abs(x.Position.X) < 5 and math.abs(x.Position.Z) < 200) then
		vo[x] = true
	end
end
map.DescendantAdded:Connect(xetVo) -- map tải theo vùng: vật tới sau vẫn phải xét
map.DescendantRemoving:Connect(function(x)
	vo[x] = nil
end)
for _, x in map:GetDescendants() do
	xetVo(x)
end
local function anVo()
	local c = workspace.CurrentCamera.CFrame.Position
	local trong = math.abs(c.X) < 22 and c.Y > 38 and c.Y < 100 and c.Z > -156 and c.Z < 14
	for x in vo do
		x.LocalTransparencyModifier = trong and 1 or 0
	end
end

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn = "ChayThu", false
local function chu(cls: string, text: string, size: UDim2, cha: Instance): any
	local b = Instance.new(cls) :: any
	b.Size, b.Text, b.TextSize, b.Font = size, text, 15, Enum.Font.GothamMedium
	b.TextColor3, b.BackgroundColor3, b.BackgroundTransparency, b.BorderSizePixel = Color3.fromRGB(232, 222, 204), Color3.fromRGB(20, 18, 18), 0.35, 0
	b.TextXAlignment = Enum.TextXAlignment.Left
	local p = Instance.new("UIPadding")
	p.PaddingLeft, p.Parent = UDim.new(0, 8), b
	local g = Instance.new("UICorner")
	g.CornerRadius, g.Parent = UDim.new(0, 4), b
	b.Parent = cha
	return b
end
local khung = Instance.new("Frame")
khung.Size, khung.Position, khung.BackgroundTransparency, khung.Parent = UDim2.fromOffset(180, 0), UDim2.fromOffset(12, 60), 1, gui
local xep = Instance.new("UIListLayout")
xep.Padding, xep.Parent = UDim.new(0, 4), khung
local dong = chu("TextButton", "", UDim2.fromOffset(180, 30), khung)
local ds = Instance.new("Frame")
ds.Size, ds.AutomaticSize, ds.BackgroundTransparency, ds.Parent = UDim2.fromOffset(180, 0), Enum.AutomaticSize.Y, 1, khung
xep:Clone().Parent = ds
for i, k in KHU do
	chu("TextButton", (i % 10) .. "   " .. k[1], UDim2.fromOffset(180, 28), ds).Activated:Connect(function()
		toi(i)
	end)
end
local nhanh, khoa = false, false
local chay = chu("TextButton", "Chạy nhanh: Shift", UDim2.fromOffset(180, 30), ds)
chay.Activated:Connect(function()
	khoa = not khoa
	chay.Text = khoa and "Chạy nhanh: đang bật" or "Chạy nhanh: Shift"
end)
-- đổi cảnh trời: phím N đổi ngày/đêm, phím M bật/tắt mưa
local CanhTroi = require(game:GetService("ReplicatedStorage").CanhTroi)
local boSang = game:GetService("ReplicatedStorage").DoHoa.AnhSang1
local ngay, mua = false, false
local nutNgay = chu("TextButton", "", UDim2.fromOffset(180, 30), ds)
local nutMua = chu("TextButton", "", UDim2.fromOffset(180, 30), ds)
local function doiCanh()
	local canh = boSang:WaitForChild(if mua then (if ngay then "MuaNgay" else "MuaDem") else (if ngay then "BanNgay" else "DemTrang"))
	CanhTroi.doi(canh)
	CanhTroi.mua(canh:GetAttribute("Mua") or 0)
	nutNgay.Text = ngay and "N   Đang ban ngày" or "N   Đang đêm trăng"
	nutMua.Text = mua and "M   Đang mưa" or "M   Trời tạnh"
	workspace:SetAttribute("CanhTroi", canh.Name)
end
local function doiNgay()
	ngay = not ngay
	doiCanh()
end
local function doiMua()
	mua = not mua
	doiCanh()
end
CanhTroi.matQuenToi()
nutNgay.Activated:Connect(doiNgay)
nutMua.Activated:Connect(doiMua)
doiCanh()
workspace:GetAttributeChangedSignal("DatCanh"):Connect(function() -- cho tool chụp ảnh: đặt "ngay", "mua", "ngaymua" hoặc ""
	local d = workspace:GetAttribute("DatCanh") or ""
	ngay, mua = d:find("ngay") ~= nil, d:find("mua") ~= nil
	doiCanh()
end)
dong.Activated:Connect(function()
	ds.Visible = not ds.Visible
end)
gui.Parent = me:WaitForChild("PlayerGui")
game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Chat, false)

UIS.InputBegan:Connect(function(i, da)
	if i.KeyCode == Enum.KeyCode.LeftShift then
		nhanh = true
	end
	if not da and i.KeyCode == Enum.KeyCode.N then
		doiNgay()
	elseif not da and i.KeyCode == Enum.KeyCode.M then
		doiMua()
	end
	local n = not da and table.find(PHIM, i.KeyCode.Name)
	if n then
		toi(n)
	end
end)
UIS.InputEnded:Connect(function(i)
	if i.KeyCode == Enum.KeyCode.LeftShift then
		nhanh = false
	end
end)

local dem, moc = 0, os.clock()
RunService.RenderStepped:Connect(function()
	dem += 1
	anVo()
	local t = os.clock() - moc
	if t >= 0.5 then
		dong.Text = ("%d khung/giây   (ẩn/hiện)"):format(math.round(dem / t))
		dem, moc = 0, os.clock()
	end
	local hum = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = (nhanh or khoa) and NHANH or THUONG
	end
end)
