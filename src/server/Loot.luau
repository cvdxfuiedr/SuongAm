-- Đồ, Đốm Sáng, lên cấp, đồ vật trên map (rương, trụ chuông, nhà nguyện, túi rơi, xe lái buôn). Server quyết định hết,
-- client chỉ gửi "muốn làm gì". Luật thuần ở shared/LootLogic + LevelLogic. API xem docs/hop-dong-buoc-2.md.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local K = require(Shared.LootLogic)
local R = require(Shared.RunConfig)
local C = require(Shared.CombatConfig)
local Hero = require(Shared.NhanVat)
local Dung = require(Shared.DoDungLogic)
local MatDat = require(Shared.MatDat)
local TE = require(Shared.CoQuanLogic).TE

local TraiLon = require(ReplicatedStorage.Shared.TraiLon)
local Loot = { onWeapon = nil, onBell = nil, taken = nil } -- gán từ ngoài: onWeapon(player, weaponId), onBell(player) = vừa dùng trụ chuông, taken(player) = tên những chỗ người đó lấy phần rồi (KhamPha)

local BELL_CD = 20 -- mỗi trụ mỗi người: chừng này giây mới hồi bình lại
local BELL_RANGE = 18 -- đứng trong khoảng này mới lên cấp được
local SHOP_RANGE = 18 -- như trên, với xe lái buôn
local REACH = 16 -- server chấp nhận bấm prompt từ khoảng này
local MAX_DROPS = 24
local MINE_SECS, MINE_MAX = 150, 6 -- vũ khí quái rơi riêng cho từng người: nằm chừng này giây, mỗi người tối đa chừng này món
local PER_SEC = 10 -- số lệnh mỗi giây mỗi người

local api, remote, world
local states = {} -- [player] = { s, mods, opened, prayed, bell, pending, bag, tokens, tokenAt, dirty }
local away = {} -- [UserId] = trạng thái của người vừa rời, vào lại cùng trận thì trả đủ. Sang trận mới thì xóa
local bells = {} -- { name, x, y, z }
local drops, dropOrder = {}, {} -- đồ nằm dưới đất ai nhặt cũng được
local homs = {} -- hòm boss để lại: { name, x, y, z, model, cho, mon }
local match, seed, nextId = 0, 0, 0
local day = 1
local keys = 0 -- chìa khóa của cả đội
local te = 0 -- Vật Tế của cả đội
local nhua: string? = nil -- phúc lành Nhựa Sống cả đội đã chọn trong trận này
local keyElite = false -- hôm nay còn chìa ở đội trưởng không
local keyChests = {} -- [tên rương] = true: rương này còn giấu chìa
local keyGone = {} -- [tên rương] = true: chìa trong đó cả trận này đã có người lấy
local matchSeed = 0 -- seed ngày 1: những thứ không đổi theo ngày (rương nào có chìa)
local markets = {} -- [tên lái buôn] = { [UserId] = hàng }
local cart = nil -- chỗ xe lái buôn { x, y, z }, chỉ có ở trại nghỉ
local shops = {} -- [UserId] = hàng của người đó. Theo UserId để rời ra vào lại không có hàng mới

local function uid(): number
	nextId += 1
	return nextId
end

-- ===== gửi client =====
local function snapshot(st, p: Player?)
	local s = st.s
	local opened, prayed = {}, {}
	for name in st.opened do
		table.insert(opened, name)
	end
	for name in st.prayed do
		table.insert(prayed, name)
	end
	return {
		match = match, day = day, level = s.level, souls = s.souls, kills = s.kills, weapons = s.weapons, equip = s.equip, hero = s.hero,
		charms = s.charms, luat = s.luat, nhua = s.nhua, kinh = s.kinh, prayed = s.prayed, stones = s.stones, keys = keys, te = te, shop = st.shop, dung = s.dung, cho = st.cho and { name = st.cho.name, hiem = st.cho.hiem, list = st.cho.list } or nil, opened = opened, chapels = prayed, pending = st.pending,
		lay = Loot.taken and p and Loot.taken(p) or {},
	}
end

function Loot.sync(p: Player)
	local st = states[p]
	if st and remote then
		st.dirty = false
		remote:FireClient(p, "tt", snapshot(st, p))
	end
end

-- gom nhiều thay đổi sát nhau thành 1 lần gửi
local function mark(p: Player, st)
	if not st.dirty then
		st.dirty = true
		task.delay(0.12, function()
			if states[p] == st and st.dirty then
				Loot.sync(p)
			end
		end)
	end
end

local function say(p: Player, key: string, ...: any)
	remote:FireClient(p, "tin", key, ...)
end

-- ===== chỉ số =====
local function apply(p: Player, st, gain: boolean?)
	st.mods = K.mods(st.s)
	p:SetAttribute("Cap", st.s.level)
	local f = api.fighter(p)
	local hp = f and f.hp
	api.setMods(p, st.mods)
	-- đổi đồ không được thành cách hồi máu (bỏ xuống, nhặt lên lại). Chỉ lên cấp mới thêm máu
	if f and hp and not gain and f == api.fighter(p) and f.hp > hp then
		f.hp = math.min(hp, st.mods.hpMax)
		api.heal(p, 0) -- gửi lại máu đúng
	end
	if st.weapon ~= st.mods.weapon then
		st.weapon = st.mods.weapon
		if Loot.onWeapon then
			Loot.onWeapon(p, st.weapon)
		end
	end
	mark(p, st)
end

Loot.dom, Loot.ruong = 1, 0 -- trận ngắn: nhân Đốm Sáng, nâng bậc rương. Run đặt lúc vào trận
local function gainSouls(p: Player, st, n: number): number
	n = math.floor(n * st.mods.souls * Loot.dom + 0.5)
	st.s.souls += n
	mark(p, st)
	return n
end

local function sayItem(p: Player, item, swapped: boolean?)
	remote:FireClient(p, "mon", item, swapped == true)
end

local function giveItem(p: Player, st, item)
	if K.add(st.s, item) then
		apply(p, st)
		sayItem(p, item)
	else
		table.insert(st.pending, { id = uid(), kind = "thay", item = item })
		mark(p, st)
	end
end

-- đồ dùng vào thẳng túi. Thừa thì đổi ra Đốm Sáng, đủ 4 loại rồi thì báo cho biết. Trả về số vào túi
local function giveUse(p: Player, st, id: string, n: number): number
	local got, over, why = Dung.add(st.s, id, n)
	if got > 0 then
		say(p, "DU_NHAN", got, { chu = "DU_" .. id })
		remote:FireClient(p, "fx", { kind = "dodung", id = id, n = got })
	end
	if over > 0 then
		say(p, why == "day" and "DU_TUI_DAY" or "DU_THUA", { chu = "DU_" .. id }, gainSouls(p, st, over * Dung.SOULS))
	end
	mark(p, st)
	return got
end

-- túi vừa có chỗ trống: món đang chờ tự vào
local function settle(p: Player, st)
	local i = 1
	while i <= #st.pending and #st.s.weapons < K.SLOTS do
		local w = st.pending[i]
		if w.kind == "thay" then
			table.remove(st.pending, i)
			K.add(st.s, w.item)
			sayItem(p, w.item)
		else
			i += 1
		end
	end
end

-- ===== người chơi: vị trí =====
local function body(p: Player)
	for _, m in api.players() do
		if m.player == p then
			return m
		end
	end
	return nil
end

local function alive(p: Player)
	local m = body(p)
	return m and not m.dead and m or nil
end

local function near(m, x: number, y: number, z: number, range: number): boolean
	return (m.x - x) ^ 2 + (m.z - z) ^ 2 <= range * range and math.abs(m.y - y) < 16
end

local function allow(st): boolean
	local now = api.clock()
	st.tokens = math.min(PER_SEC, st.tokens + (now - st.tokenAt) * PER_SEC)
	st.tokenAt = now
	if st.tokens < 1 then
		return false
	end
	st.tokens -= 1
	return true
end

-- ===== dựng đồ vật =====
local warned = {}
local FALLBACK = { -- khối xám khi thiếu hình
	TruChuong = Vector3.new(3, 11, 3), Ruong = Vector3.new(4, 2.6, 2.8), NhaNguyen = Vector3.new(7, 8, 7),
	TuiSang = Vector3.new(1.6, 1.6, 1.6), DoRoi = Vector3.new(1.2, 3, 1.2), XeHang = Vector3.new(9, 7, 6),
	HamMo = Vector3.new(16, 14, 11), LoRen = Vector3.new(11, 8, 5),
	RuongQuy = Vector3.new(4.6, 3, 3.2), RuongLauDai = Vector3.new(5, 3.4, 3.4), RuongKho = Vector3.new(4.6, 3, 3.2),
	ThungGo = Vector3.new(2.8, 3.4, 2.8), BinhDat = Vector3.new(2.2, 3, 2.2), QuangDa = Vector3.new(4.4, 3.6, 4), GiaVuKhi = Vector3.new(7, 6, 2),
	LaiBuon = Vector3.new(4, 7, 4), BanDoKho = Vector3.new(6, 3.4, 4), An = Vector3.new(2, 4, 2), BanThuong = Vector3.new(4, 3.6, 3), KhoBau = Vector3.new(5, 1.4, 5),
	CuaThap = Vector3.new(6, 9, 1), CuaKho = Vector3.new(10, 12, 1), TuongGia = Vector3.new(8, 10, 4),
}
local RUONG = { quy = "RuongQuy", laudai = "RuongLauDai", kho = "RuongKho", boss = "RuongQuy" } -- hình theo kiểu rương, thiếu thì dùng hình rương gỗ
local FILE = { XeHang = "DoVatMoi", HamMo = "DiaDiem", LoRen = "DiaDiem" } -- còn lại nằm trong DoVat
for _, k in { "RuongQuy", "RuongLauDai", "RuongKho", "ThungGo", "BinhDat", "QuangDa", "GiaVuKhi", "LaiBuon", "BanDoKho", "An", "BanThuong", "KhoBau", "CuaThap", "CuaKho", "TuongGia" } do
	FILE[k] = "DoVat9"
end
local ray = RaycastParams.new()
ray.FilterType = Enum.RaycastFilterType.Include
ray.RespectCanCollide, ray.IgnoreWater = true, true

local function groundY(x: number, z: number, from: number): number -- from: độ cao áng chừng của chỗ đứng
	local list = MatDat.list()
	local made = table.find(list, workspace:FindFirstChild("DiaDiem") :: any)
	if made then
		table.remove(list, made) -- đồ vật dựng lúc chạy không phải mặt đất
	end
	ray.FilterDescendantsInstances = list
	local hit = workspace:Raycast(Vector3.new(x, from + 3, z), Vector3.new(0, -60, 0), ray)
	return hit and hit.Position.Y or from
end

-- mẫu có chân ở gốc toạ độ (y = 0), dời cả khối tới at
local function artOf(kind: string): Instance?
	local art = ReplicatedStorage:FindFirstChild("DoHoa")
	art = art and art:FindFirstChild(FILE[kind] or "DoVat")
	return art and art:FindFirstChild(kind)
end

-- bare = true: map đã có sẵn hình của món này, chỉ cần chỗ gắn lời nhắc. Hinh vẫn có (client đọc) nhưng tàng hình, không chặn
local function build(kind: string, name: string, at: CFrame, attrs, neoAt: CFrame?, bare: boolean?)
	local src = artOf(kind)
	local m = Instance.new("Model")
	m.Name = name
	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic -- map nạp dần: tới máy khách thì tới đủ cả món, khỏi có món rỗng không lời nhắc
	if bare or R.RIENG and kind == "LaiBuon" then -- Map 2, Map 3 dựng sẵn cả xe, thuyền lái buôn, con đi rong thì máy khách tự vẽ
		local b = Instance.new("Part")
		b.Name, b.Size, b.Transparency, b.CastShadow = "Hinh", Vector3.one, 1, false
		b.CanCollide, b.CanQuery, b.CFrame = false, false, at
		b.Parent = m
	elseif src and src:IsA("PVInstance") then
		local c = src:Clone()
		c:PivotTo(at * c:GetPivot())
		c.Name = "Hinh"
		c.Parent = m
	else
		if not warned[kind] then
			warned[kind] = true
			warn(("[DO HOA] art/%s.rbxm thiếu: %s"):format(FILE[kind] or "DoVat", kind))
		end
		local size = FALLBACK[kind]
		local b = Instance.new("Part")
		b.Name, b.Size, b.Color, b.Material = "Hinh", size, Color3.fromRGB(92, 92, 98), Enum.Material.Slate
		b.CFrame = at * CFrame.new(0, size.Y / 2, 0)
		b.Parent = m
	end
	local loose = kind == "TuiSang" or kind == "DoRoi"
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored, d.CanTouch = true, false
			if loose then
				d.CanCollide, d.CanQuery = false, false
			end
		end
	end
	local neo = Instance.new("Part") -- chỗ gắn lời nhắc
	neo.Name, neo.Transparency, neo.Size = "Neo", 1, Vector3.one
	neo.Anchored, neo.CanCollide, neo.CanQuery, neo.CanTouch = true, false, false, false
	neo.CFrame = at * (neoAt or CFrame.new(0, 3, 0))
	neo.Parent = m
	for k, v in attrs do
		m:SetAttribute(k, v)
	end
	return m, neo
end

-- người này có đứng gần chỗ đó và dùng được đồ không. Không thì trả thêm chữ nói lý do
function Loot.reach(p: Player, x: number, y: number, z: number, range: number): (boolean, string?)
	local m = alive(p)
	if not m then
		return false, "DD_CHET"
	elseif not near(m, x, y, z, range) then
		return false, "DD_XA"
	elseif not api.trust(p) then -- vừa nhảy cóc tới thì không tính
		return false, "DD_VUA_DOI"
	end
	return true, nil
end

-- why = true: bấm mà không được thì báo lý do
local function prompt(neo: BasePart, hold: number, range: number, fn: (Player, any, any) -> (), why: boolean?)
	local at, reach = neo.Position, math.max(REACH, range + 4)
	local pr = Instance.new("ProximityPrompt")
	pr.ActionText, pr.ObjectText = "...", "" -- client tự đặt chữ theo thứ tiếng
	pr.KeyboardKeyCode, pr.GamepadKeyCode = Enum.KeyCode.E, Enum.KeyCode.ButtonX
	pr.HoldDuration, pr.MaxActivationDistance, pr.RequiresLineOfSight = hold, range, false
	pr.Triggered:Connect(function(p)
		local st = states[p]
		if not st or not neo.Parent or not allow(st) then
			return
		end
		local ok, no = Loot.reach(p, at.X, at.Y - 3, at.Z, reach)
		if ok and Loot.ngap and Loot.ngap(at.Y - 3) then -- Map 3: rương, đồ rơi đang nằm dưới nước
			say(p, "TB_NGAP")
		elseif ok then
			fn(p, st, alive(p))
		elseif why then
			say(p, no :: string)
		end
	end)
	pr.Parent = neo
end

local function upright(part: BasePart): CFrame
	local pos, look = part.Position, part.CFrame.LookVector
	local yaw = math.atan2(-look.X, -look.Z)
	return CFrame.new(pos.X, groundY(pos.X, pos.Z, pos.Y), pos.Z) * CFrame.Angles(0, yaw, 0)
end

local function toAll(...: any)
	remote:FireAllClients(...)
end

local function onBell(name: string, p: Player, st)
	local f, now = api.fighter(p), api.clock()
	if not f then
		return
	end
	if Loot.onBell then
		Loot.onBell(p)
	end
	local full = f.hp >= st.mods.hpMax and f.flasks >= st.mods.flasks
	local wait = (st.bell[name] or 0) - now
	if not full then
		if wait <= 0 then
			st.bell[name] = now + BELL_CD
			api.heal(p, st.mods.hpMax)
			if f.flasks < st.mods.flasks then
				api.setFlasks(p, st.mods.flasks)
			end
			say(p, "TB_BINH")
		elseif api.inCombat(p) then
			say(p, "TB_TRU_CHO", math.ceil(wait))
		else
			api.heal(p, st.mods.hpMax)
			say(p, "TB_MAU", math.ceil(wait))
		end
	end
	Loot.sync(p)
	remote:FireClient(p, "mo", "tru")
	toAll("fx", { kind = "chuong", name = name })
end

local function onCart(p: Player, st)
	if not st.shop then
		shops[p.UserId] = shops[p.UserId] or K.shop(seed, p.UserId)
		st.shop = shops[p.UserId]
	end
	Loot.sync(p)
	remote:FireClient(p, "mo", "buon")
end

-- ===== đá mài, chìa khóa =====
local function giveStones(p: Player, st, n: number)
	local got, over = K.addStones(st.s, n)
	if got > 0 then
		say(p, "TB_DA", got, st.s.stones, K.MAX_STONES)
		remote:FireClient(p, "fx", { kind = "da", n = got })
	end
	if over > 0 then
		say(p, "TB_DA_DU", gainSouls(p, st, over * K.STONE_SOULS))
	end
	mark(p, st)
end

local function setKeys(n: number)
	keys = n
	for p, st in states do
		mark(p, st)
	end
end

-- cả đội được 1 chìa, nhặt ở x, y, z. Đủ chìa rồi thì mỗi người nhận Đốm Sáng
local function gainKey(x: number, y: number, z: number)
	if keys >= K.MAX_KEYS then
		for p, st in states do
			say(p, "TB_CHIA_DU", gainSouls(p, st, K.KEY_SOULS))
		end
		return
	end
	setKeys(keys + 1)
	for p in states do
		say(p, "TB_CHIA", keys, K.MAX_KEYS)
	end
	toAll("fx", { kind = "chia", x = x, y = y, z = z })
end

-- thap = id ô của tháp ấn: rương ở đó cho chọn 1 trong 3
local function onChest(name: string, bac: any, p: Player, st, kieu: string?, thap: string?, noi: string?)
	if st.opened[name] then
		return
	end
	st.opened[name] = true
	if Loot.onOpen then -- DoLuong nghe
		Loot.onOpen(p)
	end
	local item, n = K.chest(seed, name, p.UserId, bac, kieu, noi)
	local o = name:match("^Ruong%d+$") and workspace.BanDo.Moc:FindFirstChild(name)
	if o and o:GetAttribute("Ngap") then -- rương đáy đầm Map 3: đồ riêng của map
		local vk, bua, du = K.day(seed, name, p.UserId, st.s.luat)
		item.id = vk or item.id
		if bua then
			table.insert(st.pending, { id = uid(), kind = "thuong", options = K.rieng3(seed, name, p.UserId, bua) })
		end
		if du then
			giveUse(p, st, du, 1)
		end
	end
	say(p, "TB_DOM", gainSouls(p, st, n))
	remote:FireClient(p, "fx", { kind = "ruong", name = name, tier = item.tier })
	if thap then
		table.insert(st.pending, { id = uid(), kind = "thuong", tua = "D9_CHON_THAP", options = K.prize(matchSeed, "thap", thap, p.UserId, bac, nil, #api.players() <= 1, st.s.luat) })
		mark(p, st)
	else
		giveItem(p, st, item)
	end
	if K.chestStone(seed, name, p.UserId, bac, kieu) then
		giveStones(p, st, 1)
	end
	local id, count = K.chestItem(seed, name, p.UserId, kieu, #api.players() <= 1)
	if id then
		giveUse(p, st, id, count :: number)
	end
	if keyChests[name] then -- rương ai cũng mở được, chìa thì chỉ người mở đầu tiên lấy cho cả đội
		keyChests[name], keyGone[name] = nil, true
		local model = world:FindFirstChild(name)
		if model then
			model:SetAttribute("Chia", nil)
			local at = model.Neo.Position
			gainKey(at.X, at.Y - 3, at.Z)
		end
	end
end

local function onChapel(name: string, p: Player, st)
	if st.prayed[name] then
		return
	end
	if C.FLASKS + st.s.prayed >= K.MAX_FLASKS then -- không đọc st.mods.flasks: bậc khó đã trừ bớt ở đó
		say(p, "TB_NHA_DU")
		return
	end
	st.prayed[name] = true
	st.s.prayed += 1
	apply(p, st) -- Fight.setMods tự thêm 1 bình đầy khi số bình tối đa tăng
	say(p, "TB_NHA")
	remote:FireClient(p, "fx", { kind = "nguyen", name = name })
end

local function removeDrop(id: number)
	local d = drops[id]
	if d then
		drops[id] = nil
		d.model:Destroy()
		local i = table.find(dropOrder, id)
		if i then
			table.remove(dropOrder, i)
		end
	end
end

-- để 1 món xuống đất cạnh người, ai cũng nhặt được
local function dropItem(m, item)
	if #dropOrder >= MAX_DROPS then
		removeDrop(dropOrder[1])
	end
	local id = uid()
	local a = id * 2.4
	local x, z = m.x + math.cos(a) * 3, m.z + math.sin(a) * 3
	local model, neo = build("DoRoi", "DoRoi" .. id, CFrame.new(x, groundY(x, z, m.y), z), { Loai = "do", VuKhi = item.id, Bac = item.tier, Chat = item.chat })
	drops[id] = { model = model, item = item }
	table.insert(dropOrder, id)
	prompt(neo, 0, 9, function(p, st)
		local d = drops[id]
		if d then
			removeDrop(id)
			giveItem(p, st, d.item)
		end
	end)
	model.Parent = world
end

-- vũ khí quái rơi riêng cho 1 người: chỉ người đó thấy và nhặt được, để lâu thì mất
local function dropMine(p: Player, st, item, x: number, y: number, z: number)
	st.mine = st.mine or {}
	local mine = st.mine
	if #mine >= MINE_MAX then
		table.remove(mine, 1):Destroy()
	end
	local id = uid()
	local a = id * 2.4
	x, z = x + math.cos(a) * 2, z + math.sin(a) * 2
	local model, neo = build("DoRoi", "DoRoi" .. id, CFrame.new(x, groundY(x, z, y), z), { Loai = "do", VuKhi = item.id, Bac = item.tier, Chat = item.chat, Chu = p.UserId })
	table.insert(mine, model)
	local function gone()
		local i = table.find(mine, model)
		if i then
			table.remove(mine, i)
		end
		model:Destroy()
	end
	prompt(neo, 0, 10, function(who, wst)
		if wst == st and model.Parent then
			gone()
			giveItem(who, st, item)
		end
	end)
	model.Parent = world
	say(p, "DU_ROI")
	task.delay(MINE_SECS, gone)
end

local function removeBag(st)
	if st.bag then
		st.bag.model:Destroy()
		st.bag = nil
	end
end

local function dropBag(p: Player, st, n: number, x: number, y: number, z: number)
	removeBag(st) -- chết lần nữa khi chưa nhặt thì mất túi cũ
	local model, neo = build("TuiSang", "TuiSang" .. uid(), CFrame.new(x, groundY(x, z, y), z), { Loai = "tui", Chu = p.UserId, SoDom = n })
	st.bag = { model = model, souls = n }
	prompt(neo, 0, 10, function(who, wst)
		if wst == st and st.bag and st.bag.model == model then
			st.s.souls += n
			removeBag(st)
			mark(who, st)
			say(who, "TB_DOM", n)
			remote:FireClient(who, "fx", { kind = "tui", x = x, y = neo.Position.Y - 3, z = z })
		end
	end)
	model.Parent = world
end

-- Map 3: túi Đốm Sáng nằm chỗ ngập (sau(y) đúng) thì nổi lên bờ gần nhất. bo(x, z) trả về chỗ đó
function Loot.noiTui(sau: (number) -> boolean, bo: (number, number) -> Vector3?)
	for p, st in states do
		local bag = st.bag
		local neo = bag and bag.model:FindFirstChild("Neo")
		if neo and sau(neo.Position.Y - 3) then
			local at = bo(neo.Position.X, neo.Position.Z)
			if at then
				dropBag(p, st, bag.souls, at.X, at.Y, at.Z)
				say(p, "TB_TUI_NOI")
			end
		end
	end
	for _, h in homs do -- hòm boss cũng vậy
		if sau(h.y) then
			local at = bo(h.x, h.z)
			if at then
				Loot.doiHom(h, at.X, at.Y, at.Z)
			end
		end
	end
end

-- ===== lệnh từ client =====
local function int(v: any, lo: number, hi: number): boolean
	return type(v) == "number" and v >= lo and v <= hi and v % 1 == 0
end

local function takePending(st, id: any, kind: string)
	if type(id) == "number" then
		for i, w in st.pending do
			if w.id == id and w.kind == kind then
				return w, i
			end
		end
	end
	return nil, nil
end

local COMMANDS = {
	["san sang"] = function(p)
		Loot.sync(p)
	end,
	cam = function(p, st, slot)
		if int(slot, 1, K.SLOTS) and alive(p) and K.equip(st.s, slot) then
			apply(p, st)
		end
	end,
	bo = function(p, st, slot)
		local m = alive(p)
		if not m or not int(slot, 1, K.SLOTS) then
			return
		end
		local item = K.drop(st.s, slot)
		if item then
			dropItem(m, item)
			settle(p, st)
			apply(p, st)
		end
	end,
	len = function(p, st)
		local m = alive(p)
		if not m then
			return
		end
		local ok = false
		for _, b in bells do
			ok = ok or near(m, b.x, b.y, b.z, BELL_RANGE)
		end
		if ok and api.trust(p) and K.levelUp(st.s) then
			apply(p, st, true)
			Loot.sync(p)
			say(p, "TB_CAP", st.s.level)
			toAll("fx", { kind = "cap", userId = p.UserId })
		end
	end,
	chon = function(p, st, id, index)
		local w, i = takePending(st, id, "thuong")
		if not w or not int(index, 1, #w.options) then
			return
		end
		table.remove(st.pending, i)
		local o = w.options[index]
		if o.kind == "dom" then
			say(p, "TB_DOM", gainSouls(p, st, o.n))
		elseif o.kind == "bua" then
			table.insert(st.s.charms, { fx = o.fx, val = o.val })
			apply(p, st)
			remote:FireClient(p, "bua", o.fx, o.val)
		elseif o.kind == "luat" then -- chỉ đeo được 1 lá, lá cũ mất
			st.s.luat = o.id
			apply(p, st)
			remote:FireClient(p, "luat", o.id)
		else
			giveItem(p, st, o.item)
		end
		mark(p, st)
	end,
	thay = function(p, st, id, slot)
		local w, i = takePending(st, id, "thay")
		local m = alive(p)
		if not w or not m or not int(slot, 1, K.SLOTS) then
			return
		end
		local old = K.replace(st.s, slot, w.item)
		if old then
			table.remove(st.pending, i)
			dropItem(m, old)
			apply(p, st)
			sayItem(p, w.item)
		end
	end,
	mua = function(p, st, what, index)
		local m = alive(p)
		if not m or not cart or not st.shop or not near(m, cart.x, cart.y, cart.z, SHOP_RANGE) or not api.trust(p) then
			return
		end
		local ok, why = K.buy(st.s, st.shop, what, index)
		if ok then
			apply(p, st) -- bình mua thêm: Fight.setMods tự cho 1 bình đầy
			say(p, "TB_MUA")
			toAll("fx", { kind = "mua", x = cart.x, y = cart.y, z = cart.z })
		elseif why == "thieu" then
			say(p, "TB_THIEU")
		end
		Loot.sync(p)
	end,
	khong = function(p, st, id)
		local w, i = takePending(st, id, "thay")
		local m = alive(p)
		if w and m then
			table.remove(st.pending, i)
			dropItem(m, w.item)
			mark(p, st)
		end
	end,
}

-- mua ở lái buôn ngoài map. seen: món người đó đang thấy (LootLogic.goods)
COMMANDS.cho = function(p, st, index, seen)
	local m, c = alive(p), st.cho
	if not m or not c or not near(m, c.x, c.y, c.z, SHOP_RANGE) or not api.trust(p) then
		say(p, "DD_XA")
		return
	end
	local g, why = K.buyGoods(st.s, c.list, index, seen, keys)
	if not g then
		say(p, why == "thieu" and "TB_THIEU" or why == "max" and "D9_CHO_MAX" or why == "tui" and "D9_CHO_TUI" or why == "het" and "D9_CHO_HET" or "DD_REN_DOI")
	else
		if g.what == "do" then
			giveUse(p, st, g.id, g.n)
		elseif g.what == "da" then
			giveStones(p, st, 1)
		elseif g.what == "chia" then
			gainKey(m.x, m.y, m.z)
		elseif g.what == "bua" then
			table.insert(st.s.charms, { fx = g.fx, val = g.val })
			remote:FireClient(p, "bua", g.fx, g.val)
		else
			giveItem(p, st, g.item)
		end
		apply(p, st)
		say(p, "TB_MUA")
		toAll("fx", { kind = "mua", x = c.x, y = c.y, z = c.z })
	end
	Loot.sync(p)
end

-- bỏ hết 1 ô đồ dùng
COMMANDS["bo dung"] = function(p, st, slot, seen)
	if Dung.drop(st.s, slot, seen) then
		mark(p, st)
	end
end

local function onRemote(p: Player, name: any, a: any, b: any, c: any)
	local st = states[p]
	local fn = type(name) == "string" and COMMANDS[name]
	if st and fn and allow(st) then
		fn(p, st, a, b, c)
	end
end

-- ===== API cho bên tích hợp =====
function Loot.init(a)
	api = a
	world = Instance.new("Folder")
	world.Name = "DoTranDau"
	world.Parent = workspace
	remote = Instance.new("RemoteEvent")
	remote.Name = "DoCap"
	remote.OnServerEvent:Connect(onRemote)
	remote.Parent = api.net
	require(script.Parent.CaiDatKho).init(api.net) -- cài đặt, gợi ý đã học: đi nhờ ở đây vì phải có trước khi nhận người chơi
end

-- ngày mới: trụ chuông dùng lại được, túi chưa nhặt thì mất. Rương đã mở, nhà nguyện đã cầu thì hết cả trận
local function newDay(st)
	st.bell, st.shop, st.cho, st.elites, st.mine = {}, nil, nil, 0, nil
	removeBag(st)
end

-- trận mới: về tay trắng, chỉ còn mảnh kính đang đeo
local function fresh(st)
	local worn = st.s and st.s.kinh or {}
	st.s, st.pending = K.new(st.s and st.s.hero or Hero.DEFAULT), {}
	st.s.kinh = worn
	st.weapon, st.mods = nil, K.mods(st.s)
	st.opened, st.prayed, st.back = {}, {}, nil
	newDay(st)
end

function Loot.join(p: Player)
	if states[p] then
		return
	end
	local st = away[p.UserId]
	if st then
		away[p.UserId] = nil
		st.back = true -- còn đồ của trận này: đọc xong kho thì đừng đổi nhân vật, đổi là mất hết đồ
		st.weapon = nil -- người mới dựng lại: báo vũ khí đang cầm lần nữa
	else
		st = {}
		fresh(st)
	end
	st.s.nhua = nhua
	st.tokens, st.tokenAt, st.dirty = PER_SEC, api.clock(), false
	states[p] = st
	apply(p, st)
end

-- VaoLai: trận vừa đứng yên dt giây, trụ chuông không được hồi trong lúc đó
function Loot.doi(dt: number)
	for _, all in { states, away } do
		for _, st in all do
			for name in st.bell do
				st.bell[name] += dt
			end
		end
	end
end

function Loot.back(p: Player): boolean
	return states[p] ~= nil and states[p].back == true
end

function Loot.leave(p: Player)
	local st = states[p]
	if st then
		states[p] = nil
		away[p.UserId] = st -- túi Đốm Sáng vẫn nằm trên map, chỉ chủ nó nhặt được
	end
end

-- dọn đồ trên map. fn chạy cho từng người
local function sweep(fn)
	table.clear(bells)
	table.clear(drops)
	table.clear(dropOrder)
	table.clear(shops)
	table.clear(markets)
	table.clear(keyChests)
	cart, keyElite = nil, false
	for _, st in states do
		fn(st)
	end
	world:ClearAllChildren()
end

-- xóa cả trận
function Loot.clear()
	table.clear(homs)
	match += 1
	day, keys, te, nhua = 1, 0, 0, nil
	table.clear(keyGone)
	table.clear(away) -- túi của họ mất theo world:ClearAllChildren
	sweep(fresh)
end

-- sang ngày khác của cùng trận: cấp, đồ, bùa, bình, Đốm Sáng còn nguyên, kể cả của người vừa rời
local function turn(n: number)
	for _, h in homs do -- hòm boss chưa kịp mở: phần của người có mặt lúc hạ boss chuyển vào túi, không ai mất
		for id in h.cho do
			local p = game:GetService("Players"):GetPlayerByUserId(id)
			local st = p and states[p] or away[id]
			if st and not st.opened[h.name] then
				st.opened[h.name] = true
				table.insert(st.pending, h.mon(id, st))
			end
		end
	end
	table.clear(homs)
	day = n
	for _, st in away do
		newDay(st)
	end
	sweep(newDay)
end

local function refresh(gain: boolean?)
	for p, st in states do
		apply(p, st, gain)
		Loot.sync(p)
	end
end

-- co: tháp chuông có sẵn trong map
local function bell(name: string, at: CFrame, co: boolean?)
	local model, neo = build("TruChuong", name, at, { Loai = "tru" }, nil, co)
	table.insert(bells, { name = name, x = at.X, y = at.Y, z = at.Z })
	prompt(neo, 0.2, 13, function(p, st)
		onBell(name, p, st)
	end)
	model.Parent = world
end

-- rương ở chỗ đứng at. private = tên riêng, không lấy từ mốc trên map
local function chest(name: string, at: CFrame, bac: number, kieu: string?, key: boolean?, thap: string?, noi: string?, ok: ((any) -> boolean)?): Model
	local look = kieu and RUONG[kieu]
	local model, neo = build(look and artOf(look) and look or "Ruong", name, at, { Loai = "ruong", Bac = bac, Kieu = kieu, Chia = key or nil, An = ok and true or nil })
	keyChests[name] = key or nil
	prompt(neo, 0.35, 9, function(p, st, m)
		if ok and not ok(m) then
			say(p, "DD_XA")
			return
		end
		onChest(name, bac, p, st, kieu, thap, noi)
	end)
	model.Parent = world
	return model
end

-- ===== hòm boss để lại =====
-- Đứng tại chỗ boss ngã tới hết ngày, mỗi người mở nhận phần của mình đúng một lần (st.opened nhớ cả trận).
local function dungHom(h, x: number, y: number, z: number)
	if h.model then
		h.model:Destroy()
	end
	h.model = build(artOf("RuongQuy") and "RuongQuy" or "Ruong", h.name, CFrame.new(x, y, z) * CFrame.Angles(0, h.yaw, 0), { Loai = "ruong", Bac = h.bac, Kieu = "boss" })
	h.x, h.y, h.z = x, y, z
	function h.mo(p: Player, st)
		if st.opened[h.name] or not table.find(homs, h) then
			return
		end
		st.opened[h.name] = true
		remote:FireClient(p, "fx", { kind = "ruong", name = h.name, tier = h.bac })
		table.insert(st.pending, h.mon(p.UserId, st))
		mark(p, st)
	end
	prompt(h.model.Neo, 0.35, 10, h.mo)
	h.model.Parent = world
end

Loot.doiHom = dungHom

-- info = { name, x, y, z, xa = nửa bề ngang xác boss, bac, cho = { [UserId] = true } những người chắc chắn có phần, mon = (UserId, st) -> món chờ chọn }
function Loot.hom(info)
	local x, z, yaw, far = info.x, info.z, 0, math.huge
	for _, m in api.players() do -- hòm nằm ngoài xác boss, về phía người đứng gần nhất
		local dx, dz = m.x - info.x, m.z - info.z
		local d = math.sqrt(dx * dx + dz * dz)
		if not m.dead and d < far and d > 0.5 then
			local xa = info.xa + 2.5
			if math.abs(d - xa) < 4 then -- đừng dựng trúng người đang đứng: lệch sang bên
				dx, dz = dx * 0.5 - dz * 0.87, dz * 0.5 + dx * 0.87
			end
			far, x, z = d, info.x + dx / d * xa, info.z + dz / d * xa
			yaw = math.atan2(-(m.x - x), -(m.z - z))
		end
	end
	local y = groundY(x, z, info.y)
	ray.FilterDescendantsInstances = MatDat.list()
	local giua = Vector3.new(info.x, info.y + 2.5, info.z)
	if math.abs(y - info.y) > 4 or workspace:Raycast(giua, Vector3.new(x - info.x, 0, z - info.z) * 1.4, ray) then -- mép vực, tường: để ngay chỗ boss
		x, z = info.x, info.z
		y = groundY(x, z, info.y)
	end
	if Loot.uot and Loot.uot(y) then -- Map 3: chỗ đó đang có nước thì đặt lên bờ
		local at = Loot.bo(x, z)
		if at then
			x, y, z = at.X, at.Y, at.Z
		end
	end
	local h = { name = info.name, yaw = yaw, bac = math.clamp(info.bac, 1, 3), cho = info.cho, mon = info.mon }
	table.insert(homs, h)
	dungHom(h, x, y, z)
	for p in states do
		say(p, "TB_HOM_BOSS")
	end
	return h
end

-- phần thưởng boss nhỏ, boss ngoài map (CanhGac): options(UserId) là danh sách món cho sẵn
function Loot.homBoss(name: string, info, bac: number, cho, options: (number) -> any)
	return Loot.hom({ name = "HomBoss_" .. name, x = info.x, y = info.y, z = info.z, xa = info.xa, bac = bac, cho = cho, mon = function(id: number)
		return { id = uid(), kind = "thuong", options = options(id), tua = "D9_CHON_BOSS" }
	end })
end

-- n = ngày thứ mấy. Ngày 1 là trận mới, từ ngày 2 thì giữ mọi thứ đang có
function Loot.start(newSeed: number, moc: Folder, n: number?)
	if (n or 1) > 1 then
		turn(n :: number)
	else
		Loot.clear()
	end
	seed = newSeed
	matchSeed = (n or 1) > 1 and matchSeed or newSeed
	for _, part in moc:GetChildren() do
		local name = part.Name
		if part:IsA("BasePart") then
			if name:match("^TruChuong%d+$") then
				bell(name, upright(part), R.MAP ~= 3) -- Map 3 chưa vẽ sẵn trụ: dựng trụ của trại nghỉ
			elseif name:match("^Ruong%d+$") then
				local bac = part:GetAttribute("Bac")
				bac = math.min(3, (type(bac) == "number" and bac or 1) + day - 1 + Loot.ruong)
				local kieu = part:GetAttribute("Kieu")
				kieu = K.CHEST[kieu] and kieu or "go"
				local key = not keyGone[name] and K.chestKey(matchSeed, name, kieu)
				chest(name, upright(part), bac, kieu, key, nil, part:GetAttribute("Chat"))
			elseif name:match("^NhaNguyen%d+$") then
				-- lời nhắc nằm trước bàn thờ: phải đi vào trong mới cầu nguyện được
				local model, neo = build("NhaNguyen", name, upright(part), { Loai = "nha" }, CFrame.new(0, 3, R.MAP == 3 and 0 or R.MAP == 2 and 4 or 11), true) -- bàn thờ của nhà nguyện Map 1 ở sâu 16, miếu Map 2 thì nông, miếu Map 3 bốn mặt trống
				prompt(neo, 0.6, 8.5, function(p, st)
					onChapel(name, p, st)
				end)
				model.Parent = world
			end
		end
	end
	refresh()
end

-- trại nghỉ: 1 trụ chuông + 1 xe lái buôn, không có gì khác
function Loot.camp(newSeed: number, n: number, tru: CFrame, xe: CFrame)
	turn(n)
	seed = newSeed
	bell("TruChuong1", tru)
	cart = { x = xe.X, y = xe.Y, z = xe.Z }
	local model, neo = build("XeHang", "XeHang", xe, { Loai = "buon" }, CFrame.new(0, 3, -4))
	prompt(neo, 0, 12, onCart)
	model.Parent = world
	refresh()
end

-- hạ boss đêm n: ai có mặt cũng nhận Đốm Sáng ngay, món chọn 1 trong 3 nằm trong hòm chỗ boss ngã. Hết bình minh chưa mở thì phần đó tự vào túi
-- them: đã dâng Vật Tế, thêm một món để chọn
function Loot.nightWon(n: number, them: boolean?)
	local cho, ofSeed = {}, seed
	for p, st in states do
		cho[p.UserId] = true
		say(p, "TB_DOM", gainSouls(p, st, K.NIGHT_SOULS[n] or 0))
		mark(p, st)
	end
	local _, boss = require(script.Parent.Fight).debug()
	local tam = workspace:GetAttribute("TamSan") or Vector3.zero
	Loot.hom({ name = "HomDem" .. n, x = tam.X + (boss and boss.x or 0), y = tam.Y, z = tam.Z + (boss and boss.z or 0), xa = boss and boss.cfg and boss.cfg.RADIUS or 3, bac = 3, cho = cho, mon = function(id: number, st)
		return { id = uid(), kind = "thuong", dem = n, options = K.nightReward(ofSeed, n, id, them, st.s.luat) }
	end })
end

-- hiệu ứng của các mảnh kính đang đeo
function Loot.setKinh(p: Player, list)
	local st = states[p]
	if st then
		st.s.kinh = list
		apply(p, st, true)
	end
end

-- đổi nhân vật (chỉ ở sảnh, lúc chưa có đồ): cầm lại vũ khí khởi đầu của người đó
function Loot.setHero(p: Player, id: string)
	local st = states[p]
	if st and st.s.hero ~= id and Hero.get(id) then
		local worn = st.s.kinh
		st.s = K.new(id)
		st.s.kinh = worn
		apply(p, st, true)
	end
end

function Loot.step(_now: number, _dt: number) end -- mọi thứ chạy theo sự kiện, giữ hàm cho đủ hợp đồng

-- info = { id, kind, elite, bac, x, y, z, by }
function Loot.mobDead(info)
	local base = info.dom or K.mobSouls(info.kind, info.elite, info.bac)
	if not info.dom and not info.rieng then -- quái trại: đội đông thì trại thêm quân, nên mỗi con chia bớt
		local dom = TraiLon.DOM
		base = math.floor(base * dom[math.clamp(#api.players(), 1, #dom)] + 0.5)
	end
	for p, st in states do
		gainSouls(p, st, base)
	end
	local killer = info.by and states[info.by]
	if killer then
		killer.s.kills += 1
		if killer.mods.heal > 0 then
			api.heal(info.by, killer.mods.heal)
		end
	end
	if info.rieng then
		return -- quái gọi riêng (canh mộ, sự kiện): bên gọi tự phát thưởng
	end
	if info.elite and keyElite then
		keyElite = false
		gainKey(info.x, info.y, info.z)
	end
	if require(ReplicatedStorage.Shared.MobConfig).KINDS[info.kind].ruong then -- cõng rương trên lưng
		Loot.gay({ x = info.x, y = info.y, z = info.z, khoa = info.khoa, id = info.id, bac = info.bac, con = 9 })
	end
	if not info.elite then -- quái thường: ai ở gần cũng bốc riêng
		local mates = api.players()
		for _, m in mates do
			local st = states[m.player]
			if st and not m.dead and (m.x - info.x) ^ 2 + (m.z - info.z) ^ 2 <= K.DROP_RANGE ^ 2 then
				local d = K.mobDrop(seed, info.khoa or info.id, m.player.UserId, info.bac, #mates <= 1)
				if d and d.kind == "vukhi" then
					dropMine(m.player, st, d.item, info.x, info.y, info.z)
				elseif d then
					giveUse(m.player, st, d.id, d.n)
				end
			end
		end
	else
		for _, m in api.players() do
			local st = states[m.player]
			local close = (m.x - info.x) ^ 2 + (m.z - info.z) ^ 2 <= K.PICK_RANGE ^ 2
			if st and (m.player == info.by or not m.dead and close) then
				table.insert(st.pending, { id = uid(), kind = "thuong", options = K.reward(seed, info.khoa or info.id, m.player.UserId, info.bac) })
				st.elites += 1
				if K.eliteStone(seed, st.elites, m.player.UserId) then
					giveStones(m.player, st, 1)
				end
				mark(m.player, st)
			end
		end
	end
end

-- boss nhỏ bị đánh gãy nanh, gạc: ai ở gần cũng được một món riêng rơi ngay chỗ nó
function Loot.gay(info)
	for _, m in api.players() do
		local st = states[m.player]
		if st and not m.dead and (m.x - info.x) ^ 2 + (m.z - info.z) ^ 2 <= K.PICK_RANGE ^ 2 then
			dropMine(m.player, st, K.gay(seed, info.khoa or info.id, info.con, m.player.UserId, info.bac), info.x, info.y, info.z)
		end
	end
end

-- cả đội được 1 Vật Tế (boss ngoài map ngã ở x, y, z). Đang giữ đủ rồi thì mỗi người nhận Đốm Sáng
function Loot.gainTe(x: number, y: number, z: number)
	if te >= TE.max then
		for p, st in states do
			say(p, "TB_TE_DU", gainSouls(p, st, TE.dom))
		end
		return
	end
	te += 1
	for p, st in states do
		mark(p, st)
		say(p, "TB_TE")
	end
	toAll("fx", { kind = "chia", x = x, y = y, z = z })
end

function Loot.useTe(): boolean
	if te < 1 then
		return false
	end
	te -= 1
	for p, st in states do
		mark(p, st)
	end
	return true
end

-- cả đội nhận một phúc lành (server/CoQuanRung), giữ tới hết trận
function Loot.sap(id: string)
	nhua = id
	for _, st in away do
		st.s.nhua = id
	end
	for p, st in states do
		local was = st.mods.hpMax
		st.s.nhua = id
		apply(p, st, true)
		api.heal(p, math.max(0, st.mods.hpMax - was))
		local f = api.fighter(p)
		if f and id == "am" and not f.dead then
			api.setFlasks(p, math.min(st.mods.flasks, f.flasks + 1))
		end
	end
end

function Loot.te(): number
	return te
end

-- ===== cho DiaDiem, SuKien =====
-- mở bảng chọn 1 trong 3 cho từng người. bac 1..3 như đội trưởng, 4 thì hơn hẳn. Đang bận thì món chờ trong túi
function Loot.reward(players: { Player }, from: number, bac: number, rieng: boolean?) -- rieng: chỗ khó, có thể ra đồ riêng của map
	for _, p in players do
		local st = states[p]
		if st then
			local id = uid()
			table.insert(st.pending, { id = id, kind = "thuong", options = rieng and K.rieng(K.gift(from, id, p.UserId, bac), K.rng(from, "rieng", id, p.UserId), st.s.luat, true) or K.gift(from, id, p.UserId, bac) })
			mark(p, st)
		end
	end
end

-- bảng chọn với danh sách món cho sẵn (LootLogic.prize, rack, tomb, charmPick). tua: khóa chữ làm tiêu đề bảng
function Loot.offer(p: Player, options, tua: string?)
	local st = states[p]
	if st then
		table.insert(st.pending, { id = uid(), kind = "thuong", options = options, tua = tua })
		mark(p, st)
	end
end

-- cho đồ dùng
function Loot.use(p: Player, id: string, n: number): number
	local st = states[p]
	return st and giveUse(p, st, id, n) or 0
end

-- trạng thái đồ của người này (bảng của LootLogic). Sửa xong gọi Loot.changed
function Loot.state(p: Player)
	return states[p] and states[p].s
end

-- mở bảng hàng của 1 lái buôn ngoài map. Hàng riêng từng người, mỗi ngày một mới
function Loot.market(p: Player, name: string, hiem: boolean, x: number, y: number, z: number)
	local st = states[p]
	if not st then
		return
	end
	markets[name] = markets[name] or {}
	local list = markets[name][p.UserId] or K.market(seed, name, p.UserId, hiem, math.min(2, day), #api.players() <= 1)
	markets[name][p.UserId] = list
	st.cho = { name = name, hiem = hiem, x = x, y = y, z = z, list = list }
	Loot.sync(p)
	remote:FireClient(p, "mo", "cho")
end

function Loot.seed(): (number, number) -- của ngày, của trận
	return seed, matchSeed
end

function Loot.stone(p: Player, n: number)
	local st = states[p]
	if st and n > 0 then
		giveStones(p, st, n)
	end
end

function Loot.souls(p: Player, n: number)
	local st = states[p]
	if st and n > 0 then
		say(p, "TB_DOM", gainSouls(p, st, n))
	end
end

-- đặt 1 rương ở đây, mỗi người mở được 1 lần, hết ngày tự mất
function Loot.chest(x: number, y: number, z: number, bac: number): Model
	return chest("RuongRieng" .. uid(), CFrame.new(x, groundY(x, z, y), z), math.clamp(bac, 1, 3))
end

-- rương phòng ẩn, đứng đúng chỗ at (chân rương). Mỗi người mở 1 lần cả trận như rương trên map. ok(người) = false thì không mở: đang đứng bên kia vách
function Loot.hidden(name: string, at: CFrame, bac: number, kieu: string, ok: (any) -> boolean): Model
	kieu = K.CHEST[kieu] and kieu or "go"
	return chest(name, at, bac, kieu, not keyGone[name] and K.chestKey(matchSeed, name, kieu), nil, nil, ok)
end

-- dựng 1 đồ vật lớn trong thư mục into, mặt trước quay theo yaw (độ). Trả về hình, chỗ gắn lời nhắc, chỗ chân chạm đất
function Loot.place(into: Instance, kind: string, name: string, x: number, y: number, z: number, yaw: number, attrs, neoAt: CFrame, bare: boolean?): (Model, BasePart, Vector3)
	local at = Vector3.new(x, groundY(x, z, y), z)
	local model, neo = build(kind, name, CFrame.new(at) * CFrame.Angles(0, math.rad(yaw), 0), attrs, neoAt, bare)
	model.Parent = into
	return model, neo, at
end

Loot.prompt = prompt

-- lệnh từ client do phần khác xử lý: fn(p, st, a, b)
function Loot.command(name: string, fn)
	COMMANDS[name] = fn
end

function Loot.say(p: Player, key: string, ...: any)
	say(p, key, ...)
end

function Loot.tell(p: Player, name: string, ...: any)
	remote:FireClient(p, name, ...)
end

function Loot.fx(d)
	toAll("fx", d)
end

function Loot.team()
	return api.players()
end

-- vừa đổi đồ của người này từ bên ngoài: tính lại chỉ số
function Loot.changed(p: Player)
	local st = states[p]
	if st then
		apply(p, st)
	end
end

function Loot.useKey(): boolean
	if keys < 1 then
		return false
	end
	setKeys(keys - 1)
	return true
end

function Loot.backKey() -- mở không được thì trả lại
	setKeys(math.min(K.MAX_KEYS, keys + 1))
end

function Loot.keys(): number
	return keys
end

-- tên các rương từ bậc này trở lên trên map hôm nay, xếp theo tên cho lần nào cũng như nhau
function Loot.chestNames(bac: number): { string }
	local out = {}
	for _, m in world:GetChildren() do
		if m:GetAttribute("Loai") == "ruong" and (m:GetAttribute("Bac") or 1) >= bac then
			table.insert(out, m.Name)
		end
	end
	table.sort(out)
	return out
end

-- giấu thêm chìa của hôm nay: ở đội trưởng bị hạ đầu tiên, và trong rương tên này (bài test dùng). Chìa theo rương thì Loot.start tự chia
function Loot.hideKeys(name: string?, elite: boolean)
	keyElite = elite
	local new = name and world:FindFirstChild(name)
	if new then
		keyChests[name] = true
		new:SetAttribute("Chia", true)
	end
end

function Loot.died(p: Player, x: number, y: number, z: number)
	local st = states[p]
	if not st then
		return
	end
	local lost = K.die(st.s)
	if lost > 0 then
		dropBag(p, st, lost, x, y, z)
		say(p, "TB_CHET", st.s.level, lost)
	else
		say(p, "TB_CHET_KHONG", st.s.level)
	end
	apply(p, st)
end

function Loot.nextWeapon(p: Player)
	local st = states[p]
	local slot = st and K.nextSlot(st.s)
	if slot and alive(p) and K.equip(st.s, slot) then
		apply(p, st)
		sayItem(p, st.s.weapons[slot], true)
	end
end

function Loot.summary(p: Player)
	local st = states[p]
	if not st then
		return { level = 1, souls = 0, kills = 0, weapons = {} }
	end
	return { level = st.s.level, souls = st.s.souls, kills = st.s.kills, weapons = table.clone(st.s.weapons) }
end

function Loot.nearestBell(x: number, z: number, ok: ((number, number, number) -> boolean)?)
	local best, dist = nil, math.huge
	for _, b in bells do
		local d = (b.x - x) ^ 2 + (b.z - z) ^ 2
		if d < dist and (not ok or ok(b.x, b.z, b.y)) then
			best, dist = { x = b.x, y = b.y, z = b.z }, d
		end
	end
	return best
end

-- cho autotest
function Loot.debug()
	return states, bells, drops, homs
end
function Loot.moHom(p: Player) -- cho bài thử: mở mọi hòm boss như lúc đứng cạnh giữ nút
	for _, h in homs do
		h.mo(p, states[p])
	end
end

function Loot.give(p: Player, souls: number?, item: any?)
	local st = states[p]
	if st and souls then
		st.s.souls += souls
		mark(p, st)
	end
	if st and item then
		giveItem(p, st, item)
	end
end

return Loot
