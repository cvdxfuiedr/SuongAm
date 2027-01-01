-- Số của từng vũ khí. Trường mỗi đòn giống CombatConfig.LIGHT.
-- range: tầm đo tới TÂM boss | targets: chém trúng tối đa mấy con | dot: độ hẹp (cos góc lệch cho phép, càng lớn càng hẹp)
-- tich: tích hiệu ứng trạng thái (độc, chảy máu, băng) nhanh hơn chừng này, không ghi là 1 | FINISH: đòn kết liễu riêng, không ghi thì dùng chung
-- Bậc và hiệu ứng phụ nằm ở LootLogic. Đổi số xong chạy tests/loot.spec.luau: 4 món phải cân nhau trong ±12%.
local C = script and require(script.Parent.CombatConfig) or require("./CombatConfig")

return {
	-- Khởi đầu: vừa tay, không có điểm yếu rõ. Lấy thẳng số đã cân với boss
	ChuyDai = {
		LIGHT = C.LIGHT,
		HEAVY = C.HEAVY,
		range = { light = C.RANGE.light, heavy = C.RANGE.heavy },
		targets = { light = C.TARGETS.light, heavy = C.TARGETS.heavy },
		dot = { light = C.FACING_DOT, heavy = 0 },
	},
	-- Nhanh, nhẹ: rảnh tay sớm để né, bù lại phải áp sát
	GuomDai = {
		LIGHT = {
			{ damage = 14, poise = 3.8, cost = 5, hit = 0.12, cancel = 0.18, free = 0.31 },
			{ damage = 14, poise = 3.8, cost = 5, hit = 0.12, cancel = 0.18, free = 0.31 },
			{ damage = 23, poise = 6, cost = 5.5, hit = 0.18, cancel = 0.27, free = 0.48 },
		},
		HEAVY = { damage = 41, poise = 11.5, cost = 13.5, hit = 0.3, cancel = 0.42, free = 0.64 },
		range = { light = 8.5, heavy = 9.5 },
		targets = { light = 1, heavy = 2 },
		dot = { light = 0.25, heavy = 0.1 },
	},
	-- Chậm, nặng: mỗi nhát trừ nhiều điểm trụ, quét cả đám, vung hụt là hở
	RiuLon = {
		LIGHT = {
			{ damage = 32, poise = 8.2, cost = 21, hit = 0.3, cancel = 0.42, free = 0.66 },
			{ damage = 32, poise = 8.2, cost = 21, hit = 0.3, cancel = 0.42, free = 0.66 },
			{ damage = 50, poise = 12.5, cost = 26, hit = 0.42, cancel = 0.6, free = 0.96 },
		},
		HEAVY = { damage = 88, poise = 24, cost = 46, hit = 0.7, cancel = 0.92, free = 1.3 },
		range = { light = 9.5, heavy = 10.5 },
		targets = { light = 3, heavy = 6 },
		dot = { light = 0, heavy = -0.3 },
	},
	-- Tầm dài, hẹp: đâm từ ngoài tầm quét của boss, phải ngắm thẳng
	GiaoDai = {
		LIGHT = {
			{ damage = 18, poise = 5, cost = 9.5, hit = 0.18, cancel = 0.26, free = 0.42 },
			{ damage = 18, poise = 5, cost = 9.5, hit = 0.18, cancel = 0.26, free = 0.42 },
			{ damage = 28, poise = 7, cost = 9.5, hit = 0.26, cancel = 0.38, free = 0.6 },
		},
		HEAVY = { damage = 51, poise = 14, cost = 22, hit = 0.42, cancel = 0.56, free = 0.85 },
		range = { light = 12.5, heavy = 13.5 },
		targets = { light = 1, heavy = 2 },
		dot = { light = 0.8, heavy = 0.8 },
	},
	-- ===== bước 10 =====
	-- Nhanh nhất, phải dí sát người. Trạng thái tích nhanh, kết liễu đau hơn
	DaoGam = {
		LIGHT = {
			{ damage = 11.5, poise = 3, cost = 2.4, hit = 0.1, cancel = 0.14, free = 0.24 },
			{ damage = 11.5, poise = 3, cost = 2.4, hit = 0.1, cancel = 0.14, free = 0.24 },
			{ damage = 18, poise = 4.7, cost = 2.8, hit = 0.14, cancel = 0.2, free = 0.37 },
		},
		HEAVY = { damage = 32, poise = 8.8, cost = 7.4, hit = 0.22, cancel = 0.32, free = 0.5 },
		FINISH = { damage = 185, poise = 0, cost = 0, hit = 0.45, cancel = 1.1, free = 1.1 },
		range = { light = 7.5, heavy = 8.5 },
		targets = { light = 1, heavy = 1 },
		dot = { light = 0.35, heavy = 0.35 },
		tich = 1.3,
	},
	-- Kiếm bản to: tầm xa, quét rộng, chậm vừa
	KiemBan = {
		LIGHT = {
			{ damage = 27, poise = 6.8, cost = 16, hit = 0.24, cancel = 0.35, free = 0.56 },
			{ damage = 27, poise = 6.8, cost = 16, hit = 0.24, cancel = 0.35, free = 0.56 },
			{ damage = 41, poise = 10.5, cost = 19, hit = 0.34, cancel = 0.5, free = 0.82 },
		},
		HEAVY = { damage = 72, poise = 19.5, cost = 35, hit = 0.56, cancel = 0.76, free = 1.1 },
		range = { light = 10.5, heavy = 11.5 },
		targets = { light = 2, heavy = 4 },
		dot = { light = 0.1, heavy = -0.1 },
	},
	-- Nặng nhất: đánh ít đau hơn chút nhưng phá thế nhanh nhất, chỉ trúng con trước mặt
	BuaTa = {
		LIGHT = {
			{ damage = 34, poise = 9.6, cost = 25.5, hit = 0.36, cancel = 0.5, free = 0.76 },
			{ damage = 34, poise = 9.6, cost = 25.5, hit = 0.36, cancel = 0.5, free = 0.76 },
			{ damage = 53, poise = 14.6, cost = 31.5, hit = 0.5, cancel = 0.7, free = 1.1 },
		},
		HEAVY = { damage = 95, poise = 28, cost = 56, hit = 0.8, cancel = 1.04, free = 1.48 },
		range = { light = 9, heavy = 10 },
		targets = { light = 1, heavy = 3 },
		dot = { light = 0.3, heavy = 0.1 },
		tich = 0.9,
	},
	-- Quét vòng rất rộng, tầm dài, phá thế kém. Trạng thái tích khá nhanh
	LuoiHai = {
		LIGHT = {
			{ damage = 24, poise = 5.6, cost = 13, hit = 0.22, cancel = 0.31, free = 0.5 },
			{ damage = 24, poise = 5.6, cost = 13, hit = 0.22, cancel = 0.31, free = 0.5 },
			{ damage = 36, poise = 8.5, cost = 14, hit = 0.3, cancel = 0.44, free = 0.72 },
		},
		HEAVY = { damage = 64, poise = 16, cost = 28, hit = 0.5, cancel = 0.66, free = 0.98 },
		range = { light = 11, heavy = 12 },
		targets = { light = 3, heavy = 5 },
		dot = { light = -0.1, heavy = -0.5 },
		tich = 1.15,
	},
	-- ===== riêng Map 1 (Thành Chuông Câm), số tạm =====
	-- Khiên một tay, gươm một tay: giơ khiên vẫn đi được, đỡ đỡ tốn sức hơn, đỡ xong thì nhát kế trong tra.secs giây mạnh hơn. Bù lại tầm ngắn, chỉ trúng một con, không đỡ thì đánh kém một chút
	KhienGuom = {
		LIGHT = {
			{ damage = 18, poise = 4.7, cost = 9.4, hit = 0.17, cancel = 0.25, free = 0.42 },
			{ damage = 18, poise = 4.7, cost = 9.4, hit = 0.17, cancel = 0.25, free = 0.42 },
			{ damage = 28, poise = 7.3, cost = 10, hit = 0.24, cancel = 0.36, free = 0.61 },
		},
		HEAVY = { damage = 51, poise = 14, cost = 21.5, hit = 0.4, cancel = 0.55, free = 0.84 },
		range = { light = 7.5, heavy = 8.5 },
		targets = { light = 1, heavy = 1 },
		dot = { light = 0.2, heavy = 0.2 },
		khien = { do_ = 0.75, di = 14, tra = 1.35, secs = 1.5 },
	},
	-- ===== riêng Map 2 (Rừng Tro Tàn), số tạm =====
	-- Hai rìu nhỏ: đòn nặng ném một chiếc đi xa rồi thu về (xa: xa hơn chừng này stud thì phải nhìn thông, server/BuaMap vẽ rìu bay). Bù lại ném xong hở lâu, chỉ trúng một con ngay trước mặt
	RiuDoi = {
		LIGHT = {
			{ damage = 17, poise = 4.5, cost = 7.2, hit = 0.14, cancel = 0.22, free = 0.36 },
			{ damage = 17, poise = 4.5, cost = 7.2, hit = 0.14, cancel = 0.22, free = 0.36 },
			{ damage = 26, poise = 7, cost = 8.3, hit = 0.21, cancel = 0.32, free = 0.55 },
		},
		HEAVY = { damage = 55, poise = 14.5, cost = 23.5, hit = 0.46, cancel = 0.7, free = 0.98 },
		range = { light = 7.8, heavy = 20 },
		targets = { light = 2, heavy = 1 },
		dot = { light = -0.1, heavy = 0.93 },
		xa = 13,
	},
	-- ===== riêng Map 3 (Đầm Chuông Chìm), số tạm =====
	-- Quả tạ ở đầu xích: vòng qua khiên và tấm cửa cống (xuyen, MobLogic). Bù lại vung lâu, chỉ trúng một con, đánh con không khiên thì kém món khác một chút
	BuaXich = {
		LIGHT = {
			{ damage = 27, poise = 6.9, cost = 17.5, hit = 0.3, cancel = 0.4, free = 0.62 },
			{ damage = 27, poise = 6.9, cost = 17.5, hit = 0.3, cancel = 0.4, free = 0.62 },
			{ damage = 42, poise = 10.6, cost = 21, hit = 0.42, cancel = 0.58, free = 0.9 },
		},
		HEAVY = { damage = 74, poise = 19.5, cost = 38, hit = 0.64, cancel = 0.84, free = 1.18 },
		range = { light = 11.5, heavy = 12.5 },
		targets = { light = 1, heavy = 2 },
		dot = { light = 0.35, heavy = 0.2 },
		xuyen = true,
	},
}
