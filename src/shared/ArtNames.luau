-- Hợp đồng giữa CODE và ĐỒ HỌA: những tên code sẽ tìm trong các file art/*.rbxm.
-- Người làm đồ họa sửa hình thoải mái, chỉ cần giữ các tên này. Xem docs/huong-dan-do-hoa.md.
local A = {}

A.SAN = { "TamSan", "DiemBoss", "DiemNguoi" } -- art/SanDau.rbxm
A.VU_KHI = { "ChuyDai" } -- art/VuKhi.rbxm, mỗi món có khối "Cam" (chỗ tay cầm)
A.VU_KHI_MOI = { "GuomDai", "RiuLon", "GiaoDai" } -- art/VuKhiMoi.rbxm, luật như VuKhi
A.VU_KHI_10 = { "DaoGam", "KiemBan", "BuaTa", "LuoiHai" } -- art/VuKhi10.rbxm, luật như VuKhi
A.VU_KHI_MAP3 = { "BuaXich" } -- art/Map3_Do.rbxm (kèm Du_giaidoc, Bua_vooc), luật như VuKhi
A.VU_KHI_FILE = { "VuKhi", "VuKhiMoi", "VuKhi10", "Map3_Do", "VuKhiMap12" } -- VuKhiMap12: KhienGuom (Map 1), RiuDoi, RiuBay (Map 2). Khối CamTrai: phần đó cầm tay trái (BuaMap) -- tìm vũ khí trong mấy file này, file trước thắng
A.CAM = "Cam"

-- art/Quai.rbxm: mỗi con 1 Model, bên trong ráp bộ phận giống boss (Khop là điểm xoay). Con nào không có bộ phận nào thì bỏ
A.QUAI = { "LinhDaoNgu", "ChoTro", "XaThu" }
-- art/DoVat.rbxm: đồ đặt ra map lúc chạy, chân ở y = 0
A.DO_VAT = { "TruChuong", "Ruong", "TuiSang", "DoRoi", "NhaNguyen" }
-- mốc của map trong workspace.BanDo.Moc có ngay từ lúc nạp (server/BoCuc tự gắn theo Map1Data), mốc khác thêm vào đầu trận. Cảnh là workspace.Map1
A.MOC = {
	"TamBanDo", "SanBoss1", "SanBoss2", "SanBoss3", "SanBoss4", "SanBoss5", "SanBoss6",
	"XuatPhat1", "XuatPhat2", "XuatPhat3", "XuatPhat4", "XuatPhat5", "XuatPhat6",
}

-- art/DoVatMoi.rbxm: luật như DoVat. art/Sanh.rbxm: Model Sanh gồm Moc + Hinh như BanDo
A.DO_VAT_MOI = { "XeHang" }
A.SANH = { "TamSanh", "DiemVao", "CongTran", "LoKinh", "NguoiRom", "BiaDa" }
-- art/NhanVat.rbxm: mỗi nhân vật 1 Model, trong đó mỗi bộ phận người (Head, UpperTorso, LeftHand...) là 1 Model có khối "Khop" trùng tâm bộ phận đó.
-- Không cần đủ bộ phận. art/HieuUngNhanVat.rbxm: đồ và hạt của kỹ năng, thiếu thì code dựng khối trơn
A.NHAN_VAT = { "TienPhong", "ThoSan", "ThoKhacAn", "KichSi" }
A.HIEU_UNG_BOSS = { "MatXich", "NuocSau", "SongBun", "BunNo", "DocBay", "TuXich" } -- art/HieuUngBoss.rbxm, thiếu thì khối trơn
A.HIEU_UNG_NHAN_VAT = { "KhienSat", "MuiTen", "MuiTenXuyen", "CocDay", "SoiDay", "TenRoi", "DauAn", "QuatDat", "NoAn", "DoiMatNa", "TungChieu", "BongMua", "BanCung" }
-- khối xám làm người mẫu trong art/mau/KhungNhanVat.rbxm. Lỡ để sót trong NhanVat.rbxm thì game bỏ qua
A.NGUOI_MAU = "NguoiMau"
function A.dropModel(m: Instance)
	for _, x in m:GetDescendants() do
		if x.Name == A.NGUOI_MAU then
			x:Destroy()
		end
	end
end
-- bộ phận này có gì để mặc không (chỉ còn Khop và người mẫu thì coi như chưa vẽ)
function A.drawn(m: Instance?): boolean
	for _, x in m and m:GetDescendants() or {} do
		if x:IsA("BasePart") and x.Name ~= A.KHOP and x.Name ~= A.NGUOI_MAU and not x:FindFirstAncestor(A.NGUOI_MAU) then
			return true
		end
	end
	return false
end

-- art/DiaDiem.rbxm: luật như DoVat (chân ở y = 0, mặt trước -Z). HamMo có 2 Model CanhTrai, CanhPhai (mở thì lún xuống) và Model Xich (mở thì mất).
-- Thư mục Tieng trong DiaDiem.rbxm, SuKien.rbxm: tên nào cũng được, AmThanh tự nạp
A.DIA_DIEM = { "HamMo", "LoRen", "ChiaKhoa", "DaMai" }
A.DIA_DIEM_TIENG = { "MoHam", "LoRen", "NhatChia", "NhatDa" }

-- art/KeGacChuong.rbxm: mỗi bộ phận là 1 Model, trong đó có khối "Khop" (điểm xoay)
A.KHOP = "Khop"
A.BO_PHAN = { "Than", "Dau", "TayTrai", "TayPhai", "ChanTrai", "ChanPhai", "Chuy" }
A.CHA = { Dau = "Than", TayTrai = "Than", TayPhai = "Than", Chuy = "TayPhai" } -- còn lại gắn vào gốc
-- mỗi boss 1 file art/<tên>.rbxm. BO_PHAN: cha phải đứng trước con | MAT: { bộ phận, x, y, z } chỗ loé báo đòn, tính từ Khop
A.BOSS = {
	KeGacChuong = { BO_PHAN = A.BO_PHAN, CHA = A.CHA, MAT = { "Dau", 0, 1.6, -2.5 } },
	CoThuTro = {
		BO_PHAN = { "Goc", "Than", "Tan", "TayTrai", "CangTrai", "TayPhai", "CangPhai" },
		CHA = { Tan = "Than", TayTrai = "Than", CangTrai = "TayTrai", TayPhai = "Than", CangPhai = "TayPhai" },
		MAT = { "Than", 0, 9, -5 },
	},
	CapChoXich = {
		BO_PHAN = { "Than", "Dau", "Ham", "Duoi", "ChanTT", "ChanTP", "ChanST", "ChanSP" }, -- chân trước / sau, trái / phải
		CHA = { Dau = "Than", Ham = "Dau", Duoi = "Than" },
		MAT = { "Dau", 0, 0.8, -2.2 },
		CO = { 0, 4.4, -2.6 }, -- chỗ buộc xích trên cổ, tính từ gốc
	},
	MeDamLay = {
		BO_PHAN = { "Goc", "Than", "Dau", "TayTrai", "CangTrai", "TayPhai", "CangPhai" },
		CHA = { Dau = "Than", TayTrai = "Than", CangTrai = "TayTrai", TayPhai = "Than", CangPhai = "TayPhai" },
		MAT = { "Dau", 0, 0.6, -2 },
		MAT_3 = { "Dau", 0, 2.4, -3.2 }, -- hình to của Map 3
	},
	-- HINH: hiệu ứng riêng (art/HieuUng10.rbxm): tia = miếng bay theo vạch, song = mảnh của vòng sóng, no = nổ ở vòng tròn
	QuyDaBao = {
		BO_PHAN = { "Than", "Dau", "TayTrai", "TayPhai", "ChanTrai", "ChanPhai", "CanhTrai", "CanhPhai" },
		CHA = { Dau = "Than", TayTrai = "Than", TayPhai = "Than", CanhTrai = "Than", CanhPhai = "Than" },
		MAT = { "Dau", 0, 1.1, -1.8 },
		HINH = { tia = "TiaSet", song = "SongGio", no = "SetDanh" },
	},
	VuaSuong = {
		BO_PHAN = { "Than", "Dau", "Ao", "TayTrai", "TayPhai", "Kiem", "ChanTrai", "ChanPhai" },
		CHA = { Dau = "Than", Ao = "Than", TayTrai = "Than", TayPhai = "Than", Kiem = "TayPhai" },
		MAT = { "Dau", 0, 1.3, -1.4 },
		HINH = { tia = "LuoiSuong", song = "SongGio", no = "TiengVong" },
	},
	LaoTuong = {
		BO_PHAN = { "Than", "Dau", "TayTrai", "TayPhai", "ChanTrai", "ChanPhai", "Choang", "GiaoLung", "Guom", "Giao", "GangTrai", "GangPhai" },
		CHA = { Dau = "Than", TayTrai = "Than", TayPhai = "Than", Choang = "Than", GiaoLung = "Than", Guom = "TayPhai", Giao = "TayPhai", GangTrai = "TayTrai", GangPhai = "TayPhai" },
		MAT = { "Dau", 0, 0.7, -1.2 },
		HIEN = { Guom = { true }, GiaoLung = { true }, Choang = { true, true }, Giao = { false, true }, GangTrai = { false, false, true }, GangPhai = { false, false, true } }, -- bộ phận chỉ hiện ở vài pha: [pha] = true
	},
	-- art/Map2_Trum.rbxm. BONG: hình của bóng, thiếu bộ phận nào thì thôi. Hai mặt phụ rời khỏi đầu lúc hai bóng bước ra
	ChuaNaiBaBong = {
		BO_PHAN = { "Than", "Ao", "Dau", "MatTrai", "MatPhai", "TayTrai", "TayPhai", "Gay", "ChanTrai", "ChanPhai" },
		CHA = { Ao = "Than", Dau = "Than", MatTrai = "Dau", MatPhai = "Dau", TayTrai = "Than", TayPhai = "Than", Gay = "TayPhai" },
		MAT = { "Dau", 0, 1.2, -1.4 },
		HIEN = { MatTrai = { true }, MatPhai = { true } },
		BONG = "BongNai",
	},
	-- art/Map3_Trum.rbxm. Dạng hai: áo rơi mất, thứ sống trong xác chui ra từ sống lưng
	LaoLaiDoChim = {
		BO_PHAN = { "Than", "Ao", "Dau", "TayTrai", "TayPhai", "Sao", "ChanTrai", "ChanPhai", "ConThu", "ChiTrai", "ChiPhai" },
		CHA = { Ao = "Than", Dau = "Than", TayTrai = "Than", TayPhai = "Than", Sao = "TayPhai", ConThu = "Than", ChiTrai = "ConThu", ChiPhai = "ConThu" },
		MAT = { "Dau", 0, 1.1, -1.6 },
		HIEN = { Ao = { true }, ConThu = { false, true }, ChiTrai = { false, true }, ChiPhai = { false, true } },
	},
	NuHoangGuong = {
		BO_PHAN = { "Vay", "Than", "Dau", "Vong", "TayTrai", "TayPhai", "Guom" },
		CHA = { Dau = "Than", Vong = "Than", TayTrai = "Than", TayPhai = "Than", Guom = "TayPhai" },
		MAT = { "Dau", 0, 1, -1.2 },
	},
}

A.HIEU_UNG = { -- art/HieuUng.rbxm
	"TrungDon", "DoThuong", "DoChuan", "BaoDon", "SongDat", "NeBui", "HoiMau", "Choang", "KetLieu", "BossChet",
	"VongSong", "VachLao",
}
-- art/HieuUngMoi.rbxm: dấu báo đòn dưới đất và hiệu ứng của boss mới. Thiếu thì code dựng khối trơn, tiếng thì bỏ qua
A.HIEU_UNG_MOI = {
	"VachBao", "VachDay", "VongBao", "VongDay", "VienBao", "LuaVach", "LuaVong", "ReNhon", "SongRe", "ManhBay", "BongDen", "VienBong",
	"LuaRoi", "ReNo", "GuongVo", "TanBien", "HienRa",
}
-- art/HieuUng10.rbxm: trạng thái phát tác trên người địch, và hiệu ứng hai trùm bước 10
A.HIEU_UNG_10 = { "Chat_mau", "Chat_bang", "Chat_doc", "SetDanh", "TiaSet", "LuoiSuong", "SongGio", "TiengVong" }
-- không bắt buộc: có thì dùng, chưa có thì code tự dựng tạm
A.HIEU_UNG_THEM = { "TuongSuong", "ChuongBao" }

-- art/AmThanh.rbxm: 2 thư mục Nhac và Tieng, mỗi tên là 1 Sound (hoặc 1 Folder nhiều Sound, mỗi lần phát bốc một). Thiếu tên nào thì im chỗ đó
A.AM_THANH = {
	NHAC = { "NhacSanh", "NhacNgay", "NhacSuong", "NhacBoss", "NhacBoss2", "NhacTrai", "NhacThang", "NhacThua" },
	TIENG = {
		"VungNhe", "VungNang", "TrungDon", "KetLieu", "DoThuong", "DoChuan", "VoThe", "TrungMinh", "NgaXuong", "Ne", "UongBinh", "HoiMau", "CuuDay",
		"ChieuDay", "BanCung", "KN_TienPhong", "CC_TienPhong", "KN_ThoSan", "CC_ThoSan", "KN_ThoKhacAn", "CC_ThoKhacAn", "KN_KichSi", "CC_KichSi", "NoAn",
		"BaoDon", "Gio_KeGacChuong", "Gio_CoThuTro", "Gio_NuHoangGuong", "Gio_CapChoXich", "Gio_MeDamLay", "Gam_KeGacChuong", "Gam_CoThuTro",
		"Gam_NuHoangGuong", "Gam_CapChoXich", "Gam_MeDamLay", "SongDat", "TuXich", "BunNo", "GuongVo", "LuaRoi", "ReNo", "BossChem", "HienRa", "TanBien",
		"Choang", "BossChet", "QuaiGio", "QuaiChet", "MoRuong", "CauNguyen", "ThapChuong", "MuaDo", "NhatDo", "LenCap", "NutBam", "MoBang",
	},
	-- chưa có tiếng riêng thì mượn tiếng này. Thêm Sound đúng tên vào AmThanh.rbxm hoặc SuKien.rbxm (thư mục Tieng) là thay được
	MUON = {
		Gio_QuyDaBao = "Gio_CapChoXich", Gam_QuyDaBao = "Gam_CoThuTro", Gio_VuaSuong = "Gio_NuHoangGuong", Gam_VuaSuong = "Gam_KeGacChuong",
		Gio_ChuaNaiBaBong = "Gio_CapChoXich", Gam_ChuaNaiBaBong = "Gam_CoThuTro",
		Gio_LaoLaiDoChim = "Gio_MeDamLay", Gam_LaoLaiDoChim = "Gam_MeDamLay",
		Gio_LaoTuong = "Gio_KeGacChuong", Gam_LaoTuong = "Gam_KeGacChuong",
		SetDanh = "LuaRoi", TiengVong = "BossChem", Chat_mau = "TrungDon", Chat_bang = "GuongVo", Chat_doc = "BunNo",
		SK_XeTang = "ThapChuong", SK_TanLua = "KN_ThoKhacAn", SK_KeSan = "Gam_CapChoXich", GatDon = "DoThuong", VoThung = "ReNo", NemDo = "Ne", BomNo = "LuaRoi", PhaCua = "TuXich",
		CQ_Lun = "BaoDon", CQ_Ten = "BanCung", CQ_CuaMo = "TuXich", CQ_CuaDong = "TuXich", CQ_Gat = "TuXich", CQ_Den = "CauNguyen", CQ_ChuongLon = "ThapChuong", CQ_ChuongDot = "Gam_KeGacChuong", CQ_ChuongXong = "CC_ThoKhacAn", CQ_ChuongHong = "TuXich", CQ_Te = "CC_ThoKhacAn", CQ_Nghi = "QuaiGio", CQ_Bao = "Gam_CapChoXich", VoSanh = "GuongVo", DauLau = "TuXich",
		NuocXa = "BunNo", VanRang = "BanCung",
		R_MatTat = "BunNo", R_CayDay = "BanCung", R_CayQuet = "VungNang", R_La = "Ne", R_HoSup = "BunNo", R_Roi = "NgaXuong", R_Vong = "TuXich", R_QuaKeu = "QuaiGio", R_QuaRot = "QuaiChet" },
}

-- trả về danh sách tên bị thiếu
function A.missing(folder: Instance?, names: { string }): { string }
	local out = {}
	for _, n in names do
		if not folder or not folder:FindFirstChild(n, true) then
			table.insert(out, n)
		end
	end
	return out
end

return A
