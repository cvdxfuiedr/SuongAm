-- Dáng động tác (đồ họa dạng số): góc xoay từng khớp, đơn vị ĐỘ {x, y, z}. Tay, chân: x dương = đưa ra trước / lên cao.
-- Thân, đầu, chùy: x ÂM = ngả ra trước, dương = ngả ra sau.
-- u: 0 = bắt đầu, 1 = ĐÚNG lúc trúng đòn, 2 = xong. Sửa góc thoải mái; mốc u = 1 phải là lúc vũ khí chạm.
-- "cao": nâng / hạ cả người (stud). Người chơi thì phải kèm khớp Root: Root xoay quanh HÔNG (cách đất 2 stud), không hạ là lơ lửng.
local P = {}

P.BOSS = {
	Dung = { { u = 0, TayPhai = { 35, 0, 6 }, TayTrai = { 8, 0, -8 }, Chuy = { -20, 0, 0 } } },
	BoChuy = {
		{ u = 0, TayPhai = { 35, 0, 6 }, Chuy = { -20, 0, 0 } },
		{ u = 0.45, Than = { 14, -10, 0 }, TayPhai = { 165, 0, 4 }, TayTrai = { 120, 0, 20 }, ChanPhai = { -14, 0, 0 }, Chuy = { -149, 0, 0 } },
		{ u = 0.85, Than = { 20, -12, 0 }, TayPhai = { 178, 0, 4 }, TayTrai = { 130, 0, 20 }, ChanPhai = { -18, 0, 0 }, Chuy = { -143, 0, 0 } },
		{ u = 1, cao = -0.6, Than = { -34, 0, 0 }, TayPhai = { 90, 0, 4 }, TayTrai = { 50, 0, 20 }, ChanTrai = { 24, 0, 0 }, Chuy = { -181, 0, 0 } },
		{ u = 1.5, cao = -0.6, Than = { -36, 0, 0 }, TayPhai = { 90, 0, 4 }, TayTrai = { 40, 0, 10 }, ChanTrai = { 24, 0, 0 }, Chuy = { -179, 0, 0 } },
		{ u = 2, TayPhai = { 35, 0, 6 }, Chuy = { -20, 0, 0 } },
	},
	QuetVong = {
		{ u = 0, TayPhai = { 35, 0, 6 }, Chuy = { -20, 0, 0 } },
		{ u = 0.8, cao = -0.5, Than = { -8, -72, 0 }, TayPhai = { 78, 0, 40 }, TayTrai = { 60, 0, 10 }, Chuy = { -160, 0, 0 } },
		{ u = 1, cao = -0.5, Than = { -10, 10, 0 }, TayPhai = { 84, 0, 20 }, TayTrai = { 20, 0, -30 }, Chuy = { -164, 0, 0 } },
		{ u = 1.25, cao = -0.4, Than = { -8, 88, 0 }, TayPhai = { 80, 0, 0 }, TayTrai = { 0, 0, -45 }, Chuy = { -162, 0, 0 } },
		{ u = 2, TayPhai = { 35, 0, 6 }, Chuy = { -20, 0, 0 } },
	},
	DamChan = {
		{ u = 0, TayPhai = { 35, 0, 6 }, Chuy = { -20, 0, 0 } },
		{ u = 0.8, cao = 0.7, Than = { 16, 0, 0 }, ChanPhai = { 78, 0, 0 }, TayPhai = { 70, 0, 50 }, TayTrai = { 70, 0, -50 }, Chuy = { -76, 0, 0 } },
		{ u = 1, cao = -0.9, Than = { -18, 0, 0 }, ChanPhai = { 6, 0, 0 }, ChanTrai = { -12, 0, 0 }, TayPhai = { 20, 0, 24 }, TayTrai = { 20, 0, -24 }, Chuy = { -22, 0, 0 } },
		{ u = 1.4, cao = -0.7, Than = { -14, 0, 0 }, TayPhai = { 24, 0, 18 }, TayTrai = { 16, 0, -18 }, Chuy = { -20, 0, 0 } },
		{ u = 2, TayPhai = { 35, 0, 6 }, Chuy = { -20, 0, 0 } },
	},
	LaoVai = {
		{ u = 0, TayPhai = { 35, 0, 6 }, Chuy = { -20, 0, 0 } },
		{ u = 0.7, cao = -1.2, Than = { -34, 42, 0 }, Dau = { 20, -30, 0 }, TayPhai = { -40, 0, 10 }, TayTrai = { 60, 0, 30 }, ChanTrai = { 30, 0, 0 }, ChanPhai = { -36, 0, 0 }, Chuy = { 134, 0, 0 } },
		{ u = 1, cao = -0.8, Than = { -48, 48, 0 }, Dau = { 30, -30, 0 }, TayPhai = { -60, 0, 10 }, TayTrai = { 70, 0, 40 }, ChanTrai = { -34, 0, 0 }, ChanPhai = { 36, 0, 0 }, Chuy = { 188, 0, 0 } },
		{ u = 1.3, cao = -0.8, Than = { -44, 40, 0 }, TayPhai = { -50, 0, 10 }, TayTrai = { 60, 0, 40 }, ChanTrai = { 34, 0, 0 }, ChanPhai = { -30, 0, 0 }, Chuy = { 169, 0, 0 } },
		{ u = 1.6, cao = -0.5, Than = { -26, 0, 0 }, Dau = { -20, 0, 0 }, Chuy = { 66, 0, 0 } },
		{ u = 2, TayPhai = { 35, 0, 6 }, Chuy = { -20, 0, 0 } },
	},
	Choang = { { u = 0, cao = -2, Than = { -40, 0, 6 }, Dau = { -30, 0, 14 }, TayPhai = { 20, 0, 0 }, TayTrai = { 24, 0, 0 }, ChanTrai = { 62, 0, 0 }, ChanPhai = { -30, 0, 0 }, Chuy = { -80, 0, 0 } } },
	Gam = { { u = 0, cao = -0.3, Than = { 22, 0, 0 }, Dau = { 24, 0, 0 }, TayPhai = { 40, 0, 74 }, TayTrai = { 40, 0, -74 }, Chuy = { -42, 0, 0 } } },
	Nga = { { u = 0, cao = -3.2, Than = { -82, 0, 0 }, Dau = { -20, 0, 0 }, TayPhai = { 120, 0, 30 }, TayTrai = { 120, 0, -30 }, ChanTrai = { -70, 0, 0 }, ChanPhai = { -70, 0, 0 }, Chuy = { -128, 0, 0 } } },
}

P.KeGacChuong = P.BOSS

-- Cổ Thụ Tro. Tay vẽ buông thẳng xuống, Cang là từ khuỷu trở đi. Dung nhiều mốc thì chạy vòng 0 -> 2 (mốc 2 phải giống mốc 0)
local CAY = { TayPhai = { 34, 0, 34 }, CangPhai = { 40, 0, -14 }, TayTrai = { 28, 0, -38 }, CangTrai = { 46, 0, 14 } }
local function cay(u: number, k)
	local out = table.clone(CAY)
	for name, v in k do out[name] = v end
	out.u = u
	return out
end
P.CoThuTro = {
	Dung = {
		cay(0, { Than = { 0, 0, 0 }, Tan = { 0, 0, 0 } }),
		cay(1, { Than = { -4, 3, 1 }, Tan = { 3, -4, -2 }, TayPhai = { 40, 0, 38 }, TayTrai = { 24, 0, -34 } }),
		cay(2, { Than = { 0, 0, 0 }, Tan = { 0, 0, 0 } }),
	},
	-- vặn cả thân sang phải, tay phải duỗi dài rồi quét ngang trước mặt
	CanhQuat = {
		cay(0, {}),
		cay(0.45, { Than = { 4, -50, -6 }, Tan = { 4, -10, 0 }, TayPhai = { 70, 0, 78 }, CangPhai = { 14, 0, 0 }, TayTrai = { 60, 0, 6 }, CangTrai = { 70, 0, 0 } }),
		cay(0.85, { Than = { 6, -68, -8 }, Tan = { 6, -14, 0 }, TayPhai = { 74, 0, 88 }, CangPhai = { 8, 0, 0 }, TayTrai = { 70, 0, 10 }, CangTrai = { 80, 0, 0 } }),
		cay(1, { Than = { -12, 0, 0 }, TayPhai = { 74, 0, 26 }, CangPhai = { 6, 0, 0 }, TayTrai = { 20, 0, -40 } }),
		cay(1.3, { Than = { -10, 62, 6 }, Tan = { 0, 12, 0 }, TayPhai = { 70, 0, 0 }, CangPhai = { 20, 0, 0 }, TayTrai = { 0, 0, -60 } }),
		cay(2, {}),
	},
	-- hai tay giơ thẳng lên trời rồi nện xuống sát gốc
	DapGoc = {
		cay(0, {}),
		cay(0.5, { cao = 0.4, Than = { 12, 0, 0 }, Tan = { 8, 0, 0 }, TayPhai = { 150, 0, 22 }, CangPhai = { 24, 0, 0 }, TayTrai = { 150, 0, -22 }, CangTrai = { 24, 0, 0 } }),
		cay(0.88, { cao = 0.8, Than = { 18, 0, 0 }, Tan = { 12, 0, 0 }, TayPhai = { 168, 0, 16 }, CangPhai = { 10, 0, 0 }, TayTrai = { 168, 0, -16 }, CangTrai = { 10, 0, 0 } }),
		cay(1, { cao = -0.8, Than = { -24, 0, 0 }, Tan = { -10, 0, 0 }, TayPhai = { 62, 0, 16 }, CangPhai = { 4, 0, 0 }, TayTrai = { 62, 0, -16 }, CangTrai = { 4, 0, 0 } }),
		cay(1.4, { cao = -0.8, Than = { -22, 0, 0 }, TayPhai = { 60, 0, 18 }, CangPhai = { 6, 0, 0 }, TayTrai = { 60, 0, -18 }, CangTrai = { 6, 0, 0 } }),
		cay(2, {}),
	},
	-- dang ngang hai tay như thập tự, cả cây nhổm lên rồi cắm phập xuống hai bên
	SongRe = {
		cay(0, {}),
		cay(0.5, { cao = 1.2, Than = { 4, 0, 0 }, TayPhai = { 0, 0, 92 }, CangPhai = { 0, 0, 10 }, TayTrai = { 0, 0, -92 }, CangTrai = { 0, 0, -10 } }),
		cay(0.88, { cao = 1.8, Than = { 8, 0, 0 }, Tan = { 6, 0, 0 }, TayPhai = { 0, 0, 104 }, CangPhai = { 0, 0, 12 }, TayTrai = { 0, 0, -104 }, CangTrai = { 0, 0, -12 } }),
		cay(1, { cao = -1.6, Than = { -6, 0, 0 }, TayPhai = { 6, 0, 30 }, CangPhai = { 0, 0, -16 }, TayTrai = { 6, 0, -30 }, CangTrai = { 0, 0, 16 } }),
		cay(1.4, { cao = -1.4, Than = { -6, 0, 0 }, TayPhai = { 6, 0, 32 }, CangPhai = { 0, 0, -16 }, TayTrai = { 6, 0, -32 }, CangTrai = { 0, 0, 16 } }),
		cay(2, {}),
	},
	-- một tay giơ cao, tay kia chống gối, rồi thọc tay xuống đất trước mặt
	ReTroi = {
		cay(0, {}),
		cay(0.5, { Than = { 10, 22, 6 }, TayTrai = { 160, 0, -8 }, CangTrai = { 30, 0, 0 }, TayPhai = { 20, 0, 20 }, CangPhai = { 70, 0, -10 } }),
		cay(0.88, { cao = 0.4, Than = { 15, 28, 8 }, Tan = { 8, 0, 0 }, TayTrai = { 176, 0, -6 }, CangTrai = { 10, 0, 0 }, TayPhai = { 24, 0, 20 }, CangPhai = { 80, 0, -10 } }),
		cay(1, { cao = -1, Than = { -32, -8, 0 }, Tan = { -8, 0, 0 }, TayTrai = { 66, 0, 6 }, CangTrai = { 0, 0, 0 }, TayPhai = { 0, 0, 40 } }),
		cay(1.5, { cao = -1, Than = { -30, -8, 0 }, TayTrai = { 64, 0, 6 }, CangTrai = { 0, 0, 0 }, TayPhai = { 0, 0, 40 } }),
		cay(2, {}),
	},
	-- ngửa mặt, hai tay mở chữ V, tán cây rũ lửa
	TanLua = {
		cay(0, {}),
		cay(0.3, { Than = { 12, 0, 6 }, Tan = { 10, 0, 14 }, TayPhai = { 120, 0, 62 }, CangPhai = { 30, 0, 0 }, TayTrai = { 120, 0, -62 }, CangTrai = { 30, 0, 0 } }),
		cay(0.55, { Than = { 14, 0, -7 }, Tan = { 12, 0, -16 }, TayPhai = { 132, 0, 56 }, CangPhai = { 26, 0, 0 }, TayTrai = { 132, 0, -56 }, CangTrai = { 26, 0, 0 } }),
		cay(0.8, { Than = { 16, 0, 7 }, Tan = { 14, 0, 16 }, TayPhai = { 140, 0, 50 }, CangPhai = { 22, 0, 0 }, TayTrai = { 140, 0, -50 }, CangTrai = { 22, 0, 0 } }),
		cay(1, { cao = -0.4, Than = { -16, 0, 0 }, Tan = { -22, 0, 0 }, TayPhai = { 70, 0, 60 }, TayTrai = { 70, 0, -60 } }),
		cay(1.4, { Than = { -12, 0, 0 }, Tan = { -12, 0, 0 }, TayPhai = { 60, 0, 56 }, TayTrai = { 60, 0, -56 } }),
		cay(2, {}),
	},
	Choang = { { u = 0, cao = -1, Than = { -30, 0, 10 }, Tan = { -16, 0, 10 }, TayPhai = { 34, 0, 10 }, CangPhai = { 6, 0, 0 }, TayTrai = { 30, 0, -4 }, CangTrai = { 10, 0, 0 } } },
	Gam = { { u = 0, cao = 0.4, Than = { 18, 0, 0 }, Tan = { 14, 0, 0 }, TayPhai = { 60, 0, 96 }, CangPhai = { 50, 0, 20 }, TayTrai = { 60, 0, -96 }, CangTrai = { 50, 0, -20 } } },
	Nga = { { u = 0, cao = -2.5, Than = { -74, 0, 8 }, Tan = { -10, 0, 0 }, TayPhai = { 120, 0, 50 }, CangPhai = { 10, 0, 0 }, TayTrai = { 110, 0, -44 }, CangTrai = { 14, 0, 0 } } },
}

-- Nữ Hoàng Gương. Gươm vẽ nối dài theo tay (mũi chúc xuống) nên giơ tay là gươm theo. Vong là vòng gương sau lưng, xoay quanh trục z
local NU = { TayPhai = { 14, 0, 20 }, TayTrai = { 24, 0, -18 }, Guom = { -10, 0, 0 } }
local function nu(u: number, k)
	local out = table.clone(NU)
	for name, v in k do out[name] = v end
	out.u = u
	return out
end
P.NuHoangGuong = {
	Dung = {
		nu(0, { cao = 0, Than = { 0, 0, 0 }, Vay = { 0, 0, 0 }, Vong = { 0, 0, -6 } }),
		nu(1, { cao = 0.45, Than = { -3, 4, 0 }, Vay = { 3, 0, 2 }, Vong = { 0, 0, 6 }, TayTrai = { 32, 0, -24 } }),
		nu(2, { cao = 0, Than = { 0, 0, 0 }, Vay = { 0, 0, 0 }, Vong = { 0, 0, -6 } }),
	},
	-- gươm kéo hẳn ra sau bên phải, chém ngang sang trái
	ChemNgang = {
		nu(0, {}),
		nu(0.4, { cao = 0.3, Than = { -8, -32, 0 }, Vay = { 10, -10, 0 }, Dau = { 0, 26, 0 }, TayPhai = { 30, 0, 80 }, Guom = { 0, 0, 6 }, TayTrai = { 70, 0, 20 } }),
		nu(0.85, { cao = 0.3, Than = { -8, -44, 0 }, Vay = { 14, -14, 0 }, Dau = { 0, 38, 0 }, TayPhai = { 34, 0, 98 }, Guom = { 0, 0, 10 }, TayTrai = { 80, 0, 24 } }),
		nu(1, { Than = { -12, 6, 0 }, Vay = { -8, 0, 0 }, TayPhai = { 84, 0, 14 }, Guom = { 0, 0, 0 }, TayTrai = { 10, 0, -50 } }),
		nu(1.3, { Than = { -10, 64, 0 }, Vay = { -4, 16, 0 }, Dau = { 0, -40, 0 }, TayPhai = { 80, 0, -30 }, Guom = { 0, 0, -20 }, TayTrai = { -10, 0, -60 } }),
		nu(2, {}),
	},
	-- gươm vòng sang trái qua vai, chém ngược về phải
	ChemNguoc = {
		nu(0, { Than = { -10, 60, 0 }, TayPhai = { 80, 0, -30 } }),
		nu(0.5, { cao = 0.4, Than = { 4, 70, 0 }, Dau = { 0, -56, 0 }, TayPhai = { 120, 0, -52 }, Guom = { 0, 0, -30 }, TayTrai = { -20, 0, -50 } }),
		nu(0.85, { cao = 0.5, Than = { 6, 78, 0 }, Dau = { 0, -62, 0 }, TayPhai = { 128, 0, -60 }, Guom = { 0, 0, -36 }, TayTrai = { -30, 0, -54 } }),
		nu(1, { Than = { -12, 0, 0 }, Vay = { -8, 0, 0 }, TayPhai = { 86, 0, 0 }, Guom = { 0, 0, 0 }, TayTrai = { 30, 0, -30 } }),
		nu(1.3, { Than = { -8, -62, 0 }, Dau = { 0, 40, 0 }, TayPhai = { 74, 0, 66 }, Guom = { 0, 0, 20 }, TayTrai = { 50, 0, 10 } }),
		nu(2, {}),
	},
	-- bay lên, gươm dựng đứng trên đầu, khựng một nhịp rồi bổ thẳng
	ChemBo = {
		nu(0, {}),
		nu(0.4, { cao = 1.8, Than = { 14, 0, 0 }, Vay = { 16, 0, 0 }, TayPhai = { 170, 0, 4 }, Guom = { 8, 0, 0 }, TayTrai = { 158, 0, -8 }, Vong = { 0, 0, 40 } }),
		nu(0.9, { cao = 2.4, Than = { 20, 0, 0 }, Vay = { 22, 0, 0 }, TayPhai = { 182, 0, 2 }, Guom = { 16, 0, 0 }, TayTrai = { 168, 0, -6 }, Vong = { 0, 0, 70 } }),
		nu(1, { cao = -0.4, Than = { -30, 0, 0 }, Vay = { -12, 0, 0 }, TayPhai = { 66, 0, 0 }, Guom = { -6, 0, 0 }, TayTrai = { 50, 0, -20 } }),
		nu(1.5, { cao = -0.4, Than = { -30, 0, 0 }, Vay = { -10, 0, 0 }, TayPhai = { 60, 0, 0 }, Guom = { -6, 0, 0 }, TayTrai = { 30, 0, -40 } }),
		nu(2, {}),
	},
	-- thu tay vào ngực, vòng gương xoay tít, rồi hất cả hai tay ra
	ManhGuong = {
		nu(0, { Vong = { 0, 0, 0 } }),
		nu(0.5, { cao = 0.8, Than = { 10, 0, 0 }, Dau = { -14, 0, 0 }, TayPhai = { 60, 0, -40 }, Guom = { 40, 0, 0 }, TayTrai = { 80, 0, 44 }, Vong = { -14, 0, 120 } }),
		nu(0.88, { cao = 1, Than = { 14, 0, 0 }, Dau = { -16, 0, 0 }, TayPhai = { 64, 0, -46 }, Guom = { 40, 0, 0 }, TayTrai = { 86, 0, 50 }, Vong = { -20, 0, 260 } }),
		nu(1, { cao = 0.2, Than = { -14, 0, 0 }, TayPhai = { 90, 0, 60 }, TayTrai = { 92, 0, -20 }, Vong = { 24, 0, 330 } }),
		nu(1.5, { Than = { -10, 0, 0 }, TayPhai = { 70, 0, 60 }, TayTrai = { 84, 0, -26 }, Vong = { 10, 0, 350 } }),
		nu(2, { Vong = { 0, 0, 360 } }),
	},
	-- cúi thấp, gươm rút sát hông sau, rồi đâm thẳng cả người
	LuotGuong = {
		nu(0, {}),
		nu(0.6, { cao = -0.8, Than = { -30, -34, 0 }, Dau = { 20, 30, 0 }, Vay = { 12, 0, 0 }, TayPhai = { -50, 0, 14 }, Guom = { 130, 0, 0 }, TayTrai = { 84, 0, 10 } }),
		nu(0.9, { cao = -1, Than = { -36, -42, 0 }, Dau = { 24, 38, 0 }, Vay = { 16, 0, 0 }, TayPhai = { -62, 0, 14 }, Guom = { 142, 0, 0 }, TayTrai = { 92, 0, 14 } }),
		nu(1, { cao = -0.4, Than = { -44, 20, 0 }, Dau = { 34, -16, 0 }, Vay = { -34, 0, 0 }, TayPhai = { 130, 0, 0 }, Guom = { 0, 0, 0 }, TayTrai = { -40, 0, -30 } }),
		nu(1.4, { cao = -0.4, Than = { -40, 20, 0 }, Dau = { 30, -16, 0 }, Vay = { -30, 0, 0 }, TayPhai = { 126, 0, 0 }, Guom = { 0, 0, 0 }, TayTrai = { -40, 0, -30 } }),
		nu(2, {}),
	},
	-- phần đầu đang vô hình. Hiện ra là đã giơ sẵn gươm bên vai
	HienHinh = {
		nu(0, { cao = 0.6, TayPhai = { 60, 0, -30 }, TayTrai = { 60, 0, 30 } }),
		nu(0.6, { cao = 0.8, Than = { 8, -24, 0 }, Dau = { 0, 20, 0 }, TayPhai = { 150, 0, 34 }, Guom = { 0, 0, 0 }, TayTrai = { 60, 0, -60 } }),
		nu(0.93, { cao = 1, Than = { 12, -34, 0 }, Dau = { 0, 28, 0 }, TayPhai = { 158, 0, 44 }, Guom = { 0, 0, 6 }, TayTrai = { 70, 0, -70 } }),
		nu(1, { cao = -0.2, Than = { -20, 10, 0 }, Vay = { -10, 0, 0 }, TayPhai = { 76, 0, 4 }, Guom = { 0, 0, 0 }, TayTrai = { 0, 0, -50 } }),
		nu(1.4, { cao = -0.2, Than = { -18, 50, 0 }, TayPhai = { 60, 0, -20 }, Guom = { 0, 0, 0 }, TayTrai = { -10, 0, -60 } }),
		nu(2, {}),
	},
	TachHinh = {
		nu(0, { Vong = { 0, 0, 0 } }),
		nu(0.6, { cao = 2, Than = { 12, 0, 0 }, Dau = { 16, 0, 0 }, TayPhai = { 60, 0, 100 }, TayTrai = { 60, 0, -100 }, Vong = { 0, 0, 180 } }),
		nu(1, { cao = 2.6, Than = { 16, 0, 0 }, Dau = { 20, 0, 0 }, TayPhai = { 70, 0, 112 }, TayTrai = { 70, 0, -112 }, Vong = { 0, 0, 360 } }),
		nu(2, { Vong = { 0, 0, 360 } }),
	},
	VoGuong = {
		nu(0, {}),
		nu(0.85, { cao = 1, Than = { 14, 0, 0 }, TayPhai = { 60, 0, -46 }, TayTrai = { 60, 0, 46 } }),
		nu(1, { Than = { -10, 0, 0 }, TayPhai = { 60, 0, 96 }, TayTrai = { 60, 0, -96 } }),
		nu(2, {}),
	},
	Choang = { { u = 0, cao = -1.7, Than = { -38, 10, 0 }, Dau = { -24, 0, 10 }, Vay = { -8, 0, 0 }, TayPhai = { 40, 0, 16 }, Guom = { -20, 0, 0 }, TayTrai = { 44, 0, -6 }, Vong = { -16, 0, 24 } } },
	Loang = { { u = 0, cao = -0.4, Than = { 16, -20, 8 }, Dau = { 10, -16, 14 }, Vay = { 6, 0, 0 }, TayPhai = { -10, 0, 44 }, TayTrai = { 140, 0, 34 }, Vong = { 14, 0, -40 } } },
	Gam = { { u = 0, cao = 1.6, Than = { 14, 0, 0 }, Dau = { 20, 0, 0 }, Vay = { 6, 0, 0 }, TayPhai = { 30, 0, 84 }, TayTrai = { 30, 0, -84 }, Vong = { 0, 0, 90 } } },
	Nga = { { u = 0, cao = -2.6, Than = { -78, 14, 0 }, Dau = { -14, 0, 20 }, Vay = { -30, 0, 0 }, TayPhai = { 120, 0, 40 }, Guom = { 20, 0, 0 }, TayTrai = { 130, 0, -30 }, Vong = { -20, 0, 60 } } },
}

-- người chơi (khớp R15). Bộ phận không ghi thì giữ hoạt ảnh gốc của Roblox
P.NGUOI = {
	light1 = {
		{ u = 0, RightWrist = { -30, 0, 0 }, RightShoulder = { 60, 0, 40 }, Waist = { 0, -20, 0 } },
		{ u = 0.6, RightWrist = { -30, 0, 0 }, RightShoulder = { 95, 0, 75 }, RightElbow = { 40, 0, 0 }, Waist = { 0, -42, 0 } },
		{ u = 1, RightWrist = { -85, 0, 0 }, RightShoulder = { 88, 0, -10 }, RightElbow = { 5, 0, 0 }, Waist = { 0, 30, 0 } },
		{ u = 2, RightWrist = { -60, 0, 0 }, RightShoulder = { 50, 0, -35 }, Waist = { 0, 36, 0 } },
	},
	light2 = {
		{ u = 0, RightWrist = { -60, 0, 0 }, RightShoulder = { 70, 0, -45 }, Waist = { 0, 36, 0 } },
		{ u = 0.5, RightWrist = { -30, 0, 0 }, RightShoulder = { 90, 0, -60 }, RightElbow = { 50, 0, 0 }, Waist = { 0, 45, 0 } },
		{ u = 1, RightWrist = { -85, 0, 0 }, RightShoulder = { 88, 0, 20 }, RightElbow = { 5, 0, 0 }, Waist = { 0, -26, 0 } },
		{ u = 2, RightWrist = { -60, 0, 0 }, RightShoulder = { 50, 0, 50 }, Waist = { 0, -30, 0 } },
	},
	light3 = {
		{ u = 0, RightWrist = { 0, 0, 0 }, RightShoulder = { 100, 0, 20 }, LeftShoulder = { 90, 0, 0 } },
		{ u = 0.6, RightWrist = { 0, 0, 0 }, RightShoulder = { 178, 0, 8 }, LeftShoulder = { 160, 0, 10 }, Waist = { 18, 0, 0 } },
		{ u = 1, RightWrist = { -47, 0, 0 }, RightShoulder = { 62, 0, 0 }, LeftShoulder = { 60, 0, 14 }, Waist = { -30, 0, 0 } },
		{ u = 2, RightWrist = { -30, 0, 0 }, RightShoulder = { 40, 0, 0 }, LeftShoulder = { 30, 0, 0 }, Waist = { -14, 0, 0 } },
	},
	heavy = {
		{ u = 0, RightWrist = { 0, 0, 0 }, RightShoulder = { 60, 0, 30 }, Waist = { 0, -20, 0 } },
		{ u = 0.7, RightWrist = { 0, 0, 0 }, RightShoulder = { 185, 0, 14 }, LeftShoulder = { 165, 0, 20 }, RightElbow = { 40, 0, 0 }, Waist = { 26, -26, 0 } },
		{ u = 1, RightWrist = { -35, 0, 0 }, RightShoulder = { 55, 0, 0 }, LeftShoulder = { 55, 0, 16 }, RightElbow = { 0, 0, 0 }, Waist = { -42, 8, 0 } },
		{ u = 2, RightWrist = { -20, 0, 0 }, RightShoulder = { 30, 0, 0 }, LeftShoulder = { 20, 0, 0 }, Waist = { -16, 0, 0 } },
	},
	finish = {
		{ u = 0, RightWrist = { 0, 0, 0 }, RightShoulder = { 40, 0, 40 }, Waist = { 0, -40, 0 } },
		{ u = 0.75, RightWrist = { 0, 0, 0 }, RightShoulder = { 190, 0, 10 }, LeftShoulder = { 180, 0, 10 }, Waist = { 34, 0, 0 } },
		{ u = 1, RightWrist = { -20, 0, 0 }, RightShoulder = { 50, 0, 0 }, LeftShoulder = { 50, 0, 14 }, Waist = { -52, 0, 0 } },
		{ u = 1.6, RightWrist = { -20, 0, 0 }, RightShoulder = { 48, 0, 0 }, LeftShoulder = { 48, 0, 14 }, Waist = { -50, 0, 0 } },
		{ u = 2, RightWrist = { 0, 0, 0 }, RightShoulder = { 20, 0, 0 }, Waist = { 0, 0, 0 } },
	},
	heal = {
		{ u = 0, LeftShoulder = { 40, 0, 0 } },
		{ u = 0.4, LeftShoulder = { 100, 0, 30 }, LeftElbow = { 100, 0, 0 }, Neck = { 20, 0, 0 } },
		{ u = 1, LeftShoulder = { 112, 0, 30 }, LeftElbow = { 112, 0, 0 }, Neck = { 28, 0, 0 } },
		{ u = 2, LeftShoulder = { 10, 0, 0 } },
	},
	guard = { { u = 0, RightWrist = { -50, 0, 60 }, RightShoulder = { 82, 0, -30 }, RightElbow = { 60, 0, 0 }, LeftShoulder = { 82, 0, 30 }, LeftElbow = { 50, 0, 0 }, Waist = { -8, 0, 0 } } },
	stun = { { u = 0, RightShoulder = { -20, 0, 30 }, LeftShoulder = { -20, 0, -30 }, Waist = { 18, 0, 0 }, Neck = { -20, 0, 0 } } },
	dead = { { u = 0, cao = -1.4, Root = { -88, 0, 0 }, RightWrist = { -88, 0, 0 }, RightShoulder = { 0, 0, 60 }, LeftShoulder = { 0, 0, -60 } } },
	-- đang gục: bò bằng tay và gối, u chạy vòng 0 -> 2 theo quãng đường bò (u = 2 phải giống u = 0)
	guc = {
		{ u = 0, cao = -0.53, Root = { -74, 6, 0 }, Waist = { -6, 0, 0 }, Neck = { 26, 0, 0 }, RightShoulder = { 104, 0, 8 }, RightElbow = { 6, 0, 0 }, RightWrist = { -20, 0, 0 }, LeftShoulder = { 62, 0, -8 }, LeftElbow = { 14, 0, 0 }, LeftWrist = { 10, 0, 0 }, LeftHip = { 94, 0, 0 }, LeftKnee = { -106, 0, 0 }, RightHip = { 56, 0, 0 }, RightKnee = { -66, 0, 0 } },
		{ u = 1, cao = -0.53, Root = { -74, -6, 0 }, Waist = { -6, 0, 0 }, Neck = { 26, 0, 0 }, RightShoulder = { 62, 0, 8 }, RightElbow = { 14, 0, 0 }, RightWrist = { 10, 0, 0 }, LeftShoulder = { 104, 0, -8 }, LeftElbow = { 6, 0, 0 }, LeftWrist = { -20, 0, 0 }, LeftHip = { 56, 0, 0 }, LeftKnee = { -66, 0, 0 }, RightHip = { 94, 0, 0 }, RightKnee = { -106, 0, 0 } },
		{ u = 2, cao = -0.53, Root = { -74, 6, 0 }, Waist = { -6, 0, 0 }, Neck = { 26, 0, 0 }, RightShoulder = { 104, 0, 8 }, RightElbow = { 6, 0, 0 }, RightWrist = { -20, 0, 0 }, LeftShoulder = { 62, 0, -8 }, LeftElbow = { 14, 0, 0 }, LeftWrist = { 10, 0, 0 }, LeftHip = { 94, 0, 0 }, LeftKnee = { -106, 0, 0 }, RightHip = { 56, 0, 0 }, RightKnee = { -66, 0, 0 } },
	},
}

-- nội suy dáng tại mốc u -> { [khớp] = {x,y,z}, cao = số }
function P.eval(track, u: number)
	local a, b = track[1], track[1]
	for i, k in track do
		b = k
		if k.u >= u then
			break
		end
		a = track[i]
	end
	local span = b.u - a.u
	local w = span > 0 and math.clamp((u - a.u) / span, 0, 1) or 1
	local out = { cao = (a.cao or 0) + ((b.cao or 0) - (a.cao or 0)) * w }
	for _, k in { a, b } do
		for name in k do
			if name ~= "u" and name ~= "cao" and not out[name] then
				local p, q = a[name] or { 0, 0, 0 }, b[name] or { 0, 0, 0 }
				out[name] = { p[1] + (q[1] - p[1]) * w, p[2] + (q[2] - p[2]) * w, p[3] + (q[3] - p[3]) * w }
			end
		end
	end
	return out
end

return P
