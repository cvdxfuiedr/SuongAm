-- Các chỗ nhỏ khắp map: trụ chuông, sạp lái buôn, nhà nguyện, trại lính 3-37, hai cối xay, sáu chỗ xuất phát, 29 chỗ ghé ghi trong mục "noi" của bo-cuc.json
--@nap khuon-ngoai.luau
--@nap khuon-ngoai2.luau
-- hướng nhìn ra con đường gần nhất
local function RADUONG(x, z) local p, r, h = V(x,0,z), 1e9, V(0,0,0) for _, s in DD do local u = s[2]-s[1] local t = math.clamp((p-s[1]):Dot(u)/math.max(u:Dot(u),1e-6),0,1) local q = s[1]+u*t local d = (p-q).Magnitude if d < r and d > 3 then r, h = d, q end end return HUONG(x, z, h.X, h.Z) end
local function DI(loai) local l = {} for _, d in BC.diem do if d.loai == loai then table.insert(l, d) end end return l end
-- vòng quanh một chỗ: {khuôn, góc (0 = phía đường), bán kính, xoay thêm, cỡ, thêm}. Mặt trước nhìn vào giữa
local function VONG(cx, cz, ds, goc0) goc0 = goc0 or RADUONG(cx, cz) for _, q in ds do local h = rad(goc0+q[2]) local x, z = cx-sin(h)*q[3], cz-cos(h)*q[3] AN(q[1], x, z, HUONG(x,z,cx,cz)+(q[4] or 0), q[5], q[6] or {doc=3.4}) end end
KHU("TruChuong", function() for _, d in DI("TruChuong") do DAT("truchuong", CF(d.x,d.cao > 30 and 39 or H(d.x,d.z),d.z)*G(0,d.cao > 30 and 180 or RADUONG(d.x,d.z),0)) end end)
KHU("LaiBuon", function() for i, d in DI("LaiBuon") do local h = RADUONG(d.x,d.z) DAT("sap", CF(d.x,H(d.x,d.z),d.z)*G(0,h,0)) DENO(d.x-sin(rad(h))*7, 8, d.z-cos(rad(h))*7, LUA, 28, 0.9) if i > 3 then VONG(d.x, d.z, {{"thung",70,19},{"hom",-75,19,20},{"cui",110,20},{"coc",150,24,180}}, h) end end end)
KHU("NhaNguyen", function() for i, d in DI("NhaNguyen") do if i > 1 then local h = RADUONG(d.x,d.z) local lui = i == 6 and 3 or 0 local B = CF(d.x,0,d.z)*G(0,h,0)*CF(0,0,lui) DAT("nguyen", CF(0,H(d.x,d.z),0)*B) DENO((B*CF(0,0,-22)).X, 9, (B*CF(0,0,-22)).Z, LUA, 30, 0.8)
	for j = 0, 9 do local s = j%2 == 0 and 1 or -1 local p = (B*CF(s*(24+math.floor(j/2)%3*10),0,-12+math.floor(j/2)*9)).Position AN("bia"..((i*3+j)%7+1), p.X, p.Z, h+R(-8,8), 1, {doc=3}) end
	for _, q in {{"cay"..(i%3+1),-34,24,40},{"cay"..((i+1)%3+1),36,30,90},{"huyet",30,-24,10},{"raosat",-44,-16,90},{"raosat",-44,0,90},{"raosat",44,-6,90},{"nencum",9,-22,0}} do local p = (B*CF(q[2],0,q[3])).Position AN(q[1], p.X, p.Z, h+q[4], 1, {doc=3.4}) end end end end)
-- trại lính: lửa lệch tâm, lều và đồ ở rìa 20-34, giữa trống để đánh
local LUAT = {"noitreo",35,9} local TR = {
[3]={{"donrom",150,24},{"donrom",190,30,0,0.8},{"xelat",-70,22,60},{"xe",80,26,90},{"leu2",120,28},{"thung",-110,24}},
[4]={{"leu1",130,24},{"leu3",190,25},{"raogo",70,30,0},{"raogo",95,31,0},{"bunhin",-90,30},{"cui",160,20}},
[5]={{"chong",20,30,180},{"chong",-24,30,180},{"moc",50,32,180},{"moc",-52,32,180},{"xelat",110,24,40},{"leu2",170,26},{"giavk",-150,24},{"xetu",-100,30,70}},
[6]={{"tangda3",150,26},{"tangda2",120,30},{"tangda3",190,30},{"leu3",170,29},{"cui",90,20},{"giavk",-120,22},{"cophuon",-60,26}},
[7]={{"lan",170,28},{"cui",120,24},{"cui",100,26,20},{"cui",140,27,-10},{"donvo",-130,34,0,0.6},{"xe",-90,24,80},{"cay2",-150,34,0,1.1},{"cay1",60,34}},
[8]={{"leu1",140,24},{"leu2",-150,24},{"dongdo",100,30},{"dongdo",-100,30},{"giavk",180,25},{"thung",60,24}},
[9]={{"coctap",160,32},{"coctap",180,34},{"coctap",-160,32},{"biaten",130,34},{"biaten",-130,34},{"donrom",100,28},{"giavk",-90,24},{"leu3",70,28}},
[10]={{"leu1",120,26},{"leu2",170,28},{"leu3",-140,26},{"cophuon",40,26},{"cophuon",-40,26},{"giavk",-100,24},{"trongtran",90,22}},
[11]={{"choicanh",150,32},{"chong",30,28,180},{"chong",-30,28,180},{"leu2",-150,25},{"giavk",100,23},{"cotco",-80,26}},
[14]={{"chong",25,32,180},{"chong",0,34,180},{"chong",-25,32,180},{"coc",60,32,180},{"coc",-60,32,180},{"vachgo",150,34,180},{"vachgo",190,34,180},{"leu1",120,24},{"leu3",-130,24},{"giavk",170,24},{"choicanh",-160,34,180}},
[16]={{"bia7",120,22},{"bia7",135,22},{"bia7",150,22},{"bia7",165,22},{"bia7",130,30},{"bia7",150,31},{"bia7",170,30},{"giaocam",-130,24},{"dongdat",-100,24},{"cophuon",190,24},{"xelat",80,28,40}},
[17]={{"leu1",150,24},{"leu3",-150,24},{"tangda2",180,30},{"cay3",100,32,0,1.1},{"thung",-90,22},{"giaocam",60,26}},
[19]={{"thung",120,22},{"giavk",-120,24}},[20]={{"hom",100,22},{"giavk",-100,24}},[21]={{"bao",120,22},{"giavk",-130,24}},[22]={{"leu2",140,24},{"giavk",-120,24}},
[26]={{"lan",160,28},{"khoida",-130,30,30},{"cotgay",90,32,0,0.9},{"cui",70,24}},
[27]={{"leutuong",150,30,0,0.8},{"thotchem",-120,18},{"xetu",100,28,80},{"longroi",-90,26},{"giavk",-150,24},{"cophuon",60,26}},
[28]={{"raogo",30,30},{"chong",0,32,180},{"chong",-40,32,180},{"thung",140,20},{"thung",155,24},{"hom",125,22},{"hom",170,20},{"bao",110,23},{"xe",-120,26,40},{"leu3",180,30}},
[29]={{"lan",150,26},{"dongdo",100,28},{"thung",-120,22},{"leu2",-150,24},{"cui",60,22}},
[30]={{"leu1",140,22},{"leu2",-145,22},{"cui",100,20},{"thung",-100,20},{"cophuon",60,24}},
[31]={{"thapcong",150,46,0,0.8},{"xelat",100,26,40},{"dongdo",-110,30},{"giaocam",-90,24},{"cophuon",70,24},{"trongtran",-150,24}},
[32]={{"xelat",120,24,30},{"xethung",165,30,80},{"xe",-130,26,60},{"xelat",-95,28,100},{"bao",95,18},{"bao",-110,18},{"xuong",-160,20},{"thung",70,22}},
[33]={{"giancui",160,24},{"giancui",-140,30,20},{"xelat",100,26,60},{"xuong",120,18},{"dongdat",-95,26},{"dongdat",70,28},{"xetu",-60,30,80},{"cotco",190,32}},
[34]={{"choicanh",150,30,180},{"cay1",80,30},{"cay2",110,34,0,1.2},{"cay3",-90,30},{"cay1",-120,36,0,1.1},{"leu3",-150,22},{"longroi",60,24}},
[35]={{"thung",120,22},{"thung",140,24},{"leu2",170,24},{"cocbuoc",-60,28},{"hom",-110,20},{"raogo",80,28}},
[36]={{"leu1",80,28},{"xe",-80,26,50},{"dongdat",-110,30},{"thung",60,24},{"cui",-60,24},{"giavk",100,26}},
[37]={{"nhachay2",170,36},{"chuongngua",-120,36,0,0.8},{"xelat",90,28,40},{"donrom",-80,26,0,0.8},{"gieng",120,26},{"ongkhoi",-160,34}} }
KHU("TraiLinh", function() for _, l in TR do for _, q in l do if q[3] < 40 then q[3] += 6 end end end for _, d in DI("Trai") do local so = tonumber(d.ten:match("%d+")) if TR[so] then VONG(d.x, d.z, {LUAT}) VONG(d.x, d.z, TR[so]) local h = rad(RADUONG(d.x,d.z)+35) DENO(d.x-sin(h)*9, 5, d.z-cos(h)*9, LUA, 34, 0.9) end end end)
KHU("CoiXay", function() for _, q in {{1420,976,1},{-1558,-941,1.05}} do local h = RADUONG(q[1],q[2]) DAT("coixay", CF(q[1],H(q[1],q[2]),q[2])*G(0,h,0), q[3]) VONG(q[1], q[2], {{"bao",60,42},{"bao",74,44},{"xe",-60,46,60},{"lansap",110,56},{"donrom",140,54},{"raogo",-100,56},{"raogo",-118,56},{"cay2",170,60},{"thung",48,44},{"bunhin",-140,74}}, h) end end)
KHU("XuatPhat", function() for i, d in DI("XuatPhat") do local h = RADUONG(d.x,d.z) VONG(d.x, d.z, {{"cotmoc",150,24,0,0.7},{"cotduong",40,20,180,0.8},{"cophuon",-60,20},{"tangda"..(i%3+1),110,26},{"cay"..(i%3+1),-130,26},{"dongdo",190,28},{"xelat",-95,28,30},{"giaocam",75,22}}, h) end end)
-- 29 chỗ ghé
local function NOI(ten) for _, n in BC.noi do if n.ten == ten then return n.x, n.z, n end end error("thiếu "..ten) end
KHU("ChoGhe", function()
	do local cx, cz = NOI("Vườn Quả Chết") for i = -3, 3 do for j = -3, 3 do local x, z = cx+i*34, cz+j*34 local r = math.sqrt((x-cx)^2+(z-cz)^2) if r > 47 and r < 122 and DUONGGAN(V(x,0,z)) > 4 and (V(x,0,z)-V(965,0,230)).Magnitude > 17 and (V(x,0,z)-V(1000,0,290)).Magnitude > 9 and (V(x,0,z)-V(860,0,380)).Magnitude > 9 then O("cayqua"..((i*3+j)%2+1), x, z, i*67+j*31, 1) end end end for a = 0, 345, 9 do if a%36 ~= 0 then local x, z = cx+cos(rad(a))*128, cz+sin(rad(a))*128 if DUONGGAN(V(x,0,z)) > 7 then AN("tuongda", x, z, 90-a, 1, {doc=5,ho=0}) end end end VONG(cx, cz, {{"leu1",140,28},{"leu2",-140,28},{"noitreo",35,9},{"giavk",100,26},{"thung",-100,25},{"xe",175,34,70}}) DENO(cx+6, 5, cz-6, LUA, 34, 0.9) end
	do for _, q in {{1040,812,20},{1008,832,-30},{1030,730,60}} do AN("thuyen", q[1], q[2], q[3], 1, {nuoc=true,doc=6,y=math.max(H(q[1],q[2]),-2.8)}) end for _, q in {{"cocbuoc",1068,808,0},{"cocbuoc",1076,742,0},{"lan",1096,738,120},{"hom",1086,806},{"thung",1092,812},{"cui",1084,734},{"cay3",1072,850}} do AN(q[1], q[2], q[3], q[4], q[5], {doc=4}) end end
	do local cx, cz = NOI("Hầm Công Thành") AN("hammo", cx+34, cz+26, HUONG(cx+34,cz+26,cx,cz), 0.9, {doc=6}) end
	local function CHO(ten, ds, goc) local cx, cz = NOI(ten) VONG(cx, cz, ds, goc) return cx, cz end
	local x, z = CHO("Cây Treo Xác", {{"caytreo",180,4,0,1.6},{"longroi",120,17},{"xuong",-120,14},{"bia7",160,20},{"bia7",175,21},{"leu3",-70,26},{"tangda1",70,22}})
	CHO("Trạm Gác Đổ Phía Đông", {{"thapcanh",180,6},{"dongdo",100,24},{"dongdo",-110,26},{"vun2",60,24},{"xelat",-60,26},{"tangda2",140,32}})
	do local cx, cz = NOI("Vòng Đá Cổ") for i = 0, 8 do local a = rad(i*40+12) local px, pz = cx+cos(a)*36, cz+sin(a)*36 if i == 3 or i == 7 then AN("tangda2", px, pz, i*50, 1, {doc=5}) else AN("phienda"..(i%3+1), px, pz, HUONG(px,pz,cx,cz), 1, {doc=5}) end end for i = 0, 4 do AN("tangda1", cx+cos(i*1.3)*52, cz+sin(i*1.3)*52, i*70, 1, {doc=5}) end end
	CHO("Trạm Gác Đổ Phía Tây", {{"thapcanh",180,6,90},{"dongdo",90,26},{"dongdo",70,34},{"dongdo",110,33},{"vun1",130,24},{"giavk",-60,24},{"cay1",-120,30}})
	do local cx, cz = NOI("Bãi Cọc Nhọn") for h = -1, 1 do for i = -2, 2 do AN((i+h)%2 == 0 and "chong" or "moc", cx+i*17+h*5, cz+h*24, R(-8,8), 1, {doc=4}) end end for _, q in {{-38,10},{36,14},{10,38}} do AN("giaocam", cx+q[1], cz+q[2], q[1]*5) end AN("cophuon", cx-44, cz-20, 160) AN("cophuon", cx+46, cz+30, 200) AN("xuong", cx+20, cz+12, 40) end
	CHO("Xe Đá Đổ", {{"xelat",170,8,60},{"khoida",140,18},{"khoida",-150,18,40},{"khoida",110,24,0,0.8},{"xuong",-100,14},{"cotgay",-170,26,0,0.8}})
	x, z = CHO("Miếu Bên Đường", {{"mieu",180,8},{"nencum",40,8},{"cay3",130,24},{"cay2",-140,26},{"raosat",90,18},{"raosat",-90,18},{"tangda1",-100,26}}) DENO(x, 6, z, LUA, 24, 0.7)
	do local cx, cz = NOI("Ruộng Bù Nhìn") for i = -1, 1 do for j = -1, 1 do for a = 0, 1 do for b = 0, 1 do local x, z = cx+i*31-6.5+a*13, cz+j*36-8.5+b*17 if DUONGGAN(V(x,0,z)) > 9 and (i*3+j*5+a+b*2)%7 ~= 1 then NAM("luong", x, z, 0) end end end end end for i, q in {{-32,-26},{2,-34},{34,-20},{-20,14},{16,20},{42,34}} do AN("bunhin", cx+q[1], cz+q[2], i*47, 1, {doc=5}) end for i = 0, 5 do AN("raogo", cx-54, cz-44+i*13, 90, 1, {doc=5}) AN("raogo", cx-44+i*15, cz+56, 0, 1, {doc=5}) end end
	CHO("Mảng Tường Bắn Rơi", {{"donvo",180,14,20},{"donvo",150,24,70},{"dongdo",110,20},{"dongdo",-120,22},{"dongdo",-90,26},{"vun3",-150,24},{"buico",70,18}})
	CHO("Ngã Ba Cột Chỉ Đường", {{"cotduong",180,10,180},{"xethung",120,22,70},{"xuong",-90,16},{"thung",95,24},{"tangda1",-140,24}})
	do local cx, cz = NOI("Nghĩa Địa Làng") for i = -2, 2 do for j = -1, 1 do if not (i == 1 and j == 0) then AN("bia7", cx+i*15, cz+j*17, 180+R(-9,9), 1, {doc=4}) end end end AN("dongdat", cx+15, cz-8, 0, 1, {doc=4}) AN("dongdat", cx+50, cz+14, 0, 1, {doc=4}) for i = 0, 5 do AN("tuongda", cx-45+i*18, cz+38, 0, 1, {doc=6}) AN("tuongda", cx-46, cz-34+i*13, 90, 0.9, {doc=6}) end AN("cay1", cx+40, cz-32, 0, 1.1, {doc=5}) AN("huyet", cx-26, cz-34, 180, 1, {doc=4}) end
	do local cx, cz = NOI("Bãi Quân Tan") for i = 0, 8 do local a, r = i*2.4, 12+i*3.6 AN(({"giaocam","trongtran","xuong","giaocam","cophuon","moc","giaocam","xelat","dongdo"})[i+1], cx+cos(a)*r, cz+sin(a)*r, i*63, 1, {doc=4}) end end
	CHO("Nhịp Cầu Rơi", {{"nhiproi",180,6,30},{"dongdo",100,28},{"dongdo",-110,26},{"noitreo",20,24},{"vun1",150,32}})
	CHO("Lán Chăn Cừu", {{"lansap",180,14},{"raogo",120,28},{"raogo",95,28},{"raogo",70,28},{"raogo",145,28},{"raogo",-120,28},{"raogo",-95,28},{"xuong",-60,16},{"xuong",60,14},{"donrom",-150,20,0,0.8},{"cay2",160,36}})
	CHO("Xe Tiếp Tế Bỏ Lại", {{"xethung",160,12,40},{"xethung",-150,16,110},{"thung",90,16},{"hom",70,18},{"bao",-90,16},{"giaocam",-60,20},{"xuong",120,22}})
	do local cx, cz = NOI("Ao Cạn Có Tượng") VONG(cx, cz, {{"cotmoc",180,38,0,0.8},{"tangda1",60,38},{"tangda1",-70,38},{"tangda2",120,40},{"tangda1",-130,40},{"buico",90,36},{"buico",-100,37},{"buico",30,38},{"cay3",150,46},{"buico",-30,39}}) end
	CHO("Đầu Nguồn Nước", {{"nhabe",180,10},{"dongdo",100,28},{"cay1",-120,34},{"vun2",-80,26},{"tangda2",130,36}})
	x, z = CHO("Mộ Tướng", {{"motuong",180,2},{"cotgay",45,27,0,0.8},{"cotgay",-45,27,0,0.9},{"cotgay",135,28,0,1},{"cotgay",-135,28,0,0.7},{"nencum",20,20},{"cophuon",90,30}}) O("guomda", x, z, RADUONG(x,z), 0.55, 6)
	CHO("Cột Mốc Biên", {{"cotmoc",180,2},{"tangda1",100,18},{"tangda2",-120,22},{"cay3",140,26},{"nencum",20,10}})
	CHO("Trại Ngựa Chết", {{"chuongngua",180,14,0,0.8},{"lansap",110,26},{"xelat",-90,22,50},{"xuong",60,12},{"raogo",-130,28},{"raogo",-60,26},{"donrom",150,30,0,0.8}})
	do local cx, cz = NOI("Bãi Đá Tế") VONG(cx, cz, {{"bante",180,8},{"phienda1",110,34},{"phienda2",-110,34},{"phienda1",150,36},{"tangda1",-150,36},{"nencum",60,14},{"nencum",-60,14}}) end
	CHO("Lò Gạch Cũ", {{"lonung",180,12,0,0.8},{"gachxep",90,20},{"gachxep",70,24,30},{"gachxep",-80,20},{"gachxep",-100,25,-20},{"xe",-50,24,80},{"cui",120,26},{"lan",-140,32}})
	CHO("Bia Đầu Làng", {{"bialang",180,4},{"xetu",100,20,80},{"nencum",30,10},{"bia7",-110,18},{"bia7",-130,19},{"cay2",150,24}})
	CHO("Tháp Bồ Câu", {{"thapbocau",180,8},{"dongdo",90,24},{"leu3",-90,26},{"noitreo",-50,20},{"raogo",130,30},{"thung",60,22}})
	CHO("Giếng Khô Ngã Ba", {{"gieng",180,4},{"cocbuoc",90,16},{"cocbuoc",-90,16},{"hom",130,16},{"xe",-130,24,60},{"cay1",160,28}}) end)
BAY() BAOCAO()
