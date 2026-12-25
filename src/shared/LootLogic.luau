-- Luật đồ: rơi gì, túi 4 món, hiệu ứng phụ, chỉ số cộng dồn. Hàm thuần, server và client dùng chung.
-- món = { id, tier, fx?, val? } | bùa, hiệu ứng mảnh kính = { fx, val } | s (state) = xem Loot.new
local C = script and require(script.Parent.CombatConfig) or require("./CombatConfig")
local Level = script and require(script.Parent.LevelLogic) or require("./LevelLogic")
local Hero = script and require(script.Parent.NhanVat) or require("./NhanVat")
local Loot = {}

Loot.ORDER = { "ChuyDai", "GuomDai", "RiuLon", "GiaoDai" }
Loot.SLOTS = 4
Loot.TIER_DMG = { 1, 1.15, 1.32, 1.5 }
Loot.MAX_FLASKS = 6

-- hiệu ứng phụ: giá trị theo bậc món, trần cộng dồn. flat = số cộng thẳng, còn lại là phần trăm
Loot.FX = {
	mau = { val = { 0.06, 0.08, 0.1, 0.13 }, cap = 0.4 }, -- máu tối đa
	satthuong = { val = { 0.05, 0.06, 0.08, 0.1 }, cap = 0.3 },
	phathe = { val = { 0.08, 0.11, 0.14, 0.18 }, cap = 0.5 },
	theluc = { val = { 0.08, 0.11, 0.14, 0.18 }, cap = 0.5 }, -- hồi thể lực nhanh hơn
	nere = { val = { 0.06, 0.08, 0.1, 0.13 }, cap = 0.35 }, -- né tốn ít thể lực
	giap = { val = { 0.04, 0.05, 0.07, 0.09 }, cap = 0.25 }, -- giảm sát thương nhận
	hutmau = { val = { 4, 6, 8, 11 }, cap = 30, flat = true }, -- hồi máu mỗi mạng hạ
	domsang = { val = { 0.1, 0.14, 0.18, 0.24 }, cap = 0.75 },
	chanhanh = { val = { 0.03, 0.04, 0.05, 0.06 }, cap = 0.15 }, -- đi nhanh hơn
}
Loot.FX_ORDER = { "mau", "satthuong", "phathe", "theluc", "nere", "giap", "hutmau", "domsang", "chanhanh" }

-- Đốm Sáng mỗi con (mỗi người trong đội đều nhận đủ), nhân theo Bac của trại
Loot.MOB_SOULS = { LinhDaoNgu = 30, ChoTro = 18, XaThu = 28 }
Loot.MOB_OTHER = 25
Loot.ELITE_SOULS = 120
Loot.CHEST_SOULS = { 40, 60, 85 }
Loot.BAC_MULT = { 1, 1.3, 1.65 }
-- tỉ lệ ra từng bậc đồ theo Bac của rương / trại
Loot.TIER_ODDS = { { 75, 25, 0, 0 }, { 25, 55, 20, 0 }, { 0, 40, 45, 15 } }
Loot.WEAPON_ODDS = { ChuyDai = 1, GuomDai = 2, RiuLon = 2, GiaoDai = 2 }
-- kẻ canh mộ: gọi ra bằng chìa nên cho nhiều hơn đội trưởng
Loot.TOMB_SOULS = { CanhMoBua = 170, CanhMoKiem = 170, CanhMoDen = 170 }
Loot.PICK_RANGE = 80 -- đội trưởng chết: ai ở trong khoảng này thì được chọn thưởng

-- thưởng hạ boss đêm 1, 2: Đốm Sáng + chọn 1 trong 3
Loot.NIGHT_SOULS = { 100, 2300 }
Loot.NIGHT_ODDS = { { 0, 30, 70, 0 }, { 0, 0, 40, 60 } }
Loot.NIGHT_CHARM = 4 -- bùa theo giá trị bậc này
-- lái buôn ở trại nghỉ. mai: giá theo bậc SAU khi mài
Loot.PRICE = { mai = { 0, 250, 450, 700 }, bua = 450, binh = 500 }

-- Đá mài: đồ cả trận của riêng từng người, rèn 1 bậc ở Lò Rèn. FORGE: số viên theo bậc SAU khi rèn
Loot.MAX_STONES = 5
Loot.FORGE = { 0, 1, 2, 3 }
Loot.STONE_ELITE = 0.35 -- đội trưởng đầu tiên trong ngày chắc chắn cho 1 viên, từ con thứ hai thì chừng này khả năng
Loot.STONE_CHEST = { 0, 0.08, 0.12 } -- rương theo Bac có chừng này khả năng kèm 1 viên
Loot.STONE_SOULS = 60 -- túi đủ đá rồi: mỗi viên thừa đổi ra chừng này Đốm Sáng
-- Chìa khóa: tính theo cả đội
Loot.MAX_KEYS = 2
Loot.KEY_SOULS = 80 -- đội đủ chìa rồi: mỗi người nhận chừng này thay cho chìa
Loot.GIFT_ODDS = { 0, 0, 55, 45 } -- vũ khí trong phần thưởng bậc 4 (hầm mộ ngày 2)

-- hero: tên nhân vật, mỗi người cầm vũ khí khởi đầu riêng
function Loot.new(hero: string?)
	local h = Hero.get(hero)
	return { hero = h and hero or nil, level = 1, souls = 0, kills = 0, weapons = { { id = h and h.weapon or "ChuyDai", tier = 1 } }, equip = 1, charms = {}, kinh = {}, prayed = 0, stones = 0 }
end

local function bacOf(b: any): number
	return type(b) == "number" and math.clamp(math.floor(b), 1, 3) or 1
end

-- bộ số ngẫu nhiên lặp lại được từ nhiều mốc (seed trận, tên rương, UserId...)
function Loot.rng(...: any): () -> number
	local h = 1779033
	for _, v in { ... } do
		local s = tostring(v)
		for i = 1, #s do
			h = (bit32.bxor(h, string.byte(s, i)) * 16807 + 11) % 2147483647
		end
		h = (bit32.bxor(h, 31) * 48271 + 7) % 2147483647
	end
	h = math.max(1, h)
	for _ = 1, 4 do
		h = h * 16807 % 2147483647
	end
	return function()
		h = h * 16807 % 2147483647
		return (h - 1) / 2147483646
	end
end

local function pickOdds(rand, odds, order): any
	local sum = 0
	for _, k in order do
		sum += odds[k]
	end
	local x, last = rand() * sum, nil
	for _, k in order do
		if odds[k] > 0 then
			last = k
			x -= odds[k]
			if x < 0 then
				break
			end
		end
	end
	return last
end

local function rollFx(rand, tier: number): (string, number)
	local fx = Loot.FX_ORDER[math.min(#Loot.FX_ORDER, math.floor(rand() * #Loot.FX_ORDER) + 1)]
	return fx, Loot.FX[fx].val[tier]
end

local function roll(rand, odds)
	local id = pickOdds(rand, Loot.WEAPON_ODDS, Loot.ORDER)
	local tier = pickOdds(rand, odds, { 1, 2, 3, 4 })
	local fx, val = rollFx(rand, tier)
	return { id = id, tier = tier, fx = fx, val = val }
end

function Loot.rollWeapon(rand, bac: any)
	return roll(rand, Loot.TIER_ODDS[bacOf(bac)])
end

function Loot.chest(seed: any, name: string, userId: number, bac: any)
	local rand = Loot.rng(seed, name, userId)
	return Loot.rollWeapon(rand, bac), Loot.CHEST_SOULS[bacOf(bac)]
end

-- 3 món để chọn: 1 vũ khí, 1 bùa, món thứ 3 ngẫu nhiên. Không trùng nhau
local function offer(rand, odds, tier: number)
	local out, usedFx, usedWeapon = {}, {}, {}
	local function weapon()
		local w = roll(rand, odds)
		while usedWeapon[w.id] do
			w = roll(rand, odds)
		end
		usedWeapon[w.id] = true
		table.insert(out, { kind = "vukhi", item = w })
	end
	local function charm()
		local fx, val = rollFx(rand, tier)
		while usedFx[fx] do
			fx, val = rollFx(rand, tier)
		end
		usedFx[fx] = true
		table.insert(out, { kind = "bua", fx = fx, val = val })
	end
	weapon()
	charm()
	if rand() < 0.4 then
		weapon()
	else
		charm()
	end
	return out
end

-- 3 phần thưởng của đội trưởng
function Loot.reward(seed: any, id: any, userId: number, bac: any)
	return offer(Loot.rng(seed, "thuong", id, userId), Loot.TIER_ODDS[bacOf(bac)], bacOf(bac) + 1)
end

-- 3 phần thưởng sau khi hạ boss đêm: cùng kiểu, bậc cao hơn
function Loot.nightReward(seed: any, night: number, userId: number)
	return offer(Loot.rng(seed, "dem", night, userId), Loot.NIGHT_ODDS[math.clamp(night, 1, #Loot.NIGHT_ODDS)], Loot.NIGHT_CHARM)
end

-- 3 phần thưởng của hầm mộ, sự kiện. bac 1..3 như đội trưởng, 4 thì hơn hẳn. id phải khác nhau trong cùng một ngày
function Loot.gift(seed: any, id: any, userId: number, bac: any)
	if type(bac) == "number" and bac >= 4 then
		return offer(Loot.rng(seed, "qua", id, userId), Loot.GIFT_ODDS, 4)
	end
	return Loot.reward(seed, "qua" .. tostring(id), userId, bac)
end

function Loot.mobSouls(kind: any, elite: any, bac: any): number
	local base = Loot.TOMB_SOULS[kind] or elite and Loot.ELITE_SOULS or Loot.MOB_SOULS[kind] or Loot.MOB_OTHER
	return math.floor(base * Loot.BAC_MULT[bacOf(bac)] + 0.5)
end

-- cộng dồn mọi hiệu ứng phụ (đã chặn trần)
function Loot.totals(s): { [string]: number }
	local t = {}
	for k in Loot.FX do
		t[k] = 0
	end
	for _, list in { s.weapons, s.charms, s.kinh or {} } do
		for _, x in list do
			if x.fx and t[x.fx] then
				t[x.fx] += x.val
			end
		end
	end
	for k, v in t do
		t[k] = math.min(v, Loot.FX[k].cap)
	end
	return t
end

-- bậc đang có tác dụng: chết tụt cấp thì vẫn cầm được món cũ, nhưng chỉ mạnh bằng bậc mà cấp cho phép
function Loot.tierNow(item, level: number): number
	return math.min(item.tier, Level.maxTier(level))
end

function Loot.mods(s)
	local t, w = Loot.totals(s), s.weapons[s.equip]
	local h = Hero.get(s.hero)
	local own = h and h.mods or {}
	return {
		hero = s.hero,
		hpMax = math.floor(C.HP * Level.hpMult(s.level) * (1 + t.mau) * (own.hpMax or 1) + 0.5),
		dmg = Loot.TIER_DMG[Loot.tierNow(w, s.level)] * Level.dmgMult(s.level) * (1 + t.satthuong),
		poise = 1 + t.phathe,
		stamina = 1 + t.theluc,
		dodge = (1 - t.nere) * (own.dodge or 1),
		cut = t.giap,
		heal = t.hutmau,
		speed = (1 + t.chanhanh) * (own.speed or 1),
		souls = 1 + t.domsang,
		flasks = math.min(Loot.MAX_FLASKS, C.FLASKS + s.prayed),
		weapon = w.id,
	}
end

function Loot.canHold(s, item): boolean
	return s.level >= Level.TIER_AT[item.tier]
end

function Loot.equip(s, slot: any): boolean
	local w = s.weapons[slot]
	if not w or slot == s.equip or not Loot.canHold(s, w) then
		return false
	end
	s.equip = slot
	return true
end

-- ô kế tiếp cầm được, nil nếu không có
function Loot.nextSlot(s): number?
	for i = 1, #s.weapons - 1 do
		local k = (s.equip + i - 1) % #s.weapons + 1
		if Loot.canHold(s, s.weapons[k]) then
			return k
		end
	end
	return nil
end

function Loot.add(s, item): boolean
	if #s.weapons >= Loot.SLOTS then
		return false
	end
	table.insert(s.weapons, item)
	return true
end

-- bỏ 1 món (không bỏ được món đang cầm)
function Loot.drop(s, slot: any)
	if not s.weapons[slot] or slot == s.equip then
		return nil
	end
	local old = table.remove(s.weapons, slot)
	if s.equip > slot then
		s.equip -= 1
	end
	return old
end

-- đổi được không: thay món đang cầm thì phải còn món khác cầm được
function Loot.canReplace(s, slot: any, item): boolean
	if not s.weapons[slot] then
		return false
	end
	return slot ~= s.equip or Loot.canHold(s, item) or Loot.nextSlot(s) ~= nil
end

function Loot.replace(s, slot: any, item)
	if not Loot.canReplace(s, slot, item) then
		return nil
	end
	if slot == s.equip and not Loot.canHold(s, item) then
		s.equip = Loot.nextSlot(s)
	end
	local old = s.weapons[slot]
	s.weapons[slot] = item
	return old
end

function Loot.levelUp(s): boolean
	local c = Level.cost(s.level)
	if not c or s.souls < c then
		return false
	end
	s.souls -= c
	s.level += 1
	return true
end

-- ===== đá mài, lò rèn =====
-- rương này có kèm đá không: mỗi người một kết quả, bốc riêng để không đổi món trong rương
function Loot.chestStone(seed: any, name: string, userId: number, bac: any): boolean
	return Loot.rng(seed, "da", name, userId)() < Loot.STONE_CHEST[bacOf(bac)]
end

-- đội trưởng này có cho người này đá không. nth: con thứ mấy người này được tính trong ngày
function Loot.eliteStone(seed: any, nth: number, userId: number): boolean
	return nth <= 1 or Loot.rng(seed, "da doi truong", nth, userId)() < Loot.STONE_ELITE
end

-- thêm đá, trả về số viên vào túi và số viên thừa
function Loot.addStones(s, n: number): (number, number)
	local got = math.clamp(math.floor(n), 0, Loot.MAX_STONES - s.stones)
	s.stones += got
	return got, math.max(0, math.floor(n) - got)
end

-- rèn món ở ô này tốn mấy viên, hoặc nil + lý do ("doi" không còn món | "max" hết bậc | "cap" chưa đủ cấp)
function Loot.forgeCost(s, slot: any): (number?, string?)
	local w = s.weapons[slot]
	if not w then
		return nil, "doi"
	elseif w.tier >= #Loot.TIER_DMG then
		return nil, "max"
	elseif w.tier + 1 > Level.maxTier(s.level) then
		return nil, "cap"
	end
	return Loot.FORGE[w.tier + 1], nil
end

-- dấu của món đang nhìn thấy trên bảng rèn. Bấm rèn thì gửi kèm: túi vừa đổi (bỏ, đổi, vừa rèn xong) là không khớp nữa, không rèn nhầm món
function Loot.mark(w): string
	return ("%s/%d/%s"):format(w.id, w.tier, tostring(w.fx))
end

local function raise(w)
	w.tier += 1
	w.val = w.fx and Loot.FX[w.fx].val[w.tier] or w.val
end

-- rèn 1 bậc. Trả về true, hoặc false + lý do (như forgeCost, thêm "thieu" = thiếu đá)
function Loot.forge(s, slot: any, seen: any): (boolean, string?)
	local w = type(slot) == "number" and s.weapons[slot] or nil
	if not w or Loot.mark(w) ~= seen then
		return false, "doi"
	end
	local cost, why = Loot.forgeCost(s, slot)
	if not cost then
		return false, why
	elseif s.stones < cost then
		return false, "thieu"
	end
	s.stones -= cost
	raise(w)
	return true, nil
end

-- ===== lái buôn =====
-- hàng của riêng từng người: 3 lá bùa khác nhau, 1 bình
function Loot.shop(seed: any, userId: number)
	local rand = Loot.rng(seed, "buon", userId)
	local out, used = { charms = {}, flask = false }, {}
	while #out.charms < 3 do
		local fx, val = rollFx(rand, #out.charms == 0 and 4 or 3)
		if not used[fx] then
			used[fx] = true
			table.insert(out.charms, { fx = fx, val = val, sold = false })
		end
	end
	return out
end

-- mài món đang cầm: trả về giá, hoặc nil + lý do ("max" hết bậc | "cap" chưa đủ cấp)
function Loot.sharpenCost(s): (number?, string?)
	local w = s.weapons[s.equip]
	if w.tier >= #Loot.TIER_DMG then
		return nil, "max"
	elseif w.tier + 1 > Level.maxTier(s.level) then
		return nil, "cap"
	end
	return Loot.PRICE.mai[w.tier + 1], nil
end

-- mua 1 món. what: "mai" | "bua" (kèm số thứ tự) | "binh". Trả về true, hoặc false + lý do
function Loot.buy(s, shop, what: any, index: any): (boolean, string?)
	local price, why
	local charm = what == "bua" and type(index) == "number" and shop.charms[index] or nil
	if what == "mai" then
		price, why = Loot.sharpenCost(s)
	elseif what == "binh" then
		if shop.flask then
			why = "het"
		elseif C.FLASKS + s.prayed >= Loot.MAX_FLASKS then
			why = "max"
		else
			price = Loot.PRICE.binh
		end
	elseif charm then
		if charm.sold then
			why = "het"
		else
			price = Loot.PRICE.bua
		end
	end
	if not price then
		return false, why or "la"
	elseif s.souls < price then
		return false, "thieu"
	end
	s.souls -= price
	if what == "mai" then
		raise(s.weapons[s.equip])
	elseif what == "binh" then
		shop.flask = true
		s.prayed += 1 -- tính chung với bình của nhà nguyện
	else
		charm.sold = true
		table.insert(s.charms, { fx = charm.fx, val = charm.val })
	end
	return true, nil
end

-- chết: tụt 1 cấp, rơi hết Đốm Sáng. Trả về số rơi ra
function Loot.die(s): number
	local lost = s.souls
	s.level, s.souls = Level.down(s.level), 0
	return lost
end

return Loot
