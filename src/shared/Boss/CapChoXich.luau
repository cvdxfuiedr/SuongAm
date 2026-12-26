-- Cặp Chó Xích (đêm 1): hai con chó săn xích vào nhau. Mỗi con một nửa máu, thay nhau ra đòn, con kia rình phía sau. Hạ một con thì con còn lại nổi điên.
-- Kiểu bảng như BossConfig và CoThuTro. Thêm:
--   PAIR: hai thân thật | shape "rays" + toMate: vạch chạy dọc sợi xích giữa hai con | cần hai con: both | chỉ khi còn một: alone
local B = { id = "CapChoXich" }

B.HP = 2000 -- đêm 1 còn nhân NightConfig.hp. Trước bước 9 là 2300: bài đo quên nhân nên trong game khó hơn mức đã tính
B.HP_MULT = { 1, 2.65, 4.9 }
B.POISE = 90
B.POISE_REGEN = 4
B.POISE_DELAY = 6
B.STAGGER = 4
B.RADIUS = 3
B.SPEED = { 15, 19 }
B.TURN = math.rad(230)
B.LOCK_BEFORE_HIT = 0.22
B.WAKE = 2
B.ROAR = 1.5
B.PHASE_AT = {} -- sang pha 2 khi một con ngã, không theo máu
B.PHASE_SPEED = { 1, 0.88 }
B.MIN_WINDUP = 0.55
B.REST = { 0.3, 0.15 }
B.COMBO_CHANCE = 0.6
B.ARENA_RADIUS = 44

B.PAIR = {
	apart = 9, -- lúc ra sân đứng cách tâm chừng này mỗi bên
	prowl = 15, -- con đang rình giữ khoảng này với người
	speed = 13,
	chain = 26, -- xích dài tối đa, con rình không đi xa hơn
	swap = 0.75, -- xác suất đổi con ra đòn
}
B.ATTACKS = {
	Ngoam = { damage = 61, windup = 0.7, recover = 0.7, shape = "cone", range = 10.5, half = math.rad(70), glide = 22, comboTo = "NgoamNua", comboWindup = 0.6, comboPhase = 1, comboChance = 0.5 },
	NgoamNua = { damage = 55, windup = 0.6, recover = 0.85, shape = "cone", range = 10.5, half = math.rad(70), glide = 14 },
	Vo = { damage = 75, windup = 0.9, recover = 0.9, shape = "lane", speed = 58, range = 24, half = 3.5 },
	GiatXich = { damage = 74, windup = 1.05, recover = 0.8, shape = "rays", speed = 220, range = 34, half = 2.4, count = { 1, 1 }, toMate = true, both = true, anyDir = true },
	QuayXich = { damage = 84, windup = 0.95, recover = 1.1, shape = "cone", range = 16, half = math.pi, fan = true, anyDir = true, alone = true },
}
B.CHOICES = {
	{ upTo = 12, Ngoam = 4, Vo = 1, GiatXich = 2, QuayXich = 2 },
	{ upTo = 26, Ngoam = 1, Vo = 3, GiatXich = 2 },
	{ upTo = 200, Vo = 1 },
}
B.CLOSE = 7.5
B.LOOK, B.DOT = 3.4, 4.6
B.MARK = { 255, 84, 60 }

return B
