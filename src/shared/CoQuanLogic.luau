-- Luật của cơ quan trong map: cửa lối tắt, cần gạt, bàn đạp bắn tên, tường nứt, đèn trụ, kẻ báo động, sương cửa, trời theo khu.
-- Hàm thuần, server và client dùng chung. Map tự khai bằng thẻ CollectionService + thuộc tính (docs/hop-dong-co-quan.md), không map nào phải sửa file này.
local M = script and require(script.Parent.MobLogic) or require("./MobLogic")

local Rung = script and require(script.Parent.RungLogic) or require("./RungLogic") -- cơ quan của rừng

local Dam = script and require(script.Parent.DamCoQuan) or require("./DamCoQuan") -- cơ quan của Map 3

local C = {}
C.arrow = M.testStrike -- tên của bẫy bay đúng như tên của quái

-- thẻ gắn trên mốc (BasePart, hoặc Model nếu bên vẽ đã dựng hình sẵn trong map)
C.THE = {
	CuaTat = "CoQuan_CuaTat", Cua = "CoQuan_Cua", CanGat = "CoQuan_CanGat", BanDap = "CoQuan_BanDap", LoTen = "CoQuan_LoTen",
	TuongNut = "CoQuan_TuongNut", DenTru = "CoQuan_DenTru", BaoDong = "CoQuan_BaoDong", SuongCua = "CoQuan_SuongCua", Khu = "CoQuan_Khu",
	ChuongLon = "CoQuan_ChuongLon", BanTho = "CoQuan_BanTho",
	TuongGia = "PhongAn_TuongGia", RuongAn = "PhongAn_Ruong", QuaiAn = "PhongAn_Quai", -- phòng ẩn
}
C.THU_TU = { "Khu", "SuongCua", "CuaTat", "Cua", "CanGat", "LoTen", "BanDap", "TuongNut", "DenTru", "BaoDong", "ChuongLon", "TuongGia", "RuongAn", "QuaiAn" }

for _, k in Rung.THU_TU do
	C.THE[k] = Rung.THE[k]
	table.insert(C.THU_TU, k)
end

-- Model của bên vẽ: khối con nào là cỡ thật của món. Không ghi thì lấy cả hình
C.HOP = { TuongNut = "Khung", MatThan = "Vung", NhuaSong = "Vung", Vong = "Vung", CayTreo = "Vung", HoLa = "Vung", SanKeo = "Vung", ToQua = "Khung", HinhQua = "Khung" }

C.LA = Dam.LA -- thẻ riêng nhưng chạy bằng luật của món khác
for _, k in Dam.THU_TU do
	C.THE[k], C.HOP[k] = Dam.THE[k], Dam.HOP[k]
	table.insert(C.THU_TU, k)
end

C.BAO_TRUOC = 0.5 -- bẫy nào cũng báo trước ít nhất chừng này giây
C.CUA = { hold = 0.8, chia = 1, dong = 0.9, ho = 5 } -- giữ nút | mở từ ngoài tốn mấy chìa | báo trước khi đóng lại | có ai cách cửa chừng này stud thì chưa đóng
C.GAT = { hold = 1, cho = 1.5 } -- cần gạt: giữ nút, nghỉ giữa 2 lần
C.TEN = { n = 3, cach = 0.16, speed = 95, range = 90, half = 1.1, front = 1, tail = 2, damage = 45, quai = 60, poise = 14, nghi = 4 } -- cách: giữa 2 mũi | quai: sát thương lên quái | nghi: bao lâu bẫy lên lại
C.NUT = { ben = 2, don = { heavy = 1, finish = 1, skill = 1, bom = 2 }, huc = 60 } -- ben: độ bền | don: đòn nào trừ mấy | huc: boss húc vỡ tường thì tự mất chừng này điểm trụ
C.DEN = { hold = 0.8, soi = 70, sang = 46 } -- soi: đèn cháy thì lộ bẫy, tường nứt, kẻ báo động trong khoảng này
C.BAO = { secs = 1.5, quen = 0.6, thay = 50, nghe = 15, nua = math.rad(70), tam = 90, quet = math.rad(45), nhip = 5, lai = 20 }
-- secs: thấy người liền chừng này giây thì báo | quen: khuất mắt thì nguôi mỗi giây chừng này | nghe: gần thế này thì quay lưng cũng biết | quet: ngó sang hai bên | lai: báo xong chừng này giây mới canh lại
-- Chuông lớn: rung lên thì 3 đợt quái mạnh kéo tới, giữ đủ giây thì cả đội được thưởng
C.CHUONG = {
	hold = 1.5, cho = 3, secs = 60, -- giữ nút | rung xong bao lâu thì đợt đầu ra | phải giữ bao lâu, chỉ tính lúc có người còn đứng trong vòng
	luc = { 0, 20, 40 }, -- giữ được chừng này giây thì ra đợt 1, 2, 3
	tam = 45, bo = 10, nghi = 30, -- bán kính vòng giữ | bỏ trống vòng liền chừng này giây thì hỏng | hỏng thì bao lâu sau rung lại được
	bac = 4, dom = 200, da = 1, -- thưởng: bảng chọn bậc 4 như hầm mộ ngày 2, Đốm Sáng, đá mài
	-- quân theo số người trong đội, từng đợt: { loại, có phải đội trưởng }
	quan = {
		{ { { "LinhDaoNgu", true } }, { { "LinhDaoNgu", true }, { "XaThu" } }, { { "HiepSiSat", true } } },
		{ { { "LinhDaoNgu", true }, { "LinhDaoNgu" }, { "XaThu" } }, { { "LinhDaoNgu", true }, { "ChoTro" }, { "ChoTro" }, { "XaThu" } }, { { "HiepSiSat", true }, { "LinhDaoNgu", true } } },
		{ { { "LinhDaoNgu", true }, { "LinhDaoNgu" }, { "LinhDaoNgu" }, { "XaThu" } }, { { "LinhDaoNgu", true }, { "LinhDaoNgu", true }, { "ChoTro" }, { "ChoTro" }, { "XaThu" } }, { { "HiepSiSat", true }, { "HiepSiSat", true }, { "XaThu" } } },
	},
}
C.TE = { cho = { -13, 82, -90 }, hold = 2, max = 1, mau = 1.12, dau = 1.25, nghi = 0.5, kinh = 1, dom = 150 } -- Vật Tế: đội giữ tối đa mấy cái | boss đêm trâu, đau thêm chừng này | nghi: quãng nghỉ giữa hai đòn và khả năng không đánh nối còn chừng này phần, giờ báo trước đòn giữ nguyên | hạ trùm cuối thì thêm mấy mảnh kính (đêm đó không có bảng chọn) | đủ rồi thì đổi ra Đốm Sáng
C.QUAI_AN = "HiepSiSat" -- con canh phòng ẩn khi mốc không ghi Quai
C.KHU = { secs = 3 } -- đổi màu trời, tiếng nền trong chừng này giây

local DAY_DMG = { 1, 1.3, 1.6 }
function C.dayMult(day: number): number
	return DAY_DMG[math.clamp(day, 1, #DAY_DMG)]
end

-- ===== đọc thuộc tính: thiếu thì lấy mặc định, số bậy thì kéo về khoảng cho phép =====
local function num(v: any, def: number, lo: number, hi: number): number
	return type(v) == "number" and v == v and math.clamp(v, lo, hi) or def
end

-- "a, b,c" -> { "a", "b", "c" }
function C.names(v: any): { string }
	local out = {}
	for s in (type(v) == "string" and v or ""):gmatch("[^,]+") do
		s = s:match("^%s*(.-)%s*$")
		if s ~= "" then
			table.insert(out, s)
		end
	end
	return out
end

-- a: bảng thuộc tính của mốc (GetAttributes)
function C.read(kind: string, a)
	if Rung.THE[kind] then
		local r = Rung.read(kind, a)
		r.noi = {}
		return r
	end
	if Dam.THE[kind] then
		local r = Dam.LA[kind] and Rung.read(Dam.LA[kind], a) or Dam.read(kind, a)
		r.long = kind == "LongChuong" or nil
		r.noi_, r.noi = r.noi, {} -- Noi của món nổi là số, còn noi ở đây là danh sách nối
		return r
	end
	local o: any = { noi = C.names(a.Noi) }
	if kind == "Cua" then
		o.mo = a.MoSan == true
	elseif kind == "CuaTat" then
		o.chia = a.KhongChia ~= true -- có cho mở từ ngoài bằng chìa không
	elseif kind == "BanDap" then
		o.tre = num(a.TreMs, C.BAO_TRUOC * 1000, C.BAO_TRUOC * 1000, 3000) / 1000
		o.nghi = num(a.NghiMs, C.TEN.nghi * 1000, 1500, 60000) / 1000
		o.tat = a.TatSan == true
	elseif kind == "LoTen" then
		o.n = math.floor(num(a.SoTen, C.TEN.n, 1, 6))
		o.range = num(a.Tam, C.TEN.range, 10, 160)
	elseif kind == "TuongNut" then
		o.ben = math.floor(num(a.DoBen, C.NUT.ben, 1, 6))
	elseif kind == "BaoDong" then
		o.tam = num(a.Tam, C.BAO.tam, 30, 140)
		o.quai = type(a.Quai) == "string" and a.Quai or "LinhCanh"
		o.bac = math.floor(num(a.Bac, 1, 1, 3))
	elseif kind == "ChuongLon" then
		o.tam = num(a.Tam, C.CHUONG.tam, 18, 70)
	elseif kind == "RuongAn" then
		o.bac = math.floor(num(a.Bac, 1, 1, 3))
		o.kieu = type(a.Kieu) == "string" and a.Kieu or "go"
	elseif kind == "QuaiAn" then
		o.quai = type(a.Quai) == "string" and a.Quai or C.QUAI_AN
		o.bac = math.floor(num(a.Bac, 1, 1, 3))
	elseif kind == "Khu" then
		local tim = C.TIM[a.Mau]
		o.ten = type(a.Ten) == "string" and a.Ten or nil
		o.troi = typeof and typeof(a.MauTroi) == "Color3" and { a.MauTroi.R, a.MauTroi.G, a.MauTroi.B } or tim and tim.troi or { 1, 1, 1 }
		o.suong = num(a.Suong, tim and tim.suong or 0, 0, 0.6)
		o.tieng = type(a.Tieng) == "string" and a.Tieng or tim and tim.tieng or nil
		o.to = num(a.ToTieng, 0.5, 0, 1)
	end
	return o
end

-- bộ màu trời làm sẵn, chọn bằng thuộc tính Mau trên mốc khu
C.TIM = {
	pho = { troi = { 0.9, 0.95, 1 }, suong = 0.12, tieng = "gio" }, -- phố hoang: xanh lạnh, gió lùa
	thap = { troi = { 0.86, 0.84, 1 }, suong = 0.18, tieng = "Nen_Chuong" }, -- tháp chuông
	tro = { troi = { 1, 0.9, 0.8 }, suong = 0.25, tieng = "Nen_Tro" }, -- đồi tro
	ham = { troi = { 0.78, 0.86, 0.9 }, suong = 0.08, tieng = "Nen_Ham" }, -- dưới hầm
}

-- ===== nối nhau =====
-- list = { { key, kind, id, scope, noi } }. scope: ô chứa nó, tìm trong ô trước rồi mới tìm cả map (một công trình có thể được dựng 2 lần trong map).
-- Trả về { [key] = { mục được nối } } và danh sách lời nhắc cho người đặt map
function C.link(list): ({ [string]: { any } }, { string })
	local by, out, bad = {}, {}, {}
	for _, e in list do
		if e.id and e.kind ~= "HinhQua" and e.kind ~= "ChuongTau" then -- hình quạ, chuông thuyền cố ý mang cùng Id với mốc của nó
			local k = e.scope .. "/" .. e.id
			if by[k] then
				table.insert(bad, ("trùng Id %s (%s)"):format(e.id, e.scope))
			else
				by[k] = e
			end
		end
	end
	for _, e in list do
		local to = {}
		for _, id in e.noi or {} do
			local t = by[e.scope .. "/" .. id] or by["map/" .. id]
			if t then
				table.insert(to, t)
			else
				table.insert(bad, ("%s nối tới %s nhưng không có mốc nào mang Id đó"):format(e.key, id))
			end
		end
		out[e.key] = to
		if e.kind == "CanGat" and #to == 0 then
			table.insert(bad, e.key .. " là cần gạt mà chưa nối với gì (thuộc tính Noi)")
		elseif e.kind == "BanDap" then
			local gun = false
			for _, t in to do
				gun = gun or t.kind == "LoTen"
			end
			if not gun then
				table.insert(bad, e.key .. " là bàn đạp mà chưa nối với lỗ tên nào (thuộc tính Noi)")
			end
		end
	end
	return out, bad
end

-- ===== cửa lối tắt =====
-- (dx, dz): từ cửa tới người. Mặt trước của mốc (hướng nhìn -Z) là phía NGOÀI, bị khóa
function C.side(dx: number, dz: number, lx: number, lz: number): string
	return dx * lx + dz * lz > 0 and "ngoai" or "trong"
end

-- mở được không. Trả về số chìa phải tốn, hoặc nil + lý do ("mo" mở rồi | "khoa" phía này không có then | "thieu" thiếu chìa)
function C.unlock(open: boolean, side: string, keys: number, allowKey: boolean): (number?, string?)
	if open then
		return nil, "mo"
	elseif side == "trong" then
		return 0, nil
	elseif not allowKey then
		return nil, "khoa"
	elseif keys < C.CUA.chia then
		return nil, "thieu"
	end
	return C.CUA.chia, nil
end

-- ===== hộp: đo trong hệ trục của mốc =====
-- box = { x, y, z, lx, lz = hướng nhìn, sx, sy, sz }. Trả về toạ độ của điểm trong hộp: ngang, cao, dọc (dọc dương = phía sau mốc)
function C.inBox(b, x: number, y: number, z: number): (number, number, number)
	local dx, dz = x - b.x, z - b.z
	return dx * -b.lz + dz * b.lx, y - b.y, -(dx * b.lx + dz * b.lz)
end

function C.within(b, x: number, y: number, z: number, pad: number, up: number?): boolean
	local a, h, c = C.inBox(b, x, y, z)
	return math.abs(a) <= b.sx / 2 + pad and math.abs(c) <= b.sz / 2 + pad and math.abs(h) <= b.sy / 2 + (up or pad)
end

-- điểm của hộp gần (x, z) nhất
function C.nearest(b, x: number, z: number): (number, number)
	local a, _, c = C.inBox(b, x, b.y, z)
	a, c = math.clamp(a, -b.sx / 2, b.sx / 2), math.clamp(c, -b.sz / 2, b.sz / 2)
	return b.x + a * -b.lz - c * b.lx, b.z + a * b.lx - c * b.lz
end

-- cú vung (như Fight.onSwing) có chạm hộp không
function C.struck(b, s): boolean
	local x, z = C.nearest(b, s.x, s.z)
	local dx, dz = x - s.x, z - s.z
	local d = math.sqrt(dx * dx + dz * dz)
	if d > s.reach or math.abs(s.y + 3 - b.y) > b.sy / 2 + 3 then
		return false
	end
	return d < 1.5 or (dx * s.lx + dz * s.lz) / d >= math.min(s.dot, 0.6)
end

-- ===== bàn đạp =====
-- phát bắn s đi thẳng có chạm hộp b không: trả về quãng tới chỗ chạm, không chạm thì nil
function C.shotAt(b, s): number?
	local len = math.sqrt(s.lx * s.lx + s.lz * s.lz)
	if len < 0.01 or math.abs(s.y + 3.4 - b.y) > b.sy / 2 + 0.5 then
		return nil
	end
	local a, _, c = C.inBox(b, s.x, b.y, s.z)
	local da, _, dc = C.inBox(b, b.x + s.lx / len, b.y, b.z + s.lz / len)
	local lo, hi = 0, s.reach
	for _, v in { { a, da, b.sx / 2 }, { c, dc, b.sz / 2 } } do
		if math.abs(v[2]) < 1e-4 then
			if math.abs(v[1]) > v[3] then
				return nil
			end
		else
			local t1, t2 = (-v[3] - v[1]) / v[2], (v[3] - v[1]) / v[2]
			lo, hi = math.max(lo, math.min(t1, t2)), math.min(hi, math.max(t1, t2))
		end
	end
	return lo <= hi and lo or nil
end

function C.trap(o)
	return { state = "san", tat = o.tat == true, tre = o.tre, nghi = o.nghi, till = 0 }
end

-- pressed: có người hay quái đang giẫm. Trả về "lun" (vừa lún, bắt đầu báo) | "ban" (tên bay) | "len" (bẫy lên lại) | nil
function C.trapStep(t, now: number, pressed: boolean): string?
	if t.state == "san" then
		if pressed and not t.tat then
			t.state, t.till = "lun", now + t.tre
			return "lun"
		end
	elseif now >= t.till then
		if t.state == "lun" then
			t.state, t.till = "nghi", now + t.nghi
			return not t.tat and "ban" or nil -- kịp gạt cần tắt bẫy lúc nó vừa lún thì tên không bắn
		elseif not pressed then -- còn đứng trên đó thì phiến đá chưa lên được
			t.state = "san"
			return "len"
		end
	end
	return nil
end

-- mũi tên a = { x, z, y = độ cao chân, dx, dz, range } bay từ quãng d0 tới d1: con gần nhất dính. foes = { { x, y, z, radius } }
function C.pierce(a, d0: number, d1: number, foes, half: number): any
	local best, near = nil, math.huge
	for _, e in foes do
		local ex, ez = e.x - a.x, e.z - a.z
		local along, side = ex * a.dx + ez * a.dz, math.abs(ex * a.dz - ez * a.dx)
		if side <= half + e.radius and along >= d0 - e.radius and along <= math.min(a.range, d1) + e.radius and along < near and math.abs(e.y - a.y) < 7 then
			best, near = e, along
		end
	end
	return best
end

-- ===== tường nứt =====
-- trả về độ bền còn lại, và đòn này có ăn thua không
function C.crack(left: number, kind: string): (number, boolean)
	local n = C.NUT.don[kind]
	return math.max(0, left - (n or 0)), n ~= nil
end

-- con to m đang lao theo hướng (fx, fz) có đâm vào tường b không
function C.rams(b, m, fx: number, fz: number): boolean
	local x, z = C.nearest(b, m.x, m.z)
	local dx, dz = x - m.x, z - m.z
	local d = math.sqrt(dx * dx + dz * dz)
	return d < m.radius + 2.5 and math.abs(m.y + 3 - b.y) <= b.sy / 2 + 3 and (d < 0.3 or (dx * fx + dz * fz) / d > 0.5)
end

-- ===== kẻ báo động =====
-- thấy người này không. m = { x, y, z, yaw }, p = { x, y, z, dead, kin = đang ngậm kẹo lặng (DoDungLogic.hidden) }. see(): có tường chắn không, chỉ hỏi khi cần
function C.spots(m, p, see: () -> boolean): boolean
	local dx, dz = p.x - m.x, p.z - m.z
	local d = math.sqrt(dx * dx + dz * dz)
	if p.dead or p.decoy or d > C.BAO.thay * (p.kin and p.kin.thay or 1) or math.abs(p.y - m.y) > 16 then
		return false
	elseif d > (p.kin and p.kin.nghe or C.BAO.nghe) then
		local off = math.abs((math.atan2(-dx, -dz) - m.yaw + math.pi) % (2 * math.pi) - math.pi)
		if off > C.BAO.nua then
			return false
		end
	end
	return see()
end

function C.guard()
	return { muc = 0, bao = false }
end

-- muc: thấy người bao lâu rồi. Trả về "nghi" (vừa thấy, giơ kèn) | "thoi" (hết nghi) | "bao" (thổi) | nil
function C.guardStep(g, seen: boolean, dt: number): string?
	if g.bao then
		return nil
	end
	local was = g.muc
	if seen then
		g.muc = math.min(C.BAO.secs, was + dt)
		if g.muc >= C.BAO.secs then
			g.bao = true
			return "bao"
		end
		return was <= 0 and "nghi" or nil
	end
	g.muc = math.max(0, was - dt * C.BAO.quen)
	return was > 0 and g.muc <= 0 and "thoi" or nil
end

-- con này có nghe tiếng kèn, tiếng sành không: đang rảnh, không phải boss, bọ, quân hộ tống
function C.hears(m, x: number, z: number, range: number): boolean
	return m.state == "idle" and not m.rieng and not m.march and not m.only and not m.k.flee and not m.k.big and (m.x - x) ^ 2 + (m.z - z) ^ 2 <= range * range
end

-- báo động từ m: con nào đang rảnh trong tầm thì chạy tới đánh key. Dùng chung cho kẻ báo động, quạ canh, Kẻ Thổi Kèn. Trả về số con nghe thấy
function C.goi(mobs, m, x: number, z: number, range: number, now: number, key): number
	local n = 0
	for _, o in mobs do
		if o ~= m and not o.wakeAt and C.hears(o, x, z, range) then
			o.wakeAt, o.wakeKey = now + 0.3 + n % 5 * 0.15, key
			n += 1
		end
	end
	return n
end

-- có tiếng động ở (x, z): con nào đang rảnh trong tầm thì đi tới xem, lính canh thì quay mặt sang nhìn. Trả về số con nghe thấy
function C.noise(mobs, x: number, z: number, range: number, now: number): number
	local n = 0
	for _, m in mobs do
		if C.hears(m, x, z, range) then
			n += 1
			if m.gac then
				m.ngoX, m.ngoZ, m.ngoTill = x, z, now + 5
			else
				local d = math.max(0.1, math.sqrt((x - m.x) ^ 2 + (z - m.z) ^ 2))
				local stop = math.min(d, 2 + n % 3) / d -- dừng cách chỗ kêu một chút, mỗi con một khoảng cho khỏi chồng lên nhau
				m.goX, m.goZ, m.untilT = x + (m.x - x) * stop, z + (m.z - z) * stop, now + 9
			end
		end
	end
	return n
end

-- ===== chuông lớn =====
function C.bell()
	return { cho = C.CHUONG.cho, giu = 0, trong = 0, dot = 0 }
end

-- giu: đã giữ được bao lâu | trong: vòng đang bỏ trống bao lâu. inside: có người còn đứng trong vòng.
-- Trả về "dot" (ra đợt kế, số thứ tự ở b.dot) | "xong" | "hong" | nil
function C.bellStep(b, dt: number, inside: boolean): string?
	local k = C.CHUONG
	if b.cho > 0 then
		b.cho -= dt
		return nil
	elseif not inside then
		b.trong += dt
		return b.trong >= k.bo and "hong" or nil
	end
	b.trong = 0
	b.giu += dt
	if b.dot < #k.luc and b.giu >= k.luc[b.dot + 1] then
		b.dot += 1
		return "dot"
	end
	return b.giu >= k.secs and "xong" or nil
end

function C.bellTroops(people: number, dot: number)
	return C.CHUONG.quan[math.clamp(people, 1, #C.CHUONG.quan)][dot]
end

-- boss đánh đau theo số người khi dâng Vật Tế: một mình nhẹ tay hơn, đội đông nặng hơn. Đo: tests/lib/do-che-do.luau
C.TE_DOI = { 1.15, 1.45, 1.55 }

-- boss của đêm đã dâng Vật Tế: bảng số riêng, đánh đau hơn. Máu thì Fight nhân. n = số người, không đưa thì dùng TE.dau như cũ
function C.offered(cfg, n: number?)
	local c = table.clone(cfg)
	local dau = n and C.TE_DOI[math.clamp(n, 1, #C.TE_DOI)] or C.TE.dau
	c.DAU = (cfg.DAU or 1) * dau
	c.BURN = cfg.BURN and cfg.BURN * dau
	c.REST = table.clone(cfg.REST)
	for i, s in c.REST do
		c.REST[i] = s * C.TE.nghi
	end
	c.COMBO_CHANCE = 1 - (1 - cfg.COMBO_CHANCE) * C.TE.nghi
	return c
end

-- ===== khu: trời và tiếng =====
-- khu nhỏ nhất đang chứa điểm này (khu nhỏ nằm trong khu to thì tính khu nhỏ). list = { box + dữ liệu của C.read }
function C.khuAt(list, x: number, y: number, z: number): any
	local best, size = nil, math.huge
	for _, k in list do
		local v = k.sx * k.sy * k.sz
		if v < size and C.within(k, x, y, z, 0) then
			best, size = k, v
		end
	end
	return best
end

-- số đi dần tới đích, từ đầu tới cuối mất KHU.secs giây
function C.ease(v: number, goal: number, whole: number, dt: number): number
	local step = whole * dt / C.KHU.secs
	return v < goal and math.min(goal, v + step) or math.max(goal, v - step)
end

return C
