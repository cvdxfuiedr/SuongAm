-- Cơ quan của Map 3: Bể Cống, Bè Kéo Dây, Cầu Ván Mục, Chuông Thuyền, Thùng Nổi, Thuyền Tang Không Người. CoQuan đọc thẻ, dựng hình rồi gọi vào đây (như CoQuanRung).
-- Sàn Bánh Xe và Lồng Chuông chạy bằng luật sàn kéo dây của CoQuanRung. Luật ở shared/DamCoQuan, hình động ở client/CoQuanDamView.
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Shared = game:GetService("ReplicatedStorage").Shared
local C = require(Shared.CoQuanLogic)
local K = require(Shared.DamCoQuan)
local N = require(Shared.NuocLogic)
local R = require(Shared.RungLogic)
local ChongHack = require(script.Parent.ChongHack)
local Loot = require(script.Parent.Loot)
local Mobs = require(script.Parent.Mobs)
local Nuoc = require(script.Parent.Nuoc)

local Dam = { epThuyen = nil :: boolean? } -- epThuyen: bài thử ép trận có hay không có thuyền
local CAMP = 970 -- số trại chung của quái leo lên thuyền
local kit, by, mem
local ngayTu = 0 -- đầu ngày theo giờ chung

local function hinh(e): Instance
	return e.model.Hinh
end

-- dời cả cụm sao cho khối mốc ref nằm đúng cf
local function dat(m: Model, ref: BasePart, cf: CFrame)
	m:PivotTo(cf * ref.CFrame:Inverse() * m:GetPivot())
end

local dat1 = RaycastParams.new()
dat1.FilterType, dat1.IgnoreWater = Enum.RaycastFilterType.Include, true
local function daySau(x: number, z: number): number
	dat1.FilterDescendantsInstances = { workspace.Terrain }
	local r = workspace:Raycast(Vector3.new(x, 40, z), Vector3.new(0, -160, 0), dat1)
	return r and r.Position.Y or -99
end

local function dayNuoc(now: number, secs: number): boolean
	local kieu, tu = Nuoc.kieu()
	return K.dayNuoc(kieu, now - tu, secs)
end
local function yen(now: number): boolean -- mặt nước đang đứng yên
	local kieu, tu = Nuoc.kieu()
	local d, con = N.sap(kieu, now - tu)
	return d == nil or con > 0
end

local function cfOf(x): CFrame -- bến là Attachment hay khối đều được
	return x:IsA("Attachment") and x.WorldCFrame or x.CFrame
end

local MAKE = {}
Dam.MAKE = MAKE

-- ===== Bể Cống =====
function MAKE.BeCong(e)
	local h = hinh(e)
	e.cf = h.Nen.CFrame * CFrame.new(0, 1.9, 0)
	local cua = h:FindFirstChild("Cua")
	e.cua = cua and cua:FindFirstChild("Khung")
	if e.cua then -- khung cửa phải chặn thật: CoQuan coi khối tên Khung là khối đánh dấu nên tắt mất
		e.cua.CanCollide, e.cua.CanQuery = true, true
	end
	local can = h:FindFirstChild("Can")
	local at = can and can:GetBoundingBox().Position or e.cf:PointToWorldSpace(Vector3.new(10.5, 4.6, -15.6))
	local function mo(t0: number)
		e.model:SetAttribute("Mo", t0)
		e.moLuc = t0 + K.BE_CONG.xa + 0.6 -- cửa kéo lên được một khúc thì hết chặn
	end
	if mem[e.key] then
		mo(0)
	end
	Loot.prompt(kit.neo(e, "Neo", CFrame.new(at)), K.BE_CONG.hold, 10, function(p)
		if not mem[e.key] then
			mem[e.key] = true
			mo(kit.api.clock())
			Loot.say(p, "D_CONG")
			kit.fx("cong", e)
		end
	end, true)
	local r = h:FindFirstChild("Ruong")
	if r then
		local bac = r:GetAttribute("Bac")
		local cr = r.CFrame * CFrame.new(0, -r.Size.Y / 2, 0)
		e.ruong = Loot.hidden("RuongCong_" .. e.key:gsub("/", "_"), cr, math.min(3, (type(bac) == "number" and bac or 2) + kit.day() - 1), r:GetAttribute("Kieu") or "kho", function()
			return e.cua == nil or not e.cua.CanCollide
		end)
	end
end

local function tanks(now: number)
	for _, e in by.BeCong or {} do
		if e.moLuc and now >= e.moLuc then
			e.moLuc = nil
			if e.cua then
				e.cua.CanCollide, e.cua.CanQuery = false, false
			end
		end
	end
end

-- ===== Bè Kéo Dây =====
local function beCF(e, f: number, now: number): CFrame
	local a, b = e.a, e.b
	local p = a.Position:Lerp(b.Position, f)
	return a.Rotation + Vector3.new(p.X, K.noi(Nuoc.muc(now), e.noi, e.day0 + (e.day1 - e.day0) * f), p.Z)
end
local function trenBe(e, cf: CFrame, m, du: number): boolean
	local v = cf:PointToObjectSpace(Vector3.new(m.x, m.y, m.z))
	return math.abs(v.X) <= K.BE.rongX + du and math.abs(v.Z) <= K.BE.rongZ + du and v.Y > -4 and v.Y < 9
end
function MAKE.BeKeo(e)
	local h = hinh(e)
	local be, a, b = h.Be, h.BenA, h.BenB
	e.be, e.chan, e.a, e.b = be, be.Chan, cfOf(a), cfOf(b)
	e.noi = e.a.Y - N.CAO
	e.o.dai = (e.b.Position - e.a.Position).Magnitude
	e.day0, e.day1 = daySau(e.a.X, e.a.Z) + 2.2, daySau(e.b.X, e.b.Z) + 2.2
	e.f, e.di, e.datY = 0, nil, nil
	for k, v in { Noi = e.noi, Day0 = e.day0, Day1 = e.day1, Dai = e.o.dai, Tu = 0, Den = 0, Luc = 0 } do
		e.model:SetAttribute(k, v)
	end
	for i, ten in { "GoiA", "GoiB" } do
		local g = h:FindFirstChild(ten)
		if g then
			Loot.prompt(kit.neo(e, ten == "GoiA" and "NeoA" or "NeoB", CFrame.new(g.Position - Vector3.new(0, 0.5, 0))), K.BE.hold, 13, function(p)
				local now = kit.api.clock()
				if e.di then
					return
				end
				local day = i - 1
				local den = e.f == day and 1 - day or day
				if not dayNuoc(now, e.o.dai / K.BE.speed + 3) then
					Loot.say(p, "D_BE_CAN")
					return
				end
				e.di = { tu = e.f, den = den, luc = now + (e.f == day and K.BE.tre or K.BE.goi) }
				e.model:SetAttribute("Tu", e.f)
				e.model:SetAttribute("Den", den)
				e.model:SetAttribute("Luc", e.di.luc)
				kit.fx("be", e, { t = e.di.luc })
			end, true)
		end
	end
end
local function rafts(now: number)
	for _, e in by.BeKeo or {} do
		local f, xong = e.f, false
		if e.di then
			f, xong = K.be(e.di, now, e.o.dai)
		end
		local cf = beCF(e, f, now)
		if e.di and now >= e.di.luc or not yen(now) then -- người đứng trên bè đang chạy, đang lên xuống theo nước
			for _, m in Loot.team() do
				if trenBe(e, cf, m, 1.5) then
					ChongHack.grant(m.player, { kind = "san", y = cf.Y + 3.2 })
				end
			end
		end
		if xong then
			e.f, e.di, e.datY = f, nil, nil
		end
		if not e.di and yen(now) and (e.datY == nil or math.abs(e.datY - cf.Y) > 0.02) then
			e.datY = cf.Y
			dat(e.be, e.chan, cf * CFrame.new(0, -0.7, 0))
		end
	end
end

-- ===== Cầu Ván Mục =====
function MAKE.CauMuc(e)
	e.van = {}
	for i = 1, 9 do
		local v = hinh(e):FindFirstChild("Van" .. i)
		local chan = v and v:FindFirstChild("Chan")
		if chan then
			e.van[i] = { chan = chan, roi = nil, lai = nil }
		end
	end
end
local function planks(now: number)
	for _, e in by.CauMuc or {} do
		for i, v in e.van do
			if v.lai then
				if now >= v.lai then
					local co = false
					for _, m in Loot.team() do
						local q = v.chan.CFrame:PointToObjectSpace(Vector3.new(m.x, m.y + 2, m.z))
						co = co or math.abs(q.X) < v.chan.Size.X / 2 + 2 and math.abs(q.Z) < v.chan.Size.Z / 2 + 2 and math.abs(q.Y) < 5
					end
					if not co then -- có người đang kẹt đúng chỗ thì đợi
						v.lai = nil
						v.chan.CanCollide, v.chan.CanQuery = true, true
						e.model:SetAttribute("Roi" .. i, nil)
					end
				end
			elseif v.roi then
				if now >= v.roi then
					v.roi, v.lai = nil, now + K.VAN.lai
					v.chan.CanCollide, v.chan.CanQuery = false, false
				end
			else
				for _, m in Loot.team() do
					local q = v.chan.CFrame:PointToObjectSpace(Vector3.new(m.x, m.y, m.z))
					local mat = v.chan.Size.Y / 2
					if not m.dead and math.abs(q.X) < v.chan.Size.X / 2 + 0.6 and math.abs(q.Z) < v.chan.Size.Z / 2 and q.Y > mat - 1.2 and q.Y < mat + 1.4 then
						v.roi = now + e.o.sap
						e.model:SetAttribute("Roi" .. i, v.roi)
						break
					end
				end
			end
		end
	end
end

-- ===== Chuông Thuyền =====
function MAKE.ChuongTau(e)
	e.model:SetAttribute("Cam", mem[e.key] == true or nil)
end
-- kẻ báo động e có chuông mà chuông đã bị bắn câm: hô không ai nghe. CoQuan hỏi lúc nó sắp báo
function Dam.cam(e): boolean
	for _, c in e.id and by.ChuongTau or {} do
		if c.id == e.id then
			if mem[c.key] then
				return true
			end
			c.model:SetAttribute("Keu", kit.api.clock())
		end
	end
	return false
end
local function mute(e, p: Player)
	mem[e.key] = true
	e.model:SetAttribute("Cam", true)
	Loot.say(p, "D_CHUONG_CAM")
	kit.fx("chuongcam", e)
end

-- ===== Thùng Nổi =====
function MAKE.ThungNoi(e)
	e.khung = hinh(e).Khung
	e.day0 = daySau(e.box.x, e.box.z) + 2.4
	e.model:SetAttribute("Noi", e.o.noi_)
	e.model:SetAttribute("Day0", e.day0)
	if mem[e.key] then
		e.model:SetAttribute("Vo", 0)
	end
end
local function barrels(now: number)
	local muc = Nuoc.muc(now)
	for _, e in by.ThungNoi or {} do
		if not mem[e.key] then
			local y = K.noi(muc, e.o.noi_, e.day0)
			e.box.y = y
			if yen(now) and (e.datY == nil or math.abs(e.datY - y) > 0.02) then
				e.datY = y
				dat(hinh(e) :: Model, e.khung, e.khung.CFrame.Rotation + Vector3.new(e.box.x, y, e.box.z))
			end
		end
	end
end
local function smash(e, p: Player, now: number)
	if mem[e.key] then
		return
	end
	mem[e.key] = true
	e.model:SetAttribute("Vo", now)
	kit.fx("thung", e, { t = now })
	local mine, b = kit.turn(), e.box
	task.delay(K.THUNG.vo, function()
		if mine ~= kit.turn() then
			return
		end
		local rng = Random.new(#e.key * 7919 + math.floor(b.x * 13 + b.z * 31))
		for _ = 1, e.o.bac do
			local d = K.THUNG_DO[rng:NextInteger(1, #K.THUNG_DO)]
			for _, m in Loot.team() do
				if m.player == p or (m.x - b.x) ^ 2 + (m.z - b.z) ^ 2 <= K.THUNG.tam ^ 2 then
					Loot.use(m.player, d[1], d[2])
				end
			end
		end
	end)
end

-- ===== Thuyền Tang Không Người =====
local thuyen = nil -- { e, lo, stage = "an" | "di" | "dung" | "giu" | "xong", tu, luc, x, y, z, yaw, den, giu, dot, quan }
local function loTrinh()
	for _, f in CollectionService:GetTagged(K.LO_TRINH) do
		if f:IsDescendantOf(workspace) then
			local moc = {}
			for i = 1, 60 do
				local p = f:FindFirstChild(tostring(i))
				if not p then
					break
				end
				local d = p:GetAttribute("Dung")
				moc[i] = { x = p.Position.X, z = p.Position.Z, dung = type(d) == "number" and math.clamp(d, 1, 60) or nil }
			end
			return #moc >= 3 and moc or nil
		end
	end
	return nil
end
local function datDen(b)
	local cf = CFrame.new(b.x, b.y, b.z) * CFrame.Angles(0, b.yaw, 0)
	for i, v in b.vung do
		v.CFrame = cf * b.cho[i]
	end
end
local function datThuyen(b)
	dat(b.e.model.Hinh, b.chan, CFrame.new(b.x, b.y, b.z) * CFrame.Angles(0, b.yaw, 0) * CFrame.new(0, 2.86, 0))
	datDen(b)
end
local function hien(b, on: boolean)
	for p, v in b.goc do
		p.CanCollide, p.CanQuery = on and v, on and v
	end
	b.e.model:SetAttribute("Hien", on or nil)
end
function MAKE.ThuyenTang(e)
	local moc = loTrinh()
	local h = hinh(e)
	local b = { e = e, chan = h.Chan, stage = "an", den = {}, goc = {}, quan = {}, giu = 0, dot = 0, x = 0, y = 0, z = 0, yaw = 0 }
	for _, d in h:GetDescendants() do
		if d:IsA("BasePart") then
			b.goc[d] = d.CanCollide
		end
	end
	thuyen = b
	e.model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- khối thật đứng ở bến, đừng nạp theo chỗ đó
	hien(b, false)
	local _, seed = Loot.seed()
	local co = Dam.epThuyen
	if co == nil then
		co = K.coThuyen(seed, Nuoc.dam)
	end
	if not moc or not co or mem[e.key] then
		b.stage = "xong"
		return
	end
	b.lo = K.lo(moc, e.o.speed)
	b.cho, b.vung, b.at = {}, {}, 0
	local goc = b.chan.CFrame * CFrame.new(0, -2.86, 0)
	b.noi = e.o.noi_
	e.model:SetAttribute("Lo", HttpService:JSONEncode(moc))
	e.model:SetAttribute("Noi", b.noi)
	e.model:SetAttribute("TocDo", e.o.speed)
	for i = 1, 4 do
		local den = h:FindFirstChild("Den" .. i)
		local vung = den and den:FindFirstChild("Vung")
		if vung then
			b.den[i] = false
			b.cho[i], b.vung[i] = goc:ToObjectSpace(vung.CFrame), vung
			-- lời nhắc nằm trong khối đèn để đi theo thuyền
			local pr = Instance.new("ProximityPrompt")
			pr.Name, pr.ActionText, pr.ObjectText = "NeoDen" .. i, "...", ""
			pr.KeyboardKeyCode, pr.GamepadKeyCode = Enum.KeyCode.E, Enum.KeyCode.ButtonX
			pr.HoldDuration, pr.MaxActivationDistance, pr.RequiresLineOfSight = K.THUYEN.den, 8, false
			pr.Parent = vung
			pr.Triggered:Connect(function(p)
				local cho = CFrame.new(b.x, b.y, b.z) * CFrame.Angles(0, b.yaw, 0) * b.cho[i]
				local ok, no = Loot.reach(p, cho.X, cho.Y - 3, cho.Z, 14)
				if not ok then
					Loot.say(p, no :: string)
					return
				elseif b ~= thuyen or b.den[i] ~= false or b.stage == "an" or b.stage == "xong" or b.stage == "giu" then
					return
				end
				b.den[i] = true
				e.model:SetAttribute("Den" .. i, true)
				if b.stage == "di" then
					b.stage, b.bo = "dung", nil
					datThuyen(b)
					e.model:SetAttribute("Dung", b.t)
				end
				local n = 0
				for _, v in b.den do
					n += v and 1 or 0
				end
				kit.fx("den", e, { n = n, userId = p.UserId, x = b.x, y = b.y + 8, z = b.z })
				if n >= #b.den then
					b.stage, b.giu, b.dot, b.doi = "giu", 0, 0, {}
					e.model:SetAttribute("Giu", 0)
					kit.fx("giu", e)
				end
			end)
		end
	end
end

local function donQuan(b)
	for _, m in b.quan do
		Mobs.remove(m)
	end
	table.clear(b.quan)
	b.doi = {}
end
local function nguoiTren(b, du: number)
	local out = {}
	for _, m in Loot.team() do
		if K.trenThuyen(b.x, b.y, b.z, b.yaw, m.x, m.y, m.z, du) then
			table.insert(out, m)
		end
	end
	return out
end

local function anDi(b, loi: string?)
	-- còn người trên thuyền: đưa vào bờ, đừng để rơi xuống nước lúc thuyền tan
	for _, m in nguoiTren(b, 1) do
		local at = Nuoc.bo(m.x, m.z, true)
		if at then
			ChongHack.place(m.player, CFrame.new(at.X, at.Y + 3.2, at.Z))
		end
	end
	donQuan(b)
	b.stage = b.stage == "xong" and "xong" or "an"
	b.giu, b.dot = 0, 0
	b.e.model:SetAttribute("Giu", nil)
	hien(b, false)
	if loi then
		kit.fx("tang", b.e, { loi = loi })
	end
end

local function boat(now: number, dt: number)
	local b = thuyen
	if not b then
		return
	end
	local e = b.e
	local day = dayNuoc(now, K.THUYEN.cho)
	if b.stage == "xong" then
		if b.tan and (now >= b.tan or not day) then
			b.tan = nil
			anDi(b, nil)
		end
		return
	elseif b.stage == "an" then
		if day and dayNuoc(now, 60) and now >= ngayTu + K.THUYEN.tre and b.lo then
			b.stage, b.luc, b.t = "di", now, 0
			e.model:SetAttribute("Luc", now)
			e.model:SetAttribute("Dung", nil)
			hien(b, true)
			kit.fx("tang", e, { loi = "B_TANG_DEN" })
		end
		return
	elseif not day then
		anDi(b, "B_TANG_TAN")
		return
	end
	b.y = Nuoc.muc(now) + b.noi
	if b.stage == "di" then
		b.t = now - b.luc
		local dung
		b.x, b.z, b.yaw, dung = K.thuyen(b.lo, b.t)
		if dung and not b.do_ then -- khối thật trên server chỉ dời lúc cập bến, lúc đi thì máy khách tự vẽ
			datThuyen(b)
		end
		b.do_ = dung
		if not dung and now >= b.at then -- lúc trôi chỉ dời bốn khối đèn: engine không nhận nút bấm ở quá xa khối thật
			b.at = now + 0.4
			datDen(b)
		end
		for _, m in nguoiTren(b, 3) do
			ChongHack.grant(m.player, { kind = "san", y = b.y + K.THUYEN.san + 3 })
		end
	elseif b.stage == "dung" then
		if #nguoiTren(b, 6) > 0 then
			b.bo = nil
		else
			b.bo = b.bo or now
			if now - b.bo > K.THUYEN.bo then
				b.stage, b.luc = "di", now - b.t
				e.model:SetAttribute("Luc", b.luc)
				e.model:SetAttribute("Dung", nil)
			end
		end
	elseif b.stage == "giu" then
		local tren, song = nguoiTren(b, 1), 0
		for _, m in tren do
			song += m.dead and 0 or 1
		end
		b.giu = math.max(0, b.giu + (song > 0 and dt or -dt * K.THUYEN.bot))
		local g = math.floor(b.giu)
		if e.model:GetAttribute("Giu") ~= g then
			e.model:SetAttribute("Giu", g)
		end
		local T = K.THUYEN
		if T.dot[b.dot + 1] and b.giu >= T.dot[b.dot + 1] then
			b.dot += 1
			for _ = 1, T.quan[math.clamp(#Loot.team(), 1, #T.quan)] do
				table.insert(b.doi, T.loai[b.dot])
			end
			kit.fx("leo", e, { x = b.x, y = b.y + 6, z = b.z })
		end
		if #b.doi > 0 and now >= (b.thaAt or 0) and tren[1] then
			b.thaAt = now + 0.4
			local cf = CFrame.new(b.x, b.y, b.z) * CFrame.Angles(0, b.yaw, 0)
			for _ = 1, 6 do -- hai đầu mũi, lái: xa người nhất có thể
				local v = cf:PointToWorldSpace(Vector3.new((math.random() - 0.5) * 6, T.san + 0.2, (math.random() < 0.5 and -1 or 1) * (11 + math.random() * 4)))
				local gan = false
				for _, m in tren do
					gan = gan or (m.x - v.X) ^ 2 + (m.z - v.Z) ^ 2 < 7 * 7
				end
				if not gan then
					local m = Mobs.spawn(b.doi[1], v.X, v.Y, v.Z, { bac = math.min(3, kit.day() + 1), target = tren[1].player, camp = CAMP, leash = 24, giu = 4 })
					if m then
						table.remove(b.doi, 1)
						table.insert(b.quan, m)
					end
					break
				end
			end
		end
		if b.giu >= e.o.giu then
			mem[e.key] = true
			b.stage, b.tan = "xong", now + 25
			donQuan(b)
			e.model:SetAttribute("Giu", nil)
			e.model:SetAttribute("Mo", now)
			local s2, list = Loot.seed(), {}
			for _, m in Loot.team() do
				if (m.x - b.x) ^ 2 + (m.z - b.z) ^ 2 <= T.tam ^ 2 then
					table.insert(list, m.player)
					Loot.souls(m.player, T.dom)
					Loot.stone(m.player, T.da)
				end
			end
			Loot.reward(list, s2 + 77, T.bac, true)
			kit.fx("tang", e, { loi = "B_TANG_XONG" })
		end
	end
end
function Dam.thuyen()
	return thuyen
end

-- ===== đòn đánh, đồ ném =====
local function cungTam(s, y: number): number -- tên bay ngang ở tầm vai, vật nổi thấp hơn một chút vẫn tính trúng
	return math.abs(y - s.y) < 20 and s.y or y
end
function Dam.onSwing(p: Player, s, now: number)
	local shot = s.kind == "shot"
	for _, e in by.ThungNoi or {} do
		if not mem[e.key] and (shot and R.ban(s, e.box.x, cungTam(s, e.box.y), e.box.z, K.THUNG.rong, 18) or not shot and C.struck(e.box, s)) then
			smash(e, p, now)
		end
	end
	for _, e in by.ChuongTau or {} do
		if not mem[e.key] and shot and R.ban(s, e.box.x, e.box.y, e.box.z, K.CHUONG.rong, K.CHUONG.cao) then
			mute(e, p)
		end
	end
end
function Dam.onThrow(p: Player, a, b, secs: number)
	local mine = kit.turn()
	task.delay(secs, function()
		if mine ~= kit.turn() then
			return
		end
		for _, e in by.ThungNoi or {} do
			if not mem[e.key] and R.nem(a, b, e.box.x, cungTam(a, e.box.y), e.box.z, K.THUNG.rong + 2, 18) then
				smash(e, p, kit.api.clock())
			end
		end
		for _, e in by.ChuongTau or {} do
			if not mem[e.key] and R.nem(a, b, e.box.x, e.box.y, e.box.z, K.CHUONG.rong + 2, K.CHUONG.cao) then
				mute(e, p)
			end
		end
	end)
end

-- ===== CoQuan gọi =====
function Dam.init(theKit)
	kit = theKit
	by, mem = kit.by, kit.mem
end
function Dam.start()
	ngayTu = kit.api.clock()
end
function Dam.stop()
	if thuyen then
		donQuan(thuyen)
		thuyen = nil
	end
	for _, e in by.BeCong or {} do
		if e.ruong then
			e.ruong:Destroy()
		end
	end
end
-- cả đội vắng, trận đứng yên dt giây
function Dam.doi(dt: number)
	ngayTu += dt
	local b = thuyen
	if b and b.luc then
		b.luc += dt
		b.e.model:SetAttribute("Luc", b.luc)
	end
	if b and b.tan then
		b.tan += dt
	end
end
function Dam.step(now: number, dt: number)
	if not Nuoc.co then
		return
	end
	tanks(now)
	rafts(now)
	planks(now)
	barrels(now)
	boat(now, dt)
end

return Dam
