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

-- hình vẽ lại (art/Map1_Trum.rbxm) có hông cao gấp đôi bản cũ nên nhún, quỳ, ngã cũng phải sâu gấp đôi
P.KeGacChuong = {}
for name, track in P.BOSS do
	local keys = {}
	for i, k in track do
		keys[i] = table.clone(k)
		keys[i].cao = k.cao and k.cao * 2
	end
	P.KeGacChuong[name] = keys
end
-- lưỡi hái dài: giữ tay như bản chùy thì nó quét trên đầu người. Hạ tay cho lưỡi đi ngang thân (cách đất 2 tới 5 stud), mép ngoài tới 17 stud
P.KeGacChuong.QuetVong = {
	{ u = 0, TayPhai = { 35, 0, 6 }, Chuy = { -20, 0, 0 } },
	{ u = 0.8, cao = -1, Than = { -8, -72, 0 }, TayPhai = { 54, 0, 40 }, TayTrai = { 60, 0, 10 }, Chuy = { -148, 0, 0 } },
	{ u = 1, cao = -1, Than = { -10, 10, 0 }, TayPhai = { 58, 0, 20 }, TayTrai = { 20, 0, -30 }, Chuy = { -152, 0, 0 } },
	{ u = 1.25, cao = -0.8, Than = { -8, 88, 0 }, TayPhai = { 54, 0, 0 }, TayTrai = { 0, 0, -45 }, Chuy = { -150, 0, 0 } },
	{ u = 2, TayPhai = { 35, 0, 6 }, Chuy = { -20, 0, 0 } },
}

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
-- mốc dáng: khớp nào không ghi thì lấy theo dáng nền (dáng đứng) của boss
local function tu(nen)
	return function(u: number, k)
		local out = table.clone(nen)
		for name, v in k do out[name] = v end
		out.u = u
		return out
	end
end

-- Quỷ Đá Gọi Bão: tay có vuốt, hai cánh gập sau lưng. CanhTrai, CanhPhai: y mở ra / gập lại (trái dương, phải âm là mở), z vỗ lên xuống
local qd = tu({ Than = { -14, 0, 0 }, Dau = { 12, 0, 0 }, TayTrai = { 26, 0, -14 }, TayPhai = { 26, 0, 14 } })
P.QuyDaBao = {
	Dung = {
		qd(0, { cao = 0, Than = { -14, 0, 0 }, Dau = { 12, 0, 0 }, TayTrai = { 26, 0, -14 }, TayPhai = { 26, 0, 14 }, CanhTrai = { 0, 0, 0 }, CanhPhai = { 0, 0, 0 } }),
		qd(1, { cao = -0.2, Than = { -18, 0, 0 }, Dau = { 16, 6, 0 }, TayTrai = { 32, 0, -18 }, TayPhai = { 32, 0, 18 }, CanhTrai = { 0, -8, 6 }, CanhPhai = { 0, 8, -6 } }),
		qd(2, { cao = 0, Than = { -14, 0, 0 }, Dau = { 12, 0, 0 }, TayTrai = { 26, 0, -14 }, TayPhai = { 26, 0, 14 }, CanhTrai = { 0, 0, 0 }, CanhPhai = { 0, 0, 0 } }),
	},
	-- vuốt phải kéo hẳn ra sau rồi cào ngang
	Cao = {
		qd(0, { Than = { -14, 0, 0 } }),
		qd(0.5, { cao = -0.3, Than = { -4, -40, 0 }, Dau = { 4, 34, 0 }, TayPhai = { 70, 0, 84 }, TayTrai = { 60, 0, 10 }, CanhPhai = { 0, 20, -10 }, CanhTrai = { 0, -14, 8 } }),
		qd(0.88, { cao = -0.4, Than = { -2, -52, 0 }, Dau = { 4, 44, 0 }, TayPhai = { 84, 0, 104 }, TayTrai = { 70, 0, 16 }, CanhPhai = { 0, 26, -14 }, CanhTrai = { 0, -20, 10 } }),
		qd(1, { cao = -0.5, Than = { -26, 8, 0 }, TayPhai = { 88, 0, 8 }, TayTrai = { 10, 0, -40 } }),
		qd(1.3, { cao = -0.4, Than = { -24, 54, 0 }, Dau = { 8, -36, 0 }, TayPhai = { 74, 0, -40 }, TayTrai = { -14, 0, -46 } }),
		qd(2, { Than = { -14, 0, 0 }, TayTrai = { 26, 0, -14 }, TayPhai = { 26, 0, 14 } }),
	},
	CaoNguoc = {
		qd(0, { Than = { -22, 48, 0 }, TayPhai = { 60, 0, -30 } }),
		qd(0.5, { cao = -0.3, Than = { -4, 46, 0 }, Dau = { 4, -40, 0 }, TayTrai = { 70, 0, -84 }, TayPhai = { 60, 0, -10 }, CanhTrai = { 0, -20, 10 } }),
		qd(0.88, { cao = -0.4, Than = { -2, 56, 0 }, Dau = { 4, -48, 0 }, TayTrai = { 84, 0, -104 }, TayPhai = { 70, 0, -16 }, CanhTrai = { 0, -26, 14 } }),
		qd(1, { cao = -0.5, Than = { -26, -8, 0 }, TayTrai = { 88, 0, -8 }, TayPhai = { 10, 0, 40 } }),
		qd(1.3, { cao = -0.4, Than = { -24, -54, 0 }, Dau = { 8, 36, 0 }, TayTrai = { 74, 0, 40 }, TayPhai = { -14, 0, 46 } }),
		qd(2, { Than = { -14, 0, 0 }, TayTrai = { 26, 0, -14 }, TayPhai = { 26, 0, 14 } }),
	},
	-- nửa đầu đang ở trên trời (vô hình). Hiện ra ở trên cao, hai chân co, rồi giáng xuống
	BoNhao = {
		qd(0, { cao = 9, Than = { -30, 0, 0 }, CanhTrai = { 0, 50, 30 }, CanhPhai = { 0, -50, -30 } }),
		qd(0.8, { cao = 11, Than = { -20, 0, 0 }, TayTrai = { 150, 0, -30 }, TayPhai = { 150, 0, 30 }, ChanTrai = { 60, 0, 0 }, ChanPhai = { 60, 0, 0 }, CanhTrai = { 0, 60, 46 }, CanhPhai = { 0, -60, -46 } }),
		qd(0.92, { cao = 9, Than = { -40, 0, 0 }, TayTrai = { 165, 0, -20 }, TayPhai = { 165, 0, 20 }, ChanTrai = { 70, 0, 0 }, ChanPhai = { 70, 0, 0 }, CanhTrai = { 0, 50, 60 }, CanhPhai = { 0, -50, -60 } }),
		qd(1, { cao = -1.2, Than = { -46, 0, 0 }, Dau = { 34, 0, 0 }, TayTrai = { 60, 0, -14 }, TayPhai = { 60, 0, 14 }, ChanTrai = { 40, 0, -14 }, ChanPhai = { 40, 0, 14 }, CanhTrai = { 0, 40, -20 }, CanhPhai = { 0, -40, 20 } }),
		qd(1.5, { cao = -1.1, Than = { -44, 0, 0 }, Dau = { 34, 0, 0 }, TayTrai = { 56, 0, -14 }, TayPhai = { 56, 0, 14 }, ChanTrai = { 38, 0, -14 }, ChanPhai = { 38, 0, 14 } }),
		qd(2, { Than = { -14, 0, 0 } }),
	},
	-- dang hết cánh ra sau rồi quạt mạnh về trước
	VoCanh = {
		qd(0, {}),
		qd(0.8, { cao = 1.6, Than = { 14, 0, 0 }, Dau = { 14, 0, 0 }, TayTrai = { 30, 0, -70 }, TayPhai = { 30, 0, 70 }, CanhTrai = { 0, 30, 60 }, CanhPhai = { 0, -30, -60 } }),
		qd(1, { cao = -0.5, Than = { -30, 0, 0 }, Dau = { 24, 0, 0 }, TayTrai = { 60, 0, -20 }, TayPhai = { 60, 0, 20 }, CanhTrai = { 0, 80, -24 }, CanhPhai = { 0, -80, 24 } }),
		qd(1.4, { cao = -0.4, Than = { -26, 0, 0 }, Dau = { 20, 0, 0 }, CanhTrai = { 0, 70, -20 }, CanhPhai = { 0, -70, 20 } }),
		qd(2, { Than = { -14, 0, 0 } }),
	},
	-- chỉ vuốt lên trời, hú, rồi giật tay xuống
	GoiSet = {
		qd(0, {}),
		qd(0.6, { cao = 0.6, Than = { 16, 0, 0 }, Dau = { 30, 0, 0 }, TayPhai = { 176, 0, 10 }, TayTrai = { 40, 0, -60 }, CanhTrai = { 0, 50, 34 }, CanhPhai = { 0, -50, -34 } }),
		qd(0.92, { cao = 0.9, Than = { 20, 0, 0 }, Dau = { 34, 0, 0 }, TayPhai = { 184, 0, 6 }, TayTrai = { 44, 0, -70 }, CanhTrai = { 0, 56, 40 }, CanhPhai = { 0, -56, -40 } }),
		qd(1, { cao = -0.3, Than = { -24, 0, 0 }, Dau = { 14, 0, 0 }, TayPhai = { 50, 0, 6 }, TayTrai = { 20, 0, -40 } }),
		qd(2, { Than = { -14, 0, 0 } }),
	},
	-- chụm hai vuốt trước ngực gom sét, đẩy thẳng ra
	TiaSet = {
		qd(0, {}),
		qd(0.85, { cao = -0.3, Than = { 8, 0, 0 }, Dau = { 0, 0, 0 }, TayTrai = { 60, 0, 40 }, TayPhai = { 60, 0, -40 }, CanhTrai = { 0, 30, 30 }, CanhPhai = { 0, -30, -30 } }),
		qd(1, { cao = -0.5, Than = { -28, 0, 0 }, Dau = { 20, 0, 0 }, TayTrai = { 104, 0, -8 }, TayPhai = { 104, 0, 8 }, CanhTrai = { 0, 10, -10 }, CanhPhai = { 0, -10, 10 } }),
		qd(1.4, { cao = -0.4, Than = { -26, 0, 0 }, Dau = { 20, 0, 0 }, TayTrai = { 98, 0, -14 }, TayPhai = { 98, 0, 14 } }),
		qd(2, { Than = { -14, 0, 0 } }),
	},
	-- khom sát đất, cánh khép nhọn ra sau, phóng cả người
	LaoCanh = {
		qd(0, {}),
		qd(0.85, { cao = -1.2, Than = { -34, 0, 0 }, Dau = { 30, 0, 0 }, TayTrai = { -30, 0, -20 }, TayPhai = { -30, 0, 20 }, ChanTrai = { 40, 0, 0 }, ChanPhai = { -30, 0, 0 }, CanhTrai = { 0, 40, 40 }, CanhPhai = { 0, -40, -40 } }),
		qd(1, { cao = 0.6, Than = { -62, 0, 0 }, Dau = { 50, 0, 0 }, TayTrai = { 140, 0, -10 }, TayPhai = { 140, 0, 10 }, ChanTrai = { -50, 0, 0 }, ChanPhai = { -50, 0, 0 }, CanhTrai = { 0, -20, 0 }, CanhPhai = { 0, 20, 0 } }),
		qd(1.4, { cao = 0.4, Than = { -58, 0, 0 }, Dau = { 46, 0, 0 }, TayTrai = { 130, 0, -10 }, TayPhai = { 130, 0, 10 }, ChanTrai = { -46, 0, 0 }, ChanPhai = { -46, 0, 0 } }),
		qd(2, { Than = { -14, 0, 0 } }),
	},
	Choang = { { u = 0, cao = -1.6, Than = { -44, 8, 0 }, Dau = { -14, 0, 14 }, TayTrai = { 50, 0, -10 }, TayPhai = { 54, 0, 10 }, ChanTrai = { 52, 0, 0 }, ChanPhai = { -26, 0, 0 }, CanhTrai = { 0, 20, -30 }, CanhPhai = { 0, -10, 36 } } },
	Gam = { { u = 0, cao = 0.8, Than = { 14, 0, 0 }, Dau = { 30, 0, 0 }, TayTrai = { 40, 0, -76 }, TayPhai = { 40, 0, 76 }, CanhTrai = { 0, 56, 40 }, CanhPhai = { 0, -56, -40 } } },
	Nga = { { u = 0, cao = -3, Than = { -80, 0, 8 }, Dau = { -10, 0, 20 }, TayTrai = { 130, 0, -30 }, TayPhai = { 120, 0, 40 }, ChanTrai = { -70, 0, 0 }, ChanPhai = { -66, 0, 0 }, CanhTrai = { 0, 40, -20 }, CanhPhai = { 0, -20, 30 } } },
}

-- Vua Trong Sương: kiếm lớn chúc xuống theo tay (Kiem = 0 là thẳng hàng với cánh tay). Đứng chờ thì dựng kiếm trước mặt
local vs = tu({ Than = { -2, 0, 0 }, TayPhai = { 38, 0, -6 }, Kiem = { 118, 0, 0 }, TayTrai = { 10, 0, -10 } })
P.VuaSuong = {
	Dung = {
		vs(0, { cao = 0, Than = { -2, 0, 0 }, TayPhai = { 38, 0, -6 }, Kiem = { 118, 0, 0 }, TayTrai = { 10, 0, -10 }, Ao = { 0, 0, 0 } }),
		vs(1, { cao = -0.15, Than = { -5, 3, 0 }, TayPhai = { 42, 0, -6 }, Kiem = { 116, 0, 0 }, TayTrai = { 14, 0, -12 }, Ao = { -6, 0, 2 } }),
		vs(2, { cao = 0, Than = { -2, 0, 0 }, TayPhai = { 38, 0, -6 }, Kiem = { 118, 0, 0 }, TayTrai = { 10, 0, -10 }, Ao = { 0, 0, 0 } }),
	},
	-- hai tay nâng kiếm quá đầu, khựng, bổ dọc
	ChemXuong = {
		vs(0, { TayPhai = { 38, 0, -6 }, Kiem = { 118, 0, 0 } }),
		vs(0.5, { cao = 0.3, Than = { 14, -6, 0 }, TayPhai = { 160, 0, -8 }, Kiem = { 50, 0, 0 }, TayTrai = { 150, 0, 20 }, ChanPhai = { -16, 0, 0 }, Ao = { -14, 0, 0 } }),
		vs(0.9, { cao = 0.5, Than = { 20, -8, 0 }, TayPhai = { 176, 0, -8 }, Kiem = { 58, 0, 0 }, TayTrai = { 164, 0, 20 }, ChanPhai = { -20, 0, 0 }, Ao = { -18, 0, 0 } }),
		vs(1, { cao = -0.8, Than = { -34, 0, 0 }, Dau = { 20, 0, 0 }, TayPhai = { 72, 0, -8 }, Kiem = { 10, 0, 0 }, TayTrai = { 66, 0, 18 }, ChanTrai = { 30, 0, 0 }, ChanPhai = { -24, 0, 0 }, Ao = { 24, 0, 0 } }),
		vs(1.5, { cao = -0.8, Than = { -34, 0, 0 }, Dau = { 20, 0, 0 }, TayPhai = { 68, 0, -8 }, Kiem = { 10, 0, 0 }, TayTrai = { 60, 0, 14 }, ChanTrai = { 30, 0, 0 }, ChanPhai = { -24, 0, 0 } }),
		vs(2, { TayPhai = { 38, 0, -6 }, Kiem = { 118, 0, 0 } }),
	},
	QuetKiem = {
		vs(0, { TayPhai = { 38, 0, -6 }, Kiem = { 118, 0, 0 } }),
		vs(0.6, { cao = -0.3, Than = { -4, -52, 0 }, Dau = { 0, 44, 0 }, TayPhai = { 74, 0, 70 }, Kiem = { 10, 0, 0 }, TayTrai = { 60, 0, 20 }, Ao = { -10, 20, 0 } }),
		vs(0.88, { cao = -0.4, Than = { -4, -66, 0 }, Dau = { 0, 56, 0 }, TayPhai = { 78, 0, 88 }, Kiem = { 14, 0, 0 }, TayTrai = { 66, 0, 24 }, Ao = { -12, 26, 0 } }),
		vs(1, { cao = -0.5, Than = { -14, 6, 0 }, TayPhai = { 84, 0, 10 }, Kiem = { 0, 0, 0 }, TayTrai = { 20, 0, -40 }, Ao = { 6, -20, 0 } }),
		vs(1.3, { cao = -0.5, Than = { -12, 74, 0 }, Dau = { 0, -50, 0 }, TayPhai = { 80, 0, -34 }, Kiem = { -6, 0, 0 }, TayTrai = { 0, 0, -56 }, Ao = { 4, -30, 0 } }),
		vs(2, { TayPhai = { 38, 0, -6 }, Kiem = { 118, 0, 0 } }),
	},
	QuetNguoc = {
		vs(0, { Than = { -12, 70, 0 }, TayPhai = { 80, 0, -34 } }),
		vs(0.88, { cao = -0.3, Than = { -4, 80, 0 }, Dau = { 0, -62, 0 }, TayPhai = { 92, 0, -56 }, Kiem = { 0, 0, -20 }, TayTrai = { -10, 0, -50 }, Ao = { -10, -26, 0 } }),
		vs(1, { cao = -0.5, Than = { -14, -6, 0 }, TayPhai = { 86, 0, 4 }, Kiem = { 0, 0, 0 }, TayTrai = { 40, 0, -30 }, Ao = { 6, 16, 0 } }),
		vs(1.3, { cao = -0.4, Than = { -10, -66, 0 }, Dau = { 0, 46, 0 }, TayPhai = { 76, 0, 70 }, Kiem = { 6, 0, 0 }, TayTrai = { 56, 0, 10 }, Ao = { 4, 30, 0 } }),
		vs(2, { TayPhai = { 38, 0, -6 }, Kiem = { 118, 0, 0 } }),
	},
	-- nhấc kiếm chúc mũi xuống, cắm phập
	CamKiem = {
		vs(0, { TayPhai = { 38, 0, -6 }, Kiem = { 118, 0, 0 } }),
		vs(0.85, { cao = 1.6, Than = { 10, 0, 0 }, Dau = { -14, 0, 0 }, TayPhai = { 116, 0, -22 }, Kiem = { -116, 0, 0 }, TayTrai = { 116, 0, 22 }, ChanTrai = { 24, 0, 0 }, ChanPhai = { 24, 0, 0 }, Ao = { -20, 0, 0 } }),
		vs(1, { cao = -1.6, Than = { -20, 0, 0 }, Dau = { -6, 0, 0 }, TayPhai = { 74, 0, -20 }, Kiem = { -56, 0, 0 }, TayTrai = { 74, 0, 20 }, ChanTrai = { 56, 0, 0 }, ChanPhai = { -30, 0, 0 }, Ao = { 30, 0, 0 } }),
		vs(1.5, { cao = -1.6, Than = { -20, 0, 0 }, Dau = { -6, 0, 0 }, TayPhai = { 74, 0, -20 }, Kiem = { -56, 0, 0 }, TayTrai = { 74, 0, 20 }, ChanTrai = { 56, 0, 0 }, ChanPhai = { -30, 0, 0 } }),
		vs(2, { TayPhai = { 38, 0, -6 }, Kiem = { 118, 0, 0 } }),
	},
	-- kéo kiếm từ dưới sau lưng, hất chéo lên xé sương
	XeSuong = {
		vs(0, { TayPhai = { 38, 0, -6 }, Kiem = { 118, 0, 0 } }),
		vs(0.85, { cao = -0.8, Than = { -20, -44, 0 }, Dau = { 14, 38, 0 }, TayPhai = { -40, 0, 26 }, Kiem = { -30, 0, 0 }, TayTrai = { 70, 0, 10 }, ChanTrai = { 30, 0, 0 }, ChanPhai = { -26, 0, 0 }, Ao = { -10, 16, 0 } }),
		vs(1, { cao = 0, Than = { -8, 20, 0 }, TayPhai = { 96, 0, 0 }, Kiem = { 6, 0, 0 }, TayTrai = { -10, 0, -40 }, Ao = { 16, -10, 0 } }),
		vs(1.4, { cao = 0.2, Than = { 8, 34, 0 }, Dau = { 0, -20, 0 }, TayPhai = { 160, 0, -10 }, Kiem = { 10, 0, 0 }, TayTrai = { -14, 0, -44 } }),
		vs(2, { TayPhai = { 38, 0, -6 }, Kiem = { 118, 0, 0 } }),
	},
	-- kiếm rút sát hông, đâm thẳng cả người
	DamSuong = {
		vs(0, { TayPhai = { 38, 0, -6 }, Kiem = { 118, 0, 0 } }),
		vs(0.85, { cao = -0.9, Than = { -22, -44, 0 }, Dau = { 14, 38, 0 }, TayPhai = { -44, 0, 12 }, Kiem = { 132, 0, 0 }, TayTrai = { 86, 0, 10 }, ChanTrai = { 34, 0, 0 }, ChanPhai = { -34, 0, 0 }, Ao = { -14, 0, 0 } }),
		vs(1, { cao = -0.8, Than = { -40, 24, 0 }, Dau = { 30, -18, 0 }, TayPhai = { 126, 0, 0 }, Kiem = { 2, 0, 0 }, TayTrai = { -40, 0, -30 }, ChanTrai = { 44, 0, 0 }, ChanPhai = { -50, 0, 0 }, Ao = { 40, 0, 0 } }),
		vs(1.4, { cao = -0.8, Than = { -38, 24, 0 }, Dau = { 28, -18, 0 }, TayPhai = { 122, 0, 0 }, Kiem = { 2, 0, 0 }, TayTrai = { -36, 0, -30 }, ChanTrai = { 44, 0, 0 }, ChanPhai = { -50, 0, 0 } }),
		vs(2, { TayPhai = { 38, 0, -6 }, Kiem = { 118, 0, 0 } }),
	},
	-- nửa đầu tan vào sương. Hiện ra là kiếm đã vung ra sau
	BuocSuong = {
		vs(0, { TayPhai = { 60, 0, 30 }, Kiem = { 40, 0, 0 } }),
		vs(0.65, { cao = 0.4, Than = { 4, -40, 0 }, Dau = { 0, 34, 0 }, TayPhai = { 120, 0, 60 }, Kiem = { 30, 0, 0 }, TayTrai = { 60, 0, 10 } }),
		vs(0.93, { cao = 0.6, Than = { 6, -52, 0 }, Dau = { 0, 44, 0 }, TayPhai = { 136, 0, 72 }, Kiem = { 34, 0, 0 }, TayTrai = { 66, 0, 14 }, Ao = { -18, 20, 0 } }),
		vs(1, { cao = -0.6, Than = { -24, 10, 0 }, TayPhai = { 78, 0, 4 }, Kiem = { 0, 0, 0 }, TayTrai = { 0, 0, -44 }, ChanTrai = { 30, 0, 0 }, ChanPhai = { -26, 0, 0 }, Ao = { 24, -16, 0 } }),
		vs(1.4, { cao = -0.6, Than = { -20, 56, 0 }, Dau = { 0, -36, 0 }, TayPhai = { 60, 0, -26 }, Kiem = { 0, 0, 0 }, TayTrai = { -8, 0, -50 } }),
		vs(2, { TayPhai = { 38, 0, -6 }, Kiem = { 118, 0, 0 } }),
	},
	Choang = { { u = 0, cao = -1.9, Than = { -30, 0, 4 }, Dau = { -26, 0, 10 }, TayPhai = { 74, 0, -14 }, Kiem = { -44, 0, 0 }, TayTrai = { 40, 0, 6 }, ChanTrai = { 66, 0, 0 }, ChanPhai = { -34, 0, 0 }, Ao = { 20, 0, 0 } } },
	Gam = { { u = 0, cao = 0.2, Than = { 12, 0, 0 }, Dau = { 18, 0, 0 }, TayPhai = { 60, 0, 80 }, Kiem = { 60, 0, 0 }, TayTrai = { 50, 0, -80 }, Ao = { -24, 0, 0 } } },
	Nga = { { u = 0, cao = -3.1, Than = { -84, 0, 0 }, Dau = { -10, 0, 16 }, TayPhai = { 140, 0, 34 }, Kiem = { 30, 0, 0 }, TayTrai = { 126, 0, -30 }, ChanTrai = { -74, 0, 0 }, ChanPhai = { -70, 0, 0 }, Ao = { -10, 0, 0 } } },
}

-- Lão Lái Đò Chìm: Sao vẽ dựng đứng như chùy. Dạng hai (z2): cái xác gập xuống lủng lẳng, ConThu vươn lên, hai chi chống đất.
-- Góc mẫu: tools/map3/quai-dang.luau
local z1 = tu({ Than = { -6, 0, 0 }, Dau = { 6, 0, 0 }, TayPhai = { 16, 0, 8 }, Sao = { -10, 0, -8 }, TayTrai = { 12, 0, -10 } })
local z2 = tu({ cao = 1.2, Than = { -44, 0, 6 }, Dau = { -34, 0, 14 }, TayPhai = { 52, 0, 12 }, Sao = { -30, 0, 0 }, TayTrai = { 46, 0, -10 }, ChanTrai = { 26, 0, -6 }, ChanPhai = { 38, 0, 6 }, ConThu = { 44, 0, -6 } })
P.LaoLaiDoChim = {
	Dung = { z1(0, {}) },
	Dung2 = { z2(0, {}), z2(1, { cao = 1.5, Than = { -42, 3, 3 }, ConThu = { 40, -6, 4 }, Dau = { -38, 4, -8 } }), z2(2, {}) },
	SaoQuet = { -- từ phải sang trái, sào nằm ngang
		z1(0, {}),
		z1(0.5, { cao = -0.2, Than = { -6, -36, 0 }, Dau = { 2, 28, 0 }, TayPhai = { 70, 0, 46 }, Sao = { -140, 0, 0 }, TayTrai = { 60, 0, 6 }, ChanTrai = { 18, 0, 0 }, ChanPhai = { -18, 0, 0 } }),
		z1(0.88, { cao = -0.4, Than = { -10, -62, 0 }, Dau = { 6, 48, 0 }, Ao = { -8, 0, 0 }, TayPhai = { 80, 0, 56 }, Sao = { -150, 0, 0 }, TayTrai = { 80, 0, 14 }, ChanTrai = { 24, 0, 0 }, ChanPhai = { -24, 0, 0 } }),
		z1(1, { cao = -0.5, Than = { -20, 8, 0 }, Dau = { 6, 0, 0 }, Ao = { -14, 0, 0 }, TayPhai = { 68, 0, 12 }, Sao = { -158, 0, 0 }, TayTrai = { 50, 0, 0 }, ChanTrai = { 30, 0, 0 }, ChanPhai = { -26, 0, 0 } }),
		z1(1.4, { cao = -0.4, Than = { -18, 64, 0 }, Dau = { 4, -40, 0 }, Ao = { -10, 0, 0 }, TayPhai = { 66, 0, -22 }, Sao = { -158, 0, 0 }, TayTrai = { 16, 0, -28 }, ChanTrai = { 28, 0, 0 }, ChanPhai = { -24, 0, 0 } }),
		z1(2, {}),
	},
	SaoChoc = { -- kéo sào về hông rồi chọc thẳng
		z1(0, {}),
		z1(0.82, { cao = -0.8, Than = { -10, -56, 0 }, Dau = { 6, 48, 0 }, TayPhai = { -26, 0, 14 }, Sao = { -62, 0, 0 }, TayTrai = { 80, 0, 6 }, ChanTrai = { 34, 0, 0 }, ChanPhai = { -32, 0, 0 } }),
		z1(1, { cao = -0.7, Than = { -30, 22, 0 }, Dau = { 20, -16, 0 }, Ao = { -16, 0, 0 }, TayPhai = { 92, 0, -6 }, Sao = { -156, 0, 0 }, TayTrai = { -30, 0, -20 }, ChanTrai = { 42, 0, 0 }, ChanPhai = { -42, 0, 0 } }),
		z1(1.45, { cao = -0.7, Than = { -28, 24, 0 }, Dau = { 18, -18, 0 }, TayPhai = { 90, 0, -6 }, Sao = { -154, 0, 0 }, TayTrai = { -28, 0, -20 }, ChanTrai = { 40, 0, 0 }, ChanPhai = { -40, 0, 0 } }),
		z1(2, {}),
	},
	SaoMoc = { -- vung sào qua đầu, thả móc ra xa rồi giật về
		z1(0, {}),
		z1(0.55, { cao = 0.2, Than = { 12, -24, 0 }, Dau = { -6, 18, 0 }, TayPhai = { 150, 0, 14 }, Sao = { -110, 0, 0 }, TayTrai = { 90, 0, 0 }, ChanTrai = { 16, 0, 0 }, ChanPhai = { -18, 0, 0 } }),
		z1(0.88, { cao = 0.3, Than = { 20, -30, 0 }, Dau = { -12, 24, 0 }, TayPhai = { 172, 0, 12 }, Sao = { -112, 0, 0 }, TayTrai = { 104, 0, 4 }, ChanTrai = { 20, 0, 0 }, ChanPhai = { -22, 0, 0 } }),
		z1(1, { cao = -0.6, Than = { -32, 8, 0 }, Dau = { 18, -6, 0 }, TayPhai = { 80, 0, -4 }, Sao = { -160, 0, 0 }, TayTrai = { 66, 0, 18 }, ChanTrai = { 38, 0, 0 }, ChanPhai = { -34, 0, 0 } }),
		z1(1.45, { cao = -0.7, Than = { 14, -36, 0 }, Dau = { -4, 30, 0 }, TayPhai = { 30, 0, 24 }, Sao = { -96, 0, 0 }, TayTrai = { 60, 0, 8 }, ChanTrai = { 30, 0, 0 }, ChanPhai = { -30, 0, 0 } }),
		z1(2, {}),
	},
	-- u tới 1: gục 2 giây. Sau đó lưng nứt ra, đứng dậy bằng dáng của con thú
	DoiDang = {
		z1(0, {}),
		z1(0.35, { cao = -2.4, Than = { -34, 0, 8 }, Dau = { -24, 0, 12 }, TayPhai = { 40, 0, 20 }, Sao = { -30, 0, 20 }, TayTrai = { 40, 0, -10 }, ChanTrai = { 70, 0, 0 }, ChanPhai = { -40, 0, 0 } }),
		z1(0.6, { cao = -4.2, Than = { -80, 0, 6 }, Dau = { -12, 0, 16 }, TayPhai = { 120, 0, 34 }, Sao = { 10, 0, 40 }, TayTrai = { 120, 0, -30 }, ChanTrai = { -72, 0, -6 }, ChanPhai = { -70, 0, 6 } }),
		z1(1, { cao = -4.2, Than = { -82, 0, 6 }, Dau = { -12, 0, 16 }, TayPhai = { 120, 0, 34 }, Sao = { 10, 0, 40 }, TayTrai = { 120, 0, -30 }, ChanTrai = { -74, 0, -6 }, ChanPhai = { -72, 0, 6 }, ConThu = { 40, 0, 0 } }),
		z2(1.3, { cao = -2.6, Than = { -70, 0, -8 }, Dau = { -30, 0, -14 }, ConThu = { 66, 0, 10 }, ChiTrai = { 30, 0, -14 }, ChiPhai = { 26, 0, 14 }, ChanTrai = { -30, 0, -6 }, ChanPhai = { -20, 0, 6 } }),
		z2(1.7, { cao = 1.6, Than = { -36, 0, 10 }, Dau = { -40, 0, 16 }, ConThu = { 24, 0, -8 } }),
		z2(2, {}),
	},
	ChiPhaiCam = {
		z2(0, {}),
		z2(0.8, { cao = 1.6, Than = { -34, -20, 8 }, ConThu = { 40, 14, -10 }, ChiPhai = { 62, 0, 10 } }),
		z2(1, { cao = 0.6, Than = { -56, 12, -4 }, ConThu = { 40, -8, 4 }, ChiPhai = { 26, 0, 0 } }),
		z2(1.4, { cao = 0.7, Than = { -54, 12, -4 }, ConThu = { 40, -8, 4 }, ChiPhai = { 22, 0, 0 } }),
		z2(2, {}),
	},
	ChiTraiCam = {
		z2(0, {}),
		z2(0.8, { cao = 1.6, Than = { -34, 20, -4 }, ConThu = { 40, -14, 10 }, ChiTrai = { 62, 0, -10 } }),
		z2(1, { cao = 0.6, Than = { -56, -12, 8 }, ConThu = { 40, 8, -4 }, ChiTrai = { 26, 0, 0 } }),
		z2(1.4, { cao = 0.7, Than = { -54, -12, 8 }, ConThu = { 40, 8, -4 }, ChiTrai = { 22, 0, 0 } }),
		z2(2, {}),
	},
	BoMom = { -- vươn cổ lên cao, khựng, bổ xuống rồi nằm cúi: lúc đánh
		z2(0, {}),
		z2(0.5, { cao = 2, Than = { -30, 0, 6 }, ConThu = { 50, 0, -6 } }),
		z2(0.88, { cao = 2.6, Than = { -22, 0, 4 }, ConThu = { 58, 0, -4 }, ChiTrai = { 14, 0, -8 }, ChiPhai = { 14, 0, 8 }, Dau = { -46, 0, 12 } }),
		z2(1, { cao = -0.4, Than = { -66, 0, -6 }, ConThu = { 2, 0, 6 }, Dau = { -30, 0, -16 }, ChiTrai = { 30, 0, -12 }, ChiPhai = { 30, 0, 12 } }),
		z2(1.75, { cao = -0.6, Than = { -66, 0, -6 }, ConThu = { 0, 0, 6 }, Dau = { -30, 0, -16 }, ChiTrai = { 32, 0, -12 }, ChiPhai = { 32, 0, 12 } }),
		z2(2, {}),
	},
	XacQuet = { -- xách cái xác quăng ngang: xác duỗi ra trước, tay chân văng theo
		z2(0, {}),
		z2(0.85, { cao = 1.4, Than = { -40, -76, 14 }, ConThu = { 40, 34, -10 }, TayPhai = { 60, 0, 60 }, Sao = { -120, 0, 0 }, TayTrai = { 50, 0, 20 } }),
		z2(1, { cao = 1, Than = { -52, 6, 0 }, ConThu = { 44, 0, 0 }, TayPhai = { 90, 0, 24 }, Sao = { -150, 0, 0 }, ChanTrai = { 60, 0, -20 }, ChanPhai = { 66, 0, -10 } }),
		z2(1.35, { cao = 1.2, Than = { -44, 78, -12 }, ConThu = { 42, -34, 10 }, TayPhai = { 80, 0, -30 }, Sao = { -150, 0, 0 }, ChanTrai = { 40, 0, -40 }, ChanPhai = { 46, 0, -30 } }),
		z2(2, {}),
	},
	ThuLao = {
		z2(0, {}),
		z2(0.85, { cao = -0.6, Than = { -34, 0, 6 }, ConThu = { 54, 0, -6 }, ChiTrai = { -16, 0, -10 }, ChiPhai = { -16, 0, 10 } }),
		z2(1, { cao = 1, Than = { -60, 0, 0 }, ConThu = { 26, 0, 0 }, ChiTrai = { 46, 0, 0 }, ChiPhai = { 10, 0, 0 } }),
		z2(1.45, { cao = 0.8, Than = { -58, 0, 0 }, ConThu = { 26, 0, 0 }, ChiTrai = { 12, 0, 0 }, ChiPhai = { 44, 0, 0 } }),
		z2(2, {}),
	},
	Choang = { { u = 0, cao = -2, Than = { -32, 0, 8 }, Dau = { -24, 0, 12 }, TayPhai = { 50, 0, 10 }, Sao = { -20, 0, 0 }, TayTrai = { 46, 0, -6 }, ChanTrai = { 66, 0, 0 }, ChanPhai = { -36, 0, 0 }, ConThu = { 10, 0, 14 }, ChiTrai = { 24, 0, -14 }, ChiPhai = { 24, 0, 14 } } },
	Gam = { { u = 0, cao = 0.2, Than = { 12, 0, 0 }, Dau = { 20, 0, 0 }, TayPhai = { 120, 0, 40 }, Sao = { -110, 0, 0 }, TayTrai = { 60, 0, -60 }, ConThu = { 30, 0, 0 } } },
	Nga = { { u = 0, cao = -4.2, Than = { -84, 0, 0 }, Dau = { -10, 0, 16 }, TayPhai = { 130, 0, 34 }, Sao = { 20, 0, 30 }, TayTrai = { 126, 0, -30 }, ChanTrai = { -74, 0, 0 }, ChanPhai = { -70, 0, 0 }, ConThu = { 6, 0, 20 }, ChiTrai = { -30, 0, -30 }, ChiPhai = { -30, 0, 30 } } },
}

-- Lão Tướng Ba Binh Khí: Guom, Giao vẽ đứng thẳng như chùy. Mỗi pha một thế đứng: Dung (gươm), Dung2 (giáo), Dung3 (tay không)
local l1 = tu({ Than = { -3, -16, 0 }, Dau = { 0, 14, 0 }, TayPhai = { 14, 0, 12 }, TayTrai = { 16, 0, -12 }, Guom = { -128, 0, 0 } })
local l2 = tu({ Than = { -6, -40, 0 }, Dau = { 2, 36, 0 }, TayPhai = { 26, 0, 18 }, TayTrai = { 58, 0, -6 }, Giao = { -104, 0, 0 } })
local l3 = tu({ Than = { -14, -18, 0 }, Dau = { 8, 14, 0 }, TayPhai = { 64, 0, 26 }, TayTrai = { 78, 0, -22 } })
P.LaoTuong = {
	Dung = { l1(0, {}) },
	Dung2 = { l2(0, { cao = -0.2 }) },
	Dung3 = { l3(0, { cao = -0.4 }) },
	-- hai tay nâng gươm quá đầu, khựng rồi bổ
	GuomBo = {
		l1(0, {}),
		l1(0.55, { cao = 0, Than = { 10, -14, 0 }, Dau = { -6, 10, 0 }, TayPhai = { 150, 0, -4 }, TayTrai = { 130, 0, 22 }, ChanTrai = { 14, 0, 0 }, ChanPhai = { -14, 0, 0 } }),
		l1(0.9, { cao = 0.1, Than = { 16, -14, 0 }, Dau = { -12, 10, 0 }, TayPhai = { 170, 0, -6 }, TayTrai = { 152, 0, 24 }, ChanTrai = { 20, 0, 0 }, ChanPhai = { -20, 0, 0 }, Guom = { -126, 0, 0 } }),
		l1(1, { cao = -0.5, Than = { -26, 12, 0 }, Dau = { 12, -8, 0 }, TayPhai = { 78, 0, -4 }, TayTrai = { 60, 0, 20 }, ChanTrai = { 36, 0, 0 }, ChanPhai = { -34, 0, 0 }, Guom = { -150, 0, 0 } }),
		l1(1.5, { cao = -0.5, Than = { -28, 12, 0 }, Dau = { 14, -8, 0 }, TayPhai = { 74, 0, -4 }, TayTrai = { 54, 0, 18 }, ChanTrai = { 36, 0, 0 }, ChanPhai = { -34, 0, 0 }, Guom = { -148, 0, 0 } }),
		l1(2, {}),
	},
	GuomQuet = { -- từ phải sang trái
		l1(0, {}),
		l1(0.8, { cao = -0.2, Than = { 2, -66, 0 }, Dau = { 0, 50, 0 }, TayPhai = { 88, 0, 52 }, TayTrai = { 56, 0, 4 }, ChanTrai = { 14, 0, 0 }, ChanPhai = { -18, 0, 0 }, Guom = { -150, 0, 0 } }),
		l1(1, { cao = -0.4, Than = { -14, 10, 0 }, Dau = { 0, 0, 0 }, TayPhai = { 84, 0, 10 }, TayTrai = { 0, 0, -34 }, ChanTrai = { 30, 0, 0 }, ChanPhai = { -24, 0, 0 }, Guom = { -166, 0, 0 } }),
		l1(1.35, { cao = -0.4, Than = { -10, 70, 0 }, Dau = { 0, -46, 0 }, TayPhai = { 80, 0, -30 }, TayTrai = { -6, 0, -30 }, ChanTrai = { 28, 0, 0 }, ChanPhai = { -20, 0, 0 }, Guom = { -166, 0, 0 } }),
		l1(2, {}),
	},
	GuomLao = { -- thu gươm bên hông, phóng cả người
		l1(0, {}),
		l1(0.85, { cao = -1, Than = { -26, -34, 0 }, Dau = { 18, 30, 0 }, TayPhai = { 20, 0, 40 }, TayTrai = { 88, 0, 10 }, ChanTrai = { 50, 0, 0 }, ChanPhai = { -44, 0, 0 }, Guom = { -88, 0, 0 } }),
		l1(1, { cao = -0.7, Than = { -40, 16, 0 }, Dau = { 28, -10, 0 }, TayPhai = { 98, 0, 0 }, TayTrai = { -40, 0, -20 }, ChanTrai = { 44, 0, 0 }, ChanPhai = { -50, 0, 0 }, Guom = { -148, 0, 0 } }),
		l1(1.45, { cao = -0.7, Than = { -38, 18, 0 }, Dau = { 26, -10, 0 }, TayPhai = { 98, 0, 0 }, TayTrai = { -36, 0, -20 }, ChanTrai = { 40, 0, 0 }, ChanPhai = { -48, 0, 0 }, Guom = { -150, 0, 0 } }),
		l1(2, {}),
	},
	GiaoDam = { -- kéo giáo về sau hông rồi đâm hết tầm
		l2(0, { cao = -0.2 }),
		l2(0.85, { cao = -0.7, Than = { -8, -62, 0 }, Dau = { 4, 54, 0 }, TayPhai = { -30, 0, 14 }, TayTrai = { 84, 0, 4 }, ChanTrai = { 32, 0, 0 }, ChanPhai = { -32, 0, 0 }, Giao = { -56, 0, 0 } }),
		l2(1, { cao = -0.6, Than = { -28, 24, 0 }, Dau = { 18, -18, 0 }, TayPhai = { 92, 0, -8 }, TayTrai = { -36, 0, -22 }, ChanTrai = { 42, 0, 0 }, ChanPhai = { -44, 0, 0 }, Giao = { -158, 0, 0 } }),
		l2(1.45, { cao = -0.6, Than = { -28, 26, 0 }, Dau = { 18, -20, 0 }, TayPhai = { 90, 0, -8 }, TayTrai = { -32, 0, -22 }, ChanTrai = { 42, 0, 0 }, ChanPhai = { -44, 0, 0 }, Giao = { -156, 0, 0 } }),
		l2(2, { cao = -0.2 }),
	},
	GiaoQuet = {
		l2(0, { cao = -0.2 }),
		l2(0.82, { cao = -0.5, Than = { -6, -80, 0 }, Dau = { 0, 58, 0 }, TayPhai = { 70, 0, 50 }, TayTrai = { 64, 0, 14 }, ChanTrai = { 16, 0, 0 }, ChanPhai = { -20, 0, 0 }, Giao = { -152, 0, 0 } }),
		l2(1, { cao = -0.5, Than = { -10, 8, 0 }, Dau = { 0, 0, 0 }, TayPhai = { 80, 0, 14 }, TayTrai = { 24, 0, -28 }, ChanTrai = { 26, 0, 0 }, ChanPhai = { -20, 0, 0 }, Giao = { -164, 0, 0 } }),
		l2(1.35, { cao = -0.4, Than = { -8, 86, 0 }, Dau = { 0, -52, 0 }, TayPhai = { 78, 0, -14 }, TayTrai = { 4, 0, -40 }, ChanTrai = { 26, 0, 0 }, ChanPhai = { -20, 0, 0 }, Giao = { -162, 0, 0 } }),
		l2(2, { cao = -0.2 }),
	},
	GiaoCam = { -- nhảy lên, chúc mũi giáo cắm xuống
		l2(0, { cao = -0.2 }),
		l2(0.4, { cao = -0.9, Than = { -20, 0, 0 }, Dau = { 6, 0, 0 }, TayPhai = { 50, 0, 10 }, TayTrai = { 50, 0, -10 }, ChanTrai = { 32, 0, 0 }, ChanPhai = { 26, 0, 0 }, Giao = { -100, 0, 0 } }),
		l2(0.87, { cao = 1.6, Than = { 14, 0, 0 }, Dau = { -16, 0, 0 }, TayPhai = { 140, 0, -8 }, TayTrai = { 138, 0, 10 }, ChanTrai = { 36, 0, 0 }, ChanPhai = { 24, 0, 0 }, Giao = { -300, 0, 0 } }),
		l2(1, { cao = -1.1, Than = { -26, 0, 0 }, Dau = { 6, 0, 0 }, TayPhai = { 82, 0, -8 }, TayTrai = { 80, 0, 10 }, ChanTrai = { 54, 0, 0 }, ChanPhai = { -30, 0, 0 }, Giao = { -236, 0, 0 } }),
		l2(1.5, { cao = -1.1, Than = { -28, 0, 0 }, Dau = { 8, 0, 0 }, TayPhai = { 82, 0, -8 }, TayTrai = { 78, 0, 10 }, ChanTrai = { 54, 0, 0 }, ChanPhai = { -30, 0, 0 }, Giao = { -234, 0, 0 } }),
		l2(2, { cao = -0.2 }),
	},
	DamLien = { -- lùi vai phải rồi thụi thẳng
		l3(0, { cao = -0.4 }),
		l3(0.8, { cao = -0.6, Than = { -10, -56, 0 }, Dau = { 4, 46, 0 }, TayPhai = { 20, 0, 44 }, TayTrai = { 88, 0, 0 }, ChanTrai = { 28, 0, 0 }, ChanPhai = { -28, 0, 0 } }),
		l3(1, { cao = -0.6, Than = { -26, 30, 0 }, Dau = { 14, -20, 0 }, TayPhai = { 106, 0, -6 }, TayTrai = { 30, 0, -40 }, ChanTrai = { 38, 0, 0 }, ChanPhai = { -36, 0, 0 } }),
		l3(1.4, { cao = -0.6, Than = { -24, 34, 0 }, Dau = { 12, -24, 0 }, TayPhai = { 100, 0, -10 }, TayTrai = { 36, 0, -40 }, ChanTrai = { 38, 0, 0 }, ChanPhai = { -36, 0, 0 } }),
		l3(2, { cao = -0.4 }),
	},
	Vat = { -- dang rộng hai tay rồi chụp lại, quật xuống
		l3(0, { cao = -0.4 }),
		l3(0.88, { cao = -0.3, Than = { 4, 0, 0 }, Dau = { -4, 0, 0 }, TayPhai = { 80, 0, 74 }, TayTrai = { 80, 0, -74 }, ChanTrai = { 22, 0, -6 }, ChanPhai = { -20, 0, 6 } }),
		l3(1, { cao = -0.7, Than = { -34, 0, 0 }, Dau = { 24, 0, 0 }, TayPhai = { 96, 0, -16 }, TayTrai = { 96, 0, 16 }, ChanTrai = { 34, 0, -8 }, ChanPhai = { -30, 0, 8 } }),
		l3(1.4, { cao = -1, Than = { -54, 20, 0 }, Dau = { 30, 0, 0 }, TayPhai = { 60, 0, -14 }, TayTrai = { 60, 0, 14 }, ChanTrai = { 44, 0, -8 }, ChanPhai = { -36, 0, 8 } }),
		l3(2, { cao = -0.4 }),
	},
	GiamDat = { -- chắp hai nắm đấm giơ cao, nện xuống
		l3(0, { cao = -0.4 }),
		l3(0.87, { cao = 0.7, Than = { 20, 0, 0 }, Dau = { -16, 0, 0 }, TayPhai = { 174, 0, -10 }, TayTrai = { 174, 0, 10 }, ChanTrai = { 16, 0, 0 }, ChanPhai = { -8, 0, 0 } }),
		l3(1, { cao = -1.3, Than = { -50, 0, 0 }, Dau = { 24, 0, 0 }, TayPhai = { 74, 0, -8 }, TayTrai = { 74, 0, 8 }, ChanTrai = { 56, 0, 0 }, ChanPhai = { -34, 0, 0 } }),
		l3(1.5, { cao = -1.3, Than = { -52, 0, 0 }, Dau = { 28, 0, 0 }, TayPhai = { 72, 0, -8 }, TayTrai = { 72, 0, 8 }, ChanTrai = { 56, 0, 0 }, ChanPhai = { -34, 0, 0 } }),
		l3(2, { cao = -0.4 }),
	},
	Choang = { { u = 0, cao = -1.5, Than = { -34, 0, 8 }, Dau = { -28, 0, 12 }, TayPhai = { 40, 0, 6 }, TayTrai = { 20, 0, -6 }, ChanTrai = { 66, 0, 0 }, ChanPhai = { -34, 0, 0 }, Guom = { -94, 0, 0 }, Giao = { -94, 0, 0 } } },
	Gam = { { u = 0, cao = 0.1, Than = { 14, 0, 0 }, Dau = { 18, 0, 0 }, TayPhai = { 60, 0, 70 }, TayTrai = { 50, 0, -70 }, ChanTrai = { 10, 0, 0 }, ChanPhai = { -10, 0, 0 }, Guom = { -90, 0, 0 }, Giao = { -90, 0, 0 } } },
	Nga = { { u = 0, cao = -1.9, Than = { -80, 0, 6 }, Dau = { -16, 0, 0 }, TayPhai = { 130, 0, 26 }, TayTrai = { 124, 0, -30 }, ChanTrai = { -72, 0, 0 }, ChanPhai = { -78, 0, 0 }, Guom = { -178, 0, 0 }, Giao = { -178, 0, 0 } } },
}

-- Chúa Nai Ba Bóng: đao gạc (Gay) vẽ đứng thẳng như chùy. Bóng dùng chung dáng, không có chân. Dáng gốc: docs/map2-quai-boss.md
local cn = tu({ Than = { -3, -8, 0 }, Dau = { 2, 8, 0 }, TayPhai = { 16, 0, 8 }, TayTrai = { 12, 0, -10 }, Gay = { -16, 0, -8 }, Ao = { 0, 0, 0 } })
local laoNai = { -- cụp đầu, chĩa gạc, phóng cả người
	cn(0, {}),
	cn(0.4, { cao = -0.5, Than = { 4, 0, 0 }, Dau = { 6, 0, 0 }, TayPhai = { 20, 0, 24 }, TayTrai = { 24, 0, -26 }, ChanTrai = { 24, 0, 0 }, ChanPhai = { -20, 0, 0 }, Ao = { -4, 0, 0 } }),
	cn(0.86, { cao = -1.3, Than = { -34, 0, 0 }, Dau = { -14, 0, 0 }, TayPhai = { -26, 0, 30 }, TayTrai = { -20, 0, -34 }, Gay = { -40, 0, -8 }, ChanTrai = { 56, 0, 0 }, ChanPhai = { -36, 0, 0 }, Ao = { 8, 0, 0 } }),
	cn(1, { cao = -0.8, Than = { -46, 0, 0 }, Dau = { -18, 0, 0 }, TayPhai = { -50, 0, 22 }, TayTrai = { -46, 0, -24 }, Gay = { -30, 0, -8 }, ChanTrai = { 50, 0, 0 }, ChanPhai = { -54, 0, 0 }, Ao = { -34, 0, 0 } }),
	cn(1.5, { cao = -0.8, Than = { -42, 0, 0 }, Dau = { -14, 0, 0 }, TayPhai = { -44, 0, 22 }, TayTrai = { -40, 0, -24 }, Gay = { -30, 0, -8 }, ChanTrai = { 44, 0, 0 }, ChanPhai = { -48, 0, 0 }, Ao = { -24, 0, 0 } }),
	cn(2, {}),
}
local giamNai = { -- nhấc cao người, giậm xuống, chống đao
	cn(0, {}),
	cn(0.85, { cao = 1.3, Than = { 16, 0, 0 }, Dau = { -12, 0, 0 }, TayPhai = { 146, 0, -6 }, TayTrai = { 120, 0, -20 }, Gay = { -146, 0, 0 }, ChanTrai = { 58, 0, 0 }, ChanPhai = { -8, 0, 0 }, Ao = { -16, 0, 0 } }),
	cn(1, { cao = -1.1, Than = { -26, 0, 0 }, Dau = { 14, 0, 0 }, TayPhai = { 84, 0, -6 }, TayTrai = { 40, 0, -40 }, Gay = { -58, 0, 0 }, ChanTrai = { 50, 0, 0 }, ChanPhai = { -34, 0, 0 }, Ao = { 18, 0, 0 } }),
	cn(1.5, { cao = -1.1, Than = { -28, 0, 0 }, Dau = { 16, 0, 0 }, TayPhai = { 82, 0, -6 }, TayTrai = { 38, 0, -40 }, Gay = { -54, 0, 0 }, ChanTrai = { 50, 0, 0 }, ChanPhai = { -34, 0, 0 }, Ao = { 8, 0, 0 } }),
	cn(2, {}),
}
P.ChuaNaiBaBong = {
	Dung = { cn(0, {}), cn(1, { cao = -0.12, Than = { -5, -8, 0 }, Dau = { 4, 10, 0 }, Ao = { 4, 0, 2 } }), cn(2, {}) },
	DaoQuet = {
		cn(0, {}),
		cn(0.8, { cao = -0.3, Than = { 0, -62, 0 }, Dau = { 0, 50, 0 }, TayPhai = { 86, 0, 54 }, TayTrai = { 50, 0, 6 }, Gay = { -86, 0, 0 }, ChanTrai = { 18, 0, 0 }, ChanPhai = { -20, 0, 0 }, Ao = { -10, 20, 0 } }),
		cn(1, { cao = -0.5, Than = { -16, 10, 0 }, Dau = { 6, 0, 0 }, TayPhai = { 84, 0, 10 }, TayTrai = { 10, 0, -40 }, Gay = { -94, 0, 0 }, ChanTrai = { 32, 0, 0 }, ChanPhai = { -26, 0, 0 }, Ao = { 6, -20, 0 } }),
		cn(1.35, { cao = -0.5, Than = { -12, 74, 0 }, Dau = { 0, -50, 0 }, TayPhai = { 80, 0, -30 }, TayTrai = { 0, 0, -46 }, Gay = { -94, 0, 0 }, ChanTrai = { 30, 0, 0 }, ChanPhai = { -22, 0, 0 }, Ao = { 4, -28, 0 } }),
		cn(2, {}),
	},
	DaoBo = {
		cn(0, {}),
		cn(0.5, { cao = 0.1, Than = { 10, -12, 0 }, Dau = { -6, 10, 0 }, TayPhai = { 150, 0, -4 }, TayTrai = { 130, 0, 16 }, Gay = { -70, 0, 0 }, ChanTrai = { 14, 0, 0 }, ChanPhai = { -14, 0, 0 }, Ao = { -10, 0, 0 } }),
		cn(0.9, { cao = 0.2, Than = { 16, -14, 0 }, Dau = { -10, 10, 0 }, TayPhai = { 168, 0, -6 }, TayTrai = { 150, 0, 18 }, Gay = { -62, 0, 0 }, ChanTrai = { 20, 0, 0 }, ChanPhai = { -20, 0, 0 }, Ao = { -14, 0, 0 } }),
		cn(1, { cao = -0.7, Than = { -28, 14, 0 }, Dau = { 14, -10, 0 }, TayPhai = { 78, 0, -4 }, TayTrai = { 60, 0, 14 }, Gay = { -84, 0, 0 }, ChanTrai = { 38, 0, 0 }, ChanPhai = { -34, 0, 0 }, Ao = { 16, 0, 0 } }),
		cn(1.5, { cao = -0.7, Than = { -30, 14, 0 }, Dau = { 16, -10, 0 }, TayPhai = { 74, 0, -4 }, TayTrai = { 54, 0, 12 }, Gay = { -82, 0, 0 }, ChanTrai = { 38, 0, 0 }, ChanPhai = { -34, 0, 0 }, Ao = { 6, 0, 0 } }),
		cn(2, {}),
	},
	GiamGac = giamNai, BongGac = giamNai,
	NaiLao = laoNai, BaLao = laoNai, BongLao = laoNai,
	Choang = { cn(0, { cao = -2.4, Than = { -30, 0, 8 }, Dau = { -24, 0, 10 }, TayPhai = { 40, 0, 6 }, TayTrai = { 22, 0, -8 }, Gay = { -20, 0, 0 }, ChanTrai = { 74, 0, 0 }, ChanPhai = { -40, 0, 0 }, Ao = { 10, 0, 0 } }) },
	-- dang rộng hai tay: dáng Tach của bên vẽ
	Gam = { cn(0, { cao = 0.3, Than = { 8, 0, 0 }, Dau = { 12, 0, 0 }, TayTrai = { 40, 0, -88 }, TayPhai = { 40, 0, 84 }, Gay = { -40, 0, -84 }, ChanTrai = { 8, 0, 0 }, ChanPhai = { -8, 0, 0 }, Ao = { -10, 0, 0 } }) },
	Nga = { cn(0, { cao = -4.2, Than = { -78, 0, 6 }, Dau = { -10, 0, 0 }, TayPhai = { 120, 0, 26 }, TayTrai = { 118, 0, -30 }, Gay = { -150, 0, 0 }, ChanTrai = { -60, 0, 0 }, ChanPhai = { -66, 0, 0 }, Ao = { 0, 0, 0 } }) },
}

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
-- Cặp Chó Xích: mỗi con một thân này. Than x âm = chúi đầu, Dau x dương = ngẩng, Ham x ÂM = há mồm, Duoi x âm = vểnh. Chân x dương = đưa ra trước
P.CapChoXich = {
	Dung = {
		{ u = 0, Than = { -4, 0, 0 }, Dau = { -6, 0, 0 }, Ham = { -6, 0, 0 }, Duoi = { 24, 0, 0 } },
		{ u = 1, cao = -0.15, Than = { -6, 0, 0 }, Dau = { -10, 6, 0 }, Ham = { -14, 0, 0 }, Duoi = { 30, 10, 0 } },
		{ u = 2, Than = { -4, 0, 0 }, Dau = { -6, 0, 0 }, Ham = { -6, 0, 0 }, Duoi = { 24, 0, 0 } },
	},
	-- rụt cổ, há mồm, rồi thọc đầu tới táp
	Ngoam = {
		{ u = 0, Dau = { -6, 0, 0 }, Ham = { -6, 0, 0 } },
		{ u = 0.5, cao = -0.4, Than = { 8, -14, 0 }, Dau = { 22, -18, 10 }, Ham = { -40, 0, 0 }, Duoi = { -10, 0, 0 }, ChanTT = { 28, 0, 0 }, ChanTP = { 28, 0, 0 }, ChanST = { 28, 0, 0 }, ChanSP = { 28, 0, 0 } },
		{ u = 0.88, cao = -0.52, Than = { 11, -18, 0 }, Dau = { 28, -22, 12 }, Ham = { -48, 0, 0 }, Duoi = { -16, 0, 0 }, ChanTT = { 32, 0, 0 }, ChanTP = { 32, 0, 0 }, ChanST = { 32, 0, 0 }, ChanSP = { 32, 0, 0 } },
		{ u = 1, cao = -0.12, Than = { -12, 10, 0 }, Dau = { -8, 10, -8 }, Ham = { -4, 0, 0 }, Duoi = { 10, 0, 0 }, ChanTT = { 26, 0, 0 }, ChanTP = { 14, 0, 0 } },
		{ u = 1.4, Than = { -10, 16, 0 }, Dau = { -4, 20, -16 }, Ham = { -2, 0, 0 }, Duoi = { 10, 0, 0 }, ChanTT = { 22, 0, 0 } },
		{ u = 2, Than = { -4, 0, 0 }, Dau = { -6, 0, 0 }, Ham = { -6, 0, 0 }, Duoi = { 24, 0, 0 } },
	},
	-- hất đầu sang bên kia rồi táp ngược lại
	NgoamNua = {
		{ u = 0, Than = { -10, 16, 0 }, Dau = { -4, 20, -16 }, Ham = { -4, 0, 0 } },
		{ u = 0.6, cao = -0.35, Than = { 6, 26, 0 }, Dau = { 16, 34, -14 }, Ham = { -40, 0, 0 }, Duoi = { -10, -20, 0 }, ChanTT = { 26, 0, 0 }, ChanTP = { 26, 0, 0 }, ChanST = { 27, 0, 0 }, ChanSP = { 27, 0, 0 } },
		{ u = 0.88, cao = -0.4, Than = { 8, 30, 0 }, Dau = { 20, 38, -16 }, Ham = { -48, 0, 0 }, Duoi = { -14, -24, 0 }, ChanTT = { 28, 0, 0 }, ChanTP = { 28, 0, 0 }, ChanST = { 29, 0, 0 }, ChanSP = { 29, 0, 0 } },
		{ u = 1, Than = { -12, -10, 0 }, Dau = { -8, -14, 10 }, Ham = { -4, 0, 0 }, ChanTP = { 26, 0, 0 } },
		{ u = 1.4, Than = { -10, -20, 0 }, Dau = { -4, -28, 16 }, Ham = { -2, 0, 0 }, ChanTP = { 20, 0, 0 } },
		{ u = 2, Than = { -4, 0, 0 }, Dau = { -6, 0, 0 }, Ham = { -6, 0, 0 }, Duoi = { 24, 0, 0 } },
	},
	-- rạp ngực xuống đất, mông nhổng lên, rồi phóng cả người
	Vo = {
		{ u = 0, Dau = { -6, 0, 0 }, Ham = { -6, 0, 0 } },
		{ u = 0.55, cao = -0.62, Than = { -20, 0, 0 }, Dau = { 30, 0, 0 }, Ham = { -14, 0, 0 }, Duoi = { -30, 0, 0 }, ChanTT = { 36, 0, 0 }, ChanTP = { 36, 0, 0 }, ChanST = { 34, 0, 0 }, ChanSP = { 34, 0, 0 } },
		{ u = 0.92, cao = -0.82, Than = { -24, 0, 0 }, Dau = { 37, 0, 0 }, Ham = { -24, 0, 0 }, Duoi = { -40, 0, 0 }, ChanTT = { 41, 0, 0 }, ChanTP = { 41, 0, 0 }, ChanST = { 39, 0, 0 }, ChanSP = { 39, 0, 0 } },
		{ u = 1, cao = 1.2, Than = { 10, 0, 0 }, Dau = { 4, 0, 0 }, Ham = { -46, 0, 0 }, Duoi = { 0, 0, 0 }, ChanTT = { 78, 0, 0 }, ChanTP = { 70, 0, 0 }, ChanST = { -60, 0, 0 }, ChanSP = { -52, 0, 0 } },
		{ u = 1.3, cao = 0.8, Than = { -6, 0, 0 }, Dau = { 0, 0, 0 }, Ham = { -40, 0, 0 }, Duoi = { 6, 0, 0 }, ChanTT = { 50, 0, 0 }, ChanTP = { 44, 0, 0 }, ChanST = { -30, 0, 0 }, ChanSP = { -24, 0, 0 } },
		{ u = 1.6, cao = -0.6, Than = { -14, 0, 0 }, Dau = { 6, 0, 0 }, Ham = { -10, 0, 0 }, ChanTT = { 35, 0, 0 }, ChanTP = { 35, 0, 0 }, ChanST = { 34, 0, 0 }, ChanSP = { 34, 0, 0 } },
		{ u = 2, Than = { -4, 0, 0 }, Dau = { -6, 0, 0 }, Ham = { -6, 0, 0 }, Duoi = { 24, 0, 0 } },
	},
	-- hai con cùng ghì chân kéo lùi, rồi hất cổ một cái
	GiatXich = {
		{ u = 0, Dau = { -6, 0, 0 } },
		{ u = 0.5, cao = -0.6, Than = { 9, 0, 6 }, Dau = { -20, 0, 14 }, Ham = { -4, 0, 0 }, Duoi = { -20, 0, 0 }, ChanTT = { 37, 0, 0 }, ChanTP = { 37, 0, 0 }, ChanST = { 34, 0, 0 }, ChanSP = { 34, 0, 0 } },
		{ u = 0.9, cao = -0.8, Than = { 13, 0, 8 }, Dau = { -28, 0, 18 }, Ham = { -4, 0, 0 }, Duoi = { -30, 0, 0 }, ChanTT = { 41, 0, 0 }, ChanTP = { 41, 0, 0 }, ChanST = { 39, 0, 0 }, ChanSP = { 39, 0, 0 } },
		{ u = 1, cao = 0, Than = { 16, 0, -8 }, Dau = { 40, 0, -16 }, Ham = { -36, 0, 0 }, Duoi = { 10, 0, 0 }, ChanTT = { 20, 0, 0 }, ChanTP = { 20, 0, 0 } },
		{ u = 1.4, Than = { 8, 0, -4 }, Dau = { 26, 0, -8 }, Ham = { -24, 0, 0 }, ChanTT = { 10, 0, 0 } },
		{ u = 2, Than = { -4, 0, 0 }, Dau = { -6, 0, 0 }, Ham = { -6, 0, 0 }, Duoi = { 24, 0, 0 } },
	},
	-- con còn lại quật đầu xích quanh người
	QuayXich = {
		{ u = 0, Dau = { -6, 0, 0 } },
		{ u = 0.45, cao = -0.4, Than = { 4, -30, 0 }, Dau = { 14, -40, -20 }, Ham = { -10, 0, 0 }, Duoi = { -20, 30, 0 }, ChanTT = { 27, 0, 0 }, ChanTP = { 27, 0, 0 }, ChanST = { 28, 0, 0 }, ChanSP = { 28, 0, 0 } },
		{ u = 0.88, cao = -0.45, Than = { 6, 34, 0 }, Dau = { 18, 44, 22 }, Ham = { -24, 0, 0 }, Duoi = { -20, -30, 0 }, ChanTT = { 29, 0, 0 }, ChanTP = { 29, 0, 0 }, ChanST = { 30, 0, 0 }, ChanSP = { 30, 0, 0 } },
		{ u = 1, cao = 0, Than = { -4, -34, 0 }, Dau = { 6, -46, -20 }, Ham = { -40, 0, 0 }, Duoi = { 0, 30, 0 } },
		{ u = 1.4, Than = { -6, -10, 0 }, Dau = { -10, -20, 0 }, Ham = { -26, 0, 0 } },
		{ u = 2, Than = { -4, 0, 0 }, Dau = { -6, 0, 0 }, Ham = { -6, 0, 0 }, Duoi = { 24, 0, 0 } },
	},
	Choang = { { u = 0, cao = -1.55, Than = { -6, 0, 7 }, Dau = { -24, 0, 12 }, Ham = { -20, 0, 0 }, Duoi = { 44, 0, 0 }, ChanTT = { 60, 0, 0 }, ChanTP = { 56, 0, 0 }, ChanST = { 58, 0, 0 }, ChanSP = { 62, 0, 0 } } },
	Gam = { { u = 0, cao = -0.1, Than = { 12, 0, 0 }, Dau = { 34, 0, 0 }, Ham = { -44, 0, 0 }, Duoi = { -30, 0, 0 }, ChanTT = { 16, 0, 0 }, ChanTP = { 22, 0, 0 }, ChanST = { -8, 0, 0 }, ChanSP = { -4, 0, 0 } } },
	Nga = { { u = 0, cao = -2.6, Than = { 0, 0, 82 }, Dau = { -16, -15, 0 }, Ham = { -24, 0, 0 }, Duoi = { 30, 0, 0 }, ChanTT = { 60, 0, 78 }, ChanTP = { 40, 0, 78 }, ChanST = { -44, 0, 78 }, ChanSP = { -24, 0, 78 } } },
}

-- Mẹ Đầm Lầy. Nửa dưới lẫn vào ụ bùn (Goc). Tay buông thẳng xuống, Cang là từ khuỷu trở đi
local ME = { Than = { -10, 0, 0 }, Dau = { 8, 0, 0 }, TayPhai = { 34, 0, 20 }, CangPhai = { 34, 0, -8 }, TayTrai = { 28, 0, -24 }, CangTrai = { 42, 0, 8 } }
local function me(u: number, k)
	local out = table.clone(ME)
	for name, v in k do out[name] = v end
	out.u = u
	return out
end
P.MeDamLay = {
	Dung = {
		me(0, {}),
		me(1, { cao = 0.3, Than = { -14, 4, 0 }, Dau = { 12, -6, 6 }, TayPhai = { 40, 0, 24 }, TayTrai = { 24, 0, -20 } }),
		me(2, {}),
	},
	-- tay phải vung hẳn ra sau rồi quạt ngang trước mặt
	QuatTay = {
		me(0, {}),
		me(0.45, { Than = { 2, -46, -4 }, Dau = { 4, 36, 0 }, TayPhai = { 64, 0, 78 }, CangPhai = { 20, 0, 0 }, TayTrai = { 60, 0, 4 }, CangTrai = { 60, 0, 0 } }),
		me(0.87, { Than = { 4, -62, -6 }, Dau = { 6, 50, 0 }, TayPhai = { 70, 0, 92 }, CangPhai = { 12, 0, 0 }, TayTrai = { 70, 0, 8 }, CangTrai = { 70, 0, 0 } }),
		me(1, { Than = { -20, 0, 0 }, TayPhai = { 76, 0, 22 }, CangPhai = { 6, 0, 0 }, TayTrai = { 20, 0, -40 } }),
		me(1.3, { Than = { -18, 56, 6 }, Dau = { 10, -36, 0 }, TayPhai = { 72, 0, -6 }, CangPhai = { 20, 0, 0 }, TayTrai = { 0, 0, -56 } }),
		me(2, {}),
	},
	VaNguoc = {
		me(0, { Than = { -18, 50, 6 }, TayPhai = { 72, 0, -6 } }),
		me(0.6, { Than = { 2, 58, 4 }, Dau = { 6, -46, 0 }, TayTrai = { 68, 0, -84 }, CangTrai = { 16, 0, 0 }, TayPhai = { 60, 0, -4 }, CangPhai = { 60, 0, 0 } }),
		me(0.88, { Than = { 4, 66, 6 }, Dau = { 6, -52, 0 }, TayTrai = { 72, 0, -94 }, CangTrai = { 10, 0, 0 }, TayPhai = { 66, 0, -6 }, CangPhai = { 66, 0, 0 } }),
		me(1, { Than = { -20, 0, 0 }, TayTrai = { 76, 0, -22 }, CangTrai = { 6, 0, 0 }, TayPhai = { 20, 0, 40 } }),
		me(1.3, { Than = { -18, -56, -6 }, Dau = { 10, 36, 0 }, TayTrai = { 72, 0, 6 }, CangTrai = { 20, 0, 0 }, TayPhai = { 0, 0, 56 } }),
		me(2, {}),
	},
	-- nhổm cao, hai tay chắp trên đầu, nện xuống
	DapBun = {
		me(0, {}),
		me(0.5, { cao = 0.6, Than = { 14, 0, 0 }, Dau = { 14, 0, 0 }, TayPhai = { 152, 0, -4 }, CangPhai = { 26, 0, 0 }, TayTrai = { 152, 0, 4 }, CangTrai = { 26, 0, 0 } }),
		me(0.88, { cao = 1.1, Than = { 20, 0, 0 }, Dau = { 18, 0, 0 }, TayPhai = { 170, 0, -6 }, CangPhai = { 14, 0, 0 }, TayTrai = { 170, 0, 6 }, CangTrai = { 14, 0, 0 } }),
		me(1, { cao = -0.6, Than = { -40, 0, 0 }, Dau = { 26, 0, 0 }, TayPhai = { 88, 0, 6 }, CangPhai = { 6, 0, 0 }, TayTrai = { 88, 0, -6 }, CangTrai = { 6, 0, 0 } }),
		me(1.4, { cao = -0.6, Than = { -38, 0, 0 }, Dau = { 24, 0, 0 }, TayPhai = { 87, 0, 10 }, CangPhai = { 8, 0, 0 }, TayTrai = { 87, 0, -10 }, CangTrai = { 8, 0, 0 } }),
		me(2, {}),
	},
	-- hai tay dang rộng sát đất, gom bùn, rồi hất tung ra bốn phía
	SongBun = {
		me(0, {}),
		me(0.55, { cao = -1.2, Than = { -24, 0, 0 }, Dau = { 26, 0, 0 }, TayPhai = { 30, 0, 74 }, CangPhai = { 10, 0, -40 }, TayTrai = { 30, 0, -74 }, CangTrai = { 10, 0, 40 } }),
		me(0.88, { cao = -1.7, Than = { -30, 0, 0 }, Dau = { 30, 0, 0 }, TayPhai = { 44, 0, 60 }, CangPhai = { 10, 0, -50 }, TayTrai = { 44, 0, -60 }, CangTrai = { 10, 0, 50 } }),
		me(1, { cao = 1, Than = { 12, 0, 0 }, Dau = { 20, 0, 0 }, TayPhai = { 60, 0, 104 }, CangPhai = { 0, 0, 10 }, TayTrai = { 60, 0, -104 }, CangTrai = { 0, 0, -10 } }),
		me(1.4, { cao = 0.6, Than = { 8, 0, 0 }, Dau = { 16, 0, 0 }, TayPhai = { 50, 0, 90 }, CangPhai = { 0, 0, 14 }, TayTrai = { 50, 0, -90 }, CangTrai = { 0, 0, -14 } }),
		me(2, {}),
	},
	-- ngửa cổ hít sâu, hai tay ôm bụng, rồi chúi ra phun
	PhunDoc = {
		me(0, {}),
		me(0.55, { cao = 0.5, Than = { 18, 0, 0 }, Dau = { 40, 0, 0 }, TayPhai = { -8, 0, 12 }, CangPhai = { 74, 0, -46 }, TayTrai = { -8, 0, -12 }, CangTrai = { 74, 0, 46 } }),
		me(0.9, { cao = 0.8, Than = { 24, 0, 0 }, Dau = { 48, 0, 0 }, TayPhai = { -14, 0, 16 }, CangPhai = { 80, 0, -54 }, TayTrai = { -14, 0, -16 }, CangTrai = { 80, 0, 54 } }),
		me(1, { Than = { -34, 0, 0 }, Dau = { 14, 0, 0 }, TayPhai = { -10, 0, 50 }, CangPhai = { 20, 0, 0 }, TayTrai = { -10, 0, -50 }, CangTrai = { 20, 0, 0 } }),
		me(1.4, { Than = { -30, 0, 0 }, Dau = { 12, 0, 0 }, TayPhai = { -6, 0, 46 }, CangPhai = { 20, 0, 0 }, TayTrai = { -6, 0, -46 }, CangTrai = { 20, 0, 0 } }),
		me(2, {}),
	},
	-- hai tay từ từ nâng nước lên, rồi úp xuống
	DangNuoc = {
		me(0, {}),
		me(0.4, { Than = { -16, 0, 0 }, Dau = { 0, 0, 0 }, TayPhai = { 40, 0, 40 }, CangPhai = { 20, 0, 0 }, TayTrai = { 40, 0, -40 }, CangTrai = { 20, 0, 0 } }),
		me(0.9, { cao = 1, Than = { 12, 0, 0 }, Dau = { 26, 0, 0 }, TayPhai = { 138, 0, 54 }, CangPhai = { 24, 0, 0 }, TayTrai = { 138, 0, -54 }, CangTrai = { 24, 0, 0 } }),
		me(1, { cao = -0.4, Than = { -18, 0, 0 }, Dau = { 0, 0, 0 }, TayPhai = { 60, 0, 44 }, CangPhai = { 0, 0, 0 }, TayTrai = { 60, 0, -44 }, CangTrai = { 0, 0, 0 } }),
		me(1.4, { Than = { -16, 0, 0 }, TayPhai = { 54, 0, 40 }, CangPhai = { 6, 0, 0 }, TayTrai = { 54, 0, -40 }, CangTrai = { 6, 0, 0 } }),
		me(2, {}),
	},
	Choang = { { u = 0, cao = -0.8, Than = { -40, 0, 8 }, Dau = { -14, 0, 16 }, TayPhai = { 84, 0, 22 }, CangPhai = { 14, 0, 0 }, TayTrai = { 92, 0, -16 }, CangTrai = { 10, 0, 0 } } },
	Gam = { { u = 0, cao = 1, Than = { 14, 0, 0 }, Dau = { 34, 0, 0 }, TayPhai = { 70, 0, 92 }, CangPhai = { 40, 0, 0 }, TayTrai = { 70, 0, -92 }, CangTrai = { 40, 0, 0 } } },
	Nga = { { u = 0, cao = -2, Than = { -72, 0, 10 }, Dau = { 22, 0, 20 }, TayPhai = { 138, 0, 40 }, CangPhai = { 26, 0, 0 }, TayTrai = { 150, 0, -30 }, CangTrai = { 10, 0, 0 } } },
}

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
	-- lộn né: u = 1 là lộn xong một vòng
	dodge = {
		{ u = 0, Root = { 0, 0, 0 }, Waist = { -40, 0, 0 }, Neck = { -20, 0, 0 }, RightShoulder = { 70, 0, 0 }, LeftShoulder = { 70, 0, 0 } },
		{ u = 1, Root = { -360, 0, 0 }, Waist = { -40, 0, 0 }, Neck = { -20, 0, 0 }, RightShoulder = { 70, 0, 0 }, LeftShoulder = { 70, 0, 0 } },
	},
	-- nhân vật: shot giương cung (cung ở tay trái), skill_<tên>, ult_<tên>
	shot = {
		{ u = 0, LeftShoulder = { 60, 0, 10 }, RightShoulder = { 70, 0, -20 }, RightElbow = { 60, 0, 0 }, Waist = { 0, -30, 0 } },
		{ u = 0.7, LeftShoulder = { 90, 0, -34 }, LeftElbow = { 0, 0, 0 }, RightShoulder = { 84, 0, 44 }, RightElbow = { 118, 0, 0 }, Waist = { 0, -46, 0 }, Neck = { 0, 40, 0 } },
		{ u = 1, LeftShoulder = { 90, 0, -36 }, LeftElbow = { 0, 0, 0 }, RightShoulder = { 80, 0, 58 }, RightElbow = { 96, 0, 0 }, Waist = { 0, -48, 0 }, Neck = { 0, 42, 0 } },
		{ u = 2, LeftShoulder = { 58, 0, -10 }, RightShoulder = { 40, 0, 20 }, RightElbow = { 30, 0, 0 }, Waist = { 0, -20, 0 } },
	},
	skill_TienPhong = { -- ôm nhấc lên rồi quật xuống
		{ u = 0, LeftShoulder = { 50, 0, -30 }, RightShoulder = { 50, 0, 30 }, Waist = { -20, 0, 0 } },
		{ u = 0.55, LeftShoulder = { 176, 0, 18 }, RightShoulder = { 176, 0, -18 }, Waist = { 26, 0, 0 }, Neck = { 18, 0, 0 } },
		{ u = 1, LeftShoulder = { 46, 0, 12 }, RightShoulder = { 46, 0, -12 }, Waist = { -56, 0, 0 }, LeftHip = { 34, 0, 0 }, LeftKnee = { -46, 0, 0 } },
		{ u = 2, LeftShoulder = { 16, 0, 0 }, RightShoulder = { 16, 0, 0 }, Waist = { -14, 0, 0 } },
	},
	ult_TienPhong = { -- giơ hai tay, đấm xuống đất
		{ u = 0, LeftShoulder = { 60, 0, -20 }, RightShoulder = { 60, 0, 20 } },
		{ u = 0.6, LeftShoulder = { 170, 0, -24 }, RightShoulder = { 170, 0, 24 }, Waist = { 20, 0, 0 } },
		{ u = 1, LeftShoulder = { 30, 0, 26 }, RightShoulder = { 30, 0, -26 }, Waist = { -48, 0, 0 }, LeftHip = { 40, 0, 0 }, LeftKnee = { -60, 0, 0 } },
		{ u = 2, LeftShoulder = { 20, 0, 40 }, RightShoulder = { 20, 0, -40 }, Waist = { 0, 0, 0 } },
	},
	skill_ThoSan = { -- cúi xuống căng dây
		{ u = 0, LeftShoulder = { 40, 0, -20 }, RightShoulder = { 40, 0, 20 }, Waist = { -20, 0, 0 } },
		{ u = 1, LeftShoulder = { 56, 0, -44 }, RightShoulder = { 56, 0, 44 }, Waist = { -52, 0, 0 }, LeftHip = { 50, 0, 0 }, LeftKnee = { -70, 0, 0 } },
		{ u = 2, LeftShoulder = { 20, 0, 0 }, RightShoulder = { 20, 0, 0 }, Waist = { -6, 0, 0 } },
	},
	ult_ThoSan = { -- giương cung lên trời
		{ u = 0, LeftShoulder = { 90, 0, 0 }, RightShoulder = { 80, 0, 20 }, RightElbow = { 60, 0, 0 } },
		{ u = 0.7, LeftShoulder = { 158, 0, -14 }, RightShoulder = { 128, 0, 34 }, RightElbow = { 112, 0, 0 }, Waist = { 22, -18, 0 }, Neck = { 28, 0, 0 } },
		{ u = 1, LeftShoulder = { 160, 0, -14 }, RightShoulder = { 118, 0, 52 }, RightElbow = { 90, 0, 0 }, Waist = { 24, -18, 0 }, Neck = { 28, 0, 0 } },
		{ u = 2, LeftShoulder = { 40, 0, 0 }, RightShoulder = { 30, 0, 0 } },
	},
	skill_ThoKhacAn = { -- ấn lòng bàn tay xuống
		{ u = 0, LeftShoulder = { 80, 0, 10 }, LeftElbow = { 70, 0, 0 } },
		{ u = 0.5, LeftShoulder = { 140, 0, -14 }, LeftElbow = { 40, 0, 0 }, Waist = { 10, 14, 0 } },
		{ u = 1, LeftShoulder = { 66, 0, 10 }, LeftElbow = { 0, 0, 0 }, Waist = { -28, -10, 0 } },
		{ u = 2, LeftShoulder = { 20, 0, 0 }, Waist = { 0, 0, 0 } },
	},
	ult_ThoKhacAn = { -- khép hai tay rồi bung ra
		{ u = 0, LeftShoulder = { 80, 0, 30 }, RightShoulder = { 80, 0, -30 } },
		{ u = 0.7, LeftShoulder = { 96, 0, 44 }, RightShoulder = { 96, 0, -44 }, LeftElbow = { 60, 0, 0 }, RightElbow = { 60, 0, 0 }, Waist = { -18, 0, 0 } },
		{ u = 1, LeftShoulder = { 100, 0, -76 }, RightShoulder = { 100, 0, 76 }, Waist = { 20, 0, 0 }, Neck = { 14, 0, 0 } },
		{ u = 2, LeftShoulder = { 30, 0, -20 }, RightShoulder = { 30, 0, 20 } },
	},
	skill_KichSi = { -- vuốt tay qua mặt
		{ u = 0, LeftShoulder = { 110, 0, 30 }, LeftElbow = { 100, 0, 0 } },
		{ u = 1, LeftShoulder = { 130, 0, 34 }, LeftElbow = { 116, 0, 0 }, Neck = { -14, 16, 0 } },
		{ u = 2, LeftShoulder = { 40, 0, -50 }, Neck = { 0, 0, 0 } },
	},
	ult_KichSi = { -- cúi chào rồi dang tay
		{ u = 0, RightShoulder = { 40, 0, 40 }, LeftShoulder = { 30, 0, 20 }, LeftElbow = { 80, 0, 0 } },
		{ u = 0.6, RightShoulder = { 20, 0, 84 }, LeftShoulder = { 46, 0, 34 }, LeftElbow = { 100, 0, 0 }, Waist = { -46, 0, 0 }, Neck = { -20, 0, 0 } },
		{ u = 1, RightShoulder = { 96, 0, 88 }, LeftShoulder = { 96, 0, -88 }, Waist = { 18, 0, 0 }, Neck = { 16, 0, 0 } },
		{ u = 2, RightShoulder = { 40, 0, 30 }, LeftShoulder = { 30, 0, -30 } },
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
