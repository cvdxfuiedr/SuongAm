-- BỐN NHÂN VẬT (đã duyệt 31/12/2026), cùng bộ giáp với hiệp sĩ đã chốt. Dựng vào Workspace.KhungNhanVat, mỗi người cách nhau 7 stud.
-- Tên bộ phận, khối Khop, chỗ đặt y như art/mau/KhungNhanVat.rbxm nên duyệt xong tách thẳng ra art/NhanVat.rbxm. Người mặc là R15 khối (tay chân 1 x 1), vỏ giáp phải trùm hết khối đó.
NGAU = Random.new(31) local W0 = workspace for _, c in {W0, game:GetService("ServerStorage")} do for _, x in c:GetChildren() do if x.Name == "KhungNhanVat" then x:Destroy() end end end local kho = Instance.new("Folder") kho.Name = "KhungNhanVat"
local THEP, THEP2, SAT, DONG = C3(156,151,142), C3(104,100,95), C3(66,64,63), C3(158,114,62)
local TOI, DA, DA2, XUONG = C3(18,17,18), C3(82,62,48), C3(60,46,38), C3(178,168,146)
local RUOU, RUOU2, REU, REU2, THANN, THANN2, SON, SON2, LANH = C3(90,30,34), C3(64,24,28), C3(68,80,46), C3(50,60,37), C3(66,60,60), C3(48,44,46), C3(142,34,38), C3(98,24,30), C3(120,196,222)
local LE, HAC, HAC2 = M.Leather, C3(50,40,45), C3(36,29,33) -- vải xanh phải để sắc ngả vàng (rêu): thư viện nhuộm mọi vải xanh lục thành đỏ rượu
--@chep linh.luau | local function BO( | local bao = {}
-- cao độ người R15: bàn chân 0-0.3, cẳng chân tới 1.49, đùi tới 2.71, hông tới 3.11, ngực tới 4.71, đầu tới 5.91; tay x 1.5, khuỷu 3.54, cổ tay 2.49
local TAM = {Head=V(0,5.31,0), UpperTorso=V(0,3.91,0), LowerTorso=V(0,2.91,0)}
for s, k in {Left=-1, Right=1} do TAM[s.."UpperArm"], TAM[s.."LowerArm"], TAM[s.."Hand"] = V(k*1.5,4.125,0), V(k*1.5,3.015,0), V(k*1.5,2.34,0) TAM[s.."UpperLeg"], TAM[s.."LowerLeg"], TAM[s.."Foot"] = V(k*0.5,2.1,0), V(k*0.5,0.895,0), V(k*0.5,0.15,0) end
local function R8(b, y, hx, hz, cx, cz, c) cx, cz, c = cx or 0, cz or 0, c or 0.15 local t = {} for i, q in {{hx,hz-c},{hx-c,hz},{-hx+c,hz},{-hx,hz-c},{-hx,-hz+c},{-hx+c,-hz},{hx-c,-hz},{hx,-hz+c}} do t[i] = b.p(cx+q[1],y,cz+q[2]) end return t end
local function LOT(b, x, y0, y1, w, d) b.k(w,y1-y0,d,x,(y0+y1)/2,0,TOI,FB) end -- lớp lót tối ôm sát da, để khe giữa các tấm không lòi màu da
local function VAI(b, X, s, lop, day, vien) -- vai giáp: lop = {{y trên, r trên, y dưới, r dưới, màu},...}, bỏ tấm chui vào cổ, có nắp trên
	for i, q in lop do local u, w = VONG(X,q[1],q[2],q[2]*1.06,8), VONG(X,q[3],q[4],q[4]*1.06,8) for k = 1, 8 do local j = k%8+1 if X:PointToObjectSpace((w[k]+w[j])/2).X*s > -0.6 then PAN(b.m, u[k], u[j], w[k], w[j], day, q[5], ME) if vien and i == #lop then THANH(b.m, w[k], w[j], {0.1,0.12}, DONG, ME) end end end end
	local q = lop[1] for i = 0, 1 do P(b.m, V(q[2]*1.72,0.09,q[2]*0.95), X*CF(0,q[1],0)*G(0,45+i*90,0), q[5], ME) end end
local function CO_(b, u, w, day, c, vl, bo) for i = 1, #u do if not bo[i] then local j = i%#u+1 PAN(b.m, u[i], u[j], w[i], w[j], day, type(c) == "table" and c[(i-1)%#c+1] or c, vl or ME) end end end -- vỏ hở: bỏ các mặt trong bo
local function NEM(b, s, x, y, z, c, vl, r) P(b.m, s, b.B*CF(x,y,z)*(r or CF()), c, vl or ME, {lop="WedgePart"}) end
local function MUI(b, q, w, c1, c2, vl) -- sừng, chỏm vải: chuỗi khúc vuông thon dần qua các điểm q, w = bề dày từng điểm
	for i = 1, #q-1 do local a, e = b.p(q[i].X,q[i].Y,q[i].Z), b.p(q[i+1].X,q[i+1].Y,q[i+1].Z) HA.NON(b.m, HA.TRUC(a,e), w[i], w[i], w[i+1], w[i+1], (e-a).Magnitude*1.04, i%2 == 0 and c2 or c1, vl or FB) end end
-- st: lớp trên (màu, vật liệu), lớp dưới, găng, loe cổ tay
local function TAY(s, st) local x = s*1.5 return {
	[(s < 0 and "Left" or "Right").."UpperArm"] = function(b) LOT(b,x,3.52,4.71,1.03,1.03) b.l({R8(b,4.66,0.57,0.57,x), R8(b,3.98,0.6,0.6,x), R8(b,3.5,0.55,0.56,x)}, 0.07, st.tren[1], st.tren[2]) if st.vai then st.vai(b, s, x) end end,
	[(s < 0 and "Left" or "Right").."LowerArm"] = function(b) local r = st.loe or 0.68 LOT(b,x,2.48,3.56,1.03,1.03) b.l({R8(b,3.62,0.55,0.56,x), R8(b,3.05,0.58,0.59,x), R8(b,2.5,r,r,x)}, 0.07, st.duoi[1], st.duoi[2]) if st.vien then b.vien(R8(b,2.52,r+0.02,r+0.02,x), {0.09,0.12}, st.vien) end if st.cang then st.cang(b, s, x) end end,
	[(s < 0 and "Left" or "Right").."Hand"] = function(b) LOT(b,x,2.18,2.5,1.02,1.02) b.l({R8(b,2.5,0.53,0.53,x), R8(b,2.2,0.54,0.54,x)}, 0.06, st.gang, LE) b.k(1.02,0.07,1.02,x,2.17,0,DO(st.gang,0.8),LE) if st.ban then st.ban(b, s, x) end end} end
local function CHAN(s, st) local x, t = s*0.5, s < 0 and "Left" or "Right" return {
	[t.."UpperLeg"] = function(b) LOT(b,x,1.48,2.72,1.02,1.03) b.l({R8(b,2.72,0.51,0.55,x), R8(b,1.5,0.53,0.55,x)}, 0.06, st.tren[1], st.tren[2]) end,
	[t.."LowerLeg"] = function(b) LOT(b,x,0.28,1.5,1.02,1.03) b.l({R8(b,1.56,0.53,0.56,x), R8(b,1.05,0.55,0.6,x), R8(b,0.3,0.53,0.55,x)}, 0.07, st.duoi[1], st.duoi[2])
		if st.ao then local n = 9 local cx = x+s*0.07 local u, w = b.v(1.62,0.76,0.8,n,cx), b.v(0.5,0.84,0.96,n,cx,0.06,0.06) for i = 1, n do local j, c = i%n+1, i%2 == 0 and THANN or THANN2 PAN(b.m,u[i],u[j],w[i],w[j],0.07,c,FB) b.t(w[i],w[j],w[i]:Lerp(w[j],0.5)-V(0,0.1+(i%3)*0.09,0),0.07,c) end end -- ống áo dài đi theo chân, chạy không bị chân đâm thủng
		if st.goi then b.k(0.62,0.62,0.12,x,1.5,-0.62,st.goi,ME,G(0,0,45)) b.n(b.p(x,1.25,-0.68), b.p(x,0.35,-0.62), {0.1,0.1}, st.vien or st.goi) end if st.quan then for i = 0, 2 do b.vien(R8(b,0.5+i*0.26,0.58,0.6,x), {0.07,0.1}, st.quan, LE) end end end,
	[t.."Foot"] = function(b) b.k(1.08,0.36,1.14,x,0.2,0.02,st.giay[1],st.giay[2]) local d = st.mui or 0.62 NEM(b, V(1.04,0.34,d), x,0.19,-0.55-d/2, DO(st.giay[1],0.9), st.giay[2]) if st.vien then b.n(b.p(x,0.4,-0.56), b.p(x,0.06,-0.55-d), {0.09,0.06}, st.vien) end end} end
local function DAU_AN(b, x, y, z, r, c, vl, nghieng) local F = b.B*CF(x,y,z)*G(nghieng or 0,0,0) VANH(b.m, F, r, r*0.22, 0.09, 8, c, vl or ME) THANH(b.m, (F*CF(0,r*1.55,0)).Position, (F*CF(0,-r*2,0)).Position, {r*0.24,0.09}, c, vl or ME) THANH(b.m, (F*CF(-r*0.75,-r*1.45,0)).Position, (F*CF(r*0.75,-r*1.45,0)).Position, {r*0.22,0.09}, c, vl or ME) end
local bao, KM = {}, {}
local function NGUOI(ten, stt, ds) local con = Instance.new("Model") con.Name = ten local goc = CF((stt-2.5)*7,0,0) local so, tg = 0, 0 local phan = {} for _, d in ds do for k, f in d do phan[k] = f end end
	for t, c in TAM do local m = Instance.new("Model") m.Name = t local kh = Instance.new("Part") kh.Name, kh.Size, kh.CFrame, kh.Anchored, kh.CanCollide, kh.CanQuery, kh.CanTouch, kh.CastShadow, kh.Transparency, kh.Parent = "Khop", V(0.3,0.3,0.3), goc*CF(c), true, false, false, false, false, 1, m
		if phan[t] then for i, u in HA.GOP(m, "nv_"..ten..t, goc, function(g, B) local b = BO(g, B) b.m, b.B = g, B phan[t](b, g, B) end, {va=false, k=(t == "Head" or t == "UpperTorso") and 2 or 1}) do u.Name = u.Material.Name..#m:GetChildren()..i u.CanTouch, u.CanQuery = false, false so += 1 if u:IsA("PartOperation") then tg += u.TriangleCount end end end m.Parent = con end
	con.Parent = kho table.insert(bao, ten.." "..so.." khối "..tg.." tam giác") end

---------------------------------------------------------------- 1. TIÊN PHONG: to ngang, vai ba lớp rất rộng, mũ trụ chữ thập đồng có mào đỏ dựng, khiên tháp ở cẳng tay trái
local function VAITO(r, lop) return function(b, s, x) local X = b.B*CF(x+s*0.14,4.3,0)*G(0,0,-s*16) local t = {} for i = 0, lop-1 do t[i+1] = {0.62-i*0.36, r*(0.52+i*0.13), 0.12-i*0.36, r*(0.74+i*0.13), i%2 == 0 and THEP or THEP2} end VAI(b, X, s, t, 0.09, true)
	for i = -1, 1 do THANH(b.m, (X*CF(s*0.3,0.66,i*0.24)).Position, (X*CF(s*r*0.76,0.14,i*0.52)).Position, {0.1,0.1}, DONG, ME) end end end
local gt = {tren={THEP2,ME}, duoi={THEP,ME}, gang=SAT, vien=DONG, loe=0.74, vai=VAITO(1.18,3)}
local gtr = table.clone(gt) gtr.cang = function(b) -- khiên tháp
	local K = b.B*CF(-2.36,3.0,0)*G(0,90,0) -- mặt khiên nhìn ra ngoài (-X)
	for i = -2, 2 do local x = i*0.44 local duoi = -1.35-0.5*(1-math.abs(i)/2.4) local tren = 1.3+0.16*(1-math.abs(i)/2) P(b.m, V(0.45,tren-duoi,0.13), K*CF(x,(tren+duoi)/2,i*i*0.055-0.1), i%2 == 0 and SAT or THEP2, ME) end
	local vien = {{-1.1,1.3},{0,1.5},{1.1,1.3},{1.1,-1.3},{0,-1.95},{-1.1,-1.3}} for i, q in vien do local e = vien[i%6+1] local function o(v) return (K*CF(v[1],v[2],v[1]*v[1]*0.18-0.13)).Position end THANH(b.m, o(q), o(e), {0.17,0.17}, DONG, ME) end
	local F = K*CF(0,0.15,-0.24) VANH(b.m, F, 0.5, 0.12, 0.12, 8, DONG, ME) P(b.m, V(0.13,2.1,0.1), F*CF(0,-0.1,0), DONG, ME) P(b.m, V(1.5,0.12,0.1), F*CF(0,-0.62,0), DONG, ME) P(b.m, V(0.42,0.42,0.16), F*G(0,0,45), THEP, ME)
	for _, y in {0.25,-0.3} do b.k(0.62,0.14,0.9,-2.05,3.0+y,0,DA2,LE) end end
NGUOI("TienPhong", 1, {TAY(-1, gtr), TAY(1, gt), CHAN(-1, {tren={THEP2,ME}, duoi={THEP,ME}, goi=THEP, vien=DONG, giay={SAT,ME}}), CHAN(1, {tren={THEP2,ME}, duoi={THEP,ME}, goi=THEP, vien=DONG, giay={SAT,ME}}), {
	Head = function(b) local n = 8 b.l({b.v(4.74,0.72,0.74,n), b.v(5.4,0.8,0.86,n), b.v(5.78,0.78,0.83,n), b.v(6.12,0.52,0.58,n), b.v(6.34,0.1,0.14,n)}, 0.08, THEP, ME)
		b.k(0.62,0.13,0.1,0,5.44,-0.84,TOI,FB) for s = -1, 1, 2 do b.n(b.p(0,5.62,-0.93), b.p(s*0.74,5.6,-0.4), {0.14,0.17}, DONG) for i = 1, 3 do b.k(0.055,0.34,0.08,s*(0.09+i*0.075),5.06,-0.82,TOI,FB) end end
		b.n(b.p(0,6.3,-0.24), b.p(0,5.72,-0.92), {0.14,0.14}, DONG) b.n(b.p(0,5.74,-0.92), b.p(0,4.8,-0.86), {0.13,0.16}, DONG) b.vien(b.v(4.76,0.75,0.77,n), {0.09,0.13}, DONG)
		for i = 0, 6 do local t = i/6 local a = b.p(0,6.22-t*t*0.75,-0.42+t*1.28) b.n(a, a+V(0,0.62-0.16*t,0.2+0.5*t), {0.2,0.36}, i%2 == 0 and RUOU or C3(122,36,40), FB) end end, -- mào
	UpperTorso = function(b) LOT(b,0,3.1,4.72,2.03,1.03) b.l({R8(b,3.05,1.08,0.62), R8(b,3.55,1.1,0.66), R8(b,4.25,1.2,0.8), R8(b,4.72,0.98,0.66)}, 0.09, THEP, ME) b.n(b.p(0,4.66,-0.72), b.p(0,3.1,-0.74), {0.15,0.18}, THEP2)
		for s = -1, 1, 2 do b.n(b.p(s*0.98,3.45,-0.68), b.p(0,3.2,-0.76), {0.1,0.12}, DONG) end DAU_AN(b, 0, 4.2, -0.9, 0.24, DONG)
		b.l({b.v(4.95,0.78,0.74,8), b.v(4.56,1.0,0.86,8)}, 0.09, THEP2, ME) b.vien(b.v(4.95,0.79,0.75,8), {0.09,0.1}, DONG) -- cổ giáp
		b.choang(function(u) return u*1.0,4.78,0.98-0.08*u*u end, function(u) return u*1.42,0.75,1.35-0.2*u*u end, 7, 4, RUOU, RUOU2, {0,0.7,0.25,1.05,0.1,0.8,0.35,0.9}) end,
	LowerTorso = function(b) LOT(b,0,2.7,3.12,2.03,1.03) b.l({R8(b,3.16,1.1,0.65), R8(b,2.7,1.12,0.68)}, 0.09, DA2, LE) b.k(0.5,0.5,0.14,0,2.95,-0.72,DONG,ME,G(0,0,45))
		for s = -1, 1, 2 do for i = 0, 1 do local X = b.B*CF(s*(0.98+i*0.06),2.62-i*0.36,0)*G(0,0,s*(12+i*4)) P(b.m, V(0.1,0.5,1.16+i*0.1), X, i == 0 and THEP or THEP2, ME) end b.n(b.p(s*1.18,2.05,-0.6), b.p(s*1.18,2.05,0.6), {0.1,0.12}, DONG) end
		b.k(0.78,1.3,0.07,0,2.1,-0.74,RUOU,FB,G(4,0,0)) b.t(b.p(-0.39,1.47,-0.78), b.p(0.39,1.47,-0.78), b.p(0.05,0.92,-0.82), 0.07, RUOU) for s = -1, 1, 2 do b.n(b.p(s*0.36,2.7,-0.76), b.p(s*0.36,1.5,-0.84), {0.06,0.05}, DONG) end end}})

---------------------------------------------------------------- 2. THỢ SĂN: mũ trùm nhọn, mặt nạ sắt, ống tên vắt vai phải, khăn choàng lệch trái, cung dài ở tay trái
local da = {tren={REU2,FB}, duoi={DA,LE}, gang=DA2, loe=0.6}
local dt = table.clone(da) dt.vai = function(b, s, x) local X = b.B*CF(x-0.06,4.3,0)*G(0,0,14) VAI(b, X, s, {{0.56,0.56,0.1,0.8,DA2},{0.2,0.7,-0.28,0.88,THEP2},{-0.16,0.76,-0.62,0.9,DA2}}, 0.08) end
dt.cang = function(b, s, x) for i = 0, 2 do b.vien(R8(b,3.35-i*0.33,0.61,0.62,x), {0.08,0.1}, i%2 == 0 and DA2 or REU, LE) end end
dt.ban = function(b, s, x) -- cung
	local z = -0.62 local q = {{0,z},{0.62,z-0.1},{1.25,z+0.12},{1.8,z+0.55},{2.12,z+0.62}} local w = {0.2,0.19,0.15,0.11,0.06} for d = -1, 1, 2 do for i = 1, 4 do local d0 = d < 0 and 0.95 or 1 b.n(b.p(x,2.34+d*d0*q[i][1],q[i][2]), b.p(x,2.34+d*d0*q[i+1][1],q[i+1][2]), {w[i]*0.9,w[i]*1.5}, i%2 == 1 and C3(92,66,44) or C3(70,50,36), WD) end b.k(0.24,0.12,0.36,x,2.34+d*0.62,z-0.1,DONG,ME) end
	b.n(b.p(x,2.34+2.1,z+0.6), b.p(x,2.34-2.0,z+0.6), 0.035, XUONG, FB) b.k(0.26,0.6,0.3,x,2.34,z,DA2,LE) end
local dp = table.clone(da) dp.cang = function(b, s, x) b.k(0.12,0.8,0.7,x+0.62,3.05,0,THEP2,ME) b.k(0.14,0.1,0.76,x+0.62,3.4,0,DONG,ME) b.k(0.14,0.1,0.76,x+0.62,2.7,0,DONG,ME) end
local function chanTS() return {tren={DA2,LE}, duoi={DA,LE}, quan=DA2, giay={C3(56,44,36),LE}} end
NGUOI("ThoSan", 2, {TAY(-1, dt), TAY(1, dp), CHAN(-1, chanTS()), CHAN(1, chanTS()), {
	Head = function(b) local n = 9 local f = -pi/2-pi/n -- mặt số 1 nằm chính giữa phía trước
		local function v(y, rx, rz, cz) local t = {} for i = 1, n do local a = -pi/2+2*pi*(i-1.5)/n t[i] = b.p(cos(a)*rx,y,(cz or 0)+sin(a)*rz) end return t end
		local r = {v(4.62,0.98,0.92,0.02), v(5.15,0.84,0.9,-0.02), v(5.66,0.8,0.98,-0.04), v(6.12,0.56,0.74,0.04), v(6.52,0.28,0.34,0.3), v(6.95,0.05,0.06,0.74)}
		for i = 1, 5 do CO_(b, r[i], r[i+1], 0.08, i%2 == 0 and {REU,REU2,REU} or {REU2,REU,REU}, FB, i < 3 and {[1]=true} or {}) end
		b.n(r[1][1], r[2][1], {0.1,0.14}, DA2, LE) b.n(r[1][2], r[2][2], {0.1,0.14}, DA2, LE) b.n(r[2][1], r[3][1], {0.1,0.14}, DA2, LE) b.n(r[2][2], r[3][2], {0.1,0.14}, DA2, LE) b.n(r[3][1], r[3][2], {0.12,0.16}, DA2, LE)
		b.k(0.94,1.05,0.1,0,5.2,-0.66,TOI,FB) for s = -1, 1, 2 do PAN(b.m, b.p(0,5.3,-0.86), b.p(s*0.42,5.32,-0.7), b.p(0,4.76,-0.82), b.p(s*0.3,4.8,-0.7), 0.07, THEP2, ME) b.k(0.2,0.055,0.05,s*0.2,5.42,-0.74,C3(196,150,80),M.Neon,G(0,-s*18,s*10)) end b.n(b.p(0,5.62,-0.86), b.p(0,4.76,-0.88), {0.09,0.09}, THEP) end,
	UpperTorso = function(b) LOT(b,0,3.1,4.72,2.03,1.03) b.l({R8(b,3.05,1.07,0.6), R8(b,3.7,1.08,0.63), R8(b,4.68,1.08,0.62)}, 0.08, DA, LE) for i = -1, 1, 2 do b.n(b.p(i*0.3,4.5,-0.68), b.p(i*0.3,3.1,-0.66), {0.08,0.07}, DA2, LE) end
		b.l({b.v(4.86,0.82,0.76,9), b.v(4.28,1.34,0.98,9,-0.08,0,0.08)}, 0.08, REU, FB) for i, u in b.v(4.3,1.32,0.97,9,-0.08,0,0.08) do local w = b.v(4.3,1.32,0.97,9,-0.08,0,0.08)[i%9+1] b.t(u, w, u:Lerp(w,0.5)-V(0,({0.35,0.6,0.25,0.5,0.7})[i%5+1],0), 0.07, i%2 == 0 and REU or REU2) end
		b.n(b.p(0.98,4.4,-0.72), b.p(-0.85,3.12,-0.68), {0.09,0.26}, DA2, LE) b.k(0.34,0.34,0.1,0.02,3.74,-0.78,DONG,ME,G(0,0,45))
		-- ống tên chéo lưng, đuôi tên nhô trên vai phải
		local Q = b.B*CF(0.1,3.75,0.98)*G(4,0,-28) HA.NON(b.m, Q*CF(0,-1.15,0), 0.5, 0.44, 0.72, 0.6, 2.2, DA, LE) for _, y in {-0.85,0.85} do HA.NON(b.m, Q*CF(0,y,0), 0.72, 0.64, 0.74, 0.66, 0.16, DONG, ME) end
		for i = 0, 4 do local a = Q*CF(-0.24+i*0.12,1.05,(i%2)*0.2-0.1)*G(0,0,(2-i)*3) P(b.m, V(0.06,1.1,0.06), a*CF(0,0.4,0), C3(120,96,68), WD) for g = 0, 1 do P(b.m, V(0.26,0.46,0.035), a*CF(0,0.78+(i%3)*0.08,0)*G(0,g*90+20,0), i%2 == 0 and XUONG or SON2, FB) end end
		b.choang(function(u) return -0.5+u*0.62,4.5,0.8 end, function(u) return -0.72+u*0.95,1.5,1.25-0.1*u*u end, 5, 3, REU, REU2, {0.1,1.0,0.3,1.4,0,0.8}) end,
	LowerTorso = function(b) LOT(b,0,2.7,3.12,2.03,1.03) b.l({R8(b,3.16,1.09,0.63), R8(b,2.86,1.1,0.64)}, 0.09, DA2, LE) b.k(0.36,0.34,0.12,0,3.0,-0.7,DONG) b.k(0.5,0.5,0.34,0.82,2.72,-0.62,DA,LE,G(0,-14,0)) b.k(0.54,0.16,0.38,0.82,2.94,-0.63,DA2,LE,G(0,-14,0))
		b.vay(2.95,{1.08,0.64},2.05,{1.2,0.84},9,0,{0.5,0.2,0.75,0.35,0.6,0.15,0.45}, REU2, REU) HA.LUOI(b.m, b.B*CF(-1.2,2.75,-0.1)*G(180,0,-6), 1.15, 0.2, 0.09, THEP, ME, 0.3) b.k(0.14,0.5,0.14,-1.18,2.98,-0.1,DA2,LE) end}})

---------------------------------------------------------------- 3. THỢ KHẮC ẤN: cao nhất, mũ tháp nhọn có vòng ấn đồng sau đầu, áo dài chấm gót, tay áo loe, ba bia ấn đeo lưng, ánh lạnh
local ak = {tren={THANN,FB}, duoi={THANN2,FB}, gang=DA, loe=0.92, vien=DONG, vai=function(b, s, x) local X = b.B*CF(x+s*0.04,4.3,0)*G(0,0,-s*12) VAI(b, X, s, {{0.6,0.52,-0.1,0.86,THEP2}}, 0.08, true) end}
local akt = table.clone(ak) akt.ban = function(b, s, x) local F = b.B*CF(x,1.98,-0.2)*G(90,0,0) VANH(b.m, F, 0.42, 0.07, 0.06, 8, LANH, M.Neon) P(b.m, V(0.3,0.3,0.06), F*G(0,0,45), LANH, M.Neon) end
NGUOI("ThoKhacAn", 3, {TAY(-1, akt), TAY(1, ak), CHAN(-1, {tren={THANN2,FB}, duoi={DA2,LE}, giay={SAT,ME}, ao=true}), CHAN(1, {tren={THANN2,FB}, duoi={DA2,LE}, giay={SAT,ME}, ao=true}), {
	Head = function(b) local n = 8 b.l({b.v(4.74,0.7,0.72,n), b.v(5.5,0.76,0.8,n), b.v(6.0,0.74,0.76,n)}, 0.08, THEP2, ME) b.l({b.v(5.98,0.82,0.84,n), b.v(6.6,0.62,0.62,n), b.v(7.25,0.34,0.34,n), b.v(7.75,0.04,0.04,n)}, 0.08, THANN, FB) b.vien(b.v(6.0,0.84,0.86,n), {0.12,0.2}, DONG)
		for i = 1, 4 do local a = (i-0.5)*pi/2+pi/4 b.n(b.p(cos(a)*0.62,6.62,sin(a)*0.62), b.p(0,7.74,0), {0.07,0.07}, DONG) end b.n(b.p(0,6.08,-0.86), b.p(0,6.62,-0.66), {0.14,0.08}, LANH, M.Neon)
		for s = -1, 1, 2 do PAN(b.m, b.p(0,5.86,-0.92), b.p(s*0.56,5.84,-0.62), b.p(0,4.66,-0.98), b.p(s*0.5,4.78,-0.66), 0.08, THEP, ME) b.k(0.24,0.08,0.06,s*0.26,5.46,-0.86,TOI,FB,G(0,-s*28,0)) b.k(0.07,0.5,0.06,s*0.26,5.1,-0.88,TOI,FB,G(0,-s*28,0)) end b.n(b.p(0,5.9,-0.96), b.p(0,4.66,-1.02), {0.1,0.08}, DONG)
		VANH(b.m, b.B*CF(0,5.75,0.86), 1.08, 0.13, 0.1, 12, DONG, ME) for i = 0, 7 do local a = i*pi/4 b.n(b.p(cos(a)*1.12,5.75+sin(a)*1.12,0.86), b.p(cos(a)*1.44,5.75+sin(a)*1.44,0.86), {0.13,0.08}, i%2 == 0 and DONG or THEP2) end
		for i = -2, 2 do local x = i*0.3 b.k(0.31,1.0,0.07,x,4.95-math.abs(i)*0.03,0.82-math.abs(i)*0.06,i%2 == 0 and THANN or THANN2,FB,G(-7,-i*12,0)) end end,
	UpperTorso = function(b) LOT(b,0,3.1,4.72,2.03,1.03) b.l({R8(b,3.05,1.07,0.61), R8(b,4.68,1.08,0.64)}, 0.08, THANN, FB) b.l({b.v(4.98,0.8,0.76,8), b.v(4.5,1.16,0.96,8)}, 0.09, THEP2, ME) b.vien(b.v(4.5,1.17,0.97,8), {0.1,0.12}, DONG)
		for s = -1, 1, 2 do b.k(0.4,1.7,0.09,s*0.52,3.72,-0.74,DA,LE,G(3,0,0)) b.n(b.p(s*0.3,4.5,-0.82), b.p(s*0.3,2.95,-0.76), {0.06,0.06}, DONG) end DAU_AN(b, 0, 4.0, -0.86, 0.3, LANH, M.Neon) b.k(0.18,0.18,0.1,0,4.0,-0.86,LANH,M.Neon,G(0,0,45))
		-- ba bia ấn trên lưng
		b.k(1.7,0.16,0.3,0,3.35,0.86,DA2,WD) b.k(1.7,0.16,0.3,0,4.25,0.86,DA2,WD) for i = -1, 1 do local X = b.B*CF(i*0.62,3.72+(i == 0 and 0.22 or 0),1.08)*G(0,0,-i*9) P(b.m, V(0.54,1.7,0.2), X, i == 0 and C3(104,102,100) or C3(88,86,86), M.Slate) P(b.m, V(0.38,0.38,0.2), X*CF(0,0.85,0)*G(0,0,45), C3(96,94,92), M.Slate) VANH(b.m, X*CF(0,0.3,0.12), 0.15, 0.05, 0.05, 6, LANH, M.Neon) P(b.m, V(0.05,0.75,0.05), X*CF(0,-0.25,0.12), LANH, M.Neon) end end,
	LowerTorso = function(b) LOT(b,0,2.7,3.12,2.03,1.03) b.l({R8(b,3.16,1.09,0.64), R8(b,2.84,1.1,0.65)}, 0.09, DA2, LE) b.vien(R8(b,3.0,1.13,0.68), {0.08,0.1}, DONG)
		local n = 10 local u, w, z = b.v(2.98,1.1,0.68,n), b.v(2.2,1.24,0.92,n,0,0.03,0.04), b.v(1.45,1.36,1.08,n,0,0.05,0.07) for i = 1, n do local j, c = i%n+1, i%2 == 0 and THANN or THANN2 PAN(b.m,u[i],u[j],w[i],w[j],0.08,c,FB) PAN(b.m,w[i],w[j],z[i],z[j],0.08,c,FB) b.t(z[i],z[j],z[i]:Lerp(z[j],0.5)-V(0,0.16+(i%3)*0.13,0),0.07,c) end
		b.k(0.92,1.75,0.08,0,2.07,-1.02,DA,LE,G(9,0,0)) for s = -1, 1, 2 do b.n(b.p(s*0.44,2.9,-0.93), b.p(s*0.44,1.22,-1.2), {0.07,0.07}, DONG) end b.n(b.p(-0.44,1.22,-1.2), b.p(0.44,1.22,-1.2), {0.07,0.1}, DONG)
		-- đục, búa khắc treo hông
		for i = 0, 2 do local x = 0.82+i*0.17 b.n(b.p(x,2.95,-0.72+i*0.12), b.p(x+0.03,2.1-i*0.12,-0.82+i*0.1), {0.09,0.09}, i == 1 and WD and DA or THEP) end b.k(0.36,0.2,0.22,-0.95,2.2,-0.72,THEP2) b.n(b.p(-0.95,2.9,-0.66), b.p(-0.95,2.05,-0.74), 0.1, DA, WD) end}})

---------------------------------------------------------------- 4. KỊCH SĨ: mặt nạ nửa trắng nửa đỏ, mũ hề hai chỏm cong treo chuông, cổ xếp nếp trắng ngà, áo chia đôi màu, đuôi áo rách tẽ đôi
local function tayKS(c1, c2) return {tren={c1,FB}, duoi={c2,FB}, gang=C3(48,30,32), loe=0.58, vai=function(b, s, x) for i = 0, 6 do local a = (i-3)*0.52 local h = b.B*CF(x,4.24,0)*CFrame.Angles(0,-a*s,0) P(b.m, V(0.13,0.92,0.34), h*CF(s*0.68,0,0)*G(0,0,s*4), i%2 == 0 and c1 or (c1 == SON2 and HAC or SON2), FB) end b.vien(R8(b,3.74,0.62,0.62,x), {0.1,0.12}, DONG) end,
	cang=function(b, s, x) local u, w = b.v(2.86,0.6,0.6,10,x), b.v(2.62,0.94,0.94,10,x,0,0.13) for i = 1, 10 do PAN(b.m,u[i],u[i%10+1],w[i],w[i%10+1],0.05,i%2 == 0 and XUONG or DO(XUONG,0.84),FB) end end} end
local function chanKS(c1, c2) return {tren={c1,FB}, duoi={c2,FB}, vien=DONG, mui=1.0, giay={C3(58,30,32),LE}} end
NGUOI("KichSi", 4, {TAY(-1, tayKS(HAC, SON2)), TAY(1, tayKS(SON2, HAC)), CHAN(-1, chanKS(SON2, HAC)), CHAN(1, chanKS(HAC, SON2)), {
	Head = function(b) local n = 8 b.l({b.v(4.8,0.66,0.66,n,0,0.06), b.v(5.4,0.76,0.76,n,0,0.06), b.v(5.86,0.7,0.74,n,0,0.04), b.v(6.12,0.4,0.44,n,0,0.06)}, 0.08, SON2, FB) b.k(0.66,0.1,0.7,0,6.13,0.06,SON2,FB)
		for s = -1, 1, 2 do local c = s < 0 and C3(214,206,186) or SON -- mặt nạ gập giữa sống mũi
			PAN(b.m, b.p(0,5.98,-0.82), b.p(s*0.56,5.86,-0.58), b.p(0,5.3,-0.98), b.p(s*0.62,5.3,-0.62), 0.08, c, s < 0 and M.Limestone or FB) PAN(b.m, b.p(0,5.3,-0.98), b.p(s*0.62,5.3,-0.62), b.p(0,4.6,-0.86), b.p(s*0.2,4.72,-0.8), 0.08, DO(c,0.92), s < 0 and M.Limestone or FB)
			b.k(0.32,0.14,0.08,s*0.28,5.5,-0.88,TOI,FB,G(0,-s*30,s*20)) b.n(b.p(s*0.28,5.4,-0.88), b.p(s*0.22,4.98,-0.9), {0.055,0.05}, s < 0 and SON or TOI, FB) b.n(b.p(s*0.02,5.0,-0.98), b.p(s*0.28,5.1,-0.84), {0.06,0.05}, TOI, FB) b.n(b.p(0,6.02,-0.84), b.p(s*0.62,5.86,-0.56), {0.1,0.12}, DONG) end b.n(b.p(0,5.98,-0.86), b.p(0,4.62,-0.92), {0.05,0.08}, DONG)
		MUI(b, {V(-0.34,5.95,0.1),V(-0.72,6.5,0.12),V(-1.2,6.86,0.16),V(-1.68,6.78,0.2),V(-1.95,6.4,0.22)}, {0.66,0.52,0.38,0.24,0.12}, XUONG, DO(XUONG,0.82)) MUI(b, {V(0.34,5.95,0.1),V(0.86,6.36,0.14),V(1.34,6.34,0.2),V(1.62,5.95,0.24),V(1.66,5.5,0.26)}, {0.66,0.52,0.38,0.24,0.12}, SON, SON2)
		for _, q in {{-1.97,6.24,0.22},{1.66,5.34,0.26}} do b.k(0.27,0.27,0.27,q[1],q[2],q[3],DONG,ME,G(45,0,45)) end end,
	UpperTorso = function(b) LOT(b,0,3.1,4.72,2.03,1.03) for s = -1, 1, 2 do for i = 0, 3 do local y = 3.02+i*0.42 PAN(b.m, b.p(0,y+0.44,-0.76+i*0.015), b.p(s*1.06,y+0.44,-0.6), b.p(0,y,-0.74), b.p(s*1.06,y,-0.6), 0.08, s < 0 and (i%2 == 0 and SON or SON2) or (i%2 == 0 and HAC or HAC2), FB) b.n(b.p(s*0.12,y+0.42,-0.8), b.p(s*(0.86-i*0.1),y+0.2,-0.74), {0.07,0.05}, XUONG, FB) end b.k(0.08,1.7,1.24,s*1.07,3.88,0,s < 0 and SON2 or HAC,FB) end for s = -1, 1, 2 do b.k(1.08,1.7,0.09,s*0.54,3.88,0.62,s < 0 and SON2 or HAC,FB) for i = 0, 3 do b.n(b.p(0,3.3+i*0.36,0.69), b.p(s*0.42,3.46+i*0.36,0.69), {0.07,0.05}, XUONG, FB) end end
		for i = 0, 3 do b.k(0.17,0.17,0.12,0,3.2+i*0.38,-0.82,DONG,ME,G(0,0,45)) end
		-- cổ xếp nếp: hai tầng nan nhọn xòe
		for t = 0, 1 do local m0 = 14 for i = 1, m0 do local a = 2*pi*(i-0.5+t*0.5)/m0 local r = (i%2 == 0 and 1.34 or 1.16)-t*0.16 local d = 2*pi/m0*0.56 local y = 4.72+t*0.14 b.t(b.p(cos(a-d)*0.7,y,sin(a-d)*0.68), b.p(cos(a+d)*0.7,y,sin(a+d)*0.68), b.p(cos(a)*r,y-0.16+t*0.1,sin(a)*r*0.94), 0.06, t == 0 and DO(XUONG,0.78) or C3(210,202,182)) end end end,
	LowerTorso = function(b) LOT(b,0,2.7,3.12,2.03,1.03) b.l({R8(b,3.16,1.09,0.63), R8(b,2.8,1.1,0.65)}, 0.09, C3(52,30,32), LE) b.k(0.42,0.42,0.12,0,2.98,-0.7,DONG,ME,G(0,0,45))
		for s = -1, 1, 2 do local A = {} for i = 0, 3 do A[i] = {} for j = 0, 3 do local t, u = i/3, j/3 A[i][j] = b.p(s*(0.05+u*1.02+t*(0.2+u*0.62)), 2.98-t*1.7+(i == 3 and ({0,0.5,-0.25,0.65})[j+1] or 0), 0.66-u*0.3+t*(0.75-u*0.2)+(j%2 == 0 and 0.06 or -0.06)*t) end end
			for i = 0, 2 do for j = 0, 2 do local c = j%2 == 0 and (s < 0 and SON or HAC) or (s < 0 and SON2 or j == 1 and DO(XUONG,0.85) or HAC2) if i < 2 then PAN(b.m, A[i][j], A[i][j+1], A[i+1][j], A[i+1][j+1], 0.07, c, FB) else b.t(A[i][j], A[i][j+1], A[i+1][j], 0.07, c) b.t(A[i][j+1], A[i+1][j+1], A[i+1][j], 0.07, c) end end end
			for i = 0, 2 do local x = s*(0.2+i*0.36) b.t(b.p(x-0.2,2.82,-0.72+i*0.03), b.p(x+0.2,2.82,-0.72+i*0.03), b.p(x,1.9+i*0.12,-0.86+i*0.04), 0.06, i == 1 and XUONG or s < 0 and SON2 or HAC) end end end}})
kho.Parent = W0 print(table.concat(bao, " | "))
