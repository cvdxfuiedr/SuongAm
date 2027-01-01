-- Mô phỏng một đội đi vòng vòng trên bố cục thật của Map 1, KHÔNG đánh sân duyệt binh và tháp (quân của thành, kỵ sĩ, vua). Dùng chung cho nhip.spec và tran.spec.
-- Đường đi lấy BoCucLogic.plan, đồ và Đốm Sáng lấy luật thật. Tốc độ dọn đo từ sim-quai, sim-canh (tay chơi thường, né được một nửa số đòn).
local B = require("../../src/shared/BoCucLogic")
local D = require("../../src/shared/Map1Data")
local BM = require("../../src/shared/BossMapLogic")
local M = require("../../src/shared/MobConfig")
local ML = require("../../src/shared/MobLogic")
local K = require("../../src/shared/LootLogic")
local C = require("../../src/shared/CombatConfig")
local R = require("../../src/shared/RunConfig")
local SK = require("../../src/shared/SuKienLogic")
local TL = require("../../src/shared/TraiLon")
local S = {}

-- máu quái dọn được mỗi giây khi sát thương x1. Đám đông thì mất công chạy theo từng con
local DAM, BOSS = { 16, 27, 37 }, { 31, 54, 80 }
local RUN = 27 -- stud / giây trung bình khi đi đường (chạy thường 28, có lúc bứt, có lúc vòng tránh)
local VONG = 1.1 -- đường thật dài hơn đường chim bay (đo trong Studio: trung bình 1,07-1,11)
local DAY = 15 * 60
-- giây lục lọi ở mỗi loại địa điểm, chưa kể mở rương. Lái buôn, lò rèn, trụ chuông: ghé khi tiện đường, không tính
local CO = { Trai = 5, BossNho = 6, NhaNguyen = 8, BossMap = 3 }
local MO_RUONG = 4 -- giây, cả ngó quanh
local XA_RUONG = 130 -- rương cách địa điểm chừng này thì đi dọn chỗ đó là thấy
-- rương nào thuộc địa điểm nào: chỗ gần nhất
local chests = {}
do
	local plan = B.plan(1)
	for _, c in D.DIEM.Ruong do
		local at, far = nil, XA_RUONG
		for _, o in plan.o do
			if CO[o.loai] and o.loai ~= "BossMap" and math.abs(o.y - c.cao) < 30 then
				local d = math.sqrt((o.x - c.x) ^ 2 + (o.z - c.z) ^ 2)
				if d < far then at, far = o.id, d end
			end
		end
		if at then
			chests[at] = chests[at] or {}
			table.insert(chests[at], c)
		end
	end
end
S.chests = chests
local function castle(o): boolean -- sân duyệt binh, tháp. Trại bậc 1 trong phố thành (T19-21) thì cấp 5 dọn một mình được trên 84% nên vẫn ghé
	return o.quan ~= nil and o.quan.Doi == true and o.quan.Bac >= 2 or o.khu == "noc" or o.khu == "san"
end

local function best(s)
	for i, w in s.weapons do if K.canHold(s, w) and K.tierNow(w, s.level) > K.tierNow(s.weapons[s.equip], s.level) then K.equip(s, i) end end
end
local function take(s, o)
	if o.kind == "bua" then table.insert(s.charms, o) return end
	if o.kind == "luat" then return end -- bùa có luật không cộng chỉ số, mô phỏng bỏ qua
	if K.add(s, o.item) then return end
	local low
	for i, w in s.weapons do if i ~= s.equip and (not low or w.tier < s.weapons[low].tier) then low = i end end
	if s.weapons[low].tier < o.item.tier then K.replace(s, low, o.item) end
end

-- trả về { [ngày] = { level, visits, tier, souls = Đốm Sáng kiếm được, mods } } lúc vào đêm 1, đêm 2, và [3] = lúc rời trại nghỉ. cham: số giây đứng ngó mỗi chỗ.
-- ngan: bảng TranNganLogic = đi trận ngắn, chỉ có [1]. Bỏ trống thì y như trận đủ.
-- mo: false = không xuống mỏ đá, true = ngày 1 xuống mỏ, không ghi = tiện đường thì xuống. Đá mài KHÔNG tính viên mua ở lái buôn và đá trong tháp
function S.match(seed: number, team: number, cham: number?, mo: boolean?, ngan: any?)
	local DAY, dom, ruong = ngan and ngan.NIGHT or DAY, ngan and ngan.DOM or 1, ngan and ngan.RUONG or 0
	local plan, rand = B.plan(seed), K.rng("nhip", seed, team)
	local s, out = K.new(), {}
	local mines = 0 -- số lần hạ boss ở mỏ đá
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
				if CO[o.loai] and not done[o.id] and not castle(o) and (o.ngay or 1) <= day and not (o.khu == "mo" and mo == false) then
					local d = math.sqrt((o.x - x) ^ 2 + (o.z - z) ^ 2) * (0.7 + rand() * 0.9)
					if mo and day == 1 and visits == 3 and o.khu == "mo" then d -= 1e5 end -- chỗ thứ tư: mỏ đá
					if d < far then pick, far = o, d end
				end
			end
			if not pick then break end
			done[pick.id] = true
			visits += 1
			local boxes = chests[pick.id] or {}
			now += math.sqrt((pick.x - x) ^ 2 + (pick.z - z) ^ 2) * VONG / RUN + (CO[pick.loai] + #boxes * MO_RUONG) / (team == 1 and 1 or 1.3) + (cham or 10)
			x, z = pick.x, pick.z
			local bac = BM.tier(pick.quan and pick.quan.Bac or pick.loai == "BossNho" and BM.BAC_NHO or 1, day)
			if pick.quan then
				local q = pick.quan
				local c = S.CU and { linh = q.Linh or 0, cho = q.Cho or 0, xa = q.Xa or 0, qua = q.Qua or 0, captain = q.TinhNhue } or TL.sua(1, pick.i, { linh = q.Linh or 0, cho = q.Cho or 0, xa = q.Xa or 0, qua = q.Qua or 0, captain = q.TinhNhue })
				local quan = q.Doi and BM.army(seed) or nil
				local list = BM.troops(c, quan)
				for _, t in S.CU and {} or BM.them(c, quan, team) do table.insert(list, t) end
				if c.lon then take(s, K.reward(seed, visits + 500, 1, math.min(3, bac + 1))[math.floor(rand() * 3) + 1]) end
				for _, t in list do
					clear(t[1], t[2], bac, DAM)
					gain(K.mobSouls(t[1], t[2], bac) * (S.CU and 1 or TL.DOM[team]))
					if t[2] then
						caps += 1
						if K.eliteStone(R.daySeed(seed, day), caps, 1) then da += 1 end
						take(s, K.reward(seed, visits, 1, bac)[math.floor(rand() * 3) + 1])
					end
				end
			end
			if pick.loai == "BossNho" then
				local kind = BM.small(seed, pick.i, pick.khu, D.DIEM.BossNho[pick.i].Con)
				clear(kind, false, bac, BOSS)
				gain(K.bossSouls("nho", bac))
				if pick.khu == "mo" then mines += 1; if K.mineStone(seed, mines, 1) then da += 1 end end
				take(s, K.prize(seed, "nho", pick.id, 1, bac)[math.floor(rand() * 3) + 1])
			elseif pick.loai == "BossMap" then
				clear(BM.NGOAI[math.floor(rand() * 4) + 1], false, bac, BOSS)
				gain(K.bossSouls("ngoai", bac))
				take(s, K.prize(seed, "bossMap", pick.id, 1, bac)[math.floor(rand() * 3) + 1])
			elseif pick.loai == "NhaNguyen" and s.prayed + C.FLASKS < K.MAX_FLASKS then
				s.prayed += 1
			end
			for _, box in boxes do
				local name, b = "Ruong" .. box.i, math.min(3, BM.tier(box.Bac, day) + ruong)
				local w, n = K.chest(seed, name, 1, b, box.Kieu)
				gain(n); take(s, { kind = "vukhi", item = w })
				if K.chestStone(seed, name, 1, b, box.Kieu) then da += 1 end
			end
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

