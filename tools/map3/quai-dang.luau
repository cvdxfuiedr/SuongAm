-- Dáng đề xuất cho quái và boss Map 3, luật góc như Poses.luau của game (độ): tay chân x dương = ra trước; thân, đầu x âm = ngả ra trước; cao = nhấc cả người.
local CHA = {NGUOI = {Dau="Than",TayTrai="Than",TayPhai="Than",VuKhi="TayPhai"}, THU = {Dau="Than",ChanTT="Than",ChanTP="Than",ChanST="Than",ChanSP="Than",Duoi="Than"},
	CuaMangMo = {Dau="Than",ChanTT="Than",ChanTP="Than",ChanST="Than",ChanSP="Than",CangTrai="Than",CangPhai="Than"},
	MuLuoiChim = {Dau="Than",TayTrai="Than",TayPhai="Than",VuKhi="TayPhai",SaoTrai="Than",SaoPhai="Than"},
	CaNuotChuong = {Dau="Than",Ham="Dau",Chuong="Than",ChanTT="Than",ChanTP="Than",ChanST="Than",ChanSP="Than",Duoi="Than"},
	LaoLaiDoChim = {Dau="Than",Ao="Than",TayTrai="Than",TayPhai="Than",Sao="TayPhai",ConThu="Than",ChiTrai="ConThu",ChiPhai="ConThu"},
	MeDamLay = {Dau="Than",TayTrai="Than",CangTrai="TayTrai",TayPhai="Than",CangPhai="TayPhai"}}
local DANG = {
	XaThu = {Dung={TayPhai={38,0,0},TayTrai={50,0,14},VuKhi={-62,0,0}}, Ban={cao=-0.2,Than={-8,-16,0},Dau={2,16,0},TayPhai={96,0,-4},TayTrai={90,0,26},ChanTrai={20,0,0},ChanPhai={-20,0,0},VuKhi={-88,0,0}}},
	DiaBun = {Dung={}, Lan={cao=-2.6}, Phong={cao=0.5,Than={26,0,0},Dau={-34,0,0},Duoi={-30,16,0}}},
	KeThoiPhiTieu = {Dung={Than={-6,0,0},Dau={6,0,0},TayPhai={36,0,4},TayTrai={24,0,-8},VuKhi={-66,0,-4}}, Thoi={cao=-0.35,Than={-10,0,0},Dau={8,0,0},TayPhai={118,0,-23},TayTrai={104,0,34},VuKhi={-112,0,23},ChanTrai={30,0,0},ChanPhai={-26,0,0}}},
	NamDiBo = {Dung={TayTrai={12,0,-6},TayPhai={18,0,8}}, Vung={cao=-0.1,Than={-16,14,0},Dau={8,-10,0},TayTrai={-20,0,-36},TayPhai={112,0,-10},ChanTrai={30,0,0},ChanPhai={-24,0,0}}},
	KeGiuCong = {Dung={TayPhai={20,0,8},VuKhi={-20,0,-8},TayTrai={16,0,-8}}, Van={cao=-0.3,Than={-14,-24,0},Dau={6,18,0},TayPhai={92,0,-6},VuKhi={-150,0,0},TayTrai={78,0,24},ChanTrai={28,0,0},ChanPhai={-24,0,0}}},
	NguoiChetDuoi = {Dung={Than={-12,0,4},Dau={-6,0,8},TayTrai={18,0,-6},TayPhai={14,0,6}}, Nam={cao=-2.15,Than={-84,0,0},Dau={8,0,0},TayTrai={165,0,-24},TayPhai={150,0,34},ChanTrai={-84,0,-8},ChanPhai={-80,0,8}}, Vo={cao=-0.3,Than={-26,10,0},Dau={22,-8,0},TayTrai={104,0,-10},TayPhai={122,0,6},ChanTrai={38,0,0},ChanPhai={-30,0,0}}},
	CuaMangMo = {Dung={}, An={cao=-1.05,Dau={-6,0,0},CangTrai={-10,30,0},CangPhai={-10,-30,0}}, Kep={cao=0.35,Than={10,0,0},Dau={8,0,0},CangTrai={26,-26,0},CangPhai={44,14,0},ChanTT={0,14,8},ChanTP={0,-14,-8}}},
	LinhCheoThuyen = {Dung={TayPhai={18,0,8},VuKhi={-18,0,-8},TayTrai={14,0,-8}}, Quet={cao=-0.3,Than={-10,-46,0},Dau={4,34,0},TayPhai={70,0,46},VuKhi={-142,0,0},TayTrai={76,0,20},ChanTrai={28,0,0},ChanPhai={-24,0,0}}},
}
DANG.KhongLoDa = {Dung={TayTrai={6,0,-4},TayPhai={6,0,4}}, Nen={cao=0.5,Than={26,0,0},Dau={-16,0,0},TayPhai={178,0,-8},TayTrai={178,0,8},ChanTrai={12,0,0}}, Quet={cao=-0.6,Than={-14,10,0},TayPhai={84,0,26},TayTrai={10,0,-30},ChanTrai={24,0,0}}}
DANG.CanhMoDen = {Dung={TayPhai={20,0,6},TayTrai={14,0,-8},VuKhi={-20,0,-6}}, Roi={cao=0.4,Than={14,0,0},Dau={22,0,0},TayPhai={166,0,14},TayTrai={156,0,-26},VuKhi={-180,0,0}}, Quat={cao=-0.3,Than={-10,10,0},TayPhai={78,0,14},TayTrai={10,0,-30},ChanTrai={22,0,0},ChanPhai={-16,0,0},VuKhi={-162,0,0}}}
DANG.MuLuoiChim = {Dung={TayPhai={16,0,6},VuKhi={-16,0,-6},TayTrai={20,0,-6}}, Quang={cao=0.2,Than={14,-26,0},Dau={-4,22,0},TayTrai={128,0,-20},TayPhai={50,0,30},VuKhi={-60,0,-20},SaoTrai={-16,0,10},SaoPhai={-16,0,-10},ChanTrai={20,0,0},ChanPhai={-16,0,0}}, GaySao={Than={-18,0,6},Dau={10,0,-8},TayPhai={40,0,10},VuKhi={-20,0,-10},TayTrai={60,0,10},ChanTrai={18,0,0},an={SaoTrai=true}}}
DANG.CaNuotChuong = {Dung={}, Nuot={cao=0.2,Than={8,0,0},Dau={26,0,0},Ham={-52,0,0},Chuong={-14,0,8},ChanTT={16,0,0},ChanTP={-10,0,0},Duoi={-14,18,0}}, ChuongKeu={cao=-0.7,Than={0,0,10},Dau={-16,14,8},Ham={-24,0,0},Chuong={6,0,-26},ChanTT={0,20,0},ChanTP={0,-26,0},Duoi={-20,-24,0}}}
DANG.ThoLanNang = {Dung={TayPhai={16,0,6},VuKhi={-16,0,-6},TayTrai={12,0,-8}}, Bo={cao=-0.3,Than={-14,16,0},Dau={8,-12,0},TayPhai={104,0,-8},VuKhi={-150,0,0},TayTrai={70,0,30},ChanTrai={28,0,0},ChanPhai={-22,0,0}}, HetHoi={cao=-1.6,Than={-32,0,8},Dau={-20,0,10},TayPhai={50,0,6},VuKhi={-20,0,0},TayTrai={120,0,40},ChanTrai={62,0,0},ChanPhai={-36,0,0}}}
DANG.ThoLanNhe = {Dung={Than={-8,0,0},Dau={8,0,0},TayPhai={18,0,8},VuKhi={-18,0,-8},TayTrai={44,0,8}}, Dam={cao=-0.3,Than={-18,24,0},Dau={12,-20,0},TayPhai={92,0,-6},VuKhi={-176,0,0},TayTrai={-10,0,-40},ChanTrai={34,0,0},ChanPhai={-28,0,0}}}
