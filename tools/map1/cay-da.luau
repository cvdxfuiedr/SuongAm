-- Lấp khoảng trống ngoài thành bằng cụm cảnh nhỏ có lý do ghé: rừng cây khô, tường đổ, xe hỏng, mộ lẻ, xác trận đánh, đá. Chỗ đánh nhau và đường vẫn trống
--@nap khuon-ngoai.luau
--@nap khuon-ngoai2.luau
local NG = Random.new(4242) local function N(a, b) return NG:NextNumber(a, b) end
local GAN = {Trai=48, BossNho=64, SanBoss=150, NhaNguyen=52, LaiBuon=36, XuatPhat=44, TruChuong=26, Ruong=16, LoRen=40}
local function TRONG(x, z) if math.sqrt(x*x+z*z) < 630 then return false end for _, d in BC.diem do local r = GAN[d.loai] if r and (d.x-x)^2+(d.z-z)^2 < r*r then return false end end
	for _, n in BC.noi do if (n.x-x)^2+(n.z-z)^2 < (n.r+6)^2 then return false end end return true end
local dat = {} local function XADAT(x, z, r) for _, q in dat do if (q[1]-x)^2+(q[2]-z)^2 < r*r then return false end end return true end
local GAN2 = OverlapParams.new() GAN2.FilterType, GAN2.FilterDescendantsInstances, GAN2.RespectCanCollide = Enum.RaycastFilterType.Include, {KHO}, true
local function VATGAN(x, z, r) return #W:GetPartBoundsInRadius(V(x,H(x,z)+4,z), r, GAN2) > 0 end
local function KHUVUC(x, z) for _, k in BC.khu do if (k.x-x)^2+(k.z-z)^2 < (k.r+70)^2 then return k.ten end end return "" end
local CAY = {"caythua1","caythua2","caythua3","caythua1","caythua3"}
-- mỗi cụm nhận hàm đặt A(khuôn, dx, dz, xoay, cỡ)
local DOC = {bia7=1.4,tuongda=2,bunhin=2,giaocam=2,xelat=2.6,cophuon=2.4,xuong=1.6,thung=1.6,raogo=3,luong=1.4}
local CUMS = {
{"rừng", 5, function(A) for i = 0, NG:NextInteger(3,5) do local a, r = i*2.4, 8+i*7 A(CAY[i%5+1], cos(a)*r, sin(a)*r, i*77, N(0.85,1.3)) end A("gocchet", N(-8,8), N(14,20), N(0,360)) A("buico", 4, -6, 0) end},
{"tường đổ", 4, function(A) A("tuongda", 0, 0, 0) A("tuongda", 17, 0.6, 3) if NG:NextNumber() < 0.7 then A("tuongda", -26, -0.8, -5) end A("tuongda", 26, 10, 88, 0.9) A("buico", 6, 5, 0) A(CAY[NG:NextInteger(1,5)], -10, 12, 40) end},
{"đá", 4, function(A) A("tangda3", 0, 0, N(0,360), N(1,1.5)) A("tangda2", 13, 5, N(0,360)) A("tangda1", -9, 9, N(0,360)) A("buico", 8, -8, 0) A("buico", -7, -8, 0) end},
{"mộ lẻ", 2, function(A) A("bia7", 0, 0, 0) A("bia7", 7, 0.8, 5) A("bia7", 14, -0.5, -4) A("caythua3", -10, 8, 0) A("giaocam", 22, 5, 30) A("tangda1", 6, 14, 0) end},
{"xe hỏng", 1, function(A) A("xelat", 0, 0, N(0,360)) A("thung", 12, 4, 20) A("xuong", -11, 7, 60) A("buico", 6, -9, 0) end},
{"rào", 3, function(A) for i = -1, 2 do if i ~= 1 or NG:NextNumber() < 0.5 then A("raogo", i*12.6, (i%2)*0.8, N(-5,5)) end end A("gocchet", 8, 13, N(0,360)) A("buico", -12, -5, 0) end},
{"trận đánh", 3, function(A) A("giaocam", 0, 0, 0) A("moc", 12, 6, N(-20,20)) A("cophuon", -9, 9, N(0,360)) A("xuong", 5, -9, 50) A("dongdo", -16, -8, 0, 0.7) end},
{"cột gãy", 1, function(A) A("cotgay", 0, 0, 0, 0.8) A("vun1", 12, 5, 0) A("tuongda", -14, 7, 40) A("caythua1", 5, -14, 0) end},
{"ruộng", 1, function(A) for a = -1, 1 do for b = 0, 1 do A("luong", a*13, b*17-4, 0) end end A("bunhin", 9, 4, N(0,360)) A("donrom", -22, 8, 0, 0.8) A("raogo", 0, 22, 0) end} }
local tong = 0 for _, c in CUMS do tong += c[2] end local dem, truoc = {}, ""
local function CHON(k) if k == "Đồi Tro" then return CUMS[({1,1,2,3,4,6})[NG:NextInteger(1,6)]] elseif k == "Trại Vây Thành" then return CUMS[({7,7,3,5})[NG:NextInteger(1,4)]] elseif k == "Làng Cháy" then return CUMS[({6,9,2,1})[NG:NextInteger(1,4)]] elseif k == "Mỏ Đá Dang Dở" then return CUMS[({3,3,8,1})[NG:NextInteger(1,4)]] end
	for _ = 1, 4 do local s = N(0,tong) for _, c in CUMS do s -= c[2] if s <= 0 then if c[1] ~= truoc then return c end break end end end return CUMS[1] end
-- cụm lớn: mốc nhìn thấy từ xa, đặt trước rồi cụm nhỏ mới tránh ra
local TOCAY = function(A, n, r0) for i = 1, n do local a, r = i*2.4, r0+math.sqrt(i)*9 A(CAY[i%5+1], cos(a)*r, sin(a)*r, i*77, N(1.05,1.7)) end end
local LON = {
{"tường dài", 6, function(A) A("tuongdai", 0, 0, 0) A("tuongda", 32, 3, 8) A(CAY[2], -30, 12, 0, 1.4) A(CAY[1], 14, 18, 0, 1.2) A("vun1", 10, -10, 0) A("buico", -8, -7, 0) end},
{"tháp gãy", 6, function(A) A("thapgay", 0, 0, 0) A("tuongda", 24, 10, 80) A("tuongda", -22, 16, 20) A("vun1", 6, 22, 0) A(CAY[3], -24, -10, 0, 1.4) end},
{"gò đá", 7, function(A) A("goda", 0, 0, 0, N(0.9,1.25)) A(CAY[1], -30, -8, 0, 1.3) A(CAY[5], 8, 28, 0, 1.2) A("tangda2", 34, 14, 40) end},
{"rừng dày", 7, function(A) TOCAY(A, 13, 4) A("gocchet", 6, 5, 40) A("tangda1", -12, 16, 0) end} }
local o = {} for x = -1640, 1640, 41 do for z = -1640, 1640, 41 do table.insert(o, {x+N(-14,14), z+N(-14,14)}) end end NG:Shuffle(o)
KHU("CayDa", function()
	local k0 = 0 for i, q in o do local x, z = q[1], q[2] if TRONG(x,z) and DUONGGAN(V(x,0,z)) > 36 and H(x,z) > 0 and H(x,z) < 38 and XADAT(x,z,205) and not VATGAN(x,z,46) then local cao, thap = -999, 999 for a = 0, 330, 30 do local h = H(x+cos(rad(a))*22,z+sin(rad(a))*22) cao, thap = math.max(cao,h), math.min(thap,h) end
		if cao-thap < 9 then k0 += 1 local c = LON[({3,2,4,1})[k0%4+1]] table.insert(dat, {x,z,60}) dem[c[1]] = (dem[c[1]] or 0)+1 local r0 = N(0,360) local B = CF(x,0,z)*G(0,r0,0) c[3](function(ten, dx, dz, r, tl) local p = (B*CF(dx,0,dz)).Position if TRONG(p.X,p.Z) and H(p.X,p.Z) < 46 then AN(ten, p.X, p.Z, r0+(r or 0), tl, {doc=(ten == "tuongdai" or ten == "thapgay" or ten == "goda") and 9 or DOC[ten] or 5}) end end) end end if i%300 == 0 then task.wait() end end print("cụm lớn", k0)
	for i, q in o do local x, z = q[1], q[2] if TRONG(x,z) and DUONGGAN(V(x,0,z)) > 14 and H(x,z) > -0.8 and H(x,z) < 42 and XADAT(x,z,86) and not VATGAN(x,z,34) then
		local c = CHON(KHUVUC(x,z)) truoc = c[1] table.insert(dat, q) dem[c[1]] = (dem[c[1]] or 0)+1 local B = CF(x,0,z)*G(0,N(0,360),0) local _, ry = B:ToOrientation() ry = math.deg(ry)
		c[3](function(ten, dx, dz, r, tl) local p = (B*CF(dx,0,dz)).Position if TRONG(p.X,p.Z) and ten == "luong" then if DUONGGAN(p) > 9 then NAM(ten, p.X, p.Z, ry) end elseif TRONG(p.X,p.Z) and H(p.X,p.Z) < 46 then AN(ten, p.X, p.Z, ry+(r or 0), tl, {doc=DOC[ten] or 5}) end end) end if i%300 == 0 then task.wait() end end
	-- cây, bụi, đá lẻ chen giữa các cụm
	local le = {} for i, q in o do local x, z = q[1]+20, q[2]-18 if i%2 == 0 and TRONG(x,z) and DUONGGAN(V(x,0,z)) > 5 and H(x,z) > -0.8 and H(x,z) < 45 and XADAT(x,z,40) and not VATGAN(x,z,20) then table.insert(le, {x,z}) end end
	for i, q in le do local s = i%5 AN(s < 2 and CAY[i%4+1] or s == 2 and "tangda1" or "buico", q[1], q[2], N(0,360), N(0.8,1.25), {doc=4}) if s < 2 then AN("buico", q[1]+N(4,8), q[2]+N(-8,8), 0) end end print("vật lẻ", #le)
	local s = "" for k, n in dem do s ..= k.." "..n.."  " end print("cụm", #dat, s) end)
BAY() BAOCAO()
