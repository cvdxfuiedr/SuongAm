-- LÍNH VÀ BOSS NHỎ MAP 1, ĐỢT BA, theo bộ D. Dựng vào ServerStorage.Map1_Quai2 rồi tách ra art/Map1_Quai2.rbxm bằng tools/tach-quai.mjs.
-- Tên, bộ phận, điểm xoay (Khop) đúng như art/Quai.rbxm, QuaiMoi.rbxm, SuKien.rbxm để dáng trong MobPoses chạy y cũ: chân ở y = 0, mặt -Z, vũ khí dựng đứng.
-- Quạ Chân Sắt chưa có trong code: tên và bộ phận là đề xuất, xem tools/map1/README.md.
--@chep trum.luau | do local NON, TON | local function GIAP2
NGAU = Random.new(63) local SS = game:GetService("ServerStorage") local cu = SS:FindFirstChild("Map1_Quai2") if cu then cu:Destroy() end local kho = Instance.new("Folder") kho.Name = "Map1_Quai2"
--@chep linh.luau | local THEP, THEP2 | ---------------------------------------------------------------- 1. LÍNH
--@chep trum-khop.luau | local SANG, XUONG | ---------------------------------------------------------------- 1. KẺ GÁC
local NGA, NGA2 = C3(150,140,120), C3(118,110,96) -- vải lễ trắng ngà đã ố
local LONG, LONG2 = C3(62,58,56), C3(46,43,43) -- lông thú ám tro
-- thú bốn chân: vòng quanh trục Z, chân nhiều đốt, bàn chân có vuốt
local function VZ(b, z, y, rx, ry, n) local q = {} for i = 1, n do local a = 2*pi*(i-0.5)/n q[i] = b.p(cos(a)*rx, y+sin(a)*ry, z) end return q end
local function CHAN4(b, s, ds, day, c1, c2, vuot) for i = 1, #ds-1 do local u, w = ds[i], ds[i+1] b.ong(b.p(s*u[1],u[2],u[3]), b.p(s*w[1],w[2],w[3]), day*(u[4] or 1), day*(w[4] or 1), 5, day*0.2, i%2 == 1 and c1 or c2, FB) end
	local e = ds[#ds] local k = day*1.5 P(b.m, V(k*1.35,k*0.62,k*1.7), b.B*CF(s*e[1],k*0.31,e[3]-k*0.45), c2, FB) for i = -1, 1 do HA.NON(b.m, b.B*CF(s*e[1]+i*k*0.42,k*0.3,e[3]-k*1.2)*G(-105,0,0), k*0.34, k*0.4, 0.02, 0.02, k*0.75, MAU(vuot or DEN0,ME), ME) end end

---------------------------------------------------------------- 1. VỆ BINH LỄ: cao gầy, áo lễ trắng ngà chẻ tà, mũ nhọn hai cánh đồng, mặt nạ trơn, một mảnh khoác vai trái, giáo nghi lễ dài có tua đỏ
local lq = {day=0.3,ban=0.86,lot=NAU2,tren=NGA2,vlt=FB,duoi=THEP2,bao=THEP,khuyu=DONG,gang=NAU2, them=function(b, s) local X = b.B*CF(s*1.08,4.92,0)*G(0,0,s*-16)
	for i = 0, 2 do local r = 0.36+i*0.13 VAI(b.m, VONG(X,0.42-i*0.28,r*0.55,r*0.66,6), VONG(X,0.08-i*0.28,r+0.1,r+0.14,6), X, 0.07, i%2 == 0 and THEP or THEP2, true, s) end
	if s == -1 then for i = 0, 3 do local z0, z1 = -0.62+i*0.34, -0.28+i*0.34 PAN(b.m, b.p(-1.14,5.24,z0*0.8), b.p(-1.14,5.24,z1*0.8), b.p(-1.78,3.2,z0*1.25), b.p(-1.78,3.2,z1*1.25), 0.06, i%2 == 0 and DO1 or DO2, FB) b.t(b.p(-1.78,3.24,z0*1.25), b.p(-1.78,3.24,z1*1.25), b.p(-1.86,2.2+(i%2)*0.45,(z0+z1)*0.62), 0.06, i%2 == 0 and DO1 or DO2) end end end}
local l1, l2, l3, l4 = TAYCHAN({1.02,4.92}, {1.23,2.56,-0.05}, 0.47, 2.71, lq, {day=0.33,tren=NAU2,vlt=FB,duoi=THEP2,giay=THEP2,vlg=ME,goi=DONG})
CON("VeBinhLe", {
	{"Than", V(0,2.71,0), GAN(function(b) local n = 8 local p = b.p
		b.l({b.v(3.05,0.6,0.48,n), b.v(4.1,0.8,0.68,n,0,-0.05), b.v(4.85,0.84,0.58,n), b.v(5.22,0.4,0.36,n)}, 0.08, THEP, ME) b.k(0.86,2,0.62,0,3.95,0,SATDEN,ME) b.n(p(0,3.2,-0.56), p(0,4.9,-0.68), {0.12,0.16}, DONG) for s = -1, 1, 2 do b.n(p(s*0.06,4.1,-0.7), p(s*0.66,4.7,-0.52), {0.09,0.09}, DONG) end
		b.l({b.v(3,0.66,0.54,n), b.v(3.24,0.66,0.54,n)}, 0.08, DAY, LE) b.k(0.34,0.34,0.1,0,3.12,-0.58,DONG,ME,G(0,0,45))
		b.vay(3,{0.64,0.52},0.95,{0.98,0.88},n,0,{0.6,0.15,0.42,0.2,0.65,0.3}, NGA, NGA2) -- áo lễ dài, tà nhọn
		PAN(b.m, p(-0.36,3,-0.62), p(0.36,3,-0.62), p(-0.42,1.4,-0.98), p(0.42,1.4,-0.98), 0.07, DO1, FB) b.t(p(-0.42,1.42,-0.98), p(0.42,1.42,-0.98), p(0,0.55,-1.08), 0.07, DO1) for s = -1, 1, 2 do b.n(p(s*0.37,2.98,-0.66), p(s*0.43,1.4,-1.02), {0.07,0.06}, DONG) end VANH(b.m, b.B*CF(0,2.1,-0.86)*G(-13,0,0), 0.24, 0.08, 0.07, 8, DONG, ME)
		b.l({b.v(5.3,0.36,0.36,n), b.v(4.72,1,0.72,n,0,0.03,0.05)}, 0.07, NGA2, FB) for s = -1, 1, 2 do b.k(0.3,0.3,0.1,s*0.6,4.78,-0.6,DONG,ME,G(0,0,45)) end end)},
	{"Dau", V(0,5.25,0), GAN(function(b) local n = 8 local p = b.p local v0, v1, v2, v3 = b.v(5.22,0.38,0.4,n), b.v(5.85,0.46,0.52,n), b.v(6.2,0.42,0.46,n), b.v(7.25,0.04,0.05,n,0,0.16) b.l({v0,v1}, 0.08, THEP2, ME) b.l({v1,v2,v3}, 0.08, THEP, ME) b.vien(v1, {0.08,0.09}, DONG)
		for s = -1, 1, 2 do b.t(p(0,5.12,-0.58), p(0,6,-0.68), p(s*0.42,5.86,-0.3), 0.08, SANG, ME) b.t(p(0,5.12,-0.58), p(s*0.42,5.86,-0.3), p(s*0.32,5.18,-0.24), 0.08, THEP, ME) b.k(0.26,0.06,0.05,s*0.19,5.76,-0.63,TOI,FB,G(0,s*-28,s*8)) b.k(0.07,0.04,0.04,s*0.17,5.76,-0.66,THAN,M.Neon)
			for i = 0, 3 do local a = 62-i*17 local X = b.B*CF(s*0.44,5.95-i*0.05,0.02+i*0.05)*G(0,s*-14,s*(a-90)) TAMG(b.m, X, 0.13, 1.42-i*0.24, 0.07, i%2 == 0 and DONG or THEP2, ME) end end -- hai cánh đồng xòe
		b.n(p(0,6.02,-0.68), p(0,7.2,0.12), {0.08,0.1}, DONG) end)},
	l1, l2, l3, l4,
	{"VuKhi", V(1.23,2.42,-0.08), GAN(function(b) local F = b.B*CF(1.23,2.42,-0.08) local function f(x,y,z) return (F*CF(x,y,z)).Position end
		b.n(f(0,-1.9,0), f(0,4.35,0), 0.15, S.go2, WD) non(b, F*CF(0,-1.85,0)*G(180,0,0), 0.24, 0.04, 0.5, THEP2) for i = 0, 2 do P(b.m, V(0.21,0.1,0.21), F*CF(0,-0.3+i*0.3,0)*G(0,i*30,0), DAY, LE) end for _, y in {1.4,2.9,4.1} do P(b.m, V(0.24,0.12,0.24), F*CF(0,y,0)*G(0,45,0), DONG, ME) end
		non(b, F*CF(0,4.2,0), 0.2, 0.42, 0.32, DONG) HA.LUOI(b.m, F*CF(0,4.45,0), 1.75, 0.56, 0.14, MAU(SANG,ME), ME, 1) for s = -1, 1, 2 do HA.LUOI(b.m, F*CF(s*0.16,4.36,0)*G(0,0,s*-62), 0.7, 0.24, 0.12, MAU(THEP,ME), ME, 0.5) b.n(f(s*0.62,4.66,0), f(s*0.72,5.12,0), {0.1,0.1}, THEP) end
		for i = 0, 4 do HA.NEP(b.m, f(cos(i*1.26)*0.1,4.1,sin(i*1.26)*0.1), f(cos(i*1.26)*0.24,3.25-(i%2)*0.22,sin(i*1.26)*0.24), 0.16, MAU(i%2 == 0 and DO1 or DO2,FB), 45, FB) end end)}})

---------------------------------------------------------------- 2. KẺ NÉM VẠC: to bè, bụng phệ quấn tạp dề da, đầu úp nồi sắt, lưng cõng lò than có ống khói, tay cầm vạc than cán ngắn
local nq = {day=0.56,ban=1.35,lot=NAU2,tren=NAU,vlt=FB,duoi=DAY,vld=LE,bao=RI,khuyu=NAU2,gang=NAU2, them=function(b, s) local X = b.B*CF(s*1.9,6.1,0)*G(0,0,s*-20)
	if s == 1 then for i = 0, 1 do local r = 0.6+i*0.22 VAI(b.m, VONG(X,0.6-i*0.5,r*0.6,r*0.72,6), VONG(X,0-i*0.5,r+0.16,r+0.22,6), X, 0.1, i == 0 and RI or THEP2, i == 1, s) end P(b.m, V(0.7,0.1,0.85), X*CF(0,0.61,0), RI, ME) else for i = 0, 2 do b.k(1.25-i*0.1,0.24,1.3-i*0.1,-1.98-i*0.02,5.5-i*0.5,0,i%2 == 0 and DAY or NAU2,LE,G(0,0,8+i*3)) end end end}
local n1, n2, n3, n4 = TAYCHAN({1.78,6.12}, {2.04,3.2,-0.06}, 0.86, 3.37, nq, {day=0.62,tren=NAU2,vlt=FB,duoi=DAY,vld=LE,giay=C3(54,44,38),goi=RI})
CON("KeNemVac", {
	{"Than", V(0,3.37,0), GAN(function(b) local n = 8 local p = b.p
		b.l({b.v(3.3,1.15,0.98,n), b.v(4.2,1.62,1.45,n,0,-0.2), b.v(5.3,1.6,1.25,n,0,-0.05), b.v(6.25,1.45,0.95,n), b.v(6.7,0.62,0.56,n)}, 0.12, NAU, FB) b.k(1.9,3,1.4,0,4.9,0,NAU2,FB)
		-- tạp dề da vá, hai quai, đai móc xích
		for i, q in {{-0.95,-0.32},{-0.32,0.32},{0.32,0.95}} do local k = i == 2 and 0.14 or 0 PAN(b.m, p(q[1]*0.7,5.7,-1.16-k), p(q[2]*0.7,5.7,-1.16-k), p(q[1],4.1,-1.66-k), p(q[2],4.1,-1.66-k), 0.09, i == 2 and C3(112,82,58) or DAY, LE) PAN(b.m, p(q[1],4.12,-1.66-k), p(q[2],4.12,-1.66-k), p(q[1]*1.1,2.1,-1.5-k), p(q[2]*1.1,2.1,-1.5-k), 0.09, i == 2 and DAY or NAU2, LE) b.t(p(q[1]*1.1,2.13,-1.5-k), p(q[2]*1.1,2.13,-1.5-k), p((q[1]+q[2])*0.52,1.5+(i%2)*0.3,-1.5-k), 0.09, i == 2 and DAY or NAU2, LE) end
		for s = -1, 1, 2 do b.n(p(s*0.62,5.7,-1.18), p(s*0.8,6.55,-0.4), {0.12,0.26}, DAY, LE) b.n(p(s*0.8,6.55,-0.45), p(s*0.85,6.3,1), {0.12,0.26}, DAY, LE) end b.l({b.v(3.5,1.36,1.2,n,0,-0.12), b.v(3.85,1.5,1.34,n,0,-0.16)}, 0.1, DAY, LE) b.k(0.62,0.62,0.14,0,3.72,-1.76,RI,ME,G(0,0,45)) for i = 0, 3 do b.k(0.12,0.34,0.24,1.42,3.5-i*0.28,-0.55,SATDEN,ME,G(0,i*90,0)) end
		b.vay(3.4,{1.2,1.04},2.1,{1.42,1.26},n,0,{0.5,0.2,0.66,0.3}, NAU, NAU2) for i = 0, 2 do local x = -1.05+i*0.34 PAN(b.m, p(x,3.9,-1.6-i*0.12), p(x+0.36,3.9,-1.7-i*0.12), p(x-0.06,2.7+i*0.1,-1.72-i*0.08), p(x+0.32,2.7+i*0.1,-1.78-i*0.08), 0.07, i%2 == 0 and DO1 or DO2, FB) end
		-- lò than cõng lưng: thùng sắt tám cạnh, đai đồng, cửa lò đỏ, ống khói lệch, xẻng cắm
		local L = b.B*CF(0.1,4,1.82)*G(-7,0,0) vo(b, L, {{0.86,0},{1.08,0.4},{1.08,2.5},{0.8,2.95},{0.4,3.1}}, 8, 0.14, 1, SATDEN) for _, y in {0.5,2.3} do vo(b, L, {{1.14,y},{1.14,y+0.22}}, 8, 0.12, 1, RI) end
		P(b.m, V(0.95,1.05,0.12), L*CF(0,1.4,1.04), TOI, FB) for i = -1, 1 do P(b.m, V(0.12,0.85,0.08), L*CF(i*0.26,1.4,1.1), LUA, M.Neon) P(b.m, V(0.1,1.1,0.12), L*CF(i*0.26+0.13,1.4,1.16), THEP2, ME) end for _, y in {0.85,1.95} do P(b.m, V(1.1,0.12,0.16), L*CF(0,y,1.14), RI, ME) end
		b.n((L*CF(-0.35,2.8,0.1)).Position, (L*CF(-0.55,5,0.35)).Position, 0.46, SATDEN) P(b.m, V(0.68,0.2,0.68), L*CF(-0.55,5,0.35)*G(8,0,6), RI, ME) P(b.m, V(0.6,0.12,0.6), L*CF(-0.42,3.9,0.2)*G(8,0,6), RI, ME) b.n((L*CF(0.45,2.9,0)).Position, (L*CF(0.95,4.7,0.1)).Position, 0.14, S.go2, WD) P(b.m, V(0.62,0.8,0.1), L*CF(1.06,5.05,0.12)*G(0,0,-16), THEP2, ME) end)},
	{"Dau", V(0,6.53,0), GAN(function(b) local n = 8 local p = b.p b.k(0.8,0.7,0.8,0,6.75,0,NAU2,FB) local D = b.B*CF(0,6.72,-0.12)*G(-5,0,3) -- nồi sắt úp, khoét khe mắt, quai nồi hai bên
		vo(b, D, {{0.76,-0.12},{0.74,0.62},{0.62,1.1},{0.3,1.36},{0.05,1.4}}, 8, 0.12, 1, SATDEN) vo(b, D, {{0.84,-0.2},{0.84,0.04}}, 8, 0.12, 1, RI) P(b.m, V(1.05,0.2,0.12), D*CF(0,0.5,-0.7), TOI, FB) for s = -1, 1, 2 do P(b.m, V(0.16,0.08,0.05), D*CF(s*0.25,0.5,-0.78), THAN, M.Neon) for i = 0, 2 do P(b.m, V(0.07,0.24,0.06), D*CF(s*(0.12+i*0.17),0.16,-0.73+i*0.02), TOI, FB) end b.n((D*CF(s*0.7,0.72,0)).Position, (D*CF(s*1.02,0.86,0)).Position, {0.14,0.4}, RI) b.n((D*CF(s*1,0.9,0)).Position, (D*CF(s*1,0.46,0)).Position, {0.12,0.4}, RI) end
		b.n(p(-0.6,7.62,-0.62), p(0.1,7.95,-0.3), {0.06,0.09}, THEP) end)},
	n1, n2, n3, n4,
	{"VuKhi", V(2.04,3.01,-0.1), GAN(function(b) local F = b.B*CF(2.04,3.01,-0.1) local function f(x,y,z) return (F*CF(x,y,z)).Position end
		b.n(f(0,-1.1,0), f(0,1.35,0), 0.3, S.go2, WD) P(b.m, V(0.46,0.3,0.46), F*CF(0,-1.15,0)*G(0,45,0), RI, ME) for i = 0, 3 do P(b.m, V(0.38,0.14,0.38), F*CF(0,-0.45+i*0.3,0)*G(0,i*24,0), DAY, LE) end
		vo(b, F*CF(0,1.2,0), {{0.3,0},{0.85,0.3},{1.18,0.95},{1.1,1.6}}, 8, 0.16, 1, SATDEN) vo(b, F*CF(0,1.2,0), {{1.12,1.5},{1.32,1.6},{1.3,1.78}}, 8, 0.16, 1, RI) vo(b, F*CF(0,1.2,0), {{1.24,0.86},{1.24,1.02}}, 8, 0.1, 1, RI)
		for i = 0, 3 do local X = F*G(0,i*90,0) b.n((X*CF(0,0.9,-0.18)).Position, (X*CF(0,2.2,-1.22)).Position, {0.18,0.14}, THEP2) non(b, X*G(0,45,0)*CF(0,2.95,-1.16)*G(-24,0,0), 0.26, 0.03, 0.5, THEP2) end -- bốn thanh ôm, bốn gai miệng vạc
		P(b.m, V(1.75,0.16,1.75), F*CF(0,2.62,0), DEN0, SL) for i = 0, 7 do local a = i*2.4 local r = 0.25+(i%4)*0.2 P(b.m, V(0.42,0.36,0.44)*(0.8+(i%3)*0.18), F*CF(cos(a)*r,2.8+(i%2)*0.08,sin(a)*r)*G(i*37,i*53,i*21), i%3 == 0 and C3(150,86,44) or i%3 == 1 and DEN0 or C3(38,34,34), i%3 == 0 and M.Neon or M.Slate) end end)}})

---------------------------------------------------------------- 3. CHÓ TRO: chó săn gầy trơ sườn, bờm tro, vòng cổ gai, vết nứt than dọc sườn
CON("ChoTro", {
	{"Than", V(0,2,0.2), GAN(function(b) local p = b.p local n = 8
		local vs = {} for i, q in {{-1.75,2.35,0.28,0.36},{-1.05,2.02,0.5,0.74},{-0.1,2.08,0.46,0.62},{1,2.26,0.3,0.36},{1.75,2.12,0.4,0.48},{2.15,2.2,0.16,0.22}} do vs[i] = VZ(b, q[1], q[2], q[3], q[4], n) end b.l(vs, 0.07, LONG, FB) b.k(0.5,0.7,2.4,0,2.1,0,LONG2,FB)
		for s = -1, 1, 2 do for i = 0, 4 do local z = -1.15+i*0.42 local r = 0.52-i*0.045 b.n(p(s*0.16,2.68-i*0.02,z-0.08), p(s*(r+0.03),2.1,z), {0.07,0.12}, XUONG, M.Slate) b.n(p(s*(r+0.03),2.12,z), p(s*r*0.62,1.55+i*0.1,z+0.14), {0.06,0.1}, XUONG, M.Slate) if i < 3 then b.n(p(s*(r-0.01),2.3,z+0.21), p(s*(r-0.03),1.86,z+0.24), {0.05,0.05}, LUA, M.Neon) end end
			P(b.m, V(0.16,0.8,0.7), b.B*CF(s*0.5,2.1,-1.2)*G(0,s*8,s*-6), LONG2, FB) P(b.m, V(0.14,0.75,0.75), b.B*CF(s*0.4,2.05,1.6)*G(0,0,s*-5), LONG2, FB) end
		for i = 0, 7 do local z = -1.3+i*0.45 non(b, b.B*CF(0,2.62-math.abs(i-1.5)*0.03,z)*G(28,0,0), 0.16, 0.02, i < 3 and 0.42 or 0.28, DEN0) end end)},
	{"Dau", V(0,2.4,-1.6), GAN(function(b) local p = b.p local n = 6 b.ong(p(0,2.35,-1.35), p(0,2.78,-2.2), 0.42, 0.32, 6, 0.07, LONG2, FB)
		b.l({VZ(b,-2.02,2.92,0.24,0.26,n), VZ(b,-2.4,2.95,0.34,0.31,n), VZ(b,-2.75,2.9,0.26,0.24,n), VZ(b,-3.4,2.76,0.13,0.12,n)}, 0.06, LONG, FB) b.k(0.4,0.34,0.5,0,2.9,-2.4,LONG2,FB) b.k(0.2,0.12,0.12,0,2.84,-3.42,TOI,LE)
		b.n(p(0,2.62,-2.4), p(0,2.42,-3.18), {0.26,0.09}, LONG2, FB) for s = -1, 1, 2 do for i = 0, 3 do non(b, b.B*CF(s*0.12,2.68-i*0.012,-2.8-i*0.17)*G(180,0,0), 0.07, 0.01, i == 3 and 0.26 or 0.15, XUONG) end non(b, b.B*CF(s*0.11,2.44,-3.08), 0.07, 0.01, 0.24, XUONG)
			b.k(0.06,0.07,0.13,s*0.265,3,-2.62,THAN,M.Neon,G(0,s*18,0)) b.n(p(s*0.3,3.1,-2.7), p(s*0.24,3.16,-2.36), {0.08,0.08}, XUONG, M.Slate) b.t(p(s*0.14,3.16,-2.2), p(s*0.34,3.02,-2.14), p(s*0.4,3.62,-1.72), 0.06, LONG2) end
		VANH(b.m, b.B*CF(0,2.55,-1.78)*G(62,0,0)*G(90,0,0)*G(90,0,0), 0.46, 0.09, 0.24, 8, DAY, LE) for i = 0, 6 do local a = i*51 local X = b.B*CF(0,2.55,-1.78)*G(-27,0,a) non(b, X*CF(0,0.44,0), 0.14, 0.02, 0.36, THEP) end
		for i = 0, 6 do local a = rad(-66+i*22) HA.NEP(b.m, p(sin(a)*0.28,2.62+cos(a)*0.32,-1.9), p(sin(a)*0.52,2.42+cos(a)*0.62,-1.05-(i%2)*0.22), 0.2, MAU(i%2 == 0 and TRO or LONG2,FB), 45, FB) end end)},
	{"ChanTT", V(-0.5,2,-1.2), GAN(function(b) CHAN4(b, -1, {{0.5,2.1,-1.2,1.35},{0.52,1.2,-0.96,0.9},{0.52,0.52,-1.22,0.7},{0.52,0.1,-1.2,0.75}}, 0.17, LONG, LONG2) end)},
	{"ChanTP", V(0.5,2,-1.2), GAN(function(b) CHAN4(b, 1, {{0.5,2.1,-1.2,1.35},{0.52,1.2,-0.96,0.9},{0.52,0.52,-1.22,0.7},{0.52,0.1,-1.2,0.75}}, 0.17, LONG, LONG2) end)},
	{"ChanST", V(-0.5,2,1.65), GAN(function(b) CHAN4(b, -1, {{0.44,2.2,1.6,1.7},{0.52,1.3,1.32,1},{0.52,0.68,1.98,0.66},{0.52,0.1,1.78,0.75}}, 0.17, LONG, LONG2) end)},
	{"ChanSP", V(0.5,2,1.65), GAN(function(b) CHAN4(b, 1, {{0.44,2.2,1.6,1.7},{0.52,1.3,1.32,1},{0.52,0.68,1.98,0.66},{0.52,0.1,1.78,0.75}}, 0.17, LONG, LONG2) end)},
	{"Duoi", V(0,2.4,2), GAN(function(b) local p = b.p b.ong(p(0,2.35,1.95), p(0,2.12,2.7), 0.13, 0.1, 5, 0.04, LONG, FB) b.ong(p(0,2.12,2.7), p(0,2.28,3.4), 0.1, 0.03, 5, 0.03, LONG2, FB) for i = 0, 2 do HA.NEP(b.m, p(0,2.16,2.6+i*0.24), p((i-1)*0.12,1.82+i*0.1,2.95+i*0.24), 0.13, MAU(TRO,FB), 45, FB) end end)}})
---------------------------------------------------------------- 4. KẺ NỆN HUYỆT: phu đào huyệt gù lưng, trùm khăn liệm, vác bia mộ xích trên lưng, búa là cả một tảng bia bó đai sắt
local DAM, DAM2 = C3(112,108,102), C3(86,84,82) -- đá bia mộ
local function BIA(b, X, w, h, d, c, chu) -- bia mộ: thân phẳng, đỉnh nhọn, thánh giá khắc nổi
	P(b.m, V(w,h,d), X*CF(0,h/2,0), c, SL) TAMG(b.m, X*CF(0,h,0), w/2, w*0.55, d, c, SL) P(b.m, V(w+0.12,0.16,d+0.12), X*CF(0,h-0.02,0), DO(c,1.15), SL) if chu then P(b.m, V(w*0.12,h*0.6,0.08), X*CF(0,h*0.52,d/2+0.03), DO(c,0.6), SL) P(b.m, V(w*0.5,w*0.12,0.08), X*CF(0,h*0.66,d/2+0.03), DO(c,0.6), SL) end end
local bq = {day=0.6,ban=1.45,lot=NAU2,tren=TRO,vlt=FB,duoi=NAU,vld=FB,bao=SATDEN,khuyu=NAU2,gang=NAU2, them=function(b, s, S0, E, H) local X = b.B*CF(s*2.4,6.8,-0.1)*G(0,0,s*-20)
	if s == 1 then for i = 0, 1 do local r = 0.66+i*0.24 VAI(b.m, VONG(X,0.66-i*0.52,r*0.6,r*0.72,6), VONG(X,0.04-i*0.52,r+0.16,r+0.22,6), X, 0.1, i == 0 and SATDEN or THEP2, i == 1, s) end P(b.m, V(0.75,0.1,0.9), X*CF(0,0.67,0), SATDEN, ME)
	else P(b.m, V(1.5,0.4,1.5), X*CF(0,0.45,0)*G(0,18,0), DAM2, SL) P(b.m, V(1.15,0.36,1.1), X*CF(0.05,0.78,0)*G(0,-12,4), DAM, SL) for i = 0, 2 do b.n(b.p(-2.95+i*0.2,6.75,-0.7+i*0.7), b.p(-3.05+i*0.1,5.35+(i%2)*0.35,-0.75+i*0.7), {0.09,0.5}, TRO2, FB) end end
	for i = 0, 2 do b.k(1-i*0.04,0.13,1.02-i*0.04,s*2.68,4.3-i*0.32,-0.05,i == 1 and SATDEN or DAY,i == 1 and ME or LE,G(0,0,s*3)) end end}
local b1, b2, b3, b4 = TAYCHAN({2.3,6.8}, {2.7,3.2,-0.06}, 0.95, 3.3, bq, {day=0.66,tren=NAU2,vlt=FB,duoi=TRO,vld=FB,giay=C3(50,42,38),goi=SATDEN})
CON("CanhMoBua", {
	{"Than", V(0,3.3,0), GAN(function(b) local n = 8 local p = b.p
		b.l({b.v(3.3,1.15,0.95,n), b.v(4.4,1.45,1.2,n,0,-0.12), b.v(5.8,1.95,1.45,n,0,-0.12), b.v(7,1.85,1.3,n,0,0.1), b.v(7.75,0.95,0.8,n,0,0.05)}, 0.12, TRO, FB) b.k(2.4,3.6,1.6,0,5.4,0,NAU2,FB)
		for i = 0, 3 do local y = 4.5+i*0.72 b.n(p(-1.35-i*0.15,y,-1.02), p(1.35+i*0.15,y+0.42*(i%2 == 0 and 1 or -1),-1.12), {0.1,0.24}, i%2 == 0 and NGA2 or NAU, FB) end -- băng liệm quấn chéo
		b.l({b.v(3.4,1.3,1.1,n), b.v(3.8,1.36,1.16,n)}, 0.12, DAY, LE) VANH(b.m, b.B*CF(0,3.6,-1.2), 0.36, 0.12, 0.14, 8, RI, ME)
		b.vay(3.4,{1.24,1.04},1.5,{1.6,1.42},n,0.05,{0.7,0.2,0.95,0.35,0.55}, TRO, TRO2) PAN(b.m, p(-0.5,3.45,-1.18), p(0.5,3.45,-1.18), p(-0.55,1.9,-1.5), p(0.55,1.9,-1.5), 0.08, DO1, FB) b.t(p(-0.55,1.93,-1.5), p(0.1,1.93,-1.5), p(-0.3,0.95,-1.55), 0.08, DO1) b.t(p(0.05,1.93,-1.5), p(0.55,1.93,-1.5), p(0.35,1.35,-1.55), 0.08, DO2)
		-- bia mộ sau lưng, hai vòng xích sắt vắt qua ngực
		BIA(b, b.B*CF(0.15,4.1,1.62)*G(-9,0,5), 2.5, 3.9, 0.5, DAM, true) for s = -1, 1, 2 do for i = 0, 6 do local t = i/6 b.k(0.17,0.44,0.13,s*(1.35-t*1.15),7.35-t*3.1,-0.85-0.55*sin(t*pi),SATDEN,ME,G(0,i*90,s*-22)) end b.n(p(s*1.35,7.4,-0.75), p(s*1.2,7.2,1.7), {0.16,0.16}, SATDEN) end
		b.l({b.v(8,0.7,0.66,n,0,-0.1), b.v(7.25,1.75,1.3,n,0,-0.05,0.09)}, 0.09, TRO2, FB) end)},
	{"Dau", V(0,7,-0.8), GAN(function(b) local n = 8 local D = b.B*CF(0,7,-1.15)*G(-14,0,0) local d = BO(b.m, D) local p = d.p d.k(0.85,1.1,0.85,0,0.55,0,TOI,FB) -- khăn trùm sâu, mặt nạ xương hàm rộng, đinh sắt đóng trên trán
		local v1, v2, v3, v4 = d.v(-0.2,0.74,0.72,n,0,0.05), d.v(0.7,0.8,0.86,n,0,0.05), d.v(1.25,0.6,0.7,n,0,0.2), d.v(1.62,0.1,0.14,n,0,0.6) for i, q in {{v1,v2},{v2,v3},{v3,v4}} do for j = 1, n do local k = j%n+1 if not (i < 3 and j == 6) then PAN(b.m, q[1][j], q[1][k], q[2][j], q[2][k], 0.1, j%2 == 0 and TRO or TRO2, FB) end end end
		d.k(0.72,0.5,0.12,0,0.86,-0.6,XUONG,SL) d.k(0.6,0.55,0.12,0,0.28,-0.62,XUONG,SL) for s = -1, 1, 2 do d.k(0.22,0.17,0.06,s*0.19,0.78,-0.66,TOI,FB) d.k(0.09,0.08,0.05,s*0.19,0.78,-0.69,THAN,M.Neon) non(d, D*CF(s*0.2,1.1,-0.62)*G(-70,0,s*-14), 0.09, 0.05, 0.42, SATDEN) end for i = -2, 2 do d.k(0.06,0.3,0.05,i*0.11,0.24,-0.69,TOI,FB) end end)},
	b1, b2, b3, b4,
	{"VuKhi", V(2.7,3,-0.1), GAN(function(b) local F = b.B*CF(2.7,3,-0.1) local function f(x,y,z) return (F*CF(x,y,z)).Position end
		b.n(f(0,-2,0), f(0,4.4,0), 0.32, S.go2, WD) P(b.m, V(0.52,0.34,0.52), F*CF(0,-2,0)*G(0,45,0), SATDEN, ME) for i = 0, 4 do P(b.m, V(0.42,0.14,0.42), F*CF(0,-0.6+i*0.32,0)*G(0,i*24,0), DAY, LE) end
		-- đầu búa: bia mộ nằm ngang dọc trục Z, hai đai sắt, chêm nhọn trên đỉnh
		local K = F*CF(0,4,0) P(b.m, V(1.35,1.7,3), K, DAM, SL) for s = -1, 1, 2 do P(b.m, V(1.5,1.85,0.26), K*CF(0,0,s*0.85), SATDEN, ME) P(b.m, V(1.55,1.9,0.12), K*CF(0,0,s*1.5), DAM2, SL) for i = 0, 3 do HA.NON(b.m, K*CF((i%2-0.5)*0.8,(i//2-0.5)*1,s*1.55)*G(s*90,45,0), 0.3, 0.3, 0.04, 0.04, 0.36, MAU(THEP2,ME), ME) end P(b.m, V(0.08,1.1,0.18), K*CF(s*0.69,0,0), DO(DAM,0.6), SL) P(b.m, V(0.08,0.18,0.7), K*CF(s*0.69,0.22,0), DO(DAM,0.6), SL) end
		P(b.m, V(0.6,0.24,0.6), K*CF(0,0.95,0), SATDEN, ME) non(b, K*CF(0,1.05,0), 0.36, 0.04, 0.6, THEP2) for i = 0, 3 do P(b.m, V(0.13,0.36,0.1), F*CF(0.3,2.95-i*0.28,0.2)*G(0,i*90,8), SATDEN, ME) end b.t(f(0.1,3.1,-0.25), f(0.1,3.1,0.25), f(0.35,1.7,0.1), 0.06, DO1) end)}})

---------------------------------------------------------------- 5. KẺ GÁC QUAN TÀI: hiệp sĩ gầy cõng quan tài đứng cao quá đầu, xích khóa qua ngực, mũ mỏ quạ khe dọc, kiếm dài mảnh
local GOQ, GOQ2 = C3(82,62,48), C3(62,47,38) -- gỗ quan tài
local kq2 = {day=0.4,ban=1,lot=TOI,tren=THEP2,duoi=THEP,bao=THEP2,khuyu=THEP,gang=SATDEN, them=function(b, s) local X = TAMVAI(b, s, 1.45, 6.05, 24, 3, 0.42, 0.13, 0.4, s == 1 and THEP or THEP2, SATDEN, 0.08) if s == 1 then for i = 0, 1 do non(b, X*G(0,0,-20-i*26)*CF(0,0.6,0), 0.2, 0.02, 0.85-i*0.2, SATDEN) end end end}
local g1, g2, g3, g4 = TAYCHAN({1.35,6}, {1.6,3.05,-0.06}, 0.6, 3.3, kq2, {day=0.43,tren=THEP2,duoi=THEP,giay=THEP2,vlg=ME,goi=RI})
CON("CanhMoKiem", {
	{"Than", V(0,3.3,0), GAN(function(b) local n = 8 local p = b.p
		b.l({b.v(3.6,0.78,0.62,n), b.v(4.8,1.04,0.88,n,0,-0.07), b.v(5.8,1.12,0.76,n), b.v(6.3,0.5,0.46,n)}, 0.1, THEP2, ME) b.k(1.15,2.5,0.85,0,4.85,0,SATDEN,ME) for s = -1, 1, 2 do for i = 0, 2 do b.n(p(s*0.06,4.3+i*0.45,-0.86), p(s*(0.8+i*0.04),4.6+i*0.45,-0.68), {0.09,0.14}, THEP) end end
		b.l({b.v(3.45,0.86,0.7,n), b.v(3.78,0.86,0.7,n)}, 0.1, DAY, LE) b.vay(3.5,{0.82,0.68},1.3,{1.2,1.08},n,0,{0.8,0.25,1,0.4,0.6}, TRO, TRO2)
		PAN(b.m, p(-0.4,3.5,-0.8), p(0.4,3.5,-0.8), p(-0.44,1.7,-1.18), p(0.44,1.7,-1.18), 0.08, DO1, FB) b.t(p(-0.44,1.73,-1.18), p(0.08,1.73,-1.18), p(-0.25,0.7,-1.24), 0.08, DO1) b.t(p(0.04,1.73,-1.18), p(0.44,1.73,-1.18), p(0.28,1.1,-1.22), 0.08, DO2)
		-- quan tài: hông sáu cạnh, nắp ghép ván, thánh giá đồng, đai sắt
		local Q = b.B*CF(0.2,1.7,1.2)*G(-6,0,4) local ng = {{-0.72,0},{-1.28,4.9},{-0.74,6.9},{0.74,6.9},{1.28,4.9},{0.72,0}} local function q(i, z, k) return (Q*CF(ng[i][1]*(k or 1),(ng[i][2]-3.4)*(k or 1)+3.4,z)).Position end
		for i = 1, 6 do local j = i%6+1 PAN(b.m, q(i,0), q(j,0), q(i,0.95), q(j,0.95), 0.12, i%2 == 0 and GOQ or GOQ2, WD) b.n(q(i,0.98,1.05), q(j,0.98,1.05), {0.16,0.14}, RI) end
		for _, z in {0.04,0.95} do PAN(b.m, q(3,z), q(4,z), q(2,z), q(5,z), 0.1, GOQ, WD) PAN(b.m, q(2,z), q(5,z), q(1,z), q(6,z), 0.1, z > 0.5 and GOQ or GOQ2, WD) end for i = -1, 1 do P(b.m, V(0.05,4.6,0.05), Q*CF(i*0.45,2.6,1.02), DO(GOQ2,0.6), WD) end
		P(b.m, V(0.22,3.4,0.12), Q*CF(0,4.3,1.08), DONG, ME) P(b.m, V(1.3,0.22,0.12), Q*CF(0,5.1,1.08), DONG, ME) for _, y in {1.1,3} do P(b.m, V(1.75+y*0.2,0.2,0.14), Q*CF(0,y,1.06), SATDEN, ME) end
		for s = -1, 1, 2 do b.n(p(s*0.95,6.3,0.95), p(s*0.8,6.25,-0.5), {0.15,0.18}, SATDEN) for i = 0, 5 do local t = i/5 b.k(0.13,0.36,0.1,s*(0.8-t*0.74),6.15-t*1.55,-0.6-0.4*sin(t*2.4),SATDEN,ME,G(0,i*90,s*-26)) end end b.k(0.46,0.5,0.2,0,4.5,-1.06,RI,ME) b.k(0.1,0.2,0.06,0,4.46,-1.18,TOI,FB) VANH(b.m, b.B*CF(0,4.75,-1.04), 0.2, 0.08, 0.1, 8, THEP2, ME) end)},
	{"Dau", V(0,6.4,0), GAN(function(b) local n = 8 local p = b.p local v0, v1, v2, v3 = b.v(6.28,0.46,0.48,n), b.v(7,0.54,0.6,n), b.v(7.42,0.46,0.52,n), b.v(7.78,0.1,0.14,n,0,0.12) b.l({v0,v1}, 0.09, THEP2, ME) b.l({v1,v2,v3}, 0.09, THEP, ME) b.vien(v1, {0.08,0.1}, RI)
		for s = -1, 1, 2 do b.t(p(0,6.18,-0.86), p(0,7.2,-0.78), p(s*0.5,6.96,-0.34), 0.09, THEP, ME) b.t(p(0,6.18,-0.86), p(s*0.5,6.96,-0.34), p(s*0.4,6.25,-0.3), 0.09, THEP2, ME) b.n(p(s*0.09,6.92,-0.86), p(s*0.42,6.98,-0.5), {0.07,0.06}, TOI, FB) b.n(p(s*0.14,6.93,-0.85), p(s*0.25,6.95,-0.73), {0.045,0.05}, THAN, M.Neon) for i = 0, 2 do b.k(0.05,0.18,0.05,s*(0.12+i*0.09),6.5,-0.76+i*0.11,TOI,FB) end end b.n(p(0,6.2,-0.88), p(0,7.7,0), {0.08,0.1}, DONG)
		for i = 0, 4 do local a = rad(-60+i*30) HA.NEP(b.m, p(sin(a)*0.5,6.98,cos(a)*0.5), p(sin(a)*0.78,5.75-(i%2)*0.3,cos(a)*0.72), 0.36, MAU(i%2 == 0 and TRO or TRO2,FB), 45, FB) end end)},
	g1, g2, g3, g4,
	{"VuKhi", V(1.6,2.9,-0.1), GAN(function(b) local F = b.B*CF(1.6,2.9,-0.1) local function f(x,y,z) return (F*CF(x,y,z)).Position end b.n(f(0,-1.05,0), f(0,0.75,0), 0.2, NAU2, LE) for i = 0, 3 do P(b.m, V(0.26,0.1,0.26), F*CF(0,-0.75+i*0.4,0)*G(0,i*24,0), RI, ME) end HA.NON(b.m, F*CF(0,-1,0)*G(180,0,0), 0.2, 0.2, 0.36, 0.36, 0.3, MAU(DONG,ME), ME)
		P(b.m, V(0.5,0.34,0.34), F*CF(0,0.86,0), SATDEN, ME) for s = -1, 1, 2 do b.n(f(s*0.2,0.86,0), f(s*0.98,1.02,0), {0.2,0.22}, SATDEN) HA.NON(b.m, F*CF(s*0.95,0.94,0)*G(0,45,0), 0.26, 0.26, 0.1, 0.1, 0.42, MAU(RI,ME), ME) end
		HA.LUOI(b.m, F*CF(0,1,0), 5.5, 0.58, 0.18, MAU(SANG,ME), ME, 1.3) for s = -1, 1, 2 do P(b.m, V(0.1,3.2,0.06), F*CF(0,2.8,s*0.1), DEN0, ME) end P(b.m, V(0.44,0.12,0.26), F*CF(0,1.9,0), RI, ME) end)}})

---------------------------------------------------------------- 6. KẺ CẦM ĐÈN TANG: áo tang dài, mũ rộng vành nhọn, mạng che hai bên, nến cháy trên vai, gậy móc treo đèn lồng
local dq = {day=0.34,ban=0.8,lot=TOI,tren=TRO,vlt=FB,duoi=TRO2,vld=FB,bao=TRO,vlb=FB,khuyu=TRO2,gang=XUONG, them=function(b, s, S0, E, H)
	local C = b.p(s*1.34,3.35,0) b.ong(E, C, 0.34, 0.66, 6, 0.06, TRO, FB) for i = 0, 3 do HA.NEP(b.m, b.p(s*1.3+(i-1.5)*0.24,3.5,0.4), b.p(s*1.35+(i-1.5)*0.3,2.35+(i%2)*0.4,0.55), 0.26, MAU(i%2 == 0 and TRO or TRO2,FB), 45, FB) end -- tay áo loe rách
	for i = 0, 3 do local h = 0.34+((i*3)%4)*0.13 local x, z = s*(1.02+(i%2)*0.26), -0.32+i*0.2 b.k(0.17,h,0.17,x,6.2+h/2,z,XUONG,SL) if i%2 == 0 or s == 1 then b.k(0.07,0.13,0.07,x,6.28+h,z,LUA,M.Neon,G(0,45,0)) end end b.k(0.72,0.16,0.95,s*1.15,6.2,0,NGA2,SL,G(0,0,s*-8)) end}
local d1, d2, d3, d4 = TAYCHAN({1.15,6}, {1.35,3.1,-0.08}, 0.5, 3.4, dq, {day=0.32,tren=TOI,vlt=FB,duoi=TOI,vld=FB,giay=C3(44,40,40)})
CON("CanhMoDen", {
	{"Than", V(0,3.4,0), GAN(function(b) local n = 8 local p = b.p
		b.l({b.v(3.6,0.72,0.58,n), b.v(4.9,0.88,0.68,n), b.v(5.9,0.94,0.62,n), b.v(6.3,0.44,0.42,n)}, 0.08, TRO, FB) b.k(1,2.6,0.7,0,4.9,0,TRO2,FB)
		b.vay(3.7,{0.76,0.62},0.75,{1.42,1.36},10,0.05,{0.62,0.3,0.5,0.2,0.66,0.4}, TRO, TRO2) b.l({b.v(3.6,0.8,0.66,n), b.v(3.84,0.8,0.66,n)}, 0.08, DAY, LE)
		-- khăn lễ tang trắng ngà vắt cổ, hai dải thả trước, thánh giá đồng
		for s = -1, 1, 2 do PAN(b.m, p(s*0.2,6.15,-0.6), p(s*0.56,6.2,-0.5), p(s*0.26,3.6,-0.78), p(s*0.62,3.6,-0.72), 0.07, NGA, FB) PAN(b.m, p(s*0.26,3.62,-0.78), p(s*0.62,3.62,-0.72), p(s*0.32,2,-1.14), p(s*0.72,2,-1.06), 0.07, NGA2, FB) b.t(p(s*0.32,2.02,-1.14), p(s*0.72,2.02,-1.06), p(s*0.56,1.35,-1.2), 0.07, NGA2) b.n(p(s*0.3,2.35,-1.08), p(s*0.7,2.35,-1), {0.08,0.14}, DO1, FB) end b.k(0.12,0.7,0.1,0,4.9,-0.78,DONG,ME) b.k(0.42,0.12,0.1,0,5.02,-0.78,DONG,ME)
		b.l({b.v(6.42,0.4,0.4,n), b.v(5.75,1.16,0.84,n,0,0.03,0.07)}, 0.07, TRO2, FB) for i = 0, 2 do local x = 0.75-i*0.16 b.n(p(x,3.6,-0.55-i*0.06), p(x+0.05,2.8-(i%2)*0.25,-0.75-i*0.06), {0.05,0.05}, SATDEN) VANH(b.m, b.B*CF(x+0.05,2.65-(i%2)*0.25,-0.77-i*0.06), 0.13, 0.05, 0.05, 6, RI, ME) end end)},
	{"Dau", V(0,6.4,0), GAN(function(b) local n = 8 local p = b.p b.k(0.56,1,0.56,0,6.75,0,TOI,FB) b.k(0.52,0.62,0.12,0,6.78,-0.36,XUONG,SL) TAMG(b.m, b.B*CF(0,6.48,-0.36)*G(0,0,180), 0.26, 0.36, 0.12, XUONG, SL) for s = -1, 1, 2 do b.k(0.15,0.12,0.05,s*0.13,6.84,-0.43,TOI,FB) b.k(0.06,0.06,0.04,s*0.13,6.84,-0.46,THAN,M.Neon) b.n(p(s*0.13,6.72,-0.43), p(s*0.12,6.4,-0.43), {0.03,0.03}, TOI, FB) end
		local D = b.B*CF(0,7.24,0.04)*G(9,0,3) local vanh = VONG(D,0,1.3,1.34,n,0,0,0.04) LOFTN(b.m, {vanh, VONG(D,0.18,0.56,0.6,n), VONG(D,0.62,0.44,0.48,n), VONG(D,1.6,0.05,0.06,n,0,0.3)}, 0.07, TRO2, FB) LOFTN(b.m, {VONG(D,0.17,0.62,0.66,n), VONG(D,0.36,0.56,0.6,n)}, 0.06, DO1, FB) b.vien(vanh, {0.07,0.08}, NAU2, FB)
		for i = 0, 6 do local a = rad(-108+i*36) local u, w = a-0.3, a+0.3 local function g(t, r, y) return p(sin(t)*r, y, cos(t)*r) end PAN(b.m, g(u,1.05,7.1), g(w,1.05,7.1), g(u,1.02,6.1), g(w,1.02,6.1), 0.04, i%2 == 0 and TRO or TRO2, FB) b.t(g(u,1.02,6.12), g(w,1.02,6.12), g(a,1.02,5.5-(i%2)*0.3), 0.04, i%2 == 0 and TRO or TRO2) end end)},
	d1, d2, d3, d4,
	{"VuKhi", V(1.35,3.1,-0.1), GAN(function(b) local F = b.B*CF(1.35,3.1,-0.1) local function f(x,y,z) return (F*CF(x,y,z)).Position end
		b.n(f(0,-2.3,0), f(0,4.1,0), 0.18, S.go2, WD) non(b, F*CF(0,-2.2,0)*G(180,0,0), 0.3, 0.06, 0.55, SATDEN) for i = 0, 2 do P(b.m, V(0.26,0.1,0.26), F*CF(0,-0.3+i*0.3,0)*G(0,i*30,0), DAY, LE) end for _, y in {1.9,3.9} do P(b.m, V(0.3,0.16,0.3), F*CF(0,y,0)*G(0,45,0), DONG, ME) end
		local M0 = F*CF(0,0,0)*G(0,-48,0) local q = {{4,0},{4.7,0.12},{5.25,-0.12},{5.5,-0.6},{5.38,-1.15},{5.05,-1.4}} for i = 1, #q-1 do b.n((M0*CF(0,q[i][1],q[i][2])).Position, (M0*CF(0,q[i+1][1],q[i+1][2])).Position, {0.17,0.2}, SATDEN) end non(b, M0*CF(0,5.4,-0.3)*G(14,0,0), 0.2, 0.02, 0.6, SATDEN)
		-- đèn lồng: chóp nhọn, bốn song, lõi lửa, đáy nhọn
		local K = M0*CF(0,4.9,-1.4) P(b.m, V(0.07,0.4,0.12), K*CF(0,0,0), SATDEN, ME) HA.NON(b.m, K*CF(0,-0.55,0), 1.05, 1.05, 0.12, 0.12, 0.5, MAU(SATDEN,ME), ME) P(b.m, V(1.12,0.1,1.12), K*CF(0,-0.58,0), RI, ME) P(b.m, V(0.98,0.14,0.98), K*CF(0,-1.75,0), RI, ME) HA.NON(b.m, K*CF(0,-1.8,0)*G(180,0,0), 0.86, 0.86, 0.06, 0.06, 0.45, MAU(SATDEN,ME), ME)
		for i = 0, 3 do local X = K*G(0,i*90,0) P(b.m, V(0.11,1.1,0.11), X*CF(0.42,-1.16,0.42), SATDEN, ME) P(b.m, V(0.05,1.1,0.05), X*CF(0,-1.16,0.45), SATDEN, ME) TAMG(b.m, X*CF(0,-0.55,0.52), 0.24, 0.36, 0.06, DONG, ME) end P(b.m, V(0.56,0.86,0.56), K*CF(0,-1.18,0)*G(0,45,0), C3(176,112,58), M.Neon) end)}})

---------------------------------------------------------------- 7. QUẠ CHÂN SẮT (chưa có trong code, tên và khớp là đề xuất): quạ khổng lồ bọc mặt nạ và chân giáp sắt. Cánh vẽ dang ngang, hai đốt mỗi bên để gập lại khi đậu
local QUA, QUA2 = C3(52,52,58), C3(38,38,43)
local function LV(b, X, dai, rong, mau) local t = rong*0.9 P(b.m, V(rong,dai-t,0.06), X*CF(0,(dai-t)/2,0), mau, FB) TAMG(b.m, X*CF(0,dai-t,0), rong/2, t, 0.06, mau, FB) end
local function CANH(s, ngoai) return function(b) local p = b.p local x0, L = ngoai and 3 or 0.45, ngoai and 1.5 or 2.6 b.ong(p(s*x0,3.7,-0.3), p(s*(x0+L),ngoai and 3.62 or 3.7,ngoai and -0.1 or -0.3), ngoai and 0.2 or 0.32, ngoai and 0.1 or 0.2, 5, 0.06, QUA2, FB)
	local n = ngoai and 6 or 6 for i = 0, n-1 do local t = i/(n-1) local x = x0+0.15+t*(L-0.1) local goc = ngoai and 14+t*66 or 4+t*8 local dai = ngoai and 2.5+t*0.9 or 2.3+t*0.25 local X = b.B*CF(s*x,3.62-(i%2)*0.05,-0.2)*G(0,s*goc,0)*G(90,0,0) LV(b, X, dai, 0.68, i%2 == 0 and QUA or QUA2) end
	for i = 0, 4 do local x = x0+0.1+i*(L/4.4) LV(b, b.B*CF(s*x,3.72,-0.32)*G(0,s*(ngoai and 14+i*12 or 6),0)*G(88,0,0), ngoai and 1.15 or 1.35, 0.55, i%2 == 0 and TRO or QUA) end -- lông phủ
	if ngoai then for i = 0, 1 do non(b, b.B*CF(s*(3.05+i*0.35),3.72,-0.42)*G(-80,0,s*(-16-i*20)), 0.13, 0.02, 0.5, THEP2) end P(b.m, V(0.44,0.44,0.5), b.B*CF(s*3.02,3.7,-0.28)*G(0,45,0), THEP2, ME) else for i = 0, 2 do b.k(0.62,0.12,0.86-i*0.08,s*(0.85+i*0.56),3.96-i*0.03,-0.24,i%2 == 0 and THEP2 or THEP,ME,G(0,0,s*-5)) b.k(0.1,0.16,0.9-i*0.08,s*(1.14+i*0.56),3.96-i*0.03,-0.24,DONG,ME,G(0,0,s*-5)) end end end end
local function CHANQUA(s) return function(b) local p = b.p b.ong(p(s*0.48,2.5,0.15), p(s*0.55,1.55,0.35), 0.42, 0.24, 6, 0.07, QUA2, FB) b.ong(p(s*0.55,1.7,0.34), p(s*0.55,0.3,-0.05), 0.2, 0.15, 5, 0.06, THEP, ME) for i = 0, 2 do VANH(b.m, b.B*CF(s*0.55,1.4-i*0.4,0.25-i*0.11)*G(90,0,0)*G(16,0,0), 0.24, 0.07, 0.1, 6, i == 1 and DONG or THEP2, ME) end TAMG(b.m, b.B*CF(s*0.55,1.35,0.02)*G(-14,0,0), 0.2, 0.75, 0.08, THEP2, ME)
	for i = -1, 2 do local a = i == 2 and 180 or i*32 local X = b.B*CF(s*0.55,0.2,-0.05)*G(0,-a,0) b.n(X.Position, (X*CF(0,0.05,-0.55)).Position, {0.17,0.17}, THEP2) non(b, X*CF(0,0.1,-0.5)*G(-108,0,0), 0.19, 0.02, 0.55, SANG) end end end
CON("QuaChanSat", {
	{"Than", V(0,2.6,0.2), GAN(function(b) local p = b.p local n = 8 local vs = {} for i, q in {{-1.15,3.85,0.3,0.34},{-0.75,3.5,0.62,0.68},{0,3.1,0.72,0.74},{0.9,2.72,0.52,0.5},{1.6,2.5,0.24,0.2}} do vs[i] = VZ(b, q[1], q[2], q[3], q[4], n) end b.l(vs, 0.08, QUA, FB) b.k(0.8,0.8,1.7,0,3.2,0,QUA2,FB,G(24,0,0))
		for i = 0, 8 do local r, c = i//3, i%3-1 LV(b, b.B*CF(c*0.36,3.7-r*0.44,-1.16+r*0.2+math.abs(c)*0.12)*G(192+r*10,0,c*10), 0.85, 0.42, (r+c)%2 == 0 and QUA2 or TRO) end -- ức lông lớp
		b.n(p(-0.62,3.9,-0.5), p(0.5,2.8,-0.85), {0.09,0.18}, DAY, LE) b.n(p(0.62,3.9,-0.5), p(-0.5,2.8,-0.85), {0.09,0.18}, DAY, LE) VANH(b.m, b.B*CF(0,3.3,-0.98)*G(-16,0,0), 0.24, 0.1, 0.1, 8, DONG, ME) for i = 0, 2 do b.k(0.6-i*0.08,0.09,0.55,0,3.98-i*0.2,-0.2+i*0.5,i%2 == 0 and THEP2 or THEP,ME,G(24,0,0)) end end)},
	{"Dau", V(0,3.9,-1), GAN(function(b) local p = b.p local n = 6 b.ong(p(0,3.8,-0.95), p(0,4.4,-1.35), 0.36, 0.3, 6, 0.07, QUA2, FB) b.l({VZ(b,-1.05,4.55,0.2,0.2,n), VZ(b,-1.35,4.6,0.36,0.34,n), VZ(b,-1.75,4.55,0.3,0.28,n)}, 0.07, QUA, FB) b.k(0.4,0.4,0.5,0,4.55,-1.45,QUA2,FB)
		for s = -1, 1, 2 do b.t(p(0,4.86,-1.2), p(s*0.37,4.68,-1.35), p(0,4.76,-1.95), 0.07, THEP, ME) b.t(p(s*0.37,4.68,-1.35), p(s*0.3,4.4,-1.75), p(0,4.76,-1.95), 0.07, THEP2, ME) b.t(p(0,4.72,-1.85), p(s*0.26,4.42,-1.75), p(0,4.12,-3.05), 0.07, SANG, ME) b.t(p(s*0.26,4.42,-1.75), p(s*0.05,4.32,-1.8), p(0,4.12,-3.05), 0.07, THEP2, ME) b.k(0.06,0.09,0.13,s*0.35,4.56,-1.62,THAN,M.Neon,G(0,s*14,0)) end -- mặt nạ và mỏ sắt
		b.n(p(0,4.88,-1.2), p(0,4.16,-3), {0.08,0.09}, DONG) b.n(p(0,4.28,-1.75), p(0,4.02,-2.62), {0.2,0.08}, SATDEN) for i = 0, 5 do local c = i-2.5 HA.NEP(b.m, p(c*0.08,4.8,-1.15), p(c*0.17,5.02-math.abs(c)*0.12,-0.45-(i%2)*0.15), 0.16, MAU(i%2 == 0 and QUA or TRO,FB), 45, FB) end
		for i = 0, 5 do local a = rad(-100+i*40) HA.NEP(b.m, p(sin(a)*0.3,4.15,-1.1+cos(a)*0.25), p(sin(a)*0.55,3.6,-0.95+cos(a)*0.5), 0.24, MAU(i%2 == 0 and QUA2 or TRO,FB), 45, FB) end end)},
	{"CanhTrai", V(-0.45,3.7,-0.3), GAN(CANH(-1,false))}, {"CanhPhai", V(0.45,3.7,-0.3), GAN(CANH(1,false))}, {"CanhTraiNgoai", V(-3,3.7,-0.3), GAN(CANH(-1,true))}, {"CanhPhaiNgoai", V(3,3.7,-0.3), GAN(CANH(1,true))},
	{"ChanTrai", V(-0.48,2.4,0.15), GAN(CHANQUA(-1))}, {"ChanPhai", V(0.48,2.4,0.15), GAN(CHANQUA(1))},
	{"Duoi", V(0,2.5,1.5), GAN(function(b) for i = -3, 3 do LV(b, b.B*CF(i*0.09,2.52-math.abs(i)*0.03,1.35)*G(0,i*9,0)*G(98,0,0), 2.2-math.abs(i)*0.14, 0.46, i%2 == 0 and QUA or QUA2) end end)}})

---------------------------------------------------------------- 8. CẶP CHÓ XÍCH (boss đêm, code nhân đôi con này): chó ngao khổng lồ, giáp vai và mặt nạ sắt vỡ, vòng cổ gai đeo chuông câm, xích đứt lủng lẳng. Để riêng ra art/Map1_CapCho.rbxm
local cs = SS:FindFirstChild("CapChoXich") if cs then cs:Destroy() end local bcs = TRO
local t1 = {{0.86,4.1,-1.5,1.75},{0.95,2.5,-1.1,1.2},{0.95,1.15,-1.55,0.86},{0.95,0.3,-1.5,0.95}} local t2 = {{0.76,4.3,2,2.1},{0.95,2.7,1.45,1.3},{0.95,1.45,2.7,0.82},{0.95,0.3,2.35,0.95}}
local function CHANCHO(s, ds, truoc) return GAN(function(b) CHAN4(b, s, ds, 0.4, LONG, LONG2, THEP2) local X = b.B*CF(s*1.3,3.9,ds[1][3])
	if truoc then for i = 0, 2 do P(b.m, V(0.14,0.9,1.55-i*0.16), X*CF(s*(0.1+i*0.06),0.2-i*0.62,0)*G(0,0,s*(10-i*4)), i%2 == 0 and THEP2 or THEP, ME) P(b.m, V(0.2,0.12,1.6-i*0.16), X*CF(s*(0.16+i*0.05),-0.22-i*0.62,0), DONG, ME) end for i = 0, 1 do HA.NON(b.m, X*CF(s*0.15,0.35,-0.35+i*0.7)*G(0,0,s*-80), 0.3, 0.3, 0.03, 0.03, 0.62, MAU(DEN0,ME), ME) end
		VANH(b.m, b.B*CF(s*0.95,0.95,-1.55)*G(90,0,0), 0.42, 0.12, 0.3, 6, SATDEN, ME) if s == 1 then for i = 0, 3 do b.k(0.15,0.42,0.3,1.4+i*0.07,0.95-i*0.18,-1.3+i*0.28,SATDEN,ME,G(20,i*90,30)) end end end end) end
local cc = CON("CapChoXich", {
	{"Than", V(0,3.7,0.4), GAN(function(b) local p = b.p local n = 8 local vs = {} for i, q in {{-2.35,4.35,0.7,0.8},{-1.4,3.95,1.15,1.45},{0,3.95,1.02,1.2},{1.4,4.2,0.72,0.8},{2.4,4.2,0.86,0.95},{3,4.3,0.36,0.4}} do vs[i] = VZ(b, q[1], q[2], q[3], q[4], n) end b.l(vs, 0.12, LONG, FB) b.k(1.2,1.5,3.6,0,4,0.2,LONG2,FB)
		for s = -1, 1, 2 do for i = 0, 4 do local z = -0.55+i*0.52 local r = 1.12-i*0.09 b.n(p(s*0.3,5.05-i*0.03,z-0.12), p(s*r,4.15,z), {0.13,0.2}, XUONG, SL) b.n(p(s*r,4.18,z), p(s*r*0.6,3-(-i)*0.14,z+0.24), {0.12,0.18}, XUONG, SL) if i < 4 then b.n(p(s*(r-0.05),4.5,z+0.26), p(s*(r-0.08),3.7,z+0.3), {0.08,0.08}, LUA, M.Neon) end end end
		for i = 0, 6 do local z = -1.9+i*0.72 local h = ({0.9,1.15,1,0.75,0.6,0.5,0.4})[i+1] b.k(0.66-i*0.05,0.16,0.62,0,5.18-math.abs(i-1)*0.05,z,i%2 == 0 and THEP2 or SATDEN,ME) non(b, b.B*CF(0,5.18-math.abs(i-1)*0.05,z)*G(26,0,0), 0.3, 0.02, h, DEN0) end
		for i = 0, 7 do local a = rad(-88+i*25) HA.NEP(b.m, p(sin(a)*0.8,4.35+cos(a)*0.85,-2.05), p(sin(a)*1.35,4.1+cos(a)*1.3,-0.55-(i%2)*0.4), 0.42, MAU(i%2 == 0 and TRO or LONG2,FB), 45, FB) end end)},
	{"Dau", V(0,4.3,-1.9), GAN(function(b) local p = b.p local n = 6 b.ong(p(0,4.25,-1.7), p(0,5.05,-3.2), 0.86, 0.66, 7, 0.12, LONG2, FB)
		b.l({VZ(b,-2.95,5.35,0.5,0.5,n), VZ(b,-3.55,5.4,0.74,0.62,n), VZ(b,-4.2,5.25,0.52,0.44,n), VZ(b,-5.5,5.06,0.3,0.25,n)}, 0.1, LONG, FB) b.k(0.9,0.66,1.1,0,5.3,-3.6,LONG2,FB) b.k(0.4,0.24,0.2,0,5.2,-5.56,TOI,LE) b.k(0.5,0.1,1.4,0,4.9,-4.7,C3(70,34,36),FB)
		for s = -1, 1, 2 do b.t(p(0,6,-3.3), p(s*0.74,5.62,-3.4), p(0,5.62,-4.6), 0.12, THEP, ME) b.t(p(s*0.74,5.62,-3.4), p(s*0.5,5.36,-4.3), p(0,5.62,-4.6), 0.12, THEP2, ME) b.n(p(s*0.78,5.6,-3.38), p(s*0.4,5.42,-4.55), {0.14,0.16}, DONG) b.k(0.1,0.13,0.26,s*0.58,5.3,-4.02,THAN,M.Neon,G(0,s*20,0))
			for i = 0, 4 do non(b, b.B*CF(s*(0.42-i*0.045),4.96-i*0.01,-4.3-i*0.27)*G(180,0,0), 0.13, 0.01, i == 3 and 0.62 or 0.32, XUONG) end b.t(p(s*0.3,5.8,-3.1), p(s*0.72,5.5,-3), p(s*0.95,6.7,-2.3), 0.12, LONG2) b.t(p(s*0.34,5.76,-3.16), p(s*0.6,5.6,-3.1), p(s*0.84,6.35,-2.55), 0.08, C3(70,40,40)) end if true then non(b, b.B*CF(0,5.85,-3.9)*G(-50,0,0), 0.26, 0.02, 0.8, DEN0) end
		-- vòng cổ gai, chuông câm đồng, xích đứt
		local X = b.B*CF(0,4.5,-2.5)*G(-32,0,0) VANH(b.m, X, 0.98, 0.2, 0.5, 10, SATDEN, ME) for i = 0, 9 do if i ~= 5 then non(b, X*G(0,0,i*36)*CF(0,1.02,0), 0.3, 0.02, 0.62, THEP2) end end b.k(0.16,0.5,0.16,0,3.55,-3.1,SATDEN,ME) vo(b, b.B*CF(0,3.4,-3.1), {{0.12,0},{0.3,-0.14},{0.38,-0.7},{0.62,-1.05}}, 8, 0.1, 1, C3(160,120,62)) for i = 0, 3 do b.k(0.17,0.46,0.12,-0.95-i*0.05,4-i*0.34,-2.7,SATDEN,ME,G(0,i*90,0)) end end)},
	{"Ham", V(0,4.85,-3.75), GAN(function(b) local p = b.p b.n(p(0,4.72,-3.55), p(0,4.62,-5.3), {0.66,0.24}, LONG2, FB) b.k(0.4,0.1,1.3,0,4.78,-4.5,C3(92,44,44),FB) for s = -1, 1, 2 do b.n(p(s*0.38,4.76,-3.5), p(s*0.26,4.66,-5.3), {0.14,0.26}, SATDEN) for i = 0, 3 do non(b, b.B*CF(s*(0.33-i*0.03),4.72,-4.3-i*0.3), 0.12, 0.01, i == 3 and 0.55 or 0.28, XUONG) end end end)},
	{"Duoi", V(0,4.5,2.6), GAN(function(b) local p = b.p b.ong(p(0,4.45,2.6), p(0,4.1,4.1), 0.32, 0.24, 6, 0.08, LONG, FB) b.ong(p(0,4.1,4.1), p(0,4.35,5.7), 0.24, 0.06, 6, 0.06, LONG2, FB) for i = 0, 3 do non(b, b.B*CF(0,4.5-i*0.1,3.1+i*0.55)*G(40,0,0), 0.18, 0.02, 0.42, DEN0) end for i = 0, 1 do VANH(b.m, b.B*CF(0,4.27-i*0.17,3.4+i*0.7), 0.32, 0.08, 0.2, 6, SATDEN, ME) end end)},
	{"ChanTT", V(-0.88,3.8,-1.5), CHANCHO(-1, t1, true)}, {"ChanTP", V(0.88,3.8,-1.5), CHANCHO(1, t1, true)}, {"ChanST", V(-0.82,4.1,2.1), CHANCHO(-1, t2)}, {"ChanSP", V(0.82,4.1,2.1), CHANCHO(1, t2)}})
cc.Parent = SS -- tách riêng, không nằm trong Map1_Quai2
kho.Parent = SS for _, x in bao do print(x) end
