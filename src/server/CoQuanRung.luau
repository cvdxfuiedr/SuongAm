-- Cơ quan của rừng: Mắt Than, Nhựa Sống, võng dây leo, thân cây treo, hố lá, sàn kéo dây, tổ quạ treo, quạ canh. CoQuan đọc thẻ, dựng hình rồi gọi vào đây.
-- Luật ở shared/RungLogic, hình động ở client/CoQuanRungView. Bên vẽ map dựng sẵn từng món, khối tàng hình "Vung" là tầm tác dụng.
local HttpService = game:GetService("HttpService")
local Shared = game:GetService("ReplicatedStorage").Shared
local C = require(Shared.CoQuanLogic)
local R = require(Shared.RungLogic)
local M = require(Shared.MobConfig)
local RunConfig = require(Shared.RunConfig)
local ChongHack = require(script.Parent.ChongHack)
local Fight = require(script.Parent.Fight)
local Loot = require(script.Parent.Loot)
local Mobs = require(script.Parent.Mobs)

local Rung = {}
local CAMP = 960 -- số trại chung của đợt quái Mắt Than
local LONG = require(Shared.DamCoQuan).LONG.hold
local TRO = Color3.fromRGB(74, 72, 70)
local kit, by, mem -- đồ dùng chung của CoQuan
local seq, birdAt = 0, 0
local waves = {} -- quái Mắt Than còn đợi chỗ đứng: { e, kinds, at }

local function drop(m: Instance?)
	if m then
		m:Destroy()
	end
end

local function lights(m: Instance?, on: boolean)
	for _, d in m and m:GetDescendants() or {} do
		if d:IsA("Light") or d:IsA("ParticleEmitter") then
			d.Enabled = on
		end
	end
end

local function paint(m: Instance?, color: Color3, material: Enum.Material?)
	for _, d in m and m:GetDescendants() or {} do
		if d:IsA("BasePart") and d.Transparency < 1 then
			d.Color, d.Material = color, material or d.Material
		end
	end
end

local function hinh(e): Instance
	return e.model.Hinh
end

-- quái đang rượt hay đang húc thì mới dính bẫy: con đứng chơi, đi dạo không tự làm hỏng bẫy của đội
local function hunting(m): boolean
	return m.state ~= "idle" and m.state ~= "home" and m.state ~= "stagger"
end

local function people(e, r: number): boolean
	for _, m in Loot.team() do
		if (m.x - e.box.x) ^ 2 + (m.z - e.box.z) ^ 2 < r * r then
			return true
		end
	end
	return false
end

-- ===== Mắt Than, Nhựa Sống =====
local function eyes(): (number, number)
	local n, all = 0, by.MatThan or {}
	for _, e in all do
		n += mem[e.key] and 1 or 0
	end
	return n, #all
end

local function sap()
	local n, all = eyes()
	local list = {}
	for _, e in by.MatThan or {} do
		table.insert(list, { x = e.box.x, z = e.box.z, tat = mem[e.key] == true })
	end
	kit.world:SetAttribute("MatThan", #list > 0 and HttpService:JSONEncode(list) or nil) -- máy khách cần cả mắt ở xa để biết mình đang ở vùng nào
	for _, e in by.NhuaSong or {} do
		local h = hinh(e)
		for i = 1, 3 do
			local den = h:FindFirstChild("Tru" .. i)
			local on = n >= math.ceil(i / 3 * all) and all > 0
			local got = mem[e.key]
			for _, d in den and den:GetDescendants() or {} do
				if d:IsA("BasePart") and d.Name == "Den" then
					d.Color = got and (R.NHUA[i] == got and Color3.fromRGB(214, 202, 110) or TRO) or on and Color3.fromRGB(255, 170, 70) or Color3.fromRGB(70, 34, 22)
				end
			end
		end
		if n >= all and not e.open then
			e.open = true
			drop(h:FindFirstChild("Vo"))
			lights(h:FindFirstChild("Nhua"), true)
			e.model:SetAttribute("Mo", true)
			for i, id in mem[e.key] and {} or R.NHUA do
				local tru = h:FindFirstChild("Tru" .. i)
				local at = tru and tru:GetBoundingBox().Position or e.cf.Position
				Loot.prompt(kit.neo(e, "Nhua" .. i, CFrame.new(at)), 1, 7, function(p)
					if mem[e.key] then
						return
					end
					mem[e.key] = id
					e.model:SetAttribute("Chon", id)
					sap()
					Loot.sap(id)
					kit.fx("nhua", e, { userId = p.UserId, id = id })
				end, true)
			end
		end
		e.model:SetAttribute("Chon", mem[e.key] or nil)
	end
end

-- hai loại quái của trại gần nhất, trại không ghi hay game chưa có thì lấy loại mặc định
local function kinds(b): (string, string)
	local map = workspace:FindFirstChild("BanDo")
	local moc = map and map:FindFirstChild("Moc")
	local best, near = nil, math.huge
	for _, d in moc and moc:GetChildren() or {} do
		if d:IsA("BasePart") and d.Name:match("^Trai%d+$") then
			local far = (d.Position.X - b.x) ^ 2 + (d.Position.Z - b.z) ^ 2
			if far < near then
				best, near = d, far
			end
		end
	end
	local function ok(v: any, def: string): string
		return type(v) == "string" and M.KINDS[v] and not M.KINDS[v].big and not M.KINDS[v].ruong and v or def -- Gấu Than mỗi trại một con, không kéo tới cả đàn
	end
	return ok(best and best:GetAttribute("Quai1"), R.MAT.mac[1]), ok(best and best:GetAttribute("Quai2"), R.MAT.mac[2])
end

local function snuff(e, p: Player)
	if mem[e.key] then
		return
	end
	mem[e.key] = true
	local now, b, team = kit.api.clock(), e.box, Loot.team()
	e.model:SetAttribute("Tat", true)
	e.model:SetAttribute("DaDap", true) -- script thời tiết đọc
	local h = hinh(e)
	drop(h:FindFirstChild("Lua"))
	paint(h:FindFirstChild("Loi"), TRO, Enum.Material.Slate)
	for i, m in Mobs.list() do
		if m.state == "idle" and not m.gac and not m.rieng and not m.k.big and not m.k.flee and (m.x - b.x) ^ 2 + (m.z - b.z) ^ 2 < R.MAT.thuc ^ 2 then
			m.wakeAt, m.wakeKey = now + 0.4 + i % 6 * 0.2, p
		end
	end
	local a, c = kinds(b)
	local q, list = R.MAT.quan[math.clamp(#team, 1, #R.MAT.quan)], {}
	for i, k in { a, c } do
		for _ = 1, q[i] do
			table.insert(list, k)
		end
	end
	table.insert(waves, { e = { box = b, o = { tam = R.MAT.tam }, rand = Random.new() }, list = list, at = now + 1, till = now + 20 })
	for _, m in team do
		Loot.souls(m.player, R.MAT.dom)
	end
	local n, all = eyes()
	kit.fx("mat", e, { userId = p.UserId, n = n, all = all })
	sap()
end

-- thả dần từng con, chưa có chỗ đứng thì nhịp sau thử lại
local function pour(now: number)
	for i = #waves, 1, -1 do
		local w = waves[i]
		if #w.list == 0 or now > w.till then
			table.remove(waves, i)
		elseif now >= w.at then
			w.at = now + 0.3
			local team = Loot.team()
			local best, near = nil, math.huge
			for _, m in team do
				local d = (m.x - w.e.box.x) ^ 2 + (m.z - w.e.box.z) ^ 2
				if not m.dead and d < near then
					best, near = m.player, d
				end
			end
			local x, y, z = kit.spot(w.e, team)
			if x and Mobs.spawn(w.list[1], x, y, z, { bac = math.min(3, kit.day()), target = best, camp = CAMP, leash = 90 }) then
				table.remove(w.list, 1)
			end
		end
	end
end

-- ===== võng =====
local function nets(now: number, foes)
	for _, e in by.Vong or {} do
		if not mem[e.key] then
			for _, f in foes() do
				local m = f.ref
				if (m.k.big or m.elite) and hunting(m) and C.within(e.box, f.x, f.y, f.z, f.radius * 0.5, 3) then
					mem[e.key] = true
					Mobs.snare(m, e.o.giu, now)
					drop(hinh(e):FindFirstChild("Luoi"))
					e.model:SetAttribute("Roi", true)
					e.model:SetAttribute("DaDung", true)
					kit.fx("vong", e, { id = m.id, secs = e.o.giu })
					break
				end
			end
		end
	end
end

-- ===== thân cây treo =====
local function cut(e, now: number)
	if mem[e.key] then
		return
	end
	mem[e.key] = true
	local t0, b = now + e.o.tre, e.box
	e.roi, e.qua, e.trung = t0, 0, {}
	e.model:SetAttribute("Roi", t0)
	kit.fx("cay", e, { t = t0 })
	seq += 1
	kit.api.addStrike({
		s = { name = "ThanCayTreo", id = 0, seq = seq, t = t0 + R.CAY.secs / 2, x = b.x, y = b.y - b.sy / 2, z = b.z, cfg = { anyDir = true } },
		damage = math.floor(R.CAY.damage * C.dayMult(kit.day()) + 0.5), world = true,
		test = function(st, evalT, px, pz, _, prev)
			local v = e.cf:PointToObjectSpace(Vector3.new(px, b.y, pz))
			local at = R.quet((prev or evalT - 0.05) - t0, evalT - t0, e.dau, v.X, v.Z, 1)
			if at then
				return "hit", t0 + at
			end
			return evalT > t0 + R.CAY.secs and "miss" or "wait", st.t
		end,
	})
end

local function trees(now: number, foes)
	for _, e in by.CayTreo or {} do
		if e.roi and now >= e.roi then
			local t = now - e.roi
			for _, f in e.qua <= R.CAY.secs and foes() or {} do
				if not e.trung[f.ref] and math.abs(f.y - (e.box.y - e.box.sy / 2)) < R.CAY.cao then
					local v = e.cf:PointToObjectSpace(Vector3.new(f.x, e.box.y, f.z))
					if R.quet(e.qua, t, e.dau, v.X, v.Z, f.radius) then
						e.trung[f.ref] = true
						local out = Mobs.strike(e.by, f.ref, { damage = R.CAY.quai * C.dayMult(kit.day()), poise = R.CAY.poise }, now, e.box.x, e.box.z)
						if out then
							Fight.toAll("mobHit", { userId = e.by and e.by.UserId or 0, kind = "bay", hits = { out } })
						end
					end
				end
			end
			e.qua = t
			if t > R.CAY.secs then
				e.roi = nil
			end
		end
	end
end

-- ===== hố lá =====
local function inPit(e, x: number, y: number, z: number, pad: number): boolean
	return (x - e.box.x) ^ 2 + (z - e.box.z) ^ 2 <= (R.HO.r + pad) ^ 2 and math.abs(y - e.san) < 3
end

local function pits(now: number, foes)
	for _, e in by.HoLa or {} do
		if e.sup then
			if now >= e.sup then
				e.sup = nil
				for _, f in foes() do
					if inPit(e, f.x, f.y, f.z, f.radius * 0.5) and Mobs.has(f.ref) then
						local out = Mobs.strike(e.by, f.ref, { damage = R.HO.quai * C.dayMult(kit.day()), poise = 0 }, now, e.box.x, e.box.z)
						if out then
							Fight.toAll("mobHit", { userId = e.by and e.by.UserId or 0, kind = "bay", hits = { out } })
						end
						if Mobs.has(f.ref) then
							Mobs.snare(f.ref, e.o.giu, now)
						end
					end
				end
			end
		elseif not mem[e.key] and people(e, 60) then
			local who, on = nil, false
			for _, m in Loot.team() do
				if not m.dead and inPit(e, m.x, m.y, m.z, 0) and math.abs(m.y - e.san) < 1.6 then
					who, on = m.player, true
				end
			end
			for _, f in on and {} or foes() do
				if hunting(f.ref) and inPit(e, f.x, f.y, f.z, 0) then
					local t = f.ref.target
					who, on = typeof(t) == "Instance" and t:IsA("Player") and t or nil, true
					break
				end
			end
			if on then
				mem[e.key] = true
				local t0 = now + R.HO.tre
				e.sup, e.by = t0, who
				e.model:SetAttribute("Roi", t0)
				kit.fx("ho", e, { t = t0 })
				seq += 1
				kit.api.addStrike({
					s = { name = "HoLa", id = 0, seq = seq, t = t0, x = e.box.x, y = e.san, z = e.box.z, cfg = {} },
					damage = math.floor(R.HO.damage * C.dayMult(kit.day()) + 0.5), world = true,
					test = function(_, evalT, px, pz)
						if evalT < t0 then
							return "wait", t0
						end
						return (px - e.box.x) ^ 2 + (pz - e.box.z) ^ 2 <= R.HO.r ^ 2 and "hit" or "miss", t0
					end,
					onHit = function(p, at)
						Fight.cham(p, at + R.HO.cham)
						Loot.say(p, "R_HO")
					end,
				})
			end
		end
	end
end

-- ===== sàn kéo dây =====
local function onBoard(e, m, h: number, pad: number, up: number): boolean
	local v = e.cf:PointToObjectSpace(Vector3.new(m.x, m.y, m.z))
	return math.abs(v.X) <= R.SAN.rong + pad and math.abs(v.Z) <= R.SAN.rong + pad and math.abs(v.Y - h) <= up
end

local function send(e, to: number, wait: number)
	if e.di or e.cao == to then
		return
	end
	e.di = { tu = e.cao, den = to, luc = kit.api.clock() + wait }
	e.model:SetAttribute("Tu", e.cao)
	e.model:SetAttribute("Den", to)
	e.model:SetAttribute("Luc", e.di.luc)
	kit.fx("san", e, { t = e.di.luc })
end

local function place(e, h: number)
	e.cao = h
	for name, cf in e.goc do
		local m = hinh(e):FindFirstChild(name)
		if m then
			m:PivotTo(CFrame.new(0, h, 0) * cf)
		end
	end
end

local function lifts(now: number)
	for _, e in by.SanKeo or {} do
		if e.di then
			local h, done = R.san(e.di, now)
			local down = e.di.den < e.di.tu
			if now >= e.di.luc then
				for _, m in Loot.team() do
					if down and h < 7.5 and m.y - e.cf.Y < h - 2 and onBoard(e, m, 0, 0.5, 9) then -- sàn sắp đè: đẩy ra phía ngoài
						ChongHack.place(m.player, e.cf * CFrame.new(0, 3.4, R.SAN.rong + 4))
					elseif onBoard(e, m, h, 1, 9) then
						ChongHack.grant(m.player, { kind = "san", y = e.cf.Y + h + 3.2 })
					end
				end
			end
			if done then
				place(e, h)
				e.di, e.vang = nil, now
			end
		elseif e.cao > 0 and not e.o.long then
			for _, m in Loot.team() do
				if not m.dead and onBoard(e, m, e.cao, 12, 12) then
					e.vang = now
					break
				end
			end
			if now - e.vang > R.SAN.doi then
				send(e, 0, 0.5)
			end
		end
	end
end

-- ===== tổ quạ treo =====
local function nest(e, p: Player, now: number)
	if mem[e.key] then
		return
	end
	mem[e.key] = true
	e.model:SetAttribute("Roi", now)
	e.model:SetAttribute("DaDung", true)
	kit.fx("to", e, { t = now })
	local mine, b = kit.turn(), e.box
	task.delay(R.TO.roi, function()
		if mine ~= kit.turn() then
			return
		end
		C.noise(Mobs.list(), b.x, b.z, R.TO.keu, kit.api.clock())
		local rng = Random.new(#e.key * 7919 + math.floor(b.x * 13 + b.z * 31))
		for _ = 1, e.o.bac do
			local d = R.TO_DO[rng:NextInteger(1, #R.TO_DO)]
			for _, m in Loot.team() do
				if m.player == p or (m.x - b.x) ^ 2 + (m.z - b.z) ^ 2 <= R.TO.tam ^ 2 then
					Loot.use(m.player, d[1], d[2])
				end
			end
		end
	end)
end

-- ===== quạ canh =====
local function crowDown(e, now: number)
	if mem[e.key] then
		return
	end
	mem[e.key], e.g = true, nil
	e.model:SetAttribute("Roi", now)
	kit.fx("quarot", e, { t = now })
end

local function crows(now: number, dt: number)
	for _, e in by.HinhQua or {} do
		local tro = e.canh
		if tro and not mem[e.key] and people(e, C.BAO.thay + 30) then
			local b, g = e.box, e.g or C.guard()
			e.g = g
			if g.bao then
				if now < g.lai then
					continue
				end
				g = C.guard()
				e.g = g
			end
			e.yaw0 = e.yaw0 or math.atan2(-b.lx, -b.lz)
			-- chỗ đứng để tính tầm nhìn: mặt đất dưới cành
			local me, seen = { x = b.x, y = e.dat, z = b.z, yaw = e.yaw or e.yaw0 }, nil
			for _, p in Loot.team() do
				if C.spots(me, p, function()
					return Mobs.env.see(b.x, b.y - 3.4, b.z, p.x, p.y, p.z)
				end) then
					seen = p
					break
				end
			end
			if not seen and g.muc <= 0 then
				e.yaw = e.yaw0 + math.sin(now * 2 * math.pi / C.BAO.nhip) * C.BAO.quet
			end
			local what = C.guardStep(g, seen ~= nil, dt)
			if seen ~= nil ~= (e.model:GetAttribute("Nghi") == true) then
				e.model:SetAttribute("Nghi", seen ~= nil or nil)
			end
			if what == "nghi" then
				kit.fx("quanghi", e)
			elseif what == "bao" then
				g.lai = now + C.BAO.lai
				e.model:SetAttribute("Nghi", nil)
				local n = 0
				for _, m in Mobs.list() do
					if C.hears(m, b.x, b.z, tro.o.tam) then
						m.wakeAt, m.wakeKey = now + 0.3 + n % 5 * 0.15, seen.player
						n += 1
					end
				end
				kit.fx("quakeu", e, { r = tro.o.tam })
				kit.tellNear(b, 90, "R_QUA")
				local bay = 0
				for _, m in e.bay or {} do
					bay += Mobs.has(m) and 1 or 0
				end
				e.bay = bay > 0 and e.bay or {}
				local team = Loot.team()
				for i = 1, bay > 0 and 0 or R.QUA.goi[math.clamp(#team, 1, #R.QUA.goi)] do
					local a = i * 2.4
					local m = Mobs.spawn("QuaChanSat", seen.x + math.cos(a) * 26, seen.y, seen.z + math.sin(a) * 26, { bac = math.min(3, tro.o.bac + kit.day() - 1), target = seen.player, leash = 110, thuong = true })
					if m then
						table.insert(e.bay, m)
					end
				end
			end
		end
	end
end

-- ===== Gió Đổi Chiều: hình và tiếng do script ThoiTiet của map tự chạy theo thuộc tính GioDoi =====
local gio = { at = nil, pha = nil, quaAt = 0, qua = {} }
local LOI = { bao = "R_GIO", gio = "R_GIO_DO", quang = "R_GIO_QUANG" }
local function wind(now: number)
	if not gio.at then
		return
	end
	local pha = R.gioPha(now - gio.at)
	if pha ~= gio.pha then
		gio.pha = pha
		if pha == "bao" then
			workspace:SetAttribute("GioDoi", workspace:GetServerTimeNow())
		elseif not pha then
			gio.at = nil
		end
		for _, m in LOI[pha] and Loot.team() or {} do
			Loot.say(m.player, LOI[pha])
		end
	end
	if pha ~= "gio" or now < gio.quaAt then
		return
	end
	gio.quaAt = now + 1
	-- quạ kéo tới người đang đứng trên lưng rễ
	local song = {}
	for _, m in gio.qua do
		if Mobs.has(m) then
			table.insert(song, m)
		end
	end
	gio.qua = song
	if #song >= R.GIO.maxQua then
		return
	end
	local cao = {}
	for _, p in Loot.team() do
		if not p.dead and p.y > R.GIO.cao then
			table.insert(cao, p)
		end
	end
	local p = cao[math.random(1, math.max(1, #cao))]
	if p then
		local a = math.random() * 2 * math.pi
		local m = Mobs.spawn("QuaChanSat", p.x + math.cos(a) * 14, p.y, p.z + math.sin(a) * 14, { bac = math.min(3, kit.day()), target = p.player, leash = 110, thuong = true })
		if m then
			table.insert(gio.qua, m)
			gio.quaAt = now + R.GIO.qua
		end
	end
end
function Rung.gio(at: number?) -- bài thử ép giờ
	if at then
		gio.at, gio.pha = at, nil
	end
	return gio
end

-- ===== mỗi loại lúc bày ra =====
local MAKE = {}
Rung.MAKE = MAKE
function MAKE.MatThan(e)
	if mem[e.key] then
		e.model:SetAttribute("Tat", true)
		drop(hinh(e):FindFirstChild("Lua"))
		paint(hinh(e):FindFirstChild("Loi"), TRO, Enum.Material.Slate)
		return
	end
	Loot.prompt(kit.neo(e, "Neo", e.cf * CFrame.new(0, 3 - e.size.Y / 2, 0)), e.o.hold, math.max(9, e.size.X / 2 + 2), function(p)
		snuff(e, p)
	end, true)
end
function MAKE.Vong(e)
	if mem[e.key] then
		drop(hinh(e):FindFirstChild("Luoi"))
		e.model:SetAttribute("Roi", true)
	end
end
function MAKE.CayTreo(e)
	local h = hinh(e)
	local than, day = h:FindFirstChild("Than"), h:FindFirstChild("Day")
	local v = e.cf:PointToObjectSpace(than and than:GetBoundingBox().Position or e.cf.Position)
	e.dau = v.Z < 0 and -1 or 1
	e.model:SetAttribute("Dau", e.dau)
	local cho = day and day:FindFirstChild("Vung")
	e.day = kit.boxOf(cho and cho.CFrame or e.cf, cho and cho.Size or Vector3.new(3, 5, 3))
	if mem[e.key] then
		e.model:SetAttribute("Roi", 0)
	end
end
function MAKE.HoLa(e)
	e.san = e.box.y - 1.6 -- mặt đất: khối Vung đặt tâm cao hơn đất 1,6
	if mem[e.key] then
		e.model:SetAttribute("Roi", 0)
	end
end
function MAKE.SanKeo(e)
	local h = hinh(e)
	-- khối Vung là cột cao Len + 8, tâm cao hơn mặt sàn Len / 2 + 4
	e.cf = e.cf * CFrame.new(0, -e.size.Y / 2, 0)
	e.goc, e.cao, e.di = {}, 0, nil
	if e.o.long then
		e.model:SetAttribute("Long", true)
		e.model:SetAttribute("MoLong", mem[e.key] == true or nil)
	end
	for _, name in { "San", "Can", "Long" } do -- Long: cái lồng của Lồng Chuông, hai tay kéo CanDuoi, CanTren thì đứng yên
		local m = h:FindFirstChild(name)
		e.goc[name] = m and m:GetPivot()
	end
	local can = h:FindFirstChild("Can")
	local at = can and can:FindFirstChild("Vung") and can.Vung.Position or e.cf.Position + Vector3.new(0, 3, 0)
	at = Vector3.new(at.X, e.cf.Y + 3, at.Z)
	local d = at - e.cf.Position
	e.xaTay = h:FindFirstChild("Banh") and math.max(15, math.sqrt(d.X ^ 2 + d.Z ^ 2) + 5) or nil -- bánh xe nước (Map 3): tay quay đứng ngoài sàn, đứng trên sàn vẫn với tới
	for i, high in { 0, e.o.len } do
		local tay = h:FindFirstChild(i == 1 and "CanDuoi" or "CanTren")
		local cho = tay and (tay:IsA("Model") and tay:GetBoundingBox().Position or tay.Position) or at + Vector3.new(0, high, 0)
		Loot.prompt(kit.neo(e, i == 1 and "NeoDuoi" or "NeoTren", CFrame.new(cho)), e.o.long and i == 1 and not mem[e.key] and LONG or R.SAN.hold, tay and 16 or e.xaTay or i == 1 and 11 or 15, function(p)
			if e.o.long and not mem[e.key] then -- Lồng Chuông (Map 3): phải có người mở từ dưới đáy lên trước
				if i == 2 then
					Loot.say(p, "D_LONG_KHOA")
					return
				end
				mem[e.key] = true
				e.model:SetAttribute("MoLong", true)
				kit.tellNear(e.box, 90, "D_LONG_MO")
			end
			if e.cao == high then
				send(e, e.o.len - high, R.SAN.tre)
			else
				send(e, high, 0.5)
			end
		end, true)
	end
end
function MAKE.ToQua(e)
	if mem[e.key] then
		e.model:SetAttribute("Roi", 0)
	end
	-- gốc cây: đòn nặng, bom vào đây thì tổ cũng rơi
	local g = e.model.Hinh:GetPivot()
	e.goc = kit.boxOf(g * CFrame.new(-0.8, 6, 0), Vector3.new(4, 16, 4))
end
function MAKE.HinhQua(e)
	for _, b in by.BaoDong or {} do
		if b.id == e.id and b.id then
			e.canh, b.qua = b, e
		end
	end
	e.dat = Mobs.env.ground(e.box.x + 0.1, e.box.z, e.box.y - 9) or e.box.y - 9.7
	if mem[e.key] then
		e.model:SetAttribute("Roi", 0)
	end
end

-- ===== đòn đánh, đồ ném =====
-- phát bắn có bị tường che trước khi tới (x, z) không
local function open(s, x: number, z: number): boolean
	local len = math.sqrt(s.lx ^ 2 + s.lz ^ 2)
	local far = math.sqrt((x - s.x) ^ 2 + (z - s.z) ^ 2)
	return Mobs.env.shot(s.x, s.y, s.z, s.lx / len, 0, s.lz / len, far) >= far - 5
end

function Rung.onSwing(p: Player, s, now: number)
	local shot = s.kind == "shot"
	for _, e in by.CayTreo or {} do
		if not mem[e.key] and (shot and C.shotAt(e.day, s) or not shot and C.struck(e.day, s)) then
			e.by = p
			cut(e, now)
		end
	end
	for _, e in by.ToQua or {} do
		if not mem[e.key] then
			local b = e.box
			if shot and R.ban(s, b.x, b.y, b.z, R.TO.rong, R.TO.cao) and open(s, b.x, b.z) or (s.kind == "heavy" or s.kind == "finish" or s.kind == "bom") and C.struck(e.goc, s) then
				nest(e, p, now)
			end
		end
	end
	for _, e in shot and by.HinhQua or {} do
		if not mem[e.key] and R.ban(s, e.box.x, e.box.y, e.box.z, R.QUA.rong, R.QUA.cao) and open(s, e.box.x, e.box.z) then
			crowDown(e, now)
		end
	end
end

-- món ném bay từ a tới b
function Rung.onThrow(p: Player, a, b, secs: number)
	local mine = kit.turn()
	task.delay(secs, function()
		if mine ~= kit.turn() then
			return
		end
		local now = kit.api.clock()
		for _, e in by.ToQua or {} do
			if not mem[e.key] and R.nem(a, b, e.box.x, e.box.y, e.box.z, R.TO.nem, R.TO.cao) then
				nest(e, p, now)
			end
		end
		for _, e in by.HinhQua or {} do
			if not mem[e.key] and R.nem(a, b, e.box.x, e.box.y, e.box.z, R.TO.nem, R.QUA.cao) then
				crowDown(e, now)
			end
		end
	end)
end

-- ===== CoQuan gọi =====
function Rung.init(theKit)
	kit = theKit
	by, mem = kit.by, kit.mem
	Fight.onThrow = Rung.onThrow
	Mobs.mu = function(p)
		return R.gioNhin(gio.pha, p.y)
	end
	Mobs.tat = function(x, z) -- vùng này Mắt Than dập rồi thì xác Thợ Đốt Than thôi nổ
		local list = {}
		for _, e in by.MatThan or {} do
			table.insert(list, { x = e.box.x, z = e.box.z, tat = mem[e.key] == true })
		end
		local mat = R.vung(list, x, z)
		return mat ~= nil and mat.tat
	end
end

function Rung.start() -- mọi món đã bày xong
	birdAt = 0
	sap()
	gio = { at = nil, pha = nil, quaAt = 0, qua = {} }
	workspace:SetAttribute("GioDoi", nil)
	if RunConfig.MAP == 2 then
		local _, seed = Loot.seed()
		gio.at = kit.api.clock() + R.gioLuc(seed, kit.day(), RunConfig.NHANH)
	end
end

function Rung.stop()
	table.clear(waves)
	gio.at, gio.pha = nil, nil
	workspace:SetAttribute("GioDoi", nil)
	kit.world:SetAttribute("MatThan", nil)
end

function Rung.step(now: number, dt: number)
	local list
	local function foes()
		list = list or Mobs.foes()
		return list
	end
	pour(now)
	wind(now)
	nets(now, foes)
	trees(now, foes)
	pits(now, foes)
	lifts(now)
	if now >= birdAt or birdAt > now + 1 then -- quạ nhìn mỗi 0,15 giây là đủ
		crows(now, birdAt > 0 and math.clamp(now - birdAt + 0.15, 0.15, 0.3) or 0.15)
		birdAt = now + 0.15
	end
end

return Rung
