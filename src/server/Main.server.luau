local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local ArtNames = require(ReplicatedStorage.Shared.ArtNames)
local Fight = require(script.Parent.Fight)

local RIENG = require(ReplicatedStorage.Shared.RunConfig).RIENG
require(script.Parent.BoCuc).prepare() -- Map 2, Map 3: dựng mốc trước khi ai đọc

-- Map 1, 2, 3 mang sẵn trời riêng (mục Lighting của file project): để nguyên. Map không có trời riêng thì lấy từ art/AnhSang.rbxm.
-- Đừng chép cả hai: hai Atmosphere, hai lớp chỉnh màu chồng nhau là sai màu
local light = ReplicatedStorage.DoHoa:FindFirstChild("AnhSang")
if light and not RIENG and not workspace:FindFirstChild("Map1") then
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
for file, names in { SanDau = ArtNames.SAN, KeGacChuong = ArtNames.BO_PHAN, VuKhi = ArtNames.VU_KHI, HieuUng = ArtNames.HIEU_UNG, VuKhiMoi = ArtNames.VU_KHI_MOI, NhanVat = ArtNames.NHAN_VAT, HieuUngNhanVat = ArtNames.HIEU_UNG_NHAN_VAT, HieuUngBoss = ArtNames.HIEU_UNG_BOSS, Quai = ArtNames.QUAI, DoVat = ArtNames.DO_VAT, DoVatMoi = ArtNames.DO_VAT_MOI, HieuUngMoi = ArtNames.HIEU_UNG_MOI } do -- mốc của BanDo do code dựng từ Map1Data, khỏi kiểm
	local folder = file == "SanDau" and workspace:FindFirstChild(file) or art:FindFirstChild(file)
	local miss = ArtNames.missing(folder, names)
	if #miss > 0 then
		warn(("[DO HOA] art/%s.rbxm thiếu: %s"):format(file, table.concat(miss, ", ")))
	end
end

-- boss mới: bộ phận khai ở ArtNames.BOSS
for _, id in { "CapChoXich", "CoThuTro", "QuyDaBao", "NuHoangGuong", "MeDamLay", "VuaSuong", "LaoTuong", "ChuaNaiBaBong", "LaoLaiDoChim" } do
	local kho = art:FindFirstChild(id == "LaoLaiDoChim" and "Map3_Trum" or "Map2_Trum")
	local folder = art:FindFirstChild(id) or kho and kho:FindFirstChild(id)
	local miss = ArtNames.missing(folder, ArtNames.BOSS[id].BO_PHAN)
	if not folder then
		warn(("[DO HOA] thiếu art/%s.rbxm"):format(id))
	elseif #miss > 0 then
		warn(("[DO HOA] art/%s.rbxm thiếu: %s"):format(id, table.concat(miss, ", ")))
	end
end

-- autotest chọn chạy riêng trận boss (danh, don, lap) hay cả trận: chay..., xem..., anhM... vào thẳng ngày 1; sanh..., tran... đi từ sảnh
local test = RunService:IsStudio() and ServerStorage:FindFirstChild("AutoTestRequest")
local phan = test and test:GetAttribute("Phan") or "chay"
local Run = nil
local full = phan:sub(1, 4) == "sanh" or phan:sub(1, 4) == "tran"
if workspace:FindFirstChild("BanDo") and (full or phan:sub(1, 4) == "chay" or phan:sub(1, 3) == "xem" or phan:sub(1, 4) == "anhM") then
	require(script.Parent.KhoHinh).don() -- cất hình quái, boss của map khác (sau chỗ báo thiếu hình ở trên). Thử riêng trận boss thì giữ đủ
	Run = require(script.Parent.Run)
	Run.forceSeed = test and 7 or nil
	Run.skipLobby = test ~= nil and not full
	if test then
		require(script.Parent.Kho).memory = true -- test không ghi vào kho thật
	end
	Run.init(Fight)
	require(script.Parent.DoLuong).init(Fight, Run) -- đo người chơi, sau Run.init
end
if not Run and workspace:FindFirstChild("Map1") and workspace:FindFirstChild("SanDau") then -- thử riêng trận boss: sân cũ nằm giữa lòng tháp của Map 1, dời ra ngoài map
	workspace.SanDau:PivotTo(workspace.SanDau:GetPivot() + Vector3.new(0, 0, 5000))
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
