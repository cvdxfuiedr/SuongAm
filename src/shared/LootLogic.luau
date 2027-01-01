-- Luật đồ: rơi gì, túi 4 món, hiệu ứng phụ, chỉ số cộng dồn. Hàm thuần, server và client dùng chung.
-- món = { id, tier, fx?, val?, chat? (ChatLogic) } | bùa, hiệu ứng mảnh kính = { fx, val } | s (state) = xem Loot.new
local C = script and require(script.Parent.CombatConfig) or require("./CombatConfig")
local Level = script and require(script.Parent.LevelLogic) or require("./LevelLogic")
local Hero = script and require(script.Parent.NhanVat) or require("./NhanVat")
local Dung = script and require(script.Parent.DoDungLogic) or require("./DoDungLogic")
local Chat = script and require(script.Parent.ChatLogic) or require("./ChatLogic")
local Luat = script and require(script.Parent.BuaLuat) or require("./BuaLuat")
local Rung = script and require(script.Parent.RungLogic) or require("./RungLogic")
local Loot = {}
Loot.MAP = script and require(script.Parent.RunConfig).MAP or 1
-- đồ riêng từng map: chỉ ra ở chỗ khó (rương đáy đầm, trại lớn, boss). vk, luat: khả năng món vũ khí, món cuối trong bảng chọn đổi thành đồ riêng | ruong: rương đáy đầm: khả năng ra đúng vũ khí riêng, kèm bùa riêng, kèm đồ dùng riêng
Loot.RIENG = {
	[1] = { vuKhi = "KhienGuom", bua = "linhgia", do_ = "tuva", vk = 0.5, luat = 0.35, ruong = { 0, 0, 0 } },
	[2] = { vuKhi = "RiuDoi", bua = "rangsoi", do_ = "phaotep", vk = 0.5, luat = 0.35, ruong = { 0, 0, 0 } },
	[3] = { vuKhi = "BuaXich", bua = "vooc", do_ = "giaidoc", vk = 0.5, luat = 0.35, ruong = { 0.35, 0.2, 0.6 } },
}

Loot.ORDER = { "ChuyDai", "GuomDai", "RiuLon", "GiaoDai", "DaoGam", "KiemBan", "BuaTa", "LuoiHai", "KhienGuom", "RiuDoi", "BuaXich" }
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
Loot.MOB_SOULS = { LinhDaoNgu = 35, LinhCanh = 35, ChoTro = 21, XaThu = 32, QuaChanSat = 30, LinhKhienThap = 48, KeThoiKen = 30, HiepSiSat = 69, KeNemVac = 80, VeBinhLe = 63,
	GocCayRinh = 36, NaiSo = 44, ThoDotThan = 40, KeGaiBay = 34, ThoNemRiu = 40, RetRe = 16, GauThan = 110, -- dòng này là quái Map 2
	DiaBun = 17, KeThoiPhiTieu = 32, NamDiBo = 36, KeGiuCong = 50, NguoiChetDuoi = 36, CuaMangMo = 95, LinhCheoThuyen = 40 } -- quái Map 3
Loot.MOB_OTHER = 25
Loot.ELITE_SOULS = 150
Loot.CHEST_SOULS = { 40, 60, 85 }
Loot.BAC_MULT = { 1, 1.3, 1.65 }
-- tỉ lệ ra từng bậc đồ theo Bac của rương / trại
Loot.TIER_ODDS = { { 75, 25, 0, 0 }, { 25, 55, 20, 0 }, { 0, 40, 45, 15 } }
Loot.WEAPON_ODDS = { ChuyDai = 1, GuomDai = 2, RiuLon = 2, GiaoDai = 2, DaoGam = 2, KiemBan = 2, BuaTa = 2, LuoiHai = 2, KhienGuom = 0, RiuDoi = 0, BuaXich = 0 } -- 0: đồ riêng của map, chỉ ra qua Loot.rieng
-- vũ khí có chất (lửa, sét, độc...): khả năng theo bậc món. Địa điểm mang chất thì hay ra đúng chất đó hơn
Loot.CHAT_ODDS = { 0.2, 0.4, 0.6, 0.75 }
Loot.CHAT_NOI = { them = 0.3, dung = 0.75 } -- thêm chừng này khả năng có chất, trong đó chừng này phần là chất của địa điểm
-- kẻ canh mộ: gọi ra bằng chìa nên cho nhiều hơn đội trưởng
Loot.TOMB_SOULS = { CanhMoBua = 170, CanhMoKiem = 170, CanhMoDen = 170 }
Loot.PICK_RANGE = 80 -- đội trưởng chết: ai ở trong khoảng này thì được chọn thưởng

-- boss nhỏ, boss ngoài map, boss hầm, boss nóc, bọ đeo bùa: mỗi người nhận đủ chừng này, nhân theo BAC_MULT
Loot.BOSS_SOULS = { nho = 170, ngoai = 330, ham = 600, noc = 1500, bo = 60 }

-- thưởng hạ boss đêm 1, 2: Đốm Sáng + chọn 1 trong 3
Loot.NIGHT_SOULS = { 100, 2300 }
Loot.NIGHT_ODDS = { { 0, 30, 70, 0 }, { 0, 0, 40, 60 } }
Loot.NIGHT_CHARM = 4 -- bùa theo giá trị bậc này
-- lái buôn ở trại nghỉ. mai: giá theo bậc SAU khi mài
Loot.PRICE = { mai = { 0, 250, 450, 700 }, bua = 450, binh = 500 }

-- Đá mài: đồ cả trận của riêng từng người, rèn 1 bậc ở Lò Rèn. FORGE: số viên theo bậc SAU khi rèn
Loot.MAX_STONES = 5
Loot.FORGE = { 0, 1, 2, 3 }
Loot.STONE_ELITE = 0.4 -- đội trưởng đầu tiên trong ngày chắc chắn cho 1 viên, từ con thứ hai thì chừng này khả năng
Loot.STONE_MINE = 0.2 -- boss ở mỏ đá: lần đầu trong trận chắc chắn cho 1 viên, lần sau (con mới của ngày 2) thì chừng này khả năng
Loot.STONE_CHEST = { 0, 0.09, 0.13 } -- rương theo Bac có chừng này khả năng kèm 1 viên
Loot.STONE_SOULS = 60 -- túi đủ đá rồi: mỗi viên thừa đổi ra chừng này Đốm Sáng
-- Chìa khóa: tính theo cả đội
Loot.MAX_KEYS = 3
Loot.KEY_SOULS = 80 -- đội đủ chìa rồi: mỗi người nhận chừng này thay cho chìa
Loot.GIFT_ODDS = { 0, 0, 55, 45 } -- vũ khí trong phần thưởng bậc 4 (hầm mộ ngày 2)

-- ===== bước 9 =====
-- 4 kiểu rương. odds: tỉ lệ bậc món theo Bac 1..3 của rương | souls | chia: khả năng có chìa bên trong (cả đội 1 chìa) | da: khả năng kèm đá mài | dung: khả năng kèm đồ dùng
Loot.CHEST = {
	go = { odds = Loot.TIER_ODDS, souls = { 40, 60, 85 }, chia = 0, da = Loot.STONE_CHEST, dung = 0.35 },
	quy = { odds = { { 0, 70, 30, 0 }, { 0, 45, 45, 10 }, { 0, 15, 60, 25 } }, souls = { 90, 120, 160 }, chia = 0.08, da = { 0.12, 0.17, 0.22 }, dung = 0.6 },
	laudai = { odds = { { 0, 40, 50, 10 }, { 0, 20, 60, 20 }, { 0, 0, 60, 40 } }, souls = { 130, 170, 220 }, chia = 0.1, da = { 0.3, 0.35, 0.4 }, dung = 0.6 },
	kho = { odds = { { 0, 50, 45, 5 }, { 0, 20, 60, 20 }, { 0, 0, 65, 35 } }, souls = { 110, 150, 200 }, chia = 0.2, da = { 0.2, 0.28, 0.33 }, dung = 0.5 },
}
-- Map 1 chỉ có 2 cửa lối tắt cần chìa: đội trưởng đầu tiên mỗi ngày chắc chắn rơi 1, rương thêm chừng 1 chiếc nữa cả trận
-- quái thường rơi đồ, mỗi người bốc riêng
Loot.DROP_WEAPON = 0.05
Loot.DROP_ITEM = 0.14
Loot.DROP_RANGE = 110 -- xa hơn chừng này thì không có phần
-- thùng, bình đất: Đốm Sáng lẻ, đôi khi đồ dùng. Quặng: đá mài
Loot.BREAK = { thung = { souls = { 4, 10 }, dung = 0.16 }, quang = { souls = { 8, 16 }, da = 0.07 } }
-- phần thưởng lớn theo loại. odds: vũ khí theo Bac, bua: bậc của bùa theo Bac
Loot.PRIZE = {
	bossMap = { odds = { { 0, 45, 50, 5 }, { 0, 10, 65, 25 }, { 0, 0, 50, 50 } }, bua = { 2, 3, 4 } },
	bossNoc = { odds = { { 0, 0, 40, 60 }, { 0, 0, 20, 80 }, { 0, 0, 0, 100 } }, bua = { 4, 4, 4 } },
	nho = { odds = { { 25, 60, 15, 0 }, { 0, 50, 45, 5 }, { 0, 20, 60, 20 } }, bua = { 2, 3, 3 } },
	thap = { odds = { { 0, 70, 30, 0 }, { 0, 45, 45, 10 }, { 0, 20, 55, 25 } }, bua = { 2, 3, 4 } },
	khoBau = { odds = { { 0, 30, 60, 10 }, { 0, 10, 60, 30 }, { 0, 0, 50, 50 } }, bua = { 3, 4, 4 } },
}
Loot.CHARM_PICK = { khoBua = 4, bo = 3 } -- 3 lá bùa để chọn, theo giá trị bậc này
Loot.TOMB_PURSE = { 700, 1500 } -- hầm mộ khóa: lựa chọn "nhiều Đốm Sáng" theo ngày
-- lái buôn ngoài map. Giá theo thứ
Loot.MARKET = { da = 170, chia = 380, bua = 420, vukhi = { 60, 180, 420, 900 } }
Loot.MARKET_LEFT = { da = 2, chia = 1, bua = 1 } -- mỗi người mua được mấy cái ở 1 lái buôn

-- hero: tên nhân vật, mỗi người cầm vũ khí khởi đầu riêng
function Loot.new(hero: string?)
	local h = Hero.get(hero)
	return { hero = h and hero or nil, level = 1, souls = 0, kills = 0, weapons = { { id = h and h.weapon or "ChuyDai", tier = 1 } }, equip = 1, charms = {}, kinh = {}, prayed = 0, stones = 0, dung = {} }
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

-- noi: chất của địa điểm (nil = không có)
local function rollChat(rand, tier: number, noi: string?): string?
	local a, b, c = rand(), rand(), rand() -- luôn bốc đủ 3 số để có hay không cũng không xáo món sau
	if a >= Loot.CHAT_ODDS[tier] + (noi and Loot.CHAT_NOI.them or 0) then
		return nil
	elseif noi and b < Loot.CHAT_NOI.dung then
		return noi
	end
	return Chat.ORDER[math.min(#Chat.ORDER, math.floor(c * #Chat.ORDER) + 1)]
end

local function roll(rand, odds, noi: string?)
	local id = pickOdds(rand, Loot.WEAPON_ODDS, Loot.ORDER)
	local tier = pickOdds(rand, odds, { 1, 2, 3, 4 })
	local fx, val = rollFx(rand, tier)
	return { id = id, tier = tier, fx = fx, val = val, chat = rollChat(rand, tier, noi) }
end

function Loot.rollWeapon(rand, bac: any)
	return roll(rand, Loot.TIER_ODDS[bacOf(bac)])
end

-- kieu: go | quy | laudai | kho. noi: chất của địa điểm. Trả về vũ khí, Đốm Sáng
function Loot.chest(seed: any, name: string, userId: number, bac: any, kieu: any, noi: string?)
	local c = Loot.CHEST[kieu] or Loot.CHEST.go
	return roll(Loot.rng(seed, name, userId), c.odds[bacOf(bac)], noi), c.souls[bacOf(bac)]
end

-- đồ dùng kèm trong rương: món, số cái, hoặc nil. alone = đội 1 người
function Loot.chestItem(seed: any, name: string, userId: number, kieu: any, alone: boolean): (string?, number?)
	local rand = Loot.rng(seed, "do dung", name, userId)
	if rand() >= (Loot.CHEST[kieu] or Loot.CHEST.go).dung then
		return nil, nil
	end
	return Dung.roll(rand, "ruong", alone)
end

-- rương này có giấu chìa không: tính cho cả đội, ai mở đầu tiên thì lấy
function Loot.chestKey(seed: any, name: string, kieu: any): boolean
	return Loot.rng(seed, "chia", name)() < (Loot.CHEST[kieu] or Loot.CHEST.go).chia
end

-- 1 con quái thường vừa chết: phần của người này. nil | { kind = "vukhi", item } | { kind = "do", id, n }
function Loot.mobDrop(seed: any, id: any, userId: number, bac: any, alone: boolean): any
	local rand = Loot.rng(seed, "roi", id, userId)
	local x = rand()
	if x < Loot.DROP_WEAPON then
		return { kind = "vukhi", item = Loot.rollWeapon(rand, bac) }
	elseif x < Loot.DROP_WEAPON + Loot.DROP_ITEM then
		local what, n = Dung.roll(rand, "quai", alone)
		return { kind = "do", id = what, n = n }
	end
	return nil
end

-- đánh gãy nanh, gạc của boss nhỏ: chắc chắn một vũ khí, bậc theo chỗ của nó. con: còn mấy bộ phận
function Loot.gay(seed: any, id: any, con: number, userId: number, bac: any)
	return Loot.rollWeapon(Loot.rng(seed, "gay" .. con, id, userId), bac)
end

-- đập vỡ 1 thùng / 1 cục quặng. Trả về Đốm Sáng, món đồ dùng?, số cái?, số đá mài
function Loot.smash(seed: any, name: string, userId: number, what: string, alone: boolean): (number, string?, number?, number)
	local b, rand = Loot.BREAK[what], Loot.rng(seed, "vo", name, userId)
	local souls = math.floor(b.souls[1] + rand() * (b.souls[2] - b.souls[1]) + 0.5)
	if b.da then
		return souls, nil, nil, rand() < b.da and 1 or 0
	elseif rand() < b.dung then
		local id, n = Dung.roll(rand, "thung", alone)
		return souls, id, n, 0
	end
	return souls, nil, nil, 0
end

-- 3 món để chọn: 1 vũ khí, 1 bùa, món thứ 3 ngẫu nhiên. Không trùng nhau
local function offer(rand, odds, tier: number, noi: string?)
	local out, usedFx, usedWeapon = {}, {}, {}
	local function weapon()
		local w = roll(rand, odds, noi)
		while usedWeapon[w.id] do
			w = roll(rand, odds, noi)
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

-- đổi một món trong bảng chọn thành đồ riêng của map. rand riêng nên không xáo các món còn lại. co: lá bùa luật đang đeo | them: bảng này vốn không có lá luật thì vẫn được thêm (boss đêm, trại lớn). Không ghi thì chỉ đổi lá đã bốc, số lá luật ra vẫn như cũ
function Loot.rieng(out, rand, co: string?, them: boolean?)
	local r = Loot.RIENG[Loot.MAP]
	local a, b = rand(), rand()
	if not r then
		return out
	end
	if a < r.vk then
		for _, o in out do
			if o.kind == "vukhi" then
				o.item.id = r.vuKhi
				break
			end
		end
	end
	local san = #out >= 2 and out[#out].kind == "luat"
	if co ~= r.bua and #out >= 2 and (san and b < 0.6 or them and b < r.luat) then
		out[#out] = { kind = "luat", id = r.bua }
	end
	return out
end

-- bảng chọn kèm rương đáy đầm: hai lá thường và lá riêng
function Loot.rieng3(seed: any, name: string, userId: number, bua: string)
	local out = Loot.charmPick(seed, "day", name, userId)
	out[3] = { kind = "luat", id = bua }
	return out
end

-- rương đáy đầm: có thành vũ khí riêng không, kèm lá bùa riêng không, kèm đồ dùng riêng không
function Loot.day(seed: any, name: string, userId: number, co: string?): (string?, string?, string?)
	local r, rand = Loot.RIENG[Loot.MAP], Loot.rng(seed, "day", name, userId)
	local a, b, c = rand(), rand(), rand()
	if not r then
		return nil, nil, nil
	end
	return a < r.ruong[1] and r.vuKhi or nil, b < r.ruong[2] and co ~= r.bua and r.bua or nil, c < r.ruong[3] and r.do_ or nil
end

-- 3 phần thưởng của đội trưởng
function Loot.reward(seed: any, id: any, userId: number, bac: any)
	return offer(Loot.rng(seed, "thuong", id, userId), Loot.TIER_ODDS[bacOf(bac)], bacOf(bac) + 1)
end

-- 3 phần thưởng sau khi hạ boss đêm: cùng kiểu, bậc cao hơn. them: đã dâng Vật Tế thì có món thứ 4, vũ khí bậc như hầm mộ ngày 2, khác loại với các món kia
function Loot.nightReward(seed: any, night: number, userId: number, them: boolean?, co: string?)
	local out = offer(Loot.rng(seed, "dem", night, userId), Loot.NIGHT_ODDS[math.clamp(night, 1, #Loot.NIGHT_ODDS)], Loot.NIGHT_CHARM)
	Loot.rieng(out, Loot.rng(seed, "rieng dem", night, userId), co, true)
	if them then
		local rand, used = Loot.rng(seed, "te", night, userId), {}
		for _, o in out do
			used[o.item and o.item.id or ""] = true
		end
		local w = roll(rand, Loot.GIFT_ODDS)
		while used[w.id] do
			w = roll(rand, Loot.GIFT_ODDS)
		end
		table.insert(out, { kind = "vukhi", item = w })
	end
	return out
end

-- 3 phần thưởng của hầm mộ, sự kiện. bac 1..3 như đội trưởng, 4 thì hơn hẳn. id phải khác nhau trong cùng một ngày
function Loot.gift(seed: any, id: any, userId: number, bac: any)
	if type(bac) == "number" and bac >= 4 then
		return offer(Loot.rng(seed, "qua", id, userId), Loot.GIFT_ODDS, 4)
	end
	return Loot.reward(seed, "qua" .. tostring(id), userId, bac)
end

-- lá thứ 3 đôi khi là bùa có luật riêng (BuaLuat). alone: đội 1 người. Không ghi alone thì không bốc | co: lá đang đeo
local function withLuat(out, rand, chance: number, alone: boolean?, co: string?)
	if alone ~= nil and rand() < chance then
		out[3] = { kind = "luat", id = Luat.pick(rand, alone, co) }
	end
	return out
end

-- 3 món để chọn của boss nhỏ, boss ngoài map, tháp ấn, kho báu. what: tên trong Loot.PRIZE
function Loot.prize(seed: any, what: string, id: any, userId: number, bac: any, noi: string?, alone: boolean?, co: string?)
	local p = Loot.PRIZE[what]
	return Loot.rieng(withLuat(offer(Loot.rng(seed, what, id, userId), p.odds[bacOf(bac)], p.bua[bacOf(bac)], noi), Loot.rng(seed, "luat", what, id, userId), Luat.CHANCE, alone, co), Loot.rng(seed, "rieng", what, id, userId), co)
end

-- 3 lá bùa khác nhau. what: khoBua | bo
function Loot.charmPick(seed: any, what: string, id: any, userId: number, alone: boolean?, co: string?)
	local rand, out, used = Loot.rng(seed, what, id, userId), {}, {}
	while #out < 3 do
		local fx, val = rollFx(rand, Loot.CHARM_PICK[what] or 3)
		if not used[fx] then
			used[fx] = true
			table.insert(out, { kind = "bua", fx = fx, val = val })
		end
	end
	return withLuat(out, Loot.rng(seed, "luat", what, id, userId), what == "khoBua" and 1 or 0, alone, co)
end

-- giá vũ khí: chọn 1 trong 2 món khác loại
function Loot.rack(seed: any, name: string, userId: number, bac: any, noi: string?)
	local rand, out = Loot.rng(seed, "gia", name, userId), {}
	local odds = Loot.PRIZE.nho.odds[bacOf(bac)]
	local first = roll(rand, odds, noi)
	out[1] = { kind = "vukhi", item = first }
	local second = roll(rand, odds, noi)
	while second.id == first.id do
		second = roll(rand, odds, noi)
	end
	out[2] = { kind = "vukhi", item = second }
	return out
end

-- hầm mộ khóa: 1 vũ khí hoặc bùa bậc cao, và một túi Đốm Sáng to
function Loot.tomb(seed: any, id: any, userId: number, day: number)
	local list = offer(Loot.rng(seed, "mo", id, userId), day >= 2 and Loot.GIFT_ODDS or Loot.PRIZE.bossMap.odds[2], day >= 2 and 4 or 3)
	local rand = Loot.rng(seed, "mo mon", id, userId)
	return { list[rand() < 0.6 and 1 or 2], { kind = "dom", n = Loot.TOMB_PURSE[math.clamp(day, 1, #Loot.TOMB_PURSE)] } }
end

function Loot.mobSouls(kind: any, elite: any, bac: any): number
	local base = Loot.TOMB_SOULS[kind] or elite and Loot.ELITE_SOULS or Loot.MOB_SOULS[kind] or Loot.MOB_OTHER
	return math.floor(base * Loot.BAC_MULT[bacOf(bac)] + 0.5)
end

function Loot.bossSouls(what: string, bac: any): number
	return math.floor((Loot.BOSS_SOULS[what] or 0) * Loot.BAC_MULT[bacOf(bac)] + 0.5)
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
	local mau, dau, binh = Rung.nhua(s.nhua) -- phúc lành Nhựa Sống của cả đội
	return {
		hero = s.hero,
		hpMax = math.floor(C.HP * Level.hpMult(s.level) * (1 + t.mau) * (own.hpMax or 1) * mau + 0.5),
		dmg = Loot.TIER_DMG[Loot.tierNow(w, s.level)] * Level.dmgMult(s.level) * (1 + t.satthuong) * Luat.dmg(s.luat) * dau,
		poise = 1 + t.phathe,
		stamina = 1 + t.theluc,
		dodge = (1 - t.nere) * (own.dodge or 1),
		cut = t.giap,
		heal = t.hutmau,
		speed = (1 + t.chanhanh) * (own.speed or 1),
		souls = 1 + t.domsang,
		flasks = math.min(Loot.MAX_FLASKS, C.FLASKS + s.prayed) + binh,
		weapon = w.id,
		chat = w.chat, -- nil = không có chất
		luat = s.luat, -- nil = không đeo bùa có luật riêng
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
function Loot.chestStone(seed: any, name: string, userId: number, bac: any, kieu: any): boolean
	return Loot.rng(seed, "da", name, userId)() < (Loot.CHEST[kieu] or Loot.CHEST.go).da[bacOf(bac)]
end

-- đội trưởng này có cho người này đá không. nth: con thứ mấy người này được tính trong ngày
function Loot.eliteStone(seed: any, nth: number, userId: number): boolean
	return nth <= 1 or Loot.rng(seed, "da doi truong", nth, userId)() < Loot.STONE_ELITE
end

-- boss hầm mỏ có cho đá không. nth: hầm mỏ thứ mấy người này dọn trong TRẬN. Vét hết các hầm thì vẫn hơn, mà không thành mỏ đá
function Loot.mineStone(seed: any, nth: number, userId: number): boolean
	return nth <= 1 or Loot.rng(seed, "da ham mo", nth, userId)() < Loot.STONE_MINE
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
	return ("%s/%d/%s/%s"):format(w.id, w.tier, tostring(w.fx), tostring(w.chat))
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

-- lái buôn ngoài map: hàng riêng từng người. hiem = lái buôn ở thị trấn, bán chìa, đá mài, bùa. day: ngày sau hàng tốt hơn
-- mỗi hàng = { what = "do" | "da" | "chia" | "bua" | "vukhi", gia, left, id? (đồ dùng), n?, fx?, val?, item? }
function Loot.market(seed: any, name: string, userId: number, hiem: boolean, day: number, alone: boolean)
	local rand, out, used = Loot.rng(seed, "cho", name, userId), {}, {}
	local function item(id: string, n: number)
		used[id] = true
		table.insert(out, { what = "do", id = id, n = n, gia = Dung.KINDS[id].gia * n, left = 2 })
	end
	if hiem then
		table.insert(out, { what = "da", gia = Loot.MARKET.da, left = Loot.MARKET_LEFT.da + 1 })
		table.insert(out, { what = "chia", gia = Loot.MARKET.chia, left = Loot.MARKET_LEFT.chia })
		while #out < 4 do
			local fx, val = rollFx(rand, day >= 2 and 4 or 3)
			if not used[fx] then
				used[fx] = true
				table.insert(out, { what = "bua", fx = fx, val = val, gia = Loot.MARKET.bua, left = Loot.MARKET_LEFT.bua })
			end
		end
		item(alone and "hoisinh" or "bui", 1)
	else
		table.insert(out, { what = "da", gia = Loot.MARKET.da, left = Loot.MARKET_LEFT.da })
		local w = Loot.rollWeapon(rand, day)
		table.insert(out, { what = "vukhi", item = w, gia = Loot.MARKET.vukhi[w.tier], left = 1 })
		item("theluc", 1)
		item(Dung.jar(rand), 1) -- quầy thường luôn có một lọ mỡ
	end
	local pool = { "bom", "dao", "mo", "bui", "suong", "keo", "dau" }
	local rieng = Loot.RIENG[Loot.MAP]
	if rieng and not hiem then
		item(rieng.do_, 1) -- quầy thường của map có đồ riêng thì luôn bán một lọ
	end
	while #out < 6 do
		local id = pool[math.min(#pool, math.floor(rand() * #pool) + 1)]
		id = id == "mo" and Dung.jar(rand) or id
		if not used[id] then
			item(id, id == "dao" and 3 or 1)
		end
	end
	return out
end

-- mua 1 món ở lái buôn ngoài map: chỉ xét giá, số còn lại và chỗ trong túi, rồi trừ tiền. Bên gọi trao món.
-- keys: chìa cả đội đang có. seen: món người đó đang thấy (Loot.goods). Trả về món, hoặc nil + lý do
function Loot.goods(g): string
	return table.concat({ g.what, g.id or g.fx or g.item and Loot.mark(g.item) or "", tostring(g.gia) }, "/")
end
function Loot.buyGoods(s, list, index: any, seen: any, keys: number): (any, string?)
	local g = type(index) == "number" and list and list[index] or nil
	if not g or Loot.goods(g) ~= seen then
		return nil, "la"
	elseif g.left <= 0 then
		return nil, "het"
	elseif g.what == "da" and s.stones >= Loot.MAX_STONES or g.what == "chia" and keys >= Loot.MAX_KEYS then
		return nil, "max"
	elseif g.what == "vukhi" and #s.weapons >= Loot.SLOTS then
		return nil, "tui"
	elseif g.what == "do" then
		local have = Dung.count(s, g.id)
		if have == 0 and #s.dung >= Dung.SLOTS then
			return nil, "tui"
		elseif have + g.n > Dung.KINDS[g.id].max then
			return nil, "max"
		end
	end
	if s.souls < g.gia then
		return nil, "thieu"
	end
	s.souls -= g.gia
	g.left -= 1
	return g, nil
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
