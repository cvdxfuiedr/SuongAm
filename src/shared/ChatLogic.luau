-- Chất của vũ khí (bước 10). Mỗi món có nhiều nhất 1 chất. Hàm thuần, server tính, client chỉ đọc bảng để hiện chữ, màu.
-- Thuộc tính (lua, set, thanh): sát thương nhân theo điểm yếu của địch. Địch thường thì y như không có chất.
-- Trạng thái (mau, bang, doc): mỗi đòn tích điểm, đầy thì phát tác. Bảng DICH nhân vào tốc độ tích, 0 = không dính được.
local T = {}

T.ORDER = { "lua", "set", "thanh", "mau", "bang", "doc" }
T.HE = { lua = true, set = true, thanh = true }
T.YEU, T.KHANG = 1.25, 0.8 -- đánh trúng điểm yếu / trúng chỗ kháng
T.DE, T.KHO = 1.5, 0.5 -- trạng thái dễ dính / khó dính
T.MAU = { lua = { 255, 132, 56 }, set = { 255, 226, 110 }, thanh = { 255, 244, 200 }, mau = { 214, 48, 56 }, bang = { 142, 214, 255 }, doc = { 142, 196, 82 } }

T.TICH = 24 -- điểm mỗi giây vung liên tục, đòn chậm thì mỗi nhát tích nhiều hơn
T.NGUOI = { 1, 0.62, 0.48 } -- đông người thì mỗi người tích chậm lại, không thì trạng thái nổ liên tục
T.NGUONG = { quai = 34, truong = 60, lon = 85, boss = 105 }
T.LEN = 0.3 -- mỗi lần phát tác, lần sau cần thêm chừng này phần ngưỡng gốc
T.QUEN, T.TUT = 5, 6 -- ngừng đánh chừng này giây thì điểm tụt dần, mỗi giây tụt chừng này
T.NO = { -- damage nhân với chỉ số sát thương của người đánh
	mau = { damage = 62 },
	bang = { damage = 34, secs = 8, them = 0.1 }, -- trong secs giây ăn thêm sát thương từ mọi người
	doc = { damage = 84, secs = 12, tick = 1 }, -- rải đều trong secs giây. Đang trúng độc thì không tích thêm
}

local Y, K, D, H = T.YEU, T.KHANG, T.DE, T.KHO
-- địch nào yếu, kháng gì. Không ghi là bình thường. Quái, boss mới thêm vào đây
T.DICH = {
	-- boss đêm
	KeGacChuong = { set = Y, lua = K, mau = 0, doc = H },
	CapChoXich = { lua = Y, thanh = K, mau = D, bang = H },
	CoThuTro = { thanh = Y, lua = K, bang = D, mau = 0 },
	QuyDaBao = { lua = Y, set = K, mau = H, doc = 0 },
	NuHoangGuong = { lua = Y, thanh = K, bang = D, doc = H },
	MeDamLay = { set = Y, lua = K, mau = D, doc = 0 },
	VuaSuong = { thanh = Y, set = K, doc = D, bang = 0 },
	ChuaNaiBaBong = { thanh = Y, lua = K, mau = D, doc = 0 },
	LaoLaiDoChim = { thanh = Y, lua = K, mau = D, doc = H },
	LaoTuong = { set = Y, thanh = K, mau = D, doc = H },
	-- quái ngày
	LinhDaoNgu = { mau = D }, LinhCanh = { mau = D }, LinhKhienThap = { set = Y }, KeThoiKen = { mau = D }, ChoTro = { lua = K, bang = D }, XaThu = { mau = D }, QuaChanSat = { set = Y, mau = D },
	HiepSiSat = { set = Y, mau = H }, KeNemVac = { lua = K, bang = D }, VeBinhLe = { thanh = K, lua = Y },
	-- quái Rừng Tro Tàn
	GocCayRinh = { lua = Y, mau = 0, doc = 0 }, NaiSo = { thanh = Y, lua = K, mau = 0 }, ThoDotThan = { lua = K, bang = D, mau = H }, KeGaiBay = { lua = Y, mau = D },
	ThoNemRiu = { lua = Y, mau = D }, RetRe = { lua = Y, doc = H }, GauThan = { bang = D, lua = K, mau = D }, BaMoiToQua = { lua = Y, bang = D, doc = H },
	LonThan = { bang = D, lua = K, mau = H }, ThoSanCutSung = { set = Y, mau = D }, NguoiGanhThan = { lua = K, bang = D, thanh = Y, mau = 0 },
	-- quái Đầm Chuông Chìm
	DiaBun = { lua = Y, bang = D, doc = H }, KeThoiPhiTieu = { lua = Y, mau = D, doc = H }, NamDiBo = { lua = Y, mau = 0, doc = 0 }, KeGiuCong = { set = Y, mau = D },
	NguoiChetDuoi = { set = Y, lua = K, mau = 0, doc = H }, CuaMangMo = { set = Y, thanh = K, mau = H }, LinhCheoThuyen = { set = Y, mau = D },
	MuLuoiChim = { lua = Y, bang = D, doc = H }, CaNuotChuong = { set = Y, lua = K, mau = D }, ThoLanNang = { set = Y, lua = K, mau = H }, ThoLanNhe = { set = Y, mau = D },
	-- kẻ canh mộ, sự kiện
	CanhMoBua = { thanh = Y, mau = 0, doc = 0 }, CanhMoKiem = { thanh = Y, mau = 0, doc = 0 }, CanhMoDen = { thanh = Y, lua = K, doc = H }, KeSan = { thanh = Y, bang = H },
	-- boss ngoài map, lâu đài
	KhongLoDa = { thanh = Y, set = K, mau = 0, doc = 0 }, SoiXam = { lua = Y, bang = H, mau = D }, PhuThuyTro = { lua = K, set = Y, mau = D }, KySiGiao = { set = Y, mau = H },
	DoTe = { lua = Y, mau = D }, CaiNgucXich = { set = Y, bang = H }, VuaGiaSat = { set = Y, mau = 0, doc = 0 }, DaiTuTe = { lua = K, thanh = K, set = Y, doc = D },
}

function T.known(chat: any): boolean
	return T.NO[chat] ~= nil or T.HE[chat] == true
end

-- địch này yếu / kháng gì: hai danh sách theo thứ tự ORDER
function T.traits(kind: string?): ({ string }, { string })
	local row, weak, strong = kind and T.DICH[kind] or {}, {}, {}
	for _, c in T.ORDER do
		local v = row[c]
		if v and v > 1 then
			table.insert(weak, c)
		elseif v and v < 1 then
			table.insert(strong, c)
		end
	end
	return weak, strong
end

-- đòn mang chất này trúng địch này thì nhân bao nhiêu
function T.mult(kind: string?, chat: string?): number
	local row = kind and chat and T.HE[chat] and T.DICH[kind]
	return row and row[chat] or 1
end

-- 1 = trúng điểm yếu, -1 = bị kháng, nil = thường. Chỉ xét thuộc tính
function T.sign(kind: string?, chat: string?): number?
	local k = T.mult(kind, chat)
	return k > 1 and 1 or k < 1 and -1 or nil
end

-- điểm tích của một đòn. free: đòn này mất bao lâu | tich: hệ số của loại vũ khí
function T.points(free: number, tich: number?, team: number?): number
	return free * T.TICH * (tich or 1) * T.NGUOI[math.clamp(team or 1, 1, #T.NGUOI)]
end

-- trạng thái của một con địch
function T.new()
	return { diem = {}, lan = {}, at = 0, bang = 0 }
end

local function fade(st, now: number)
	local idle = now - st.at - T.QUEN
	if idle > 0 then
		for c, n in st.diem do
			st.diem[c] = math.max(0, n - idle * T.TUT)
		end
	end
	st.at = now
end

-- đang đóng băng thì ăn thêm sát thương
function T.extra(st, now: number): number
	return st ~= nil and now < st.bang and 1 + T.NO.bang.them or 1
end

-- cộng điểm. size: quai | truong | lon | boss. by, dmg: người đánh và chỉ số sát thương của họ.
-- Phát tác thì trả về tên chất và số sát thương nổ ngay (độc thì 0, rải dần bằng T.tick)
function T.add(st, kind: string?, size: string, chat: string?, points: number, now: number, by: any, dmg: number): (string?, number)
	local no = chat and T.NO[chat]
	if not no then
		return nil, 0
	end
	local row = kind and T.DICH[kind]
	local k = row and row[chat] or 1
	if k <= 0 or chat == "doc" and st.doc then
		return nil, 0
	end
	fade(st, now)
	local lan = st.lan[chat] or 0
	local diem = (st.diem[chat] or 0) + points * k
	if diem < T.NGUONG[size] * (1 + T.LEN * lan) then
		st.diem[chat] = diem
		return nil, 0
	end
	st.diem[chat], st.lan[chat] = 0, lan + 1
	local total = math.floor(no.damage * dmg + 0.5)
	if chat == "doc" then
		st.doc = { left = total, each = math.max(1, math.ceil(total * no.tick / no.secs)), next = now + no.tick, by = by }
		return chat, 0
	elseif chat == "bang" then
		st.bang = now + no.secs
	end
	return chat, total
end

-- độc ăn dần: tới nhịp thì trả về số máu mất và người gây ra, không thì 0
function T.tick(st, now: number): (number, any)
	local d = st.doc
	if not d or now < d.next then
		return 0, nil
	end
	local n = math.min(d.each, d.left)
	d.left -= n
	d.next += T.NO.doc.tick
	if d.next < now then -- vừa bị hoãn (boss biến mất): không dồn cục
		d.next = now + T.NO.doc.tick
	end
	if d.left <= 0 then
		st.doc = nil
	end
	return n, d.by
end

return T
