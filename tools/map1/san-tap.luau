-- Sân Duyệt Binh (340, -270) và lò rèn (186, -436). Giữa sân trống bán kính 60 để đánh Kỵ Sĩ Mất Ngựa, hai trại lính trống bán kính 28.
-- Khung F: -Z nhìn về tường thành phía đông bắc, +X dọc theo Phố Vòng; phố chạy ngang sân ở z = 18.
local g = MOI("SanTap") NGAU = Random.new(909)
local function THUMUC(ten) local f = Instance.new("Folder") f.Name = ten f.Parent = g return f end
local chan, nb = THUMUC("VaCham"), THUMUC("NhanBan")
local function NB(cha, ten, cf, dung, tc) local t = HA.GOP(cha, ten, cf, dung, tc) for _, p in t do p.Name = ten end return t end
local function VC(s, cf) return P0(chan, s, cf, C3(90,90,90), M.Slate, {trong=1,bong=false}) end
local function DOC(s, cf) return P0(chan, s, cf, C3(90,90,90), M.Slate, {trong=1,bong=false,lop="WedgePart"}) end -- dốc: cao dần về +Z
--@chep pho-cong.luau | local WG, NHE = | ---------------------------------------------------------------- kiểu 1
--@chep pho-cong.luau | local function THUNG(m, B) | for i, q in {{-15.6
--@chep pho-cong.luau | local function BANH(m, B, r) | for i, q in {{-58
--@chep pho.luau | local function BAO(m, B) | for i, q in CHO_PHO["do"]
local TAM = V(340,0,-270) local F = CFrame.lookAt(TAM, TAM+V(0.8,0,-0.6))
local VAILEU, VAILEU2, ROM = C3(134,124,106), C3(108,99,84), C3(88,78,58)
local function KHOI(m, B) return function(sx,sy,sz,x,y,z,c,vl,r,o) return P(m, V(sx,sy,sz), B*CF(x,y,z)*(r or CF()), c, vl, o) end end
---------------------------------------------------------------- doanh trại: nhà dài hai tầng, tháp thang tám cạnh, một gian cháy. Mặt trước -Z, rộng 74, sâu 22
local function DOANHTRAI(m, B) local k = KHOI(m, B) local W, D = 74, 22
	k(W+2,2.4,D+2,0,1.2,0,S.chan,LM) k(W+1.2,0.6,D+1.2,0,2.6,0,S.sang,LM) k(W-6,26,D-5,0,15,0,S.toi,M.Slate)
	for i = -2, 2 do local X = B*CF(i*14.8,2.6,-D/2+1) local cua = i == -1 or i == 2
		CUASO(m, X, 14.8, 14.6, 2, {vach=true,w=cua and 3.4 or 2.6,be=cua and 0 or 4,chan=cua and 7 or 8.4,vuon=4.4,k=0.95,ho=not cua and 1 or nil,n=7})
		if cua then for s = -1, 1, 2 do P(m, V(3.2,9.6,0.4), X*CF(s*1.7,4.8,0.5), s == 1 and S.go or S.go2, WP) for y = 2, 8, 3 do P(m, V(3.2,0.4,0.6), X*CF(s*1.7,y,0.4), S.thep2, ME) end end k(9,1.8,2.6,i*14.8,0.9,-D/2-1.6,S.nga,LM) k(10,0.9,4.2,i*14.8,0.45,-D/2-2,S.chan,LM) end
		for s = -1, 1, 2 do CUASO(m, B*CF(i*14.8+s*3.7,18,-D/2+1), 7.4, 11.6, 2, {vach=true,w=1.5,be=2.8,chan=6.4,vuon=2.8,k=0.65,ho=s == i%2*2-1 and 2 or nil,n=5,zho=-0.3}) end
		for t = 0, 1 do k(3,5,0.3,i*14.8,8.6+t*13,D/2+0.05,S.toi,M.Slate) k(4.2,0.6,1,i*14.8,5.8+t*13,D/2+0.2,S.sang,LM) k(3.8,0.8,0.9,i*14.8,11.4+t*13,D/2+0.2,S.sang,LM) end end
	k(W+0.6,0.8,3,0,17.6,-D/2+0.8,S.sang,LM) k(W,0.7,2.4,0,16.9,-D/2+0.8,S.bong,LM) k(W+0.6,0.9,3.2,0,29.8,-D/2+0.8,S.sang,LM) k(W,27,2,0,16.1,D/2-1,S.tuong,LM) k(W+0.6,0.8,2.6,0,17.6,D/2-0.8,S.sang,LM)
	for i = 0, 5 do local x = -37+i*14.8 TRU(m, B*CF(x,0,-D/2), 2.4, {{0,10,3.4},{10,18,2.2},{18,28,1.1}}) TRU(m, B*CF(x,0,D/2)*G(0,180,0), 2.4, {{0,14,2.6},{14,26,1.3}}) end
	for s = -1, 1, 2 do local X = B*CF(s*(W/2-1),2.6,0)*G(0,s*-90,0) P(m, V(D-4,27,2), X*CF(0,13.5,0), S.tuong, LM) VACH(m, X, D-4, 27, 2, 3.2) for x = -1, 1, 2 do P(m, V(2.4,6,0.3), X*CF(x*4.4,17,-1.05), S.toi, M.Slate) CUNG(m, X*CF(x*4.4,20,-1.2), 1.2, 1.8, 0.5, 0.8, 3, S.sang, LM) end
		TAMG(m, X*CF(0,27.4,0), 11, 16, 1.8, S.tuong, LM) for i = 0, 6 do for e = -1, 1, 2 do P(m, V(1.8,3,2.6), X*CF(e*(10.8-i*1.62),28.2+i*2.4,0), S.nga, LM) P(m, V(2,0.5,3.1), X*CF(e*(10.8-i*1.62),30+i*2.4,0), S.sang, LM) end end NHON(m, X*CF(0,43,0), 1.8, 8, true, true) end
	for _, q in {{-18,37,{[1]=1}},{18.4,36,{[2]=2,[3]=3,[4]=1}}} do MAI(m, B*CF(q[1],0,0)*G(0,90,0), 29.6, 11.8, 15.4, q[2], q[3]) end
	for i = 0, 5 do THANH(m, (B*CF(14+i*3.6,31,-9)).Position, (B*CF(14+i*3.6,44-(i%3)*2,-1)).Position, 0.8, DO(S.go2,0.6), WD) end
	for _, x in {-24,2} do OKHOI(m, B, x, 34, 5, 16) end
	for i, x in {-29.6,-7.4} do local X = B*CF(x,30,-D/2+1.4) P(m, V(6,6,5), X*CF(0,3,1.4), S.tuong, LM) P(m, V(2.2,4,0.3), X*CF(0,3.2,-1.2), S.toi, M.Slate) CUNG(m, X*CF(0,4.6,-1.3), 1.1, 1.7, 0.5, 0.7, 3, S.sang, LM) TAMG(m, X*CF(0,6,1.4), 3.4, 5, 5.2, S.tuong, LM) P(m, V(6.8,0.6,5.8), X*CF(0,6,1.3), S.sang, LM) NHON(m, X*CF(0,10,-1), 1, 5, true) end -- cửa mái
	-- tháp thang tám cạnh dựa góc trước
	local T = B*CF(22.2,0,-D/2-2.4) for i = 0, 3 do P(m, V(9.4*0.4142,42,9.4), T*CF(0,21,0)*G(0,45*i,0), S.tuong, LM) for _, q in {{2,11,3},{17.6,10.2,0.9},{30,10.2,0.9},{42,11,1.1}} do P(m, V(q[2]*0.4142,q[3],q[2]), T*CF(0,q[1],0)*G(0,45*i,0), S.sang, LM) end end
	for i = 0, 7 do local X = T*G(0,45*i,0) for t = 0, 2 do if (i+t)%3 == 0 or t == 2 then P(m, V(1,t == 2 and 5 or 3.4,0.3), X*CF(0,10+t*13,-4.72), S.toi, M.Slate) P(m, V(1.8,0.5,0.6), X*CF(0,7.8+t*13,-4.8), S.nga, LM) end end end
	local t, d = CHOP(m, T*CF(0,42.4,0), 6.2, 22, 8, 0.4, S.dong, M.Concrete) for i = 1, 8 do THANH(m, t[i], t[i]:Lerp(d,0.98), 0.35, S.dong2, ME) end P(m, V(0.35,4,0.35), T*CF(0,66,0), S.vang2, ME)
	for _, x in {-37,7.4} do VAIPHU(m, B*CF(x+7.4,16.2,-D/2-0.6), 4, 11) end
end
---------------------------------------------------------------- chuồng ngựa gỗ mở mặt trước, năm ngăn, rộng 42, sâu 15
local function CHUONGNGUA(m, B) local k = KHOI(m, B) k(42,9,1.6,0,4.5,7,S.tuong,LM) k(42.6,0.7,2.2,0,9.1,7,S.sang,LM) VACH(m, B*CF(0,0,7), 42, 9, 1.6, 2.4)
	for i = 0, 5 do local x = -20.5+i*8.2 k(1,11.6,1,x,5.8,-6.6,S.go,WD) k(1.6,1.4,1.6,x,0.6,-6.6,S.chan,LM) k(0.9,0.9,14,x,11.4,0,S.go2,WD) THANH(m, (B*CF(x,8.4,-6.6)).Position, (B*CF(x,11.2,-3.6)).Position, 0.6, S.go2, WD)
		if i > 0 and i < 5 then for y = 0, 2 do k(0.4,1.3,11,x,1.6+y*1.6,0.6,DO(S.go,0.8+y*0.12),WP,G(0,0,R(-2,2))) end end
		if i < 5 then local c = x+4.1 k(6.6,0.35,11,c,0.15,0.6,ROM,M.Grass) k(5,1.6,1.8,c,2.6,5.2,S.go2,WP) if i ~= 1 and i ~= 3 then k(7,0.8,0.3,c,2.2,-6.6,S.go,WD) k(7,0.8,0.3,c,4.2,-6.6,S.go,WD) else k(7.4,3.6,0.3,c+1.4,0.5,-9.4,S.go,WP,G(80,14,0)) end end end
	k(42,0.9,0.9,0,11.8,-6.6,S.go,WD) k(42,0.9,0.9,0,16.4,6.6,S.go,WD)
	for i = 0, 13 do local x = -20+i*3.07 if i ~= 5 and i ~= 10 then for j = 0, 2 do if not (i%5 == 4 and j == 0) then k(3,0.4,6.1,x,17.4-j*2-0.4,5.6-j*5.5,DO(S.go2,R(0.85,1.25)),WP,G(-20,0,R(-1.6,1.6))) end end end end
	for i = 1, 14 do k(R(1,2.4),0.5,R(1.4,3),R(-20,20),0.3,R(-10,-4),ROM,M.Grass,G(R(-10,10),R(0,360),R(-10,10))) end
end
---------------------------------------------------------------- lều lính: vải bạt ba cọc, cửa vén. Mặt trước -Z, rộng 13, sâu 14, cao 10
local function LEU(vai, vai2, rach) return function(m, B) local function q(x,y,z) return (B*CF(x,y,z)).Position end local n = 5
	for s = -1, 1, 2 do for i = 0, n-1 do local z1, z2 = -7+i*14/n, -7+(i+1)*14/n+0.05 local v1, v2 = math.abs(i-n/2)*0.12, math.abs(i+1-n/2)*0.12 if not (rach and s == 1 and i == 1) then
			local mm = i%2==0 and vai or vai2 local e = 0.7+(i%2)*0.4 for _, t in {{0,10-1.2+v1*1.6,10-1.2+v2*1.6,3.6,4.9},{3.6,4.9,4.9,6.6,0.2}} do local a, b, c, d = q(s*t[1],t[2],z1), q(s*t[1],t[1] == 0 and t[3] or t[2],z2), q(s*(t[4]+(t[4] > 5 and e or 0)*0.5),t[5],z1), q(s*(t[4]+(t[4] > 5 and e or 0)*0.5),t[5],z2) TRI(m, a, b, c, 0.16, mm, M.Fabric) TRI(m, b, d, c, 0.16, mm, M.Fabric) end end end
		TRI(m, q(0,9.4,6.9), q(s*3.6,4.9,6.9), q(0,0,6.9), 0.14, vai2, M.Fabric) TRI(m, q(s*3.6,4.9,6.9), q(s*6.8,0.1,6.9), q(0,0,6.9), 0.14, vai2, M.Fabric)
		TRI(m, q(s*0.4,9.2,-6.9), q(s*3.6,4.9,-6.9), q(s*2.6,0.1,-7.4), 0.14, vai2, M.Fabric) TRI(m, q(s*3.6,4.9,-6.9), q(s*6.8,0.1,-6.9), q(s*2.6,0.1,-7.4), 0.14, vai, M.Fabric)
		for _, z in {-6.4,0,6.4} do THANH(m, q(s*3.6,4.9,z), q(s*9.4,0,z*1.2), 0.12, S.go2, WD) P(m, V(0.4,1.6,0.4), CF(q(s*9.4,0.5,z*1.2))*B.Rotation*G(0,0,s*18), S.go, WD) end end
	for _, z in {-7,0,7} do P(m, V(0.55,11,0.55), B*CF(0,5.5,z), S.go2, WD) end THANH(m, q(0,9.3,-8), q(0,9.3,8), 0.5, S.go2, WD) P(m, V(12,0.2,13), B*CF(0,0.08,0), S.toi, M.Slate)
	P(m, V(2.8,0.7,6.4), B*CF(-3.4,0.4,1), VAILEU2, M.Fabric) P(m, V(2.6,1,1.4), B*CF(-3.4,0.8,3.6), VAILEU, M.Fabric) end end
---------------------------------------------------------------- đài duyệt binh: bệ đá cao 5, bậc giữa, lưng là ba vòm nhọn. Mặt trước -Z
local function DAI(m, B) local k = KHOI(m, B) k(40,1.6,20,0,0.8,1,S.chan,LM) k(38,5,18,0,2.5,1,S.tuong,LM) k(38.8,0.7,18.8,0,5,1,S.sang,LM) k(38.4,0.6,18.4,0,4.4,1,S.bong,LM) VACH(m, B*CF(0,0,1), 38, 5, 18, 1.9)
	for i = 0, 4 do k(13,(i+1)*1.04,1.65,0,(i+1)*0.52,-15.3+i*1.65,DO(S.nga,0.86+i*0.04),LM) end for s = -1, 1, 2 do k(2,6.4,9.4,s*7.6,3.2,-11.6,S.nga,LM) k(2.6,0.7,10,s*7.6,6.5,-11.6,S.sang,LM) k(2.8,3,2.8,s*7.6,8.2,-15,S.nga,LM) THAP4(m, B*CF(s*7.6,9.7,-15), 2.8, 5, S.nga, LM) end
	for s = -1, 1, 2 do for i = 0, 2 do k(1.2,2.8,1.2,s*(11+i*3.6),6.7,-7.4,S.nga,LM) end k(9.4,0.7,1.6,s*14.4,8.4,-7.4,S.sang,LM) k(1.4,3.2,12,s*18.2,6.9,-1.6,S.tuong,LM) k(2,0.7,12.4,s*18.2,8.6,-1.6,S.sang,LM) end
	for i = -1, 1 do local cao = i == 0 and 27 or i == 1 and 14 or 21 CUASO(m, B*CF(i*12.4,5.3,8), 12.4, cao, 2.6, {vach=true,w=3.4,be=2.4,chan=i == 1 and 9 or 11,vuon=i == 1 and 3 or 6.4,k=0.9,ho=i == 0 and 1 or i == -1 and 3 or nil,n=8,den=i == 0}) end
	for i, x in {-18.6,-6.2,6.2,18.6} do local h = ({28,36,30,15})[i] k(2.8,h,3.6,x,h/2,8,S.nga,LM) TRU(m, B*CF(x,0,6.4), 2.2, {{5,h*0.55,2.4},{h*0.55,h*0.85,1.2}}) if i < 4 then k(3.6,0.8,4.4,x,h,8,S.sang,LM) NHON(m, B*CF(x,h+0.3,8), 2.4, 11, true, true) end end
	TAMG(m, B*CF(0,32.3,8), 6.4, 9, 2.4, S.tuong, LM) for i = 0, 4 do k(2.4,({5,3.6,2.6,1.4,0.6})[i+1],2.4,9+i*2.3,19.2+({5,3.6,2.6,1.4,0.6})[i+1]/2,8,S.tuong,LM) end
	-- ghế đá của tướng, lưng nhọn, gãy một tay
	k(6,1,5.4,0,5.8,3.6,S.chan,LM) k(4.4,2,3.8,0,7.2,3.8,S.nga,LM) k(4.6,8.4,0.9,0,10.4,5.6,S.nga,LM) TAMG(m, B*CF(0,14.6,5.6), 2.3, 3.2, 0.9, S.sang, LM) k(0.8,2.2,3.6,-2.2,9.2,3.8,S.sang,LM) k(0.8,0.9,1.4,2.2,8.6,4.8,S.sang,LM,G(8,0,6))
	VAICO(m, B*CF(-12.4,20.4,5.6), 4.6, 12, 4, 4, S.vai) VAICO(m, B*CF(0,29.4,5.8), 5.4, 13, 4, 4, S.vai)
end
local function COTCO(m, B) -- cột cờ cao 48, phướn đỏ dài
	P(m, V(8,1.6,8), B*CF(0,0.8,0), S.chan, LM) P(m, V(6.4,2,6.4), B*CF(0,2.4,0), S.nga, LM) P(m, V(4.6,4.4,4.6), B*CF(0,5.4,0), S.tuong, LM) P(m, V(5.4,0.8,5.4), B*CF(0,7.8,0), S.sang, LM) for f = 0, 3 do TAMG(m, B*G(0,90*f,0)*CF(0,8.1,-2), 1.8, 2.8, 1, S.nga, LM) end
	P(m, V(1.2,40,1.2), B*CF(0,28,0), S.go, WD) for _, y in {12,24,36} do P(m, V(1.6,0.9,1.6), B*CF(0,y,0), S.thep2, ME) end P(m, V(12.4,0.8,0.8), B*CF(0,44,-0.9), S.go2, WD) for s = -1, 1, 2 do THANH(m, (B*CF(s*5.6,44,-0.9)).Position, (B*CF(0,48,0)).Position, 0.2, S.go2, WD) end HA.NON(m, B*CF(0,48,0), 1.3, 1.3, 0, 0, 4, MAU(S.vang2,ME), ME)
	VAICO(m, B*CF(0,43.4,-1), 10.4, 27, 6, 7, S.vai) for i, q in {{0,-9,5,0.9},{0,-15.4,0.9,7},{-1.9,-12,0.9,4},{1.9,-12,0.9,4}} do P(m, V(q[3],q[4],0.16), B*CF(q[1],43.4+q[2],-1.62), S.vang2, FB) end end
---------------------------------------------------------------- đồ tập
local function COCTAP(m, B) P(m, V(1.3,8,1.3), B*CF(0,3.8,0)*G(2,0,-3), S.go, WD) P(m, V(6,0.8,0.8), B*CF(0,5.6,0)*G(0,0,-5), S.go2, WD) for i = 0, 3 do P(m, V(2.5-(i%2)*0.3,1,2.1), B*CF(0,2.9+i*0.95,0)*G(0,i*23,R(-4,4)), DO(ROM,0.8+i*0.08), M.Grass) end P(m, V(1.7,1.8,1.7), B*CF(0,8.2,0)*G(0,20,-4), VAILEU2, M.Fabric) P(m, V(1.9,0.3,1.9), B*CF(0,7.5,0), S.go2, WD)
	P(m, V(2.6,3.2,0.4), B*CF(-2.6,5,-0.7)*G(0,8,-5), S.go, WP) P(m, V(2.9,0.35,0.5), B*CF(-2.6,5.4,-0.75), S.thep2, ME) P(m, V(0.9,0.9,0.5), B*CF(-2.6,5,-0.95)*G(0,0,45), S.thep2, ME) for i = 1, 4 do P(m, V(R(1,1.8),0.12,0.12), B*CF(R(-0.5,0.5),R(2,6.4),-1.15)*G(0,0,R(20,60)), S.toi, M.Slate, NHE) end P(m, V(3.4,0.5,3.4), B*CF(0,0.1,0)*G(0,20,0), S.chan, LM) end
local function BIATEN(m, B) for s = -1, 1, 2 do THANH(m, (B*CF(s*2.8,0,-0.6)).Position, (B*CF(s*0.7,8.6,0.8)).Position, 0.5, S.go2, WD) end THANH(m, (B*CF(0,0,4)).Position, (B*CF(0,8,0.9)).Position, 0.5, S.go2, WD) local X = B*CF(0,4.8,-0.5)*G(-8,0,0) for i, q in {{6.2,1,ROM},{4.4,1.14,S.vai2},{2.6,1.28,VAILEU2},{1,1.42,S.vai}} do for a = 0, 3 do P0(m, V(q[1],q[1]*0.4142,q[2]), X*G(0,0,45*a), i%2==0 and (i == 2 and MAU(q[3],FB) or MAU(S.vai,FB)) or q[3], i == 1 and M.Grass or M.Fabric) end end
	for i = 1, 5 do local p = X*CF(R(-2,2),R(-2,2),-0.6) local d = X.LookVector+V(R(-0.12,0.12),R(-0.1,0.2),R(-0.12,0.12)) THANH(m, p.Position, p.Position+d*2.8, 0.13, S.go, WD) P(m, V(0.5,0.5,0.06), CFrame.lookAt(p.Position+d*2.6,p.Position+d*4), S.vai2, FB) end end
local function QUAY(m, B) -- hình nộm quay: cột, tay ngang, khiên và bao cát
	P(m, V(4.6,0.8,4.6), B*CF(0,0.3,0)*G(0,45,0), S.chan, LM) P(m, V(1.2,9.4,1.2), B*CF(0,4.7,0), S.go, WD) P(m, V(1.8,0.7,1.8), B*CF(0,8.8,0), S.thep2, ME) local X = B*CF(0,9.6,0)*G(0,24,3) P(m, V(12,0.9,0.9), X, S.go2, WD) P(m, V(3.4,4,0.5), X*CF(-5,-0.8,-0.7), S.go, WP) P(m, V(3.6,0.4,0.6), X*CF(-5,-0.4,-0.75), S.thep2, ME) TAMG(m, X*CF(-5,-2.8,-0.7)*G(0,0,180), 1.7, 1.6, 0.5, S.go, WP) P(m, V(0.15,2.4,0.15), X*CF(5.4,-1.4,0), S.go2, WD) P(m, V(1.7,2.4,1.7), X*CF(5.4,-3.4,0)*G(0,30,0), VAILEU2, M.Fabric) end
local function GIAVK(m, B) local k = KHOI(m, B) for s = -1, 1, 2 do k(0.8,7,0.8,s*5,3.5,0,S.go,WD) k(0.9,0.7,4,s*5,0.35,0,S.go2,WD) THANH(m, (B*CF(s*5,3,0)).Position, (B*CF(s*5,0.4,1.8)).Position, 0.5, S.go2, WD) end k(11,0.7,0.8,0,6.4,0,S.go2,WD) k(11,0.6,1.6,0,1.4,-0.3,S.go2,WD)
	for i = 0, 6 do local x = -4+i*1.34 local X = B*CF(x,0,-0.6)*G(-5,0,R(-2,2)) if i%3 == 0 then P(m, V(0.3,11.6,0.3), X*CF(0,5.8,0), S.go, WD) HA.NON(m, X*CF(0,11.6,0), 0.7, 0.25, 0, 0, 2, MAU(S.thep,ME), ME) if i == 3 then P(m, V(1.8,1.8,0.2), X*CF(0.8,10.6,0)*G(0,0,20), S.thep, ME) end elseif i ~= 4 then P(m, V(0.62,5,0.18), X*CF(0,3.7,0), S.thep, ME) P(m, V(2,0.32,0.4), X*CF(0,6.4,0), S.vang2, ME) P(m, V(0.34,1.5,0.34), X*CF(0,7.2,0), S.go2, WD) end end
	P(m, V(2.8,3.4,0.4), B*CF(6.4,1.6,-0.9)*G(-14,20,0), S.go, WP) P(m, V(1,1,0.5), B*CF(6.3,1.8,-1.2)*G(-14,20,45), S.thep2, ME) end
local function CHAULUA(m, B) for i = 0, 2 do THANH(m, (B*G(0,120*i,0)*CF(0,0,-1.9)).Position, (B*G(0,120*i,0)*CF(0,4.4,-1)).Position, 0.35, S.thep2, ME) end for i = 0, 7 do P(m, V(1.2,1.6,0.25), B*G(0,45*i,0)*CF(0,4.6,-1.35)*G(-16,0,0), S.thep2, ME) end P(m, V(2.4,0.3,2.4), B*CF(0,4,0), S.thep2, ME) for i = 1, 6 do P(m, V(0.9,0.6,0.7), B*CF(R(-0.8,0.8),4.7,R(-0.8,0.8))*G(R(0,60),R(0,360),0), S.toi, M.Slate) end for i = 1, 4 do P0(m, V(0.5,0.3,0.4), B*CF(R(-0.6,0.6),5,R(-0.6,0.6))*G(R(0,60),R(0,360),0), C3(196,92,38), M.Neon, {bong=false}) end end
local function RAO(m, B) for i, h in {3.2,4.4,4.6,3.8,4.6,4.2,2.4,1.4,3.4} do P(m, V(2.32,h,2.2), B*CF(-11.5+i*2.3,h/2-0.2,0), DO(S.tuong,0.94+(i%2)*0.06), LM) if h > 4 then P(m, V(2.4,0.6,2.9), B*CF(-11.5+i*2.3,h,0), S.sang, LM) else P(m, V(1.9,0.9,2), B*CF(-11.5+i*2.3,h,0)*G(R(-9,9),R(-14,14),R(-9,9)), S.nga, LM) end end P(m, V(3.4,6.4,3.4), B*CF(-11.8,3.2,0), S.nga, LM) P(m, V(4.2,0.8,4.2), B*CF(-11.8,6.6,0), S.sang, LM) THAP4(m, B*CF(-11.8,7,0), 3.2, 4, S.nga, LM) end
---------------------------------------------------------------- mặt sân: phiến lớn xếp lưới, chừa Phố Vòng, vỡ dần ra rìa
local MD = {C3(80,76,70), C3(70,66,61), C3(62,59,55)}
local function LATSAN(day) return function(m, B) local z = -12 while z < 11.5 do local d, x = z > 6 and 12-z or R(3.6,5.6), -12 if d < 2.4 then break end while x < 11.5 do local l = R(4.4,8) if x+l > 9.4 then l = 12-x end if R(0,1) < day then P0(m, V(l-0.28,0.6,d-0.28), B*CF(x+l/2,-0.08+R(0,0.05),z+d/2)*G(R(-0.4,0.4),R(-0.8,0.8),R(-0.4,0.4)), DO(MD[NGAU:NextInteger(1,3)],R(0.88,1.1)), M.Slate) end x += l end z += d end end end
local function duong(p) local r = 1e9 for _, d in BC.duong do for i = 1, #d.diem-1 do local a, b = V(d.diem[i][1],0,d.diem[i][2]), V(d.diem[i+1][1],0,d.diem[i+1][2]) local u = b-a local t = math.clamp((p-a):Dot(u)/u:Dot(u),0,1) r = math.min(r, (p-a-u*t).Magnitude-d.rong/2) end end return r end
local soL = 0 for i = -4, 4 do for j = -3, 4 do local x, z = i*24, j*24+(j > 0 and 18 or -6) if j ~= 1 or true then local p = (F*CF(x,0,z)).Position local r = math.sqrt(x*x+z*z) if r < 118 and duong(p) > 12.4 then soL += 1 for _, e in NB(nb, (r < 74 and "latday" or "latvo")..(i+j)%2, F*CF(x,0.002*(soL%5),z)*G(0,(soL%2)*180,0), LATSAN(r < 74 and 0.9 or 0.56), {va=false,phan=0.015}) do e.CastShadow = false end end end end end
-- vành đấu bán kính 40 và hai thanh kiếm đá bắt chéo giữa sân, chìm sát mặt đất
NB(nb, "vanhdau", F, function(m, B) for i = 0, 47 do if i%11 ~= 5 then P(m, V(5.1,0.7,1.6), B*G(0,7.5*i,0)*CF(0,0.02,-40), i%4 == 0 and S.sang or S.nga, LM) end end for i = 0, 11 do local a = 30*i P(m, V(1.6,0.7,3.4), B*G(0,a,0)*CF(0,0.03,-36.8), S.nga, LM) end
	for s = -1, 1, 2 do local X = B*G(0,s*38,0) P(m, V(1.9,0.7,20), X*CF(0,0.015+s*0.01,-3), S.sang, LM) P(m, V(7,0.7,1.5), X*CF(0,0.02+s*0.01,8), S.sang, LM) P(m, V(1.3,0.7,6), X*CF(0,0.018+s*0.01,11.4), S.nga, LM) TAMG(m, X*CF(0,0.02+s*0.01,-13)*G(-90,0,0)*CF(0,0,0), 0.95, 3, 0.7, S.sang, LM) end end, {va=false})
---------------------------------------------------------------- bày
local function DAT(ten, f, x, z, xoay, cs, tc) local B = F*CF(x,0,z)*G(0,xoay or 0,0) local k = tc and tc.ti or 1 local t = NB(nb, ten, B, f, {va=false,ti=tc and tc.ti,k=tc and tc.k}) for _, c in cs or {} do VC(c[1]*k, B*CF(c[2]*k)*(c[3] or CF())) end return B, t end
DAT("doanhtrai", DOANHTRAI, 62, -99, 180, {{V(75,45,23),V(0,22.5,0)},{V(10.4,42,10.4),V(22.2,21,-13.4)}}, {k=3})
do local B = DAT("chuongngua", CHUONGNGUA, -84, -62, 236, {{V(42,17,1.8),V(0,8.5,7)},{V(42,0.6,15),V(0,14.4,0),G(-20,0,0)}}) for i = 0, 5 do VC(V(1.2,11,1.2), B*CF(-20.5+i*8.2,5.5,-6.6)) if i > 0 and i < 5 then VC(V(0.7,6,11), B*CF(-20.5+i*8.2,3,0.6)) end if i == 0 or i == 2 or i == 4 then VC(V(7.4,5,0.6), B*CF(-16.4+i*8.2,2.5,-6.6)) end end end
do local B = DAT("dai", DAI, -62, 80, 0, {{V(38,5.3,18),V(0,2.65,1)},{V(40,30,3.4),V(0,15,8)},{V(6,6,3.4),V(0,8,4.6)}}) for s = -1, 1, 2 do VC(V(2.2,7,9.6), B*CF(s*7.6,3.5,-11.6)) VC(V(10,3.6,1.6), B*CF(s*14.4,7,-7.4)) VC(V(1.6,3.8,14), B*CF(s*18.2,7,-1)) end DOC(V(13,5.3,8.4), B*CF(0,2.65,-12.2)) end
for i, q in {{84,82,210},{-94,-20,60},{-92,46,120},{94,-54,-60}} do DAT("cotco", COTCO, q[1], q[2], q[3], {{V(6.6,8,6.6),V(0,4,0)},{V(1.4,40,1.4),V(0,28,0)}}) end
-- lều quanh hai trại lính (tâm trại trống bán kính 28)
local L1, L2, L3 = LEU(VAILEU, VAILEU2), LEU(C3(104,48,47), C3(84,39,39)), LEU(VAILEU2, C3(92,84,72), true)
for i, q in {{-18.4,-78.8,{-150,-112,-68,-32,184}},{13.4,78.8,{28,62,98,146}}} do for j, a in q[3] do local x, z = q[1]+cos(rad(a))*36, q[2]+sin(rad(a))*36 local B = F*CF(x,0,z) if duong(B.Position) > 11 then local xoay = math.deg(math.atan2(x-q[1], z-q[2])) local kl = (i+j)%3+1 DAT("leu"..kl, ({L1,L2,L3})[kl], x, z, xoay, {{V(7.4,9,13.6),V(0,4.5,0)},{V(12.4,4.4,13.6),V(0,2.2,0)}}) end end end
-- bãi tập: cọc chém, hình nộm quay, bia tên, giá vũ khí
for i, q in {{-72,-22,70},{-80,-12,84},{-70,-4,100},{-84,-32,60}} do DAT("coctap", COCTAP, q[1], q[2], q[3]+90, {{V(3,8,3),V(0,4,0)}}) end
DAT("quay", QUAY, -68, 44, 30, {{V(2.4,9,2.4),V(0,4.5,0)}})
for i, z in {38,49,60} do DAT("biaten", BIATEN, 96, z, 90, {{V(6,8,3),V(0,4,0.4)}}) end
for i, q in {{35.6,-60.8,180},{52,-70,180},{-66,-42,60},{66,66,-30}} do DAT("giavk", GIAVK, q[1], q[2], q[3], {{V(11.6,7,2.4),V(0,3.5,0)}}) end
for i, q in {{-40,-62},{20,-62},{40,58},{-38,62}} do local B = DAT("chaulua", CHAULUA, q[1], q[2], i*40, {{V(3,5.4,3),V(0,2.7,0)}}) DEN(P0(nb, V(0.2,0.2,0.2), B*CF(0,7,0), S.toi, M.Slate, {trong=1,bong=false,va=false}), C3(255,170,104), 30, 0.8) end
for i, q in {{74,-72,1},{78,-75,2},{70,-74,3},{-50,-88,2},{-54,-84,1},{44,92,4},{49,88,3},{86,40,1},{-58,-50,3},{26,-82,4}} do local B = F*CF(q[1],0,q[2])*G(0,i*53,0) NB(nb, ({"thung","hom","bao","cui"})[q[3]], B, ({THUNG,HOM,BAO,CUI})[q[3]], {va=false}) VC(({V(3.2,4,3.2),V(3.4,3.4,3.4),V(5.4,2.4,4.6),V(6,3,4.4)})[q[3]], B*CF(0,1.7,0)) end
for _, q in {{-104,-34,84},{72,40,24},{-66,-90,200}} do if q[1] ~= 72 then DAT("xe", XE, q[1], q[2], q[3], {{V(11,4.4,7),V(0,2.2,0)}}) end end
-- tường thấp vỡ quanh sân, hở ở mọi lối vào
for i, q in {{-106,-2,90},{-108,68,84},{108,-30,-90},{108,52,-92},{106,78,-96},{72,102,180},{22,116,180},{-100,96,130}} do local B = F*CF(q[1],0,q[2])*G(0,q[3],0) local ok = true for _, x in {-12,0,12} do if duong((B*CF(x,0,0)).Position) < 5 then ok = false end end if ok then NB(nb, "raosan", B, RAO, {va=false}) VC(V(24,5,2.4), B*CF(-1,2.4,0)) else print("bỏ rào", i) end end
---------------------------------------------------------------- lò rèn: mái gỗ nghiêng, lò đá có ống khói, đe, bễ, bồn nước. Mặt mở -Z nhìn ra Phố Vòng
local function LOREN(m, B) local k = KHOI(m, B) k(30,0.6,20,0,0.05,2,S.chan,LM) k(30,12,1.8,0,6,11,S.tuong,LM) VACH(m, B*CF(0,0,11), 30, 12, 1.8, 2.7) k(30.6,0.8,2.4,0,12.2,11,S.sang,LM) k(1.8,12,12,14.2,6,5,S.tuong,LM) k(2.4,0.8,12.6,14.2,12.2,5,S.sang,LM)
	for _, x in {-14,-0.5,14} do k(1.3,15.4,1.3,x,7.7,-7,S.go,WD) k(2.2,1.8,2.2,x,0.8,-7,S.chan,LM) THANH(m, (B*CF(x,11.6,-7)).Position, (B*CF(x,14.8,-3.4)).Position, 0.7, S.go2, WD) k(1,1,20,x,14.4,2,S.go2,WD,G(6,0,0)) end k(30,1.1,1.1,0,15.6,-7,S.go,WD) THANH(m, (B*CF(-14,11,-7)).Position, (B*CF(-9.6,15.2,-7)).Position, 0.7, S.go2, WD)
	for i = 0, 9 do for j = 0, 2 do if not (i == 3 and j == 0) and not (i == 8 and j < 2) then k(3.1,0.45,8,-14+i*3.12,16.9-j*2.05+(j%2)*0.1,-6+j*7.2,DO(({S.dong,S.dong2,S.dong})[(i+j)%3+1],R(0.9,1.06)),M.Concrete,G(16,0,R(-1,1))) end end end
	-- lò
	k(9,4.4,7,-7.6,2.2,7,S.tuong,LM) k(9.8,0.8,7.8,-7.6,4.7,7,S.sang,LM) k(6.4,0.5,4.6,-7.6,5,6,S.toi,M.Slate) for s = -1, 1, 2 do k(1.4,6,6,-7.6+s*3.8,8,7.4,S.nga,LM) end HA.NON(m, B*CF(-7.6,10.6,7.4), 10, 7.6, 4.4, 4.4, 9, MAU(S.tuong,LM), LM) k(4.4,15,4.4,-7.6,26,7.4,S.tuong,LM) k(5.4,0.9,5.4,-7.6,33.4,7.4,S.sang,LM) for s = -1, 1, 2 do k(1.3,2.2,1.3,-7.6+s*1.4,34.8,7.4,S.nga,LM) end CUNG(m, B*CF(-7.6,0.6,3.3), 1.8, 2, 0.6, 0.8, 3, S.sang, LM) k(3.4,2.4,0.3,-7.6,1.4,3.5,S.toi,M.Slate)
	for i = 1, 14 do k(R(0.5,1.1),0.5,R(0.5,1),-7.6+R(-2.6,2.6),5.4,6+R(-1.8,1.8),S.toi,M.Slate,G(R(0,50),R(0,360),0)) end for i = 1, 8 do P0(m, V(R(0.4,0.8),0.3,R(0.4,0.7)), B*CF(-7.6+R(-1.8,1.8),5.65,5.8+R(-1.2,1.2))*G(R(0,40),R(0,360),0), C3(206,96,36), M.Neon, {bong=false}) end
	-- bễ da, đe trên gốc cây, bồn nước, giá kìm búa
	for i = 0, 3 do k(3.4-i*0.2,0.6,4.6-i*0.4,-0.6,3+i*0.62,7.4,i%2==0 and S.go2 or S.da,i%2==0 and WD or M.Fabric,G(8,0,0)) end k(0.5,0.5,5,-0.6,5.8,5,S.go,WD) for s = -1, 1, 2 do k(0.6,3,0.6,-0.6+s*1.5,1.5,8.6,S.go2,WD) end THANH(m, (B*CF(-2,3.6,7.2)).Position, (B*CF(-4,4.6,6.8)).Position, 0.6, S.thep2, ME)
	for i = 0, 2 do k(2.6,2.4,2.6*0.5774,-4.6,1.4,-1,S.go2,WD,G(0,60*i,0)) end k(1.4,1.2,1.2,-4.6,3,-1,S.thep2,ME) k(3.8,0.9,1.7,-4.6,3.9,-1,S.thep,ME) HA.NON(m, B*CF(-2.7,3.95,-1)*G(0,0,-90), 0.8, 1.4, 0, 0, 1.8, MAU(S.thep,ME), ME) THANH(m, (B*CF(-5.4,4.6,-1.4)).Position, (B*CF(-3.6,4.6,-0.4)).Position, 0.25, S.go, WD) k(0.7,0.7,1.1,-3.5,4.7,-0.4,S.thep2,ME)
	k(6.4,2.6,3,3.6,1.6,4.6,S.go,WP) k(5.6,0.3,2.3,3.6,2.8,4.6,C3(40,44,46),M.Marble) for _, x in {-2.4,2.4} do k(0.5,2.8,3.3,3.6+x,1.6,4.6,S.thep2,ME) end
	k(9,0.5,2.4,8,4,9.2,S.go,WD) for s = -1, 1, 2 do k(0.6,4,2,8+s*3.8,2,9.2,S.go2,WD) end for i = 0, 5 do k(0.3,R(2.4,4),0.3,4.8+i*1.4,8.4,9.9,S.thep2,ME) k(i%2==0 and 1.3 or 0.5,0.7,0.5,4.8+i*1.4,6.8,9.8,S.thep,ME) end k(9.4,0.4,0.5,8,10,9.9,S.go2,WD) for i = 0, 2 do k(0.55,0.16,5,6+i*1.5,4.4,9.2,S.thep,ME,G(0,80+i*9,0)) end
end
do local d for _, e in BC.diem do if e.loai == "LoRen" and e.x == 186 then d = e end end local p = V(d.x,0,d.z) local B = CFrame.lookAt(p, p+V(-0.499,0,0.867))*CF(0,0,8) NB(nb, "loren", B, LOREN, {va=false,k=2})
	VC(V(30,13,2), B*CF(0,6.5,11)) VC(V(2,13,12.4), B*CF(14.2,6.5,5)) VC(V(9.6,34,7.6), B*CF(-7.6,17,7.2)) for _, x in {-14,-0.5,14} do VC(V(1.6,15,1.6), B*CF(x,7.5,-7)) end VC(V(3.4,5,2.6), B*CF(-4.4,2.5,-1)) VC(V(6.4,3.2,3), B*CF(3.6,1.6,4.6)) VC(V(3.6,5,5), B*CF(-0.6,2.5,7.4)) VC(V(9,5,3), B*CF(8,2.5,9.2)) VC(V(31,0.6,21), B*CF(0,15.4,1.4)*G(16,0,0))
	DEN(P0(nb, V(0.2,0.2,0.2), B*CF(-7.6,8,1.4), S.toi, M.Slate, {trong=1,bong=false,va=false}), C3(255,160,92), 34, 1)
	NB(nb, "giavk", B*CF(20,0,2)*G(0,-90,0), GIAVK, {va=false}) VC(V(2.4,7,11.6), B*CF(20,3.5,2)) for i, q in {{-19,6,THUNG,"thung"},{-19,1.6,HOM,"hom"},{-20,-5,CUI,"cui"}} do NB(nb, q[4], B*CF(q[1],0,q[2])*G(0,i*30,0), q[3], {va=false}) VC(V(4,3.4,4), B*CF(q[1],1.7,q[2])) end end
local function KHONGCHAN() for _, p in g:GetDescendants() do if p:IsA("BasePart") and p.Parent ~= chan then p.CanCollide = false p.CanTouch = false p.CanQuery = false if p.Size.Magnitude < 9 then p.CastShadow = false end end end end
KHONGCHAN() XONG(g, 90) KHONGCHAN()
local t, n = 0, 0 for _, p in g:GetDescendants() do if p:IsA("PartOperation") then t += p.TriangleCount n += 1 end end print("tam giác", t, "khối ghép", n)
