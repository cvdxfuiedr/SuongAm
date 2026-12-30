-- Bốn quái Rừng Tro Tàn: Gốc Cây Rình, Nai Sọ, Thợ Đốt Than, Kẻ Gài Bẫy, và cách đọc loại quái ghi ở mốc trại.
local M = require("../src/shared/MobConfig")
local L = require("../src/shared/MobLogic")
local B = require("../src/shared/BossMapLogic")
local S = require("./lib/sim-quai")
local world, man = S.world, S.man
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
local DT = 1 / 60
local function one(kind, x, z, w, yaw)
	w = w or L.world(1)
	return w, L.add(w, kind, false, 1, x or 0, 0, z or 0, yaw or 0, 1)
end
local function run(w, ps, from, to, env, fn)
	for i = 1, math.floor((to - from) / DT + 0.5) do
		local now = from + i * DT
		if fn and fn(now, L.step(w, ps, now, DT, env)) then return now elseif not fn then L.step(w, ps, now, DT, env) end
	end
	return to
end

-- ===== Gốc Cây Rình =====
do
	local env = world(3)
	local w, m = one("GocCayRinh")
	run(w, { man(0, 20) }, 0, 15, env)
	check("gốc cây: người còn xa thì đứng im đúng chỗ", m.state == "idle" and m.x == 0 and m.z == 0)
	local at, hit
	run(w, { man(0, 11) }, 15, 18, env, function(now, ev)
		for _, e in ev do if e.type == "attack" and not at then at, hit = now, e.hitAt end end
	end)
	check("gốc cây: tới gần thì vồ, kể cả từ sau lưng", at ~= nil and at < 17, at)
	check("gốc cây: báo trước ít nhất 0,6 giây", hit and hit - at >= 0.6 - 1e-6 and M.ATTACKS.GocVo.windup >= 0.6, hit and hit - at)
	local w2, a = one("GocCayRinh")
	local _, k = one("KeGaiBay", 6, 0, w2)
	k.yaw = -math.pi / 2; k.untilT = 99
	run(w2, { man(30, 0) }, 0, 1, env)
	check("gốc cây: đồng bọn gọi thì vẫn nằm im", k.state ~= "idle" and a.state == "idle", k.state .. "/" .. a.state)
end

-- ===== Nai Sọ =====
do
	local function huc(trees)
		local env = world(4, { trees = trees })
		local w, m = one("NaiSo")
		local lao, choang, hits, p = nil, nil, 0, man(0, -26)
		env.see = function() return true end
		run(w, { p }, 0, 12, env, function(now, ev)
			for _, e in ev do
				if e.type == "strike" and e.s.name == "NaiHuc" and not lao then lao = now; p.x, p.z = 40, -26 end
				if e.type == "stagger" then choang = choang or e.untilT - now end
			end
			return lao and now > lao + 1.5
		end)
		return lao, choang
	end
	local lao, choang = huc({ { 0, -32, 2 } })
	check("nai: húc trúng cây thì choáng 2 giây", lao ~= nil and choang ~= nil and math.abs(choang - 2) < 0.05, choang)
	local lao2, choang2 = huc({})
	check("nai: húc trượt giữa bãi trống thì không choáng", lao2 ~= nil and choang2 == nil, choang2)
	local env = world(5)
	local w, m = one("NaiSo")
	local p, da, truoc, saunay = man(0, 5), nil, nil, nil
	m.state, m.target, m.turnTest = "chase", "A", true
	run(w, { p }, 0, 3, env, function(_, ev)
		for _, e in ev do if e.type == "strike" and e.s.name == "NaiDa" and not da then da = L.testStrike(e.s, e.s.t + 0.01, 0, 5, false); truoc = L.testStrike(e.s, e.s.t + 0.01, 0, -5, false) end end
		return da
	end)
	check("nai: đứng sau lưng thì ăn đá hậu, đứng trước mặt thì không", da == "hit" and truoc ~= "hit", tostring(da) .. "/" .. tostring(truoc))
end

-- ===== Thợ Đốt Than =====
do
	local function chet(tat)
		local env = world(6)
		env.tat = function() return tat end
		local w, m = one("ThoDotThan")
		local _, near = one("ChoTro", 5, 0, w)
		local _, far = one("ChoTro", 30, 0, w)
		local _, ev = L.hurt(w, m, 9999, 0, 10, "A", 0, 3, env)
		local no
		for _, e in ev do if e.type == "fire" then no = e end end
		local hp, bang = near.hp, nil
		run(w, { man(0, 60) }, 10, 12.5, env, function(now) if near.hp < hp or near.state == "dead" then bang = bang or now end end)
		return no, bang, near, far
	end
	local no, bang, near, far = chet(false)
	check("thợ than: gục thì có vòng báo, đủ lâu để chạy", no ~= nil and no.list[1].t - 10 >= 1, no and no.list[1].t - 10)
	check("thợ than: nổ đúng lúc, quái đứng gần cũng dính, đứng xa thì không", bang and math.abs(bang - no.list[1].t) < 0.05 and near.hp < near.maxHp and far.hp == far.maxHp, bang)
	check("thợ than: Mắt Than đã dập thì thôi nổ", (chet(true)) == nil)
	local env = world(6)
	local w = L.world(1)
	local _, a = one("ThoDotThan", 0, 0, w)
	local _, b = one("ThoDotThan", 4, 0, w)
	b.hp = 5
	L.hurt(w, a, 9999, 0, 0, "A", 0, 3, env)
	local dead, fires = 0, 0
	run(w, { man(0, 60) }, 0, 4, env, function(_, ev)
		for _, e in ev do if e.type == "dead" then dead += 1; check("thợ than nổ dây chuyền: tin chết có kèm con nào, ai hạ", e.who == b and e.by == "A") elseif e.type == "fire" then fires += 1 end end
	end)
	check("thợ than: nổ dây chuyền sang con sắp chết", dead == 1 and fires == 1, dead .. "/" .. fires)
	-- hất than: vệt thẳng trước mặt
	w = L.world(1)
	local _, c = one("ThoDotThan", 0, 0, w)
	c.state, c.target = "chase", "A"
	L.begin(c, "ThanHat", 0, {})
	local list
	run(w, { man(0, -12) }, 0, 2, env, function(_, ev) for _, e in ev do if e.type == "fire" then list = e.list end end end)
	check("thợ than: hất than thành vệt trước mặt", list and #list == 3 and list[1].z < -4 and list[3].z < list[1].z - 9 and math.abs(list[3].x) < 2 and list[1].t < list[3].t)
end

-- ===== Kẻ Gài Bẫy =====
do
	local env = world(7)
	local w, m = one("KeGaiBay")
	local p, set = man(0, -5), {}
	m.state, m.target = "chase", "A"
	local most = 0
	run(w, { p }, 0, 14, env, function(_, ev)
		for _, e in ev do if e.type == "bay" then table.insert(set, e) end end
		p.x, p.z = m.x, m.z - 5
		if next(w.bay) then for id, o in w.bay do if (o.x - p.x) ^ 2 + (o.z - p.z) ^ 2 < 9 then w.bay[id] = nil end end end
		local n = 0
		for _ in w.bay do n += 1 end
		most = math.max(most, n)
	end)
	check("gài bẫy: bị áp sát thì vừa lùi vừa thả", #set >= 2, #set)
	check("gài bẫy: không quá " .. m.k.bay.max .. " cái cùng lúc", most <= m.k.bay.max, most)
	local w4, m4 = one("KeGaiBay")
	for i = 1, 6 do m4.x = i * 10; L.datBay(w4, m4, i, {}) end
	local n4, cu = 0, 99
	for id in w4.bay do n4 += 1; cu = math.min(cu, id) end
	check("gài bẫy: đặt thêm thì gỡ cái cũ nhất", n4 == m.k.bay.max and cu == 7 - m.k.bay.max, n4 .. "/" .. cu)
	local function giam(who)
		local w2, chu = one("KeGaiBay")
		chu.state, chu.target = "chase", "A"
		local ev = {}
		L.datBay(w2, chu, 0, ev)
		w2.mobs[chu.id] = nil
		local q, sapAt, sapBy, ket = man(60, 0), nil, nil, nil
		local prey
		if who == "nguoi" then q = man(0, 0) else
			_, prey = one("ChoTro", 0.5, 0, w2)
			prey.state, prey.target = "chase", "A"
			prey.k = table.clone(prey.k); prey.k.run, prey.k.strafe = 0, 0
		end
		run(w2, { q }, 0, 3, env, function(now, e2) for _, e in e2 do if e.type == "baySap" then sapAt, sapBy = now, e.player elseif e.type == "stagger" then ket = e.untilT - now end end end)
		return sapAt, sapBy, ket
	end
	local at, by = giam("nguoi")
	check("bẫy: gài xong " .. m.k.bay.len .. " giây mới ăn, người giẫm thì sập", at and at >= m.k.bay.len and at < m.k.bay.len + 0.05 and by == "A" and m.k.bay.len >= 0.5, at)
	local at2, by2, stuck = giam("quai")
	check("bẫy: quái giẫm thì kẹt", at2 ~= nil and by2 == nil and stuck and math.abs(stuck - m.k.bay.quai) < 0.05, stuck)
	local w3, m3 = one("KeGaiBay")
	L.datBay(w3, m3, 0, {})
	local gone
	run(w3, { man(0, 100) }, 0, m3.k.bay.song + 1, env, function(now, ev) for _, e in ev do if e.type == "bayTan" then gone = now end end end)
	check("bẫy: để lâu thì tự mất", gone and next(w3.bay) == nil, gone)
end

-- ===== đọc loại quái ở mốc trại =====
do
	local function get(t) return function(n) return t[n] end end
	local loai = L.loai(get({ Quai1 = "NaiSo", So1 = 2, Quai2 = "KeGaiBay", So2 = 1 }))
	local n = {}
	for _, t in B.troops({ linh = 0, cho = 0, xa = 0, loai = loai }, nil, 0) do n[t[1]] = (n[t[1]] or 0) + 1 end
	check("mốc ghi 2 nai, 1 gài bẫy thì ra đúng thế", n.NaiSo == 2 and n.KeGaiBay == 1 and n.LinhDaoNgu == nil)
	check("đội trưởng thêm là loại của trại, không phải lính đao", B.troops({ linh = 0, cho = 0, xa = 0, loai = loai }, nil, 1)[1][1] == "NaiSo")
	local none, la = L.loai(get({ Quai1 = "KhongCo", So1 = 2 }))
	check("tên lạ thì báo ra và bỏ qua", none == nil and la == "KhongCo")
	check("không cho ghi boss vào trại", (L.loai(get({ Quai1 = "SoiXam", So1 = 1 }))) == nil)
	check("mốc cũ không ghi thì như cũ", L.loai(get({ Linh = 2 })) == nil)
	local w = L.world(1)
	L.fill(w, { { x = 0, y = 0, z = 0, bac = 1, linh = 0, cho = 0, xa = 0, loai = loai } }, world(9))
	local k = 0
	for _, m in w.mobs do k += (m.kind == "NaiSo" or m.kind == "KeGaiBay") and 1 or 100 end
	check("rải trại thẳng (map nhỏ) cũng đọc được", k == 3, k)
end

-- một mình đứng yên trước cả trại 3 giây đầu không chết ngay; hai con ra đòn cách nhau
do
	for _, camp in { { "GocCayRinh", "GocCayRinh", "KeGaiBay" }, { "NaiSo", "NaiSo", "KeGaiBay" }, { "ThoDotThan", "ThoDotThan", "ChoTro" } } do
		local env = world(11)
		local w = L.world(1)
		for i, kind in camp do one(kind, i * 6 - 12, -11, w) end
		local p, hits = man(0, 0), {}
		run(w, { p }, 0, 20, env, function(now, ev) for _, e in ev do if e.type == "attack" then table.insert(hits, e.startAt) end end end)
		local gap = 99
		for i = 3, #hits do gap = math.min(gap, hits[i] - hits[i - 2]) end
		check("trại " .. table.concat(camp, "+") .. ": có đánh, không dồn 3 đòn trong 0,5 giây", #hits >= 4 and gap >= 0.5, #hits .. " đòn, " .. string.format("%.2f", gap))
	end
end

print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
