-- Mô phỏng một đội đi vòng vòng trên bố cục thật của map lớn, KHÔNG vào lâu đài. Dùng chung cho nhip.spec và tran.spec.
-- Đường đi lấy BoCucLogic.plan, đồ và Đốm Sáng lấy luật thật. Tốc độ dọn đo từ sim-quai, sim-canh (tay chơi thường, né được một nửa số đòn).
local B = require("../../src/shared/BoCucLogic")
local BM = require("../../src/shared/BossMapLogic")
local M = require("../../src/shared/MobConfig")
local ML = require("../../src/shared/MobLogic")
local K = require("../../src/shared/LootLogic")
local C = require("../../src/shared/CombatConfig")
local R = require("../../src/shared/RunConfig")
local SK = require("../../src/shared/SuKienLogic")
local S = {}

-- máu quái dọn được mỗi giây khi sát thương x1. Đám đông thì mất công chạy theo từng con
local DAM, BOSS = { 16, 27, 37 }, { 31, 54, 80 }
local RUN = 27 -- stud / giây trung bình khi đi đường (chạy thường 28, có lúc bứt, có lúc vòng tránh)
local DAY = 15 * 60
-- đồ trong mỗi loại địa điểm, ước theo bảng của hợp đồng: rương { kiểu }, thùng, boss nhỏ, giây lục lọi
local CO = {
	Trai = { ruong = { "go" }, thung = 1, tim = 5 }, TraiChinh = { ruong = { "quy" }, thung = 3, gia = true, tim = 14 }, NhaNguyen = { ruong = {}, thung = 4, tim = 9 },
	NhaThoLon = { ruong = { "quy" }, thung = 4, nho = true, tim = 14 }, PhaoDai = { ruong = { "quy", "quy" }, thung = 5, nho = true, tim = 34 },
	PheTich = { ruong = { "kho", "quy" }, thung = 5, nho = true, tim = 24 }, HamMo = { ruong = { "go" }, thung = 5, nho = true, tim = 26, quang = 7 }, Thap = { ruong = {}, thung = 0, tim = 32 },
	Choi = { ruong = { "go" }, thung = 1, tim = 7 }, BossMap = { ruong = {}, thung = 0, tim = 3 },
}

local function best(s)
	for i, w in s.weapons do if K.canHold(s, w) and K.tierNow(w, s.level) > K.tierNow(s.weapons[s.equip], s.level) then K.equip(s, i) end end
end
local function take(s, o)
	if o.kind == "bua" then table.insert(s.charms, o) return end
	if K.add(s, o.item) then return end
	local low
	for i, w in s.weapons do if i ~= s.equip and (not low or w.tier < s.weapons[low].tier) then low = i end end
	if s.weapons[low].tier < o.item.tier then K.replace(s, low, o.item) end
end

-- trả về { [ngày] = { level, visits, tier, souls = Đốm Sáng kiếm được, mods } } lúc vào đêm 1, đêm 2, và [3] = lúc rời trại nghỉ. cham: số giây đứng ngó mỗi chỗ.
-- ngan: bảng TranNganLogic = đi trận ngắn, chỉ có [1]. Bỏ trống thì y như trận đủ.
-- mo: false = không vào hầm mỏ nào, true = cả trận ghé đúng 1 hầm mỏ (ngày 1), không ghi = gặp thì vào, thường là vét cả 2-3 hầm. Đá mài KHÔNG tính viên mua ở lái buôn và đá trong lâu đài
function S.match(seed: number, team: number, cham: number?, mo: boolean?, ngan: any?)
	local DAY, dom, ruong = ngan and ngan.NIGHT or DAY, ngan and ngan.DOM or 1, ngan and ngan.RUONG or 0
	local plan, rand = B.plan(seed), K.rng("nhip", seed, team)
	local s, out = K.new(), {}
	local mines = 0 -- số hầm mỏ đã vào cả trận
	local done, x, z = {}, plan.xuatPhat.x, plan.xuatPhat.z
	for day = 1, ngan and 1 or 2 do
		local now, visits = 0, 0
		local earned, da, caps = 0, 0, 0 -- da: đá mài nhặt được
		local function gain(n) n = math.floor(n * K.mods(s).souls * dom + 0.5); s.souls += n; earned += n end
		local function clear(kind, elite, bac, rate) -- hạ 1 con: tốn giờ, được Đốm Sáng
			local w = ML.world(team, 1, day)
			local m = ML.add(w, kind, elite, bac, 0, 0, 0, 0, 1)
			now += m.maxHp / (rate[team] * K.mods(s).dmg)
		end
		local e = SK.pick(seed)
		if e and e.day == day and K.rng("su kien", seed, team)() < 0.5 then da += 1 end -- sự kiện của trận: nửa số đội theo tới cùng, được 1 viên
		while now < DAY - 45 do
			-- đi tới chỗ gần nhất chưa dọn. Càng về cuối ngày càng phải ở gần giữa vòng sáng, coi như chỉ chọn trong tầm 700
			local pick, far = nil, math.huge
			for _, o in plan.o do
				if CO[o.loai] and not done[o.id] and (o.ngay or 1) <= day and not (o.loai == "HamMo" and (mo == false or mo and mines > 0)) then
					local d = math.sqrt((o.x - x) ^ 2 + (o.z - z) ^ 2) * (0.7 + rand() * 0.9)
					if mo and day == 1 and visits == 3 and o.loai == "HamMo" then d -= 1e5 end -- chỗ thứ tư: hầm mỏ gần nhất
					if d < far then pick, far = o, d end
				end
			end
			if not pick then break end
			done[pick.id] = true
			visits += 1
			now += math.sqrt((pick.x - x) ^ 2 + (pick.z - z) ^ 2) / RUN + CO[pick.loai].tim / (team == 1 and 1 or 1.3) + (cham or 10)
			x, z = pick.x, pick.z
			local c, bac = CO[pick.loai], BM.tier(pick.quan and pick.quan.Bac or 1, day)
			if pick.quan then
				local q = pick.quan
				for _, t in BM.troops({ linh = q.Linh, cho = q.Cho, xa = q.Xa, captain = q.TinhNhue }) do
					clear(t[1], t[2], bac, DAM)
					gain(K.mobSouls(t[1], t[2], bac))
					if t[2] then
						caps += 1
						if K.eliteStone(R.daySeed(seed, day), caps, 1) then da += 1 end
						take(s, K.reward(seed, visits, 1, bac)[math.floor(rand() * 3) + 1])
					end
				end
			end
			if c.nho then
				local kind = BM.small(seed, pick.id, pick.loai, nil)
				clear(kind, false, bac, BOSS)
				gain(K.bossSouls("nho", bac))
				if pick.loai == "HamMo" then mines += 1; if K.mineStone(seed, mines, 1) then da += 1 end end
				take(s, K.prize(seed, "nho", pick.id, 1, bac)[math.floor(rand() * 3) + 1])
			elseif pick.loai == "BossMap" then
				clear(BM.NGOAI[math.floor(rand() * 4) + 1], false, bac, BOSS)
				gain(K.bossSouls("ngoai", bac))
				take(s, K.prize(seed, "bossMap", pick.id, 1, bac)[math.floor(rand() * 3) + 1])
			elseif pick.loai == "NhaNguyen" and s.prayed + C.FLASKS < K.MAX_FLASKS then
				s.prayed += 1
			elseif pick.loai == "Thap" then
				take(s, K.prize(seed, "thap", pick.id, 1, bac)[math.floor(rand() * 3) + 1])
			end
			for i, kieu in c.ruong do
				local bac = math.min(3, bac + ruong)
				local w, n = K.chest(seed, pick.id .. i, 1, bac, kieu)
				gain(n); take(s, { kind = "vukhi", item = w })
				if K.chestStone(seed, pick.id .. i, 1, bac, kieu) then da += 1 end
			end
			for i = 1, c.quang or 0 do
				local n, _, _, vien = K.smash(seed, pick.id .. "q" .. i, 1, "quang", team == 1)
				gain(n); da += vien
			end
			if c.gia then take(s, K.rack(seed, pick.id, 1, bac)[math.floor(rand() * 2) + 1]) end
			for i = 1, c.thung do gain((K.smash(seed, pick.id .. "t" .. i, 1, "thung", team == 1))) end
			-- chết: tụt 1 cấp, mất công quay lại nhặt túi. Người một mình hay chết hơn
			if rand() < (team == 1 and 0.05 or 0.02) and s.level > 1 then s.level -= 1; now += 25 end
			while K.levelUp(s) do now += 1.5 end
			best(s)
		end
		out[day] = { level = s.level, visits = visits, tier = K.tierNow(s.weapons[s.equip], s.level), da = da, souls = earned, mods = K.mods(s) }
		if ngan then
			return out
		end
		gain(K.NIGHT_SOULS[day])
		take(s, K.nightReward(seed, day, 1)[1])
		best(s)
	end
	-- trại nghỉ: mài, mua bùa, lên cấp
	local shop = K.shop(seed, 1)
	while K.levelUp(s) do end
	best(s)
	K.buy(s, shop, "mai"); K.buy(s, shop, "bua", 1)
	out[3] = { level = s.level, visits = 0, tier = K.tierNow(s.weapons[s.equip], s.level), souls = 0, mods = K.mods(s) }
	return out
end

return S

