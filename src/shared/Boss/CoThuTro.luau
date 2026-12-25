-- Cổ Thụ Tro (đêm 2): cây cháy dở, gần như đứng một chỗ, giữ sân bằng rễ và lửa. Kiểu bảng như BossConfig.
-- Thêm so với Kẻ Gác Chuông:
--   shape "rays": nhiều vạch thẳng từ gốc tỏa ra, đầu vạch chạy với speed | "spots": vòng tròn trên đất | cone half = pi là cả vòng quanh thân
--   inner: đứng gần hơn chừng này thì sóng không chạm | burn: từ pha 2 để lại lửa chừng này giây | anyDir: quay hướng nào cũng đỡ được
local B = { id = "CoThuTro" }

B.HP = 5200
B.HP_MULT = { 1, 2.45, 3.95 }
B.POISE = 130
B.POISE_REGEN = 4
B.POISE_DELAY = 6
B.STAGGER = 4
B.RADIUS = 5
B.SPEED = { 1.5, 2 }
B.TURN = math.rad(75)
B.LOCK_BEFORE_HIT = 0.3
B.WAKE = 2.4
B.ROAR = 1.8
B.PHASE_AT = { 0.5 }
B.PHASE_SPEED = { 1, 0.88 }
B.MIN_WINDUP = 0.55
B.REST = { 0.7, 0.5 }
B.COMBO_CHANCE = 0.55
B.ARENA_RADIUS = 44
B.BURN = 0.06 -- phần máu tối đa mất mỗi giây khi đứng trong lửa
B.FIRES = 2 -- nhiều nhất mấy đám lửa cùng lúc, để luôn còn chỗ đứng

B.ATTACKS = {
	CanhQuat = { damage = 126, windup = 0.95, recover = 1.3, shape = "cone", range = 18, half = math.rad(62), fan = true },
	DapGoc = { damage = 116, windup = 1.05, recover = 1.4, shape = "cone", range = 13, half = math.pi, fan = true, anyDir = true, comboTo = "SongRe", comboWindup = 1.0 },
	SongRe = { damage = 110, windup = 1.15, recover = 1.3, shape = "ring", speed = 26, range = 36, inner = 9.5, anyDir = true },
	ReTroi = { damage = 128, windup = 1.2, recover = 1.4, shape = "rays", speed = 60, range = 40, half = 2, count = { 4, 5 }, burn = 6, anyDir = true },
	TanLua = { damage = 108, windup = 1.3, recover = 1.1, shape = "spots", radius = 5, extra = { 3, 4 }, burn = 5, anyDir = true },
}
B.CHOICES = {
	{ upTo = 15, CanhQuat = 3, DapGoc = 2, ReTroi = 2, TanLua = 2 },
	{ upTo = 21, CanhQuat = 1, SongRe = 3, ReTroi = 2, TanLua = 2 },
	{ upTo = 200, SongRe = 2, ReTroi = 3, TanLua = 3 },
}
B.CLOSE = 7
B.LOOK, B.DOT = 7, 9
B.MARK = { 255, 110, 40 }

return B
