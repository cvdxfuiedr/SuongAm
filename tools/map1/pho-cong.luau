-- Phố ngay trong cổng và bãi trước cổng. Lòng đường và giữa bãi luôn trống để đánh nhau, đồ dồn hết ra rìa.
local g = MOI("PhoCong")
local function THUMUC(ten) local f = Instance.new("Folder") f.Name = ten f.Parent = g return f end
local loi, chan, nb = THUMUC("Loi"), THUMUC("VaCham"), THUMUC("NhanBan")
local function NB(cha, ten, cf, dung, tc) local t = HA.GOP(cha, ten, cf, dung, tc) for _, p in t do p.Name = ten end return t end -- đặt tên theo khuôn cho dễ đo, dễ tìm
local function VC(s, cf) return P0(chan, s, cf, C3(90,90,90), M.Slate, {trong=1,bong=false}) end
local WG, NHE = {lop="WedgePart"}, {bong=false,va=false}
local VUA2, VUA1 = C3(128,119,102), C3(108,101,88)
-- trụ ốp giật cấp như mẫu C nhưng mạch đá thưa hơn cho nhẹ
local function TRU(cha, cf, w, ds) for i, d in ds do P(cha, V(w,d[2]-d[1],d[3]), cf*CF(0,(d[1]+d[2])/2,-d[3]/2), S.nga, LM)
	for k = 1, math.floor((d[2]-d[1]-1.4)/3.9) do P(cha, V(w+0.07,0.13,d[3]+0.035), cf*CF(0,d[1]+k*3.9,-(d[3]+0.035)/2), DO(S.nga,0.86), M.Slate, {bong=false,va=false}) end
	local s = d[3]-(ds[i+1] and ds[i+1][3] or 0) P(cha, V(w,s*1.5,s), cf*CF(0,d[2]+s*0.75,-d[3]+s/2), S.sang, LM, {lop="WedgePart"}) P(cha, V(w+0.35,0.35,d[3]+0.2), cf*CF(0,d[2]-0.1,-d[3]/2-0.05), S.sang, LM) end end
local function VACH(cha, cf, W, H, D, b, x0, lo)
	local m = DO(S.tuong,0.84)
	for i = 1, math.floor(H/b) do local y1, ym = i*b, (i-0.5)*b
		local function doan(a, c) if c-a > 1 then P(cha, V(c-a,0.12,0.1), cf*CF((a+c)/2,y1,-D/2), m, M.Slate, NHE) end end
		local function dung(a, c) local n = math.max(c-a > 2.2 and 1 or 0, math.floor((c-a)/(b*1.9)+0.4)) for k = 1, n do local x = a+(c-a)*(k-(i%2==0 and 0.25 or 0.7))/n if R(0,1) < 0.8 then P(cha, V(0.12,b,0.1), cf*CF(x,ym,-D/2), m, M.Slate, NHE) end end end
		local w = lo and lo(y1) if w then doan(-W/2,x0-w) doan(x0+w,W/2) elseif y1 < H-0.5 then doan(-W/2,W/2) end
		local w2 = lo and math.max(lo(ym) or 0, lo(y1) or 0, lo(y1-b) or 0) or 0 if w2 > 0 then dung(-W/2,x0-w2) dung(x0+w2,W/2) else dung(-W/2,W/2) end end
end
local CUASO0 = CUASO
local function CUASO(cha, cf, W, H, D, q) CUASO0(cha, cf, W, H, D, q) if q.vach then VACH(cha, cf, W, H, D, 2.7, q.x or 0, function(y) if y < q.be-0.6 or y > q.chan+q.vuon+q.k*1.2 then return nil end if y < q.be+0.3 then return q.w+q.k*1.6 end local t = math.max(0,(y-q.chan)/(q.vuon+q.k*1.2)) return (q.w+q.k*1.05)*math.sqrt(math.max(0,1-t^1.7))+0.05 end) end end
---------------------------------------------------------------- khung chung của nhà: mặt trước nhìn -Z, gốc ở giữa chân nhà
local function MAI(m, B, y, w, h, dai, thung) -- mái dốc, đầu hồi quay ra phố: w = nửa rộng, thung[j] = hàng thủng bên phải
	local l = math.sqrt(w*w+h*h) local goc = math.deg(math.atan2(h,w)) local nz = 5 local d = dai/nz
	for s = -1, 1, 2 do local X = B*CF(0,y+h,0)*G(0,0,-s*goc)
		for j = 0, nz-1 do for i = 0, 2 do if not (thung and s == 1 and thung[j] and i < thung[j]) then P(m, V(l/3+0.5,0.4,d-0.1), X*CF(s*(l/3*(i+0.5)),0.14*(2-i)+0.3,-dai/2+(j+0.5)*d)*G(R(-0.5,0.5),0,-s*1), DO(({S.dong,S.dong2,S.dong})[(i+j)%3+1],R(0.92,1.06)), M.Concrete) end end end
		for j = 0, 7 do P(m, V(l-0.4,0.6,0.5), X*CF(s*l/2,-0.4,-dai/2+0.8+j*(dai-1.6)/7), S.go2, WD) end end
	THANH(m, (B*CF(0,y+h+0.5,-dai/2)).Position, (B*CF(0,y+h+0.5,dai/2)).Position, {1.1,0.8}, S.dong3, M.Concrete)
end
local function OKHOI(m, B, x, y, z, h) P(m, V(3.4,h,3.8), B*CF(x,y+h/2,z), S.tuong, LM) P(m, V(4.2,0.8,4.6), B*CF(x,y+h,z), S.sang, LM) P(m, V(3.8,0.8,4.2), B*CF(x,y+h-0.8,z), S.bong, LM) for s = -1, 1, 2 do P(m, V(1.1,2,1.1), B*CF(x,y+h+1.2,z+s), S.nga, LM) end end
---------------------------------------------------------------- kiểu 1: nhà đá đầu hồi giật cấp
local function NHADA(m, B, lung) -- lung: mặt lưng phẳng ít cửa, cho nhà trong phố
	local function k(sx,sy,sz,x,y,z,c,vl,r,o) return P(m, V(sx,sy,sz), B*CF(x,y,z)*(r or CF()), c, vl, o) end
	k(26,2.4,28,0,1.2,0,S.chan,LM) k(25.2,0.6,27.2,0,2.6,0,S.sang,LM) k(20,28,22,0,15,0,S.toi,M.Slate)
	local F = B*CF(0,2.6,-12)
	CUASO(m, F*CF(-6,0,0), 12, 14.6, 2, {vach=true,w=2.6,x=-0.4,be=0,chan=7.4,vuon=3.8,k=0.9,n=6}) CUASO(m, F*CF(6,0,0), 12, 14.6, 2, {vach=true,w=2.7,be=3.4,chan=8,vuon=3.8,k=0.8,ho=1,n=6,zho=-0.3})
	k(25.4,0.8,3,0,17.6,-12.2,S.sang,LM) k(25,0.7,2.4,0,16.9,-12.2,S.bong,LM)
	for i = -1, 1 do CUASO(m, B*CF(i*8,18,-12), 8, 12.4, 2, {w=1.7,be=2.6,chan=6.8,vuon=3,k=0.65,ho=2,n=5,zho=-0.3}) end
	for s = -1, 1, 2 do P(m, V(23,28,2), B*CF(s*11,16.6,0)*G(0,90,0), S.tuong, LM) TRU(m, B*CF(s*11,0,-13), 2, {{0,9,2.4},{9,17,1.4},{17,28,0.8}}) for i = 0, 2 do TRU(m, B*CF(s*12,0,-6+i*8)*G(0,s*-90,0), 1.8, {{0,12,2.2},{12,24,1.2}}) end end
	if lung then k(24,28,2,0,16.6,12,S.tuong,LM) for i = -1, 1 do for t = 0, 1 do local y = 9.6+t*13.4 k(2.6,5.6,0.3,i*7,y,13.05,S.toi,M.Slate) k(3.8,0.6,1,i*7,y-3.1,13.2,S.sang,LM) k(3.4,0.7,0.8,i*7,y+3.1,13.2,S.sang,LM) end end
	else for s = -1, 1, 2 do CUASO(m, B*CF(s*6,2.6,12)*G(0,180,0), 12, 28, 2, {w=1.9,be=s == 1 and 4 or 16.6,chan=s == 1 and 9 or 21.4,vuon=3,k=0.7,ho=2,n=5}) end end k(25.4,0.8,2.6,0,17.6,12.2,S.sang,LM) k(25,0.7,2.2,0,16.9,12.1,S.bong,LM) for s = -1, 1, 2 do k(2,28,1.2,s*11.4,16.6,13.2,S.nga,LM) end k(25.6,0.8,3,0,30.8,-12.2,S.sang,LM)
	TAMG(m, B*CF(0,31,-11.8), 11.4, 15.6, 1.4, S.tuong, LM) TAMG(m, B*CF(0,31,12), 11.6, 16, 1.6, S.tuong, LM)
	for s = -1, 1, 2 do for i = 0, 6 do k(2.1,3,2.4,s*(11.8-i*1.74),31.8+i*2.35,-12.2,S.nga,LM) k(2.3,0.5,2.9,s*(11.8-i*1.74),33.5+i*2.35,-12.2,S.sang,LM) end end NHON(m, B*CF(0,45.6,-12.2), 1.8, 8, true, true)
	k(2.6,5,0.4,0,35,-12.6,S.toi,M.Slate) CUNG(m, B*CF(0,37.4,-12.8), 1.3, 2, 0.5, 1, 3, S.sang, LM) for s = -1, 1, 2 do k(0.5,5,1,s*1.55,35,-12.8,S.sang,LM) end k(4.4,0.5,1.5,0,32.4,-12.8,S.sang,LM)
	MAI(m, B, 30.4, 12.6, 16.4, 23, {[2]=1,[3]=2}) OKHOI(m, B, -6, 34, 5, 15)
	k(2.5,9.6,0.4,-7.8,7.4,-11.8,S.go,WP) k(2.5,9.2,0.4,-4.8,7.2,-13.2,S.go,WP,G(0,58,0)) for i = 0, 2 do k(2.5,0.35,0.6,-7.8,4.4+i*2.8,-11.9,S.thep2,ME) end
	k(8,1.8,2.6,-6.4,0.9,-14.6,S.nga,LM) k(9,0.9,4,-6.4,0.45,-15,S.chan,LM)
end
---------------------------------------------------------------- kiểu 2: chân đá, hai tầng khung gỗ nhô ra phố
local function NHAGO(m, B)
	local function k(sx,sy,sz,x,y,z,c,vl,r,o) return P(m, V(sx,sy,sz), B*CF(x,y,z)*(r or CF()), c, vl, o) end
	k(24,1.8,27,0,0.9,0,S.chan,LM) k(19,32,21,0,17,0,S.toi,M.Slate)
	CUASO(m, B*CF(-5.8,1.8,-11), 11.6, 12, 2, {vach=true,w=3.9,be=0,chan=5.4,vuon=4,k=0.9,n=7}) CUASO(m, B*CF(5.8,1.8,-11), 11.6, 12, 2, {vach=true,w=3.9,be=3.2,chan=5.4,vuon=4,k=0.9,n=7})
	for s = -1, 1, 2 do k(2,12,21,s*10.6,7.8,0,S.tuong,LM) k(2.2,12.6,2.6,s*10.8,7.4,-11.6,S.nga,LM) end k(23.2,12,2,0,7.8,11,S.tuong,LM)
	-- cửa hàng: phản gỗ, mái che sập một bên
	k(8.4,0.6,3.4,5.8,5.1,-13.4,S.go,WD) for s = -1, 1, 2 do k(0.6,4.6,0.6,5.8+s*3.6,2.5,-14.6,S.go2,WD) end for i = 0, 4 do k(1.9,0.25,5.4,2+i*1.95,12.6-i*0.35,-14.2,DO(S.go,0.8+i%2*0.25),WP,G(-24,0,-10)) end
	k(3.5,9,0.4,-7.6,6.4,-10.6,S.go,WP) k(3.5,9,0.4,-4,6.4,-10.7,S.go2,WP)
	for t = 0, 1 do local y, z, w = 14.4+t*10.4, -12.4-t*1.7, 24+t*1.2 local s0 = 9.6
		k(w,0.9,1.2,0,y,z-0.1,S.go,WD) for i = -5, 5 do k(0.8,0.8,3.2,i*w/11,y-0.7,z+0.9,S.go2,WD) end
		k(w-0.6,s0,1,0,y+0.3+s0/2,z+0.6,t == 0 and VUA2 or VUA1,FB) k(w,0.8,1.1,0,y+s0+0.2,z+0.1,S.go,WD) k(w-0.4,0.5,0.9,0,y+3.4,z+0.12,S.go,WD)
		for i = 0, 6 do k(0.75,s0,1,-w/2+0.5+i*(w-1)/6,y+0.4+s0/2,z+0.08,S.go,WD) end
		for _, s in {-1,1} do THANH(m, (B*CF(s*(w/2-0.8),y+0.8,z+0.02)).Position, (B*CF(s*(w/2-4),y+s0,z+0.02)).Position, {0.7,0.7}, S.go, WD) end
		for _, x in {-w/6-0.02,w/6+0.02} do k(w/6*1.3-0.9,4.6,0.5,x,y+6.2,z+0.05,S.toi,M.Slate) k(0.3,4.6,0.5,x,y+6.2,z-0.1,S.go2,WD) k(w/6*1.3,0.3,0.5,x,y+6.4,z-0.1,S.go2,WD) k(w/6*1.4,0.5,1.4,x,y+3.7,z-0.3,S.go,WD) end
		k(1.7,4.6,0.25,-w/6-3.4,y+6.2,z-0.8,S.go2,WP,G(0,t == 0 and 35 or 12,0)) if t == 0 then k(1.7,4.6,0.25,w/6+3.6,y+5.6,z-0.6,S.go2,WP,G(0,-18,14)) end
		for _, s in {-1,1} do k(0.9,s0,22.6+t*1.6,s*(w/2-0.7),y+0.3+s0/2,-0.6-t*0.7,VUA1,FB) for i = 0, 4 do k(1,s0,0.7,s*(w/2-0.6),y+0.3+s0/2,-9+i*4.8,S.go,WD) end k(1.1,0.7,22.8,s*(w/2-0.6),y+0.2,-0.6,S.go,WD) end end
	local y = 35.2 TAMG(m, B*CF(0,y,-13.3), 12.4, 17, 1, VUA2, FB) TAMG(m, B*CF(0,y,10.6), 12.4, 17, 1, VUA1, FB)
	k(0.8,16,0.8,0,y+8,-13.9,S.go,WD) k(16,0.7,0.8,0,y+5.6,-13.9,S.go,WD) k(8,0.6,0.8,0,y+11,-13.9,S.go,WD) k(3.4,3.6,0.4,0,y+3,-13.95,S.toi,M.Slate) k(0.5,3.6,0.6,-1.9,y+3,-14.1,S.go2,WD) k(0.5,3.6,0.6,1.9,y+3,-14.1,S.go2,WD)
	for s = -1, 1, 2 do THANH(m, (B*CF(s*13.4,y-1.4,-15.1)).Position, (B*CF(0,y+17.7,-15.1)).Position, {0.7,1.5}, S.go2, WD) for i = -1, 1, 2 do THANH(m, (B*CF(s*(3+i*2.2),y+0.4,-13.8)).Position, (B*CF(s*(3+i*1),y+5.4,-13.8)).Position, 0.6, S.go, WD) end end
	MAI(m, B, y-0.8, 13.2, 18, 29, {[1]=1}) OKHOI(m, B, 5.4, 38, 4, 14)
	for t = 0, 1 do local y1, w = 14.4+t*10.4, 24+t*1.2 k(w-0.6,9.6,1,0,y1+5.1,10.4,VUA1,FB) k(w,0.8,1.1,0,y1+0.1,10.7,S.go,WD) k(w,0.8,1.1,0,y1+9.8,10.6,S.go,WD) for i = 0, 4 do k(0.75,9.6,1.1,-w/2+0.5+i*(w-1)/4,y1+5.1,10.6,S.go,WD) end k(3,4,0.5,t == 0 and -3 or 3,y1+5.6,10.8,S.toi,M.Slate) k(3.6,0.5,1.4,t == 0 and -3 or 3,y1+3.4,11,S.go,WD) THANH(m, (B*CF(w/4+0.8,y1+0.4,10.72)).Position, (B*CF(w/2-0.8,y1+9.6,10.72)).Position, {0.7,0.7}, S.go, WD) end
	-- biển sắt hình chuông
	k(0.4,0.4,6,-10.8,17,-15.4,S.thep2,ME) k(0.5,1.2,0.4,-10.8,17,-18.4,S.thep2,ME) THANH(m, (B*CF(-10.8,13.6,-12.6)).Position, (B*CF(-10.8,16.8,-14.9)).Position, 0.35, S.thep2, ME) for _, q in {{-13.6,16.1,0.62},{-18.2,16.3,0.45}} do for i = 0, 6 do local a, b = i*pi*2/8, (i+1)*pi*2/8 THANH(m, (B*CF(-10.8,q[2]+sin(a)*q[3],q[1]+cos(a)*q[3])).Position, (B*CF(-10.8,q[2]+sin(b)*q[3],q[1]+cos(b)*q[3])).Position, 0.2, S.thep2, ME) end end
	for _, z in {-15,-17.4} do k(0.16,0.9,0.16,-10.8,16.4,z,S.thep2,ME) end k(0.36,3.6,3.4,-10.8,14.2,-16.2,S.go2,WP) k(0.36,1.1,2.4,-10.8,12,-16.2,S.go2,WP) k(0.36,0.7,1.2,-10.8,11.3,-16.2,S.go2,WP) k(0.5,0.3,3.8,-10.8,16,-16.2,S.thep2,ME) for s = -1, 1, 2 do k(0.5,3.6,0.26,-10.8,14.2,-16.2+s*1.75,S.thep2,ME) end
	for _, q in {{0.5,0.4,15.3},{1,0.7,14.8},{1.3,0.8,14.1},{1.6,0.6,13.45},{2.2,0.35,13},{0.45,0.5,12.5}} do k(0.56,q[2],q[1],-10.8,q[3],-16.2,S.vang2,ME) end
end
---------------------------------------------------------------- kiểu 3: nhà cháy, còn vỏ đá, thấy trời qua cửa sổ
local function NHACHAY(m, B)
	local function k(sx,sy,sz,x,y,z,c,vl,r,o) return P(m, V(sx,sy,sz), B*CF(x,y,z)*(r or CF()), c, vl, o) end
	k(25,2,27,0,1,0,S.chan,LM) k(24.2,0.6,26.2,0,2.2,0,S.sang,LM)
	CUASO(m, B*CF(-6,2.4,-11), 12, 14, 2.2, {vach=true,w=3,be=0,chan=7,vuon=4.4,k=0.9,n=6}) CUASO(m, B*CF(6,2.4,-11), 12, 14, 2.2, {vach=true,w=2.6,be=3.6,chan=8,vuon=3.8,k=0.8,ho=1,n=6})
	k(25,0.8,3.2,0,16.8,-11.2,S.sang,LM) k(24.6,0.7,2.7,0,16.1,-11.2,S.bong,LM)
	CUASO(m, B*CF(-6,17.2,-11), 12, 13.6, 2, {vach=true,w=2.3,be=3,chan=7.6,vuon=3.6,k=0.75,ho=2,n=6}) CUASO(m, B*CF(6,17.2,-11), 12, 9, 2, {w=2.3,be=3,chan=5,vuon=2.6,k=0.75,ho=3,n=6})
	local h = {14,11.5,9,6.4,4,3.4,1.6,2.2,0.8} for i = 1, 9 do local x = -12+(i-0.5)*24/9 local y0 = x < 0 and 30.8 or 26.2 k(24/9+0.03,h[i],2,x,y0+h[i]/2,-11,S.tuong,LM) k(2.2,1.2,2.2,x+R(-0.3,0.3),y0+h[i]+0.3,-11,S.nga,LM,G(R(-8,8),R(-12,12),R(-10,10))) end
	for s = -1, 1, 2 do for i = 0, 6 do local H = s == -1 and 40-i*2.4+R(-1.5,1.5) or 24-i*2+R(-2,2) k(2,H,3.02,s*11,2+H/2,-8.4+i*3,S.tuong,LM) k(2.2,1.3,2.4,s*11,2.4+H,-8.4+i*3,S.nga,LM,G(R(-9,9),R(-12,12),R(-9,9))) end
		TRU(m, B*CF(s*11,0,-12.1), 2, {{0,9,2.4},{9,17,1.4}}) for i = 0, 2 do TRU(m, B*CF(s*12,0,-6+i*8)*G(0,s*-90,0), 1.8, {{0,9,2.2},{9,s == -1 and 28 or 14,1.2}}) end end
	for i = 0, 7 do local H = 30-math.abs(i-2)*3+R(-2,2) k(3.02,H,2,-10.6+i*3,2+H/2,11,S.tuong,LM) end
	for i = 0, 4 do THANH(m, (B*CF(-10.4,31-i*0.7,-7+i*4)).Position, (B*CF(2+R(-3,3),41-i*4.6,-7+i*4+R(-1,1))).Position, 0.9, DO(S.go2,0.6), WD) THANH(m, (B*CF(-10,16.6,-8+i*4)).Position, (B*CF(4-i*2.4,16.6-(i > 1 and i*2.4 or 0),-8+i*4)).Position, 0.9, DO(S.go2,0.6), WD) end
	THANH(m, (B*CF(-9,28,-9)).Position, (B*CF(8,3,5)).Position, 1.1, DO(S.go2,0.6), WD) OKHOI(m, B, -8, 2, 8.6, 46)
	for i = 1, 46 do local a, d, s = R(0,2*pi), R(0,8), R(0.8,3) P(m, V(s*R(0.8,1.6),s*R(0.5,0.9),s), B*CF(3+cos(a)*d,2.4+s*0.2+math.max(0,3-d*0.5)*0.6,1+sin(a)*d)*G(R(-22,22),R(0,360),R(-22,22)), DO(S.tuong,R(0.8,1)), LM) end
	k(8,1.8,2.6,-6,0.9,-14.2,S.nga,LM) k(9,0.9,4,-6,0.45,-14.6,S.chan,LM)
end
local KIEU = {{"nhada",NHADA,26,28,30},{"nhago",NHAGO,24,27,34},{"nhachay",NHACHAY,25,27,26}}
local function DATNHA(i, x, z, xoay) local q = KIEU[i] local B = CF(x,0,z)*G(0,xoay,0) for _, p in NB(nb, q[1], B, q[2], {va=false,k=3}) do if p.Material == WD or p.Material == ME or p.Material == M.Slate then p.CastShadow = false end end VC(V(q[3]-1,q[5],q[4]-1.4), B*CF(0,q[5]/2,0)) end
-- dãy tây quay ra đông (-90), dãy đông quay ra tây (90); mép nhà cách tim đường 17
DATNHA(2,-31.5,524,-90) DATNHA(1,-31.5,494,-90) DATNHA(3,-31.5,463,-90)
DATNHA(3,31.5,525,90) DATNHA(2,31.5,494.5,90) DATNHA(1,31.5,464,90)
DATNHA(1,-76,516,180) DATNHA(2,78,514,180)
task.wait()
---------------------------------------------------------------- lát đường: từ bãi qua cửa vào phố, không chặn chân
for i = 0, 27 do local z = 760-i*11.6 local x = z > 600 and 20*(z-588)/308 or 0 NB(nb, "lat"..i%3, CF(x,0,z)*G(0,i%2*180,0), function(m, B)
	local z1 = -5.7 while z1 < 5.4 do local d, x1 = R(2.6,4.2), -11.5+R(-1.8,1.4) while x1 < 10.6 do local l = R(2.8,5.4) if R(0,1) < (math.abs(x1+l/2) > 8 and 0.5 or 0.74) then P0(m, V(l-0.3,0.6,d-0.3), B*CF(x1+l/2,-0.06+R(0,0.05),z1+d/2)*G(R(-0.5,0.5),R(-2.5,2.5),R(-0.5,0.5)), HA.BI(C3(80,76,70),0.14), M.Slate) end x1 += l end z1 += d end end, {va=false,phan=0.015}) end
-- bó vỉa và rãnh hai bên phố
for s = -1, 1, 2 do local z = 542 while z > 446 do local l = R(3,5.5) if R(0,1) < 0.88 then P(g, V(1.3,0.9,l-0.15), CF(s*14.9,0.15+R(-0.08,0.08),z-l/2)*G(0,R(-2,2),R(-3,3)), S.chan, LM, {va=false}) end z -= l end end
---------------------------------------------------------------- đồ phố: thùng, hòm, xe gỗ, đèn, dây cờ, vòm nối ngang cuối phố
local function THUNG(m, B) local n = 8 for k = 0, 2 do local r1, r2 = ({1.4,1.7,1.7,1.4})[k+1], ({1.4,1.7,1.7,1.4})[k+2] for i = 0, n-1 do local q = B*G(0,i*360/n,0) local a, b = (q*CF(0,k*1.4,-r1)).Position, (q*CF(0,(k+1)*1.4,-r2)).Position P(m, V(1.4,1.46,0.25), CFrame.fromMatrix((a+b)/2,q.RightVector,(b-a).Unit), DO(S.go,R(0.85,1.1)), WD) end end
	for _, e in {{0.4,3.05},{1.4,3.55},{2.8,3.55},{3.8,3.05}} do COT(m, B*CF(0,e[1]-0.15,0), e[2], 0.3, S.thep2, ME) end COT(m, B*CF(0,3.9,0), 2.6, 0.15, S.go2, WD) end
local function HOM(m, B) P(m, V(3,3,3), B*CF(0,1.6,0), S.go2, WD) for f = 0, 3 do local F = B*G(0,90*f,0)*CF(0,1.6,-1.55) for s = -1, 1, 2 do P(m, V(3.4,0.55,0.35), F*CF(0,s*1.35,0), S.go, WD) P(m, V(0.5,2.4,0.35), F*CF(s*1.4,0,0), S.go, WD) end THANH(m, (F*CF(-1.2,-1.1,0)).Position, (F*CF(1.2,1.1,0)).Position, {0.45,0.25}, S.go, WD) end P(m, V(3.1,0.25,3.1), B*CF(0,3.2,0), S.go, WP) end
for i, q in {{-15.6,509,1},{-16.2,505.4,2},{-15.4,479,1},{16.2,510,2},{15.8,479.6,1},{16.4,476,1},{-37,546,2},{-37.4,541,1},{22,547,1},{47,545,2},{-50,545,1},{-54,543,2}} do local B = CF(q[1],0,q[2])*G(0,i*47,0) NB(nb, q[3] == 1 and "thung" or "hom", B, q[3] == 1 and THUNG or HOM, {va=false}) VC(V(3.2,4,3.2), B*CF(0,2,0)) end
local function BANH(m, B, r) local n = 12 VANH(m, B, r, 0.5, 0.45, n, S.go, WD) VANH(m, B, r+0.4, 0.16, 0.55, n, S.thep2, ME) for i = 0, 4 do P(m, V(r*2,0.35,0.3), B*G(0,0,i*36), S.go2, WD) end COT(m, B*CF(0,0,0.5)*G(-90,0,0), 1.1, 1, S.thep2, ME) end
local function XE(m, B) -- xe hai bánh gãy trục, chúi mũi
	local X = B*CF(0,2.7,0)*G(0,0,-13) for i = -2, 2 do P(m, V(10,0.3,1.15), X*CF(0,0,i*1.2), DO(S.go,R(0.8,1.1)), WP) end for s = -1, 1, 2 do for k = 0, 1 do P(m, V(10,0.9,0.3), X*CF(0,0.9+k*1.15,s*3), DO(S.go,R(0.8,1.1)), WP) end for i = -1, 1 do P(m, V(0.4,2.9,0.5), X*CF(i*4.2,1.1,s*3.2), S.go2, WD) end P(m, V(8,0.5,0.5), X*CF(8.4,-0.3,s*2.1)*G(0,s*4,-6), S.go2, WD) end
	P(m, V(0.6,0.6,8.2), X*CF(-1.4,-0.6,0), S.go2, WD) BANH(m, X*CF(-1.4,-0.6,-4.1), 2.5) BANH(m, B*CF(-4.4,0.6,6.8)*G(84,20,0), 2.5) P(m, V(0.3,2,5.8), X*CF(-5,1.1,0), S.go2, WP) end
for i, q in {{-58,704,28},{52,662,205},{41,722,120},{-28,543,6}} do local B = CF(q[1],0,q[2])*G(0,q[3],0) NB(nb, "xe", B, XE, {va=false}) VC(V(11,4.4,7), B*CF(0,2.2,0)) end
for _, q in {{-15.6,511,-90},{15.6,480,90},{-15.4,449,-90}} do local B = CF(q[1],0,q[2])*G(0,q[3],0) -- cột đèn sát tường nhà, tay đèn vươn ra phố
	P(g, V(1.6,1.4,1.6), B*CF(0,0.7,0), S.chan, LM) P(g, V(0.5,13,0.5), B*CF(0,7,0), S.thep2, ME) P(g, V(0.4,0.4,3.4), B*CF(0,13,-1.4), S.thep2, ME) THANH(g, (B*CF(0,10.6,0)).Position, (B*CF(0,12.9,-2)).Position, 0.3, S.thep2, ME) HA.LONG(nb, B*CF(0,8.6,-2.8), 1.35, {24,0.9}) VC(V(1.4,12,1.4), B*CF(0,6,0)) end
-- dây treo vải rách bắc ngang phố
for i, z in {508,478.5} do local n = 10 local function D(t) return V(-17+34*t,35-i*2-7*4*t*(1-t)*0.5,z+math.sin(i)*3*t) end for k = 0, n-1 do THANH(g, D(k/n), D((k+1)/n), 0.16, S.go2, WD, NHE) if (k+i)%3 ~= 0 then local p = D((k+0.5)/n) local h = R(2.4,4.4) for u = 0, 1 do P(g, V(0.95,h-u*0.8,0.1), CF(p.X-0.5+u*0.95,p.Y-(h-u*0.8)/2,p.Z)*G(0,u == 0 and 14 or -14,0), u == 0 and S.vai or S.vai2, FB, NHE) end end end end
---------------------------------------------------------------- hai tượng nữ hoàng canh lối vào (tượng của mẫu C)
local function TUONGLON(cha, B)
	local g = NHOM("Tuong", cha)
	local m, m2 = C3(136,122,98), C3(150,135,108)
	local function k(sx,sy,sz,x,y,z,c,vl,r,o) return P(g, V(sx,sy,sz), B*CF(x,y,z)*(r or CF()), c, vl, o) end
	k(10.4,1.2,10.4,0,0.6,0,S.chan,LM) k(9,1,9,0,1.7,0,S.nga,LM) k(7.2,4.2,7.2,0,4.3,0,S.tuong,LM) k(8.2,0.6,8.2,0,6.6,0,S.sang,LM) k(7.7,0.5,7.7,0,6.1,0,S.bong,LM)
	for f = 0, 3 do local F = B*G(0,90*f,0) P(g, V(5,3,0.3), F*CF(0,4.2,-3.6), S.bong, LM) CUNG(g, F*CF(-1.25,4.5,-3.75), 0.95, 1, 0.25, 0.3, 3, S.nga, LM) CUNG(g, F*CF(1.25,4.5,-3.75), 0.95, 1, 0.25, 0.3, 3, S.nga, LM)
		for _, x in {-2.4,0,2.4} do P(g, V(0.3,1.9,0.35), F*CF(x,3.6,-3.75), S.nga, LM) end end
	local C = B*CF(0,6.9,0)
	LOFT(g, {VONG(C,0,3.3,2.9,8,0,0.3,0.13), VONG(C,2.6,2.7,2.35,8,0,0.25,0.12), VONG(C,6.6,1.8,1.6,8,0,0.1,0.08), VONG(C,8.8,1.3,1.1,8,0,0,0.03)}, 0.2, m, LM)
	LOFT(g, {VONG(C,8.7,1.32,1.12,8), VONG(C,10.8,1.7,1.4,8,0,-0.08), VONG(C,12.4,1.75,1.05,8,0,-0.1), VONG(C,13.5,0.75,0.75,8,0,-0.3)}, 0.2, m, LM)
	-- áo choàng hai vạt đổ xuống từ vai
	for s = -1, 1, 2 do local pt = {} for i = 0, 5 do pt[i] = {} for j = 0, 3 do local a = (0.4+j*0.19)*pi local rr = (i==0 and 0.72 or 1)+i*0.11+(j%2==0 and 0.12 or -0.05)
		pt[i][j] = (C*CF(s*sin(a)*2.25*rr, 13-i*2.5-(i==0 and j==0 and 0 or 0)-(i==5 and (j%2)*0.7 or 0), 0.1-cos(a)*1.75*rr)).Position end end
		for i = 0, 4 do for j = 0, 2 do TRI(g, pt[i][j], pt[i][j+1], pt[i+1][j], 0.24, m2, LM) TRI(g, pt[i][j+1], pt[i+1][j+1], pt[i+1][j], 0.24, m2, LM) end end
		-- tay chắp trên chuôi kiếm
		LOFT(g, {VONG(C*CF(s*1.95,12.5,-0.2)*G(24,0,s*-7),0,0.75,0.8,6), VONG(C*CF(s*2.1,9.6,-1.4)*G(40,0,s*-10),0,0.62,0.7,6)}, 0.18, m, LM)
		local e1, e2 = CFrame.lookAt((C*CF(s*2.15,9.7,-1)).Position,(C*CF(s*0.3,9.9,-3)).Position), nil e2 = e1*CF(0,0,-2.5) local u1, u2 = {}, {} for i = 1, 8 do local a = pi*i/4 u1[i] = (e1*CF(cos(a)*0.85,sin(a)*1.15-0.35,0)).Position u2[i] = (e2*CF(cos(a)*0.5,sin(a)*0.6-0.05,0)).Position end LOFT(g, {u1,u2}, 0.16, m, LM) k(0.7,0.8,0.9,s*0.32,16.9,-3,m2,LM,G(0,s*20,0)) end
	-- đầu cúi trong khăn
	local D = C*CF(0,13.4,-0.4)*G(-22,0,0)
	local function kh(X, y, rx, rz, cz, mo, ha) local q = {} for i = 1, 10 do local a = 2*pi*(i-0.5)/10 local s = -sin(a) local r = 1+(i%2==0 and 0.035 or -0.035) local tr = s > 0.75 and (1-mo) or 1 q[i] = (X*CF(cos(a)*rx*r, y-(ha or 0)*math.max(0,s)^2, cz+sin(a)*rz*r*tr)).Position end return q end
	LOFT(g, {kh(C,11.3,2.5,1.75,0.05,0,1.9), kh(C,12.6,1.95,1.45,-0.1,0,0.6), kh(D,-0.35,1.12,1,0,0,0), kh(D,0.45,1.32,1.32,-0.1,0.5), kh(D,1.5,1.36,1.4,-0.1,0.5), kh(D,2.4,1.12,1.25,0,0.25), kh(D,3,0.6,0.7,0.1,0), kh(D,3.15,0.08,0.08,0.1,0)}, 0.2, m2, LM)
	LOFT(g, {VONG(D,-0.15,0.2,0.25,8,0,-0.75), VONG(D,0.25,0.5,0.45,8,0,-0.72), VONG(D,1.1,0.68,0.55,8,0,-0.66), VONG(D,2.05,0.6,0.5,8,0,-0.6)}, 0.12, m, LM)
	for s = -1, 1, 2 do TRI(g, (D*CF(0,1.45,-1.16)).Position, (D*CF(0,0.72,-1.42)).Position, (D*CF(s*0.2,0.68,-1.12)).Position, 0.05, m, LM) P(g, V(0.4,0.14,0.2), D*CF(s*0.31,1.2,-1.1)*G(0,s*-16,s*-6), S.bong, LM) P(g, V(0.48,0.12,0.26), D*CF(s*0.31,1.42,-1.12)*G(0,s*-16,s*-8), m, LM) end P(g, V(0.36,0.08,0.14), D*CF(0,0.42,-1.14), S.bong, LM)
	VANH(g, D*CF(0,2.42,0.02)*G(90,0,0), 1.14, 0.16, 0.3, 14, S.vang2, ME) for i = 0, 11 do if i ~= 3 and i ~= 4 and i ~= 8 then TAMG(g, D*CF(0,2.5,0.02)*G(0,30*i,0)*CF(0,0,-1.15), 0.24, i%2==0 and 0.8 or 0.4, 0.12, S.vang2, ME) end end
	-- kiếm đá chống xuống
	k(0.95,9.8,0.3,0,11.4,-3.4,m2,LM) k(0.3,9.4,0.5,0,11.4,-3.4,m,LM) for s = -1, 1, 2 do THANH(g, (B*CF(0,16.3,-3.4)).Position, (B*CF(s*1.3,16.15,-3.4)).Position, {0.6,0.6}, m2, LM) THANH(g, (B*CF(s*1.2,16.2,-3.4)).Position, (B*CF(s*2,15.4,-3.4)).Position, {0.5,0.45}, m2, LM) end k(0.5,1.9,0.5,0,17.3,-3.4,m,LM) k(0.9,0.9,0.9,0,18.5,-3.4,m2,LM,G(45,0,45))
end
do local B = CF(-39,0,640)*G(0,166,0) NB(nb, "tuonglon", B, TUONGLON, {ti=1.35,va=false}) VC(V(13.6,24,13.6), B*CF(0,12,0)) end
do local B = CF(39,0,640)*G(0,194,0) local tg = NHOM("Tuong", g) local function k(sx,sy,sz,x,y,z,c,r) return P(tg, V(sx,sy,sz)*1.35, B*CF(x*1.35,y*1.35,z*1.35)*(r or CF()), c, LM) end -- bệ phía đông: tượng bị cỗ phá cổng kéo đổ, chỉ còn chân áo
	k(10.4,1.2,10.4,0,0.6,0,S.chan) k(9,1,9,0,1.7,0,S.nga) k(7.2,4.2,7.2,0,4.3,0,S.tuong) k(8.2,0.6,8.2,0,6.6,0,S.sang) k(7.7,0.5,7.7,0,6.1,0,S.bong)
	for f = 0, 3 do local F = B*G(0,90*f,0) P(tg, V(6.4,4,0.4), F*CF(0,5.6,-4.86), S.bong, LM) for _, x in {-3.2,0,3.2} do P(tg, V(0.5,4,0.6), F*CF(x,5.6,-5), S.nga, LM) end end
	for i = 1, 7 do local a = i/7*2*pi k(1.9,({3.6,2.4,4.6,3,1.6,2.8,5})[i],1.1,cos(a)*2.3,6.9+({3.6,2.4,4.6,3,1.6,2.8,5})[i]/2-0.1,sin(a)*2,S.tuong,G(0,90-math.deg(a),0)*G(-10,0,0)) end
	k(3,3.4,2.6,9.6,1.1,3.4,S.tuong,G(14,40,72)) k(2.2,2.4,2.2,11.6,0.8,-1.6,S.nga,G(24,10,38)) k(4.6,2.2,2.4,8.4,0.7,-5.2,S.tuong,G(6,-30,12)) DATANG(g, 52, 640, 6, 12, 1.5) VC(V(13.6,16,13.6), B*CF(0,8,0)) end
---------------------------------------------------------------- bãi trước cổng
local function CAYKHO(m, o) -- cây khô của mẫu A
	local V1, V2 = C3(70,61,52), C3(54,47,41)
	local function KH(p, q, w, mau) for k = 0, w > 0.8 and 1 or 0 do P0(m, V(w*(1-k*0.04),(q-p).Magnitude+w*0.5,w*(1-k*0.04)), HA.TRUC(p,q,k*45)*CF(0,(q-p).Magnitude/2,0), k == 0 and mau or HA.TON(mau,0.9), M.Rock) end end
	local function CANH(p, d, l, w, cap) local n = ({5,4,2,2})[cap] local cong = V(R(-1,1),R(-0.3,0.5),R(-1,1))*0.2
		for i = 1, n do local q = p+d*(l/n) KH(p, q, w, HA.BI(cap < 3 and V1 or V2,0.05)) if cap < 3 and i > 1 and i < n and R(0,1) < 0.45 then CANH(q, (d+V(R(-1,1),R(-0.2,0.7),R(-1,1)).Unit*1.1).Unit, l*R(0.4,0.6), w*0.45, math.min(4,cap+2)) end p, w = q, w*(cap < 3 and 0.86 or 0.78) d = (d+cong+V(R(-0.2,0.2),R(-0.12,0.16),R(-0.2,0.2))).Unit end
		if cap >= 4 then return end for k = 1, 2 do CANH(p, (d*0.8+V(R(-1,1),R(-0.25,0.5),R(-1,1)).Unit*0.85).Unit, l*R(0.6,0.8), w*R(0.68,0.86), cap+1) end end
	local b = o.Position for i = 0, 6 do local a, ph, p = i/7*2*pi, R(0.85,1.2), nil for k = 0, 8 do local t = k/8 local rr = (1.4+2*(1-t)^4-0.7*t^3)*ph local aa = a+t*2.1 local q = b+V(cos(aa)*rr+sin(t*2.4)*1.1,-0.8+t*(14.4+i%3*0.9),sin(aa)*rr+sin(t*4)*0.5) if p then KH(p, q, (1.75-t*0.35)*ph, HA.BI(i%2==0 and V1 or V2,0.04)) end p = q end
		local d2, w2, p2 = V(cos(a),-0.2,sin(a)), 1.5*ph, b+V(cos(a)*2.6,1.2,sin(a)*2.6) for k = 1, 4 do local q = p2+d2*R(1.2,2) q = V(q.X,b.Y+math.max(-0.5,1-k*0.35),q.Z) KH(p2, q, w2, HA.BI(V2,0.06)) p2, w2 = q, w2*0.74 d2 = (d2+V(R(-0.45,0.45),0,R(-0.45,0.45))).Unit end end
	P0(m, V(2.4,14,2.4), CF(b+V(0.7,7,0.3)), V2, M.Rock) local dd = b+V(0.8,12.2,-0.3)
	CANH(dd, V(-0.75,0.62,0.1).Unit, 18.5, 2.3, 1) CANH(dd, V(0.72,0.66,-0.25).Unit, 17.5, 2.2, 1) CANH(dd, V(0.05,1,0.42).Unit, 19, 2.3, 1)
end
for i, q in {{-72,690,1.15},{84,742,1.25},{-96,642,0.8}} do NB(nb, "cay", CF(q[1],-0.2,q[2])*G(0,i*73,0), CAYKHO, {ti=q[3],va=false,goc=50}) VC(V(4,16,4)*q[3], CF(q[1],8*q[3],q[2])) end
-- chông gỗ, mộc chắn, cọc: hai cánh hở, lòng bãi trống
local function CHONGGO(m, B) P(m, V(13,0.9,0.9), B*CF(0,2.3,0), S.go2, WD) for i = -4, 4 do for s = -1, 1, 2 do local a, b = B*CF(i*1.45+s*0.3,0,s*2.4), B*CF(i*1.45-s*0.3,5.2+(i%3)*0.4,-s*2.6) THANH(m, a.Position, b.Position, 0.5, DO(S.go,R(0.8,1.1)), WD) HA.TRU(m, b.Position, b.Position+(b.Position-a.Position).Unit*1.4, 0.5, 0.5, 0, 0, MAU(S.go,WD), WD) end end end
for i, q in {{-39,706,64},{-37,736,102},{38,694,-62},{37,752,80},{-60,636,18},{58,690,30}} do local B = CF(q[1],0,q[2])*G(0,q[3],i%2*180) if i%2 == 1 then B = CF(q[1],0,q[2])*G(0,q[3],0) else B = CF(q[1],0,q[2])*G(0,q[3]+180,0) end NB(nb, "chong", B, CHONGGO, {va=false}) VC(V(13,4.6,4), B*CF(0,2.3,0)) end
local function MOCCHAN(m, B) local X = B*CF(0,0.4,0)*G(-14,0,0) for i = -2, 2 do P(m, V(1.7,9-math.abs(i)*0.5,0.45), X*CF(i*1.75,4.4,0), DO(S.go,R(0.6,0.85)), WP) end for _, y in {2,6.4} do P(m, V(9,0.7,0.4), X*CF(0,y,-0.4), S.thep2, ME) end P(m, V(1,1,0.5), X*CF(0,4.3,-0.5)*G(0,0,45), S.vang2, ME) P(m, V(1,0.35,0.5), X*CF(0,5,-0.32), S.toi, M.Slate) THANH(m, (B*CF(2,0,4.4)).Position, (B*CF(1.4,6,1.4)).Position, 0.6, S.go2, WD) THANH(m, (B*CF(-2,0,4.4)).Position, (B*CF(-1.4,6,1.4)).Position, 0.6, S.go2, WD)
	for i = 1, 5 do local p = X*CF(R(-3.6,3.6),R(2,8),-0.3) local d = (X*CF(0,0,0)).LookVector+V(R(-0.2,0.2),0.35,R(-0.2,0.2)) THANH(m, p.Position, p.Position+d.Unit*3, 0.14, S.go, WD) P(m, V(0.5,0.5,0.06), CFrame.lookAt(p.Position+d.Unit*2.8,p.Position+d.Unit*4), S.vai2, FB) end end
for i, q in {{-46,684,10},{-54,690,24},{44,672,-14},{52,676,-30},{-40,752,-8},{49,736,16}} do local B = CF(q[1],0,q[2])*G(0,q[3],0) NB(nb, "moc", B, MOCCHAN, {va=false}) VC(V(9,8.4,3), B*CF(0,4.2,0.6)) end
-- cỗ phá cổng có mái, gãy và bỏ lại bên phải
do local B = CF(66,0,622)*G(0,-24,0) local function k(sx,sy,sz,x,y,z,c,vl,r) return P(g, V(sx,sy,sz), B*CF(x,y,z)*(r or CF()), c, vl) end
	for s = -1, 1, 2 do k(1.2,1.2,26,s*5,2.6,0,S.go2,WD) for i = -1, 1 do k(1,12,1,s*5,8,i*10,S.go,WD) if not (s == 1 and i == -1) then BANH(g, B*CF(s*6.4,2.6,i*8+2)*G(0,90,0), 2.3) end THANH(g, (B*CF(s*5.4,13.6,i*10)).Position, (B*CF(0,19.6,i*10)).Position, 0.9, S.go, WD) end k(0.9,0.9,26,s*5,13.6,0,S.go,WD)
		for i = 0, 7 do if not (s == 1 and i > 4) then P(g, V(8.6,0.4,3.1), B*CF(s*3.2,17,-11.4+i*3.25)*G(0,0,s*-47), DO(S.go,R(0.75,1.05)), WP) end end end
	for i = -1, 1 do k(11,1,1,0,3.4,i*10,S.go2,WD) end k(0.8,0.8,27,0,19.8,0,S.go2,WD)
	local a, b = (B*CF(0.6,7.6,13)).Position, (B*CF(-0.8,5,-19)).Position TRON(g, a, b, 2.6, S.go2, WD) local u = (b-a).Unit for i = 0, 3 do local p = a:Lerp(b,0.12+i*0.25) TRON(g, p, p+u*0.8, 2.9, S.thep2, ME) end HA.TRU(g, b, b+u*4.4, 3.2, 3.2, 1.2, 1.2, MAU(S.thep2,ME), ME)
	for i = -1, 1, 2 do THANH(g, (B*CF(0.1,18.8,i*8)).Position, (B*CF(0,7,i*8)).Position, 0.3, S.thep2, ME) end VC(V(13,14,28), B*CF(0,7,0)) VC(V(3,8,8), B*CF(0,4,-18)) end
-- quả lắc chuông rơi trước cổng: vì sao chuông câm
do local B = CF(-46,0,664)*G(0,112,0) local function q(y, z) return (B*CF(0,y,z)).Position end local th = DO(S.thep,1.15)
	local ds = {{-6.4,1.1},{-5.6,2},{-4.6,2},{-4.5,3},{-0.6,3},{-0.5,2.2},{1.4,1.2},{12,1.05}} -- trục nằm: vị trí dọc, bán kính
	local vs = {} for i, e in ds do vs[i] = {} local X = B*CF(0,2.5+(e[1]+3)*0.14,e[1])*G(-8,0,0) for k = 1, 8 do local a = 2*pi*k/8 vs[i][k] = (X*CF(cos(a)*e[2]*0.8,sin(a)*e[2]*0.8,0)).Position end end
	LOFT(g, vs, 0.5, th, ME) VANH(g, B*CF(0,2.5+15.6*0.14,13)*G(0,90,0), 1.5, 0.7, 0.8, 8, th, ME, 2, 7)
	P(g, V(5,2.4,3), B*CF(0,1,9.4)*G(6,14,4), S.tuong, LM) P(g, V(9,0.5,11), B*CF(0,-0.1,-2)*G(2,20,-2), S.chan, LM) DATANG(g, -48, 664, 6, 18, 1.2) VC(V(5,5,20), B*CF(0,2.5,4)) end
-- mộ lính cắm kiếm
for i, q in {{-62,650},{-70,655},{-79,649},{-66,664},{-76,667},{-86,660},{-88,674},{72,700},{80,694},{89,703},{77,712},{87,716},{97,708}} do local B = CF(q[1],-0.3,q[2])*G(R(-7,7),R(-20,20),R(-7,7)) NB(nb, "bia"..i%3, B, function(m, f) local h = 4+i%3*0.9 P(m, V(2.6,h,0.8), f*CF(0,h/2,0), S.nga, LM) TAMG(m, f*CF(0,h,0), 1.3, 1.5, 0.8, S.nga, LM) for s = -1, 1, 2 do P(m, V(0.35,h,1), f*CF(s*1.2,h/2,0), S.tuong, LM) end P(m, V(3.6,1.2,2), f*CF(0,0.4,0), S.chan, LM) P(m, V(0.4,2.4,0.2), f*CF(0,h*0.6,-0.45), S.bong, LM) P(m, V(1.5,0.4,0.2), f*CF(0,h*0.7,-0.45), S.bong, LM)
	P(m, V(3.4,0.9,6), f*CF(0,0.3,-4.2), S.chan, LM) if i%3 ~= 1 then P(m, V(0.5,4.2,0.16), f*CF(0.4,2.4,-5.2)*G(0,0,6), S.thep, ME) P(m, V(1.8,0.25,0.35), f*CF(0.2,4.4,-5.2)*G(0,0,6), S.vang2, ME) P(m, V(0.25,1.2,0.25), f*CF(0.13,5.1,-5.2)*G(0,0,6), S.go2, WD) end end, {va=false}) VC(V(2.8,4,1.6), B*CF(0,2,0)) end
-- lao, tên, khiên cắm rìa bãi (nhẹ, không chặn)
for i = 1, 34 do local s = i%2==0 and 1 or -1 NB(nb, "ten"..i%2, CF(s*R(32,58),0,R(612,756))*G(R(-16,16),R(0,360),R(-16,16)), function(m, B) for k = 1, 5 do local p = B*CF(R(-3,3),0,R(-3,3)) local d = V(R(-0.4,0.4),1,R(-0.6,0.1)).Unit*R(2.6,3.6) THANH(m, p.Position, p.Position+d, 0.15, S.go, WD) end end, {va=false}) end
-- bờ đá thấp và gạch vụn dồn ra rìa
for i, q in {{-52,712,80},{-60,730,110},{56,716,95},{60,734,70},{-52,612,10},{104,630,-10},{-104,622,24}} do local B = CF(q[1],0,q[2])*G(0,q[3],0) NB(nb, "bo"..i%2, B, function(m, X) for k = -6, 6 do for j = 0, math.floor(R(1,3.6)) do P(m, V(R(1.7,2.1),1.2,R(2,2.5)), X*CF(k*1.85+j%2*0.7,0.5+j*1.15,R(-0.15,0.15))*G(R(-3,3),R(-6,6),R(-3,3)), DO(S.tuong,R(0.85,1)), LM) end end end, {va=false}) VC(V(24,3.4,2.4), B*CF(0,1.7,0)) end
for i, q in {{-34,690},{35,664},{-36,760},{40,706},{-58,672},{62,756},{-17,519},{17,494},{-17,455},{17,546}} do NB(nb, "vun"..i%2, CF(q[1],0.1,q[2])*G(0,i*67,0), function(m, B) for _ = 1, 13 do local a, k = R(0,6.28), math.sqrt(R(0,1))*3.4 local z = R(0.4,1.5)*(1.2-k*0.2) P(m, V(z*R(0.8,1.6),z*R(0.5,0.9),z*R(0.8,1.3)), B*CF(cos(a)*k,z*0.2,sin(a)*k)*G(R(-22,22),R(0,360),R(-22,22)), DO(S.tuong,R(0.8,1)), LM) end end, {va=false}) end
-- cỏ khô, lá
for i = 1, 30 do local s = i%2==0 and 1 or -1 NB(nb, "bui"..i%2, CF(s*R(31,105),0,R(614,772))*G(0,i*50,0), function(m, B) for _ = 1, 6 do local a = V(R(-1,1),R(0.8,1.5),R(-1,1)).Unit*R(1.2,2.8) local o = B.Position+V(R(-0.5,0.5),-0.3,R(-0.5,0.5)) THANH(m, o, o+a, 0.15, C3(86,74,56), WD) local q = o+a*R(0.45,0.7) THANH(m, q, q+(a.Unit+V(R(-0.8,0.8),R(0,0.5),R(-0.8,0.8)))*R(0.5,1.2), 0.1, C3(74,64,50), WD) end end, {va=false}) end
-- khối ghép có hộp va chạm thô phủ cả lòng cửa, nên tắt luôn dò tia; tia, máy quay và người chỉ gặp Loi, VaCham
local function KHONGCHAN() for _, p in g:GetDescendants() do if p:IsA("BasePart") and p.Parent ~= chan then p.CanCollide = false p.CanTouch = false p.CanQuery = false end end end
for _, p in g:GetDescendants() do if p:IsA("BasePart") and p.Size.Magnitude < 9 then p.CastShadow = false end end
KHONGCHAN() XONG(g, 90) KHONGCHAN()
