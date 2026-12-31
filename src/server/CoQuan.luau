-- Cơ quan trong map: cửa lối tắt, cần gạt, bàn đạp bắn tên, tường nứt, đèn trụ, kẻ báo động, chuông lớn, bàn thờ Vật Tế, sương cửa sân boss, trời theo khu, phòng ẩn (tường giả, rương, quái canh).
-- Map tự khai bằng thẻ CollectionService, file này đọc thẻ rồi dựng (docs/hop-dong-co-quan.md). Luật ở shared/CoQuanLogic, hình động ở client/CoQuanView.
-- Run gọi init / start / step / stop / gate. Đã mở, đã vỡ, đã thắp, đã hạ thì nhớ suốt trận.
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Shared = game:GetService("ReplicatedStorage").Shared
local C = require(Shared.CoQuanLogic)
local BoCuc = require(script.Parent.BoCuc)
local CanhGac = require(script.Parent.CanhGac)
local Fight = require(script.Parent.Fight)
local Loot = require(script.Parent.Loot)
local Mobs = require(script.Parent.Mobs)
local Rung = require(script.Parent.CoQuanRung) -- cơ quan của rừng
local Dam = require(script.Parent.CoQuanDam) -- cơ quan của Map 3

local CoQuan = { te = false, force = nil } -- force: bài test cho Run tự đặt chuông lớn | te: đêm nay đội đã dâng Vật Tế (Run đọc lúc boss ra)
local NEAR = 160 -- có người trong khoảng này thì bẫy, cửa mới phải canh từng nhịp
local CAMP = 950 -- số trại chung của quân chuông lớn
local GATE = 80 -- sương cửa: chỉ những mốc trong khoảng này quanh sân boss đang dùng

local api
local world: Folder, fogs: Folder
local all = {} -- [khóa] = { key, kind, id, scope, noi, o, box, model, src, to }
local by = {} -- [loại] = { mục }
local mem = {} -- [khóa] = trạng thái đã đổi, nhớ suốt trận
local away = {} -- [Model của map] = cha cũ: đang được cất đi, thế bằng bản sao trong thư mục CoQuan
local arrows = {} -- mũi tên đang bay, phần tính lên quái
local lastSeed, turn, day, seq, slowAt = nil, 0, 1, 0, 0
local hintAt = {} -- [player] = lần cuối nhắc tường nứt

-- ===== dựng =====
local LOOK = {
	go = { Color3.fromRGB(70, 56, 46), Enum.Material.Wood }, sat = { Color3.fromRGB(54, 56, 62), Enum.Material.Metal },
	da = { Color3.fromRGB(92, 92, 98), Enum.Material.Slate }, gach = { Color3.fromRGB(80, 80, 88), Enum.Material.Brick },
	toi = { Color3.fromRGB(16, 16, 20), Enum.Material.Slate }, lua = { Color3.fromRGB(255, 186, 92), Enum.Material.Neon },
	suong = { Color3.fromRGB(196, 208, 220), Enum.Material.SmoothPlastic }, dong = { Color3.fromRGB(132, 98, 52), Enum.Material.Metal },
}
local function part(into: Instance, name: string, look: string, cf: CFrame, size: Vector3, solid: boolean?): Part
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.CanTouch, p.Size, p.CFrame = name, true, false, size, cf
	p.Color, p.Material = LOOK[look][1], LOOK[look][2]
	p.CanCollide, p.CanQuery = solid == true, solid == true
	p.Parent = into
	return p
end

local function glow(p: Part, range: number, bright: number?)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Parent = LOOK.lua[1], range, bright or 0.35, p
end

-- hình tạm, cf = giữa mốc (mặt trước -Z), s = cỡ mốc. Tên con là chỗ client bám vào để chạy: Can, Lua
local DRAW = {}
function DRAW.CuaTat(m, cf, s)
	part(m, "Tam", "go", cf, s)
	for _, h in { -0.3, 0.3 } do
		part(m, "Nep", "sat", cf * CFrame.new(0, s.Y * h, 0), Vector3.new(s.X, 0.5, s.Z + 0.2))
	end
	part(m, "Then", "sat", cf * CFrame.new(0, 0, s.Z / 2 + 0.3), Vector3.new(s.X * 0.9, 0.9, 0.6)) -- then cài phía trong: đứng ngoài không thấy
end
function DRAW.Cua(m, cf, s)
	local n = math.max(3, math.floor(s.X / 1.6))
	for i = 1, n do
		part(m, "Song", "sat", cf * CFrame.new((i - 0.5) / n * s.X - s.X / 2, 0, 0), Vector3.new(0.5, s.Y, 0.5))
	end
	for _, h in { -0.35, 0, 0.35 } do
		part(m, "Nep", "sat", cf * CFrame.new(0, s.Y * h, 0), Vector3.new(s.X, 0.5, 0.7))
	end
end
function DRAW.CanGat(m, cf, s)
	local foot = cf * CFrame.new(0, -s.Y / 2, 0)
	part(m, "De", "da", foot * CFrame.new(0, 0.9, 0), Vector3.new(1.8, 1.8, 1.8))
	local can = Instance.new("Model")
	can.Name = "Can"
	can.WorldPivot = foot * CFrame.new(0, 1.8, 0)
	part(can, "Cay", "sat", foot * CFrame.new(0, 3.2, 0), Vector3.new(0.35, 2.8, 0.35))
	part(can, "Num", "lua", foot * CFrame.new(0, 4.7, 0), Vector3.new(0.7, 0.7, 0.7))
	can.Parent = m
end
function DRAW.BanDap(m, cf, s)
	part(m, "Phien", "da", cf, s).Color = Color3.fromRGB(116, 108, 96) -- khác màu sàn: tinh mắt thì thấy
	part(m, "Vien", "toi", cf * CFrame.new(0, -s.Y / 2 + 0.03, 0), Vector3.new(s.X + 0.5, 0.06, s.Z + 0.5))
end
function DRAW.LoTen(m, cf, s)
	part(m, "Khoi", "da", cf, s)
	for _, x in { -0.3, 0, 0.3 } do
		part(m, "Lo", "toi", cf * CFrame.new(s.X * x, 0, -s.Z / 2 - 0.02), Vector3.new(0.4, 0.4, 0.1))
	end
end
function DRAW.TuongNut(m, cf, s)
	part(m, "Tuong", "gach", cf, s)
	for _, side in { -1, 1 } do -- vết nứt 2 mặt
		for i, a in { 0.5, -0.7, 0.35, -0.4 } do
			part(m, "Nut", "toi", cf * CFrame.new((i - 2.5) * s.X * 0.12, (2.5 - i) * s.Y * 0.18, side * (s.Z / 2 + 0.02)) * CFrame.Angles(0, 0, a), Vector3.new(0.22, s.Y * 0.28, 0.08))
		end
	end
end
function DRAW.TuongGia(m, cf, s)
	part(m, "Tuong", "gach", cf, s)
end
function DRAW.DenTru(m, cf, s)
	local foot = cf * CFrame.new(0, -s.Y / 2, 0)
	part(m, "De", "da", foot * CFrame.new(0, 0.4, 0), Vector3.new(2, 0.8, 2))
	part(m, "Cot", "sat", foot * CFrame.new(0, 4, 0), Vector3.new(0.5, 7, 0.5), true)
	part(m, "Long", "sat", foot * CFrame.new(0, 8.9, 0), Vector3.new(1.6, 0.2, 1.6))
	part(m, "Lua", "toi", foot * CFrame.new(0, 8.1, 0), Vector3.new(1, 1.2, 1))
end
function DRAW.SuongCua(m, cf, s)
	local kit = game:GetService("ReplicatedStorage").DoHoa:FindFirstChild("CoQuan")
	local mau = kit and kit:FindFirstChild("SuongCua")
	local man = mau and mau:FindFirstChild("Man")
	if not man then
		part(m, "Man", "suong", cf, s).Transparency = 0.35
		return
	end
	man = man:Clone()
	man.Anchored, man.CanCollide, man.CanQuery, man.CanTouch = true, false, false, false
	man.Size, man.CFrame = s, cf
	for _, d in man:GetChildren() do
		if d:IsA("ParticleEmitter") then
			d.Rate = math.min(60, (d:GetAttribute("MatDo") or 0.03) * s.X * s.Y) -- hình vẽ sẵn ghi số hạt trên mỗi stud vuông
		end
	end
	man.Parent = m
end

-- khung chuông: 2 cột, xà ngang, chuông treo giữa. Con "Chuong" lắc quanh pivot
function DRAW.ChuongLon(m, cf, s)
	local foot = cf * CFrame.new(0, -s.Y / 2, 0)
	local h, w = math.max(10, s.Y), math.max(8, s.X)
	part(m, "Be", "da", foot * CFrame.new(0, 0.3, 0), Vector3.new(w + 1, 0.6, 5), true)
	for _, x in { -1, 1 } do
		part(m, "Cot", "go", foot * CFrame.new(x * (w / 2 - 0.6), h / 2, 0), Vector3.new(1.1, h, 1.1), true)
		part(m, "Chong", "go", foot * CFrame.new(x * (w / 2 - 0.6), h * 0.22, 0) * CFrame.Angles(math.rad(32), 0, 0), Vector3.new(0.7, h * 0.5, 0.7))
		part(m, "Moc", "sat", foot * CFrame.new(x * (w / 2 + 0.4), h - 2, 0), Vector3.new(0.15, 1.8, 0.15))
		glow(part(m, "DenLong", "lua", foot * CFrame.new(x * (w / 2 + 0.4), h - 3.2, 0), Vector3.new(0.6, 0.8, 0.6)), 22, 0.9) -- ngoài trời tối, đứng xa phải thấy chuông
	end
	part(m, "Xa", "go", foot * CFrame.new(0, h - 0.6, 0), Vector3.new(w + 1.6, 1.2, 1.4))
	local c = Instance.new("Model")
	c.Name = "Chuong"
	c.WorldPivot = foot * CFrame.new(0, h - 1.2, 0)
	for _, r in { { 1.9, 0.5, 0.5 }, { 2.7, 1.1, 1.3 }, { 3.2, 1.5, 2.6 }, { 3.9, 0.7, 3.7 } } do -- 4 khúc to dần xuống
		part(c, "Than", "dong", foot * CFrame.new(0, h - 1.4 - r[3], 0), Vector3.new(r[1], r[2], r[1]))
	end
	part(c, "Luoi", "sat", foot * CFrame.new(0, h - 5.7, 0), Vector3.new(0.7, 1, 0.7))
	c.Parent = m
end
-- bàn đá có lòng chảo: dâng Vật Tế rồi thì "Lua" cháy
function DRAW.BanTho(m, cf, s)
	local foot = cf * CFrame.new(0, -s.Y / 2, 0)
	part(m, "Bac", "da", foot * CFrame.new(0, 0.25, 0), Vector3.new(6, 0.5, 4), true)
	part(m, "Chan", "da", foot * CFrame.new(0, 1.7, 0), Vector3.new(3.2, 2.6, 1.8), true).Name = "ChanBan"
	part(m, "Mat", "gach", foot * CFrame.new(0, 3.2, 0), Vector3.new(4.8, 0.5, 2.8), true)
	for _, x in { -1.9, 1.9 } do
		part(m, "Nen", "suong", foot * CFrame.new(x, 3.85, 0.7), Vector3.new(0.35, 0.8, 0.35))
		glow(part(m, "LuaNen", "lua", foot * CFrame.new(x, 4.4, 0.7), Vector3.new(0.16, 0.3, 0.16)), 8) -- nến cháy sẵn: trong tối vẫn tìm ra
	end
	part(m, "Lua", "toi", foot * CFrame.new(0, 3.7, 0), Vector3.new(1.6, 0.5, 1.6))
end

local function boxOf(cf: CFrame, s: Vector3)
	local look = cf.LookVector * Vector3.new(1, 0, 1)
	look = look.Magnitude > 0.05 and look.Unit or -Vector3.zAxis
	local p = cf.Position
	return { x = p.X, y = p.Y, z = p.Z, lx = look.X, lz = look.Z, sx = s.X, sy = s.Y, sz = s.Z }
end

-- mốc này thuộc ô nào: thuộc tính O (server/BoCuc ghi lên mốc), không thì tên công trình đang chứa nó "<ô>_<loại>"
local function scopeOf(inst: Instance): string
	local o = inst:GetAttribute("O")
	if type(o) == "string" then
		return o
	end
	local map = workspace:FindFirstChild("BanDo")
	local built = map and map:FindFirstChild("CongTrinh")
	local up: Instance? = inst
	while built and up and up.Parent ~= built do
		up = up.Parent
	end
	return built and up and up.Name:match("^(.-)_") or "map"
end

local function build(e, into: Instance): Model
	local src, m = e.src, Instance.new("Model")
	m.Name, m.ModelStreamingMode = e.key:gsub("/", "_"), Enum.ModelStreamingMode.Atomic
	m:SetAttribute("Loai", e.kind)
	local hinh
	if src:IsA("Model") then -- bên vẽ dựng sẵn: dùng bản sao của nó, bản gốc cất đi tới lúc stop
		hinh = src:Clone()
		for _, tag in CollectionService:GetTags(hinh) do
			CollectionService:RemoveTag(hinh, tag)
		end
		for _, d in hinh:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored, d.CanTouch = true, false
				if d.Name == "Chuong" or d:FindFirstAncestor("Chuong") and e.kind == "ChuongLon" then
					d.CanCollide = false -- quả chuông lắc: đừng để nó đẩy người
				end
				if d.Name == "Vung" or d.Name == "Khung" or d.Name == "Truc" then -- khối đánh dấu, không ai đụng được
					d.CanCollide, d.CanQuery = false, false
				end
				if e.chan or e.kind == "BanDap" then
					d.CanCollide, d.CanQuery = false, false -- khối Chan lo việc chặn
				end
			end
		end
		away[src] = src.Parent
		src.Parent = nil
	else
		src.Transparency, src.CanCollide, src.CanQuery, src.CanTouch = 1, false, false, false
		hinh = Instance.new("Model")
		DRAW[e.kind](hinh, e.cf, e.size)
	end
	hinh.Name, hinh.Parent = "Hinh", m
	if e.chan then
		local b = part(m, "Chan", "da", e.cf, e.size, true)
		b.Transparency, b.CastShadow = 1, false
	end
	e.model, m.Parent = m, into
	return m
end

local function neo(e, name: string, at: CFrame): BasePart
	local n = part(e.model, name, "da", at, Vector3.one)
	n.Transparency, n.CastShadow = 1, false
	return n
end

-- ===== tiện =====
local function tellNear(b, range: number, key: string)
	for _, m in Loot.team() do
		if (m.x - b.x) ^ 2 + (m.z - b.z) ^ 2 <= range * range then
			Loot.say(m.player, key)
		end
	end
end

local function fx(kind: string, e, more)
	local d = more or {}
	d.kind, d.name, d.x, d.y, d.z = "cq_" .. kind, e.model.Name, e.box.x, e.box.y, e.box.z
	Loot.fx(d)
end

-- ===== cửa =====
local function setDoor(e, open: boolean, quiet: boolean?)
	e.open, e.shutAt = open, nil
	e.model.Chan.CanCollide, e.model.Chan.CanQuery = not open, not open
	e.model:SetAttribute("Mo", open)
	e.model:SetAttribute("Sap", nil)
	if not quiet then
		fx("cua", e, { mo = open })
	end
end

local function someoneIn(b, pad: number, foes): boolean
	for _, m in Loot.team() do
		if C.within(b, m.x, m.y + 3, m.z, pad, 4) then
			return true
		end
	end
	for _, m in foes do
		if C.within(b, m.x, m.y + 3, m.z, pad + m.radius, 4) then
			return true
		end
	end
	return false
end

-- ===== bẫy tên =====
local function volley(e, p: Player?, now: number)
	local o, b = e.o, e.box
	local yaw, y = math.atan2(-b.lx, -b.lz), b.y - 3.4 -- lỗ tên ngang ngực, luật đo từ chân
	local x, z = b.x + b.lx * (b.sz / 2 + 0.3), b.z + b.lz * (b.sz / 2 + 0.3)
	local range = math.max(1, Mobs.env.shot(x, y, z, b.lx, 0, b.lz, o.range))
	local hurt = math.floor(C.TEN.damage * C.dayMult(day) + 0.5)
	seq += 1
	for i = 1, o.n do
		local t = now + (i - 1) * C.TEN.cach
		local a = { x = x, y = y, z = z, dx = b.lx, dz = b.lz, range = range, t = t, gone = 0, het = false, by = p }
		table.insert(arrows, a)
		local s = { name = "TenBay", id = 0, seq = seq * 8 + i, t = t, x = x, y = y, z = z, yaw = yaw, cfg = { shape = "arrow", range = range, half = C.TEN.half, speed = C.TEN.speed, front = C.TEN.front, tail = C.TEN.tail } }
		api.addStrike({
			s = s, damage = hurt, world = true,
			test = function(st, evalT, px, pz, air, prev, fromX, fromZ)
				if a.het then
					return "miss", st.t
				end
				local r, at = C.arrow(st, evalT, px, pz, air, prev, fromX, fromZ)
				if r == "hit" and not fromX then
					a.het = true -- cắm vào người rồi. Đang lăn né thì bay tiếp
				end
				return r, at
			end,
		})
	end
	Loot.fx({ kind = "cq_ten", x = x, y = b.y, z = z, dx = b.lx, dz = b.lz, range = range, n = o.n, t = now })
end

local function flyArrows(now: number)
	if #arrows == 0 then
		return
	end
	local foes = Mobs.foes()
	for i = #arrows, 1, -1 do
		local a = arrows[i]
		if now >= a.t then
			local far = (now - a.t) * C.TEN.speed
			local hit = not a.het and C.pierce(a, a.gone, far, foes, C.TEN.half)
			if hit then
				a.het = true
				local out = Mobs.strike(a.by, hit.ref, { damage = C.TEN.quai * C.dayMult(day), poise = C.TEN.poise }, now, a.x, a.z)
				if out then
					Fight.toAll("mobHit", { userId = a.by and a.by.UserId or 0, kind = "bay", hits = { out } })
				end
			end
			a.gone = far
			if a.het or far >= a.range then
				table.remove(arrows, i)
			end
		end
	end
end

local function pressing(e, foes): (boolean, Player?)
	for _, m in Loot.team() do
		if not m.dead and C.within(e.box, m.x, m.y, m.z, 0.4, 1.2) then
			return true, m.player
		end
	end
	for _, m in foes do
		if C.within(e.box, m.x, m.y, m.z, 0.4, 1.2) then
			local t = m.ref.target
			return true, typeof(t) == "Instance" and t:IsA("Player") and t or nil -- dụ quái giẫm bẫy thì tính công cho người dụ
		end
	end
	return false, nil
end

-- ===== tường nứt =====
local function breakWall(e, p: Player?)
	local list = by[e.kind]
	mem[e.key], all[e.key] = true, nil
	table.remove(list, table.find(list, e))
	Loot.fx({ kind = "vo", what = "tuong", name = e.model.Name, x = e.box.x, y = e.box.y - 1.6, z = e.box.z })
	e.model:Destroy()
	if p then
		Loot.say(p, e.kind == "TuongGia" and "D9_TUONG" or e.re and "R_RE_VO" or "CQ_NUT_VO")
	end
end

local function onSwing(p: Player, s, now: number)
	Rung.onSwing(p, s, now)
	Dam.onSwing(p, s, now)
	for _, e in table.clone(by.TuongGia or {}) do -- tường giả: đòn nào trúng cũng tan
		local far = s.kind == "shot" and C.shotAt(e.box, s)
		if far and Mobs.env.shot(s.x, s.y, s.z, s.lx, 0, s.lz, far + 1) >= far - 0.5 or s.kind ~= "shot" and C.struck(e.box, s) then
			breakWall(e, p)
		end
	end
	for _, e in table.clone(by.TuongNut or {}) do
		if s.kind ~= "shot" and C.struck(e.box, s) then
			local left, ok = C.crack(e.left, s.kind)
			if ok then
				e.left, mem[e.key .. "#"] = left, left
				e.model:SetAttribute("Con", left)
				if left <= 0 then
					breakWall(e, p)
				else
					fx("me", e)
				end
			elseif now - (hintAt[p] or -99) > 5 then
				hintAt[p] = now
				Loot.say(p, e.re and "R_RE" or "CQ_NUT")
			end
		end
	end
end

-- boss, kẻ canh mộ đang húc tới thì tường vỡ, còn nó thì lảo đảo
local function charges(now: number)
	if #(by.TuongNut or {}) == 0 then
		return
	end
	for _, m in Mobs.list() do
		if m.k.big and m.state == "dash" then
			local dx, dz = -math.sin(m.yaw), -math.cos(m.yaw)
			for _, e in table.clone(by.TuongNut) do
				if C.rams(e.box, m, dx, dz) then
					local who = typeof(m.target) == "Instance" and m.target:IsA("Player") and m.target or nil
					breakWall(e, who)
					Mobs.strike(who, m, { damage = 0, poise = C.NUT.huc }, now, e.box.x, e.box.z)
				end
			end
		end
	end
end

-- ===== kẻ báo động =====
local function alarm(e, m, key, now: number)
	local n = 0
	local cam = Dam.cam(e) -- chuông của nó bị bắn câm rồi: chỉ mình nó vào đánh
	for _, o in cam and {} or Mobs.list() do
		if o ~= m and C.hears(o, m.x, m.z, e.o.tam) then
			o.wakeAt, o.wakeKey = now + 0.3 + n % 5 * 0.15, key
			n += 1
		end
	end
	m.wakeAt, m.wakeKey = now + 0.6, key
	fx("bao", e, { id = m.id, r = cam and 0 or e.o.tam })
	tellNear(e.box, 90, cam and "D_CHUONG_TIT" or "CQ_BAO")
end

-- não của kẻ báo động, MobLogic gọi thay cho lúc đứng chơi. true = khỏi nghĩ gì thêm
local function watcher(e)
	local g, face, was = C.guard(), nil, false
	return function(m, players, now: number, dt: number, env): boolean
		if g.bao then
			if now < g.lai then
				return false
			end
			g = C.guard() -- về chỗ cũ, nghỉ đủ rồi thì canh tiếp
		end
		if e.xoa then -- vừa đánh nhau xong: quên mối nghi cũ
			g, was, e.xoa = C.guard(), false, nil
		end
		face = face or m.hyaw or m.yaw
		local seen = nil
		for _, p in players do
			if C.spots(m, p, function()
				return env.see(m.x, m.y, m.z, p.x, p.y, p.z)
			end) then
				seen = p
				break
			end
		end
		if not seen and m.ngoTill and now < m.ngoTill then -- có tiếng sành vỡ: quay sang nhìn
			local d = (math.atan2(m.x - m.ngoX, m.z - m.ngoZ) - m.yaw + math.pi) % (2 * math.pi) - math.pi
			m.yaw += math.clamp(d, -dt * 4, dt * 4)
		elseif seen then -- thấy rồi thì nhìn chằm chằm, không ngó nữa
			local d = (math.atan2(m.x - seen.x, m.z - seen.z) - m.yaw + math.pi) % (2 * math.pi) - math.pi
			m.yaw += math.clamp(d, -dt * 4, dt * 4)
		elseif g.muc <= 0 then
			m.yaw = face + math.sin(now * 2 * math.pi / C.BAO.nhip) * C.BAO.quet
		end
		local what = C.guardStep(g, seen ~= nil, dt)
		if what == "bao" then
			g.lai = now + C.BAO.lai
			alarm(e, m, seen.player, now)
		elseif what then
			e.nghi = what == "nghi"
			fx(what, e, { id = m.id })
		elseif g.muc > 0 and was ~= (seen ~= nil) then
			fx(seen and "lai" or "quen", e, { id = m.id }) -- cho thanh nghi ngờ trên đầu nó đầy lên hay vơi đi
		end
		was = seen ~= nil
		return true
	end
end

-- quái canh phòng ẩn: quái thường, có người tới gần thì hiện, hạ rồi thì hết cả trận
local function hidden(people)
	for _, e in by.QuaiAn or {} do
		local best = math.huge
		for _, p in people do
			best = math.min(best, (p.x - e.box.x) ^ 2 + (p.z - e.box.z) ^ 2)
		end
		if e.mob and not Mobs.has(e.mob) then
			e.mob = nil
		end
		if e.mob and best > CanhGac.FAR ^ 2 and e.mob.state == "idle" then
			Mobs.remove(e.mob)
			e.mob = nil
		elseif not e.mob and not mem[e.key] and best < CanhGac.NEAR ^ 2 then
			local mine = turn
			e.mob = Mobs.spawn(e.o.quai, e.box.x, e.box.y - e.box.sy / 2, e.box.z, {
				bac = math.min(3, e.o.bac + day - 1), thuong = true, quiet = true, yaw = math.atan2(-e.box.lx, -e.box.lz), khoa = e.key, giu = 4,
				onDead = function()
					if mine == turn then
						mem[e.key], e.mob = true, nil
					end
				end,
			})
		end
	end
end

-- ===== chuông lớn =====
local function shrink(e) -- dọn quân của lượt giữ chuông này
	for _, m in e.quan or {} do
		Mobs.remove(m)
	end
	e.quan, e.doi, e.giu = nil, nil, nil
	e.model:SetAttribute("Giu", nil)
	e.model:SetAttribute("Trong", nil)
	e.model:SetAttribute("Dot", nil)
end

local function ring(e, p: Player)
	local now = api.clock()
	if mem[e.key] then
		Loot.say(p, "CQ_CHUONG_ROI")
	elseif e.giu then
		return
	elseif now < (e.freeAt or 0) then
		Loot.say(p, "CQ_CHUONG_NGHI", math.ceil(e.freeAt - now))
	else
		e.giu, e.quan, e.doi, e.rand = C.bell(), {}, {}, Random.new()
		e.model:SetAttribute("Giu", 0)
		e.model:SetAttribute("Dot", 0)
		fx("chuong", e, { userId = p.UserId })
	end
end

-- chỗ cho 1 con quái: trong vòng, đứng được, không sát người, nhìn thấy chuông thì càng tốt
local function bellSpot(e, people): (number?, number?, number?)
	local b, foot = e.box, e.box.y - e.box.sy / 2
	local bx, by, bz
	for _ = 1, 18 do
		local a, r = e.rand:NextNumber() * 2 * math.pi, e.o.tam * (0.4 + e.rand:NextNumber() * 0.45)
		local x, z = b.x + math.cos(a) * r, b.z + math.sin(a) * r
		local y = Mobs.env.ground(x, z, foot + 2)
		if y and math.abs(y - foot) < 7 and Mobs.env.clear(x, y, z, 2) then
			local close = false
			for _, m in people do
				close = close or (m.x - x) ^ 2 + (m.z - z) ^ 2 < 9 ^ 2
			end
			if not close then
				if Mobs.env.see(x, y, z, b.x, foot, b.z) then
					return x, y, z
				end
				bx, by, bz = x, y, z
			end
		end
	end
	return bx, by, bz
end

local function bells(now: number, dt: number)
	for _, e in by.ChuongLon or {} do
		if not e.giu then
			continue
		end
		local b, foot, inside, near, best = e.box, e.box.y - e.box.sy / 2, false, nil, math.huge
		local people = Loot.team()
		for _, m in people do
			local d = math.sqrt((m.x - b.x) ^ 2 + (m.z - b.z) ^ 2)
			if not m.dead then
				inside = inside or d <= e.o.tam and math.abs(m.y - foot) < 18
				if d < best then
					near, best = m, d
				end
			end
		end
		local what = C.bellStep(e.giu, dt, inside)
		if what == "dot" then
			for _, q in C.bellTroops(#people, e.giu.dot) do
				table.insert(e.doi, q)
			end
			fx("dot", e, { dot = e.giu.dot })
		elseif what == "hong" then
			shrink(e)
			e.freeAt = now + C.CHUONG.nghi
			fx("hong", e)
			continue
		elseif what == "xong" then
			shrink(e)
			mem[e.key] = true
			e.model:SetAttribute("Xong", true)
			fx("xong", e)
			local seed, list = Loot.seed(), {}
			for _, m in people do -- cả đội, kể cả người đang gục hay ở xa
				table.insert(list, m.player)
				Loot.souls(m.player, C.CHUONG.dom)
				Loot.stone(m.player, C.CHUONG.da)
			end
			Loot.reward(list, seed, C.CHUONG.bac)
			continue
		end
		-- quái còn đợi chỗ đứng: thả dần, chưa có chỗ thì nhịp sau thử lại
		if #e.doi > 0 and near and now >= (e.thaAt or 0) then
			e.thaAt = now + 0.2
			local q, x, y, z = e.doi[1], bellSpot(e, people)
			local m = x and Mobs.spawn(q[1], x, y, z, { elite = q[2], bac = math.min(3, day + 1), target = near.player, camp = CAMP, leash = e.o.tam + 45 })
			if m then
				table.remove(e.doi, 1)
				table.insert(e.quan, m)
			end
		end
		local function put(k: string, v: any)
			if e.model:GetAttribute(k) ~= v then
				e.model:SetAttribute(k, v)
			end
		end
		put("Giu", math.floor(e.giu.giu))
		put("Dot", e.giu.dot)
		put("Trong", e.giu.trong > 0 and math.ceil(C.CHUONG.bo - e.giu.trong) or nil)
	end
end

local function posts()
	local people = Loot.team()
	hidden(people)
	for _, e in by.BaoDong or {} do
		if e.qua then
			continue -- có hình quạ cùng Id: CoQuanRung canh thay
		end
		local best = math.huge
		for _, p in people do
			best = math.min(best, (p.x - e.box.x) ^ 2 + (p.z - e.box.z) ^ 2)
		end
		if e.mob and not Mobs.has(e.mob) then
			e.mob = nil
		end
		if e.mob and best > CanhGac.FAR ^ 2 and e.mob.state == "idle" then
			Mobs.remove(e.mob)
			e.mob = nil
		elseif not e.mob and not mem[e.key] and best < CanhGac.NEAR ^ 2 then
			local mine, foot = turn, e.box.y - e.box.sy / 2
			local m = Mobs.spawn(e.o.quai, e.box.x, foot, e.box.z, {
				bac = math.min(3, e.o.bac + day - 1), thuong = true, quiet = true, yaw = math.atan2(-e.box.lx, -e.box.lz), khoa = e.key, giu = 4,
				onDead = function()
					if mine == turn then
						mem[e.key], e.mob = true, nil
						e.model:SetAttribute("Con", nil)
					end
				end,
			})
			if m then
				m.hp, m.maxHp, m.gac, e.mob = 1, 1, watcher(e), m -- lính canh yếu: tới gần được thì một nhát là xong
				m.goX, m.x, m.z = nil, m.hx, m.hz
			end
		end
		if e.mob and e.nghi and e.mob.state ~= "idle" then -- đang nghi thì bị đánh: tắt thanh trên đầu
			e.nghi, e.xoa = nil, true
			fx("thoi", e, { id = e.mob.id })
		end
		if e.mob and e.mob.maxHp ~= 1 then
			e.mob.hp, e.mob.maxHp = 1, 1 -- có người vào, rời: Mobs.setTeam vừa tính lại máu
		end
		e.model:SetAttribute("Con", e.mob and e.mob.id or nil)
	end
end

-- ===== mỗi loại lúc bày ra =====
local MAKE = {}
function MAKE.CuaTat(e)
	local b, z = e.box, e.size.Z / 2 + 1.4
	local low = -e.size.Y / 2 + 3
	local function press(p: Player, _st, m)
		local cost, why = C.unlock(e.open, C.side(m.x - b.x, m.z - b.z, b.lx, b.lz), Loot.keys(), e.o.chia)
		if not cost then
			if why ~= "mo" then
				Loot.say(p, why == "thieu" and "CQ_CUA_THIEU" or "CQ_CUA_KHOA")
			end
			return
		elseif cost > 0 and not Loot.useKey() then
			return
		end
		mem[e.key] = true
		setDoor(e, true)
		tellNear(b, 60, "CQ_CUA_MO")
	end
	setDoor(e, mem[e.key] == true, true)
	Loot.prompt(neo(e, "NeoNgoai", e.cf * CFrame.new(0, low, -z)), C.CUA.hold, 9, press, true)
	Loot.prompt(neo(e, "NeoTrong", e.cf * CFrame.new(0, low, z)), C.CUA.hold, 9, press, true)
end
function MAKE.Cua(e)
	local open = e.o.mo
	if mem[e.key] ~= nil then
		open = mem[e.key]
	end
	setDoor(e, open, true)
end
function MAKE.CanGat(e)
	e.model:SetAttribute("Gat", mem[e.key] == true)
	e.freeAt = 0
	Loot.prompt(neo(e, "Neo", e.cf * CFrame.new(0, -e.size.Y / 2 + 3, 0)), C.GAT.hold, 9, function(p)
		local now = api.clock()
		if now < e.freeAt then
			return
		end
		e.freeAt = now + C.GAT.cho
		mem[e.key] = not mem[e.key]
		e.model:SetAttribute("Gat", mem[e.key])
		fx("gat", e)
		for _, t in e.to do
			if t.kind == "Cua" then
				local open = not (t.open and not t.shutAt)
				mem[t.key] = open
				if open then
					if t.open then -- vừa gạt đóng lại gạt mở ngay
						t.shutAt = nil
						t.model:SetAttribute("Sap", nil)
					else
						setDoor(t, true)
					end
				else
					t.shutAt = now + C.CUA.dong
					t.model:SetAttribute("Sap", true)
				end
				Loot.say(p, "CQ_GAT_MO")
			elseif t.kind == "CuaTat" and not t.open then
				mem[t.key] = true
				setDoor(t, true)
				Loot.say(p, "CQ_GAT_MO")
			elseif t.kind == "BanDap" then
				t.trap.tat = not t.trap.tat
				mem[t.key] = t.trap.tat
				t.model:SetAttribute("Tat", t.trap.tat)
				Loot.say(p, t.trap.tat and "CQ_GAT_TAT" or "CQ_GAT_BAT")
			end
		end
	end, true)
end
function MAKE.BanDap(e)
	e.trap = C.trap(e.o)
	if mem[e.key] ~= nil then
		e.trap.tat = mem[e.key]
	end
	e.model:SetAttribute("Tat", e.trap.tat)
end
function MAKE.TuongNut(e)
	e.left = mem[e.key .. "#"] or e.o.ben
	e.model:SetAttribute("Con", e.left)
end
function MAKE.DenTru(e)
	e.model:SetAttribute("Sang", mem[e.key] == true)
	Loot.prompt(neo(e, "Neo", e.cf * CFrame.new(0, -e.size.Y / 2 + 3, 0)), C.DEN.hold, 9, function(p)
		if not mem[e.key] then
			mem[e.key] = true
			e.model:SetAttribute("Sang", true)
			fx("den", e)
			Loot.say(p, "CQ_DEN")
		end
	end, true)
end

function MAKE.ChuongLon(e)
	e.model:SetAttribute("Xong", mem[e.key] == true)
	e.model:SetAttribute("Tam", e.o.tam)
	Loot.prompt(neo(e, "Neo", e.cf * CFrame.new(0, -e.size.Y / 2 + 3, 0)), C.CHUONG.hold, 11, function(p)
		ring(e, p)
	end, true)
end

-- rương phòng ẩn: đúng loại rương của Loot, tên cố định nên ai mở rồi thì hết cả trận. Đứng bên kia vách thì không mở được
function MAKE.RuongAn(e)
	local at = e.cf * CFrame.new(0, -e.size.Y / 2, 0)
	local c = at.Position
	e.model = Loot.hidden("RuongAn_" .. e.key:gsub("/", "_"), at, math.min(3, e.o.bac + day - 1), e.o.kieu, function(m)
		return Mobs.env.see(m.x, m.y, m.z, c.X, c.Y, c.Z)
	end)
end

local SOLID = { CuaTat = true, Cua = true, TuongNut = true, LoTen = true, TuongGia = true } -- có khối Chan chặn người
local BARE = { BaoDong = true } -- chỉ là một chỗ đứng, không có hình

local ONLY_PART = { BaoDong = true, Khu = true, SuongCua = true, RuongAn = true, QuaiAn = true } -- chỉ đánh dấu chỗ, không nhận Model

-- mọi mốc mang thẻ trong map, đọc ra danh sách
local function scan()
	local list, bad = {}, {}
	for _, loai in C.THU_TU do
		local kind = C.LA[loai] or loai
		for _, src in CollectionService:GetTagged(C.THE[loai]) do
			if not src:IsDescendantOf(workspace) or src:IsDescendantOf(world) then
				continue
			end
			local cf, size
			if src:IsA("BasePart") and not Rung.MAKE[kind] and not Dam.MAKE[kind] and kind ~= "NhuaSong" then
				cf, size = src.CFrame, src.Size
			elseif src:IsA("Model") and not ONLY_PART[kind] then
				local chan = kind == "TuongGia" and src.PrimaryPart or C.HOP[loai] and src:FindFirstChild(C.HOP[loai], true) -- hình trang trí nhô ra ngoài, lấy đúng khối chặn
				if chan then
					cf, size = chan.CFrame, chan.Size
				else
					cf, size = src:GetBoundingBox()
				end
			else
				table.insert(bad, src:GetFullName() .. (ONLY_PART[kind] and ": thẻ này phải gắn trên một khối (Part)" or ": thẻ phải gắn trên khối hoặc Model"))
				continue
			end
			local a = src:GetAttributes()
			local id = type(a.Id) == "string" and a.Id ~= "" and a.Id or nil
			local scope, o = scopeOf(src), C.read(loai, a)
			local p = cf.Position
			local key = scope .. "/" .. kind .. "/" .. (id or ("%d_%d_%d"):format(math.round(p.X), math.round(p.Y), math.round(p.Z)))
			table.insert(list, { key = key, kind = kind, id = id, scope = scope, noi = o.noi, o = o, re = a.Re ~= nil, src = src, cf = cf, size = size, box = boxOf(cf, size), chan = SOLID[kind] })
		end
	end
	return list, bad
end

-- ===== trời theo khu: gửi cả danh sách qua một thuộc tính, máy khách tự tính đang ở khu nào =====
local function zones()
	local out = {}
	for _, e in by.Khu or {} do
		local b, o = e.box, e.o
		table.insert(out, { x = b.x, y = b.y, z = b.z, lx = b.lx, lz = b.lz, sx = b.sx, sy = b.sy, sz = b.sz, troi = o.troi, suong = o.suong, tieng = o.tieng, to = o.to, ten = o.ten })
	end
	world:SetAttribute("Khu", #out > 0 and HttpService:JSONEncode(out) or nil)
end

-- ===== API =====
function CoQuan.init(theApi)
	api = theApi
	local home = workspace:WaitForChild("DiaDiem") -- nằm trong này thì quái (Mobs.readMap) và ChongHack tự tính là tường
	world, fogs = Instance.new("Folder"), Instance.new("Folder")
	world.Name, fogs.Name = "CoQuan", "SuongCua"
	world.Parent, fogs.Parent = home, home
	local kit = {
		api = api, world = world, by = by, mem = mem, neo = neo, fx = fx, tellNear = tellNear, boxOf = boxOf, spot = bellSpot,
		day = function() return day end,
		turn = function() return turn end,
	}
	Rung.init(kit)
	Dam.init(kit)
	for _, phan in { Rung, Dam } do
		for kind, fn in phan.MAKE do
			MAKE[kind] = fn
		end
	end
	local nem = Fight.onThrow
	Fight.onThrow = function(...)
		nem(...)
		Dam.onThrow(...)
	end
	local old = Fight.onSwing
	Fight.onSwing = function(p, s, now)
		if old then
			old(p, s, now)
		end
		onSwing(p, s, now)
	end
end

function CoQuan.stop()
	turn += 1
	Rung.stop()
	Dam.stop()
	for src, parent in away do
		if parent == workspace or parent:IsDescendantOf(workspace) then
			src.Parent = parent
		else
			src:Destroy() -- công trình của trận trước đã dọn
		end
	end
	for _, e in by.BaoDong or {} do
		if e.mob then
			Mobs.remove(e.mob)
		end
	end
	for _, e in by.QuaiAn or {} do
		if e.mob then
			Mobs.remove(e.mob)
		end
	end
	for _, e in by.RuongAn or {} do
		e.model:Destroy()
	end
	for _, e in by.ChuongLon or {} do
		if e.giu then
			shrink(e)
		end
	end
	for _, t in { away, all, by, arrows, hintAt } do
		table.clear(t)
	end
	world:ClearAllChildren()
	world:SetAttribute("Khu", nil)
end

-- gọi sau Mobs.start và DiaDiem.start
function CoQuan.start(n: number)
	CoQuan.stop()
	local _, seed = Loot.seed()
	if n <= 1 or seed ~= lastSeed then
		table.clear(mem)
	end
	lastSeed, day, slowAt = seed, n, 0
	local list, bad = scan()
	local keep = {}
	for _, e in list do
		if all[e.key] then
			table.insert(bad, e.key .. " bị trùng, bỏ mốc sau")
		else
			all[e.key] = e
			table.insert(keep, e)
		end
	end
	local to, more = C.link(keep)
	table.move(more, 1, #more, #bad + 1, bad)
	for _, e in keep do
		e.to = to[e.key]
		if e.kind == "SuongCua" or e.kind == "Khu" then
			if e.src:IsA("BasePart") then
				e.src.Transparency, e.src.CanCollide, e.src.CanQuery = 1, false, false
			end
		elseif (e.kind == "TuongNut" or e.kind == "TuongGia") and mem[e.key] then -- đã vỡ từ hôm trước
			if e.src:IsA("Model") then
				away[e.src] = e.src.Parent
				e.src.Parent = nil
			else
				e.src.Transparency, e.src.CanCollide, e.src.CanQuery = 1, false, false
			end
			all[e.key] = nil
			continue
		elseif e.kind == "RuongAn" or e.kind == "QuaiAn" then
			e.src.Transparency, e.src.CanCollide, e.src.CanQuery = 1, false, false
			if e.kind == "RuongAn" then
				MAKE.RuongAn(e)
			end
		elseif BARE[e.kind] then
			if e.src:IsA("BasePart") then
				e.src.Transparency, e.src.CanCollide, e.src.CanQuery = 1, false, false
			end
			e.model = Instance.new("Model")
			e.model.Name = e.key:gsub("/", "_")
			e.model:SetAttribute("Loai", e.kind)
			e.model.Parent = world
		else
			build(e, world)
			if MAKE[e.kind] then
				MAKE[e.kind](e)
			end
		end
		by[e.kind] = by[e.kind] or {}
		table.insert(by[e.kind], e)
	end
	Rung.start()
	Dam.start()
	zones()
	for _, s in bad do
		warn("[CO QUAN] " .. s)
	end
	CoQuan.bad = bad
end

function CoQuan.step(now: number, dt: number)
	local people = Loot.team()
	local foes = nil
	local function near(e): boolean
		for _, m in people do
			if (m.x - e.box.x) ^ 2 + (m.z - e.box.z) ^ 2 < NEAR * NEAR then
				foes = foes or Mobs.foes()
				return true
			end
		end
		return false
	end
	for _, e in by.BanDap or {} do
		if near(e) or e.trap.state ~= "san" then
			local on, who = pressing(e, foes or {})
			local what = C.trapStep(e.trap, now, on)
			if what == "lun" then
				e.who = who
				e.model:SetAttribute("Lun", true)
				fx("lun", e)
			elseif what == "ban" then
				for _, t in e.to do
					if t.kind == "LoTen" then
						volley(t, e.who, now)
					end
				end
			elseif what == "len" then
				e.model:SetAttribute("Lun", nil)
			end
		end
	end
	for _, e in by.Cua or {} do
		if e.shutAt and now >= e.shutAt then
			near(e)
			if not someoneIn(e.box, 1.5, foes or {}) then
				setDoor(e, false)
			end
		end
	end
	flyArrows(now)
	charges(now)
	bells(now, dt)
	Rung.step(now, dt)
	Dam.step(now, dt)
	if now >= slowAt or slowAt > now + 2 then
		slowAt = now + 0.5
		posts()
	end
end

-- ===== bàn thờ Vật Tế trước sân boss =====
-- Run gọi mỗi khi dời sân (ngày mới, trại nghỉ), sau start. Map đặt mốc CoQuan_BanTho gần sân thì dùng mốc đó, không thì dựng cạnh đường vào cổng.
-- giua: tâm sân, hướng +Z là phía cổng. dat(cf): chỗ mặt đất ngay dưới
function CoQuan.altar(giua: CFrame, dat: (CFrame) -> CFrame)
	CoQuan.te = false
	local cf, size, best = nil, Vector3.new(6, 5, 4), 130
	for _, src in CollectionService:GetTagged(C.THE.BanTho) do
		if src:IsDescendantOf(workspace) and src:IsA("BasePart") then
			src.Transparency, src.CanCollide, src.CanQuery = 1, false, false
			local d = (src.Position - giua.Position).Magnitude
			if d < best then
				cf, size, best = src.CFrame, src.Size, d
			end
		end
	end
	if not cf then
		cf = dat(giua * CFrame.new(C.TE.cho[1], 0, C.TE.cho[2]) * CFrame.Angles(0, math.rad(C.TE.cho[3]), 0)) * CFrame.new(0, size.Y / 2, 0)
	end
	local m, hinh = Instance.new("Model"), Instance.new("Model")
	m.Name, hinh.Name, m.ModelStreamingMode = "BanTho", "Hinh", Enum.ModelStreamingMode.Atomic
	m:SetAttribute("Loai", "BanTho")
	DRAW.BanTho(hinh, cf, size)
	hinh.Parent = m
	local e = { model = m, box = boxOf(cf, size) }
	Loot.prompt(neo(e, "Neo", cf * CFrame.new(0, -size.Y / 2 + 3, 0)), C.TE.hold, 10, function(p)
		if CoQuan.te then
			Loot.say(p, "CQ_TE_ROI")
		elseif not Loot.useTe() then
			Loot.say(p, "CQ_TE_THIEU")
		else
			CoQuan.te = true
			m:SetAttribute("Sang", true)
			fx("te", e, { userId = p.UserId })
		end
	end, true)
	m.Parent = world
end

function CoQuan.leave(p: Player)
	hintAt[p] = nil
end

-- cổng sân boss đóng lại thì buông màn sương ở cửa, mở ra thì tan. at: tâm sân, rao: các khối cổng sẵn có của sân (dùng khi map không đặt mốc)
function CoQuan.gate(shut: boolean, at: Vector3, rao: { BasePart })
	fogs:ClearAllChildren()
	if not shut then
		return
	end
	local function veil(cf: CFrame, size: Vector3, solid: boolean)
		local m = Instance.new("Model")
		m.Name = "SuongCua"
		m:SetAttribute("Loai", "SuongCua")
		local hinh = Instance.new("Model")
		hinh.Name = "Hinh"
		DRAW.SuongCua(hinh, cf, size)
		hinh.Parent = m
		if solid then
			part(m, "Chan", "da", cf, size, true).Transparency = 1
		end
		m.Parent = fogs
	end
	local n = 0
	for _, src in CollectionService:GetTagged(C.THE.SuongCua) do
		if src:IsA("BasePart") and src:IsDescendantOf(workspace) and (src.Position - at).Magnitude <= GATE then
			src.Transparency, src.CanCollide, src.CanQuery = 1, false, false
			veil(src.CFrame, src.Size, true)
			n += 1
		end
	end
	if n > 0 then
		return
	end
	-- map chưa đặt mốc: phủ vừa khung song sắt của cổng, theo hướng của rào vô hình (rào thì rộng cả cạnh sân)
	local axis, lo, hi = nil, Vector3.one * math.huge, Vector3.one * -math.huge
	for _, b in rao do
		axis = b.Name:match("^RaoVoHinh") and b.CFrame or axis
	end
	for _, b in axis and rao or {} do
		if b.Name:match("^SongSat") then
			local cf = (axis :: CFrame):ToObjectSpace(b.CFrame)
			for _, i in { -0.5, 0.5 } do
				for _, j in { -0.5, 0.5 } do
					for _, k in { -0.5, 0.5 } do
						local v = cf * (b.Size * Vector3.new(i, j, k))
						lo, hi = lo:Min(v), hi:Max(v)
					end
				end
			end
		end
	end
	if lo.X < hi.X then
		local size = hi - lo
		veil((axis :: CFrame) * CFrame.new((lo + hi) / 2), Vector3.new(size.X, size.Y, math.max(size.Z + 0.6, 1.4)), false)
	end
end

function CoQuan.debug()
	return all, by, mem, arrows
end

return CoQuan
