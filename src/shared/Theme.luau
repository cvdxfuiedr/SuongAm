-- Màu giao diện (RGB). Đổi ở đây, không cần đụng code HUD.
local T = {
	NEN = { 16, 17, 22 },
	VIEN = { 138, 134, 126 },
	CHU = { 232, 230, 222 },
	MAU = { 164, 38, 42 },
	MAU_CHU = { 226, 96, 92 }, -- chữ đỏ, sáng hơn thanh máu cho dễ đọc
	THE_LUC = { 92, 136, 104 },
	DIEM_TRU = { 214, 176, 96 },
	BOSS = { 146, 40, 40 },
	NUT = { 34, 36, 44 },
	NUT_CHINH = { 104, 34, 38 },
	SAT_THUONG = { 240, 232, 212 },
	KET_LIEU = { 255, 176, 78 },
	DONG_DOI = { 126, 190, 140 },
	GUC = { 240, 92, 70 }, -- đồng đội đang gục, chờ cứu
}

-- ===== hình gốc của từng mẫu giao diện =====
-- art/GiaoDien.rbxm có mẫu trùng tên thì mẫu đó thắng, thiếu thì client/GiaoDien dựng từ bảng này. tools/tao-giao-dien.mjs cũng đọc bảng này để sinh file.
-- ten, nhom (cột trong bảng mẫu), moTa | lop: loại khung (trống = Frame), co: cỡ lúc xem mẫu
-- nen: màu nền, trong: độ trong của nền | goc: bo góc { tỉ lệ, chấm } | vien: { màu, dày, độ trong, "Nhuom" = màu do code báo }
-- chu: { màu chữ, câu mẫu } | day: phần đầy của thanh { màu, độ trong, bo góc, tròn từ tâm }
-- con: hình trang trí { ten, x, y (tỉ lệ, tính từ tâm), w, h (chấm; phu = phủ kín), xoay, mau, goc, vien }. Tên bắt đầu bằng "Nhuom" thì code tô màu theo tình trạng. Cái viết sau nằm trên
local TRON, MO, THE = { 1, 0 }, { 150, 148, 142 }, { 26, 27, 34 }
local function nhon(co: number, day: number, mau, ten: string?, vien, khung: number?) -- mũi nhọn chữ V ngược, 2 thanh. khung: cỡ khung chứa, trống = bằng mũi nhọn
	local out = {}
	for i, ben in { -1, 1 } do
		out[i] = { ten = (ten or "Net") .. (i == 1 and "Trai" or "Phai"), x = ben * 0.22 * co / (khung or co), y = 0, w = math.floor(co * 0.72), h = day, xoay = ben * 48, mau = mau, goc = TRON, vien = vien }
	end
	return out
end
local muiTen = nhon(15, 4, T.NEN, nil, nil, 24)
table.insert(muiTen, 1, { ten = "NhuomNen", x = 0, y = 0, w = 24, h = 24, mau = T.KET_LIEU, goc = TRON })

T.KHUNG = {
	-- nút
	{ ten = "NutDanh", nhom = "Nut", moTa = "nút đánh to", lop = "TextButton", co = { 74, 74 }, nen = T.NUT_CHINH, trong = 0.25, goc = TRON, vien = { T.VIEN, 2, 0 }, chu = { T.CHU, "ĐÁNH" } },
	{ ten = "NutTron", nhom = "Nut", moTa = "né, đỡ, khóa, bình, đổi", lop = "TextButton", co = { 58, 58 }, nen = T.NUT, trong = 0.25, goc = TRON, vien = { T.VIEN, 2, 0 }, chu = { T.CHU, "NÉ" } },
	{ ten = "NutKyNang", nhom = "Nut", moTa = "kỹ năng đang hồi", lop = "TextButton", co = { 58, 58 }, nen = T.NUT, trong = 0.25, goc = TRON, vien = { T.VIEN, 2, 0 }, chu = { T.CHU, "7" }, day = { T.THE_LUC, 0.65, TRON, true } },
	{ ten = "NutKyNangSan", nhom = "Nut", moTa = "kỹ năng bấm được", lop = "TextButton", co = { 58, 58 }, nen = T.NUT, trong = 0.25, goc = TRON, vien = { T.CHU, 2, 0 }, chu = { T.CHU, "KỸ\nNĂNG" }, day = { T.THE_LUC, 0.45, TRON, true } },
	{ ten = "NutChieuCuoi", nhom = "Nut", moTa = "chiêu cuối đang nạp", lop = "TextButton", co = { 58, 58 }, nen = T.NUT, trong = 0.25, goc = TRON, vien = { T.VIEN, 2, 0 }, chu = { T.CHU, "60%" }, day = { T.DIEM_TRU, 0.65, TRON, true } },
	{ ten = "NutChieuCuoiSan", nhom = "Nut", moTa = "chiêu cuối đầy", lop = "TextButton", co = { 58, 58 }, nen = T.NUT, trong = 0.25, goc = TRON, vien = { T.KET_LIEU, 2, 0 }, chu = { T.CHU, "CHIÊU\nCUỐI" }, day = { T.DIEM_TRU, 0.25, TRON, true } },
	{ ten = "NutDoDung", nhom = "Nut", moTa = "dùng đồ, đổi đồ (điện thoại)", lop = "TextButton", co = { 54, 54 }, nen = T.NUT, trong = 0.25, goc = TRON, vien = { T.VIEN, 2, 0.3 }, chu = { T.CHU, "ĐỔI" } },
	{ ten = "ODoDung", nhom = "Nut", moTa = "ô đồ dùng 1-4 (máy tính)", lop = "TextButton", co = { 46, 46 }, nen = T.NUT, trong = 0.25, goc = { 0, 6 }, vien = { T.VIEN, 1, 0.3 }, chu = { T.CHU, "1" } },
	{ ten = "Nut", nhom = "Nut", moTa = "nút thường, nút TÚI", lop = "TextButton", co = { 130, 44 }, nen = T.NUT, trong = 0.05, goc = { 0, 6 }, vien = { T.VIEN, 1, 0.35 }, chu = { T.CHU, "Nút thường" } },
	{ ten = "NutChinh", nhom = "Nut", moTa = "nút chính, nút đang chọn", lop = "TextButton", co = { 130, 44 }, nen = T.NUT_CHINH, trong = 0.05, goc = { 0, 6 }, vien = { T.VIEN, 1, 0.35 }, chu = { T.CHU, "Nút chính" } },
	{ ten = "NutTat", nhom = "Nut", moTa = "nút chưa bấm được", lop = "TextButton", co = { 130, 44 }, nen = T.NUT, trong = 0.6, goc = { 0, 6 }, vien = { T.VIEN, 1, 0.75 }, chu = { MO, "Nút tắt" } },
	{ ten = "NutDong", nhom = "Nut", moTa = "nút đóng bảng", lop = "TextButton", co = { 44, 44 }, nen = T.NUT, trong = 0.05, goc = { 0, 6 }, vien = { T.VIEN, 1, 0.35 }, chu = { T.CHU, "X" } },
	{ ten = "NutBanDo", nhom = "Nut", moTa = "4 nút trên bản đồ to", lop = "TextButton", co = { 44, 44 }, nen = T.NUT, trong = 0.1, goc = { 0, 6 }, chu = { T.CHU, "+" } },
	-- thanh
	{ ten = "ThanhMau", nhom = "Thanh", moTa = "máu của mình", co = { 160, 16 }, nen = T.NEN, trong = 0.25, goc = { 0, 4 }, vien = { T.VIEN, 1, 0.4 }, day = { T.MAU, 0, { 0, 4 } } },
	{ ten = "ThanhTheLuc", nhom = "Thanh", moTa = "thể lực", co = { 160, 10 }, nen = T.NEN, trong = 0.25, goc = { 0, 4 }, vien = { T.VIEN, 1, 0.4 }, day = { T.THE_LUC, 0, { 0, 4 } } },
	{ ten = "ThanhBoss", nhom = "Thanh", moTa = "máu boss", co = { 160, 14 }, nen = T.NEN, trong = 0.25, goc = { 0, 4 }, vien = { T.VIEN, 1, 0.4 }, day = { T.BOSS, 0, { 0, 4 } } },
	{ ten = "ThanhTru", nhom = "Thanh", moTa = "điểm trụ của boss", co = { 160, 5 }, nen = T.NEN, trong = 0.25, goc = { 0, 4 }, vien = { T.VIEN, 1, 0.4 }, day = { T.DIEM_TRU, 0, { 0, 4 } } },
	{ ten = "ThanhDongDoi", nhom = "Thanh", moTa = "máu đồng đội", co = { 158, 6 }, nen = T.NEN, trong = 0.25, goc = { 0, 4 }, vien = { T.VIEN, 1, 0.4 }, day = { T.MAU, 0, { 0, 4 } } },
	{ ten = "ThanhCuu", nhom = "Thanh", moTa = "điểm cứu người gục", co = { 158, 8 }, nen = T.NEN, trong = 0.25, goc = { 0, 4 }, vien = { T.VIEN, 1, 0.4 }, day = { T.DIEM_TRU, 0, { 0, 4 } } },
	{ ten = "ThanhQuai", nhom = "Thanh", moTa = "máu trên đầu quái", co = { 90, 6 }, nen = T.NEN, trong = 0.25, day = { T.MAU, 0 } },
	{ ten = "ThanhKeo", nhom = "Thanh", moTa = "thanh kéo âm lượng", co = { 160, 8 }, nen = T.NUT, trong = 0, goc = TRON, vien = { T.VIEN, 1, 0.5 }, day = { T.DIEM_TRU, 0, TRON } },
	{ ten = "NumKeo", nhom = "Thanh", moTa = "núm của thanh kéo", co = { 18, 18 }, nen = T.CHU, trong = 0, goc = TRON },
	-- bảng, khung
	{ ten = "Bang", nhom = "Khung", moTa = "bảng to: túi, shop, rèn, cài đặt", co = { 160, 90 }, nen = T.NEN, trong = 0.08, goc = { 0, 8 }, vien = { T.VIEN, 1, 0.3 } },
	{ ten = "BangTongKet", nhom = "Khung", moTa = "bảng cuối trận", co = { 160, 60 }, nen = T.NEN, trong = 0.12, goc = { 0, 6 }, vien = { T.VIEN, 1, 0.3 } },
	{ ten = "The", nhom = "Khung", moTa = "thẻ, ô nhỏ trong bảng", co = { 150, 50 }, nen = THE, trong = 0.1, goc = { 0, 6 }, vien = { T.VIEN, 1, 0.65 } },
	{ ten = "TheVien", nhom = "Khung", moTa = "thẻ có viền màu (đang cầm, bậc đồ)", co = { 150, 50 }, nen = THE, trong = 0.1, goc = { 0, 6 }, vien = { T.DIEM_TRU, 1, 0.25, "Nhuom" } },
	{ ten = "KhungSanh", nhom = "Khung", moTa = "dòng trên đầu màn ở sảnh", co = { 160, 44 }, nen = T.NEN, trong = 0.3, goc = { 0, 6 } },
	{ ten = "KhungGoiY", nhom = "Khung", moTa = "gợi ý người mới", co = { 160, 44 }, nen = T.NEN, trong = 0.2, goc = { 0, 6 }, vien = { T.DIEM_TRU, 1.5, 0.25 } },
	{ ten = "KhungGoiYXong", nhom = "Khung", moTa = "gợi ý: làm được rồi", co = { 160, 44 }, nen = T.NEN, trong = 0.2, goc = { 0, 6 }, vien = { T.DONG_DOI, 1.5, 0.25 } },
	{ ten = "KhungDongDoi", nhom = "Khung", moTa = "khung đồng đội", co = { 170, 26 }, nen = T.NEN, trong = 0.4, goc = { 0, 4 } },
	{ ten = "KhungDongDoiGuc", nhom = "Khung", moTa = "đồng đội đang gục", co = { 170, 26 }, nen = T.NEN, trong = 0.4, goc = { 0, 4 }, vien = { T.GUC, 1, 0 } },
	{ ten = "KhungGuc", nhom = "Khung", moTa = "mình đang gục", co = { 160, 60 }, nen = T.NEN, trong = 0.35, goc = { 0, 6 } },
	{ ten = "KhungBoss", nhom = "Khung", moTa = "sau tên + máu boss (đang để trong suốt)", co = { 160, 44 }, nen = T.NEN, trong = 1 },
	{ ten = "KhungDongHo", nhom = "Khung", moTa = "sau đồng hồ sương (đang để trong suốt)", co = { 160, 44 }, nen = T.NEN, trong = 1 },
	{ ten = "KhungDoCap", nhom = "Khung", moTa = "sau nút TÚI + cấp (đang để trong suốt)", co = { 160, 50 }, nen = T.NEN, trong = 1 },
	{ ten = "KhungCuon", nhom = "Khung", moTa = "danh sách cuộn: chỉ lấy màu, hình thanh cuộn", lop = "ScrollingFrame", co = { 150, 44 }, nen = T.NEN, trong = 1, cuon = T.VIEN },
	-- bản đồ, dấu
	{ ten = "BanDoNho", nhom = "Dau", moTa = "khung bản đồ góc màn", co = { 90, 90 }, nen = T.NEN, trong = 0.08, vien = { T.VIEN, 2, 0 } },
	{ ten = "BanDoTo", nhom = "Dau", moTa = "khung bản đồ mở to", co = { 130, 90 }, nen = T.NEN, trong = 0, vien = { T.VIEN, 2, 0 } },
	{ ten = "NenDauBanDo", nhom = "Dau", moTa = "miếng nền dưới hình địa điểm", co = { 24, 24 }, nen = T.NEN, trong = 0.2, goc = { 0.2, 0 } },
	{ ten = "DauToi", nhom = "Dau", moTa = "mình trên bản đồ", co = { 15, 15 }, nen = T.NEN, trong = 1, con = nhon(15, 4, T.CHU) },
	{ ten = "DauDongDoi", nhom = "Dau", moTa = "chấm đồng đội trên bản đồ", co = { 10, 10 }, nen = T.NEN, trong = 1, con = { { ten = "NhuomCham", x = 0, y = 0, w = 0, h = 0, phu = true, mau = T.DONG_DOI, goc = TRON, vien = { T.NEN, 1, 0.2 } } } },
	{ ten = "DauXeTang", nhom = "Dau", moTa = "xe tang trên bản đồ", co = { 11, 11 }, nen = { 190, 140, 255 }, trong = 0, vien = { T.CHU, 1.5, 0 } },
	{ ten = "VongBiSan", nhom = "Dau", moTa = "vòng quanh người bị săn trên bản đồ", co = { 24, 24 }, nen = T.NEN, trong = 1, goc = TRON, vien = { T.GUC, 3, 0 } },
	{ ten = "MuiTen", nhom = "Dau", moTa = "mũi tên ở mép màn", co = { 24, 24 }, nen = T.NEN, trong = 1, con = muiTen },
	{ ten = "MuiTenSuong", nhom = "Dau", moTa = "mũi tên chỉ vòng an toàn", co = { 34, 34 }, nen = T.NEN, trong = 1, con = nhon(34, 8, T.CHU, "Nhuom", { T.NEN, 1, 0.35 }) },
	{ ten = "DauGuc", nhom = "Dau", moTa = "dấu trên đầu người gục (game tự lật ngược)", co = { 16, 16 }, nen = T.NEN, trong = 1, con = nhon(16, 5, T.GUC) },
	{ ten = "DauBiSan", nhom = "Dau", moTa = "dấu trên đầu người bị săn (game tự lật ngược)", co = { 18, 18 }, nen = T.NEN, trong = 1, con = nhon(18, 4, T.GUC) },
	{ ten = "ChamKhoa", nhom = "Dau", moTa = "chấm khóa mục tiêu", co = { 14, 14 }, nen = T.CHU, trong = 0, goc = TRON },
	{ ten = "VachKinh", nhom = "Dau", moTa = "vạch màu của mảnh kính ở lò", co = { 5, 37 }, nen = T.NEN, trong = 1, con = { { ten = "NhuomVach", x = 0, y = 0, w = 0, h = 0, phu = true, mau = T.KET_LIEU } } },
	-- chữ: chỉ lấy font, màu viền chữ
	{ ten = "Chu", nhom = "Chu", moTa = "chữ chung của cả game", lop = "TextLabel", co = { 160, 24 }, trong = 1, chu = { T.CHU, "Chữ chung: Sương Âm 123" } },
	{ ten = "ChuTieuDe", nhom = "Chu", moTa = "tên bảng", lop = "TextLabel", co = { 160, 30 }, trong = 1, chu = { T.CHU, "Tên bảng" } },
	{ ten = "ChuThongBao", nhom = "Chu", moTa = "thông báo giữa màn", lop = "TextLabel", co = { 160, 34 }, trong = 1, chu = { T.CHU, "THÔNG BÁO TO" } },
	{ ten = "ChuTenBoss", nhom = "Chu", moTa = "tên boss", lop = "TextLabel", co = { 160, 24 }, trong = 1, chu = { T.CHU, "Kẻ Gác Chuông" } },
	{ ten = "ChuDongHo", nhom = "Chu", moTa = "đồng hồ sương", lop = "TextLabel", co = { 160, 30 }, trong = 1, chu = { T.CHU, "2:45" } },
}

-- ===== tên icon =====
-- Image trống thì game dùng chữ / hình cũ. tests/giao-dien.spec.luau soi: thêm vũ khí, đồ dùng, bùa, địa điểm mới mà quên thêm tên ở đây là hỏng bài
T.ICON = {
	{ "Nut_Danh", "nút đánh" }, { "Nut_Ne", "nút né" }, { "Nut_Do", "nút đỡ" }, { "Nut_Khoa", "nút khóa mục tiêu" }, { "Nut_Binh", "nút uống bình" }, { "Nut_Doi", "nút đổi vũ khí" },
	{ "KyNang_TienPhong", "kỹ năng Tiên Phong" }, { "KyNang_ThoSan", "kỹ năng Thợ Săn" },
	{ "KyNang_ThoKhacAn_lua", "Thợ Khắc Ấn: sắp đặt ấn lửa" }, { "KyNang_ThoKhacAn_gio", "Thợ Khắc Ấn: sắp đặt ấn gió" }, { "KyNang_ThoKhacAn_troi", "Thợ Khắc Ấn: sắp đặt ấn trói" },
	{ "KyNang_KichSi_do", "Kịch Sĩ: đang đeo mặt đỏ" }, { "KyNang_KichSi_trang", "Kịch Sĩ: đang đeo mặt trắng" },
	{ "ChieuCuoi_TienPhong", "chiêu cuối Tiên Phong" }, { "ChieuCuoi_ThoSan", "chiêu cuối Thợ Săn" }, { "ChieuCuoi_ThoKhacAn", "chiêu cuối Thợ Khắc Ấn" }, { "ChieuCuoi_KichSi", "chiêu cuối Kịch Sĩ" },
	{ "VuKhi_ChuyDai", "chùy dài" }, { "VuKhi_GuomDai", "gươm dài" }, { "VuKhi_RiuLon", "rìu lớn" }, { "VuKhi_GiaoDai", "giáo dài" },
	-- moi: thêm sau khi người vẽ đã nhận file, thiếu thì dùng chữ, không báo
	{ "VuKhi_DaoGam", "dao găm", moi = true }, { "VuKhi_KiemBan", "kiếm bản", moi = true }, { "VuKhi_BuaTa", "búa tạ", moi = true }, { "VuKhi_LuoiHai", "lưỡi hái", moi = true },
	{ "Du_theluc", "Thuốc Thể Lực" }, { "Du_bom", "Bom Lửa" }, { "Du_dao", "Dao Ném" }, { "Du_mo", "Mỡ Lửa" }, { "Du_mo_set", "Mỡ Sét", moi = true }, { "Du_mo_thanh", "Mỡ Thánh", moi = true }, { "Du_mo_mau", "Mỡ Máu", moi = true }, { "Du_mo_bang", "Mỡ Băng", moi = true }, { "Du_mo_doc", "Mỡ Độc", moi = true }, { "Du_bui", "Bụi Sao" }, { "Du_suong", "Bùa Trốn Sương" }, { "Du_hoisinh", "Bùa Hồi Sinh" }, { "Du_sanh", "Mảnh Sành", moi = true }, { "Du_keo", "Kẹo Lặng", moi = true }, { "Du_dau", "Đầu Lâu Mồi", moi = true },
	{ "Bua_mau", "bùa máu tối đa" }, { "Bua_satthuong", "bùa sát thương" }, { "Bua_phathe", "bùa phá thế" }, { "Bua_theluc", "bùa thể lực" }, { "Bua_nere", "bùa né" },
	{ "Bua_giap", "bùa giáp" }, { "Bua_hutmau", "bùa hút máu" }, { "Bua_domsang", "bùa Đốm Sáng" }, { "Bua_chanhanh", "bùa chân nhanh" },
	{ "Do_da", "đá rèn" }, { "Do_chia", "chìa khóa" }, { "Do_binh", "bình máu" },
	{ "DiaDiem_TruChuong", "trụ chuông" }, { "DiaDiem_LauDai", "lâu đài" }, { "DiaDiem_PhaoDai", "pháo đài" }, { "DiaDiem_ThiTran", "thị trấn" }, { "DiaDiem_NhaThoLon", "nhà thờ lớn" },
	{ "DiaDiem_NhaNguyen", "nhà nguyện" }, { "DiaDiem_PheTich", "phế tích" }, { "DiaDiem_TraiChinh", "trại chính" }, { "DiaDiem_HamMo", "hầm mỏ" }, { "DiaDiem_Thap", "tháp ấn" },
	{ "DiaDiem_Nguc", "hầm mộ khóa" }, { "DiaDiem_LoRen", "lò rèn" }, { "DiaDiem_BossMap", "boss ngoài map" }, { "DiaDiem_KhoBau", "kho báu" }, { "DiaDiem_Bo", "bọ đeo bùa" },
	{ "DiaDiem_CotGio", "cột gió" }, { "DiaDiem_Dau", "dấu người chơi cắm (vẽ màu trắng, game tô màu từng người)" },
}

return T
