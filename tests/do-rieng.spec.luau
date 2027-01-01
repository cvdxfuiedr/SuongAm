-- Đồ riêng Map 3: Búa Xích, Lọ Giải Độc, Vỏ Ốc Chìm. Chỉ rơi ở map của nó, đúng chỗ, đúng tác dụng
local K = require("../src/shared/LootLogic")
local D = require("../src/shared/DoDungLogic")
local W = require("../src/shared/BuaLuat")
local L = require("../src/shared/MobLogic")
local V = require("../src/shared/Weapons")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
local function dem(map)
	K.MAP = map
	local r = { vk = 0, bua = 0, thuong = 0, dayVk = 0, dayBua = 0, dayDu = 0, quay = 0, n = 0 }
	local function xem(list) for _, o in list do if o.kind == "vukhi" and o.item.id == "BuaXich" then r.vk += 1 elseif o.kind == "luat" and o.id == "vooc" then r.bua += 1 end end end
	for i = 1, 1000 do
		r.n += 1
		xem(K.prize(7, "nho", i, i, 2, nil, true, nil))
		if K.chest(7, "Ruong" .. i, i, 2, "go").id == "BuaXich" or K.rollWeapon(K.rng(i, "x"), 2).id == "BuaXich" then r.thuong += 1 end
		local a, b, c = K.day(7, "Ruong" .. i, i, nil)
		r.dayVk += a and 1 or 0
		r.dayBua += b and 1 or 0
		r.dayDu += c and 1 or 0
	end
	return r
end
local cu, moi = dem(1), dem(3)
check("Map 1: không món riêng nào của Map 3 rơi ra", cu.vk + cu.bua + cu.thuong + cu.dayVk + cu.dayBua + cu.dayDu == 0)
check("Map 3: boss nhỏ hay cho chọn Búa Xích, thỉnh thoảng Vỏ Ốc Chìm", moi.vk > 400 and moi.vk < 600 and moi.bua > 140 and moi.bua < 280, moi.vk .. ", " .. moi.bua)
check("Map 3: rương thường, quái thường không ra Búa Xích", moi.thuong == 0, moi.thuong)
check("Map 3: rương đáy đầm ra đủ ba món", moi.dayVk > 280 and moi.dayVk < 420 and moi.dayBua > 140 and moi.dayBua < 260 and moi.dayDu > 540 and moi.dayDu < 660, ("%d, %d, %d trên 1000"):format(moi.dayVk, moi.dayBua, moi.dayDu))
check("đang đeo Vỏ Ốc Chìm thì không mời lại", (function() for i = 1, 300 do for _, o in K.prize(7, "nho", i, i, 2, nil, true, "vooc") do if o.id == "vooc" then return false end end end return true end)())
do
	local truoc, co = 0, 0
	local function boc() local n = 0 for i = 1, 2000 do if D.roll(K.rng(i, "g"), "quai", true) == "giaidoc" then n += 1 end end return n end
	truoc = boc()
	D.themMap(3)
	co = boc()
	check("Lọ Giải Độc: map khác không rơi, Map 3 thì có", truoc == 0 and co > 200, co)
	K.MAP = 3
	local quay = 0
	for i = 1, 20 do local g = K.market and K.market(5, "b" .. i, 1, false, true) or {} for _, o in g do if o.id == "giaidoc" then quay += 1 break end end end
	check("quầy thường của Map 3 luôn bán Lọ Giải Độc", quay == 20, quay)
end
-- Vỏ Ốc Chìm
check("vỏ ốc: chưa đứng yên đủ 3 giây thì chưa hồi", W.oc("vooc", 2, 100, 300) == 0 and W.oc("vooc", 3, 100, 300) > 3)
check("vỏ ốc: tới 70% là thôi, gục thì không, bùa khác thì không", W.oc("vooc", 9, 210, 300) == 0 and W.oc("vooc", 9, 208, 300) == 2 and W.oc("vooc", 9, 0, 300) == 0 and W.oc("cucdo", 9, 100, 300) == 0)
check("vỏ ốc: bình hồi ít hơn", W.heal("vooc", 0.5) < 0.5)
-- Búa Xích: khiên và cửa cống
local function danh(kind, sau, xuyen)
	local w = L.world(1)
	local m = L.add(w, kind, false, 1, 0, 0, 0, 0, 1)
	m.state = "chase"
	local z = sau and 5 or -5
	local d = L.hurt(w, m, 40, 5, 1, "A", 0, z, { rand = function() return 0 end, tat = function() return true end }, nil, xuyen)
	return d
end
check("búa xích: khiên tháp, khiên lính chèo không cản được", danh("LinhKhienThap", false, false) < 10 and danh("LinhKhienThap", false, true) == 40, danh("LinhKhienThap", false, false))
check("búa xích: cửa cống sau lưng không cản được", danh("KeGiuCong", true, false) < 20 and danh("KeGiuCong", true, true) == 40, danh("KeGiuCong", true, false))
-- ===== Map 1, Map 2 =====
local CL = require("../src/shared/CombatLogic")
local C = require("../src/shared/CombatConfig")
local DC = require("../src/shared/DiChuyenLogic")
local Troi = require("../src/shared/TroiKieu")
CL.WEAPONS = V
local function nguoi(vk, luat) local m = table.clone(C.MODS) m.weapon, m.luat = vk, luat return CL.new(0, m) end
for map, r in { { "KhienGuom", "linhgia", "tuva" }, { "RiuDoi", "rangsoi", "phaotep" } } do
	K.MAP = map
	local vk, bua, la = 0, 0, 0
	for i = 1, 1000 do
		for _, o in K.prize(7, "nho", i, i, 2, nil, true, nil) do
			if o.kind == "vukhi" and o.item.id == r[1] then vk += 1 elseif o.kind == "luat" and o.id == r[2] then bua += 1 end
			if o.kind == "vukhi" and o.item.id ~= r[1] and (o.item.id == "BuaXich" or o.item.id == "KhienGuom" or o.item.id == "RiuDoi") or o.kind == "luat" and (o.id == "vooc" or o.id == "linhgia" or o.id == "rangsoi") and o.id ~= r[2] then la += 1 end
		end
		if K.rollWeapon(K.rng(i, "x"), 2).id == r[1] then la += 1 end
		local a, b, c = K.day(7, "Ruong" .. i, i, nil)
		if a or b or c then la += 1 end
	end
	check(("map %d: ra đúng đồ của mình, không lẫn đồ map khác"):format(map), vk > 400 and vk < 600 and bua > 140 and bua < 280 and la == 0, ("%d, %d, lẫn %d"):format(vk, bua, la))
	local dem = {}
	for s = 1, 3000 do local t = Troi.pick(map, s) dem[t] = (dem[t] or 0) + 1 if t ~= Troi.pick(map, s) then dem.sai = 1 end end
	local deu, n = dem.sai == nil, 0
	for _, v in dem do n += 1 deu = deu and v > 800 and v < 1200 end
	check(("map %d: ba kiểu trời ra đều, cùng seed cùng kiểu"):format(map), deu and n == 3)
end
check("map 3 không dùng TroiKieu", Troi.pick(3, 5) == nil)
do -- Khiên Gươm
	local a, b = nguoi("KhienGuom"), nguoi("ChuyDai")
	for _, f in { a, b } do CL.guardDown(f, 10) end
	check("khiên gươm: giơ khiên đi nhanh hơn hẳn", DC.guardSpeed(a) == 14 and DC.guardSpeed(b) == C.GUARD_SPEED)
	check("khiên gươm: server cho đi đúng tốc độ đó", DC.cap({ f = a, fighting = true }, 11) == 14)
	local s0 = a.stamina
	local ra = CL.takeHit(a, 40, 11, true)
	CL.takeHit(b, 40, 11, true)
	check("khiên gươm: đỡ thì tốn ít thể lực hơn", ra == "block" and s0 - a.stamina < s0 - b.stamina, ("%.1f so với %.1f"):format(s0 - a.stamina, s0 - b.stamina))
	CL.guardUp(a, 11.1)
	local d1 = CL.start(a, "light", 11.6)
	local goc = V.KhienGuom.LIGHT[1].damage
	check("khiên gươm: đỡ xong đâm trả mạnh hơn, một nhát thôi", d1 and d1.damage == math.floor(goc * 1.35 + 0.5) and CL.start(a, "light", 12.3).damage == goc, d1 and d1.damage)
	CL.guardUp(b, 11.1)
	check("vũ khí khác không có đâm trả", CL.start(b, "light", 11.6).damage == V.ChuyDai.LIGHT[1].damage)
	local c = nguoi("KhienGuom")
	CL.guardDown(c, 10) CL.takeHit(c, 40, 11, true) CL.guardUp(c, 11.1)
	check("khiên gươm: để quá 1,5 giây thì hết đâm trả", CL.start(c, "light", 13).damage == goc)
end
do -- Huy Hiệu Lính Già, Răng Sói
	local a, b = nguoi("ChuyDai", "linhgia"), nguoi("ChuyDai", nil)
	for _, f in { a, b } do f.stamina = 30 f.stAt = 10 CL.guardDown(f, 10) CL.takeHit(f, 40, 10.05, true) end
	check("lính già: đỡ chuẩn trả 40 thể lực", math.abs(a.stamina - b.stamina - 40) < 1e-6, a.stamina - b.stamina)
	check("lính già: né tốn hơn", math.abs(CL.dodgeCost(a) / CL.dodgeCost(b) - 1.25) < 1e-6)
	local s, t = nguoi("ChuyDai", "rangsoi"), nguoi("ChuyDai", nil)
	for _, f in { s, t } do CL.start(f, "dodge", 10) assert(CL.takeHit(f, 40, 10.1, true) == "dodge") end
	check("răng sói: né sát đòn thì chân nhanh 3 giây rồi hết", W.chan(s, 12) == 1.25 and W.chan(s, 13.2) == 1 and W.chan(t, 12) == 1)
	check("răng sói: server cho chạy nhanh đúng chừng đó", math.abs(DC.cap({ f = s, fighting = true }, 12) / DC.cap({ f = t, fighting = true }, 12) - 1.25) < 1e-6)
	check("răng sói: đỡ tốn hơn", W.guard("rangsoi") == 1.3)
end
check("chỉ Búa Xích xuyên khiên", (function() for id, v in V do if (v.xuyen == true) ~= (id == "BuaXich") then return false end end return true end)())
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("do-rieng hỏng") end
