-- PHÒNG ẨN của Map 1: bốn phòng ngoài đường chính, bỏ lỡ vẫn chơi bình thường. Chạy sau co-quan, trước co-quan-hinh (tường nứt đặt thêm vào nhóm CoQuan).
-- 1 buồng kéo chuông dưới gầm thang tháp (tường giả) | 2 hầm mộ sau bàn thờ nhà nguyện (tường nứt) | 3 lòng chóp tháp đổ (khe chui) | 4 kho vũ khí trong tháp góc cạnh sân tập (tường giả)
-- Lỗ trên vách nằm ở thap, nghia-dia, tuong. Mốc nằm trong PhongAn.Moc, gắn thẻ PhongAn_TuongGia, PhongAn_Ruong (Bac, Kieu), PhongAn_Quai (Bac); luật do game lo.
local g = MOI("PhongAn") NGAU = Random.new(1207) local CS = game:GetService("CollectionService")
local function THUMUC(ten) local f = Instance.new("Folder") f.Name = ten f.Parent = g return f end
local chan, nb, moc = THUMUC("VaCham"), THUMUC("NhanBan"), THUMUC("Moc")
local function NB(cha, ten, cf, dung, tc) local t = HA.GOP(cha, ten, cf, dung, tc) for _, p in t do p.Name = ten end return t end
local function VC(s, cf) return P0(chan, s, cf, C3(90,90,90), M.Slate, {trong=1,bong=false}) end
--@chep cong.luau | local function VACH(cha, cf, W, H, D, b, x0, lo) | -- ô tường lõm vòm nhọn
local WG, NHE = {lop="WedgePart"}, {bong=false,va=false}
local function KHOI(m, B) return function(sx,sy,sz,x,y,z,c,vl,r,o) return P(m, V(sx,sy,sz), B*CF(x,y,z)*(r or CF()), c, vl or LM, o) end end
local function MOC(cha, loai, ten, cf, co, tt) local p = Instance.new("Part") p.Name, p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow, p.Transparency, p.Size, p.CFrame = loai.."_"..ten, true, false, false, false, false, 1, co, cf for k, v in tt or {} do p:SetAttribute(k, v) end p.Parent = cha return p end
local function RUONG(ten, cf, bac, kieu) CS:AddTag(MOC(moc, "Ruong", ten, cf*CF(0,1.5,0), V(4,3,3), {Bac=bac,Kieu=kieu}), "PhongAn_Ruong") end -- mặt -Z là mặt trước rương
local function QUAI(ten, cf, bac) CS:AddTag(MOC(moc, "Quai", ten, cf*CF(0,3,0), V(3,6,3), {Bac=bac}), "PhongAn_Quai") end
local function DENM(cf, mau, tam, manh) DEN(P0(nb, V(0.2,0.2,0.2), cf, S.toi, M.Slate, {trong=1,bong=false,va=false}), mau, tam, manh) end
local LUA, LANH, DEM = C3(255,186,118), C3(196,204,214), C3(17,16,17)
-- tường giả: Model có khối Chan đúng cỡ mốc (chặn thật), hình đá xây y như vách bên cạnh, lệch màu rất nhẹ. Game xóa cả Model là mở
local function TUONGGIA(ten, cf, w, h, d, dung) local m = Instance.new("Model") m.Name = "TuongGia_"..ten local k = MOC(m, "Chan", ten, cf*CF(0,h/2,0), V(w,h,d)) k.Name, k.CanCollide, k.CanQuery = "Chan", true, true m.PrimaryPart = k
	for _, p in HA.GOP(m, "tg"..ten, cf, dung, {va=false}) do p.Name = "Hinh" p.CanCollide, p.CanTouch, p.CanQuery = false, false, false end CS:AddTag(m, "PhongAn_TuongGia") m.Parent = g return m end
local function NENCUM(m, B) for i, q in {{-1.1,0.2,1.5},{-0.5,-0.5,2.3},{0.15,0.3,2.9},{0.7,-0.4,1.7},{1.25,0.3,2.2},{-0.4,0.8,1.1}} do P(m, V(0.34,q[3],0.34), B*CF(q[1],0.1+q[3]/2,q[2])*G(0,i*31,0), C3(142,132,112), M.SmoothPlastic, NHE) P(m, V(0.11,0.34,0.11), B*CF(q[1],0.3+q[3],q[2])*G(0,45,0), C3(168,124,80), M.Neon, NHE) end end
local function BAN(m, B, w, d, h) local k = KHOI(m, B) for i = -1, 1 do k(w,0.35,d/3-0.06,0,h-0.17,i*d/3,DO(S.go,0.94+i*0.06),WP) end for s = -1, 1, 2 do k(0.45,h-0.3,d-0.4,s*(w/2-0.6),(h-0.3)/2,0,S.go2,WD) end k(w-1.4,0.4,0.3,0,h*0.4,0,S.go2,WD) end
local function THUNG(m, B, s) local k = KHOI(m, B) k(s,s,s,0,s/2,0,S.go2,WD) for f = 0, 3 do local F = B*G(0,90*f,0) for _, y in {0.14,0.86} do P(m, V(s+0.24,s*0.16,0.22), F*CF(0,s*y,-s/2), S.go, WP) end for t = -1, 1, 2 do P(m, V(s*0.16,s,0.24), F*CF(t*s*0.43,s/2,-s/2), S.go, WP) end end for i = -1, 1 do k(s+0.1,0.16,s*0.3,0,s,i*s*0.32,S.go,WP) end end
local function XICH(m, a, b) local n = math.max(1,math.floor((b-a).Magnitude/0.7)) for i = 0, n-1 do P(m, V(0.34,0.62,0.12), CFrame.lookAt(a:Lerp(b,(i+0.5)/n),b+V(0.001,0,0))*G(90,0,(i%2)*90), S.thep2, ME, NHE) end end
local function DOVO(m, B, n, r, c) for i = 1, n do local a, d, s = R(0,2*pi), math.sqrt(R(0,1))*r, R(0.7,c) P(m, V(s*R(0.9,1.6),s*R(0.5,0.9),s), B*CF(cos(a)*d,s*0.2,sin(a)*d)*G(R(-22,22),R(0,360),R(-22,22)), DO(S.tuong,R(0.82,1)), LM) end end

---------------------------------------------------------------- 1. buồng kéo chuông: gầm vế thang đầu tiên của tháp, bịt kín bằng vách năm nhịp giống nhau, nhịp thứ hai từ trong là tường giả
do local CX, CZ, Y = 0, -32, 42 local XV = -23 -- tim vách, thang nằm x -34..-24, vế lên từ z = -8 (cao 42) tới z = -56 (cao 68), chiếu nghỉ tới -66
	local function tran(z) return z < -56 and 65.2 or 42+(-8-z)*26/48-2.4 end
	local B0 = CF(XV,Y,0)*G(0,-90,0) -- -Z nhìn ra lòng tháp (+X), +X của khung = +z thế giới
	local function vach(m) for i = 0, 27 do local z = -65-i*-2 local h = tran(z)-Y+0.9 if h > 0.6 then local cua = z > -50.5 and z < -41.5 local y0 = cua and 10 or 0 P(m, V(2.04,h-y0,2), B0*CF(z,y0+(h-y0)/2,0), DO(S.tuong,0.9), LM) end end end
	local m = NHOM("VachThang", g) vach(m)
	VACH(m, B0*CF(-58.5,0,0), 13, 22, 2, 2.9) VACH(m, B0*CF(-46,10,0), 9, 7, 2, 2.9) VACH(m, B0*CF(-34.5,0,0), 11, 10, 2, 2.9) VACH(m, B0*CF(-24,0,0), 8, 5, 2, 2.9)
	for _, z in {-64,-52,-40,-28,-16} do local h = tran(z+1.5)-Y P(m, V(3,h,3.2), B0*CF(z,h/2,-0.3), S.nga, LM) P(m, V(3.8,1.8,4), B0*CF(z,0.9,-0.4), S.chan, LM) if h > 11 then P(m, V(3.7,0.9,4), B0*CF(z,10.4,-0.4), S.sang, LM) end end
	for _, z in {-58,-46,-34} do P(m, V(9.1,0.9,2.8), B0*CF(z,10.45,-0.3), S.sang, LM) end P(m, V(9,1.2,2.6), B0*CF(-58,0.6,-0.3), S.chan, LM) P(m, V(9,1.2,2.6), B0*CF(-34,0.6,-0.3), S.chan, LM) P(m, V(9,1.2,2.6), B0*CF(-22,0.6,-0.3), S.chan, LM)
	THANH(m, V(XV+0.2,42.6,-9.4), V(XV+0.2,66.4,-55.8), {3,1.3}, S.sang, LM) P(m, V(3,1.3,10.6), CF(XV+0.2,66.4,-61), S.sang, LM)
	-- va chạm: hai bên lỗ và trên lỗ
	VC(V(2,24,15.5), CF(XV,Y+12,-58.25)) VC(V(2,12.4,9), CF(XV,Y+16.2,-46)) VC(V(2,15,7.5), CF(XV,Y+7.5,-37.75)) VC(V(2,10.4,8), CF(XV,Y+5.2,-30)) VC(V(2,6.2,8), CF(XV,Y+3.1,-22)) VC(V(2,2.6,8), CF(XV,Y+1.3,-14))
	TUONGGIA("BuongChuong", CF(XV,Y,-46)*G(0,-90,0), 9, 10, 2, function(x, B) P(x, V(9.04,10,1.9), B*CF(0,5,0.02), DO(S.tuong,0.86), LM) VACH(x, B*CF(0,0,0.03), 9, 10, 1.9, 2.9) P(x, V(9,1.2,2.6), B*CF(0,0.6,-0.3), S.chan, LM) P(x, V(0.16,8.4,0.1), B*CF(-4.3,5.4,-0.95), DEM, M.Slate, NHE) for i = 0, 2 do P(x, V(2.2-i*0.5,0.05,0.12), B*CF(-1.4+i*1.1,1.26,-1.58), DO(S.sang,1.1), M.Slate, NHE) end
		-- dấu hiệu: ánh nến lọt qua khe bên bản lề, đứt quãng
		for _, q in {{1.6,0.5},{3.1,0.9}} do P(x, V(0.045,q[2],0.05), B*CF(-4.34,q[1]+q[2]/2,-1.0), C3(74,42,22), M.Neon, NHE) end end)
	-- dấu hiệu: ba vệt đá miết hình cung trên sàn trước tường, mòn đứt quãng
	do local o = V(XV+1,0,-50.3) for i, r in {4.6,6.3,7.9} do for j = 0, 10 do if (i*5+j*3)%9 > 1 then local e = rad(84-j*(6.4-i*0.6)) local q, w = o+V(cos(e)*r,0,sin(e)*r), r*rad(6.4-i*0.6)*1.02
		P(m, V(0.13+(j%3)*0.05,0.16,w), CF(q.X,Y+0.232,q.Z)*G(0,-math.deg(e),0), DO(S.sang,1.15), M.Slate, NHE) end end end end
	-- trong buồng: dây chuông buông từ trần, giường rơm, bàn nến, chuông nhỏ, vạch đếm ngày trên vách
	local X = CF(-29,Y,0) local k = KHOI(m, X)
	for i, q in {{-1.8,-58.6},{0.4,-60.4},{2.4,-57.6}} do local y1 = ({5.2,3.4,9})[i] THANH(m, V(-29+q[1],65,q[2]), V(-29+q[1]+0.3,Y+y1,q[2]), 0.34, C3(120,100,72), FB) k(0.8,1.4,0.8,q[1]+0.3,y1-0.5,q[2],S.vai,FB) k(0.5,0.4,0.5,q[1]+0.3,y1+0.5,q[2],C3(120,100,72),FB) k(1.6,0.4,1.6,q[1],22.8,q[2],S.go2,WD) end
	k(9.8,1,1,0,21.6,-59,S.go2,WD) k(3,0.9,6.6,3.1,0.5,-35.6,S.go2,WD) k(2.7,0.5,6.2,3.1,1.1,-35.6,C3(122,104,72),M.Grass) k(2.8,0.3,3,3.1,1.45,-34.4,S.vai,FB,G(2,3,0)) k(2,0.6,1.3,3.1,1.6,-38,C3(112,104,90),FB)
	BAN(m, X*CF(-3.2,0.1,-46)*G(0,90,0), 5.4, 2.6, 2.9) k(1.5,0.24,1.1,-3.2,3,-47.2,C3(140,126,98),M.SmoothPlastic,G(0,18,0)) k(1.4,0.2,1,-3.1,3.15,-47,C3(74,46,40),M.Leather,G(0,-8,0)) k(1.5,1.7,1.5,-0.6,0.9,-46.8,S.go2,WD,G(0,20,0)) NB(nb, "nenan", X*CF(-3.3,2.95,-44.7), NENCUM, {va=false})
	HA.NON(m, X*CF(-2.8,0.1,-39.6)*G(0,0,14), 1.5, 1.5, 0.8, 0.8, 2.3, MAU(S.vang2,ME), ME) k(1.9,0.3,1.9,-2.8,0.25,-39.6,S.vang2,ME,G(0,0,14))
	for i = 0, 17 do k(0.06,0.9,0.09,-4.95,5.4-math.floor(i/6)*1.5,-52.4+i%6*0.42,DO(S.sang,1.15),M.Slate,G(90,0,0)*G(90,0,0),NHE) end
	THUNG(m, X*CF(2.8,0.1,-30)*G(0,14,0), 2.6) THUNG(m, X*CF(-3,0.1,-32.4)*G(0,-9,0), 2.1) DOVO(m, X*CF(0,0.1,-24), 12, 3.4, 1.8)
	VC(V(2.8,3,5.6), CF(-32.2,Y+1.5,-46)) VC(V(3.2,1.4,6.8), CF(-25.9,Y+0.7,-35.6)) DENM(CF(-31.6,Y+6.6,-45), LUA, 22, 0.9) DENM(CF(-29,Y+9,-59), LANH, 20, 0.6)
	RUONG("BuongChuong", CF(-29,Y+0.3,-63.4)*G(0,180,0), 3, "quy") end
task.wait()

---------------------------------------------------------------- 2. hầm mộ sau nhà nguyện: chui qua tường nứt bên phải bàn thờ
do local TAM = V(-310,0,-295) local F = CFrame.lookAt(TAM, TAM+V(0.669,0,0.743)) local NX for _, e in BC.diem do if e.loai == "NhaNguyen" and e.x == -355 then NX = F:PointToObjectSpace(V(e.x,0,e.z)) end end local BN = F*CF(NX.X,0,NX.Z)
	local m = NHOM("HamMo", g) local k = KHOI(m, BN) local x1, x2, z1, z2 = -6.4, 12.8, 25, 40 local xm, zm, w, l = (x1+x2)/2, (z1+z2)/2, x2-x1, z2-z1
	local CN = KHO:FindFirstChild("CoQuan") if not CN then error("chưa có nhóm CoQuan: chạy phần co-quan trước") end
	local cu = CN:FindFirstChild("TuongNut_HamMo") if cu then cu:Destroy() end CS:AddTag(MOC(CN, "TuongNut", "HamMo", BN*CF(7.2,1.4+3.45,19.4), V(6,6.9,2)), "CoQuan_TuongNut")
	-- nền, ngách thấp nối lưng nhà nguyện, phòng chính
	k(w+6,1.2,l+6,xm,0.6,zm,S.chan) k(12,1.2,5,7.2,0.6,22.6,S.chan) for i = 0, 3 do for j = 0, 3 do k(4.5,0.3,3.4,x1+2.5+i*4.75,1.3,z1+2.1+j*3.65,DO(S.nga,R(0.68,0.86)),M.Slate,G(R(-0.4,0.4),R(-1,1),R(-0.4,0.4))) end end k(6,0.3,5.4,7.2,1.27,22.6,DO(S.nga,0.72),M.Slate)
	for s = -1, 1, 2 do k(2,7.2,4.8,7.2+s*4,5,22.7,S.tuong) end k(10,1.4,5,7.2,9,22.8,S.nga) k(11,0.6,5.4,7.2,9.9,22.8,S.sang)
	k(x2-10.2+2,10.4,2,(x2+2+10.2)/2,6.4,z1-1,S.tuong) k(4.2-x1+2,10.4,2,(4.2+x1-2)/2,6.4,z1-1,S.tuong) k(6.1,3.4,2,7.2,9.9,z1-1,S.tuong)
	for s = -1, 1, 2 do local x = s < 0 and x1-1 or x2+1 k(2,10.4,l,x,6.4,zm,S.tuong) VACH(m, BN*CF(x,1.2,zm)*G(0,s*-90,0), l, 10.4, 2, 2.9) VACH(m, BN*CF(x,1.2,zm)*G(0,s*90,0), l, 10.4, 2, 2.9) k(3.2,2.6,l+4.4,x+s*0.4,1.3,zm,S.chan) for i = 0, 2 do k(1.6,9.6,2.4,x+s*1.5,5.6,z1+0.6+i*(l-1.2)/2,S.nga) k(1.6,1.6,2.4,x+s*1.5,11.2,z1+0.6+i*(l-1.2)/2,S.sang,LM,G(0,s*-90,0),nil) end end
	k(w+4,10.4,2,xm,6.4,z2+1,S.tuong) VACH(m, BN*CF(xm,1.2,z2+1), w+4, 10.4, 2, 2.9) VACH(m, BN*CF(xm,1.2,z2+1)*G(0,180,0), w+4, 10.4, 2, 2.9) k(w+6,2.6,3,xm,1.3,z2+1.6,S.chan)
	-- mặt lưng ngoài trời: cửa mộ xây bịt, dấu cho người để ý
	CUNG(m, BN*CF(xm,6.4,z2+2.3), 2.8, 3.6, 0.8, 1, 5, S.sang, LM) for s = -1, 1, 2 do k(0.9,6.4,1,xm+s*3.2,3.2,z2+2.3,S.nga) end for i = 0, 6 do for j = 0, 1 do k(2.6,1.1,0.5,xm+(j-0.5)*2.7,0.9+i*1.2,z2+2.15,DO(S.tuong,R(0.62,0.8)),LM,G(0,0,R(-1.5,1.5))) end end
	-- mái hồi dốc hai bên, phiến đá xếp lớp; trần trong là vòm đá
	for _, z in {z1-1,z2+1} do TAMG(m, BN*CF(xm,11.6,z), w/2+2, 6.4, 1.8, S.tuong, LM) end for s = -1, 1, 2 do local a, b = (BN*CF(xm+s*(w/2+3),11,zm)).Position, (BN*CF(xm,18.6,zm)).Position local u = (b-a).Unit for j = 0, 3 do P(m, V((b-a).Magnitude+0.4,0.8,(l+5)/4+0.1), CFrame.fromMatrix((a+b)/2+BN.LookVector*(-(j-1.5)*(l+5)/4),u,(BN.LookVector:Cross(u)*s).Unit), DO(S.nga,0.72+(j%2)*0.07), LM) end end k(1,0.9,l+5.6,xm,18.7,zm,S.sang) k(0.8,4,0.8,xm,20.6,z2+1.4,S.nga) k(2.8,0.8,0.7,xm,21.4,z2+1.4,S.nga)
	for i = 0, 2 do CUNG(m, BN*CF(xm,8.4,z1+1.4+i*(l-2.8)/2), w/2-0.6, 7, 0.9, 1.3, 6, S.nga, LM) for s = -1, 1, 2 do k(1.1,7.4,1.4,xm+s*(w/2-0.4),5,z1+1.4+i*(l-2.8)/2,S.nga) end end
	-- ba hòm đá, hòm giữa bật nắp; hốc xương, nến
	for i, x in {x1+2.7,x2-2.7} do local X = BN*CF(x,1.4,zm+1.2) P(m, V(4,0.6,8.4), X*CF(0,0.3,0), S.chan, LM) P(m, V(3.4,2.2,7.6), X*CF(0,1.6,0), S.tuong, LM) P(m, V(3.9,0.6,8), X*CF(i == 1 and 0 or 0.7,2.95,0)*G(0,i == 1 and 0 or 9,0), S.sang, LM) P(m, V(1.4,0.8,5), X*CF(i == 1 and 0 or 0.7,3.6,0)*G(0,i == 1 and 0 or 9,0), S.nga, LM) P(m, V(0.9,0.9,0.9), X*CF(i == 1 and 0 or 1,3.7,3), S.nga, LM) VC(V(4,4,8.4), X*CF(0,2,0)) end
	for i = 0, 4 do local x = xm-6+i*3 k(2.1,2.3,0.3,x,7.6,z2-0.1,DEM,M.Slate) k(2.5,0.4,0.9,x,6.3,z2-0.3,S.sang) for j = 0, 1 do k(0.7,0.66,0.66,x-0.4+j*0.8,6.85,z2-0.45,C3(150,140,118),M.SmoothPlastic,G(0,i*23+j*40,0)) end end
	for i, q in {{x1+1,z1+1.2},{x2-1,z2-1.2},{xm-3.4,z2-1.6}} do NB(nb, "nenan", BN*CF(q[1],1.4,q[2])*G(0,i*70,0), NENCUM, {va=false}) end DOVO(m, BN*CF(x1+3,1.4,z1+2), 7, 2.4, 1.5) DENM(BN*CF(xm-2,7,z2-3), LUA, 24, 0.9) DENM(BN*CF(7.2,6,z1+1), LUA, 14, 0.5)
	-- va chạm
	VC(V(w+4,1.4,l+4), BN*CF(xm,0.7,zm)) VC(V(12,1.4,5), BN*CF(7.2,0.7,22.6)) for s = -1, 1, 2 do VC(V(2,8,5.2), BN*CF(7.2+s*4,5,22.8)) VC(V(2.4,14,l+4), BN*CF(xm+s*(w/2+1),7,zm)) VC(V(1.4,12,1.4), BN*CF(xm+s*(w/2-0.4),6,z1+1.4+(l-2.8)/2)) end VC(V(10,2,5.2), BN*CF(7.2,9.4,22.8)) VC(V(4.2-x1,12,2), BN*CF((4.2+x1)/2,7,z1-1)) VC(V(x2-10.2,12,2), BN*CF((x2+10.2)/2,7,z1-1)) VC(V(6,5,2), BN*CF(7.2,10.9,z1-1)) VC(V(w+4,14,2.4), BN*CF(xm,7,z2+1)) for s = -1, 1, 2 do VC(V(13.4,1,l+5), BN*CF(xm+s*5.8,14.7,zm)*G(0,0,s*-31.5)) end
	RUONG("HamMo", BN*CF(xm,1.45,z2-2.6), 2, "quy") end
task.wait()

---------------------------------------------------------------- 3. lòng chóp tháp đổ: một con quái canh, rương ở chỗ hẹp phía trong
do local a, b = V(-350,9,14), V(-399,3,-16) local ra = V(49,0,30).Unit local D = CFrame.lookAt(V(a.X,0,a.Z), V(b.X,0,b.Z)) -- -Z đi vào trong
	local m = NHOM("LongChop", g) local k = KHOI(m, D)
	for _, y in {7,16,25} do for i = 0, 3 do local T2 = CFrame.lookAt(a,b)*G(-90,0,0) local r = 13*(1-y/58)*0.9 local q = T2*CF(0,y,0)*G(0,45*i+(y%2)*22,0) local p1, p2 = (q*CF(0,0,-r)).Position, (q*CF(r*0.7,0,-r*0.68)).Position if i ~= 1 and p1.Y > 1 and p2.Y > 1 then THANH(m, p1, p2, 0.8, S.go2, WD) end end end -- kèo gỗ gãy
	THANH(m, (D*CF(-6.4,0.2,-6)).Position, (D*CF(-2,14,-12)).Position, 1, S.go2, WD) THANH(m, (D*CF(5.6,0.2,-15)).Position, (D*CF(1.6,12,-19)).Position, 0.9, S.go, WD)
	k(0.5,9,0.5,5.4,0.7,-9,S.vang2,ME,G(84,20,0)) k(3.6,0.5,0.5,5.8,0.9,-12,S.vang2,ME,G(4,30,0)) -- cột thu lôi rơi
	DOVO(m, D*CF(-5,0,-15), 14, 2.6, 2.2) DOVO(m, D*CF(4.6,0,-21), 10, 2, 1.7) DOVO(m, D*CF(0,0,-33.6), 16, 3, 2.6) for i = 0, 3 do k(R(1.8,2.6),R(4,7),2,-3.6+i*2.4,2.4,-35.6,DO(S.tuong,R(0.85,1)),LM,G(R(-9,9),R(-12,12),R(-9,9))) end VC(V(12,14,3), D*CF(0,7,-35.4))
	for i, q in {{-2.6,-25.6},{2.8,-27}} do NB(nb, "nenan", D*CF(q[1],0,q[2])*G(0,i*70,0), NENCUM, {va=false}) end k(3,0.24,2.4,-3.6,0.12,-22,S.vai,FB,G(0,24,0)) k(1.1,1,1.1,-3.8,0.5,-19.6,C3(112,104,90),FB,G(0,12,0))
	DENM(D*CF(-3,13,13), LANH, 30, 0.8) DENM(D*CF(0,6.4,-26), LUA, 22, 1) DENM(D*CF(0,11,-9), LANH, 24, 0.6) RUONG("LongChop", D*CF(0,0.1,-30)*G(0,180,0), 2, "go") QUAI("LongChop", D*CF(0,0.1,-17)*G(0,180,0), 2) end
task.wait()

---------------------------------------------------------------- 4. kho vũ khí cũ trong tháp góc cạnh sân tập
do local p, a, b = V(342,0,-486), V(558,0,-198), V(36,0,-576) local r = ((p-a).Unit+(p-b).Unit) if r:Dot(p) < 0 then r = -r end local B = CFrame.lookAt(p, p+r) -- +Z quay vào thành
	local m = NHOM("KhoVuKhi", g) local k = KHOI(m, B) local tan8 = math.tan(pi/8)
	for i = 0, 3 do P(m, V(34*tan8,0.4,34), B*CF(0,0.1-i*0.004,0)*G(0,45*i,0), DO(S.nga,0.62+(i%2)*0.04), M.Slate) P(m, V(34*tan8,1,34), B*CF(0,15.4+i*0.004,0)*G(0,45*i,0), S.bong, LM) end for i = -2, 2 do k(1.4,1.3,33-math.abs(i)*5,i*5.6,14.3,0,S.go2,WD) end k(31,1.2,1.6,0,13.2,0,S.go2,WD) for i = 0, 7 do local F = B*G(0,45*i,0) if i ~= 4 then VACH(m, F*CF(0,0,-17.8)*G(0,180,0), 13.6, 14.6, 2.4, 2.9) end P(m, V(1.8,14.8,1.8), B*G(0,45*i+22.5,0)*CF(0,7.4,-17.4), S.nga, LM) end
	for _, vl in {M.Grass,M.LeafyGrass} do W.Terrain:ReplaceMaterial(Region3.new(p-V(16,8,16),p+V(16,8,16)):ExpandToGrid(4), 4, vl, M.Ground) end -- không để cỏ mọc trong kho
	local TG = B*CF(0,0,17.8)*G(0,180,0)
	TUONGGIA("KhoVuKhi", TG, 7.2, 10, 2.4, function(x, X) P(x, V(7.24,10,2.3), X*CF(0,5,0.02), DO(S.tuong,0.96), LM) VACH(x, X*CF(0,0,0.03), 7.2, 10, 2.3, 2.9) P(x, V(0.14,8.6,0.1), X*CF(3.45,5,-1.16), DEM, M.Slate, NHE) for i = 0, 2 do P(x, V(0.1,1.3-i*0.3,0.08), X*CF(1.2+i*0.5,4.2,-1.17)*G(0,0,14), DO(S.sang,1.1), M.Slate, NHE) end end)
	-- giá giáo mác dựa vách, giá kiếm, khiên treo, hình nộm mặc giáp, thùng hòm, cờ cũ
	local function GIAGIAO(x, X) local q = KHOI(x, X) for _, y in {2,6} do q(8.6,0.5,0.7,0,y,0,S.go,WD) end for s = -1, 1, 2 do q(0.6,6.8,0.9,s*4,3.4,0,S.go2,WD) end for i = -3, 3 do if i ~= 1 then local h = 9.4+(i%3)*0.7 q(0.24,h,0.24,i*1.1,h/2+0.2,-0.5,S.go,WD,G(5,0,i%2*2)) q(0.7,1.6,0.14,i*1.1,h+0.9,-1.35,S.thep,ME,G(5,0,45)) q(0.3,0.5,0.3,i*1.1,h-0.1,-1.25,S.vang2,ME,G(5,0,0)) end end end
	local function GIAKIEM(x, X) local q = KHOI(x, X) q(7,0.4,1.8,0,1.2,0,S.go,WP) q(7,0.4,1.4,0,3.4,0.4,S.go,WP) for s = -1, 1, 2 do q(0.5,4,2,s*3.3,2,0.1,S.go2,WD) end for i = -2, 2 do if i ~= 0 then q(0.55,4.6,0.14,i*1.2,3.7,-0.3,S.thep,ME,G(-14,0,0)) q(1.5,0.26,0.32,i*1.2,5.9,0.24,S.vang2,ME,G(-14,0,0)) q(0.26,1.2,0.26,i*1.2,6.6,0.42,S.go2,M.Leather,G(-14,0,0)) end end end
	local function KHIEN(x, X, c) local q = KHOI(x, X) q(2.8,2.4,0.3,0,0.9,0,c,ME) for s = -1, 1, 2 do P(x, V(0.3,1.9,1.4), X*CF(s*0.7,-1.25,0)*G(180,s*90,0), c, ME, WG) end q(0.34,4,0.42,0,0,-0.03,S.vang2,ME) q(2.9,0.34,0.42,0,1,-0.03,S.vang2,ME) end
	local function NOM(x, X) local q = KHOI(x, X) q(2.4,0.4,2.4,0,0.2,0,S.go2,WD) q(0.5,4,0.5,0,2,0,S.go2,WD) HA.NON(x, X*CF(0,3,0), 0.9, 0.7, 1.35, 0.85, 2.6, MAU(S.thep,ME), ME) for s = -1, 1, 2 do q(1.2,0.7,1.5,s*1.6,5.4,0,S.thep2,ME,G(0,0,s*-22)) end q(1.3,1.5,1.3,0,6.7,0,S.thep,ME,G(0,45,0)) q(1.3,0.26,1.35,0,6.7,0,DEM,M.Slate,G(0,45,0)) q(0.24,1.7,1.7,0,7.2,0.2,S.vai,FB) q(1.6,2.8,0.2,0,2.4,-0.75,S.vai,FB) end
	local function MAT(i, sau) return B*G(0,45*i,0)*CF(0,0.3,-16.4+sau)*G(0,180,0) end -- trước vách thứ i, -Z nhìn vào giữa phòng
	for _, q in {{1,GIAGIAO,"giagiao"},{7,GIAGIAO,"giagiao"},{2,GIAKIEM,"giakiem"},{6,GIAKIEM,"giakiem"}} do NB(nb, q[3], MAT(q[1],1.3), q[2], {va=false}) VC(V(9,7,2.4), MAT(q[1],1.2)*CF(0,3.5,0)) end
	for _, q in {{2,-2.6},{2,2.6},{6,0}} do NB(nb, "khienan", MAT(q[1],0.3)*CF(q[2],9.6,0), function(x, X) KHIEN(x, X, C3(86,82,78)) end, {va=false}) end for _, q in {{3,-2.2},{5,2.2}} do NB(nb, "nomgiap", MAT(q[1],2.2)*CF(q[2],0,0), NOM, {va=false}) VC(V(2.6,7,2.6), MAT(q[1],2.2)*CF(q[2],3.5,0)) end
	THUNG(m, B*CF(-9.4,0.3,9)*G(0,30,0), 3) THUNG(m, B*CF(-9.2,3.4,9.2)*G(0,12,0), 2.2) THUNG(m, B*CF(9.6,0.3,9.4)*G(0,-24,0), 2.8) VC(V(3.4,5.6,3.4), B*CF(-9.4,3,9)*G(0,30,0)) VC(V(3.2,3,3.2), B*CF(9.6,1.7,9.4)*G(0,-24,0))
	k(5.4,0.16,8.6,0,0.36,-5,S.vai,FB,G(0,4,0)) for i = -1, 1 do k(1.5,R(8,9.4),0.12,i*1.5,9,-16.1,i == 0 and S.vai or DO(S.vai,0.8),FB,G(2,0,R(-2,2))) end k(5.6,0.4,0.4,0,13.4,-16,S.go2,WD) BAN(m, B*CF(6,0.3,-3)*G(0,70,0), 6, 2.8, 3) VC(V(6,3.2,2.8), B*CF(6,1.9,-3)*G(0,70,0)) KHOI(m, B*CF(6,3.4,-3)*G(0,70,0))(3.8,0.14,0.5,0.4,0,0,S.thep,ME,G(0,16,0))
	NB(nb, "nenan", B*CF(6.4,3.3,-4.8), NENCUM, {va=false}) XICH(m, (B*CF(0,13,2)).Position, (B*CF(0,9.6,2)).Position) HA.LONG(nb, B*CF(0,8,2), 1.2, {30,1}) DENM(B*CF(0,8,-9), LUA, 26, 0.7) DOVO(m, B*CF(-5,0.3,-1), 8, 2.4, 1.3)
	RUONG("KhoVuKhi", B*CF(0,0.35,-12.4)*G(0,180,0), 3, "quy") end
task.wait()

---------------------------------------------------------------- ba buồng kín trong ngõ phố: ngõ đã có tường nứt ở một đầu, bịt thêm đầu kia, rương ở giữa. {số ngõ, cách tường cũ, bậc}
do local CN, tia = KHO.CoQuan, RaycastParams.new() tia.RespectCanCollide = true local function XA(o, d) local r0 = W:Raycast(o, d, tia) return r0 and r0.Distance or 999 end
	local NGO = {{36,513,0},{-180,-468,45},{252,414,90}} for i, q in {{1,-13,1},{2,-10.5,1},{3,15,2}} do local s = NGO[q[1]] local a = rad(s[3]) local d = V(cos(a),0,sin(a)) local n = V(-d.Z,0,d.X)
		local o = V(s[1],4,s[2])+d*q[2] local l, r = XA(o,-n*20), XA(o,n*20) if l+r > 17 then print("CHƯA ĐẶT ĐƯỢC: buồng ngõ", i, l+r) continue end local t = o+n*(r-l)/2 local ra = d*math.sign(q[2]) local ten = "NgoKin"..i
		local cu = CN:FindFirstChild("TuongNut_"..ten) if cu then cu:Destroy() end CS:AddTag(MOC(CN, "TuongNut", ten, CFrame.lookAt(V(t.X,6,t.Z), V(t.X,6,t.Z)+ra), V(l+r+0.6,13,1.8)), "CoQuan_TuongNut")
		local g0 = V(s[1],4,s[2])+d*q[2]*0.5 local l2, r2 = XA(g0,-n*20), XA(g0,n*20) local c = g0+n*(r2-2.2) local y = W:Raycast(c, V(0,-9,0), tia) RUONG(ten, CFrame.lookAt(V(c.X,y and y.Position.Y or 0,c.Z), V(c.X,y and y.Position.Y or 0,c.Z)-n), q[3], "go") DENM(CF(g0.X,7,g0.Z), LANH, 14, 0.4) print("ngõ kín", i, "rộng", l+r, "lòng", l2+r2) end end

local function KHONGCHAN() for _, p in g:GetDescendants() do if p:IsA("BasePart") and p.Parent ~= chan and p.Name ~= "Chan" then p.CanCollide, p.CanTouch, p.CanQuery = false, false, false if p.Size.Magnitude < 9 then p.CastShadow = false end end end end
KHONGCHAN() local lc = g.LongChop lc:SetAttribute("Tam", V(-363,0,6)) lc:SetAttribute("Xa", 160) lc:AddTag("XaGan") -- chỉ thấy qua khe nên xa là ẩn
local giu = {} for _, x in g:GetChildren() do if x.Name:find("^TuongGia_") then x.Parent = nil table.insert(giu, x) end end XONG(g, 60) for _, x in giu do x.Parent = g end KHONGCHAN()
