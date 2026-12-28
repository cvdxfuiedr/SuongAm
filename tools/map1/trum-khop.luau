-- BA BOSS MAP 1 theo bộ D, chia khớp cho game. Dựng vào ServerStorage.Map1_Trum rồi tách ra art/Map1_Trum.rbxm bằng tools/tach-quai.mjs.
-- Tên bộ phận: KeGacChuong theo ArtNames.BO_PHAN (vũ khí tên Chuy), hai con kia theo MobPoses.PHAN_NGUOI (VuKhi). Vua và Kỵ Sĩ giữ đúng điểm xoay (Khop) của art/QuaiMoi.rbxm.
-- Chân ở y = 0, mặt -Z, tay buông thẳng, vũ khí dựng đứng, tay PHẢI (+X) cầm vũ khí.
--@chep trum.luau | do local NON, TON | local function GIAP2
NGAU = Random.new(91) local SS = game:GetService("ServerStorage") local cu = SS:FindFirstChild("Map1_Trum") if cu then cu:Destroy() end local kho = Instance.new("Folder") kho.Name = "Map1_Trum"
--@chep linh.luau | local THEP, THEP2 | ---------------------------------------------------------------- 1. LÍNH
local SANG, XUONG, TRO, TRO2, DEN0 = C3(170,160,144), C3(150,140,120), C3(66,63,62), C3(52,49,49), C3(58,54,52) -- thép boss, xương, vải tro, vải tro tối, sắt gần đen
local LUA = C3(122,84,58) -- than hồng trên thân boss, tối vì Neon hiện sáng hơn nhiều
local function vo(b, cf, pr, sl, day, ez, c, vl) HA.VO(b.m, cf, pr, sl, 0, 360, day, ez, MAU(c, vl or ME), vl or ME) end
local function non(b, cf, w1, w2, h, c, vl, d1, d2) HA.NON(b.m, cf, w1, d1 or w1, w2, d2 or w2, h, MAU(c, vl or ME), vl or ME) end
local function HONG(b, y, rx, rz, n, lop, w, h, c1, c2, cz) -- tấm hông xếp lớp quanh người, mép đồng
	for i = 0, n-1 do local a = 2*pi*(i+0.5)/n for j = lop-1, 0, -1 do local k = 1+j*0.13 local X = b.B*CF(sin(a)*rx*k,y-j*h*0.78,-cos(a)*rz*k+(cz or 0))*G(0,-math.deg(a),0)*G(-13,0,0) P(b.m, V(w*(1+j*0.08),h,0.1), X, (i+j)%2 == 0 and c1 or c2, ME) P(b.m, V(w*(1+j*0.08)+0.05,0.1,0.15), X*CF(0,-h*0.47,0), DONG, ME) end end end
local function TAMVAI(b, s, cx, cy, ng, n, r0, dr, h, c1, c2, day) -- giáp vai nhiều lớp, mỗi lớp loe hơn lớp trên. trả về khung
	local X = b.B*CF(s*cx,cy,0)*G(0,0,s*-ng) for i = 0, n-1 do local y, r = h*(n*0.5-i*0.78), r0+i*dr local u, w = VONG(X,y,r*0.62,r*0.76,7), VONG(X,y-h,r+dr*0.8,r*1.08+dr*0.8,7) VAI(b.m, u, w, X, day or 0.1, i%2 == 0 and c1 or c2, true, s) end
	P(b.m, V(r0*1.25,0.12,r0*1.5), X*CF(0,h*n*0.5+0.01,0), c1, ME) return X end

---------------------------------------------------------------- 1. KẺ GÁC CHUÔNG: dáng đã chốt ở Map1.TrumLai (tools/map1/trum.luau), lật trái phải để lưỡi hái chuông nằm ở tay PHẢI đúng như code
local kq = {day=0.92,ban=1.9,lot=TOI,tren=THEP2,duoi=SANG,bao=SANG,khuyu=SANG,gang=THEP2, them=function(b, s, S0, E, H)
	local to = s == -1 and 1.22 or 1 local X = TAMVAI(b, s, 2.75, 11.75, 21, 3, 1.02*to, 0.22*to, 0.84*to, SANG, THEP2, 0.12)
	if s == -1 then for i, h in {1.5,2.4,3.1,1,1.8} do non(b, X*G(-48+(i-1)*24,0,0)*CF(0,1.05,0), 0.5, i == 4 and 0.26 or 0.03, h, DEN0) end else for i = 0, 2 do TAMG(b.m, X*CF(-0.5+i*0.5,1.1-i*0.14,0)*G(0,0,-6-i*12), 0.3, 1.5-i*0.4, 0.15, DONG, ME) end end
	if s == -1 then -- xích quấn cổ tay, quả tạ gai treo ngắn dưới nắm tay
		for i = 0, 3 do b.k(0.34,0.5,0.13,-3.72,5.55-i*0.42,-0.15,SATDEN,ME,G(0,i*90,0)) end local Q = b.B*CF(-3.72,2.75,-0.15) vo(b, Q, {{0.45,0},{0.8,0.42},{0.62,0.95},{0.2,1.25}}, 7, 0.2, 1, RI) for i = 0, 4 do non(b, Q*CF(0,0.58,0)*G(0,i*72+20,0)*G(0,0,-80)*CF(0,0.6,0), 0.32, 0.02, 0.7, DEN0) end end end}
local ka, kb, kc, kd = TAYCHAN({2.5,11.7}, {3.72,6.34,-0.12}, 1.02, 7.7, kq, {day=0.84,tren=THEP2,duoi=SANG,giay=THEP2,vlg=ME,goi=DONG})
local KG = V(3.72,6.1,-0.15) -- chỗ tay phải nắm
CON("KeGacChuong", {
	{"Than", V(0,8,0), GAN(function(b) local n = 10 local p = b.p
		b.l({b.v(8,1.35,1.05,n), b.v(9,1.6,1.25,n), b.v(10.8,2.15,1.65,n,0,-0.05), b.v(12.1,2.05,1.35,n), b.v(12.95,0.95,0.85,n)}, 0.14, SANG, ME) b.k(2.5,4.4,1.8,0,10.4,0,SATDEN,ME)
		b.l({b.v(7.85,1.5,1.2,n), b.v(8.35,1.5,1.2,n)}, 0.14, DAY, LE) b.k(0.9,0.9,0.3,0,8.1,-1.42,DONG,ME,G(0,0,45))
		-- lồng ngực nứt: khe dọc cháy than, ba cặp sườn đồng, ba cặp vết nứt
		b.n(p(0,8.8,-1.5), p(0,12.1,-1.78), {0.2,0.2}, LUA, M.Neon) for d = -1, 1, 2 do b.n(p(d*0.25,8.7,-1.46), p(d*0.25,12.25,-1.72), {0.2,0.34}, SATDEN)
			for i = 0, 2 do b.n(p(d*0.36,9.42+i*0.85,-1.5-i*0.1), p(d*(1.3-i*0.08),10.32+i*0.76,-1.28-i*0.04), {0.11,0.11}, LUA, M.Neon) b.n(p(d*0.3,9+i*0.85,-1.46-i*0.11), p(d*(1.5-i*0.1),10.02+i*0.78,-1.2-i*0.03), {0.17,0.16}, DONG) end b.k(0.75,0.75,0.3,d*1.7,12.5,-0.95,DONG,ME,G(0,0,45)) end
		HONG(b, 7.3, 1.5, 1.35, 8, 2, 1.08, 1.05, SANG, THEP2, 0.05)
		-- váy lót, vạt đỏ trước có dấu ấn, áo dài tro mở phía trước
		b.vay(7.6,{1.4,1.15},3.4,{2.15,1.85},10,0.15,{1.6,0.7,1.1,0.5,1.9,0.9,1.5,0.6}, TRO, TRO2, 0.1)
		for i = 0, 2 do PAN(b.m, p(-0.74,7.7-i*1.75,-1.45-i*0.3), p(0.74,7.7-i*1.75,-1.45-i*0.3), p(-0.8,5.95-i*1.75,-1.75-i*0.3), p(0.8,5.95-i*1.75,-1.75-i*0.3), 0.1, i == 1 and DO2 or DO1, FB) end b.t(p(-0.84,2.5,-2.35), p(0.1,2.5,-2.35), p(-0.42,1.1,-2.45), 0.1, DO1) b.t(p(0,2.5,-2.35), p(0.84,2.5,-2.35), p(0.55,1.6,-2.42), 0.1, DO2)
		VANH(b.m, b.B*CF(0,5.6,-2)*G(-10,0,0), 0.42, 0.12, 0.1, 8, DONG, ME) b.n(p(0,6.3,-1.9), p(0,4.4,-2.22), {0.13,0.1}, DONG) b.n(p(-0.5,4.95,-2.13), p(0.5,4.95,-2.13), {0.12,0.1}, DONG)
		local Q = {} for i = 0, 3 do Q[i] = {} local t = i/3 for j = 0, 14 do local a = rad(30+j*300/14) local r = 1.5+t*1.65+(j%2 == 0 and 0.18 or -0.12)*t local y = 7.8-t*6.6 if i == 3 then y += ({0,0.8,0.2,1.5,0.4,1,0.1})[j%7+1] end Q[i][j] = p(-sin(a)*r*1.05, y, 0.15+t*0.35-cos(a)*r*0.95) end end
		for i = 0, 2 do for j = 0, 13 do local m = j%2 == 0 and TRO or TRO2 if i < 2 then PAN(b.m, Q[i][j], Q[i][j+1], Q[i+1][j], Q[i+1][j+1], 0.1, m, FB) else b.t(Q[i][j], Q[i][j+1], Q[i+1][j], 0.1, m) b.t(Q[i][j+1], Q[i+1][j+1], Q[i+1][j], 0.1, m) end end end for _, j in {0,14} do for i = 0, 2 do b.n(Q[i][j], Q[i+1][j], {0.17,0.17}, DONG) end end
		-- áo choàng đỏ rượu rách
		b.choang(function(u) return u*2.2,12.6,1.95-u*u*1.6 end, function(u) return u*4.6-0.5,0.25,4.6-u*u*0.8 end, 10, 4, DO1, DO2, {0,1.9,0.5,2.6,0.2,1.4,0.1,2.2,0.7,1.6,0.3})
		VANH(b.m, b.B*CF(0,12.95,0)*G(90,0,0), 1.05, 0.18, 0.8, 8, THEP2, ME)
		-- hai kiếm gãy của người đi trước cắm sau lưng, hai mũ chiến bại treo hông
		HA.KIEM(b.m, b.B*CF(1.5,14.4,1.4)*G(24,-30,-14)*G(180,0,0), 4.4, 0.5) HA.KIEM(b.m, b.B*CF(-1.1,14.7,1.8)*G(34,20,22)*G(180,0,0), 4, 0.46)
		for _, q in {{1.95,6.7,-1.05,24},{-2.05,6.2,-0.8,-30}} do local X = b.B*CF(q[1],q[2],q[3])*G(8,-q[4],-12) vo(b, X, {{0.5,-0.1},{0.56,0.45},{0.4,0.85},{0.08,1.05}}, 6, 0.12, 1.1, XUONG) for i = 0, 1 do P(b.m, V(0.26,0.38,0.1), X*CF(0,1.15+i*0.28,0)*G(0,i*90,0), SATDEN, ME) end P(b.m, V(0.7,0.12,0.12), X*CF(0,0.45,-0.58), TOI, FB) P(b.m, V(0.1,0.6,0.12), X*CF(0,0.25,-0.62), TOI, FB) end end)},
	{"Dau", V(0,12.7,0), GAN(function(b) local n = 10 local D = b.B*CF(0,12.8,-0.15)*G(-17,0,0) local d = BO(b.m, D) local p = d.p
		d.l({d.v(0.1,0.85,0.9,n), d.v(1,1,1.12,n,0,-0.08), d.v(2.1,0.98,1.1,n), d.v(2.9,0.62,0.72,n,0,0.1), d.v(3.3,0.1,0.12,n,0,0.25)}, 0.12, SANG, ME) d.k(1.4,2.3,1.5,0,1.3,0,TOI,FB)
		for s = -1, 1, 2 do d.t(p(0,0.05,-1.55), p(0,1.75,-1.5), p(s*0.98,1.2,-0.6), 0.12, SANG, ME) d.t(p(0,0.05,-1.55), p(s*0.98,1.2,-0.6), p(s*0.8,0.1,-0.5), 0.12, THEP2, ME) d.n(p(s*0.05,2.12,-1.42), p(s*1.05,1.82,-0.55), {0.34,0.26}, DONG) d.n(p(s*0.14,1.87,-1.4), p(s*0.8,1.6,-0.82), {0.1,0.13}, LUA, M.Neon) for i = 0, 3 do d.k(0.08,0.42,0.1,s*(0.2+i*0.13),0.78,-1.46+i*0.1,TOI,FB) end end
		d.k(0.16,2.6,0.3,0,1.9,-1.3,DONG,ME,G(14,0,0)) d.k(0.1,1.6,0.1,0,1.72,-1.5,LUA,M.Neon,G(14,0,0))
		for i = -3, 3 do non(b, D*CF(i*0.21,0.42,-1.62+math.abs(i)*0.2)*G(184,0,0), 0.21, 0.03, i%2 == 0 and 0.95 or 0.62, XUONG) end
		VANH(b.m, D*CF(0,2.25,0)*G(90,0,0), 1.12, 0.16, 0.42, 10, DONG, ME) for i, h in {2.6,1.5,2.2,0.5,0.3,1.3,2.4,1.6,2.9,0.6} do local X = D*CF(0,2.4,0)*G(0,-36*(i-1)-18,0)*CF(0,0,-1.14)*G(9,0,0) TAMG(b.m, X, 0.3, h, 0.14, DONG, ME) if h > 2 then P(b.m, V(0.38,0.38,0.17), X*CF(0,h*0.55,0)*G(0,0,45), DONG, ME) end end
		for _, q in {{-1,6,1},{1,3,0.92}} do local s, dot, to = q[1], q[2], q[3] local c, a, w = V(s*0.95,1.75,0.05), 18, 0.62*to -- sừng: trái nguyên, phải gãy, chừa chỗ cho lưỡi hái
			for i = 1, dot do local l, r = 0.98*to, rad(a) local e = c+V(s*cos(r),sin(r),-0.16+i*0.07).Unit*l local w2 = i == 6 and 0.03 or w*0.83 non(b, HA.TRUC((D*CF(c)).Position, (D*CF(e)).Position), w, w2, l*1.06, i%2 == 0 and DEN0 or SATDEN) c, w, a = e, w2, a+19 end end end)},
	ka, kb, kc, kd,
	{"Chuy", KG, GAN(function(b) local x, z = KG.X, KG.Z local p = b.p -- cán chống đất, đầu là thân chuông sắt, lưỡi hái vòng vào trong và chếch ra trước 20 độ (bổ xuống thì mũi cắm đất)
		b.n(p(x,0.05,z), p(x,12,z), 0.4, DAY, WD) non(b, b.B*CF(x,0.9,z)*G(180,0,0), 0.75, 0.1, 0.85, SATDEN) for i = 0, 4 do b.k(0.54,0.26,0.54,x,5.2+i*0.5,z,NAU2,LE,G(0,25*i,6)) end
		local K = b.B*CF(x,9.7,z) vo(b, K, {{0.46,0},{0.64,0.3},{0.5,1.5},{0.68,2.1},{0.3,2.7}}, 7, 0.2, 1, SATDEN) for _, y in {0.1,1.8} do vo(b, K, {{0.68,y},{0.68,y+0.24}}, 7, 0.2, 1, DONG) end
		local F, r0 = K*G(0,160,0), 4.7 local L = F*CF(4.5,2.3,0) local me = {[5]=0.84,[11]=0.7,[12]=0.86,[17]=0.88}
		HA.LUOICONG(b.m, L, r0, 205, 98, 24, function(t) return (t < 0.12 and 0.9+t*9 or 2.1*(1-((t-0.25)/0.78)^2)+0.15)*(me[math.floor(t*24)] or 1) end, 0.36, MAU(C3(168,162,150),ME), ME)
		local q = {{196,4.95},{188,5.35},{181,5},{172,5.45},{165,5.15},{156,5.5},{149,5.1},{141,5.3}} for i = 1, #q-1 do for s = -1, 1, 2 do local function v(e) return (L*G(0,0,e[1])*CF(e[2],0,s*0.19)).Position end b.n(v(q[i]), v(q[i+1]), {0.07,0.07}, LUA, M.Neon) end end -- vết nứt than dọc sống lưỡi
		-- chuông đồng treo phía ngoài
		P(b.m, V(1.8,0.3,0.3), F*CF(-0.95,0.35,0), SATDEN, ME) P(b.m, V(0.12,0.9,0.12), F*CF(-1.65,-0.1,0), SATDEN, ME) vo(b, F*CF(-1.65,-0.5,0), {{0.2,0},{0.45,-0.2},{0.55,-1.1},{0.88,-1.75}}, 8, 0.12, 1, C3(160,120,62)) P(b.m, V(0.24,0.5,0.24), F*CF(-1.65,-2.1,0), SATDEN, ME)
		for i = 0, 2 do b.t(p(x,9.6,z-0.3), p(x+0.3,9.2,z-0.3), p(x+0.2+i*0.35,6.4+i*0.8,z-0.6), 0.08, i == 1 and DO2 or DO1) end end)}})

---------------------------------------------------------------- 2. VỊ VUA RỖNG: áo giáp không người. Cổ áo dựng hình quạt sau đầu, vương miện gãy cao, mũ và ngực há ra trống rỗng, đại kiếm mẻ, choàng dài quét đất
local vq = {day=0.5,ban=1.12,lot=TOI,tren=THEP2,duoi=SANG,bao=THEP2,khuyu=DONG,gang=SATDEN, them=function(b, s)
	local X = TAMVAI(b, s, 1.95, 6.96, 20, 3, 0.6, 0.17, 0.5, SANG, THEP2) if s == 1 then for i = 0, 2 do TAMG(b.m, X*CF(-0.28+i*0.34,0.72-i*0.1,0)*G(0,0,-4-i*14), 0.2, 1.15-i*0.3, 0.12, DONG, ME) end end
	b.t(b.p(s*1.6,6.2,0.5), b.p(s*2.75,6.1,0.35), b.p(s*2.5,3.9,0.75), 0.08, DO1) b.t(b.p(s*1.7,6.2,-0.45), b.p(s*2.7,6.1,-0.3), b.p(s*2.35,4.7,-0.6), 0.08, DO2) end} -- dải vải rách dưới vai
local va, vb, vc, vd = TAYCHAN({1.8,6.96}, {2.09,3.56,-0.08}, 0.8, 3.83, vq, {day=0.54,tren=THEP2,duoi=SANG,giay=THEP2,vlg=ME,goi=DONG})
CON("VuaGiaSat", {
	{"Than", V(0,3.83,0), GAN(function(b) local n = 8 local p = b.p
		local v1, v2, v3, v4 = b.v(4.15,0.98,0.78,n), b.v(5.35,1.4,1.12,n,0,-0.05), b.v(6.65,1.52,1.02,n), b.v(7.3,0.72,0.64,n) for i, q in {{v1,v2},{v2,v3},{v3,v4}} do for j = 1, n do local k = j%n+1 if not (i == 2 and j == 6) then PAN(b.m, q[1][j], q[1][k], q[2][j], q[2][k], 0.11, (i == 3 or j%2 == 1) and SANG or THEP2, ME) end end end
		-- ngực thủng: khoang tối, mép tấm giáp bung ra, xương sườn sắt gãy, than tàn bên trong
		b.k(1.7,2.7,1,0,5.6,0.12,TOI,FB) b.k(0.9,1.2,0.1,0,6,-0.42,TOI,FB) b.n(p(-0.2,5.6,-0.5), p(0.05,6.02,-0.5), {0.1,0.06}, LUA, M.Neon) b.n(p(0.05,6.02,-0.5), p(-0.06,6.4,-0.5), {0.1,0.06}, LUA, M.Neon) b.n(p(0.05,6.02,-0.5), p(0.3,6.2,-0.5), {0.08,0.06}, LUA, M.Neon)
		for s = -1, 1, 2 do for i, q in {{5.2,0.12,0.5,0.34},{5.62,0.3,-0.16,0.3},{6.02,0.16,0.2,0.32},{6.5,0.05,-0.42,0.36}} do local e = (s == 1 and 1 or 0.55)*q[2] b.t(p(s*0.62,q[1]-q[4],-1.02), p(s*0.62,q[1]+q[4],-1), p(s*e+0.08,q[1]+q[3]*(s == 1 and 1 or 0.6),-1.16-(i%2)*0.16), 0.11, i%2 == 0 and SANG or THEP2, ME) end end -- mép giáp rách bung ra ngoài
		b.n(p(-0.9,6.86,-0.92), p(0.9,6.86,-0.92), {0.16,0.16}, DONG) for i = 0, 2 do for s = -1, 1, 2 do b.n(p(s*0.5,5.35+i*0.42,-0.62), p(s*(0.14+(i+s)%2*0.12),5.22+i*0.42,-0.74), {0.1,0.1}, SATDEN) end end
		b.l({b.v(3.95,1.06,0.86,n), b.v(4.3,1.06,0.86,n)}, 0.1, DAY, LE) b.k(0.56,0.56,0.16,0,4.12,-0.92,DONG,ME,G(0,0,45)) HONG(b, 3.72, 1.08, 0.94, 8, 2, 0.8, 0.72, SANG, THEP2)
		b.vay(3.7,{1,0.86},1.5,{1.5,1.35},n,0.1,{0.9,0.4,1.1,0.3,0.7}, TRO, TRO2) PAN(b.m, p(-0.46,3.7,-1.08), p(0.46,3.7,-1.08), p(-0.5,1.8,-1.5), p(0.5,1.8,-1.5), 0.08, DO1, FB) b.t(p(-0.52,1.85,-1.5), p(0.06,1.85,-1.5), p(-0.3,0.8,-1.56), 0.08, DO1) b.t(p(0,1.85,-1.5), p(0.52,1.85,-1.5), p(0.36,1.2,-1.54), 0.08, DO2) b.k(0.4,0.4,0.08,0,2.8,-1.34,DONG,ME,G(-12,0,45))
		-- cổ áo dựng hình quạt: dáng nhận ra từ xa
		for i = -3, 3 do local a = i*25 local cao = ({2.5,2.35,2.05,1.5})[math.abs(i)+1]*(i == 2 and 0.62 or 1) local X = b.B*CF(0,6.95,0.1)*G(0,-a,0)*CF(0,0,0.86)*G(20,0,0) P(b.m, V(0.52,cao*0.6,0.09), X*CF(0,cao*0.3,0), i%2 == 0 and DO1 or DO2, FB) if i ~= 2 then TAMG(b.m, X*CF(0,cao*0.58,0), 0.27, cao*0.52, 0.09, i%2 == 0 and DO1 or DO2, FB) end
			P(b.m, V(0.09,cao*0.62,0.14), X*CF(-0.27,cao*0.31,0), DONG, ME) P(b.m, V(0.09,cao*0.62,0.14), X*CF(0.27,cao*0.31,0), DONG, ME) if i ~= 2 then for s = -1, 1, 2 do b.n((X*CF(s*0.27,cao*0.6,0)).Position, (X*CF(0,cao*1.13,0)).Position, {0.1,0.14}, DONG) end end end
		b.choang(function(u) return u*1.75,7.05,0.9-u*u*0.5 end, function(u) return u*2.7+0.2,0.14,3.7-u*u*0.6 end, 8, 4, DO1, DO2, {0,0.5,0.1,1.2,0,0.8,0.2,1.5,0.1}) for s = -1, 1, 2 do b.k(0.5,0.5,0.2,s*1.12,6.86,-0.82,DONG,ME,G(0,0,45)) end b.n(p(-1.1,6.8,-0.92), p(0,6.95,-0.9), {0.1,0.1}, DONG) b.n(p(1.1,6.8,-0.92), p(0,6.95,-0.9), {0.1,0.1}, DONG) end)},
	{"Dau", V(0,7.42,0), GAN(function(b) local n = 8 local p = b.p local v1, v2, v3, v4 = b.v(7.38,0.56,0.56,n), b.v(8.05,0.68,0.76,n), b.v(8.75,0.66,0.74,n), b.v(9.1,0.34,0.4,n) for i, q in {{v1,v2},{v2,v3},{v3,v4}} do for j = 1, n do local k = j%n+1 if not (i < 3 and j == 6) then PAN(b.m, q[1][j], q[1][k], q[2][j], q[2][k], 0.1, j%2 == 1 and SANG or THEP2, ME) end end end b.k(0.7,0.1,0.8,0,9.1,0,THEP2,ME)
		b.k(0.9,1.5,0.9,0,8.1,0.12,TOI,FB) for s = -1, 1, 2 do b.k(0.12,0.09,0.05,s*0.15,8.36,-0.35,THAN,M.Neon) -- mũ trống: chỉ hai đốm than lùi sâu trong bóng tối
			b.t(p(s*0.3,8.6,-0.78), p(s*0.26,7.25,-0.72), p(s*0.1,7.7,-0.98), 0.09, SANG, ME) b.n(p(s*0.3,8.72,-0.76), p(s*0.27,7.3,-0.72), {0.1,0.12}, DONG) end b.n(p(-0.36,8.76,-0.76), p(0,8.55,-0.94), {0.16,0.14}, DONG) b.n(p(0.36,8.76,-0.76), p(0,8.55,-0.94), {0.16,0.14}, DONG)
		VANH(b.m, b.B*CF(0,8.95,0)*G(90,0,0), 0.72, 0.12, 0.34, 8, DONG, ME) for i, h in {1.75,1.1,1.5,0.9,1.65,0.25,0.18,0.5} do local X = b.B*CF(0,9.08,0)*G(0,-45*(i-1),0)*CF(0,0,-0.74)*G(-8,0,0) TAMG(b.m, X, 0.22, h, 0.11, DONG, ME) if h > 1 then P(b.m, V(0.25,0.25,0.14), X*CF(0,h*0.52,0)*G(0,0,45), DONG, ME) end end end)}, -- vương miện vỡ bên trái
	va, vb, vc, vd,
	{"VuKhi", V(2.09,3.42,-0.12), GAN(function(b) local F = b.B*CF(2.09,3.42,-0.12) local function f(x,y,z) return (F*CF(x,y,z)).Position end b.n(f(0,-1.45,0), f(0,0.85,0), 0.26, NAU2, LE) for i = 0, 3 do P(b.m, V(0.33,0.13,0.33), F*CF(0,-1.05+i*0.5,0)*G(0,i*24,0), DONG, ME) end P(b.m, V(0.56,0.56,0.3), F*CF(0,-1.6,0)*G(0,0,45), DONG, ME) P(b.m, V(0.26,0.26,0.36), F*CF(0,-1.6,0)*G(0,0,45), SATDEN, ME)
		P(b.m, V(0.8,0.56,0.46), F*CF(0,0.95,0), DONG, ME) for s = -1, 1, 2 do b.n(f(s*0.3,0.95,0), f(s*1.3,0.78,0), {0.3,0.34}, DONG) b.n(f(s*1.22,0.72,0), f(s*1.42,1.3,0), {0.22,0.24}, DONG) non(b, F*CF(s*0.62,1.02,0)*G(0,0,s*-12), 0.26, 0.02, 0.7, SATDEN) end
		HA.LUOI(b.m, F*CF(0,1.1,0), 6.7, 1.12, 0.26, MAU(C3(166,160,150),ME), ME, 1.35) b.k(0.3,4.6,0.3,2.09,6.9,-0.12,DEN0,ME) for s = -1, 1, 2 do for i, q in {{0,1.6,0.05,2.6},{0.05,2.6,-0.05,3.3},{-0.05,3.3,0.06,4.3}} do b.n(f(q[1],q[2],s*0.16), f(q[3],q[4],s*0.16), {0.07,0.05}, LUA, M.Neon) end end
	end)}})

---------------------------------------------------------------- 3. KỴ SĨ MẤT NGỰA: mũ mỏ ếch của giải đấu thương, bờm lông ngựa màu xương thả dài, mặt nạ ngựa đeo vai trái, yên ngựa trên lưng, thương lớn
local ONG, ONG2, YEN = C3(176,164,140), C3(140,128,106), C3(96,66,46)
local gq = {day=0.45,ban=1.05,lot=TOI,tren=THEP2,duoi=THEP,bao=THEP2,khuyu=THEP,gang=NAU2, them=function(b, s, S0)
	if s == 1 then TAMVAI(b, s, 1.6, 6.16, 22, 3, 0.48, 0.13, 0.42, THEP, THEP2) return end
	TAMVAI(b, s, 1.6, 6.16, 22, 2, 0.5, 0.15, 0.46, THEP2, THEP) -- mặt nạ ngựa làm khiên vai trái: trán rộng, mõm thuôn, sừng đồng gãy, hai hốc mắt
	local X = b.B*CF(-2.3,6.3,0)*G(0,90,0)*G(12,0,0) local function x(a,c,d) return (X*CF(a,c,d)).Position end local q = {{0.95,0.36,0},{0.45,0.62,-0.22},{-0.45,0.52,-0.3},{-1.5,0.3,-0.2},{-2.1,0.36,-0.08}}
	for i = 1, #q-1 do local u, w = q[i], q[i+1] for t = -1, 1, 2 do PAN(b.m, x(0,u[1],u[3]-0.16), x(t*u[2],u[1],u[3]+0.2), x(0,w[1],w[3]-0.16), x(t*w[2],w[1],w[3]+0.2), 0.1, (i+(t+1)/2)%2 == 0 and THEP or SANG, ME) b.n(x(t*u[2],u[1],u[3]+0.18), x(t*w[2],w[1],w[3]+0.18), {0.12,0.12}, DONG) end b.n(x(0,u[1],u[3]-0.2), x(0,w[1],w[3]-0.2), {0.12,0.1}, DONG) end
	for t = -1, 1, 2 do P(b.m, V(0.24,0.36,0.16), X*CF(t*0.36,0.02,-0.36)*G(0,t*-28,t*18), TOI, FB) TAMG(b.m, X*CF(t*0.3,0.9,0.05)*G(0,0,t*-14), 0.16, 0.62, 0.1, THEP2, ME) P(b.m, V(0.09,0.24,0.1), X*CF(t*0.15,-1.78,-0.36), TOI, FB) end non(b, X*CF(0,0.5,-0.42)*G(-58,45,0), 0.3, 0.1, 0.8, DONG) end}
local ga, gb, gc, gd = TAYCHAN({1.48,6.12}, {1.73,3.15,-0.06}, 0.69, 3.37, gq, {day=0.48,tren=NAU2,vlt=LE,duoi=THEP,giay=THEP2,vlg=ME,goi=THEP})
for _, q in {gc, gd} do local f, s = q[3], q == gc and -1 or 1 q[3] = function(b, m, B) f(b, m, B) b.n(b.p(s*0.72,0.46,0.5), b.p(s*0.72,0.42,0.98), {0.1,0.1}, DONG) for i = 0, 1 do P(m, V(0.07,0.44,0.1), B*CF(s*0.72,0.42,1.02)*G(i*90+45,0,0), DONG, ME) end end end -- đinh thúc ngựa
CON("KySiGiao", {
	{"Than", V(0,3.37,0), GAN(function(b) local n = 8 local p = b.p
		b.l({b.v(3.75,0.84,0.68,n), b.v(4.9,1.12,1,n,0,-0.1), b.v(5.85,1.24,0.86,n), b.v(6.45,0.6,0.54,n)}, 0.1, THEP, ME) b.k(1.3,2.6,0.95,0,5,0,SATDEN,ME) b.n(p(0,3.95,-0.8), p(0,6.1,-0.9), {0.18,0.26}, SANG) for s = -1, 1, 2 do b.n(p(s*0.1,4.3,-0.92), p(s*0.95,5.7,-0.72), {0.12,0.12}, DONG) b.n(p(s*0.1,5.95,-0.95), p(s*0.98,5.95,-0.68), {0.14,0.12}, DONG) end
		P(b.m, V(0.34,0.3,0.9), b.B*CF(0.86,5.25,-1.05)*G(0,-12,0), DONG, ME) P(b.m, V(0.3,0.5,0.14), b.B*CF(0.95,5.4,-1.48)*G(0,-12,0), DONG, ME) -- móc đỡ thương trên ngực
		b.l({b.v(3.6,0.92,0.76,n), b.v(3.92,0.92,0.76,n)}, 0.1, DAY, LE) b.k(0.44,0.44,0.14,0,3.76,-0.82,DONG,ME,G(0,0,45)) HONG(b, 3.36, 1, 0.86, 7, 3, 0.86, 0.5, THEP, THEP2)
		b.vay(3.1,{0.94,0.8},1.75,{1.2,1.06},n,0.06,{0.6,0.25,0.75,0.35,0.5}, TRO, TRO2) for j = 0, 1 do for i = 0, 1 do local x = -0.42+j*0.42 PAN(b.m, p(x,3.4-i*0.95,-1.05-i*0.2), p(x+0.42,3.4-i*0.95,-1.05-i*0.2), p(x,2.45-i*0.95,-1.25-i*0.2), p(x+0.42,2.45-i*0.95,-1.25-i*0.2), 0.08, (i+j)%2 == 0 and ONG2 or TRO2, FB) end end b.t(p(-0.42,1.52,-1.45), p(0,1.52,-1.45), p(-0.24,0.95,-1.5), 0.08, TRO2) b.t(p(0,1.52,-1.45), p(0.42,1.52,-1.45), p(0.26,0.7,-1.5), 0.08, ONG2) -- vạt trước ô vuông hai màu
		-- yên ngựa đeo lưng: thân yên, hai đầu yên vểnh, chăn yên đỏ, dây da, hai bàn đạp lủng lẳng
		local Y = b.B*CF(0,5.05,1.15)*G(-12,0,0) P(b.m, V(1.5,2.2,0.34), Y*CF(0,0,0.08), YEN, LE) for s = -1, 1, 2 do P(b.m, V(0.85,1.9,0.2), Y*CF(s*1.02,-0.12,-0.06)*G(0,s*34,0), DO(YEN,0.8), LE) P(b.m, V(0.72,2.5,0.08), Y*CF(s*1.05,-0.55,-0.2)*G(0,s*34,0), s == 1 and DO1 or DO2, FB) b.t((Y*CF(s*0.7,-1.7,0.05)).Position, (Y*CF(s*1.38,-1.7,-0.3)).Position, (Y*CF(s*1.1,-2.5,-0.05)).Position, 0.08, DO1)
			b.n((Y*CF(s*0.5,0.2,0.32)).Position, (Y*CF(s*0.98,-1.75,0.4)).Position, {0.16,0.08}, DAY, LE) local D = Y*CF(s*1,-2.05,0.42) for i = -1, 1, 2 do P(b.m, V(0.09,0.56,0.14), D*CF(i*0.25,0,0)*G(0,0,i*14), DONG, ME) end P(b.m, V(0.72,0.1,0.26), D*CF(0,-0.3,0), DONG, ME) b.n(p(s*0.7,6.3,-0.5), p(s*0.5,3.95,-0.86), {0.09,0.2}, DAY, LE) end
		P(b.m, V(1.35,0.34,0.8), Y*CF(0,1.12,0.42)*G(24,0,0), DO(YEN,0.85), LE) P(b.m, V(1.4,0.12,0.16), Y*CF(0,1.28,0.8)*G(24,0,0), DONG, ME) TAMG(b.m, Y*CF(0,1.2,0.5)*G(24,0,0), 0.62, 0.7, 0.16, DO(YEN,0.85), LE) P(b.m, V(1.1,0.3,0.6), Y*CF(0,-1.08,0.36)*G(-20,0,0), DO(YEN,0.85), LE) end)},
	{"Dau", V(0,6.53,0), GAN(function(b) local n = 8 local p = b.p local v1, v2, v3, v4 = b.v(6.42,0.6,0.62,n,0,-0.04), b.v(7.05,0.74,0.92,n,0,-0.16), b.v(7.5,0.66,0.74,n,0,-0.02), b.v(8.05,0.26,0.4,n,0,0.12) b.l({v1,v2}, 0.1, THEP, ME) b.l({v3,v4}, 0.1, THEP2, ME) b.k(0.44,0.1,0.7,0,8.06,0.1,THEP2,ME) b.k(0.92,1.3,1,0,7.1,0,TOI,FB)
		-- hàm dưới nhô ra như mỏ ếch, khe mắt nằm trên mỏ
		for s = -1, 1, 2 do b.t(p(0,6.4,-0.8), p(0,7.3,-1.3), p(s*0.76,7.22,-0.42), 0.1, SANG, ME) b.t(p(0,6.4,-0.8), p(s*0.76,7.22,-0.42), p(s*0.56,6.4,-0.36), 0.1, THEP, ME) b.n(p(0,7.32,-1.3), p(s*0.78,7.24,-0.42), {0.13,0.13}, DONG) b.t(p(0,7.32,-1.26), p(s*0.76,7.24,-0.42), p(0,7.2,-0.5), 0.06, THEP2, ME) b.k(0.2,0.08,0.05,s*0.22,7.42,-0.56,THAN,M.Neon,G(0,s*-10,0)) b.n(p(0,7.62,-0.86), p(s*0.68,7.56,-0.3), {0.16,0.14}, THEP) for j = 0, 1 do b.k(0.08,0.08,0.08,s*(0.3+j*0.2),6.85,-0.92+j*0.18,TOI,FB) end end b.k(0.84,0.2,0.06,0,7.42,-0.52,TOI,FB)
		b.n(p(0,7.6,-0.86), p(0,8.2,0.05), {0.14,0.2}, DONG) b.n(p(0,8.2,0.05), p(0,7.5,0.86), {0.14,0.2}, DONG) non(b, b.B*CF(0,8.12,0.12), 0.3, 0.16, 0.5, DONG)
		-- bờm lông ngựa thả ra sau
		local q = {V(0,8.5,0.1),V(0,8.86,0.62),V(0,8.6,1.3),V(0,7.8,1.86),V(0,6.75,2.16),V(0,5.75,2.2)} for i = 1, #q-1 do for t = -1, 1 do local u, w = q[i], q[i+1] local r0, r1 = t*0.13*math.min(i,3), t*0.13*math.min(i+1,3) HA.NEP(b.m, p(u.X+r0,u.Y-math.abs(t)*0.1,u.Z), p(w.X+r1,w.Y-math.abs(t)*0.12-(i == 5 and (t+1)*0.3 or 0),w.Z), i == 5 and 0.26 or 0.4, MAU((i+t)%2 == 0 and ONG or ONG2, FB), 45, FB) end end end)},
	ga, gb, gc, gd,
	{"VuKhi", V(1.73,3.01,-0.1), GAN(function(b) local F = b.B*CF(1.73,3.01,-0.1) local function f(x,y,z) return (F*CF(x,y,z)).Position end -- thương đấu: đuôi nặng, chắn tay loe, thân vát sọc, mũi ba cạnh
		non(b, F*CF(0,-0.8,0)*G(180,0,0), 0.36, 0.62, 1.1, NAU2, WD) P(b.m, V(0.66,0.24,0.66), F*CF(0,-1.95,0), DONG, ME) b.n(f(0,-0.85,0), f(0,0.85,0), 0.27, DAY, LE) for i = 0, 2 do P(b.m, V(0.32,0.1,0.32), F*CF(0,-0.5+i*0.4,0)*G(0,i*30,0), NAU, LE) end
		vo(b, F*CF(0,0.75,0), {{0.92,0},{0.66,0.55},{0.3,0.95}}, 8, 0.1, 1, THEP) vo(b, F*CF(0,0.75,0), {{0.96,-0.06},{0.94,0.1}}, 8, 0.12, 1, DONG)
		non(b, F*CF(0,1.4,0), 0.74, 0.56, 2.4, YEN, WD) non(b, F*CF(0,3.8,0), 0.56, 0.36, 3, NAU2, WD) for i, q in {{1.75,0.76},{3.75,0.62},{6.7,0.42}} do P(b.m, V(q[2],0.2,q[2]), F*CF(0,q[1],0), i == 2 and THEP or DONG, ME) end for i = 0, 3 do local X = F*G(0,i*90,0) b.n((X*CF(0,2,-0.36)).Position, (X*CF(0,6.6,-0.2)).Position, {0.1,0.06}, i%2 == 0 and ONG2 or THEP2, i%2 == 0 and FB or ME) end
		non(b, F*CF(0,6.75,0), 0.4, 0.62, 0.45, THEP2) HA.LUOI(b.m, F*CF(0,7.1,0), 1.3, 0.6, 0.24, MAU(C3(172,166,156),ME), ME, 1.05) for s = -1, 1, 2 do non(b, F*CF(s*0.24,6.95,0)*G(0,0,s*-52), 0.24, 0.02, 0.7, THEP) end
		for i = 0, 2 do PAN(b.m, f(0.2+i*0.42,6.25-i*0.1,0.05*(i%2)), f(0.62+i*0.42,6.15-i*0.1,0.05*((i+1)%2)), f(0.2+i*0.42,5.5+i*0.1,0.05*(i%2)), f(0.62+i*0.42,5.58+i*0.1,0.05*((i+1)%2)), 0.06, i == 1 and DO2 or DO1, FB) end b.t(f(1.44,5.98,0), f(1.44,5.74,0), f(2.1,5.55,0.1), 0.06, DO1) end)}}) -- cờ đuôi nheo
-- đèn chỉ cho boss đêm: than ở ngực, viền lạnh sau lưng để tách khỏi nền
do local th = kho.KeGacChuong.Than local p = th:FindFirstChild("Metal") for _, q in {{V(0,10.8,-3.2),C3(240,140,76),9,0.7},{V(1.5,15,6),C3(168,188,214),15,1.1}} do local a = Instance.new("Attachment") a.Name = "Den" a.Parent = p a.WorldPosition = q[1] DEN(a, q[2], q[3], q[4]) end end
kho.Parent = SS for _, x in bao do print(x) end
