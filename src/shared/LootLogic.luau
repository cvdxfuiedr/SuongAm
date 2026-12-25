-- Luật đồ: rơi gì, túi 4 món, hiệu ứng phụ, chỉ số cộng dồn. Hàm thuần, server và client dùng chung.
-- món = { id, tier, fx?, val? } | bùa = { fx, val } | s (state) = xem Loot.new
local C = script and require(script.Parent.CombatConfig) or require("./CombatConfig")
local Level = script and require(script.Parent.LevelLogic) or require("./LevelLogic")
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
Loot.PICK_RANGE = 80 -- đội trưởng chết: ai ở trong khoảng này thì được chọn thưởng

function Loot.new()
	return { level = 1, souls = 0, kills = 0, weapons = { { id = "ChuyDai", tier = 1 } }, equip = 1, charms = {}, prayed = 0 }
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

function Loot.rollWeapon(rand, bac: any)
	local id = pickOdds(rand, Loot.WEAPON_ODDS, Loot.ORDER)
	local tier = pickOdds(rand, Loot.TIER_ODDS[bacOf(bac)], { 1, 2, 3, 4 })
	local fx, val = rollFx(rand, tier)
	return { id = id, tier = tier, fx = fx, val = val }
end

function Loot.chest(seed: any, name: string, userId: number, bac: any)
	local rand = Loot.rng(seed, name, userId)
	return Loot.rollWeapon(rand, bac), Loot.CHEST_SOULS[bacOf(bac)]
end

-- 3 phần thưởng của đội trưởng: 1 vũ khí, 1 bùa, món thứ 3 ngẫu nhiên. Không trùng nhau
function Loot.reward(seed: any, id: any, userId: number, bac: any)
	local rand = Loot.rng(seed, "thuong", id, userId)
	local tier = bacOf(bac) + 1
	local out, usedFx, usedWeapon = {}, {}, {}
	local function weapon()
		local w = Loot.rollWeapon(rand, bac)
		while usedWeapon[w.id] do
			w = Loot.rollWeapon(rand, bac)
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

function Loot.mobSouls(kind: any, elite: any, bac: any): number
	local base = elite and Loot.ELITE_SOULS or Loot.MOB_SOULS[kind] or Loot.MOB_OTHER
	return math.floor(base * Loot.BAC_MULT[bacOf(bac)] + 0.5)
end

-- cộng dồn mọi hiệu ứng phụ (đã chặn trần)
function Loot.totals(s): { [string]: number }
	local t = {}
	for k in Loot.FX do
		t[k] = 0
	end
	for _, list in { s.weapons, s.charms } do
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
	return {
		hpMax = math.floor(C.HP * Level.hpMult(s.level) * (1 + t.mau) + 0.5),
		dmg = Loot.TIER_DMG[Loot.tierNow(w, s.level)] * Level.dmgMult(s.level) * (1 + t.satthuong),
		poise = 1 + t.phathe,
		stamina = 1 + t.theluc,
		dodge = 1 - t.nere,
		cut = t.giap,
		heal = t.hutmau,
		speed = 1 + t.chanhanh,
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

-- chết: tụt 1 cấp, rơi hết Đốm Sáng. Trả về số rơi ra
function Loot.die(s): number
	local lost = s.souls
	s.level, s.souls = Level.down(s.level), 0
	return lost
end

return Loot
