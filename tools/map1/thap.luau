-- THÁP CHUÔNG GÃY giữa thành, bản chi tiết: thân tháp nứt đôi vào trong được, cầu thang xoắn sáu vế lên sân nóc cao 198,
-- gian thờ phía bắc vỡ mái, xác nửa trên đổ vắt qua phố phía tây ôm lấy bậc thang, sân nền tháp. Bóng xa: thap-xa.luau nằm chìm trong vách
-- Hình không chặn; chặn bằng khối trong VaCham (vách, cầu thang, sàn, lan can)
local g0 = MOI("Thap") NGAU = Random.new(198)
local function THUMUC(ten) local f = Instance.new("Folder") f.Name = ten f.Parent = g0 return f end
local chan, nb = THUMUC("VaCham"), THUMUC("NhanBan")
local g = NHOM("Than", g0)
local function NB(cha, ten, cf, dung, tc) local t = HA.GOP(cha, ten, cf, dung, tc) for _, p in t do p.Name = ten end return t end
local function VC(s, cf, lop) return P0(chan, s, cf, C3(90,90,90), M.Slate, {trong=1,bong=false,lop=lop}) end
--@chep pho-cong.luau | local WG, NHE = | -------
S.tuong, S.bong = DO(S.tuong,0.9), DO(S.bong,0.9)
local Y0, CX, CZ = 39, 0, -32
local C0 = CF(CX,0,CZ)
local function MAT(f) return C0*G(0,90*f,0) end -- khung mặt: 0 bắc, 1 tây, 2 nam, 3 đông; -Z ra ngoài
local W, D = 78, 5 -- ngang ngoài, dày vách
local CAONOC = 198
---------------------------------------------------------------- thân tháp ba tầng, trụ góc giật cấp
local function KHUNGNHON(m, B, w, h, z) -- mái nhọn đá trên cửa, có lá đá
	for s = -1, 1, 2 do local a, b = (B*CF(s*w,0,z)).Position, (B*CF(0,h,z)).Position THANH(m, a, b, {1.5,1.6}, S.sang, LM) for k = 1, 5 do local p = a:Lerp(b,k/6) P(m, V(1.1,1.7,1.1), CF(p)*B.Rotation*CF(s*0.8,1,0)*G(0,0,45-s*14), S.nga, LM, NHE) end end NHON(m, B*CF(0,h-1,z), 2.2, 12, true) end
local function TANG1(m, B, cua) -- cao 42 tới 76
	if cua then local w, ch, vu = 10, 13, 15
		TLO(m, B*CF(0,0,-(W/2-D/2)), W-2*D, 34, D, {w=w,tren=(function() local f = ARC(w,vu) return function(u) return ch+f(u) end end)()}, 12, S.tuong, LM)
		for i = 0, 3 do CUNG(m, B*CF(0,ch,-W/2-0.4-i*1.3), w+i*1.5, vu+i*1.9, 1.6, 1.9, 9, i%2 == 0 and S.sang or S.nga, LM) for s = -1, 1, 2 do P(m, V(1.6,ch,1.8), B*CF(s*(w+0.8+i*1.5),ch/2,-W/2-0.4-i*1.3), i%2 == 0 and S.nga or S.tuong, LM) COT(m, B*CF(s*(w+0.2+i*1.5),1.6,-W/2-1.5-i*1.3), 1, ch-2.6, S.sang, MB) P(m, V(1.9,1.2,2.2), B*CF(s*(w+0.6+i*1.5),ch,-W/2-0.8-i*1.3), S.sang, LM) P(m, V(1.8,1.8,2), B*CF(s*(w+0.6+i*1.5),0.9,-W/2-0.9-i*1.3), S.chan, LM) end end
		KHUNGNHON(m, B, 17, 38, -W/2-4.4) VACH(m, B*CF(0,0,-(W/2-D/2)), W-2*D, 34, D, 4.2, 0, function(y) return y < ch and w+7 or y < ch+vu+7 and (w+7)*math.sqrt(math.max(0,1-((y-ch)/(vu+7))^1.7)) or nil end)
		for s = -1, 1, 2 do HOC(m, B*CF(s*22.6,8,-W/2-0.1), 4.6, 17) end
	else for s = -1, 1, 2 do CUASO(m, B*CF(s*17,0,-(W/2-D/2)), 34, 34, D, {vach=true,w=6.4,be=9,chan=17,vuon=11,k=1.4,ho=1,n=8,v=7}) end end end
local function TANG2(m, B, q) for s = -1, 1, 2 do local o = table.clone(q) o.w, o.be, o.chan, o.vuon, o.k, o.n, o.v, o.vach = 6, 6, 22, 11, 1.4, 8, 7, true CUASO(m, B*CF(s*17,0,-(W/2-D/2)), 34, 42, D, o) end end -- 78 tới 120
local function TRUGOC(m, B, y0, ds, be) for s = -1, 1, 2 do TRU(m, B*CF(s*(W/2-be/2+1.4),y0,-W/2), be, ds) end end
-- đế ba bậc thấp quanh tháp
for i = 0, 2 do local w = 104-i*5 P(g, V(w,1.02,w), C0*CF(0,Y0+0.5+i,0), i == 1 and S.nga or S.chan, LM) end VC(V(104,1,104), C0*CF(0,Y0+0.5,0)) VC(V(99,1,99), C0*CF(0,Y0+1.5,0)) VC(V(94,1,94), C0*CF(0,Y0+2.5,0))
for i = -3, 3 do for j = -3, 3 do if (i*5+j*3)%7 ~= 0 then P(g, V(9.3,0.3,9.3), C0*CF(i*9.6,42.05,j*9.6)*G(R(-0.3,0.3),0,R(-0.3,0.3)), C3(110,102,90), M.Slate, NHE) end end end
for f = 0, 3 do local F = MAT(f)
	NB(nb, f%2 == 0 and "tang1cua" or "tang1", F*CF(0,42,0), function(m, B) TANG1(m, B, f%2 == 0) end, {va=false})
	NB(nb, "chan1", F, function(m, B) for s = -1, 1, 2 do P(m, V(25,5,7), B*CF(s*28,44,-W/2-2), S.chan, LM) P(m, V(25,3,3.6), B*CF(s*28,48,-W/2-1.6), S.sang, LM, WG) end
		P(m, V(W+7,1.4,6.4), B*CF(0,77,-W/2+0.6), S.sang, LM) P(m, V(W+4.6,1.2,5), B*CF(0,75.8,-W/2+0.8), S.bong, LM) P(m, V(W+5.4,1.2,5.4), B*CF(0,120.6,-W/2+0.6), S.sang, LM) P(m, V(W+3.6,1,4.4), B*CF(0,119.6,-W/2+0.8), S.bong, LM)
		local n = 13 for i = 0, n-1 do local x = -36+i*6 P(m, V(1.8,2.6,2), B*CF(x,73.9,-W/2-1), S.nga, LM) end end, {va=false})
	NB(nb, f == 2 and "tang2ho" or "tang2", F*CF(0,78,0), function(m, B) TANG2(m, B, {ho=f == 2 and 1 or 2}) end, {va=false})
	NB(nb, "trugoc1", F*CF(0,42,0), function(m, B) TRUGOC(m, B, 0, {{0,30,8.4},{30,58,6},{58,77,3.8}}, 7) for s = -1, 1, 2 do HOC(m, B*CF(s*(W/2-2),64,-W/2-5.9-0.1), 4, 13) end end, {va=false}) end
-- nền sàn lõi góc cho kín chỗ hai mặt gặp nhau
for sx = -1, 1, 2 do for sz = -1, 1, 2 do P(g, V(D,78.4,D), C0*CF(sx*(W/2-D/2),42+39.2,sz*(W/2-D/2)), S.tuong, LM) end end
task.wait()
-- tầng ba 121 tới 198: hai mặt đông tây hai cửa cao; hai mặt nam bắc nứt toác ở giữa
local function COTVO(m, B, x, w, y0, h, d, mau) P(m, V(w+0.03,h,d or D), B*CF(x,y0+h/2,0), mau or S.tuong, LM) if (x*3)//1%2 == 0 then P(m, V(w*0.8,1.5,(d or D)*0.8), B*CF(x,y0+h+0.2,0)*G(R(-9,9),R(-14,14),R(-10,10)), S.nga, LM) end end
local function KHENUT(y) -- mép khe nứt theo cao độ, tính từ tim mặt nam: trái (tây), phải (đông)
	local t = math.clamp((y-150)/60,0,1) return 1.5-1.4*t-1.6*math.sin(y*0.31)*t^0.5-t*2.4, 1.5+2.4*t+1.5*math.sin(y*0.43+1)*t^0.5+t*5 end
for _, f in {1,3} do local B = MAT(f)*CF(0,121.2,-(W/2-D/2)) NB(nb, "tang3", B, function(m, X) for s = -1, 1, 2 do CUASO(m, X*CF(s*17,0,0), 34, 77, D, {vach=true,w=5.6,be=10,chan=48,vuon=12,k=1.3,ho=2,n=8,v=7}) end end, {va=false}) end
for _, f in {0,2} do local B = MAT(f)*CF(0,0,-(W/2-D/2)) local hd = f == 2 and 1 or -1 -- hd: +x của khung chỉ về tây (nam) hay đông (bắc)
	for s = -1, 1, 2 do CUASO(g, B*CF(s*21,121.2,0), 26, 77, D, {vach=true,w=4.6,x=s*2,be=10,chan=46,vuon=11,k=1.2,ho=s == hd and 2 or 3,n=7,v=6}) end
	P(g, V(16,29,D), B*CF(0,135.7,0), S.tuong, LM)
	for i = 0, 11 do local y0 = 150.2+i*4 local a, b = KHENUT(y0+2) -- a mép tây, b mép đông (tọa độ thế giới)
		for _, q in {{-8,a},{b,8}} do local l = q[2]-q[1] if l > 0.3 then local x = (q[1]+q[2])/2 P(g, V(l,4.02,D-(i%2)*0.2), CF(CX+x,y0+2,(B*CF(0,0,0)).Position.Z), i%3 == 0 and DO(S.tuong,0.93) or S.tuong, LM) end end end
	for k = 1, 9 do local y = 122+k*3.1 local x = 1.5+math.sin(k*1.7)*1.4 local x2 = 1.5+math.sin((k+1)*1.7)*1.4 THANH(g, V(CX+x,y,(B*CF(0,0,-D/2-0.02)).Position.Z), V(CX+x2,y+3.1,(B*CF(0,0,-D/2-0.02)).Position.Z), {0.3+k*0.12,0.3}, S.toi, M.Slate, NHE) end -- vết nứt chạy xuống
	for i, y in {158,171,186} do THANH(g, V(CX-9,y,(B*CF(0,0,-D/2-0.3)).Position.Z), V(CX+13,y+(i%2*2-1)*2.4,(B*CF(0,0,-D/2-0.3)).Position.Z), {1.1,0.6}, S.thep2, ME) end end -- đai sắt néo hai nửa
for f = 0, 3 do NB(nb, "trugoc3", MAT(f)*CF(0,121.2,0), function(m, B) TRUGOC(m, B, 0, {{0,34,3.8},{34,60,2.6},{60,74,1.6}}, 6) end, {va=false}) end
for sx = -1, 1, 2 do for sz = -1, 1, 2 do P(g, V(D,77.4,D), C0*CF(sx*(W/2-D/2),121.2+38.4,sz*(W/2-D/2)), S.tuong, LM) end end
for _, f in {1,3} do P(g, V(W+5,1.4,6), MAT(f)*CF(0,198.4,-W/2+0.8), S.sang, LM) P(g, V(W+3.4,1.1,5), MAT(f)*CF(0,197.2,-W/2+1), S.bong, LM) end
for _, f in {0,2} do local z = (MAT(f)*CF(0,0,-W/2+0.8)).Position.Z for _, q in {{-41.5,-7},{10,41.5}} do P(g, V(q[2]-q[1],1.4,6), CF(CX+(q[1]+q[2])/2,198.4,z), S.sang, LM) P(g, V(q[2]-q[1],1.1,5), CF(CX+(q[1]+q[2])/2,197.2,z), S.bong, LM) end end
task.wait()
---------------------------------------------------------------- cầu thang xoắn: sáu vế, mỗi vế dài 48 lên 26, chiếu nghỉ 10 x 10 ở góc
local TR, RT = 34, 10 -- nửa lòng tháp, rộng thang
local GOCT = {{-1,1},{-1,-1},{1,-1},{1,1}} -- tây nam, tây bắc, đông bắc, đông nam (z+ là nam)
for v = 0, 5 do local a, b = GOCT[v%4+1], GOCT[(v+1)%4+1] local y = 42+v*26 local k = TR-RT/2
	local pa, pb = V(CX+a[1]*k,y,CZ+a[2]*k), V(CX+b[1]*k,y,CZ+b[2]*k) local u = (pb-pa).Unit local B = CFrame.lookAt(pa+u*RT/2, pa+u*RT) local L = (pb-pa).Magnitude-RT -- -Z đi lên
	local trong = (B:VectorToObjectSpace(V(CX,y,CZ)-pa)).X > 0 and 1 or -1 -- phía lòng tháp
	NB(nb, "thang"..trong, B, function(m, X) for i = 1, 24 do local h = i*26/24 local r = L/24 P(m, V(RT-(i%3)*0.1,1.5,r+0.7), X*CF((i%3-1)*0.05,h-0.7,-(i-0.5)*r), DO(S.nga,0.82+(i*7%5)*0.05), LM) end
		for i = 0, 3 do local z = -(i+0.5)*L/4 local h = (i+0.5)*26/4 P(m, V(RT,1.3,2), X*CF(0,h-2.6,z), S.sang, LM) P(m, V(1.6,4.6,2), X*CF(-trong*(RT/2-0.8),h-5.4,z), S.nga, LM) P(m, V(RT-3,3.2,1.8), X*CF(-trong*1.4,h-4.6,z)*G(0,trong*-90,0)*G(0,180,0), S.nga, LM, {lop="WedgePart"}) end
		P(m, V(RT-0.4,1.6,math.sqrt(L*L+26*26)), X*CF(0,11.4,-L/2)*CFrame.Angles(math.atan2(26,L),0,0), S.bong, LM)
		for i = 0, 11 do if i ~= 4 and i ~= 5 and i ~= 9 then local z, h = -(i+0.5)*L/12, (i+0.5)*26/12 P(m, V(0.9,3.4,1), X*CF(trong*(RT/2-0.5),h+1.6,z), S.nga, LM) P(m, V(1.3,0.7,L/12+0.3), X*CF(trong*(RT/2-0.5),h+3.4,z)*CFrame.Angles(math.atan2(26,L),0,0), S.sang, LM) end end end, {va=false})
	-- mặt dốc mỏng để đi, không vấp bậc
	local xi, goc = math.sqrt(L*L+26*26), math.atan2(26,L) VC(V(RT,1,xi+0.6), B*CF(0,13,-L/2)*CFrame.Angles(goc,0,0)*CF(0,-0.42,0)) for _, q in {{0,4},{6,3},{10,2}} do local z = (q[1]+q[2]/2)/12 VC(V(0.8,3.6,xi*q[2]/12), B*CF(trong*(RT/2-0.4),26*z+1.8,-L*z)*CFrame.Angles(goc,0,0)) end
	-- chiếu nghỉ đầu vế trên
	if v < 5 then local X = CF(pb.X,y+26,pb.Z) P(g, V(RT+0.6,1.6,RT+0.6), X*CF(0,-0.8,0), S.nga, LM) P(g, V(RT-1,1.4,RT-1), X*CF(0,-2.2,0), S.bong, LM) VC(V(RT,1.2,RT), X*CF(0,-0.6,0)) HA.NON(g, X*CF(-b[1]*2,-2.8,-b[2]*2)*CF(b[1]*4,0,b[2]*4)*G(180,0,0), 7, 7, 1, 1, 8, MAU(S.nga,LM), LM) end
	if v < 5 then local q = V(CX+b[1]*(TR-1.2),y+26+6,CZ+b[2]*(TR-1.2)) HA.LONG(nb, CF(q), 1.3, {34,1}) end end
for sx = -1, 1, 2 do P(g, V(9.6,0.5,9.6), CF(CX+sx*29,42.2,CZ+29), S.nga, LM, NHE) end
---------------------------------------------------------------- sàn nóc cao 198: hở ô cầu thang x 2..34, z bắc
local function SAN(x1, x2, z1, z2) local n, k = math.max(1,math.floor((x2-x1)/8.5+0.5)), math.max(1,math.floor((z2-z1)/8.5+0.5)) for i = 1, n do for j = 1, k do local a, b = (x2-x1)/n, (z2-z1)/k P(g, V(a-0.12,1.2,b-0.12), CF(CX+x1+(i-0.5)*a,197.45+R(-0.03,0.03),CZ+z1+(j-0.5)*b), DO(S.nga,R(0.8,0.95)), M.Slate) end end
	P(g, V(x2-x1,1.4,z2-z1), CF(CX+(x1+x2)/2,196.3,CZ+(z1+z2)/2), S.bong, LM) VC(V(x2-x1,2,z2-z1), CF(CX+(x1+x2)/2,197,CZ+(z1+z2)/2)) end
SAN(-34,34,-24,34) SAN(-34,2,-34,-24) SAN(24,34,-34,-24)
for i = -2, 2 do if i == 1 then P(g, V(2.4,3.6,57.5), CF(CX+13.4,194,CZ+5.25), S.go2, WD) else P(g, V(2.4,3.6,68), CF(CX+i*13.4,194,CZ), S.go2, WD) end end --[[ dầm i = 1 dừng trước lỗ cầu thang, không thì chắn ngang đầu thang ]] for _, z in {-23,-8,8,24} do CUNG(g, CF(CX,176,CZ+z), 32, 17, 1.6, 2.2, 9, S.nga, LM) for s = -1, 1, 2 do P(g, V(2.4,2,3), CF(CX+s*33,175.4,CZ+z), S.sang, LM) end end
-- lan can quanh ô cầu thang
P(g, V(22,4,1.2), CF(CX+13,200,CZ-23.4), S.tuong, LM) P(g, V(23,0.8,2), CF(CX+13,202.2,CZ-23.4), S.sang, LM) P(g, V(1.2,4,10), CF(CX+1.4,200,CZ-29), S.tuong, LM) P(g, V(2,0.8,10.6), CF(CX+1.4,202.2,CZ-29), S.sang, LM) VC(V(23,5,1.4), CF(CX+13,200.4,CZ-23.4)) VC(V(1.4,5,10), CF(CX+1.4,200.4,CZ-29))
task.wait()
---------------------------------------------------------------- nửa tây còn vươn tới đỉnh: ba vách ôm sân nóc như hậu cảnh sân khấu
do local B = MAT(1)*CF(0,199,-(W/2-D/2)) for s = -1, 1, 2 do CUASO(g, B*CF(s*17,0,0), 34, 88, 4.4, {vach=true,w=6,be=11,chan=52,vuon=15,k=1.4,ho=1,n=8,v=8}) end
	NB(nb, "trugoc4", MAT(1)*CF(0,199,0), function(m, X) TRUGOC(m, X, 0, {{0,40,3},{40,74,1.8}}, 6) TRU(m, X*CF(0,0,-W/2), 5, {{0,50,2.6},{50,80,1.4}}) end, {va=false})
	for _, sz in {-1,1} do local z = CZ+sz*(W/2-2.2) for i = 1, 12 do local x = -39+(i-0.5)*2.8 local h = i < 6 and 88 or i < 8 and 88-(i-5)*9 or math.max(8, 66-(i-8)*13+R(-3,3)) -- vách bên gãy bậc về phía khe
			local cua = i >= 3 and i <= 5 if cua then local c = ({44,49,44})[i-2] P(g, V(2.83,14,4.2), CF(CX+x,206,z), S.tuong, LM) P(g, V(2.83,h-14-c,4.2), CF(CX+x,199+14+c+(h-14-c)/2,z), S.tuong, LM) else P(g, V(2.83,h,4.4-(i%2)*0.15), CF(CX+x,199+h/2,z), DO(S.tuong,0.96+(i%2)*0.05), LM) end
			if i > 5 then P(g, V(2.4,1.6,3.6), CF(CX+x,199.2+h,z)*G(R(-9,9),R(-14,14),R(-10,10)), S.nga, LM) end end
		CUNG(g, CF(CX-28,255,z), 4.2, 8, 1.2, 5, 5, S.sang, LM) for s = -1, 1, 2 do P(g, V(1.1,42,5), CF(CX-28+s*4.6,234,z), S.sang, LM) end P(g, V(0.7,46,1), CF(CX-28,236,z), S.nga, LM) P(g, V(10.4,0.8,5.8), CF(CX-28,213,z), S.sang, LM)
		VC(V(34,86,4.4), CF(CX-22,242,z)) TRU(g, CF(CX-37,199,CZ+sz*W/2)*G(0,sz > 0 and 180 or 0,0), 5, {{0,40,2.8},{40,74,1.6}}) end
	-- gờ và vành răng, lầu chuông, chóp còn sót
	P(g, V(8.4,1.5,W+6), CF(CX-37,287.6,CZ), S.sang, LM) P(g, V(7,1.3,W+4), CF(CX-37,286.2,CZ), S.bong, LM) for _, sz in {-1,1} do P(g, V(16,1.5,8), CF(CX-32,287.6,CZ+sz*(W/2-1.4)), S.sang, LM) P(g, V(15,1.3,6.6), CF(CX-32,286.2,CZ+sz*(W/2-1.6)), S.bong, LM) NHON(g, CF(CX-37,288,CZ+sz*37), 6, 40, true, true) end
	for i = -4, 4 do if i ~= 3 then P(g, V(3,5+(i%2)*3,5), CF(CX-37,290.5+(i%2)*1.5,CZ+i*7), S.tuong, LM) end end
	-- lầu nhỏ nhô trên vách tây, chống bằng sườn đá
	local X = CF(CX-31,0,CZ) for _, z in {-15,-5,5,15} do THANH(g, V(CX-34,262,CZ+z), V(CX-20,285,CZ+z), {2,2.4}, S.nga, LM) end P(g, V(26,3,42), X*CF(4,287,0), S.nga, LM) P(g, V(27.4,1,43.4), X*CF(4,288.8,0), S.sang, LM)
	for f = 0, 3 do local n = f%2 == 0 local w, sau = n and 20 or 34, n and 17 or 10 local F = X*CF(3,289,0)*G(0,90*f,0)*CF(0,0,-sau+1) local k = n and 1 or 2 for i = 1, k do CUASO(g, F*CF((i-(k+1)/2)*w/k,0,0), w/k, 36, 2, {w=4.4,be=4,chan=20,vuon=9,k=1,ho=f == 3 and 3 or 2,n=6,v=6}) end P(g, V(w+3,1.2,4), F*CF(0,36.6,0.4), S.sang, LM) P(g, V(w+2,1,3.4), F*CF(0,35.5,0.4), S.bong, LM) end
	for sx = -1, 1, 2 do for sz = -1, 1, 2 do P(g, V(3,38,3), X*CF(3+sx*9.8,308,sz*16.8), S.nga, LM) NHON(g, X*CF(3+sx*9.8,327,sz*16.8), 2.8, 20, true) end end
	for s = -1, 1, 2 do TAMG(g, X*CF(3,326,0)*G(0,90,0)*CF(0,0,s*9), 16, 24, 2, S.tuong, LM) end THAP4(g, X*CF(3,326,0), 17, 60, S.dong, M.Concrete) for i = 0, 3 do THANH(g, (X*CF(3,326,0)*G(0,45+90*i,0)*CF(0,0,-12)).Position, (X*CF(3,386,0)).Position, 0.8, S.dong2, ME) end P(g, V(0.6,14,0.6), X*CF(3,391,0), S.vang2, ME) P(g, V(0.5,0.6,5), X*CF(3,394,0)*G(0,0,12), S.vang2, ME)
	VC(V(4.4,88,W), CF(CX-36.8,243,CZ)) end
-- nửa đông: tường vỡ ôm sân nóc, góc đông nam còn cao, thấp nhất 7 để không rơi mà vẫn nhìn ra thành
do
	local function DAY(ps, f) local n = #ps local w = 4 for i, h in ps do local cf, xoay = f(i) P(g, V(w+0.03,h,4.4-(i%2)*0.2), cf*CF(0,199+h/2,0), DO(S.tuong,0.95+(i%2)*0.06), LM) P(g, V(w*0.86,1.5,3.8), cf*CF(0,199.2+h,0)*G(R(-8,8),R(-12,12),R(-9,9)), S.nga, LM) VC(V(w,h+0.4,4.4), cf*CF(0,199+h/2,0)) end end
	DAY({7,8.6,7.6,11,9,16,27,46}, function(i) return CF(CX+10+(i-0.5)*4,0,CZ+36.8) end) -- nam, từ khe ra góc đông nam
	DAY({7,9.4,8,12,19,24,34}, function(i) return CF(CX+12+(i-0.5)*4,0,CZ-36.8) end) -- bắc
	DAY({40,26,17,12,8,7,9.6,7.4,7,8.8,7.2,10,8,13,18,29,38,52}, function(i) return CF(CX+36.8,0,CZ-36+(i-0.5)*4)*G(0,90,0) end)
	for i, q in {{36.8,36.8,58},{36.8,-36.8,43}} do P(g, V(6,q[3],6), CF(CX+q[1],199+q[3]/2,CZ+q[2]), S.nga, LM) P(g, V(7,1,7), CF(CX+q[1],199+q[3]*0.62,CZ+q[2]), S.sang, LM) for k = 1, 3 do P(g, V(R(2,3.4),R(2,5),R(2,3.4)), CF(CX+q[1]+R(-1.6,1.6),199.6+q[3],CZ+q[2]+R(-1.6,1.6))*G(R(-9,9),R(0,90),R(-9,9)), S.nga, LM) end end
	end
VC(V(20,5,3), CF(CX+1,200.5,CZ+37.2)) VC(V(24,5,3), CF(CX+2,200.5,CZ-37.2)) VC(V(17,40,3), CF(CX+2.6,176,CZ+37.4)) VC(V(17,40,3), CF(CX+2.6,176,CZ-37.4)) -- chặn hai đầu khe
for _, z in {-1,1} do for i = 1, 6 do P(g, V(R(2.4,4),R(3,5.4),R(2.6,3.6)), CF(CX-6+i*2.9,200.4,CZ+z*36.4)*G(R(-14,14),R(0,90),R(-14,14)), DO(S.tuong,R(0.88,1.05)), LM) end end
-- chuông lớn ở sân nóc: rơi khỏi giá, nằm nghiêng tựa vào khe nam (0,-7)
do local m = NHOM("Chuong", g0) local X = CF(0,199.6,-6)*G(0,24,0)*G(-26,0,6) local d1, d2, d3 = C3(98,91,77), C3(68,64,57), C3(116,102,76)
	local pr = {} for i, q in {{13.4,0},{12.6,1.1},{10.7,3.8},{9.3,7.8},{8.5,12.6},{8.1,17},{7,20},{4.6,22},{1.4,22.9}} do pr[i] = {q[1]*0.56,q[2]*0.56} end HA.VO(m, X, pr, 14, -77, 261, 0.6, 1, d1, ME)
	for _, q in {{13.55,0,0.9,d3},{11.05,3.4,0.5,d2},{9.15,9,1,d3},{8.35,16.4,0.6,d3}} do HA.VO(m, X, {{q[1]*0.56+0.1,q[2]*0.56},{q[1]*0.56,(q[2]+q[3])*0.56}}, 14, -77, 261, 0.5, 1, q[4], ME) end
	P(m, V(1.2,2.4,1.2), X*CF(0,13.6,0), d2, ME) for i = 1, 7 do P(m, V(R(2,3.4),1.2,R(2,3)), CF(R(-8,8),198.5,-6+R(-7,3))*G(R(-10,10),R(0,360),R(-10,10)), DO(S.tuong,R(0.85,1)), LM) end VC(V(12,12,13), CF(0,204,-5))
	-- giá treo gãy: hai cột gỗ nghiêng, xích
	for s = -1, 1, 2 do THANH(m, V(s*11,198,3), V(s*8,224,-1), 2, S.go2, WD) THANH(m, V(s*11,198,-12), V(s*8.4,221,-3), 1.6, S.go2, WD) VC(V(2.4,14,3), CF(s*10.6,205,1.6)) end THANH(m, V(-11,223,-1.4), V(5,225,-1.6), 2.2, S.go, WD) THANH(m, V(-3,223,-1.6), V(-2,211.6,-4), {0.8,0.3}, S.thep2, ME) end
---------------------------------------------------------------- va chạm thân tháp: bốn vách, chừa cửa nam và cửa bắc
for _, s in {-1,1} do VC(V(D,156,W), CF(CX+s*(W/2-D/2),120,CZ)) for _, z in {-1,1} do VC(V(W/2-10,34,D+2), CF(CX+s*(W/4+5),59,CZ+z*(W/2-D/2))) VC(V(W/2-9,82,D), CF(CX+s*(W/4+4.5),117,CZ+z*(W/2-D/2))) VC(V(8,14,7), CF(CX+s*(W/2-1),49,CZ+z*(W/2+4))) end end
for _, z in {-1,1} do VC(V(20,86,D), CF(CX,113,CZ+z*(W/2-D/2))) end for _, sx in {-1,1} do for _, z in {-1,1} do VC(V(8,14,7), CF(CX+sx*(W/2+4),49,CZ+z*(W/2-2))*G(0,90,0)) end end
-- lòng tháp: tượng quỳ, đống đổ dưới giếng, đèn
for i = 1, 26 do local a, d = R(0,2*pi), math.sqrt(R(0,1))*8 local s = R(1.4,4)*(1.2-d*0.08) P(g, V(s*R(0.9,1.6),s*R(0.5,0.9),s), CF(CX+4+cos(a)*d,42.2+s*0.2+math.max(0,2.6-d*0.4),CZ+2+sin(a)*d)*G(R(-24,24),R(0,360),R(-24,24)), DO(S.tuong,R(0.82,1)), LM) end for i = 1, 4 do THANH(g, V(CX+R(-6,12),42.4,CZ+R(-6,9)), V(CX+4+R(-4,4),48+R(0,6),CZ+2+R(-4,4)), 1.4, S.go2, WD) end VC(V(11,4,11), CF(CX+4,44,CZ+2))
for _, q in {{0,54,20,60,0.7},{0,100,0,60,0.8},{0,150,0,60,0.8},{4,186,-6,46,0.6},{-14,214,0,50,0.45}} do DEN(P0(nb, V(0.2,0.2,0.2), CF(CX+q[1],q[2],CZ+q[3]), S.toi, M.Slate, {trong=1,bong=false,va=false}), C3(214,202,190), q[4], q[5]) end
task.wait()
---------------------------------------------------------------- gian thờ phía bắc: sáu nhịp, hai nhịp sát tháp còn mái, còn lại chỉ còn sườn
local ZB, NH, LN = -71, 6, 18 -- mép bắc tháp, số nhịp, dài một nhịp
local function NHIPTHO(m, B, vo) -- gốc giữa nhịp trên mặt ngoài vách, -Z ra ngoài
	CUASO(m, B, LN, vo and 40 or 56, 3.4, {vach=true,w=5.2,be=8,chan=vo and 24 or 30,vuon=vo and 9 or 13,k=1.2,ho=vo and 3 or 1,n=8,v=7}) P(m, V(LN,5,2.4), B*CF(0,2.5,-2.4), S.chan, LM) P(m, V(LN,1.6,1.8), B*CF(0,5.6,-2.2), S.sang, LM, WG)
	if not vo then P(m, V(LN,1.2,5.4), B*CF(0,56.4,-0.4), S.sang, LM) P(m, V(LN,1,4.6), B*CF(0,55.4,-0.4), S.bong, LM) for i = -1, 1 do P(m, V(3.2,3.6,1.6), B*CF(i*6,58.6,-2), S.nga, LM) end else for i = 1, 6 do local h = ({9,5,2.4,1,4,7})[i] P(m, V(3,h,3.3), B*CF(-10.5+i*3,40+h/2,0), S.tuong, LM) P(m, V(2.6,1.2,2.8), B*CF(-10.5+i*3,40.2+h,0)*G(R(-8,8),R(-12,12),R(-8,8)), S.nga, LM) end end end
local function TRUTHO(m, B) TRU(m, B, 4, {{0,18,7},{18,38,4.6},{38,52,2.4}}) P(m, V(3.4,38,3.4), B*CF(0,19,-13), S.nga, LM) P(m, V(4.6,3,4.6), B*CF(0,1.5,-13), S.chan, LM) NHON(m, B*CF(0,38,-13), 3.2, 16, true) local p = nil for k = 0, 5 do local t = k/5 local q = (B*CF(0,36+t*13+sin(t*pi)*2.4,-12+t*11)).Position if p then THANH(m, p, q+(q-p).Unit*0.3, {1.6,2}, S.nga, LM) end p = q end end
for s = -1, 1, 2 do for i = 0, NH-1 do local B = CF(CX+s*33,41,ZB-LN*(i+0.5))*G(0,s*-90,0) local vo = (i == 3 and s == 1) or (i == 4 and s == -1) or (i == 2 and s == 1) NB(nb, vo and "nhipthovo" or "nhiptho", B, function(m, X) NHIPTHO(m, X, vo) end, {va=false})
		if i > 0 then NB(nb, "trutho", B*CF(s*LN/2*-1,0,-1.4), TRUTHO, {va=false}) VC(V(4.4,30,16), B*CF(s*LN/2*-1,15,-8)) end end VC(V(4,58,LN*NH), CF(CX+s*33,69,ZB-LN*NH/2)) end
P(g, V(70,2,LN*NH+4), CF(CX,40,ZB-LN*NH/2), S.chan, LM) VC(V(70,2,LN*NH+4), CF(CX,40,ZB-LN*NH/2)) for i = 0, 1 do VC(V(24,1,5), CF(CX,39.5+i*0+0.1,ZB-LN*NH-3.4)) end P(g, V(24,1,5), CF(CX,39.6,ZB-LN*NH-3.6), S.nga, LM)
for i = -3, 3 do for j = 0, 10 do if (i*3+j*5)%6 ~= 0 then P(g, V(8.7,0.3,9.4), CF(CX+i*9,41.04,ZB-5-j*9.8)*G(R(-0.3,0.3),0,R(-0.3,0.3)), C3(110,102,90), M.Slate, NHE) end end end
-- hai hàng cột chụm, vòm ngang
local function COTTHO(m, B, h) P(m, V(5.4,2,5.4), B*CF(0,1,0), S.chan, LM) P(m, V(4.6,0.8,4.6), B*CF(0,2.4,0), S.sang, LM) for i = 0, 1 do P(m, V(3.2,h,3.2), B*CF(0,2.6+h/2,0)*G(0,45*i,0), i == 0 and S.nga or S.tuong, LM) end end
for i = 1, NH-1 do local z = ZB-LN*i for s = -1, 1, 2 do local gay = (i == 4 and s == 1) or (i == 5 and s == -1) local h = gay and (i == 4 and 7 or 13) or 30 local B = CF(CX+s*18,41,z) NB(nb, "cottho"..h, B, function(m, X) COTTHO(m, X, h) if h == 30 then P(m, V(5,1.4,5), X*CF(0,33,0), S.sang, LM) else for k = 1, 3 do P(m, V(2.4,2,2.4), X*CF(R(-0.8,0.8),h+3,R(-0.8,0.8))*G(R(-14,14),R(0,90),R(-14,14)), S.nga, LM) end end end, {va=false}) VC(V(4.4,h+2,4.4), B*CF(0,h/2+1,0)) end
	if i ~= 4 and i ~= 5 then CUNG(g, CF(CX,74.6,z), 17, 24, 1.8, 2.6, 9, S.sang, LM) end if i == 4 then CUNG(g, CF(CX,74.6,z), 17, 24, 1.8, 2.6, 9, S.sang, LM, {trong=0}) end
	for s = -1, 1, 2 do if not ((i == 4 and s == 1) or (i == 5 and s == -1)) then THANH(g, V(CX+s*18,78,z), V(CX+s*32,88,z), {1.6,2.4}, S.nga, LM) end end end
for i = 0, 3, 1 do for s = -1, 1, 2 do if not (i == 3 and s == 1) then CUNG(g, CF(CX+s*18,74.6,ZB-LN*(i+0.5))*G(0,90,0), LN/2-1.6, 7, 1.2, 2.4, 5, S.nga, LM) end end end
-- mái: hai nhịp đầu còn nguyên, nhịp ba thủng, rui mè cháy trên phần còn lại
do local w, h = 37, 32 local l, goc = math.sqrt(w*w+h*h), math.deg(math.atan2(h,w)) for s = -1, 1, 2 do local X = CF(CX,97.6+h,0)*G(0,0,-s*goc) for j = 0, 4 do for i = 0, 3 do if j < 3 or (i+j*2+(s+1))%5 == 0 or (j == 3 and i == 3) then P(g, V(l/4+0.6,0.8,8.9), X*CF(s*(l/4*(i+0.5)),0.2*(3-i)+0.6,ZB-4.5-j*9)*G(0,0,-s), DO(i%2 == 0 and S.dong or S.dong2,R(0.92,1.06)), M.Concrete) end end end
		for j = 0, 9 do if j ~= 7 then P(g, V(j > 5 and l*(0.4+(j*s%3)*0.14) or l-1,1.3,1), X*CF(s*(j > 5 and l*(1-(0.4+(j*s%3)*0.14)/2) or l/2),-0.7,ZB-2-j*9.6), DO(S.go2,j > 4 and 0.7 or 1), WD) end end end THANH(g, V(CX,130.4,ZB), V(CX,130.4,ZB-34), {2,1.4}, S.dong3, M.Concrete)
	TAMG(g, CF(CX,97.6,ZB-1), 35, 31, 1.6, S.tuong, LM) end
-- mặt bắc: cửa vòm lùi, cửa hoa hồng vỡ, hai tháp góc
do local zN = ZB-LN*NH local B = CF(CX,41,zN) local w, ch, vu = 8.6, 12, 12 local f = ARC(w,vu) TLO(g, B, 66, 44, 4, {w=w,tren=function(u) return ch+f(u) end}, 10, S.tuong, LM) VACH(g, B, 62, 44, 4, 4.2, 0, function(y) return y < ch and w+6 or y < ch+vu+6 and (w+6)*math.sqrt(math.max(0,1-((y-ch)/(vu+6))^1.7)) or nil end)
	for i = 0, 2 do CUNG(g, B*CF(0,ch,-2.4-i*1.3), w+i*1.5, vu+i*1.8, 1.6, 1.8, 8, i%2 == 0 and S.sang or S.nga, LM) for s = -1, 1, 2 do P(g, V(1.6,ch,1.8), B*CF(s*(w+0.8+i*1.5),ch/2,-2.4-i*1.3), S.nga, LM) COT(g, B*CF(s*(w+0.2+i*1.5),1.4,-3.4-i*1.3), 0.9, ch-2.2, S.sang, MB) P(g, V(1.8,1.1,2), B*CF(s*(w+0.6+i*1.5),ch,-2.8-i*1.3), S.sang, LM) end end KHUNGNHON(g, B, 14, 30, -6)
	P(g, V(68,1.4,6), B*CF(0,44.4,0), S.sang, LM) P(g, V(66,1.1,5), B*CF(0,43.3,0), S.bong, LM)
	local r, cy = 11, 60 for i = 1, 22 do local x = -33+(i-0.5)*3 local dinh = 47+math.max(0,(33-math.abs(x))*0.95)*(x > 6 and 0.42 or 1)+(x > 6 and R(-2,2) or 0) local u = math.abs(x) < r+0.6 and math.sqrt((r+0.8)^2-x*x) or 0 -- đầu hồi, nửa đông sập
		if u > 0 then P(g, V(3.03,cy-u-45,3.4), B*CF(x,(45+cy-u)/2,0), S.tuong, LM) if dinh > cy+u then P(g, V(3.03,dinh-cy-u,3.4), B*CF(x,(dinh+cy+u)/2,0), S.tuong, LM) end else P(g, V(3.03,dinh-45,3.4), B*CF(x,(dinh+45)/2,0), S.tuong, LM) end if x > 6 then P(g, V(2.6,1.4,3), B*CF(x,dinh+0.2,0)*G(R(-9,9),R(-14,14),R(-9,9)), S.nga, LM) end end
	local H = B*CF(0,cy,-0.4) VANH(g, H, r, 1.6, 4, 24, S.sang, LM, 1, 24) VANH(g, H*CF(0,0,-1.6), r+1.4, 0.8, 2, 24, S.nga, LM) for i = 0, 9 do local con = ({7,7,2.4,0,7,6,7,1.6,0,4})[i+1] if con > 0 then P(g, V(con,0.7,1.2), H*G(0,0,36*i+9)*CF(r-con/2,0,0.3), S.nga, LM) end end VANH(g, H*CF(0,0,0.3), 3, 0.8, 1.4, 12, S.sang, LM, 1, 9)
	for s = -1, 1, 2 do local X = CF(CX+s*33,41,zN) local h = s < 0 and 66 or 48 P(g, V(9,h,9), X*CF(0,h/2,0), S.tuong, LM) for f2 = 0, 3 do TRU(g, X*G(0,90*f2,0)*CF(0,0,-4.5), 5, {{0,20,3},{20,38,1.8}}) P(g, V(1.6,14,0.4), X*G(0,90*f2,0)*CF(0,h-11,-4.5), S.toi, M.Slate) end P(g, V(11,1.4,11), X*CF(0,h,0), S.sang, LM) if s < 0 then for a = -1, 1, 2 do for b = -1, 1, 2 do NHON(g, X*CF(a*4,h+0.6,b*4), 2, 11, true) end end THAP4(g, X*CF(0,h+0.7,0), 8.6, 32, S.dong, M.Concrete) else for k = 1, 6 do P(g, V(3,R(2,7),3), X*CF((k%3-1)*3,h+2,(k%2*2-1)*2.4)*G(R(-7,7),R(-14,14),R(-7,7)), DO(S.tuong,R(0.9,1.05)), LM) end end VC(V(12,h,12), X*CF(0,h/2,0)) VC(V(26,44,4), CF(CX+s*(33-12.6),63,zN)) end VC(V(18,20,4), CF(CX,41+34,zN)) end
-- bàn thờ sau rương, ghế gãy, nến
for i, q in {{-15,-92,0},{9,-88,12},{-10,-116,-8},{15,-128,30},{-14,-140,4},{-9,-160,70}} do NB(nb, "ghe"..i%2, CF(CX+q[1]*0.72,41.1,q[2])*G(0,q[3],0), function(m, B) P(m, V(9,0.5,2), B*CF(0,2,0), S.go, WP) P(m, V(9,2.4,0.5), B*CF(0,3.6,1.1)*G(-9,0,0), S.go2, WP) for s = -1, 1, 2 do P(m, V(0.7,4.8,2.6), B*CF(s*4.4,2.2,0.2), S.go2, WD) end end, {va=false}) end
for _, z in {-84,-110,-146,-168} do DEN(P0(nb, V(0.2,0.2,0.2), CF(CX,58,z), S.toi, M.Slate, {trong=1,bong=false,va=false}), C3(214,202,190), 44, 0.55) end
for i, q in {{-27,-80},{27,-100},{-27,-134}} do HA.LONG(nb, CF(CX+q[1],52,q[2]), 1.4, {28,0.9}) P(g, V(0.3,20,0.3), CF(CX+q[1],66,q[2]), S.thep2, ME) end
for _, q in {{-21,-150,1.3},{22,-122,1.6},{25,-168,0.8}} do for i = 1, 14 do local a, d = R(0,2*pi), math.sqrt(R(0,1))*6*q[3] local s = R(1,3) P(g, V(s*R(0.9,1.6),s*R(0.5,0.9),s), CF(CX+q[1]+cos(a)*d*0.8,41.2+s*0.2+math.max(0,1.6-d*0.3),q[2]+sin(a)*d)*G(R(-24,24),R(0,360),R(-24,24)), DO(S.tuong,R(0.82,1)), LM) end VC(V(7,2.6,9)*q[3], CF(CX+q[1],42.2,q[2])) end
task.wait()
---------------------------------------------------------------- xác nửa trên đổ vắt qua phố tây: vỏ vuông 62 nằm theo dốc, bậc thang chạy trong lòng
local xac = NHOM("XacThap", g0)
do local g = xac local p, q = V(-325,0,37), V(-198,0,4) local L = (q-p).Magnitude local goc = math.atan2(39,L) local xi = math.sqrt(L*L+39*39)
	local X = CFrame.lookAt(p, q)*CFrame.Angles(goc,0,0) -- gốc ở chân bậc thang; -Z đi lên theo dốc, Y vuông góc mặt dốc
	local HT, WX, DL, N = 40, 29, xi/5, 5
	for s = -1, 1, 2 do for i = 0, N do local z = -(i+0.5)*DL+4 if not (i == 0 and s == 1) then
		-- mặt bên: tầng tháp cũ nằm ngang nên cửa sổ nằm theo dốc
		local F = X*CF(s*WX,HT/2-2,z) F = CFrame.fromMatrix(F.Position, -F.UpVector*s, F.LookVector*-1, -F.RightVector*s) local cao = ({40,40,40,34,40,26})[i+1]
		if cao == 40 then NB(nb, "xacmat", F*CF(0,-DL/2,0), function(m, B) CUASO(m, B, HT, DL, 4.4, {w=6.4,x=0,be=3,chan=13,vuon=9,k=1.3,ho=1,n=8,v=6}) P(m, V(HT,1.4,7), B*CF(0,DL-0.4,-0.6), S.sang, LM) P(m, V(HT,1.1,6), B*CF(0,DL-1.6,-0.6), S.bong, LM) end, {va=false})
		else for k = 1, 9 do local h = cao-(k%3)*4-k*(cao < 30 and 2 or 0.6) P(g, V(4.4,h,DL/9+0.05), X*CF(s*WX,h/2-2,z+DL/2-(k-0.5)*DL/9), S.tuong, LM) P(g, V(3.8,1.6,DL/9), X*CF(s*WX,h-1.8,z+DL/2-(k-0.5)*DL/9)*G(R(-9,9),R(-9,9),R(-9,9)), S.nga, LM) end end
		VC(V(4.6,cao-4,DL), X*CF(s*WX,cao/2-2,z)) end
		P(g, V(4.2,26,DL+0.02), X*CF(s*(WX-0.1),-14.6,z), DO(S.tuong,0.9), LM) VC(V(4.6,26,DL), X*CF(s*WX,-14.6,z))
		P(g, V(5.4,2.4,DL+0.01), X*CF(s*(WX-3.6),0.2,z), S.nga, LM) VC(V(5.4,2.4,DL), X*CF(s*(WX-3.6),0.2,z)) end
		-- hai trụ góc trên chạy dọc, gãy khúc
		for i = 0, 3 do if not (s == 1 and i == 0) and not (s == -1 and i == 2) then local l = xi/4 P(g, V(6.4,6.4,l-R(1,5)), X*CF(s*(WX+0.6),HT-1,-(i+0.5)*l), S.nga, LM) end end end
	-- sườn ngang trên đầu: gờ tầng cũ, cái còn cái gãy
	for i = 1, 5 do local z = -i*DL+4 local con = ({{-29,29},{-29,-6},{-29,29},{2,29},{-29,-12}})[i] local a, b = con[1], con[2] P(g, V(b-a,3.4,5), X*CF((a+b)/2,HT-0.6,z), S.nga, LM) P(g, V(b-a+1,1.2,6.6), X*CF((a+b)/2,HT+1.6,z), S.sang, LM)
		for s = -1, 1, 2 do if (s < 0 and a == -29) or (s > 0 and b == 29) then THANH(g, (X*CF(s*(WX-1),HT-14,z)).Position, (X*CF(s*(WX-14),HT-1.4,z)).Position, {2.2,2.6}, S.sang, LM) end end
		if b-a < 40 then local e = a == -29 and b or a P(g, V(2.6,2.4,4), X*CF(e,HT-0.4,z)*G(10,14,20), S.nga, LM) end end
	-- mảng mái còn sót
	for _, k in {{-20,2.5,18},{16,2.6,24},{-22,4.4,14}} do P(g, V(k[3],3,DL*0.8), X*CF(k[1],HT-0.4,-k[2]*DL+4), S.tuong, LM) end
	VC(V(58,3,8), X*CF(0,HT,-DL+4))
	-- mép gãy trên nền tháp và gạch đổ hai bên
	for s = -1, 1, 2 do for i = 1, 9 do local k = X*CF(s*R(30,42),0,-R(6,xi-20)) local z = R(3,8) local x, zz = k.Position.X, k.Position.Z P(g, V(z*R(0.9,1.5),z*R(0.6,0.9),z), CF(x,H(x,zz)+z*0.22,zz)*G(R(-24,24),R(0,360),R(-24,24)), DO(S.tuong,R(0.84,1)), LM) end end
	-- chóp nhọn rời ra, cắm nằm về phía tây
	-- ruột rỗng: đáy chóp vỡ một khe rộng 5 chui vào được (rương, chỗ quái ở phong-an.luau)
	local a, b = V(-350,9,14), V(-399,3,-16) local T2 = CFrame.lookAt(a,b)*G(-90,0,0) local ra = V(49,0,30).Unit local K = CFrame.lookAt(V(-350,0,14)+ra*3.2, V(-350,0,14)+ra*9) local KX = 2.5 -- K: -Z ra ngoài; KX: tim khe
	local function DAI(y, r, t, d, mau, vl, o) for k = 0, 7 do P(g, V(2*(r+t/2)*math.tan(pi/8),d+(k%2)*0.05,t), T2*CF(0,y,0)*G(0,45*k,0)*CF(0,0,-r), mau, vl, o) end end
	CHOP(g, T2, 13, 58, 8, 0.8, S.dong, M.Concrete) for i = 1, 4 do local t = i*0.2 DAI(58*t, 13*(1-t), 1, 1, S.dong2, ME, NHE) end DAI(-3, 11.4, 2.4, 5, S.nga, LM) DAI(0, 12.2, 2.6, 1.4, S.sang, LM)
	for i = 1, 8 do local x, z = -346+R(-6,6), 12+R(-16,12) local s2 = R(2,5) local q = K:PointToObjectSpace(V(x,0,z)) local cf = CF(x,s2*0.25,z)*G(R(-24,24),R(0,360),R(-24,24)) if math.abs(q.X-KX) > 5 then P(g, V(s2*1.3,s2*0.8,s2), cf, DO(S.tuong,R(0.84,1)), LM) end end
	for i, q in {{-9.4,9,2},{-7.2,15,-3},{-4.9,18.4,2},{-2.4,19,-2},{6.9,17,3},{9.2,11,-2}} do P(g, V(2.5,q[2],2.2+(i%2)*0.5), K*CF(q[1],q[2]/2-0.4,0)*G(q[3],0,-q[3]), DO(S.tuong,0.9+(i%3)*0.05), LM) end P(g, V(8,2.6,3), K*CF(KX-0.2,8.9,0)*G(0,3,-5), S.nga, LM) for i = 0, 2 do P(g, V(2.3,9.4-i%2*1.4,2), K*CF(KX-2.2+i*2.3,14.4-i%2*0.7,0.2), DO(S.tuong,0.9+i*0.05), LM) end
	for i, q in {{-4,-2.6,3},{-2.6,-4,2},{7.6,-3,2.8},{9,-1.8,2.2},{-6.6,-3.4,2.6}} do P(g, V(q[3]*1.3,q[3]*0.8,q[3]), K*CF(q[1],q[3]*0.3,q[2])*G(i*17%30-14,i*47,i*11%24-10), DO(S.tuong,0.86+i*0.02), LM) end
	VC(V(10.4,19,3), K*CF(-5.4,9.5,0)) VC(V(6,19,3), K*CF(8.1,9.5,0)) VC(V(5.4,12,3), K*CF(KX,14,0))
	do local goc = math.deg(math.atan2(12,58)) for k = 0, 7 do local F2 = T2*G(0,45*k,0) VC(V(10.8,6,2.6), F2*CF(0,-3,-11.9)) for _, q in {{0,20},{20,40}} do local y = (q[1]+q[2])/2 local r = 12*(1-y/58) VC(V(2*12*(1-q[1]/58)*math.tan(pi/8)+0.3,20.6,1.4), F2*CF(0,y,-r-0.5)*G(goc,0,0)) end end end
	VC(V(10,12,22), CFrame.lookAt(a,b)*CF(0,0,-47))
	for _, t in {0.2,0.5,0.8} do DEN(P0(nb, V(0.2,0.2,0.2), X*CF(0,20,-xi*t), S.toi, M.Slate, {trong=1,bong=false,va=false}), C3(206,200,192), 48, 0.5) end end
task.wait()
---------------------------------------------------------------- sân nền tháp: lan can vỡ quanh mép, đường lát từ bậc nam, đài gãy, tường thấp
local function LANCAN(m, B, kieu) local n = kieu == 3 and 3 or 8 for i = 1, n do local x = -9+(i-0.5)*18/8 if not (kieu == 2 and (i == 4 or i == 5 or i == 6)) then P(m, V(1,3.2,1), B*CF(x,1.9,0), S.nga, LM) if i%2 == 1 then P(m, V(4.5,0.9,1.9), B*CF(x+1.1,3.8,0), S.sang, LM) end end end P(m, V(18,0.8,2.2), B*CF(0,0.2,0), S.chan, LM) P(m, V(2.8,5,2.8), B*CF(-9,2.5,0), S.tuong, LM) P(m, V(3.4,0.7,3.4), B*CF(-9,5.2,0), S.sang, LM) if kieu == 1 then THAP4(m, B*CF(-9,5.5,0), 2.6, 5, S.nga, LM) end end
local BT = {} for _, d in BC.duong do if d.doc then for _, q in {d.diem[1],d.diem[#d.diem]} do table.insert(BT, {V(q[1],0,q[2]), d.rong/2+13}) end end end
local vung = BC.tang[1].vung local dem = 0 for i, a in vung do local b = vung[i%#vung+1] local pa, pb = V(a[1],0,a[2]), V(b[1],0,b[2]) local u = (pb-pa).Unit local l = (pb-pa).Magnitude local n = math.floor(l/18+0.5)
	for k = 1, n do local p = pa+u*(l*(k-0.5)/n) p -= p.Unit*4.5 local ho = false for _, q in BT do if (q[1]-p).Magnitude < q[2]+4 then ho = true end end
		if not ho then dem += 1 local kieu = ({1,1,2,1,3,1,2})[dem%7+1] local B = CFrame.lookAt(p+V(0,Y0,0), p*2+V(0,Y0,0)) NB(nb, "lancan"..kieu, B, function(m, X) LANCAN(m, X, kieu) end, {va=false,ti=1.02}) if kieu < 3 then VC(V(18.4,5,2), B*CF(0,2.4,0)) else VC(V(7,5,2), B*CF(-6,2.4,0)) end end end end
for i = 0, 15 do local z = 196-i*11.4 NB(nb, "latnen"..i%3, CF(0,Y0,z), function(m, B) local z1 = -5.7 while z1 < 5.4 do local d, x1 = R(3.6,5), -15+R(-1.4,1.2) while x1 < 14 do local l = R(3.8,6.8) if R(0,1) < (math.abs(x1+l/2) > 10 and 0.45 or 0.78) then P0(m, V(l-0.3,0.6,d-0.3), B*CF(x1+l/2,-0.06+R(0,0.05),z1+d/2)*G(R(-0.5,0.5),R(-2.5,2.5),R(-0.5,0.5)), HA.BI(C3(80,76,70),0.14), M.Slate) end x1 += l end z1 += d end end, {va=false,phan=0.015}) end
-- đài tượng vua gãy ngang gối giữa sân, thân nằm bên cạnh; hai bên lối vẫn rộng
do local B = CF(0,Y0,104) local da = C3(150,138,116) for i = 0, 2 do for k = 0, 3 do local r = 13-i*2.6 P(g, V(2*r*math.tan(pi/8),1.6,2*r), B*CF(0,0.8+i*1.6,0)*G(0,45*k,0), i%2 == 0 and S.chan or S.nga, LM) end end for k = 0, 3 do VC(V(2*13*math.tan(pi/8),5,26), B*CF(0,2.4,0)*G(0,45*k,0)) end
	P(g, V(9,8,9), B*CF(0,8.6,0), S.tuong, LM) P(g, V(10.4,1,10.4), B*CF(0,12.8,0), S.sang, LM) P(g, V(10,1,10), B*CF(0,5.2,0), S.sang, LM) for f = 0, 3 do CUNG(g, B*G(0,90*f,0)*CF(0,8.4,-4.6), 2.6, 3, 0.5, 0.5, 4, S.sang, LM) P(g, V(5,4,0.3), B*G(0,90*f,0)*CF(0,7.6,-4.5), S.bong, LM) end VC(V(9.6,16,9.6), B*CF(0,8,0))
	local t = NHOM("Tuong", g0) for i, h in {9,7.6,10.4,6,8.4,5} do local a = i/6*2*pi P(t, V(2.6,h,1.6), B*CF(cos(a)*2.9,13.2+h/2,sin(a)*2.5)*G(0,90-math.deg(a),0)*G(-6,0,0), DO(da,0.9+(i%2)*0.12), LM) end P(t, V(4,6,3.6), B*CF(0,16,0), DO(da,0.85), LM)
	local Q = CF(21,Y0+3.2,96)*G(0,28,0)*G(82,0,10) for i = -2, 2 do P(t, V(1.7,13,1.2), Q*CF(i*1.5,0,-2.2+math.abs(i)*0.5)*G(0,i*-9,i*2), DO(da,i%2 == 0 and 1.02 or 0.86), LM) end P(t, V(7,12,4.4), Q*CF(0,0.6,0.4), da, LM) P(t, V(9.4,2.6,4.8), Q*CF(0,7.4,0), DO(da,1.05), LM) P(t, V(3,3.6,3.2), Q*CF(0,10.6,-0.2), da, LM) for i = -2, 2 do P(t, V(0.7,2.6-(math.abs(i)%2)*0.8,0.6), Q*CF(i*0.75,13,-1.5+math.abs(i)*0.3), S.vang2, ME) end VC(V(11,7,26), CF(21,Y0+3,96)*G(0,28,0)) end
-- nhà phụ đổ, cây khô, tường thấp dồn ra rìa; chừa trại, trụ chuông, rương
local function TUONGTHAP(m, B) for k = 1, 12 do local h = 7+5*math.sin(k*0.7)+R(-1,1) P(m, V(2.02,h,2.4), B*CF(-13+k*2,h/2-0.3,0), DO(S.tuong,R(0.9,1.04)), LM) P(m, V(1.8,1,2.6), B*CF(-13+k*2,h,0)*G(R(-8,8),R(-10,10),R(-8,8)), S.nga, LM) end CUNG(m, B*CF(6,6,0), 3, 4, 0.9, 2.8, 4, S.sang, LM) P(m, V(26,1.2,4), B*CF(0,0.4,0), S.chan, LM) end
for i, q in {{-150,96,60},{-128,128,35},{150,84,-60},{132,120,-40},{-150,-86,-55},{-110,-132,-30},{152,-60,75},{60,-176,-15},{-70,-170,20},{-166,-46,-75},{166,12,84}} do local B = CF(q[1],Y0,q[2])*G(0,q[3],0) NB(nb, "tuongthap"..i%2, B, TUONGTHAP, {va=false}) VC(V(25,8,2.6), B*CF(0,4,0)) end
for i, q in {{62,150,-20},{-56,60,14},{58,56,-14},{-64,-20,0},{66,-28,0},{-60,-120,0},{60,-100,0},{-62,176,0},{160,54,0},{-168,60,0}} do NB(nb, "dongdat"..i%3, CF(q[1],Y0,q[2])*G(0,i*63,0), function(m, B) for i = 1, 22 do local a, d = R(0,2*pi), math.sqrt(R(0,1))*6 local s = R(1.1,3.4)*(1.15-d*0.08) P(m, V(s*R(0.9,1.7),s*R(0.5,0.9),s*R(0.8,1.2)), B*CF(cos(a)*d,math.max(0,1.8-d*0.32)*R(0.2,1)+s*0.15,sin(a)*d)*G(R(-24,24),R(0,360),R(-24,24)), DO(S.tuong,R(0.8,1)), LM) end end, {va=false}) VC(V(7,2.4,7), CF(q[1],Y0+1,q[2])) end
for i, q in {{-30,60},{30,60},{-30,160},{30,160}} do local B = CF(q[1],Y0,q[2]) NB(nb, "tru co", B, function(m, X) P(m, V(4.4,1.6,4.4), X*CF(0,0.8,0), S.chan, LM) P(m, V(3,3,3), X*CF(0,3,0), S.nga, LM) P(m, V(3.6,0.7,3.6), X*CF(0,4.6,0), S.sang, LM) P(m, V(0.6,24,0.6), X*CF(0,16,0), S.go2, WD) P(m, V(0.5,0.5,7), X*CF(0,26,-3), S.go2, WD) VAIPHU(m, X*CF(0,26,-3.4)*G(0,90,0), 6, 15) P(m, V(0.9,1.6,0.9), X*CF(0,28.6,0)*G(0,45,0), S.vang2, ME) end, {va=false}) VC(V(3.6,20,3.6), B*CF(0,10,0)) end
---------------------------------------------------------------- xong
local function KHONGCHAN() for _, p in g0:GetDescendants() do if p:IsA("BasePart") and p.Parent ~= chan then p.CanCollide = false p.CanTouch = false p.CanQuery = false if p.Size.Magnitude < 9 or p.Material == M.Slate then p.CastShadow = false end end end end
KHONGCHAN() XONG(g0, 60) KHONGCHAN()
