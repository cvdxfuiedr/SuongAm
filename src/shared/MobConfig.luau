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

	-- ===== bước 9: 3 đội quân ở sân lâu đài. Đau hơn hẳn quái ngoài map: cấp 1 vào là chết nhanh. own: bản đội trưởng vẫn dùng đòn của mình =====
	-- Hiệp sĩ sắt: chậm, biết giơ khiên gạt đòn nhẹ
	HiepSiSat = {
		own = true, hp = 150, dmg = 1.55, poise = 30, radius = 1.7, height = 6.8,
		walk = 5, run = 14, strafe = 5, turn = math.rad(300),
		sight = 50, ring = 11, close = 5.4, startAt = 8,
		cool = { 1.4, 2.6 },
		flinch = 0.3, flinchEvery = 2.5, armor = 14,
		block = { chance = 0.22, secs = 0.6, every = 5, heavy = 11, near = 16, cut = 0.6 },
		attacks = { SatChem = 3, SatHat = 2 },
	},
	-- Kẻ ném vạc: to xác, đứng xa quăng vạc than, áp sát thì nó đập
	KeNemVac = {
		own = true, hp = 230, dmg = 1.5, poise = 40, radius = 2.2, height = 8.2, ranged = true,
		walk = 4, run = 10, strafe = 3, back = 5, turn = math.rad(200),
		sight = 64, ring = 26, near = 9, far = 42, close = 6, startAt = 48,
		backFor = 0.8,
		cool = { 2.2, 3.6 },
		flinch = 0.35, flinchEvery = 3.5, armor = 14,
		attacks = { VacNem = 3, VacDap = 6 },
	},
	-- Vệ binh lễ: nhanh, giáo dài, đâm từ xa
	VeBinhLe = {
		own = true, hp = 120, dmg = 1.5, poise = 22, radius = 1.5, height = 7,
		walk = 6, run = 18, strafe = 8, turn = math.rad(420),
		sight = 56, ring = 13, close = 6.5, startAt = 13,
		cool = { 1.5, 2.8 },
		flinch = 0.35, flinchEvery = 1.8, armor = 9,
		attacks = { LeDam = 3, LeQuet = 2 },
	},

	-- ===== hai lính thêm cho Map 1 =====
	-- Lính Khiên Tháp: khiên luôn che kín phía trước. Vòng ra sau lưng, đánh nặng hoặc chờ nó vừa đánh hụt. luon: lúc nào đi, đứng cũng đang che (góc goc mỗi bên), không cần bốc
	LinhKhienThap = {
		own = true, hp = 95, dmg = 1, poise = 26, radius = 1.8, height = 6.8,
		walk = 4, run = 10, strafe = 3.5, turn = math.rad(125),
		sight = 46, ring = 9.5, close = 5.2, startAt = 7.6,
		cool = { 2.0, 3.4 },
		flinch = 0.6, flinchEvery = 1.4, armor = 11,
		block = { luon = true, goc = math.rad(75), secs = 0.35, heavy = 11, cut = 0.85 },
		attacks = { SatChem = 3, SatHat = 2 },
	},
	-- Kẻ Thổi Kèn: yếu, giữ khoảng cách. Thấy người thì đưa kèn lên miệng, thổi xong là lính quanh đó kéo tới. Trúng một đòn lúc đang thổi là đứt
	KeThoiKen = {
		own = true, hp = 42, dmg = 0.7, poise = 10, radius = 1.4, height = 6, ranged = true,
		walk = 5, run = 12, strafe = 5, back = 9, turn = math.rad(300),
		sight = 56, ring = 22, near = 12, far = 34, startAt = 44, close = 5, chem = 7,
		backFor = 1.2,
		cool = { 1.6, 2.6 },
		flinch = 0.5, flinchEvery = 0.6, armor = 3,
		attacks = { ThoiKen = 40, KenGo = 1 },
	},

	-- Quạ Chân Sắt (Map 1): bổ nhào xuyên qua người, đáp xuống thở một nhịp rồi bay lùi ra xa. Đánh nó lúc vừa đáp. Mốc trại ghi số con ở thuộc tính Qua.
	-- SỐ TẠM, bên code chưa duyệt. ranged: dùng vé của xạ thủ, nên không bổ cùng lúc với tên bắn. Bay chỉ là hình: vẫn đi trên mặt đất, không bay qua tường
	QuaChanSat = {
		hp = 55, poise = 12, radius = 1.5, height = 5, ranged = true,
		walk = 6, run = 17, strafe = 7, back = 17, turn = math.rad(320),
		sight = 58, ring = 18, near = 12, far = 21, startAt = 21,
		backFor = 1.3,
		cool = { 2.0, 3.4 },
		flinch = 0.45, flinchEvery = 0.9, armor = 5,
		attacks = { QuaBo = 1 },
	},

	-- ===== bốn quái Rừng Tro Tàn (Map 2), SỐ TẠM chưa duyệt. Luật: docs/map2-net-rieng.md. own: bản đội trưởng vẫn dùng đòn của mình =====
	-- Gốc Cây Rình: đứng im như gốc cây, ai lại gần sight stud mới vồ. rinh: không đi dạo, không nghe đồng bọn gọi
	GocCayRinh = {
		own = true, rinh = true, hp = 105, dmg = 1.1, poise = 24, radius = 1.8, height = 7,
		walk = 3, run = 13, strafe = 4, turn = math.rad(300),
		sight = 13, ring = 11, close = 5, startAt = 14,
		cool = { 1.5, 2.8 },
		flinch = 0.4, flinchEvery = 1.8, armor = 9,
		attacks = { GocVo = 3, GocQuet = 2 },
	},
	-- Nai Sọ: húc từ xa, đâm vào cây hay tường thì choáng (truCay ở đòn NaiHuc). Đứng sau lưng thì bị đá hậu
	NaiSo = {
		own = true, hp = 125, dmg = 1.15, poise = 28, radius = 2.2, height = 7,
		walk = 6, run = 19, strafe = 7, turn = math.rad(230),
		sight = 64, ring = 21, close = 5.5, startAt = 34,
		cool = { 1.8, 3.2 },
		flinch = 0.35, flinchEvery = 2.2, armor = 11,
		attacks = { NaiHuc = 4, NaiHat = 2, NaiDa = 6 },
	},
	-- Thợ Đốt Than: chậm. no: gục xuống thì nổ sau secs giây, có vòng báo, dính cả quái. Mắt Than vùng đó dập rồi thì không nổ
	ThoDotThan = {
		own = true, hp = 120, dmg = 1.15, poise = 28, radius = 1.8, height = 7,
		walk = 4, run = 10, strafe = 4, turn = math.rad(240),
		sight = 48, ring = 12, close = 6, startAt = 18,
		cool = { 1.6, 3.0 },
		flinch = 0.35, flinchEvery = 2.2, armor = 10,
		no = { secs = 1.3, range = 8.5, damage = 30, quai = 60 },
		attacks = { ThanBo = 3, ThanHat = 3 },
	},
	-- Kẻ Gài Bẫy: bị áp sát thì vừa lùi vừa thả bẫy. bay: every giây một cái, nhiều nhất max cái, len giây mới há răng, song giây thì rỉ mất, r tầm sập,
	-- damage + chân người chậm cham giây, quái dính thì kẹt quai giây
	KeGaiBay = {
		own = true, hp = 80, dmg = 1, poise = 18, radius = 1.5, height = 6, ranged = true,
		walk = 5, run = 13, strafe = 6, back = 11, turn = math.rad(300),
		sight = 56, ring = 14, near = 8, far = 12, close = 6, startAt = 11.5,
		backFor = 1.5,
		cool = { 2.0, 3.4 },
		flinch = 0.45, flinchEvery = 1.2, armor = 6,
		bay = { every = 2.6, max = 3, len = 0.8, song = 22, r = 1.7, damage = 18, cham = 2.5, quai = 3 },
		attacks = { BayMoc = 3, BayQuet = 2 },
	},

	-- Thợ Rừng Ném Rìu: đứng xa ném rìu bay thẳng, nấp sau cây là thoát. Áp sát thì nó chém một nhát rồi lùi
	ThoNemRiu = {
		own = true, hp = 100, dmg = 1.1, poise = 24, radius = 1.7, height = 7.4, ranged = true,
		walk = 5, run = 13, strafe = 5, back = 10, turn = math.rad(280),
		sight = 64, ring = 24, near = 9, far = 38, close = 5, startAt = 44,
		backFor = 1.1, chem = 8, -- chem: người vào gần chừng này mà đang rảnh tay thì chém trước, chém xong mới lùi
		cool = { 2.0, 3.4 },
		flinch = 0.4, flinchEvery = 1.8, armor = 9,
		attacks = { RiuNem = 3, RiuChem = 5 },
	},
	-- Rết Rễ: nhỏ, đi bầy, chôn mình dưới khe rễ. rinh + nghe: nằm im nhưng đồng bọn gọi thì cũng chui lên
	RetRe = {
		own = true, thu = true, rinh = true, nghe = true, hp = 42, dmg = 0.85, poise = 8, radius = 1.6, height = 2.6,
		walk = 5, run = 18, strafe = 9, turn = math.rad(480),
		sight = 22, ring = 10, close = 5, startAt = 10,
		cool = { 1.5, 3.0 },
		flinch = 0.45, flinchEvery = 0.7, armor = 4,
		attacks = { RetPhong = 1 },
	},
	-- Gấu Than: to, trâu, mỗi trại một con. hong: đánh vào hông trái cháy (góc từ tu tới den, tính từ mặt sang trái) thì đau gấp k.
	-- ruong: hạ được thì ai ở gần cũng có một vũ khí
	GauThan = {
		own = true, thu = true, ruong = true, hp = 430, dmg = 1.3, poise = 60, radius = 2.8, height = 8.4,
		walk = 4, run = 15, strafe = 4, turn = math.rad(170),
		sight = 50, ring = 13, close = 6.5, startAt = 24,
		cool = { 1.4, 2.5 },
		flinch = 0.3, flinchEvery = 5, armor = 24,
		hong = { tu = math.rad(35), den = math.rad(145), k = 1.4 },
		attacks = { GauGiang = 4, GauTat = 3, GauLao = 3 },
	},

	-- ===== boss nhỏ Rừng Tro Tàn, SỐ TẠM =====
	-- Bà Mối Tổ Quạ: gọi ba con quạ lao lần lượt, quật lồng chim, buộc tơ hồng vào một người. Chạy ra xa quá dut stud thì tơ đứt
	BaMoiToQua = {
		big = true, ten = "Q_BaMoiToQua", hp = 1650, dmg = 1.6, poise = 74, radius = 2.1, height = 12.4, team = { 1, 2, 2.75 }, ranged = true,
		walk = 5, run = 14, strafe = 6, back = 10, turn = math.rad(300),
		sight = 62, ring = 20, near = 11, far = 32, close = 6, startAt = 44,
		backFor = 1.3,
		cool = { 0.9, 1.7 },
		flinch = 0.35, flinchEvery = 6, armor = 18,
		attacks = { MoiGoi = 4, MoiTo = 3, MoiLong = 6 },
	},
	-- Lợn Than: húc rất xa, đâm vào tường hay cây thì choáng 3 giây. Hất nanh chỉ bên trái, đứng bên nanh gãy (phải nó) thì không trúng
	LonThan = {
		big = true, thu = true, ten = "Q_LonThan", hp = 1550, dmg = 1.55, poise = 90, radius = 3.2, height = 8.5, team = { 1, 1.95, 2.75 },
		walk = 5, run = 17, strafe = 6, turn = math.rad(190),
		sight = 58, ring = 16, close = 8, startAt = 40,
		cool = { 0.9, 1.7 },
		flinch = 0.3, flinchEvery = 8, armor = 60,
		sot = { phan = { "NanhTrai" }, truoc = true, mau = 0.15, khuyu = 2, bot = 1, dom = 0 }, -- đánh vào đầu đủ 15% máu thì gãy nanh, hết đòn hất nanh
		attacks = { LonHuc = 4, LonHat = 4, LonRung = 3 },
	},
	-- Thợ Săn Cụt Sừng: bắn từ xa, bị áp sát thì thả bẫy rồi nhảy sang chỗ khác (doi: every giây một lần, khi người vào trong gan, nhảy cách chỗ canh xa stud).
	-- bay.chu: bẫy của mình mình cũng dính, nên dụ được nó lùi vào
	ThoSanCutSung = {
		big = true, ten = "Q_ThoSanCutSung", hp = 1600, dmg = 1.5, poise = 76, radius = 2, height = 9.8, team = { 1, 2, 2.8 }, ranged = true,
		walk = 6, run = 16, strafe = 8, back = 11, turn = math.rad(320),
		sight = 70, ring = 26, near = 13, far = 40, close = 6, startAt = 54,
		backFor = 1.8,
		cool = { 0.9, 1.7 },
		flinch = 0.35, flinchEvery = 6, armor = 18,
		bay = { every = 3, max = 4, len = 0.8, song = 26, r = 1.8, damage = 20, cham = 2.5, quai = 3, chu = true },
		doi = { every = 11, gan = 10, xa = 24 },
		sot = { phan = { "GacTrai" }, truoc = true, mau = 0.15, khuyu = 2, bot = 1, dom = 0 }, -- gãy gạc thì hết bắn ba tên
		attacks = { CungManh = 4, CungBa = 3, CungQuet = 6 },
	},
	-- Người Gánh Than: chậm, đòn nặng. sot: đánh vào lưng đủ mau phần máu thì vỡ một sọt: nó khuỵu xuống, bớt đau, nhưng than cháy trên sân.
	-- Hết sọt thì hết đòn quật (can = "sot" ở đòn)
	NguoiGanhThan = {
		big = true, ten = "Q_NguoiGanhThan", hp = 2000, dmg = 1.45, poise = 105, radius = 3, height = 12.5, team = { 1, 1.9, 2.65 },
		walk = 4, run = 11, strafe = 3, turn = math.rad(135),
		sight = 56, ring = 14, close = 8, startAt = 26,
		cool = { 0.9, 1.7 },
		flinch = 0.3, flinchEvery = 9, armor = 99,
		sot = { phan = { "SotPhai", "SotTrai" }, mau = 0.1, khuyu = 2.5, bot = 0.85, dom = 3, r = 5, xa = 9, nhip = 1.2, lan = 7, damage = 18 },
		attacks = { GanhBo = 4, GanhXuc = 3, GanhQuat = 4 },
	},

	-- ===== boss ngoài map: đứng giữa đồng, đánh một mình được. Mỗi con một kiểu đòn phải đọc =====
	-- Khổng lồ đá: rất chậm, nện đất ra sóng phải NHẢY hoặc né qua, quăng đá khi đứng xa
	KhongLoDa = {
		big = true, ten = "Q_KhongLoDa", hp = 2050, dmg = 1.4, poise = 110, radius = 3.4, height = 12.5, team = { 1, 1.85, 2.6 },
		walk = 4, run = 11, strafe = 3, turn = math.rad(150),
		sight = 52, ring = 14, close = 8, startAt = 30,
		cool = { 0.9, 1.7 },
		flinch = 0.3, flinchEvery = 9, armor = 99,
		attacks = { DaNen = 3, DaQuet = 4, DaNem = 3, DaDam = 4 },
	},
	-- Sói đầu đàn: vồ liền 3 cú, mỗi cú có vạch báo dưới đất, hụt cú cuối thì nó thở dốc
	SoiXam = {
		big = true, thu = true, ten = "Q_SoiXam", hp = 1500, dmg = 1.35, poise = 76, radius = 2.6, height = 6.4, team = { 1, 2, 2.8 },
		walk = 7, run = 26, strafe = 13, turn = math.rad(420),
		sight = 60, ring = 15, close = 8, startAt = 22,
		cool = { 0.8, 1.6 },
		flinch = 0.3, flinchEvery = 7, armor = 40,
		attacks = { SoiVo = 4, SoiVay = 3, SoiGam = 2 },
	},
	-- Phù thủy tro: đứng xa, bắn chùm 5 cầu lửa có khe để lách, thả mưa tro
	PhuThuyTro = {
		big = true, ten = "Q_PhuThuyTro", hp = 1750, dmg = 1.65, poise = 70, radius = 1.9, height = 8.4, team = { 1, 2, 2.75 }, ranged = true,
		walk = 5, run = 13, strafe = 6, back = 10, turn = math.rad(300),
		sight = 66, ring = 24, near = 14, far = 38, close = 5, startAt = 50,
		backFor = 1.5,
		cool = { 1.0, 1.8 },
		flinch = 0.35, flinchEvery = 5, armor = 14,
		attacks = { TroChum = 4, TroMua = 3, TroDay = 6 },
	},
	-- Kỵ sĩ mất ngựa: lao giáo rất xa theo đường thẳng, lại gần thì quét vòng và đâm chuỗi
	KySiGiao = {
		big = true, ten = "Q_KySiGiao", hp = 1550, dmg = 1.5, poise = 80, radius = 2, height = 8.6, team = { 1, 2, 2.8 },
		walk = 6, run = 19, strafe = 7, turn = math.rad(360),
		sight = 60, ring = 14, close = 7, startAt = 10.5,
		cool = { 0.8, 1.6 },
		flinch = 0.3, flinchEvery = 7, armor = 40,
		attacks = { GiaoPhong = 4, GiaoQuet = 3, GiaoDam = 4 },
	},

	-- ===== boss vừa trong hầm lâu đài =====
	-- Đồ tể: áp sát chém 3 nhát móc, chỗ hẹp vẫn né được
	DoTe = {
		big = true, ten = "Q_DoTe", hp = 1600, dmg = 1.95, poise = 88, radius = 2.4, height = 8.8, team = { 1, 1.95, 2.7 },
		walk = 5, run = 15, strafe = 5, turn = math.rad(260),
		sight = 56, ring = 12, close = 6.4, startAt = 9.5,
		cool = { 0.7, 1.4 },
		flinch = 0.3, flinchEvery = 7, armor = 60,
		attacks = { TeChat = 4, TeBo = 2, TeHuc = 3 },
	},
	-- Cai ngục xích: quật xích một vòng rộng, sóng xích chạy dưới đất
	CaiNgucXich = {
		big = true, ten = "Q_CaiNgucXich", hp = 1750, dmg = 2.2, poise = 88, radius = 2.1, height = 8.4, team = { 1, 2, 2.75 },
		walk = 5, run = 14, strafe = 6, turn = math.rad(280),
		sight = 60, ring = 14, close = 8, startAt = 22,
		cool = { 0.8, 1.5 },
		flinch = 0.3, flinchEvery = 6, armor = 40,
		attacks = { XichQuat = 4, XichVong = 2, XichSong = 3, XichPhong = 3 },
	},

	-- ===== boss lớn trên nóc lâu đài =====
	VuaGiaSat = {
		big = true, ten = "Q_VuaGiaSat", hp = 2400, dmg = 1.95, poise = 109, radius = 2.4, height = 10, team = { 1, 2, 2.85 },
		walk = 6, run = 19, strafe = 7, turn = math.rad(380),
		sight = 70, ring = 13, close = 6.6, startAt = 10,
		cool = { 0.7, 1.4 },
		flinch = 0.25, flinchEvery = 9, armor = 60,
		block = { chance = 0.25, secs = 0.55, every = 6, heavy = 11, near = 16, cut = 0.6 },
		attacks = { VuaChem = 4, VuaNen = 2, VuaLao = 3, VuaXoay = 2 },
	},
	DaiTuTe = {
		big = true, ten = "Q_DaiTuTe", hp = 2900, dmg = 2.2, poise = 104, radius = 2.2, height = 10, team = { 1, 2.05, 2.85 }, ranged = true,
		walk = 5, run = 14, strafe = 6, back = 10, turn = math.rad(300),
		sight = 70, ring = 22, near = 13, far = 34, close = 5, startAt = 48,
		backFor = 1.3,
		cool = { 0.8, 1.5 },
		flinch = 0.3, flinchEvery = 7, armor = 20,
		attacks = { LeChum = 4, LeMua = 3, LeSong = 3, LeGay = 6 },
	},

	-- ===== tám quái Đầm Chuông Chìm (Map 3; con thứ tám là Xạ Thủ), SỐ TẠM. Hình và gợi ý: docs/map3-quai-boss.md =====
	-- Đỉa Bùn: đi bầy, nằm dưới bùn chờ, một con thấy người thì cả bầy trồi lên
	DiaBun = {
		own = true, thu = true, rinh = true, nghe = true, hp = 44, dmg = 0.85, poise = 8, radius = 1.5, height = 3.5,
		walk = 5, run = 17, strafe = 8, turn = math.rad(460),
		sight = 22, ring = 10, close = 5, startAt = 10,
		cool = { 1.6, 3.1 },
		flinch = 0.45, flinchEvery = 0.7, armor = 4,
		attacks = { DiaPhong = 1 },
	},
	-- Kẻ Thổi Phi Tiêu: tên nhẹ, trúng ba lần gần nhau mới ngấm độc (tich ở đòn). Áp sát thì yếu
	KeThoiPhiTieu = {
		own = true, hp = 62, dmg = 1, poise = 12, radius = 1.4, height = 6.5, ranged = true,
		walk = 5, run = 12, strafe = 5, back = 9, turn = math.rad(260),
		sight = 62, ring = 26, near = 12, far = 40, startAt = 48,
		backFor = 1.4,
		deu = 1.1, tha = true, -- deu: hai con cùng trại bắt đầu thổi cách nhau ít nhất chừng này, dù nhắm hai người khác nhau | tha: người bị nhắm gục giữa chừng thì bỏ phát đó
		cool = { 1.8, 3.0 },
		flinch = 0.5, flinchEvery = 0.9, armor = 4,
		attacks = { ThoiTieu = 1 },
	},
	-- Nấm Đi Bộ: chậm. Gục thì để lại đám bào tử, dính cả quái khác (no.lan nhịp, cách nhau nhip giây)
	NamDiBo = {
		own = true, hp = 112, dmg = 1.05, poise = 26, radius = 1.9, height = 7,
		walk = 3, run = 9, strafe = 3, turn = math.rad(220),
		sight = 40, ring = 11, close = 5.4, startAt = 8,
		cool = { 1.5, 2.8 },
		flinch = 0.35, flinchEvery = 2, armor = 10,
		no = { secs = 1, range = 6, damage = 13, quai = 22, lan = 5, nhip = 1, hieu = "BunNo" },
		attacks = { NamVung = 1 },
	},
	-- Kẻ Giữ Cống: quay cống 3 giây thì nước xả ra thành sóng, đánh trúng lúc đang quay là đứt. lung: đánh từ sau lưng (góc từ tu) thì cửa cống đỡ
	KeGiuCong = {
		own = true, hp = 150, dmg = 1.15, poise = 34, radius = 1.8, height = 7,
		walk = 4, run = 12, strafe = 4, turn = math.rad(250),
		sight = 50, ring = 12, close = 5.6, startAt = 22,
		cool = { 1.5, 2.8 },
		flinch = 0.35, flinchEvery = 2.4, armor = 11,
		lung = { tu = math.rad(115), k = 0.35 },
		attacks = { CongVan = 3, CongXa = 4 },
	},
	-- Người Chết Đuối: nằm sấp, tới gần thì dậy. day: đứng dậy mất chừng này giây, lúc đó chưa đánh
	NguoiChetDuoi = {
		own = true, rinh = true, day = 1.2, hp = 98, dmg = 1.1, poise = 20, radius = 1.6, height = 6.5,
		walk = 3, run = 13, strafe = 4, turn = math.rad(280),
		sight = 17, ring = 11, close = 5, startAt = 11,
		cool = { 1.5, 2.8 },
		flinch = 0.4, flinchEvery = 1.6, armor = 8,
		attacks = { DuoiVo = 1 },
	},
	-- Cua Mang Mộ: rụt vào mai 2 giây, đòn nhẹ từ phía trước gần như không ăn. Đánh nặng hoặc vòng ra sau
	CuaMangMo = {
		own = true, thu = true, hp = 330, dmg = 1.3, poise = 54, radius = 2.8, height = 4.5,
		walk = 4, run = 12, strafe = 6, turn = math.rad(150),
		sight = 46, ring = 12, close = 6, startAt = 8.5,
		cool = { 1.4, 2.6 },
		flinch = 0.3, flinchEvery = 5, armor = 22,
		block = { chance = 0.5, secs = 2, every = 6, heavy = 12, near = 14, cut = 0.8 },
		attacks = { CuaKep = 3, CuaGat = 2 },
	},
	-- Lính Chèo Thuyền: quét mái chèo đẩy người lùi (day ở đòn)
	LinhCheoThuyen = {
		own = true, hp = 108, dmg = 1.05, poise = 24, radius = 1.6, height = 7,
		walk = 5, run = 13, strafe = 5, turn = math.rad(300),
		sight = 50, ring = 12, close = 6, startAt = 9,
		cool = { 1.6, 2.9 },
		flinch = 0.35, flinchEvery = 1.8, armor = 9,
		attacks = { CheoQuet = 3, CheoBo = 2 },
	},

	-- ===== boss nhỏ Đầm Chuông Chìm, SỐ TẠM =====
	-- Mụ Lưới Chìm: quăng lưới, trúng thì chân chậm. Đánh vào lưng đủ máu thì gãy một cần (SaoPhai trước): lưới thưa hơn, gãy cả hai thì hết quăng
	MuLuoiChim = {
		big = true, ten = "Q_MuLuoiChim", hp = 1200, dmg = 1.5, poise = 78, radius = 2.3, height = 9.5, team = { 1, 1.7, 2.45 },
		walk = 5, run = 14, strafe = 6, turn = math.rad(230),
		sight = 60, ring = 14, close = 7, startAt = 34,
		cool = { 0.9, 1.7 },
		flinch = 0.3, flinchEvery = 7, armor = 40,
		sot = { phan = { "SaoTrai", "SaoPhai" }, roi = true, mau = 0.1, khuyu = 2, bot = 1, dom = 0 },
		attacks = { LuoiQuang = 5, LuoiDam = 4, LuoiQuet = 3 },
	},
	-- Cá Nuốt Chuông: dai: thân dài, đánh vào đầu hay đuôi đều trúng. chuong: đánh vào sườn (góc tu tới den) can lần thì choáng, cách nhau ít nhất nghi giây; lan lượt thì chuông rơi, hết rung chuông
	CaNuotChuong = {
		big = true, thu = true, ten = "Q_CaNuotChuong", hp = 1200, dmg = 1.5, poise = 100, radius = 3.6, dai = 4.5, height = 9, team = { 1, 1.9, 2.7 },
		walk = 4, run = 14, strafe = 5, turn = math.rad(120),
		sight = 56, ring = 16, close = 9.5, startAt = 30,
		cool = { 0.9, 1.7 },
		flinch = 0.3, flinchEvery = 8, armor = 70,
		sot = { phan = { "Chuong" }, roi = true, khuyu = 3, bot = 1 },
		chuong = { tu = math.rad(45), den = math.rad(135), can = 3, choang = 3, lan = 3, nghi = 0.8 },
		attacks = { CaNuot = 4, CaLao = 3, CaDuoi = 6, CaChuong = 3 },
	},
	-- Cặp Thợ Lặn: hai người nối một ống thở (M.CAP, server/CanhGac thả cả hai, hạ đủ hai mới có thưởng). ong: đứt ống thì người nặng gục guc giây rồi đòn còn dau phần,
	-- người nhẹ chạy nhanh hơn. Ống đứt khi đánh vào bễ sau lưng người nhẹ đủ 15% máu, hoặc một người gục
	ThoLanNang = {
		big = true, ten = "Q_ThoLanNang", hp = 740, dmg = 1.5, poise = 88, radius = 2.4, height = 10.5, team = { 1, 1.95, 2.7 },
		walk = 4, run = 11, strafe = 4, turn = math.rad(170),
		sight = 56, ring = 14, close = 7, startAt = 11,
		cool = { 1.3, 2.4 },
		flinch = 0.3, flinchEvery = 7, armor = 60,
		ong = { guc = 4, dau = 0.6 },
		attacks = { LanBo = 4, LanQuet = 3 },
	},
	ThoLanNhe = {
		big = true, ten = "Q_ThoLanNhe", hp = 440, dmg = 1.25, poise = 46, radius = 2, height = 9.5, team = { 1, 1.95, 2.7 },
		walk = 6, run = 16, strafe = 7, turn = math.rad(320),
		sight = 56, ring = 13, close = 6.4, startAt = 13,
		cool = { 1.7, 2.9 },
		flinch = 0.3, flinchEvery = 5, armor = 24,
		sot = { phan = { "OngTho" }, mau = 0.15, khuyu = 1, bot = 1, dom = 0 },
		ong = { nhanh = 1.25 },
		attacks = { NheDam = 4, NheQuet = 2 },
	},

	-- Bọ đeo bùa: không đánh ai, thấy người là chạy vòng quanh chỗ nó ở
	BoDeoBua = {
		flee = true, thu = true, ten = "Q_BoDeoBua", hp = 70, poise = 999, radius = 1.5, height = 3, team = { 1, 1.2, 1.4 },
		walk = 5, run = 23, strafe = 5, turn = math.rad(700),
		sight = 34, ring = 12, close = 5, startAt = 0,
		cool = { 9, 9 },
		flinch = 0.3, flinchEvery = 0.8, armor = 0,
		attacks = {},
	},
}
M.KINDS.LinhCanh = table.clone(M.KINDS.LinhDaoNgu) -- lính canh báo động (server/CoQuan): đánh như lính đao, khác hình, 1 máu, cầm tù và
M.ORDER = {
	"LinhDaoNgu", "ChoTro", "XaThu", "CanhMoBua", "CanhMoKiem", "CanhMoDen", "KeSan",
	"HiepSiSat", "KeNemVac", "VeBinhLe", "KhongLoDa", "SoiXam", "PhuThuyTro", "KySiGiao", "DoTe", "CaiNgucXich", "VuaGiaSat", "DaiTuTe", "BoDeoBua", "LinhCanh", "QuaChanSat",
	"GocCayRinh", "NaiSo", "ThoDotThan", "KeGaiBay", "LonThan", "ThoSanCutSung", "NguoiGanhThan",
	"ThoNemRiu", "RetRe", "GauThan", "BaMoiToQua",
	"DiaBun", "KeThoiPhiTieu", "NamDiBo", "KeGiuCong", "NguoiChetDuoi", "CuaMangMo", "LinhCheoThuyen", "MuLuoiChim", "CaNuotChuong", "ThoLanNang", "ThoLanNhe",
	"LinhKhienThap", "KeThoiKen",
} -- thứ tự gửi qua mạng

-- shape: cone chém quạt (half = pi là cả vòng quanh mình, có vòng báo) | dash lao cả thân | arrow bay thẳng | lua thả lửa xuống đất.
-- windup: báo trước. step: vừa vung vừa bước tới. from, to: chỉ dùng khi người ở trong khoảng này (không ghi: 0 tới startAt). every: dùng xong thì nghỉ đòn này chừng ấy giây
-- ring: sóng đất chạy ra từ chân nó tới range với tốc độ speed, nhảy lên hoặc né xuyên qua là thoát. fan (đòn arrow): bắn mấy viên một lượt, cách nhau spread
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

	-- đội quân lâu đài
	SatChem = { damage = 26, windup = 0.75, recover = 0.8, shape = "cone", range = 8.8, half = math.rad(55), step = 5 },
	-- ken: thổi xong thì lính đang nghỉ trong range stud kéo tới, mỗi con chỉ thổi trọn được một lần (can = "ken"). goi: ít hơn chừng này con nghe thấy thì có thêm lính chạy tới cho đủ
	ThoiKen = { damage = 0, windup = 2.2, recover = 0.8, shape = "ken", range = 85, every = 5, ngat = true, can = "ken", goi = 2 },
	KenGo = { damage = 18, windup = 0.65, recover = 0.8, shape = "cone", range = 7.4, half = math.rad(45), step = 4, to = 7 },
	SatHat = { damage = 22, windup = 0.62, recover = 0.35, shape = "cone", range = 8, half = math.rad(40), step = 7, next = "SatTra" },
	SatTra = { damage = 28, windup = 0.6, recover = 1.1, shape = "cone", range = 9, half = math.rad(65), step = 5 },
	VacNem = { damage = 30, windup = 0.95, recover = 1.0, shape = "lua", range = 7, spots = 1, fall = 1.05, gap = 0, from = 12 },
	VacDap = { damage = 32, windup = 1.0, recover = 1.2, shape = "cone", range = 10, half = math.rad(60), step = 2, to = 10 },
	LeDam = { damage = 24, windup = 0.7, recover = 0.9, shape = "dash", range = 15, half = 1.6, speed = 46, front = 3.2, tail = 1.2 },
	LeQuet = { damage = 22, windup = 0.72, recover = 0.8, shape = "cone", range = 10, half = math.rad(80), step = 4, to = 9 },

	QuaBo = { damage = 20, windup = 0.95, recover = 1.1, shape = "dash", range = 23, half = 1.8, speed = 46, front = 2.8, tail = 1.2 },

	-- Rừng Tro Tàn. truCay: lao trúng vật cản thì choáng chừng ấy giây | sau: đánh ra sau lưng, chỉ khi có người đứng đó | hang (đòn lua): các chỗ cháy xếp thành hàng trước mặt
	GocVo = { damage = 24, windup = 0.62, recover = 1.1, shape = "dash", range = 13, half = 1.9, speed = 38, front = 2.8, tail = 1.2 },
	GocQuet = { damage = 22, windup = 0.7, recover = 0.8, shape = "cone", range = 9.4, half = math.rad(85), step = 3, to = 9 },
	NaiHuc = { damage = 28, windup = 0.95, recover = 1.2, shape = "dash", range = 38, half = 2.1, speed = 46, front = 3.6, tail = 1.6, from = 11, to = 34, every = 4.5, truCay = 2 },
	NaiHat = { damage = 22, windup = 0.65, recover = 0.9, shape = "cone", range = 9, half = math.rad(50), step = 4, to = 9 },
	NaiDa = { damage = 26, windup = 0.6, recover = 0.9, shape = "cone", range = 9, half = math.rad(40), to = 8.5, every = 2.5, sau = true },
	ThanBo = { damage = 28, windup = 0.9, recover = 1.1, shape = "cone", range = 10.5, half = math.rad(36), step = 4, to = 10 },
	ThanHat = { damage = 22, windup = 0.8, recover = 1.1, shape = "lua", range = 4.6, spots = 3, fall = 0.7, gap = 0.22, hang = 6, from = 5, every = 4 },
	BayMoc = { damage = 22, windup = 0.72, recover = 0.9, shape = "cone", range = 12, half = math.rad(20), step = 2 },
	BayQuet = { damage = 20, windup = 0.65, recover = 0.8, shape = "cone", range = 10, half = math.rad(70), to = 9 },
	-- hinh (đòn arrow): vật bay là hình này thay cho mũi tên. xoay: vừa bay vừa quay
	RiuNem = { damage = 26, windup = 0.85, recover = 1.1, shape = "arrow", range = 62, half = 1.5, speed = 54, front = 1.4, tail = 1.4, from = 9, hinh = "RiuNem", xoay = true },
	RiuChem = { damage = 26, windup = 0.7, recover = 0.9, shape = "cone", range = 9, half = math.rad(55), step = 4, to = 8.5 },
	RetPhong = { damage = 18, windup = 0.6, recover = 0.9, shape = "dash", range = 12, half = 1.5, speed = 36, front = 2.6, tail = 1.2 },
	GauGiang = { damage = 34, windup = 1.0, recover = 1.3, shape = "cone", range = 11.5, half = math.rad(42), step = 4, to = 10.5 },
	GauTat = { damage = 26, windup = 0.75, recover = 0.9, shape = "cone", range = 10.5, half = math.rad(75), step = 3, to = 9.5 },
	GauLao = { damage = 28, windup = 0.9, recover = 1.3, shape = "dash", range = 22, half = 2.6, speed = 38, front = 3.8, tail = 1.6, from = 10, to = 24, every = 4.5 },
	MoiGoi = { damage = 22, windup = 0.95, recover = 0.12, shape = "arrow", range = 58, half = 1.5, speed = 50, front = 1.4, tail = 1.4, from = 7, hinh = "QuaChanSat", next = "MoiGoi2" },
	MoiGoi2 = { damage = 22, windup = 0.6, recover = 0.12, shape = "arrow", range = 58, half = 1.5, speed = 50, front = 1.4, tail = 1.4, hinh = "QuaChanSat", next = "MoiGoi3" },
	MoiGoi3 = { damage = 24, windup = 0.6, recover = 1.4, shape = "arrow", range = 58, half = 1.5, speed = 54, front = 1.4, tail = 1.4, hinh = "QuaChanSat" },
	MoiLong = { damage = 28, windup = 0.85, recover = 1.0, shape = "cone", range = 12.5, half = math.rad(80), step = 3, to = 11 },
	-- shape to: buộc tơ vào người trong range. secs giây sau mà chưa ra xa quá dut stud thì tơ siết: ăn đòn, chân chậm cham giây
	MoiTo = { damage = 32, windup = 1.0, recover = 0.7, shape = "to", range = 24, secs = 3, dut = 26, cham = 1.5, to = 22, every = 9 },
	-- lech: tâm quạt lệch khỏi hướng mặt (dương là bên trái) | quat (đòn lua): các chỗ cháy xòe hình quạt trước mặt | can: chỉ khi còn sọt than
	LonHuc = { damage = 30, windup = 1.05, recover = 1.4, shape = "dash", range = 42, half = 2.9, speed = 48, front = 4.4, tail = 1.8, from = 13, to = 40, every = 6.5, truCay = 3 },
	LonHat = { can = "sot", damage = 28, windup = 0.85, recover = 1.1, shape = "cone", range = 12.5, half = math.rad(62), lech = math.rad(48), step = 3, to = 12 },
	LonRung = { damage = 24, windup = 1.0, recover = 1.0, shape = "cone", range = 12, half = math.pi, to = 12, every = 4 },
	CungManh = { damage = 34, windup = 1.15, recover = 0.8, shape = "arrow", range = 80, half = 1.5, speed = 84, front = 1.6, tail = 1.6, from = 8 },
	CungBa = { can = "sot", damage = 24, windup = 0.9, recover = 0.8, shape = "arrow", range = 60, half = 1.4, speed = 62, front = 1.4, tail = 1.4, fan = 3, spread = math.rad(18), from = 6 },
	CungQuet = { damage = 24, windup = 0.7, recover = 0.8, shape = "cone", range = 10.5, half = math.rad(85), step = 3, to = 9, every = 2.5 },
	GanhBo = { damage = 36, windup = 1.05, recover = 1.4, shape = "cone", range = 14, half = math.rad(30), step = 4, to = 13 },
	GanhXuc = { damage = 26, windup = 0.95, recover = 1.0, shape = "lua", range = 5, spots = 5, fall = 0.8, gap = 0.1, quat = 14, from = 8, every = 4 },
	GanhQuat = { damage = 30, windup = 1.1, recover = 1.3, shape = "cone", range = 13.5, half = math.pi, to = 13, every = 3, can = "sot" },

	-- Đầm Chuông Chìm. cham: trúng thì chân chậm chừng ấy giây | day: đẩy lùi chừng ấy stud | tich: trúng n lần trong secs giây thì ngấm độc, mất dau máu mỗi giây trong lau giây
	-- ngat: đang vung mà trúng đòn nào cũng đứt | gay: gãy bớt bộ phận thì nghỉ đòn này lâu gấp chừng ấy | hut: lúc vung thì hút người trước mặt lại (stud mỗi giây)
	DiaPhong = { damage = 18, windup = 0.55, recover = 0.9, shape = "dash", range = 11, half = 1.5, speed = 36, front = 3.8, tail = 1.2 },
	ThoiTieu = { damage = 18, windup = 0.9, recover = 0.7, shape = "arrow", range = 70, half = 1.3, speed = 66, front = 1.2, tail = 1.2, tich = { n = 3, secs = 14, dau = 9, lau = 10 } },
	NamVung = { damage = 24, windup = 0.7, recover = 1.0, shape = "cone", range = 6.4, half = math.rad(60), step = 4, tich = { n = 2, secs = 14, dau = 9, lau = 10 } },
	CongVan = { damage = 28, windup = 0.8, recover = 1.0, shape = "cone", range = 9.6, half = math.rad(40), step = 4, to = 8.5 },
	CongXa = { damage = 20, windup = 3, recover = 1.2, shape = "ring", range = 26, speed = 18, from = 7, every = 11, ngat = true, cham = 2 },
	DuoiVo = { damage = 24, windup = 0.6, recover = 1.1, shape = "dash", range = 10.5, half = 1.8, speed = 34, front = 4.8, tail = 1.2 },
	CuaKep = { damage = 32, windup = 0.9, recover = 1.2, shape = "cone", range = 10, half = math.rad(38), step = 4 },
	CuaGat = { damage = 24, windup = 0.7, recover = 0.9, shape = "cone", range = 9.5, half = math.rad(80), step = 3 },
	CheoQuet = { damage = 20, windup = 0.8, recover = 0.9, shape = "cone", range = 10.5, half = math.rad(80), step = 4, day = 8 },
	CheoBo = { damage = 26, windup = 0.85, recover = 1.0, shape = "cone", range = 10.5, half = math.rad(30), step = 4 },
	LuoiQuang = { can = "sot", damage = 18, windup = 1.0, recover = 0.8, shape = "lua", range = 4, spots = 1, fall = 0.75, gap = 0, from = 8, every = 4.5, gay = 1.8, cham = 1.5, bay = "LuoiNem", hieu = "BunNo" },
	LuoiDam = { damage = 28, windup = 0.8, recover = 1.1, shape = "dash", range = 6, half = 1.8, speed = 40, front = 13, tail = 1.4, to = 16 },
	LuoiQuet = { damage = 26, windup = 0.85, recover = 1.0, shape = "cone", range = 15, half = math.rad(85), step = 3, to = 10.5 },
	CaNuot = { damage = 34, windup = 1.2, recover = 1.4, shape = "cone", range = 14.5, half = math.rad(34), step = 3, to = 16, hut = 6 },
	CaLao = { damage = 30, windup = 1.0, recover = 1.4, shape = "dash", range = 25, half = 3.4, speed = 42, front = 13, tail = 3, from = 14, to = 30, every = 5 },
	CaDuoi = { damage = 28, windup = 0.7, recover = 0.9, shape = "cone", range = 15, half = math.rad(50), to = 14, every = 3, sau = true },
	CaChuong = { can = "sot", damage = 26, windup = 1.15, recover = 1.2, shape = "ring", range = 30, speed = 26, to = 24, every = 7 },
	LanBo = { damage = 36, windup = 1.0, recover = 1.4, shape = "cone", range = 13, half = math.rad(32), step = 4 },
	LanQuet = { damage = 28, windup = 0.95, recover = 1.1, shape = "cone", range = 13.2, half = math.rad(85), step = 3 },
	NheDam = { damage = 24, windup = 0.65, recover = 1.0, shape = "dash", range = 6, half = 1.6, speed = 42, front = 11.5, tail = 1.2 },
	NheQuet = { damage = 22, windup = 0.65, recover = 0.8, shape = "cone", range = 13.4, half = math.rad(70), step = 5, to = 9 },

	-- boss ngoài map
	DaNen = { damage = 34, windup = 1.3, recover = 1.6, shape = "ring", range = 30, speed = 24, every = 5, to = 24 },
	DaQuet = { damage = 32, windup = 1.0, recover = 1.1, shape = "cone", range = 13.5, half = math.rad(85), step = 3, to = 12 },
	DaDam = { damage = 38, windup = 1.15, recover = 1.4, shape = "cone", range = 14, half = math.rad(26), step = 4, to = 13 },
	DaNem = { damage = 32, windup = 1.0, recover = 0.9, shape = "lua", range = 6.5, spots = 3, fall = 1.0, gap = 0.35, from = 12, every = 3.5 },
	SoiVo = { damage = 24, windup = 0.72, recover = 0.12, shape = "dash", range = 20, half = 2.3, speed = 46, front = 3.4, tail = 1.6, from = 5, next = "SoiVo2" },
	SoiVo2 = { damage = 24, windup = 0.58, recover = 0.12, shape = "dash", range = 20, half = 2.3, speed = 48, front = 3.4, tail = 1.6, next = "SoiVo3" },
	SoiVo3 = { damage = 28, windup = 0.7, recover = 2.0, shape = "dash", range = 22, half = 2.3, speed = 50, front = 3.4, tail = 1.6 },
	SoiVay = { damage = 26, windup = 0.75, recover = 0.9, shape = "cone", range = 10.5, half = math.pi, to = 10 },
	SoiGam = { damage = 22, windup = 1.0, recover = 1.0, shape = "ring", range = 24, speed = 26, every = 9 },
	TroChum = { damage = 24, windup = 0.9, recover = 0.8, shape = "arrow", range = 60, half = 1.5, speed = 44, front = 1.4, tail = 1.4, fan = 5, spread = math.rad(17), from = 8 },
	TroMua = { damage = 26, windup = 0.85, recover = 1.0, shape = "lua", range = 5.5, spots = 6, fall = 0.95, gap = 0.24, every = 5 },
	TroDay = { damage = 24, windup = 0.8, recover = 1.0, shape = "cone", range = 11, half = math.pi, to = 10 },
	GiaoPhong = { damage = 28, windup = 0.85, recover = 1.3, shape = "dash", range = 34, half = 2, speed = 54, front = 4, tail = 1.6, from = 12, to = 40, every = 4 },
	GiaoQuet = { damage = 26, windup = 0.85, recover = 0.9, shape = "cone", range = 12.5, half = math.rad(110), step = 3 },
	GiaoDam = { damage = 22, windup = 0.65, recover = 0.2, shape = "dash", range = 8, half = 1.7, speed = 44, front = 3.8, tail = 1.4, next = "GiaoDam2" },
	GiaoDam2 = { damage = 26, windup = 0.6, recover = 1.5, shape = "dash", range = 13, half = 1.7, speed = 46, front = 3.8, tail = 1.4 },

	-- boss hầm
	TeChat = { damage = 22, windup = 0.68, recover = 0.2, shape = "cone", range = 9.6, half = math.rad(60), step = 7, next = "TeChat2" },
	TeChat2 = { damage = 22, windup = 0.58, recover = 0.25, shape = "cone", range = 9.6, half = math.rad(60), step = 7, next = "TeBo" },
	TeBo = { damage = 34, windup = 0.9, recover = 1.6, shape = "cone", range = 11.5, half = math.rad(32), step = 4 },
	TeHuc = { damage = 26, windup = 0.8, recover = 1.1, shape = "dash", range = 22, half = 2.4, speed = 38, front = 3.4, tail = 1.6, from = 11, to = 26, every = 4.5 },
	XichQuat = { damage = 24, windup = 0.8, recover = 0.8, shape = "cone", range = 14, half = math.rad(45), step = 2, to = 14 },
	XichVong = { damage = 28, windup = 1.05, recover = 1.2, shape = "cone", range = 14, half = math.pi, to = 13 },
	XichSong = { damage = 26, windup = 1.0, recover = 1.1, shape = "ring", range = 28, speed = 26, every = 6 },
	XichPhong = { damage = 24, windup = 0.8, recover = 0.9, shape = "arrow", range = 40, half = 1.6, speed = 58, front = 1.6, tail = 1.6, from = 11, every = 3 },

	-- boss nóc
	VuaChem = { damage = 24, windup = 0.66, recover = 0.18, shape = "cone", range = 11, half = math.rad(60), step = 9, next = "VuaChem2" },
	VuaChem2 = { damage = 24, windup = 0.6, recover = 0.2, shape = "cone", range = 11, half = math.rad(65), step = 9, next = "VuaDam" },
	VuaDam = { damage = 30, windup = 0.75, recover = 1.5, shape = "dash", range = 15, half = 1.9, speed = 46, front = 4, tail = 1.6 },
	VuaNen = { damage = 32, windup = 1.15, recover = 1.4, shape = "ring", range = 32, speed = 27, every = 7 },
	VuaLao = { damage = 30, windup = 0.8, recover = 1.1, shape = "dash", range = 26, half = 2, speed = 52, front = 4, tail = 1.6, from = 11, to = 30, every = 4 },
	VuaXoay = { damage = 28, windup = 0.9, recover = 1.1, shape = "cone", range = 12, half = math.pi },
	LeChum = { damage = 24, windup = 0.85, recover = 0.7, shape = "arrow", range = 60, half = 1.5, speed = 48, front = 1.4, tail = 1.4, fan = 7, spread = math.rad(15), from = 8 },
	LeMua = { damage = 28, windup = 0.85, recover = 0.8, shape = "lua", range = 6, spots = 7, fall = 0.95, gap = 0.22, every = 4.5 },
	LeSong = { damage = 26, windup = 1.0, recover = 0.9, shape = "ring", range = 34, speed = 28, every = 6 },
	LeGay = { damage = 26, windup = 0.8, recover = 0.9, shape = "cone", range = 12, half = math.rad(100), step = 2, to = 10 },
}
M.MIN_WINDUP = 0.5
M.LOCK = 0.18 -- trước lúc trúng chừng này thì thôi xoay theo người
M.LEAD = 0.45 -- xạ thủ ngắm đón đầu bao nhiêu phần

-- đội trưởng = LinhDaoNgu bản tinh nhuệ
M.ELITE = {
	scale = 1.3, reach = 1.2, hp = 3.7, poise = 3, dmg = 1.3,
	attacks = { ChemDon = 2, ChemDoi = 2, BoManh = 3 },
	flinch = 0.25, flinchEvery = 5, armor = 15,
	own = { hp = 2.3, dmg = 1.1 }, -- đội trưởng của quân lâu đài: con gốc đã trâu, đau sẵn nên nhân ít hơn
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

-- map đã đặt mà code chưa có con đó: tạm cho con này đứng thay
M.THAY = {}

-- mốc boss ghi tên này thì ra hai con cùng lúc
M.CAP = { CapThoLan = { "ThoLanNang", "ThoLanNhe" } }

-- con có hình riêng ở một map, cỡ khác hình cũ: chép đè lên lúc vào map đó
M.CO_MAP = { [3] = { KhongLoDa = { radius = 4, height = 14, hp = 1450 }, CanhMoDen = { radius = 1.8, height = 9.5 }, XaThu = { height = 6.5 } } }
-- đòn của con dùng chung mà hình ở map đó dài hơn: tầm trúng theo hình (đo bằng AutoTest_chayMap3T)
M.DON_MAP = { [3] = { KenGo = { range = 9.6 }, DenQuat = { range = 11 } } }
function M.theoMap(map: number)
	for bang, doi in { KINDS = M.CO_MAP[map] or {}, ATTACKS = M.DON_MAP[map] or {} } do
		for name, more in doi do
			for key, v in more do
				M[bang][name][key] = v
			end
		end
	end
end
if script then
	M.theoMap(tonumber(workspace:GetAttribute("MapSo")) or 1)
end

return M
