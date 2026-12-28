-- Thợ Rừng Ném Rìu, Rết Rễ, Gấu Than, Bà Mối Tổ Quạ: nét riêng của từng con.
local M = require("../src/shared/MobConfig")
local L = require("../src/shared/MobLogic")
local S = require("./lib/sim-quai")
local world, man = S.world, S.man
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
local DT = 1 / 60
local function one(kind, x, z, w)
	w = w or L.world(1)
	return w, L.add(w, kind, false, 1, x or 0, 0, z or 0, 0, 1)
end
-- chạy tới khi fn trả về true, trả về giờ lúc đó
local function run(w, ps, from, to, env, fn)
	for i = 1, math.floor((to - from) / DT + 0.5) do
		local now = from + i * DT
		if fn(now, L.step(w, ps, now, DT, env)) then return now end
	end
	return nil
end
local function mo(seed)
	local env = world(seed)
	env.see = function() return true end
	return env
end

-- Thợ Ném Rìu
do
	local w, m = one("ThoNemRiu")
	m.state, m.target = "chase", "A"
	local s
	run(w, { man(0, -30) }, 0, 6, mo(3), function(_, ev) for _, e in ev do if e.type == "strike" then s = e.s end end return s end)
	check("ném rìu: đứng xa thì ném", s and s.name == "RiuNem" and s.cfg.shape == "arrow", s and s.name)
	local w2, m2 = one("ThoNemRiu")
	m2.state, m2.target = "chase", "A"
	local p, chem, xa = man(0, -5), nil, 0
	run(w2, { p }, 0, 12, mo(4), function(now, ev)
		for _, e in ev do if e.type == "strike" and not chem then chem = { e.s.name, now } end end
		if chem and now > chem[2] + 1 then xa = math.max(xa, math.sqrt((m2.x - p.x) ^ 2 + (m2.z - p.z) ^ 2)) end
		return chem and now > chem[2] + 3
	end)
	check("ném rìu: áp sát thì chém rồi lùi ra", chem and chem[1] == "RiuChem" and xa > 9, chem and ("%s, lùi tới %.1f"):format(chem[1], xa))
end

-- Rết Rễ
do
	local w, a = one("RetRe")
	local _, b = one("RetRe", 7, 0, w)
	local _, c = one("RetRe", -7, 3, w)
	local _, goc = one("GocCayRinh", 40, 0, w)
	local env = world(5)
	run(w, { man(0, 60) }, 0, 12, env, function() return false end)
	check("rết: chưa ai tới gần thì nằm yên một chỗ", a.state == "idle" and a.x == 0 and b.x == 7, ("%s %.2f %.2f"):format(a.state, a.x, b.x))
	local cung, nhieu = 0, 0
	run(w, { man(0, -9) }, 12, 24, env, function()
		cung = 0
		for _, m in { a, b, c } do cung += (m.state == "windup" or m.state == "dash") and 1 or 0 end
		nhieu = math.max(nhieu, cung)
		return false
	end)
	check("rết: một con thấy người thì cả bầy chui lên", a.state ~= "idle" and b.state ~= "idle" and c.state ~= "idle")
	check("rết: có cắn, nhưng không cả bầy cắn cùng lúc", nhieu >= 1 and nhieu <= M.MELEE_SLOTS, nhieu)
	check("rết gọi thì gốc cây vẫn nằm im", goc.state == "idle")
end

-- Gấu Than
do
	local function an(x, z)
		local w, m = one("GauThan")
		m.yaw = 0
		return (L.hurt(w, m, 100, 0, 1, "A", x, z, world(6)))
	end
	check("gấu: đánh vào hông trái cháy thì đau hơn, chỗ khác thì thường", an(-8, 0) == 140 and an(8, 0) == 100 and an(0, -8) == 100 and an(0, 8) == 100, an(-8, 0))
	check("gấu: giáng tay báo trước ít nhất 0,9 giây", M.ATTACKS.GauGiang.windup >= 0.9)
end

-- Bà Mối Tổ Quạ
do
	local function dung(don, z)
		local w, m = one("BaMoiToQua")
		m.k = table.clone(m.k)
		m.k.attacks, m.k.run, m.k.strafe, m.k.back = { [don] = 1 }, 0, 0, 0
		m.rieng, m.leash, m.state, m.target = true, 60, "chase", "A"
		return w, m, man(0, z)
	end
	local w, _, p = dung("MoiGoi", -20)
	local qua = {}
	run(w, { p }, 0, 6, mo(7), function(now, ev) for _, e in ev do if e.type == "strike" then table.insert(qua, now) end end return #qua >= 3 end)
	check("bà mối: ba con quạ lao lần lượt, cách nhau hơn nửa giây", #qua == 3 and qua[2] - qua[1] > 0.5 and qua[3] - qua[2] > 0.5)
	-- buộc tơ. cach: người làm gì sau khi bị buộc
	local function buoc(cach)
		local w2, m2, p2 = dung("MoiTo", -15)
		local tu, tan, siet = nil, nil, nil
		run(w2, { p2 }, 0, 9, mo(8), function(now, ev)
			for _, e in ev do
				if e.type == "to" then tu = now end
				if e.type == "toTan" then tan, siet = now, e.siet ~= nil end
			end
			if tu and cach == "chay" then p2.z -= 18 * DT end
			if tu and cach == "choang" and m2.state ~= "stagger" then L.hurt(w2, m2, 0, 999, now, "A", 0, -5, mo(9)) end
			return tan ~= nil
		end)
		return tu, tan, siet
	end
	local tu, tan, siet = buoc("dung")
	check("tơ hồng: đứng lại thì bị siết sau 3 giây", tu and tan and siet and math.abs(tan - tu - 3) < 0.05, tan and tan - tu)
	tu, tan, siet = buoc("chay")
	check("tơ hồng: chạy ra xa thì đứt, không bị siết", tu and tan and siet == false and tan - tu < 2, tan and tan - tu)
	tu, tan, siet = buoc("choang")
	check("tơ hồng: đánh bà choáng thì tơ cũng đứt", tu and tan and siet == false)
end

check("không còn con nào phải mượn con khác đứng thay", next(M.THAY) == nil)
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
