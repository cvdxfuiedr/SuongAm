-- Chúa Nai Ba Bóng (trùm Map 2 Rừng Tro Tàn): một mình ở pha 1, từ pha 2 có hai bóng ra đánh cùng. Kiểu bảng như BossConfig. Thêm:
--   BONG: bóng chung máu với hình thật (chém vào bóng chỉ ăn một phần), đứng vòng ngoài, thay phiên hình thật ra đòn.
--         Đội từ 2 người thì bóng rảnh còn tự đánh phụ người đang ở xa con ra đòn (tin "phu").
--   tu: đòn chỉ có từ pha này | ba: mọi con cùng lao qua chỗ người, con sau trễ hơn con trước một nhịp | chỉ bóng dùng: phu
-- SỐ TẠM, chờ sếp chơi thử. Máu, sát thương dựa theo Lão Tướng (đêm cuối).
local B = { id = "ChuaNaiBaBong" }

B.HP = 7700
B.HP_MULT = { 1, 2.25, 3.7 }
B.POISE = 120
B.POISE_REGEN = 3
B.POISE_DELAY = 6
B.STAGGER = 4
B.RADIUS = 2.8
B.SPEED = { 12, 12, 14 }
B.TURN = math.rad(220)
B.LOCK_BEFORE_HIT = 0.24
B.WAKE = 2.4
B.ROAR = 2
B.PHASE_AT = { 0.7, 0.35 }
B.PHASE_SPEED = { 1, 0.96, 0.9 }
B.MIN_WINDUP = 0.55
B.REST = { 0.6, 0.5, 0.4 }
B.COMBO_CHANCE = 0.5
B.ARENA_RADIUS = 44

B.BONG = {
	tu = 2, count = 2,
	xa = 19, -- con rảnh đi vòng quanh người, cách chừng này
	speed = 15,
	weak = 0.7, -- bóng đánh nhẹ hơn
	chiu = 0.5, -- chém vào bóng thì chỉ ăn chừng này
	that = 0.25, -- xác suất hình thật ra đòn kế
	cach = 0.45, -- ba con cùng lao: con sau trễ hơn con trước
	phu = { "BongLao", "BongGac" }, every = { 6.5, 4.8 }, -- giây giữa hai đòn phụ của một bóng, theo pha 2, 3
}
B.ATTACKS = {
	DaoQuet = { damage = 108, windup = 0.9, recover = 1.15, shape = "cone", range = 14, half = math.rad(105), fan = true, glide = 16, comboTo = "DaoBo", comboWindup = 0.9, comboPhase = 1 },
	DaoBo = { damage = 130, windup = 1.0, recover = 1.4, shape = "cone", range = 14.5, half = math.rad(32), fan = true, glide = 12 },
	GiamGac = { damage = 108, windup = 1.05, recover = 1.35, shape = "rays", speed = 60, range = 34, half = 2.2, count = { 1, 3, 3 }, spread = math.rad(24) },
	NaiLao = { damage = 120, windup = 1.0, recover = 1.4, shape = "lane", speed = 58, range = 30, half = 3 },
	BaLao = { tu = 3, ba = true, damage = 114, windup = 1.25, recover = 1.7, shape = "lane", speed = 60, range = 40, half = 3 },
	-- đòn phụ của bóng
	BongLao = { damage = 134, windup = 1.15, recover = 0.8, shape = "lane", speed = 56, range = 34, half = 3 },
	BongGac = { damage = 112, windup = 1.15, recover = 0.8, shape = "rays", speed = 60, range = 30, half = 2.2, count = { 1, 1, 1 }, spread = 0.1 },
}
B.CHOICES = {
	{ upTo = 11, DaoQuet = 4, DaoBo = 3, GiamGac = 1, BaLao = 2 },
	{ upTo = 24, DaoQuet = 2, DaoBo = 1, GiamGac = 3, NaiLao = 3, BaLao = 3 },
	{ upTo = 34, GiamGac = 1, NaiLao = 2, BaLao = 2 },
	{ upTo = 200, NaiLao = 1 },
}
B.CLOSE = 8
B.LOOK, B.DOT = 7.5, 13
B.MARK = { 255, 98, 52 }

return B
