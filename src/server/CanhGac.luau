-- Quái canh từng địa điểm trên map lớn: sinh khi có người tới gần, cất khi mọi người đi xa, con đã chết thì thôi hẳn.
-- Dọn hết một ô thì báo BoCuc.setState(ô, "xong"). Ngày 2: ô chưa dọn đầy quái trở lại và mạnh thêm 1 bậc.
-- Mốc đọc từ workspace.BanDo.Moc: Trai<n>, BossNho<n>, BossMap<n>, Bo<n>. Ai đứng chỗ nào do shared/BossMapLogic quyết. DiaDiem gọi start / step / stop.
local Shared = game:GetService("ReplicatedStorage").Shared
local B = require(Shared.BossMapLogic)
local M = require(Shared.MobConfig)
local L = require(Shared.MobLogic)
local K = require(Shared.LootLogic)
local DoKho = require(Shared.DoKhoLogic)
local BoCuc = require(script.Parent.BoCuc)
local Loot = require(script.Parent.Loot)
local Mobs = require(script.Parent.Mobs)

local CanhGac = {
	onBoss = nil, -- (nhóm, người hạ): boss vừa ngã. KhamPha dùng để mở cửa kho bùa
	NEAR = 260, FAR = 400,
}
local CHECK = 0.5
local ROOM = 6 -- chừa chỗ cho quái gọi riêng (canh mộ, sự kiện)
local LEASH = { nho = 44, ham = 46, noc = 48, ngoai = 62, bo = 150 }

local groups = {} -- { id = tên mốc, mark, o, khu, what = "trai"|"nho"|"ham"|"noc"|"ngoai"|"bo", x, y, z, bac, manh, men = { { kind, elite, near, far, dead, m } } }
local dead = {} -- [tên mốc] = { [số con] = true }, nhớ suốt trận
local mines = {} -- [UserId] = số hầm mỏ người đó góp mặt hạ boss trong trận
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

-- cả ô (lâu đài: cả 3 khu) sạch quái chưa. Bọ đeo bùa không tính vào pháo đài chỉ ra nó
local function checkSite(o: string?)
	if not o then
		return
	end
	for _, g in groups do
		if g.o == o and g.what ~= "bo" and not cleared(g) then
			return
		end
	end
	BoCuc.setState(o, "xong")
end

local function rewardBoss(g, info)
	local _, seed = Loot.seed()
	local prize = g.what == "ngoai" and "bossMap" or g.what == "noc" and "bossNoc" or "nho"
	for _, m in Loot.team() do
		local p = m.player
		if p == info.by or (m.x - info.x) ^ 2 + (m.z - info.z) ^ 2 <= K.PICK_RANGE ^ 2 then
			local id = p.UserId
			if g.what == "bo" then
				Loot.offer(p, K.charmPick(seed, "bo", g.id, id), "D9_CHON_BO")
			else
				Loot.offer(p, K.prize(seed, prize, g.id, id, g.bac, g.mark:GetAttribute("Chat")), "D9_CHON_BOSS")
			end
			if g.mark:GetAttribute("DiaDiem") == "HamMo" then
				mines[id] = (mines[id] or 0) + 1
				if K.mineStone(seed, mines[id], id) then
					Loot.stone(p, 1)
				end
			end
		end
	end
end

local function fallen(g, i: number, info)
	local one = g.men[i]
	one.dead, one.m = true, nil
	dead[g.id] = dead[g.id] or {}
	dead[g.id][i] = true
	if g.what ~= "trai" then
		rewardBoss(g, info)
		if g.what == "ngoai" then
			Loot.gainTe(info.x, info.y or g.y, info.z)
		end
		if g.what == "ngoai" or g.what == "bo" then
			g.mark:SetAttribute("Xong", true)
		end
		if CanhGac.onBoss then
			CanhGac.onBoss(g, info.by)
		end
	end
	if g.what ~= "bo" then
		checkSite(g.o)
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
		if not one.dead and not one.m then
			local mine, at = turn, spots[i]
			one.m = Mobs.spawn(one.kind, at[1], at[2], at[3], {
				bac = g.bac, elite = one.elite, manh = g.manh, thuong = g.what == "trai", camp = g.camp, quiet = true, khoa = g.id .. "/" .. i,
				yaw = g.what == "trai" and rng:NextNumber() * 6.28 or g.yaw, leash = LEASH[g.what],
				dom = g.what ~= "trai" and K.bossSouls(g.what, g.bac) or nil,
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
		end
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
		yaw = math.atan2(-look.X, -look.Z), bac = bac, manh = manh, men = men, camp = #groups + 1,
	}
	local gone = dead[g.id]
	local all = gone ~= nil
	for i in men do
		all = all and gone[i] == true
	end
	for _, one in men do
		one.dead = all -- dọn dở dang từ hôm trước thì cả nhóm đứng dậy lại
	end
	if gone and not all then
		dead[g.id] = nil
	end
	table.insert(groups, g)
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
	end
	lastSeed, day, checkAt = seed, n, 0
	local moc = workspace.BanDo:FindFirstChild("Moc")
	local kho = Mobs.kho()
	local fields, days = {}, {}
	local army = B.QUAN[B.army(seed)]
	for _, mark in moc and moc:GetChildren() or {} do
		if not mark:IsA("BasePart") or mark:GetAttribute("O") == nil then
			continue
		end
		local kind, index = mark.Name:match("^(%a+)(%d+)$")
		local khu, dd = mark:GetAttribute("Khu"), mark:GetAttribute("DiaDiem")
		local bac = B.tier(mark:GetAttribute("Bac"), n, khu)
		if kind == "Trai" then
			local c = { linh = num(mark, "Linh"), cho = num(mark, "Cho"), xa = num(mark, "Xa"), qua = num(mark, "Qua"), captain = mark:GetAttribute("TinhNhue") == true }
			local la
			c.loai, la = L.loai(function(n)
				return mark:GetAttribute(n)
			end)
			if la then
				warn("[QUAI] mốc " .. mark.Name .. " ghi loại quái game chưa có: " .. la)
			end
			if c.linh + c.cho + c.xa + c.qua == 0 and not c.loai then
				c.linh, c.cho = 2, 1 -- mốc chưa ghi số con
			end
			local men = {}
			for _, t in B.troops(c, dd == "LauDai" and B.army(seed) or nil, dd ~= "LauDai" and DoKho.captains(kho) or 0) do
				table.insert(men, { kind = t[1], elite = t[2], near = t[3], far = t[4] })
			end
			add(mark, "trai", men, bac, dd == "LauDai" and army.manh or nil)
		elseif kind == "BossNho" then
			local what = khu == "noc" and "noc" or khu == "ham" and "ham" or "nho"
			local rieng = mark:GetAttribute("Loai") -- map mới ghi thẳng tên boss đứng ở mốc này
			if rieng ~= nil and not (type(rieng) == "string" and M.KINDS[rieng] and M.KINDS[rieng].big) then
				warn("[QUAI] mốc " .. mark.Name .. " ghi boss game chưa có: " .. tostring(rieng))
				rieng = M.THAY[rieng]
			end
			add(mark, what, { { kind = rieng or B.small(seed, mark:GetAttribute("O"), dd, khu), near = 0, far = 0 } }, khu and bac or B.tier(dd == "NhaThoLon" and 1 or 2, n), what == "ham" and B.HAM_MANH or nil)
		elseif kind == "BossMap" then
			fields[tonumber(index) :: number] = mark
			days[tonumber(index) :: number] = mark:GetAttribute("Ngay")
		elseif kind == "Bo" then
			add(mark, "bo", { { kind = "BoDeoBua", near = 0, far = 0 } }, n)
		end
	end
	local top = 0
	for i in fields do
		top = math.max(top, i)
	end
	for i, f in B.field(seed, top, days) do
		if fields[i] and f.ngay <= n then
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
	for _, g in groups do
		local best = math.huge
		for _, p in people do
			best = math.min(best, (p.x - g.x) ^ 2 + (p.z - g.z) ^ 2)
		end
		best = math.sqrt(best)
		local out, miss = false, 0
		for _, one in g.men do
			if one.m and not Mobs.has(one.m) then
				one.m = nil -- bị dọn từ ngoài
			end
			out = out or one.m ~= nil
			miss += not one.dead and not one.m and 1 or 0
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
		made += 1
		total += w.n
	end
end

-- khu này của lâu đài (hay cả ô, nếu không ghi khu) hạ xong boss chưa
function CanhGac.beaten(o: string, khu: string?): boolean
	for _, g in groups do
		if g.o == o and g.what ~= "trai" and g.what ~= "bo" and (not khu or g.khu == khu) and not cleared(g) then
			return false
		end
	end
	return true
end

function CanhGac.debug()
	return groups, dead
end

return CanhGac
