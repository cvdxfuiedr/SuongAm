-- Phố trong thành: nhà sát phố quanh cả nền tháp, quảng trường trước bậc thang nam. Chỗ đặt lấy từ pho-cho.json (sinh bởi xep-pho.mjs)
-- Lòng đường, quảng trường, chỗ trại và rương luôn trống. Hình không chặn, chặn bằng hộp trong VaCham
local g = MOI("Pho") NGAU = Random.new(77)
local function THUMUC(ten) local f = Instance.new("Folder") f.Name = ten f.Parent = g return f end
local chan, nb = THUMUC("VaCham"), THUMUC("NhanBan")
local function NB(cha, ten, cf, dung, tc) local t = HA.GOP(cha, ten, cf, dung, tc) for _, p in t do p.Name = ten end return t end
local function VC(s, cf) return P0(chan, s, cf, C3(90,90,90), M.Slate, {trong=1,bong=false}) end
--@json pho-cho.json | CHO_PHO
--@chep pho-cong.luau | local WG, NHE = | local KIEU = {{
--@chep pho-cong.luau | local function THUNG(m, B) | for i, q in {{-15.6
--@chep pho-cong.luau | local function BANH(m, B, r) | for i, q in {{-58
local function CAYNHE(m, B) -- cây khô nhẹ: thân ba thớ vặn, ít cành, ít tam giác
	local V1, V2 = C3(70,61,52), C3(54,47,41) local function KH(p, q, w, c) P0(m, V(w,(q-p).Magnitude+w*0.4,w), HA.TRUC(p,q,45)*CF(0,(q-p).Magnitude/2,0), HA.BI(c,0.06), M.Rock) end
	local function CANH(p, d, l, w, cap) for i = 1, 3 do local q = p+d*(l/3) KH(p, q, w, cap == 1 and V1 or V2) if cap < 3 then CANH(q, (d*0.7+V(R(-1,1),R(-0.15,0.6),R(-1,1)).Unit*0.9).Unit, l*R(0.42,0.6), w*0.5, i == 3 and cap+1 or cap+2) end p, w = q, w*0.78 d = (d+V(R(-0.4,0.4),R(-0.15,0.3),R(-0.4,0.4))).Unit end end
	for i = 0, 2 do local a, p = i/3*2*pi, nil for k = 0, 4 do local t = k/4 local r = 1.1+1.9*(1-t)^3 local q = (B*CF(cos(a+t*1.8)*r+sin(t*2.4),-0.8+t*13,sin(a+t*1.8)*r)).Position if p then KH(p, q, 2.3-t*0.8, i == 0 and V2 or V1) end p = q end CANH(p, V(cos(a+0.6)*0.75,0.65,sin(a+0.6)*0.75).Unit, 17, 1.7, 1) end
end
--@chep san-boss.luau | local function VAY(m, B, vs, day, mau) | KHUON("khoc", KHOC
---------------------------------------------------------------- kiểu 4: nhà hẹp cao, ba tầng gỗ, góc có chòi nhọn
local function NHACAO(m, B)
	local function k(sx,sy,sz,x,y,z,c,vl,r,o) return P(m, V(sx,sy,sz), B*CF(x,y,z)*(r or CF()), c, vl, o) end
	k(19,2,26,0,1,0,S.chan,LM) k(15,40,20,0,21,0,S.toi,M.Slate)
	CUASO(m, B*CF(0,2,-11.4), 18, 13, 2, {vach=true,w=3.4,x=-2.6,be=0,chan=6.4,vuon=4.6,k=1,n=7}) k(5.4,9.6,0.4,-2.6,6.6,-10.4,S.go,WP) k(6.6,1,2.4,-2.6,1.6,-13.4,S.nga,LM)
	k(18.8,0.8,3,0,15.2,-11.6,S.sang,LM) for s = -1, 1, 2 do TRU(m, B*CF(s*8.6,0,-12), 1.9, {{0,8,2},{8,15,1.1}}) k(1.8,13,22,s*8.4,8.4,0,S.tuong,LM) end k(18,13,1.8,0,8.4,11,S.tuong,LM)
	for t = 0, 2 do local y, z, w = 15.6+t*9.2, -12-t*0.9, 18.6+t*0.5 local mau = t == 1 and VUA1 or VUA2
		k(w,8.6,1,0,y+4.6,z,mau,FB) k(w+0.5,0.9,1.4,0,y+0.2,z-0.2,S.go,WD) k(w+0.2,0.6,1.1,0,y+3,z-0.14,S.go,WD) for i = 0, 4 do k(0.8,8.6,1.1,-w/2+0.4+i*(w-0.8)/4,y+4.6,z-0.12,S.go,WD) end
		for _, s in {-1,1} do THANH(m, (B*CF(s*(w/2-0.6),y+0.8,z-0.14)).Position, (B*CF(s*(w/4+0.4),y+8.6,z-0.14)).Position, {0.7,0.7}, S.go, WD) k(w/4-1,4,0.5,s*w/8,y+5.6,z-0.3,S.toi,M.Slate) k(0.3,4,0.4,s*w/8,y+5.6,z-0.5,S.go2,WD)
			k(0.9,8.6,21.6+t*0.9,s*(w/2-0.5),y+4.6,-0.4-t*0.45,mau,FB) for i = 0, 2 do k(1,8.6,0.8,s*(w/2-0.42),y+4.6,-8+i*8,S.go,WD) end end
		k(w,8.6,1,0,y+4.6,10.4,VUA1,FB) k(w,0.8,1.2,0,y+0.3,10.6,S.go,WD) end
	TAMG(m, B*CF(0,43.4,-13.9), 9.6, 17, 1, VUA1, FB) TAMG(m, B*CF(0,43.4,10.6), 9.6, 17, 1, VUA1, FB) k(0.8,15,0.8,0,51,-14.4,S.go,WD) k(11,0.7,0.8,0,49.6,-14.4,S.go,WD) k(2.8,3.4,0.4,0,47,-14.5,S.toi,M.Slate)
	MAI(m, B, 42.8, 10.6, 18, 28.4, {[3]=2}) OKHOI(m, B, -4.6, 50, 5, 13)
	-- chòi góc sáu cạnh đeo trên góc phải
	local X = B*CF(8.6,0,-13.4) HA.NON(m, X*CF(0,20,0)*G(180,0,0), 6, 6, 0.8, 0.8, 7, MAU(S.nga,LM), LM) for i = 0, 1 do P(m, V(6,20,6), X*CF(0,30,0)*G(0,45*i,0), DO(S.tuong,1-i*0.06), LM) end
	for _, y in {20.2,31,40} do for i = 0, 1 do P(m, V(6.7,0.7,6.7), X*CF(0,y-i*0.05,0)*G(0,45*i,0), S.sang, LM) end end for f = 0, 3 do P(m, V(1.2,4.6,0.3), X*G(0,90*f,0)*CF(0,35,-3), S.toi, M.Slate) end
	CHOP(m, X*CF(0,40.3,0), 4.9, 17, 6, 0.4, S.dong2, M.Concrete) P(m, V(0.3,3,0.3), X*CF(0,58,0), S.vang2, ME)
end
---------------------------------------------------------------- kiểu 5: nhà thấp một tầng, mái dốc đổ ra phố; rẻ, dùng cho sân sau
local function NHATHAP(m, B)
	local function k(sx,sy,sz,x,y,z,c,vl,r,o) return P(m, V(sx,sy,sz), B*CF(x,y,z)*(r or CF()), c, vl, o) end
	k(27,1.4,20,0,0.7,0,S.chan,LM) k(25.6,11,17.4,0,6.4,0.6,DO(S.tuong,0.9),LM) k(26,0.7,18.4,0,11.8,0.4,S.sang,LM)
	k(4.4,8,0.5,-5,5.2,-8.4,S.go,WP) for s = -1, 1, 2 do k(1.1,8.6,1.2,-5+s*2.8,5.2,-8.6,S.sang,LM) end k(7.4,1.3,1.5,-5,9.8,-8.6,S.sang,LM) k(4.2,3.8,0.4,5.6,7,-8.2,S.toi,M.Slate) k(5.6,0.7,1.2,5.6,4.8,-8.5,S.sang,LM) for i = -1, 1 do k(1.3,4.4,0.3,5.6+i*1.4,7,-8.7,DO(S.go,0.8+i*0.12),WP,G(0,0,i*7)) end
	for s = -1, 1, 2 do k(1.8,9,2,s*12.2,5.6,-8.6,S.nga,LM) TAMG(m, B*CF(s*12.2,12,0.4)*G(0,90,0), 9.4, 11, 1.4, DO(S.tuong,0.9), LM) end
	MAI(m, B*CF(0,0,0.3)*G(0,90,0), 11.2, 11, 12, 29, {[1]=2,[3]=1}) OKHOI(m, B, 8, 12, 5, 13)
end
local KIEU = {{"nhada",function(m, B) NHADA(m, B, true) end,26,28,30},{"nhago",NHAGO,24,27,34},{"nhachay",NHACHAY,25,27,26},{"nhacao",NHACAO,18,25,44},{"nhathap",NHATHAP,27,20,14}}
-- bản xa: cùng khuôn, cùng số ngẫu nhiên, chỉ giữ mảng lớn. Mặc định trong suốt; script XaGan (xa-gan.luau) đổi qua lại theo khoảng cách
local NHA, daXa = {}, {}
local function XA(f) return function(m, B) f(m, B) for _, p in m:GetDescendants() do if p:IsA("BasePart") then local a = {p.Size.X,p.Size.Y,p.Size.Z} table.sort(a) local lon = a[2] >= 2.7 and a[3] >= 3.6 and a[2]*a[3] >= 14
	if not (lon or p.Material == WD and a[3] >= 8 and a[2] >= 0.75 or p.Material == M.Slate and a[2] >= 1.8 and a[3] >= 3) then p:Destroy() end end end end end
for i, h in CHO_PHO.nha do local q, ti = KIEU[h.k], h.ti local B = CF(h.x,0,h.z)*G(0,h["do"],0)
	local truoc = NGAU:Clone() local gan = NB(nb, q[1], B, q[2], {ti=ti,va=false,k=4}) local sau = NGAU if not daXa[h.k] then daXa[h.k] = true NGAU = truoc end
	local xa = NB(nb, "xa_"..q[1], B, XA(q[2]), {ti=ti,va=false}) NGAU = sau table.insert(NHA, {gan,xa,B.Position})
	for _, p in gan do if p.Material == WD or p.Material == WP or p.Material == ME or p.Material == M.Slate then p.CastShadow = false end end
	VC(V(q[3]-1,q[5],q[4]-1.4)*ti, B*CF(0,q[5]*ti/2,0)) if i%25 == 0 then task.wait() end end
print("nhà", #CHO_PHO.nha)
---------------------------------------------------------------- lát đá và bó vỉa theo từng con phố
local PHO, daLat, soLat = {}, {}, 0
for _, d in BC.duong do if d.ten:find("^Phố ") or d.ten:find("^Lối qua") or d.ten:find("^Lối tới xác") then for i = 1, #d.diem-1 do table.insert(PHO, {V(d.diem[i][1],0,d.diem[i][2]), V(d.diem[i+1][1],0,d.diem[i+1][2]), d.rong/2}) end end end
local function cach(p, s) local u = s[2]-s[1] local t = math.clamp((p-s[1]):Dot(u)/u:Dot(u),0,1) return (p-s[1]-u*t).Magnitude end
local function LAT(m, B) local z1 = -6 while z1 < 5.4 do local d, x1 = R(3.4,5), -8.6+R(-1.4,1.2) while x1 < 7.6 do local l = R(3.6,6.4) if R(0,1) < (math.abs(x1+l/2) > 6 and 0.45 or 0.7) then P0(m, V(l-0.3,0.6,d-0.3), B*CF(x1+l/2,-0.06+R(0,0.05),z1+d/2)*G(R(-0.5,0.5),R(-2.5,2.5),R(-0.5,0.5)), HA.BI(C3(80,76,70),0.14), M.Slate) end x1 += l end z1 += d end end
local function VIA(m, B) for i = -1, 1 do if i ~= 1 or R(0,1) < 0.7 then P(m, V(1.3,0.9,3.7), B*CF(0,0.12+R(-0.08,0.08),i*3.9)*G(0,R(-2,2),R(-3,3)), S.chan, LM) end end end
for si, s in PHO do local L0 = (s[2]-s[1]).Magnitude local u = (s[2]-s[1]).Unit local B0 = CFrame.lookAt(s[1], s[2]) local n = math.floor(L0/11.8+0.5)
	for i = 1, n do local p = s[1]+u*(L0*(i-0.5)/n) local ok = not (math.abs(p.X) < 16 and p.Z > 441) for _, q in daLat do if (q-p).Magnitude < 9.4 then ok = false break end end
		if ok then table.insert(daLat, p) soLat += 1 for _, e in NB(nb, "lat"..(soLat%4), CFrame.new(p+V(0,0.003*(soLat%6),0))*B0.Rotation*G(0,soLat%2*180,0), LAT, {va=false,phan=0.015}) do e.CastShadow = false end
			for k = -1, 1, 2 do local v = p+B0.RightVector*k*(s[3]+0.9) local thong = true for sj, e in PHO do if sj ~= si and cach(v, e) < e[3]+6 then thong = false break end end
				if thong and math.sqrt(v.X^2+v.Z^2) > 232 and (soLat*3+k)%7 ~= 0 then for _, e in NB(nb, "via"..(soLat%2), CFrame.new(v)*B0.Rotation, VIA, {va=false}) do e.CastShadow = false end end end end end
	if si%8 == 0 then task.wait() end end print("đoạn lát", soLat)
---------------------------------------------------------------- đèn, vòm ngang phố, dây vải
local function COTDEN(m, B) P(m, V(1.6,1.4,1.6), B*CF(0,0.7,0), S.chan, LM) P(m, V(0.5,13,0.5), B*CF(0,7,0), S.thep2, ME) P(m, V(0.4,0.4,3.4), B*CF(0,13,-1.4), S.thep2, ME) THANH(m, (B*CF(0,10.6,0)).Position, (B*CF(0,12.9,-2)).Position, 0.3, S.thep2, ME) end
for i, q in CHO_PHO.den do local B = CF(q.x,0,q.z)*G(0,q["do"],0) NB(nb, "cotden", B, COTDEN, {va=false}) HA.LONG(nb, B*CF(0,8.6,-2.8), 1.35, {26,0.9}) VC(V(1.4,12,1.4), B*CF(0,6,0)) end
local function VOMPHO(m, B) -- chân ở x = ±13, lòng thông 23, cao 17; trên có lối đi hẹp bị vỡ
	for s = -1, 1, 2 do P(m, V(4.6,2,8), B*CF(s*13.4,1,0), S.chan, LM) P(m, V(3.8,22,6.4), B*CF(s*13.4,11,0), S.tuong, LM) for f = -1, 1, 2 do TRU(m, B*CF(s*13.6,0,f*3.2)*G(0,f > 0 and 180 or 0,0), 2.6, {{0,9,1.9},{9,18,1}}) end P(m, V(4.4,0.9,7.2), B*CF(s*13.4,11.6,0), S.sang, LM) end
	CUNG(m, B*CF(0,11.6,0), 11.5, 10, 1.6, 6.8, 7, S.sang, LM) local f = ARC(12.2,10.8) for i = -5, 5 do local x = i*2.3 local y = 11.6+f(x)+0.4 if 23.6-y > 0.3 then P(m, V(2.32,23.6-y,5.6), B*CF(x,(23.6+y)/2,0), S.tuong, LM) end end
	P(m, V(31,0.9,7.6), B*CF(0,23.8,0), S.sang, LM) P(m, V(30.4,0.7,7), B*CF(0,23.1,0), S.bong, LM)
	for i, h in {3.4,5.6,5.4,2.2,0,1.4,0.8,2.6,5.6,5.2,6.4} do if h > 0 then for z = -1, 1, 2 do if z < 0 or i%3 > 0 then P(m, V(2.7,h,1.1), B*CF(-16.2+i*2.7,24.2+h/2,z*3), DO(S.tuong,0.94+(i%2)*0.06), LM) if h > 5 then P(m, V(3,0.5,1.7), B*CF(-16.2+i*2.7,24.3+h,z*3), S.sang, LM) end end end end end
end
for _, q in CHO_PHO.vom do local B = CF(q.x,0,q.z)*G(0,q["do"],0) NB(nb, "vompho", B, VOMPHO, {va=false}) for s = -1, 1, 2 do VC(V(4.6,24,8), B*CF(s*13.6,12,0)) end end
for i, q in CHO_PHO.day do NB(nb, "dayvai"..i%2, CF(q.x,0,q.z)*G(0,q["do"],0), function(m, B) local n = 10 local w = 17.5 local function D(t) return (B*CF(-w+2*w*t,29-i%2*3-4*t*(1-t)*4,math.sin(i)*3*t)).Position end
	for k = 0, n-1 do THANH(m, D(k/n), D((k+1)/n), 0.18, S.go2, WD) if (k+i)%3 ~= 0 then local p = D((k+0.5)/n) local h = R(2.4,4.4) for u = 0, 1 do P(m, V(0.95,h-u*0.8,0.1), CF(p.X-0.5+u*0.95,p.Y-(h-u*0.8)/2,p.Z)*G(0,u == 0 and 14 or -14,0), u == 0 and S.vai or S.vai2, FB) end end end end, {va=false}) end
---------------------------------------------------------------- đồ trước nhà
local function BAO(m, B) for i, q in {{0,0,0},{2,0.2,20},{0.8,1.7,-30},{-1.9,0.5,60},{0.2,-1.8,10}} do local y = i == 3 and 1.6 or 0 P(m, V(2.3,1.5,1.7), B*CF(q[1],0.75+y,q[2])*G(R(-8,8),q[3],R(-8,8)), DO(VUA2,R(0.62,0.78)), FB) P(m, V(0.7,0.5,1.2), B*CF(q[1],0.8+y,q[2])*G(0,q[3],0)*CF(1.3,0.2,0), DO(VUA2,0.6), FB) end end
local function CUI(m, B) for i = 0, 11 do local h = i < 5 and 0 or i < 9 and 1 or 2 local x = (i < 5 and i-2 or i < 9 and i-6.5 or i-10)*1.05 P(m, V(0.95,0.95,4.4), B*CF(x,0.5+h*0.9,R(-0.2,0.2))*G(0,0,R(0,90)), DO(S.go,R(0.7,1.1)), WD) end for s = -1, 1, 2 do P(m, V(0.4,3.4,0.4), B*CF(s*3,1.7,0), S.go2, WD) end end
for i, q in CHO_PHO["do"] do local B = CF(q.x,0,q.z)*G(0,q["do"]+(i%3-1)*14,0)
	if q.l == 1 then NB(nb, "thung", B, THUNG, {va=false}) NB(nb, "thung", B*CF(3.2,0,1)*G(0,40,0), THUNG, {ti=0.86,va=false}) VC(V(6,4,3.4), B*CF(1.6,2,0.4))
	elseif q.l == 2 then NB(nb, "hom", B, HOM, {va=false}) NB(nb, "hom", B*CF(0.3,3.2,0.1)*G(0,24,0), HOM, {ti=0.8,va=false}) VC(V(3.4,6,3.4), B*CF(0,3,0))
	elseif q.l == 3 then NB(nb, "bao", B, BAO, {va=false}) VC(V(5.4,2.4,4.6), B*CF(0,1.2,0)) else NB(nb, "cui", B, CUI, {va=false}) VC(V(6,3,4.4), B*CF(0,1.5,0)) end end
---------------------------------------------------------------- chỗ trống sau dãy nhà: cây khô, tường sân vỡ, giếng, đống đổ, xe
local function SAN(m, B) for _, s in {{0,0,0,12},{-11.4,-7,90,7}} do local X = B*CF(s[1],0,s[2])*G(0,s[3],0) for k = -s[4]/2, s[4]/2 do local h = 3.4+2.4*math.sin(k*1.1+s[3])+R(-0.6,0.6) if h > 1 then P(m, V(2.02,h,1.7), X*CF(k*2,h/2-0.2,0), DO(S.tuong,R(0.88,1)), LM) P(m, V(1.8,0.7,2), X*CF(k*2,h,0)*G(R(-6,6),R(-9,9),R(-6,6)), S.nga, LM) end end end end
local function GIENG(m, B) for i = 0, 7 do P(m, V(3.1,3.2,1.1), B*G(0,45*i,0)*CF(0,1.5,-3.2), DO(S.tuong,0.9+(i%2)*0.1), LM) P(m, V(3.5,0.6,1.7), B*G(0,45*i,0)*CF(0,3.2,-3.2), S.sang, LM) end P(m, V(5.6,0.3,5.6), B*CF(0,1.4,0), S.toi, M.Slate) for s = -1, 1, 2 do P(m, V(0.8,8,0.8), B*CF(s*3.5,5.4,0), S.go, WD) end P(m, V(8,0.7,0.7), B*CF(0,8.4,0), S.go2, WD) TRON(m, (B*CF(-3,6.6,0)).Position, (B*CF(3,6.6,0)).Position, 0.9, S.go, WD) for s = -1, 1, 2 do P(m, V(9.4,0.3,3.4), B*CF(0,10,s*1.5)*G(s*42,0,0), S.go, WP) end P(m, V(0.2,3,0.2), B*CF(0.8,5,0), S.go2, WD) P(m, V(11,0.6,11), B*CF(0,-0.12,0)*G(0,22,0), S.chan, LM) end
local function DONGDO(m, B) for i = 1, 34 do local a, d = R(0,2*pi), math.sqrt(R(0,1))*7.4 local s = R(1.2,3.6)*(1.15-d*0.08) P(m, V(s*R(0.9,1.7),s*R(0.5,0.9),s*R(0.8,1.2)), B*CF(cos(a)*d,math.max(0,2-d*0.32)*R(0.2,1)+s*0.15,sin(a)*d)*G(R(-24,24),R(0,360),R(-24,24)), DO(S.tuong,R(0.8,1)), LM) end for i = 1, 4 do THANH(m, (B*CF(R(-6,6),0.4,R(-5,5))).Position, (B*CF(R(-4,4),R(3,6.5),R(-4,4))).Position, 0.8, DO(S.go2,0.7), WD) end end
for i, q in CHO_PHO.cay do if (V(q.x,0,q.z)-V(-545,0,-18)).Magnitude < 8 then continue end --[[ giữa lối tường sập phía tây ]] local B = CF(q.x,0,q.z)*G(0,q["do"],0) local k = 0.8+(i*7%5)*0.1
	if q.l == 1 or q.l == 5 then NB(nb, "cay"..i%2, B*CF(0,-0.2,0), CAYNHE, {ti=k,va=false}) VC(V(4,16,4)*k, B*CF(0,8*k,0))
	elseif q.l == 2 then NB(nb, "sanvo", B, SAN, {va=false}) VC(V(26,4,2), B*CF(0,2,0)) VC(V(2,4,15), B*CF(-11.4,2,-7))
	elseif q.l == 3 and i%2 == 1 then NB(nb, "gieng", B, GIENG, {va=false}) VC(V(7.4,3.6,7.4), B*CF(0,1.8,0)) VC(V(8,9,1), B*CF(0,4.5,0))
	elseif q.l == 3 then NB(nb, "xe", B, XE, {va=false}) VC(V(11,4.4,7), B*CF(0,2.2,0))
	else NB(nb, "dongdo", B, DONGDO, {ti=k+0.2,va=false}) VC(V(9,2.6,9)*(k+0.2), B*CF(0,1.3*(k+0.2),0)) end end
---------------------------------------------------------------- quảng trường: hai tượng khóc lớn kẹp chân bậc thang, bệ đá thấp quanh rìa
for s = -1, 1, 2 do local B = CF(s*44,0,326)*G(0,180-s*14,0) for _, p in NB(nb, "Tuongkhoc", B, function(m, X) local t = NHOM("Tuong", m) KHOC(t, X) end, {ti=1.9,va=false}) do end VC(V(12.6,10,12.6), B*CF(0,5,0)) VC(V(8.6,19,7.6), B*CF(0,19,0)) end
local function KHONGCHAN() for _, p in g:GetDescendants() do if p:IsA("BasePart") and p.Parent ~= chan then p.CanCollide = false p.CanTouch = false p.CanQuery = false if p.Size.Magnitude < 9 then p.CastShadow = false end end end end
KHONGCHAN() XONG(g, 90) KHONGCHAN()
-- mỗi nhà một Model (Gan, Xa), tải trọn cả nhà một lần
local dau = {} for i, n in NHA do local m = Instance.new("Model") m.Name = "Nha" m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic m:SetAttribute("Tam", n[3]) m:SetAttribute("Xa", 200)
	for j, ten in {"Gan","Xa"} do local f = Instance.new("Folder") f.Name = ten f.Parent = m for _, p in n[j] do p.Parent = f if j == 2 then p.Transparency = 1 p.CastShadow = p.CastShadow and p.Material == LM p.Locked = true if not dau[p.Name..p.Material.Name] and p:IsA("PartOperation") then dau[p.Name..p.Material.Name] = true print(p.Name, p.Material.Name, p.TriangleCount) end end end end
	m.Parent = nb m:AddTag("XaGan") end
