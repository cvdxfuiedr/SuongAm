-- Mọi số chiến đấu của người chơi. Bảng thuần, test được bằng luau CLI. Số khởi đầu, đánh thử rồi chỉnh.
local C = {}

C.HP = 300
C.STAMINA = 100
C.REGEN = 35 -- thể lực / giây
C.REGEN_DELAY = 0.6 -- nghỉ chừng này giây sau khi tốn thể lực mới hồi
C.REGEN_GUARD_MULT = 0.4 -- đang giơ đỡ thì hồi chậm
C.WALK_SPEED = 18
C.GUARD_SPEED = 8
C.HEAL_SPEED = 6
C.RUN_SPEED = 28 -- ngoài giao tranh tự chạy nhanh, miễn phí. Đang giao tranh: giữ nút né
C.RUN_COST = 8 -- thể lực / giây khi giữ nút né: chạy nhanh lúc giao tranh, chạy bứt lúc không ai đánh
C.BURST_SPEED = 40 -- chạy bứt ngoài giao tranh. Thả nút ra thì vẫn chạy RUN_SPEED
C.RUN_AFTER = 0.5 -- đi liền chừng này giây thì chuyển sang chạy
C.COMBAT_HOLD = 4 -- trúng đòn xong chừng này giây vẫn tính là đang giao tranh

-- chỉ số cộng thêm từ cấp và đồ. Người mới = bảng này
C.MODS = { hpMax = C.HP, dmg = 1, poise = 1, stamina = 1, dodge = 1, cut = 0, heal = 0, speed = 1, souls = 1, flasks = 3, weapon = "ChuyDai" }

-- hit: giây tới lúc trúng | cancel: từ lúc này né / đỡ được | free: từ lúc này làm gì cũng được
C.LIGHT = {
	{ damage = 20, poise = 5, cost = 10, hit = 0.16, cancel = 0.24, free = 0.42 },
	{ damage = 20, poise = 5, cost = 10, hit = 0.16, cancel = 0.24, free = 0.42 },
	{ damage = 30, poise = 8, cost = 10, hit = 0.24, cancel = 0.36, free = 0.62 },
}
C.COMBO_WINDOW = 0.45 -- sau khi rảnh tay, bấm trong khoảng này thì nối đòn
C.HEAVY = { damage = 55, poise = 15, cost = 22, hit = 0.42, cancel = 0.56, free = 0.85 }
C.FINISH = { damage = 150, poise = 0, cost = 0, hit = 0.5, cancel = 1.2, free = 1.2 }
C.HEAL = { cost = 0, hit = 1.0, cancel = 1.2, free = 1.2, frac = 0.5 }
C.FLASKS = 3

C.DODGE = { cost = 20, iframe = 0.4, cancel = 0.6, free = 0.6, distance = 14 }

C.GUARD_CUT = 0.7 -- đỡ thường giảm 70%
C.GUARD_COST = 0.4 -- thể lực tốn = sát thương gốc x số này
C.SKILL_RETRY = 1.5 -- giây: kỹ năng bị chém ngắt giữa chừng thì chờ chừng này là bấm lại được
C.PARRY_WINDOW = 0.2
C.PARRY_POISE = 20
C.PARRY_RETAP = 0.5 -- bấm đỡ liên tục thì không được tính đỡ chuẩn
C.GUARDBREAK_STUN = 1.2
C.GUARDBREAK_MULT = 0.5
C.HIT_STUN = 0.35
C.HIT_INVULN = 0.5

C.TARGETS = { light = 1, heavy = 3 } -- chém trúng tối đa mấy con quái
C.RANGE = { light = 9, heavy = 10, finish = 11 } -- đo tới TÂM boss (thân boss dày 3,5)
C.FACING_DOT = 0.25

-- mạng
C.MAX_REWIND = 0.15 -- server nhận mốc giờ bấm lùi tối đa chừng này
C.MIN_GRACE = 0.1 -- chờ nút né / đỡ tới server. Đo trong Studio: bấm xong khoảng 0,03 giây là tới, để dư cho mạng chập chờn
C.SLACK = 0.04 -- bỏ qua lệch giờ nhỏ khi nối đòn
C.BUFFER = 0.25 -- client nhớ nút bấm sớm
C.ACTIONS_PER_SEC = 25
C.RESPAWN = 3

return C
