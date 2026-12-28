-- Cơ quan của rừng: báo trước, thân cây quét, hố lá, sàn kéo, bắn tổ quạ, vùng Mắt Than, phúc lành
local R = require("../src/shared/RungLogic")
local C = require("../src/shared/CoQuanLogic")
local L = require("../src/shared/MobLogic")
local K = require("../src/shared/LootLogic")
local D = require("../src/shared/DoDungLogic")
local Di = require("../src/shared/DiChuyenLogic")
local Chu = require("../src/shared/Chu/Rung")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end

do
	local du = true
	for k, the in R.THE do du = du and C.THE[k] == the and table.find(C.THU_TU, k) ~= nil end
	check("thẻ của rừng nằm trong danh sách chung", du)
	check("quạ canh dựng sau kẻ báo động", table.find(C.THU_TU, "HinhQua") > table.find(C.THU_TU, "BaoDong"))
	check("bẫy nào cũng báo trước nửa giây, map ghi thấp hơn cũng vậy", R.read("CayTreo", { TreGiay = 0.1 }).tre >= 0.5 and R.read("CayTreo", {}).tre >= 0.5 and R.HO.tre >= 0.5)
	check("đọc qua CoQuanLogic ra cùng số", C.read("HoLa", { KetGiay = 4 }).giu == 4 and #C.read("HoLa", {}).noi == 0)
end

do -- vùng
	local list = { { x = 0, z = 0, tat = true }, { x = 1000, z = 0, tat = false } }
	check("chỗ nào thuộc mắt gần nhất", R.vung(list, 300, 0) == list[1] and R.vung(list, 700, 50) == list[2] and R.vung({}, 0, 0) == nil)
	check("dập rồi thì tro mỏng, chưa dập thì để thời tiết", (R.tro(list[1], false) or 9) < 0.4 and R.tro(list[2], false) == nil and R.tro(nil, false) == nil)
	check("đang Gió Đổi Chiều thì nhường script thời tiết", R.tro(list[1], true) == nil)
	local som, muon, khac = math.huge, 0, {}
	for seed = 1, 400 do
		for day = 1, 2 do
			local at = R.gioLuc(seed, day)
			som, muon, khac[math.floor(at)] = math.min(som, at), math.max(muon, at), true
		end
	end
	local n = 0
	for _ in khac do n += 1 end
	check("Gió Đổi Chiều: sau mưa tàn lửa và kẻ săn, xong trước khi trời tối", som >= 535 and muon + R.GIO.het <= 860 and n > 60, ("%.0f tới %.0f"):format(som, muon))
	check("Gió Đổi Chiều: bốn pha đúng giờ của script thời tiết", R.gioPha(-1) == nil and R.gioPha(5) == "bao" and R.gioPha(30) == "gio" and R.gioPha(70) == "mua" and R.gioPha(120) == "quang" and R.gioPha(185) == nil and R.gioPha(nil) == nil)
	check("tro dồn: dưới rừng quái nhìn gần hơn, trên rễ thì thường", R.gioNhin("gio", 5) < 1 and R.gioNhin("gio", 42) == 1 and R.gioNhin(nil, 5) == 1)
end

do -- thân cây
	local z0 = R.lac(0, 1)
	local z1 = R.lac(R.CAY.secs, 1)
	local _, giua = R.lac(R.CAY.secs / 2, 1)
	check("quét từ bên này sang bên kia, giữa đường sát đất", z0 > 8 and z1 < -8 and math.abs(giua + R.CAY.dai) < 0.01)
	local t = R.quet(0, R.CAY.secs, 1, 0, 0, 1)
	check("đứng giữa thì trúng, khoảng giữa lượt quét", t ~= nil and t > 0.2 and t < 0.6, t)
	check("đứng ngoài hai bên thì không", R.quet(0, 9, 1, 12, 0, 1) == nil and R.quet(0, 9, 1, 0, 14, 1) == nil)
	check("chưa rơi thì chưa trúng, qua rồi thì thôi", R.quet(-1, -0.1, 1, 0, 0, 1) == nil and R.quet(1, 2, 1, 0, 0, 1) == nil)
	local n, dt = 0, 1 / 60
	for i = 0, 80 do if R.quet(i * dt, (i + 1) * dt, -1, 0, 2, 1) then n += 1 end end
	check("bước nhỏ từng khung vẫn bắt được", n > 0, n)
end

do -- sàn
	local s = { tu = 0, den = 90, luc = 10 }
	local a, xong = R.san(s, 9)
	check("chưa tới giờ thì đứng yên", a == 0 and not xong)
	local b = R.san(s, 11)
	check("lên đều", math.abs(b - R.SAN.speed) < 0.01)
	local c, het = R.san(s, 100)
	check("tới nơi thì dừng", c == 90 and het)
	local d = R.san({ tu = 90, den = 0, luc = 0 }, 1)
	check("đi xuống", math.abs(d - (90 - R.SAN.speed)) < 0.01)
	-- chống hack: có phép thì đi lên không bị kéo, không phép thì bị
	local function leo(phep)
		local r = Di.new(0, 0, 3, 0)
		local why
		for i = 1, 60 do
			local now = i * 0.1
			local y = 3 + R.san({ tu = 0, den = 90, luc = 0 }, now)
			if phep then Di.grant(r, now, { kind = "treo", y = y }) end
			why = why or Di.step(r, now, 0, y, 0, { cap = 16, late = 0.1, ground = nil, clear = function() return true end })
		end
		return why
	end
	check("đứng trên sàn đang lên: không bị kéo về", leo(true) == nil, leo(true))
	do
		local r = Di.new(0, 0, 3, 0)
		local why
		for i = 1, 60 do
			local now = i * 0.1
			local y = 3 + R.san({ tu = 0, den = 90, luc = 0 }, now)
			Di.grant(r, now, { kind = "san", y = y })
			why = why or Di.step(r, now, 0, y, 0, { cap = 16, late = 0.1, clear = function() return false end })
		end
		Di.grant(r, 6.05, { kind = "san", y = 93 })
		why = why or Di.step(r, 6.1, 200, 93, 0, { cap = 16, late = 0.1, clear = function() return true end })
		check("đứng trên sàn: không so tường, nhưng dịch chuyển đi xa vẫn bị kéo", why == "dich", why)
	end
	check("tự bay lên như thế mà không có sàn: bị kéo", leo(false) == "bay", leo(false))
end

do -- bắn, ném
	local s = { x = 0, y = 0, z = 0, lx = 0, lz = -1, reach = 60 }
	check("bắn ngang phía dưới tổ thì tổ rơi", R.ban(s, 2, 13, -30, R.TO.rong, R.TO.cao))
	check("lệch, quá xa, sau lưng, cao quá thì không", not R.ban(s, 9, 13, -30, R.TO.rong, R.TO.cao) and not R.ban(s, 0, 13, -80, R.TO.rong, R.TO.cao) and not R.ban(s, 0, 13, 20, R.TO.rong, R.TO.cao) and not R.ban(s, 0, 40, -30, R.TO.rong, R.TO.cao))
	check("ném ngang qua thì rơi, ném ngắn quá thì không", R.nem({ x = 0, y = 0, z = 0 }, { x = 0, z = -28 }, 0, 13, -30, R.TO.nem, R.TO.cao) and not R.nem({ x = 0, y = 0, z = 0 }, { x = 0, z = -10 }, 0, 13, -30, R.TO.nem, R.TO.cao))
	local du = true
	for _, d in R.TO_DO do du = du and D.KINDS[d[1]] ~= nil and d[2] <= D.KINDS[d[1]].max end
	check("tổ quạ chỉ cho món có thật, không quá số chồng", du)
end

do -- quái kẹt
	local w = L.world(1)
	local m = L.add(w, "LinhDaoNgu", false, 1, 0, 0, 0, 0, 1)
	local ev = L.snare(w, m, 4, 10)
	check("quái kẹt: đứng im đúng số giây", m.state == "stagger" and m.untilT == 14 and ev[1].type == "stagger")
	L.snare(w, m, 1, 10)
	check("kẹt lần nữa không làm ngắn đi", m.untilT == 14)
	local to = L.add(w, "CanhMoBua", false, 1, 0, 0, 0, 0, 2)
	L.snare(w, to, 3, 10)
	check("con to cũng kẹt", to.state == "stagger" and to.untilT == 13)
	L.remove(w, m)
	check("con đã chết thì thôi", #L.snare(w, m, 4, 20) == 0)
end

do -- phúc lành vào chỉ số
	local s = K.new("TienPhong")
	local a = K.mods(s)
	s.nhua = "dac"
	local b = K.mods(s)
	s.nhua = "nong"
	local c = K.mods(s)
	s.nhua = "am"
	local d = K.mods(s)
	check("Nhựa Đặc thêm máu, không thêm gì khác", b.hpMax > a.hpMax * 1.14 and b.dmg == a.dmg and b.flasks == a.flasks)
	check("Nhựa Nóng thêm sát thương", math.abs(c.dmg / a.dmg - 1.1) < 1e-6 and c.hpMax == a.hpMax)
	check("Nhựa Ấm thêm 1 bình", d.flasks == a.flasks + 1)
	check("ba phúc lành khác nhau, đủ số", #R.NHUA == 3 and R.NHUA_SO.dac ~= nil and R.NHUA_SO.nong ~= nil and R.NHUA_SO.am ~= nil)
end

do
	local du, dai = true, 0
	for k, v in Chu do
		du = du and type(v.vi) == "string" and type(v.en) == "string"
		dai = math.max(dai, utf8.len(v.vi) or 0, #v.en)
	end
	for _, id in R.NHUA do du = du and Chu["NHUA_" .. id] ~= nil and Chu["NHUAM_" .. id] ~= nil end
	check("chữ đủ hai thứ tiếng, không dòng nào quá dài", du and dai <= 80, dai)
end

print(("%d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("fail") end
