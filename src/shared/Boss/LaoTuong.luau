-- Lão Tướng Ba Binh Khí (trùm Map 1): đấu tay đôi, mỗi pha một binh khí: gươm, giáo, tay không. Kiểu bảng như BossConfig. Thêm:
--   pha: đòn chỉ dùng ở pha này (BossLogic.choose). Binh khí hiện theo pha khai ở ArtNames.BOSS.LaoTuong.HIEN.
-- SỐ TẠM, CHƯA CHỐT: máu, sát thương, nhịp đòn là đề xuất, dựa theo Vua Trong Sương. Chưa có trong NightConfig nên trận thật chưa gặp.
-- Tầm đòn chém, quét, vật đo theo mép binh khí của hình (gươm bổ 13,6, giáo 15, tay 6,4 stud).
local B = { id = "LaoTuong" }

B.HP = 7700
B.HP_MULT = { 1, 2.25, 3.65 }
B.POISE = 110 -- thấp hơn các trùm khác: đỡ chuẩn liên tục là phá được thế
B.POISE_REGEN = 3
B.POISE_DELAY = 6
B.STAGGER = 4
B.RADIUS = 3
B.SPEED = { 11, 11, 14 }
B.TURN = math.rad(220)
B.LOCK_BEFORE_HIT = 0.24
B.WAKE = 2.4
B.ROAR = 2 -- đổi binh khí
B.PHASE_AT = { 0.66, 0.33 }
B.PHASE_SPEED = { 1, 0.95, 0.88 }
B.MIN_WINDUP = 0.55
B.REST = { 0.65, 0.65, 0.5 }
B.COMBO_CHANCE = 0.6
B.ARENA_RADIUS = 44

B.ATTACKS = {
	-- pha 1: gươm
	GuomBo = { pha = 1, damage = 122, windup = 0.95, recover = 1.4, shape = "cone", range = 14, half = math.rad(32), fan = true, glide = 12 },
	GuomQuet = { pha = 1, damage = 99, windup = 0.8, recover = 1.15, shape = "cone", range = 13, half = math.rad(95), fan = true, glide = 18, comboTo = "GuomBo", comboWindup = 0.85, comboPhase = 1 },
	GuomLao = { pha = 1, damage = 116, windup = 1.0, recover = 1.4, shape = "lane", speed = 58, range = 28, half = 3.2 },
	-- pha 2: giáo
	GiaoDam = { pha = 2, damage = 119, windup = 0.95, recover = 1.35, shape = "lane", speed = 64, range = 32, half = 2.8 },
	GiaoQuet = { pha = 2, damage = 99, windup = 0.9, recover = 1.25, shape = "cone", range = 15, half = math.rad(110), fan = true, glide = 14, comboTo = "GiaoCam", comboWindup = 1.05 },
	GiaoCam = { pha = 2, damage = 95, windup = 1.1, recover = 1.4, shape = "ring", speed = 28, range = 34, anyDir = true },
	-- pha 3: tay không, áp sát liên tục
	DamLien = { pha = 3, damage = 85, windup = 0.75, recover = 1.0, shape = "cone", range = 8.5, half = math.rad(60), fan = true, glide = 26, comboTo = "Vat", comboWindup = 0.9 },
	Vat = { pha = 3, damage = 133, windup = 1.05, recover = 1.7, shape = "cone", range = 8.5, half = math.rad(42), fan = true, glide = 24 },
	GiamDat = { pha = 3, damage = 99, windup = 1.1, recover = 1.35, shape = "ring", speed = 30, range = 34, anyDir = true },
}
B.CHOICES = {
	{ upTo = 14, GuomBo = 3, GuomQuet = 3, GuomLao = 1, GiaoQuet = 3, GiaoDam = 2, GiaoCam = 1, DamLien = 3, Vat = 2, GiamDat = 1 },
	{ upTo = 24, GuomBo = 1, GuomLao = 3, GiaoDam = 3, GiaoCam = 2, DamLien = 2, Vat = 1, GiamDat = 2 },
	{ upTo = 32, GuomLao = 2, GiaoDam = 2, GiamDat = 1 },
}
B.CLOSE = 6
B.LOOK, B.DOT = 6, 8
B.MARK = { 232, 120, 58 }

return B
