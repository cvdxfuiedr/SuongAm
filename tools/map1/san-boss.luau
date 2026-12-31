-- SÂN BOSS 6: thánh đường chuông lộ thiên, mái và tường đã sập từ lâu. Tâm (637, 867), cổng chính phía tây
-- Khối nhìn thấy không chặn người; chặn bằng hộp vô hình trong thư mục "Chan" (đơn giản, nhẹ cho điện thoại)
local g = MOI('SanBoss') NGAU = Random.new(606)
local TAM = V(637, 0, 867)
local F_BAN, F_CHAN = Instance.new("Folder"), Instance.new("Folder") F_BAN.Name, F_CHAN.Name = "BanSao", "Chan" F_BAN.Parent, F_CHAN.Parent = g, g
local KB, DANG = {}, 0
-- a: độ, 0 = đông, 90 = nam, 180 = tây, 270 = bắc. Trả về khung có -Z nhìn vào tâm sân
local function CUC(a, r, y) local p = TAM + V(cos(rad(a))*r, y or 0, sin(rad(a))*r) return CFrame.lookAt(p, V(TAM.X, p.Y, TAM.Z)) end
local function CHAN(cf, s, o) o = o or {} o.trong, o.bong = 1, false local p = P0(F_CHAN, s, cf, C3(90,90,90), M.Slate, o) p.Name = "Chan" return p end
-- chia = n: rải khối vào n nhóm gộp, khối chồng nhau rơi vào nhóm khác nhau nên ít bị cắt vụn, nhẹ tam giác
-- khuôn: dựng một lần trên cao, gộp theo vật liệu, sau đó nhân bản. chan = {{cỡ, khung}}
local function KHUON(ten, f, chan, o) o = o or {}
	local m, g0 = Instance.new("Model"), CF(0,700,0) m.Name = o.ten or "Khuon" m.Parent = W f(m, g0)
	local nhom, k = {}, {ds = {}, chan = chan or {}} KB[ten] = k
	local stt = 0 for _, p in m:GetDescendants() do if p:IsA("BasePart") then stt += 1 local q = p.Material.Name..tostring(p.CastShadow)..p.Transparency..stt%(o.chia or 1) nhom[q] = nhom[q] or {{}} local t = nhom[q] if #t[#t] >= 90 then table.insert(t, {}) end table.insert(t[#t], p) end end
	local con = 1 -- giữ 1 cho tới khi phát hết việc, kẻo khuôn bị hủy sớm
	for _, t in nhom do for _, l in t do con += 1 DANG += 1 task.spawn(function() local a, u = table.remove(l, 1), nil
		if #l > 0 then local ok, e = pcall(function() return a:UnionAsync(l, Enum.CollisionFidelity.Box, o.net and Enum.RenderFidelity.Precise or Enum.RenderFidelity.Automatic) end)
			if ok then u = e u.UsePartColor = false u.Anchored, u.Material, u.CastShadow, u.Transparency = true, a.Material, a.CastShadow, a.Transparency else print("khuôn hỏng", ten, e) end else u = a end
		if u then u.CanCollide = false u.Parent = nil table.insert(k.ds, {u, g0:ToObjectSpace(u.CFrame)}) end
		con -= 1 DANG -= 1 if con == 0 then m:Destroy() end end) end end con -= 1 if con == 0 then m:Destroy() end
end
local function DOI() local t = os.clock() while DANG > 0 and os.clock()-t < 60 do task.wait(0.05) end end
local function DAT(ten, cf, tl) local k, ra = KB[ten], {} tl = tl or 1
	for i, x in k.ds do local p = x[1]:Clone() if tl ~= 1 then p.Size *= tl end p.CFrame = cf*CF(x[2].Position*tl)*x[2].Rotation p.Name = ten p.Parent = F_BAN ra[i] = p end
	for _, c in k.chan do CHAN(cf*CF(c[2].Position*tl)*c[2].Rotation, c[1]*tl) end return ra end
local NHE = {bong=false}
local function DA1(m, s, cf, mau, vl, o) return P(m, s, cf, mau or S.tuong, vl or LM, o) end
-- gờ ngang một mặt: phiến sáng trên phiến tối
local function GO2(m, cf, w, d) P(m, V(w,0.8,d+0.9), cf, S.sang, LM) P(m, V(w-0.3,0.7,d+0.35), cf*CF(0,-0.75,0), S.bong, LM, NHE) end
-- vòm nhọn chỉ giữ một số viên: giu(i, s)
local function CUNG2(m, cf, w, h, t, d, n, mau, giu) local _, r, cx = ARC(w, h) local th = math.acos(-cx/r)
	for i = 0, n-1 do local a, c = (i+0.5)/n*th, 2*(r+t)*math.tan(th/n/2) for s = -1, 1, 2 do if not giu or giu(i, s) then
		P(m, V(t,c,d+(i%2)*0.07), cf*CF(s*(cx+(r+t/2)*cos(a)),(r+t/2)*sin(a),0)*G(0,0,s*math.deg(a)), mau, LM) end end end end
-- lớp vòm ngoài kèm cột con hai bên
local function LOPVOM(m, cf, w, chan, vuon, z, n, giu) for s = -1, 1, 2 do if not giu or giu(0, s) then
		P(m, V(1,chan-1.6,1), cf*CF(s*(w+0.5),1.6+(chan-1.6)/2,z)*G(0,45,0), S.nga, LM, NHE) P(m, V(1.8,1.6,1.8), cf*CF(s*(w+0.5),0.8,z), S.chan, LM, NHE)
		P(m, V(1.9,0.9,1.7), cf*CF(s*(w+0.5),chan,z), S.sang, LM, NHE) end end CUNG2(m, cf*CF(0,chan,z), w, vuon, 1.15, 1.3, n, S.sang, giu) end
-- mạch ngang đơn giản trên một mảng đặc
local function VACH(m, cf, w, y0, y1, z, b) for y = y0+b, y1-0.6, b do P(m, V(w,0.1,0.08), cf*CF(0,y,z), DO(S.tuong,0.62), LM, NHE) end end
---------------------------------------------------------------- nhịp vòm của vành tường
local RN, DN = 24, 4 -- rộng một nhịp, dày tường
local CHANNHIP = {{V(5,30,4), CF(-9.5,15,0)}, {V(5,30,4), CF(9.5,15,0)}}
local function NHIP(m, B) for s = -1, 1, 2 do DA1(m, V(5,2.6,6), B*CF(s*9.7,1.3,0), S.chan) DA1(m, V(4.8,0.6,5.2), B*CF(s*9.7,2.9,0), S.sang) end
	CUASO(m, B, RN, 31, DN, {w=7,be=0,chan=14,vuon=11,k=1,n=8,v=7,mach=true})
	LOPVOM(m, B, 7.9, 14, 12.2, -2.5, 7)
	GO2(m, B*CF(0,31.2,0), RN, DN)
	for s = -1, 1, 2 do local a, b = (B*CF(s*10.4,26,-2.4)).Position, (B*CF(0,40,-2.4)).Position THANH(m, a, b, {0.9,1.1}, S.sang, LM) -- đầu hồi nhọn có lá đá
		for k = 1, 6 do local p = a:Lerp(b,k/7) P(m, V(0.9,1.3,0.9), CF(p)*B.Rotation*CF(s*0.6,0.8,0)*G(0,0,45-s*14), S.nga, LM, NHE) end end
	for i = 0, 3 do P(m, V(3+i%2,8.6-i*2.6 > 0 and 1.9 or 1,2.4), B*CF(0,32.6+i*1.8,0.3)*CF((i%2-0.5)*0.8,0,0), DO(S.tuong,0.9+i*0.03), LM) end
	NHON(m, B*CF(0,39.4,-2.4), 1.5, 9, true)
	for i = -3, 3 do if i ~= 0 and i ~= -2 and i ~= 3 then P(m, V(2.3,1.6+(i%3)*0.7,2.6), B*CF(i*3.4,32.2+(1.6+(i%3)*0.7)/2-0.7,0.2), S.nga, LM) end end end
KHUON("nhip", NHIP, CHANNHIP)
-- nhịp cao hai tầng
KHUON("nhipcao", function(m, B) for s = -1, 1, 2 do DA1(m, V(5,2.6,6), B*CF(s*9.7,1.3,0), S.chan) DA1(m, V(4.8,0.6,5.2), B*CF(s*9.7,2.9,0), S.sang) end
	CUASO(m, B, RN, 31, DN, {w=7,be=0,chan=14,vuon=11,k=1,n=8,v=7,mach=true}) LOPVOM(m, B, 7.9, 14, 12.2, -2.5, 7) GO2(m, B*CF(0,31.2,0), RN, DN)
	for i = -1, 1 do CUASO(m, B*CF(i*8,31.6,0.3), 8, 15, 3, {w=2.3,be=2,chan=7.5,vuon=4.6,k=0.7,ho=i ~= 0 and 2 or nil,n=5,v=4}) end
	GO2(m, B*CF(0,47,0.3), RN, 3)
	for i, h in {4.6,3.2,2.3,0,1.6,0,2.8} do if h > 0 then P(m, V(3.3,h,2.4), B*CF(-13.6+i*3.4,47.2+h/2,0.3), DO(S.tuong,0.95), LM) end end end, {{V(5,47,4),CF(-9.5,23.5,0)},{V(5,47,4),CF(9.5,23.5,0)}})
-- nhịp gãy: bên trái còn nửa vòm, bên phải chỉ còn chân; s0 lật bên
local function NHIPGAY(m, B, s0) local f = ARC(8, 12)
	for s = -1, 1, 2 do DA1(m, V(5,2.6,6), B*CF(s*9.7,1.3,0), S.chan) DA1(m, V(4.8,0.6,5.2), B*CF(s*9.7,2.9,0), S.sang) end
	for i = 1, 16 do local x = -12+(i-0.5)*1.5 local u = x*s0 -- u âm: phía còn cao
		local dinh = u < -9 and 31 or u < 0 and 31-math.floor((u+9)*0.62)*2.3 or u > 7 and 11.5-math.floor((u-7)*1.1)*2.3+(i%2)*1.1 or 0
		local day = math.abs(x) < 7.4 and 14+f(x) or 0
		if dinh > day+0.4 then P(m, V(1.5,dinh-day,DN), B*CF(x,(dinh+day)/2,0), DO(S.tuong,0.96+(i%2)*0.05), LM) P(m, V(1.35,1,DN*0.8), B*CF(x,dinh+0.2,R(-0.2,0.2))*G(R(-9,9),R(-14,14),R(-10,10)), S.nga, LM) end end
	VACH(m, B*CF(-9.7*s0,0,0), 4.4, 3, 30, -DN/2-0.02, 2.3) VACH(m, B*CF(9.7*s0,0,0), 4.4, 3, 9, -DN/2-0.02, 2.3)
	for _, z in {-0.15} do CUNG2(m, B*CF(0,14,z), 7, 11, 1, DN+0.4, 7, S.sang, function(i, s) return s == -s0 and i < 5 end) end
	P(m, V(0.9,14,DN+0.3), B*CF(-7.4*s0,7,-0.12), S.sang, LM) P(m, V(0.9,8,DN+0.3), B*CF(7.4*s0,4,-0.12), S.sang, LM)
	LOPVOM(m, B, 7.9, 14, 12.2, -2.5, 7, function(i, s) return s == -s0 and i < 4 end) end
KHUON("gay1", function(m, B) NHIPGAY(m, B, 1) end, {{V(5,30,4),CF(-9.5,15,0)},{V(5,9,4),CF(9.5,4.5,0)}})
KHUON("gay2", function(m, B) NHIPGAY(m, B, -1) end, {{V(5,30,4),CF(9.5,15,0)},{V(5,9,4),CF(-9.5,4.5,0)}})
-- trụ giữa hai nhịp, chống giật cấp hai phía
local function TRUNHIP(m, B, H, dinh) DA1(m, V(7,2.4,9.4), B*CF(0,1.2,0), S.chan) DA1(m, V(6.2,0.7,8.6), B*CF(0,2.7,0), S.sang)
	DA1(m, V(4.6,H,5), B*CF(0,H/2,0), S.nga)
	TRU(m, B*CF(0,0,-2.4), 3.4, H > 30 and {{0,10,2.6},{10,21,1.7},{21,30,0.9}} or {{0,10,2.6},{10,17,1.7}})
	TRU(m, B*CF(0,0,2.4)*G(0,180,0), 3.6, H > 30 and {{0,12,6},{12,23,4},{23,31,2}} or {{0,9,5},{9,16,3}})
	if dinh then P(m, V(5.6,0.9,6), B*CF(0,H+0.2,0), S.sang, LM) P(m, V(5,0.7,5.4), B*CF(0,H-0.6,0), S.bong, LM, NHE) NHON(m, B*CF(0,H+0.5,0), 3.2, 15, true)
		for q = 0, 270, 90 do NHON(m, B*G(0,q,0)*CF(2,H+0.5,2), 1, 6.5) end
	else for i = 0, 5 do P(m, V(R(1.5,2.4),R(0.9,2.6),R(1.6,2.6)), B*CF((i%2-0.5)*2.2,H+0.3,(i%3-1)*1.6)*G(R(-9,9),R(-20,20),R(-9,9)), DO(S.nga,R(0.88,1)), LM) end end end
KHUON("tru", function(m, B) TRUNHIP(m, B, 34, true) end, {{V(5,34,10),CF(0,17,0)},{V(3.6,12,6),CF(0,6,5.4)}})
KHUON("trugay", function(m, B) TRUNHIP(m, B, 20.5, false) end, {{V(5,21,10),CF(0,10.5,0)},{V(3.6,9,5),CF(0,4.5,4.9)}})
KHUON("chantru", function(m, B) DA1(m, V(7,2.4,9.4), B*CF(0,1.2,0), S.chan) DA1(m, V(6.2,0.7,8.6), B*CF(0,2.7,0), S.sang)
	for i = 0, 2 do for j = 0, 1 do local h = ({5.6,3.3,1.9,4.4,2.4,1.2})[i*2+j+1] P(m, V(2.25,h,2.5), B*CF((j-0.5)*2.3,3+h/2,(i-1)*2.55), DO(S.tuong,0.94+j*0.05), LM) P(m, V(1.9,0.8,2), B*CF((j-0.5)*2.3,3.2+h,(i-1)*2.5)*G(R(-9,9),R(-20,20),R(-9,9)), S.nga, LM) end end end, {{V(6,7,9),CF(0,3.5,0)}})
KHUON("tuongthap", function(m, B) DA1(m, V(18,2,5), B*CF(0,1,0), S.chan) for i, h in {6.4,5.2,7.5,4,2.6,3.4,1.4,2.2} do P(m, V(2.2,h,3), B*CF(-9.9+i*2.2,2+h/2,0), DO(S.tuong,0.94+(i%2)*0.06), LM) P(m, V(1.8,0.9,2.4), B*CF(-9.9+i*2.2,2.2+h,0)*G(R(-9,9),R(-15,15),R(-9,9)), S.nga, LM) end VACH(m, B*CF(-4.4,0,0), 8.6, 2, 7, -1.53, 2.3) end, {{V(18,6.5,4),CF(0,3.25,0)}})
---------------------------------------------------------------- hai tháp cổng
local function MATT(m, B, w, h, D, q) for f = 0, 3 do CUASO(m, B*G(0,90*f,0)*CF(0,0,-(w/2-D/2)), f%2==0 and w or w-2*D, h, D, q) end end
KHUON("thapduoi", function(m, B) DA1(m, V(14,2.6,14), B*CF(0,1.3,0), S.chan) DA1(m, V(13,0.8,13), B*CF(0,3,0), S.sang) DA1(m, V(12,4.4,12), B*CF(0,5.4,0), S.tuong) P(m, V(12.6,0.7,12.6), B*CF(0,7.8,0), S.sang, LM)
	DA1(m, V(7.6,24,7.6), B*CF(0,20,0), S.toi, M.Slate)
	MATT(m, B*CF(0,8,0), 10.4, 23, 1.4, {w=1.9,be=3,chan=13.5,vuon=4.2,k=0.7,ho=2,n=5,v=4})
	P(m, V(12.2,0.9,12.2), B*CF(0,31.4,0), S.sang, LM) P(m, V(11.4,0.8,11.4), B*CF(0,30.6,0), S.bong, LM, NHE)
	for f = 0, 3 do for s = -1, 1, 2 do TRU(m, B*G(0,90*f,0)*CF(s*4.2,0,-5.2), 2, {{0,13,2.6},{13,27,1.5}}) end if f%2 == 0 then VACH(m, B*G(0,90*f,0), 6.2, 8.5, 30, -5.22, 2.3) end end end, {{V(13,32,13),CF(0,16,0)}})
KHUON("thaptren", function(m, B) DA1(m, V(6.8,20,6.8), B*CF(0,10,0), S.toi, M.Slate)
	MATT(m, B, 9.4, 21, 1.3, {w=1.7,be=2.4,chan=12,vuon=3.8,k=0.65,ho=2,n=5,v=4}) P(m, V(11.4,1,11.4), B*CF(0,21.3,0), S.sang, LM) P(m, V(10.6,0.8,10.6), B*CF(0,20.4,0), S.bong, LM, NHE)
	for f = 0, 3 do local F = B*G(0,90*f,0) TRU(m, F*CF(-3.9,0,-4.7), 1.6, {{0,14,1.1}}) TRU(m, F*CF(3.9,0,-4.7), 1.6, {{0,14,1.1}})
		for i = -1, 1 do P(m, V(1.9,2.4,1), F*CF(i*3,23,-4.6), S.nga, LM) TAMG(m, F*CF(i*3,24.2,-4.6), 1.2, 1.7, 1.1, S.sang, LM) end if f ~= 2 then NHON(m, F*CF(4.6,20,-4.6), 2, 13, true, true) end end
	THAP4(m, B*CF(0,21.8,0), 7.4, 17, S.dong, M.Concrete) P(m, V(0.35,4,0.35), B*CF(0,39,0), S.vang2, ME) end)
KHUON("thapvo", function(m, B) for f = 0, 3 do local F = B*G(0,90*f,0) local hs = ({[0]={2,1.2,2.6,4,7.5,10},[1]={11,14,12,8.5,6,3},[2]={3,2,1.2,2.2,1,1.6},[3]={1.4,1,2.4,1.6,1.2,2}})[f]
	for i, h in hs do P(m, V(1.6,h,1.5), F*CF(-4+(i-1)*1.6,h/2,-4.4), S.tuong, LM) P(m, V(1.4,0.9,1.3), F*CF(-4+(i-1)*1.6,h+0.2,-4.4)*G(R(-9,9),R(-15,15),R(-10,10)), S.nga, LM) end end
	P(m, V(8,0.6,8), B*CF(0,0.2,0), S.bong, M.Slate) for i = 0, 3 do THANH(m, (B*CF(-3+i*1.6,0,2)).Position, (B*CF(-2+i*2.4,10-i*1.9,-3)).Position, 0.55, S.go2, WD) end end)
---------------------------------------------------------------- tượng khóc, trùm khăn, hai tay che mặt
local function VAY(m, B, vs, day, mau) for i = 1, #vs-1 do local a, b, n = vs[i], vs[i+1], #vs[i] for j = 1, n do local k = j%n+1 PAN(m, b[j], b[k], a[j], a[k], day, DO(mau, j%2==0 and 1 or 0.84), LM) end end end
local function KHOC(m, B0) local c1, c2 = C3(158,146,122), C3(128,117,98)
	P(m, V(7.6,1.2,7.6), B0*CF(0,0.6,0), S.chan, LM) P(m, V(6.4,0.9,6.4), B0*CF(0,1.65,0), S.nga, LM) P(m, V(5.2,2.6,5.2), B0*CF(0,3.4,0), S.tuong, LM) P(m, V(6,0.6,6), B0*CF(0,5,0), S.sang, LM)
	for f = 0, 3 do P(m, V(3,1.7,0.2), B0*G(0,90*f,0)*CF(0,3.4,-2.62), S.bong, LM, NHE) end
	local B = B0*CF(0,5.3,0)
	VAY(m, B, {VONG(B,0,2.5,2.3,10,0,0.2,0.09), VONG(B,6.8,1.35,1.15,10,0,0,0.04)}, 0.3, c1)
	-- vạt trước: năm nếp dài, che khoảng hở giữa áo choàng
	for i = -2, 2 do THANH(m, (B*CF(i*0.42,8.4,-1.3)).Position, (B*CF(i*0.86,0.1+math.abs(i)*0.12,-2.75+math.abs(i)*0.22)).Position, {0.92,0.5}, DO(c1,i%2==0 and 1.04 or 0.84), LM) end
	-- áo choàng phủ vai, mở phía trước
	for j = 0, 7 do local a = rad(-38+j*256/7) local function q(y, r, k) return (B*CF(cos(a)*r*(1+(j%2)*0.08), y, sin(a)*r*0.86+(k or 0))).Position end local mm = DO(c1, j%2==0 and 1 or 0.76)
		THANH(m, q(9.6,1.25,-0.15), q(5.6,2.15,0.1), {1.4,0.3}, mm, LM) THANH(m, q(5.8,2.12,0.1), q(0.4+(j%3)*0.35,2.95,0.3), {2,0.3}, mm, LM) end
	P(m, V(3.1,1.1,1.8), B*CF(0,9,-0.1), c1, LM) for s = -1, 1, 2 do 
		THANH(m, (B*CF(s*1.6,8.9,-0.5)).Position, (B*CF(s*1.4,7,-1.7)).Position, {0.9,0.95}, c1, LM) THANH(m, (B*CF(s*1.35,6.9,-1.75)).Position, (B*CF(s*0.4,9.9,-2.05)).Position, {0.8,0.7}, DO(c1,0.92), LM) P(m, V(0.5,3,1.1), B*CF(s*1.3,5.7,-1.55)*G(-4,0,0)*G(180,0,0), DO(c1,0.8), LM, {lop="WedgePart"})
		P(m, V(0.66,1.5,0.4), B*CF(s*0.36,10.45,-1.98)*G(18,0,-s*8), c1, LM) end
	-- đầu gục trong khăn
	local D = B*CF(0,9.6,-0.55)*G(-26,0,0)
	local vs = {VONG(D,-0.7,1.65,1.45,8,0,0.15), VONG(D,0.5,1.35,1.3,8), VONG(D,1.7,1.25,1.25,8), VONG(D,2.6,0.8,0.9,8,0,0.1), VONG(D,3.1,0.12,0.12,8,0,0.35)}
	for i = 1, 4 do for j = 1, 8 do local k = j%8+1 if i == 4 or i == 1 or not (j == 6) then PAN(m, vs[i+1][j], vs[i+1][k], vs[i][j], vs[i][k], 0.3, DO(c1, j%2==0 and 1 or 0.86), LM) end end end
	P(m, V(1.55,2.1,0.7), D*CF(0,0.85,-0.72), DO(c1,0.86), LM) P(m, V(1.6,0.32,0.4), D*CF(0,1.45,-1.06), DO(c1,0.98), LM) P(m, V(0.3,0.95,0.34), D*CF(0,0.95,-1.12)*G(10,0,0), c1, LM) end
KHUON("khoc", KHOC, {{V(6.6,5.3,6.6),CF(0,2.65,0)},{V(4.6,10,4),CF(0,10,0)}}, {ten="Tuong",chia=3})
KHUON("khocgay", function(m, B0) local c2 = C3(150,138,116) P(m, V(7.6,1.2,7.6), B0*CF(0,0.6,0), S.chan, LM) P(m, V(6.4,0.9,6.4), B0*CF(0,1.65,0), S.nga, LM) P(m, V(5.2,2.6,5.2), B0*CF(0,3.4,0), S.tuong, LM) P(m, V(6,0.6,6), B0*CF(0,5,0), S.sang, LM)
	local B = B0*CF(0,5.3,0) VAY(m, B, {VONG(B,0,2.5,2.3,10,0,0.2,0.09), VONG(B,3.6,1.85,1.7,10,0,0.1,0.07)}, 0.3, c2) for i, h in {4.6,3.9,5.3,4.2} do P(m, V(1.4,h,1.3), B*CF(({-0.7,0.7})[(i-1)%2+1],h/2,i > 2 and 0.6 or -0.6)*G(R(-4,4),R(-9,9),R(-4,4)), DO(C3(150,138,116),0.95), LM) end
	P(m, V(2.6,2.2,2), B0*CF(4.6,0.8,-3.4)*G(20,40,70), C3(150,138,116), LM) P(m, V(1.7,1.8,1.8), B0*CF(1.6,0.7,-5.4)*G(30,20,40), C3(150,138,116), LM) end, {{V(6.6,8,6.6),CF(0,4,0)}}, {ten="Tuong"})
---------------------------------------------------------------- đồ nhỏ nhân bản
for v = 1, 3 do KHUON("vun"..v, function(m, B) for i = 1, 17 do local a, k = R(0,2*pi), math.sqrt(R(0,1))*5.4 local z = R(0.7,2.9)*(1.25-k*0.15)
	P(m, V(z*R(0.9,1.7),z*R(0.55,0.9),z*R(0.8,1.3)), B*CF(cos(a)*k*1.25,z*0.2,sin(a)*k)*G(R(-24,24),R(0,360),R(-24,24)), DO(S.tuong,R(0.78,1.02)), LM, i%4==0 and {lop="WedgePart"} or nil) end
	for i = 1, 3 do P(m, V(1.1,2.4,4), B*CF(R(-4,4),0.6,R(-3,3))*G(R(-20,20),R(0,360),R(60,110)), S.sang, LM) end end, {{V(6,1.8,5),CF(0,0.9,0)}}) end
for v = 1, 3 do KHUON("mo"..v, function(m, f) local h = 4.2+v*0.8 P(m, V(3.8,1.1,2.2), f*CF(0,0.3,0), S.chan, LM) P(m, V(2.7,h,0.8), f*CF(0,h/2,0), S.tuong, LM)
	for s = -1, 1, 2 do P(m, V(0.4,h,1.1), f*CF(s*1.25,h/2,0), S.nga, LM) end
	if v == 1 then TAMG(m, f*CF(0,h,0), 1.5, 1.9, 0.9, S.nga, LM) elseif v == 2 then P(m, V(0.6,3,0.6), f*CF(0,h+1.4,0), S.nga, LM) P(m, V(2.2,0.6,0.56), f*CF(0,h+1.7,0), S.nga, LM) else CUNG(m, f*CF(0,h-0.1,0), 1, 1.4, 0.4, 0.9, 3, S.nga, LM) P(m, V(2,1.2,0.5), f*CF(0,h+0.4,0), S.bong, LM) end
	P(m, V(1.5,1.7,0.12), f*CF(0,h*0.62,-0.42), S.bong, LM, NHE) P(m, V(3.4,0.5,6.4), f*CF(0,0.05,-4), S.chan, LM) end, {{V(3.4,5,1.6),CF(0,2.5,0)}}) end
KHUON("nen", function(m, B) P(m, V(3.6,0.3,2.6), B*CF(0,0.06,0)*G(0,12,0), S.bong, LM, NHE)
	for i, q in {{-1.1,0.2,1.5},{-0.5,-0.5,2.3},{0.15,0.3,2.9},{0.7,-0.4,1.7},{1.25,0.3,2.2},{-0.4,0.8,1.1},{0.8,0.9,0.9},{-1.4,-0.5,0.7}} do P(m, V(0.34,q[3],0.34), B*CF(q[1],0.2+q[3]/2,q[2])*G(0,i*31,0), C3(142,132,112), M.SmoothPlastic, NHE) P(m, V(0.56,0.24,0.56), B*CF(q[1],0.3,q[2])*G(0,i*47,0), C3(126,116,98), M.SmoothPlastic, NHE)
		P(m, V(0.11,0.34,0.11), B*CF(q[1],0.42+q[3],q[2])*G(0,45,0), C3(168,124,80), M.Neon, NHE) end end)
KHUON("xich", function(m, B) for i = 0, 11 do local C = B*CF(0,-i*1.25-0.8,0)*G(0,i%2*90,0) for s = -1, 1, 2 do P(m, V(0.24,1.5,0.24), C*CF(s*0.36,0,0), S.thep2, ME, NHE) P(m, V(0.9,0.24,0.24), C*CF(0,s*0.72,0), S.thep2, ME, NHE) end end end)
KHUON("co", function(m, B) P(m, V(4.5,0.32,0.32), B*CF(0,0.1,0), S.vang2, ME, NHE) -- phướn: năm nếp dọc, đuôi rách
	for i = 1, 5 do local l, x = ({15.4,13.6,16.6,12.2,15})[i], (i-3)*0.74 local X = B*CF(x,0,(i%2)*-0.16)*G(0,i%2==0 and 13 or -13,0) local c = i%2==0 and S.vai or S.vai2 P(m, V(0.8,l*0.55,0.12), X*CF(0,-l*0.275,0), c, FB, NHE) P(m, V(0.76,l*0.45+0.1,0.12), X*CF(0,-l*0.55,0)*G(3,0,0)*CF(0,-l*0.225,0), DO(c,0.86), FB, NHE)
		P(m, V(0.12,1.9,0.76), X*CF(0,-l*0.55,0)*G(3,0,0)*CF(0,-l*0.45-0.9,0)*G(0,i%2==0 and 90 or -90,0)*G(180,0,0), DO(c,0.8), FB, {lop="WedgePart",bong=false}) end end)
---------------------------------------------------------------- mặt sân: phiến mòn theo vòng, chìm gần sát đất
local MD = {C3(80,76,70), C3(70,66,61), C3(60,57,53)}
local function PHIEN(m, B, r1, r2, a1, a2, cao, mau) local a, r = (a1+a2)/2, (r1+r2)/2 local w = 2*r*math.tan(rad(a2-a1)/2)-0.28
	P0(m, V(w,0.5,r2-r1-0.28), B*G(0,-a,0)*CF(0,cao-0.25,-r)*G(R(-0.12,0.12),0,R(-0.1,0.1)), DO(mau, R(0.88,1.1)), M.Slate, NHE) end
local VG = {24,30,37,44,51,58,66,74} -- mép các vòng phiến
for v = 1, 2 do KHUON("san"..v, function(m, B) for i = 1, #VG-1 do local n = math.floor(rad(45)*VG[i]/8.2+0.5) for j = 0, n-1 do if NGAU:NextNumber() < (i%3 == 0 and 0.88 or 0.68) then PHIEN(m, B, VG[i], VG[i+1], (j+i%2*0.5)*45/n, (j+1+i%2*0.5)*45/n, 0.045+R(0,0.02), MD[i%3 == 0 and 3 or 1+(i%2)]) end end end
	-- hai vành đá chìm viền sân
	for _, q in {{21.6,23.8,3},{74.2,76.6,9},{78.6,80.6,9}} do for j = 0, q[3]-1 do if q[3] == 3 or NGAU:NextNumber() < 0.86 then PHIEN(m, B, q[1], q[2], j*45/q[3], (j+1)*45/q[3], 0.085, MD[1]) end end end end, nil, {net=true}) end
for v = 1, 2 do KHUON("rai"..v, function(m, B) for i = -2, 2 do for j = -2, 2 do local d = math.sqrt(i*i+j*j) if NGAU:NextNumber() < 0.9-d*0.2 then local w, l = R(4.2,6), R(3.6,5.2) P0(m, V(w,0.5,l), B*CF(i*6.1+R(-0.4,0.4)+(j%2)*1.6,-0.19+R(0,0.03),j*5.4)*G(R(-0.3,0.3),R(-4,4),R(-0.3,0.3)), DO(MD[1+(i+j)%2],R(0.85,1.1)), M.Slate, NHE) end end end end, nil, {net=true}) end
-- ấn vành gãy khảm đồng tối giữa sân
do local m = NHOM("An", g) local B, dm = CF(TAM), C3(88,78,62) local K = {bong=false,va=false}
	for i = 0, 23 do PHIEN(m, B, 17.4, 21.3, i*15, i*15+15, 0.06, MD[3]) end
	for i = 0, 23 do if i < 3 or (i > 4 and i ~= 14 and i ~= 15) then local a = 15*i+7.5 P0(m, V(2*15.6*math.tan(rad(7.5))+0.1,0.4,1.5), B*G(0,a,0)*CF(0,-0.105+(i%2)*0.005,-15.6), DO(dm,R(0.85,1.1)), ME, K) end end
	for r = 1, 3 do local n = r*6 for i = 0, n-1 do if (i*7+r)%9 > 0 then PHIEN(m, B, r*4.6-3.2, r*4.6+1.2, i*360/n, (i+1)*360/n, 0.05, MD[1+(i+r)%2]) end end end
	for _, s in {-1,1} do -- lưỡi dao chẻ đôi vành: mũi về phía cổng tây
		P0(m, V(24,0.4,1.1), B*CF(s*-1.5,-0.1,s*0.62), DO(dm,s == 1 and 1.05 or 0.85), ME, K) P0(m, V(9,0.4,0.8), B*G(0,s*38,0)*CF(-6.4,-0.108,0), DO(dm,0.95), ME, K) end
	for i = 1, 11 do local a, r = R(0,360), R(20,70) local p, h = CUC(a,r).Position, R(0,2*pi) for _ = 1, 5 do local l = R(2.5,5.5) local q = p+V(cos(h)*l,0,sin(h)*l) THANH(m, p+V(0,0.07,0), q+V(0,0.07,0), {R(0.1,0.3)*(1.1-_*0.15),0.05}, C3(26,25,25), M.Slate, K) p = q h += R(-0.8,0.8) end end
	for i, q in {} do local ds, C = {}, CUC(q[1],q[2],0.08+i*0.002) for k = 0, 4 do ds[k+1] = P0(m, V(0.05,q[3]*R(0.7,1.5),q[3]*R(0.7,1.5)), C*CF((k-2)*q[3]*0.42,0,R(-0.22,0.22)*q[3])*G(0,0,90), C3(30,31,33), M.Marble, {hinh="Cylinder",bong=false,va=false}) end
		local u = CSG(F_BAN, ds) u.Name, u.Transparency, u.Reflectance, u.CastShadow, u.CanCollide = "vung", 0.35, 0.22, false, false end
	for _, p in m:GetDescendants() do if p:IsA("BasePart") then p.CanCollide = false end end end
---------------------------------------------------------------- hậu điện vỡ sau lưng boss (phía đông), mặt nhìn về tây
local function HAUDIEN() local m = NHOM("HauDien", g) local A = CUC(0,150) local D = 4
	-- ba bậc thềm thấp, đi lên được
	for i = 0, 2 do local w, s = 50-i*4, 15-i*3.4 for k = 0, 4 do P(m, V(w/5-0.08,0.75*(i+1),s), A*CF((k-2)*w/5,0.375*(i+1),-2-s/2), DO(S.nga,(0.84+i*0.05)*R(0.96,1.03)), LM, {va=false}) end CHAN(A*CF(0,0.375*(i+1),-2-s/2), V(w,0.75*(i+1),s)) end
	DA1(m, V(46,3.4,8), A*CF(0,1.7,1.4), S.chan) P(m, V(45,0.7,7), A*CF(0,3.7,1.2), S.sang, LM)
	-- tầng dưới: cửa vòm lớn ở giữa, hai cửa hẹp hai bên
	local Y = A*CF(0,3.4,0)
	CUASO(m, Y, 21, 30, D, {w=6.4,be=2.6,chan=13,vuon=11,k=1.1,n=10,v=8,mach=true})
	for i = 0, 2 do LOPVOM(m, Y*CF(0,0.4,0), 7.4+i*1.15, 12.6, 12.3+i*1.4, -2.3-i*0.75, 8) end
	for s = -1, 1, 2 do CUASO(m, Y*CF(s*16.2,0,0), 11.4, 30, D, {w=2.9,be=5,chan=16,vuon=6.4,k=0.9,ho=1,n=7,v=6,mach=true}) end
	GO2(m, A*CF(0,33.8,-0.2), 44, D+0.6)
	-- dãy hốc mù dưới cửa hoa hồng
	P(m, V(44,5.4,3), A*CF(0,36.6,0.2), S.bong, LM) for i = -7, 7 do if math.abs(i) ~= 7 or i > 0 then P(m, V(0.7,3.6,0.7), A*CF(i*2.8,36.2,-1.6), S.sang, LM, NHE) end if i < 7 then CUNG(m, A*CF(i*2.8+1.4,37.4,-1.5), 1.05, 1.5, 0.35, 0.6, 3, S.nga, LM, NHE) end end
	GO2(m, A*CF(0,39.8,0), 44, D-0.4)
	-- tầng hoa hồng: vành còn, nan gãy gần hết, nhìn thấu trời
	local cy, r, y0 = 52.5, 10, 40 local function cung(u) return math.sqrt(math.max(0,(r+0.7)^2-u*u)) end
	TLO(m, A*CF(0,y0,0), 44, 25.5, 3.2, {w=r+0.4,tron=true,tren=function(u) return cy-y0+cung(u) end,duoi=function(u) return cy-y0-cung(u) end}, 16, S.tuong, LM)
	MACH(m, A*CF(0,y0,0), 44, 25, 3.2, function(y) local k = (r+2.8)^2-(y-cy+y0)^2 if k > 0 then return 0, math.sqrt(k) end end)
	local H = A*CF(0,cy,-0.5) VANH(m, H, r+0.6, 1.7, 3.6, 28, S.sang, LM) VANH(m, H*CF(0,0,-1.3), r+1.8, 0.7, 2, 28, S.nga, LM) VANH(m, H*CF(0,0,0.3), r-0.6, 0.7, 1.4, 28, S.nga, LM)
	for i = 0, 11 do local F = H*G(0,0,30*i+15) local con = ({6.4,6.4,2.2,0,3,6.4,6.4,4.4,1.6,0,2.6,5})[i+1] if con > 0 then P(m, V(con,0.6,1.1), F*CF(r-0.4-con/2,0,0.3), S.nga, LM) end
		if con > 4 then CUNG(m, F*G(0,0,15)*CF(r-3.4,0,0.3)*G(0,0,-90), 1.5, 2, 0.36, 0.9, 3, S.nga, LM) end end
	VANH(m, H*CF(0,0,0.3), 2.6, 0.7, 1.3, 12, S.sang, LM, 1, 5) VANH(m, H*CF(0,0,0.3), 2.6, 0.7, 1.3, 12, S.sang, LM, 11, 12)
	for s = -1, 1, 2 do HOC(m, A*CF(s*16.6,44.5,-1.4), 3, 11) end
	GO2(m, A*CF(0,65.6,0), 44, 3.6)
	-- đầu hồi: nửa bắc còn nguyên, nửa nam sập bậc
	for i = 1, 22 do local x = 22-(i-0.5)*2 local h = x > -3 and (22-math.abs(x))*0.5 or math.max(0.6, 9.5-math.floor((-x-3)/2.4)*2+(i%2)*1.6) if x < -3 then h = math.min(h,(22-math.abs(x))*0.5) end
		if h > 0.4 then P(m, V(2,h,2.8), A*CF(x,66+h/2,0), DO(S.tuong,0.95+(i%2)*0.05), LM) if x < -1 then P(m, V(1.7,1,2.3), A*CF(x,66.1+h,0)*G(R(-9,9),R(-14,14),R(-10,10)), S.nga, LM) end end end
	do local a, b = (A*CF(22,66.6,-0.3)).Position, (A*CF(0,77.6,-0.3)).Position THANH(m, a, b, {3.6,1}, S.sang, LM) for k = 1, 9 do local p = a:Lerp(b,k/10) P(m, V(1.1,1.7,1.1), CF(p)*A.Rotation*CF(0.6,1.2,-1)*G(0,0,28), S.nga, LM, NHE) end
		VANH(m, A*CF(4.6,70.2,-1.5), 1.8, 0.6, 0.9, 12, S.sang, LM) P(m, V(3.6,3.6,0.2), A*CF(4.6,70.2,-1.46), S.toi, M.Slate, NHE) NHON(m, A*CF(0.6,75.5,0), 1.9, 9, true) end
	-- hai trụ lớn kẹp giữa, một chóp còn một chóp gãy, phướn đỏ rượu treo trước
	for s = -1, 1, 2 do local X = A*CF(s*22.4,0,0) DA1(m, V(8.4,3.4,14), X*CF(0,1.7,-1.6), S.chan) P(m, V(7.4,0.8,12.6), X*CF(0,3.8,-1.4), S.sang, LM) DA1(m, V(5.6,s > 0 and 66 or 55,5.6), X*CF(0,s > 0 and 33 or 27.5,0), S.nga)
		TRU(m, X*CF(0,0,-2.7), 4.2, {{0,14,5.4},{14,31,4},{31,s > 0 and 48 or 42,2.6},{s > 0 and 48 or 42,s > 0 and 61 or 51,1.3}}) for _, y in {31.4} do TAMG(m, X*CF(0,y,-2.9-(y > 20 and 4 or 5.4)), 2.2, 4.8, 0.5, S.sang, LM) end
		CHAN(X*CF(0,30,-2), V(6,60,12))
		if s > 0 then P(m, V(7,1,7), X*CF(0,66.3,0), S.sang, LM) NHON(m, X*CF(0,66.7,0), 3.8, 17, true) for q = 0, 270, 90 do NHON(m, X*G(0,q,0)*CF(2.6,66.7,2.6), 1.3, 8, true) end
		else for i = 0, 7 do P(m, V(R(1.8,2.6),R(1.6,5),R(1.8,2.6)), X*CF((i%2-0.5)*2.7,55.6+i%3,(math.floor(i/2)-1.5)*1.6)*G(R(-8,8),R(-15,15),R(-8,8)), DO(S.nga,R(0.88,1)), LM) end end
		-- cánh xiên hai bên
		local Q = X*CF(s*2.2,0,-1)*G(0,s*-36,0)*CF(s*12.4,0,0) local caoT = s > 0
		DA1(m, V(25,3.4,7), Q*CF(0,1.7,0.3), S.chan) P(m, V(24.4,0.7,6), Q*CF(0,3.7,0.2), S.sang, LM) CHAN(Q*CF(0,16,0), V(24,32,4))
		CUASO(m, Q*CF(0,3.4,0), 24, 29, 3.6, {w=5.6,be=5,chan=14,vuon=9,k=1,ho=caoT and 1 or 2,n=8,v=7,mach=true}) LOPVOM(m, Q*CF(0,8,0), 6.5, 9.4, 10.2, -2.2, 7)
		GO2(m, Q*CF(0,32.7,0), 24, 4)
		if caoT then for i = -1, 1, 2 do CUASO(m, Q*CF(i*6,33,0.2), 12, 15, 3, {w=2.6,be=2.4,chan=7.4,vuon=4.6,k=0.75,ho=2,n=5,v=5,mach=true}) end GO2(m, Q*CF(0,48.4,0.2), 24, 3) for i, h in {2.6,0,1.4,3,1.2,4.4,6} do if h > 0 then P(m, V(3.3,h,2.4), Q*CF(13.4-i*3.4,48.6+h/2,0.2), DO(S.tuong,0.96), LM) end end
		else for i = 1, 12 do local h = math.max(0,15-math.floor(i*0.7)*2.3+(i%3)*1.2) if h > 0.3 then P(m, V(2,h,3), Q*CF(13-i*2,33+h/2,0.1), DO(S.tuong,0.95+(i%2)*0.05), LM) P(m, V(1.7,1,2.4), Q*CF(13-i*2,33.2+h,0.1)*G(R(-9,9),R(-14,14),R(-9,9)), S.nga, LM) end end end
		local E = Q*CF(s*12.6,0,0) DA1(m, V(7,3.4,10), E*CF(0,1.7,-0.6), S.chan) local h2 = caoT and 44 or 27 DA1(m, V(4.6,h2,5), E*CF(0,h2/2,0), S.nga) TRU(m, E*CF(0,0,-2.4), 3.4, caoT and {{0,12,4},{12,26,2.8},{26,39,1.5}} or {{0,12,4},{12,24,2.6}}) CHAN(E*CF(0,h2/2,-1), V(5,h2,9))
		if caoT then P(m, V(5.8,0.9,6), E*CF(0,44.2,0), S.sang, LM) NHON(m, E*CF(0,44.5,0), 3.2, 15, true) else for i = 0, 4 do P(m, V(2,R(1,3),2.2), E*CF((i%2-0.5)*2.2,27.8,(i%3-1)*1.5)*G(R(-9,9),R(-20,20),R(-9,9)), S.nga, LM) end end
		-- cánh chống bay phía sau
		local a, b = (X*CF(0,28,12)).Position, (X*CF(0,42,2)).Position DA1(m, V(4,27,4), X*CF(0,13.5,12), S.nga) DA1(m, V(5.6,4,5.6), X*CF(0,2,12), S.chan) NHON(m, X*CF(0,27,12), 2.8, 13, true) CHAN(X*CF(0,13.5,12), V(4,27,4))
		if caoT then local p = a for k = 1, 5 do local t = k/5 local q = a:Lerp(b,t)+V(0,sin(t*pi)*2.4,0) THANH(m, p, q+(q-p).Unit*0.3, {1.6,1.8}, S.nga, LM) p = q end else THANH(m, a, a:Lerp(b,0.42)+V(0,1.6,0), {1.6,1.8}, S.nga, LM) end end
	CHAN(A*CF(0,3.2,0), V(44,6.4,5)) for s = -1, 1, 2 do CHAN(A*CF(s*16.2,17,0), V(17,34,4)) end CHAN(A*CF(0,48,0), V(44,30,4))
	-- bàn thờ nứt đôi trên thềm
	for s = -1, 1, 2 do local X = A*CF(s*2.7,2.25,-6.4)*G(0,s*3,s*-5) P(m, V(4.6,2.6,3), X*CF(0,1.2,0), S.tuong, LM) P(m, V(5.2,0.6,3.8), X*CF(0,2.75,0), S.sang, LM) for i = -1, 1 do P(m, V(0.4,2,0.3), X*CF(i*1.7,1.3,-1.6), S.nga, LM, NHE) end end CHAN(A*CF(0,3.7,-6.4), V(11,3,3.6))
	for i = -2, 2 do if i ~= 0 then P(m, V(1.1,3.3-(i%2)*0.8,0.14), A*CF(i*1.05+(i > 0 and 0.9 or -0.9),5-(3.3-(i%2)*0.8)/2+0.15,-8.52)*G(0,i*8,0), i%2==0 and S.vai or S.vai2, FB, NHE) end end end
HAUDIEN()
---------------------------------------------------------------- chuông khổng lồ rơi, chìm nghiêng, nứt toác
local CH = CUC(311,141,3)*G(0,-14,0)*G(48,0,9)
do local m = NHOM("Chuong", g) local d1, d2, d3 = C3(98,91,77), C3(68,64,57), C3(116,102,76) local xr = C3(72,82,74)
	-- miệng loe chĩa chếch về sân, mép sau chìm dưới đất; khe nứt chạy từ mép trên lên vai
	local pr = {{13.4,0},{12.6,1.1},{10.7,3.8},{9.3,7.8},{8.5,12.6},{8.1,17},{7,20},{4.6,22},{1.4,22.9}}
	local a0, a1, n = -77, 261, 14 HA.VO(m, CH, pr, n, a0, a1, 0.8, 1, d1, ME)
	HA.VO(m, CH, {{12.2,0.5},{9.9,3.8},{8.2,8.5},{7.4,17},{4,21.2}}, 12, a0+2, a1-2, 0.2, 1, C3(30,29,28), M.Slate)
	for _, q in {{13.55,0,0.9,d3},{11.05,3.4,0.5,d2},{9.15,9,1,d3},{8.35,16.4,0.6,d3},{7.75,18.4,0.35,d2}} do HA.VO(m, CH, {{q[1]+0.12,q[2]},{q[1],q[2]+q[3]}}, n, a0, a1, 0.7, 1, q[4], ME) end
	for i = 1, 14 do local a, y = R(a0+6,a1-6), R(9.5,15) local l = R(1.5,5) local f = CH*G(0,-a-90,0) THANH(m, (f*CF(0,y,-9.05+(y-9)*0.09)).Position, (f*CF(0,y-l,-9.05+(y-l-9)*0.09-(y-l < 8 and (8-y+l)*0.3 or 0))).Position, {R(0.25,0.7),0.16}, xr, ME) end -- vệt gỉ xanh
	for i = 0, 6 do for s = -1, 1, 2 do local y = 1.4+i*2.9 local rr = ({12.5,10.8,9.6,9,8.6,8.2,7.3})[i+1] local a = rad(270+s*(9.5-i*0.9)) P(m, V(0.8,R(2,3),1.7), CH*CF(cos(a)*rr,y,sin(a)*rr)*G(0,s*90,0)*G(0,0,0), i%2==0 and d1 or d2, ME, {lop="WedgePart"}) end end -- mép nứt lởm chởm
	for i = 0, 3 do local X = CH*G(0,45*i,0) for s = -1, 1, 2 do THANH(m, (X*CF(s*2.6,22.2,0)).Position, (X*CF(s*2,25,0)).Position, {0.9,1}, d2, ME) THANH(m, (X*CF(s*2.1,24.7,0)).Position, (X*CF(0,25.9,0)).Position, {0.9,1}, d2, ME) end end P(m, V(1.8,1.6,1.8), CH*CF(0,25.4,0), d3, ME)
	for _, a in {215,325} do local f = CH*G(0,-a-90,0)*CF(0,12.8,-8.75)*G(-5,0,0) for i = 0, 9 do if i ~= 2 and i ~= 6 then P(m, V(1.35,0.45,0.35), f*G(0,0,36*i)*CF(0,1.9,0), d3, ME) end end P(m, V(0.45,5,0.4), f, d3, ME) end
	THANH(m, (CH*CF(0,20,0)).Position, (CH*CF(1,4,-3)).Position, 0.8, d2, ME) P(m, V(3,3.4,3), CH*CF(1.1,2.6,-3.3)*G(20,30,0), d2, ME) HA.NON(m, CH*CF(1.1,4.2,-3.3)*G(20,30,0), 3, 3, 1.2, 1.2, 1.6, d2, ME) -- quả lắc
	-- xà gỗ treo chuông gãy, vắt lên trụ
	THANH(m, (CUC(303.6,141,16)).Position, (CH*CF(1,25.8,1.4)).Position, {2.2,2.4}, S.go2, WD) THANH(m, (CUC(317,158,0.6)).Position, (CUC(322,136,1.4)).Position, {2,2.2}, S.go, WD)
	local p0, p1 = (CH*CF(0,26,0)).Position, (CUC(303.4,142,30)).Position local n = 22 local function X(t) return p0:Lerp(p1,t)-V(0,9*t*(1-t)*2,0) end for k = 0, n-1 do THANH(m, X(k/n-0.006), X((k+1)/n+0.006), k%2==0 and {0.95,0.34} or {0.34,0.95}, S.thep2, ME, NHE) end
	-- đất đá trồi quanh miệng chuông
	local C0 = CUC(311,141) for i = 0, 15 do local a = i*22.5 local gan = math.cos(rad(a)) local kc = 12.5-gan*1.5 P(m, V(R(4,6.5),1.1,R(3,4.6)), C0*G(0,a+R(-6,6),0)*CF(0,0.4,-kc-R(0,1.6))*G(R(14,30)*(gan > 0.6 and 0.35 or 1),0,R(-7,7)), DO(S.chan,R(0.8,1)), LM) end
	CHAN(CH*CF(0,11,0)*G(0,0,90), V(23,21,21), {hinh="Cylinder"}) CHAN(CUC(319.5,147,1.2), V(4,3,20)) end
DOI()
---------------------------------------------------------------- bày vành tường
local RV, KV = 146, 1.27 local function NH(ten, a) DAT(ten, CUC(a,RV), KV) end local function TR(ten, a) DAT(ten, CUC(a,RV-0.4), KV) end
local NB = 12.4 -- độ một nhịp (nhịp phóng 1,27 lần: lòng vòm rộng 17, cao 31)
-- mỗi đoạn: góc giữa nhịp đầu, dãy nhịp, dãy trụ (nhiều hơn một). c = cao, n = nguyên, 1/2 = gãy; T trụ, G trụ gãy, C chân trụ
for _, q in {{45,"1nn","CTTG"},{104,"cn1","GTTC"},{147.8,"2n","CTC"},{194.6,"n","CG"},{220,"2nc1","CTTTC"},{284,"2c","CTT"}} do -- nhịp 308,8 bỏ: chuông rơi nằm đúng chỗ đó
	for i = 1, #q[2] do local t = q[2]:sub(i,i) NH(({n="nhip",c="nhipcao",["1"]="gay1",["2"]="gay2"})[t], q[1]+(i-1)*NB) end
	for i = 1, #q[3] do local t = q[3]:sub(i,i) if t ~= "-" then TR(({T="tru",G="trugay",C="chantru"})[t], q[1]+(i-1.5)*NB) end end end
TR("tru", 324) DAT("tuongthap", CUC(80,146)) DAT("tuongthap", CUC(138,146.5)*G(0,180,0)) DAT("tuongthap", CUC(24,147)*G(0,180,0))
-- cổng chính phía tây: hai tháp, một còn chóp một gãy
for _, s in {-1,1} do local B = CUC(177.3+s*7.8,146) DAT("thapduoi", B, 1.15) if s > 0 then DAT("thaptren", B*CF(0,36.4,0), 1.15) else DAT("thapvo", B*CF(0,36.4,0)*G(0,90,0), 1.15) end
	DAT("co", B*CF(0,32,-9.4)) DAT("co", B*CF(0,32,9.4)*G(0,180,0)) end
do local m = NHOM("CongTay", g) local B = CUC(177.3,146) -- vòm cổng gãy: hai đầu còn chìa ra
	CUNG2(m, B*CF(0,17,0), 11, 15, 1.7, 4.4, 9, S.sang, function(i, s) return i < (s > 0 and 3 or 5) end) CUNG2(m, B*CF(0,17,0), 12.7, 16.8, 1.3, 3, 9, S.tuong, function(i, s) return i < (s > 0 and 4 or 5) end)
	for s = -1, 1, 2 do P(m, V(2.4,17,4), B*CF(s*12.2,8.5,0), S.nga, LM) P(m, V(3,1,5), B*CF(s*12.2,17,0), S.sang, LM) end end
-- tượng khóc: hàng dẫn ngoài cổng quay mặt vào lối đi, còn lại đứng trước chân trụ
for i, x in {158,171} do for _, s in {-1,1} do DAT(i == 2 and s > 0 and "khocgay" or "khoc", CUC(177.3,x)*CF(s*17,0,0)*G(0,s*90,0), 1.15) end end
for _, q in {{15.5,122},{24,128,1},{-15.5,122},{-24,128},{51.2,133},{63.6,133},{110.2,133},{122.6,133,1},{226.2,133},{251,133},{290.2,133}} do DAT(q[3] and "khocgay" or "khoc", CUC(q[1],q[2])*G(0,R(-7,7),0), 1.15) end
-- gạch vụn dưới đúng chỗ vỡ
for i, q in {{39,140},{47,137},{76,143},{99,142},{130,139},{134.5,143},{142,141},{146,137},{168,141},{199.5,142},{216,143},{218,138},{255,138},{260,142},{282,141},{287,137},{306,139},{314,143},{-36,141},{-19,140},{-13,143},{12.5,143},{17,138}} do DAT("vun"..(i%3+1), CUC(q[1],q[2])*G(0,i*71,0), 0.85+(i%4)*0.14) end
-- mộ: phía bắc và tây nam, ngoài vành
for i, q in {{252,157},{250.5,163},{255,156},{258.5,161},{262,155},{264,164},{279,156},{283,161},{287,155},{136,156},{139,160},{134,162},{141,153},{216,158},{221,162},{212.8,165},{80,155},{76,160},{99,156},{259,138},{131,137},{136,138},{140,136}} do DAT("mo"..(i%3+1), CUC(q[1],q[2],-0.3)*G(R(-6,6),180+R(-16,16),R(-7,7))) end
-- xích treo trong lòng vòm, phướn trên hậu điện và trụ
for _, a in {57.4,232.4,296.4} do DAT("xich", CUC(a,146,32.2), 1.2) end
do local A = CUC(0,150) for s = -1, 1, 2 do DAT("co", A*CF(s*22.4,29.4,-7.3)*G(0,0,0)) end for _, a in {63.6,110.2,238.6,302.6} do DAT("co", CUC(a,139.6,34), 1.2) end end
-- nến và đèn (7 đèn)
for i, q in {{0,140.5,2.2},{4.3,143,2.2,1},{-4.3,143,2.2,1},{170,132,0},{184.6,132,0},{311,120,0},{14.5,117,0,1},{-14.5,117,0,1},{63.6,127,0},{226.2,127,0},{290.2,127,0,1}} do DAT("nen", CUC(q[1],q[2],q[3])*G(0,i*50,0), 0.72) if not q[4] and i ~= 9 or i == 9 then local p = P0(F_BAN, V(0.2,0.2,0.2), CUC(q[1],q[2]-1.4,q[3]+3.6), S.toi, M.Slate, {trong=1,bong=false,va=false}) DEN(p, C3(236,184,132), 20, 0.5) end end
-- mặt sân
for i = 0, 7 do DAT("san"..(i%2+1), CF(TAM)*G(0,45*i,0)) end
for i, q in {{177.3,90},{177,106},{178,122},{176.6,138},{177.3,154},{205,92},{206,112},{205,134},{90,92},{90,112},{90,134},{270,92},{270,114},{270,136},{31,94},{31,116},{31,138},{-30,96},{-30,120},{-30,142},{0,90},{0,106},{0,120},{120,100},{150,108},{60,104},{235,104},{295,100},{345,104},{15,104},{47,122},{105,120},{160,118},{250,120},{194,112}} do DAT("rai"..(i%2+1), CUC(q[1],q[2],0.002*(i%7))*G(0,i%4 == 0 and 180 or 0,0)) end
XONG(g, 600)
for _, x in g:GetDescendants() do if x:IsA("BasePart") and x.Parent ~= F_CHAN then x.CanCollide = false end end
-- nới cả vành ra 1,09 lần quanh tâm sân: tượng thấp nhất từ bán kính 129 ra 140,6. Bãi phẳng của sân này rộng 178 (bảng NOI trong cao.luau)
g.WorldPivot = CF(TAM) g:ScaleTo(1.09)
---------------------------------------------------------------- tự đo
do local om = OverlapParams.new() om.FilterType, om.FilterDescendantsInstances = Enum.RaycastFilterType.Include, {F_CHAN} local s, tu = {}, nil -- lối ra: cung thông suốt từ bán kính 85 tới 170
	for a = 5, 365.25, 0.25 do local thong = a < 365 and #W:GetPartBoundsInBox(CUC(a,127.5,5), V(0.4,8,85), om) == 0 if thong and not tu then tu = a elseif not thong and tu then local w = rad(a-tu)*141 if w > 10 then table.insert(s, math.floor((tu+a)/2).."° rộng "..math.floor(w)) end tu = nil end end print("lối ra:", table.concat(s,"; ")) end
do local mau, tg, vet, tung = {}, 0, 0, {} for _, x in g:GetDescendants() do if x:IsA("PartOperation") then local ok, n = pcall(function() return (x :: any).TriangleCount end) if ok and n then tg += n local z = x.Parent == F_BAN and x.Name or x.Parent.Name tung[z] = (tung[z] or 0)+n end if x.Parent ~= F_BAN or x.Name == "vung" then mau[x] = true end elseif x:IsA("Part") and x.Transparency < 1 then tg += 12 vet += 1 end end
	local n = 0 for _ in mau do n += 1 end for _, k in KB do n += #k.ds end local s = {} for k, v in tung do table.insert(s, k.."="..v) end table.sort(s) print(table.concat(s," ")) print("tam giác", tg, "union khác nhau", n, "khối lẻ", vet)
	for _, R0 in {80,140} do local tong, ch, th = 0, 0, 0 local oc = OverlapParams.new() oc.FilterType, oc.FilterDescendantsInstances = Enum.RaycastFilterType.Include, {F_CHAN} local ot = OverlapParams.new() ot.FilterType, ot.FilterDescendantsInstances = Enum.RaycastFilterType.Include, {g}
		for x = -R0+2, R0-2, 4 do for z = -R0+2, R0-2, 4 do if x*x+z*z <= R0*R0 then tong += 1 local C = CF(TAM+V(x,30.31,z)) if #W:GetPartBoundsInBox(C, V(4,60,4), oc) > 0 then ch += 1 end if #W:GetPartBoundsInBox(C, V(4,60,4), ot) > 0 then th += 1 end end end end
		print("bán kính", R0, "ô", tong, "bị chặn", ch, "trống %", math.floor((1-ch/tong)*1000)/10, "| kể cả hộp bao khối nhìn thấy: trống %", math.floor((1-th/tong)*1000)/10) end end
