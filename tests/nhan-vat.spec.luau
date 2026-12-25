-- Luật 4 nhân vật (NhanVatLogic + phần nhân vật trong CombatLogic): nội tại, kỹ năng, chiêu cuối, nạp điểm. Cân số thì ở nhan-vat-can.spec.
local C = require("../src/shared/CombatConfig")
local L = require("../src/shared/CombatLogic")
local H = require("../src/shared/NhanVat")
local HL = require("../src/shared/NhanVatLogic")
local K = require("../src/shared/LootLogic")
local BL = require("../src/shared/BossLogic")
local M = require("../src/shared/MobConfig")
local ML = require("../src/shared/MobLogic")
local A = require("../src/shared/ArtNames")
local P = require("../src/shared/Poses")
local Lang = require("../src/shared/Lang")
local Quai = require("./lib/sim-quai")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
local function near(a, b, e) return math.abs(a - b) < (e or 1e-6) end

-- ===== không có nhân vật: y như bước 4 =====
do
	local f = L.new(0)
	f.ult = 100
	check("chưa nạp bảng nhân vật thì không có kỹ năng", select(2, L.start(f, "skill", 1)) == "unknown" and select(2, L.start(f, "ult", 1)) == "unknown" and select(2, L.start(f, "shot", 1)) == "unknown" and f.act == nil)
end
L.HEROES, L.WEAPONS = H.TABLE, require("../src/shared/Weapons")
do
	local f = L.new(0)
	check("người không có nhân vật: không kỹ năng, chiêu cuối, bắn", select(2, L.start(f, "skill", 1)) == "unknown" and select(2, L.start(f, "ult", 1)) == "unknown" and select(2, L.start(f, "shot", 1)) == "unknown")
	L.charge(f, "heavy", 50)
	check("... không nạp chiêu cuối", f.ult == 0)
	local a = L.start(f, "light", 1)
	check("... đòn nhẹ giữ nguyên số", a.damage == C.LIGHT[1].damage and near(a.hitAt, 1.16) and near(a.freeAt, 1.42) and f.stamina == 90 and L.power(f, 1) == 1)
	check("... né tốn đủ 20", near(L.dodgeCost(f), C.DODGE.cost))
	L.start(f, "dodge", 2)
	check("... né sát không cho đòn mạnh", (L.takeHit(f, 50, 2.1, false)) == "dodge" and L.power(f, 2.2) == 1)
	check("... trúng đòn thì bị ngắt, mất đủ máu", (L.takeHit(f, 50, 3, false)) == "hit" and f.hp == 250 and f.stunUntil > 3)
	local w, hits = HL.new(), nil
	local foe = { x = 0, y = 0, z = -4, radius = 1, ref = 1 }
	hits = HL.step(w, 5, { foe, foe, foe }, { { key = "A", f = f, x = 0, y = 0, z = 0 } })
	check("... đứng giữa đám đông vẫn không vững", #hits == 0 and not f.firm and not f.shield and not f.haste and f.regen == 1)
	local s = K.mods(K.new())
	check("... chỉ số và vũ khí đầu như cũ", s.hero == nil and s.hpMax == 300 and s.weapon == "ChuyDai" and s.speed == 1 and s.dodge == 1)
end

local function man(id, x, z, yaw)
	local mods = K.mods(K.new(id))
	return { key = id, f = L.new(0, mods), x = x or 0, y = 0, z = z or 0, yaw = yaw or 0, dmg = mods.dmg }
end
local function foe(x, z, o)
	local e = { x = x, y = 0, z = z, radius = 1.5 }
	for k, v in o or {} do e[k] = v end
	e.ref = e
	return e
end
local function sum(hits, who)
	local n = 0
	for _, h in hits do if not who or h.foe == who then n += h.damage end end
	return n
end
local function count(w, type)
	local n = 0
	for _, z in w.zones do n += z.type == type and 1 or 0 end
	return n
end

-- ===== bảng số =====
for _, id in H.ORDER do
	local h, m = H.LIST[id], K.mods(K.new(id))
	local ok = h.weapon ~= nil and L.WEAPONS[h.weapon] ~= nil and h.cd > 0
	for _, k in { "skill", "ult", "shot" } do
		local a = h[k]
		ok = ok and (a == nil and k == "shot" or a ~= nil and a.hit > 0 and a.hit <= a.cancel and a.cancel <= a.free)
	end
	check(id .. ": đủ số, mốc giờ đúng thứ tự", ok)
	check(id .. ": chỉ số ghép vào túi đồ", m.hero == id and m.hpMax == math.floor(300 * (h.mods.hpMax or 1) + 0.5) and near(m.speed, h.mods.speed or 1) and near(m.dodge, h.mods.dodge or 1) and m.weapon == h.weapon, m.hpMax)
	check(id .. ": có dáng kỹ năng và chiêu cuối", P.NGUOI["skill_" .. id] ~= nil and P.NGUOI["ult_" .. id] ~= nil)
	local chu = true
	for _, k in { "", "_VAI", "_NT", "_KN", "_KN_T", "_CC", "_CC_T" } do chu = chu and Lang.TEXT["NV_" .. id .. k] ~= nil end
	check(id .. ": đủ chữ", chu)
end
check("ArtNames khớp danh sách nhân vật", table.concat(A.NHAN_VAT, ",") == table.concat(H.ORDER, ","))
check("có dáng bắn cung", P.NGUOI.shot ~= nil)
check("tên lạ thì không có nhân vật", H.get("ConMeo") == nil and H.get(nil) == nil)

-- ===== giờ hồi, chiêu cuối =====
do
	local f = man("TienPhong").f
	check("mới vào: kỹ năng dùng được, chiêu cuối trống", f.skillAt == 0 and f.ult == 0)
	check("chưa đầy thì trả charge", select(2, L.start(f, "ult", 1)) == "charge")
	local a = L.start(f, "skill", 1)
	check("kỹ năng: không tốn thể lực, ghi giờ hồi", a ~= nil and f.stamina == 100 and near(f.skillAt, 1 + H.LIST.TienPhong.cd))
	check("đang hồi thì trả cool", select(2, L.start(f, "skill", 12.9)) == "cool")
	check("hết giờ hồi thì dùng lại được", L.start(f, "skill", 13) ~= nil)
	L.charge(f, "light")
	L.charge(f, "heavy")
	L.charge(f, "parry")
	L.charge(f, "rescue")
	check("nạp đúng điểm", near(f.ult, H.CHARGE.light + H.CHARGE.heavy + H.CHARGE.parry + H.CHARGE.rescue), f.ult)
	L.charge(f, "khong co")
	L.charge(f, "light", 99)
	check("nạp không quá 100, tên lạ thì thôi", f.ult == 100)
	local b = L.start(f, "ult", 20)
	check("đầy thì tung được, về 0", b ~= nil and f.ult == 0)
	check("đang tung thì không bị ngắt", (L.takeHit(f, 60, 20.2, false)) == "invuln" and f.act == b)
	check("tung xong thì lại trúng đòn", (L.takeHit(f, 60, b.hitAt + 0.01, false)) ~= "invuln")
	f.ult, f.skillAt = 42, 99
	local g = L.new(30, f.mods, f)
	check("dựng lại nhân vật: giữ điểm và giờ hồi", g.ult == 42 and g.skillAt == 99 and g.hp == g.hpMax)
	f.dead = true
	f.ult = 100
	check("đang gục thì không tung được", select(2, L.start(f, "ult", 40)) == "dead" and f.ult == 100)
	local q = man("ThoSan")
	q.f.ult = 100
	q.f.stamina, q.f.restUntil = 0, 1e9
	check("hết thể lực: không bắn được nhưng vẫn dùng được kỹ năng", select(2, L.start(q.f, "shot", 1)) == "tired" and L.start(q.f, "skill", 1) ~= nil)
	check("chỉ Thợ Săn bắn được", select(2, L.start(man("KichSi").f, "shot", 1)) == "unknown" and L.start(man("ThoSan").f, "shot", 1).damage == H.LIST.ThoSan.shot.damage)
end

-- ===== Tiên Phong =====
do
	local m, w = man("TienPhong"), HL.new()
	local crowd = { foe(0, -6), foe(5, 0) }
	HL.step(w, 1, { crowd[1] }, { m })
	check("một địch thì chưa vững", not m.f.firm)
	HL.step(w, 1, crowd, { m })
	check("2 địch ở gần thì vững", m.f.firm)
	L.start(m.f, "light", 1)
	local r, d = L.takeHit(m.f, 40, 1.05, false)
	check("vững: mất máu nhưng không ngắt đòn", r == "tough" and d == 40 and m.f.act ~= nil and m.f.stunUntil == 0 and m.f.hp == m.f.hpMax - 40)
	check("vừa trúng xong vẫn có lúc bất tử ngắn", (L.takeHit(m.f, 40, 1.2, false)) == "invuln")
	HL.step(w, 2, { foe(0, -30), foe(0, 40) }, { m })
	check("địch đi xa thì hết vững", not m.f.firm and (L.takeHit(m.f, 40, 2, false)) == "hit")
	local n = man("TienPhong").f
	local a = L.start(n, "heavy", 1)
	check("đang vung nặng thì vững dù không đông", (L.takeHit(n, 40, 1.1, false)) == "tough" and n.act == a)
	check("vung nặng xong thì thôi", (L.takeHit(n, 40, a.freeAt + 0.01, false)) == "hit")
	local e = man("KichSi").f
	L.start(e, "heavy", 1)
	check("người khác vung nặng vẫn bị ngắt", (L.takeHit(e, 40, 1.1, false)) == "hit")
	local k = man("TienPhong").f
	k.firm, k.hp = true, 30
	check("vững vẫn chết được", (L.takeHit(k, 40, 1, false)) == "dead" and k.dead)
	local g = man("TienPhong").f
	g.firm, g.stamina, g.restUntil = true, 0, 1e9
	L.guardDown(g, 1)
	check("vỡ thế đỡ thì vững cũng choáng", (L.takeHit(g, 90, 2, true)) == "guardbreak" and g.stunUntil > 2)

	-- Quật
	local q = man("TienPhong")
	local list = { foe(0, -4), foe(1, -5), foe(-1, -6), foe(0, -8), foe(0, 5), foe(0, -30) }
	local hits, ev = HL.cast(HL.new(), "TienPhong", "skill", q, list, { q }, 1)
	local got = {}
	for _, h in hits do got[h.foe] = true end
	check("Quật trúng tối đa 3 con gần nhất phía trước", #hits == 3 and got[list[1]] and got[list[2]] and got[list[3]], #hits)
	check("Quật làm choáng quái, trừ nhiều trụ", hits[1].stun == true and hits[1].poise == H.LIST.TienPhong.Quat.poise and hits[1].by == q.key and hits[1].kind == "skill")
	q.dmg = 2
	check("sát thương kỹ năng theo cấp và đồ", HL.cast(HL.new(), "TienPhong", "skill", q, list, { q }, 1)[1].damage == H.LIST.TienPhong.Quat.damage * 2)
	check("quay mặt đi thì Quật hụt", #HL.cast(HL.new(), "TienPhong", "skill", man("TienPhong", 0, 0, math.pi), { foe(0, -4) }, {}, 1) == 0)
	check("Quật với tới boss to", #HL.cast(HL.new(), "TienPhong", "skill", q, { foe(0, -15, { radius = 5.5 }) }, {}, 1) == 1)

	-- Vòng Khiên
	local s, mate, far = HL.new(), man("KichSi", 6, 0), man("ThoSan", 30, 0)
	q.dmg = 1
	hits, ev = HL.cast(s, "TienPhong", "ult", q, { foe(0, -8), foe(0, -30) }, { q, mate, far }, 10)
	check("Vòng Khiên hất địch trong vòng, kiểu ult nên không tự nạp", #hits == 1 and hits[1].kind == "ult" and ev[1].op == "dat" and ev[1].type == "khien")
	local _, _, told = HL.step(s, 10.1, {}, { q, mate, far })
	check("trong vòng được che, ngoài thì không", q.f.shield and mate.f.shield and not far.f.shield)
	check("chỉ báo người có cờ vừa đổi", #told == 3 and #select(3, HL.step(s, 10.2, {}, { q, mate, far })) == 0)
	local cut = H.LIST.TienPhong.Khien.cut
	local res, dealt = L.takeHit(mate.f, 100, 10.5, false)
	check("khiên giảm đòn cho đồng đội, không bị ngắt", res == "tough" and dealt == math.floor(100 * (1 - cut) + 0.5), dealt)
	res, dealt = L.takeHit(far.f, 100, 10.5, false)
	check("người đứng ngoài ăn đủ", res == "hit" and dealt == 100)
	local _, ev2 = HL.step(s, 10 + H.LIST.TienPhong.Khien.secs, {}, { q, mate, far })
	check("hết giờ thì khiên mất, hết che", ev2[1].op == "mat" and not mate.f.shield and #s.zones == 0)
end

-- ===== Thợ Săn =====
do
	local h = H.LIST.ThoSan
	local m = man("ThoSan")
	local b = h.Ban
	local list = { foe(0, -40), foe(20, 0), foe(0, 20) }
	check("tầm bắn: phía trước trong tầm thì thấy", HL.ahead(list, m, b.range, b.dot)[1] == list[1] and #HL.ahead(list, m, b.range, b.dot) == 1)
	check("xa quá tầm thì không", #HL.ahead({ foe(0, -b.range - 3) }, m, b.range, b.dot) == 0)
	check("nút Đánh thành bắn từ ngoài tầm gươm", b.near >= L.WEAPONS.GuomDai.range.light - 3.5 and b.far > b.near)

	-- chọn mục tiêu, mũi xuyên (cùng luật server dùng)
	local function shoot(f, foes, see)
		return HL.shoot(m, f, foes, see or function() return true end)
	end
	local f = m.f
	local a1, a2, side = foe(0, -30), foe(0.5, -38), foe(9, -30)
	local r
	for i = 1, 3 do
		r = shoot(f, { a2, a1, side })
		check("mũi " .. i .. " trúng 1 con gần nhất", #r.hits == 1 and r.hits[1] == a1 and not r.pierce and f.focus == i, f.focus)
	end
	r = shoot(f, { a2, a1, side })
	check("mũi thứ 4 xuyên cả hàng, không trúng con lệch", r.pierce and #r.hits == 2 and r.hits[2] == a2 and f.focus == 0, #r.hits)
	shoot(f, { a1 })
	shoot(f, {})
	check("bắn trượt thì mất chuỗi", f.focus == 0)
	shoot(f, { foe(0, -12) })
	check("trúng gần thì không tính vào chuỗi", f.focus == 0)
	r = shoot(f, { a1, a2 }, function(e) return e ~= a1 end)
	check("bị tường che thì bắn con khác", r.hits[1] == a2)

	-- dây bẫy
	local w = HL.new()
	HL.cast(w, "ThoSan", "skill", m, {}, { m }, 0)
	check("căng dây trước mặt", count(w, "day") == 1 and near(w.zones[1].z, -h.Day.ahead) and near(w.zones[1].x, 0))
	local e = foe(0, -14, { radius = 0.5 })
	local hits = HL.step(w, 0.1, { e }, {})
	check("chưa bước qua thì chưa vấp", #hits == 0)
	e.z = -h.Day.ahead + 2 -- nhảy cóc qua dây trong một nhịp
	hits = HL.step(w, 0.2, { e }, {})
	check("bước qua thì vấp: đau, choáng, chậm", #hits == 1 and hits[1].damage == h.Day.damage and hits[1].stun and hits[1].slow == h.Day.slow and hits[1].by == m.key and hits[1].kind == "skill")
	e.z = -14
	check("vừa vấp xong chưa vấp lại ngay", #HL.step(w, 0.4, { e }, {}) == 0)
	local lie = foe(3, -h.Day.ahead)
	check("đứng đè lên dây thì vấp", #HL.step(w, 0.5, { lie }, {}) == 1)
	local pass1 = foe(h.Day.half + 6, -14, { radius = 0.5 })
	HL.step(w, 0.6, { pass1 }, {})
	pass1.z = -4
	check("đi vòng ngoài đầu dây thì không sao", #HL.step(w, 0.7, { pass1 }, {}) == 0)
	local _, ev = HL.step(w, 0.8, { foe(1, -h.Day.ahead) }, {})
	_, ev = HL.step(w, 0.9, { foe(-1, -h.Day.ahead) }, {})
	check("hết " .. h.Day.hits .. " lượt thì dây đứt", #w.zones == 0 and ev[1].op == "mat")
	HL.cast(w, "ThoSan", "skill", m, {}, { m }, 1)
	local boss = foe(0, -h.Day.ahead, { boss = true, radius = 3.5 })
	HL.step(w, 1.1, { boss }, {})
	check("boss vấp tốn 2 lượt", w.zones[1].left == h.Day.hits - 2)
	_, ev = HL.cast(w, "ThoSan", "skill", m, {}, { m }, 2)
	check("căng dây mới thì dây cũ mất", count(w, "day") == 1 and ev[1].op == "mat" and ev[2].op == "dat")
	local m2 = man("ThoSan", 40, 0)
	m2.key = "ban"
	HL.cast(w, "ThoSan", "skill", m2, {}, { m, m2 }, 2)
	check("mỗi người một dây, không mất dây của bạn", count(w, "day") == 2)
	HL.step(w, 2 + h.Day.secs, {}, {})
	check("hết giờ thì dây mất", #w.zones == 0)

	-- mưa tên
	local mw, target = HL.new(), foe(0, -25)
	HL.cast(mw, "ThoSan", "ult", m, { target }, { m }, 0)
	check("mưa tên rơi vào chỗ địch", mw.zones[1].z == -25)
	local total, blows = 0, 0
	for i = 1, 400 do
		local hs = HL.step(mw, i / 60, { target, foe(0, 20) }, {})
		total += sum(hs)
		blows += #hs
		for _, x in hs do if x.kind ~= "tick" then blows = -999 end end
	end
	check("mưa tên trúng đều theo nhịp rồi hết", blows == math.floor(h.Mua.secs / h.Mua.tick + 0.5) - 1 and total == blows * h.Mua.damage and #mw.zones == 0, blows)
	HL.cast(mw, "ThoSan", "ult", m, {}, { m }, 0)
	local mate = man("TienPhong", 0, mw.zones[1].z)
	local _, _, told = HL.step(mw, 0.1, {}, { mate })
	check("đồng đội đứng trong mưa thì đánh nhanh hơn", mate.f.haste and told[1].haste == true)
	local a = L.start(mate.f, "light", 0.1)
	check("... cả lúc trúng lẫn lúc rảnh tay", near(a.hitAt - 0.1, 0.16 * h.Mua.haste) and near(a.freeAt - 0.1, 0.42 * h.Mua.haste))
	mate.f.act = nil
	local d = L.start(mate.f, "dodge", 1)
	check("... né thì vẫn như cũ", near(d.freeAt - 1, C.DODGE.free))
	mate.z = 60
	_, _, told = HL.step(mw, 0.2, {}, { mate })
	check("ra khỏi mưa: máy mình biết ngay, server nới một nhịp", told[1].haste == false and mate.f.haste)
	HL.step(mw, 0.7, {}, { mate })
	check("... rồi hết hẳn", not mate.f.haste)
end

-- ===== Thợ Khắc Ấn =====
do
	local h = H.LIST.ThoKhacAn
	local m, w = man("ThoKhacAn"), HL.new()
	local kinds = {}
	for i = 1, 4 do
		HL.cast(w, "ThoKhacAn", "skill", m, {}, { m }, i)
		kinds[i] = w.zones[#w.zones].kind
	end
	check("lần lượt lửa, gió, trói rồi quay lại", table.concat(kinds, ",") == "lua,gio,troi,lua", table.concat(kinds, ","))
	check("tối đa 3 ấn, ấn cũ nhất nhường chỗ", #w.zones == h.An.max and w.zones[1].kind == "gio" and w.zones[1].from == 2)
	HL.step(w, 4.1, {}, { m })
	check("mỗi ấn hồi thể lực nhanh hơn", near(m.f.regen, 1 + h.regen * 3 + h.An.gio.regen), m.f.regen)
	local bare = man("ThoKhacAn", 80, 0)
	bare.key = "xa"
	HL.step(w, 4.2, {}, { bare })
	check("ấn của người khác thì không", bare.f.regen == 1)
	local a, b = L.new(0, m.f.mods), L.new(0, m.f.mods)
	a.stamina, b.stamina, a.regen = 10, 10, m.f.regen
	L.settle(a, 1)
	L.settle(b, 1)
	check("hồi thật nhanh hơn", near((a.stamina - 10) / (b.stamina - 10), m.f.regen))

	local w2 = HL.new()
	local e = foe(0, -10)
	HL.cast(w2, "ThoKhacAn", "skill", man("ThoKhacAn"), { e }, {}, 0) -- lửa
	check("đặt ngay dưới chân địch trong tầm", w2.zones[1].z == -10 and w2.zones[1].kind == "lua")
	local hot = 0
	for i = 1, 120 do hot += sum((HL.step(w2, i / 60, { e }, {}))) end
	check("ấn lửa đốt theo nhịp", hot == h.An.lua.damage * 4, hot)
	m = man("ThoKhacAn")
	m.f.seal = 2
	HL.cast(w2, "ThoKhacAn", "skill", m, { e }, {}, 2)
	local slow
	for i = 121, 160 do for _, x in HL.step(w2, i / 60, { e }, {}) do slow = slow or x.slow end end
	check("ấn trói làm chậm", w2.zones[2].kind == "troi" and slow == h.An.troi.slow)

	-- kích ấn
	local w3, own, pal = HL.new(), man("ThoKhacAn"), man("TienPhong", 0, -9)
	for i = 1, 3 do HL.cast(w3, "ThoKhacAn", "skill", own, { e }, { own }, i) end
	pal.f.stamina = 10
	local hits, ev = HL.cast(w3, "ThoKhacAn", "ult", own, { e, foe(0, 40) }, { own, pal }, 20)
	local no = 0
	for _, x in ev do no += x.op == "no" and 1 or 0 end
	check("nổ cả 3 ấn", no == 3 and #hits == 3 and sum(hits, e) == h.An.lua.no + h.An.gio.no + h.An.troi.no, sum(hits, e))
	check("trúng chiêu cuối không tự nạp chiêu cuối", hits[1].kind == "ult")
	check("ấn trói nổ thì giữ chân lâu", (function() for _, x in hits do if x.slow == h.An.troi.hold then return true end end return false end)())
	check("ấn gió nổ thì đồng đội đứng gần hồi thể lực", pal.f.stamina == 10 + h.An.gio.stamina)
	check("ấn mọc lại, nằm thêm trọn thời gian", #w3.zones == 3 and w3.zones[1].till == 20 + h.An.secs and ev[1].id == w3.zones[1].id and ev[1].till == w3.zones[1].till)
	check("chưa đặt ấn thì kích ấn không ra gì", #HL.cast(HL.new(), "ThoKhacAn", "ult", own, { e }, { own }, 1) == 0)
end

-- ===== Kịch Sĩ =====
do
	local h = H.LIST.KichSi
	local f = man("KichSi").f
	check("bắt đầu đeo mặt đỏ: đánh mạnh hơn", f.mask == "do" and near(L.power(f, 0), h.mask["do"].dmg))
	local cost = L.dodgeCost(f)
	L.start(f, "skill", 1)
	check("đổi sang mặt trắng: né rẻ, đánh thường", f.mask == "trang" and near(L.dodgeCost(f), cost * h.mask.trang.dodge) and L.power(f, 1) == 1, L.dodgeCost(f))
	local s0 = f.stamina
	L.start(f, "dodge", 2)
	check("né trừ đúng giá rẻ", near(s0 - f.stamina, L.dodgeCost(f)))
	check("né sát thì đòn kế +40%, đúng một lần", (L.takeHit(f, 50, 2.2, false)) == "dodge" and near(L.power(f, 2.5), h.ambush.mult) and L.power(f, 2.6) == 1)
	L.start(f, "dodge", 3)
	L.takeHit(f, 50, 3.2, false)
	check("để lâu quá thì hết đòn mạnh", L.power(f, 3.2 + h.ambush.secs + 0.1) == 1)
	L.start(f, "dodge", 12)
	check("né hụt (không có đòn) thì không được gì", L.power(f, 12.5) == 1)
	L.start(f, "skill", 14)
	check("đổi lần nữa thì về mặt đỏ", f.mask == "do")
	L.start(f, "dodge", 15)
	L.takeHit(f, 50, 15.1, false)
	check("mặt đỏ và né sát nhân với nhau", near(L.power(f, 15.3), h.mask["do"].dmg * h.ambush.mult))

	-- Vở Cuối
	local m, w = man("KichSi"), HL.new()
	local e = foe(0, -10, { boss = true, radius = 3.5 })
	HL.cast(w, "KichSi", "ult", m, { e }, { m }, 0)
	local d = HL.decoys(w, 1)
	check("ba bóng múa quanh địch", #d == h.Bong.count and near(math.sqrt((d[1].x - 0) ^ 2 + (d[1].z + 10) ^ 2), h.Bong.ring))
	check("mỗi bóng là một mục tiêu riêng, không đổi giữa các nhịp", d[1].key ~= d[2].key and d[2].key ~= d[3].key and HL.decoys(w, 2)[2].key == d[2].key)
	local total = 0
	for i = 1, 359 do total += sum((HL.step(w, i / 60, { e }, {}))) end
	check("bóng chém địch theo nhịp", total == h.Bong.damage * math.floor(h.Bong.secs / h.Bong.tick - 0.01), total)
	check("hết giờ thì hết bóng", #HL.decoys(w, 6) == 0)
	HL.step(w, 6, { e }, {})
	check("... và dọn sạch", #w.zones == 0)

	-- boss chỉ nhắm bóng
	local b = BL.new(0, 0, 0, 1, 0)
	b.state, b.untilT = "chase", 0
	local real, fake = { x = 0, z = 8 }, { x = 0, z = -14, decoy = true }
	local rand = function() return 0.5 end
	for i = 1, 30 do BL.step(b, { real, fake }, 10 + i / 60, 1 / 60, rand) end
	check("boss bỏ người đứng gần, quay về bóng", math.abs(BL.angleDiff(b.yaw, BL.yawTo(0, -1))) < 0.2)
	b = BL.new(0, 0, 0, 1, 0)
	b.state, b.untilT = "chase", 0
	for i = 1, 90 do BL.step(b, { real }, 10 + i / 60, 1 / 60, rand) end
	check("hết bóng thì quay lại người", math.abs(BL.angleDiff(b.yaw, BL.yawTo(0, 1))) < 0.2)

	-- quái chỉ nhắm bóng
	local env = Quai.world(3)
	local W = ML.world(1)
	local mob = ML.add(W, "LinhDaoNgu", false, 1, 0, 0, 0, 0, 1)
	local p = Quai.man(0, 6)
	local function run(from, to, people)
		for i = from, to do ML.step(W, people, i / 60, 1 / 60, env) end
	end
	ML.hurt(W, mob, 1, 0, 0, p.player, p.x, p.z, env)
	run(1, 30, { p })
	check("quái đang nhắm người", mob.target == p.player)
	local lure = { player = { UserId = 0 }, x = 9, y = 0, z = -9, dead = false, decoy = true }
	ML.hurt(W, mob, 1, 0, 0.6, p.player, p.x, p.z, env) -- vừa bị người chém, đang thù
	mob.state, mob.untilT, mob.atk, mob.strike = "chase", 0, nil, nil
	run(37, 50, { p, lure })
	check("có bóng thì quay sang bóng ngay, dù vừa bị chém", mob.target == lure.player)
	mob.state, mob.untilT, mob.atk, mob.strike = "chase", 0, nil, nil
	run(51, 60, { p })
	check("bóng tan thì nhắm lại người", mob.target == p.player and mob.state ~= "home", mob.state)
end

-- ===== rác =====
do
	local w = HL.new()
	for _, id in H.ORDER do
		local m = man(id)
		for _, k in { "skill", "ult" } do
			local ok, hits, ev = pcall(HL.cast, w, id, k, m, {}, { m }, 1)
			check(id .. " " .. k .. ": không có địch vẫn chạy", ok and type(hits) == "table" and #hits == 0 and type(ev) == "table", not ok and hits or nil)
		end
	end
	local ids = {}
	for _, z in w.zones do check("mã không trùng", ids[z.id] == nil) ids[z.id] = true end
	HL.step(w, 1e4, {}, {})
	check("để lâu thì tự dọn hết", #w.zones == 0)
end

do -- kỹ năng bị chém ngắt giữa chừng
	local f = L.new(0, { hpMax = 300, dmg = 1, poise = 1, cut = 0, hero = "ThoSan" })
	for k, v in require("../src/shared/CombatConfig").MODS do if f.mods[k] == nil then f.mods[k] = v end end
	local a = L.start(f, "skill", 1)
	check("bị chém trước khi chiêu ra: bấm lại được sau 1,5 giây", a ~= nil and (L.takeHit(f, 20, 1.05, false)) == "hit" and near(f.skillAt, 1.05 + 1.5), f.skillAt)
	f.skillAt, f.stunUntil = 0, 0
	a = L.start(f, "skill", 10)
	check("chiêu đã ra rồi mới bị chém: vẫn tính đủ giờ hồi", a ~= nil and (L.takeHit(f, 20, a.hitAt + 0.01, false)) == "hit" and near(f.skillAt, 10 + 14), f.skillAt)
end

print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
