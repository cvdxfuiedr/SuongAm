-- HÌNH THẬT cho cơ quan: chạy ngay SAU co-quan (nhánh co-quan). Mỗi mốc Part được thay bằng một Model cùng cỡ, cùng hướng, chép thẻ và thuộc tính sang rồi bỏ mốc.
-- Luật: docs/hop-dong-co-quan.md. Khối "Khung" tàng hình đúng bằng mốc là PrimaryPart, giữ cho hộp bao của Model bằng mốc; mọi mảnh phải nằm gọn trong đó.
-- Hình không chặn (game tự thêm khối Chan), trừ thân đèn và đế cần gạt. BaoDong, SuongCua, Khu giữ nguyên Part.
local CS = game:GetService("CollectionService")
local g = KHO:FindFirstChild("CoQuan") if not g then error("chưa có nhóm CoQuan: chạy phần co-quan trước") end
NGAU = Random.new(909)
local SAT, SAT2, GOD, GO1, DEM = C3(96,93,90), C3(128,119,104), C3(62,50,40), C3(86,68,51), C3(17,16,17)
local function K(m, B) return function(sx,sy,sz,x,y,z,c,vl,r,o) return P(m, V(sx,sy,sz), B*CF(x,y,z)*(r or CF()), c, vl or LM, o) end end
local function NEM(m, B, day, rong, cao, x, y, z, len, c, vl) -- nêm trong mặt phẳng cửa: rong theo X, cao dần về +X (len = 1) hoặc -X (-1)
	return P(m, V(day,cao,rong), B*CF(x,y,z)*G(0,90*len,0), c, vl, {lop="WedgePart"}) end
local function DINH(m, B, x, y, z, w, d) P(m, V(w,w,d), B*CF(x,y,z)*G(0,0,45), SAT2, ME) end -- đinh tán bốn cạnh

---------------------------------------------------------------- cửa gỗ có then: hai cánh ván đứng cắt theo vòm nhọn. q = {nửa rộng, chân vòm, vươn}
local VOMCUA = {ThapBac={10.15,13.2,15}, CongPhu={9.95,12.1,14.7}}
local function CUAGO(q, s) return function(m, B0) local B = B0*CF(0,-s.Y/2,0) local k = K(m, B) local w, ch = q[1], q[2] local f = ARC(w, q[3]) local dinh = s.Y-0.05
	local function top(x) return math.min(dinh, ch+f(math.min(math.abs(x),w))) end
	local function nua(y) if y <= ch then return w end local x = w while x > 0 and top(x) < y do x -= 0.1 end return math.max(0,x) end
	local n = 7 for t = -1, 1, 2 do for i = 0, n-1 do local a, b = i*w/n, (i+1)*w/n local x = t*(a+b)/2 local h1, h2 = top(b), top(a) local c = DO(GO1, R(0.78,1.12)) local r = w/n-0.09
		k(w/n+0.02,h1,0.3,x,h1/2,0,DEM,M.Slate) k(r,h1,0.66,x,h1/2,0,c,WD) if h2-h1 > 0.1 then NEM(m, B, 0.3, w/n+0.02, h2-h1, x, (h1+h2)/2, 0, -t, DEM, M.Slate) NEM(m, B, 0.66, r, h2-h1, x, (h1+h2)/2, 0, -t, c, WD) end end end
	-- đố viền theo vòm, cả hai mặt
	for _, z in {-0.42,0.42} do for t = -1, 1, 2 do k(0.95,ch,0.26,t*(w-0.5),ch/2,z,GOD,WD) k(0.6,top(0)-0.8,0.26,t*0.33,(top(0)-0.8)/2,z,GOD,WD) for i = 0, 5 do local u, v = (1-i/6), (1-(i+1)/6) local x1, x2 = (w-0.5)*u, (w-0.5)*v THANH(m, (B*CF(t*x1,top(x1/(w-0.5)*w)-0.55,z)).Position, (B*CF(t*x2,top(x2/(w-0.5)*w)-0.55,z)).Position, {0.26,0.95}, GOD, WD) end end end
	-- bản lề sắt mặt trước: nẹp dài đầu mũi giáo, đinh tán
	for _, y in {3.2,ch-1.6,ch+q[3]*0.36} do local l = nua(y+0.6)-1.1 if l > 2 then for t = -1, 1, 2 do k(l-1.1,1,0.2,t*(1.9+(l-1.1)/2),y,-0.5,SAT,ME) P(m, V(1,1,0.18), B*CF(t*1.85,y,-0.5)*G(0,0,45), SAT, ME)
		for i = 0, 3 do DINH(m, B, t*(2.5+i*(l-2.3)/3.2), y, -0.64, 0.42, 0.24) end end end end
	for t = -1, 1, 2 do for _, y in {6.2,ch+1.4} do for i = 0, 3 do DINH(m, B, t*(1.9+i*2), y, -0.5, 0.36, 0.28) end end
		-- tay nắm vòng sắt
		P(m, V(1.3,1.7,0.16), B*CF(t*1.75,7.8,-0.62), SAT, ME) VANH(m, B*CF(t*1.75,7.1,-0.69), 0.62, 0.17, 0.16, 8, SAT2, ME) end
	-- ổ khóa lớn giữa hai cánh, chỉ mặt trước
	k(1.7,2.5,0.2,0,5.2,-0.6,SAT2,ME) k(0.34,0.5,0.06,0,5.4,-0.72,DEM,M.Slate) k(0.18,0.7,0.06,0,4.9,-0.72,DEM,M.Slate)
	-- mặt sau: then gỗ lớn gác qua bốn móc sắt, hai thanh chéo mỗi cánh
	for t = -1, 1, 2 do THANH(m, (B*CF(t*(w-1.2),1.2,0.6)).Position, (B*CF(t*1.2,ch-0.8,0.6)).Position, {0.24,0.9}, GOD, WD) for _, x in {2.6,w-2} do k(0.5,2.3,0.1,t*x,8.9,0.74,SAT,ME) k(0.9,0.36,0.4,t*x,7.85,0.59,SAT,ME) end end
	k(w*2-1.3,1.5,0.38,0,8.9,0.55,DO(GO1,0.9),WD) for t = -1, 1, 2 do k(0.5,1.6,0.42,t*(w-1.1),8.9,0.56,SAT,ME) end end end

---------------------------------------------------------------- song sắt cổng: thanh vuông xoay cạnh, đầu dưới nhọn, uốn theo vòm cổng Đồn Canh
local function SONGSAT(s) return function(m, B0) local B = B0*CF(0,-s.Y/2,0) local k = K(m, B) local w, ch, vu = 8.45, 8, 10.6 local f = ARC(w, vu) local function top(x) return math.min(s.Y-0.05, ch+f(math.min(math.abs(x),w))) end
	for i = -5, 5 do local x = i*1.56 local h = top(x) P(m, V(0.5,h-1.1,0.5), B*CF(x,(h+1.1)/2,0)*G(0,45,0), SAT, ME) HA.NON(m, B*CF(x,1.15,0)*G(180,0,0), 0.62, 0.62, 0, 0, 1.12, MAU(SAT2,ME), ME) end
	for _, y in {1.7,4.9,8.1,11.3,14.3} do local x = w while x > 0 and top(x) < y+0.4 do x -= 0.1 end k(x*2,0.62,0.34,0,y,-0.3,SAT,ME) k(x*2,0.4,0.24,0,y,0.34,SAT,ME) for i = -5, 5 do if math.abs(i*1.56) < x-0.1 then DINH(m, B, i*1.56, y, -0.5, 0.4, 0.18) end end end
	for t = -1, 1, 2 do for i = 0, 5 do local x1, x2 = w*(1-i/6), w*(1-(i+1)/6) THANH(m, (B*CF(t*(x1-0.2),top(x1)-0.3,0)).Position, (B*CF(t*math.max(0,x2-0.2),top(x2)-0.3,0)).Position, {0.5,0.55}, SAT, ME) end k(0.55,ch,0.7,t*(w-0.25),ch/2,0,SAT,ME) end
	k(0.9,1.5,0.12,-1.56,4.9,-0.53,C3(112,74,48),M.CorrodedMetal) k(0.8,1.1,0.12,3.12,8.1,-0.53,C3(112,74,48),M.CorrodedMetal) end end

---------------------------------------------------------------- cần gạt: đế đá vát, hai má sắt, bánh cóc; tay gạt nằm riêng trong Model "Can"
local function DEGAT(m, B) local k = K(m, B) k(2,0.5,2,0,0.25,0,S.chan) HA.NON(m, B*CF(0,0.5,0), 1.86, 1.86, 1.4, 1.4, 0.7, MAU(S.tuong,LM), LM) k(1.5,0.24,1.5,0,1.24,0,S.sang)
	for t = -1, 1, 2 do k(0.18,1.15,1.1,t*0.5,1.75,0,SAT,ME) NEM(m, B*G(0,90,0), 0.18, 0.55, 0.4, 0.28, 2.5, t*0.5, -1, SAT, ME) NEM(m, B*G(0,90,0), 0.18, 0.55, 0.4, -0.28, 2.5, t*0.5, 1, SAT, ME) P(m, V(0.12,0.44,0.44), B*CF(t*0.63,1.8,0)*G(45,0,0), SAT2, ME) end
	for i = 0, 5 do P(m, V(0.5,0.2,1.15), B*CF(0,1.62,0)*G(i*30,0,0), DO(SAT,0.8), ME) end
	k(0.9,0.5,0.06,0,0.85,-0.86,DEM,M.Slate,G(24,0,0)) for t = -1, 1, 2 do k(0.16,0.5,0.1,t*0.62,0.85,-0.83,S.vang2,ME,G(24,0,0)) end end
local function TAYGAT(m, B) local k = K(m, B) k(0.36,2.2,0.42,0,1.1,0,SAT,ME) k(0.6,0.3,0.6,0,2.05,0,SAT2,ME) k(0.62,0.62,0.3,0,0,0,SAT,ME,G(0,0,45)) -- gốc = trục xoay
	for i = 0, 3 do k(0.42,0.2,0.42,0,2.3+i*0.2,0,i%2 == 0 and GOD or GO1,M.Leather,G(0,i*22,0)) end k(0.46,0.46,0.46,0,2.8,0,SAT2,ME,G(45,0,35)) k(0.12,1.5,0.5,0,1.1,0,S.vai,FB) end

---------------------------------------------------------------- phiến đá bẫy: bốn thanh viền chìm, mặt giữa nhô lên, rãnh khắc và góc sứt. Cao đúng 0,3
local function PHIEN(m, B) local k = K(m, B) k(5,0.1,5,0,-0.1,0,DEM,M.Slate) for t = -1, 1, 2 do k(4.96,0.2,0.4,0,-0.05,t*2.28,DO(S.chan,0.8),M.Slate) k(0.4,0.2,4.1,t*2.28,-0.05,0,DO(S.chan,0.74),M.Slate) end
	for i = 0, 1 do for j = 0, 1 do local l = (i == 1 and j == 0) and 1.72 or 1.92 k(l,0.26,l,(i-0.5)*2.03,0.02,(j-0.5)*2.03,DO(S.sang,0.86+((i+j)%2)*0.1),M.Slate) end end
	P(m, V(1.5,0.29,1.5), B*CF(0,0,0)*G(0,45,0), DO(S.sang,1.02), M.Slate) P(m, V(0.9,0.3,0.9), B*CF(0,0,0)*G(0,45,0), DEM, M.Slate) P(m, V(0.56,0.3,0.56), B*CF(0,0,0)*G(0,45,0), DO(S.sang,0.8), M.Slate) end

---------------------------------------------------------------- khối lỗ tên: trụ đá có hốc vòm nhọn, ba lỗ vuông viền sắt trong hốc ở cao 3,2
local function LOBAN(m, B0) local B = B0*CF(0,-3.2,0) local k = K(m, B)
	k(3.98,0.7,2.58,0,0.35,0,S.chan) k(3.7,0.3,2.4,0,0.85,0,S.nga) k(3.4,4.6,1.7,0,3.3,0.42,S.tuong) k(3.94,0.34,2.5,0,5.42,0,S.sang) k(3.5,0.3,2.2,0,5.74,0,S.nga)
	for t = -1, 1, 2 do k(0.5,4.4,2.2,t*1.62,3.1,0.08,S.nga) k(0.62,0.3,2.36,t*1.6,1.3,0,S.sang) k(0.62,0.3,2.36,t*1.6,3.95,0,S.sang) TAMG(m, B*CF(t*1.6,5.6,-0.9), 0.3, 0.75, 0.3, S.sang, LM) end
	for i = -1, 1 do k(0.86,0.5,0.8,i*1.12,6.12,0.5,DO(S.tuong,0.96+i*0.05)) end
	k(2.8,0.62,1.5,0,1.35,-0.3,S.tuong) k(2.9,0.24,1.7,0,1.76,-0.3,S.sang) k(2.76,3.4,0.1,0,3.5,-0.46,DEM,M.Slate) -- bậu và lòng hốc
	CUNG(m, B*CF(0,3.75,-0.66), 1.34, 1.3, 0.24, 0.6, 5, S.sang, LM)
	for t = -1, 1, 2 do for i = 0, 2 do local y = 4.1+i*0.42 local x = ({1.42,1.18,0.78})[i+1] k(1.62-x+0.1,0.44,0.5,t*(x+(1.62-x)/2),y,-0.62,DO(S.tuong,0.95),LM) end end
	for _, x in {-1.2,0,1.2} do x *= 0.76 for f = 0, 3 do P(m, V(0.84,0.16,0.5), B*CF(x,3.1,-0.6)*G(0,0,90*f)*CF(0,0.34,0), SAT, ME) end P(m, V(0.52,0.52,0.1), B*CF(x,3.1,-0.5), C3(5,5,6), M.Slate) DINH(m, B, x, 2.32, -0.5, 0.26, 0.2) end
	for i = 0, 2 do k(0.05,0.9-i*0.2,0.04,-0.5+i*0.62,1.35,-1.06,DEM,M.Slate,G(0,0,8-i*9)) end end -- vệt xước

---------------------------------------------------------------- tường nứt: gạch xây so le, khe nứt mảnh gãy khúc từ đỉnh xuống chân, thon dần, có nhánh; vài viên quanh khe sứt góc, sẫm màu
local function TUONGNUT(s, so) return function(m, B0) local cu = NGAU NGAU = Random.new(300+so) local B = B0*CF(0,-s.Y/2,0) local W0 = s.X local hang = 14 local h = s.Y/hang local gh = W0/2-0.35
	local function NUT(x, y, buoc, huong, r0, r1) -- một vệt nứt: đi buoc khúc, mỗi khúc gãy hướng; r0 tới r1 = bề rộng
		local ds = {{x,y}} for i = 1, buoc do local a, b = r0+(r1-r0)*(i-1)/buoc, r0+(r1-r0)*i/buoc local dy = R(0.45,0.95) local x2 = math.clamp(x+huong*R(0.1,0.35)+(i%2 == 0 and 1 or -1)*R(0.2,0.62), -gh, gh) local y2 = y-dy if y2 < 0.05 then break end
			THANH(m, (B*CF(x,y,0)).Position, (B*CF(x2,y2,0)).Position, {1.71,(a+b)/2}, DEM, M.Slate) P(m, V(b,b,1.7), B*CF(x2,y2,0)*G(0,0,R(20,70)), DEM, M.Slate) x, y = x2, y2 table.insert(ds, {x,y}) end return ds end
	local chinh = NUT(R(-0.12,0.12)*W0, s.Y-0.3, 22, 0, 0.42, 0.2)
	for i, k in {3,6,9,12} do local q = chinh[k] if q then local huong = (i%2 == 0 and 1 or -1) local d = NUT(q[1], q[2], 5+i%3, huong, 0.2, 0.05) local q2 = d[3] if q2 then NUT(q2[1], q2[2], 3, -huong*0.8, 0.1, 0.04) end end end
	local function gan(x, y) local g0 = 9 for _, q in chinh do if math.abs(q[2]-y) < h then g0 = math.min(g0, math.abs(q[1]-x)) end end return g0 end
	P(m, V(W0,s.Y-0.1,1.3), B*CF(0,s.Y/2-0.05,0), DEM, M.Slate) for i = 1, 4 do P(m, V(0.2,0.2,0.2), B*CF(0,math.min(i*2,s.Y-0.6),0), DEM, M.Slate) end -- mảnh thẳng trục giấu trong ruột, cho THANG dùng
	for r = 1, hang do local x = -W0/2-(r%2)*1.1 while x < W0/2 do local l = R(1.9,2.5) local a, b = math.max(x,-W0/2), math.min(x+l,W0/2) x += l local w = b-a-0.07 if w > 0.14 then local tim, y = (a+b)/2, (r-0.5)*h local k = gan(tim, y) local sat = k < 1.1
		P(m, V(w,h-0.07,1.6), B*CF(tim,y,R(-0.02,0.02)), DO(S.tuong,(sat and 0.74 or 0.95)*R(0.9,1.1)), LM)
		if sat and r > 1 and r < hang and R(0,1) < 0.25 then local d = R(0,1) < 0.5 and 1 or -1 P(m, V(R(0.3,0.55),R(0.2,0.36),1.72), B*CF(math.clamp(tim+d*w*0.42,-W0/2+0.4,W0/2-0.4),y+h*0.3,0)*G(0,0,R(20,60)), DEM, M.Slate) end end end end
	local q = chinh[#chinh] for z = -1, 1, 2 do for i = 1, 5 do local a = R(0.25,0.6) P(m, V(a*1.3,a*0.7,0.2), B*CF(math.clamp(q[1]+R(-1.6,1.6),-gh,gh),0.55+a*0.35,z*0.78)*G(0,0,R(-12,12)), DO(S.tuong,R(0.7,1)), LM) end end NGAU = cu end end

---------------------------------------------------------------- đèn trụ: đế tám cạnh, cột sắt vặn, bốn tay đỡ, lồng đèn mái chóp. Ngọn "Lua" nằm riêng
local function THANDEN(m, B) local k = K(m, B) for i = 0, 1 do P(m, V(1.9-i*0.001,0.5,0.8), B*CF(0,0.25,0)*G(0,i*90,0), S.chan, LM) P(m, V(1.36,0.5,1.36), B*CF(0,0.25,0)*G(0,45*i,0), S.chan, LM) end HA.NON(m, B*CF(0,0.5,0), 1.4, 1.4, 0.7, 0.7, 0.7, MAU(S.tuong,LM), LM) k(0.86,0.2,0.86,0,1.25,0,SAT2,ME)
	for i = 0, 10 do P(m, V(0.4,0.5,0.4), B*CF(0,1.55+i*0.48,0)*G(0,i*18,0), i%2 == 0 and SAT or DO(SAT,0.86), ME) end for _, y in {3.4,5.6} do k(0.66,0.16,0.66,0,y,0,SAT2,ME,G(0,45,0)) end
	for f = 0, 3 do local F = B*G(0,90*f,0) THANH(m, (F*CF(0,5.6,-0.15)).Position, (F*CF(0,6.35,-0.72)).Position, 0.14, SAT, ME) THANH(m, (F*CF(0,6.35,-0.72)).Position, (F*CF(0,6.75,-0.6)).Position, 0.14, SAT, ME)
		P(m, V(0.13,1.35,0.13), F*CF(0.56,7.45,-0.56), SAT, ME) P(m, V(0.06,1.3,0.06), F*CF(0,7.45,-0.56), SAT, ME) P(m, V(1.24,0.1,0.1), F*CF(0,7.9,-0.57), SAT, ME) end
	k(1.36,0.14,1.36,0,6.78,0,SAT,ME) k(1.5,0.14,1.5,0,8.12,0,SAT,ME) HA.NON(m, B*CF(0,8.18,0), 1.44, 1.44, 0.2, 0.2, 0.56, MAU(SAT,ME), ME) k(0.12,0.3,0.12,0,8.84,0,SAT2,ME) end

---------------------------------------------------------------- thay mốc
-- khối gộp lấy hướng của mảnh đầu tiên, mỗi vật liệu cứ 70 mảnh thành một khối: đưa một mảnh thẳng trục lên đầu mỗi khối thì hộp bao mới khít
local function THANG(f) return function(m, B) f(m, B) local vl = {} for _, p in m:GetChildren() do local x, y, z = B:ToObjectSpace(p.CFrame):ToOrientation() local q = vl[p.Material] or {{},{}} vl[p.Material] = q table.insert(q[math.abs(x)+math.abs(y)+math.abs(z) < 0.001 and 1 or 2], p) p.Parent = nil end
	for _, q in vl do local dau, n = {}, math.ceil((#q[1]+#q[2])/70) for i = 1, n do dau[i] = table.remove(q[1]) end local con = {} for _, d in q do for _, p in d do table.insert(con, p) end end
		for i = 1, n do if dau[i] then dau[i].Parent = m end for _ = 1, dau[i] and 69 or 70 do local p = table.remove(con, 1) if p then p.Parent = m end end end end end end
local function RAP(cha, ma, cf, f) local t = HA.GOP(cha, ma, cf, THANG(f), {va=false}) for _, p in t do p.Name = "Hinh_"..p.Material.Name p.CanTouch, p.CanQuery = false, false end return t end
local dem = {}
for i, p in g:GetChildren() do local loai, ten = p.Name:match("^(%a+)_(.+)$") if not p:IsA("BasePart") or loai == "BaoDong" or loai == "SuongCua" or loai == "Khu" then continue end
	local s, cf = p.Size, p.CFrame local day = cf*CF(0,-s.Y/2,0) local m = Instance.new("Model") m.Name = p.Name m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local kh = Instance.new("Part") kh.Name, kh.Anchored, kh.CanCollide, kh.CanTouch, kh.CanQuery, kh.CastShadow, kh.Transparency, kh.Size, kh.CFrame, kh.Parent = "Khung", true, false, false, false, false, 1, s, cf, m m.PrimaryPart = kh
	if loai == "CuaTat" then RAP(m, p.Name, cf, CUAGO(VOMCUA[ten], s))
	elseif loai == "Cua" then RAP(m, p.Name, cf, SONGSAT(s))
	elseif loai == "CanGat" then RAP(m, "degat", day, DEGAT)[1].CanCollide = true local can = Instance.new("Model") can.Name = "Can" RAP(can, "taygat", day*CF(0,1.8,0), TAYGAT) can.WorldPivot = day*CF(0,1.8,0) can.Parent = m
	elseif loai == "BanDap" then for _, e in RAP(m, "phien", cf, PHIEN) do e.CastShadow = false end
	elseif loai == "LoTen" then RAP(m, "loban", cf, LOBAN)
	elseif loai == "TuongNut" then RAP(m, p.Name, cf, TUONGNUT(s, i))
	elseif loai == "DenTru" then for _, e in RAP(m, "thanden", day, THANDEN) do if e.Material == ME then e.CanCollide = true end end
		local l = Instance.new("Part") l.Name, l.Anchored, l.CanCollide, l.CanTouch, l.CanQuery, l.CastShadow, l.Size, l.CFrame, l.Color, l.Material, l.Parent = "Lua", true, false, false, false, false, V(0.6,1,0.6), day*CF(0,7.42,0)*G(0,45,0), C3(34,30,28), M.Slate, m end
	for k, v in p:GetAttributes() do m:SetAttribute(k, v) end for _, t in CS:GetTags(p) do m:AddTag(t) end p:Destroy() m.Parent = g
	local _, hop = m:GetBoundingBox() if (hop-s).Magnitude > 0.06 then print("LỆCH CỠ", m.Name, hop, "mốc", s) end
	local tg = 0 for _, e in m:GetDescendants() do if e:IsA("PartOperation") then tg += e.TriangleCount end end dem[loai] = dem[loai] or {0,0,0} dem[loai][1] += 1 dem[loai][2] = math.max(dem[loai][2],tg) dem[loai][3] = #m:GetDescendants() end
for k, q in dem do print(k, q[1], "nặng nhất", q[2], "tam giác,", q[3], "vật") end
