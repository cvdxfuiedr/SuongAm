-- HAI LÍNH MỚI MAP 1, kiểu D: Lính Khiên Tháp (LinhKhienThap), Kẻ Thổi Kèn (KeThoiKen). Dựng vào ServerStorage.Map1_Quai3, tách ra art/Map1_Quai3.rbxm.
-- Khung khớp như linh.luau: chân y = 0, mặt -Z, vũ khí dựng đứng. Dáng đề nghị ở linh-moi-dang.luau
NGAU = Random.new(91) local SS = game:GetService("ServerStorage") local cu = SS:FindFirstChild("Map1_Quai3") if cu then cu:Destroy() end local kho = Instance.new("Folder") kho.Name = "Map1_Quai3"
--@chep linh.luau | local THEP, THEP2 | ---------------------------------------------------------------- 1. LÍNH
--@nap linh-moi-dang.luau
local GO1_, GO2_, TRO1, TRO2, TRO3, RONGD = C3(112,84,58), C3(88,66,48), C3(122,116,106), C3(98,93,86), C3(76,72,68), C3(112,122,96)

---------------------------------------------------------------- 1. LÍNH KHIÊN THÁP: khiên cao từ đất tới cằm che kín phía trước, lưng chỉ có áo vải đỏ và cuộn chăn, giáo ngắn thò qua mép khiên
local kq = {day=0.46,ban=1.1,lot=TOI,tren=DO2,vlt=FB,duoi=THEP2,bao=SATDEN,khuyu=SATDEN,gang=NAU2, them=function(b, s) local X = b.B*CF(s*1.42,5.02,0)*G(0,0,s*-14) for i = 0, 1 do local r = 0.56+i*0.2 local u, w = VONG(X,0.5-i*0.4,r*0.55,r*0.7,6), VONG(X,0-i*0.4,r+0.16,r+0.22,6) VAI(b.m, u, w, X, 0.09, i == 0 and SATDEN or THEP2, i == 1, s) end P(b.m, V(0.62,0.1,0.76), X*CF(0,0.5,0), SATDEN, ME) end}
local k1, k2, k3, k4 = TAYCHAN({1.36,5}, {1.58,2.62,-0.04}, 0.62, 2.6, kq, {day=0.52,tren=NAU2,vlt=FB,duoi=SATDEN,vld=ME,giay=SATDEN,vlg=ME,goi=THEP2}) local tayTrai = k1[3]
k1[3] = function(b, m, B) tayTrai(b, m, B) -- khiên vẽ sao cho ở dáng đứng thì thẳng, chắn trước ngực
	local vai, a = V(-1.36,5,0), DANG_MOI.LinhKhienThap.Dung.TayTrai local X = CF(vai)*G(a[1],a[2],a[3])*CF(vai):Inverse() local K = B*X:Inverse()*CF(-0.62,3.12,-2.15)*G(0,3,0) local function f(x,y,z) return (K*CF(x,y,z)).Position end
	for i = -2, 2 do local x, q = i*0.8, math.abs(i) local cao = 6-q*0.18-(i == 0 and 0.5 or 0) P(m, V(0.82,cao,0.2), K*CF(x,(q*0.02)-(i == 0 and 0.25 or 0),q*q*0.13)*G(0,-i*9.5,0), DO(q%2 == 0 and GO1_ or GO2_, 1-q*0.05), WD) end
	for j, y in {-2.55,-0.95,1.05,2.35} do for s = -1, 1, 2 do THANH(m, f(0,y,-0.17), f(s*0.9,y,-0.06), {0.16,j%3 == 1 and 0.46 or 0.3}, SATDEN, ME) THANH(m, f(s*0.86,y,-0.07), f(s*2.02,y,0.44), {0.16,j%3 == 1 and 0.46 or 0.3}, THEP2, ME) for _, x in {0.5,1.45} do P(m, V(0.17,0.17,0.17), K*CF(s*x,y,x*x*0.12-0.2)*G(0,0,45), THEP, ME) end end end
	for s = -1, 1, 2 do THANH(m, f(s*2.04,-2.85,0.46), f(s*2.04,2.8,0.46), {0.2,0.3}, SATDEN, ME) THANH(m, f(s*0.42,2.72,-0.1), f(s*2.04,2.86,0.46), {0.26,0.2}, SATDEN, ME) THANH(m, f(s*0.42,2.35,-0.12), f(s*0.42,2.82,-0.1), {0.22,0.2}, SATDEN, ME) -- khe nhìn giữa mép trên
		HA.NON(m, K*CF(s*1.3,-2.75,0.18)*G(180,0,0), 0.3, 0.2, 0, 0, 0.42, MAU(SATDEN,ME), ME) end -- chân nhọn cắm đất
	-- quả chuông nứt bằng đồng giữa khiên
	local Q = K*CF(0,0.05,-0.24) local v1 = {(Q*CF(-0.34,0.72,0)).Position,(Q*CF(0.34,0.72,0)).Position,(Q*CF(-0.5,-0.2,-0.05)).Position,(Q*CF(0.5,-0.2,-0.05)).Position,(Q*CF(-0.84,-0.72,0)).Position,(Q*CF(0.84,-0.72,0)).Position} PAN(m, v1[1], v1[2], v1[3], v1[4], 0.14, DONG, ME) PAN(m, v1[3], v1[4], v1[5], v1[6], 0.14, DO(DONG,0.88), ME) P(m, V(1.8,0.16,0.2), Q*CF(0,-0.76,0), DO(DONG,1.15), ME) P(m, V(0.3,0.26,0.2), Q*CF(0,0.84,0), DONG, ME) P(m, V(0.26,0.3,0.2), Q*CF(0.1,-0.96,0), SATDEN, ME)
	for i, q in {{0.16,0.5,0.02,0.05},{0.02,0.05,0.2,-0.3},{0.2,-0.3,0.06,-0.68}} do THANH(m, (Q*CF(q[1],q[2],-0.12)).Position, (Q*CF(q[3],q[4],-0.14)).Position, {0.07,0.08}, TOI, FB) end
	-- tên cắm, vải đỏ rách, tay cầm phía sau
	for _, q in {{-1.25,1.7,0.1,-14,20},{0.95,-1.7,-0.02,16,-12}} do local F = K*CF(q[1],q[2],q[3])*G(q[4],q[5],0) P(m, V(0.09,0.09,1.5), F*CF(0,0,-0.75), S.go, WD) for j = 0, 1 do P(m, V(0.3,0.03,0.4), F*CF(0,0,-1.36)*G(0,0,j*90+20), DO1, FB) end end
	b.t(f(-1.95,2.6,0.3), f(-1.1,2.6,-0.12), f(-1.62,0.7,0.1), 0.06, DO1) b.t(f(1.15,2.5,-0.12), f(1.8,2.5,0.2), f(1.4,1.35,-0.02), 0.06, DO2) THANH(m, f(-1.5,0.5,0.42), f(0.6,0.5,0.32), {0.18,0.3}, DAY, LE) THANH(m, f(-0.3,2.2,0.2), f(-0.3,-2.2,0.2), {0.2,0.3}, GO2_, WD) end
CON("LinhKhienThap", {
	{"Than", V(0,2.6,0), GAN(function(b) local n = 8
		b.l({b.v(2.95,0.94,0.7,n), b.v(4.3,1.24,0.92,n,0,-0.05), b.v(5.02,1.2,0.74,n), b.v(5.34,0.56,0.5,n)}, 0.1, DO2, FB) b.k(1.4,2.2,0.9,0,3.95,0,NAU2,FB)
		b.k(1.7,1.5,0.14,0,4.25,-0.9,THEP2,ME,G(-5,0,0)) b.k(1.2,0.5,0.14,0,3.25,-0.8,SATDEN,ME,G(6,0,0)) b.n(b.p(0,3.1,-0.92), b.p(0,5,-1), {0.14,0.18}, DONG) -- chỉ có tấm ngực phía trước
		b.l({b.v(2.9,1,0.78,n), b.v(3.2,1,0.78,n)}, 0.1, DAY, LE) b.k(0.5,0.42,0.14,0,3.05,-0.84,DONG,ME)
		for s = -1, 1, 2 do b.n(b.p(s*0.95,4.95,0.72), b.p(-s*0.7,3.2,0.86), {0.08,0.26}, DAY, LE) end b.k(0.5,0.5,0.1,0,4.1,0.98,DONG,ME,G(0,0,45)) -- dây chéo sau lưng, khoen đồng: chỗ hở
		b.vay(2.95,{0.94,0.74},1.5,{1.24,1.08},n,0,{0.5,0.2,0.62,0.3,0.44}, DO1, DO2)
		local T = b.B*CF(0,3.02,1.2)*G(0,0,90) b.ong((T*CF(0,-1.15,0)).Position, (T*CF(0,1.15,0)).Position, 0.36, 0.36, 7, 0.08, TRO3, FB) for _, y in {-0.7,0.7} do VANH(b.m, T*CF(0,y,0)*G(90,0,0), 0.38, 0.09, 0.16, 7, DAY, LE) end -- cuộn chăn
		for i = 0, 2 do b.k(0.2,0.46+i*0.12,0.2,-1.05+i*0.1,2.6-i*0.1,0.35+i*0.24,DONG,ME,G(0,i*30,8)) end end)},
	{"Dau", V(0,5.3,0), GAN(function(b) local n = 8 b.k(0.74,0.8,0.74,0,5.72,0,TOI,FB) b.l({b.v(5.2,0.66,0.62,7), b.v(5.55,0.56,0.56,7)}, 0.08, DO2, FB)
		-- mũ sắt chùm gáy: sống mũ, vành che gáy dài, tấm che mặt khe ngang
		b.l({b.v(5.86,0.72,0.76,n), b.v(6.3,0.66,0.72,n), b.v(6.62,0.32,0.4,n), b.v(6.7,0.04,0.2,n)}, 0.09, SATDEN, ME) b.n(b.p(0,6.3,-0.74), b.p(0,6.74,0), {0.12,0.14}, DONG) b.n(b.p(0,6.74,0), b.p(0,6.22,0.78), {0.12,0.14}, DONG)
		for i = -1, 1 do PAN(b.m, b.p(i*0.42-0.24,5.92,0.62-math.abs(i)*0.1), b.p(i*0.42+0.24,5.92,0.62-math.abs(i)*0.1), b.p(i*0.56-0.3,5.4,1.12-math.abs(i)*0.2), b.p(i*0.56+0.3,5.4,1.12-math.abs(i)*0.2), 0.08, i == 0 and THEP2 or SATDEN, ME) end
		for s = -1, 1, 2 do PAN(b.m, b.p(0,5.76,-0.86), b.p(s*0.64,5.76,-0.4), b.p(0,5.2,-0.92), b.p(s*0.5,5.26,-0.42), 0.09, THEP2, ME) b.k(0.13,0.07,0.05,s*0.2,5.83,-0.74,THAN,M.Neon) b.n(b.p(0,5.95,-0.84), b.p(s*0.72,5.95,-0.36), {0.12,0.1}, THEP2) end end)},
	k1, k2, k3, k4,
	{"VuKhi", V(1.58,2.46,-0.08), GAN(function(b) local F = b.B*CF(1.58,2.46,-0.08) local function f(x,y,z) return (F*CF(x,y,z)).Position end b.n(f(0,-1.7,0), f(0,3.1,0), 0.2, S.go2, WD) for i = 0, 2 do P(b.m, V(0.27,0.14,0.27), F*CF(0,-0.3+i*0.28,0)*G(0,i*24,0), DAY, LE) end HA.NON(b.m, F*CF(0,-1.7,0)*G(180,0,0), 0.22, 0.22, 0, 0, 0.4, MAU(SATDEN,ME), ME)
		P(b.m, V(0.34,0.5,0.34), F*CF(0,3.1,0)*G(0,45,0), SATDEN, ME) HA.LUOI(b.m, F*CF(0,3.3,0), 1.75, 0.66, 0.16, MAU(THEP,ME), ME, 0.55) for s = -1, 1, 2 do b.n(f(0,3.2,0), f(s*0.6,3.5,0), {0.14,0.16}, SATDEN) end b.t(f(0,3,0.05), f(0,2.5,0.05), f(0.62,2.35,0.25), 0.05, DO1) end)}})

---------------------------------------------------------------- 2. KẺ THỔI KÈN: cao gầy, da bọc xương, tai bịt chụp sắt, áo tro rách; kèn đồng dài hơn người, miệng loe như quả chuông vượt khỏi đầu
local tq = {day=0.23,ban=0.86,lot=TOI,tren=TRO3,vlt=FB,duoi=TRO1,vld=FB,bao=DAY,vlb=LE,khuyu=TRO3,gang=TRO2, them=function(b, s, S0, E, H) for i = 1, 3 do local t = E:Lerp(H,i*0.2) P(b.m, V(0.4,0.08,0.4), CFrame.lookAt(t, H, V(1,0,0))*G(90,0,i*14), i%2 == 0 and TRO1 or TRO2, FB) end end}
local t1, t2, t3, t4 = TAYCHAN({0.84,5.75}, {0.98,2.9,-0.05}, 0.36, 3.35, tq, {day=0.27,tren=TRO3,vlt=FB,duoi=TRO2,vld=FB,giay=C3(54,46,40)})
CON("KeThoiKen", {
	{"Than", V(0,3.3,0), GAN(function(b) local n = 7
		b.l({b.v(3.3,0.44,0.36,n), b.v(4.1,0.42,0.36,n,0,0.04), b.v(5.2,0.66,0.5,n,0,0.02), b.v(5.82,0.62,0.4,n)}, 0.08, TRO3, FB) b.k(0.62,2.3,0.5,0,4.55,0.02,TOI,FB)
		for i = 0, 3 do for s = -1, 1, 2 do b.n(b.p(s*0.05,4.25+i*0.33,-0.46-i*0.03), b.p(s*(0.44+i*0.05),4.36+i*0.33,-0.22), {0.08,0.09}, TRO1, FB) end end b.n(b.p(0,4.15,-0.46), b.p(0,5.5,-0.54), {0.1,0.12}, TRO1, FB) -- xương sườn
		b.l({b.v(3.3,0.52,0.44,n), b.v(3.52,0.52,0.44,n)}, 0.08, DAY, LE) b.vay(3.35,{0.5,0.42},1.3,{0.86,0.78},n,0,{0.8,0.2,0.5,1,0.15,0.64}, TRO2, TRO3) b.k(0.36,2.1,0.06,0,2.3,-0.66,DO1,FB,G(7,0,0)) TAMG(b.m, b.B*CF(0,1.24,-0.79)*G(7,0,180), 0.18, 0.6, 0.06, DO2, FB)
		b.l({b.v(6.05,0.36,0.36,n), b.v(5.3,1.02,0.74,n,0,0.04,0.1)}, 0.08, TRO1, FB) -- khăn vai màu tro
		b.choang(function(u) return u*0.86,5.6,0.56-0.16*u*u end, function(u) return u*1.05,1.1,1.25-0.2*u*u end, 5, 3, TRO2, TRO3, {0,1.6,0.3,2.2,0.2,1.2})
		for i = -2, 2 do local x = i*0.27 HA.NON(b.m, b.B*CF(x,4.96+math.abs(i)*0.14,-0.72+math.abs(i)*0.07), 0.24, 0.24, 0.1, 0.1, 0.28, MAU(DONG,ME), ME) end for s = -1, 1, 2 do b.n(b.p(0,5.2,-0.72), b.p(s*0.72,5.6,-0.45), {0.05,0.06}, DAY, LE) end end)}, -- chuỗi chuông câm
	{"Dau", V(0,5.95,0), GAN(function(b) local n = 7 b.ong(b.p(0,5.75,0), b.p(0,6.3,-0.08), 0.2, 0.18, 6, 0.06, TRO2, FB) b.l({b.v(6.15,0.24,0.28,n,0,-0.12), b.v(6.5,0.4,0.44,n,0,-0.06), b.v(6.95,0.44,0.5,n,0,0.02), b.v(7.25,0.2,0.24,n,0,0.06)}, 0.09, TRO1, FB) b.k(0.5,0.7,0.5,0,6.7,0,TOI,FB)
		for i = 0, 2 do local v = b.v(6.42+i*0.24,0.45,0.5,8,0,-0.02) b.vien(v, {0.07,0.12}, i%2 == 0 and TRO2 or DO2, FB) end b.k(0.3,0.16,0.1,0,6.32,-0.48,TOI,FB) -- băng quấn, miệng hở
		for s = -1, 1, 2 do local X = b.B*CF(s*0.5,6.72,0)*G(0,0,s*-90) HA.NON(b.m, X*CF(0,-0.06,0), 0.62, 0.62, 0.34, 0.34, 0.3, MAU(SATDEN,ME), ME) P(b.m, V(0.2,0.14,0.2), X*CF(0,0.28,0)*G(0,45,0), DONG, ME) b.k(0.11,0.06,0.05,s*0.16,6.78,-0.53,THAN,M.Neon) b.n(b.p(s*0.46,6.9,0), b.p(0,7.32,0.02), {0.09,0.2}, SATDEN, ME) end end)}, -- chụp tai sắt
	t1, t2, t3, t4,
	{"VuKhi", V(0.98,2.72,-0.1), GAN(function(b) -- kèn: miệng ngậm dưới tay 2 stud, ống thẳng rồi uốn về +Z, loe hình chuông
		local d = {0.13,0.12,0.15,0.18,0.22,0.27,0.34,0.46,0.72,1.18} local goc, dai = {0,0,0,3,8,17,30,44,54}, {0.5,1.1,1,0.95,0.85,0.8,0.75,0.65,0.55} local x, y, z = 0.98, 0.75, -0.1 local vs, F = {}, nil
		for i = 1, 10 do local a = rad(goc[math.min(i,9)]) F = CF(x,y,z)*CFrame.Angles(a,0,0) vs[i] = {} for j = 1, 7 do local t = 2*pi*(j-0.5)/7 vs[i][j] = (b.B*F*CF(cos(t)*d[i],0,sin(t)*d[i])).Position end if i < 10 then y += cos(a)*dai[i] z += sin(a)*dai[i] end end
		b.l(vs, 0.07, DONG, ME) for _, i in {1,4,7} do b.vien(vs[i], {0.1,0.13}, DO(DONG,1.22), ME) end b.vien(vs[10], {0.16,0.2}, DO(DONG,1.25), ME) P(b.m, V(1.6,0.06,1.6), b.B*F*CF(0,-0.3,0)*G(0,22.5,0), TOI, FB)
		local g = b.B*CF(0.98,2.72,-0.1) for i = 0, 3 do P(b.m, V(0.42,0.13,0.42), g*CF(0,-0.3+i*0.2,0)*G(0,i*20,0), DAY, LE) end -- da quấn chỗ nắm
		local h1, h2 = vs[6][2], vs[7][2] for i, p in {vs[5][3], vs[6][3], vs[7][3]} do b.t(p, p+b.B:VectorToWorldSpace(V(0.1,-0.05,0.5)), p+b.B:VectorToWorldSpace(V(0.05,-1.3-i*0.25,0.3)), 0.05, i%2 == 0 and DO2 or DO1) end end)}})
kho.Parent = SS for _, x in bao do print(x) end
