-- Dáng quái ban ngày. Luật góc như Poses.luau (độ): tay, chân x dương = ra trước; thân, đầu x ÂM = ngả ra trước; u = 1 ĐÚNG lúc trúng.
-- VuKhi của lính: vẽ đứng thẳng (lưỡi lên trên) như chùy của boss. Nỏ của xạ thủ: vẽ nằm ngang, mũi nhìn -Z.
-- Chó: đòn Can mốc u = 1 là lúc bật người lao đi.
local P = {}

P.BO = { LinhDaoNgu = "NGUOI", XaThu = "NO", ChoTro = "CHO", CanhMoBua = "BUA", CanhMoKiem = "KIEM", CanhMoDen = "DEN", KeSan = "SAN",
	HiepSiSat = "GIAP", KeNemVac = "VAC", VeBinhLe = "LE", KhongLoDa = "DA", SoiXam = "SOI", PhuThuyTro = "TRO", KySiGiao = "GIAO", DoTe = "TE", CaiNgucXich = "XICH", VuaGiaSat = "VUA", DaiTuTe = "TUTE", QuaChanSat = "QUA", BoDeoBua = "BODEO", LinhCanh = "CANH",
	GocCayRinh = "GOC", NaiSo = "NAI", ThoDotThan = "DOT", KeGaiBay = "GAI", LonThan = "LON", ThoSanCutSung = "CUNG", NguoiGanhThan = "GANH",
	ThoNemRiu = "RIU", RetRe = "RET", GauThan = "GAU", BaMoiToQua = "MOI",
	DiaBun = "DIA", KeThoiPhiTieu = "TIEU", NamDiBo = "NAM", KeGiuCong = "CONG", NguoiChetDuoi = "DUOI", CuaMangMo = "CUA", LinhCheoThuyen = "CHEO",
	LinhKhienThap = "KHIEN", KeThoiKen = "KEN",
	MuLuoiChim = "LUOI", CaNuotChuong = "CA", ThoLanNang = "LANG", ThoLanNhe = "LNHE",
}
P.THU = { CHO = true, NAI = true, LON = true, SOI = true, BODEO = true, RET = true, GAU = true, DIA = true, CUA = true, CA = true } -- bộ dáng 4 chân, bộ phận theo PHAN_CHO
P.PHAN_NGUOI = { "Than", "Dau", "TayTrai", "TayPhai", "VuKhi", "ChanTrai", "ChanPhai" } -- cha đứng trước con
P.PHAN_CHO = { "Than", "Dau", "ChanTT", "ChanTP", "ChanST", "ChanSP", "Duoi" }
P.CHA_NGUOI = { Dau = "Than", TayTrai = "Than", TayPhai = "Than", VuKhi = "TayPhai" }
P.CHA_CHO = { Dau = "Than", ChanTT = "Than", ChanTP = "Than", ChanST = "Than", ChanSP = "Than", Duoi = "Than" }

-- Quạ Chân Sắt: chân gắn vào gốc như người, cánh hai đốt
P.PHAN_QUA = { "Than", "Dau", "Duoi", "CanhTrai", "CanhPhai", "CanhTraiNgoai", "CanhPhaiNgoai", "ChanTrai", "ChanPhai" }
P.CHA_QUA = { Dau = "Than", Duoi = "Than", CanhTrai = "Than", CanhPhai = "Than", CanhTraiNgoai = "CanhTrai", CanhPhaiNgoai = "CanhPhai" }
-- Người Gánh Than: thêm hai sọt treo ở đòn gánh trên lưng
P.PHAN_GANH = { "Than", "Dau", "TayTrai", "TayPhai", "VuKhi", "SotTrai", "SotPhai", "ChanTrai", "ChanPhai" }
P.CHA_GANH = { Dau = "Than", TayTrai = "Than", TayPhai = "Than", VuKhi = "TayPhai", SotTrai = "Than", SotPhai = "Than" }
-- Lợn Than, Thợ Săn: thêm một món đánh gãy được
P.PHAN_LON, P.CHA_LON = table.clone(P.PHAN_CHO), table.clone(P.CHA_CHO)
table.insert(P.PHAN_LON, "NanhTrai")
P.CHA_LON.NanhTrai = "Dau"
P.PHAN_CUNG, P.CHA_CUNG = table.clone(P.PHAN_NGUOI), table.clone(P.CHA_NGUOI)
table.insert(P.PHAN_CUNG, "GacTrai")
P.CHA_CUNG.GacTrai = "Dau"
-- Map 3: cua có hai càng, mụ lưới có hai cần chống lưới, cá có hàm và quả chuông trong bụng
local RIENG = {
	CUA = { P.PHAN_CHO, P.CHA_CHO, { CangTrai = "Than", CangPhai = "Than" } },
	LUOI = { P.PHAN_NGUOI, P.CHA_NGUOI, { SaoTrai = "Than", SaoPhai = "Than" } },
	CA = { P.PHAN_CHO, P.CHA_CHO, { Ham = "Dau", Chuong = "Than" } },
}
for _, r in RIENG do
	r[1], r[2] = table.clone(r[1]), table.clone(r[2])
	for name, cha in r[3] do
		table.insert(r[1], name)
		r[2][name] = cha
	end
end
-- tên bộ phận (cha trước con) và cha của từng bộ phận theo bộ dáng
function P.boPhan(set: string?)
	if RIENG[set] then
		return RIENG[set][1], RIENG[set][2]
	elseif set == "QUA" then
		return P.PHAN_QUA, P.CHA_QUA
	elseif set == "GANH" then
		return P.PHAN_GANH, P.CHA_GANH
	elseif set == "LON" then
		return P.PHAN_LON, P.CHA_LON
	elseif set == "CUNG" then
		return P.PHAN_CUNG, P.CHA_CUNG
	elseif P.THU[set] then
		return P.PHAN_CHO, P.CHA_CHO
	end
	return P.PHAN_NGUOI, P.CHA_NGUOI
end

local DUNG = { u = 0, TayPhai = { 28, 0, 8 }, TayTrai = { 30, 0, -10 }, VuKhi = { -78, 0, 0 } }
local function ve() -- về thế đứng
	local k = table.clone(DUNG)
	k.u = 2
	return k
end

P.NGUOI = {
	Dung = { DUNG },
	ChemDon = { -- chém chéo từ vai phải xuống
		DUNG,
		{ u = 0.55, Than = { 8, -36, 0 }, Dau = { 0, 26, 0 }, TayPhai = { 150, 0, 26 }, TayTrai = { 55, 0, -4 }, ChanPhai = { -16, 0, 0 }, ChanTrai = { 12, 0, 0 }, VuKhi = { -138, 0, 0 } },
		{ u = 0.85, Than = { 11, -44, 0 }, Dau = { 0, 32, 0 }, TayPhai = { 160, 0, 28 }, TayTrai = { 60, 0, 0 }, ChanPhai = { -20, 0, 0 }, ChanTrai = { 14, 0, 0 }, VuKhi = { -136, 0, 0 } },
		{ u = 1, cao = -0.3, Than = { -20, 18, 0 }, TayPhai = { 84, 0, -4 }, TayTrai = { 10, 0, -30 }, ChanPhai = { -22, 0, 0 }, ChanTrai = { 30, 0, 0 }, VuKhi = { -166, 0, 0 } },
		{ u = 1.4, cao = -0.3, Than = { -22, 36, 0 }, TayPhai = { 50, 0, -26 }, TayTrai = { 0, 0, -34 }, ChanPhai = { -22, 0, 0 }, ChanTrai = { 30, 0, 0 }, VuKhi = { -160, 0, 0 } },
		ve(),
	},
	ChemDoi = { -- quét ngang phải sang trái, giữ người vặn để nối
		DUNG,
		{ u = 0.7, Than = { 0, -58, 0 }, Dau = { 0, 44, 0 }, TayPhai = { 82, 0, 52 }, TayTrai = { 50, 0, 0 }, ChanPhai = { -14, 0, 0 }, VuKhi = { -165, 0, 0 } },
		{ u = 1, cao = -0.2, Than = { -8, 10, 0 }, TayPhai = { 86, 0, 14 }, TayTrai = { 10, 0, -26 }, ChanTrai = { 24, 0, 0 }, ChanPhai = { -18, 0, 0 }, VuKhi = { -168, 0, 0 } },
		{ u = 1.6, cao = -0.2, Than = { -8, 56, 0 }, Dau = { 0, -36, 0 }, TayPhai = { 84, 0, -28 }, TayTrai = { 0, 0, -30 }, ChanTrai = { 24, 0, 0 }, ChanPhai = { -18, 0, 0 }, VuKhi = { -166, 0, 0 } },
		{ u = 2, cao = -0.2, Than = { -6, 58, 0 }, Dau = { 0, -38, 0 }, TayPhai = { 84, 0, -30 }, VuKhi = { -166, 0, 0 } },
	},
	ChemHai = { -- chém trả từ trái sang phải
		{ u = 0, cao = -0.2, Than = { -6, 58, 0 }, Dau = { 0, -38, 0 }, TayPhai = { 84, 0, -30 }, VuKhi = { -166, 0, 0 } },
		{ u = 0.75, cao = -0.3, Than = { 2, 70, 0 }, Dau = { 0, -50, 0 }, TayPhai = { 96, 0, -46 }, TayTrai = { 30, 0, -20 }, ChanTrai = { 18, 0, 0 }, VuKhi = { -172, 0, 0 } },
		{ u = 1, cao = -0.3, Than = { -14, -6, 0 }, TayPhai = { 88, 0, 6 }, TayTrai = { -10, 0, -30 }, ChanPhai = { 26, 0, 0 }, ChanTrai = { -18, 0, 0 }, VuKhi = { -168, 0, 0 } },
		{ u = 1.35, cao = -0.2, Than = { -12, -50, 0 }, Dau = { 0, 30, 0 }, TayPhai = { 74, 0, 46 }, TayTrai = { -10, 0, -20 }, ChanPhai = { 26, 0, 0 }, ChanTrai = { -18, 0, 0 }, VuKhi = { -160, 0, 0 } },
		ve(),
	},
	BoManh = { -- đội trưởng: hai tay giơ cao rồi bổ
		DUNG,
		{ u = 0.45, Than = { 12, -8, 0 }, TayPhai = { 165, 0, 4 }, TayTrai = { 130, 0, 18 }, ChanPhai = { -16, 0, 0 }, VuKhi = { -149, 0, 0 } },
		{ u = 0.88, cao = 0.2, Than = { 20, -10, 0 }, Dau = { -10, 0, 0 }, TayPhai = { 178, 0, 4 }, TayTrai = { 145, 0, 18 }, ChanPhai = { -20, 0, 0 }, ChanTrai = { 14, 0, 0 }, VuKhi = { -143, 0, 0 } },
		{ u = 1, cao = -0.5, Than = { -36, 0, 0 }, TayPhai = { 92, 0, 2 }, TayTrai = { 60, 0, 16 }, ChanTrai = { 32, 0, 0 }, ChanPhai = { -20, 0, 0 }, VuKhi = { -181, 0, 0 } },
		{ u = 1.5, cao = -0.5, Than = { -38, 0, 0 }, Dau = { 14, 0, 0 }, TayPhai = { 90, 0, 2 }, TayTrai = { 50, 0, 10 }, ChanTrai = { 32, 0, 0 }, ChanPhai = { -20, 0, 0 }, VuKhi = { -178, 0, 0 } },
		ve(),
	},
	Khung = { { u = 0, Than = { 22, 14, 0 }, Dau = { 16, 0, 0 }, TayPhai = { -6, 0, 28 }, TayTrai = { -10, 0, -28 }, ChanPhai = { -14, 0, 0 }, VuKhi = { -60, 0, 0 } } },
	Choang = { { u = 0, cao = -1.1, Than = { -34, 0, 8 }, Dau = { -28, 0, 12 }, TayPhai = { 24, 0, 6 }, TayTrai = { 20, 0, -6 }, ChanTrai = { 66, 0, 0 }, ChanPhai = { -34, 0, 0 }, VuKhi = { -130, 0, 0 } } },
	Chet = { { u = 0, cao = -1.9, Than = { -78, 0, 10 }, Dau = { -20, 0, 0 }, TayPhai = { 110, 0, 30 }, TayTrai = { 110, 0, -30 }, ChanTrai = { -60, 0, 0 }, ChanPhai = { -66, 0, 0 }, VuKhi = { -120, 0, 0 } } },
}

P.CANH = table.clone(P.NGUOI) -- lính canh: như lính đao, thêm dáng đưa tù và lên miệng
P.CANH.ThoiTu = { { u = 0, Than = { 6, 0, 0 }, TayPhai = { 118, 0, -11 }, TayTrai = { 40, 0, -10 }, VuKhi = { 170, -4, -28 } } }
-- tay thẳng không khuỷu dài hơn quãng vai tới miệng, xoay không thì tù và không tới miệng được: dời nó dọc bàn tay (stud), đầu nhỏ ở miệng, tay đỡ gần loe
P.DOI_THOI_TU = { VuKhi = { -0.55, 0.82, -0.03 } }

local CAM_NO = { u = 0, TayPhai = { 38, 0, 0 }, TayTrai = { 50, 0, 14 }, VuKhi = { -62, 0, 0 } }
P.NO = {
	Dung = { CAM_NO },
	BanNo = {
		CAM_NO,
		{ u = 0.3, Than = { -4, -14, 0 }, Dau = { 2, 14, 0 }, TayPhai = { 90, 0, -4 }, TayTrai = { 86, 0, 26 }, ChanTrai = { 16, 0, 0 }, ChanPhai = { -16, 0, 0 }, VuKhi = { -86, 0, 0 } },
		{ u = 0.9, cao = -0.2, Than = { -8, -16, 0 }, Dau = { 2, 16, 0 }, TayPhai = { 96, 0, -4 }, TayTrai = { 90, 0, 26 }, ChanTrai = { 20, 0, 0 }, ChanPhai = { -20, 0, 0 }, VuKhi = { -88, 0, 0 } },
		{ u = 1, cao = -0.2, Than = { -6, -16, 0 }, Dau = { 2, 16, 0 }, TayPhai = { 96, 0, -4 }, TayTrai = { 90, 0, 26 }, ChanTrai = { 20, 0, 0 }, ChanPhai = { -20, 0, 0 }, VuKhi = { -90, 0, 0 } },
		{ u = 1.2, Than = { 8, -14, 0 }, TayPhai = { 104, 0, -4 }, TayTrai = { 92, 0, 26 }, ChanTrai = { 16, 0, 0 }, ChanPhai = { -20, 0, 0 }, VuKhi = { -96, 0, 0 } },
		{ u = 1.6, Than = { -16, 0, 0 }, Dau = { -12, 0, 0 }, TayPhai = { 60, 0, -4 }, TayTrai = { 44, 0, 24 }, VuKhi = { -100, 0, 0 } },
		{ u = 2, TayPhai = { 38, 0, 0 }, TayTrai = { 50, 0, 14 }, VuKhi = { -62, 0, 0 } },
	},
	Khung = { { u = 0, Than = { 24, -12, 0 }, Dau = { 16, 0, 0 }, TayPhai = { 50, 0, 20 }, TayTrai = { -10, 0, -30 }, ChanTrai = { -14, 0, 0 }, VuKhi = { -30, 0, 0 } } },
	Choang = { { u = 0, cao = -1.1, Than = { -34, 0, -8 }, Dau = { -28, 0, -12 }, TayPhai = { 24, 0, 6 }, TayTrai = { 20, 0, -6 }, ChanTrai = { 66, 0, 0 }, ChanPhai = { -34, 0, 0 }, VuKhi = { -30, 0, 0 } } },
	Chet = { { u = 0, cao = -1.9, Than = { -78, 0, -10 }, Dau = { -20, 0, 0 }, TayPhai = { 110, 0, 30 }, TayTrai = { 110, 0, -30 }, ChanTrai = { -60, 0, 0 }, ChanPhai = { -66, 0, 0 }, VuKhi = { -30, 0, 0 } } },
}

local BON = { u = 0, Dau = { -4, 0, 0 }, Duoi = { 0, 0, 0 } }
P.CHO = {
	Dung = { BON },
	Can = {
		BON,
		{ u = 0.35, cao = -0.6, Than = { -7, 0, 0 }, Dau = { 14, 0, 0 }, ChanTT = { 34, 0, 0 }, ChanTP = { 26, 0, 0 }, ChanST = { 30, 0, 0 }, ChanSP = { 36, 0, 0 }, Duoi = { -30, 0, 0 } },
		{ u = 0.9, cao = -0.95, Than = { 9, 0, 0 }, Dau = { -8, 0, 0 }, ChanTT = { 48, 0, 0 }, ChanTP = { 40, 0, 0 }, ChanST = { 46, 0, 0 }, ChanSP = { 52, 0, 0 }, Duoi = { -40, 0, 0 } },
		{ u = 1, cao = 0.2, Than = { 12, 0, 0 }, Dau = { 10, 0, 0 }, ChanTT = { 60, 0, 0 }, ChanTP = { 52, 0, 0 }, ChanST = { -50, 0, 0 }, ChanSP = { -58, 0, 0 }, Duoi = { 20, 0, 0 } },
		{ u = 1.2, cao = 0.9, Than = { 0, 0, 0 }, Dau = { 24, 0, 0 }, ChanTT = { 74, 0, 0 }, ChanTP = { 66, 0, 0 }, ChanST = { -66, 0, 0 }, ChanSP = { -72, 0, 0 }, Duoi = { 30, 0, 0 } },
		{ u = 1.4, cao = -0.3, Than = { -12, 0, 0 }, Dau = { -16, 0, 0 }, ChanTT = { 24, 0, 0 }, ChanTP = { 14, 0, 0 }, ChanST = { 24, 0, 0 }, ChanSP = { 30, 0, 0 }, Duoi = { 10, 0, 0 } },
		{ u = 1.8, cao = -0.2, Than = { -4, 0, 0 }, Dau = { -14, 14, 0 } },
		{ u = 2, Dau = { -4, 0, 0 }, Duoi = { 0, 0, 0 } },
	},
	Khung = { { u = 0, cao = -0.2, Than = { 10, 18, -8 }, Dau = { 22, 24, 0 }, ChanTT = { 30, 0, 0 }, ChanTP = { 10, 0, 0 }, ChanST = { 20, 0, 0 }, ChanSP = { -10, 0, 0 }, Duoi = { -40, 0, 0 } } },
	Choang = { { u = 0, cao = -1.2, Than = { -6, 0, 14 }, Dau = { -30, 0, 16 }, ChanTT = { 60, 0, 0 }, ChanTP = { 66, 0, 0 }, ChanST = { 60, 0, 0 }, ChanSP = { 56, 0, 0 }, Duoi = { -50, 0, 0 } } },
	Chet = { { u = 0, cao = -1.4, Than = { 0, 0, 82 }, Dau = { -14, 0, 0 }, ChanTT = { 20, 0, 0 }, ChanTP = { 34, 0, 0 }, ChanST = { -20, 0, 0 }, ChanSP = { -34, 0, 0 }, Duoi = { -20, 0, 0 } } },
}

-- ===== kẻ canh mộ, kẻ săn: bộ phận như lính, vũ khí cũng vẽ đứng thẳng, tay nắm ở KhopXoay =====
-- từ dáng nghỉ d, trả về hàm tạo mốc về thế đứng
local function rest(d)
	return function()
		local k = table.clone(d)
		k.u = 2
		return k
	end
end

-- Búa: vác búa trên vai, đi khom, đòn nào cũng lấy đà rất dài
local VAC = { u = 0, cao = -0.2, Than = { -8, 6, 0 }, Dau = { 4, -6, 0 }, TayPhai = { 62, 0, 4 }, TayTrai = { 24, 0, -12 }, VuKhi = { -22, 0, 0 } }
local veBua = rest(VAC)
P.BUA = {
	Dung = { VAC },
	BuaBo = { -- hai tay giơ búa qua đầu, ngả hẳn ra sau rồi bổ thẳng
		VAC,
		{ u = 0.5, cao = 0.1, Than = { 14, -8, 0 }, Dau = { -6, 0, 0 }, TayPhai = { 160, 0, 6 }, TayTrai = { 140, 0, 18 }, ChanPhai = { -18, 0, 0 }, VuKhi = { -132, 0, 0 } },
		{ u = 0.88, cao = 0.3, Than = { 24, -10, 0 }, Dau = { -14, 0, 0 }, TayPhai = { 182, 0, 6 }, TayTrai = { 158, 0, 18 }, ChanPhai = { -24, 0, 0 }, ChanTrai = { 16, 0, 0 }, VuKhi = { -138, 0, 0 } },
		{ u = 1, cao = -0.8, Than = { -40, 0, 0 }, Dau = { 14, 0, 0 }, TayPhai = { 84, 0, 2 }, TayTrai = { 70, 0, 14 }, ChanTrai = { 36, 0, 0 }, ChanPhai = { -24, 0, 0 }, VuKhi = { -146, 0, 0 } },
		{ u = 1.55, cao = -0.8, Than = { -42, 0, 0 }, Dau = { 18, 0, 0 }, TayPhai = { 82, 0, 2 }, TayTrai = { 62, 0, 12 }, ChanTrai = { 36, 0, 0 }, ChanPhai = { -24, 0, 0 }, VuKhi = { -144, 0, 0 } },
		veBua(),
	},
	BuaQuet = { -- vặn cả người sang phải, búa kéo lê phía sau, quét ngang
		VAC,
		{ u = 0.75, cao = -0.5, Than = { -8, -78, 0 }, Dau = { 0, 56, 0 }, TayPhai = { 60, 0, 46 }, TayTrai = { 64, 0, 16 }, ChanPhai = { -20, 0, 0 }, ChanTrai = { 14, 0, 0 }, VuKhi = { -150, 0, 0 } },
		{ u = 1, cao = -0.5, Than = { -10, 8, 0 }, TayPhai = { 76, 0, 18 }, TayTrai = { 30, 0, -24 }, ChanTrai = { 26, 0, 0 }, ChanPhai = { -20, 0, 0 }, VuKhi = { -160, 0, 0 } },
		{ u = 1.35, cao = -0.4, Than = { -8, 84, 0 }, Dau = { 0, -50, 0 }, TayPhai = { 76, 0, -10 }, TayTrai = { 6, 0, -40 }, ChanTrai = { 26, 0, 0 }, ChanPhai = { -20, 0, 0 }, VuKhi = { -160, 0, 0 } },
		veBua(),
	},
	BuaDat = { -- nhảy nhấc người, nện búa xuống sát chân: sóng đá quanh mình
		VAC,
		{ u = 0.4, cao = -0.9, Than = { -18, 0, 0 }, TayPhai = { 40, 0, 20 }, TayTrai = { 40, 0, -20 }, ChanTrai = { 30, 0, 0 }, ChanPhai = { 26, 0, 0 }, VuKhi = { -60, 0, 0 } },
		{ u = 0.85, cao = 1.5, Than = { 20, 0, 0 }, Dau = { -18, 0, 0 }, TayPhai = { 174, 0, 14 }, TayTrai = { 168, 0, -4 }, ChanTrai = { 44, 0, 0 }, ChanPhai = { 30, 0, 0 }, VuKhi = { -170, 0, 0 } },
		{ u = 1, cao = -1.1, Than = { -44, 0, 0 }, Dau = { 20, 0, 0 }, TayPhai = { 60, 0, 6 }, TayTrai = { 58, 0, 2 }, ChanTrai = { 58, 0, 0 }, ChanPhai = { -30, 0, 0 }, VuKhi = { -104, 0, 0 } },
		{ u = 1.6, cao = -1.1, Than = { -46, 0, 0 }, Dau = { 24, 0, 0 }, TayPhai = { 60, 0, 6 }, TayTrai = { 56, 0, 2 }, ChanTrai = { 58, 0, 0 }, ChanPhai = { -30, 0, 0 }, VuKhi = { -102, 0, 0 } },
		veBua(),
	},
	BuaHuc = { -- hạ vai trái rồi lao
		VAC,
		{ u = 0.7, cao = -0.9, Than = { -26, -44, 0 }, Dau = { 16, 32, 0 }, TayPhai = { -30, 0, 14 }, TayTrai = { 70, 0, 30 }, ChanTrai = { 32, 0, 0 }, ChanPhai = { -36, 0, 0 }, VuKhi = { -30, 0, 0 } },
		{ u = 1, cao = -0.7, Than = { -42, -50, 0 }, Dau = { 28, 36, 0 }, TayPhai = { -46, 0, 14 }, TayTrai = { 82, 0, 40 }, ChanTrai = { -34, 0, 0 }, ChanPhai = { 36, 0, 0 }, VuKhi = { -20, 0, 0 } },
		{ u = 1.5, cao = -0.7, Than = { -38, -46, 0 }, Dau = { 24, 34, 0 }, TayPhai = { -40, 0, 14 }, TayTrai = { 76, 0, 40 }, ChanTrai = { 34, 0, 0 }, ChanPhai = { -30, 0, 0 }, VuKhi = { -24, 0, 0 } },
		veBua(),
	},
	Khung = { { u = 0, Than = { 14, 10, 0 }, Dau = { 10, 0, 0 }, TayPhai = { 40, 0, 20 }, TayTrai = { -6, 0, -24 }, ChanPhai = { -12, 0, 0 }, VuKhi = { -30, 0, 0 } } },
	Choang = { { u = 0, cao = -1.5, Than = { -38, 0, 8 }, Dau = { -26, 0, 12 }, TayPhai = { 46, 0, 6 }, TayTrai = { 16, 0, -10 }, ChanTrai = { 66, 0, 0 }, ChanPhai = { -36, 0, 0 }, VuKhi = { -8, 0, 0 } } },
	Chet = { { u = 0, cao = -2.6, Than = { -78, 0, 10 }, Dau = { -20, 0, 0 }, TayPhai = { 166, 0, 24 }, TayTrai = { 160, 0, -30 }, ChanTrai = { -78, 0, 0 }, ChanPhai = { -84, 0, 0 }, VuKhi = { -178, 0, 0 } } },
}

-- Kiếm: đứng nghiêng, mũi kiếm chúc xuống đất phía sau
local HA = { u = 0, Than = { -4, -22, 0 }, Dau = { 0, 20, 0 }, TayPhai = { 8, 0, 16 }, TayTrai = { 24, 0, -14 }, ChanTrai = { 10, 0, 0 }, ChanPhai = { -10, 0, 0 }, VuKhi = { -120, 0, 0 } }
local veKiem = rest(HA)
P.KIEM = {
	Dung = { HA },
	KiemChem = { -- nhát 1: từ phải sang trái, giữ người vặn để nối
		HA,
		{ u = 0.7, Than = { 4, -66, 0 }, Dau = { 0, 50, 0 }, TayPhai = { 104, 0, 50 }, TayTrai = { 56, 0, 4 }, ChanPhai = { -18, 0, 0 }, ChanTrai = { 14, 0, 0 }, VuKhi = { -124, 0, 0 } },
		{ u = 1, cao = -0.3, Than = { -14, 12, 0 }, TayPhai = { 84, 0, 10 }, TayTrai = { 0, 0, -34 }, ChanTrai = { 30, 0, 0 }, ChanPhai = { -24, 0, 0 }, VuKhi = { -166, 0, 0 } },
		{ u = 2, cao = -0.3, Than = { -10, 60, 0 }, Dau = { 0, -40, 0 }, TayPhai = { 80, 0, -30 }, TayTrai = { -6, 0, -30 }, ChanTrai = { 28, 0, 0 }, ChanPhai = { -20, 0, 0 }, VuKhi = { -166, 0, 0 } },
	},
	KiemTra = { -- nhát 2: vung ngược lên từ bên trái
		{ u = 0, cao = -0.3, Than = { -10, 60, 0 }, Dau = { 0, -40, 0 }, TayPhai = { 80, 0, -30 }, TayTrai = { -6, 0, -30 }, ChanTrai = { 28, 0, 0 }, ChanPhai = { -20, 0, 0 }, VuKhi = { -166, 0, 0 } },
		{ u = 0.75, cao = -0.4, Than = { 0, 78, 0 }, Dau = { 0, -56, 0 }, TayPhai = { 112, 0, -50 }, TayTrai = { 30, 0, -16 }, ChanTrai = { 20, 0, 0 }, ChanPhai = { -10, 0, 0 }, VuKhi = { -136, 0, 0 } },
		{ u = 1, cao = -0.3, Than = { -14, -8, 0 }, TayPhai = { 88, 0, 8 }, TayTrai = { -16, 0, -34 }, ChanPhai = { 28, 0, 0 }, ChanTrai = { -20, 0, 0 }, VuKhi = { -168, 0, 0 } },
		{ u = 2, cao = -0.3, Than = { -8, -46, 0 }, Dau = { 0, 34, 0 }, TayPhai = { 60, 0, 40 }, TayTrai = { 40, 0, -10 }, ChanPhai = { 22, 0, 0 }, ChanTrai = { -16, 0, 0 }, VuKhi = { -150, 0, 0 } },
	},
	KiemDam = { -- nhát 3: thu kiếm ngang hông rồi đâm thẳng
		{ u = 0, cao = -0.3, Than = { -8, -46, 0 }, Dau = { 0, 34, 0 }, TayPhai = { 60, 0, 40 }, TayTrai = { 40, 0, -10 }, ChanPhai = { 22, 0, 0 }, ChanTrai = { -16, 0, 0 }, VuKhi = { -150, 0, 0 } },
		{ u = 0.8, cao = -0.7, Than = { -10, -56, 0 }, Dau = { 4, 48, 0 }, TayPhai = { -34, 0, 10 }, TayTrai = { 84, 0, 6 }, ChanTrai = { 34, 0, 0 }, ChanPhai = { -34, 0, 0 }, VuKhi = { -46, 0, 0 } },
		{ u = 1, cao = -0.6, Than = { -22, 24, 0 }, Dau = { 10, -18, 0 }, TayPhai = { 88, 0, -2 }, TayTrai = { -30, 0, -20 }, ChanTrai = { 40, 0, 0 }, ChanPhai = { -40, 0, 0 }, VuKhi = { -156, 0, 0 } },
		{ u = 1.5, cao = -0.6, Than = { -26, 28, 0 }, Dau = { 12, -20, 0 }, TayPhai = { 90, 0, -4 }, TayTrai = { -34, 0, -20 }, ChanTrai = { 42, 0, 0 }, ChanPhai = { -42, 0, 0 }, VuKhi = { -154, 0, 0 } },
		veKiem(),
	},
	KiemXoay = { -- cuộn người lấy đà thật thấp rồi quét một vòng
		HA,
		{ u = 0.8, cao = -1, Than = { -14, -104, 0 }, Dau = { 6, 72, 0 }, TayPhai = { 74, 0, 34 }, TayTrai = { 70, 0, 20 }, ChanTrai = { 34, 0, 0 }, ChanPhai = { -30, 0, 0 }, VuKhi = { -160, 0, 0 } },
		{ u = 1, cao = -0.6, Than = { -8, 20, 0 }, TayPhai = { 84, 0, 30 }, TayTrai = { 30, 0, -60 }, ChanTrai = { 24, 0, 0 }, ChanPhai = { -24, 0, 0 }, VuKhi = { -172, 0, 0 } },
		{ u = 1.25, cao = -0.4, Than = { -4, 170, 0 }, TayPhai = { 84, 0, 20 }, TayTrai = { 20, 0, -60 }, ChanTrai = { -14, 0, 0 }, ChanPhai = { 20, 0, 0 }, VuKhi = { -170, 0, 0 } },
		{ u = 1.5, cao = -0.4, Than = { -6, 176, 0 }, Dau = { 0, -30, 0 }, TayPhai = { 70, 0, 10 }, TayTrai = { 10, 0, -40 }, VuKhi = { -164, 0, 0 } },
		veKiem(),
	},
	KiemLao = { -- khuỵu gối, kiếm chĩa ngang vai, rồi phóng tới
		HA,
		{ u = 0.8, cao = -1.1, Than = { -26, -34, 0 }, Dau = { 18, 30, 0 }, TayPhai = { 20, 0, 40 }, TayTrai = { 88, 0, 10 }, ChanTrai = { 50, 0, 0 }, ChanPhai = { -44, 0, 0 }, VuKhi = { -88, 0, 0 } },
		{ u = 1, cao = -0.7, Than = { -40, 16, 0 }, Dau = { 28, -10, 0 }, TayPhai = { 98, 0, 0 }, TayTrai = { -40, 0, -20 }, ChanTrai = { 44, 0, 0 }, ChanPhai = { -50, 0, 0 }, VuKhi = { -148, 0, 0 } },
		{ u = 1.45, cao = -0.7, Than = { -38, 18, 0 }, Dau = { 26, -10, 0 }, TayPhai = { 98, 0, 0 }, TayTrai = { -36, 0, -20 }, ChanTrai = { 40, 0, 0 }, ChanPhai = { -48, 0, 0 }, VuKhi = { -150, 0, 0 } },
		veKiem(),
	},
	Do = { { u = 0, cao = -0.3, Than = { 2, -26, 0 }, Dau = { 0, 22, 0 }, TayPhai = { 84, 0, -28 }, TayTrai = { 88, 0, 20 }, ChanPhai = { -18, 0, 0 }, ChanTrai = { 16, 0, 0 }, VuKhi = { -84, 0, 46 } } }, -- kiếm dựng chéo che trước ngực
	Khung = { { u = 0, Than = { 20, 12, 0 }, Dau = { 14, 0, 0 }, TayPhai = { -6, 0, 28 }, TayTrai = { -10, 0, -28 }, ChanPhai = { -14, 0, 0 }, VuKhi = { -110, 0, 0 } } },
	Choang = { { u = 0, cao = -1.5, Than = { -34, 0, 8 }, Dau = { -28, 0, 12 }, TayPhai = { 40, 0, 6 }, TayTrai = { 20, 0, -6 }, ChanTrai = { 66, 0, 0 }, ChanPhai = { -34, 0, 0 }, VuKhi = { -94, 0, 0 } } },
	Chet = { { u = 0, cao = -2.4, Than = { -78, 0, 10 }, Dau = { -20, 0, 0 }, TayPhai = { 166, 0, 24 }, TayTrai = { 160, 0, -30 }, ChanTrai = { -78, 0, 0 }, ChanPhai = { -84, 0, 0 }, VuKhi = { -178, 0, 0 } } },
}

-- Đèn: chống gậy treo đèn, gậy thẳng đứng cạnh người
local CHONG = { u = 0, Than = { -8, 0, 0 }, Dau = { -6, 0, 0 }, TayPhai = { 52, 0, 12 }, TayTrai = { 14, 0, -10 }, VuKhi = { -44, 0, 0 } }
local veDen = rest(CHONG)
P.DEN = {
	Dung = { CHONG },
	DenRoi = { -- giơ cao đèn, tay trái xòe lên trời rồi giật xuống
		CHONG,
		{ u = 0.75, cao = 0.4, Than = { 14, 0, 0 }, Dau = { 22, 0, 0 }, TayPhai = { 166, 0, 14 }, TayTrai = { 156, 0, -26 }, VuKhi = { -180, 0, 0 } },
		{ u = 1, cao = -0.3, Than = { -18, 0, 0 }, Dau = { -4, 0, 0 }, TayPhai = { 100, 0, 6 }, TayTrai = { 60, 0, -20 }, ChanTrai = { 18, 0, 0 }, ChanPhai = { -14, 0, 0 }, VuKhi = { -118, 0, 0 } },
		{ u = 1.5, cao = -0.3, Than = { -20, 0, 0 }, TayPhai = { 96, 0, 6 }, TayTrai = { 46, 0, -20 }, ChanTrai = { 18, 0, 0 }, ChanPhai = { -14, 0, 0 }, VuKhi = { -114, 0, 0 } },
		veDen(),
	},
	DenCau = { -- kéo đèn về sau vai rồi hất tới
		CHONG,
		{ u = 0.8, cao = -0.3, Than = { 12, -46, 0 }, Dau = { 0, 38, 0 }, TayPhai = { 40, 0, 50 }, TayTrai = { 88, 0, 0 }, ChanTrai = { 18, 0, 0 }, ChanPhai = { -22, 0, 0 }, VuKhi = { -10, 0, 0 } },
		{ u = 1, cao = -0.3, Than = { -18, 22, 0 }, Dau = { 0, -16, 0 }, TayPhai = { 96, 0, 4 }, TayTrai = { 0, 0, -30 }, ChanTrai = { 26, 0, 0 }, ChanPhai = { -22, 0, 0 }, VuKhi = { -150, 0, 0 } },
		{ u = 1.4, cao = -0.3, Than = { -20, 26, 0 }, Dau = { 0, -18, 0 }, TayPhai = { 92, 0, 2 }, TayTrai = { -6, 0, -30 }, ChanTrai = { 26, 0, 0 }, ChanPhai = { -22, 0, 0 }, VuKhi = { -148, 0, 0 } },
		veDen(),
	},
	DenQuat = { -- quét gậy ngang tầm hông đuổi người áp sát
		CHONG,
		{ u = 0.75, cao = -0.4, Than = { -4, -70, 0 }, Dau = { 0, 54, 0 }, TayPhai = { 66, 0, 44 }, TayTrai = { 60, 0, 10 }, ChanPhai = { -16, 0, 0 }, VuKhi = { -150, 0, 0 } },
		{ u = 1, cao = -0.3, Than = { -10, 10, 0 }, TayPhai = { 78, 0, 14 }, TayTrai = { 10, 0, -30 }, ChanTrai = { 22, 0, 0 }, ChanPhai = { -16, 0, 0 }, VuKhi = { -162, 0, 0 } },
		{ u = 1.4, cao = -0.3, Than = { -8, 74, 0 }, Dau = { 0, -46, 0 }, TayPhai = { 74, 0, -16 }, TayTrai = { 0, 0, -34 }, ChanTrai = { 22, 0, 0 }, ChanPhai = { -16, 0, 0 }, VuKhi = { -160, 0, 0 } },
		veDen(),
	},
	Khung = { { u = 0, Than = { 20, -12, 0 }, Dau = { 16, 0, 0 }, TayPhai = { 50, 0, 24 }, TayTrai = { -10, 0, -30 }, ChanTrai = { -14, 0, 0 }, VuKhi = { -40, 0, 0 } } },
	Choang = { { u = 0, cao = -1.6, Than = { -30, 0, -8 }, Dau = { -28, 0, -12 }, TayPhai = { 84, 0, 6 }, TayTrai = { 20, 0, -6 }, ChanTrai = { 66, 0, 0 }, ChanPhai = { -34, 0, 0 }, VuKhi = { -54, 0, 0 } } },
	Chet = { { u = 0, cao = -2.5, Than = { -78, 0, -10 }, Dau = { -20, 0, 0 }, TayPhai = { 166, 0, 24 }, TayTrai = { 160, 0, -30 }, ChanTrai = { -78, 0, 0 }, ChanPhai = { -84, 0, 0 }, VuKhi = { -178, 0, 0 } } },
}

-- Kẻ săn: khom thấp, giáo chúc mũi về trước. Đòn vòng và đòn lao mượn dáng của kẻ cầm kiếm
local RINH = { u = 0, cao = -0.7, Than = { -26, -16, 0 }, Dau = { 20, 14, 0 }, TayPhai = { 34, 0, 14 }, TayTrai = { 56, 0, 6 }, ChanTrai = { 28, 0, 0 }, ChanPhai = { -24, 0, 0 }, VuKhi = { -106, 0, 0 } }
local veSan = rest(RINH)
P.SAN = {
	Dung = { RINH },
	SanChem = {
		RINH,
		{ u = 0.75, cao = -0.2, Than = { 8, -62, 0 }, Dau = { 0, 48, 0 }, TayPhai = { 128, 0, 44 }, TayTrai = { 66, 0, 4 }, ChanPhai = { -22, 0, 0 }, ChanTrai = { 16, 0, 0 }, VuKhi = { -128, 0, 0 } },
		{ u = 1, cao = -0.6, Than = { -24, 14, 0 }, Dau = { 14, 0, 0 }, TayPhai = { 84, 0, 4 }, TayTrai = { 4, 0, -34 }, ChanTrai = { 36, 0, 0 }, ChanPhai = { -30, 0, 0 }, VuKhi = { -158, 0, 0 } },
		{ u = 1.4, cao = -0.6, Than = { -22, 56, 0 }, Dau = { 10, -36, 0 }, TayPhai = { 70, 0, -28 }, TayTrai = { 0, 0, -34 }, ChanTrai = { 36, 0, 0 }, ChanPhai = { -30, 0, 0 }, VuKhi = { -156, 0, 0 } },
		veSan(),
	},
	SanVong = P.KIEM.KiemXoay,
	SanLao = P.KIEM.KiemLao,
	Khung = P.KIEM.Khung, Choang = P.KIEM.Choang, Chet = P.KIEM.Chet,
}

-- ===== quái bước 9: phần lớn mượn dáng của các con trên, ghép lại theo kiểu đánh. Muốn vẽ dáng riêng cho đòn nào thì thay đúng dòng đó =====
local function borrow(from, more)
	local t = {}
	for _, name in { "Dung", "Khung", "Choang", "Chet", "Do" } do
		t[name] = from[name]
	end
	for name, track in more do
		t[name] = track
	end
	return t
end
P.GIAP = borrow(P.NGUOI, { SatChem = P.NGUOI.ChemDon, SatHat = P.NGUOI.ChemDoi, SatTra = P.NGUOI.ChemHai, Do = P.KIEM.Do })
-- Lính Khiên Tháp: khiên gắn ở tay trái, chỉ đứng thẳng khi tay trái quanh 46 độ. Đâm qua mép khiên; húc bằng cả khiên
local KHIEN = { u = 0, TayPhai = { 30, 0, 10 }, TayTrai = { 46, 0, -4 }, VuKhi = { -84, 0, 0 } }
local function khien(u: number) -- về sau khiên
	local k = table.clone(KHIEN)
	k.u = u
	return k
end
local DAM_KHIEN = {
	KHIEN,
	{ u = 0.6, cao = -0.15, Than = { -4, -22, 0 }, Dau = { 2, 18, 0 }, TayPhai = { 6, 0, 14 }, TayTrai = { 50, 0, -10 }, VuKhi = { -94, 0, 0 }, ChanTrai = { 14, 0, 0 }, ChanPhai = { -16, 0, 0 } },
	{ u = 0.85, cao = -0.2, Than = { -4, -28, 0 }, Dau = { 2, 22, 0 }, TayPhai = { 0, 0, 16 }, TayTrai = { 50, 0, -12 }, VuKhi = { -90, 0, 0 }, ChanTrai = { 16, 0, 0 }, ChanPhai = { -18, 0, 0 } },
	{ u = 1, cao = -0.35, Than = { -10, 16, 0 }, Dau = { 6, -12, 0 }, TayPhai = { 84, 0, -2 }, TayTrai = { 56, 0, -14 }, VuKhi = { -172, 0, 0 }, ChanTrai = { 28, 0, 0 }, ChanPhai = { -24, 0, 0 } },
	{ u = 1.4, cao = -0.35, Than = { -10, 18, 0 }, Dau = { 6, -12, 0 }, TayPhai = { 80, 0, -4 }, TayTrai = { 56, 0, -14 }, VuKhi = { -168, 0, 0 }, ChanTrai = { 28, 0, 0 }, ChanPhai = { -24, 0, 0 } },
	khien(2),
}
P.KHIEN = borrow(P.NGUOI, {
	Dung = { KHIEN }, Do = { KHIEN }, SatChem = DAM_KHIEN, SatTra = DAM_KHIEN,
	SatHat = {
		KHIEN,
		{ u = 0.7, cao = -0.2, Than = { 6, 16, 0 }, Dau = { 0, -10, 0 }, TayPhai = { 10, 0, 14 }, TayTrai = { 34, 0, 0 }, VuKhi = { -72, 0, 0 }, ChanTrai = { -10, 0, 0 }, ChanPhai = { 12, 0, 0 } },
		{ u = 1, cao = -0.4, Than = { -18, -14, 0 }, Dau = { 12, 10, 0 }, TayPhai = { -6, 0, 16 }, TayTrai = { 64, 0, 2 }, VuKhi = { -60, 0, 0 }, ChanTrai = { 34, 0, 0 }, ChanPhai = { -30, 0, 0 } },
		khien(2),
	},
})
-- Kẻ Thổi Kèn: kèn dài cầm một tay, lúc thổi hai tay nâng lên miệng, loe hướng ra trước. Đưa lên nhanh rồi giữ suốt lúc báo trước
local KEN = { u = 0, Than = { -4, 0, 0 }, TayPhai = { 34, 0, 6 }, TayTrai = { 16, 0, -8 }, VuKhi = { -40, 0, -6 } }
local function thoi(u: number, nga: number)
	return { u = u, cao = -0.1, Than = { nga, 0, 0 }, Dau = { 6, 0, 0 }, TayPhai = { 104, 0, -22 }, TayTrai = { 104, 0, 24 }, VuKhi = { -194, 0, 22 }, ChanTrai = { 16, 0, 0 }, ChanPhai = { -16, 0, 0 } }
end
local kenVe = table.clone(KEN)
kenVe.u = 2
P.KEN = borrow(P.NGUOI, { Dung = { KEN }, KenGo = P.NGUOI.ChemDon, ThoiKen = { KEN, thoi(0.3, 4), thoi(0.85, 12), thoi(1, 2), thoi(1.5, 4), kenVe } })
P.VAC = borrow(P.BUA, { VacNem = P.DEN.DenCau, VacDap = P.BUA.BuaBo })
P.LE = borrow(P.SAN, { LeDam = P.KIEM.KiemLao, LeQuet = P.SAN.SanChem })
P.TRO = borrow(P.DEN, { TroChum = P.DEN.DenCau, TroMua = P.DEN.DenRoi, TroDay = P.KIEM.KiemXoay })
P.GIAO = borrow(P.KIEM, { GiaoPhong = P.KIEM.KiemLao, GiaoQuet = P.SAN.SanChem, GiaoDam = P.KIEM.KiemDam, GiaoDam2 = P.KIEM.KiemLao })
P.TE = borrow(P.BUA, { TeChat = P.SAN.SanChem, TeChat2 = P.NGUOI.ChemHai, TeBo = P.BUA.BuaBo, TeHuc = P.BUA.BuaHuc })
P.XICH = borrow(P.DEN, { XichQuat = P.BUA.BuaQuet, XichVong = P.KIEM.KiemXoay, XichSong = P.BUA.BuaDat, XichPhong = P.DEN.DenCau })
P.VUA = borrow(P.KIEM, { VuaChem = P.KIEM.KiemChem, VuaChem2 = P.KIEM.KiemTra, VuaDam = P.KIEM.KiemDam, VuaNen = P.BUA.BuaDat, VuaLao = P.KIEM.KiemLao, VuaXoay = P.KIEM.KiemXoay })
P.TUTE = borrow(P.DEN, { LeChum = P.DEN.DenCau, LeMua = P.DEN.DenRoi, LeSong = P.BUA.BuaDat, LeGay = P.DEN.DenQuat })

-- Khổng lồ đá: không cầm gì, hai tay thõng quá gối, làm gì cũng cả thân
local THONG = { u = 0, cao = -0.2, Than = { -12, 0, 0 }, Dau = { 8, 0, 0 }, TayPhai = { 16, 0, 12 }, TayTrai = { 16, 0, -12 } }
local veDa = rest(THONG)
P.DA = {
	Dung = { THONG },
	DaNen = { -- hai tay chắp giơ cao, nện xuống đất
		THONG,
		{ u = 0.5, cao = 0.2, Than = { 14, 0, 0 }, Dau = { -8, 0, 0 }, TayPhai = { 150, 0, -6 }, TayTrai = { 150, 0, 6 } },
		{ u = 0.88, cao = 0.5, Than = { 26, 0, 0 }, Dau = { -16, 0, 0 }, TayPhai = { 178, 0, -8 }, TayTrai = { 178, 0, 8 }, ChanTrai = { 12, 0, 0 } },
		{ u = 1, cao = -1.4, Than = { -52, 0, 0 }, Dau = { 24, 0, 0 }, TayPhai = { 78, 0, -6 }, TayTrai = { 78, 0, 6 }, ChanTrai = { 34, 0, 0 }, ChanPhai = { 26, 0, 0 } },
		{ u = 1.6, cao = -1.4, Than = { -54, 0, 0 }, Dau = { 28, 0, 0 }, TayPhai = { 76, 0, -6 }, TayTrai = { 76, 0, 6 }, ChanTrai = { 34, 0, 0 }, ChanPhai = { 26, 0, 0 } },
		veDa(),
	},
	DaQuet = { -- vặn cả thân, tay phải kéo lê rồi quét ngang
		THONG,
		{ u = 0.8, cao = -0.6, Than = { -8, -74, 0 }, Dau = { 0, 50, 0 }, TayPhai = { 40, 0, 74 }, TayTrai = { 50, 0, 10 }, ChanPhai = { -18, 0, 0 } },
		{ u = 1, cao = -0.6, Than = { -14, 10, 0 }, TayPhai = { 84, 0, 26 }, TayTrai = { 10, 0, -30 }, ChanTrai = { 24, 0, 0 } },
		{ u = 1.4, cao = -0.5, Than = { -10, 76, 0 }, Dau = { 0, -46, 0 }, TayPhai = { 80, 0, -18 }, TayTrai = { 0, 0, -40 }, ChanTrai = { 24, 0, 0 } },
		veDa(),
	},
	DaDam = { -- rút nắm đấm qua vai rồi giã thẳng xuống trước mặt
		THONG,
		{ u = 0.85, cao = 0.2, Than = { 18, -34, 0 }, Dau = { -4, 26, 0 }, TayPhai = { 172, 0, 20 }, TayTrai = { 62, 0, -6 }, ChanPhai = { -22, 0, 0 } },
		{ u = 1, cao = -1.1, Than = { -44, 18, 0 }, Dau = { 20, -10, 0 }, TayPhai = { 82, 0, 0 }, TayTrai = { 6, 0, -30 }, ChanTrai = { 40, 0, 0 }, ChanPhai = { -26, 0, 0 } },
		{ u = 1.5, cao = -1.1, Than = { -46, 20, 0 }, Dau = { 24, -12, 0 }, TayPhai = { 80, 0, 0 }, TayTrai = { 4, 0, -30 }, ChanTrai = { 40, 0, 0 }, ChanPhai = { -26, 0, 0 } },
		veDa(),
	},
	DaNem = { -- moi đất lên rồi hất qua đầu
		THONG,
		{ u = 0.45, cao = -1.3, Than = { -50, 0, 0 }, Dau = { 22, 0, 0 }, TayPhai = { 66, 0, 4 }, TayTrai = { 66, 0, -4 }, ChanTrai = { 30, 0, 0 } },
		{ u = 0.88, cao = 0.4, Than = { 24, 0, 0 }, Dau = { 6, 0, 0 }, TayPhai = { 176, 0, 14 }, TayTrai = { 176, 0, -14 }, ChanPhai = { -16, 0, 0 } },
		{ u = 1, cao = -0.4, Than = { -20, 0, 0 }, TayPhai = { 116, 0, 4 }, TayTrai = { 116, 0, -4 }, ChanTrai = { 24, 0, 0 } },
		{ u = 1.4, cao = -0.4, Than = { -26, 0, 0 }, TayPhai = { 70, 0, 0 }, TayTrai = { 70, 0, 0 }, ChanTrai = { 24, 0, 0 } },
		veDa(),
	},
	Khung = { { u = 0, Than = { 14, 12, 0 }, Dau = { 12, 0, 0 }, TayPhai = { -6, 0, 26 }, TayTrai = { -6, 0, -26 }, ChanPhai = { -12, 0, 0 } } },
	Choang = { { u = 0, cao = -2, Than = { -40, 0, 6 }, Dau = { -22, 0, 10 }, TayPhai = { 52, 0, 4 }, TayTrai = { 52, 0, -4 }, ChanTrai = { 60, 0, 0 }, ChanPhai = { -40, 0, 0 } } },
	Chet = { { u = 0, cao = -3.6, Than = { -80, 0, 8 }, Dau = { -16, 0, 0 }, TayPhai = { 160, 0, 26 }, TayTrai = { 160, 0, -26 }, ChanTrai = { -76, 0, 0 }, ChanPhai = { -80, 0, 0 } } },
}

-- Sói đầu đàn: vồ như chó trại, thêm cú xoay quật cả thân và tiếng gầm
P.SOI = borrow(P.CHO, {
	SoiVo = P.CHO.Can, SoiVo2 = P.CHO.Can, SoiVo3 = P.CHO.Can,
	SoiVay = { -- thu mình xoắn lại rồi quật một vòng
		BON,
		{ u = 0.8, cao = -0.9, Than = { -4, -70, 10 }, Dau = { 6, -40, 0 }, ChanTT = { 34, 0, 0 }, ChanTP = { 20, 0, 0 }, ChanST = { 40, 0, 0 }, ChanSP = { 30, 0, 0 }, Duoi = { -20, 60, 0 } },
		{ u = 1, cao = -0.2, Than = { 0, 60, -8 }, Dau = { 0, 40, 0 }, ChanTT = { -20, 0, 0 }, ChanTP = { 34, 0, 0 }, ChanST = { 30, 0, 0 }, ChanSP = { -26, 0, 0 }, Duoi = { 0, -70, 0 } },
		{ u = 1.35, cao = -0.2, Than = { 0, 170, 0 }, Dau = { 0, 30, 0 }, ChanTT = { 20, 0, 0 }, ChanTP = { -20, 0, 0 }, Duoi = { 0, -40, 0 } },
		{ u = 2, Dau = { -4, 0, 0 }, Duoi = { 0, 0, 0 } },
	},
	SoiGam = { -- cúi rạp lấy hơi, ngửa cổ gầm
		BON,
		{ u = 0.75, cao = -0.7, Than = { -12, 0, 0 }, Dau = { -34, 0, 0 }, ChanTT = { 30, 0, 0 }, ChanTP = { 30, 0, 0 }, ChanST = { 14, 0, 0 }, ChanSP = { 14, 0, 0 }, Duoi = { -40, 0, 0 } },
		{ u = 1, cao = 0.3, Than = { 16, 0, 0 }, Dau = { 46, 0, 0 }, ChanTT = { 14, 0, 0 }, ChanTP = { -6, 0, 0 }, Duoi = { 30, 0, 0 } },
		{ u = 1.6, cao = 0.3, Than = { 14, 0, 0 }, Dau = { 42, 8, 0 }, ChanTT = { 14, 0, 0 }, ChanTP = { -6, 0, 0 }, Duoi = { 26, 0, 0 } },
		{ u = 2, Dau = { -4, 0, 0 }, Duoi = { 0, 0, 0 } },
	},
})
P.BODEO = borrow(P.CHO, {})

-- ===== bốn quái Rừng Tro Tàn: góc gốc của bên vẽ ở docs/map2-quai-boss.md =====
-- Gốc Cây Rình: đầu là khúc gỗ bản lề sau gáy, ngửa ra là há miệng. Rinh: chân chìm xuống đất, giả làm gốc cây
local GOC = { u = 0, Than = { -8, 0, 0 }, Dau = { 8, 0, 0 }, TayTrai = { 16, 0, -8 }, TayPhai = { 24, 0, 8 } }
local veGoc = rest(GOC)
P.GOC = borrow(P.NGUOI, {
	Dung = { GOC },
	Rinh = { { u = 0, cao = -1.75, TayTrai = { -4, 0, -8 }, TayPhai = { -4, 0, 8 } } },
	GocVo = { -- ngửa đầu há miệng rồi mới lao
		GOC,
		{ u = 0.45, cao = -0.7, Than = { 14, 0, 0 }, Dau = { 64, 0, 0 }, TayTrai = { -30, 0, -40 }, TayPhai = { -30, 0, 40 }, ChanTrai = { 20, 0, 0 }, ChanPhai = { 16, 0, 0 } },
		{ u = 0.9, cao = -0.9, Than = { 16, 0, 0 }, Dau = { 70, 0, 0 }, TayTrai = { -40, 0, -46 }, TayPhai = { -40, 0, 46 }, ChanTrai = { 26, 0, 0 }, ChanPhai = { 20, 0, 0 } },
		{ u = 1, cao = -0.2, Than = { -24, 0, 0 }, Dau = { 46, 0, 0 }, TayTrai = { 118, 0, -34 }, TayPhai = { 132, 0, 30 }, ChanTrai = { 34, 0, -8 }, ChanPhai = { -26, 0, 8 } },
		{ u = 1.35, cao = -0.4, Than = { -34, 0, 0 }, Dau = { -6, 0, 0 }, TayTrai = { 80, 0, 20 }, TayPhai = { 84, 0, -20 }, ChanTrai = { 30, 0, 0 }, ChanPhai = { -26, 0, 0 } },
		veGoc(),
	},
	GocQuet = { -- tay rễ quét vòng trước mặt
		GOC,
		{ u = 0.8, cao = -0.2, Than = { 0, -62, 0 }, Dau = { 14, 44, 0 }, TayPhai = { 84, 0, 56 }, TayTrai = { 60, 0, 0 }, ChanPhai = { -14, 0, 0 } },
		{ u = 1, cao = -0.3, Than = { -10, 14, 0 }, TayPhai = { 88, 0, 10 }, TayTrai = { 30, 0, -40 }, ChanTrai = { 24, 0, 0 }, ChanPhai = { -18, 0, 0 } },
		{ u = 1.4, cao = -0.3, Than = { -8, 66, 0 }, Dau = { 10, -40, 0 }, TayPhai = { 80, 0, -30 }, TayTrai = { 10, 0, -50 }, ChanTrai = { 24, 0, 0 }, ChanPhai = { -18, 0, 0 } },
		veGoc(),
	},
})
-- Nai Sọ: cúi đầu cào đất rồi húc thẳng
local NAI = { u = 0 }
local veNai = rest(NAI)
P.NAI = borrow(P.CHO, {
	Dung = { NAI },
	NaiHuc = {
		NAI,
		{ u = 0.3, cao = -0.25, Than = { -6, 0, 0 }, Dau = { -52, 0, 0 }, ChanTT = { 20, 0, 0 }, ChanTP = { -14, 0, 0 }, ChanST = { -16, 0, 0 }, ChanSP = { 12, 0, 0 } },
		{ u = 0.5, cao = -0.25, Than = { -6, 0, 0 }, Dau = { -46, 0, 0 }, ChanTT = { 58, 0, 0 }, ChanTP = { -14, 0, 0 }, ChanST = { -16, 0, 0 }, ChanSP = { 12, 0, 0 } },
		{ u = 0.7, cao = -0.3, Than = { -6, 0, 0 }, Dau = { -54, 0, 0 }, ChanTT = { -24, 0, 0 }, ChanTP = { -14, 0, 0 }, ChanST = { -16, 0, 0 }, ChanSP = { 12, 0, 0 } },
		{ u = 0.92, cao = -0.5, Than = { 4, 0, 0 }, Dau = { -48, 0, 0 }, ChanTT = { 26, 0, 0 }, ChanTP = { 20, 0, 0 }, ChanST = { 26, 0, 0 }, ChanSP = { 20, 0, 0 } },
		{ u = 1, cao = 0.5, Than = { -4, 0, 0 }, Dau = { -44, 0, 0 }, ChanTT = { 62, 0, 0 }, ChanTP = { 48, 0, 0 }, ChanST = { -52, 0, 0 }, ChanSP = { -60, 0, 0 }, Duoi = { 40, 0, 0 } },
		{ u = 1.2, cao = 0, Than = { -2, 0, 0 }, Dau = { -46, 0, 0 }, ChanTT = { -46, 0, 0 }, ChanTP = { -56, 0, 0 }, ChanST = { 48, 0, 0 }, ChanSP = { 40, 0, 0 }, Duoi = { 30, 0, 0 } },
		{ u = 1.4, cao = 0.4, Than = { -4, 0, 0 }, Dau = { -40, 0, 0 }, ChanTT = { 50, 0, 0 }, ChanTP = { 40, 0, 0 }, ChanST = { -40, 0, 0 }, ChanSP = { -48, 0, 0 }, Duoi = { 30, 0, 0 } },
		veNai(),
	},
	NaiHat = { -- cúi sừng rồi hất lên
		NAI,
		{ u = 0.75, cao = -0.4, Than = { -8, -14, 0 }, Dau = { -58, -20, 0 }, ChanTT = { 24, 0, 0 }, ChanTP = { 20, 0, 0 }, ChanST = { -10, 0, 0 }, ChanSP = { -14, 0, 0 } },
		{ u = 1, cao = 0.2, Than = { 8, 10, 0 }, Dau = { 20, 24, 0 }, ChanTT = { 34, 0, 0 }, ChanTP = { 10, 0, 0 }, ChanST = { 10, 0, 0 }, ChanSP = { 6, 0, 0 } },
		{ u = 1.4, Than = { 4, 6, 0 }, Dau = { 14, 20, 0 } },
		veNai(),
	},
	NaiDa = { -- đá hậu: ngoái đầu, chúi thân trước rồi tung hai chân sau
		NAI,
		{ u = 0.7, cao = -0.3, Than = { 6, 0, 0 }, Dau = { 4, 60, 0 }, ChanTT = { 16, 0, 0 }, ChanTP = { 10, 0, 0 }, ChanST = { 40, 0, 0 }, ChanSP = { 46, 0, 0 }, Duoi = { -20, 0, 0 } },
		{ u = 1, cao = 0.2, Than = { -18, 0, 0 }, Dau = { -10, 30, 0 }, ChanTT = { 20, 0, 0 }, ChanTP = { 14, 0, 0 }, ChanST = { -92, 0, 0 }, ChanSP = { -98, 0, 0 }, Duoi = { 50, 0, 0 } },
		{ u = 1.4, cao = 0, Than = { -6, 0, 0 }, Dau = { 0, 20, 0 }, ChanST = { -30, 0, 0 }, ChanSP = { -34, 0, 0 } },
		veNai(),
	},
})
-- Thợ Đốt Than: cào than cán dài, bụng là cửa lò
local DOT = { u = 0, TayPhai = { 26, 0, 6 }, VuKhi = { -26, 0, -6 }, TayTrai = { 10, 0, -6 } }
local veDot = rest(DOT)
P.DOT = borrow(P.NGUOI, {
	Dung = { DOT },
	ThanBo = { -- giơ cào qua đầu rồi bổ xuống kéo về
		DOT,
		{ u = 0.55, Than = { 12, -10, 0 }, Dau = { -6, 0, 0 }, TayPhai = { 158, 0, 6 }, TayTrai = { 126, 0, 20 }, ChanPhai = { -16, 0, 0 }, VuKhi = { -128, 0, 0 } },
		{ u = 0.88, cao = 0.1, Than = { 18, -12, 0 }, Dau = { -10, 0, 0 }, TayPhai = { 172, 0, 6 }, TayTrai = { 140, 0, 20 }, ChanPhai = { -20, 0, 0 }, ChanTrai = { 14, 0, 0 }, VuKhi = { -132, 0, 0 } },
		{ u = 1, cao = -0.4, Than = { -28, 14, 0 }, Dau = { 14, -10, 0 }, TayPhai = { 92, 0, -10 }, VuKhi = { -166, 0, 0 }, TayTrai = { 70, 0, 24 }, ChanTrai = { 28, 0, 0 }, ChanPhai = { -20, 0, 0 } },
		{ u = 1.5, cao = -0.3, Than = { -10, 14, 0 }, Dau = { 8, -10, 0 }, TayPhai = { 40, 0, -8 }, VuKhi = { -118, 0, 0 }, TayTrai = { 40, 0, 20 }, ChanTrai = { 20, 0, 0 }, ChanPhai = { -20, 0, 0 } },
		veDot(),
	},
	ThanHat = { -- khom lại lấy hơi rồi ưỡn bụng hất than từ cửa lò
		DOT,
		{ u = 0.75, cao = -0.6, Than = { -22, 0, 0 }, Dau = { -14, 0, 0 }, TayPhai = { 50, 0, -10 }, VuKhi = { -44, 0, 0 }, TayTrai = { 50, 0, 20 }, ChanTrai = { 24, 0, 0 }, ChanPhai = { -10, 0, 0 } },
		{ u = 1, cao = -0.1, Than = { 26, 0, 0 }, Dau = { 12, 0, 0 }, TayPhai = { -20, 0, 50 }, VuKhi = { 0, 0, -40 }, TayTrai = { -24, 0, -54 }, ChanTrai = { 20, 0, 0 }, ChanPhai = { -26, 0, 0 } },
		{ u = 1.5, cao = -0.1, Than = { 20, 0, 0 }, Dau = { 8, 0, 0 }, TayPhai = { -14, 0, 44 }, VuKhi = { 0, 0, -36 }, TayTrai = { -18, 0, -46 }, ChanTrai = { 18, 0, 0 }, ChanPhai = { -22, 0, 0 } },
		veDot(),
	},
})
-- Kẻ Gài Bẫy: câu liêm cán dài, gù thấp
local GAI = { u = 0, TayPhai = { 24, 0, 8 }, VuKhi = { -24, 0, -8 }, TayTrai = { 24, 0, -8 } }
local veGai = rest(GAI)
P.GAI = borrow(P.NGUOI, {
	Dung = { GAI },
	BayMoc = { -- phóng câu liêm thẳng tới rồi giật về
		GAI,
		{ u = 0.8, cao = -0.4, Than = { 4, -40, 0 }, Dau = { 0, 32, 0 }, TayPhai = { 30, 0, 20 }, VuKhi = { -106, 0, 0 }, TayTrai = { 60, 0, 6 }, ChanTrai = { 24, 0, 0 }, ChanPhai = { -26, 0, 0 } },
		{ u = 1, cao = -0.4, Than = { -24, 20, 0 }, Dau = { 16, -14, 0 }, TayPhai = { 92, 0, -6 }, VuKhi = { -170, 0, 0 }, TayTrai = { 20, 0, -30 }, ChanTrai = { 40, 0, 0 }, ChanPhai = { -30, 0, 0 } },
		{ u = 1.4, cao = -0.3, Than = { 2, -20, 0 }, Dau = { 6, 14, 0 }, TayPhai = { 40, 0, 6 }, VuKhi = { -130, 0, 0 }, TayTrai = { 40, 0, -10 }, ChanTrai = { 20, 0, 0 }, ChanPhai = { -20, 0, 0 } },
		veGai(),
	},
	BayQuet = {
		GAI,
		{ u = 0.75, cao = -0.3, Than = { -4, -64, 0 }, Dau = { 0, 48, 0 }, TayPhai = { 70, 0, 46 }, TayTrai = { 50, 0, 6 }, ChanPhai = { -16, 0, 0 }, VuKhi = { -150, 0, 0 } },
		{ u = 1, cao = -0.3, Than = { -12, 10, 0 }, TayPhai = { 80, 0, 12 }, TayTrai = { 10, 0, -30 }, ChanTrai = { 24, 0, 0 }, ChanPhai = { -18, 0, 0 }, VuKhi = { -162, 0, 0 } },
		{ u = 1.4, cao = -0.3, Than = { -10, 64, 0 }, Dau = { 0, -40, 0 }, TayPhai = { 74, 0, -20 }, TayTrai = { 0, 0, -30 }, ChanTrai = { 24, 0, 0 }, ChanPhai = { -18, 0, 0 }, VuKhi = { -160, 0, 0 } },
		veGai(),
	},
})

-- ===== ba boss nhỏ Rừng Tro Tàn =====
local LON = { u = 0 }
local veLon = rest(LON)
P.LON = borrow(P.CHO, {
	Dung = { LON },
	Gay = { { u = 0, Than = { -5, 0, 4 }, Dau = { -16, -16, -8 }, ChanTT = { 18, 0, 0 }, ChanTP = { -16, 0, 0 } } }, -- vừa gãy nanh
	LonHuc = {
		LON,
		{ u = 0.3, cao = -0.5, Than = { -7, 0, 0 }, Dau = { -14, 18, 0 }, ChanTT = { 16, 0, 0 }, ChanTP = { -22, 0, 0 }, ChanST = { -10, 0, 0 }, ChanSP = { 12, 0, 0 } },
		{ u = 0.55, cao = -0.5, Than = { -7, 0, 0 }, Dau = { -18, -14, 0 }, ChanTT = { 44, 0, 0 }, ChanTP = { -22, 0, 0 }, ChanST = { -10, 0, 0 }, ChanSP = { 12, 0, 0 } },
		{ u = 0.88, cao = -0.7, Than = { 6, 0, 0 }, Dau = { -20, 0, 0 }, ChanTT = { -20, 0, 0 }, ChanTP = { 20, 0, 0 }, ChanST = { 24, 0, 0 }, ChanSP = { 26, 0, 0 } },
		{ u = 1, cao = 0.2, Than = { 4, 0, 0 }, Dau = { 10, 0, -6 }, ChanTT = { 52, 0, 0 }, ChanTP = { 34, 0, 0 }, ChanST = { -46, 0, 0 }, ChanSP = { -34, 0, 0 }, Duoi = { 40, 0, 0 } },
		{ u = 1.18, cao = 0, Than = { 0, 0, 0 }, Dau = { 6, 0, 0 }, ChanTT = { -40, 0, 0 }, ChanTP = { -48, 0, 0 }, ChanST = { 40, 0, 0 }, ChanSP = { 46, 0, 0 }, Duoi = { 30, 0, 0 } },
		{ u = 1.36, cao = 0.2, Than = { 4, 0, 0 }, Dau = { 14, 0, -8 }, ChanTT = { 46, 0, 0 }, ChanTP = { 34, 0, 0 }, ChanST = { -40, 0, 0 }, ChanSP = { -34, 0, 0 }, Duoi = { 40, 0, 0 } },
		veLon(),
	},
	LonHat = { -- quay đầu sang phải lấy đà rồi hất nanh trái lên
		LON,
		{ u = 0.75, cao = -0.6, Than = { -8, -12, 0 }, Dau = { -22, -46, 0 }, ChanTT = { 20, 0, 0 }, ChanTP = { 12, 0, 0 }, ChanST = { -8, 0, 0 }, ChanSP = { -10, 0, 0 } },
		{ u = 1, cao = 0.2, Than = { 6, 16, 0 }, Dau = { 26, 48, -14 }, ChanTT = { 30, 0, 0 }, ChanTP = { 8, 0, 0 }, ChanST = { 10, 0, 0 }, ChanSP = { 6, 0, 0 } },
		{ u = 1.4, Than = { 4, 14, 0 }, Dau = { 18, 40, -8 } },
		veLon(),
	},
	LonRung = { -- rùn xuống rồi rùng cả mình
		LON,
		{ u = 0.7, cao = -1, Than = { 0, 0, 0 }, Dau = { -14, 0, 0 }, ChanTT = { 30, 0, 0 }, ChanTP = { 30, 0, 0 }, ChanST = { -26, 0, 0 }, ChanSP = { -26, 0, 0 } },
		{ u = 0.85, cao = -0.9, Than = { 0, 0, 12 }, Dau = { -10, 14, 0 }, ChanTT = { 30, 0, 0 }, ChanTP = { 30, 0, 0 }, ChanST = { -26, 0, 0 }, ChanSP = { -26, 0, 0 } },
		{ u = 1, cao = 0.3, Than = { 0, 0, -14 }, Dau = { 14, -18, 0 }, Duoi = { 30, 30, 0 } },
		{ u = 1.2, cao = 0, Than = { 0, 0, 12 }, Dau = { 8, 16, 0 }, Duoi = { 20, -30, 0 } },
		{ u = 1.4, cao = 0, Than = { 0, 0, -6 }, Dau = { 0, -8, 0 } },
		veLon(),
	},
})
-- Thợ Săn Cụt Sừng: cung dựng đứng trong tay phải, tay x = 90 thì VuKhi x = -90 cho cung vẫn đứng
local CUNG = { u = 0, TayPhai = { 14, 0, 8 }, VuKhi = { -14, 0, -8 }, TayTrai = { 6, 0, -6 } }
local veCung = rest(CUNG)
local function giuong()
	return {
		CUNG,
		{ u = 0.35, Than = { 0, -30, 0 }, Dau = { 2, 28, 0 }, TayPhai = { 88, 30, 0 }, VuKhi = { -88, 0, 0 }, TayTrai = { 90, 0, 60 }, ChanTrai = { -14, 0, -6 }, ChanPhai = { 18, 0, 6 } },
		{ u = 0.9, cao = -0.2, Than = { -4, -34, 0 }, Dau = { 4, 30, 0 }, TayPhai = { 90, 30, 0 }, VuKhi = { -90, 0, 0 }, TayTrai = { 84, 0, 20 }, ChanTrai = { -20, 0, -6 }, ChanPhai = { 24, 0, 6 } },
		{ u = 1, cao = -0.2, Than = { -4, -34, 0 }, Dau = { 4, 30, 0 }, TayPhai = { 92, 30, 0 }, VuKhi = { -92, 0, 0 }, TayTrai = { 70, 0, -30 }, ChanTrai = { -20, 0, -6 }, ChanPhai = { 24, 0, 6 } },
		{ u = 1.5, Than = { 0, -26, 0 }, Dau = { 2, 24, 0 }, TayPhai = { 70, 24, 0 }, VuKhi = { -70, 0, 0 }, TayTrai = { 30, 0, -20 }, ChanTrai = { -12, 0, 0 }, ChanPhai = { 14, 0, 0 } },
		veCung(),
	}
end
P.CUNG = borrow(P.NGUOI, {
	Gay = { { u = 0, Than = { -14, 8, 0 }, Dau = { -12, 14, 10 }, TayPhai = { 20, 0, 10 }, VuKhi = { -8, 0, -10 }, TayTrai = { 118, 0, 36 }, ChanTrai = { 22, 0, 0 }, ChanPhai = { -18, 0, 0 } } }, -- vừa gãy gạc, tay ôm đầu
	Dung = { CUNG }, CungManh = giuong(), CungBa = giuong(),
	CungQuet = {
		CUNG,
		{ u = 0.75, cao = -0.3, Than = { 0, -66, 0 }, Dau = { 0, 50, 0 }, TayPhai = { 70, 0, 46 }, VuKhi = { -70, 0, 0 }, TayTrai = { 40, 0, 0 }, ChanPhai = { -16, 0, 0 } },
		{ u = 1, cao = -0.3, Than = { -10, 12, 0 }, TayPhai = { 84, 0, 10 }, VuKhi = { -84, 0, 0 }, TayTrai = { 10, 0, -30 }, ChanTrai = { 24, 0, 0 }, ChanPhai = { -18, 0, 0 } },
		{ u = 1.4, cao = -0.3, Than = { -8, 66, 0 }, Dau = { 0, -42, 0 }, TayPhai = { 78, 0, -24 }, VuKhi = { -78, 0, 0 }, TayTrai = { 0, 0, -30 }, ChanTrai = { 24, 0, 0 }, ChanPhai = { -18, 0, 0 } },
		veCung(),
	},
})
-- Người Gánh Than: hai sọt đung đưa theo đòn
local GANH = { u = 0, Than = { -6, 0, 0 }, Dau = { 6, 0, 0 }, TayPhai = { 24, 0, 6 }, VuKhi = { -18, 0, -6 }, TayTrai = { 14, 0, -8 } }
local veGanh = rest(GANH)
P.GANH = borrow(P.NGUOI, {
	Dung = { GANH },
	GanhBo = {
		GANH,
		{ u = 0.5, cao = 0.1, Than = { 12, -10, 0 }, Dau = { -4, 0, 0 }, TayPhai = { 156, 0, 6 }, VuKhi = { -128, 0, 0 }, TayTrai = { 130, 0, 18 }, ChanPhai = { -16, 0, 0 }, SotTrai = { -14, 0, 0 }, SotPhai = { -14, 0, 0 } },
		{ u = 0.88, cao = 0.2, Than = { 18, -12, 0 }, Dau = { -8, 0, 0 }, TayPhai = { 174, 0, 6 }, VuKhi = { -134, 0, 0 }, TayTrai = { 146, 0, 18 }, ChanPhai = { -20, 0, 0 }, ChanTrai = { 14, 0, 0 }, SotTrai = { -20, 0, 0 }, SotPhai = { -20, 0, 0 } },
		{ u = 1, cao = -0.6, Than = { -30, 16, 0 }, Dau = { 18, -12, 0 }, TayPhai = { 98, 0, -10 }, VuKhi = { -170, 0, 0 }, TayTrai = { 82, 0, 28 }, ChanTrai = { 30, 0, 0 }, ChanPhai = { -18, 0, 0 }, SotTrai = { 40, 0, -10 }, SotPhai = { 44, 0, 8 } },
		{ u = 1.5, cao = -0.6, Than = { -32, 16, 0 }, Dau = { 20, -12, 0 }, TayPhai = { 92, 0, -10 }, VuKhi = { -166, 0, 0 }, TayTrai = { 70, 0, 24 }, ChanTrai = { 30, 0, 0 }, ChanPhai = { -18, 0, 0 }, SotTrai = { 20, 0, 0 }, SotPhai = { 20, 0, 0 } },
		veGanh(),
	},
	GanhXuc = { -- thọc xẻng vào sọt sau lưng rồi hất ngang trước mặt
		GANH,
		{ u = 0.7, cao = -0.2, Than = { 6, -60, 0 }, Dau = { 0, 40, 0 }, TayPhai = { 30, 0, 60 }, VuKhi = { -60, 0, 0 }, TayTrai = { 60, 0, 10 }, ChanPhai = { -16, 0, 0 }, SotPhai = { 20, 0, 0 } },
		{ u = 1, cao = -0.3, Than = { -16, 20, 0 }, Dau = { 10, -10, 0 }, TayPhai = { 96, 0, 0 }, VuKhi = { -160, 0, 0 }, TayTrai = { 40, 0, -20 }, ChanTrai = { 26, 0, 0 }, ChanPhai = { -18, 0, 0 }, SotTrai = { -20, 0, 0 }, SotPhai = { -20, 0, 0 } },
		{ u = 1.4, cao = -0.3, Than = { -12, 60, 0 }, Dau = { 6, -36, 0 }, TayPhai = { 90, 0, -26 }, VuKhi = { -156, 0, 0 }, TayTrai = { 10, 0, -30 }, ChanTrai = { 26, 0, 0 }, ChanPhai = { -18, 0, 0 } },
		veGanh(),
	},
	GanhQuat = { -- vặn người rồi xoay một vòng, hai sọt văng ngang ra
		GANH,
		{ u = 0.8, cao = -0.7, Than = { -6, -76, 0 }, Dau = { 6, 50, 0 }, TayPhai = { 40, 0, 30 }, VuKhi = { -40, 0, 0 }, TayTrai = { 40, 0, -30 }, ChanTrai = { 18, 0, 0 }, ChanPhai = { -18, 0, 0 }, SotTrai = { 10, 0, 0 }, SotPhai = { 10, 0, 0 } },
		{ u = 1, cao = -0.2, Than = { -4, 90, 0 }, Dau = { 4, -20, 0 }, TayPhai = { 60, 0, 60 }, VuKhi = { -60, 0, 0 }, TayTrai = { 60, 0, -60 }, SotTrai = { 0, 0, -70 }, SotPhai = { 0, 0, 70 } },
		{ u = 1.3, cao = -0.2, Than = { -4, 165, 0 }, TayPhai = { 50, 0, 50 }, VuKhi = { -50, 0, 0 }, TayTrai = { 50, 0, -50 }, SotTrai = { 0, 0, -56 }, SotPhai = { 0, 0, 56 } },
		{ u = 2, Than = { -6, 0, 0 }, Dau = { 6, 0, 0 }, TayPhai = { 24, 0, 6 }, VuKhi = { -18, 0, -6 }, TayTrai = { 14, 0, -8 } },
	},
})

-- Thợ Rừng Ném Rìu
local RIU = { u = 0, TayPhai = { 20, 0, 6 }, VuKhi = { -80, 0, -6 }, TayTrai = { 24, 0, -10 } }
local veRiu = rest(RIU)
P.RIU = borrow(P.NGUOI, {
	Dung = { RIU },
	RiuNem = { -- ngả người giơ rìu qua đầu rồi quăng
		RIU,
		{ u = 0.55, Than = { 6, 24, 0 }, Dau = { 0, -20, 0 }, TayPhai = { 176, 0, 12 }, VuKhi = { -128, 0, 0 }, TayTrai = { 74, 0, -10 }, ChanTrai = { 30, 0, 0 }, ChanPhai = { -24, 0, 0 } },
		{ u = 0.9, cao = 0.1, Than = { 14, 30, 0 }, Dau = { -4, -24, 0 }, TayPhai = { 196, 0, 12 }, VuKhi = { -136, 0, 0 }, TayTrai = { 84, 0, -6 }, ChanTrai = { 36, 0, 0 }, ChanPhai = { -26, 0, 0 } },
		{ u = 1, cao = -0.3, Than = { -22, -16, 0 }, Dau = { 12, 12, 0 }, TayPhai = { 84, 0, -8 }, VuKhi = { -160, 0, 0 }, TayTrai = { 16, 0, -34 }, ChanTrai = { 26, 0, 0 }, ChanPhai = { -30, 0, 0 } },
		{ u = 1.35, cao = -0.3, Than = { -24, -26, 0 }, Dau = { 14, 20, 0 }, TayPhai = { 40, 0, -24 }, VuKhi = { -120, 0, 0 }, TayTrai = { 6, 0, -36 }, ChanTrai = { 26, 0, 0 }, ChanPhai = { -30, 0, 0 } },
		{ u = 1.65, Than = { 2, 20, 0 }, TayPhai = { 150, 0, 30 }, VuKhi = { -60, 0, 0 }, TayTrai = { 24, 0, -10 } }, -- với tay ra sau lưng rút cây khác
		veRiu(),
	},
	RiuChem = P.NGUOI.ChemDon,
})
-- Rết Rễ: Rinh là chìm hẳn dưới đất. Đuôi là nửa thân sau, uốn theo nhịp
P.RET = borrow(P.CHO, {
	Dung = { { u = 0 } },
	Rinh = { { u = 0, cao = -3 } },
	RetPhong = { -- ngóc đầu rồi phóng cắn
		{ u = 0 },
		{ u = 0.6, cao = 0.5, Than = { 30, 0, 0 }, Dau = { -14, 0, 0 }, ChanTT = { 10, 0, 0 }, ChanTP = { -12, 0, 0 }, ChanST = { -26, 0, 0 }, ChanSP = { -30, 0, 0 }, Duoi = { -36, 14, 0 } },
		{ u = 0.92, cao = 0.6, Than = { 36, 0, 0 }, Dau = { -8, 0, 0 }, ChanTT = { 20, 0, 0 }, ChanTP = { 6, 0, 0 }, ChanST = { -30, 0, 0 }, ChanSP = { -34, 0, 0 }, Duoi = { -42, -10, 0 } },
		{ u = 1, cao = 0.5, Than = { 4, 0, 0 }, Dau = { 10, 0, 0 }, ChanTT = { 40, 0, 0 }, ChanTP = { 34, 0, 0 }, ChanST = { -40, 0, 0 }, ChanSP = { -36, 0, 0 }, Duoi = { 6, 0, 0 } },
		{ u = 1.4, cao = 0, Than = { -4, 0, 0 }, Dau = { -14, 0, 0 }, ChanTT = { -20, 0, 0 }, ChanTP = { -16, 0, 0 }, Duoi = { 4, 12, 0 } },
		{ u = 2 },
	},
	Choang = { { u = 0, cao = -0.1, Than = { 0, 0, 24 }, Dau = { -14, 30, 0 }, ChanTT = { 50, 0, 0 }, ChanTP = { -40, 0, 0 }, ChanST = { -46, 0, 0 }, ChanSP = { 40, 0, 0 }, Duoi = { 0, 40, 0 } } },
	Khung = { { u = 0, cao = 0.2, Than = { 12, 16, 0 }, Dau = { 20, 0, 0 }, Duoi = { 0, -20, 0 } } },
	Chet = { { u = 0, cao = 0.4, Than = { 0, 0, 172 }, Dau = { 24, 20, 0 }, ChanTT = { 30, 0, 0 }, ChanTP = { -30, 0, 0 }, ChanST = { -26, 0, 0 }, ChanSP = { 30, 0, 0 }, Duoi = { 0, 34, 0 } } },
})
-- Gấu Than
P.GAU = borrow(P.CHO, {
	Dung = { { u = 0 } },
	GauGiang = { -- chồm đứng hai chân rồi giáng cả hai tay
		{ u = 0 },
		{ u = 0.5, cao = 1.1, Than = { 48, 0, 0 }, Dau = { -40, 0, 0 }, ChanTT = { -14, 0, -14 }, ChanTP = { 0, 0, 12 }, ChanST = { -46, 0, -4 }, ChanSP = { -46, 0, 4 } },
		{ u = 0.88, cao = 1.4, Than = { 60, 0, 0 }, Dau = { -46, 0, 0 }, ChanTT = { 50, 0, -20 }, ChanTP = { 60, 0, 18 }, ChanST = { -56, 0, -4 }, ChanSP = { -56, 0, 4 } },
		{ u = 1, cao = -0.4, Than = { -8, 0, 0 }, Dau = { 6, 0, 0 }, ChanTT = { 34, 0, -4 }, ChanTP = { 34, 0, 4 }, ChanST = { -6, 0, 0 }, ChanSP = { -6, 0, 0 } },
		{ u = 1.4, cao = -0.4, Than = { -9, 0, 0 }, Dau = { -4, 0, 0 }, ChanTT = { 28, 0, -4 }, ChanTP = { 28, 0, 4 } },
		{ u = 2 },
	},
	GauTat = { -- nghiêng người lấy đà rồi tát ngang bằng chân phải
		{ u = 0 },
		{ u = 0.75, cao = 0.2, Than = { 12, -34, 0 }, Dau = { -6, 26, 0 }, ChanTP = { 60, 0, 56 }, ChanTT = { -10, 0, 0 }, ChanST = { -10, 0, 0 }, ChanSP = { -14, 0, 0 } },
		{ u = 1, cao = 0, Than = { 8, 14, 0 }, Dau = { 0, -8, 0 }, ChanTP = { 76, 0, -6 }, ChanTT = { -8, 0, 0 }, ChanST = { -8, 0, 0 }, ChanSP = { -8, 0, 0 } },
		{ u = 1.35, cao = -0.2, Than = { 0, 30, 0 }, Dau = { 0, -20, 0 }, ChanTP = { 40, 0, -40 } },
		{ u = 2 },
	},
	GauLao = P.LON.LonHuc,
})
-- Bà Mối Tổ Quạ: tay áo lông như cánh, gậy treo lồng chim ở tay phải
local MOI = { u = 0, TayPhai = { 16, 0, 6 }, VuKhi = { -16, 0, -6 }, TayTrai = { 20, 0, -14 } }
local veMoi = rest(MOI)
local function goi() -- dang hai cánh gọi quạ, u = 1 là lúc con quạ rời tổ
	return {
		MOI,
		{ u = 0.6, cao = 0.2, Than = { 10, 0, 0 }, Dau = { 6, 0, 0 }, TayTrai = { 60, 0, -86 }, TayPhai = { 92, 0, 24 }, VuKhi = { -92, 0, -24 }, ChanTrai = { 8, 0, 0 }, ChanPhai = { -14, 0, 0 } },
		{ u = 0.9, cao = 0.4, Than = { 14, 0, 0 }, Dau = { 12, 0, 0 }, TayTrai = { 60, 0, -112 }, TayPhai = { 100, 0, 34 }, VuKhi = { -100, 0, -34 }, ChanTrai = { 8, 0, 0 }, ChanPhai = { -14, 0, 0 } },
		{ u = 1, cao = -0.2, Than = { -14, 0, 0 }, Dau = { -20, 0, 0 }, TayTrai = { 88, 0, -30 }, TayPhai = { 84, 0, 10 }, VuKhi = { -84, 0, -10 }, ChanTrai = { 20, 0, 0 }, ChanPhai = { -16, 0, 0 } },
		{ u = 1.6, Than = { -4, 0, 0 }, Dau = { -6, 0, 0 }, TayTrai = { 50, 0, -40 }, TayPhai = { 50, 0, 10 }, VuKhi = { -50, 0, -10 } },
		veMoi(),
	}
end
P.MOI = borrow(P.NGUOI, {
	Dung = { MOI }, MoiGoi = goi(), MoiGoi2 = goi(), MoiGoi3 = goi(),
	MoiLong = P.CUNG.CungQuet, -- quét ngang, gậy vẫn dựng đứng cho lồng chim văng theo
	MoiTo = { -- cuốn tơ trên tay trái rồi vung ra buộc
		MOI,
		{ u = 0.45, Than = { 4, 20, 0 }, Dau = { 0, -16, 0 }, TayTrai = { 96, 0, 30 }, TayPhai = { 20, 0, 10 }, VuKhi = { -20, 0, -10 } },
		{ u = 0.9, cao = -0.3, Than = { 8, 40, 0 }, Dau = { 0, -30, 0 }, TayTrai = { 110, 0, -70 }, TayPhai = { 24, 0, 14 }, VuKhi = { -24, 0, -14 }, ChanTrai = { -14, 0, 0 }, ChanPhai = { 14, 0, 0 } },
		{ u = 1, cao = -0.2, Than = { -14, -24, 0 }, Dau = { 6, 20, 0 }, TayTrai = { 92, 0, 6 }, TayPhai = { 10, 0, 20 }, VuKhi = { -10, 0, -20 }, ChanTrai = { 24, 0, 0 }, ChanPhai = { -14, 0, 0 } },
		{ u = 1.5, Than = { -6, -14, 0 }, TayTrai = { 80, 0, 0 }, TayPhai = { 14, 0, 12 }, VuKhi = { -14, 0, -12 } },
		veMoi(),
	},
})

-- ===== Đầm Chuông Chìm (Map 3). Góc lúc trúng lấy từ tools/map3/quai-dang.luau =====
-- một đòn: đứng, lấy đà (giơ dần tới gần lúc trúng), trúng, theo đà, về thế đứng
local function don(dung, da, trung, sau)
	local function k(u: number, p)
		local c = table.clone(p)
		c.u = u
		return c
	end
	local nua = { u = 0.45, cao = (da.cao or 0) * 0.7 }
	for name, g in da do
		if type(g) == "table" then
			local d = dung[name] or { 0, 0, 0 }
			nua[name] = { d[1] + (g[1] - d[1]) * 0.7, d[2] + (g[2] - d[2]) * 0.7, d[3] + (g[3] - d[3]) * 0.7 }
		end
	end
	return { k(0, dung), nua, k(0.88, da), k(1, trung), k(1.4, sau or trung), k(2, dung) }
end
P.DIA = borrow(P.RET, {
	Rinh = { { u = 0, cao = -2.6 } },
	DiaPhong = don({}, { cao = 0.4, Than = { 26, 0, 0 }, Dau = { -40, 0, 0 }, Duoi = { -34, 16, 0 } }, { cao = 0.5, Than = { 6, 0, 0 }, Dau = { 14, 0, 0 }, Duoi = { 8, 0, 0 } }, { Than = { -4, 0, 0 }, Dau = { -12, 0, 0 } }),
})
local TIEU = { u = 0, Than = { -6, 0, 0 }, Dau = { 6, 0, 0 }, TayPhai = { 36, 0, 4 }, TayTrai = { 24, 0, -8 }, VuKhi = { -66, 0, -4 } }
P.TIEU = borrow(P.NGUOI, {
	Dung = { TIEU },
	ThoiTieu = don(TIEU, { cao = -0.35, Than = { -2, 0, 0 }, Dau = { 2, 0, 0 }, TayPhai = { 118, 0, -23 }, TayTrai = { 104, 0, 34 }, VuKhi = { -112, 0, 23 }, ChanTrai = { 26, 0, 0 }, ChanPhai = { -22, 0, 0 } },
		{ cao = -0.35, Than = { -14, 0, 0 }, Dau = { 12, 0, 0 }, TayPhai = { 118, 0, -23 }, TayTrai = { 104, 0, 34 }, VuKhi = { -112, 0, 23 }, ChanTrai = { 30, 0, 0 }, ChanPhai = { -26, 0, 0 } }),
})
local NAM = { u = 0, TayTrai = { 12, 0, -6 }, TayPhai = { 18, 0, 8 } }
P.NAM = borrow(P.NGUOI, {
	Dung = { NAM },
	NamVung = don(NAM, { cao = 0.1, Than = { 8, -38, 0 }, Dau = { 0, 26, 0 }, TayPhai = { 60, 0, 70 }, TayTrai = { 40, 0, 0 }, ChanTrai = { 10, 0, 0 }, ChanPhai = { -14, 0, 0 } },
		{ cao = -0.1, Than = { -16, 14, 0 }, Dau = { 8, -10, 0 }, TayTrai = { -20, 0, -36 }, TayPhai = { 112, 0, -10 }, ChanTrai = { 30, 0, 0 }, ChanPhai = { -24, 0, 0 } },
		{ cao = -0.1, Than = { -14, 40, 0 }, TayTrai = { -24, 0, -40 }, TayPhai = { 80, 0, -40 }, ChanTrai = { 28, 0, 0 }, ChanPhai = { -22, 0, 0 } }),
})
local CONG = { u = 0, TayPhai = { 20, 0, 8 }, VuKhi = { -20, 0, -8 }, TayTrai = { 16, 0, -8 } }
local function quay(u: number, a: number) -- hai tay quay cống trước ngực, người lắc theo
	local s, c = math.sin(a), math.cos(a)
	return { u = u, cao = -0.35, Than = { -10 + c * 5, s * 12, 0 }, Dau = { 6, -s * 10, 0 }, TayPhai = { 80 + c * 22, 0, -6 + s * 18 }, TayTrai = { 80 + c * 22, 0, 12 + s * 18 }, VuKhi = { -84, 0, 0 }, ChanTrai = { 20, 0, 0 }, ChanPhai = { -18, 0, 0 } }
end
local xa = { CONG }
for i = 1, 16 do
	xa[i + 1] = quay(i / 17, i * math.pi / 2)
end
table.insert(xa, { u = 1, cao = -0.6, Than = { -30, 0, 0 }, Dau = { 14, 0, 0 }, TayPhai = { 50, 0, 10 }, TayTrai = { 50, 0, -10 }, VuKhi = { -60, 0, 0 }, ChanTrai = { 28, 0, 0 }, ChanPhai = { -22, 0, 0 } })
table.insert(xa, { u = 2, TayPhai = { 20, 0, 8 }, VuKhi = { -20, 0, -8 }, TayTrai = { 16, 0, -8 } })
P.CONG = borrow(P.NGUOI, {
	Dung = { CONG }, CongXa = xa,
	CongVan = don(CONG, { cao = 0.2, Than = { 14, -20, 0 }, Dau = { -6, 14, 0 }, TayPhai = { 168, 0, 8 }, VuKhi = { -130, 0, 0 }, TayTrai = { 120, 0, 20 }, ChanTrai = { 14, 0, 0 }, ChanPhai = { -18, 0, 0 } },
		{ cao = -0.3, Than = { -14, -4, 0 }, Dau = { 6, 4, 0 }, TayPhai = { 92, 0, -6 }, VuKhi = { -150, 0, 0 }, TayTrai = { 78, 0, 24 }, ChanTrai = { 28, 0, 0 }, ChanPhai = { -24, 0, 0 } },
		{ cao = -0.5, Than = { -30, 6, 0 }, Dau = { 12, 0, 0 }, TayPhai = { 60, 0, -8 }, VuKhi = { -140, 0, 0 }, TayTrai = { 50, 0, 16 }, ChanTrai = { 30, 0, 0 }, ChanPhai = { -24, 0, 0 } }),
})
local DUOI = { u = 0, Than = { -12, 0, 4 }, Dau = { -6, 0, 8 }, TayTrai = { 18, 0, -6 }, TayPhai = { 14, 0, 6 } }
P.DUOI = borrow(P.NGUOI, {
	Dung = { DUOI },
	Rinh = { { u = 0, cao = -2.15, Than = { -84, 0, 0 }, Dau = { 8, 0, 0 }, TayTrai = { 165, 0, -24 }, TayPhai = { 150, 0, 34 }, ChanTrai = { -84, 0, -8 }, ChanPhai = { -80, 0, 8 } } },
	DuoiVo = don(DUOI, { cao = -0.5, Than = { 6, -10, 0 }, Dau = { -14, 8, 0 }, TayTrai = { -30, 0, -26 }, TayPhai = { -24, 0, 26 }, ChanTrai = { 24, 0, 0 }, ChanPhai = { -20, 0, 0 } },
		{ cao = -0.3, Than = { -26, 10, 0 }, Dau = { 22, -8, 0 }, TayTrai = { 104, 0, -10 }, TayPhai = { 122, 0, 6 }, ChanTrai = { 38, 0, 0 }, ChanPhai = { -30, 0, 0 } },
		{ cao = -0.7, Than = { -40, 6, 0 }, Dau = { 20, 0, 0 }, TayTrai = { 80, 0, 12 }, TayPhai = { 90, 0, -12 }, ChanTrai = { 40, 0, 0 }, ChanPhai = { -30, 0, 0 } }),
})
P.CUA = borrow(P.CHO, {
	Dung = { { u = 0 } },
	Do = { { u = 0, cao = -1.05, Dau = { -6, 0, 0 }, CangTrai = { -10, 30, 0 }, CangPhai = { -10, -30, 0 } } },
	CuaKep = don({}, { cao = 0.45, Than = { 16, 0, 0 }, Dau = { 10, 0, 0 }, CangTrai = { 40, 34, 0 }, CangPhai = { 58, -34, 0 }, ChanTT = { 0, 14, 8 }, ChanTP = { 0, -14, -8 } },
		{ cao = -0.2, Than = { -8, 0, 0 }, Dau = { 8, 0, 0 }, CangTrai = { 4, -26, 0 }, CangPhai = { 6, 20, 0 } }),
	CuaGat = don({}, { cao = 0.1, Than = { 4, -30, 0 }, CangPhai = { 14, -56, 0 }, CangTrai = { 0, 10, 0 } }, { Than = { -2, 16, 0 }, CangPhai = { 6, 26, 0 }, CangTrai = { 0, 20, 0 } }, { Than = { 0, 30, 0 }, CangPhai = { 0, 44, 0 } }),
	Choang = { { u = 0, cao = -0.7, Than = { 0, 0, 10 }, Dau = { -14, 0, 0 }, CangTrai = { -20, 40, 0 }, CangPhai = { -20, -40, 0 } } },
	Khung = { { u = 0, cao = 0.1, Than = { 8, 10, 0 }, CangTrai = { 16, 20, 0 }, CangPhai = { 16, -20, 0 } } },
	Chet = { { u = 0, cao = 0.6, Than = { 0, 0, 172 }, CangTrai = { 30, 20, 0 }, CangPhai = { 30, -20, 0 }, ChanTT = { 20, 0, 30 }, ChanTP = { 20, 0, -30 } } },
})
local CHEO = { u = 0, TayPhai = { 18, 0, 8 }, VuKhi = { -18, 0, -8 }, TayTrai = { 14, 0, -8 } }
P.CHEO = borrow(P.NGUOI, {
	Dung = { CHEO },
	CheoQuet = don(CHEO, { cao = -0.3, Than = { -6, -66, 0 }, Dau = { 4, 48, 0 }, TayPhai = { 66, 0, 58 }, VuKhi = { -142, 0, 0 }, TayTrai = { 76, 0, 24 }, ChanTrai = { 22, 0, 0 }, ChanPhai = { -20, 0, 0 } },
		{ cao = -0.3, Than = { -12, 6, 0 }, TayPhai = { 78, 0, 16 }, VuKhi = { -146, 0, 0 }, TayTrai = { 60, 0, 6 }, ChanTrai = { 28, 0, 0 }, ChanPhai = { -24, 0, 0 } },
		{ cao = -0.3, Than = { -10, 62, 0 }, Dau = { 0, -40, 0 }, TayPhai = { 74, 0, -14 }, VuKhi = { -146, 0, 0 }, TayTrai = { 30, 0, -20 }, ChanTrai = { 28, 0, 0 }, ChanPhai = { -24, 0, 0 } }),
	CheoBo = P.NGUOI.BoManh,
})
local LUOI = { u = 0, TayPhai = { 16, 0, 6 }, VuKhi = { -16, 0, -6 }, TayTrai = { 20, 0, -6 } }
P.LUOI = borrow(P.NGUOI, {
	Dung = { LUOI },
	Gay = { { u = 0, cao = -0.4, Than = { -18, 0, 6 }, Dau = { 10, 0, -8 }, TayPhai = { 40, 0, 10 }, VuKhi = { -20, 0, -10 }, TayTrai = { 60, 0, 10 }, ChanTrai = { 18, 0, 0 } } },
	LuoiQuang = don(LUOI, { cao = 0.3, Than = { 20, -44, 0 }, Dau = { -8, 34, 0 }, TayTrai = { 40, 0, -70 }, TayPhai = { 40, 0, 26 }, VuKhi = { -50, 0, -16 }, SaoTrai = { 10, 0, 6 }, SaoPhai = { 10, 0, -6 }, ChanTrai = { 14, 0, 0 }, ChanPhai = { -18, 0, 0 } },
		{ cao = 0.1, Than = { -8, 16, 0 }, Dau = { 6, -10, 0 }, TayTrai = { 128, 0, -20 }, TayPhai = { 50, 0, 30 }, VuKhi = { -60, 0, -20 }, SaoTrai = { -16, 0, 10 }, SaoPhai = { -16, 0, -10 }, ChanTrai = { 24, 0, 0 }, ChanPhai = { -18, 0, 0 } },
		{ Than = { -14, 24, 0 }, TayTrai = { 84, 0, -10 }, TayPhai = { 40, 0, 20 }, VuKhi = { -50, 0, -14 }, ChanTrai = { 24, 0, 0 }, ChanPhai = { -18, 0, 0 } }),
	LuoiDam = P.KIEM.KiemLao, LuoiQuet = P.SAN.SanChem,
})
P.CA = borrow(P.CHO, {
	Dung = { { u = 0 } },
	Gay = { { u = 0, cao = -0.7, Than = { 0, 0, 10 }, Dau = { -16, 14, 8 }, Ham = { -24, 0, 0 }, Chuong = { 6, 0, -26 }, ChanTT = { 0, 20, 0 }, ChanTP = { 0, -26, 0 }, Duoi = { -20, -24, 0 } } },
	Choang = { { u = 0, cao = -0.7, Than = { 0, 0, 10 }, Dau = { -16, 14, 8 }, Ham = { -24, 0, 0 }, Chuong = { 6, 0, -26 }, ChanTT = { 0, 20, 0 }, ChanTP = { 0, -26, 0 }, Duoi = { -20, -24, 0 } } },
	Khung = { { u = 0, cao = 0.1, Than = { 4, 6, 0 }, Dau = { 8, 0, 0 }, Ham = { -14, 0, 0 }, Duoi = { 0, -14, 0 } } },
	CaNuot = don({}, { cao = 0.2, Than = { 8, 0, 0 }, Dau = { 26, 0, 0 }, Ham = { -52, 0, 0 }, Chuong = { -14, 0, 8 }, ChanTT = { 16, 0, 0 }, ChanTP = { -10, 0, 0 }, Duoi = { -14, 18, 0 } },
		{ cao = -0.3, Than = { -6, 0, 0 }, Dau = { -8, 0, 0 }, Ham = { 2, 0, 0 }, Chuong = { 20, 0, 0 }, ChanTT = { 30, 0, 0 }, ChanTP = { 26, 0, 0 }, Duoi = { 10, 0, 0 } }),
	CaLao = don({}, { cao = -0.5, Than = { -4, 0, 0 }, Dau = { -10, 0, 0 }, Ham = { -10, 0, 0 }, Chuong = { -20, 0, 0 }, ChanTT = { 34, 0, 0 }, ChanTP = { 26, 0, 0 }, ChanST = { 30, 0, 0 }, ChanSP = { 24, 0, 0 }, Duoi = { -10, 24, 0 } },
		{ cao = 0.3, Than = { 4, 0, 0 }, Dau = { 12, 0, 0 }, Ham = { -40, 0, 0 }, Chuong = { 24, 0, 0 }, ChanTT = { -30, 0, 0 }, ChanTP = { 30, 0, 0 }, ChanST = { 30, 0, 0 }, ChanSP = { -30, 0, 0 }, Duoi = { 0, -20, 0 } }),
	CaDuoi = don({}, { cao = 0, Than = { 0, 24, 0 }, Dau = { 0, 24, 0 }, Duoi = { 6, 54, 0 } }, { cao = 0, Than = { 0, -14, 0 }, Dau = { 0, -10, 0 }, Duoi = { 0, -40, 0 }, Chuong = { 0, 0, 20 } }, { Than = { 0, -26, 0 }, Duoi = { 0, -60, 0 } }),
	CaChuong = don({}, { cao = 1, Than = { 24, 0, 0 }, Dau = { 10, 0, 0 }, Ham = { -30, 0, 0 }, Chuong = { -34, 0, 0 }, ChanTT = { -30, 0, 0 }, ChanTP = { -30, 0, 0 }, ChanST = { -20, 0, 0 }, ChanSP = { -20, 0, 0 } },
		{ cao = -0.9, Than = { -4, 0, 0 }, Dau = { -10, 0, 0 }, Chuong = { 34, 0, 0 }, ChanTT = { 20, 0, 0 }, ChanTP = { 20, 0, 0 } }, { cao = -0.7, Chuong = { -24, 0, 0 } }),
	Chet = { { u = 0, cao = -1.6, Than = { 0, 0, 78 }, Dau = { -14, 10, 0 }, Ham = { -36, 0, 0 }, Chuong = { 0, 0, -50 }, Duoi = { 0, 26, 0 } } },
})
local LANG = { u = 0, TayPhai = { 16, 0, 6 }, VuKhi = { -16, 0, -6 }, TayTrai = { 12, 0, -8 } }
local HET_HOI = { { u = 0, cao = -1.6, Than = { -32, 0, 8 }, Dau = { -20, 0, 10 }, TayPhai = { 50, 0, 6 }, VuKhi = { -20, 0, 0 }, TayTrai = { 120, 0, 40 }, ChanTrai = { 62, 0, 0 }, ChanPhai = { -36, 0, 0 } } }
P.LANG = borrow(P.NGUOI, {
	Dung = { LANG }, Choang = HET_HOI,
	LanBo = don(LANG, { cao = 0.3, Than = { 18, -14, 0 }, Dau = { -10, 10, 0 }, TayPhai = { 172, 0, 6 }, VuKhi = { -128, 0, 0 }, TayTrai = { 140, 0, 20 }, ChanTrai = { 14, 0, 0 }, ChanPhai = { -20, 0, 0 } },
		{ cao = -0.4, Than = { -20, 8, 0 }, Dau = { 8, -8, 0 }, TayPhai = { 92, 0, -8 }, VuKhi = { -150, 0, 0 }, TayTrai = { 70, 0, 26 }, ChanTrai = { 30, 0, 0 }, ChanPhai = { -24, 0, 0 } },
		{ cao = -0.6, Than = { -36, 6, 0 }, Dau = { 14, 0, 0 }, TayPhai = { 70, 0, -8 }, VuKhi = { -144, 0, 0 }, TayTrai = { 50, 0, 20 }, ChanTrai = { 34, 0, 0 }, ChanPhai = { -26, 0, 0 } }),
	LanQuet = P.BUA.BuaQuet,
})
local LNHE = { u = 0, Than = { -8, 0, 0 }, Dau = { 8, 0, 0 }, TayPhai = { 18, 0, 8 }, VuKhi = { -18, 0, -8 }, TayTrai = { 44, 0, 8 } }
P.LNHE = borrow(P.NGUOI, {
	Dung = { LNHE },
	NheDam = don(LNHE, { cao = -0.5, Than = { -10, -46, 0 }, Dau = { 8, 36, 0 }, TayPhai = { -40, 0, 20 }, VuKhi = { -60, 0, 0 }, TayTrai = { 80, 0, 10 }, ChanTrai = { 26, 0, 0 }, ChanPhai = { -24, 0, 0 } },
		{ cao = -0.3, Than = { -18, 24, 0 }, Dau = { 12, -20, 0 }, TayPhai = { 92, 0, -6 }, VuKhi = { -176, 0, 0 }, TayTrai = { -10, 0, -40 }, ChanTrai = { 34, 0, 0 }, ChanPhai = { -28, 0, 0 } }),
	NheQuet = P.NGUOI.ChemDon,
})

-- Quạ Chân Sắt. Cánh vẽ dang ngang; cánh trái: z âm = vẫy lên, cánh phải ngược lại. Đứng thì gập cánh đậu dưới đất, đi là bay (xem P.gait)
local DAU_CANH = { u = 0, CanhTrai = { 74, 0, -80 }, CanhPhai = { 74, 0, 80 }, CanhTraiNgoai = { 0, 34, 0 }, CanhPhaiNgoai = { 0, -34, 0 } }
P.QUA = {
	Dung = { DAU_CANH },
	QuaBo = { -- vọt lên cao, khựng trên đó một nhịp rồi bổ chéo xuống, vuốt chìa ra trước. u = 1 là lúc bắt đầu lao, chạm người chừng u = 1,2
		DAU_CANH,
		{ u = 0.18, cao = -0.3, Than = { -12, 0, 0 }, Dau = { 10, 0, 0 }, CanhTrai = { 0, 10, -20 }, CanhPhai = { 0, -10, 20 }, ChanTrai = { 24, 0, 0 }, ChanPhai = { 24, 0, 0 } },
		{ u = 0.5, cao = 3.6, Than = { 16, 0, 0 }, Dau = { -10, 0, 0 }, CanhTrai = { 0, 0, 30 }, CanhPhai = { 0, 0, -30 }, CanhTraiNgoai = { 0, 0, 16 }, CanhPhaiNgoai = { 0, 0, -16 }, ChanTrai = { -20, 0, 0 }, ChanPhai = { -26, 0, 0 }, Duoi = { -20, 0, 0 } },
		{ u = 0.88, cao = 5.6, Than = { 22, 0, 0 }, Dau = { -30, 0, 0 }, CanhTrai = { 0, 8, -52 }, CanhPhai = { 0, -8, 52 }, CanhTraiNgoai = { 0, 10, -14 }, CanhPhaiNgoai = { 0, -10, 14 }, ChanTrai = { 20, 0, 0 }, ChanPhai = { 12, 0, 0 }, Duoi = { -24, 0, 0 } },
		{ u = 1, cao = 4.4, Than = { -34, 0, 0 }, Dau = { 16, 0, 0 }, CanhTrai = { 0, 16, -34 }, CanhPhai = { 0, -16, 34 }, CanhTraiNgoai = { 0, 10, 22 }, CanhPhaiNgoai = { 0, -10, -22 }, ChanTrai = { 58, 0, 0 }, ChanPhai = { 48, 0, 0 }, Duoi = { -14, 0, 0 } },
		{ u = 1.16, cao = 1, Than = { -26, 0, 0 }, Dau = { 14, 0, 0 }, CanhTrai = { 0, 26, -40 }, CanhPhai = { 0, -26, 40 }, CanhTraiNgoai = { 0, 20, 20 }, CanhPhaiNgoai = { 0, -20, -20 }, ChanTrai = { 78, 0, 0 }, ChanPhai = { 66, 0, 0 }, Duoi = { -10, 0, 0 } },
		{ u = 1.4, cao = 0.5, Than = { 18, 0, 0 }, Dau = { -12, 0, 0 }, CanhTrai = { 0, -10, -30 }, CanhPhai = { 0, 10, 30 }, ChanTrai = { 30, 0, 0 }, ChanPhai = { 20, 0, 0 }, Duoi = { -26, 0, 0 } },
		{ u = 1.6, cao = -0.5, Than = { -14, 0, 0 }, Dau = { -8, 0, 0 }, CanhTrai = { 10, 0, 14 }, CanhPhai = { 10, 0, -14 }, CanhTraiNgoai = { 0, 20, 10 }, CanhPhaiNgoai = { 0, -20, -10 }, ChanTrai = { 20, 0, 0 }, ChanPhai = { -10, 0, 0 } },
		{ u = 2, CanhTrai = { 74, 0, -80 }, CanhPhai = { 74, 0, 80 }, CanhTraiNgoai = { 0, 34, 0 }, CanhPhaiNgoai = { 0, -34, 0 } },
	},
	Khung = { { u = 0, cao = 0.3, Than = { 24, 14, 0 }, Dau = { 18, 0, 0 }, CanhTrai = { 0, 0, -36 }, CanhPhai = { 0, 0, 20 }, CanhTraiNgoai = { 0, 24, 0 }, CanhPhaiNgoai = { 0, -24, 0 }, ChanTrai = { 20, 0, 0 }, ChanPhai = { -10, 0, 0 } } },
	Choang = { { u = 0, cao = -1, Than = { -18, 0, 8 }, Dau = { -34, 0, 12 }, CanhTrai = { 0, 10, 22 }, CanhPhai = { 0, -10, -26 }, CanhTraiNgoai = { 0, 16, 8 }, CanhPhaiNgoai = { 0, -16, -8 }, ChanTrai = { 50, 0, 0 }, ChanPhai = { -40, 0, 0 } } },
	Chet = { { u = 0, cao = -1.9, Than = { -14, 0, 14 }, Dau = { -40, 20, 0 }, CanhTrai = { 0, 24, 8 }, CanhPhai = { 0, -30, 2 }, CanhTraiNgoai = { 0, 20, 4 }, CanhPhaiNgoai = { 0, -20, 0 }, ChanTrai = { -78, 0, 0 }, ChanPhai = { -70, 0, 0 }, Duoi = { 6, 0, 0 } } },
}

-- thêm nhịp chân vào dáng. phase tăng theo quãng đường, run 0..1 = chậm..chạy hết tốc
function P.gait(set: string, pose, phase: number, run: number)
	local function plus(name: string, x: number)
		local c = pose[name] or { 0, 0, 0 }
		pose[name] = { c[1] + x, c[2], c[3] }
	end
	local s = math.sin(phase)
	if set == "QUA" then -- bay: rời đất, đập cánh, đốt ngoài trễ hơn đốt trong
		local a, tre = s * (34 + 10 * run), math.sin(phase - 0.9) * 24
		return {
			cao = 2.6 + 1.2 * run - s * 0.35, Than = { -8 - 12 * run, 0, 0 }, Dau = { 6 + 8 * run, 0, 0 }, Duoi = { s * 6, 0, 0 },
			CanhTrai = { 0, 6, -a }, CanhPhai = { 0, -6, a }, CanhTraiNgoai = { 0, 10, -tre }, CanhPhaiNgoai = { 0, -10, tre },
			ChanTrai = { -34 - 16 * run, 0, 0 }, ChanPhai = { -40 - 16 * run, 0, 0 },
		}
	end
	if P.THU[set] then
		local a = 20 + 32 * run
		local lag = 0.6 + run * 0.5 -- chạy nhanh thì chân trước, chân sau gom thành cặp
		plus("ChanTT", math.sin(phase) * a)
		plus("ChanTP", math.sin(phase + lag) * a)
		plus("ChanST", math.sin(phase + math.pi) * a)
		plus("ChanSP", math.sin(phase + math.pi + lag) * a)
		plus("Than", math.cos(phase) * 7 * run)
		plus("Duoi", s * 10)
		pose.cao = (pose.cao or 0) + math.abs(math.cos(phase)) * 0.35 * run
	else
		local a = 22 + 20 * run
		plus("ChanTrai", s * a)
		plus("ChanPhai", -s * a)
		plus("TayTrai", -s * a * 0.6)
		plus("Than", -9 * run)
		pose.cao = (pose.cao or 0) + math.abs(s) * 0.18
	end
	return pose
end

return P
