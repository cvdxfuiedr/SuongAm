-- LÍNH MAP 1 theo bộ D (tấm giáp cạnh sắc, viền đồng, vải đỏ rượu). Dựng vào ServerStorage.Map1_Quai rồi tách ra art/Map1_Quai.rbxm bằng tools/tach-quai.mjs.
-- Tên, bộ phận, điểm xoay (Khop) đúng như art/Quai.rbxm, art/QuaiMoi.rbxm để dáng trong MobPoses chạy y cũ: chân ở y = 0, mặt -Z, vũ khí dựng đứng (nỏ nằm ngang, mũi -Z).
NGAU = Random.new(77) local SS = game:GetService("ServerStorage") local cu = SS:FindFirstChild("Map1_Quai") if cu then cu:Destroy() end cu = SS:FindFirstChild("LinhCanh") if cu then cu:Destroy() end local kho = Instance.new("Folder") kho.Name = "Map1_Quai"
local THEP, THEP2, SATDEN, RI, DONG, DO1, DO2, NAU, NAU2, XAM, DAY = C3(152,147,138), C3(98,94,89), C3(76,73,70), C3(124,96,76), C3(150,108,62), C3(84,30,34), C3(62,24,28), C3(92,78,68), C3(70,60,54), C3(94,92,88), C3(78,58,44)
local TOI, THAN = C3(20,18,18), C3(196,104,48) local LE = M.Leather
local function BO(m, B) local b = {} -- bộ vẽ trong khung B
	function b.p(x,y,z) return (B*CF(x,y,z)).Position end
	function b.k(sx,sy,sz,x,y,z,c,vl,r,o) return P(m, V(sx,sy,sz), B*CF(x,y,z)*(r or CF()), c, vl or ME, o) end
	function b.v(y,rx,rz,n,cx,cz,gap,pha) return VONG(B, y, rx, rz, n, cx or 0, cz or 0, gap, pha) end
	function b.l(vs,day,c,vl) LOFTN(m, vs, day, c, vl or ME) end
	function b.t(a,b1,c1,day,c,vl) TRI(m, a, b1, c1, day, c, vl or FB) end
	function b.n(a,b1,d,c,vl) return THANH(m, a, b1, d, c, vl or ME) end
	function b.vien(q,d,c,vl) for i = 1, #q do b.n(q[i], q[i%#q+1], d, c, vl) end end -- viền quanh một vòng
	function b.ong(a, e, r1, r2, n, day, c, vl) local F = CFrame.lookAt(a, e, math.abs((e-a).Unit.Z) > 0.9 and V(1,0,0) or V(0,0,1)) local L = (e-a).Magnitude local u, w = {}, {} for i = 1, n do local x = 2*pi*(i-0.5)/n u[i] = (F*CF(cos(x)*r1,sin(x)*r1,0)).Position w[i] = (F*CF(cos(x)*r2,sin(x)*r2,-L)).Position end LOFTN(m, {u,w}, day, c, vl or ME) return u, w end
	function b.dac(a, e, d, c, vl) THANH(m, a, e, d, c, vl or ME) end
	function b.vay(y1, r1, y2, r2, n, cz, dai, c1, c2, day) -- váy rách: từng múi vải, gấu nhọn dài ngắn
		local q, w = b.v(y1,r1[1],r1[2],n,0,cz), b.v(y2,r2[1],r2[2],n,0,cz,0.07) for i = 1, n do local j = i%n+1 local mau = i%2 == 0 and c1 or c2 PAN(m, q[i], q[j], w[i], w[j], day or 0.08, mau, FB) local d = dai[(i-1)%#dai+1] local g = w[i]:Lerp(w[j],0.35+0.3*((i*7)%3)/2) b.t(w[i], w[j], g-B.UpVector*d, day or 0.08, mau) end end
	function b.choang(top, day_, n, h, c1, c2, rach) -- áo choàng: lưới n x h, có nếp, gấu rách. top(u), day_(u) trả về x,y,z
		local A = {} for i = 0, h do A[i] = {} for j = 0, n do local u = j/n*2-1 local x1,y1,z1 = top(u) local x2,y2,z2 = day_(u) local t = i/h local y = y1+(y2-y1)*t if i == h then y += rach[j%#rach+1] end A[i][j] = b.p(x1+(x2-x1)*t, math.max(0.12,y), z1+(z2-z1)*t^0.8+(j%2 == 0 and 0.09 or -0.07)*(0.3+t)) end end
		for i = 0, h-1 do for j = 0, n-1 do local mau = j%2 == 0 and c1 or c2 if i < h-1 then PAN(m, A[i][j], A[i][j+1], A[i+1][j], A[i+1][j+1], 0.07, mau, FB) else b.t(A[i][j], A[i][j+1], A[i+1][j], 0.07, mau) b.t(A[i][j+1], A[i+1][j+1], A[i+1][j], 0.07, mau) end end end end
	return b end
local bao = {}
local function CON(ten, phan) local con = Instance.new("Model") con.Name = ten local so, tg = 0, 0
	for _, q in phan do local m = Instance.new("Model") m.Name = q[1] local kh = Instance.new("Part") kh.Name, kh.Size, kh.CFrame, kh.Anchored, kh.CanCollide, kh.CanQuery, kh.CanTouch, kh.CastShadow, kh.Transparency, kh.Parent = "Khop", V(0.3,0.3,0.3), CF(q[2]), true, false, false, false, false, 1, m
		for _, u in HA.GOP(m, "linh_"..ten..q[1], CF(), function(g, B) q[3](BO(g, B), g, B) end, {va=false, k=q[1] == "Than" and 3 or (q[1] == "Dau" or q[1]:find("^Tay")) and 2 or 1}) do u.Name = u.Material.Name u.CanTouch, u.CanQuery = false, false u.TopSurface, u.BottomSurface = 0, 0 so += 1 if u:IsA("PartOperation") then tg += u.TriangleCount end end m.Parent = con end
	con.Parent = kho table.insert(bao, ten.." "..so.." khối "..tg.." tam giác") return con end

---------------------------------------------------------------- tay, chân dùng chung. q: màu và cỡ
local function TAY(s, vai, tay, q) return function(b) local S0, H = b.p(s*vai[1],vai[2],0), b.p(s*tay[1],tay[2],tay[3] or 0) local E = b.p(s*(tay[1]+0.06),(vai[2]+tay[2])/2+0.02,0.1)
	b.dac(S0, E, q.day*1.1, q.lot, FB) b.ong(S0, E, q.day*0.78, q.day*0.68, 5, 0.06, q.tren, q.vlt) b.ong(E, H, q.day*0.72, q.day*0.56, 5, 0.06, q.duoi, q.vld)
	local C = E:Lerp(H,0.55) b.ong(C, H, q.day*0.62, q.day*0.86, 5, 0.06, q.bao, q.vlb) -- bao tay loe
	CAU(b.m, V(1,1,1)*q.day*1.35, CF(E), q.khuyu, q.vlb or ME) local f = b.B*CF(s*tay[1],tay[2]-0.16,(tay[3] or 0)-0.02) P(b.m, V(0.42,0.44,0.5)*q.ban, f, q.gang, LE) P(b.m, V(0.46,0.16,0.4)*q.ban, f*CF(0,-0.22*q.ban,-0.12*q.ban), DO(q.gang,0.8), LE)
	if q.them then q.them(b, s, S0, E, H) end end end
local function CHAN(s, x, hong, q) return function(b) local A, Kn, Co = b.p(s*x,hong,0), b.p(s*(x+0.03),hong*0.54,-0.06), b.p(s*(x+0.03),0.42,0.04) b.ong(A, Kn, q.day*1.02, q.day*0.76, 5, 0.06, q.tren, q.vlt) b.ong(Kn, Co, q.day*0.8, q.day*0.58, 5, 0.06, q.duoi, q.vld) b.dac(A, Co, q.day*0.9, TOI, FB)
	-- giày: mũi nhọn, đế dày
	local g = q.day local a = s*(x+0.03) P(b.m, V(g*1.42,0.5,g*1.9), b.B*CF(a,0.27,0.1), q.giay, q.vlg or LE) P(b.m, V(g*1.36,0.42,g*1.9), b.B*CF(a,0.22,0.1-g*1.86), DO(q.giay,0.9), q.vlg or LE, {lop="WedgePart"}) P(b.m, V(g*1.5,0.1,g*2.5), b.B*CF(a,0.06,-0.1), DO(q.giay,0.6), LE)
	if q.goi then local K = b.B*CF(a,hong*0.54,-g*0.86) TAMG(b.m, K*CF(0,-0.05,0)*G(8,0,0), g*0.62, g*1.25, 0.09, q.goi, ME) TAMG(b.m, K*CF(0,-0.02,0)*G(-8,0,180), g*0.62, g*0.9, 0.09, DO(q.goi,0.85), ME) end end end
local function VAI(m, u, w, X, day, c, vien, s) s = s or 1 for i = 1, #u do local j = i%#u+1 if X:PointToObjectSpace((w[i]+w[j])/2).X*s > -0.3 then PAN(m, u[i], u[j], w[i], w[j], day, c, ME) if vien then THANH(m, w[i], w[j], {0.1,0.12}, DONG, ME) end end end end
local function GAN(f) return function(b, m, B) b.m, b.B = m, B f(b) end end
local function TAYCHAN(v, t, x, h, q, r) return {"TayTrai", V(-v[1],v[2],0), GAN(TAY(-1, v, t, q))}, {"TayPhai", V(v[1],v[2],0), GAN(TAY(1, v, t, r.phai or q))}, {"ChanTrai", V(-x,h,0), GAN(CHAN(-1, x, h, r))}, {"ChanPhai", V(x,h,0), GAN(CHAN(1, x, h, r))} end

---------------------------------------------------------------- 1. LÍNH ĐÀO NGŨ: mũ sắt rộng vành, khăn che mặt, áo chần rách, một vai giáp, mảnh choàng đỏ lệch một bên, gươm mẻ
local lt1, lt2, lc1, lc2 = TAYCHAN({1.3,4.6}, {1.55,2.42,-0.04}, 0.52, 2.6, {day=0.36,ban=1,lot=NAU2,tren=NAU,vlt=FB,duoi=NAU2,vld=FB,bao=DAY,vlb=LE,khuyu=NAU2,gang=NAU2},
	{day=0.42,tren=NAU2,vlt=FB,duoi=DAY,vld=LE,giay=C3(58,46,38),goi=RI, phai={day=0.36,ban=1,lot=NAU2,tren=NAU,vlt=FB,duoi=THEP2,bao=RI,vlb=ME,khuyu=RI,gang=NAU2, them=function(b, s, S0) -- vai giáp ba lớp
		local X = b.B*CF(1.42,4.62,0)*G(0,0,-24) for i = 0, 2 do local y, r = 0.52-i*0.42, 0.42+i*0.2 local u, w = VONG(X,y,r*0.6,r*0.72,6), VONG(X,y-0.5,r+0.12,r+0.2,6) VAI(b.m, u, w, X, 0.07, i%2 == 0 and RI or THEP2, i == 2) end P(b.m, V(0.55,0.1,0.62), X*CF(0,0.53,0), RI, ME) end}})
CON("LinhDaoNgu", {
	{"Than", V(0,2.6,0), GAN(function(b) local n = 8
		b.l({b.v(3,0.76,0.58,n), b.v(4.1,1.06,0.78,n,0,-0.03), b.v(4.75,1.12,0.68,n)}, 0.09, NAU, FB) b.k(1.1,2.2,0.8,0,3.7,0,NAU2,FB)
		for i = -1, 1 do b.n(b.p(i*0.27,3.35,-0.62-0.02*math.abs(i)), b.p(i*0.36,4.65,-0.72+math.abs(i)*0.07), {0.07,0.09}, NAU2, FB) end -- đường chần
		b.l({b.v(3.12,0.86,0.68,n), b.v(3.4,0.86,0.68,n)}, 0.1, DAY, LE) b.k(0.44,0.44,0.12,0,3.26,-0.72,DONG,ME,G(0,0,45)) b.k(0.36,0.46,0.3,-0.68,3.02,-0.42,DAY,LE,G(0,30,0)) b.n(b.p(0.95,4.85,-0.3), b.p(-0.72,3.35,-0.66), {0.08,0.22}, DAY, LE)
		b.vay(3.18,{0.84,0.66},1.72,{1.16,0.96},n,0,{0.5,0.18,0.66,0.3,0.1,0.58,0.24}, NAU, NAU2) 
		b.l({b.v(5.2,0.46,0.44,7), b.v(4.52,1.22,0.88,7,0.08,0,0.06)}, 0.08, DO1, FB) -- khăn vai
		b.choang(function(u) return -0.15+u*0.95,4.8,0.72-0.16*u*u end, function(u) return -0.3+u*1.25,1.35,1.42-0.2*u*u end, 5, 3, DO1, DO2, {0,1.1,0.3,1.7,0.15,0.9,0.5,1.4}) end)},
	{"Dau", V(0,4.9,0), GAN(function(b) local n = 8 b.k(0.72,0.95,0.74,0,5.36,0,TOI,FB) b.l({b.v(4.82,0.58,0.56,6), b.v(5.5,0.52,0.55,6)}, 0.07, NAU2, FB) -- khăn bịt mặt
		b.k(0.62,0.1,0.06,0,5.58,-0.5,TOI,FB) for s = -1, 1, 2 do b.k(0.12,0.07,0.05,s*0.16,5.58,-0.53,THAN,M.Neon) end
		local vanh = b.v(5.56,1.06,1.12,n,0,0,0.03) b.l({vanh, b.v(5.78,0.6,0.64,n), b.v(6.08,0.46,0.5,n), b.v(6.32,0.06,0.08,n)}, 0.07, RI, ME) b.n(b.p(0,5.84,-0.64), b.p(0,6.36,0.02), {0.09,0.1}, THEP2) b.n(b.p(0,6.36,0), b.p(0,5.84,0.64), {0.09,0.1}, THEP2) end)},
	lt1, lt2, lc1, lc2,
	{"VuKhi", V(1.55,2.3,-0.1), GAN(function(b) local F = b.B*CF(1.55,2.3,-0.1) b.dac(b.p(1.55,1.78,-0.1), b.p(1.55,2.78,-0.1), 0.16, DAY, LE) P(b.m, V(0.3,0.26,0.26), F*CF(0,-0.6,0)*G(0,45,0), DONG, ME) for s = -1, 1, 2 do b.n((F*CF(0,0.52,0)).Position, (F*CF(s*0.6,0.66,0)).Position, {0.18,0.14}, THEP2) end
		HA.LUOI(b.m, F*CF(0,0.6,0), 2.7, 0.44, 0.13, MAU(THEP,ME), ME, 0.7) for i, y in {1.3,2.1,2.7} do P(b.m, V(0.16,0.2,0.16), F*CF((i%2 == 0 and -1 or 1)*0.2,0.6+y*0.9,0)*G(0,0,45), TOI, ME) end end)}})

---------------------------------------------------------------- 2. XẠ THỦ: mũ trùm nhọn, áo dài xẻ tà, ống tên chéo lưng, nỏ sắt lớn
local xq = {day=0.29,ban=0.86,lot=NAU2,tren=C3(72,70,64),vlt=FB,duoi=C3(60,58,54),vld=FB,bao=DAY,vlb=LE,khuyu=NAU2,gang=NAU2} local x1, x2, x3, x4 = TAYCHAN({0.9,4.95}, {1.02,2.7,-0.05}, 0.42, 2.8, xq, {day=0.33,tren=NAU2,vlt=FB,duoi=DAY,vld=LE,giay=C3(54,44,38)})
local XV, XV2 = C3(82,78,70), C3(64,61,56)
CON("XaThu", {
	{"Than", V(0,2.8,0), GAN(function(b) local n = 7
		b.l({b.v(3.1,0.62,0.49,n), b.v(4.5,0.82,0.62,n), b.v(5.02,0.8,0.52,n)}, 0.08, XV, FB) b.k(0.9,2.1,0.66,0,3.95,0,XV2,FB)
		b.l({b.v(3.2,0.68,0.55,n), b.v(3.46,0.68,0.55,n)}, 0.08, DAY, LE) b.k(0.34,0.34,0.1,0,3.33,-0.58,DONG,ME,G(0,0,45)) b.n(b.p(-0.72,4.95,-0.42), b.p(0.56,3.4,-0.56), {0.08,0.2}, DAY, LE)
		b.vay(3.25,{0.66,0.53},1.15,{0.98,0.86},n,0,{0.62,0.2,0.4,0.75,0.12,0.5}, XV, XV2) b.k(0.5,1.9,0.07,0,2.35,-0.72,DO1,FB,G(8,0,0)) TAMG(b.m, b.B*CF(0,1.42,-0.86)*G(8,0,180), 0.25, 0.6, 0.07, DO2, FB)
		b.l({b.v(5.35,0.4,0.4,n), b.v(4.45,1.14,0.84,n,0,0.04,0.07)}, 0.07, XV2, FB)
		local T = b.B*CF(0.3,4.35,0.86)*G(0,0,-24) b.ong((T*CF(0,-1.1,0)).Position, (T*CF(0,1,0)).Position, 0.26, 0.36, 6, 0.07, DAY, LE) for _, y in {-0.7,0.75} do VANH(b.m, T*CF(0,y,0)*G(90,0,0), 0.36, 0.07, 0.16, 6, DONG, ME) end for i = 0, 4 do local a = i*1.26 local c = T*CF(cos(a)*0.17,1.3+(i%2)*0.16,sin(a)*0.17) P(b.m, V(0.05,0.9,0.05), c, DAY, WD) P(b.m, V(0.22,0.34,0.04), c*CF(0,0.32,0)*G(0,i*50,0), i%2 == 0 and DO1 or XAM, FB) end end)},
	{"Dau", V(0,5.15,0), GAN(function(b) local n = 8 b.k(0.6,0.85,0.6,0,5.62,0.04,TOI,FB)
		local D = b.B*CF(0,5.2,0)*G(-6,0,0) local function dv(y,rx,rz,cz) return VONG(D,y,rx,rz,n,0,cz) end local v1, v2, v3, v4 = dv(-0.05,0.56,0.54,0.06), dv(0.55,0.6,0.64,0.06), dv(1,0.46,0.52,0.16), dv(1.5,0.06,0.08,0.52)
		for i, q in {{v1,v2},{v2,v3},{v3,v4}} do for j = 1, n do local k = j%n+1 if not (i < 3 and (j == 6)) and not (i == 1 and (j == 5 or j == 7) and false) then PAN(b.m, q[1][j], q[1][k], q[2][j], q[2][k], 0.08, j%2 == 0 and XV or XV2, FB) end end end -- chừa một ô phía trước làm mặt
		b.n(v1[6], v2[6], {0.1,0.12}, XV2, FB) b.n(v1[7], v2[7], {0.1,0.12}, XV2, FB) b.n(v2[6], v3[6]:Lerp(v3[7],0.5), {0.1,0.12}, XV2, FB) b.n(v2[7], v3[6]:Lerp(v3[7],0.5), {0.1,0.12}, XV2, FB)
		b.k(0.46,0.34,0.08,0,5.42,-0.42,NAU2,FB) for s = -1, 1, 2 do b.k(0.11,0.06,0.05,s*0.13,5.72,-0.32,THAN,M.Neon) end end)},
	x1, x2, x3, x4,
	{"VuKhi", V(1.02,2.55,-0.15), GAN(function(b) local F = b.B*CF(1.02,2.72,-0.15) local function f(x,y,z) return (F*CF(x,y,z)).Position end
		b.n(f(0,-0.04,1.05), f(0,0,-1.6), {0.3,0.26}, S.go2, WD) b.n(f(0,-0.2,1.1), f(0,-0.1,0.3), {0.2,0.36}, S.go2, WD) b.k(0.14,0.5,0.2,1.02,2.42,0.05,THEP2,ME,G(20,0,0)) b.n(f(0,0.16,0.5), f(0,0.16,-1.7), {0.1,0.12}, THEP2)
		for s = -1, 1, 2 do local a, c, d = f(0,0.06,-1.62), f(s*0.75,0.06,-1.5), f(s*1.42,0.06,-0.98) b.n(a, c, {0.2,0.26}, THEP) b.n(c, d, {0.14,0.2}, THEP2) b.n(d, f(0,0.18,-0.2), 0.05, XAM, FB) P(b.m, V(0.16,0.26,0.2), F*CF(s*1.42,0.06,-0.98), DONG, ME) end
		P(b.m, V(0.4,0.42,0.3), F*CF(0,0.02,-1.62), DONG, ME) b.n(f(0,0.26,-0.2), f(0,0.26,-1.85), 0.07, S.go, WD) HA.NON(b.m, F*CF(0,0.26,-1.85)*G(-90,0,0), 0.18, 0.12, 0, 0, 0.42, MAU(THEP,ME), ME) b.n(f(-0.16,-0.05,-1.95), f(0.16,-0.05,-1.95), 0.08, THEP2) for s = -1, 1, 2 do b.n(f(s*0.16,-0.05,-1.95), f(s*0.12,-0.02,-1.6), 0.08, THEP2) end end)}})

---------------------------------------------------------------- 3. HIỆP SĨ SẮT: giáp kín nặng, mũ thùng khe chữ thập, khiên tháp có gai và cờ đỏ, chùy gai
local hq = {day=0.42,ban=1.05,lot=TOI,tren=THEP2,duoi=THEP,bao=THEP2,khuyu=THEP,gang=SATDEN, them=function(b, s) local X = b.B*CF(s*1.4,5.26,0)*G(0,0,s*-18) for i = 0, 2 do local r = 0.5+i*0.17 local u, w = VONG(X,0.6-i*0.4,r*0.55,r*0.66,6), VONG(X,0.12-i*0.4,r+0.14,r+0.2,6) VAI(b.m, u, w, X, 0.08, i%2 == 0 and THEP or THEP2, i == 2, s) end P(b.m, V(0.6,0.1,0.7), X*CF(0,0.61,0), THEP, ME) if s == 1 then TAMG(b.m, X*CF(-0.32,0.5,0)*G(0,0,8), 0.36, 0.85, 0.1, DONG, ME) end end}
local h1, h2, h3, h4 = TAYCHAN({1.32,5.28}, {1.54,2.74,-0.04}, 0.6, 2.9, hq, {day=0.47,tren=THEP2,duoi=THEP,giay=THEP2,vlg=ME,goi=DONG}) local tayKhien = h1[3]
h1[3] = function(b, m, B) tayKhien(b, m, B) local K = B*CF(-2.16,3.3,-0.35)*G(0,90,0) -- khiên tháp bên trái, mặt khiên quay ra ngoài (-X)
	local w, h = 1.12, 2.2 for i = -2, 2 do local x = i*w*0.4 local cao = h*2-math.abs(i)*0.16 P(m, V(w*0.41,cao,0.14), K*CF(x,0,math.abs(i)^2*0.06)*G(0,-i*9,0), i%2 == 0 and THEP2 or SATDEN, ME) end
	for _, y in {-1.98,-0.75,0.75,1.98} do for s = -1, 1, 2 do THANH(m, (K*CF(0,y,-0.13)).Position, (K*CF(s*w,y-0.05,0.13)).Position, {0.12,0.2}, DONG, ME) end end THANH(m, (K*CF(0,-2.45,-0.12)).Position, (K*CF(0,2.4,-0.12)).Position, {0.16,0.24}, DONG, ME)
	HA.NON(m, K*CF(0,0,-0.14)*G(-90,45,0), 0.72, 0.72, 0.16, 0.16, 0.46, MAU(THEP,ME), ME) for s = -1, 1, 2 do for t = -1, 1, 2 do HA.NON(m, K*CF(s*0.62,t*1.4,-0.06)*G(-90,45,0), 0.24, 0.24, 0, 0, 0.36, MAU(THEP,ME), ME) end end
	P(m, V(0.62,1.15,0.05), K*CF(0,-1.35,-0.19), DO1, FB) TAMG(m, K*CF(0,-1.92,-0.19)*G(0,0,180), 0.31, 0.5, 0.05, DO2, FB) end
CON("HiepSiSat", {
	{"Than", V(0,2.9,0), GAN(function(b) local n = 8
		b.l({b.v(3.4,0.86,0.66,n), b.v(4.6,1.2,0.98,n,0,-0.06), b.v(5.3,1.16,0.8,n), b.v(5.72,0.52,0.48,n)}, 0.1, THEP, ME) b.k(1.2,2.6,0.9,0,4.2,0,SATDEN,ME) b.n(b.p(0,3.6,-0.72), b.p(0,5.35,-0.9), {0.16,0.2}, DONG) for s = -1, 1, 2 do for i = 0, 1 do b.n(b.p(s*0.08,4.1+i*0.5,-0.92), b.p(s*0.86,4.75+i*0.42,-0.7), {0.1,0.1}, DONG) end end
		b.l({b.v(3.38,0.94,0.76,n), b.v(3.66,0.94,0.76,n)}, 0.09, DAY, LE) b.k(0.5,0.5,0.14,0,3.52,-0.8,DONG,ME,G(0,0,45))
		for i = 0, 7 do local a = i*45+22.5 for j = 0, 0 do local X = b.B*G(0,a,0)*CF(0,2.95,-0.95)*G(-13,0,0) P(b.m, V(0.8,0.86,0.09), X, (i+j)%2 == 0 and THEP or THEP2, ME) P(b.m, V(0.74+j*0.08,0.09,0.13), X*CF(0,-0.4,0), DONG, ME) end end
		b.vay(2.7,{0.86,0.74},1.5,{1.08,0.98},n,0,{0.34,0.6,0.16,0.48,0.26}, DO2, C3(48,22,25)) b.k(0.8,1.9,0.08,0,2.35,-1.12,DO1,FB,G(6,0,0)) TAMG(b.m, b.B*CF(0,1.44,-1.22)*G(6,0,180), 0.4, 0.66, 0.08, DO1, FB)
		b.choang(function(u) return u*1.12,5.3,0.84-0.2*u*u end, function(u) return u*1.6,0.7,1.7-0.25*u*u end, 6, 3, DO1, DO2, {0,0.9,0.2,1.3,0.1,0.7,0.3,1.1,0}) end)},
	{"Dau", V(0,5.63,0), GAN(function(b) local n = 8 local v0, v1, v2, v3 = b.v(5.6,0.58,0.58,n), nil, b.v(6.62,0.6,0.64,n), b.v(6.86,0.3,0.34,n) b.l({v0,v2,v3}, 0.09, THEP, ME) b.k(0.6,0.08,0.66,0,6.86,0,THEP2,ME) b.k(0.86,1,0.86,0,6.2,0,SATDEN,ME) b.vien(v2, {0.09,0.1}, DONG)
		b.k(0.16,1.12,0.1,0,6.24,-0.66,DONG,ME) b.k(0.84,0.1,0.09,0,6.36,-0.645,DONG,ME) for s = -1, 1, 2 do b.k(0.32,0.09,0.06,s*0.25,6.25,-0.655,TOI,FB) b.k(0.1,0.05,0.05,s*0.2,6.25,-0.68,THAN,M.Neon) for i = 0, 2 do b.k(0.05,0.2,0.05,s*(0.16+i*0.11),5.98,-0.65,TOI,FB) end end
		for i = 0, 4 do HA.NEP(b.m, b.p(0,7.12-i*0.03,-0.3+i*0.16), b.p((i%2-0.5)*0.2,6.55-i*0.26,0.72+i*0.16), 0.3, i%2 == 0 and DO1 or DO2, 45, FB) end b.k(0.12,0.34,0.7,0,6.98,0,DONG,ME) end)},
	h1, h2, h3, h4,
	{"VuKhi", V(1.54,2.596,-0.088), GAN(function(b) local F = b.B*CF(1.54,2.6,-0.09) local function f(x,y,z) return (F*CF(x,y,z)).Position end b.n(f(0,-0.75,0), f(0,2.5,0), 0.2, S.go2, WD) for i = 0, 3 do P(b.m, V(0.27,0.12,0.27), F*CF(0,-0.4+i*0.24,0)*G(0,i*24,0), DAY, LE) end P(b.m, V(0.34,0.24,0.34), F*CF(0,-0.82,0)*G(0,45,0), DONG, ME) P(b.m, V(0.4,0.22,0.4), F*CF(0,1.5,0), DONG, ME)
		HA.NON(b.m, F*CF(0,1.6,0), 0.42, 0.42, 0.86, 0.86, 0.5, MAU(SATDEN,ME), ME) HA.NON(b.m, F*CF(0,2.1,0), 0.86, 0.86, 0.5, 0.5, 0.6, MAU(THEP2,ME), ME) for i = 0, 3 do local X = F*G(0,i*90,0)*CF(0,2.1,-0.38) HA.NON(b.m, X*G(-90,45,0), 0.34, 0.34, 0, 0, 0.62, MAU(THEP,ME), ME) HA.NON(b.m, F*G(0,i*90+45,0)*CF(0,2.45,-0.32)*G(-60,45,0), 0.22, 0.22, 0, 0, 0.42, MAU(THEP,ME), ME) end HA.NON(b.m, F*CF(0,2.68,0), 0.34, 0.34, 0, 0, 0.72, MAU(THEP,ME), ME) end)}})
---------------------------------------------------------------- 4. LÍNH CANH (Kẻ Thổi Kèn): trùm mũ, áo khoác đỏ sẫm rách, cờ đuôi nheo sau lưng, tù và sừng. Nằm ở art/CoQuan.rbxm
local cq = {day=0.29,ban=0.86,lot=NAU2,tren=DO2,vlt=FB,duoi=NAU,vld=FB,bao=DAY,vlb=LE,khuyu=DO2,gang=NAU2} local c1, c2, c3, c4 = TAYCHAN({0.9,4.95}, {1.02,2.7,-0.05}, 0.42, 2.8, cq, {day=0.33,tren=NAU2,vlt=FB,duoi=DAY,vld=LE,giay=C3(54,44,38)})
local canh = CON("LinhCanh", {
	{"Than", V(0,2.8,0), GAN(function(b) local n = 7
		b.l({b.v(3.1,0.6,0.48,n), b.v(4.5,0.78,0.6,n), b.v(5.02,0.76,0.5,n)}, 0.08, NAU, FB) b.k(0.86,2.1,0.62,0,3.95,0,NAU2,FB) b.l({b.v(3.2,0.68,0.55,n), b.v(3.46,0.68,0.55,n)}, 0.08, DAY, LE) b.k(0.34,0.34,0.1,0,3.33,-0.58,DONG,ME,G(0,0,45))
		b.vay(3.25,{0.66,0.53},1.5,{1,0.88},n,0,{0.5,0.2,0.7,0.3,0.55}, NAU, NAU2) b.l({b.v(5.35,0.4,0.4,n), b.v(4.35,1.14,0.86,n,0,0.04,0.08)}, 0.07, DO1, FB)
		b.choang(function(u) return u*0.85,4.7,0.7-0.16*u*u end, function(u) return u*1.2,0.95,1.35-0.2*u*u end, 5, 3, DO1, DO2, {0,1.1,0.3,1.5,0.2,0.9})
		b.n(b.p(-0.45,2.9,0.95), b.p(-0.45,8.3,1.15), 0.12, S.go2, WD) HA.NON(b.m, b.B*CF(-0.45,8.3,1.15), 0.2, 0.12, 0, 0, 0.55, MAU(THEP,ME), ME) b.n(b.p(-0.45,8.05,1.15), b.p(1.35,8.05,1.15), 0.09, S.go2, WD)
		for i = 0, 2 do local x = -0.02+i*0.52 PAN(b.m, b.p(x-0.26,8,1.15), b.p(x+0.26,8,1.15), b.p(x-0.24,6.9,1.2+(i%2)*0.1), b.p(x+0.24,6.9,1.2+((i+1)%2)*0.1), 0.05, i == 1 and DO2 or DO1, FB) b.t(b.p(x-0.26,6.95,1.2), b.p(x+0.26,6.95,1.2), b.p(x+0.05,6.2-(i%2)*0.35,1.24), 0.05, i == 1 and DO2 or DO1) end TAMG(b.m, b.B*CF(0.5,7.2,1.1), 0.2, 0.5, 0.05, DONG, ME) end)},
	{"Dau", V(0,5.15,0), GAN(function(b) local n = 8 b.k(0.6,0.85,0.6,0,5.62,0.04,TOI,FB) local D = b.B*CF(0,5.2,0)*G(-6,0,0) local function dv(y,rx,rz,cz) return VONG(D,y,rx,rz,n,0,cz) end local v1, v2, v3, v4 = dv(-0.05,0.56,0.54,0.06), dv(0.55,0.6,0.64,0.06), dv(1,0.46,0.52,0.16), dv(1.75,0.05,0.07,0.75)
		for i, q in {{v1,v2},{v2,v3},{v3,v4}} do for j = 1, n do local k = j%n+1 if not (i < 3 and j == 6) then PAN(b.m, q[1][j], q[1][k], q[2][j], q[2][k], 0.08, j%2 == 0 and DO1 or DO2, FB) end end end local g = v3[6]:Lerp(v3[7],0.5) for _, q in {{v1[6],v2[6]},{v1[7],v2[7]},{v2[6],g},{v2[7],g}} do b.n(q[1], q[2], {0.1,0.12}, DO2, FB) end
		for s = -1, 1, 2 do b.k(0.11,0.06,0.05,s*0.13,5.72,-0.32,THAN,M.Neon) end end)},
	c1, c2, c3, c4,
	{"VuKhi", V(1.02,2.55,-0.1), GAN(function(b) -- tù và: chỗ ngậm dưới tay, thân cong về +Z, giơ ngang thì miệng hếch lên
		local q, d = CF(1.02,2,-0.14), {0.13,0.17,0.23,0.31,0.41,0.54} local goc, dai = {-8,4,20,38,56}, {0.46,0.46,0.44,0.4,0.34} local vs = {} local x, y, z = 1.02, 2, -0.14
		for i = 1, 6 do local a = rad(goc[math.min(i,5)]) local F = CF(x,y,z)*CFrame.Angles(a,0,0) vs[i] = {} for j = 1, 6 do local t = 2*pi*(j-0.5)/6 vs[i][j] = (b.B*F*CF(cos(t)*d[i]/1.7,0,sin(t)*d[i]/1.7)).Position end if i < 6 then y += cos(a)*dai[i] z += sin(a)*dai[i] end end
		b.l(vs, 0.05, C3(186,164,124), LE) b.vien(vs[3], {0.07,0.07}, DONG) b.vien(vs[6], {0.08,0.08}, DONG) b.vien(vs[1], {0.07,0.07}, DONG) local F = CF(x,y,z)*G(56,0,0) P(b.m, V(0.5,0.05,0.5), b.B*F*CF(0,-0.06,0), TOI, FB) end)}})
canh.Parent = SS -- tách riêng, không nằm trong Map1_Quai
kho.Parent = SS for _, x in bao do print(x) end
