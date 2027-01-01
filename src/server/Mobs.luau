-- Quái ban ngày phía server: giữ vị trí bằng số, dò địa hình bằng raycast thưa, gửi cho client. Luật ở Shared/MobLogic.
-- Run gọi init / start / step / clear. Fight gọi hit khi người chơi chém. DiaDiem, SuKien gọi spawn / remove cho quái riêng.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage").Shared
local M = require(Shared.MobConfig)
local L = require(Shared.MobLogic)
local DoKho = require(Shared.DoKhoLogic)
local Chat = require(Shared.ChatLogic)
local VK = require(Shared.Weapons)
local MatDat = require(Shared.MatDat)
local KhoHinh = require(script.Parent.KhoHinh)

local Mobs = { onDead = nil, onHit = nil, onBay = nil, onGay = nil, onTo = nil, tat = nil, mu = nil, onDay = nil, onDoc = nil, vuKhi = nil } -- onDay(người, stud mỗi giây, giây): sắp bị đẩy hay hút đi. onDoc(người): phi tiêu vừa ngấm độc. onBay(người, giây chậm): giẫm bẫy. tat(x, z): vùng này Mắt Than đã dập. onHit(tin "mobHit"): Fight gán, để báo độc ăn dần
local api = nil
local world = L.world(1)
local evTin: RemoteEvent, evNhip: UnreliableRemoteEvent
local sendAt, slowBeat = 0, 0
local askedAt = {} -- [player] = lần xin danh sách gần nhất
local warned = false
local baits = {} -- đầu lâu mồi đang nằm dưới đất: { key, x, y, z, tam, till }

local KIND = {}
for i, k in M.ORDER do
	KIND[k] = i
end

-- ===== địa hình =====
local solid = RaycastParams.new()
solid.FilterType = Enum.RaycastFilterType.Include
solid.RespectCanCollide = true
solid.IgnoreWater = true
local overlap = OverlapParams.new()
overlap.FilterType = Enum.RaycastFilterType.Include
overlap.RespectCanCollide = true
local flat = false -- không có map: coi như sân phẳng, không tường

local env = {
	rand = function(): number
		return api.rand()
	end,
}
function env.tat(x: number, z: number): boolean
	return Mobs.tat ~= nil and Mobs.tat(x, z)
end
-- trời mù: người đứng đây thì quái nhìn được mấy phần tầm (CoQuanRung gán lúc Gió Đổi Chiều)
function env.mu(p): number
	return Mobs.mu and Mobs.mu(p) or 1
end
function env.ground(x: number, z: number, y: number): number?
	if flat then
		return y
	end
	local hit = workspace:Raycast(Vector3.new(x, y + 5, z), Vector3.new(0, -18, 0), solid)
	return hit and hit.Position.Y
end
-- quét khối cầu nhỏ ngang hông để không lách qua khe hẹp hơn thân. Mặt thoải thì không phải tường
function env.wall(x: number, y: number, z: number, dx: number, dz: number, dist: number): (number?, number?, number?)
	if flat then
		return nil
	end
	local from, dir, pad = Vector3.new(x, y + 2.5, z), Vector3.new(dx, 0, dz) * dist, 0.7
	local hit = workspace:Spherecast(from, pad, dir, solid)
	if not hit or hit.Normal.Y > 0.6 then
		return nil
	end
	local n = Vector3.new(hit.Normal.X, 0, hit.Normal.Z)
	n = n.Magnitude > 0.05 and n.Unit or Vector3.new(-dx, 0, -dz)
	return hit.Distance + pad, n.X, n.Z
end
function env.see(x1: number, y1: number, z1: number, x2: number, y2: number, z2: number): boolean
	if flat then
		return true
	end
	local from = Vector3.new(x1, y1 + 3.4, z1)
	return workspace:Raycast(from, Vector3.new(x2, y2 + 3.4, z2) - from, solid) == nil
end
function env.shot(x: number, y: number, z: number, dx: number, dy: number, dz: number, dist: number): number
	if flat then
		return dist
	end
	-- dist đo theo mặt phẳng, tia thì nghiêng theo dy
	local v = Vector3.new(dx, dy, dz) * dist
	local hit = workspace:Raycast(Vector3.new(x, y + 3.4, z), v, solid)
	return hit and dist * hit.Distance / v.Magnitude or dist
end
function env.clear(x: number, y: number, z: number, r: number): boolean
	return flat or #workspace:GetPartBoundsInRadius(Vector3.new(x, y + r + 1, z), r, overlap) == 0
end

local function readMap()
	local list = MatDat.list({ "KhamPha" }) -- lò rèn, cửa cơ quan dựng sau trong thư mục DiaDiem vẫn tính là tường
	solid.FilterDescendantsInstances = list
	overlap.FilterDescendantsInstances = list
	flat = not (workspace:FindFirstChild("Map1") or workspace:FindFirstChild("Map2") or workspace:FindFirstChild("Map3"))
end

-- ===== mạng =====
local function near(x: number, z: number, fn: (any) -> ())
	for _, p in api.players() do
		if (p.x - x) ^ 2 + (p.z - z) ^ 2 <= M.SEND_RANGE ^ 2 then
			fn(p.player)
		end
	end
end

local function tell(m, name: string, ...: any)
	local pack = table.pack(...)
	near(m.x, m.z, function(p)
		evTin:FireClient(p, name, m.id, table.unpack(pack, 1, pack.n))
	end)
end

local function cm(v: number): number
	return math.round(v * 100) / 100
end

local function rowOf(m)
	return { m.id, KIND[m.kind], m.elite, cm(m.x), cm(m.y), cm(m.z), cm(m.yaw), cm(m.hp / m.maxHp), m.bac, m.sot }
end

local function bayRow(o)
	return { o.id, cm(o.x), cm(o.y), cm(o.z), o.len, o.till }
end

local function roster()
	local out = {}
	for _, m in world.mobs do
		table.insert(out, rowOf(m))
	end
	return out
end

-- danh sách đầy đủ: client thay hết những gì đang có
function Mobs.sync(player: Player)
	evTin:FireClient(player, "ds", roster())
	for _, o in world.bay do
		evTin:FireClient(player, "bay", bayRow(o))
	end
end

local function sendBeat(now: number)
	slowBeat += 1
	local all = slowBeat % 12 == 0 -- mỗi giây 1 lần gửi cả con đang ngủ, phòng client lệch chỗ
	local awake = world.active
	if all then
		awake = {}
		for _, m in world.mobs do
			table.insert(awake, m)
		end
	end
	if #awake == 0 then
		return
	end
	for _, p in api.players() do
		local list = {}
		for _, m in awake do
			if m.state ~= "dead" and (m.x - p.x) ^ 2 + (m.z - p.z) ^ 2 <= M.SEND_RANGE ^ 2 then
				table.insert(list, m)
			end
		end
		if #list > 0 then
			evNhip:FireClient(p.player, L.pack(list, now))
		end
	end
end

-- ===== sự kiện từ bộ não =====
local handle

local function parried(m, player: Player, now: number, x: number, z: number)
	if world.mobs[m.id] == m then
		local _, ev = L.hurt(world, m, 0, M.PARRY_POISE, now, player, x, z, env)
		handle(ev, m, player)
	end
end

local tieu = {} -- [người] = phi tiêu đang dính: { n, till, doc = độc tới lúc, at = nhịp kế }
local function dayNguoi(p: Player, dx: number, dz: number, nhanh: number, giay: number)
	if Mobs.onDay then
		Mobs.onDay(p, nhanh, giay)
	end
	evTin:FireClient(p, "day", dx, dz, nhanh, giay)
end

-- độc của phi tiêu ăn dần
local function ngamDoc(now: number)
	if next(tieu) == nil then
		return
	end
	for _, q in api.players() do -- gục rồi thì hết độc
		if q.dead then
			tieu[q.player] = nil
		end
	end
	for p, t in tieu do
		local giai = p:GetAttribute("Dung_giaidoc")
		if p.Parent == nil or giai and now < giai then
			tieu[p] = nil
		elseif now < t.doc + 0.5 and now >= t.at then
			t.at += 1
			api.hurt(p, t.o.dau, "doc")
		elseif now > t.till and now > t.doc + 0.5 then
			tieu[p] = nil
		end
	end
end

-- đẩy người ra xa m chừng d stud (d âm: lôi lại gần, dừng cách m 6 stud). Dừng trước mép: đất phía sau tụt xuống, ngập nước hay có tường thì đẩy ngắn lại, không ai bị hất khỏi cầu
local function dayRa(p: Player, m, d: number)
	local root = p.Character and p.Character.PrimaryPart
	if not root then
		return
	end
	local v = (root.Position - Vector3.new(m.x, root.Position.Y, m.z)) * Vector3.new(1, 0, 1)
	if d < 0 then
		v, d = -v, math.min(-d, v.Magnitude - 6)
	end
	v = v.Magnitude > 0.1 and v.Unit or Vector3.new(0, 0, 1)
	local y = env.ground(root.Position.X, root.Position.Z, root.Position.Y)
	local xa = 0
	while y and xa < d do
		local at = root.Position + v * (xa + 3) -- nhìn trước 3 stud, chừa mép
		local g = env.ground(at.X, at.Z, y)
		if not g or y - g > 2.5 or g - y > 2 then
			break
		end
		xa, y = xa + 1, g
	end
	if xa > 0.5 then
		dayNguoi(p, v.X, v.Z, xa / 0.3, 0.3)
	end
end

Mobs.dayRa = dayRa

-- đang vung mà hút: người đứng trước mặt trong tầm bị kéo lại từ từ, chạy ngang hay chạy ngược thì thoát
local function hutLai(m, a)
	local fx, fz = -math.sin(m.yaw), -math.cos(m.yaw)
	near(m.x, m.z, function(p)
		local root = p.Character and p.Character.PrimaryPart
		local v = root and Vector3.new(m.x - root.Position.X, 0, m.z - root.Position.Z)
		if v and v.Magnitude > 6 and v.Magnitude < 24 and -(v.X * fx + v.Z * fz) > v.Magnitude * 0.6 then
			dayNguoi(p, v.Unit.X, v.Unit.Z, a.hut, a.windup - 0.25)
		end
	end)
end

-- trúng đòn xong còn dính gì: a là dòng của đòn trong MobConfig
local function dinh(a, m)
	if not a or not (a.cham or a.day or a.tich) then
		return nil
	end
	return function(p)
		if a.cham and Mobs.onBay then
			Mobs.onBay(p, a.cham)
		end
		if a.day then
			dayRa(p, m, a.day)
		end
		local o = a.tich
		if o then
			local now, t = api.clock(), tieu[p]
			local giai = p:GetAttribute("Dung_giaidoc")
			if giai and now < giai then
				return -- vừa uống Lọ Giải Độc
			end
			if not t or now > t.till and now > t.doc then
				t = { n = 0, till = 0, doc = 0, at = 0 }
				tieu[p] = t
			end
			t.n, t.till, t.o = t.n + 1, now + o.secs, o
			if t.n >= o.n and now > t.doc then
				t.n, t.doc, t.at = 0, now + o.lau, now + 1
				if Mobs.onDoc then
					Mobs.onDoc(p)
				end
			end
		end
	end
end

local function strike(e, m)
	local s = e.s
	local arrow = s.cfg.shape == "arrow"
	if arrow then
		tell(m, "ban", s.seq, s.t, { cm(s.x), cm(s.fromY), cm(s.z), s.yaw, s.dy, s.cfg.range, s.name })
	elseif s.cfg.shape == "ring" then -- sóng đất: client vẽ vòng loang ra từ giờ s.t
		tell(m, "song", s.t, { cm(s.x), cm(m.y), cm(s.z), s.cfg.range, s.cfg.speed, s.cfg.front or 0 })
	elseif s.cfg.shape == "dash" then
		tell(m, "lao", s.t, { cm(s.x), cm(s.z), s.yaw, s.cfg.range, s.cfg.speed })
	end
	local spent = false
	api.addStrike({
		s = s,
		damage = e.damage,
		world = true,
		onHit = dinh(M.ATTACKS[s.name], m),
		test = function(st, evalT, px, pz, airborne, prevT, fromX, fromZ)
			if spent then
				return "miss", st.t
			end
			local r, t = L.testStrike(st, evalT, px, pz, airborne, prevT, fromX, fromZ)
			-- tên cắm vào người thì dừng (đang lăn né thì tên bay tiếp)
			if arrow and r == "hit" and not fromX then
				spent = true
				tell(m, "het", s.seq)
			end
			return r, t
		end,
		onParry = function(player, now)
			if not arrow and s.cfg.shape ~= "ring" then
				local root = player.Character and player.Character.PrimaryPart
				local at = root and root.Position or Vector3.new(s.x, 0, s.z)
				parried(m, player, now, at.X, at.Z)
			end
		end,
	})
end

-- lửa thả xuống đất: mỗi chỗ một đòn, báo trước cho client vẽ vòng. Đỡ chuẩn thì khỏi mất máu, không làm con thả lung lay
local function fire(e, m)
	local spots = {}
	for _, s in e.list do
		api.addStrike({ s = s, damage = e.damage, world = true, onHit = dinh(e.don, m) })
		table.insert(spots, { cm(s.x), cm(s.y), cm(s.z), s.cfg.range, s.from, s.t, e.don and e.don.hieu, e.don and e.don.bay })
	end
	tell(m, "lua", spots)
end

-- tơ siết: trúng đúng người bị buộc, đang lăn né thì thoát
local function siet(o, at)
	local now = api.clock()
	api.addStrike({
		s = { name = "MoiTo", id = o.id, seq = 2e6 + o.seq, t = now, from = now, x = at.x, y = at.y, z = at.z, yaw = 0, cfg = { shape = "cone", range = 0.8, half = math.pi, anyDir = true } },
		damage = o.damage, world = true,
		onHit = function(p)
			if p == o.key and Mobs.onBay then
				Mobs.onBay(p, o.cfg.cham)
			end
		end,
	})
end

-- người giẫm bẫy: một đòn nhỏ ngay chỗ đó, đang lăn né thì thoát, trúng thì chân chậm
local function bite(o)
	local now = api.clock()
	api.addStrike({
		s = { name = "Bay", id = o.chu, seq = 1e6 + o.id, t = now, from = now, x = o.x, y = o.y, z = o.z, yaw = 0, cfg = { shape = "cone", range = o.k.r + 0.6, half = math.pi, anyDir = true } },
		damage = o.damage, world = true,
		onHit = function(p)
			if Mobs.onBay then
				Mobs.onBay(p, o.k.cham)
			end
		end,
	})
end

function handle(list, m, by: Player?)
	for _, e in list do
		local who = e.who or e.id and (world.mobs[e.id] or (m and m.id == e.id and m)) or nil
		local by = e.by or by
		if e.type == "bay" then
			evTin:FireAllClients("bay", bayRow(e.bay))
		elseif e.type == "bayTan" then
			evTin:FireAllClients("bayTan", e.bay)
		elseif e.type == "baySap" then
			evTin:FireAllClients("baySap", e.bay.id)
			if e.player then
				bite(e.bay)
			end
		elseif e.type == "to" then
			evTin:FireAllClients("to", e.id, e.to.key.UserId, e.to.from, e.to.till)
			if Mobs.onTo then
				Mobs.onTo(e.to.key)
			end
		elseif e.type == "toTan" then
			evTin:FireAllClients("toTan", e.id, e.to.from)
			if e.siet then
				siet(e.to, e.siet)
			end
		elseif who then
			if e.type == "attack" then
				tell(who, "don", e.name, e.startAt, e.hitAt, e.endAt, who.target and who.target.UserId or 0)
				if M.ATTACKS[e.name].hut then
					hutLai(who, M.ATTACKS[e.name])
				end
			elseif e.type == "strike" then
				strike(e, who)
			elseif e.type == "fire" then
				fire(e, who)
			elseif e.type == "nhay" then
				evTin:FireAllClients("hien", who.id, cm(who.x), cm(who.y), cm(who.z))
			elseif e.type == "vo" then
				evTin:FireAllClients("vo", who.id, e.con)
				if Mobs.onGay and (who.k.sot.truoc or who.k.sot.roi) then
					Mobs.onGay({ id = who.id, khoa = who.khoa, bac = who.bac, con = e.con, x = who.x, y = who.y, z = who.z })
				end
			elseif e.type == "ong" then
				evTin:FireAllClients("ong", who.id)
			elseif e.type == "keu" then
				tell(who, "keu", e.n)
			elseif e.type == "ken" then
				tell(who, "ken")
				if Mobs.onKen then
					Mobs.onKen(who, e, api.clock())
				end
			elseif e.type == "guard" then
				tell(who, "gat", e.untilT)
			elseif e.type == "stagger" then
				tell(who, "choang", e.untilT)
			elseif e.type == "flinch" then
				tell(who, "khung", e.untilT)
			elseif e.type == "dead" then
				evTin:FireAllClients("chet", who.id)
				local info = { id = who.id, kind = who.kind, elite = who.elite, bac = who.bac, x = who.x, y = who.y, z = who.z, by = by, rieng = who.rieng, khoa = who.khoa, dom = who.dom }
				if Mobs.onDead then
					Mobs.onDead(info)
				end
				if who.onDead then
					who.onDead(who, info)
				end
			end
		end
	end
end

-- ===== API =====
function Mobs.init(theApi)
	api = theApi
	evTin = Instance.new("RemoteEvent")
	evTin.Name = M.TIN
	evNhip = Instance.new("UnreliableRemoteEvent")
	evNhip.Name = M.NHIP
	evTin.Parent, evNhip.Parent = api.net, api.net
	evNhip.OnServerEvent:Connect(function() end) -- không ai được gửi lên đây, nghe rồi bỏ cho khỏi dồn trong bộ nhớ
	evTin.OnServerEvent:Connect(function(player, what)
		local now = os.clock()
		if what ~= "san sang" or now - (askedAt[player] or -10) < 1 then
			return
		end
		for p in askedAt do
			if p.Parent ~= Players then
				askedAt[p] = nil
			end
		end
		askedAt[player] = now
		Mobs.sync(player)
	end)
end

local function camps(moc: Instance, day: number, kho: number)
	local list = {}
	for i = 1, 40 do
		local p = moc:FindFirstChild("Trai" .. i)
		if p and p:IsA("BasePart") and p:GetAttribute("O") == nil then -- mốc của map lớn thì server/CanhGac thả dần khi có người tới
			local function num(name: string): number?
				local v = p:GetAttribute(name)
				return type(v) == "number" and math.clamp(math.floor(v), 0, 12) or nil
			end
			local linh, cho, xa, qua = num("Linh"), num("Cho"), num("Xa"), num("Qua")
			local loai, la = L.loai(function(n)
				return p:GetAttribute(n)
			end)
			if la then
				warn("[QUAI] mốc " .. p.Name .. " ghi loại quái game chưa có: " .. la)
			end
			if not linh and not cho and not xa and not qua and not loai then
				linh, cho = 2, 1 -- mốc chưa ghi số con
			end
			local pos = p.Position
			table.insert(list, {
				x = pos.X, y = env.ground(pos.X, pos.Z, pos.Y) or pos.Y, z = pos.Z,
				bac = math.clamp((num("Bac") or 1) + day - 1, 1, 3), linh = linh or 0, cho = cho or 0, xa = xa or 0, qua = qua or 0, loai = loai,
				captain = p:GetAttribute("TinhNhue") == true, them = DoKho.captains(kho),
			})
		end
	end
	return list
end

-- kho: bậc Sương Đặc của trận
function Mobs.start(seed: number, moc: Folder, teamSize: number, day: number?, kho: number?)
	readMap()
	local rng = Random.new(seed + 4242)
	local list = camps(moc, day or 1, kho or 0)
	if #list == 0 and not warned and not moc:FindFirstChild("Trai1") then
		warned = true
		warn("[QUAI] BanDo.Moc không có mốc Trai nào")
	end
	world = L.world(math.max(1, teamSize), world.nextId < 60000 and world.nextId or 1, day, kho) -- id không dùng lại, gói tin cũ tới muộn thì client bỏ qua
	local seeded = table.clone(env)
	seeded.rand = function()
		return rng:NextNumber()
	end
	L.fill(world, list, seeded)
	for _, m in world.mobs do
		KhoHinh.can(m.kind)
	end
	sendAt = 0
	evTin:FireAllClients("ds", roster())
end

-- Gọi 1 con riêng ở (x, y, z), kẹt thì dời ra chỗ trống gần nhất. nil = không có chỗ, hoặc map đã đủ M.MAX_TOTAL con mà không bớt được.
-- opt = { bac, elite, leash = xa chỗ này quá thì quay về, target = nhắm ai trước, onDead(m, info) khi bị hạ,
--         thuong = true: như quái trại (chết có rơi đồ, đông quá thì được ngủ, có thể bị bỏ bớt, lúc đó gọi onGone(m)), khoa = tên cố định để bốc đồ, dom = Đốm Sáng mỗi người được (không ghi thì theo loại), manh = gắt hơn mấy lần, giu = chỉ dời chỗ trong khoảng này,
--         only = chỉ bám đúng người này, march = đi theo chỗ Mobs.lead đặt và chỉ đánh khi bị đánh, camp = cùng số thì gọi nhau, quiet = khỏi diễn lúc hiện }
-- Hết ngày thì Mobs.clear dọn luôn, không gọi onDead.
function Mobs.spawn(kind: string, x: number, y: number, z: number, opt)
	opt = opt or {}
	if not KIND[kind] or x ~= x or y ~= y or z ~= z then
		return nil
	end
	local elite = opt.elite == true and not M.KINDS[kind].big
	local k = L.kind(kind, elite)
	local px, py, pz = L.spot(x, y, z, k.radius, env, opt.giu)
	if not px then
		return nil
	end
	local people, now = api.players(), api.clock()
	local room, gone = L.makeRoom(world, people)
	if gone then
		evTin:FireAllClients("tan", gone.id)
		if gone.onGone then
			gone.onGone(gone)
		end
	end
	if not room then
		return nil
	end
	local aim = nil
	for _, p in people do
		if p.player == (opt.only or opt.target) and not p.dead then
			aim = p
		end
	end
	local yaw = aim and math.atan2(px - aim.x, pz - aim.z) or opt.yaw or 0
	local m = L.add(world, kind, elite, math.clamp(math.floor(opt.bac or 1), 1, 3), px, py, pz, yaw, opt.camp or -world.nextId, opt.manh)
	m.khoa, m.onGone, m.dom = opt.khoa, opt.onGone, opt.dom
	m.rieng, m.leash, m.onDead, m.only, m.march, m.hyaw = opt.thuong ~= true, opt.leash, opt.onDead, opt.only, opt.march, yaw
	world.pickAt = 0
	KhoHinh.can(kind)
	evTin:FireAllClients("them", rowOf(m), opt.quiet ~= true)
	if aim then
		L.engage(world, m, aim.player, now, env, {})
		m.cool = now + 1.4 -- vừa hiện ra: đứng dậy đã rồi mới đánh
	end
	return m
end

-- bỏ 1 con, không tính mạng, không rơi gì. Con đã chết hoặc của ngày cũ thì thôi
function Mobs.remove(m)
	if m and L.remove(world, m) then
		evTin:FireAllClients("tan", m.id)
	end
end

-- cho con vừa bị Mobs.remove (còn sống) hiện lại ở chỗ canh, giữ nguyên máu và bộ phận đã gãy
function Mobs.tra(m)
	if m and m.hp > 0 and world.mobs[m.id] == nil then
		L.tra(world, m)
		evTin:FireAllClients("them", rowOf(m), false)
	end
end

-- thả đầu lâu mồi: lính thường trong tam stud vây lấy nó trong secs giây
function Mobs.bait(x: number, y: number, z: number, tam: number, secs: number, now: number)
	table.insert(baits, { key = { UserId = 0 }, x = x, y = y, z = z, tam = tam, till = now + secs })
end

-- con march: chỗ của nó lúc này
function Mobs.lead(m, x: number, y: number, z: number, yaw: number)
	m.hx, m.hy, m.hz, m.hyaw = x, y, z, yaw
end

-- đưa con này tới chỗ khác ngay (kẻ săn nhảy tới gần con mồi). false nếu chỗ đó không đứng được
function Mobs.jump(m, x: number, y: number, z: number): boolean
	local px, py, pz = L.spot(x, y, z, m.radius, env)
	if not px or world.mobs[m.id] ~= m then
		return false
	end
	m.x, m.y, m.z, m.ty, m.free, m.kx, m.kz, m.cx, m.cz = px, py, pz, py, 0, 0, 0, 0, 0
	evTin:FireAllClients("hien", m.id, cm(px), cm(py), cm(pz))
	return true
end

-- con này còn sống trong ngày hôm nay không
function Mobs.has(m): boolean
	return m ~= nil and world.mobs[m.id] == m
end

-- có người vào / rời giữa ngày. Client chỉ giữ phần trăm máu nên không phải gửi lại
function Mobs.setTeam(n: number)
	L.setTeam(world, math.max(1, n))
end

function Mobs.clear()
	table.clear(baits)
	table.clear(tieu)
	for _, m in world.mobs do
		if m.strike and m.strike.cfg.shape ~= "arrow" then
			m.strike.gone = true
		end
	end
	world = L.world(1, world.nextId)
	evTin:FireAllClients("ds", {})
end

local function sizeOf(m): string
	return m.k.big and "lon" or m.elite and "truong" or "quai"
end

-- độc ăn dần
local function poison(now: number)
	local rows = {}
	for _, m in world.mobs do
		if m.chat and m.chat.doc then
			local n, by = Chat.tick(m.chat, now)
			if n > 0 then
				table.insert(rows, { m, n, by })
			end
		end
	end
	for _, r in rows do
		local m, by = r[1], r[3]
		local dealt, ev = L.hurt(world, m, r[2], 0, now, by, nil, nil, env, true)
		local dead = m.state == "dead"
		if not dead then
			tell(m, "mau", cm(m.hp / m.maxHp))
		end
		handle(ev, m, by)
		if Mobs.onHit then
			Mobs.onHit({ userId = by.UserId, kind = "tick", hits = { { id = m.id, dealt = dealt, dead = dead, x = m.x, y = m.y, z = m.z, chat = "doc" } } })
		end
	end
end

function Mobs.step(now: number, dt: number)
	ngamDoc(now)
	if next(world.mobs) == nil and next(world.bay) == nil and #world.no == 0 and #world.to == 0 then -- bẫy dưới đất, xác sắp nổ vẫn phải chạy khi đã hết quái
		return
	end
	local people = api.players()
	for _, z in api.decoys(now) do
		table.insert(people, { player = z.key, x = z.x, y = z.y, z = z.z, dead = false, decoy = true })
	end
	for i = #baits, 1, -1 do
		local b = baits[i]
		if now >= b.till then
			table.remove(baits, i)
		else
			table.insert(people, { player = b.key, x = b.x, y = b.y, z = b.z, dead = false, decoy = true, xuong = true, tam = b.tam })
		end
	end
	handle(L.step(world, people, now, dt, env))
	poison(now)
	sendAt += dt
	if sendAt >= M.SEND_EVERY then
		sendAt = math.min(sendAt - M.SEND_EVERY, M.SEND_EVERY)
		sendBeat(now)
	end
end

-- ch = { chat, diem = điểm tích, dmg = chỉ số sát thương người đánh }, xem ChatLogic
local function wound(player: Player, m, damage: number, poise: number, now: number, x: number, z: number, ch, xuyen: boolean?)
	local weak, chat = m.state == "stagger" or L.hong(m, x, z), ch and ch.chat
	local k = Chat.mult(m.kind, chat) * Chat.extra(m.chat, now)
	local dealt, ev = L.hurt(world, m, damage * k, poise, now, player, x, z, env, nil, xuyen)
	local out: any = { id = m.id, weak = weak, x = m.x, y = m.y, z = m.z, yeu = Chat.sign(m.kind, chat), chat = chat }
	if ch and ch.diem and damage > 0 and m.state ~= "dead" and Chat.NO[chat] then
		m.chat = m.chat or Chat.new()
		local no, n = Chat.add(m.chat, m.kind, sizeOf(m), chat, ch.diem, now, player, ch.dmg)
		out.no, out.noDau = no, n
		if n > 0 then -- phát tác: thêm một cú nữa
			local _, more = L.hurt(world, m, n, 0, now, player, x, z, env, true)
			table.move(more, 1, #more, #ev + 1, ev)
		end
	end
	out.dealt = dealt
	local dead = m.state == "dead"
	if not dead then
		tell(m, "mau", cm(m.hp / m.maxHp))
	end
	handle(ev, m, player)
	out.dead = dead
	return out
end

-- người chơi chém. (x, y chân, z), range tính tới mép thân quái
function Mobs.hit(player: Player, x: number, y: number, z: number, lookX: number, lookZ: number, range: number, minDot: number, damage: number, poise: number, now: number, maxTargets: number, ch: any?)
	local out = {}
	local kit = Mobs.vuKhi and VK[Mobs.vuKhi(player)] or nil -- Fight chỉ gọi hàm này cho đòn vung bằng vũ khí
	for _, m in L.inReach(world.mobs, x, y, z, lookX, lookZ, range, minDot, maxTargets) do
		-- rìu ném xa: có tường chắn thì không trúng
		if not (kit and kit.xa and (m.x - x) ^ 2 + (m.z - z) ^ 2 > kit.xa ^ 2 and not env.see(x, y, z, m.x, m.y, m.z)) then
			table.insert(out, wound(player, m, damage, poise, now, x, z, ch, kit ~= nil and kit.xuyen == true))
		end
	end
	return out
end

-- ===== cho kỹ năng nhân vật =====
function Mobs.foes()
	local out = {}
	for _, m in world.active do
		if m.state ~= "dead" and world.mobs[m.id] == m then
			table.insert(out, { x = m.x, y = m.y, z = m.z, radius = m.radius, ref = m, big = m.elite or m.k.big == true })
		end
	end
	return out
end

function Mobs.see(x1: number, y1: number, z1: number, x2: number, y2: number, z2: number): boolean
	return env.see(x1, y1, z1, x2, y2, z2)
end

-- h = { damage, poise, slow, stun, chat, diem, dmg }. Quái thường dính stun là choáng, tinh nhuệ và kẻ canh mộ thì chỉ mất nhiều điểm trụ
function Mobs.strike(player: Player, m, h, now: number, x: number, z: number)
	if world.mobs[m.id] ~= m then
		return nil
	end
	if h.slow then
		m.slowTill = math.max(m.slowTill or 0, now + h.slow)
	end
	if h.damage <= 0 and h.poise <= 0 then
		return nil
	end
	return wound(player, m, h.damage, h.stun and not m.elite and not m.k.big and 999 or h.poise, now, x, z, h)
end

-- vướng võng, sụp hố (CoQuanRung): đứng im secs giây
function Mobs.snare(m, secs: number, now: number)
	if world.mobs[m.id] == m then
		handle(L.snare(world, m, secs, now), m, nil)
	end
end

-- quái đang nhắm người này và đã tới gần. Mới bị thấy từ xa thì chưa tính, để còn chạy nhanh qua được
function Mobs.engaged(player: Player): boolean
	local root = player.Character and player.Character.PrimaryPart
	if not root then
		return false
	end
	local x, z = root.Position.X, root.Position.Z
	for _, m in world.mobs do
		if m.target == player and m.state ~= "idle" and m.state ~= "home" and (m.x - x) ^ 2 + (m.z - z) ^ 2 < M.ENGAGE ^ 2 then
			return true
		end
	end
	return false
end

Mobs.env = env -- dò đất, dò chỗ trống: SuKien dùng chung

function Mobs.list()
	return world.mobs
end

-- bậc Sương Đặc, số người mà quái đang được tính theo
function Mobs.kho(): (number, number)
	return world.kho or 0, world.team or 1
end

-- số con đang được tính ở nhịp vừa rồi (không quá M.MAX_AWAKE)
function Mobs.awake(): number
	return #(world.active or {})
end

return Mobs
