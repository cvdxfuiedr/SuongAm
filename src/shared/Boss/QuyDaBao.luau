-- Quỷ Đá Gọi Bão (đêm 2, thay phiên với Cổ Thụ Tro): tượng đá có cánh, nhanh, bay lên bổ xuống, gọi sét. Kiểu bảng như BossConfig và CoThuTro.
-- BoNhao: bay mất (hide) rồi bổ xuống cạnh người, vòng tròn báo đúng chỗ rơi.
local B = { id = "QuyDaBao" }

B.HP = 5000
B.HP_MULT = { 1, 2.15, 3.45 }
B.POISE = 115
B.POISE_REGEN = 4
B.POISE_DELAY = 6
B.STAGGER = 4
B.RADIUS = 3.6
B.SPEED = { 12, 14 }
B.TURN = math.rad(210)
B.LOCK_BEFORE_HIT = 0.24
B.WAKE = 2.2
B.ROAR = 1.7
B.PHASE_AT = { 0.5 }
B.PHASE_SPEED = { 1, 0.88 }
B.MIN_WINDUP = 0.55
B.REST = { 0.6, 0.4 }
B.COMBO_CHANCE = 0.6
B.ARENA_RADIUS = 44
B.MARK_BEFORE = 1.25 -- vòng báo chỗ rơi có trước lúc chạm đất chừng này
B.SHOW_BEFORE = 0.4 -- hiện hình trên không rồi chừng này thì chạm đất

B.ATTACKS = {
	Cao = { damage = 80, windup = 0.8, recover = 1.1, shape = "cone", range = 11.5, half = math.rad(75), glide = 26, comboTo = "CaoNguoc", comboWindup = 0.65, comboPhase = 1, comboChance = 0.7 },
	CaoNguoc = { damage = 77, windup = 0.7, recover = 1.35, shape = "cone", range = 11.5, half = math.rad(75), glide = 16 },
	BoNhao = { damage = 106, windup = 2.1, recover = 1.65, shape = "cone", range = 11, half = math.pi, hide = true, anyDir = true, comboTo = "VoCanh", comboWindup = 0.9 },
	VoCanh = { damage = 73, windup = 1.0, recover = 1.25, shape = "ring", speed = 30, range = 28, anyDir = true },
	GoiSet = { damage = 92, windup = 1.25, recover = 1.25, shape = "spots", radius = 5, extra = { 4, 6 }, anyDir = true },
	TiaSet = { damage = 85, windup = 1.0, recover = 1.35, shape = "rays", speed = 62, range = 40, half = 1.6, count = { 3, 5 }, spread = math.rad(20) },
	LaoCanh = { damage = 97, windup = 1.0, recover = 1.55, shape = "lane", speed = 60, range = 30, half = 4 },
}
B.CHOICES = {
	{ upTo = 14, Cao = 4, BoNhao = 2, VoCanh = 1, GoiSet = 1 },
	{ upTo = 26, LaoCanh = 2, BoNhao = 2, GoiSet = 2, TiaSet = 2, Cao = 1 },
	{ upTo = 200, TiaSet = 2, GoiSet = 2, BoNhao = 2 },
}
B.CLOSE = 7
B.LOOK, B.DOT = 5.5, 8
B.MARK = { 255, 222, 96 }

return B
