-- Cất hình quái, boss mà map này không dùng sang ServerStorage để máy người chơi khỏi phải tải (luật ở shared/KhoHinhLogic).
-- Con nào lỡ bị gọi ra mà hình đang cất thì KhoHinh.can trả lại ngay trước khi báo cho máy khách, nên thiếu sót ở danh sách chỉ tốn chút tải chứ không mất hình.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Shared = ReplicatedStorage.Shared
local K = require(Shared.KhoHinhLogic)
local M = require(Shared.MobConfig)
local MAP = require(Shared.RunConfig).MAP
local V = {}

local dang = {} -- [tên] = { { inst, cha } } đang cất
V.soCat, V.soTra = 0, 0

local function canGi()
	local out = {}
	local function doc(name: string, key: string?)
		local m = require(Shared[name])
		K.nhat(if key then m[key] else m, out)
	end
	-- lính thường, lính canh báo động, phục kích ở cửa: map nào cũng có thể gọi
	doc("CoQuanLogic")
	doc("SuKienLogic", "LINH")
	K.nhat({ "LinhDaoNgu", "ChoTro", "XaThu", "LinhCanh", "KeSan" }, out)
	if MAP == 2 then
		doc("BanDoRung")
		out.QuaChanSat = true
	elseif MAP == 3 then
		doc("BanDoDam")
	else
		doc("Map1Data")
		doc("BossMapLogic")
		doc("DiaDiemLogic", "CANH")
		K.nhat({ "LinhKhienThap", "KeThoiKen", "QuaChanSat" }, out)
	end
	return K.du(MAP, out)
end

function V.don()
	local art = ReplicatedStorage.DoHoa
	local co, goc = {}, {}
	local kho = {}
	for _, name in K.quai(3) do
		kho[name] = true
	end
	for name in K.MON do
		kho[name] = true
	end
	for _, f in art:GetChildren() do
		if kho[f.Name] then
			co[f.Name] = {}
			for _, c in f:GetChildren() do
				table.insert(co[f.Name], c.Name)
			end
		else
			table.insert(goc, f.Name)
		end
	end
	local cho = Instance.new("Folder")
	cho.Name = "KhoHinh"
	local can = canGi()
	for _, o in K.cat(MAP, can, co, goc) do
		local cha = if o.kho then art[o.kho] else art
		local inst = cha:FindFirstChild(o.ten)
		if inst then
			V.soCat += #inst:GetDescendants() + 1
			if not can[o.ten] then -- con map này cần mà vẫn cất: đó là bản cũ, bản thắng còn nằm trong kho, khỏi bao giờ trả
				dang[o.ten] = dang[o.ten] or {}
				table.insert(dang[o.ten], { inst = inst, cha = cha })
			end
			inst.Parent = cho
		end
	end
	cho.Parent = ServerStorage
end

local function tra(name: string)
	local list = dang[name]
	if not list then
		return
	end
	dang[name] = nil
	V.soTra += 1
	for _, o in list do
		o.inst.Parent = o.cha
		if K.MON[o.cha.Name] then -- con của map khác: đồ nghề của nó nằm cùng kho
			for ten, ds in dang do
				if not K.laBoss(ten) and not M.KINDS[ten] and ds[1].cha == o.cha then
					tra(ten)
				end
			end
		end
	end
end

-- sắp gọi con này (quái hoặc boss) ra
function V.can(name: string)
	if next(dang) == nil then
		return
	end
	if dang[name] then
		warn("[KHO HINH] trả lại hình " .. name) -- hiện lúc chơi thật nghĩa là danh sách ở canGi thiếu con này
	end
	for ten in K.kem(name, {}) do
		tra(ten)
	end
end

return V
