-- Cổng chính Thành Chuông Câm: hai tháp lệch nhau, cửa vòm lùi nhiều lớp, chuông nứt treo trên cửa, tường thành hai bên.
-- Mặt ngoài nhìn về nam (+Z). Khối nhìn thấy không chặn người, trừ lõi thô (Loi) và hộp chặn trong suốt (VaCham).
local g = MOI("Cong")
S.tuong, S.bong = DO(S.tuong,0.86), DO(S.bong,0.86) -- tường lõm tối hơn trụ và gờ một bậc để nhìn xa vẫn tách lớp
local function THUMUC(ten) local f = Instance.new("Folder") f.Name = ten f.Parent = g return f end
local loi, chan, nb = THUMUC("Loi"), THUMUC("VaCham"), THUMUC("NhanBan") -- thư mục thì XONG không gộp
local function NB(cha, ten, cf, dung, tc) local t = HA.GOP(cha, ten, cf, dung, tc) for _, p in t do p.Name = ten end return t end -- đặt tên theo khuôn cho dễ đo, dễ tìm
local function LOI(s, cf, mau) return P(loi, s, cf, mau or S.bong, LM) end
local function VC(s, cf) return P0(chan, s, cf, C3(90,90,90), M.Slate, {trong=1,bong=false}) end
local function NAM(x, y, z) return CF(x,y,z)*G(0,180,0) end -- khung có -Z hướng về nam
local WG, NHE = {lop="WedgePart"}, {bong=false,va=false}
local tan8 = math.tan(pi/8)

-- trụ ốp giật cấp như mẫu C nhưng mạch đá thưa hơn cho nhẹ
local function TRU(cha, cf, w, ds) for i, d in ds do P(cha, V(w,d[2]-d[1],d[3]), cf*CF(0,(d[1]+d[2])/2,-d[3]/2), S.nga, LM)
	for k = 1, math.floor((d[2]-d[1]-1.4)/3.9) do P(cha, V(w+0.07,0.13,d[3]+0.035), cf*CF(0,d[1]+k*3.9,-(d[3]+0.035)/2), DO(S.nga,0.66), M.Slate, {bong=false,va=false}) end
	local s = d[3]-(ds[i+1] and ds[i+1][3] or 0) P(cha, V(w,s*1.5,s), cf*CF(0,d[2]+s*0.75,-d[3]+s/2), S.sang, LM, {lop="WedgePart"}) P(cha, V(w+0.35,0.35,d[3]+0.2), cf*CF(0,d[2]-0.1,-d[3]/2-0.05), S.sang, LM) end end
-- mạch đá khối lớn (vật liệu Slate để gộp riêng, không cắt vụn mặt tường), bỏ bớt đoạn cho đỡ đều: lo(y) = nửa rộng chỗ khoét (tâm x0)
local function VACH(cha, cf, W, H, D, b, x0, lo)
	local m = DO(S.tuong,0.66)
	for i = 1, math.floor(H/b) do local y1, ym = i*b, (i-0.5)*b
		local function doan(a, c) if c-a > 1 then P(cha, V(c-a,0.12,0.1), cf*CF((a+c)/2,y1,-D/2), m, M.Slate, NHE) end end
		local function dung(a, c) local n = math.floor((c-a)/(b*1.9)+0.4) for k = 1, n do local x = a+(c-a)*(k-(i%2==0 and 0.25 or 0.7))/n if R(0,1) < 0.8 then P(cha, V(0.12,b,0.1), cf*CF(x,ym,-D/2), m, M.Slate, NHE) end end end
		local w = lo and lo(y1) if w then doan(-W/2,x0-w) doan(x0+w,W/2) elseif y1 < H-0.5 then doan(-W/2,W/2) end
		local w2 = lo and math.max(lo(ym) or 0, lo(y1) or 0, lo(y1-b) or 0) or 0 if w2 > 0 then dung(-W/2,x0-w2) dung(x0+w2,W/2) else dung(-W/2,W/2) end end
end
-- ô tường lõm vòm nhọn có mạch đá, trong ô là khe bắn tên
local function OLOM(cha, cf, W, H, D, q)
	CUASO(cha, cf, W, H, D, q)
	if q.vach then VACH(cha, cf, W, H, D, q.vach, q.x or 0, function(y) if y < q.be-0.6 or y > q.chan+q.vuon+q.k*1.2 then return nil end if y < q.be+0.3 then return q.w+q.k*1.6 end local t = math.max(0,(y-q.chan)/(q.vuon+q.k*1.2)) return (q.w+q.k*1.05)*math.sqrt(math.max(0,1-t^1.7))+0.05 end) end
end
local function KHE(cha, cf, h, gon) -- khe chữ thập, -Z ra ngoài, gốc ở giữa khe
	P(cha, V(0.8,h,0.3), cf*CF(0,0,-0.08), S.toi, M.Slate, NHE) P(cha, V(2.6,0.8,0.3), cf*CF(0,h*0.12,-0.07), S.toi, M.Slate, NHE)
	if gon then return end for s = -1, 1, 2 do P(cha, V(0.55,h+1,0.6), cf*CF(s*0.75,-h*0.02,-0.02), S.tuong, LM, NHE) end
	P(cha, V(2.3,0.5,0.9), cf*CF(0,-h/2-0.5,-0.05), S.nga, LM, NHE)
end
-- một tầng tháp vuông: mỗi mặt hai ô lõm. boqua[f] = mặt để trơn, f: 0 bắc, 1 tây, 2 nam, 3 đông
local function TANG(cha, cx, cz, w, y0, y1, D, q, boqua, mach, khe)
	for f = 0, 3 do local W = f%2==0 and w or w-2*D local cf = CF(cx,y0,cz)*G(0,90*f,0)*CF(0,0,-(w/2-D/2))
		if boqua and boqua[f] then P(cha, V(W,y1-y0,D), cf*CF(0,(y1-y0)/2,0), S.tuong, LM)
		else for s = -1, 1, 2 do local o = table.clone(q) o.x = -s*q.vao o.vach = mach[f] or nil OLOM(cha, cf*CF(s*W/4,0,0), W/2, y1-y0, D, o)
				if khe then KHE(cha, cf*CF(s*W/4+o.x,(q.be+q.chan)/2+1,D/2), (q.chan-q.be)*0.42) end end end end
end
-- vành mặt chìa: côn đỡ, vòm nhỏ, lan can răng cưa. F = khung giữa mặt (y chân côn, mặt tường ở z=0, -Z ra ngoài)
local function CHIA(cha, F, W, nho, n, bo, gon) -- gon: bỏ vòm nhỏ giữa các côn
	local b = W/n
	for i = 0, n do local x = -W/2+i*b
		if not gon then P(cha, V(1.5,1.8,nho*0.45), F*CF(x,0.9,-nho*0.225), S.nga, LM) end P(cha, V(1.5,1.7,nho*0.72), F*CF(x,2.6,-nho*0.36), S.nga, LM) P(cha, V(1.55,1.5,nho), F*CF(x,4.2,-nho/2), S.sang, LM)
		if i < n then if gon then P(cha, V(b-1.4,0.9,0.9), F*CF(x+b/2,4.5,-nho+0.5), S.nga, LM) else CUNG(cha, F*CF(x+b/2,2.9,-nho+0.45), (b-1.5)/2, 1.5, 0.7, 0.9, 2, S.nga, LM) end P(cha, V(b-1.4,0.4,nho), F*CF(x+b/2,4.75,-nho/2), S.toi, LM) end end
	P(cha, V(W+1.6,0.8,nho+0.9), F*CF(0,5.3,-nho/2-0.1), S.sang, LM) P(cha, V(W+1,3.8,1.7), F*CF(0,7.5,-nho+0.85), S.tuong, LM)
	local k = math.floor(W/6.2) for i = 0, k do local x = -W/2+0.9+(W-1.8)*i/k if not (bo and bo(x)) then local h = 4.2
		P(cha, V(3.5,h,1.7), F*CF(x,9.4+h/2,-nho+0.85), S.nga, LM) P(cha, V(4,0.6,2.5), F*CF(x,9.7+h,-nho+0.85), S.sang, LM) P(cha, V(0.5,2.4,0.2), F*CF(x,11.2,-nho-0.02), S.toi, M.Slate, NHE) end end
end
local function BATGIAC(cha, cf, w, h, mau, vl) for i = 0, 3 do P(cha, V(w*tan8,h,w), cf*CF(0,h/2,0)*G(0,45*i,0), mau, vl or LM) end end
local function MAINHON(cha, cf, r, h, n) -- mái đá phiến dốc đứng có sống
	local t, d = CHOP(cha, cf, r, h, n, 0.4, S.dong, M.Concrete)
	for i = 1, n do THANH(cha, t[i], t[i]:Lerp(d,0.985), r*0.035+0.12, S.dong2, ME) for _, u in {0.03,0.2,0.37,0.54,0.71} do THANH(cha, t[i]:Lerp(d,u), t[i%n+1]:Lerp(d,u), {r*0.03+0.1,0.3}, S.dong3, M.Concrete, NHE) end end
	P(cha, V(0.35,h*0.12,0.35), cf*CF(0,h*1.04,0), S.vang2, ME) P(cha, V(1,1,1)*(r*0.07+0.4), cf*CF(0,h,0)*G(45,0,45), S.vang2, ME)
end

---------------------------------------------------------------- tháp tây, còn nguyên, cao nhất
local function TRUGOC(cha, cx, cz, w, y, ds, matlay, be) for _, f in matlay do for s = -1, 1, 2 do TRU(cha, CF(cx,y,cz)*G(0,90*f,0)*CF(s*(w/2-be/2-0.4),0,-w/2), be, ds) end end end
local function CHANTHAP(cx, cz, w, mat, cao) for _, f in mat do local F = CF(cx,0,cz)*G(0,90*f,0) -- chân choãi
	P(g, V(w+4,3.2,8), F*CF(0,1.6,-w/2-3), S.chan, LM) P(g, V(w+4.6,0.7,8.8), F*CF(0,3.4,-w/2-3), S.nga, LM)
	P(g, V(w-0.2,cao-3,5.6), F*CF(0,(cao+3)/2,-w/2-2.8), S.chan, LM, WG)
	for i = 1, 3 do local t = i/3.6 P(g, V(w-0.3,0.14,0.14), F*CF(0,3+(cao-3)*t,-w/2-5.6*(1-t)-0.03), DO(S.chan,0.6), LM, NHE) end end end
local function THAPTAY()
	local cx, cz, w = -46, 582, 44
	LOI(V(w-4.8,106,w-4.8), CF(cx,53,cz)) VC(V(w+11,16,w+8), CF(cx-2,8,cz+1))
	CHANTHAP(cx, cz, w, {0,1,2}, 14)
	TANG(g, cx, cz, w, 0, 60, 2.4, {w=5,be=17,chan=39,vuon=9.5,k=1.1,n=7,v=6,vao=-1}, {[3]=true}, {[2]=3.4,[1]=4.4}, true)
	GO(g, cx, 60.6, cz, w, 1.8) TRUGOC(g, cx, cz, w, 0, {{0,20,8.6},{20,44,5.6},{44,57,3.2}}, {0,1,2}, 5.4)
	TANG(g, cx, cz, w-2, 61, 104, 2.4, {w=4.4,be=6,chan=25,vuon=8.5,k=1,n=6,v=5,vao=-1}, nil, {[2]=3.6}, true)
	TRUGOC(g, cx, cz, w-2, 61, {{0,22,4},{22,38,2.4}}, {0,1,2,3}, 4.6)
	for f = 0, 3 do CHIA(g, CF(cx,103,cz)*G(0,90*f,0)*CF(0,0,-w/2+1), w-1, 4, 9, nil, f ~= 2) end
	P(g, V(w+5,0.8,w+5), CF(cx,108.6,cz), S.bong, LM)
	-- chòi góc
	for sx = -1, 1, 2 do for sz = -1, 1, 2 do NB(nb, "choigoc", CF(cx+sx*24,98,cz+sz*24), function(m, B)
		HA.NON(m, B*CF(0,6,0)*G(180,0,0), 8.4, 8.4, 1.4, 1.4, 9, MAU(S.nga,LM), LM) BATGIAC(m, B*CF(0,5.6,0), 9.4, 1, S.sang) BATGIAC(m, B*CF(0,6.4,0), 8.4, 17, S.tuong) BATGIAC(m, B*CF(0,22.8,0), 9.8, 1.1, S.sang) BATGIAC(m, B*CF(0,14.2,0), 9, 0.7, S.sang)
		for i = 0, 7 do local F = B*G(0,45*i,0) P(m, V(0.7,4.6,0.3), F*CF(0,18.6,-4.2), S.toi, M.Slate) CUNG(m, F*CF(0,20.4,-4.25), 0.5, 1, 0.4, 0.5, 2, S.nga, LM) end
		MAINHON(m, B*CF(0,23.8,0), 5.6, 21, 8) end) end end
	-- lầu tám cạnh và mái
	local C = CF(cx,108,cz) BATGIAC(g, C, 28, 36, S.bong)
	for i = 0, 7 do local F = C*G(0,45*i,0)*CF(0,0,-15.2) CUASO(g, F, 32.6*tan8, 36, 2.4, {w=2.7,be=9,chan=23,vuon=5.5,k=0.8,ho=i%2==0 and 1 or 2,n=5,den=true})
		P(g, V(2.6,37,2.6), C*G(0,45*i+22.5,0)*CF(0,18.5,-17.1), S.nga, LM) THAP4(g, C*G(0,45*i+22.5,0)*CF(0,37,-17.1), 2.9, 9, S.nga, LM) end
	BATGIAC(g, C*CF(0,35.4,0), 34.6, 0.9, S.sang) BATGIAC(g, C*CF(0,34.6,0), 33.8, 0.9, S.bong) BATGIAC(g, C*CF(0,8,0), 34, 0.8, S.sang)
	MAINHON(g, C*CF(0,36.3,0), 18, 50, 8)
	-- tượng trong hốc và cờ
	HOC(g, NAM(cx,24,cz+w/2-0.1), 4.4, 15) HOC(g, NAM(cx,70,cz+w/2-1.1), 4.2, 14)
	VAICO(g, NAM(cx-10,57,cz+w/2+1.4), 8, 36, 7, 8, S.vai)
end
---------------------------------------------------------------- tháp đông, vỡ đầu
local function THAPDONG()
	local cx, cz, w = 44, 582, 40
	LOI(V(w-4.8,57,w-4.8), CF(cx,28.5,cz)) VC(V(w+11,16,w+8), CF(cx+2,8,cz+1))
	CHANTHAP(cx, cz, w, {0,3,2}, 14)
	TANG(g, cx, cz, w, 0, 56, 2.4, {w=4.6,be=17,chan=36,vuon=9,k=1.1,n=7,v=6,vao=-1}, {[1]=true}, {[2]=3.4,[3]=4.4}, true)
	GO(g, cx, 56.6, cz, w, 1.8) TRUGOC(g, cx, cz, w, 0, {{0,20,8.6},{20,42,5.6},{42,53,3.2}}, {0,2,3}, 5.2)
	TANG(g, cx, cz, w-2, 57, 90, 2.4, {w=4.2,be=5,chan=17,vuon=8.5,k=1,n=6,v=5,ho=2,vao=-1}, nil, {[2]=3.6})
	TRUGOC(g, cx, cz, w-2, 57, {{0,18,3.8},{18,29,2.2}}, {0,1,2,3}, 4.4)
	P(g, V(w-5,0.8,w-5), CF(cx,58,cz), S.bong, LM) GO(g, cx, 90.4, cz, w-2, 1.5)
	-- đỉnh gãy: góc tây bắc còn cao, sụp dần về đông nam
	local cao = {tb=50,tn=27,dn=0.5,db=13} -- cao tại bốn góc: tây bắc, tây nam, đông nam, đông bắc
	local r = (w-2)/9 for f, q in {[0]={"db","tb"},[1]={"tb","tn"},[2]={"tn","dn"},[3]={"dn","db"}} do local F = CF(cx,90.8,cz)*G(0,90*f,0) for i = 1, 9 do local t = (i-1)/8 local a, b = cao[q[1]], cao[q[2]]
		local h = math.max(0.4, a+(b-a)*(a > b and t^0.75 or t^1.4)+(i > 1 and i < 9 and R(-2.4,2.4) or 0)) local x = (5-i)*r
		P(g, V(r+0.02,h,2.4), F*CF(x,h/2,-(w-2)/2+1.2), S.tuong, LM) P(g, V(r*0.8,1.6,2.1), F*CF(x+R(-0.3,0.3),h+0.4,-(w-2)/2+1.2)*G(R(-8,8),R(-14,14),R(-12,12)), S.nga, LM)
		if h > 5 and f == 2 then for k = 1, math.floor(h/3.1) do P(g, V(r,0.12,0.1), F*CF(x,k*3.1,-(w-2)/2), DO(S.tuong,0.66), LM, NHE) end end end end
	for _, q in {{-1,-1,46},{-1,1,24}} do P(g, V(3.6,q[3],3.6), CF(cx+q[1]*(w/2-1.4),91+q[3]/2,cz+q[2]*(w/2-1.4)), S.nga, LM) end
	for i = 0, 5 do THANH(g, V(cx-15+i*5,92,cz-15), V(cx-15+i*2.6,117-i*4.4,cz-8+i), 1.1, S.go2, WD) end
	THANH(g, V(cx-16,112,cz-12), V(cx+9,92,cz+12), 1.3, S.go2, WD) THANH(g, V(cx-16,104,cz+3), V(cx+15,91,cz-8), 1.2, S.go2, WD)
	HOC(g, NAM(cx,24,cz+w/2-0.1), 4.2, 14)
	VAICO(g, NAM(cx+9,53,cz+w/2+1.4), 7, 22, 7, 6, S.vai)
	-- gạch đổ ngay dưới góc sụp
	for i = 1, 5 do local a = i*1.3 P(g, V(R(5,8),R(4,6),R(4,7)), CF(cx+27+cos(a)*7,R(1,2.4),cz+30+sin(a)*6)*G(R(-24,24),R(0,360),R(-24,24)), DO(S.tuong,R(0.86,1)), LM) end
	DATANG(g, cx+26, cz+30, 15, 60, 4) DATANG(g, cx+18, cz+28, 10, 26, 2) VC(V(24,5,20), CF(cx+28,2.5,cz+30))
	do local X = CF(cx+31,2.6,cz+42)*G(12,34,68) P(g, V(9,10,3), X, S.tuong, LM) for i = -1, 1 do P(g, V(2.2,3.4,2.4), X*CF(i*3.4,6.4,0), S.nga, LM) end P(g, V(9.8,0.8,4), X*CF(0,-4.6,0), S.sang, LM) end
end
---------------------------------------------------------------- khối cửa giữa
local W0, H0, CV = 13, 20, 22 -- nửa rộng, vươn, chân vòm
local r0 = (W0*W0+H0*H0)/(2*W0) local cc = r0-W0
local function HH(d) return math.sqrt((r0+d)^2-cc^2) end
local function CHUONG(B, k) -- chuông nứt: vành dưới mẻ một miếng, vết nứt chạy lên vai
	local DG = C3(78,66,48) local pr = {{1.66,0},{1.5,0.28},{1.2,0.95},{1,1.8},{0.9,2.45},{0.66,2.92},{0.2,3.12}} local n = 20
	for j = 1, #pr-1 do for i = 0, n-1 do local a = 2*pi*(i+0.5)/n
		local bo = (j == 1 and (i == 4 or i == 5)) or (j == 2 and i == 5)
		if not bo then local r1, r2 = pr[j][1]*k, pr[j+1][1]*k local p1, p2 = V(cos(a)*r1,pr[j][2]*k,sin(a)*r1), V(cos(a)*r2,pr[j+1][2]*k,sin(a)*r2) local up = (p2-p1).Unit local x = V(-sin(a),0,cos(a))
			P0(g, V(2*math.max(r1,r2)*math.tan(pi/n)+0.12,(p2-p1).Magnitude+0.18,0.42), B*CFrame.fromMatrix((p1+p2)/2,x,up,x:Cross(up)), HA.TON(DG,i%2==0 and 1 or 0.94), ME) end end end
	for _, q in {{1.7,0.14,0.2},{1.3,0.86,0.12},{1.04,1.75,0.12},{0.95,2.3,0.14}} do for i = 0, n-1 do if not (q[2] < 1 and (i == 4 or i == 5)) then local a = 2*pi*(i+0.5)/n
		P0(g, V(2*q[1]*k*math.tan(pi/n)+0.1,q[3]*k,0.5), B*G(0,-math.deg(a)-90,0)*CF(0,q[2]*k,-q[1]*k)*G(0,0,0), HA.TON(DG,1.3), ME, NHE) end end end
	-- vết nứt
	local q = {{5.5,0.75,1.32},{5.1,1.05,1.2},{5.7,1.35,1.12},{5.2,1.7,1.05},{5.6,2.05,0.98},{5.3,2.4,0.93}} local tr for i, e in q do local a = 2*pi*e[1]/n local p = (B*CF(cos(a)*(e[3]*k+0.18),e[2]*k,sin(a)*(e[3]*k+0.18))).Position if tr then THANH(g, tr, p, {0.75-i*0.09,0.4}, S.toi, M.Slate, NHE) end tr = p end
end
local function CUA()
	-- lõi: hai trụ bên, khối trên vòm
	for s = -1, 1, 2 do LOI(V(11.4,46,38), CF(s*19,23,569), S.tuong) VC(V(5,24,14), CF(s*20.6,12,596)) end
	LOI(V(49,12.8,46), CF(0,51,573), S.tuong)
	CUNG(g, CF(0,CV,570), W0+0.25, H0+0.2, 1.3, 38, 9, S.bong, LM)
	for i = 0, 3 do local z = 554+i*10 CUNG(g, CF(0,CV,z), W0-0.55, H0-0.6, 1.1, 1.5, 8, S.nga, LM) for s = -1, 1, 2 do COT(g, CF(s*(W0-0.05),1.4,z), 1.2, CV-2.4, S.sang, MB) P(g, V(1.9,1.4,2), CF(s*(W0+0.1),0.7,z), S.chan, LM) P(g, V(1.8,1,1.9), CF(s*(W0+0.05),CV-0.5,z), S.sang, LM) end end
	for s = -1, 1, 2 do P(g, V(0.8,3,38), CF(s*(W0+0.3),1.5,570), S.chan, LM) P(g, V(0.7,0.8,38), CF(s*(W0+0.2),CV-0.4,570), S.nga, LM) VACH(g, CF(s*(W0+0.3),3,570)*G(0,s*90,0), 38, 18, 0.1, 3.1) end
	-- hai lớp tường mặt nam
	local function lo(d, z, D, H, n, mau) local f = ARC(W0+d, HH(d)) TLO(g, NAM(0,0,z), 49, H, D, {w=W0+d,tren=function(u) return CV+f(u) end}, n, mau, LM) end
	lo(0.3, 589.5, 3, 50, 16, S.tuong) lo(7.4, 599.4, 3, 57, 18, S.tuong)
	local d0 = 9.2 VACH(g, NAM(0,0,599.4), 49, 57, 3, 3.1, 0, function(y) if y < CV then return W0+d0 elseif y < CV+HH(d0) then return math.sqrt(math.max(0,(r0+d0)^2-(y-CV)^2))-cc end end)
	-- năm lớp vòm lùi, cột nhỏ từng lớp
	for i = 0, 5 do local d, z = i*1.5, 591.6+i*1.75 local m = i%2==0 and S.sang or S.nga local F = NAM(0,CV,z)
		CUNG(g, i == 0 and F*CF(0,0,2.1) or F, W0+d, HH(d), 1.55, i == 0 and 6 or i == 5 and 2.4 or 1.9, 10, m, LM)
		for s = -1, 1, 2 do P(g, V(1.7,CV-4,1.8), CF(s*(W0+d+0.85),CV/2+2,z), S.tuong, LM) COT(g, CF(s*(W0+d+0.2),4.6,z+0.95), 0.95, CV-6, S.sang, MB)
			P(g, V(1.6,1.2,1.9), CF(s*(W0+d+0.45),CV-0.6,z+0.7), S.sang, LM) P(g, V(1.25,0.5,1.25), CF(s*(W0+d+0.2),CV-1.5,z+0.95), S.vang2, ME) P(g, V(1.6,4.4,1.8), CF(s*(W0+d+0.65),2.2,z+0.6), S.chan, LM) end
		if i%2==1 then local _, r, cx = ARC(W0+d, HH(d)) local th = math.acos(-cx/r) for k = 1, 11 do local a = (k-0.5)/11*th for s = -1, 1, 2 do P(g, V(0.7,0.7,0.7), CF(s*(cx+(r+0.75)*cos(a)),CV+(r+0.75)*sin(a),z+1.05)*G(45,0,45), S.nga, LM, NHE) end end end end
	-- lưới sắt kéo dở, chân mũi nhọn ở cao 25
	local f = ARC(W0, H0) for i = -5, 5 do local x = i*2.35 local y = CV+f(x)+0.6 local d = ({[-3]=27.4,[2]=26.2,[4]=28})[i] or 25.6
		P(g, V(0.75,y-d,0.75), CF(x,(y+d)/2,586.2), S.thep2, ME) HA.NON(g, CF(x,d,586.2)*G(180,0,0), 0.95, 0.95, 0, 0, 1.5, MAU(S.thep,ME), ME) end
	for i = 0, 4 do local y = 27.6+i*3 local x = 0 while x < W0 and CV+f(x) > y do x += 0.2 end P(g, V(x*2,0.6,0.9), CF(0,y,586.2), S.thep2, ME) end
	for s = -1, 1, 2 do local p = V(s*9,38,585) for i = 0, 7 do local q = V(s*9+sin(i)*0.2,37-i*1.3,585-i*0.05) THANH(g, p, q, i%2==0 and {0.55,0.2} or {0.2,0.55}, S.thep2, ME, NHE) p = q end end
	-- mặt chìa phòng thủ ngay trên vòm
	CHIA(g, NAM(0,52.4,600.6), 47, 4.4, 10, function(x) return math.abs(x) < 15 end)
	-- vách chuông: cửa trống nhìn thấu trời, chuông treo giữa
	local bz, by, bw, bs, bh = 595, 57.6, 12.4, 28, 17.5
	local fb = ARC(bw+0.4, bh+0.4) TLO(g, NAM(0,by,bz), 51, 55, 8, {w=bw,tren=function(u) return bs+fb(u) end,duoi=function() return 8 end}, 16, S.tuong, LM)
	VACH(g, NAM(0,by,bz), 47, 54, 8, 3.1, 0, function(y) if y < 7.5 then return nil elseif y < bs then return bw+3 end local t = (y-bs)/(bh+3.4) if t < 1 then return (bw+3)*math.sqrt(1-t^1.7) end end)
	for i = 0, 1 do CUNG(g, NAM(0,by+bs,bz+3.4+i*1.3), bw-0.5+i*1.5, bh-0.5+i*1.9, 1.5, i == 0 and 13 or 2, 9, i == 0 and S.nga or S.sang, LM)
		for s = -1, 1, 2 do P(g, V(1.5,bs-8,2), CF(s*(bw+0.25+i*1.5),by+bs/2+4,bz+3.4+i*1.3), S.nga, LM) end end
	for s = -1, 1, 2 do COT(g, CF(s*(bw-0.2),by+9,bz+5.4), 1, bs-10, S.sang, MB) P(g, V(4,1.1,3.4), CF(s*(bw+0.8),by+bs,bz+4.2), S.sang, LM) HOC(g, NAM(s*19.6,by+13,bz+4.05), 3.6, 13) end
	P(g, V(30,1,11), CF(0,by+8.1,bz+0.8), S.sang, LM)
	P(g, V(52,1,10.4), CF(0,by+55,bz), S.sang, LM) P(g, V(51,0.9,9.2), CF(0,by+54.1,bz), S.bong, LM)
	for i = 0, 5 do for s = -1, 1, 2 do if not (s == 1 and i == 4) then local h = ({12.5,9.5,9,5.4,5,3})[i+1] - (s == 1 and i > 2 and 1.6 or 0) local x = s*(i*4.1+2.05) P(g, V(4.12,h,3), CF(x,by+55.4+h/2,bz+2.6), S.tuong, LM)
		if i%2==0 then P(g, V(3.4,3,3), CF(x,by+56.9+h,bz+2.6), S.nga, LM) P(g, V(4,0.7,3.8), CF(x,by+58.7+h,bz+2.6), S.sang, LM) else P(g, V(4.2,0.6,3.6), CF(x,by+55.6+h,bz+2.6), S.sang, LM) end end end end
	NHON(g, CF(0,by+68,bz+2.6), 2.4, 15, true, true)
	-- xà gỗ, đai sắt, chuông
	P(g, V(26,2.4,2.6), CF(0,by+33.6,bz), S.go, WD) P(g, V(25.6,1.6,1.8), CF(0,by+36,bz), S.go2, WD) for _, x in {-8,-2.6,2.6,8} do P(g, V(0.9,4.8,3.1), CF(x,by+34.4,bz), S.thep2, ME) end
	for s = -1, 1, 2 do THANH(g, V(s*2.2,by+32.6,bz), V(s*0.8,by+28.4,bz), 0.9, S.thep2, ME) THANH(g, V(s*12,by+27,bz), V(s*6,by+32.6,bz), 1.3, S.go2, WD) end
	CHUONG(CF(0,by+12.2,bz)*G(0,0,-4), 5.2)
	-- mặt bắc nhìn vào phố
	lo(0.3, 551.4, 3, 57, 14, S.tuong) VACH(g, CF(0,0,551.4), 49, 57, 3, 3.1, 0, function(y) if y < CV then return W0+3 elseif y < CV+HH(3) then return math.sqrt(math.max(0,(r0+3)^2-(y-CV)^2))-cc end end)
	for i = 0, 1 do local z = 549.8-i*1.1 CUNG(g, CF(0,CV,z), W0+i*1.5, HH(i*1.5), 1.55, 1.6, 9, i == 0 and S.nga or S.sang, LM) for s = -1, 1, 2 do P(g, V(1.6,CV,1.5), CF(s*(W0+i*1.5+0.8),CV/2,z), i == 0 and S.nga or S.tuong, LM) P(g, V(2,1,2), CF(s*(W0+i*1.5+0.7),CV,z-0.1), S.sang, LM) end end
	for s = -1, 1, 2 do TRU(g, CF(s*21.4,0,550), 4.4, {{0,18,5},{18,40,3.4},{40,50,2}}) end
	CHIA(g, CF(0,52.4,550), 47, 3, 8, nil, true) P(g, V(49,0.6,40), CF(0,57.6,571), S.bong, LM)
	for s = -1, 1, 2 do HA.LONG(nb, CF(s*24.6,17,605.4), 1.7, {24,0.9}) P(g, V(0.5,0.5,5), CF(s*24.6,22.6,603.4), S.thep2, ME) end
	HA.LONG(nb, CF(0,29,569), 1.9, {34,1.1}) P(g, V(0.2,8.5,0.2), CF(0,38.6,569), S.thep2, ME)
end
---------------------------------------------------------------- tường thành
local LT = 31.5
local function TUONGMAU(m, B) -- một đoạn 31,5; -Z ra ngoài thành
	for s = -1, 1, 2 do OLOM(m, B*CF(s*LT/4,0,-8.75), LT/2, 41, 2.5, {w=3.9,x=0.4*s,be=14,chan=26.5,vuon=7.5,k=0.9,n=4,v=3,vach=5.1}) KHE(m, B*CF(s*(LT/4+0.4),21.5,-7.5), 6.5, true) end
	P(m, V(LT,10,3.8), B*CF(0,8,-11.9), S.chan, LM, WG) P(m, V(LT,3,4.6), B*CF(0,1.5,-11.7), S.chan, LM) P(m, V(LT,0.6,5), B*CF(0,3.1,-11.8), S.nga, LM)
	TRU(m, B*CF(0,0,-10), 4.6, {{0,16,6.4},{16,31,4},{31,39,2.2}})
	P(m, V(LT,0.8,4.4), B*CF(0,41.4,-9.2), S.sang, LM) P(m, V(LT,0.7,3.4), B*CF(0,40.7,-9), S.bong, LM) P(m, V(LT,10,2.5), B*CF(0,46.4,-8.75), S.tuong, LM)
	local n = 6 local b = LT/n for i = 0, n-1 do local x = -LT/2+(i+0.5)*b P(m, V(1.4,2,1.6), B*CF(x,45.4,-10.7), S.nga, LM) P(m, V(1.4,2,3), B*CF(x,47.4,-11.4), S.sang, LM) end
	P(m, V(LT,0.8,4.4), B*CF(0,48.8,-11.2), S.sang, LM) P(m, V(LT,4,1.7), B*CF(0,51.2,-12), S.tuong, LM)
	for i = 0, 4 do local x = -LT/2+(i+0.5)*LT/5 if i ~= 3 then P(m, V(3.6,4,1.7), B*CF(x,55.2,-12), S.nga, LM) P(m, V(4.1,0.6,2.5), B*CF(x,57.4,-12), S.sang, LM) P(m, V(0.5,2.2,0.2), B*CF(x,55,-12.8), S.toi, M.Slate) else P(m, V(2.4,1.4,1.7), B*CF(x-0.6,53.9,-12)*G(0,0,8), S.nga, LM) end end
	-- mặt trong: vòm mù lớn
	CUASO(m, B*CF(0,0,8.75)*G(0,180,0), LT, 49, 2.5, {w=10.4,be=0,chan=19,vuon=15,k=1.3,n=6,v=5}) P(m, V(LT,1,23), B*CF(0,50.4,-0.8), S.bong, LM) P(m, V(LT,2.6,1.1), B*CF(0,52.2,9.8), S.tuong, LM) P(m, V(LT,0.8,3.2), B*CF(0,49.8,9.4), S.sang, LM)
end
local function DOANTUONG(a, b, vo) -- a, b: hai đầu theo mặt bằng; vo: các đoạn để hở
	local l = (b-a).Magnitude local n = math.floor(l/LT+0.6) local u = (b-a).Unit local ra = V(-u.Z,0,u.X) if ra:Dot(a+b) < 0 then ra = -ra end
	for i = 1, n do local p = a+u*(l*(i-0.5)/n) local B = CFrame.lookAt(p, p+ra)
		if not (vo and vo[i]) then for _, q in NB(nb, "tuong", B*G(0,0,0), TUONGMAU, {va=false,k=4}) do if q.Material ~= LM then q.CastShadow = false end end LOI(V(LT,50.85,15.1), B*CF(0,25.425,0)) VC(V(LT,12,6), B*CF(0,6,-11)) VC(V(LT,8,2.4), B*CF(0,54,-12))
		else vo[i](B) end end
end
local function TUONGVO(B, huong) -- đoạn vỡ thủng, còn chân tường cao hơn tầm nhảy; huong = 1: cao dần sang phải
	local h = {47,44,37,33,24,21,15,13.5} local tuong0, nga0, bong0 = S.tuong, S.nga, S.bong S.tuong, S.nga, S.bong = DO(tuong0,1.3), DO(nga0,1.25), DO(bong0,1.5) -- lòng vỡ sáng hơn để mặt khuất nắng vẫn thấy hình
	for i = 1, 8 do local x = (i-4.5)*LT/8*-huong local H = h[i]
		P(g, V(LT/8+0.05,H,2.5), B*CF(x,H/2,-8.75), S.tuong, LM) P(g, V(LT/8+0.05,H-R(2,4),2.5), B*CF(x,H/2-2,8.75), S.tuong, LM) local Hl = H-R(0.6,2.6) LOI(V(LT/8,Hl,15.1), B*CF(x,Hl/2,0), S.bong)
		for k = -1, 1 do P(g, V(LT/8*R(0.6,0.85),R(1.4,2.6),R(3.4,4.8)), B*CF(x+R(0,0.4)*huong,(k == 0 and Hl or k == 1 and H-3 or H)+R(0,0.5),k*6.4)*G(R(-10,10),R(-14,14),R(-10,10)), S.nga, LM) end end
	P(g, V(LT,10,3.8), B*CF(0,8,-11.9), S.chan, LM, WG) P(g, V(LT,3,4.6), B*CF(0,1.5,-11.7), S.chan, LM) VACH(g, B*CF(0,0,-8.75), LT, 13, 2.5, 4.1)
	TRU(g, B*CF(huong*11.6,0,-10), 4.6, {{0,16,6.4},{16,31,4}})
	for z = -1, 1, 2 do local p = (B*CF(-huong*7,0,z*16)).Position DATANG(g, p.X, p.Z, 11, 34, 3.6) for i = 1, 3 do P(g, V(R(4,7),R(3,5),R(3,6)), CF(p.X+R(-9,9),R(0.6,1.8),p.Z+R(-5,5))*G(R(-24,24),R(0,360),R(-24,24)), DO(S.tuong,R(0.86,1)), LM) end end
	VC(V(LT-6,5,14), B*CF(-huong*3,2.5,-17)) VC(V(LT-6,5,12), B*CF(-huong*3,2.5,16)) S.tuong, S.nga, S.bong = tuong0, nga0, bong0
	if huong == 1 then DEN(P0(g, V(0.2,0.2,0.2), B*CF(-16,9,26), S.toi, M.Slate, {trong=1,bong=false,va=false}), C3(206,196,184), 44, 0.9) end
end
local function THAPTRON(m, B) -- tháp canh tám cạnh, ngang 38
	local w = 38 for i = 0, 7 do local F = B*G(0,45*i,0) local lung = i == 0 or i == 4 if true then
			OLOM(m, F*CF(0,0,-w/2+1.2), w*tan8, 62, 2.4, {w=3.6,be=18,chan=40,vuon=8,k=1,n=4,v=3,vach=i%2==0 and 5.2 or nil}) KHE(m, F*CF(0,30,-w/2+2.4), 9, true) end
		P(m, V(w*tan8+2,13,4.4), F*CF(0,8.5,-w/2-2.1), S.chan, LM, WG) P(m, V(w*tan8+4,2.6,5), F*CF(0,1.3,-w/2-2), S.chan, LM)
		local E = B*G(0,45*i+22.5,0) local rr = w/2/cos(pi/8) P(m, V(2.8,62,2.8), E*CF(0,31,-rr+0.5), S.nga, LM) P(m, V(3.8,16,4.6), E*CF(0,8,-rr-1), S.nga, LM) P(m, V(3.8,5,2.6), E*CF(0,18.5,-rr-1.9), S.sang, LM, WG)
		CHIA(m, F*CF(0,60.6,-w/2+0.2), w*tan8+1.4, 3.6, 3, nil, true) end
	for _, q in {{52,0.9,1.2},{61.6,0.8,1.4}} do BATGIAC(m, B*CF(0,q[1],0), w+q[3], q[2], S.sang) end BATGIAC(m, B*CF(0,65.4,0), w+5, 0.8, S.bong)
end
for _, q in {{13,585,40,0.45,214,176},{15,526,46,0.55,220,190}} do DEN(P0(g, V(0.2,0.2,0.2), CF(0,q[1],q[2]), S.toi, M.Slate, {trong=1,bong=false,va=false}), C3(255,q[5],q[6]), q[3], q[4]) end -- chỗ kín khi chơi tối hơn lúc dựng nhiều, cần đèn mờ
THAPTAY() task.wait() THAPDONG() task.wait() CUA() task.wait()
DOANTUONG(V(-64,0,572), V(-126,0,572)) DOANTUONG(V(64,0,572), V(126,0,572))
DOANTUONG(V(-126,0,572), V(-386,0,460), {[6]=function() end}) DOANTUONG(V(126,0,572), V(414,0,450), {[5]=function(B) TUONGVO(B,1) end, [6]=function(B) TUONGVO(B,-1) end})
for i, q in {{-126,572,11.6},{126,572,-11.6},{-386,460,41},{414,450,-42}} do local B = CF(q[1],0,q[2])*G(0,q[3],0)
	NB(nb, "thaptron", B, THAPTRON, {va=false,k=4}) for k = 0, 3 do local e = LOI(V(33.4*tan8,65,33.4), B*CF(0,32.5,0)*G(0,45*k,0)) e.Size -= V(0,k*0.05,0) VC(V(46*tan8,14,46), B*CF(0,7,0)*G(0,45*k,0)) end
	if i == 1 or i == 4 then NB(nb, "maitron", B*CF(0,65.8,0), function(m, X) BATGIAC(m, X, 27, 11, S.tuong) for k = 0, 7 do local F = X*G(0,45*k,0) P(m, V(3,5,0.4), F*CF(0,5.6,-13.5), S.toi, M.Slate) CUNG(m, F*CF(0,7.6,-13.6), 1.7, 2.2, 0.6, 0.9, 2, S.nga, LM) end BATGIAC(m, X*CF(0,11,0), 30, 0.9, S.sang) MAINHON(m, X*CF(0,11.8,0), 16.6, 31, 8) end, {va=false,k=4}) end end
-- dây leo khô bám chân tường
for i, q in {{-90,0,585.6,0},{27.2,3.6,611,0}} do NB(nb, "leo", CF(q[1],q[2],q[3])*G(0,180+q[4],0), function(m, B) LEO(m, B, 5, 13, 2) end, {va=false}) end
-- khối trang trí không chặn người; bản nhân bản trong NhanBan cũng vậy
-- khối ghép có hộp va chạm thô phủ cả lòng cửa, nên tắt luôn dò tia; tia, máy quay và người chỉ gặp Loi, VaCham
local function KHONGCHAN() for _, p in g:GetDescendants() do if p:IsA("BasePart") and p.Parent ~= loi and p.Parent ~= chan then p.CanCollide = false p.CanTouch = false p.CanQuery = false end end end
KHONGCHAN()
local t = 0 for _, p in g:GetDescendants() do if p:IsA("BasePart") then t += 1 end end print("khối trước gộp", t)
XONG(g, 110) KHONGCHAN()
