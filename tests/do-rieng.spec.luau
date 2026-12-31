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
check("Map 3: boss nhỏ hay cho chọn Búa Xích, thỉnh thoảng Vỏ Ốc Chìm", moi.vk > 400 and moi.vk < 600 and moi.bua > 280 and moi.bua < 420, moi.vk .. ", " .. moi.bua)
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
check("chỉ Búa Xích xuyên khiên", (function() for id, v in V do if (v.xuyen == true) ~= (id == "BuaXich") then return false end end return true end)())
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("do-rieng hỏng") end
