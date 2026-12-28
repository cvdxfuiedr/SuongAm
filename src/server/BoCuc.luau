-- Dựng bố cục của trận: nhân bản công trình từ ReplicatedStorage.DoHoa.CongTrinh vào workspace.BanDo.CongTrinh theo BoCucLogic.plan(seed),
-- rồi gom mọi mốc về workspace.BanDo.Moc. Danh sách mốc: docs/moc-buoc-9.md. Chỉ chạy lúc đầu trận.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BoCucLogic = require(ReplicatedStorage.Shared.BoCucLogic)

local R = require(ReplicatedStorage.Shared.RunConfig)

local BoCuc = {}
BoCuc.plan = nil :: any -- bố cục đang dựng

local COUNTED = { -- mốc cố định của BanDoLon, giữ nguyên qua các trận
	TamBanDo = true, SanBoss = true, XuatPhat = true, CotGio = true, DayGio = true,
}
local slots: { [string]: any } = {} -- id ô -> { o, marks, model }
local count: { [string]: number } = {}
local warned = {}

local function warnOnce(key: string)
	if not warned[key] then
		warned[key] = true
		warn("[BoCuc] " .. key)
	end
end

local function kind(name: string): string
	return (name:gsub("_%d+$", ""):gsub("%d+[ab]?$", ""))
end

-- Mốc là khối nên xa quá thì máy khách không có. Bản đồ cần biết chỗ nào đã dọn ở khắp map, nên chép ra thuộc tính của thư mục
-- BanDo.TrangThai (thư mục thì máy nào cũng có): tên mốc = "id ô", thêm "|x" là đã dọn, "|l" là kho báu, bọ đã lộ
local function note(m: BasePart)
	local map = workspace:FindFirstChild("BanDo")
	local book = map and map:FindFirstChild("TrangThai")
	if book and m.Parent then
		book:SetAttribute(m.Name, m:GetAttribute("O") .. (m:GetAttribute("Xong") and "|x" or "") .. (m:GetAttribute("Lo") and "|l" or ""))
	end
end

local function addMark(moc: Instance, src: BasePart, cf: CFrame, name: string, o)
	count[name] = (count[name] or 0) + 1
	local m = src:Clone()
	m.Name = name .. count[name]
	m.CFrame = cf
	m.Anchored, m.CanCollide, m.CanQuery, m.CanTouch, m.Transparency = true, false, false, false, 1
	m:SetAttribute("O", o.id)
	m:SetAttribute("DiaDiem", o.loai)
	m:SetAttribute("Vung", o.vung)
	m:SetAttribute("Chat", o.chat)
	m.Parent = moc
	if name ~= "LaiBuon" then -- lái buôn không có chuyện dọn xong
		note(m)
		m.AttributeChanged:Connect(function(key)
			if key == "Xong" or key == "Lo" then
				note(m)
			end
		end)
	end
	table.insert(slots[o.id].marks, m)
	return m
end

-- mốc trơn do bố cục tính ra (kho báu, bọ)
local function bare(moc: Instance, name: string, at: Vector3, o)
	local p = Instance.new("Part")
	p.Size = Vector3.one
	local m = addMark(moc, p, CFrame.new(at), name, o)
	p:Destroy()
	return m
end

-- nhóm tấm nền của các ô (file art đánh số sau tên: DatO_2)
local function tiles(hinh: Instance?): Instance?
	for _, m in hinh and hinh:GetChildren() or {} do
		if m.Name:match("^DatO") then
			return m
		end
	end
	return nil
end

-- ===== Map 2: cảnh đứng yên trong workspace.Map2, ở đây chỉ dựng mốc =====
local function rungMarks(map: Instance)
	local moc = Instance.new("Folder")
	moc.Name = "Moc"
	for _, m in require(ReplicatedStorage.Shared.RungMap).moc() do
		local p = Instance.new("Part")
		p.Name, p.Size = m.ten, Vector3.one
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency = true, false, false, false, 1
		local at = Vector3.new(m.x, m.y, m.z)
		p.CFrame = at.Magnitude < 1 and CFrame.new(at) or CFrame.lookAt(at, Vector3.new(0, m.y, 0)) -- file map chưa ghi hướng: quay về giữa map
		for k, v in m.at do
			p:SetAttribute(k, v)
		end
		p:SetAttribute("O", m.o)
		p.Parent = moc
	end
	moc.Parent = map
end

-- Main gọi trước mọi thứ. Map 2 chưa có thư mục BanDo thì tạo, cất cảnh của sân boss cũ (map đã vẽ sân), dời sảnh ra ngoài map
function BoCuc.prepare()
	if R.MAP ~= 2 or workspace:FindFirstChild("BanDo") then
		return
	end
	local map = Instance.new("Folder")
	map.Name = "BanDo"
	rungMarks(map)
	map.Parent = workspace
	local san, sanh = workspace:FindFirstChild("SanDau"), workspace:FindFirstChild("Sanh")
	for _, d in san and san:GetDescendants() or {} do
		if d:IsA("BasePart") and not d.Name:match("^RaoVoHinh") then
			d.Transparency, d.CanCollide, d.CanQuery, d.CanTouch = 1, false, false, false
		elseif d:IsA("Light") or d:IsA("ParticleEmitter") or d:IsA("Fire") or d:IsA("Smoke") then
			d.Enabled = false
		elseif d:IsA("Decal") then
			d.Transparency = 1
		end
	end
	if sanh then
		sanh:PivotTo(sanh:GetPivot() + Vector3.new(0, 0, -2600))
	end
	local spawn = workspace:FindFirstChild("Map2")
	spawn = spawn and spawn:FindFirstChildWhichIsA("SpawnLocation", true)
	if spawn then
		spawn:Destroy()
	end
end

local watched = false
local function buildRung(map: Instance, moc: Instance, seed: number): Instance
	BoCuc.plan = BoCucLogic.plan(seed)
	for _, o in BoCuc.plan.o do
		local m = moc:FindFirstChild(o.id)
		slots[o.id] = { o = o, marks = { m } }
		if o.loai ~= "LaiBuon" then
			note(m)
			if not watched then
				m.AttributeChanged:Connect(function(key)
					if key == "Xong" or key == "Lo" then
						note(m)
					end
				end)
			end
		end
	end
	watched = true
	workspace:SetAttribute("BoCuc", seed)
	return moc
end

-- Dựng lại từ đầu. Trả về thư mục mốc (nil nếu map không có Moc)
-- pause: gọi giữa chừng để nghỉ một nhịp, chia nhỏ việc dựng (Run.startMatch)
function BoCuc.build(seed: number, pause: (() -> ())?): Instance?
	local map = workspace:FindFirstChild("BanDo")
	local moc = map and map:FindFirstChild("Moc")
	local center = moc and moc:FindFirstChild("TamBanDo") :: BasePart?
	if not map or not moc or not center then
		warnOnce("map thiếu Moc hoặc TamBanDo, không dựng được bố cục")
		return moc
	end
	BoCuc.clear()
	local rest = pause or function() end
	rest()
	if not map:FindFirstChild("TrangThai") then
		local book = Instance.new("Folder")
		book.Name = "TrangThai"
		book.Parent = map
	end
	if R.MAP == 2 then
		return buildRung(map, moc, seed)
	end
	local plan = BoCucLogic.plan(seed)
	BoCuc.plan = plan
	local art = ReplicatedStorage:FindFirstChild("DoHoa")
	local lib = art and art:FindFirstChild("CongTrinh")
	local world = Instance.new("Folder")
	world.Name = "CongTrinh"
	world.Parent = map
	local origin = CFrame.new(center.Position)
	local hinh = map:FindFirstChild("Hinh")
	local ground = tiles(hinh)

	for _, o in plan.o do
		rest() -- gọi nhiều, nhường hay không do bên gọi canh giờ
		slots[o.id] = { o = o, marks = {} }
		if o.loai == "LauDai" then -- nằm sẵn trong map, chỉ chép mốc
			local castle = hinh and hinh:FindFirstChild("LauDai")
			for _, m in castle and castle:FindFirstChild("Moc") and castle.Moc:GetChildren() or {} do
				addMark(moc, m, m.CFrame, kind(m.Name), o)
			end
			continue
		end
		local at = origin * CFrame.new(o.x, 0, o.z) * CFrame.Angles(0, math.rad(o.yaw), 0)
		local src = lib and lib:FindFirstChild(BoCucLogic.model(o))
		local goc = src and src:FindFirstChild("Goc") :: BasePart?
		if not src or not goc then
			warnOnce("thiếu công trình " .. BoCucLogic.model(o))
			continue
		end
		local model = src:Clone()
		model.Name = o.id .. "_" .. o.loai
		model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		model:PivotTo(at * (goc.CFrame * CFrame.new(0, 0.5, 0)):Inverse() * model:GetPivot()) -- Goc nằm dưới mặt đất nửa stud
		for _, m in model.Moc:GetChildren() do
			local mark = addMark(moc, m, m.CFrame, kind(m.Name), o)
			if o.quan and mark.Name:match("^Trai%d") and mark:GetAttribute("Bac") == nil then
				for k, v in o.quan do
					mark:SetAttribute(k, v)
				end
			end
			if o.ngay then
				mark:SetAttribute("Ngay", o.ngay)
			end
		end
		model.Moc:Destroy()
		if model:GetAttribute("DatRieng") and ground then -- công trình có hầm mang theo nền riêng: cất tấm nền của ô
			local tile = ground:FindFirstChild(o.id)
			if tile then
				tile.CanCollide, tile.CanQuery, tile.Transparency = false, false, 1
			end
		end
		model.Parent = world
		slots[o.id].model = model
	end
	for _, name in { "khoBau", "bo" } do
		for _, p in plan[name] do
			local fort = slots[p.o]
			local m = bare(moc, name == "bo" and "Bo" or "KhoBau", center.Position + Vector3.new(p.x, 0, p.z), fort.o)
			table.remove(fort.marks) -- dọn pháo đài không làm mất hai thứ này
			m:SetAttribute("DiaDiem", name == "bo" and "BoDeoBua" or "KhoBau")
		end
	end
	workspace:SetAttribute("BoCuc", seed) -- client tính lại cùng bố cục để vẽ bản đồ
	return moc
end

-- bỏ công trình và mốc của trận trước, trả nền về chỗ cũ
function BoCuc.clear()
	table.clear(slots)
	table.clear(count)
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
	local old = map:FindFirstChild("CongTrinh")
	if old then
		old:Destroy()
	end
	for _, m in map:FindFirstChild("Moc") and map.Moc:GetChildren() or {} do
		if R.MAP == 2 then
			m:SetAttribute("Xong", nil)
		elseif not COUNTED[kind(m.Name)] then
			m:Destroy()
		end
	end
	local ground = tiles(map:FindFirstChild("Hinh"))
	for _, tile in ground and ground:GetChildren() or {} do
		tile.CanCollide, tile.CanQuery, tile.Transparency = true, true, 0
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

-- đọc bản đồ trong pháo đài: kho báu, bọ của nó hiện trên bản đồ
function BoCuc.reveal(oId: string)
	local map = workspace:FindFirstChild("BanDo")
	for _, m in map and map:FindFirstChild("Moc") and map.Moc:GetChildren() or {} do
		if m:GetAttribute("O") == oId and (kind(m.Name) == "KhoBau" or kind(m.Name) == "Bo") then
			m:SetAttribute("Lo", true)
		end
	end
end

return BoCuc
