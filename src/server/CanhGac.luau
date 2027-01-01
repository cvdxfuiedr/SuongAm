-- Quái canh từng địa điểm trên Map 1: sinh khi có người tới gần, cất khi mọi người đi xa, con đã chết thì thôi hẳn.
-- Dọn hết một ô thì báo BoCuc.setState(ô, "xong"). Ngày 2: ô chưa dọn đầy quái trở lại và mạnh thêm 1 bậc.
-- Mốc đọc từ workspace.BanDo.Moc: Trai<n>, BossNho<n>, BossMap<n>. Ai đứng chỗ nào do shared/BossMapLogic quyết. DiaDiem gọi start / step / stop.
local Shared = game:GetService("ReplicatedStorage").Shared
local B = require(Shared.BossMapLogic)
local M = require(Shared.MobConfig)
local L = require(Shared.MobLogic)
local K = require(Shared.LootLogic)
local C = require(Shared.CoQuanLogic)
local TL = require(Shared.TraiLon)
local MAP = require(Shared.RunConfig).MAP
local DoKho = require(Shared.DoKhoLogic)
local BoCuc = require(script.Parent.BoCuc)
local Loot = require(script.Parent.Loot)
local Mobs = require(script.Parent.Mobs)
local Nuoc = require(script.Parent.Nuoc)

local CanhGac = {
	onBoss = nil, -- (nhóm, người hạ): boss vừa ngã, cho bài thử
	NEAR = 260, FAR = 400,
}
local CHECK = 0.5
local ROOM = 6 -- chừa chỗ cho quái gọi riêng (canh mộ, sự kiện)
local LEASH = { nho = 44, noc = 30, ngoai = 62 } -- nóc tháp hẹp, đừng để nó đuổi ra mép

local groups = {} -- { id = tên mốc, mark, o, khu, what = "trai"|"nho"|"noc"|"ngoai", x, y, z, bac, manh, men = { { kind, elite, near, far, dead, m } } }
local dead = {} -- [tên mốc] = { [số con] = true }, nhớ suốt trận
local mines = {} -- [UserId] = số lần người đó góp mặt hạ boss ở mỏ đá trong trận
local daThoi = {} -- ["Trai5/7"] = true: kẻ thổi kèn này đã gọi quân trong trận rồi
local lastSeed, turn, checkAt, day = nil, 0, 0, 1

local function where(mark: BasePart): (number, number, number)
	local p = mark.Position
	return p.X, Mobs.env.ground(p.X, p.Z, p.Y) or p.Y, p.Z
end

local function num(mark: BasePart, name: string): number
	local v = mark:GetAttribute(name)
	return type(v) == "number" and math.clamp(math.floor(v), 0, 12) or 0
end

local function cleared(g): boolean
	for _, one in g.men do
		if not one.dead then
			return false
		end
	end
	return true
end

-- cả ô sạch quái chưa
local function checkSite(o: string?)
	if not o then
		return
	end
	for _, g in groups do
		if g.o == o and not cleared(g) then
			return
		end
	end
	BoCuc.setState(o, "xong")
end

local function rewardBoss(g, info)
	local _, seed = Loot.seed()
	local prize = g.what == "ngoai" and "bossMap" or g.what == "noc" and "bossNoc" or "nho"
	local cho, bac, chat = {}, g.bac, g.mark:GetAttribute("Chat")
	for _, m in Loot.team() do
		local p = m.player
		if p == info.by or (m.x - info.x) ^ 2 + (m.z - info.z) ^ 2 <= K.PICK_RANGE ^ 2 then
			local id = p.UserId
			cho[id] = true
			if g.khu == "mo" then -- mỏ đá: có đá mài
				mines[id] = (mines[id] or 0) + 1
				if K.mineStone(seed, mines[id], id) then
					Loot.stone(p, 1)
				end
			end
		end
	end
	-- hòm nằm lại chỗ boss ngã, ai trong đội tới mở cũng được phần mình. Người có mặt lúc hạ mà quên mở thì cuối ngày tự vào túi
	local k = M.KINDS[info.kind]
	Loot.homBoss(g.id, { x = info.x, y = info.y or g.y, z = info.z, xa = k and k.radius or 2 }, bac, cho, function(id: number)
		return K.prize(seed, prize, g.id, id, bac, chat)
	end)
end

local function fallen(g, i: number, info)
	local one = g.men[i]
	one.dead, one.m = true, nil
	dead[g.id] = dead[g.id] or {}
	dead[g.id][i] = true
	dead[g.id].xong = cleared(g) or nil
	if g.lon and cleared(g) then -- trại lớn: dọn sạch thì ai ở gần cũng được chọn một món, cao hơn bậc trại
		local _, seed = Loot.seed()
		local list = {}
		for _, m in Loot.team() do
			if m.player == info.by or (m.x - g.x) ^ 2 + (m.z - g.z) ^ 2 <= K.PICK_RANGE ^ 2 then
				table.insert(list, m.player)
			end
		end
		Loot.reward(list, seed + tonumber(g.id:match("%d+")) * 131 + day, math.min(3, g.bac + 1), true)
	end
	if g.what ~= "trai" and cleared(g) then -- boss đi cặp: hạ đủ hai mới có thưởng
		rewardBoss(g, info)
		if g.what == "ngoai" then
			Loot.gainTe(info.x, info.y or g.y, info.z)
		end
		if CanhGac.onBoss then
			CanhGac.onBoss(g, info.by)
		end
	end
	checkSite(g.o)
end

-- Map 3, nước ngập: cất con này. Quái thường thì nước rút hiện lại đủ máu, boss thì giữ nguyên máu và chỗ đã gãy
local function an(g, one)
	local m = one.m
	one.m, one.an = nil, true
	if m and Mobs.has(m) then
		Mobs.remove(m)
		one.cat = g.what ~= "trai" and m or nil
	end
end

local function spawn(g)
	local rng = Random.new(#g.id * 7919 + g.x // 1 + g.z // 1 * 31 + day)
	local env = table.clone(Mobs.env)
	env.rand = function()
		return rng:NextNumber()
	end
	local list = {}
	for _, one in g.men do
		table.insert(list, { one.kind, one.elite, one.near, one.far })
	end
	local spots = L.scatter(g, list, env)
	for i, one in g.men do
		if one.dead or one.m or one.an then
			continue
		elseif one.cat then
			one.m, one.cat = one.cat, nil
			Mobs.tra(one.m)
		else
			local mine, at = turn, spots[i]
			one.m = Mobs.spawn(one.kind, at[1], at[2], at[3], {
				bac = g.bac, elite = one.elite, manh = g.manh, thuong = g.what == "trai", camp = g.camp, quiet = true, khoa = g.id .. "/" .. i,
				yaw = g.what == "trai" and rng:NextNumber() * 6.28 or g.yaw, leash = LEASH[g.what],
				dom = g.what ~= "trai" and math.ceil(K.bossSouls(g.what, g.bac) / #g.men) or nil,
				onDead = function(_, info)
					if mine == turn then
						fallen(g, i, info)
					end
				end,
				onGone = function()
					if mine == turn then
						one.m = nil
					end
				end,
			})
			if one.m then
				one.m.daThoi = daThoi[g.id .. "/" .. i]
				one.m.onNgap = function() -- lội xuống chỗ sâu
					if mine == turn then
						an(g, one)
					end
				end
			end
		end
	end
end

-- boss đi cặp: hai con biết nhau (ống thở, gọi nhau vào đánh)
local function noi(g)
	local a, b = g.men[1], g.men[2]
	if g.what ~= "trai" and b and a.m and b.m then
		a.m.ban, b.m.ban = b.m, a.m
	end
end

-- đội đông thì mỗi trại thêm quân. Chỉ đổi lúc trại còn nguyên, chưa con nào hiện ra: người vào ra giữa trận cũng không làm trại đang đánh dở đổi số con
local function quan(g, team: number)
	if not g.c or g.team == team then
		return
	end
	for _, one in g.men do
		if one.m or one.dead or one.an or one.cat then
			return
		end
	end
	g.team = team
	for i = #g.men, g.goc + 1, -1 do
		g.men[i] = nil
	end
	for _, t in B.them(g.c, g.doi, team) do
		table.insert(g.men, { kind = t[1], elite = t[2], near = t[3], far = t[4] })
	end
end

local function calm(m): boolean
	return m.state == "idle" or m.state == "home"
end

local function add(mark: BasePart, what: string, men, bac: number, manh: number?)
	local x, y, z = where(mark)
	local look = mark.CFrame.LookVector
	local g = {
		id = mark.Name, mark = mark, o = mark:GetAttribute("O"), khu = mark:GetAttribute("Khu"), what = what, x = x, y = y, z = z,
		ngap = mark:GetAttribute("Ngap") == true, yaw = math.atan2(-look.X, -look.Z), bac = bac, manh = manh, men = men, camp = #groups + 1,
		goc = #men, -- số con gốc, chưa tính quân thêm theo số người
	}
	local gone = dead[g.id]
	local all = gone ~= nil and gone.xong == true
	for _, one in men do
		one.dead = all -- dọn dở dang từ hôm trước thì cả nhóm đứng dậy lại
	end
	if gone and not all then
		dead[g.id] = nil
	end
	table.insert(groups, g)
	return g
end

-- Kẻ Thổi Kèn vừa thổi trọn một hơi: ít lính nghe thấy quá thì có thêm lính chạy tới cho đủ, hiện ra ngoài tầm mắt người bị nhắm
function CanhGac.ken(who, e, now: number)
	if who.khoa then
		daThoi[who.khoa] = true -- cất trại đi rồi quay lại cũng không thổi thêm lần nữa
	end
	local at
	for _, p in Loot.team() do
		at = p.player == e.key and p or at
	end
	if not at then
		return
	end
	local n = C.goi(Mobs.list(), who, who.x, who.z, e.tam, now, e.key)
	local a0 = math.atan2(who.z - at.z, who.x - at.x) -- phía sau lưng kẻ thổi, không phải sau lưng người chơi
	local mine = turn
	for i = 1, e.goi - n do
		task.delay(0.8 + i * 0.5, function()
			if mine ~= turn then
				return
			end
			for k = 0, 4 do
				local a = a0 + (i % 2 == 0 and 1 or -1) * (0.35 + k * 0.3)
				local x, z = who.x + math.cos(a) * 34, who.z + math.sin(a) * 34
				local xa = true
				for _, p in Loot.team() do
					xa = xa and (p.x - x) ^ 2 + (p.z - z) ^ 2 > 30 * 30
				end
				if xa and Mobs.spawn("LinhDaoNgu", x, who.y, z, { bac = who.bac, target = e.key, camp = who.camp, thuong = true, giu = 8, leash = 110 }) then
					return
				end
			end
		end)
	end
end

function CanhGac.stop()
	turn += 1
	table.clear(groups)
end

-- gọi sau Mobs.start (đã dọn sạch quái ngày cũ). seed: của ngày
function CanhGac.start(_seed: number, n: number)
	CanhGac.stop()
	local _, seed = Loot.seed()
	if n <= 1 or seed ~= lastSeed then
		table.clear(dead)
		table.clear(mines)
		table.clear(daThoi)
	end
	lastSeed, day, checkAt = seed, n, 0
	local moc = workspace.BanDo:FindFirstChild("Moc")
	local kho = Mobs.kho()
	local fields, days = {}, {}
	local army = B.army(seed)
	for _, mark in moc and moc:GetChildren() or {} do
		if not mark:IsA("BasePart") or mark:GetAttribute("O") == nil then
			continue
		end
		local kind, index = mark.Name:match("^(%a+)(%d+)$")
		local khu, i = mark:GetAttribute("Khu"), tonumber(index) :: number
		if kind == "Trai" then
			local c = { linh = num(mark, "Linh"), cho = num(mark, "Cho"), xa = num(mark, "Xa"), qua = num(mark, "Qua"), captain = mark:GetAttribute("TinhNhue") == true }
			local la
			c.loai, la = L.loai(function(n)
				return mark:GetAttribute(n)
			end)
			if la then
				warn("[QUAI] mốc " .. mark.Name .. " ghi loại quái game chưa có: " .. la)
			end
			c = TL.sua(MAP, i, c, mark:GetAttribute("Lon"))
			c.loai = Nuoc.trai(c.loai, mark:GetAttribute("Ngap") == true, mark.Position.X, mark.Position.Z)
			if c.linh + c.cho + c.xa + c.qua == 0 and not c.loai then
				c.linh, c.cho = 2, 1 -- mốc chưa ghi số con
			end
			local men, doi = {}, mark:GetAttribute("Doi") == true
			for _, t in B.troops(c, doi and army or nil, not doi and DoKho.captains(kho) or 0) do
				table.insert(men, { kind = t[1], elite = t[2], near = t[3], far = t[4] })
			end
			local g = add(mark, "trai", men, B.tier(mark:GetAttribute("Bac"), n), doi and B.QUAN[army].manh or nil)
			g.c, g.doi, g.lon, g.team = c, doi and army or nil, c.lon, 1
		elseif kind == "BossNho" then
			local con = mark:GetAttribute("Con") or mark:GetAttribute("Loai") -- người vẽ ghi thẳng tên boss đứng ở mốc này (Map 1: Con, Map 2: Loai)
			local cap = M.CAP[con]
			if con ~= nil and not cap and not (type(con) == "string" and M.KINDS[con] and M.KINDS[con].big) then
				warn("[QUAI] mốc " .. mark.Name .. " ghi boss game chưa có: " .. tostring(con))
				con = M.THAY[con]
			end
			local men = { { kind = not cap and B.small(seed, i, khu, con) or cap[1], near = 0, far = 0 } }
			if cap then
				men[1].near, men[1].far = 4, 7
				table.insert(men, { kind = cap[2], near = 5, far = 9 })
			end
			add(mark, khu == "noc" and "noc" or "nho", men, B.tier(B.BAC_NHO, n))
		elseif kind == "BossMap" then
			fields[i], days[i] = mark, mark:GetAttribute("Ngay") or 1
		end
	end
	for i, f in B.field(seed, days) do
		if f.ngay <= n then
			add(fields[i], "ngoai", { { kind = f.kind, near = 0, far = 0 } }, n)
		end
	end
end

function CanhGac.step(now: number)
	if now < checkAt and checkAt < now + 5 then
		return
	end
	checkAt = now + CHECK
	local people = Loot.team()
	if #people == 0 then
		return
	end
	local total = 0
	for _ in Mobs.list() do
		total += 1
	end
	local want = {}
	local ngap = Nuoc.ngap()
	for _, g in groups do
		for _, one in Nuoc.co and g.men or {} do
			if ngap and g.ngap and one.m then -- cả con bị dụ lên bờ cũng ẩn
				if Mobs.has(one.m) then
					total -= 1
				end
				an(g, one)
			elseif not ngap then
				one.an = nil
			end
		end
		if ngap and g.ngap then
			continue
		end
		local best = math.huge
		for _, p in people do
			best = math.min(best, (p.x - g.x) ^ 2 + (p.z - g.z) ^ 2)
		end
		best = math.sqrt(best)
		if best < CanhGac.NEAR then
			quan(g, #people)
		end
		local out, miss = false, 0
		for _, one in g.men do
			if one.m and not Mobs.has(one.m) then
				one.m = nil -- bị dọn từ ngoài
			end
			out = out or one.m ~= nil
			miss += not one.dead and not one.m and not one.an and 1 or 0
		end
		if out and best > CanhGac.FAR then
			local rest = true
			for _, one in g.men do
				rest = rest and (not one.m or calm(one.m))
			end
			for _, one in rest and g.men or {} do
				if one.m then
					Mobs.remove(one.m)
					one.m = nil
					total -= 1
				end
			end
		elseif miss > 0 and best < CanhGac.NEAR then
			table.insert(want, { g = g, d = best, n = miss })
		end
	end
	table.sort(want, function(a, b)
		return a.d < b.d
	end)
	local made = 0
	for _, w in want do -- gần trước. Mỗi nhịp vài nhóm thôi cho server khỏi khựng
		if made >= 2 or total + w.n > M.MAX_TOTAL - ROOM and w.d > 120 then
			break
		end
		spawn(w.g)
		noi(w.g)
		made += 1
		total += w.n
	end
end

function CanhGac.debug()
	return groups, dead
end

Mobs.onKen = CanhGac.ken

return CanhGac
