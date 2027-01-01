-- Lão Lái Đò Chìm (boss đêm Map 3). Dạng một: xác người lái đò chống sào, đánh từ xa, móc kéo người lại. Dạng hai: thứ sống trong xác chui ra,
-- cắm hai chi nhọn, bổ mồm xuống rồi cúi thấp (lúc đánh). Kiểu bảng như BossConfig và LaoTuong. Thêm:
--   DOI_DANG: lúc đổi dạng (roar) gục chừng này giây rồi mới dậy, cả lúc đó không nhận sát thương | keo: trúng thì bị kéo lại gần chừng này stud
-- Số tạm, dựa theo Cổ Thụ Tro và Lão Tướng, chờ chơi thử.
local B = { id = "LaoLaiDoChim" }

B.HP = 3500
B.HP_MULT = { 1, 2.1, 3.1 }
B.POISE = 115
B.POISE_REGEN = 4
B.POISE_DELAY = 6
B.STAGGER = 4
B.RADIUS = 3
B.SPEED = { 10, 12.5 }
B.TURN = math.rad(180)
B.LOCK_BEFORE_HIT = 0.24
B.WAKE = 2.4
B.DOI_DANG = 2 -- gục
B.ROAR = 4.5 -- gục 2 giây, dậy 2,5 giây
B.PHASE_AT = { 0.5 }
B.PHASE_SPEED = { 1, 1 }
B.MIN_WINDUP = 0.55
B.REST = { 0.65, 0.5 }
B.COMBO_CHANCE = 0.6
B.ARENA_RADIUS = 44

B.ATTACKS = {
	-- dạng một: sào
	SaoQuet = { pha = 1, damage = 108, windup = 0.9, recover = 1.2, shape = "cone", range = 22.8, half = math.rad(95), fan = true, glide = 12 },
	SaoChoc = { pha = 1, damage = 98, windup = 0.7, recover = 1.15, shape = "lane", speed = 56, range = 24, half = 2.6 },
	SaoMoc = { pha = 1, damage = 62, windup = 1.0, recover = 0.9, shape = "cone", range = 24, half = math.rad(11), fan = true, keo = 16, comboTo = "SaoQuet", comboWindup = 0.95, comboPhase = 1, comboChance = 0.7 },
	-- dạng hai: hai chi, cái mồm, cái xác
	ChiPhaiCam = { pha = 2, damage = 82, windup = 0.6, recover = 0.8, shape = "cone", range = 13.6, half = math.rad(48), fan = true, glide = 24, comboTo = "ChiTraiCam", comboWindup = 0.6, comboChance = 0.85 },
	ChiTraiCam = { pha = 2, damage = 82, windup = 0.6, recover = 1.0, shape = "cone", range = 13.6, half = math.rad(48), fan = true, glide = 24, comboTo = "BoMom", comboWindup = 1.1, comboChance = 0.35 },
	BoMom = { pha = 2, damage = 136, windup = 1.1, recover = 1.5, shape = "cone", range = 14.5, half = math.rad(34), fan = true, glide = 16 },
	XacQuet = { pha = 2, damage = 106, windup = 0.95, recover = 1.25, shape = "cone", range = 24.2, half = math.rad(110), fan = true, glide = 12 },
	ThuLao = { pha = 2, damage = 100, windup = 0.9, recover = 1.3, shape = "lane", speed = 60, range = 32, half = 3.2 },
}
B.CHOICES = {
	{ upTo = 15, SaoQuet = 3, SaoChoc = 2, SaoMoc = 1, ChiPhaiCam = 3, BoMom = 2, XacQuet = 2, ThuLao = 1 },
	{ upTo = 24, SaoMoc = 3, SaoChoc = 2, ThuLao = 3, BoMom = 1 },
	{ upTo = 34, SaoChoc = 1, ThuLao = 1 },
}
B.CLOSE = 6.5
B.LOOK, B.DOT = 7, 9
B.MARK = { 214, 196, 120 }

return B
