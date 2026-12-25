-- Kẻ Gác Chuông: mọi số. Tên hiện trong game nằm ở Lang.luau. Thời gian tính bằng giây, khoảng cách bằng stud.
local B = {}

B.HP = 2400
B.HP_MULT = { 1, 2.2, 4.2 } -- theo số người đánh. Đông người thì chia đòn và cứu được nhau nên máu tăng nhanh hơn số người (tests/doi.spec.luau)
B.POISE = 100
B.POISE_REGEN = 4
B.POISE_DELAY = 6
B.STAGGER = 4
B.RADIUS = 3.5
B.SPEED = { 9, 11 } -- theo pha
B.TURN = math.rad(170)
B.LOCK_BEFORE_HIT = 0.22 -- trước lúc trúng chừng này thì thôi xoay theo người chơi
B.WAKE = 2
B.ROAR = 1.6
B.PHASE2_AT = 0.5
B.PHASE2_SPEED = 0.85
B.MIN_WINDUP = 0.55
B.REST = { 0.55, 0.3 }
B.COMBO_CHANCE = 0.6
B.ARENA_RADIUS = 44

B.ATTACKS = {
	BoChuy = { damage = 78, windup = 0.9, recover = 1.0, shape = "cone", range = 13, half = math.rad(32) },
	QuetVong = { damage = 55, windup = 0.7, recover = 0.85, shape = "cone", range = 12, half = math.rad(115), comboTo = "BoChuy", comboWindup = 0.65 },
	DamChan = { damage = 60, windup = 1.0, recover = 0.9, shape = "ring", speed = 30, range = 32 },
	LaoVai = { damage = 95, windup = 1.1, recover = 1.5, shape = "lane", speed = 56, range = 28, half = 4 },
}
-- chọn đòn theo khoảng cách tới mục tiêu
B.CHOICES = {
	{ upTo = 12, BoChuy = 3, QuetVong = 3, DamChan = 2 },
	{ upTo = 17, DamChan = 2, LaoVai = 2 },
	{ upTo = 34, LaoVai = 1 },
}
B.CLOSE = 9 -- áp sát tới khoảng này

return B
