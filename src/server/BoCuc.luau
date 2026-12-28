-- Bố cục của trận trên Map 1: gắn mốc tàng hình vào workspace.BanDo.Moc theo Map1Data và BoCucLogic.plan(seed). Công trình nằm sẵn trong map, ở đây không dựng gì.
-- TamBanDo, SanBoss, XuatPhat có ngay từ lúc nạp (Run.init đọc trước khi có trận), mốc còn lại thì build đầu trận. Danh sách mốc: docs/hop-dong-map1.md.
local Shared = game:GetService("ReplicatedStorage").Shared
local BoCucLogic = require(Shared.BoCucLogic)
local D = require(Shared.Map1Data)
local MatDat = require(Shared.MatDat)

local BoCuc = {}
BoCuc.plan = nil :: any -- bố cục đang dựng

local FIXED = { TamBanDo = true, SanBoss = true, XuatPhat = true } -- giữ nguyên qua các trận
local CHEST_CHAT = 200 -- rương cách chỗ boss nhỏ chừng này thì mang chất của chỗ đó
local slots: { [string]: any } = {} -- id ô -> { o, marks, state }

local function kind(name: string): string
	return (name:gsub("%d+$", ""))
end

local function folder(parent: Instance, name: string): Instance
	local f = parent:FindFirstChild(name)
	if not f then
		f = Instance.new("Folder")
		f.Name, f.Parent = name, parent
	end
	return f :: Instance
end

-- Mốc là khối nên xa quá thì máy khách không có. Bản đồ cần biết chỗ nào đã dọn ở khắp map, nên chép ra thuộc tính của thư mục
-- BanDo.TrangThai (thư mục thì máy nào cũng có): tên mốc = "id ô", thêm "|x" là đã dọn
local function note(m: BasePart)
	local map = workspace:FindFirstChild("BanDo")
	local book = map and map:FindFirstChild("TrangThai")
	if book and m.Parent then
		book:SetAttribute(m.Name, m:GetAttribute("O") .. (m:GetAttribute("Xong") and "|x" or ""))
	end
end

-- p: một điểm của Map1Data. Trường viết hoa thành thuộc tính cùng tên
local function mark(moc: Instance, name: string, p, yaw: number?): BasePart
	local m = Instance.new("Part")
	m.Name, m.Size, m.Transparency = name, Vector3.one, 1
	m.Anchored, m.CanCollide, m.CanQuery, m.CanTouch, m.CastShadow = true, false, false, false, false
	m.CFrame = CFrame.new(D.TAM.x + p.x, D.TAM.cao + (p.cao or p.y), D.TAM.z + p.z) * CFrame.Angles(0, math.rad(yaw or 0), 0)
	for k, v in p do
		if type(k) == "string" and k:match("^%u") then
			m:SetAttribute(k, v)
		end
	end
	m.Parent = moc
	return m
end

-- mốc cố định. Gọi bao nhiêu lần cũng được, thiếu cái nào mới thêm cái đó
function BoCuc.fixed(): Instance?
	local map = workspace:FindFirstChild("BanDo")
	if not map then
		return nil
	end
	local moc = folder(map, "Moc")
	folder(map, "TrangThai")
	if not moc:FindFirstChild("TamBanDo") then
		mark(moc, "TamBanDo", { x = 0, z = 0, cao = 0 })
	end
	for _, loai in { "SanBoss", "XuatPhat" } do
		for _, p in D.DIEM[loai] do
			if not moc:FindFirstChild(loai .. p.i) then
				mark(moc, loai .. p.i, p, BoCucLogic.huong(p.x, p.z, 0, 0))
			end
		end
	end
	return moc
end

-- hướng thoáng nhất quanh một chỗ, để rương không úp mặt vào tường
local ray = RaycastParams.new()
ray.FilterType, ray.RespectCanCollide = Enum.RaycastFilterType.Include, true
local function open(x: number, y: number, z: number): number
	local best, yaw = -1, 0
	for i = 0, 7 do
		local free = 0
		for k = -1, 1 do -- ba tia sát nhau: khe hẹp thì không tính là thoáng
			local a = math.rad(i * 45 + k * 14)
			local hit = workspace:Raycast(Vector3.new(x, y + 2.5, z), Vector3.new(-math.sin(a), 0, -math.cos(a)) * 16, ray)
			free += hit and hit.Distance or 16
		end
		if free > best + 0.5 then
			best, yaw = free, i * 45
		end
	end
	return yaw
end

-- Gắn lại từ đầu. Trả về thư mục mốc (nil nếu không có map)
-- pause: gọi giữa chừng để nghỉ một nhịp, chia nhỏ việc (Run.startMatch)
function BoCuc.build(seed: number, pause: (() -> ())?): Instance?
	local moc = BoCuc.fixed()
	if not moc then
		return nil
	end
	BoCuc.clear()
	local rest = pause or function() end
	rest()
	local plan = BoCucLogic.plan(seed)
	BoCuc.plan = plan
	local strong = {} -- chỗ có chất
	for _, o in plan.o do
		rest()
		local src = D.DIEM[o.loai] and D.DIEM[o.loai][o.i] or o
		local m = mark(moc, o.loai .. o.i, src, o.yaw)
		m:SetAttribute("O", o.id)
		m:SetAttribute("DiaDiem", o.loai)
		m:SetAttribute("Vung", o.vung)
		m:SetAttribute("Chat", o.chat)
		m:SetAttribute("Ngay", o.ngay)
		for k, v in o.quan or {} do
			m:SetAttribute(k, v)
		end
		slots[o.id] = { o = o, marks = { m } }
		if o.chat then
			table.insert(strong, o)
		end
		if o.loai ~= "LaiBuon" then -- lái buôn không có chuyện dọn xong
			note(m)
			m.AttributeChanged:Connect(function(key)
				if key == "Xong" then
					note(m)
				end
			end)
		end
	end
	ray.FilterDescendantsInstances = MatDat.list()
	for _, p in D.DIEM.Ruong do -- rương không phải địa điểm: không có O, không lên bản đồ
		rest()
		local m = mark(moc, "Ruong" .. p.i, p, open(p.x, p.cao, p.z))
		local best = CHEST_CHAT
		for _, o in strong do
			local d = math.sqrt((o.x - p.x) ^ 2 + (o.z - p.z) ^ 2)
			if d < best then
				best = d
				m:SetAttribute("Chat", o.chat)
			end
		end
	end
	workspace:SetAttribute("BoCuc", seed) -- client tính lại cùng bố cục để vẽ bản đồ
	return moc
end

-- bỏ mốc của trận trước
function BoCuc.clear()
	table.clear(slots)
	BoCuc.plan = nil
	workspace:SetAttribute("BoCuc", nil)
	local map = workspace:FindFirstChild("BanDo")
	if not map then
		return
	end
	local book = map:FindFirstChild("TrangThai")
	for key in book and book:GetAttributes() or {} do
		book:SetAttribute(key, nil)
	end
	for _, m in map:FindFirstChild("Moc") and map.Moc:GetChildren() or {} do
		if not FIXED[kind(m.Name)] then
			m:Destroy()
		end
	end
end

-- mọi mốc của một ô
function BoCuc.marks(oId: string): { BasePart }
	local s = slots[oId]
	return s and s.marks or {}
end

function BoCuc.slot(oId: string)
	return slots[oId] and slots[oId].o
end

-- trạng thái ô: nil = chưa đụng, "xong" = đã dọn. Bản đồ đọc Attribute Xong trên mốc
function BoCuc.state(oId: string): string?
	return slots[oId] and slots[oId].state
end

function BoCuc.setState(oId: string, state: string?)
	local s = slots[oId]
	if not s or s.state == state then
		return
	end
	s.state = state
	for _, m in s.marks do
		m:SetAttribute("Xong", state == "xong" or nil)
	end
end

BoCuc.fixed()

return BoCuc
