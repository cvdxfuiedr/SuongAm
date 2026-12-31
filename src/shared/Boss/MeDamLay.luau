-- Mẹ Đầm Lầy (trùm cuối): chậm mà nặng tay, dâng nước lên từng vũng, càng đánh lâu chỗ khô càng ít. Phải dời chỗ đứng liên tục.
-- Kiểu bảng như BossConfig và CoThuTro. Thêm: burnPhase: để lại vũng từ pha mấy | POOL: vũng nước chứ không phải lửa | DRY: chỗ khô phải chừa quanh thân
local B = { id = "MeDamLay" }

B.HP = 5400
B.HP_MULT = { 1, 2.1, 3.3 }
B.POISE = 140
B.POISE_REGEN = 4
B.POISE_DELAY = 6
B.STAGGER = 4
B.RADIUS = 4.5
B.SPEED = { 6, 7, 8.5 }
B.TURN = math.rad(95)
B.LOCK_BEFORE_HIT = 0.28
B.WAKE = 2.4
B.ROAR = 1.8
B.PHASE_AT = { 0.65, 0.3 }
B.PHASE_SPEED = { 1, 0.93, 0.85 }
B.MIN_WINDUP = 0.55
B.REST = { 0.65, 0.5, 0.4 }
B.COMBO_CHANCE = 0.55
B.ARENA_RADIUS = 44
B.BURN = 0.055 -- phần máu tối đa mất mỗi giây khi lội trong nước sâu
B.FIRES = { 2, 3, 4 } -- nhiều nhất mấy lượt nước cùng lúc, theo pha
B.DRY = 0.45 -- vũng mới phải chừa lại ít nhất chừng này phần vòng đứng đánh quanh mụ
B.POOL = true

B.ATTACKS = {
	QuatTay = { damage = 114, windup = 0.95, recover = 1.2, shape = "cone", range = 17, half = math.rad(66), fan = true, comboTo = "VaNguoc", comboWindup = 0.75, comboPhase = 2, comboChance = 0.6 },
	VaNguoc = { damage = 105, windup = 0.8, recover = 1.2, shape = "cone", range = 17, half = math.rad(66), fan = true },
	DapBun = { damage = 112, windup = 1.1, recover = 1.3, shape = "cone", range = 12.5, half = math.pi, fan = true, anyDir = true, comboTo = "SongBun", comboWindup = 1.0 },
	SongBun = { damage = 105, windup = 1.15, recover = 1.2, shape = "ring", speed = 25, range = 36, inner = 9, anyDir = true },
	PhunDoc = { damage = 95, windup = 1.05, recover = 1.2, shape = "rays", speed = 46, range = 42, half = 2, count = { 3, 5, 5 }, spread = math.rad(19), anyDir = true },
	DangNuoc = { damage = 85, windup = 1.35, recover = 1.0, shape = "spots", radius = 6, extra = { 2, 3, 4 }, burn = 15, burnPhase = 1, anyDir = true },
}
B.CHOICES = {
	{ upTo = 14, QuatTay = 3, DapBun = 3, PhunDoc = 1, DangNuoc = 2 },
	{ upTo = 21, QuatTay = 2, SongBun = 2, PhunDoc = 2, DangNuoc = 3 },
	{ upTo = 200, SongBun = 1, PhunDoc = 3, DangNuoc = 3 },
}
B.CLOSE = 7.5
B.LOOK, B.DOT = 6.5, 8.5
B.MARK = { 120, 214, 150 }

-- hình vẽ lại cho Map 3 to hơn một phần tư: gò bùn rộng 6,8 stud, tay dài hơn (bảng đo trong docs/map3-quai-boss.md). Map 1 giữ bản trên
function B.toRa()
	B.RADIUS, B.CLOSE = 6.5, 9.5
	B.LOOK, B.DOT = 8.5, 11
	B.HP, B.HP_MULT = 5300, { 1.04, 2.1, 3.3 } -- thân to dễ trúng hơn
	B.ATTACKS.DapBun.range = 18 -- vuốt đập xa 18,5
	B.ATTACKS.QuatTay.range, B.ATTACKS.VaNguoc.range = 17.8, 17.8
	B.ATTACKS.SongBun.inner = 11.5
	B.CHOICES[1].upTo = 16
end

return B
