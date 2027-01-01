-- Dáng đề xuất cho quái và boss Map 4, luật góc như MobPoses.luau và Poses.luau của game (độ): tay chân x dương = ra trước; thân, đầu x âm = ngả ra trước; cao = nhấc cả người.
local CHA = {NGUOI = {Dau="Than",TayTrai="Than",TayPhai="Than",VuKhi="TayPhai"}, THU = {Dau="Than",ChanTT="Than",ChanTP="Than",ChanST="Than",ChanSP="Than",Duoi="Than"}}
CHA.LinhVoBang = {Dau="Than",TayTrai="Than",TayPhai="Than",VuKhi="TayPhai",VoBang="Than"}
local DANG = {
	VeBinhLe = {Dung={TayPhai={18,0,8},VuKhi={-18,0,-8},TayTrai={14,0,-8}}, Dam={cao=-0.3,Than={-14,-28,0},Dau={6,24,0},TayPhai={92,0,10},VuKhi={-176,0,0},TayTrai={84,0,24},ChanTrai={32,0,0},ChanPhai={-28,0,0}}},
	KiemSiGuong = {Dung={Than={-2,-24,0},Dau={0,20,0},TayPhai={56,0,10},VuKhi={-128,0,0},TayTrai={-26,0,-22},ChanTrai={10,0,0},ChanPhai={-10,0,0}}, Gat={Than={4,24,0},Dau={0,-18,0},TayPhai={104,0,-34},VuKhi={-78,0,20},TayTrai={70,0,10},ChanTrai={-12,0,0},ChanPhai={20,0,0}}},
	ThayDenBang = {Dung={Than={-8,0,0},Dau={8,0,0},TayPhai={22,0,8},VuKhi={-14,0,-8},TayTrai={30,0,-6}}, Ve={cao=0.2,Than={12,0,0},Dau={14,0,0},TayPhai={120,0,14},VuKhi={-100,0,-10},TayTrai={140,0,-30},ChanTrai={12,0,0}}},
	LinhVoBang = {Dung={TayPhai={16,0,10},VuKhi={-16,0,-8},TayTrai={12,0,-10}}, Bo={cao=-0.2,Than={14,0,0},Dau={-8,0,0},TayPhai={168,0,-6},VuKhi={-190,0,0},TayTrai={160,0,16},ChanTrai={24,0,0},ChanPhai={-18,0,0}}},
	TuongCanh = {Dung={}, Hu={Than={10,0,0},Dau={24,0,0},TayTrai={-24,0,62},TayPhai={-24,0,-62}}},
	KhanGia = {Dung={Than={-8,0,0},Dau={6,0,0},TayTrai={46,0,18},TayPhai={46,0,-18}}, Ngoi={cao=-1.05,Than={4,0,0},Dau={-4,0,0},TayTrai={52,0,16},TayPhai={52,0,-16},ChanTrai={64,0,0},ChanPhai={64,0,0}}, Chup={cao=-0.3,Than={-24,0,0},Dau={20,0,0},TayTrai={96,0,-34},TayPhai={96,0,34},ChanTrai={34,0,0},ChanPhai={-26,0,0}}},
	ThoKinhRong = {Dung={TayPhai={22,0,8},VuKhi={-22,0,-8},TayTrai={16,0,-10}}, Nem={cao=0.1,Than={10,-20,0},Dau={-4,18,0},TayTrai={150,0,-10},TayPhai={30,0,20},VuKhi={-30,0,-16},ChanTrai={24,0,0},ChanPhai={-20,0,0}}},
	ChoKeoXe = {Dung={}, Vo={cao=0.8,Than={18,0,0},Dau={-12,0,0},ChanTT={58,0,0},ChanTP={48,0,0},ChanST={-36,0,0},ChanSP={-44,0,0},Duoi={-20,0,0}}},
}
--@nap boss4-dang.luau
