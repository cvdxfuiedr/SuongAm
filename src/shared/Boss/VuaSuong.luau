-- Vị Vua Trong Sương (trùm cuối thứ ba): kiếm lớn, đòn nào cũng để lại tiếng vọng. Kiểu bảng như BossConfig và NuHoangGuong. Thêm:
--   ECHO: đòn có echo = true thì đánh lại đúng chỗ cũ sau delay giây (times lần theo pha, mạnh bằng weak), dù vua đã đi chỗ khác. Phá thế thì tiếng vọng tắt hết.
local B = { id = "VuaSuong" }

B.HP = 4800
B.HP_MULT = { 1, 2.2, 3.5 }
B.POISE = 130
B.POISE_REGEN = 4
B.POISE_DELAY = 6
B.STAGGER = 4
B.RADIUS = 3.5
B.SPEED = { 10, 11, 13 }
B.TURN = math.rad(200)
B.LOCK_BEFORE_HIT = 0.24
B.WAKE = 2.4
B.ROAR = 1.8
B.PHASE_AT = { 0.65, 0.3 }
B.PHASE_SPEED = { 1, 0.95, 0.88 }
B.MIN_WINDUP = 0.55
B.REST = { 0.7, 0.6, 0.5 }
B.COMBO_CHANCE = 0.6
B.ARENA_RADIUS = 44
B.MARK_BEFORE = 1.2
B.SHOW_BEFORE = 0.55

B.ECHO = { delay = 1.15, times = { 1, 1, 2 }, weak = 0.5 }

B.ATTACKS = {
	ChemXuong = { damage = 73, windup = 1.0, recover = 1.6, shape = "cone", range = 15, half = math.rad(34), fan = true, glide = 14, echo = true },
	QuetKiem = { damage = 59, windup = 0.85, recover = 1.25, shape = "cone", range = 13, half = math.rad(100), fan = true, glide = 20, comboTo = "QuetNguoc", comboWindup = 0.7, comboPhase = 1, comboChance = 0.6 },
	QuetNguoc = { damage = 56, windup = 0.75, recover = 1.3, shape = "cone", range = 13, half = math.rad(100), fan = true, glide = 16, comboTo = "ChemXuong", comboWindup = 0.95, comboPhase = 2, comboChance = 0.5 },
	CamKiem = { damage = 55, windup = 1.05, recover = 1.4, shape = "ring", speed = 28, range = 34, anyDir = true, echo = true },
	XeSuong = { damage = 57, windup = 0.95, recover = 1.3, shape = "rays", speed = 52, range = 42, half = 1.6, count = { 1, 3, 3 }, spread = math.rad(18), echo = true },
	DamSuong = { damage = 69, windup = 1.0, recover = 1.5, shape = "lane", speed = 62, range = 30, half = 3.6 },
	BuocSuong = { damage = 70, windup = 1.75, recover = 1.6, shape = "cone", range = 13, half = math.rad(75), hide = true },
}
B.CHOICES = {
	{ upTo = 14, QuetKiem = 3, ChemXuong = 3, CamKiem = 1, XeSuong = 1, BuocSuong = 1 },
	{ upTo = 26, ChemXuong = 1, XeSuong = 2, DamSuong = 2, CamKiem = 2, BuocSuong = 2 },
	{ upTo = 200, XeSuong = 3, DamSuong = 1, BuocSuong = 2 },
}
B.CLOSE = 7.5
B.LOOK, B.DOT = 6, 9
B.MARK = { 176, 206, 226 }

return B
