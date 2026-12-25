local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local ArtNames = require(ReplicatedStorage.Shared.ArtNames)
local Fight = require(script.Parent.Fight)

-- ánh sáng lấy từ art/AnhSang.rbxm
local light = ReplicatedStorage.DoHoa:FindFirstChild("AnhSang")
if light then
	Lighting.ClockTime = light:GetAttribute("GioTrongNgay") or 0.6
	Lighting.Brightness = light:GetAttribute("DoSang") or 1.4
	Lighting.Ambient = light:GetAttribute("MauMoiTruong") or Color3.fromRGB(86, 84, 108)
	Lighting.OutdoorAmbient = Lighting.Ambient
	for _, c in light:GetChildren() do
		c:Clone().Parent = Lighting
	end
end

-- báo rõ khi file đồ họa thiếu tên (game vẫn chạy, chỗ thiếu thì dùng khối xám hoặc bỏ qua)
local art = ReplicatedStorage.DoHoa
for file, names in { SanDau = ArtNames.SAN, KeGacChuong = ArtNames.BO_PHAN, VuKhi = ArtNames.VU_KHI, HieuUng = ArtNames.HIEU_UNG } do
	local folder = file == "SanDau" and workspace:FindFirstChild("SanDau") or art:FindFirstChild(file)
	local miss = ArtNames.missing(folder, names)
	if #miss > 0 then
		warn(("[DO HOA] art/%s.rbxm thiếu: %s"):format(file, table.concat(miss, ", ")))
	end
end

Fight.init()

if RunService:IsStudio() and ServerStorage:FindFirstChild("AutoTestRequest") then
	require(script.Parent.AutoTest).run(Fight)
end
