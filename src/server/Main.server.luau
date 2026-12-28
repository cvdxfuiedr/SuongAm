local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local ArtNames = require(ReplicatedStorage.Shared.ArtNames)
local Fight = require(script.Parent.Fight)

local MAP2 = require(ReplicatedStorage.Shared.RunConfig).MAP == 2
require(script.Parent.BoCuc).prepare() -- Map 2: dựng mốc trước khi ai đọc

-- ánh sáng lấy từ art/AnhSang.rbxm
local light = ReplicatedStorage.DoHoa:FindFirstChild("AnhSang")
if light and not MAP2 then -- Map 2 có ánh sáng riêng trong file place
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
for file, names in { SanDau = ArtNames.SAN, KeGacChuong = ArtNames.BO_PHAN, VuKhi = ArtNames.VU_KHI, HieuUng = ArtNames.HIEU_UNG, VuKhiMoi = ArtNames.VU_KHI_MOI, NhanVat = ArtNames.NHAN_VAT, HieuUngNhanVat = ArtNames.HIEU_UNG_NHAN_VAT, HieuUngBoss = ArtNames.HIEU_UNG_BOSS, Quai = ArtNames.QUAI, DoVat = ArtNames.DO_VAT, DoVatMoi = ArtNames.DO_VAT_MOI, HieuUngMoi = ArtNames.HIEU_UNG_MOI, BanDo = ArtNames.MOC } do
	local folder = (file == "SanDau" or file == "BanDo") and workspace:FindFirstChild(file) or art:FindFirstChild(file)
	local miss = MAP2 and file == "BanDo" and {} or ArtNames.missing(folder, names)
	if #miss > 0 then
		warn(("[DO HOA] art/%s.rbxm thiếu: %s"):format(file, table.concat(miss, ", ")))
	end
end

-- boss mới: bộ phận khai ở ArtNames.BOSS
for _, id in { "CapChoXich", "CoThuTro", "QuyDaBao", "NuHoangGuong", "MeDamLay", "VuaSuong", "LaoTuong", "ChuaNaiBaBong" } do
	local kho = art:FindFirstChild("Map2_Trum")
	local folder = art:FindFirstChild(id) or kho and kho:FindFirstChild(id)
	local miss = ArtNames.missing(folder, ArtNames.BOSS[id].BO_PHAN)
	if not folder then
		warn(("[DO HOA] thiếu art/%s.rbxm"):format(id))
	elseif #miss > 0 then
		warn(("[DO HOA] art/%s.rbxm thiếu: %s"):format(id, table.concat(miss, ", ")))
	end
end

-- autotest chọn chạy riêng trận boss (danh, don, lap) hay cả trận: chay..., xem... vào thẳng ngày 1; sanh..., tran... đi từ sảnh
local test = RunService:IsStudio() and ServerStorage:FindFirstChild("AutoTestRequest")
local phan = test and test:GetAttribute("Phan") or "chay"
local Run = nil
local full = phan:sub(1, 4) == "sanh" or phan:sub(1, 4) == "tran"
if workspace:FindFirstChild("BanDo") and (full or phan:sub(1, 4) == "chay" or phan:sub(1, 3) == "xem") then
	Run = require(script.Parent.Run)
	Run.forceSeed = test and 7 or nil
	Run.skipLobby = test ~= nil and not full
	if test then
		require(script.Parent.Kho).memory = true -- test không ghi vào kho thật
	end
	Run.init(Fight)
	require(script.Parent.DoLuong).init(Fight, Run) -- đo người chơi, sau Run.init
end
Fight.init()
if Run then
	RunService.Heartbeat:Connect(function(dt)
		Run.step(math.min(dt, 0.25))
	end)
end

if test then
	if Run then
		require(script.Parent.AutoTestRun).run(Fight, Run)
	else
		require(script.Parent.AutoTest).run(Fight)
	end
end
