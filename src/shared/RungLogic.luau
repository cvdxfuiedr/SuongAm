-- Luật cơ quan của rừng (Map 2 đặt, map nào gắn thẻ cũng dùng được): Mắt Than, Nhựa Sống, võng dây leo, thân cây treo, hố lá, sàn kéo dây, tổ quạ treo, quạ canh.
-- Hàm thuần, server và client dùng chung. Thẻ, thuộc tính: docs/hop-dong-co-quan.md mục 14.
local R = {}

-- tên loại trong code -> thẻ trên map. Mọi thẻ này chỉ gắn trên Model
R.THE = {
	MatThan = "Map2_MatThan", NhuaSong = "Map2_NhuaSong", Vong = "Map2_VongDayLeo", CayTreo = "Map2_ThanCayTreo",
	HoLa = "Map2_HoLa", SanKeo = "Map2_SanKeoDay", ToQua = "Map2_ToQuaTreo", HinhQua = "Map2_HinhQua",
}
R.THU_TU = { "MatThan", "NhuaSong", "Vong", "CayTreo", "HoLa", "SanKeo", "ToQua", "HinhQua" } -- HinhQua phải sau BaoDong

R.MAT = {
	hold = 3, thuc = 140, tam = 34, dom = 60, -- giữ nút | quái trong khoảng này thức dậy | đợt quái hiện trong khoảng này | Đốm Sáng mỗi người
	quan = { { 2, 1 }, { 3, 1 }, { 3, 2 } }, -- theo số người: { mấy con loại chính, mấy con loại phụ } của trại gần nhất
	mac = { "LinhDaoNgu", "ChoTro" }, -- trại không ghi loại quái, hoặc game chưa có loại đó
}
-- ba phúc lành ở ba trụ, cả đội chỉ lấy được một, dùng tới hết trận
R.NHUA = { "dac", "nong", "am" }
R.NHUA_SO = { dac = { mau = 0.15 }, nong = { dmg = 0.1 }, am = { binh = 1 } }
R.VONG = { giu = 3 } -- vướng mấy giây
R.CAY = {
	tre = 0.8, secs = 0.9, dai = 13.6, goc = 1, -- báo trước | một lượt quét | dây dài | lắc từ -goc tới goc (radian)
	ngang = 8.5, day = 2.4, cao = 7, -- nửa bề ngang thân cây | nửa bề dày | trúng tới độ cao này
	damage = 42, quai = 150, poise = 45,
}
R.HO = { tre = 0.5, giu = 4, r = 5, damage = 18, quai = 30, cham = 3, k = 0.5 } -- lá sụp trễ mấy giây | quái kẹt | bán kính | người chậm mấy giây, còn mấy phần tốc độ
R.SAN = { speed = 18, tre = 1.2, hold = 0.8, doi = 8, rong = 6.5 } -- stud mỗi giây | kéo dây xong đợi đồng đội bước lên | hết người ở trên thì mấy giây sau tự xuống | nửa bề rộng
R.TO = { rong = 4.5, cao = 18, nem = 6, roi = 0.6, tam = 70, keu = 40 } -- tên bay cách tổ chừng này là trúng | món ném | rơi mấy giây | ai trong tam được chia | tiếng rơi vang xa
R.TO_DO = { { "bom", 2 }, { "dao", 3 }, { "sanh", 3 }, { "theluc", 1 }, { "suong", 1 }, { "mo", 1 } } -- tổ quạ cho gì, mấy cái
R.QUA = { rong = 3.5, cao = 18, goi = { 2, 2, 3 }, nghe = 90 } -- bắn cách chừng này là rơi | kêu thì mấy con quạ kéo tới, theo số người

-- Gió Đổi Chiều: mỗi ngày một lần, bắt đầu trong khoảng at (giây của ngày), sau mưa tàn lửa và kẻ săn, xong trước khi trời tối.
-- Nhịp khớp với script ThoiTiet của map: báo trước, tro dồn, mưa đen, trời quang. Dưới thap là dưới rừng: mù, quái nhìn còn mu phần. Trên cao là lưng rễ: quạ kéo tới
R.GIO = { at = { 545, 650 }, bao = 10, gio = 55, mua = 95, het = 185, thap = 16, cao = 32, mu = 0.5, sang = 1.25, qua = 14, maxQua = 3 }
function R.gioLuc(seed: number, day: number, nhanh: number?): number
	local x = math.abs(math.sin(seed * 12.9898 + day * 78.233) * 43758.5453) % 1
	return (R.GIO.at[1] + (R.GIO.at[2] - R.GIO.at[1]) * x) / (nhanh or 1)
end
-- t giây kể từ lúc bắt đầu: đang ở pha nào
function R.gioPha(t: number?): string?
	local G = R.GIO
	return t and t >= 0 and t < G.het and (t < G.bao and "bao" or t < G.gio and "gio" or t < G.mua and "mua" or "quang") or nil
end
-- người ở độ cao y thì quái nhìn được mấy phần tầm
function R.gioNhin(pha: string?, y: number): number
	return pha == "gio" and y < R.GIO.thap and R.GIO.mu or pha == "quang" and R.GIO.sang or 1
end

local function num(v: any, def: number, lo: number, hi: number): number
	return type(v) == "number" and v == v and math.clamp(v, lo, hi) or def
end

function R.read(kind: string, a)
	local o: any = {}
	if kind == "MatThan" then
		o.hold = num(a.GiuGiay, R.MAT.hold, 0.5, 10)
	elseif kind == "Vong" then
		o.giu = num(a.GiuGiay, R.VONG.giu, 0.5, 6)
	elseif kind == "CayTreo" then
		o.tre = num(a.TreGiay, R.CAY.tre, 0.5, 3) -- không bao giờ báo trước dưới nửa giây
	elseif kind == "HoLa" then
		o.giu = num(a.KetGiay, R.HO.giu, 0.5, 8)
	elseif kind == "SanKeo" then
		o.len = num(a.Len, 0, 0, 200)
	elseif kind == "ToQua" then
		o.bac = math.floor(num(a.Bac, 1, 1, 3))
	end
	return o
end

-- ===== vùng của Mắt Than: mỗi chỗ thuộc về mắt gần nhất =====
-- list = { { x, z, tat } }. Trả về mắt đang coi chỗ này
function R.vung(list, x: number, z: number): any
	local best, near = nil, math.huge
	for _, e in list do
		local d = (e.x - x) ^ 2 + (e.z - z) ^ 2
		if d < near then
			best, near = e, d
		end
	end
	return best
end

-- tro dày bao nhiêu ở vùng này (thuộc tính Tro của script thời tiết). nil = để thời tiết tự lo. gio: đang Gió Đổi Chiều, script tự lo cả bốn pha
function R.tro(mat: any, gio: boolean): number?
	return not gio and mat and mat.tat and 0.2 or nil
end

-- ===== thân cây treo =====
-- thân cây đang ở đâu trên trục Z của giá sau t giây kể từ lúc rơi. dau: đang kéo về phía nào (1 hoặc -1). Trả về độ lệch ngang, độ cao so với tâm lắc
function R.lac(t: number, dau: number): (number, number)
	local a = R.CAY.goc * math.cos(math.clamp(t / R.CAY.secs, 0, 1) * math.pi) * dau
	return math.sin(a) * R.CAY.dai, -math.cos(a) * R.CAY.dai
end

-- thân cây quét từ giây a tới giây b có đụng người ở (x, z) trong hệ trục của giá không. Trả về giây chạm
function R.quet(a: number, b: number, dau: number, x: number, z: number, r: number): number?
	if math.abs(x) > R.CAY.ngang + r or b < 0 or a > R.CAY.secs then
		return nil
	end
	a, b = math.max(0, a), math.min(R.CAY.secs, b)
	local n = math.max(1, math.ceil((b - a) / 0.02))
	for i = 0, n do
		local t = a + (b - a) * i / n
		local at, cao = R.lac(t, dau)
		if math.abs(at - z) <= R.CAY.day + r and cao + R.CAY.dai < 5 then -- hai đầu cú lắc thân cây ở trên cao
			return t
		end
	end
	return nil
end

-- ===== sàn kéo dây =====
-- sàn đang cao bao nhiêu (so với lúc ở dưới). s = { tu, den, luc = giờ bắt đầu chạy }
function R.san(s, now: number): (number, boolean)
	local far = math.max(0, now - s.luc) * R.SAN.speed
	local len = math.abs(s.den - s.tu)
	if far >= len then
		return s.den, true
	end
	return s.tu + (s.den > s.tu and far or -far), false
end

-- ===== bắn trúng tổ, trúng quạ (tính trên mặt phẳng nhìn từ trên, vì tên bay ngang còn chúng ở trên cao) =====
-- s: phát bắn của Fight.onSwing. (x, y, z): chỗ mục tiêu
function R.ban(s, x: number, y: number, z: number, rong: number, cao: number): boolean
	local len = math.sqrt(s.lx * s.lx + s.lz * s.lz)
	if len < 0.01 or y < s.y - 4 or y > s.y + cao then
		return false
	end
	local dx, dz = x - s.x, z - s.z
	local along, side = (dx * s.lx + dz * s.lz) / len, math.abs(dx * s.lz - dz * s.lx) / len
	return along >= -1 and along <= s.reach and side <= rong
end

-- ném từ a tới b có bay ngang qua mục tiêu không
function R.nem(a, b, x: number, y: number, z: number, rong: number, cao: number): boolean
	local dx, dz = b.x - a.x, b.z - a.z
	local len = math.sqrt(dx * dx + dz * dz)
	if len < 0.1 then
		return false
	end
	return R.ban({ x = a.x, y = a.y, z = a.z, lx = dx, lz = dz, reach = len + rong }, x, y, z, rong, cao)
end

-- ===== phúc lành =====
function R.nhua(id: string?): (number, number, number) -- nhân máu, nhân sát thương, thêm bình
	local k: any = id and R.NHUA_SO[id] or {}
	return 1 + (k.mau or 0), 1 + (k.dmg or 0), k.binh or 0
end

return R
