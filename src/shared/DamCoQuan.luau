-- Luật cơ quan và Thuyền Tang của Map 3 (docs/map3-net-rieng.md). Hàm thuần, server (CoQuanDam) và client (CoQuanDamView) dùng chung.
-- Món nổi (bè, thùng, thuyền) không nằm yên trên server: hai bên cùng tính chỗ theo mực nước và giờ chung, server chỉ dời khối thật lúc đứng yên.
local N = script and require(script.Parent.NuocLogic) or require("./NuocLogic")
local K = {}

K.THE = {
	BeCong = "Map3_BeCong", BeKeo = "Map3_BeKeoDay", CauMuc = "Map3_CauVanMuc", ChuongTau = "Map3_ChuongThuyen", ThungNoi = "Map3_ThungNoi", ThuyenTang = "Map3_ThuyenTang",
	SanBanh = "Map3_SanBanhXe", LongChuong = "Map3_LongChuong",
}
K.LA = { SanBanh = "SanKeo", LongChuong = "SanKeo" } -- hai món này chạy bằng luật sàn kéo dây của RungLogic
K.THU_TU = { "BeCong", "BeKeo", "CauMuc", "ChuongTau", "ThungNoi", "ThuyenTang", "SanBanh", "LongChuong" }
K.HOP = { BeCong = "Nen", BeKeo = "BenA", CauMuc = nil, ChuongTau = "Khung", ThungNoi = "Khung", ThuyenTang = "Chan", SanBanh = "Vung", LongChuong = "Vung" }
K.LO_TRINH = "Map3_LoTrinhTang"

K.BE_CONG = { hold = 2, xa = 4, keo = 2.5 } -- quay tay | nước xả mấy giây | rồi cửa kéo lên trong mấy giây
K.BE = { hold = 0.6, speed = 14, tre = 1.2, goi = 0.4, rongX = 6.5, rongZ = 7.5 } -- chờ đồng đội bước lên | gọi bè thì đi ngay hơn
K.VAN = { sap = 0.7, lai = 60, roi = 0.8 } -- giẫm bao lâu thì rơi | bao lâu sau liền lại | rơi mất mấy giây
K.CHUONG = { rong = 3.5, cao = 18 }
K.THUNG = { rong = 4, tam = 70, vo = 0.5 }
K.THUNG_DO = { { "bom", 2 }, { "dao", 3 }, { "sanh", 3 }, { "theluc", 1 }, { "suong", 1 }, { "mo", 1 } }
K.LONG = { hold = 2.5 } -- Lồng Chuông: lần đầu phải giữ cần ở dưới chừng này, rồi mở luôn tới hết trận
K.THUYEN = {
	tre = 30, coi = 0.35, -- đầu ngày chừng này giây thì hiện | trận thường có thuyền với tỉ lệ này, kiểu Đêm Đưa Tang thì chắc chắn
	cho = 8, -- chuông báo nước rút mà còn hơn chừng này giây thì vẫn ở lại
	den = 0.8, bo = 30, -- giữ nút dập đèn | dập dở mà bỏ thuyền chừng này giây thì thuyền đi tiếp
	giu = 45, bot = 0.5, -- giữ thuyền | không ai trên thuyền thì đồng hồ lùi mỗi giây chừng này
	dot = { 0, 16, 31 }, quan = { 1, 2, 3 }, loai = { "NguoiChetDuoi", "DiaBun", "NguoiChetDuoi" }, -- mấy con mỗi đợt, theo số người
	bac = 3, dom = 200, da = 1, tam = 90, -- thưởng cho người trong tầm
	san = 5.4, dai = 19, rong = 6, quay = 14, -- mặt boong cao hơn gốc | nửa bề dài, nửa bề ngang | bẻ lái trong chừng này stud trước sau mỗi mốc
}

local function num(v: any, def: number, lo: number, hi: number): number
	return type(v) == "number" and v == v and math.clamp(v, lo, hi) or def
end

function K.read(kind: string, a)
	local o: any = {}
	if kind == "BeCong" then
		o.rut, o.len = num(a.Rut, 8.6, 1, 30), num(a.MoLen, 8.4, 1, 30)
	elseif kind == "BeKeo" then
		o.dai = num(a.Dai, 40, 5, 300)
	elseif kind == "CauMuc" then
		o.sap = num(a.SapSau, K.VAN.sap, 0.5, 3) -- không bao giờ báo trước dưới nửa giây
	elseif kind == "ChuongTau" then
		o.tam = num(a.Tam, 95, 30, 140)
	elseif kind == "ThungNoi" then
		o.bac, o.noi = math.floor(num(a.Bac, 1, 1, 3)), num(a.Noi, 0.6, -5, 5) -- CoQuanLogic.read đổi tên thành noi_
	elseif kind == "ThuyenTang" then
		o.noi, o.speed, o.giu = num(a.Noi, -2.1, -10, 5), num(a.TocDo, 11, 2, 25), num(a.GiuGiay, K.THUYEN.giu, 10, 120)
	end
	return o
end

-- vật nổi cao bao nhiêu: theo mặt nước, chạm đáy thì nằm lại
function K.noi(muc: number, noi: number, day: number): number
	return math.max(muc + noi, day)
end

-- nước đang đầy và còn đứng yên hơn secs giây nữa
function K.dayNuoc(kieu: string, t: number, secs: number): boolean
	if N.muc(kieu, t) < N.CAO - 0.05 then
		return false
	end
	local d, con = N.sap(kieu, t)
	return d == nil or d.den >= N.CAO or con > secs
end

-- ===== bè, sàn: đang ở đâu giữa hai bến (0 = A, 1 = B). s = { tu, den, luc } =====
function K.be(s, now: number, dai: number): (number, boolean)
	local far = math.max(0, now - s.luc) * K.BE.speed
	if far >= dai * math.abs(s.den - s.tu) then
		return s.den, true
	end
	return s.tu + (s.den > s.tu and 1 or -1) * far / dai, false
end

-- ===== bể cống, sau t giây kể từ lúc quay xong =====
function K.cong(t: number): (number, number) -- nước còn mấy phần, cửa mở mấy phần
	return 1 - math.clamp(t / K.BE_CONG.xa, 0, 1), math.clamp((t - K.BE_CONG.xa) / K.BE_CONG.keo, 0, 1)
end

-- ===== Thuyền Tang: đi vòng qua các mốc, đỗ ở bến =====
-- moc: { { x, z, dung = giây đỗ hoặc nil } } theo thứ tự. Trả về lộ trình đã tính sẵn giờ
function K.lo(moc, speed: number)
	local lo, t = { moc = moc, tu = {}, dai = {}, vong = 0 }, 0
	for i, m in moc do
		local n = moc[i % #moc + 1]
		lo.tu[i] = t
		lo.dai[i] = math.max(0.01, math.sqrt((n.x - m.x) ^ 2 + (n.z - m.z) ^ 2))
		t += (m.dung or 0) + lo.dai[i] / speed
	end
	lo.vong, lo.speed = t, speed
	return lo
end

local function huong(a, b): number
	return math.atan2(a.x - b.x, a.z - b.z)
end
local function giua(a: number, b: number, k: number): number
	local d = (b - a + math.pi) % (2 * math.pi) - math.pi
	return a + d * k
end

-- sau t giây: x, z, hướng (yaw như BossLogic: 0 nhìn về -Z), đang đỗ hay không
function K.thuyen(lo, t: number): (number, number, number, boolean)
	t = t % lo.vong
	local i = #lo.moc
	while i > 1 and lo.tu[i] > t do
		i -= 1
	end
	local n = #lo.moc
	local a, b = lo.moc[i], lo.moc[i % n + 1]
	local tren = t - lo.tu[i] - (a.dung or 0)
	local s = math.clamp(tren, 0, math.huge) * lo.speed
	local k = math.min(1, s / lo.dai[i])
	local x, z = a.x + (b.x - a.x) * k, a.z + (b.z - a.z) * k
	local truoc, nay = huong(lo.moc[(i - 2) % n + 1], a), huong(a, b)
	local sau = huong(b, lo.moc[(i + 1) % n + 1])
	local q = math.min(K.THUYEN.quay, lo.dai[i] / 2)
	local yaw = nay
	if s < q then
		yaw = giua(truoc, nay, 0.5 + 0.5 * s / q)
	elseif lo.dai[i] - s < q then
		yaw = giua(nay, sau, 0.5 - 0.5 * math.max(0, lo.dai[i] - s) / q)
	end
	return x, z, yaw, tren < 0
end

-- người ở (x, y, z) có đang đứng trên boong không. (bx, by, bz, yaw): gốc thuyền
function K.trenThuyen(bx: number, by: number, bz: number, yaw: number, x: number, y: number, z: number, du: number?): boolean
	local dx, dz = x - bx, z - bz
	local c, s = math.cos(yaw), math.sin(yaw)
	local side, front = dx * c - dz * s, dx * s + dz * c
	local p = du or 0
	return math.abs(side) <= K.THUYEN.rong + p and math.abs(front) <= K.THUYEN.dai + p and y > by + K.THUYEN.san - 3 and y < by + K.THUYEN.san + 9
end

-- trận này có thuyền không
function K.coThuyen(seed: number, kieu: string?): boolean
	if kieu == "tang" then
		return true
	end
	local h = (math.floor(math.abs(seed)) % 1000003 * 48271 + 55331) % 2147483647
	for _ = 1, 5 do
		h = h * 16807 % 2147483647
	end
	return h / 2147483647 < K.THUYEN.coi
end

return K
