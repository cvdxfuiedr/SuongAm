-- CHUÔNG LỚN ở ngã ba tây bắc: chuông báo thành bị vây, treo giữa hai trụ đá, mái gỗ sập một góc. Một Model gắn thẻ CoQuan_ChuongLon, luật do game lo (docs/hop-dong-co-quan.md mục 13).
-- Chạy riêng được, lúc nào cũng được: node tools/map1/dung.mjs XemMap1 chuong-lon. Quanh tâm 45 stud phải trống, đừng đặt thêm đồ chặn.
-- Khối "Khung" tàng hình là PrimaryPart, đáy Khung = mặt đất. Model con "Chuong" lắc quanh điểm treo (pivot), không chặn. Khối chặn nằm trong thư mục Chan.
local CS = game:GetService("CollectionService")
local g = MOI("ChuongLon") NGAU = Random.new(613)
--@chep co-quan-hinh.luau | local SAT, SAT2 | local function K(m, B)
local NHE, DG1, DG2, DG3 = {bong=false,va=false}, C3(66,60,48), C3(50,46,39), C3(88,78,58)
--@chep san-nam.luau | local function VAT(f) | local function DAYXICH
--@chep san-nam.luau | local function DAYXICH | KHUON("caykho"
--@chep san-nam.luau | local function CHUONG(m, X | KHUON("giachuong"
--@chep co-quan-hinh.luau | local function THANG(f) | local dem = {}
local X0, Z0, HD = -820, -770, V(-0.737,0,-0.675).Unit -- mặt trước quay về đường tây bắc: đi vào thành thì thấy chuông, sau lưng nó là tháp
local y0 = 1e9 for r = 0, 13, 6.5 do for i = 0, 15 do y0 = math.min(y0, H(X0+cos(i*pi/8)*r, Z0+sin(i*pi/8)*r)) end end
local B = CFrame.lookAt(V(X0,y0,Z0), V(X0,y0,Z0)+HD)
local TREO, R0 = 24.4, 4.3 -- điểm treo, cỡ chuông
local function BACTAM(k, w, h, y, c, vl) for i = 0, 3 do k(w, h+i*0.012, w*0.4142, 0, y+h/2, 0, DO(c,0.96+i*0.03), vl, G(0,45*i,0)) end end -- bậc tám cạnh = bốn khối xoay
local function KHUNG(m, B) VAT(function(m, B, k, t)
	BACTAM(k, 26, 1.25, 0.05, S.chan, LM) BACTAM(k, 21, 1, 1.2, S.nga, LM) BACTAM(k, 11.4, 0.12, 2.16, S.toi, M.Slate) BACTAM(k, 10.4, 0.14, 2.18, S.sang, LM)
	for s = -1, 1, 2 do
		-- trụ đá: chân, thân, gờ, hai vai chống trước sau
		k(4.6,1.4,7,s*9,2.7,0,S.chan) k(3.5,7,4.6,s*9,6.6,0,S.tuong) k(4,0.5,5.2,s*9,5,0,S.sang) k(4.4,0.8,5.6,s*9,10.2,0,S.sang) k(3.9,0.5,5,s*9,10.8,0,S.nga)
		for z = -1, 1, 2 do TRU(m, B*CF(s*9,2.2,z*2.2)*G(0,z == 1 and 180 or 0,0), 2, {{0,3.4,1.8},{3.4,6.4,0.9}}) end
		for z = -1, 1, 2 do k(0.16,2.6,1.1,s*7.2,7,z*1,S.toi,M.Slate) TAMG(m, B*CF(s*7.2,8.3,z*1)*G(0,90,0), 1.1, 0.8, 0.16, S.toi, M.Slate) end
		-- cột gỗ đôi, chống chéo, đai sắt
		for z = -1, 1, 2 do t(s*9,10.8,z*1.5, s*9,25.4,z*1.1, 1.35,S.go2,WD) t(s*9,17,z*1.3, s*3.6,25,z*1.1, 0.95,S.go,WD) t(s*9,12,z*4.4, s*9,20,z*1.2, 0.9,S.go,WD) k(0.9,1.2,1.2,s*9,11.4,z*4.3,S.go2,WD) end
		k(1,1,10,s*9,11.2,0,S.go2,WD) k(1.7,0.8,4.4,s*9,14.6,0,SAT,ME) k(1.7,0.8,4,s*9,22.6,0,SAT,ME) for z = -1, 1, 2 do for _, y in {14.6,22.6} do k(0.4,0.4,0.3,s*9.9,y,z*1.2,SAT2,ME,G(45,0,0)) end end
		-- đầu xà chìa ra treo đèn, dây xích ngắn
		DAYXICH(m, B, V(s*12.4,25.4,0), V(s*12.4,22.7,0), 0, 4, 0.24)
	end
	-- xà treo chuông, ổ xoay sắt
	k(26.6,2,2.4,0,26.2,0,S.go2,WD) k(25,0.8,1.6,0,27.5,0,S.go,WD) for _, x in {-6.4,-2.4,2.4,6.4} do k(0.7,2.5,2.9,x,26.2,0,SAT,ME) end for s = -1, 1, 2 do k(0.8,2,1.4,s*1.7,24.6,0,SAT,ME) end
	-- mái hai dốc lợp ván, góc sau bên phải sập
	for s = -1, 1, 2 do t(s*11.6,27.4,-4.6, s*11.6,33,0, 0.8,S.go2,WD) t(s*11.6,27.4,4.6, s*11.6,33,0, 0.8,S.go2,WD) k(0.8,0.8,9.4,s*11.6,27.6,0,S.go2,WD) t(s*11.6,27.6,0, s*11.6,33,0, 0.7,S.go2,WD) end
	t(-13,33.1,0, 12.6,33.1,0, 0.9,S.go2,WD)
	for z = -1, 1, 2 do for i = 0, 12 do local x = -12.6+i*2.02 local vo = z == 1 and i > 8 if not (vo and i%2 == 0) then local dai = vo and 0.55 or R(0.96,1.08) local a, b = V(x,33.5,z*0.2), V(x+R(-0.1,0.1),33.5-6.4*dai,z*(0.2+5.7*dai)) t(a.X,a.Y,a.Z, b.X,b.Y,b.Z, {1.94,0.34}, DO(S.go,R(0.62,0.86)), WD) end end end
	k(1.5,0.5,1.5,-13,33.8,0,SAT,ME) HA.NON(m, B*CF(-13,34,0), 0.7, 0.7, 0, 0, 2.4, MAU(SAT,ME), ME)
	-- hai mảnh cờ đỏ rách trên cột mặt trước
	for i, q in {{-9,0.9,6.6},{9,-0.6,4.8}} do for j = -1, 1 do local l = q[3]-math.abs(j-q[2])*0.9 k(0.86,l,0.12,q[1]+j*0.84,20.6-l/2,-2.05-math.abs(j)*0.08,DO(C3(112,26,28),0.92+j*0.07),FB,G(-2,j*7,0),NHE) end k(3.2,0.3,0.3,q[1],20.7,-2.05,S.go2,WD) end
	-- đồ bỏ lại: khiên dựa trụ, hai ngọn giáo, mẩu nến
	k(2.5,3.3,0.3,-7.2,3.9,-4.5,C3(126,112,92),WP,G(-17,14,0)) k(0.5,3,0.12,-7.2,3.95,-4.72,C3(112,26,28),FB,G(-17,14,0),NHE) t(10.4,2.1,-4.4, 9.6,12.4,-2.6, 0.24,S.go,WD) t(8.2,2.1,-4.6, 9,11.6,-2.6, 0.24,S.go,WD)
	for i, q in {{-5.4,4.6,1.2},{-4.8,5.2,0.7},{5.2,-5,0.9},{5.9,-4.5,1.3}} do k(0.42,q[3],0.42,q[1],2.2+q[3]/2,q[2],C3(142,132,112),M.SmoothPlastic,G(0,i*27,0),NHE) end
end)(m, B) end
local function QUACHUONG(m, X) VAT(function(m, B, k, t) CHUONG(m, B*CF(0,-2.72*R0,0), R0) k(4,1.1,1.5,0,-0.1,0,S.go2,WD) for s = -1, 1, 2 do k(0.5,1.5,1.8,s*1.2,-0.1,0,SAT,ME) end
	for i = 0, 5 do t(0,-2.5*R0-i*0.7,0, math.sin(i+1)*0.06,-2.5*R0-(i+1)*0.7,0, 0.26,S.vai,FB,NHE) end end)(m, X) end -- dây kéo thả từ quả lắc
local m = Instance.new("Model") m.Name = "ChuongLon_NgaBaTayBac" m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
local s = V(30,37,30) local kh = Instance.new("Part") kh.Name, kh.Anchored, kh.CanCollide, kh.CanTouch, kh.CanQuery, kh.CastShadow, kh.Transparency, kh.Size, kh.CFrame, kh.Parent = "Khung", true, false, false, false, false, 1, s, B*CF(0,s.Y/2,0), m m.PrimaryPart = kh
RAP(m, "khungchuong", B, KHUNG)
local c = Instance.new("Model") c.Name = "Chuong" RAP(c, "quachuong", B*CF(0,TREO,0), QUACHUONG) c.WorldPivot = B*CF(0,TREO,0) c.Parent = m
local f = Instance.new("Folder") f.Name = "Chan" f.Parent = m
local function CH(co, cf) P0(f, co, cf, C3(90,90,90), M.Slate, {trong=1,bong=false}).Name = "Chan" end
for i = 0, 3 do CH(V(26,1.3,26*0.4142), B*CF(0,0.65,0)*G(0,45*i,0)) CH(V(21,1,21*0.4142), B*CF(0,1.7,0)*G(0,45*i,0)) end
for t = -1, 1, 2 do CH(V(4,24,7), B*CF(t*9,14,0)) end
for t = -1, 1, 2 do HA.LONG(m, B*CF(t*12.4,20.2,0), 1.3, {30,1}) end
m:SetAttribute("Tam", 45) m.Parent = g CS:AddTag(m, "CoQuan_ChuongLon")
-- phiến lát sứt quanh bệ, sát mặt đất, không chặn
local lat = Instance.new("Folder") lat.Name = "NhanBan" lat.Parent = g
for i = 0, 17 do local a, r = i*pi/9+R(-0.1,0.1), i%2 == 0 and R(15,16.4) or R(18,21) local x, z = X0+cos(a)*r, Z0+sin(a)*r P(lat, V(R(2.4,3.6),0.5,R(1.8,2.8)), CF(x,H(x,z)-0.1,z)*G(R(-2,2),R(0,360),R(-2,2)), DO(S.chan,R(0.7,0.95)), M.Slate, NHE).Name = "Lat" end
for _, p in g:GetDescendants() do if p:IsA("BasePart") then p.Locked = true if p.Name ~= "Chan" then p.CanCollide, p.CanTouch, p.CanQuery = false, false, false end end end
local cf, hop = m:GetBoundingBox() local tg, n, den = 0, 0, 0 for _, e in g:GetDescendants() do if e:IsA("PartOperation") then tg += e.TriangleCount end if e:IsA("BasePart") then n += 1 elseif e:IsA("Light") then den += 1 end end
print("chuông lớn: tam giác", tg, "khối", n, "đèn", den, "hộp bao", hop, "mốc", s, "đáy", cf.Position.Y-hop.Y/2, "đất", y0, "lệch tâm", (cf.Position-kh.Position).Magnitude)
