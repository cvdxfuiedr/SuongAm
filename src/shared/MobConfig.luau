-- Quái ban ngày: mọi số. Thời gian tính bằng giây, khoảng cách bằng stud, đo từ TÂM quái (trừ khi ghi khác).
local M = {}

M.KINDS = {
	LinhDaoNgu = {
		hp = 90, poise = 20, radius = 1.5, height = 6,
		walk = 5, run = 13, strafe = 5.5, turn = math.rad(300),
		sight = 46, ring = 10.5, close = 5.4, startAt = 7, -- ring: vờn ở khoảng này khi chưa tới lượt | close: áp sát tới đây | startAt: gần chừng này thì ra đòn
		cool = { 1.6, 3.0 }, -- nghỉ giữa 2 lượt đánh
		flinch = 0.35, flinchEvery = 1.5, armor = 8, -- đang vung thì chỉ đòn trừ trụ từ armor trở lên mới ngắt được
		attacks = { ChemDon = 3, ChemDoi = 2 },
	},
	ChoTro = {
		hp = 45, poise = 12, radius = 1.6, height = 3.2,
		walk = 6, run = 24, strafe = 11, turn = math.rad(520),
		sight = 52, ring = 12.5, close = 9.5, startAt = 13,
		cool = { 2.0, 3.6 },
		flinch = 0.45, flinchEvery = 0.9, armor = 5,
		attacks = { Can = 1 },
	},
	XaThu = {
		hp = 60, poise = 14, radius = 1.4, height = 6, ranged = true,
		walk = 5, run = 12, strafe = 4, back = 9.5, turn = math.rad(260),
		sight = 62, ring = 30, near = 14, far = 44, startAt = 52, -- near: gần hơn thì lùi | far: xa hơn thì tiến
		backFor = 1.6, -- lùi liền tối đa chừng này rồi phải đứng lại, không thì đuổi mãi không tới
		cool = { 2.4, 3.8 },
		flinch = 0.45, flinchEvery = 1.0, armor = 5,
		attacks = { BanNo = 1 },
	},

	-- Kẻ canh mộ, kẻ săn: gọi riêng bằng Mobs.spawn, không ở trại nào.
	-- big: đứng vững, kỹ năng làm choáng chỉ trừ điểm trụ | ten: tên trên đầu | team: máu theo số người (thay cho M.TEAM.hp) | dmg: nhân vào mọi đòn
	-- Búa: chậm, nặng, đòn rộng. Đứng xa thì nó húc vai tới
	CanhMoBua = {
		big = true, ten = "Q_CanhMoBua", hp = 940, dmg = 1.45, poise = 84, radius = 2.3, height = 8.6, team = { 1, 1.9, 2.65 },
		walk = 5, run = 12.5, strafe = 4, turn = math.rad(210),
		sight = 60, ring = 12, close = 6.6, startAt = 9.5,
		cool = { 0.7, 1.4 },
		flinch = 0.3, flinchEvery = 7, armor = 99,
		attacks = { BuaBo = 3, BuaQuet = 3, BuaDat = 2, BuaHuc = 3 },
	},
	-- Kiếm: nhanh, chém chuỗi 3 đòn, biết giơ kiếm gạt đòn nhẹ từ phía trước (đòn nặng thì phá được)
	CanhMoKiem = {
		big = true, ten = "Q_CanhMoKiem", hp = 790, dmg = 1.45, poise = 66, radius = 1.8, height = 7.6, team = { 1, 2.1, 2.9 },
		walk = 6, run = 19, strafe = 8, turn = math.rad(420),
		sight = 60, ring = 11, close = 5.6, startAt = 7.6,
		cool = { 0.9, 1.8 },
		flinch = 0.3, flinchEvery = 6, armor = 30,
		block = { chance = 0.3, secs = 0.55, every = 5, heavy = 11, near = 16, cut = 0.6 }, -- đòn trừ trụ từ heavy trở lên, hoặc đánh từ xa hơn near (tên bay), thì không gạt được
		attacks = { KiemChem = 4, KiemXoay = 2, KiemLao = 3 },
	},
	-- Đèn: giữ khoảng cách, thả lửa xuống chân người. Áp sát thì nó quạt đèn rồi lùi
	CanhMoDen = {
		big = true, ten = "Q_CanhMoDen", hp = 900, dmg = 1.4, poise = 60, radius = 1.8, height = 8, team = { 1, 2.1, 2.75 }, ranged = true,
		walk = 5, run = 13, strafe = 5, back = 9.5, turn = math.rad(280),
		sight = 64, ring = 20, near = 13, far = 32, close = 5, startAt = 46,
		backFor = 1.4,
		cool = { 0.9, 1.6 },
		flinch = 0.35, flinchEvery = 5, armor = 14,
		attacks = { DenRoi = 4, DenCau = 3, DenQuat = 5 },
	},
	-- Kẻ săn (sự kiện): bám đúng 1 người, nhanh
	KeSan = {
		big = true, ten = "Q_KeSan", hp = 900, dmg = 1.4, poise = 64, radius = 1.8, height = 7.8, team = { 1, 1.9, 2.8 },
		walk = 8, run = 21.5, strafe = 8, turn = math.rad(400),
		sight = 80, ring = 11, close = 5.8, startAt = 8,
		cool = { 0.8, 1.6 },
		flinch = 0.3, flinchEvery = 6, armor = 30,
		attacks = { SanChem = 4, SanVong = 2, SanLao = 3 },
	},
}
M.ORDER = { "LinhDaoNgu", "ChoTro", "XaThu", "CanhMoBua", "CanhMoKiem", "CanhMoDen", "KeSan" } -- thứ tự gửi qua mạng

-- shape: cone chém quạt (half = pi là cả vòng quanh mình, có vòng báo) | dash lao cả thân | arrow bay thẳng | lua thả lửa xuống đất.
-- windup: báo trước. step: vừa vung vừa bước tới. from, to: chỉ dùng khi người ở trong khoảng này (không ghi: 0 tới startAt). every: dùng xong thì nghỉ đòn này chừng ấy giây
-- lua: spots chỗ rơi, range bán kính, fall giây từ lúc hiện vòng tới lúc nổ, gap chỗ sau trễ hơn chỗ trước
M.ATTACKS = {
	ChemDon = { damage = 24, windup = 0.7, recover = 0.8, shape = "cone", range = 8.2, half = math.rad(50), step = 5 },
	ChemDoi = { damage = 18, windup = 0.62, recover = 0.3, shape = "cone", range = 8.2, half = math.rad(55), step = 5, next = "ChemHai" },
	ChemHai = { damage = 22, windup = 0.52, recover = 1.0, shape = "cone", range = 8.4, half = math.rad(50), step = 7 },
	BoManh = { damage = 38, windup = 1.05, recover = 1.3, shape = "cone", range = 9.2, half = math.rad(34), step = 4 },
	Can = { damage = 18, windup = 0.6, recover = 0.7, shape = "dash", range = 14, half = 1.9, speed = 38, front = 2.8, tail = 1.2 },
	BanNo = { damage = 22, windup = 1.0, recover = 0.7, shape = "arrow", range = 75, half = 1.5, speed = 72, front = 1.2, tail = 1.2 },

	BuaBo = { damage = 38, windup = 1.05, recover = 1.25, shape = "cone", range = 11.5, half = math.rad(30), step = 4 },
	BuaQuet = { damage = 28, windup = 0.85, recover = 0.95, shape = "cone", range = 11, half = math.rad(80), step = 3 },
	BuaDat = { damage = 34, windup = 1.25, recover = 1.4, shape = "cone", range = 13, half = math.pi },
	BuaHuc = { damage = 24, windup = 0.8, recover = 1.0, shape = "dash", range = 22, half = 2.6, speed = 34, front = 3.2, tail = 1.6, from = 12, to = 24, every = 5 },

	KiemChem = { damage = 20, windup = 0.62, recover = 0.2, shape = "cone", range = 9, half = math.rad(55), step = 8, next = "KiemTra" },
	KiemTra = { damage = 20, windup = 0.6, recover = 0.3, shape = "cone", range = 9.2, half = math.rad(60), step = 8, next = "KiemDam" },
	KiemDam = { damage = 26, windup = 0.66, recover = 1.6, shape = "dash", range = 11, half = 1.7, speed = 42, front = 3.4, tail = 1.4 },
	KiemXoay = { damage = 24, windup = 0.85, recover = 1.3, shape = "cone", range = 10, half = math.pi },
	KiemLao = { damage = 26, windup = 0.7, recover = 1.2, shape = "dash", range = 20, half = 1.8, speed = 44, front = 3.4, tail = 1.4, from = 11, to = 24, every = 4 },

	DenRoi = { damage = 26, windup = 0.7, recover = 0.8, shape = "lua", range = 5.5, spots = 3, fall = 0.95, gap = 0.32 },
	DenCau = { damage = 24, windup = 0.85, recover = 0.7, shape = "arrow", range = 60, half = 1.7, speed = 46, front = 1.4, tail = 1.4, from = 9 },
	DenQuat = { damage = 24, windup = 0.72, recover = 0.8, shape = "cone", range = 10, half = math.rad(75), step = 2, to = 9 },

	SanChem = { damage = 22, windup = 0.62, recover = 0.7, shape = "cone", range = 9.4, half = math.rad(60), step = 8 },
	SanVong = { damage = 26, windup = 0.9, recover = 1.0, shape = "cone", range = 10.5, half = math.pi },
	SanLao = { damage = 26, windup = 0.72, recover = 0.9, shape = "dash", range = 24, half = 1.9, speed = 46, front = 3.2, tail = 1.4, from = 11, to = 28, every = 3.5 },
}
M.MIN_WINDUP = 0.5
M.LOCK = 0.18 -- trước lúc trúng chừng này thì thôi xoay theo người
M.LEAD = 0.45 -- xạ thủ ngắm đón đầu bao nhiêu phần

-- đội trưởng = LinhDaoNgu bản tinh nhuệ
M.ELITE = {
	scale = 1.3, reach = 1.2, hp = 3.7, poise = 3, dmg = 1.3,
	attacks = { ChemDon = 2, ChemDoi = 2, BoManh = 3 },
	flinch = 0.25, flinchEvery = 5, armor = 15,
}

M.BAC = { hp = { 1, 1.3, 1.65 }, dmg = { 1, 1.12, 1.25 } } -- theo bậc trại
M.TEAM = { hp = { 1, 1.3, 1.6 }, dmg = { 1, 1.05, 1.1 } } -- theo số người trong đội

M.DAY = { hp = { 1, 1.15 }, dmg = { 1, 1.1 } } -- ngày 2 trâu, đau thêm (ngoài việc lên 1 bậc)

M.BIG_STAGGER = 3 -- kẻ canh mộ, kẻ săn choáng lâu hơn một chút: đáng công phá thế
M.STAGGER = 2.5
M.STAGGER_MULT = 1.5 -- choáng thì ăn thêm 50%
M.POISE_REGEN = 4
M.POISE_DELAY = 5
M.PARRY_POISE = 20

-- vé đánh vào cùng 1 người
M.MELEE_SLOTS = 2
M.RANGED_SLOTS = 1
M.SLOT_GAP = 1.35 -- 2 đòn vào cùng 1 người bắt đầu cách nhau ít nhất chừng này
M.SLOT_HOLD = 3 -- có vé mà chừng này giây chưa đánh được thì trả vé

-- phát hiện
M.HEAR = 15 -- gần chừng này thì quay lưng cũng biết
M.VIEW = math.rad(75) -- nửa góc nhìn
M.CALL = 45 -- gọi đồng bọn cùng trại
M.SENSE_EVERY = 0.3
M.EYE_UP = 14 -- chênh cao hơn chừng này thì không thấy
M.LEASH = 90 -- xa trại quá thì bỏ
M.LOSE = 80 -- mục tiêu xa quá thì bỏ
M.HOME_SPEED = 20
M.HOME_REGEN = 0.35 -- phần máu hồi mỗi giây lúc chạy về
M.HOME_MAX = 15 -- chạy về lâu hơn chừng này (kẹt) thì đưa thẳng về
M.WANDER = 9
M.ENGAGE = 26 -- quái đang nhắm mình mà gần hơn chừng này thì tính là đang giao tranh (thôi tự chạy nhanh)

-- nhịp tính
M.AWAKE = 160 -- có người trong khoảng này mới tính
M.MAX_AWAKE = 25
M.MAX_TOTAL = 60
M.PICK_EVERY = 0.4
M.MAX_DT = 0.1
M.PROBE = 2.4 -- mỗi lần dò tường + mặt đất thì đi được chừng này rồi dò lại
M.CLIMB = 1 -- dốc tối đa: lên 1 stud mỗi stud đi ngang
M.DROP = 7
M.GAP = 0.8 -- khoảng hở giữa 2 thân quái

-- mạng
M.SEND_EVERY = 1 / 12
M.SEND_RANGE = 200
M.TIN, M.NHIP = "QuaiTin", "QuaiNhip" -- tên remote trong ReplicatedStorage.Mang

return M
