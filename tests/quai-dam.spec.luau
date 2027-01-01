-- Quái và boss nhỏ Đầm Chuông Chìm (Map 3): nét riêng của từng con. Độ khó ở boss-dam-kho-*.spec.luau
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
local function run(w, ps, from, to, env, fn)
	for i = 1, math.floor((to - from) / DT + 0.5) do
		local now = from + i * DT
		if fn(now, L.step(w, ps, now, DT, env)) then return now end
	end
	return nil
end
-- con này chỉ đánh một đòn, đứng yên chỗ
local function chi(kind, don, z)
	local w, m = one(kind)
	m.k = table.clone(m.k)
	m.k.attacks, m.k.run, m.k.strafe, m.k.back = { [don] = 1 }, 0, 0, 0
	m.rieng, m.leash, m.state, m.target = true, 60, "chase", "A"
	return w, m, man(0, z)
end
local function gom(list, kind) for _, e in list do if e.type == kind then return e end end return nil end

do -- Đỉa Bùn
	local w, a = one("DiaBun")
	local _, b = one("DiaBun", 6, 0, w)
	run(w, { man(0, 60) }, 0, 5, world(5), function() return false end)
	check("đỉa: chưa ai tới gần thì nằm dưới bùn", a.state == "idle" and b.state == "idle")
	run(w, { man(0, -9) }, 5, 9, world(5), function() return a.state ~= "idle" and b.state ~= "idle" end)
	check("đỉa: một con thấy người thì cả bầy trồi lên", a.state ~= "idle" and b.state ~= "idle")
end
do -- Người Chết Đuối
	local w, m = one("NguoiChetDuoi")
	local day, danh = nil, nil
	run(w, { man(0, -9) }, 0, 8, world(3), function(now, ev)
		day = day or m.state == "day" and now
		danh = danh or m.state == "windup" and now
		return danh
	end)
	check("chết đuối: đứng dậy hơn một giây rồi mới đánh", day and danh and danh - day >= 1.1, day and danh and danh - day)
end
do -- Kẻ Giữ Cống
	local w, m, p = chi("KeGiuCong", "CongXa", -14)
	run(w, { p }, 0, 5, world(4), function(now) return m.state == "windup" and now > 1 end)
	local cat = m.state == "windup"
	local _, ev = L.hurt(w, m, 5, 1, 2, "A", 0, -14, world(4))
	check("giữ cống: đánh nhẹ một cái cũng ngắt được lúc quay cống", cat and m.state ~= "windup", m.state .. #ev)
	local w2, m2, p2 = chi("KeGiuCong", "CongXa", -14)
	local bat, song
	run(w2, { p2 }, 0, 9, world(4), function(now, list)
		bat = bat or m2.state == "windup" and now
		song = gom(list, "strike") and now
		return song
	end)
	check("giữ cống: để yên thì ba giây sau nước xả ra", bat and song and math.abs(song - bat - 3) < 0.1, bat and song and song - bat)
	local function an(z) local w3, m3 = one("KeGiuCong") m3.yaw = 0 return (L.hurt(w3, m3, 100, 0, 1, "A", 0, z, world(6))) end
	check("giữ cống: cửa cống sau lưng đỡ đòn, đánh trước mặt thì ăn đủ", an(-8) == 100 and an(8) == 35, an(8))
end
do -- Nấm Đi Bộ
	local w, m = one("NamDiBo")
	local _, linh = one("LinhDaoNgu", 3, 0, w)
	local hp = linh.hp
	local _, ev = L.hurt(w, m, 9999, 0, 1, "A", 0, -5, world(6))
	local f = gom(ev, "fire")
	check("nấm: gục thì tỏa bào tử năm nhịp, nhịp nào cũng có báo trước", f and #f.list == 5 and f.list[1].t - 1 >= 0.9 and f.list[5].t > f.list[1].t + 3, f and #f.list)
	run(w, { man(0, 60) }, 1, 7, world(6), function() return false end)
	check("nấm: bào tử hại cả quái khác", linh.hp < hp, hp - linh.hp)
end
do -- Cua Mang Mộ
	local do_, an = 0, 0
	for i = 1, 40 do
		local w, m = one("CuaMangMo")
		m.yaw, m.state, m.target = 0, "chase", "A"
		local d = L.hurt(w, m, 100, 1, 10, "A", 0, -5, world(i))
		if d < 50 then do_ += 1 else an += 1 end
	end
	check("cua: có lúc rụt vào mai, đòn nhẹ gần như không ăn", do_ > 5 and an > 5, do_)
	local sau = true
	for i = 1, 40 do
		local w, m = one("CuaMangMo")
		m.yaw, m.state, m.target = 0, "chase", "A"
		sau = sau and L.hurt(w, m, 100, 1, 10, "A", 0, 5, world(i)) == 100
	end
	check("cua: vòng ra sau thì luôn ăn đủ", sau)
end
do -- đòn có hiệu ứng kèm theo: khai đúng chỗ
	local A = M.ATTACKS
	check("chèo quét đẩy lùi, cống và lưới làm chậm, phi tiêu trúng ba lần mới độc", A.CheoQuet.day == 8 and A.CongXa.cham and A.LuoiQuang.cham and A.ThoiTieu.tich.n == 3)
end
do -- Mụ Lưới Chìm
	local w, m, p = chi("MuLuoiChim", "LuoiQuang", -20)
	local f
	run(w, { p }, 0, 8, world(9), function(_, ev) f = gom(ev, "fire") return f end)
	check("mụ lưới: quăng lưới có vòng báo, có hình lưới bay", f and #f.list == 1 and f.list[1].t - f.list[1].from >= 0.7 and f.don.bay == "LuoiNem" and f.don.cham > 0, f and f.list[1].t - f.list[1].from)
	local vo = {}
	for i = 1, 60 do
		local _, ev = L.hurt(w, m, m.maxHp * 0.02, 0, 10 + i, "A", m.x + math.sin(m.yaw) * 5, m.z + math.cos(m.yaw) * 5, world(9))
		local e = gom(ev, "vo")
		if e then table.insert(vo, e.con) end
		if #vo == 2 then break end
	end
	check("mụ lưới: đánh vào lưng thì gãy lần lượt hai cần", vo[1] == 1 and vo[2] == 0 and m.state ~= "dead")
	local con = false
	m.state, m.target = "chase", "A"
	run(w, { p }, 80, 90, world(9), function(_, ev) con = con or gom(ev, "fire") ~= nil return false end)
	check("mụ lưới: gãy cả hai cần thì hết quăng", not con)
end
do -- Cá Nuốt Chuông
	local w, m = one("CaNuotChuong")
	m.yaw, m.state, m.target = 0, "chase", "A"
	local env, keu, luot = world(9), 0, 0
	local _, ev = L.hurt(w, m, 5, 0, 1, "A", 0, -8, env)
	check("cá: đánh trước mặt thì chuông không kêu", not gom(ev, "keu"))
	local now, roi = 2, nil
	for _ = 1, 9 do
		m.yaw, m.state = 0, "chase"
		_, ev = L.hurt(w, m, 5, 0, now, "A", m.x + 6, m.z, env)
		keu += gom(ev, "keu") and 1 or 0
		luot += m.state == "stagger" and 1 or 0
		roi = roi or gom(ev, "vo") and keu
		now += 5
	end
	check("cá: đánh sườn ba lần thì choáng, choáng ba lượt thì chuông rơi", keu == 9 and luot == 3 and roi == 9 and m.sot == 0, ("%d kêu, %d choáng"):format(keu, luot))
end
do -- Cặp Thợ Lặn
	local function cap()
		local w, a = one("ThoLanNang")
		local _, b = one("ThoLanNhe", 6, 0, w)
		a.ban, b.ban = b, a
		return w, a, b
	end
	local w, a, b = cap()
	L.engage(w, a, "A", 1, world(2), {})
	check("thợ lặn: một người bị đánh thì người kia vào luôn", a.state == "chase" and b.state == "chase")
	local dmg = a.dmg
	b.yaw = 0
	local _, ev = L.hurt(w, b, b.maxHp * 0.16, 0, 2, "A", b.x, b.z + 5, world(2))
	check("thợ lặn: đánh vỡ bễ sau lưng người nhẹ thì đứt ống, người nặng gục rồi yếu đi", gom(ev, "ong") and a.state == "stagger" and a.dmg < dmg * 0.7 and b.nhanh > 1, a.state)
	local w2, a2, b2 = cap()
	L.engage(w2, a2, "A", 1, world(2), {})
	_, ev = L.hurt(w2, a2, 1e9, 0, 2, "A", 0, -5, world(2))
	check("thợ lặn: người nặng gục trước thì người nhẹ nhanh hơn, ống đứt một lần", gom(ev, "ong") and b2.nhanh > 1 and b2.state ~= "dead")
	_, ev = L.hurt(w2, b2, 1e9, 0, 3, "A", 0, -5, world(2))
	check("thợ lặn: người sau gục thì không báo đứt lần nữa", gom(ev, "dead") and not gom(ev, "ong"))
end
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
