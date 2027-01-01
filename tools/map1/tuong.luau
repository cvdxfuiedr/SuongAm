-- Tường thành còn lại: đoạn 3 tới 10, bảy tháp góc, cổng phụ tây bắc, chỗ tường vỡ phía đông, lối tường sập phía tây, thang lên mặt tường, ba cỗ nỏ lớn.
-- Đoạn 1, 2, 11 và cổng chính nằm ở cong.luau; khuôn tường và tháp chép từ đó. -Z của mọi khung hướng ra ngoài thành.
local g = MOI("TuongThanh") NGAU = Random.new(808)
--@chep cong.luau | S.tuong, S.bong = DO(S.tuong | local function CHANTHAP(
--@chep cong.luau | local LT = 31.5 | for _, q in {{13,585,40
local MT = 50.9 -- mặt đi trên tường
local function TIM(m, B, x, y, z, dx, dy, dz) for _, p in m:GetChildren() do if p:IsA("BasePart") then local q = B:PointToObjectSpace(p.Position) if math.abs(q.X-x) <= dx and math.abs(q.Y-y) <= dy and math.abs(q.Z-z) <= dz then p:Destroy() end end end end
-- đoạn chừa chỗ cho thang: bỏ lan can trong
local function TUONGTHANG(m, B) TUONGMAU(m, B) TIM(m, B, 0, 52.2, 9.8, 1, 0.3, 0.3) for s = -1, 1, 2 do P(m, V(9.4,2.6,1.1), B*CF(s*11,52.2,9.8), S.tuong, LM) P(m, V(1.8,4,1.8), B*CF(s*6.6,52.9,9.8), S.nga, LM) P(m, V(2.3,0.6,2.3), B*CF(s*6.6,55.1,9.8), S.sang, LM) end end
-- đoạn mẻ răng: mất ba răng cưa, tường chắn lở, gạch rơi trên lối đi
local function TUONGNUT(m, B) TUONGMAU(m, B) TIM(m, B, 3, 55.6, -12, 7.6, 2.2, 1.4) TIM(m, B, 0, 51.2, -12, 1, 0.4, 0.4)
	for i, h in {4,4,3.6,2.2,1.2,0.7,1.6,3,4} do P(m, V(LT/9+0.02,h,1.7), B*CF(-LT/2+(i-0.5)*LT/9,49.2+h/2,-12), S.tuong, LM) if h < 4 then P(m, V(2.4,0.9,2), B*CF(-LT/2+(i-0.5)*LT/9,49.4+h,-12)*G(R(-9,9),R(-14,14),R(-12,12)), S.nga, LM) end end
	for i = 1, 9 do P(m, V(R(1.2,2.8),R(0.8,1.6),R(1.2,2)), B*CF(R(-4,8),51.3,R(-10,-4))*G(R(-24,24),R(0,360),R(-24,24)), DO(S.tuong,R(0.86,1)), LM) end
	for i, q in {{-1,40,3},{1.6,36,4},{-0.4,31.5,3.4},{2.2,27,3}} do THANH(m, (B*CF(q[1]+2,q[2]+q[3],-10.1)).Position, (B*CF(({1.6,-0.4,2.2,0.6})[i]+2,q[2]-0.6,-10.1)).Position, {0.55-i*0.08,0.3}, S.toi, M.Slate, NHE) end end
-- chòi gỗ chìa ra ngoài mặt tường, nửa mái đã cháy
local function CHOIGO(m, B) local C = B*CF(0,49.4,-15.4)
	for i = -3, 3 do local x = i*3.9 THANH(m, (C*CF(x,-7.6,4.4)).Position, (C*CF(x,-0.6,-2.6)).Position, 0.8, S.go2, WD) P(m, V(0.9,0.9,7.4), C*CF(x,-0.4,0.2), S.go, WD) P(m, V(0.8,9.6,0.8), C*CF(x,4.4,-3), S.go2, WD) THANH(m, (C*CF(x,8.8,-3.2)).Position, (C*CF(x,13.2,3.4)).Position, 0.7, S.go2, WD) end
	P(m, V(24.6,0.5,6.8), C*CF(0,0.2,0), S.go, WP) P(m, V(24.8,0.8,0.8), C*CF(0,8.9,-3), S.go, WD) P(m, V(24.8,0.8,0.8), C*CF(0,13.2,3.4), S.go, WD)
	for i = 0, 11 do local x = -11.7+i*2.13 if i ~= 7 then P(m, V(2,3.8-(i%3)*0.3,0.35), C*CF(x,2.3,-3.3)*G(0,0,R(-2,2)), DO(S.go,R(0.75,1.1)), WP) end if i%4 ~= 1 and i ~= 8 then P(m, V(2,2,0.35), C*CF(x,7.7,-3.3), DO(S.go,R(0.75,1.1)), WP) end
		if i < 7 or i == 9 then P(m, V(2,0.35,8.6-(i%3)*0.5), C*CF(x,11.4,-0.3)*G(-33.7,0,R(-2,2)), DO(S.go2,R(0.8,1.2)), WP) end end end
-- nỏ lớn trên giá xoay
local function NOLON(m, B) for s = -1, 1, 2 do THANH(m, (B*CF(s*2.8,0.3,2.6)).Position, (B*CF(0,4.4,0)).Position, 0.8, S.go2, WD) THANH(m, (B*CF(s*2.8,0.3,-2.2)).Position, (B*CF(0,4.4,0)).Position, 0.8, S.go2, WD) P(m, V(0.9,0.6,6.4), B*CF(s*2.8,0.3,0.2), S.go, WD) end P(m, V(6.4,0.6,0.9), B*CF(0,0.35,0.2), S.go, WD)
	local X = B*CF(0,5.2,0)*G(7,0,0) P(m, V(1.5,1.1,12.4), X*CF(0,0,0.6), S.go, WD) P(m, V(0.5,0.4,11.4), X*CF(0,0.72,0.2), S.go2, WD) P(m, V(2.6,2.4,1.4), X*CF(0,0.3,-5), S.go2, WD) for _, z in {-3.4,0,3.4} do P(m, V(1.8,1.4,0.5), X*CF(0,0,z), S.thep2, ME) end P(m, V(3.2,0.45,0.45), X*CF(0,-0.2,6.4), S.thep2, ME) P(m, V(0.45,3.2,0.45), X*CF(0,-0.2,6.4), S.thep2, ME)
	for s = -1, 1, 2 do local p = X*CF(s*0.9,0.5,-5) local q = X*CF(s*4.2,0.6,-4.7) local r = X*CF(s*7,0.7,-2.9) THANH(m, p.Position, q.Position, {0.55,1.1}, S.go, WD) THANH(m, q.Position, r.Position, {0.45,0.8}, S.go, WD) P(m, V(0.7,1.2,0.6), q, S.thep2, ME) THANH(m, r.Position, (X*CF(0,0.95,2.2)).Position, 0.16, S.nga, WD, NHE) end
	THANH(m, (X*CF(0,1.05,2)).Position, (X*CF(0,1.05,-7.4)).Position, 0.36, S.go2, WD) HA.NON(m, X*CF(0,1.05,-7.2)*G(-90,0,0), 0.9, 0.3, 0, 0, 1.8, MAU(S.thep,ME), ME)
	for i = 0, 4 do THANH(m, (B*CF(4.6+i*0.4,0.2,3.4-i*0.2)).Position, (B*CF(5+i*0.36,6.8,4.6)).Position, 0.3, S.go2, WD) end P(m, V(3.2,1.6,1.6), B*CF(5.6,0.8,3.6), S.go, WP) end
-- thang đá áp mặt trong tường: chiếu nghỉ ở x = 0, đi xuống về phía -x, dài 54
local NB_, CAOB, DAIB = 30, MT/30, 1.8
local function THANGDA(m, B) for i = 1, NB_ do local h = i*CAOB-CAOB/2 P(m, V(DAIB+0.02,h,8), B*CF(-5-(NB_-i+0.5)*DAIB,h/2,14.1), S.tuong, LM) P(m, V(DAIB+0.1,0.4,8.1), B*CF(-5-(NB_-i+0.5)*DAIB,h-0.15,14.1), DO(S.nga,0.9+(i*7%5)*0.04), LM) end
	for y = 4.6, 46, 4.6 do local x = -5-(NB_-y/CAOB)*DAIB P(m, V(-5-x,0.13,0.1), B*CF((x-5)/2,y,18.12), DO(S.tuong,0.66), M.Slate, NHE) end
	P(m, V(10.4,MT,8.6), B*CF(0,MT/2-0.05,14), S.tuong, LM) P(m, V(10.8,0.8,11.4), B*CF(0,MT-0.42,13.2), S.sang, LM) P(m, V(61,2.4,9.4), B*CF(-27,1.2,14.3)*CF(0,-1.1,0), S.chan, LM)
	local z = 18.3 local a, b = (B*CF(-59.4,0.4,z)).Position, (B*CF(-4.6,MT+0.4,z)).Position local up = V(0,1,0) THANH(m, a+up*1.3, b+up*1.3, {1.1,3.4}, S.tuong, LM) THANH(m, a+up*3.2, b+up*3.2, {1.7,0.6}, S.sang, LM) THANH(m, a-up*1.1, b-up*1.1, {1.5,0.6}, S.sang, LM)
	P(m, V(10,3.2,1.1), B*CF(0,MT+1.6,z), S.tuong, LM) P(m, V(10.6,0.6,1.7), B*CF(0,MT+3.4,z), S.sang, LM) P(m, V(1.1,3.2,8), B*CF(4.9,MT+1.6,14), S.tuong, LM) P(m, V(1.7,0.6,8.6), B*CF(4.9,MT+3.4,14), S.sang, LM)
	for _, q in {{-60,6.4},{-4.8,MT+5.4},{4.9,MT+5.4}} do P(m, V(2.2,q[2],2.2), B*CF(q[1],q[2]/2,z), S.nga, LM) P(m, V(2.8,0.7,2.8), B*CF(q[1],q[2],z), S.sang, LM) THAP4(m, B*CF(q[1],q[2]+0.3,z), 2.2, 3.4, S.nga, LM) end
	for _, q in {{0,MT-5},{-17,31},{-31,18},{-44,7.6}} do TRU(m, B*CF(q[1],0,18)*G(0,180,0), 2.6, {{0,q[2]*0.45,2.6},{q[2]*0.45,q[2],1.4}}) end
	for _, q in {{-8.6,4,22,8},{-24,3.6,11,6.6}} do local X = B*CF(q[1],0,18.2)*G(0,180,0) P(m, V(q[2]*2,q[3],0.3), X*CF(0,q[3]/2,0), S.toi, M.Slate) local f = ARC(q[2],q[4]) for i = -2, 2 do local u = i*q[2]*0.4 P(m, V(q[2]*0.4,f(u),0.3), X*CF(u,q[3]+f(u)/2,0), S.toi, M.Slate) end CUNG(m, X*CF(0,q[3],-0.4), q[2], q[4], 0.9, 1.2, 5, S.sang, LM) for s = -1, 1, 2 do P(m, V(0.9,q[3],1.1), X*CF(s*(q[2]+0.45),q[3]/2,-0.4), S.sang, LM) end end
end
local function DATTHANG(B) NB(nb, "thangda", B, THANGDA, {va=false,k=4}) local L0 = NB_*DAIB
	P0(chan, V(8,MT,L0), B*CF(-5-L0/2,MT/2,14.1)*G(0,-90,0)*G(0,180,0), C3(90,90,90), M.Slate, {trong=1,bong=false,lop="WedgePart"}) VC(V(10.4,MT,11.4), B*CF(0,MT/2,12.7))
	local goc = math.deg(math.atan2(MT,L0)) VC(V(math.sqrt(MT*MT+L0*L0),5,1.2), B*CF(-5-L0/2,MT/2+2,18.4)*G(0,0,goc)) VC(V(11,5,1.2), B*CF(0,MT+2.5,18.4)) VC(V(1.2,5,9), B*CF(4.9,MT+2.5,14)) VC(V(2.4,8,2.4), B*CF(-60,4,18.3)) end
-- chỗ tường sập phía tây: khúc bên chỗ trống, mép vỡ xiên từ mặt tường xuống chân. huong = 1: cao dần sang phải (+X của B). thang: mặt trong có chân thang đá, chừa trống
-- Số ngẫu nhiên riêng, để mọi đoạn tường khác dựng ra y như cũ. Đá vụn từ 2 stud trở lên có khối chặn đúng hình, nhỏ hơn thì không, khỏi vấp
local function TUONGSAP(B, huong, thang) local NG0, t0, n0, b0 = NGAU, S.tuong, S.nga, S.bong NGAU = Random.new(909+huong) S.tuong, S.nga, S.bong = DO(t0,1.3), DO(n0,1.25), DO(b0,1.5)
	local function DAVO(s, cf, mau) P(g, s, cf, mau or DO(S.tuong,R(0.8,1.02)), LM) if math.min(s.X,s.Y,s.Z) >= 2 then VC(s, cf) end end
	local n = 10 local b = LT/n local hn = {49,49,49,46.5,42,43.5,34,24.5,17,7.5} local ht = {49,49,47,43,44,36,27,20.5,9.5,4} -- mặt ngoài, mặt trong; lõi lấy khoảng giữa
	for i = 1, n do local x = (i-(n+1)/2)*b*-huong local a, c = hn[i], ht[i] local l = i <= 2 and MT-0.05 or (a+c)/2+R(-1.6,1)
		P(g, V(b+0.05,a,2.5), B*CF(x,a/2,-8.75), S.tuong, LM) P(g, V(b+0.05,c,2.5), B*CF(x,c/2,8.75), S.tuong, LM) LOI(V(b,l,15.1), B*CF(x,l/2,0), S.bong)
		VC(V(b,math.max(a,l),2.4), B*CF(x,math.max(a,l)/2,-8.8)) VC(V(b,math.max(c,1),2.4), B*CF(x,math.max(c,1)/2,8.8))
		if i > 2 then for _, q in {{a,-8.6,3},{l,-4,4.6},{l,2.4,5},{c,8.4,3}} do P(g, V(b*R(0.7,1.05),R(1.6,3),q[3]*R(0.85,1.1)), B*CF(x+R(-0.5,0.3)*huong,q[1]-0.3,q[2]+R(-0.5,0.5))*G(R(-11,11),R(-15,15),R(4,20)*huong), i%2 == 0 and S.nga or DO(S.tuong,R(0.9,1.08)), LM) end end
		-- hàng đá xây còn thò ra ở mặt vỡ, so le từng lớp
		local h2 = i < n and math.min(hn[i+1],ht[i+1]) or 0 for y = h2+2, math.min(a,c)-2, 4.2 do P(g, V(R(1.2,2.6),2.6,R(4,8)), B*CF(x-huong*(b/2+0.2),y,R(-4.5,4.5)), DO(S.nga,R(0.84,1)), LM) end end
	-- lan can còn sót, chân choãi và trụ ốp phía tường lành
	for i = 1, 2 do local x = (i-(n+1)/2)*b*-huong P(g, V(b,4-i*0.6,1.7), B*CF(x,49+(4-i*0.6)/2+0.4,-12), S.tuong, LM) P(g, V(b,2.6/i,1.1), B*CF(x,50.9+1.3/i,9.8), S.tuong, LM) P(g, V(b,0.8,4.4), B*CF(x,48.8,-11.2), S.sang, LM) P(g, V(b+0.05,1,18), B*CF(x,50.4,0), S.bong, LM) VC(V(b,8,2.4), B*CF(x,54,-12)) end
	local cx = huong*LT*0.17 P(g, V(LT*0.66,10,3.8), B*CF(cx,8,-11.9), S.chan, LM, WG) P(g, V(LT*0.66,3,4.6), B*CF(cx,1.5,-11.7), S.chan, LM) P(g, V(LT*0.66,0.6,5), B*CF(cx,3.1,-11.8), S.nga, LM) VC(V(LT*0.66,12,6), B*CF(cx,6,-11)) VACH(g, B*CF(cx,0,-8.75), LT*0.66, 17, 2.5, 4.1)
	TRU(g, B*CF(huong*11.6,0,-10), 4.6, {{0,16,6.4},{16,31,4}}) VC(V(4.6,16,6.4), B*CF(huong*11.6,8,-13.2))
	-- gạch vụn dồn về phía tường, không lấn quá mép khúc
	local function DONG(x0, z0, r, m) for k = 1, m do local t = (k-0.5)/m local d = r*t^0.6 local q = k*2.4 local s = (1-t)*3+R(2,3.2) DAVO(V(s*R(1,1.5),s*R(0.7,0.9),s), B*CF(x0+cos(q)*d,s*0.22+(1-t)*1.4,z0+sin(q)*d*0.8)*G(R(-20,20),R(0,360),R(-20,20))) end
		for k = 1, m do local q = R(0,6.28) local d = r*R(0.7,1.1) local s = R(0.7,1.5) P(g, V(s*1.4,s,s*1.1), B*CF(x0+cos(q)*d,s*0.25,z0+sin(q)*d*0.8)*G(R(-20,20),R(0,360),R(-20,20)), DO(S.tuong,R(0.8,1)), LM, NHE) end end
	DONG(-huong*6, -17, 7.5, 13) DONG(-huong*11, -5, 4, 6) if not thang then DONG(-huong*5, 17, 7.5, 12) end DONG(-huong*11.4, 5, 3.6, 5)
	S.tuong, S.nga, S.bong = t0, n0, b0 NGAU = NG0 end
---------------------------------------------------------------- đặt tường
local soD = 0
-- tháp KHO (kho vũ khí ẩn) có ruột rỗng: hai khúc tường chạm vào nó phải cắt theo lòng tháp bát giác
local KHO4 = V(342,0,-486) local KB do local p, a, b = KHO4, V(558,0,-198), V(36,0,-576) local r = ((p-a).Unit+(p-b).Unit) if r:Dot(p) < 0 then r = -r end KB = CFrame.lookAt(p, p+r) end
local function MEP(B, z1, z2) local t0 = KHO4-B.Position local ng = B.RightVector*math.sign(-t0:Dot(B.RightVector)) local lon = 0 for i = 0, 6 do local z = z1+(z2-z1)*i/6 for t = 0, 20, 0.1 do local q = KB:VectorToObjectSpace(ng*t-B.LookVector*(z-B:PointToObjectSpace(KHO4).Z)) local r = 0 for k = 0, 3 do r = math.max(r, math.abs(q.X*cos(k*pi/4)+q.Z*sin(k*pi/4))) end if r > 17 then break end lon = math.max(lon,t) end end
	return B:PointToObjectSpace(KHO4).X, math.sign(-t0:Dot(B.RightVector)), lon end -- x tâm tháp, hướng ra khỏi tháp, khoảng phải chừa
local function CAT(p, B, B1) B1 = B1 or B local L = B:ToObjectSpace(p.CFrame) local s, h, d = p.Size, 0, 0 local truc for _, q in {{"X",L.RightVector},{"Y",L.UpVector},{"Z",L.LookVector}} do h += math.abs(q[2].X)*s[q[1]]/2 d += math.abs(q[2].Z)*s[q[1]]/2 if math.abs(q[2].X) > 0.999 then truc = q[1] end end
	local tx, ra, chua = MEP(B1, L.Z-d, L.Z+d) local moc = tx+ra*chua local xa, gan = (L.X-moc)*ra+h, (L.X-moc)*ra-h if gan >= 0 then return end if xa <= 0.05 or not truc then if xa <= 0.05 or (L.X-moc)*ra < 0 then p:Destroy() end return end
	p.Size = V(truc == "X" and xa or s.X, truc == "Y" and xa or s.Y, truc == "Z" and xa or s.Z) p.CFrame = B*(L+V(moc+ra*xa/2-L.X,0,0)) end
local function TUONGCAT(B1) return function(m, B) TUONGMAU(m, B) for _, p in m:GetChildren() do if p:IsA("BasePart") then CAT(p, B, B1) end end end end -- B1: khung thật ngoài map, B: khung của khuôn
-- a, b hai đầu; ta, tb: đầu đó có tháp không; ds: kiểu từng đoạn (. thường, x mẻ răng, t có thang, v vỡ thủng về phía a, V vỡ về phía b, g kèm chòi gỗ, - trống hẳn, s sập về phía b, S sập về phía a)
local function DOAN(a, b, ta, tb, ds) a, b = V(a[1],0,a[2]), V(b[1],0,b[2]) local l, u = (b-a).Magnitude, (b-a).Unit local ra = V(-u.Z,0,u.X) if ra:Dot(a+b) < 0 then ra = -ra end
	local n = #ds local can = l-(ta and 17 or 0)-(tb and 17 or 0) if n*LT < can-0.1 or n*LT > l+0.5 then print("SỐ ĐOẠN SAI", a, b, n, "cần từ", can/LT, "tới", l/LT) end
	local d0 = ta and tb and (l-n*LT)/2 or ta and l-n*LT or 0
	for i = 1, n do local p, k = a+u*(d0+(i-0.5)*LT), ds:sub(i,i) local B = CFrame.lookAt(p, p+ra) soD += 1 local cat = (i == 1 and a == KHO4) or (i == n and b == KHO4)
		if k == "-" then continue elseif k == "s" or k == "S" then TUONGSAP(B, ((k == "S") == (B.RightVector:Dot(u) > 0)) and 1 or -1, k == "s")
		elseif k == "v" or k == "V" then local tr = B.RightVector:Dot(u) > 0 TUONGVO(B, (k == "v") == tr and 1 or -1) -- phía a thấp khi k = v
		else for _, q in NB(nb, cat and "tuongcat"..i or k == "x" and "tuongnut" or k == "t" and "tuongthang" or "tuong", B, cat and TUONGCAT(B) or k == "x" and TUONGNUT or k == "t" and TUONGTHANG or TUONGMAU, {va=false,k=4}) do if q.Material ~= LM then q.CastShadow = false end end
			local l1, l2 = LOI(V(LT,MT-0.05,15.1), B*CF(0,(MT-0.05)/2,0)), VC(V(LT,12,6), B*CF(0,6,-11)) if cat then CAT(l1, B) CAT(l2, B) end VC(V(LT,8,2.4), B*CF(0,54,-12)) VC(V(LT,1.6,4), B*CF(0,MT-0.8,8.6))
			if k == "t" then for s = -1, 1, 2 do VC(V(10.4,3,1.2), B*CF(s*10.6,MT+1.4,9.8)) end DATTHANG(B) else VC(V(LT,3,1.2), B*CF(0,MT+1.4,9.8)) end
			if k == "g" then NB(nb, "choigo", B, CHOIGO, {va=false,k=4}) VC(V(25,6,1), B*CF(0,52,-18.6)) end end end end
DOAN({414,450}, {572,162}, true, true, "..xgt.x..g") task.wait()
DOAN({572,162}, {568,36}, true, false, ".x.V") DOAN({563,-68}, {558,-198}, false, true, "v.g.") task.wait()
DOAN({558,-198}, {342,-486}, true, true, ".xg...xt..g") task.wait()
DOAN({342,-486}, {36,-576}, true, true, "g..t.x..g.") task.wait()
DOAN({36,-576}, {-306,-512}, true, true, ".xg....xg..") task.wait()
DOAN({-306,-512}, {-421,-394}, true, false, ".x...") DOAN({-446,-368}, {-558,-252}, false, true, "..x.g") task.wait()
DOAN({-558,-252}, {-584,126}, true, true, "..gxt.s-S.g.") task.wait()
DOAN({-584,126}, {-386,460}, true, true, ".x..xgt..xg.") task.wait()
print("đoạn tường", soD)
-- tháp thứ 4 ruột rỗng, mặt trong có hốc 7,2 x 10 (tường giả bịt, đồ trong kho ở phong-an.luau)
local function THAPKHO(m, B) THAPTRON(m, B) local F = B*G(0,180,0) TIM(m, F, 0, 5, -19.5, 3.4, 5.1, 2.6) P(m, V(7.24,8,2.4), F*CF(0,14,-17.8), S.tuong, LM) P(m, V(8.6,1.2,3.4), F*CF(0,10.6,-19.6), S.sang, LM) P(m, V(7.4,3.4,2.4), F*CF(0,12.9,-20), S.chan, LM, WG)
	for s = -1, 1, 2 do P(m, V(4.9,13,4.4), F*CF(s*6.05,8.5,-21.1), S.chan, LM, WG) P(m, V(6.1,2.6,5), F*CF(s*6.65,1.3,-21), S.chan, LM) P(m, V(0.9,10,1.6), F*CF(s*4.05,5,-19.6), S.nga, LM) end end
local function CHANKHO(B) for k = 0, 7 do local F = B*G(0,45*k,0) if k ~= 4 then VC(V(46*tan8,15,6.4), F*CF(0,7.5,-19.8)) else for s = -1, 1, 2 do VC(V(5.93,15,6.4), F*CF(s*6.56,7.5,-19.8)) end VC(V(7.2,5,6.4), F*CF(0,12.5,-19.8)) end if k < 4 then VC(V(42*tan8,47,38), F*CF(0,38.5,0)) end end end
-- bảy tháp góc: mặt quay theo phân giác, bốn tháp có mái
local TG = {{414,450},{572,162},{558,-198},{342,-486},{36,-576},{-306,-512},{-558,-252},{-584,126},{-386,460}}
for i = 2, 8 do local p = V(TG[i][1],0,TG[i][2]) local a, b = V(TG[i-1][1],0,TG[i-1][2]), V(TG[i+1][1],0,TG[i+1][2]) local r = ((p-a).Unit+(p-b).Unit) if r:Dot(p) < 0 then r = -r end local B = CFrame.lookAt(p, p+r)
	if i == 4 then NB(nb, "thapkho", B, THAPKHO, {va=false,k=4}) CHANKHO(B) for k = 0, 3 do LOI(V(33.4*tan8,48.8-k*0.05,33.4), B*CF(0,40.6,0)*G(0,45*k,0)) end continue end
	NB(nb, "thaptron", B, THAPTRON, {va=false,k=4}) for k = 0, 3 do local e = LOI(V(33.4*tan8,65,33.4), B*CF(0,32.5,0)*G(0,45*k,0)) e.Size -= V(0,k*0.05,0) VC(V(46*tan8,14,46), B*CF(0,7,0)*G(0,45*k,0)) VC(V(42*tan8,62,38), B*CF(0,31,0)*G(0,45*k,0)) end
	if i%2 == 1 or i == 8 then NB(nb, "maitron", B*CF(0,65.8,0), function(m, X) BATGIAC(m, X, 27, 11, S.tuong) for k = 0, 7 do local F = X*G(0,45*k,0) P(m, V(3,5,0.4), F*CF(0,5.6,-13.5), S.toi, M.Slate) CUNG(m, F*CF(0,7.6,-13.6), 1.7, 2.2, 0.6, 0.9, 2, S.nga, LM) end BATGIAC(m, X*CF(0,11,0), 30, 0.9, S.sang) MAINHON(m, X*CF(0,11.8,0), 16.6, 31, 8) end, {va=false,k=4}) end end
task.wait()
-- ba cỗ nỏ lớn, đúng chỗ BC.diemThem
for _, d in BC.diemThem do if d.loai == "NoLon" then local p, tot, ra = V(d.x,0,d.z), 1e9, nil for _, t in BC.tuong do if t.ten:find("^Tường thành") then local a, b = V(t.diem[1][1],0,t.diem[1][2]), V(t.diem[2][1],0,t.diem[2][2]) local u = (b-a).Unit local q = a+u*math.clamp((p-a):Dot(u),0,(b-a).Magnitude) if (q-p).Magnitude < tot then tot = (q-p).Magnitude ra = {q,u} end end end
	local n = V(-ra[2].Z,0,ra[2].X) if n:Dot(ra[1]) < 0 then n = -n end local B = CFrame.lookAt(ra[1],ra[1]+n)*CF(0,MT,-3.4) local m = NHOM(d.ten, nb) NB(m, "nolon", B, NOLON, {va=false,k=4}) VC(V(6.6,6,7), B*CF(0,3,0)) VC(V(3.4,5,3), B*CF(5.8,2.5,3.8)) end end
-- đoạn 11 nằm ở cong.luau, chừa khúc 6 cho thang lên chỗ nỏ; các khúc có sẵn thêm chặn lan can trong
for _, t in {{{-64,572},{-126,572},{}},{{64,572},{126,572},{}},{{-126,572},{-386,460},{[6]=1}},{{126,572},{414,450},{[5]=1,[6]=1}}} do local a, b = V(t[1][1],0,t[1][2]), V(t[2][1],0,t[2][2]) local l, u = (b-a).Magnitude, (b-a).Unit local n = math.floor(l/LT+0.6) local ra = V(-u.Z,0,u.X) if ra:Dot(a+b) < 0 then ra = -ra end
	for i = 1, n do if not t[3][i] then local p = a+u*(l*(i-0.5)/n) local B = CFrame.lookAt(p,p+ra) VC(V(LT,3,1.2), B*CF(0,MT+1.4,9.8)) VC(V(LT,1.6,4), B*CF(0,MT-0.8,8.6)) end end end
do local a, b = V(-126,0,572), V(-386,0,460) local p = a:Lerp(b,5.5/9) local u = (b-a).Unit local n = V(u.Z,0,-u.X) if n:Dot(p) < 0 then n = -n end local B = CFrame.lookAt(p,p+n)
	for _, q in NB(nb, "tuongthang", B, TUONGTHANG, {va=false,k=4}) do if q.Material ~= LM then q.CastShadow = false end end LOI(V(LT,MT-0.05,15.1), B*CF(0,(MT-0.05)/2,0)) VC(V(LT,12,6), B*CF(0,6,-11)) VC(V(LT,8,2.4), B*CF(0,54,-12)) VC(V(LT,1.6,4), B*CF(0,MT-0.8,8.6)) for s = -1, 1, 2 do VC(V(10.4,3,1.2), B*CF(s*10.6,MT+1.4,9.8)) end DATTHANG(B) end
---------------------------------------------------------------- cổng phụ tây bắc
local GC, GN = V(-433.5,0,-381), V(-26,0,-25).Unit local BG = CFrame.lookAt(GC, GC+GN)
local function CONGPHU(m, B0) local Y = B0.Position.Y -- dựng thẳng trục ở gốc rồi nhân bản sang chỗ thật
	local function C(x,y,z) return CF(x,Y+y,z) end
	for _, q in {{-19.5,44,1},{19.5,44,-1}} do local cx, w = q[1], 17
		for f = 0, 3 do local F = C(cx,0,0)*G(0,90*f,0) P(m, V(w+3,3,5), F*CF(0,1.5,-w/2-1), S.chan, LM) P(m, V(w+3.4,0.7,5.6), F*CF(0,3.2,-w/2-1), S.nga, LM) end
		TANG(m, cx, 0, w, Y, Y+42, 2, {w=2,be=12,chan=27,vuon=5,k=0.8,n=5,v=4,vao=0}, nil, {[2]=4,[0]=4}, false) GO(m, cx, Y+42.6, 0, w, 1.5) TRUGOC(m, cx, 0, w, Y, {{0,16,3.6},{16,31,2.4},{31,40,1.2}}, {0,2}, 3)
		P(m, V(w-3,42,w-3), C(cx,21,0), S.toi, M.Slate)
		local h2 = q[3] == 1 and 70 or 58 TANG(m, cx, 0, w-1.4, Y+43, Y+h2, 1.8, {w=1.8,be=4,chan=h2-43-9,vuon=4.6,k=0.7,n=5,v=4,vao=0}, nil, {}, false) P(m, V(w-5,h2-43,w-5), C(cx,(43+h2)/2,0), S.toi, M.Slate)
		if q[3] == 1 then for f = 0, 3 do CHIA(m, C(cx,h2-1,0)*G(0,90*f,0)*CF(0,0,-w/2+1), w-1.4, 2.8, 4, nil, true) end P(m, V(w+2,0.8,w+2), C(cx,h2+4.6,0), S.bong, LM) BATGIAC(m, C(cx,h2+4,0), 13, 13, S.tuong) for k = 0, 7 do P(m, V(1.5,5,0.3), C(cx,h2+11.4,0)*G(0,45*k,0)*CF(0,0,-6.5), S.toi, M.Slate) end BATGIAC(m, C(cx,h2+17,0), 14.6, 0.9, S.sang) MAINHON(m, C(cx,h2+17.8,0), 8, 27, 8)
		else for f = 0, 3 do local F = C(cx,h2,0)*G(0,90*f,0) for i, h in ({[0]={1,2,1.4,3.6,6},[1]={6.4,8.6,10,7.4,4},[2]={3.4,1.6,0.8,1.4,0.8},[3]={0.8,1.4,0.8,1.8,1}})[f] do P(m, V(3.02,h,1.8), F*CF((i-3)*3.05,h/2,-w/2+1.6), S.tuong, LM) P(m, V(2.4,1,1.6), F*CF((i-3)*3.05,h+0.2,-w/2+1.6)*G(R(-8,8),R(-14,14),R(-10,10)), S.nga, LM) end end P(m, V(w-4,0.8,w-4), C(cx,h2-0.2,0), S.bong, LM) for i = 0, 3 do THANH(m, (C(cx-6+i*4,h2,5)).Position, (C(cx-4+i*2.6,h2+8-i,-4)).Position, 0.8, S.go2, WD) end end end
	-- thân cửa: hai mặt tường có vòm nhọn, vòm lùi bốn lớp, trần vòm suốt lòng cửa
	for _, f in {0,180} do local F = C(0,0,0)*G(0,f,0) CUASO(m, F*CF(0,0,-8), 24, 46, 3, {w=9.6,be=0,chan=12,vuon=13,k=1.2,n=12,v=8})
		VACH(m, F*CF(0,0,-8), 24, 46, 3, 3.8, 0, function(y) if y < 12 then return 11.4 end local t = (y-12)/15.6 if t < 1 then return 11.6*math.sqrt(1-t^1.8) end end)
		for i = 1, 2 do CUNG(m, F*CF(0,12,-9.4-i*0.9), 9.6+i*1.1, 13+i*1.4, 1.2, 1.4, 8, i%2 == 0 and S.nga or S.sang, LM) for s = -1, 1, 2 do COT(m, F*CF(s*(10+i*1.1),2.4,-9.6-i*0.9), 0.9, 9, S.sang, MB) P(m, V(1.5,2.4,1.6), F*CF(s*(10+i*1.1),1.2,-9.6-i*0.9), S.chan, LM) P(m, V(1.5,0.9,1.6), F*CF(s*(10+i*1.1),11.7,-9.6-i*0.9), S.sang, LM) end end
		CHIA(m, F*CF(0,42,-8.4), 23, 3, 5, nil, true) HOC(m, F*CF(0,29.5,-9.6), 3.4, 11) end
	CUNG(m, C(0,12,0), 9.7, 13, 1.1, 14, 9, S.bong, LM) for i = -1, 1 do CUNG(m, C(0,12,i*5), 9.2, 12.4, 1, 1.3, 8, S.nga, LM) for s = -1, 1, 2 do P(m, V(1.1,12,1.4), C(s*9.7,6,i*5), S.nga, LM) end end
	for s = -1, 1, 2 do P(m, V(1.6,12.4,14), C(s*10.6,6.2,0), S.tuong, LM) end P(m, V(23,1,16), C(0,47,0), S.bong, LM)
	-- lưới sắt kẹt nửa chừng, một thanh cong
	local fa = ARC(9.6,13) for i = -4, 4 do local x = i*2.1 local y, d = 12+fa(x)+0.5, 14.6+(i == 2 and 2.4 or i == -3 and 1.2 or 0) if y > d+1 then P(m, V(0.6,y-d,0.6), C(x,(y+d)/2,-6.6), S.thep2, ME) HA.NON(m, C(x,d,-6.6)*G(180,0,0), 0.8, 0.8, 0, 0, 1.3, MAU(S.thep,ME), ME) end end for _, y in {16.4,19.4,22.2} do local x = 0 while x < 9.6 and 12+fa(x) > y do x += 0.2 end P(m, V(x*2,0.5,0.7), C(0,y,-6.6), S.thep2, ME) end
	for s = -1, 1, 2 do VAICO(m, C(s*19.5,38,-11.2), 5, 17, 4, 5, S.vai) end
end
NB(nb, "congphu", BG, CONGPHU, {va=false,k=4})
for s = -1, 1, 2 do LOI(V(13.4,42,13.4), BG*CF(s*19.5,21,0)) VC(V(21,14,21), BG*CF(s*(10.5+9.9),7,0)) VC(V(8,12,21), BG*CF(s*13.8,6,0)) VC(V(17,56,17), BG*CF(s*19.5,28,0)) HA.LONG(nb, BG*CF(s*12.4,12.4,-14.4), 1.4, {22,0.9}) P(g, V(0.4,0.4,4.6), BG*CF(s*12.4,17,-12.6), S.thep2, ME) end VC(V(26,20,18), BG*CF(0,37,0))
DEN(P0(g, V(0.2,0.2,0.2), BG*CF(0,11,0), S.toi, M.Slate, {trong=1,bong=false,va=false}), C3(255,206,164), 30, 0.55)
---------------------------------------------------------------- lối tường sập phía tây (khúc 8 của đoạn 9 trống, z từ -31 tới 0): hai mảng tường ngã ở hai bên, nằm ngoài lối đi
local function MANGDO(m, X) P(m, V(16,11,5), X, S.tuong, LM) P(m, V(16.4,1,6.4), X*CF(0,5.4,0), S.sang, LM) for i = -1, 1 do P(m, V(3.4,4,2), X*CF(i*5,7.8,-1.4), S.nga, LM) P(m, V(3.9,0.6,2.7), X*CF(i*5,10,-1.4), S.sang, LM) end for i, h in {2,3.2,1.4,2.6,1} do P(m, V(3.2,h,4.4), X*CF(-9.6+i*3.2,-5.4-h/2,0), DO(S.tuong,0.95), LM) end VACH(m, X*CF(0,-5.5,0), 15, 10, 5, 3.4) end
do local NG0 = NGAU NGAU = Random.new(77) for _, q in {{-607,3.4,16,-80,96,6},{-606,3,-47,78,-70,-7}} do local X = CF(q[1],q[2],q[3])*G(q[4],q[5],q[6]) MANGDO(g, X) VC(V(16,11,5), X) end NGAU = NG0 end
---------------------------------------------------------------- chỗ tường vỡ phía đông: đống đổ hai bên, giữa chừa 54 stud
for _, q in {{562,24,18,1},{578,20,10,1},{553,12,9,1},{560,-57,18,-1},{576,-52,11,-1},{548,-50,8,-1}} do DATANG(g, q[1], q[2], q[3]*0.8, math.floor(q[3]*2.6), 4.4) VC(V(q[3]*1.3,4.2,q[3]*1.1), CF(q[1],2.1,q[2])) end
MANGDO(g, CF(584,4.6,28)*G(62,-70,8)) VC(V(14,7,18), CF(584,3.5,28)) MANGDO(g, CF(545,3.4,26)*G(-78,50,-6)) VC(V(16,5,14), CF(545,2.5,26)) MANGDO(g, CF(588,5,-62)*G(48,-120,-10)) VC(V(14,8,18), CF(588,4,-62)) MANGDO(g, CF(546,3.6,-64)*G(-74,140,5)) VC(V(16,5,14), CF(546,2.5,-64))
-- thang công thành bỏ lại, dựa mặt ngoài tường
local function THANGGO(m, B) local function q(x, t) return (B*CF(x,t*50,-28+t*14.6)).Position end for s = -1, 1, 2 do THANH(m, q(s*1.7,0), q(s*1.7,1.04), 0.6, S.go2, WD) end for i = 1, 21 do if i ~= 8 and i ~= 15 then THANH(m, q(-2,i/22), q(2,i/22+(i%7==0 and 0.012 or 0)), 0.4, DO(S.go,R(0.8,1.1)), WD) end end end
for _, q in {{0.36,{414,450},{572,162}},{0.4,{414,450},{572,162}},{0.3,{558,-198},{342,-486}},{0.72,{-584,126},{-386,460}},{0.76,{-584,126},{-386,460}},{0.79,{-558,-252},{-584,126}}} do local a, b = V(q[2][1],0,q[2][2]), V(q[3][1],0,q[3][2]) local p, u = a:Lerp(b,q[1]), (b-a).Unit local n = V(-u.Z,0,u.X) if n:Dot(p) < 0 then n = -n end local B = CFrame.lookAt(p,p+n) NB(nb, "thanggo", B, THANGGO, {va=false}) P0(chan, V(4,53,1), B*CF(0,25,-20.7)*G(-16.3,0,0), C3(90,90,90), M.Slate, {trong=1,bong=false}) end
local function KHONGCHAN() for _, p in g:GetDescendants() do if p:IsA("BasePart") and p.Parent ~= loi and p.Parent ~= chan then p.CanCollide = false p.CanTouch = false p.CanQuery = false end end end
KHONGCHAN() XONG(g, 110) KHONGCHAN()
