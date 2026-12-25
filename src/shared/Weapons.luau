-- Số của từng vũ khí. Trường mỗi đòn giống CombatConfig.LIGHT.
-- range: tầm đo tới TÂM boss | targets: chém trúng tối đa mấy con | dot: độ hẹp (cos góc lệch cho phép, càng lớn càng hẹp)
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
}
