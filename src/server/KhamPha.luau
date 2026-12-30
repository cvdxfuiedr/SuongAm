-- Thứ để bấm, để đập trên map: lái buôn, và khi nào map có mốc thì cả thùng, bình, quặng, giá vũ khí, tháp ấn, tường giả.
-- Chỗ đặt đọc từ mốc trong workspace.BanDo.Moc, thiếu mốc nào thì thôi thứ đó (Map 1 chỉ có LaiBuon; phòng ẩn, cửa, bẫy là phần của CoQuan). Cái đã vỡ, đã mở, đã lấy thì nhớ suốt trận.
-- DiaDiem gọi start / stop. Fight.onSwing báo mỗi cú vung, bắn, nổ để tính vỡ.
local Shared = game:GetService("ReplicatedStorage").Shared
local K = require(Shared.LootLogic)
local BoCuc = require(script.Parent.BoCuc)
local BuonRong = require(script.Parent.BuonRong)
local Fight = require(script.Parent.Fight)
local Loot = require(script.Parent.Loot)

local KhamPha = {}
local SHARE = 45 -- ai ở trong khoảng này lúc thùng vỡ thì có phần
local ORE_HITS = 3 -- quặng chịu được chừng này cú (đòn nặng, bom tính 2)

local world
local things = {} -- đập được: [tên] = { model, what, x, y, z, r, hits, o }
local gone = {} -- [tên mốc] = true: đã vỡ, đã mở
local used = {} -- [tên mốc] = { [UserId] = true }: đã lấy phần
local doors = {} -- [tên cửa] = model
local lastSeed = nil

local function alone(): boolean
	return Fight.count() <= 1
end

local function around(x: number, z: number, range: number, first: Player?): { Player }
	local out = {}
	for _, m in Loot.team() do
		if m.player == first or not m.dead and (m.x - x) ^ 2 + (m.z - z) ^ 2 <= range * range then
			table.insert(out, m.player)
		end
	end
	return out
end

local function yawOf(mark: BasePart): number
	local look = mark.CFrame.LookVector
	return math.deg(math.atan2(-look.X, -look.Z))
end

local function put(kind: string, mark: BasePart, attrs, neoAt: CFrame?)
	local p = mark.Position
	return Loot.place(world, kind, mark.Name, p.X, p.Y, p.Z, yawOf(mark), attrs, neoAt or CFrame.new(0, 3, 0))
end

-- mỗi người lấy được 1 lần
local function once(name: string, p: Player): boolean
	used[name] = used[name] or {}
	if used[name][p.UserId] then
		Loot.say(p, "D9_LAY_ROI")
		return false
	end
	used[name][p.UserId] = true
	return true
end

-- ===== cửa chặn =====
-- tấm chắn kín đúng kích thước mốc, đứng trên sàn. Có hình cùng tên trong DoVat9 thì dùng hình, khối vẫn giữ để chặn đường
local LOOK = {
	CuaThap = { Color3.fromRGB(58, 62, 78), Enum.Material.Slate },
	TuongGia = { Color3.fromRGB(80, 80, 88), Enum.Material.Brick },
}
local function wall(kind: string, mark: BasePart)
	local model, neo, at = put(kind, mark, { Loai = kind == "TuongGia" and "tuong" or "cua", Cua = kind }, CFrame.new(0, 3, -mark.Size.Z / 2 - 1))
	local b = Instance.new("Part")
	b.Name, b.Anchored, b.CanTouch = "Chan", true, false
	b.Size, b.Color, b.Material = mark.Size, LOOK[kind][1], LOOK[kind][2]
	b.CFrame = CFrame.new(at.X, at.Y + mark.Size.Y / 2, at.Z) * (mark.CFrame - mark.Position)
	local art = model:FindFirstChild("Hinh")
	if art and art:IsA("BasePart") then
		art:Destroy() -- khối xám thay hình thiếu: đã có tấm chắn
	elseif art then
		b.Transparency = 1
	end
	b.Parent = model
	doors[mark.Name] = model
	return model, neo, at
end

local function openDoor(name: string, how: string)
	local model = doors[name]
	gone[name] = true
	if not model then
		return
	end
	doors[name] = nil
	local at = model:GetPivot().Position
	local b = model:FindFirstChild("Chan")
	Loot.fx({ kind = "cua", how = how, x = b and b.Position.X or at.X, y = b and b.Position.Y or at.Y, z = b and b.Position.Z or at.Z, sx = b and b.Size.X or 6, sy = b and b.Size.Y or 8 })
	model:Destroy()
end

-- ===== đập vỡ =====
local function sealsLeft(o: string): (number, string?)
	local n, door = 0, nil
	for _, m in BoCuc.marks(o) do
		if m.Name:match("^An%d+$") and not gone[m.Name] then
			n += 1
		elseif m.Name:match("^CuaThap%d+$") then
			door = m.Name
		end
	end
	return n, door
end

local function broken(t, p: Player, now: number)
	things[t.name] = nil
	gone[t.name] = true
	Loot.fx({ kind = "vo", what = t.what, name = t.name, x = t.x, y = t.y, z = t.z })
	t.model:Destroy()
	if t.what == "thung" or t.what == "quang" then
		local seed = Loot.seed()
		for _, who in around(t.x, t.z, SHARE, p) do
			local souls, id, n, stones = K.smash(seed, t.name, who.UserId, t.what, alone())
			Loot.souls(who, souls)
			if id then
				Loot.use(who, id, n :: number)
			end
			Loot.stone(who, stones)
		end
	elseif t.what == "an" then
		local left, door = sealsLeft(t.o)
		for _, who in around(t.x, t.z, 140, p) do
			if left > 0 then
				Loot.say(who, "D9_AN_CON", left)
			else
				Loot.say(who, "D9_THAP_MO")
			end
		end
		if door then
			local model = doors[door]
			if model then
				model:SetAttribute("Con", left)
			end
			if left == 0 then
				openDoor(door, "an")
				BoCuc.setState(t.o, "xong")
			end
		end
	elseif t.what == "tuong" then
		doors[t.name] = nil
		Loot.say(p, "D9_TUONG")
	end
	_ = now
end

local function smashable(name: string, what: string, model: Model, at: Vector3, r: number, o: string?)
	things[name] = { name = name, what = what, model = model, x = at.X, y = at.Y, z = at.Z, r = r, hits = what == "quang" and ORE_HITS or 1, o = o }
end

-- s = { x, y, z, lx, lz, reach, dot, kind }. Bắn thì đường thẳng hẹp, trúng món gần nhất
local function onSwing(p: Player, s, now: number)
	local first, near = nil, math.huge
	for _, t in things do
		local dx, dz = t.x - s.x, t.z - s.z
		local d = math.sqrt(dx * dx + dz * dz)
		if d - t.r <= s.reach and math.abs(t.y - s.y) < 8 then
			local ok
			if s.kind == "shot" then
				local along = dx * s.lx + dz * s.lz
				ok = along > 0 and math.abs(dx * s.lz - dz * s.lx) < t.r + 0.8
				if ok and d < near and Fight.mobs.see(s.x, s.y, s.z, t.x - s.lx * (t.r + 1), t.y, t.z - s.lz * (t.r + 1)) then
					first, near = t, d
				end
				ok = false
			else
				ok = d < t.r + 1.5 or (dx * s.lx + dz * s.lz) / d >= s.dot
			end
			if ok then
				t.hits -= (s.kind == "heavy" or s.kind == "bom") and 2 or 1
				if t.hits <= 0 then
					broken(t, p, now)
				else
					Loot.fx({ kind = "me", name = t.name, x = t.x, y = t.y, z = t.z })
				end
			end
		end
	end
	if first then
		first.hits -= 1
		if first.hits <= 0 then
			broken(first, p, now)
		else
			Loot.fx({ kind = "me", name = first.name, x = first.x, y = first.y, z = first.z })
		end
	end
end

-- ===== bấm để dùng =====
local MAKE = {}
local SAP = 8.5
function MAKE.Thung(mark: BasePart, i: number)
	local model, _, at = put(i % 3 == 0 and "BinhDat" or "ThungGo", mark, { Loai = "thung" })
	smashable(mark.Name, "thung", model, at, 1.5)
end
function MAKE.Quang(mark: BasePart)
	local model, _, at = put("QuangDa", mark, { Loai = "quang" })
	smashable(mark.Name, "quang", model, at, 2.4)
end
function MAKE.An(mark: BasePart)
	local model, _, at = put("An", mark, { Loai = "an" })
	smashable(mark.Name, "an", model, at, 1.6, mark:GetAttribute("O"))
end
function MAKE.TuongGia(mark: BasePart)
	local model, _, at = wall("TuongGia", mark)
	smashable(mark.Name, "tuong", model, at, math.max(mark.Size.X, mark.Size.Z) / 2)
end
function MAKE.CuaThap(mark: BasePart)
	local left = sealsLeft(mark:GetAttribute("O"))
	local model, neo = wall("CuaThap", mark)
	model:SetAttribute("Con", left)
	Loot.prompt(neo, 0, 12, function(p)
		Loot.say(p, "D9_AN_CON", (sealsLeft(mark:GetAttribute("O"))))
	end)
end
function MAKE.GiaVuKhi(mark: BasePart)
	local name = mark.Name
	local _, neo = put("GiaVuKhi", mark, { Loai = "gia" }, CFrame.new(0, 3, -2))
	Loot.prompt(neo, 0.4, 10, function(p)
		if once(name, p) then
			local _, seed = Loot.seed()
			Loot.offer(p, K.rack(seed, name, p.UserId, 2, mark:GetAttribute("Chat")), "D9_CHON_GIA")
		end
	end, true)
end
function MAKE.LaiBuon(mark: BasePart)
	local name, hiem = mark.Name, mark:GetAttribute("Hiem") == true
	-- mốc nằm giữa sạp dựng sẵn trong map: người bán ngồi trên thảm trước quầy
	local cf = mark.CFrame * CFrame.new(0, 0, -SAP)
	local p0 = cf.Position
	local _, neo, at = Loot.place(world, "LaiBuon", name, p0.X, p0.Y, p0.Z, yawOf(mark), { Loai = "cho", Hiem = hiem or nil }, CFrame.new(0, 3, -3))
	Loot.prompt(neo, 0, 12, function(p)
		Loot.market(p, name, hiem, at.X, at.Y, at.Z)
	end, true)
end
function KhamPha.init(parent: Instance)
	world = Instance.new("Folder")
	world.Name, world.Parent = "KhamPha", parent
	Fight.onSwing, Loot.taken = onSwing, KhamPha.taken
end

function KhamPha.stop()
	BuonRong.stop()
	table.clear(things)
	table.clear(doors)
	world:ClearAllChildren()
end

-- gọi sau CanhGac.start
function KhamPha.start(day: number)
	KhamPha.stop()
	local _, seed = Loot.seed()
	if day <= 1 or seed ~= lastSeed then
		table.clear(gone)
		table.clear(used)
	end
	lastSeed = seed
	local moc = workspace.BanDo:FindFirstChild("Moc")
	for _, mark in moc and moc:GetChildren() or {} do
		local kind, i = mark.Name:match("^(%a+)(%d+)$")
		if MAKE[kind] and mark:IsA("BasePart") and mark:GetAttribute("O") ~= nil and not gone[mark.Name] then
			MAKE[kind](mark, tonumber(i) :: number)
		end
	end
	local rong = moc and moc:FindFirstChild("LaiBuonRong1")
	if rong and rong:IsA("BasePart") then
		BuonRong.start(day, rong, world)
	end
end

-- những chỗ người này đã lấy phần, để máy họ vẽ đúng sau khi vào lại
function KhamPha.taken(p: Player): { string }
	local out = {}
	for name, who in used do
		if who[p.UserId] then
			table.insert(out, name)
		end
	end
	return out
end

function KhamPha.debug()
	return things, doors, gone, used
end

return KhamPha
