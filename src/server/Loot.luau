-- Đồ, Đốm Sáng, lên cấp, đồ vật trên map (rương, trụ chuông, nhà nguyện, túi rơi, xe lái buôn). Server quyết định hết,
-- client chỉ gửi "muốn làm gì". Luật thuần ở shared/LootLogic + LevelLogic. API xem docs/hop-dong-buoc-2.md.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local K = require(Shared.LootLogic)
local Hero = require(Shared.NhanVat)

local Loot = { onWeapon = nil, onBell = nil } -- gán từ ngoài: onWeapon(player, weaponId), onBell(player) = vừa dùng trụ chuông

local BELL_CD = 20 -- mỗi trụ mỗi người: chừng này giây mới hồi bình lại
local BELL_RANGE = 18 -- đứng trong khoảng này mới lên cấp được
local SHOP_RANGE = 18 -- như trên, với xe lái buôn
local REACH = 16 -- server chấp nhận bấm prompt từ khoảng này
local MAX_DROPS = 24
local PER_SEC = 10 -- số lệnh mỗi giây mỗi người

local api, remote, world
local states = {} -- [player] = { s, mods, opened, prayed, bell, pending, bag, tokens, tokenAt, dirty }
local away = {} -- [UserId] = trạng thái của người vừa rời, vào lại cùng trận thì trả đủ. Sang trận mới thì xóa
local bells = {} -- { name, x, y, z }
local drops, dropOrder = {}, {} -- đồ nằm dưới đất ai nhặt cũng được
local match, seed, nextId = 0, 0, 0
local day = 1
local cart = nil -- chỗ xe lái buôn { x, y, z }, chỉ có ở trại nghỉ
local shops = {} -- [UserId] = hàng của người đó. Theo UserId để rời ra vào lại không có hàng mới

local function uid(): number
	nextId += 1
	return nextId
end

-- ===== gửi client =====
local function snapshot(st)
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
		charms = s.charms, kinh = s.kinh, prayed = s.prayed, shop = st.shop, opened = opened, chapels = prayed, pending = st.pending,
	}
end

function Loot.sync(p: Player)
	local st = states[p]
	if st and remote then
		st.dirty = false
		remote:FireClient(p, "tt", snapshot(st))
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

local function gainSouls(p: Player, st, n: number): number
	n = math.floor(n * st.mods.souls + 0.5)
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
}
local FILE = { XeHang = "DoVatMoi" } -- còn lại nằm trong DoVat
local ray = RaycastParams.new()
ray.FilterType = Enum.RaycastFilterType.Include

local function groundY(x: number, z: number, from: number): number -- from: độ cao áng chừng của chỗ đứng
	local list = {}
	local map = workspace:FindFirstChild("BanDo")
	for _, f in { map and (map:FindFirstChild("Hinh") or map), workspace:FindFirstChild("SanDau"), workspace:FindFirstChild("Terrain") } do
		table.insert(list, f)
	end
	ray.FilterDescendantsInstances = list
	local hit = workspace:Raycast(Vector3.new(x, from + 4, z), Vector3.new(0, -60, 0), ray)
	return hit and hit.Position.Y or from
end

-- mẫu có chân ở gốc toạ độ (y = 0), dời cả khối tới at
local function build(kind: string, name: string, at: CFrame, attrs, neoAt: CFrame?)
	local art = ReplicatedStorage:FindFirstChild("DoHoa")
	art = art and art:FindFirstChild(FILE[kind] or "DoVat")
	local src = art and art:FindFirstChild(kind)
	local m = Instance.new("Model")
	m.Name = name
	if src and src:IsA("PVInstance") then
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

local function prompt(neo: BasePart, hold: number, range: number, fn: (Player, any, any) -> ())
	local at = neo.Position
	local pr = Instance.new("ProximityPrompt")
	pr.ActionText, pr.ObjectText = "...", "" -- client tự đặt chữ theo thứ tiếng
	pr.KeyboardKeyCode, pr.GamepadKeyCode = Enum.KeyCode.E, Enum.KeyCode.ButtonX
	pr.HoldDuration, pr.MaxActivationDistance, pr.RequiresLineOfSight = hold, range, false
	pr.Triggered:Connect(function(p)
		local st = states[p]
		if not st or not neo.Parent or not allow(st) then
			return
		end
		local m = alive(p)
		if m and near(m, at.X, at.Y - 3, at.Z, REACH) and api.trust(p) then -- vừa nhảy cóc tới thì không tính
			fn(p, st, m)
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

local function onChest(name: string, bac: any, p: Player, st)
	if st.opened[name] then
		return
	end
	st.opened[name] = true
	local item, n = K.chest(seed, name, p.UserId, bac)
	say(p, "TB_DOM", gainSouls(p, st, n))
	remote:FireClient(p, "fx", { kind = "ruong", name = name, tier = item.tier })
	giveItem(p, st, item)
end

local function onChapel(name: string, p: Player, st)
	if st.prayed[name] then
		return
	end
	if st.mods.flasks >= K.MAX_FLASKS then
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
	local model, neo = build("DoRoi", "DoRoi" .. id, CFrame.new(x, groundY(x, z, m.y), z), { Loai = "do", VuKhi = item.id, Bac = item.tier })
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
		if o.kind == "bua" then
			table.insert(st.s.charms, { fx = o.fx, val = o.val })
			apply(p, st)
			remote:FireClient(p, "bua", o.fx, o.val)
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

local function onRemote(p: Player, name: any, a: any, b: any)
	local st = states[p]
	local fn = type(name) == "string" and COMMANDS[name]
	if st and fn and allow(st) then
		fn(p, st, a, b)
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
end

-- ngày mới: rương, nhà nguyện, trụ chuông dùng lại được, túi chưa nhặt thì mất
local function newDay(st)
	st.opened, st.prayed, st.bell, st.shop = {}, {}, {}, nil
	removeBag(st)
end

-- trận mới: về tay trắng, chỉ còn mảnh kính đang đeo
local function fresh(st)
	local worn = st.s and st.s.kinh or {}
	st.s, st.pending = K.new(st.s and st.s.hero or Hero.DEFAULT), {}
	st.s.kinh = worn
	st.weapon, st.mods = nil, K.mods(st.s)
	newDay(st)
end

function Loot.join(p: Player)
	if states[p] then
		return
	end
	local st = away[p.UserId]
	if st then
		away[p.UserId] = nil
		st.weapon = nil -- người mới dựng lại: báo vũ khí đang cầm lần nữa
	else
		st = {}
		fresh(st)
	end
	st.tokens, st.tokenAt, st.dirty = PER_SEC, api.clock(), false
	states[p] = st
	apply(p, st)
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
	cart = nil
	for _, st in states do
		fn(st)
	end
	world:ClearAllChildren()
end

-- xóa cả trận
function Loot.clear()
	match += 1
	day = 1
	table.clear(away) -- túi của họ mất theo world:ClearAllChildren
	sweep(fresh)
end

-- sang ngày khác của cùng trận: cấp, đồ, bùa, bình, Đốm Sáng còn nguyên, kể cả của người vừa rời
local function turn(n: number)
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

local function bell(name: string, at: CFrame)
	local model, neo = build("TruChuong", name, at, { Loai = "tru" })
	table.insert(bells, { name = name, x = at.X, y = at.Y, z = at.Z })
	prompt(neo, 0.2, 13, function(p, st)
		onBell(name, p, st)
	end)
	model.Parent = world
end

-- n = ngày thứ mấy. Ngày 1 là trận mới, từ ngày 2 thì giữ mọi thứ đang có
function Loot.start(newSeed: number, moc: Folder, n: number?)
	if (n or 1) > 1 then
		turn(n :: number)
	else
		Loot.clear()
	end
	seed = newSeed
	for _, part in moc:GetChildren() do
		local name = part.Name
		if part:IsA("BasePart") then
			if name:match("^TruChuong%d+$") then
				bell(name, upright(part))
			elseif name:match("^Ruong%d+$") then
				local bac = part:GetAttribute("Bac")
				bac = math.min(3, (type(bac) == "number" and bac or 1) + day - 1)
				local model, neo = build("Ruong", name, upright(part), { Loai = "ruong", Bac = bac })
				prompt(neo, 0.35, 9, function(p, st)
					onChest(name, bac, p, st)
				end)
				model.Parent = world
			elseif name:match("^NhaNguyen%d+$") then
				-- lời nhắc nằm trước bàn thờ: phải đi vào trong mới cầu nguyện được
				local model, neo = build("NhaNguyen", name, upright(part), { Loai = "nha" }, CFrame.new(0, 3, 4))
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

-- hạ boss đêm n: ai có mặt cũng nhận Đốm Sáng và chọn 1 trong 3, chưa chọn thì món vẫn chờ trong túi
function Loot.nightWon(n: number)
	for p, st in states do
		say(p, "TB_DOM", gainSouls(p, st, K.NIGHT_SOULS[n] or 0))
		table.insert(st.pending, { id = uid(), kind = "thuong", dem = n, options = K.nightReward(seed, n, p.UserId) })
		mark(p, st)
	end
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
	local base = K.mobSouls(info.kind, info.elite, info.bac)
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
	if info.elite then
		for _, m in api.players() do
			local st = states[m.player]
			local close = (m.x - info.x) ^ 2 + (m.z - info.z) ^ 2 <= K.PICK_RANGE ^ 2
			if st and (m.player == info.by or not m.dead and close) then
				table.insert(st.pending, { id = uid(), kind = "thuong", options = K.reward(seed, info.id, m.player.UserId, info.bac) })
				mark(m.player, st)
			end
		end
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

function Loot.nearestBell(x: number, z: number, ok: ((number, number) -> boolean)?)
	local best, dist = nil, math.huge
	for _, b in bells do
		local d = (b.x - x) ^ 2 + (b.z - z) ^ 2
		if d < dist and (not ok or ok(b.x, b.z)) then
			best, dist = { x = b.x, y = b.y, z = b.z }, d
		end
	end
	return best
end

-- cho autotest
function Loot.debug()
	return states, bells, drops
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
