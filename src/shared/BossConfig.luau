-- Kẻ Gác Chuông: mọi số. Boss khác: thư mục Boss/, cùng kiểu bảng này, lấy bằng B.get(tên). Tên hiện trong game nằm ở Chu/Boss.luau.
-- Thời gian tính bằng giây, khoảng cách bằng stud.
local B = {}

B.id = "KeGacChuong"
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
B.PHASE_AT = { 0.5 } -- còn chừng này phần máu thì gầm rồi sang pha kế
B.PHASE_SPEED = { 1, 0.85 } -- nhân vào giờ báo trước theo pha
B.MIN_WINDUP = 0.55
B.REST = { 0.55, 0.3 }
B.COMBO_CHANCE = 0.6
B.ARENA_RADIUS = 44

-- tầm BoChuy, QuetVong đo theo mép lưỡi hái của hình trong art/Map1_Trum.rbxm lúc trúng (bản chùy cũ: 13 và 12)
B.ATTACKS = {
	BoChuy = { damage = 78, windup = 0.9, recover = 1.0, shape = "cone", range = 16, half = math.rad(32) },
	QuetVong = { damage = 55, windup = 0.7, recover = 0.85, shape = "cone", range = 17, half = math.rad(115), comboTo = "BoChuy", comboWindup = 0.65 },
	DamChan = { damage = 60, windup = 1.0, recover = 0.9, shape = "ring", speed = 30, range = 32 },
	LaoVai = { damage = 95, windup = 1.1, recover = 1.5, shape = "lane", speed = 56, range = 28, half = 4 },
}
-- chọn đòn theo khoảng cách tới mục tiêu
B.CHOICES = {
	{ upTo = 16, BoChuy = 3, QuetVong = 3, DamChan = 2 },
	{ upTo = 21, DamChan = 2, LaoVai = 2 },
	{ upTo = 34, LaoVai = 1 },
}
B.CLOSE = 9 -- áp sát tới khoảng này. Không quá tầm đòn nhẹ của người chơi (CombatConfig.RANGE.light), xa hơn thì đứng yên đánh không tới
B.LOOK, B.DOT = 7, 11 -- máy quay nhìn vào / chấm khóa nằm cao chừng này
-- cơ chế ẩn, game không nhắc: chuông treo trên lưỡi hái. Bổ xuống (BoChuy) xong lưỡi còn cắm đất, đánh trúng chuông đủ số lần thì chuông ngân, boss choáng một nhịp.
-- Số duyệt 28/12/2026. phai, truoc: chỗ quả chuông lúc đó tính từ tâm boss; r: bề dày chuông | mo: giây chuông còn ở thấp sau lúc trúng | can: số lần đánh | choang: giây | lan: mỗi trận ngân được mấy lần
B.CHUONG = { don = "BoChuy", phai = 5.8, truoc = 8.7, r = 1.5, mo = 0.6, can = 3, choang = 2, lan = 2 }
B.MARK = { 255, 96, 50 } -- màu dấu báo dưới đất

local LIST = {
	KeGacChuong = B,
	CoThuTro = script and require(script.Parent.Boss.CoThuTro) or require("./Boss/CoThuTro"),
	CapChoXich = script and require(script.Parent.Boss.CapChoXich) or require("./Boss/CapChoXich"),
	MeDamLay = script and require(script.Parent.Boss.MeDamLay) or require("./Boss/MeDamLay"),
	QuyDaBao = script and require(script.Parent.Boss.QuyDaBao) or require("./Boss/QuyDaBao"),
	VuaSuong = script and require(script.Parent.Boss.VuaSuong) or require("./Boss/VuaSuong"),
	ChuaNaiBaBong = script and require(script.Parent.Boss.ChuaNaiBaBong) or require("./Boss/ChuaNaiBaBong"),
	LaoTuong = script and require(script.Parent.Boss.LaoTuong) or require("./Boss/LaoTuong"),
	LaoLaiDoChim = script and require(script.Parent.Boss.LaoLaiDoChim) or require("./Boss/LaoLaiDoChim"),
	NuHoangGuong = script and require(script.Parent.Boss.NuHoangGuong) or require("./Boss/NuHoangGuong"),
}
B.LIST = LIST
-- máu riêng của một map: { máu gốc, { nhân theo 1, 2, 3 người } }. Map 3 giảm sau lần chơi thử 1 (31/12/2026): người mới đồ kém 40% phải đánh 2 tới 4 phút.
-- Đo lại: tests/lib/do-mau.luau, bảng số cũ và mới ở docs/map3-choi-thu-1.md
B.MAU_MAP = {
	[3] = { KeGacChuong = { 1800, { 1, 1.95, 3.2 } }, CapChoXich = { 1550, { 1, 2.2, 3.5 } }, LaoLaiDoChim = { 3500, { 1, 2.1, 3.1 } }, MeDamLay = { 5300, { 1.04, 2.1, 3.3 } } },
}
-- đổi bảng boss sang bản của map đó. Mẹ Đầm Lầy của đầm to hơn bản Map 1
function B.theoMap(map: number)
	if map == 3 then
		LIST.MeDamLay.toRa()
	end
	for id, m in B.MAU_MAP[map] or {} do
		LIST[id].HP, LIST[id].HP_MULT = m[1], m[2]
	end
end
if script then
	B.theoMap(require(script.Parent.RunConfig).MAP)
end
-- không truyền tên, hoặc tên lạ: Kẻ Gác Chuông
function B.get(id: string?)
	return id and LIST[id] or B
end

return B
