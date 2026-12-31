-- Cơ quan và Thuyền Tang của Map 3 (shared/DamCoQuan).
local K = require("../src/shared/DamCoQuan")
local N = require("../src/shared/NuocLogic")
local C = require("../src/shared/CoQuanLogic")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
do -- thẻ, thuộc tính
	local du = true
	for k in K.THE do du = du and table.find(C.THU_TU, k) ~= nil and C.THE[k] == K.THE[k] end
	check("thẻ nào cũng được CoQuan đọc", du)
	check("Sàn Bánh Xe, Lồng Chuông chạy bằng luật sàn kéo dây", C.LA.SanBanh == "SanKeo" and C.read("SanBanh", { Len = 17.5 }).len == 17.5 and C.read("LongChuong", { Len = 38 }).long == true and not C.read("SanBanh", {}).long)
	local t = C.read("ThungNoi", { Noi = 0.6, Bac = 99 })
	check("số nổi không lẫn với danh sách nối, bậc kéo về khoảng cho phép", t.noi_ == 0.6 and type(t.noi) == "table" and t.bac == 3)
	check("ván mục không bao giờ sập dưới nửa giây", C.read("CauMuc", { SapSau = 0 }).sap == 0.5 and C.read("CauMuc", { SapSau = 0 / 0 }).sap == K.VAN.sap)
end
do -- nước
	check("vật nổi theo mặt nước, chạm đáy thì nằm lại", K.noi(4, 0.6, -28) == 4.6 and K.noi(-29, 0.6, -27) == -27)
	local b = N.BANG.ngay1
	check("bè, thuyền: chỉ lúc nước đầy và còn đủ giờ", K.dayNuoc("ngay1", 0, 60) and K.dayNuoc("ngay1", b[1].chuong + 1, 5) and not K.dayNuoc("ngay1", b[1].at - 4, 5) and not K.dayNuoc("ngay1", b[1].at + 5, 0) and not K.dayNuoc("ngay1", b[2].at - 10, 0) and K.dayNuoc("ngay1", b[2].at + b[2].secs + 1, 60) and not K.dayNuoc("rut", 5, 0))
	check("bè: 14 stud mỗi giây, tới nơi thì dừng", math.abs(K.be({ tu = 0, den = 1, luc = 10 }, 12, 56) - 0.5) < 1e-6 and select(2, K.be({ tu = 0, den = 1, luc = 10 }, 14, 56)) and K.be({ tu = 1, den = 0, luc = 10 }, 14, 56) == 0 and K.be({ tu = 1, den = 0, luc = 10 }, 9, 56) == 1)
	local n0, c0 = K.cong(2) local n1, c1 = K.cong(K.BE_CONG.xa + K.BE_CONG.keo)
	check("bể cống: nước xả xong rồi cửa mới mở", n0 == 0.5 and c0 == 0 and n1 == 0 and c1 == 1)
end
do -- thuyền
	local moc = {}
	for i, q in { { 322, 190, 14 }, { 430, 200 }, { 540, 200 }, { 650, 204 }, { 745, 225 }, { 795, 285 }, { 834, 352, 14 }, { 795, 410 }, { 730, 442 }, { 648, 474 }, { 560, 498 }, { 450, 490 }, { 366, 452 }, { 312, 390 }, { 300, 330 }, { 288, 280 }, { 284, 235 } } do moc[i] = { x = q[1], z = q[2], dung = q[3] } end
	local lo = K.lo(moc, 11)
	local xa, xoay, dung, truoc = 0, 0, 0, nil
	local DT = 1 / 30
	for i = 0, math.ceil(lo.vong / DT) + 60 do
		local x, z, yaw, do_ = K.thuyen(lo, i * DT)
		if truoc then
			xa = math.max(xa, math.sqrt((x - truoc[1]) ^ 2 + (z - truoc[2]) ^ 2) / DT)
			xoay = math.max(xoay, math.abs((yaw - truoc[3] + math.pi) % (2 * math.pi) - math.pi) / DT)
		end
		if do_ and i * DT < lo.vong then dung += DT end
		truoc = { x, z, yaw }
	end
	check("thuyền đi liền, không nhảy chỗ, đầu cuối vòng nối nhau", xa <= 11.01, xa)
	check("thuyền bẻ lái từ từ, không giật", xoay < 1.2, xoay)
	check("đỗ hai bến, mỗi bến 14 giây", math.abs(dung - 28) < 0.2, dung)
	check("một vòng không quá ba phút, kịp hai lần ghé bến trước lúc nước rút", lo.vong < 180 and lo.vong * 2 + K.THUYEN.tre < N.BANG.ngay1[1].chuong * require("../src/shared/RunConfig").NHANH, lo.vong)
	check("đứng trên boong: đúng theo hướng thuyền", K.trenThuyen(0, 2, 0, 0, 5, 7.4, 15) and not K.trenThuyen(0, 2, 0, 0, 15, 7.4, 5) and K.trenThuyen(0, 2, 0, math.pi / 2, 15, 7.4, 5) and not K.trenThuyen(0, 2, 0, 0, 0, -20, 0))
	local co = 0
	for s = 1, 2000 do co += K.coThuyen(s, nil) and 1 or 0 end
	check("trận thường thỉnh thoảng có thuyền, Đêm Đưa Tang thì chắc chắn", math.abs(co / 2000 - K.THUYEN.coi) < 0.05 and K.coThuyen(3, "tang") and K.coThuyen(4, "tang"), co / 2000)
	check("giữ thuyền: đủ ba đợt trước khi hết giờ, đợt cuối còn thời gian đánh", #K.THUYEN.dot == 3 and K.THUYEN.dot[3] <= K.THUYEN.giu - 10)
end
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
