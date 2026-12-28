-- Ba boss nhỏ Rừng Tro Tàn: nét riêng của từng con. Độ khó ở boss-rung-kho-*.spec.
local M = require("../src/shared/MobConfig")
local L = require("../src/shared/MobLogic")
local Q = require("./lib/sim-quai")
local world, man = Q.world, Q.man
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
local DT = 1 / 60
local function one(kind, w)
	w = w or L.world(1)
	local m = L.add(w, kind, false, 1, 0, 0, 0, 0, 1)
	m.rieng, m.leash, m.state, m.target = true, 60, "chase", "A"
	return w, m
end
local function run(w, ps, to, env, fn)
	for i = 1, math.floor(to / DT + 0.5) do
		local now = i * DT
		if fn(now, L.step(w, ps, now, DT, env)) then return now end
	end
	return nil
end

-- ===== Lợn Than =====
do
	local env = world(2, { trees = { { 0, -34, 2 } } })
	env.see = function() return true end
	local w, m = one("LonThan")
	m.k = table.clone(m.k); m.k.attacks = { LonHuc = 1 }
	local p, secs = man(0, -28), nil
	run(w, { p }, 8, env, function(now, ev)
		for _, e in ev do
			if e.type == "strike" then p.x = 40 end
			if e.type == "stagger" then secs = e.untilT - now return true end
		end
	end)
	check("lợn húc trúng cây thì choáng 3 giây", secs and math.abs(secs - 3) < 0.05, secs)
	local w2, m2 = one("LonThan")
	L.begin(m2, "LonHat", 0, {})
	local s
	run(w2, { man(0, -8) }, 2, world(3), function(_, ev) for _, e in ev do if e.type == "strike" then s = e.s end end return s end)
	local function hit(deg) local a = math.rad(deg) return (L.testStrike(s, s.t + 0.01, m2.x - math.sin(m2.yaw + a) * 8, m2.z - math.cos(m2.yaw + a) * 8, false)) == "hit" end
	check("hất nanh: trước mặt và bên trái thì dính, bên nanh gãy thì không", hit(0) and hit(60) and not hit(-40) and not hit(-90))
end

-- ===== Thợ Săn Cụt Sừng =====
do
	local env = world(5)
	env.see, env.clear = function() return true end, function() return true end
	local w, m = one("ThoSanCutSung")
	local p, nhay, ketMinh, bay = man(0, -6), {}, false, 0
	local x0, z0 = 0, 0
	run(w, { p }, 60, env, function(now, ev)
		for _, e in ev do
			if e.type == "nhay" then table.insert(nhay, { now, math.sqrt((m.x - x0) ^ 2 + (m.z - z0) ^ 2), math.sqrt((m.x - p.x) ^ 2 + (m.z - p.z) ^ 2), m.cool - now }) end
			if e.type == "bay" then bay += 1 end
			if e.type == "baySap" and not e.player then ketMinh = m.state == "stagger" end
		end
		x0, z0 = m.x, m.z
		-- người đuổi theo, bẫy trên đường thì vòng qua
		local dx, dz = m.x - p.x, m.z - p.z
		local d = math.max(0.1, math.sqrt(dx * dx + dz * dz))
		if d > 5 then p.x += dx / d * 15 * DT; p.z += dz / d * 15 * DT end
		for _, o in w.bay do if (o.x - p.x) ^ 2 + (o.z - p.z) ^ 2 < 16 then p.x += 0.5 end end
	end)
	local gan, xa = 99, true
	for i, n in nhay do if i > 1 then gan = math.min(gan, n[1] - nhay[i - 1][1]) end; xa = xa and n[3] > 17 and n[4] >= 0.5 end
	check("thợ săn: bị áp sát thì đổi chỗ, không nhảy liên tục, nhảy xong chưa bắn ngay", #nhay >= 2 and gan >= m.k.doi.every - 0.1 and xa, #nhay .. " lần")
	check("thợ săn: có gài bẫy", bay >= 2, bay)
	local w2, m2 = one("ThoSanCutSung")
	L.datBay(w2, m2, 0, {})
	m2.k = table.clone(m2.k); m2.k.back, m2.k.run, m2.k.strafe, m2.k.attacks, m2.k.doi, m2.k.bay = 0, 0, 0, {}, nil, nil
	local at = run(w2, { man(0, -30) }, 5, env, function(_, ev) for _, e in ev do if e.type == "baySap" then return true end end end)
	check("thợ săn: lùi vào bẫy của mình thì cũng dính, nhưng không dính lúc vừa gài", at ~= nil and at > 1.5 and m2.state == "stagger", at)
end

-- ===== đánh gãy nanh, gạc =====
for _, c in { { "LonThan", "LonHat", -6 }, { "ThoSanCutSung", "CungBa", -20 } } do
	local env = world(7)
	env.see, env.clear = function() return true end, function() return true end
	local w, m = one(c[1])
	m.yaw = 0
	local need = m.maxHp * m.k.sot.mau + 1
	L.hurt(w, m, need, 0, 1, "A", 0, 8, env)
	check(c[1] .. ": đánh từ sau lưng thì không gãy", m.sot == 1)
	m.state = "chase"
	local _, ev = L.hurt(w, m, need, 0, 2, "A", 0, -8, env)
	local vo, lua = false, false
	for _, e in ev do vo = vo or e.type == "vo"; lua = lua or e.type == "fire" end
	check(c[1] .. ": đánh trước đầu đủ đau thì gãy, khựng lại, không có than đổ", vo and not lua and m.sot == 0 and m.state == "stagger")
	m.k = table.clone(m.k); m.k.attacks, m.k.doi, m.k.bay, m.k.back = { [c[2]] = 1 }, nil, nil, 0; m.state, m.target, m.cool = "chase", "A", 0
	check(c[1] .. ": gãy rồi thì mất đòn " .. c[2], run(w, { man(0, c[3]) }, 5, env, function(_, e2) for _, e in e2 do if e.type == "attack" then return true end end end) == nil)
end

-- ===== Người Gánh Than =====
do
	local env = world(6)
	local w, m = one("NguoiGanhThan")
	m.yaw = 0
	local need = m.maxHp * m.k.sot.mau
	local _, ev0 = L.hurt(w, m, need * 1.5, 0, 1, "A", 0, -8, env)
	check("đánh trước mặt thì sọt không vỡ", m.sot == 2 and #ev0 <= 1)
	m.flinchAt, m.state = 99, "chase"
	local dmg0 = m.dmg
	local _, ev = L.hurt(w, m, need + 5, 0, 2, "A", 0, 8, env)
	local vo, lua, ket
	for _, e in ev do if e.type == "vo" then vo = e elseif e.type == "fire" then lua = e elseif e.type == "stagger" then ket = e end end
	check("đánh sau lưng đủ đau thì vỡ một sọt: khuỵu xuống và bớt đau", vo and vo.con == 1 and ket and m.state == "stagger" and m.dmg < dmg0)
	local ok, far = lua ~= nil, true
	for _, s in lua and lua.list or {} do ok = ok and s.t - s.from >= 0.5; far = far and s.z > 2 end
	check("than đổ ra sau lưng, đám nào cũng báo trước", ok and far and #lua.list == m.k.sot.dom * m.k.sot.lan)
	m.state = "chase"
	L.hurt(w, m, need + 5, 0, 9, "A", 0, 8, env)
	check("vỡ cả hai sọt thì hết đòn quật", m.sot == 0)
	m.k = table.clone(m.k); m.k.attacks = { GanhQuat = 1 }; m.state, m.target, m.cool = "chase", "A", 0
	local used = run(w, { man(0, -7) }, 6, env, function(_, e2) for _, e in e2 do if e.type == "attack" then return true end end end)
	check("không còn sọt thì không quật", used == nil)
	local _, ev3 = L.hurt(w, m, need + 5, 0, 30, "A", 0, 8, env)
	local lai = false
	for _, e in ev3 do lai = lai or e.type == "vo" end
	check("vỡ hai sọt là hết, không vỡ nữa", not lai and m.sot == 0)
end

print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
