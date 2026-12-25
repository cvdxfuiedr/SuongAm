-- Cân 4 nhân vật bằng luật thật (CombatLogic + NhanVatLogic): sát thương mỗi giây, phá thế, sức chịu đòn trong 4 cảnh.
-- Người chơi giả: chọn cách đánh lợi nhất của nhân vật đó, dùng kỹ năng ngay khi hồi, chiêu cuối ngay khi đầy, chừa thể lực để né.
local C = require("../src/shared/CombatConfig")
local L = require("../src/shared/CombatLogic")
local H = require("../src/shared/NhanVat")
local HL = require("../src/shared/NhanVatLogic")
local K = require("../src/shared/LootLogic")
L.HEROES, L.WEAPONS = H.TABLE, require("../src/shared/Weapons")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
local DT, SECS = 1 / 60, 120
local PLANS = {
	{ "nhẹ x3 + nặng", { "light", "light", "light", "heavy" } }, { "toàn nhẹ", { "light" } }, { "toàn nặng", { "heavy" } },
	{ "bắn xa", { "shot" }, far = true },
}

-- o = { foes = số địch, boss, every = mấy giây ăn 1 đòn (nil = đứng hở), hurt = sát thương đòn, skill = tỉ lệ né đúng, move = địch dời chỗ mỗi mấy giây }
-- team = { { id, plan, useSkill } }. Trả về từng người: dmg, poise mỗi giây, máu mất, giờ gục (không uống bình, không ai cứu)
local function fight(team, o, seed)
	local s = seed or 1
	local function rand() s = (s * 1103515245 + 12345) % 2147483648; return s / 2147483648 end
	local w, foes, men = HL.new(), {}, {}
	for i = 1, o.foes do
		local a = i / o.foes * 2 * math.pi
		local e = { y = 0, radius = o.boss and 3.5 or 1.5, boss = o.boss, x = o.boss and 0 or math.sin(a) * 3, z = o.boss and 0 or math.cos(a) * 3 }
		e.ref = e
		foes[i] = e
	end
	for i, t in team do
		local mods = K.mods(K.new(t.id))
		men[i] = { key = i, t = t, f = L.new(0, mods), dmg = mods.dmg, y = 0, side = (i - 1) / #team * 2 * math.pi, out = 0, poise = 0, lost = 0, n = 0, ready = 0, deadAt = nil }
	end
	local cx, cz, blow = 0, 0, o.every and o.every or math.huge
	local nextMove = o.move or math.huge
	local function land(m, hits, now)
		local fed = false
		for _, h in hits do
			local who = men[h.by]
			who.out += h.damage
			who.poise += h.poise
			if h.kind == "skill" and not fed then fed = true; L.charge(who.f, "skill") end
		end
	end
	local now = 0
	while now < SECS do
		now += DT
		if now >= nextMove then
			nextMove += o.move
			local a = rand() * 6.28
			local dx, dz = math.sin(a) * 11, math.cos(a) * 11
			cx += dx; cz += dz
			for _, e in foes do e.x += dx; e.z += dz end
			for _, m in men do if not m.t.plan.far then m.ready = math.max(m.ready, now + 0.35) end end -- chạy theo
		end
		local ring = nil -- có Vòng Khiên thì cả đội áp sát dồn về đứng trong vòng
		for _, z in w.zones do ring = ring or z.type == "khien" and men[z.owner] end
		for i, m in men do
			local far = m.t.plan.far
			local stand = far and 28 or o.boss and 7.5 or 6.5
			local side = ring and not far and ring.side + (i - ring.key) * 0.5 or m.side
			m.x, m.z = cx + math.sin(side) * stand, cz + math.cos(side) * stand
			m.yaw = math.atan2(m.x - cx, m.z - cz)
		end
		land(nil, (HL.step(w, now, foes, men)), now)
		local hitNow = now >= blow
		for i, m in men do
			local f, far = m.f, m.t.plan.far
			if f.dead then continue end
			-- đòn tới: đứng xa thì chỉ một nửa số đòn với tới
			m.due = m.due or blow
			if hitNow then
				if m.due <= now then
					local before = f.hp
					local r = L.takeHit(f, o.hurt, now, false)
					m.lost += before - f.hp
					if r == "dead" then
						m.deadAt = now
						if o.stay then f.dead, f.hp = false, f.hpMax end
					end
				end
				m.rolled = nil
				m.due = blow + o.every * (far and 2 or 1)
				if far and m.due <= blow then m.due = blow + o.every end
			end
			if o.every and m.due - now < 0.2 and m.due <= blow + 0.01 and not m.rolled then
				m.rolled = true
				if rand() < o.skill and L.start(f, "dodge", now) then
					if not far then m.ready = now + C.DODGE.free + 0.25 end -- lộn ra rồi bước vào lại
				end
			end
			local a = f.act
			if a and a.move.damage and not a.done and now >= a.hitAt then
				a.done = true
				if a.kind == "shot" then
					local shot = HL.shoot(m, f, foes, function() return true end)
					local k = shot.pierce and H.LIST.ThoSan.Ban.pierce or 1
					for _ in shot.hits do m.out += math.floor(a.damage * k + 0.5); m.poise += a.poise * k end
					if #shot.hits > 0 then L.charge(f, "shot") end
				else
					local kit = L.kit(f)
					local got = HL.ahead(foes, m, kit.range[a.kind] - (o.boss and 3.5 or 0), kit.dot[a.kind])
					local k = #got > 0 and L.power(f, now) or 1
					for j = 1, math.min(#got, o.boss and 1 or kit.targets[a.kind]) do
						m.out += math.floor(a.damage * k + 0.5)
						m.poise += a.poise
					end
					if #got > 0 then L.charge(f, a.kind) end
				end
			elseif a and (a.kind == "skill" or a.kind == "ult") and not a.done and now >= a.hitAt then
				a.done = true
				land(m, (HL.cast(w, m.t.id, a.kind, m, foes, men, now)), now)
			end
			L.settle(f, now)
			if now >= m.ready and now >= f.stunUntil and (not f.act or now >= f.act.freeAt) then
				local kind = m.t.plan[2][m.n % #m.t.plan[2] + 1]
				if f.ult >= 100 and (m.t.id ~= "ThoKhacAn" or #HL.seals(w, m.key) >= 2) then
					kind = "ult"
				elseif m.t.useSkill and now >= f.skillAt then
					kind = "skill"
				end
				local mv = L.moveOf(f, kind, now)
				local soon = o.every and m.due <= blow + 0.01 and now + mv.cancel > m.due - 0.2
				if not soon and (kind == "ult" or kind == "skill" or f.stamina >= mv.cost + L.dodgeCost(f)) then
					local act = L.start(f, kind, now)
					if act and act.move.damage and kind ~= "skill" and kind ~= "ult" then m.n += 1 end
				end
			end
		end
		if hitNow then blow += o.every end
	end
	return men
end

-- cách đánh lợi nhất của một nhân vật trong một cảnh
local function best(id, o, far)
	local top
	for _, plan in PLANS do
		if (plan.far == true) == (far == true) then
			for _, use in { true, false } do
				local out, poise, lost, dead = 0, 0, 0, 0
				local runs = 6
				for seed = 1, runs do
					local m = fight({ { id = id, plan = plan, useSkill = use } }, o, seed * 7919)[1]
					out += m.out / SECS / runs; poise += m.poise / SECS / runs; lost += m.lost / m.f.hpMax / SECS / runs
				end
				if not top or out > top.dps then top = { dps = out, poise = poise, lost = lost, plan = plan, use = use, id = id } end
			end
		end
	end
	return top
end

local OPEN = { foes = 1, boss = true }
local REAL = { foes = 1, boss = true, every = 2.6, hurt = 45, skill = 0.75, move = 7, stay = true }
local CROWD = { foes = 5, every = 1.6, hurt = 20, skill = 0.5, stay = true }
local WHO = { { "TienPhong" }, { "ThoSan", true }, { "ThoKhacAn" }, { "KichSi" } }
local got = {}
for _, sc in { { "boss đứng hở", OPEN }, { "boss đánh trả", REAL }, { "đám 5 con", CROWD } } do
	local row, hi, lo = {}, 0, math.huge
	for _, who in WHO do
		local b = best(who[1], sc[2], who[2])
		row[who[1]] = b
		hi, lo = math.max(hi, b.dps), math.min(lo, b.dps)
	end
	got[sc[1]] = row
	print("\n  " .. sc[1])
	for _, who in WHO do
		local b = row[who[1]]
		print(("  %-10s %5.1f sát thương/giây (%+3.0f%% so với thấp nhất) | phá thế %4.1f/giây | mất %4.1f%% máu mỗi 10 giây | %s%s"):format(who[1], b.dps, (b.dps / lo - 1) * 100, b.poise, b.lost * 1000, b.plan[1], b.use and " + kỹ năng" or ""))
	end
	row.spread = hi / lo
end
do
	local b = best("ThoSan", REAL)
	print(("  Thợ Săn đánh gươm áp sát, boss đánh trả: %.1f sát thương/giây"):format(b.dps))
	got.sword = b
end

-- đội 3: hai người thường (không nhân vật nào hỗ trợ họ) + nhân vật đang xét, đo cả đội
print("\n  đội 3 người (Kịch Sĩ + Kịch Sĩ + người đang xét), boss đánh trả")
local teams = {}
for _, who in WHO do
	local b = got["boss đánh trả"][who[1]]
	local mate = got["boss đánh trả"].KichSi
	local out, lost, runs = 0, 0, 6
	for seed = 1, runs do
		for i, m in fight({ { id = who[1], plan = b.plan, useSkill = true }, { id = "KichSi", plan = mate.plan, useSkill = mate.use }, { id = "KichSi", plan = mate.plan, useSkill = mate.use } }, REAL, seed * 104729) do
			out += m.out / SECS / runs
			if i > 1 then lost += m.lost / m.f.hpMax / SECS / runs / 2 end
		end
	end
	teams[who[1]] = { dps = out, lost = lost }
	print(("  thêm %-10s cả đội %5.1f sát thương/giây | hai bạn mất %4.1f%% máu mỗi 10 giây"):format(who[1], out, lost * 1000))
end

print("")
local A, B = got["boss đứng hở"], got["boss đánh trả"]
check("boss đánh trả: người mạnh nhất hơn người yếu nhất không quá 25%", B.spread <= 1.25, ("%.0f%%"):format((B.spread - 1) * 100))
do -- boss đứng hở: hai người không có đánh đổi phải ngang nhau. Bắn xa và chịu đòn thì được thấp hơn, nhưng không lép hẳn
	local a, b = A.KichSi.dps, A.ThoKhacAn.dps
	check("boss đứng hở: Kịch Sĩ và Thợ Khắc Ấn chênh không quá 25%", math.max(a, b) / math.min(a, b) <= 1.25, ("%.0f%%"):format((math.max(a, b) / math.min(a, b) - 1) * 100))
	check("boss đứng hở: Thợ Săn, Tiên Phong thấp hơn nhưng còn trên 60% người đầu", math.max(A.ThoSan.dps, A.TienPhong.dps) < math.max(a, b) and math.min(A.ThoSan.dps, A.TienPhong.dps) >= 0.6 * math.max(a, b))
end
check("Thợ Săn bắn xa thua cả hai người áp sát đánh chính", B.ThoSan.dps < B.KichSi.dps and B.ThoSan.dps < B.ThoKhacAn.dps)
check("Tiên Phong chịu đòn nên thua hai người đó", B.TienPhong.dps < B.KichSi.dps and B.TienPhong.dps < B.ThoKhacAn.dps)
check("bắn xa mất ít máu hơn áp sát", B.ThoSan.lost < B.KichSi.lost and B.ThoSan.lost < B.TienPhong.lost)
check("Tiên Phong trâu nhất trong nhóm áp sát", B.TienPhong.lost < B.KichSi.lost and B.TienPhong.lost < B.ThoKhacAn.lost)
check("Tiên Phong có Vòng Khiên thì đồng đội mất ít máu nhất", teams.TienPhong.lost < teams.ThoSan.lost and teams.TienPhong.lost < teams.KichSi.lost and teams.TienPhong.lost < teams.ThoKhacAn.lost)
local hi, lo = 0, math.huge
for _, t in teams do hi, lo = math.max(hi, t.dps), math.min(lo, t.dps) end
check("đội 3: thêm ai cũng không hơn kém nhau quá 15%", hi / lo <= 1.15, ("%.0f%%"):format((hi / lo - 1) * 100))
check("đám quái: chênh không quá 45%", got["đám 5 con"].spread <= 1.45, ("%.0f%%"):format((got["đám 5 con"].spread - 1) * 100))
check("Tiên Phong giữa đám đông chịu tốt nhất nhóm áp sát", got["đám 5 con"].TienPhong.lost < got["đám 5 con"].KichSi.lost and got["đám 5 con"].TienPhong.lost < got["đám 5 con"].ThoKhacAn.lost)

print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
