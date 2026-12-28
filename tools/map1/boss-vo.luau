-- BOSS MAP 1 ĐỔI HÌNH THEO TRẠNG THÁI: Kẻ Gác Chuông pha 2, chuông nứt ba nấc, sáu boss nhỏ vỡ giáp. Đọc hình lành từ ServerStorage.Map1_Trum, Map1_Quai2, cắt thẳng trên hình đó rồi cất vào ServerStorage.Map1_BossVo.
-- Khối có thuộc tính Hien chỉ hiện ở trạng thái đó: pha1/pha2, chuong0..chuong3, lanh/vo. Khối không có Hien thì luôn hiện. Tên bộ phận và Khop giữ nguyên.
local SS = game:GetService("ServerStorage") local cu = SS:FindFirstChild("Map1_BossVo") if cu then cu:Destroy() end local kho = Instance.new("Folder") kho.Name = "Map1_BossVo" kho.Parent = SS
local LUA, TOI, DEN0, SATDEN, CHAY = C3(142,80,46), C3(20,18,18), C3(40,36,34), C3(76,73,70), C3(34,26,24)
local CO, RE = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic local loi, soKhoi, soTG = 0, 0, 0
local function MIENG(lop, sz, cf) local p = Instance.new(lop) p.Anchored, p.Size, p.CFrame, p.Color, p.Material, p.TopSurface, p.BottomSurface, p.Parent = true, sz, cf, TOI, ME, 0, 0, W return p end
-- khuôn cắt: mỗi khuôn trả về danh sách khối, k = nở thêm (để lấy mép vỡ)
local function RANG(cf, w, h, d, n, r) return function(k) local t = {MIENG("Part", V(w+2*k,h+k,d+2*k), cf*CF(0,h/2-k/2,0))} local b = w/n for i = 0, n-1 do local c = (r or b*0.7)*(0.75+((i*7)%4)*0.17) table.insert(t, MIENG("Part", V(c+2*k,c+2*k,d+2*k), cf*CF(-w/2+b*(i+0.5),0.02,0)*G(0,0,45+((i*5)%3-1)*13))) end return t end end -- bỏ hết phía +Y, mép răng cưa
local function KHIA(cf, w, h, d) return function(k) local t = {} for s = -1, 1, 2 do table.insert(t, MIENG("WedgePart", V(d+2*k,h+k*3,w/2+k*1.4), cf*CF(s*(w/2+k*1.4)/2,h/2+k*0.8,0)*G(0,s*-90,0))) end return t end end -- khía nhọn đỉnh lên trên, đáy ở cf
local function LO(cf, w, h, d) return function(k) return {MIENG("Part", V(w*0.72+2*k,h*0.72+2*k,d), cf*G(0,0,45)), MIENG("Part", V(w*0.5+2*k,h+2*k,d), cf*G(0,0,14)), MIENG("Part", V(w+2*k,h*0.42+2*k,d), cf*G(0,0,-19))} end end -- lỗ thủng lởm chởm
local function NUT(cf, d, day, ...) local q = {...} return function(k) local t = {} for i = 1, #q-1 do local a, b = V(q[i][1],q[i][2],0), V(q[i+1][1],q[i+1][2],0) local m, u = (a+b)/2, (b-a) table.insert(t, MIENG("Part", V((day*(1-(i-1)/#q*0.5))+2*k,u.Magnitude+day*0.6,d), cf*CF(m)*G(0,0,math.deg(math.atan2(-u.X,u.Y))))) end return t end end -- vết nứt gãy khúc, xuyên theo Z
local function XOA(t) for _, p in t do p:Destroy() end end
local function CHAM(p, t) for _, c in t do local r = (p.Size.Magnitude+c.Size.Magnitude)/2 if (p.Position-c.Position).Magnitude < r then for i = 0, 26 do local q = V(i%3-1,(i//3)%3-1,i//9-1)/2 local a, b = p.CFrame:PointToObjectSpace((c.CFrame*CF(c.Size*q)).Position), c.CFrame:PointToObjectSpace((p.CFrame*CF(p.Size*q)).Position) local ps, cs = p.Size/2, c.Size/2 if (math.abs(a.X) <= ps.X and math.abs(a.Y) <= ps.Y and math.abs(a.Z) <= ps.Z) or (math.abs(b.X) <= cs.X and math.abs(b.Y) <= cs.Y and math.abs(b.Z) <= cs.Z) then return true end end if c.Size.Magnitude > 1 and p.Size.Magnitude > 1 then return true end end end return false end
local function GIU(u, goc, mau, vl) u.Anchored, u.CanCollide, u.CanTouch, u.CanQuery, u.CastShadow, u.Material, u.UsePartColor, u.Name = true, false, false, false, goc.CastShadow, vl or goc.Material, mau ~= nil, (vl or goc.Material).Name if mau then u.Color = mau end return u end
local function TRONG(u) return not u or u.TriangleCount == 0 or u.Size.Magnitude < 0.05 end
local function TRUD(p, t) local ok, u = pcall(function() return p:SubtractAsync(t, CO, RE) end) if ok then return u end if tostring(u):find("empty") then return nil end loi += 1 print("lỗi cắt", p.Name, u) end
local function GIAO(p, t) local gop = t[1] if #t > 1 then local r = table.clone(t) table.remove(r, 1) gop = t[1]:UnionAsync(r, CO, RE) end local ok, u = pcall(function() return p:IntersectAsync({gop}, CO, RE) end) if gop ~= t[1] then gop:Destroy() end return ok and u or nil end
-- cắt mọi khối trong ds bằng các khuôn; trả về khối còn lại và mép (mép tô mau, vl). day = bề rộng mép
local function CAT(ds, khuon, day, mau, vl) local ra = {} for _, p in ds do
		local nho, to = {}, {} for _, f in khuon do for _, c in f(0) do table.insert(nho, c) end if day > 0 then for _, c in f(day) do table.insert(to, c) end end end
		if not CHAM(p, day > 0 and to or nho) then table.insert(ra, p:Clone()) else
			p.Parent = p.Parent or W local u = TRUD(p, day > 0 and to or nho) if not TRONG(u) then GIU(u, p) table.insert(ra, u) end
			if day > 0 then local m = GIAO(p, to) if not TRONG(m) then m.Parent = W local v = TRUD(m, nho) m:Destroy() if not TRONG(v) then table.insert(ra, GIU(v, p, mau, vl)) end end end end
		XOA(nho) XOA(to) end return ra end
local function VO_(k, f) return HA.GOP(k, "vo"..tostring(math.random()), CF(), function(m) f(m) for _, p in m:GetDescendants() do if p:IsA("BasePart") then p.CFrame = CF(0,700,0)*p.CFrame end end end, {va=false}) end
local function KHOI(bp) local t = {} for _, p in bp:GetChildren() do if p:IsA("BasePart") and p.Name ~= "Khop" then table.insert(t, p) end end return t end
local function GAN(ds, bp, hien) for _, p in ds do p:SetAttribute("Hien", hien) p.CanCollide, p.CanTouch, p.CanQuery, p.Anchored = false, false, false, true p.Name = p.Material.Name p.Parent = bp soKhoi += 1 if p:IsA("PartOperation") then soTG += p.TriangleCount end end end
local function LAY(kieu, ten) local m = SS[kieu][ten]:Clone() m.Parent = kho return m end
local function NAC(ds, khe, mau) local nho, ra = {}, {} for _, f in khe do for _, c in f(0) do table.insert(nho, c) end end for _, p in ds do p.Parent = W local a, b = TRUD(p, nho), GIAO(p, nho) if not TRONG(a) then table.insert(ra, GIU(a, p)) end if not TRONG(b) then table.insert(ra, GIU(b, p, mau or LUA, M.Neon)) end end XOA(nho) return ra end -- khe nứt cháy than, tô ngay trên mặt khối
-- vỡ một bộ phận: chỉ khối nào bị cắt mới tách thành hai bản lành/vỡ, khối còn nguyên thì dùng chung
local function VOBP(m, ten, a, b, khuon, day, mau, vl, them, chay, khe, mkhe, chi) local bp = m[ten] for _, p in KHOI(bp) do if p:GetAttribute("Hien") or (chi and p.Material ~= chi) then continue end
		local thu = {} for _, f in khuon do for _, c in f(day) do table.insert(thu, c) end end for _, f in khe or {} do for _, c in f(0) do table.insert(thu, c) end end local ch = CHAM(p, thu) XOA(thu) if ch then local ra = CAT({p}, khuon, day, mau, vl) if chay then local r2 = CAT(ra, khuon, chay, LUA, M.Neon) XOA(ra) ra = r2 end if khe then local r2 = NAC(ra, khe, mkhe) XOA(ra) ra = r2 end p:SetAttribute("Hien", a) GAN(ra, bp, b) end end
	if them then local g = Instance.new("Model") g.Parent = W local ds = VO_(g, them) GAN(ds, bp, b) g:Destroy() end end
local function TANG_(m, a, b, d, c, vl) THANH(m, a, b, {d,d}, c, vl or ME) end

---------------------------------------------------------------- 1. KẺ GÁC CHUÔNG: pha 2 choàng cháy rách, ngực nứt toác lộ than; chuông nứt 1, 2, 3
do local m = LAY("Map1_Trum", "KeGacChuong")
	VOBP(m, "Than", "pha1", "pha2", {
		KHIA(CF(-3.7,-0.4,5)*G(0,0,-14), 1.7, 7.4, 8), KHIA(CF(-1.7,-0.4,5)*G(0,0,-6), 1.6, 5.6, 8), KHIA(CF(0.1,-0.4,5)*G(0,0,4), 2, 9.6, 8), KHIA(CF(1.9,-0.4,5)*G(0,0,5), 1.7, 6.6, 8), KHIA(CF(3.3,-0.4,5)*G(0,0,9), 1.4, 8.2, 8), LO(CF(-1.7,8.7,4)*G(0,0,20), 1.1, 1.7, 5), LO(CF(1.6,9.8,4)*G(0,0,-30), 0.9, 1.4, 5),
		KHIA(CF(0.35,0.5,-2.3)*G(0,0,4), 0.9, 3.4, 1.2), KHIA(CF(-0.55,0.5,-2.3)*G(0,0,-3), 0.6, 2.2, 1.2), LO(CF(-1.05,10.95,-1.6)*G(0,18,10), 1.15, 1.9, 1.5), LO(CF(1.15,9.7,-1.5)*G(0,-20,-14), 0.9, 1.3, 1.4), NUT(CF(0.75,12.2,-1.5), 1.3, 0.1, {0.5,0.1}, {0,-0.5}, {0.45,-1}, {0.05,-1.6}), NUT(CF(-0.8,9.9,-1.5), 1.3, 0.1, {-0.1,0.2}, {0.3,-0.35}, {-0.15,-0.8})}, 0.26, CHAY, nil, nil, 0.07)
	VOBP(m, "Than", "pha1", "pha2", {}, 0, nil, nil, function(g)
		P(g, V(3,3.4,1.1), CF(0,10.5,-0.62), TOI, FB) for _, q in {{-1.4,11.6,-1,10.9},{-1,10.9,-1.3,10.2},{-1,10.9,-0.6,10.6},{0.9,10.2,1.3,9.6},{1.3,9.6,1,9.1}} do TANG_(g, V(q[1],q[2],-1.2), V(q[3],q[4],-1.2), 0.17, LUA, M.Neon) end for _, q in {{-1.75,11.75,-28,0.75},{1.75,10.3,24,0.7},{-0.75,9.75,-14,0.5},{1.2,12.2,40,0.55}} do TAMG(g, CF(q[1],q[2],-2.12)*G(18,0,q[3]), q[4]*0.62, q[4]*1.5, 0.12, SATDEN, ME) end end)
	-- chuông: tách riêng phần chuông khỏi cây lưỡi hái
	local bp = m.Chuy local C = CF(5.27,8.2,0.41) local function HOP() return MIENG("Part", V(2,2.35,2.3), C*CF(0.1,-0.05,0)) end local goc = {}
	for _, p in KHOI(bp) do if p.Material == ME then local h = HOP() if CHAM(p, {h}) then local a = GIAO(p, {h}) if not TRONG(a) then GIU(a, p) a.Parent = W table.insert(goc, a) local r = TRUD(p, {h}) if not TRONG(r) then GAN({GIU(r, p)}, bp, nil) end p:Destroy() end end h:Destroy() end end
	local function N(goc_, y, dai, day, lech) return NUT(CF(C.X,C.Y+y,C.Z)*G(0,goc_,0)*CF(0,0,-1), 2, day, {0,0}, {lech,-dai*0.3}, {-lech*0.7,-dai*0.55}, {lech*0.8,-dai*0.8}, {0,-dai}) end
	local n1 = {N(0,-0.1,1.05,0.1,0.13), N(170,0.1,1.2,0.1,-0.13)} local n2 = {N(0,0.55,1.65,0.13,0.17), N(75,0.2,1.35,0.12,-0.16), N(200,0.35,1.4,0.12,0.16)} local n3 = {N(40,0.8,1.9,0.15,0.18), N(120,0.7,1.8,0.15,-0.18), N(265,0.8,1.9,0.15,0.17)}
	local me2 = {KHIA(CF(C.X,6.9,C.Z)*G(0,150,0)*CF(0.25,0,-0.8)*G(0,0,8), 0.8, 1.05, 1.3)} local me3 = {KHIA(CF(C.X,6.8,C.Z)*G(0,150,0)*CF(0.1,0,-0.8)*G(0,0,8), 1.5, 1.75, 1.4), KHIA(CF(C.X,6.8,C.Z)*G(0,-10,0)*CF(-0.2,0,-0.8)*G(0,0,-10), 1.2, 1.3, 1.4)}
	GAN(NAC(goc, n1), bp, "chuong1") local b2 = CAT(goc, me2, 0.07, C3(66,46,28), ME) GAN(NAC(b2, n2), bp, "chuong2") XOA(b2) local b3 = CAT(goc, me3, 0.09, LUA, M.Neon) GAN(NAC(b3, n3), bp, "chuong3") XOA(b3) GAN(goc, bp, "chuong0") end

---------------------------------------------------------------- 2. VỊ VUA RỖNG: vương miện gãy nửa, vai trái vỡ, ngực thủng rộng thấy bên trong rỗng
do local m = LAY("Map1_Trum", "VuaGiaSat")
	VOBP(m, "Dau", "lanh", "vo", {RANG(CF(0.35,9.35,0)*G(0,0,-38), 3.4, 3, 4, 5), LO(CF(0.55,8.5,-1.2)*G(0,0,20), 0.6, 0.9, 1.6)}, 0.08, DEN0, ME)
	VOBP(m, "TayTrai", "lanh", "vo", {RANG(CF(-2.35,6.75,0)*G(0,0,52), 3.4, 2.6, 4, 5)}, 0.08, DEN0, ME)
	VOBP(m, "Than", "lanh", "vo", {LO(CF(-0.35,5.7,-1.3)*G(0,0,12), 1.5, 2.3, 1.5), KHIA(CF(-1.4,-0.2,2.4)*G(0,0,8), 1.3, 4.6, 4), KHIA(CF(1.2,-0.2,2.4)*G(0,0,-6), 1.5, 3.7, 4)}, 0.08, DEN0, ME, function(g)
		for _, q in {{-0.75,5.1,-0.2,5.9},{-0.2,5.9,-0.65,6.5},{-0.2,5.9,0.35,6.3},{-0.4,5.55,0.2,5.1}} do TANG_(g, V(q[1],q[2],-0.52), V(q[3],q[4],-0.52), 0.13, LUA, M.Neon) end end) end

---------------------------------------------------------------- 3. KỴ SĨ GIÁO: chỏm mũ và nửa mặt nạ vỡ, cánh lưng gãy, vai phải nứt mất nửa
do local m = LAY("Map1_Trum", "KySiGiao")
	VOBP(m, "Dau", "lanh", "vo", {RANG(CF(-0.2,8.05,0)*G(0,0,26), 3, 3, 4, 5), LO(CF(-0.5,7.1,-0.8)*G(0,0,10), 0.7, 0.9, 1)}, 0.07, DEN0, ME, function(g) P(g, V(0.95,1.35,0.9), CF(0,7.15,0), TOI, FB) P(g, V(0.22,0.1,0.06), CF(-0.26,7.4,-0.45), LUA, M.Neon) end)
	VOBP(m, "TayTrai", "lanh", "vo", {RANG(CF(-2.42,5.4,0)*G(0,0,85), 11, 5, 7, 14, 0.2), RANG(CF(-2.3,6.85,0), 4, 3, 5, 6, 0.2), RANG(CF(-2.12,6.3,0)*G(0,0,90), 1.7, 3, 6, 4, 0.15)}, 0.08, DEN0, ME)
	VOBP(m, "TayPhai", "lanh", "vo", {RANG(CF(1.95,6,0)*G(0,0,-55), 3, 2.4, 4, 5)}, 0.08, DEN0, ME)
	VOBP(m, "Than", "lanh", "vo", {LO(CF(0.5,4.9,-1)*G(0,0,-20), 0.9, 1.5, 1.3)}, 0.07, DEN0, ME, function(g) P(g, V(1.7,2.2,1), CF(0,4.9,0.1), TOI, FB) TANG_(g, V(0.3,4.4,-0.45), V(0.6,4.95,-0.45), 0.12, LUA, M.Neon) TANG_(g, V(0.6,4.95,-0.45), V(0.4,5.45,-0.45), 0.12, LUA, M.Neon) end) end

---------------------------------------------------------------- 4. CAI NGỤC: lồng sắt trên đầu bung mất nửa, cánh cửa ngục trên tay trái gãy đôi, áo da rách
do local m = LAY("Map1_Quai2", "CaiNgucXich")
	VOBP(m, "Dau", "lanh", "vo", {RANG(CF(0.15,7.5,0)*G(0,0,-48), 3.6, 3, 4, 4)}, 0.07, DEN0, ME)
	VOBP(m, "TayTrai", "lanh", "vo", {RANG(CF(-3.3,4.2,0)*G(0,0,80), 8, 4, 3, 7)}, 0.07, DEN0, ME)
	VOBP(m, "Than", "lanh", "vo", {LO(CF(-0.6,5,-1)*G(0,0,20), 0.9, 1.6, 1.3), KHIA(CF(0.8,0,-1)*G(0,0,4), 0.9, 2.6, 2), KHIA(CF(-0.9,0,1)*G(0,0,-6), 1.1, 3, 2)}, 0.07, CHAY, LE, function(g) P(g, V(1.7,2.2,0.9), CF(0,5,-0.1), TOI, FB) end) end

---------------------------------------------------------------- 5. KHỔNG LỒ ĐÁ: vai trái sạt hẳn, đầu mẻ góc, ngực nứt, đai đá cẳng tay phải vỡ
do local m = LAY("Map1_Quai2", "KhongLoDa") local DA = C3(52,49,47) local L2 = C3(190,66,34)
	VOBP(m, "Dau", "lanh", "vo", {RANG(CF(0.8,11.9,-1.8)*G(0,0,-34), 4, 3, 6, 4, 0.55)}, 0.12, DA, M.Slate)
	VOBP(m, "TayTrai", "lanh", "vo", {RANG(CF(-5.3,10.1,0)*G(0,0,52), 7, 4, 6, 5, 0.8)}, 0.14, DA, M.Slate)
	VOBP(m, "TayPhai", "lanh", "vo", {LO(CF(5.6,4.4,-1.4)*G(0,-35,15), 1.7, 2.4, 1.4)}, 0.12, DA, M.Slate)
	VOBP(m, "Than", "lanh", "vo", {RANG(CF(-3.8,12.2,0)*G(0,0,40), 6, 4, 8, 5, 0.8), RANG(CF(-1.7,11.9,3)*G(0,0,-20), 4.4, 5, 3.6, 4, 0.9)}, 0.12, DA, M.Slate, nil, nil, {NUT(CF(0.4,9.4,-2.4), 3.4, 0.3, {-0.6,2.4}, {0.4,1.2}, {-0.5,0.2}, {0.5,-1}, {-0.1,-2.2}), NUT(CF(0.4,9.4,-2.4), 3.4, 0.24, {0.4,1.2}, {1.5,1.7}, {2.2,1.2}), NUT(CF(0.4,9.4,-2.4), 3.4, 0.24, {-0.5,0.2}, {-1.5,-0.3}, {-2.1,-1.1})}, L2) end

---------------------------------------------------------------- 6. ĐỒ TỂ: bao trùm đầu rách nửa mặt, vai phải rách, tạp dề toạc
do local m = LAY("Map1_Quai2", "DoTe") local VAIC = C3(58,44,36)
	VOBP(m, "Dau", "lanh", "vo", {RANG(CF(0.35,8.3,0)*G(0,0,-36), 3.4, 3, 4, 4)}, 0.07, VAIC, FB, function(g) P(g, V(0.95,1.25,0.95), CF(0.02,7.95,-0.05), C3(88,62,54), M.Slate) for i = 0, 2 do TANG_(g, V(0.42-i*0.2,8.55,-0.54), V(0.3-i*0.2,8.2,-0.56), 0.07, C3(96,34,30), M.Slate) end P(g, V(0.16,0.12,0.08), CF(0.22,8.02,-0.54), LUA, M.Neon) end)
	VOBP(m, "TayTrai", "lanh", "vo", {RANG(CF(-2.55,6.1,0)*G(0,0,58), 3.6, 2.4, 4, 4)}, 0.07, VAIC, FB)
	VOBP(m, "TayPhai", "lanh", "vo", {RANG(CF(2.6,6.1,0)*G(0,0,-62), 3.6, 2.4, 4, 4)}, 0.07, VAIC, FB)
	VOBP(m, "Than", "lanh", "vo", {KHIA(CF(0.55,0,-1.6)*G(0,0,-5), 1.1, 4.2, 2.6), KHIA(CF(-1.05,0,-1.6)*G(0,0,6), 0.9, 3.1, 2.6), LO(CF(0.6,5.3,-1.5)*G(0,0,-25), 0.8, 1.7, 1)}, 0.07, VAIC, FB) end

---------------------------------------------------------------- 7. KẺ NỆN HUYỆT: bia mộ trên lưng gãy nửa, mặt nạ xương mất nửa, đá vai trái vỡ
do local m = LAY("Map1_Quai2", "CanhMoBua") local DA = C3(58,55,53)
	VOBP(m, "Dau", "lanh", "vo", {RANG(CF(0.15,8,-1.2)*G(0,0,-50), 3, 2.4, 3.4, 4)}, 0.07, CHAY, FB, function(g) P(g, V(0.75,1.05,0.7), CF(0.02,7.65,-1.35)*G(-14,0,0), C3(92,86,76), M.Slate) P(g, V(0.1,0.09,0.06), CF(0.19,7.72,-1.74), LUA, M.Neon) end)
	VOBP(m, "Than", "lanh", "vo", {RANG(CF(0.2,6.7,1.2)*G(0,0,24), 6, 4, 4, 6)}, 0.1, DA, M.Slate, nil, nil, nil, nil, M.Slate)
	VOBP(m, "Than", "lanh", "vo", {LO(CF(0.5,5.6,-1.4)*G(0,0,15), 0.9, 1.5, 1)}, 0.08, DA, M.Slate)
	VOBP(m, "TayTrai", "lanh", "vo", {RANG(CF(-1.2,7.3,0)*G(0,0,90), 6, 5, 6, 5, 0.2)}, 0.08, DA, M.Slate, nil, nil, nil, nil, M.Slate) end
print("lỗi", loi, "khối thêm", soKhoi, "tam giác thêm", soTG)
for _, m in kho:GetChildren() do local d, t = {}, 0 for _, p in m:GetDescendants() do if p:IsA("BasePart") and p.Name ~= "Khop" then local h = p:GetAttribute("Hien") or "chung" d[h] = (d[h] or 0)+1 end end local s = m.Name for k, v in d do s ..= " "..k.."="..v end print(s) end
