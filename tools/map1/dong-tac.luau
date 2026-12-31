-- ĐỘNG TÁC Quạ Chân Sắt, Lão Tướng Ba Binh Khí (art/DongTac.rbxm). Xuất: node tools/map1/dong-tac.mjs
-- Góc theo độ, luật như src/shared/Poses.luau: tay, chân x dương = ra trước; thân, đầu x ÂM = ngả ra trước; thân y dương = xoay sang trái.
-- Mốc: K(u, kiểu, dáng). u 0 đầu, 1 ĐÚNG lúc trúng, 2 xong; dáng giữ thì u là giây. kiểu là đường đi TỪ mốc này tới mốc sau:
--   v vào êm ra êm, n nhanh dần (vung), c chậm dần (đà tắt), t đều.
-- Dáng: cao = nhấc cả con (bỏ trống: tự tính cho bàn chân chạm đất), z = lùi (+) tới (-), còn lại là bộ phận. Bỏ trống bộ phận nào thì lấy thế đứng.
-- Mốc u = 1 giữ đúng thân, tay, binh khí của Poses/MobPoses: tầm đòn đo theo chỗ đó. Đừng đổi, xem kiem ở cuối dong-tac.mjs.
local function bo(nen)
	return function(u, kieu, d)
		local k = { u = u, kieu = kieu, cao = d.cao, z = d.z }
		for n, g in nen do k[n] = g end
		for n, g in d do if type(g) == "table" then k[n] = g end end
		return k
	end
end
local R = { LaoTuong = {}, QuaChanSat = {} }

---------------------------------------------------------------- LÃO TƯỚNG
-- Choang (áo choàng) xoay quanh thắt lưng: âm = tà bay ra sau. Đừng quá 9 độ, cổ áo rời vai.
local L = R.LaoTuong
local a = bo({ Than = { -3, -16, 0 }, Dau = { 0, 14, 0 }, TayPhai = { 14, 0, 12 }, TayTrai = { 16, 0, -12 }, Guom = { -128, 0, 0 }, ChanTrai = { 0, 0, 0 }, ChanPhai = { 0, 0, 0 }, Choang = { 0, 0, 0 } })
local b = bo({ Than = { -6, -40, 0 }, Dau = { 2, 36, 0 }, TayPhai = { 26, 0, 18 }, TayTrai = { 58, 0, -6 }, Giao = { -104, 0, 0 }, ChanTrai = { 0, 0, 0 }, ChanPhai = { 0, 0, 0 }, Choang = { 0, 0, 0 } })
local c = bo({ Than = { -14, -18, 0 }, Dau = { 8, 14, 0 }, TayPhai = { 64, 0, 26 }, TayTrai = { 78, 0, -22 }, ChanTrai = { 0, 0, 0 }, ChanPhai = { 0, 0, 0 } })

-- pha 1, gươm -------------------------------------------------
L.GuomBo = { -- nhún lấy đà, hai tay nâng gươm quá đầu, ghìm, bổ. Gươm nảy khỏi đất rồi mới rút về
	a(0, "v", {}),
	a(0.2, "v", { z = 0.25, Than = { -12, -26, 0 }, Dau = { 8, 20, 0 }, TayPhai = { 34, 0, 16 }, TayTrai = { 44, 0, 8 }, Guom = { -112, 0, 0 }, ChanTrai = { 14, 0, 0 }, ChanPhai = { -12, 0, 0 }, Choang = { 3, 0, 0 } }),
	a(0.56, "c", { z = 0.35, Than = { 10, -16, 0 }, Dau = { -6, 12, 0 }, TayPhai = { 150, 0, -4 }, TayTrai = { 132, 0, 22 }, Guom = { -128, 0, 0 }, ChanTrai = { 16, 0, 0 }, ChanPhai = { -14, 0, 0 }, Choang = { -5, 0, 0 } }),
	a(0.88, "n", { z = 0.45, Than = { 17, -18, 0 }, Dau = { -14, 12, 0 }, TayPhai = { 172, 0, -6 }, TayTrai = { 154, 0, 24 }, Guom = { -118, 0, 0 }, ChanTrai = { 24, 0, 0 }, ChanPhai = { -18, 0, 0 }, Choang = { 2, 0, 0 } }),
	a(1, "c", { Than = { -26, 12, 0 }, Dau = { 12, -8, 0 }, TayPhai = { 78, 0, -4 }, TayTrai = { 60, 0, 20 }, Guom = { -150, 0, 0 }, ChanTrai = { 36, 0, 0 }, ChanPhai = { -34, 0, 0 }, Choang = { -8, 0, 0 } }),
	a(1.12, "v", { z = -0.2, Than = { -34, 16, 0 }, Dau = { 18, -12, 0 }, TayPhai = { 70, 0, -4 }, TayTrai = { 52, 0, 18 }, Guom = { -148, 0, 0 }, ChanTrai = { 40, 0, 0 }, ChanPhai = { -38, 0, 0 }, Choang = { 4, 0, 0 } }),
	a(1.24, "v", { z = -0.15, Than = { -29, 14, 0 }, Dau = { 15, -10, 0 }, TayPhai = { 74, 0, -4 }, TayTrai = { 55, 0, 18 }, Guom = { -145, 0, 0 }, ChanTrai = { 38, 0, 0 }, ChanPhai = { -36, 0, 0 }, Choang = { -2, 0, 0 } }),
	a(1.52, "v", { z = -0.1, Than = { -31, 12, 0 }, Dau = { 14, -8, 0 }, TayPhai = { 70, 0, -2 }, TayTrai = { 52, 0, 16 }, Guom = { -144, 0, 0 }, ChanTrai = { 37, 0, 0 }, ChanPhai = { -35, 0, 0 } }),
	a(1.78, "v", { Than = { -12, -8, 0 }, Dau = { 6, 6, 0 }, TayPhai = { 40, 0, 12 }, TayTrai = { 24, 0, -8 }, Guom = { -136, 0, 0 }, ChanTrai = { 16, 0, 0 }, ChanPhai = { -14, 0, 0 }, Choang = { 3, 0, 0 } }),
	a(2, "v", {}),
}
L.GuomQuet = { -- vặn hẳn vai ra sau bên phải, quét ngang sang trái, đà kéo cả người đi theo
	a(0, "v", {}),
	a(0.4, "v", { z = 0.2, Than = { -4, -46, 0 }, Dau = { 2, 40, 0 }, TayPhai = { 62, 0, 40 }, TayTrai = { 50, 0, 6 }, Guom = { -136, 0, 0 }, ChanTrai = { 16, 0, 0 }, ChanPhai = { -10, 0, 0 }, Choang = { 0, 4, 0 } }),
	a(0.8, "n", { z = 0.3, Than = { 2, -72, 0 }, Dau = { 0, 56, 0 }, TayPhai = { 88, 0, 54 }, TayTrai = { 60, 0, 8 }, Guom = { -150, 0, 0 }, ChanTrai = { 20, 0, 0 }, ChanPhai = { -20, 0, 0 }, Choang = { 0, 2, 0 } }),
	a(1, "t", { Than = { -14, 10, 0 }, Dau = { 0, 0, 0 }, TayPhai = { 84, 0, 10 }, TayTrai = { 0, 0, -34 }, Guom = { -166, 0, 0 }, ChanTrai = { 30, 0, 0 }, ChanPhai = { -24, 0, 0 }, Choang = { -5, -8, 0 } }),
	a(1.2, "c", { z = -0.15, Than = { -14, 62, 0 }, Dau = { 2, -40, 0 }, TayPhai = { 82, 0, -22 }, TayTrai = { -10, 0, -40 }, Guom = { -166, 0, 0 }, ChanTrai = { 30, 0, 0 }, ChanPhai = { -26, 0, 0 }, Choang = { -5, -8, 0 } }),
	a(1.4, "v", { z = -0.1, Than = { -9, 80, 0 }, Dau = { 0, -54, 0 }, TayPhai = { 78, 0, -34 }, TayTrai = { -12, 0, -32 }, Guom = { -162, 0, 0 }, ChanTrai = { 27, 0, 0 }, ChanPhai = { -22, 0, 0 }, Choang = { 3, 6, 0 } }),
	a(1.72, "v", { Than = { -6, 26, 0 }, Dau = { 2, -16, 0 }, TayPhai = { 46, 0, -4 }, TayTrai = { 6, 0, -20 }, Guom = { -146, 0, 0 }, ChanTrai = { 14, 0, 0 }, ChanPhai = { -10, 0, 0 }, Choang = { 0, 3, 0 } }),
	a(2, "v", {}),
}
L.GuomLao = { -- hạ thấp, thu gươm bên hông, tay trái chĩa vào người, phóng đi; thắng gấp rồi mới đứng dậy
	a(0, "v", {}),
	a(0.45, "v", { z = 0.3, Than = { -16, -40, 0 }, Dau = { 12, 34, 0 }, TayPhai = { 12, 0, 34 }, TayTrai = { 70, 0, 6 }, Guom = { -92, 0, 0 }, ChanTrai = { 36, 0, 0 }, ChanPhai = { -30, 0, 0 }, Choang = { 2, 0, 0 } }),
	a(0.86, "n", { z = 0.6, Than = { -28, -40, 0 }, Dau = { 20, 34, 0 }, TayPhai = { 14, 0, 40 }, TayTrai = { 92, 0, 10 }, Guom = { -84, 0, 0 }, ChanTrai = { 54, 0, 0 }, ChanPhai = { -42, 0, 0 }, Choang = { 3, 0, 0 } }),
	a(1, "c", { cao = -0.7, Than = { -40, 16, 0 }, Dau = { 28, -10, 0 }, TayPhai = { 98, 0, 0 }, TayTrai = { -40, 0, -20 }, Guom = { -148, 0, 0 }, ChanTrai = { 44, 0, 0 }, ChanPhai = { -50, 0, 0 }, Choang = { -9, 0, 0 } }),
	a(1.18, "t", { cao = -0.55, Than = { -43, 22, 0 }, Dau = { 30, -16, 0 }, TayPhai = { 100, 0, -2 }, TayTrai = { -52, 0, -26 }, Guom = { -147, 0, 0 }, ChanTrai = { 30, 0, 0 }, ChanPhai = { -58, 0, 0 }, Choang = { -9, 0, 3 } }),
	a(1.36, "c", { Than = { -38, 20, 0 }, Dau = { 26, -12, 0 }, TayPhai = { 98, 0, 0 }, TayTrai = { -40, 0, -24 }, Guom = { -150, 0, 0 }, ChanTrai = { 44, 0, 0 }, ChanPhai = { -48, 0, 0 }, Choang = { -7, 0, -2 } }),
	a(1.52, "v", { z = 0.25, Than = { -14, 8, 0 }, Dau = { 6, -4, 0 }, TayPhai = { 80, 0, 6 }, TayTrai = { 20, 0, -40 }, Guom = { -146, 0, 0 }, ChanTrai = { 40, 0, 0 }, ChanPhai = { -30, 0, 0 }, Choang = { 7, 0, 0 } }),
	a(1.76, "v", { Than = { -10, -6, 0 }, Dau = { 6, 4, 0 }, TayPhai = { 44, 0, 12 }, TayTrai = { 20, 0, -18 }, Guom = { -136, 0, 0 }, ChanTrai = { 18, 0, 0 }, ChanPhai = { -14, 0, 0 }, Choang = { -2, 0, 0 } }),
	a(2, "v", {}),
}

-- pha 2, giáo -------------------------------------------------
L.GiaoDam = { -- hạ mũi ngắm, kéo giáo về sau hông, đâm hết tầm
	b(0, "v", {}),
	b(0.35, "v", { z = 0.2, Than = { -10, -50, 0 }, Dau = { 4, 46, 0 }, TayPhai = { 6, 0, 16 }, TayTrai = { 76, 0, 2 }, Giao = { -88, 0, 0 }, ChanTrai = { 24, 0, 0 }, ChanPhai = { -20, 0, 0 } }),
	b(0.86, "n", { z = 0.6, Than = { -8, -68, 0 }, Dau = { 4, 60, 0 }, TayPhai = { -34, 0, 14 }, TayTrai = { 88, 0, 4 }, Giao = { -52, 0, 0 }, ChanTrai = { 36, 0, 0 }, ChanPhai = { -30, 0, 0 }, Choang = { 3, 4, 0 } }),
	b(1, "c", { cao = -0.6, Than = { -28, 24, 0 }, Dau = { 18, -18, 0 }, TayPhai = { 92, 0, -8 }, TayTrai = { -36, 0, -22 }, Giao = { -158, 0, 0 }, ChanTrai = { 42, 0, 0 }, ChanPhai = { -44, 0, 0 }, Choang = { -9, 0, 0 } }),
	b(1.18, "t", { cao = -0.5, Than = { -33, 34, 0 }, Dau = { 22, -26, 0 }, TayPhai = { 95, 0, -10 }, TayTrai = { -48, 0, -28 }, Giao = { -156, 0, 0 }, ChanTrai = { 30, 0, 0 }, ChanPhai = { -54, 0, 0 }, Choang = { -9, 0, 3 } }),
	b(1.38, "c", { Than = { -29, 28, 0 }, Dau = { 18, -22, 0 }, TayPhai = { 91, 0, -8 }, TayTrai = { -34, 0, -24 }, Giao = { -156, 0, 0 }, ChanTrai = { 42, 0, 0 }, ChanPhai = { -44, 0, 0 }, Choang = { -6, 0, -2 } }),
	b(1.54, "v", { z = 0.25, Than = { -8, 6, 0 }, Dau = { 4, -4, 0 }, TayPhai = { 66, 0, 4 }, TayTrai = { 30, 0, -30 }, Giao = { -146, 0, 0 }, ChanTrai = { 36, 0, 0 }, ChanPhai = { -26, 0, 0 }, Choang = { 6, 0, 0 } }),
	b(1.78, "v", { Than = { -8, -24, 0 }, Dau = { 4, 22, 0 }, TayPhai = { 38, 0, 14 }, TayTrai = { 52, 0, -14 }, Giao = { -118, 0, 0 }, ChanTrai = { 14, 0, 0 }, ChanPhai = { -12, 0, 0 }, Choang = { -2, 0, 0 } }),
	b(2, "v", {}),
}
L.GiaoQuet = { -- xoay lưng ra sau rồi quét giáo một vòng rộng
	b(0, "v", {}),
	b(0.4, "v", { z = 0.2, Than = { -10, -62, 0 }, Dau = { 2, 52, 0 }, TayPhai = { 46, 0, 36 }, TayTrai = { 62, 0, 4 }, Giao = { -130, 0, 0 }, ChanTrai = { 16, 0, 0 }, ChanPhai = { -14, 0, 0 }, Choang = { 0, 4, 0 } }),
	b(0.82, "n", { z = 0.35, Than = { -4, -88, 0 }, Dau = { 0, 62, 0 }, TayPhai = { 70, 0, 52 }, TayTrai = { 66, 0, 16 }, Giao = { -152, 0, 0 }, ChanTrai = { 22, 0, 0 }, ChanPhai = { -22, 0, 0 }, Choang = { 0, 2, 0 } }),
	b(1, "t", { Than = { -10, 8, 0 }, Dau = { 0, 0, 0 }, TayPhai = { 80, 0, 14 }, TayTrai = { 24, 0, -28 }, Giao = { -164, 0, 0 }, ChanTrai = { 26, 0, 0 }, ChanPhai = { -20, 0, 0 }, Choang = { -5, -8, 0 } }),
	b(1.2, "c", { z = -0.15, Than = { -11, 72, 0 }, Dau = { 2, -44, 0 }, TayPhai = { 80, 0, -8 }, TayTrai = { 6, 0, -44 }, Giao = { -164, 0, 0 }, ChanTrai = { 28, 0, 0 }, ChanPhai = { -24, 0, 0 }, Choang = { -5, -8, 0 } }),
	b(1.42, "v", { z = -0.1, Than = { -7, 94, 0 }, Dau = { 0, -58, 0 }, TayPhai = { 77, 0, -18 }, TayTrai = { 0, 0, -36 }, Giao = { -160, 0, 0 }, ChanTrai = { 24, 0, 0 }, ChanPhai = { -20, 0, 0 }, Choang = { 3, 6, 0 } }),
	b(1.74, "v", { Than = { -8, 14, 0 }, Dau = { 2, -4, 0 }, TayPhai = { 48, 0, 6 }, TayTrai = { 36, 0, -22 }, Giao = { -130, 0, 0 }, ChanTrai = { 12, 0, 0 }, ChanPhai = { -10, 0, 0 }, Choang = { 0, 3, 0 } }),
	b(2, "v", {}),
}
L.GiaoCam = { -- nhún, bật lên lật mũi giáo xuống, cắm cả người theo giáo. Tì vào cán mà đứng dậy
	b(0, "v", {}),
	b(0.36, "n", { Than = { -26, -8, 0 }, Dau = { 10, 6, 0 }, TayPhai = { 40, 0, 12 }, TayTrai = { 46, 0, -10 }, Giao = { -100, 0, 0 }, ChanTrai = { 44, 0, 0 }, ChanPhai = { -40, 0, 0 }, Choang = { 3, 0, 0 } }),
	b(0.62, "t", { cao = 0.9, Than = { 2, 0, 0 }, Dau = { -6, 0, 0 }, TayPhai = { 104, 0, 0 }, TayTrai = { 104, 0, 0 }, Giao = { -210, 0, 0 }, ChanTrai = { 10, 0, 0 }, ChanPhai = { -16, 0, 0 }, Choang = { -7, 0, 0 } }),
	b(0.88, "n", { cao = 1.75, Than = { 16, 0, 0 }, Dau = { -18, 0, 0 }, TayPhai = { 144, 0, -8 }, TayTrai = { 142, 0, 10 }, Giao = { -302, 0, 0 }, ChanTrai = { 40, 0, 0 }, ChanPhai = { 18, 0, 0 }, Choang = { 3, 0, 0 } }),
	b(1, "c", { cao = -1.1, Than = { -26, 0, 0 }, Dau = { 6, 0, 0 }, TayPhai = { 82, 0, -8 }, TayTrai = { 80, 0, 10 }, Giao = { -236, 0, 0 }, ChanTrai = { 54, 0, 0 }, ChanPhai = { -62, 0, 0 }, Choang = { -9, 0, 0 } }),
	b(1.12, "v", { cao = -1.5, Than = { -34, 0, 0 }, Dau = { 14, 0, 0 }, TayPhai = { 84, 0, -8 }, TayTrai = { 80, 0, 10 }, Giao = { -230, 0, 0 }, ChanTrai = { 62, 0, 0 }, ChanPhai = { -70, 0, 0 }, Choang = { 5, 0, 0 } }),
	b(1.5, "v", { cao = -1.35, Than = { -30, 0, 0 }, Dau = { 2, 0, 0 }, TayPhai = { 84, 0, -8 }, TayTrai = { 80, 0, 10 }, Giao = { -234, 0, 0 }, ChanTrai = { 58, 0, 0 }, ChanPhai = { -68, 0, 0 } }),
	b(1.74, "v", { Than = { -14, -16, 0 }, Dau = { 4, 14, 0 }, TayPhai = { 62, 0, 4 }, TayTrai = { 66, 0, 0 }, Giao = { -170, 0, 0 }, ChanTrai = { 22, 0, 0 }, ChanPhai = { -20, 0, 0 }, Choang = { -2, 0, 0 } }),
	b(2, "v", {}),
}

-- pha 3, tay không --------------------------------------------
L.DamLien = { -- lùi vai phải nạp lực, thụi thẳng, giật nắm đấm về
	c(0, "v", {}),
	c(0.45, "v", { z = 0.25, Than = { -16, -44, 0 }, Dau = { 8, 36, 0 }, TayPhai = { 36, 0, 40 }, TayTrai = { 86, 0, -6 }, ChanTrai = { 24, 0, 0 }, ChanPhai = { -20, 0, 0 } }),
	c(0.82, "n", { z = 0.45, Than = { -8, -62, 0 }, Dau = { 4, 52, 0 }, TayPhai = { 14, 0, 46 }, TayTrai = { 90, 0, 0 }, ChanTrai = { 32, 0, 0 }, ChanPhai = { -26, 0, 0 } }),
	c(1, "c", { Than = { -26, 30, 0 }, Dau = { 14, -20, 0 }, TayPhai = { 106, 0, -6 }, TayTrai = { 30, 0, -40 }, ChanTrai = { 38, 0, 0 }, ChanPhai = { -36, 0, 0 } }),
	c(1.14, "v", { z = -0.3, Than = { -31, 42, 0 }, Dau = { 18, -30, 0 }, TayPhai = { 108, 0, -12 }, TayTrai = { 18, 0, -46 }, ChanTrai = { 42, 0, 0 }, ChanPhai = { -42, 0, 0 } }),
	c(1.4, "v", { z = -0.1, Than = { -22, 28, 0 }, Dau = { 12, -20, 0 }, TayPhai = { 92, 0, -6 }, TayTrai = { 44, 0, -36 }, ChanTrai = { 34, 0, 0 }, ChanPhai = { -32, 0, 0 } }),
	c(1.72, "v", { Than = { -14, -4, 0 }, Dau = { 8, 4, 0 }, TayPhai = { 62, 0, 14 }, TayTrai = { 72, 0, -28 }, ChanTrai = { 14, 0, 0 }, ChanPhai = { -12, 0, 0 } }),
	c(2, "v", {}),
}
L.Vat = { -- hạ thấp dang tay như gấu, chụp lại, nhấc lên một nhịp rồi quật xuống
	c(0, "v", {}),
	c(0.4, "v", { z = 0.2, Than = { -20, -6, 0 }, Dau = { 14, 4, 0 }, TayPhai = { 56, 0, 58 }, TayTrai = { 58, 0, -58 }, ChanTrai = { 26, 0, -6 }, ChanPhai = { -22, 0, 6 } }),
	c(0.88, "n", { z = 0.45, Than = { 6, 0, 0 }, Dau = { -4, 0, 0 }, TayPhai = { 82, 0, 80 }, TayTrai = { 82, 0, -80 }, ChanTrai = { 26, 0, -6 }, ChanPhai = { -20, 0, 6 } }),
	c(1, "c", { Than = { -34, 0, 0 }, Dau = { 24, 0, 0 }, TayPhai = { 96, 0, -16 }, TayTrai = { 96, 0, 16 }, ChanTrai = { 34, 0, -8 }, ChanPhai = { -30, 0, 8 } }),
	c(1.18, "n", { z = 0.1, Than = { -4, -16, 0 }, Dau = { 4, 8, 0 }, TayPhai = { 112, 0, -18 }, TayTrai = { 112, 0, 18 }, ChanTrai = { 28, 0, -8 }, ChanPhai = { -24, 0, 8 } }),
	c(1.36, "c", { z = -0.2, Than = { -56, 22, 0 }, Dau = { 32, -4, 0 }, TayPhai = { 60, 0, -14 }, TayTrai = { 60, 0, 14 }, ChanTrai = { 48, 0, -8 }, ChanPhai = { -42, 0, 8 } }),
	c(1.56, "v", { z = -0.1, Than = { -50, 18, 0 }, Dau = { 22, -2, 0 }, TayPhai = { 56, 0, -8 }, TayTrai = { 56, 0, 8 }, ChanTrai = { 44, 0, -8 }, ChanPhai = { -40, 0, 8 } }),
	c(1.8, "v", { Than = { -20, -8, 0 }, Dau = { 8, 6, 0 }, TayPhai = { 60, 0, 16 }, TayTrai = { 68, 0, -14 }, ChanTrai = { 16, 0, 0 }, ChanPhai = { -14, 0, 0 } }),
	c(2, "v", {}),
}
L.GiamDat = { -- chắp hai nắm đấm, rướn hết người, nện xuống. Đất dội ngược lại một nhịp
	c(0, "v", {}),
	c(0.32, "v", { Than = { -30, -4, 0 }, Dau = { 16, 4, 0 }, TayPhai = { 44, 0, 4 }, TayTrai = { 48, 0, -4 }, ChanTrai = { 36, 0, 0 }, ChanPhai = { -30, 0, 0 } }),
	c(0.66, "c", { cao = 0.1, Than = { 10, 0, 0 }, Dau = { -8, 0, 0 }, TayPhai = { 140, 0, -8 }, TayTrai = { 140, 0, 8 }, ChanTrai = { 8, 0, 0 }, ChanPhai = { -10, 0, 0 } }),
	c(0.88, "n", { cao = 0.8, Than = { 23, 0, 0 }, Dau = { -18, 0, 0 }, TayPhai = { 174, 0, -10 }, TayTrai = { 174, 0, 10 }, ChanTrai = { 20, 0, 0 }, ChanPhai = { -10, 0, 0 } }),
	c(1, "c", { cao = -1.3, Than = { -50, 0, 0 }, Dau = { 24, 0, 0 }, TayPhai = { 74, 0, -8 }, TayTrai = { 74, 0, 8 }, ChanTrai = { 56, 0, 0 }, ChanPhai = { -62, 0, 0 } }),
	c(1.12, "v", { cao = -1.15, Than = { -44, 0, 0 }, Dau = { 14, 0, 0 }, TayPhai = { 80, 0, -10 }, TayTrai = { 80, 0, 10 }, ChanTrai = { 54, 0, 0 }, ChanPhai = { -60, 0, 0 } }),
	c(1.24, "v", { cao = -1.35, Than = { -52, 0, 0 }, Dau = { 26, 0, 0 }, TayPhai = { 72, 0, -8 }, TayTrai = { 72, 0, 8 }, ChanTrai = { 58, 0, 0 }, ChanPhai = { -66, 0, 0 } }),
	c(1.54, "v", { cao = -1.25, Than = { -48, 0, 0 }, Dau = { 14, 0, 0 }, TayPhai = { 70, 0, -4 }, TayTrai = { 70, 0, 4 }, ChanTrai = { 56, 0, 0 }, ChanPhai = { -64, 0, 0 } }),
	c(1.8, "v", { Than = { -22, -8, 0 }, Dau = { 8, 8, 0 }, TayPhai = { 62, 0, 16 }, TayTrai = { 70, 0, -14 }, ChanTrai = { 18, 0, 0 }, ChanPhai = { -16, 0, 0 } }),
	c(2, "v", {}),
}

-- dáng giữ dùng chung ba pha: Guom, Giao đặt cùng góc (pha nào hiện món đó)
local function chung(g, d) d.Guom, d.Giao = { g, 0, 0 }, { g, 0, 0 } return d end
local e = bo({ Than = { -34, 0, 8 }, Dau = { -28, 0, 12 }, TayPhai = { 40, 0, 6 }, TayTrai = { 20, 0, -6 }, ChanTrai = { 62, 0, 0 }, ChanPhai = { -68, 0, 0 }, Choang = { 0, 0, 0 } })
L.Choang = { -- 4 giây: bật ngửa, khuỵu một gối, thở dốc, gượng dậy không nổi
	e(0, "c", chung(-104, { cao = 0, Than = { 14, -10, 6 }, Dau = { 26, 0, 10 }, TayPhai = { 60, 0, 40 }, TayTrai = { 50, 0, -46 }, ChanTrai = { 14, 0, 0 }, ChanPhai = { -12, 0, 0 }, Choang = { -6, 0, 0 } })),
	e(0.45, "c", chung(-90, { cao = -1.75, Than = { -44, 0, 10 }, Dau = { -34, 0, 14 }, TayPhai = { 48, 0, 8 }, TayTrai = { 34, 0, -8 }, ChanTrai = { 70, 0, 0 }, ChanPhai = { -74, 0, 0 }, Choang = { 5, 0, 0 } })),
	e(0.8, "v", chung(-94, { cao = -1.5 })),
	e(1.6, "v", chung(-93, { cao = -1.6, Than = { -39, 0, 9 }, Dau = { -32, 0, 13 }, TayPhai = { 44, 0, 6 }, TayTrai = { 26, 0, -6 } })),
	e(2.4, "v", chung(-95, { cao = -1.45, Than = { -31, 0, 7 }, Dau = { -24, 0, 10 }, TayPhai = { 38, 0, 6 }, TayTrai = { 18, 0, -7 } })),
	e(3.2, "v", chung(-93, { cao = -1.6, Than = { -38, 0, 9 }, Dau = { -30, 0, 13 }, TayPhai = { 43, 0, 6 }, TayTrai = { 25, 0, -6 } })),
	e(4, "v", chung(-94, { cao = -1.5 })),
}
local g = bo({ Than = { 14, 0, 0 }, Dau = { 18, 0, 0 }, TayPhai = { 60, 0, 70 }, TayTrai = { 50, 0, -70 }, ChanTrai = { 10, 0, 0 }, ChanPhai = { -10, 0, 0 }, Choang = { 0, 0, 0 } })
L.Gam = { -- 2 giây: thu người lại, bung hai tay ngửa mặt gầm, rung lên theo tiếng
	g(0, "v", chung(-104, { Than = { -8, 0, 0 }, Dau = { 0, 0, 0 }, TayPhai = { 24, 0, 16 }, TayTrai = { 24, 0, -16 }, ChanTrai = { 6, 0, 0 }, ChanPhai = { -6, 0, 0 } })),
	g(0.5, "n", chung(-112, { Than = { -32, 0, 0 }, Dau = { -14, 0, 0 }, TayPhai = { 66, 0, -12 }, TayTrai = { 66, 0, 12 }, ChanTrai = { 34, 0, 0 }, ChanPhai = { -28, 0, 0 }, Choang = { 4, 0, 0 } })),
	g(0.8, "c", chung(-88, { Than = { 18, 0, 0 }, Dau = { 24, 0, 0 }, TayPhai = { 64, 0, 78 }, TayTrai = { 54, 0, -78 }, ChanTrai = { 14, 0, 0 }, ChanPhai = { -12, 0, 0 }, Choang = { -7, 0, 0 } })),
	g(1, "v", chung(-91, { Than = { 13, 2, 0 }, Dau = { 17, 3, 0 }, TayPhai = { 59, 0, 68 }, TayTrai = { 49, 0, -68 }, Choang = { 2, 0, 0 } })),
	g(1.15, "v", chung(-89, { Than = { 16, -2, 0 }, Dau = { 21, -4, 0 }, TayPhai = { 62, 0, 72 }, TayTrai = { 52, 0, -72 } })),
	g(1.3, "v", chung(-91, { Than = { 13, 2, 0 }, Dau = { 17, 3, 0 }, TayPhai = { 59, 0, 69 }, TayTrai = { 49, 0, -69 } })),
	g(1.5, "v", chung(-90, { Than = { 15, -1, 0 }, Dau = { 20, -2, 0 }, TayPhai = { 61, 0, 71 }, TayTrai = { 51, 0, -71 } })),
	g(2, "v", chung(-90, {})),
}
L.Nga = { -- khựng, quỵ gối, gượng đứng lên một nhịp rồi đổ sấp
	g(0, "c", chung(-100, { Than = { 16, 8, 0 }, Dau = { 24, 0, 0 }, TayPhai = { 40, 0, 34 }, TayTrai = { 30, 0, -40 }, ChanTrai = { 10, 0, 0 }, ChanPhai = { -10, 0, 0 } })),
	g(0.5, "v", chung(-96, { cao = -1.6, Than = { -30, 4, 4 }, Dau = { -20, 0, 6 }, TayPhai = { 46, 0, 10 }, TayTrai = { 40, 0, -12 }, ChanTrai = { 62, 0, 0 }, ChanPhai = { -70, 0, 0 }, Choang = { 4, 0, 0 } })),
	g(1.1, "v", chung(-104, { Than = { -22, -6, 3 }, Dau = { 6, 0, 0 }, TayPhai = { 30, 0, 18 }, TayTrai = { 34, 0, -18 }, ChanTrai = { 12, 0, 0 }, ChanPhai = { -16, 0, 0 } })),
	g(1.36, "t", chung(-120, { cao = 0, Than = { -46, 0, 5 }, Dau = { 10, 0, 0 }, TayPhai = { 84, 0, 24 }, TayTrai = { 80, 0, -26 }, ChanTrai = { -32, 0, 0 }, ChanPhai = { -38, 0, 0 }, Choang = { -4, 0, 0 } })),
	g(1.6, "c", chung(-140, { cao = -1.9, Than = { -84, 0, 6 }, Dau = { -12, 0, 0 }, TayPhai = { 128, 0, 26 }, TayTrai = { 122, 0, -30 }, ChanTrai = { -70, 0, 0 }, ChanPhai = { -78, 0, 0 }, Choang = { -4, 0, 0 } })),
	g(1.75, "v", chung(-140, { cao = -1.8, Than = { -78, 0, 6 }, Dau = { -20, 0, 0 }, TayPhai = { 130, 0, 26 }, TayTrai = { 124, 0, -30 }, ChanTrai = { -72, 0, 0 }, ChanPhai = { -78, 0, 0 } })),
	g(1.95, "v", chung(-140, { cao = -1.9, Than = { -80, 0, 6 }, Dau = { -16, 0, 0 }, TayPhai = { 130, 0, 26 }, TayTrai = { 124, 0, -30 }, ChanTrai = { -72, 0, 0 }, ChanPhai = { -78, 0, 0 } })),
}

---------------------------------------------------------------- QUẠ CHÂN SẮT. cánh trái z âm = vẫy lên, cánh phải ngược lại
local Q = R.QuaChanSat
-- hai cánh đối nhau: { x, y, z } của cánh trái, đốt ngoài
local function canh(d, t, n)
	d.CanhTrai, d.CanhPhai = t, { t[1], -t[2], -t[3] }
	d.CanhTraiNgoai, d.CanhPhaiNgoai = n, { n[1], -n[2], -n[3] }
	return d
end
local dau = canh({ Than = { 0, 0, 0 }, Dau = { 0, 0, 0 }, Duoi = { 0, 0, 0 }, ChanTrai = { 0, 0, 0 }, ChanPhai = { 0, 0, 0 } }, { 74, 0, -80 }, { 0, 34, 0 })
local q = bo(dau)
Q.Dung = { -- 4 giây, lặp: nghiêng đầu nhìn, rỉa cánh, xù lông
	q(0, "v", { cao = 0 }),
	q(0.5, "v", { cao = -0.05, Than = { -2, 0, 0 }, Dau = { 0, 0, 0 } }),
	q(0.62, "t", { cao = 0, Dau = { 4, 34, 10 } }),
	q(1.3, "v", { cao = -0.05, Than = { -2, 0, 0 }, Dau = { 4, 34, 10 } }),
	q(1.42, "t", { cao = 0, Dau = { 2, -30, -12 } }),
	q(1.95, "v", { cao = -0.04, Than = { -2, 0, 0 }, Dau = { 2, -30, -12 } }),
	q(2.2, "v", { cao = -0.1, Than = { -14, 0, 0 }, Dau = { -34, 0, 0 }, Duoi = { 12, 0, 0 } }),
	q(2.34, "v", { cao = -0.05, Than = { -10, 0, 0 }, Dau = { -20, 0, 0 }, Duoi = { 8, 0, 0 } }),
	q(2.48, "v", { cao = -0.1, Than = { -14, 0, 0 }, Dau = { -36, 0, 0 }, Duoi = { 12, 0, 0 } }),
	q(2.9, "v", canh({ cao = 0.05, Than = { 6, 0, 0 }, Dau = { 6, 0, 0 }, Duoi = { -6, 0, 0 } }, { 66, 0, -72 }, { 0, 26, 0 })),
	q(3.3, "v", { cao = 0 }),
	q(4, "v", { cao = 0 }),
}
-- một vòng đập cánh. Vỗ xuống nhanh, thân nhấc lên; vẫy lên thì đốt ngoài cụp trễ lại
local bay = bo({ Than = { -17, 0, 0 }, Dau = { 12, 0, 0 }, Duoi = { 0, 0, 0 }, ChanTrai = { -46, 0, 0 }, ChanPhai = { -52, 0, 0 } })
Q.Di = {
	bay(0, "n", canh({ cao = 3, Than = { -15, 0, 0 }, Dau = { 10, 0, 0 }, Duoi = { 7, 0, 0 } }, { 0, 6, -44 }, { 0, 10, -8 })),
	bay(0.18, "t", canh({ cao = 3.15, Than = { -17, 0, 0 }, Dau = { 12, 0, 0 }, Duoi = { 2, 0, 0 } }, { -6, 8, -8 }, { 0, 8, -26 })),
	bay(0.4, "v", canh({ cao = 3.75, Than = { -20, 0, 0 }, Dau = { 15, 0, 0 }, Duoi = { -7, 0, 0 }, ChanTrai = { -50, 0, 0 }, ChanPhai = { -56, 0, 0 } }, { -4, 4, 38 }, { 0, 6, 6 })),
	bay(0.7, "v", canh({ cao = 3.5, Than = { -17, 0, 0 }, Dau = { 12, 0, 0 }, Duoi = { -2, 0, 0 } }, { 8, 12, 0 }, { 0, 26, 30 })),
	bay(1, "v", canh({ cao = 3, Than = { -15, 0, 0 }, Dau = { 10, 0, 0 }, Duoi = { 7, 0, 0 } }, { 0, 6, -44 }, { 0, 10, -8 })),
}
Q.QuaBo = { -- quỵ chân, đập hai nhịp vọt lên, khựng trên cao cánh giương hết, bổ chéo xuống vuốt chìa ra. Đáp loạng choạng rồi gập cánh
	q(0, "v", { cao = 0 }),
	q(0.16, "n", canh({ cao = -0.5, Than = { -16, 0, 0 }, Dau = { 14, 0, 0 }, Duoi = { 8, 0, 0 }, ChanTrai = { 28, 0, 0 }, ChanPhai = { 28, 0, 0 } }, { 0, 8, -46 }, { 0, 10, -10 })),
	q(0.32, "v", canh({ cao = 1.8, Than = { 10, 0, 0 }, Dau = { -4, 0, 0 }, Duoi = { -16, 0, 0 }, ChanTrai = { -24, 0, 0 }, ChanPhai = { -28, 0, 0 } }, { 0, 0, 40 }, { 0, 0, -4 })),
	q(0.45, "n", canh({ cao = 3, Than = { 12, 0, 0 }, Dau = { -8, 0, 0 }, Duoi = { -8, 0, 0 }, ChanTrai = { -30, 0, 0 }, ChanPhai = { -34, 0, 0 } }, { 6, 8, -36 }, { 0, 20, 26 })),
	q(0.6, "c", canh({ cao = 4.6, Than = { 18, 0, 0 }, Dau = { -14, 0, 0 }, Duoi = { -24, 0, 0 }, ChanTrai = { -20, 0, 0 }, ChanPhai = { -26, 0, 0 } }, { 0, 0, 34 }, { 0, 0, 0 })),
	q(0.8, "t", canh({ cao = 5.6, Than = { 24, 0, 0 }, Dau = { -30, 0, 0 }, Duoi = { -24, 0, 0 }, ChanTrai = { 14, 0, 0 }, ChanPhai = { 8, 0, 0 } }, { 0, 8, -50 }, { 0, 10, -12 })),
	q(0.9, "n", canh({ cao = 5.7, Than = { 22, 0, 0 }, Dau = { -32, 0, 0 }, Duoi = { -26, 0, 0 }, ChanTrai = { 22, 0, 0 }, ChanPhai = { 14, 0, 0 } }, { 0, 8, -56 }, { 0, 10, -16 })),
	q(1, "t", canh({ cao = 4.4, Than = { -34, 0, 0 }, Dau = { 16, 0, 0 }, Duoi = { -14, 0, 0 }, ChanTrai = { 58, 0, 0 }, ChanPhai = { 48, 0, 0 } }, { 0, 16, -34 }, { 0, 10, 22 })),
	q(1.16, "t", canh({ cao = 1, Than = { -26, 0, 0 }, Dau = { 14, 0, 0 }, Duoi = { -10, 0, 0 }, ChanTrai = { 78, 0, 0 }, ChanPhai = { 66, 0, 0 } }, { 0, 26, -40 }, { 0, 20, 20 })),
	q(1.3, "c", canh({ cao = 0.7, Than = { -6, 0, 0 }, Dau = { 2, 0, 0 }, Duoi = { -20, 0, 0 }, ChanTrai = { 60, 0, 0 }, ChanPhai = { 50, 0, 0 } }, { 0, 0, -46 }, { 0, 6, -10 })),
	q(1.46, "v", canh({ cao = 0.35, Than = { 20, 0, 0 }, Dau = { -14, 0, 0 }, Duoi = { -28, 0, 0 }, ChanTrai = { 26, 0, 0 }, ChanPhai = { 14, 0, 0 } }, { 0, -12, -12 }, { 0, 0, -20 })),
	q(1.62, "v", canh({ cao = -0.45, Than = { -18, 0, 6 }, Dau = { -10, 0, 8 }, Duoi = { 4, 0, 0 }, ChanTrai = { 24, 0, 0 }, ChanPhai = { -16, 0, 0 } }, { 10, 0, 14 }, { 0, 20, 10 })),
	q(1.8, "v", canh({ cao = -0.2, Than = { -8, 0, -3 }, Dau = { -14, 0, -6 }, ChanTrai = { 10, 0, 0 }, ChanPhai = { -8, 0, 0 } }, { 34, 4, -26 }, { 0, 34, 4 })),
	q(2, "v", { cao = 0 }),
}
Q.Khung = { -- trúng đòn: bật ngửa, cánh lệch, lông dựng, thu về
	q(0, "c", { cao = 0.1, Than = { 14, 8, 0 }, Dau = { 10, 0, 0 }, CanhTrai = { 20, 0, -50 }, CanhPhai = { 20, 0, 44 }, CanhTraiNgoai = { 0, 28, 0 }, CanhPhaiNgoai = { 0, -28, 0 }, ChanTrai = { 10, 0, 0 }, ChanPhai = { -5, 0, 0 } }),
	q(0.1, "v", { cao = 0.35, Than = { 28, 16, 0 }, Dau = { 22, 0, 6 }, Duoi = { -14, 0, 0 }, CanhTrai = { 0, 0, -40 }, CanhPhai = { 0, 0, 22 }, CanhTraiNgoai = { 0, 24, -10 }, CanhPhaiNgoai = { 0, -24, 6 }, ChanTrai = { 24, 0, 0 }, ChanPhai = { -12, 0, 0 } }),
	q(0.45, "v", { cao = 0, Than = { 8, 6, 0 }, Dau = { -6, 0, 0 }, CanhTrai = { 30, 0, -40 }, CanhPhai = { 30, 0, 36 }, CanhTraiNgoai = { 0, 28, 0 }, CanhPhaiNgoai = { 0, -28, 0 }, ChanTrai = { 8, 0, 0 }, ChanPhai = { -6, 0, 0 } }),
}
local gay = bo({ Than = { -18, 0, 8 }, Dau = { -34, 0, 12 }, Duoi = { 0, 0, 0 }, CanhTrai = { 0, 10, 22 }, CanhPhai = { 0, -10, -26 }, CanhTraiNgoai = { 0, 16, 8 }, CanhPhaiNgoai = { 0, -16, -8 }, ChanTrai = { 50, 0, 0 }, ChanPhai = { -40, 0, 0 } })
Q.Choang = { -- rơi xuống, quét hai cánh trên đất, gượng đập vài nhịp
	gay(0, "c", { cao = 0.2, Than = { 16, 0, -6 }, Dau = { 20, 0, 0 }, CanhTrai = { 0, 0, -36 }, CanhPhai = { 0, 0, 30 }, ChanTrai = { 20, 0, 0 }, ChanPhai = { -16, 0, 0 } }),
	gay(0.3, "c", { cao = -1.1, Than = { -24, 0, 10 }, Dau = { -40, 0, 14 } }),
	gay(0.55, "v", { cao = -1 }),
	gay(1.1, "n", { cao = -0.95, Than = { -12, 0, 4 }, Dau = { -20, 0, 6 }, CanhTrai = { 0, 10, -14 }, CanhPhai = { 0, -10, 4 }, CanhTraiNgoai = { 0, 16, 18 }, CanhPhaiNgoai = { 0, -16, -14 } }),
	gay(1.3, "c", { cao = -1.05, Than = { -21, 0, 9 }, Dau = { -36, 0, 13 } }),
	gay(1.9, "v", { cao = -0.98, Than = { -15, 0, 6 }, Dau = { -28, 0, 10 }, CanhTrai = { 0, 10, 4 }, CanhPhai = { 0, -10, -10 }, CanhTraiNgoai = { 0, 16, 14 } }),
	gay(2.2, "v", { cao = -1 }),
}
local chet = bo({ Than = { -14, 0, 14 }, Dau = { -40, 20, 0 }, Duoi = { 6, 0, 0 }, CanhTrai = { 0, 24, 8 }, CanhPhai = { 18, -30, -20 }, CanhTraiNgoai = { 0, 20, 4 }, CanhPhaiNgoai = { 0, -20, -10 }, ChanTrai = { -78, 0, 0 }, ChanPhai = { -70, 0, 0 } })
Q.Chet = { -- bật ngửa, cánh tung lên, rơi bẹp, nảy nhẹ một cái
	chet(0, "c", { cao = 0.3, Than = { 24, 0, 0 }, Dau = { 26, 0, 0 }, CanhTrai = { 0, 0, -50 }, CanhPhai = { 0, 0, 40 }, CanhTraiNgoai = { 0, 10, -16 }, CanhPhaiNgoai = { 0, -10, 12 }, ChanTrai = { 20, 0, 0 }, ChanPhai = { 6, 0, 0 } }),
	chet(0.18, "n", { cao = 0.7, Than = { 30, 0, 6 }, Dau = { 10, 10, 0 }, CanhTrai = { 0, 8, -58 }, CanhPhai = { 0, -8, 50 }, CanhTraiNgoai = { 0, 10, 10 }, CanhPhaiNgoai = { 0, -10, -10 }, ChanTrai = { -20, 0, 0 }, ChanPhai = { -26, 0, 0 } }),
	chet(0.5, "c", { cao = -1.95, Than = { -16, 0, 14 }, Dau = { -44, 14, 0 }, CanhTrai = { 0, 24, 2 }, CanhPhai = { 18, -30, -14 }, CanhTraiNgoai = { 0, 20, -8 }, CanhPhaiNgoai = { 0, -20, 4 } }),
	chet(0.62, "v", { cao = -1.75, Than = { -10, 0, 12 }, Dau = { -30, 18, 0 }, CanhTrai = { 0, 24, -4 }, CanhPhai = { 18, -30, -8 } }),
	chet(0.85, "v", { cao = -1.9 }),
}
R.GIAY = { Dung = true, Di = true, Khung = true, Choang = true, Chet = true, Gam = true, Nga = true } -- u là giây
R.LAP = { Dung = true, Di = true }
return R
