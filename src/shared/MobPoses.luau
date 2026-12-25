-- Dáng quái ban ngày. Luật góc như Poses.luau (độ): tay, chân x dương = ra trước; thân, đầu x ÂM = ngả ra trước; u = 1 ĐÚNG lúc trúng.
-- VuKhi của lính: vẽ đứng thẳng (lưỡi lên trên) như chùy của boss. Nỏ của xạ thủ: vẽ nằm ngang, mũi nhìn -Z.
-- Chó: đòn Can mốc u = 1 là lúc bật người lao đi.
local P = {}

P.BO = { LinhDaoNgu = "NGUOI", XaThu = "NO", ChoTro = "CHO" }
P.PHAN_NGUOI = { "Than", "Dau", "TayTrai", "TayPhai", "VuKhi", "ChanTrai", "ChanPhai" } -- cha đứng trước con
P.PHAN_CHO = { "Than", "Dau", "ChanTT", "ChanTP", "ChanST", "ChanSP", "Duoi" }
P.CHA_NGUOI = { Dau = "Than", TayTrai = "Than", TayPhai = "Than", VuKhi = "TayPhai" }
P.CHA_CHO = { Dau = "Than", ChanTT = "Than", ChanTP = "Than", ChanST = "Than", ChanSP = "Than", Duoi = "Than" }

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

-- thêm nhịp chân vào dáng. phase tăng theo quãng đường, run 0..1 = chậm..chạy hết tốc
function P.gait(set: string, pose, phase: number, run: number)
	local function plus(name: string, x: number)
		local c = pose[name] or { 0, 0, 0 }
		pose[name] = { c[1] + x, c[2], c[3] }
	end
	local s = math.sin(phase)
	if set == "CHO" then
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
