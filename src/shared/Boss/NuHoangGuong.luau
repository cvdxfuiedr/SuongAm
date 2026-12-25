-- Nữ Hoàng Gương (trùm cuối): nhanh, lướt tới chém chuỗi, biến mất, tách ba hình. Kiểu bảng như BossConfig và CoThuTro.
-- Thêm:
--   glide: lúc báo đòn vừa lướt tới gần với tốc độ này | hide: biến mất lúc báo đòn, hiện dấu trước MARK_BEFORE, hiện hình trước SHOW_BEFORE
--   comboPhase, comboChance: nối đòn từ pha mấy, xác suất bao nhiêu | shape "split": tách hình
local B = { id = "NuHoangGuong" }

B.HP = 7400
B.HP_MULT = { 1, 2.3, 3.85 }
B.POISE = 120
B.POISE_REGEN = 4
B.POISE_DELAY = 6
B.STAGGER = 4
B.RADIUS = 3
B.SPEED = { 13, 14, 16 }
B.TURN = math.rad(260)
B.LOCK_BEFORE_HIT = 0.22
B.WAKE = 2
B.ROAR = 1.6
B.PHASE_AT = { 0.65, 0.3 }
B.PHASE_SPEED = { 1, 0.95, 0.85 }
B.MIN_WINDUP = 0.55
B.REST = { 0.6, 0.5, 0.35 }
B.COMBO_CHANCE = 0.7
B.ARENA_RADIUS = 44
B.MARK_BEFORE = 1.2 -- HienHinh: dấu báo chỗ hiện có trước lúc chém chừng này
B.SHOW_BEFORE = 0.55 -- hiện hình ra rồi chừng này mới chém

B.ATTACKS = {
	ChemNgang = { damage = 75, windup = 0.8, recover = 0.9, shape = "cone", range = 11, half = math.rad(80), glide = 34, comboTo = "ChemNguoc", comboWindup = 0.6, comboPhase = 1, comboChance = 0.85 },
	ChemNguoc = { damage = 70, windup = 0.7, recover = 1.0, shape = "cone", range = 11, half = math.rad(80), glide = 16, comboTo = "ChemBo", comboWindup = 1.0, comboPhase = 1, comboChance = 0.6 },
	ChemBo = { damage = 95, windup = 1.0, recover = 1.4, shape = "cone", range = 13, half = math.rad(28), glide = 16 },
	ManhGuong = { damage = 75, windup = 0.9, recover = 1.1, shape = "rays", speed = 48, range = 42, half = 1.1, count = { 3, 5, 5 }, spread = math.rad(16) },
	LuotGuong = { damage = 90, windup = 0.95, recover = 1.2, shape = "lane", speed = 64, range = 30, half = 3.5 },
	HienHinh = { damage = 95, windup = 1.7, recover = 1.3, shape = "cone", range = 12, half = math.rad(75), hide = true },
	TachHinh = { damage = 0, windup = 0.9, recover = 0, shape = "split" },
	VoGuong = { damage = 60, windup = 0.7, recover = 0.8, shape = "ring", speed = 22, range = 13, anyDir = true },
}
B.CHOICES = {
	{ upTo = 14, ChemNgang = 4, HienHinh = 2, ManhGuong = 1, LuotGuong = 1 },
	{ upTo = 26, ChemNgang = 2, HienHinh = 2, ManhGuong = 2, LuotGuong = 2 },
	{ upTo = 200, ManhGuong = 2, LuotGuong = 1, HienHinh = 1 },
}
-- tách hình: count hình giả + hình thật đứng vòng quanh người, mỗi lúc chỉ một hình ra đòn
B.SPLIT = {
	phase = 2, count = 2, ring = 10,
	every = { 0, 20, 14 }, -- giãn cách theo pha, tính từ lúc các hình tan
	secs = 11, -- không ai tìm ra thì tự nhập lại
	wait = 1, -- tách xong nghỉ chừng này mới ra đòn đầu
	weak = 0.55, -- đòn của hình giả nhân chừng này
	daze = 2.4, -- chém trúng hình thật thì cô choáng ngắn
	CHOICES = {
		{ upTo = 13, ChemNgang = 2, ManhGuong = 2, LuotGuong = 1 },
		{ upTo = 200, ManhGuong = 2, LuotGuong = 1 },
	},
}
B.CLOSE = 7
B.LOOK, B.DOT = 4.5, 6.5
B.MARK = { 150, 200, 255 }

return B
