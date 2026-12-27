-- PHONG CÁCH C: VƯƠNG TRIỀU TÀN
local S = { nga = C3(158,141,111), sang = C3(172,154,122), tuong = C3(134,118,92), bong = C3(88,79,68), chan = C3(112,99,79), toi = C3(30,29,29),
	dong = C3(108,120,104), dong2 = C3(84,96,84), dong3 = C3(120,126,104), vang = C3(150,116,58), vang2 = C3(108,86,50), ho = C3(168,116,44), ho2 = C3(138,92,38), ho3 = C3(112,80,40),
	co = C3(112,104,64), vai = C3(74,88,84), vai2 = C3(56,69,67), go = C3(74,58,44), go2 = C3(54,43,35), thep = C3(92,92,90), thep2 = C3(56,56,58), da = C3(60,46,36) }
local LM, MB, SS, ME, CM, WD, WP, FB = M.Limestone, M.Marble, M.Sandstone, M.Metal, M.CorrodedMetal, M.Wood, M.WoodPlanks, M.Plaster
local function R(a, b) return NGAU:NextNumber(a, b) end
local function DO(c, k) return Color3.new(math.clamp(c.R*k,0,1), math.clamp(c.G*k,0,1), math.clamp(c.B*k,0,1)) end
local cos, sin, pi = math.cos, math.sin, math.pi
local LOG = {}
local function print(...) local t = {...} for i = 1, #t do t[i] = tostring(t[i]) end table.insert(LOG, table.concat(t," ")) end
---------------------------------------------------------------- công cụ
local function TRI(cha, a, b, c, day, mau, vl, o)
	local ab, ac, bc = b-a, c-a, c-b
	local x, y, z = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
	if x > y and x > z then c, a = a, c elseif y > z and y > x then a, b = b, a end
	ab, ac, bc = b-a, c-a, c-b
	local r = ac:Cross(ab) if r.Magnitude < 1e-4 then return end r = r.Unit
	local u, k = bc:Cross(r).Unit, bc.Unit
	local h = math.abs(ab:Dot(u)) if h < 0.03 then return end
	local q = {lop="WedgePart"} for i, v in o or {} do q[i] = v end
	local d1, d2 = math.abs(ab:Dot(k)), math.abs(ac:Dot(k))
	if d1 > 0.03 then P(cha, V(day, h, d1), CFrame.fromMatrix((a+b)/2, r, u, k), mau, vl, q) end
	if d2 > 0.03 then P(cha, V(day, h, d2), CFrame.fromMatrix((a+c)/2, -r, u, -k), mau, vl, q) end
end
local function LOFT(cha, vs, day, mau, vl, o) day *= 0.4 -- vs: các vòng điểm kín; tấm mỏng để cạnh gập không hở
	for i = 1, #vs-1 do local a, b, n = vs[i], vs[i+1], #vs[i]
		for j = 1, n do local k = j % n + 1
			if (b[j]-b[k]).Magnitude < 0.05 then TRI(cha, a[j], a[k], b[j], day, mau, vl, o)
			else TRI(cha, a[j], a[k], b[j], day, mau, vl, o) TRI(cha, a[k], b[k], b[j], day, mau, vl, o) end end end
end
local function VONG(B, y, rx, rz, n, cx, cz, gap, pha) local t = {} for i = 1, n do local a = 2*pi*(i-0.5)/n + (pha or 0) local k = 1 + (gap or 0)*(i%2==0 and 1 or -1)
	t[i] = (B*CF((cx or 0)+cos(a)*rx*k, y, (cz or 0)+sin(a)*rz*k)).Position end return t end
local function TRON(cha, a, b, d, mau, vl, o) o = o or {} o.hinh = "Cylinder" return P(cha, V((b-a).Magnitude, d, d), CFrame.lookAt((a+b)/2, b, math.abs((b-a).Unit.Y)>0.99 and V(1,0,0) or V(0,1,0))*G(0,90,0), mau, vl, o) end
local function COT(cha, cf, d, h, mau, vl, o) o = o or {} o.hinh = "Cylinder" return P(cha, V(h, d, d), cf*CF(0,h/2,0)*G(0,0,90), mau, vl, o) end
local function TAMG(cha, cf, w, h, d, mau, vl) -- tam giác đứng, đáy ở gốc
	P(cha, V(d,h,w), cf*CF(-w/2,h/2,0)*G(0,90,0), mau, vl, {lop="WedgePart"}) P(cha, V(d,h,w), cf*CF(w/2,h/2,0)*G(0,-90,0), mau, vl, {lop="WedgePart"}) end
local function CHOP(cha, cf, r, h, n, day, mau, vl, pha) -- chóp n cạnh
	local t, d = {}, (cf*CF(0,h,0)).Position
	for i = 1, n do local a = 2*pi*(i-0.5)/n + (pha or 0) t[i] = (cf*CF(cos(a)*r,0,sin(a)*r)).Position end
	for i = 1, n do TRI(cha, t[i], t[i%n+1], d, day, mau, vl) end return t, d end
local function ARC(w, h) local r = (w*w+h*h)/(2*w) local cx = w-r return function(x) return math.sqrt(math.max(0, r*r-(math.abs(x)-cx)^2)) end, r, cx end
local function CUNG(cha, cf, w, h, t, d, n, mau, vl, o) -- vòm nhọn từ đá nêm
	local _, r, cx = ARC(w, h) local th = math.acos(-cx/r)
	for i = 0, n-1 do local a = (i+0.5)/n*th local c = 2*(r+t)*math.tan(th/n/2)
		for s = -1, 1, 2 do P(cha, V(t, c, d+(i%2)*0.07), cf*CF(s*(cx+(r+t/2)*cos(a)), (r+t/2)*sin(a), 0)*G(0,0,s*math.deg(a)), mau, vl, o) end end
end
local function VANH(cha, cf, r, t, d, n, mau, vl, tu, den) for i = tu or 1, den or n do local a = 360*(i-0.5)/n
	P(cha, V(t, 2*(r+t/2)*math.tan(pi/n), d+(i%2)*0.05), cf*G(0,0,a)*CF(r,0,0), mau, vl) end end
local function TLO(cha, cf, W, H, D, l, n, mau, vl) -- tường có lỗ; l = {w, x, duoi(x), tren(x)}
	local x = l.x or 0
	local a, b = W/2 + (x-l.w), W/2 - (x+l.w)
	if a > 0.05 then P(cha, V(a,H,D), cf*CF(-W/2+a/2,H/2,0), mau, vl) end
	if b > 0.05 then P(cha, V(b,H,D), cf*CF(W/2-b/2,H/2,0), mau, vl) end
	local s = 2*l.w/n
	for i = 1, n do local u = -l.w+(i-0.5)*s local t, d = l.tren(u), l.duoi and l.duoi(u) or 0
		if H-t > 0.05 then P(cha, V(s,H-t,D), cf*CF(x+u,(H+t)/2,0), mau, vl) end
		if d > 0.05 and l.duoi and l.tron then P(cha, V(s,d,D), cf*CF(x+u,d/2,0), mau, vl) end end
	if l.duoi and not l.tron and l.duoi(0) > 0.05 then P(cha, V(2*l.w,l.duoi(0),D), cf*CF(x,l.duoi(0)/2,0), mau, vl) end
end
local function MACH(cha, cf, W, H, D, lo) local b, m, o = 2.3, DO(S.tuong,0.7), {bong=false,va=false} -- mạch xây mảnh; lo(y) = tâm, nửa rộng của lỗ
	for i = 1, math.ceil(H/b) do local y1, y = math.min(i*b,H), math.min((i-0.5)*b,H) local function doan(a, c, yy, dung) if c-a < 0.7 then return end
			if dung then local n = math.max(1,math.floor((c-a)/4.2)) for k = 1, n do local x = a+(c-a)*(k-(i%2==0 and 0.28 or 0.68))/n P(cha, V(0.08,y1-(i-1)*b,0.08), cf*CF(x,((i-1)*b+y1)/2,-D/2), m, LM, o) end
			else P(cha, V(c-a,0.09,0.08), cf*CF((a+c)/2,yy,-D/2), m, LM, o) end end
		for _, d in {false,true} do local yy = d and y or y1 if d or y1 < H-0.4 then local x, w = lo(yy) if d then local x2, w2 = lo(y1-0.1) local x3, w3 = lo((i-1)*b+0.1) x = x or x2 or x3 w = math.max(w or 0,w2 or 0,w3 or 0) end
			if x and w > 0 then doan(-W/2, x-w, yy, d) doan(x+w, W/2, yy, d) else doan(-W/2, W/2, yy, d) end end end end end
-- tường có cửa sổ vòm nhọn: q = {w, x, be = bệ, chan = chân vòm, vuon = vươn, k = khung, ho = kiểu hoa, den = tấm tối, n}
local function CUASO(cha, cf, W, H, D, q)
	local f = ARC(q.w+q.k*0.5, q.vuon+q.k*0.5)
	TLO(cha, cf, W, H, D, {w=q.w, x=q.x, duoi=q.be > 0 and function() return q.be end or nil, tren=function(u) return q.chan+f(u) end}, q.n or 6, q.mau or S.tuong, q.vl or LM)
	local g = cf*CF(q.x or 0,0,0)
	CUNG(cha, g*CF(0,q.chan,-0.12), q.w, q.vuon, q.k, D+0.35, q.v or 5, S.sang, LM)
	for s = -1, 1, 2 do P(cha, V(q.k*0.7,q.chan-q.be,D+0.3), g*CF(s*(q.w+q.k*0.3),(q.chan+q.be)/2,-0.12), S.sang, LM)
		P(cha, V(q.k*1.25,0.45,D+0.7), g*CF(s*(q.w+q.k*0.35),q.chan,-0.14), S.nga, LM) end
	if q.be > 0 then P(cha, V(q.w*2+q.k*3,0.5,D+1), g*CF(0,q.be-0.2,-0.2)*G(-3,0,0), S.sang, LM) end
	if q.mach then local x0, w0 = q.x or 0, q.w+q.k*1.05 MACH(cha, cf, W, H, D, function(y) if y < q.be-0.5 or y > q.chan+q.vuon+q.k*1.3 then return nil end if y < q.be+0.1 then return x0, q.w+q.k*1.6 end local t = math.max(0,(y-q.chan-0.5)/(q.vuon+q.k*1.3)) return x0, w0*math.sqrt(math.max(0,1-t^1.7))+0.05 end) end
	if q.den then P(cha, V(q.w*2+0.4,q.chan+q.vuon-q.be,0.2), g*CF(0,(q.chan+q.vuon+q.be)/2,D/2-0.12), q.mden or S.toi, M.Slate) end
	if q.ho then local t, m, z = math.clamp(q.w*0.12,0.18,0.5), q.w/2, q.zho or 0
		if q.ho ~= 3 then P(cha, V(t,q.chan-q.be+m*1.5,t*1.6), g*CF(0,(q.chan+q.be+m*1.5)/2,z), S.nga, LM) end
		for s = -1, 1, 2 do if not (q.ho == 3 and s == 1) then CUNG(cha, g*CF(s*m,q.chan-m*0.3,z), m-t/2, m*1.7, t, t*1.4, 3, S.nga, LM) end end
		if q.ho == 1 then VANH(cha, g*CF(0,q.chan+q.vuon*0.62,z), m*0.52, t, t*1.4, 8, S.nga, LM) end end
end
local function THAP4(cha, cf, w, h, mau, vl) CHOP(cha, cf, w*0.7071, h, 4, math.min(0.3,w*0.16), mau, vl, 0) end
-- tháp nhọn con: thân, bốn đầu hồi nhỏ, chóp, núm vàng
local function NHON(cha, cf, w, h, ho, vang)
	P(cha, V(w,h*0.42,w), cf*CF(0,h*0.21,0), S.nga, LM) P(cha, V(w*1.3,w*0.22,w*1.3), cf*CF(0,h*0.42,0), S.sang, LM)
	if ho then for i = 0, 1 do TAMG(cha, cf*CF(0,h*0.42+w*0.11,0)*G(0,90*i,0), w*0.55, w*0.95, w*1.18, S.nga, LM) end end
	THAP4(cha, cf*CF(0,h*0.42+w*0.1,0), w*0.9, h*0.55, S.nga, LM)
	if vang then P(cha, V(w*0.3,w*0.3,w*0.3), cf*CF(0,h*0.985,0)*G(45,0,45), S.vang, ME) end
end
local function DATANG(cha, x, z, w, n, r0) for i = 1, n do local a, d, s = R(0,2*pi), R(0,w), R(r0*0.4,r0)
	P(cha, V(s*R(0.8,1.6),s*R(0.5,0.9),s*R(0.7,1.2)), CF(x+cos(a)*d,s*0.18,z+sin(a)*d)*G(R(-22,22),R(0,360),R(-22,22)), DO(S.tuong,R(0.86,1)), LM, i%4==0 and {lop="WedgePart"} or nil) end end
-- tượng nhỏ trong hốc
local function TUONGNHO(cha, cf, h)
	local k = h/10
	LOFT(cha, {VONG(cf,0,1.7*k,1.3*k,6,0,0,0.1), VONG(cf,5.5*k,1.25*k,0.95*k,6,0,0,0.06), VONG(cf,8*k,1.55*k,0.9*k,6), VONG(cf,8.8*k,0.5*k,0.5*k,6)}, 0.12, S.nga, LM)
	P(cha, V(1*k,1.5*k,1.05*k), cf*CF(0,9.4*k,-0.15*k)*G(-10,0,0), S.nga, LM) TAMG(cha, cf*CF(0,10.1*k,0), 0.6*k, 0.9*k, 1*k, S.nga, LM)
	THANH(cha, (cf*CF(0.2*k,6.6*k,-1.3*k)).Position, (cf*CF(0.1*k,0.4*k,-1.75*k)).Position, 0.35*k, S.bong, LM)
end
local function HOC(cha, cf, w, h) -- hốc tượng áp lên tường, lưng tại z=0
	P(cha, V(w,h,0.25), cf*CF(0,h/2,-0.13), S.bong, LM) CUNG(cha, cf*CF(0,h*0.78,-0.75), w/2, w*0.8, 0.35, 1.5, 3, S.sang, LM)
	for s = -1, 1, 2 do COT(cha, cf*CF(s*(w/2+0.12),0.2,-1.2), 0.36, h*0.78, S.sang, LM) end
	P(cha, V(w+1,0.6,2), cf*CF(0,-0.2,-1), S.sang, LM) TAMG(cha, cf*CF(0,-1.7,-0.7)*CF(0,1.2,0)*G(0,0,180), w*0.4, 1.4, 1.1, S.nga, LM)
	TUONGNHO(cha, cf*CF(0,0.12,-0.85), h*0.84) TAMG(cha, cf*CF(0,h*0.78+w*0.75,-0.75), w*0.55, w*0.95, 0.9, S.nga, LM)
end
-- gộp các khối nhỏ cùng vật liệu, cùng vùng thành một (giữ màu từng khối) để máy yếu chạy được
local CHO, GOPOK, GOPHONG = 0, 0, 0
local function GOP(m, o, toi)
	local r = {} for _, p in m:GetChildren() do if p:IsA("BasePart") and p.Material ~= M.Neon and p.Material ~= M.Glass and #p:GetChildren() == 0 then
		local q = p.Position local k = p.Material.Name..p.Transparency..tostring(p.CastShadow)..tostring(p.CanCollide)..math.floor(q.X/o).."_"..math.floor(q.Y/o).."_"..math.floor(q.Z/o)
		r[k] = r[k] or {} table.insert(r[k], p) end end
	for _, l in r do for i = 1, #l, toi do local n = {} for j = i, math.min(#l, i+toi-1) do table.insert(n, l[j]) end
		if #n > 2 then CHO += 1 task.spawn(function() local a = table.remove(n, 1) local ok, u = pcall(function() return a:UnionAsync(n, Enum.CollisionFidelity.Hull, Enum.RenderFidelity.Automatic) end)
			if ok and u then u.UsePartColor = false u.Anchored = true u.CastShadow = a.CastShadow u.CanCollide = a.CanCollide u.Material = a.Material u.Transparency = a.Transparency u.Parent = m a:Destroy() for _, p in n do p:Destroy() end GOPOK += 1 else GOPHONG += 1 if GOPHONG < 4 then print("gộp hỏng", u) end end CHO -= 1 end) end end end
end
---------------------------------------------------------------- địa hình
local function LAMDAT()
	local hop = {{-42,42,-36,130},{-12,12,-170,-30},{-66,-30,-32,12},{42,60,-38,38},{58,98,-86,-56},{24,44,-52,-32}}
	local BU = -2.05 -- mặt đất thật nằm ở h - BU - 2
	local x0, z0, nx, nz, ny, y0 = -240, -180, 120, 130, 26, -16
	local mt, oc = {}, {}
	for i = 1, nx do mt[i], oc[i] = {}, {} for j = 1, ny do mt[i][j], oc[i][j] = {}, {} end
		for k = 1, nz do local x, z = x0+(i-0.5)*4, z0+(k-0.5)*4 local d = 1e9
			for _, b in hop do local dx, dz = math.max(b[1]-x,0,x-b[2]), math.max(b[3]-z,0,z-b[4]) d = math.min(d, math.sqrt(dx*dx+dz*dz)) end
			local t = math.clamp(d/34,0,1) t = t*t*(3-2*t)
			local n1, n2 = math.noise(x/46,z/46,3), math.noise(x/15,z/15,9)
			local h = t*(3.4+n1*7+n2*1.8) + math.clamp((math.abs(x)-110)/90,0,1)^1.5*34*(0.8+n1) + math.clamp((z-150)/120,0,1)*18*(0.7+n1*1.4)
			h = math.max(h, -1.5)+BU
			local vl = M.Grass
			if (math.abs(x) < 11 and z < -30 and z > -116) or (math.abs(x) < 36 and z > -36 and z < 38) or (math.abs(x) < 46 and z >= 38 and z < 117) or (math.abs(x+48) < 14 and math.abs(z+10) < 16) or (math.abs(x-78) < 16 and math.abs(z+70.5) < 10.5) then vl = M.Limestone end
			
			if h > 16 and n2 > 0.2 then vl = M.Limestone end
			for j = 1, ny do local o = math.clamp((h-(y0+(j-1)*4))/4,0,1) oc[i][j][k] = o mt[i][j][k] = o > 0 and vl or M.Air end end end
	T:WriteVoxels(Region3.new(V(x0,y0,z0), V(x0+nx*4,y0+ny*4,z0+nz*4)), 4, mt, oc)
	for _, b in {{0,-10,-700,3000,1000},{0,-10,1300,3000,1920},{-870,-10,80,1260,520},{870,-10,80,1260,520}} do T:FillBlock(CF(b[1],-10,b[3]), V(b[4],16,b[5]), M.Grass) end
	for _, c in {{M.Grass,C3(113,115,72)},{M.LeafyGrass,C3(140,122,66)},{M.Ground,C3(128,112,86)},{M.Limestone,C3(98,90,78)},{M.Rock,C3(112,105,94)},{M.Mud,C3(72,62,48)}} do T:SetMaterialColor(c[1],c[2]) end
	-- vách đá xa
	for _, N in {{-780,352,290,26},{-430,-140,26,123}} do local mx, mz, my = N[3], N[4], 34 local m2, o2 = {}, {}
	for i = 1, mx do m2[i], o2[i] = {}, {} for j = 1, my do m2[i][j], o2[i][j] = {}, {} end
		for k = 1, mz do local x, z = N[1]+(i-0.5)*4, N[2]+(k-0.5)*4 local g = mz < mx and 1-math.abs(k-mz*0.55)/(mz*0.55) or 1-math.abs(i-mx*0.5)/(mx*0.5) g = math.max(g,0) local n = math.abs(math.noise(x/70,z/60,5)) local n3 = math.abs(math.noise(x/19,z/24,8))
			local h = -8+g^0.7*(34+n*110+n3*34)*(0.55+0.45*math.min(1,math.abs(x)/160))
			for j = 1, my do local o = math.clamp((h-(-16+(j-1)*4))/4,0,1) o2[i][j][k] = o m2[i][j][k] = o > 0 and M.Limestone or M.Air end end end
	T:WriteVoxels(Region3.new(V(N[1],-16,N[2]), V(N[1]+mx*4,120,N[2]+mz*4)), 4, m2, o2) end
	pcall(function() (T::any).Decoration = true end) pcall(function() (T::any).GrassLength = 0.22 end)
end
---------------------------------------------------------------- lát nền
local function LATNEN()
	local g = NHOM("Nen") local mo, vien = C3(166,149,118), C3(104,98,86)
	local function o(x, z, w, d, m, lech) P(g, V(w-0.16,1,d-0.16), CF(x,-0.34+R(-0.07,0.07)*(lech or 1),z)*G(R(-0.8,0.8),R(-0.8,0.8)*(lech or 1),R(-0.8,0.8)), DO(m,R(0.86,1.05)), MB) end
	-- đường vào: lòng đường phiến lớn, hai băng đá sẫm, mép phiến nhỏ
	local z = -112 while z < -33.5 do local d = math.min(R(3,4.4), -33-z) if -33-z-d < 1.5 then d = -33-z end local c = R(-1.6,1.6) for _, q in {{-4.1,c},{c,4.1}} do if R(0,1) > 0.04 then local a, b = q[1], q[2]
			if R(0,1) < 0.3 then local t = a+(b-a)*R(0.35,0.65) o((a+t)/2, z+d/2, t-a, d, mo) o((t+b)/2, z+d/2, b-t, d, mo) else o((a+b)/2, z+d/2, b-a, d, mo) end end end z += d end
	for s = -1, 1, 2 do z = -112 while z < -33.5 do local d = math.min(R(2.2,4), -33-z) o(s*4.55, z+d/2, 0.84, d, vien, 0.4) z += math.max(d,0.5) end
		z = -112 while z < -33.5 do local d = math.min(R(1.9,3), -33-z) if R(0,1) > 0.17 then o(s*6.55, z+d/2, 3.1, d, mo, 1.4) end z += math.max(d,0.5) end
		z = -112 while z < -34 do if R(0,1) > 0.3 then P(g, V(1.3,1.5,5.2), CF(s*9.1,0.05+R(-0.2,0.1),z+3)*G(R(-3,3),R(-4,4),R(-4,4)), S.chan, LM) end z += 5.8 end end
	-- sân đấu: phiến so le, cứ ba hàng một băng đá sẫm mảnh, vòng đồng ở giữa
	z = -32.6 local j = 0 while z < 35 do local bang = j%4 == 3 local d = bang and 0.9 or 4.35 if z+d > 35.4 then break end local x = -33.5
		while x < 33.4 do local l = math.min(bang and R(4,6) or R(3.6,7.2),33.5-x) if 33.5-x-l < 2.4 then l = 33.5-x end local e = math.max(math.abs(x+l/2), math.abs(z+d/2-2)) local ria = e > 29.5
			if R(0,1) > (ria and 0.2 or e > 24 and 0.05 or 0) then local m, cf = DO((bang or ria) and vien or mo, R(0.86,1.05)), CF(x+l/2,-0.35+R(-0.05,0.05),z+d/2)*G(R(-0.4,0.4),R(-0.4,0.4),R(-0.4,0.4))
				if not bang and R(0,1) < 0.3 then local w0, sau = d-0.14, d-0.14 local a, b = R(-0.2,0.2)*l, R(-0.2,0.2)*l
					for s = -1, 1, 2 do local t, u = s*l/2-s*0.08, s == -1 and math.min(a,b)-0.06 or math.max(a,b)+0.06 P(g, V(math.abs(t-u),1,sau), cf*CF((t+u)/2,0,0)*G(0,0,s*0.7), m, MB) end
					local w = math.abs(a-b) if w > 0.4 then local k = a < b and 1 or -1 P(g, V(1,sau,w), cf*CF((a+b)/2,0.02,0)*G(0,0,90)*CFrame.fromMatrix(V(0,0,0),V(1,0,0),V(0,0,k),V(0,-k,0)), DO(m,0.95), MB, {lop="WedgePart"}) end
				else P(g, V(l-0.15,1,d-0.14), cf, m, MB) end end x += l end z += d j += 1 end
	local c = CF(0,0.12,2)
	for _, q in {{17,0.5,56},{16,0.22,56},{7,0.4,28}} do for i = 1, q[3] do if R(0,1) > 0.13 then local a = 360*i/q[3] P(g, V(q[2],0.12,2*q[1]*math.tan(pi/q[3])-0.08), c*G(0,a,0)*CF(q[1],0.08,0), i%5==0 and S.vang2 or DO(S.dong2,0.8), M.Concrete, {bong=false}) end end end
	for i = 0, 15 do local a = i*22.5 local l = i%2==0 and 8.2 or 5 P(g, V(l,0.12,0.36), c*G(0,a,0)*CF(7.4+l/2,0.07,0), DO(S.dong2,0.8), M.Concrete, {bong=false}) end
end
---------------------------------------------------------------- tháp
local function TRU(cha, cf, w, ds) -- trụ ốp giật cấp: ds = {{y0,y1,nhô}}
	for i, d in ds do P(cha, V(w,d[2]-d[1],d[3]), cf*CF(0,(d[1]+d[2])/2,-d[3]/2), S.nga, LM)
		for k = 1, math.floor((d[2]-d[1]-1.2)/2.3) do P(cha, V(w+0.07,0.1,d[3]+0.035), cf*CF(0,d[1]+k*2.3,-(d[3]+0.035)/2), DO(S.nga,0.72), LM, {bong=false,va=false}) end
		local s = d[3]-(ds[i+1] and ds[i+1][3] or 0)
		P(cha, V(w,s*1.5,s), cf*CF(0,d[2]+s*0.75,-d[3]+s/2), S.sang, LM, {lop="WedgePart"})
		P(cha, V(w+0.35,0.35,d[3]+0.2), cf*CF(0,d[2]-0.1,-d[3]/2-0.05), S.sang, LM) end end
local function GO(cha, cx, y, cz, w, to) -- gờ chỉ hai lớp
	P(cha, V(w+1.3*to,0.5*to,w+1.3*to), CF(cx,y,cz), S.sang, LM) P(cha, V(w+0.7*to,0.5*to,w+0.7*to), CF(cx,y-0.5*to,cz), S.bong, LM) end
local function MATTHAP(g, cx, cz, w, y0, y1, D, q, mats)
	for f = 0, 3 do local W = f%2==0 and w or w-2*D local cf = CF(cx,y0,cz)*G(0,90*f,0)*CF(0,0,-(w/2-D/2))
		if mats and not mats[f] then P(g, V(W,y1-y0,D), cf*CF(0,(y1-y0)/2,0), S.tuong, LM)
		elseif q.doi then for s = -1, 1, 2 do local o = table.clone(q) o.x = 0 o.mach = f ~= 2 CUASO(g, cf*CF(s*W/4,0,0), W/2, y1-y0, D, o) end
		else local o = table.clone(q) o.mach = f ~= 2 CUASO(g, cf, W, y1-y0, D, o) end end end
local function THAPCAO()
	local g, cx, cz, w = NHOM("ThapCao"), 26, 68, 20
	P(g, V(w+5,3,w+5), CF(cx,1.5,cz), S.chan, LM) P(g, V(w+4,1,w+4), CF(cx,3.4,cz), S.nga, LM) P(g, V(w+2.6,6,w+2.6), CF(cx,6,cz), S.tuong, LM) GO(g, cx, 9.4, cz, w+2, 1)
	MATTHAP(g, cx, cz, w, 9, 35, 1.6, {w=2.5,be=5,chan=16,vuon=4.6,k=0.7,ho=1,den=true,doi=true}, {[0]=true,[1]=false,[3]=true})
	GO(g, cx, 35.4, cz, w, 1.2)
	P(g, V(w-3.4,28,w-3.4), CF(cx,49,cz), S.toi, M.Slate)
	MATTHAP(g, cx, cz, w-1, 35.6, 61, 1.5, {w=1.9,be=4,chan=16.5,vuon=4,k=0.65,ho=2,den=true,doi=true}, {[0]=true,[1]=true,[3]=true})
	GO(g, cx, 61.4, cz, w-1, 1.2)
	MATTHAP(g, cx, cz, w-2.4, 61.6, 84, 1.5, {w=2.1,be=2.4,chan=13.5,vuon=4.4,k=0.65,ho=1,doi=true}, nil)
	P(g, V(w-3,0.6,w-3), CF(cx,63.2,cz), S.bong, LM)
	GO(g, cx, 84.5, cz, w-2.2, 1.6)
	for f = 0, 3 do local F = CF(cx,0,cz)*G(0,90*f,0)
		for s = -1, 1, 2 do TRU(g, F*CF(s*(w/2-1.4),0,-w/2), 2.6, {{0,14,5},{14,34,3.8},{34,58,2.6},{58,74,1.4}})
			TAMG(g, F*CF(s*(w/2-1.4),30.6,-w/2-3.95), 1.5, 3.6, 0.4, S.sang, LM) TAMG(g, F*CF(s*(w/2-1.4),54.6,-w/2-2.75), 1.5, 3.6, 0.4, S.sang, LM) end
		for i = -4, 4 do P(g, V(0.9,1.3,1), F*CF(i*2,82.8,-w/2+0.7), S.nga, LM) end
		for i = -2, 2 do P(g, V(2.2,2.6,0.8), F*CF(i*3.5,86.4,-w/2+0.7), S.nga, LM) TAMG(g, F*CF(i*3.5,87.7,-w/2+0.7), 1.3, 1.9, 0.9, S.sang, LM) end
		NHON(g, F*CF(w/2-0.9,82,-w/2+0.9), 2.4, 17, true, true) end
	HOC(g, CF(cx,37.5,cz-w/2+0.4), 3, 9)
	-- chóp đồng xanh tám cạnh
	local B = CF(cx,85.4,cz) P(g, V(w-4,1.2,w-4), CF(cx,85.4,cz), S.dong2, ME)
	local t, d = CHOP(g, B, 7.9, 33, 8, 0.35, S.dong, M.Concrete)
	for i = 1, 8 do THANH(g, t[i], t[i]:Lerp(d,0.985), 0.42, S.dong2, ME) for k = 1, 6 do local p = t[i]:Lerp(d,k*0.14) local h = Vector3.new(p.X-cx,0,p.Z-cz).Unit
		P(g, V(0.4,0.75,0.75)*(1.15-k*0.1), CFrame.lookAt(p+h*0.35,p+h*3+V(0,3,0)), S.vang2, ME) end
		for _, u in {0.02,0.24,0.5} do THANH(g, t[i]:Lerp(d,u)+V(0,0.1,0), t[i%8+1]:Lerp(d,u)+V(0,0.1,0), {0.5,0.6}, S.dong3, ME) end end
	P(g, V(0.45,5,0.45), CF(cx,120,cz), S.vang, ME) P(g, V(1.5,1.5,1.5), CF(cx,118.6,cz)*G(45,0,45), S.vang2, ME) P(g, V(2.6,0.3,0.3), CF(cx,120.8,cz), S.vang, ME)
	-- chuông lớn
	LOFT(g, {VONG(CF(cx,70,cz),0,3,3,10), VONG(CF(cx,70,cz),1,2.5,2.5,10), VONG(CF(cx,70,cz),4,1.8,1.8,10), VONG(CF(cx,70,cz),5,0.7,0.7,10)}, 0.2, S.vang2, ME) P(g, V(w-5,0.9,0.9), CF(cx,75.5,cz), S.go2, WD)
end
local function THAPVO()
	local g, cx, cz, w = NHOM("ThapVo"), -25, 67, 18
	P(g, V(w+5,3,w+5), CF(cx,1.5,cz), S.chan, LM) P(g, V(w+4,1,w+4), CF(cx,3.4,cz), S.nga, LM) P(g, V(w+2.6,6,w+2.6), CF(cx,6,cz), S.tuong, LM) GO(g, cx, 9.4, cz, w+2, 1)
	MATTHAP(g, cx, cz, w, 9, 33, 1.6, {w=2.2,be=5,chan=15,vuon=4.2,k=0.7,ho=1,den=true,doi=true}, {[0]=true,[1]=true,[3]=false})
	GO(g, cx, 33.4, cz, w, 1.2)
	MATTHAP(g, cx, cz, w-1, 33.6, 54, 1.5, {w=3.4,be=2.5,chan=11,vuon=6,k=0.8,ho=1,n=8}, nil)
	P(g, V(w-3,0.6,w-3), CF(cx,35,cz), S.bong, LM)
	GO(g, cx, 54.4, cz, w-1, 1.2)
	-- đỉnh gãy: góc sau-ngoài còn cao, thấp dần về phía trước
	local cao = {[0]={3,1.4,0.6,1.8,2.6,5,9,14},[1]={9,12,17,22,25,26,24,21},[2]={21,17,12,8,6,3,2,1.4},[3]={1.4,2,1.2,0.8,1.6,1,2.2,3}}
	for f = 0, 3 do local F = CF(cx,54.9,cz)*G(0,90*f,0) for i = 1, 8 do local h = f == 0 and cao[0][9-i] or cao[f][i] if f==0 then h = cao[0][i]*0.7 end
		P(g, V(2.12,h,1.5), F*CF(-8.5+(i-0.5)*2.12,h/2,-(w-1)/2+0.75), S.tuong, LM)
		P(g, V(1.6,1.1,1.2), F*CF(-8.5+(i-0.5)*2.12+R(-0.2,0.2),h+0.35,-(w-1)/2+0.75)*G(R(-8,8),R(-14,14),R(-10,10)), S.nga, LM) end
		for s = -1, 1, 2 do TRU(g, F*CF(s*(w/2-1.4),-54.9,-w/2), 2.5, {{0,14,4.6},{14,32,3.4},{32,50,2.1}}) TAMG(g, F*CF(s*(w/2-1.4),-26.4,-w/2-3.55), 1.45, 3.4, 0.4, S.sang, LM) end end
	NHON(g, CF(cx-w/2+0.6,60,cz+w/2-0.6), 2.4, 25, true, true) NHON(g, CF(cx-w/2+0.9,53.5,cz-w/2+0.6), 2.2, 14, true, true)
	-- xà mái cháy trơ
	for i = 0, 4 do THANH(g, V(cx-7+i*2.6,56,cz+6), V(cx-7.4+i*1.4,69-i*1.7,cz+7.4), 0.55, S.go2, WD) end
	THANH(g, V(cx-7.8,67,cz+7), V(cx+4,56,cz-6), 0.7, S.go2, WD) THANH(g, V(cx-7.8,62,cz-2), V(cx+7,55.6,cz+4), 0.6, S.go2, WD)
	HOC(g, CF(cx,35.6,cz-w/2-0.6)*CF(0,-23.6,0.6), 2.8, 8.6)
end
---------------------------------------------------------------- mặt tiền và lòng nhà nguyện
local function VAIPHU(g, cf, w, h) for i = 0, 3 do P(g, V(w/4,h-(i%2)*1.1,0.16), cf*CF((i-1.5)*w/4,-h/2+(i%2)*0.55,0)*G(0,i%2==0 and 14 or -14,0), i%2==0 and S.vai or S.vai2, FB) end end
local function CONG()
	local g = NHOM("Cong")
	P(g, V(86,6.2,62), CF(0,3.1,83.4), S.chan, LM) P(g, V(87.4,1.6,63.4), CF(0,0.8,83.4), S.chan, LM) P(g, V(87.2,0.8,63.2), CF(0,6.6,83.4), S.nga, LM)
	for s = -1, 1, 2 do for i = 0, 2 do TRU(g, CF(s*(21.5+i*9),0,52.4), 2, {{0,5.6,1.3}}) end end
	-- bậc thềm
	for i = 1, 12 do local x, h = -17, i*7/12 while x < 17 do local l = math.min(R(8,15), 17-x) if 17-x-l < 4 then l = 17-x end
		P(g, V(l-0.06,h,1.5), CF(x+l/2,h/2+R(-0.03,0.02),36+(i-0.5)*1.345)*G(0,R(-0.3,0.3),0), DO(S.nga,(i%2==0 and 0.93 or 0.97)*R(0.98,1.02)), LM) x += l end
		P(g, V(33.9,0.12,1.2), CF(0,h-0.62,36+(i-1)*1.345+0.66), S.bong, LM, {bong=false}) end
	for s = -1, 1, 2 do P(g, V(3.4,9.4,4.4), CF(s*19,4.7,36.6), S.nga, LM) P(g, V(4.4,1.4,5.4), CF(s*19,0.7,36.6), S.chan, LM) P(g, V(4.2,0.7,5.2), CF(s*19,9.6,36.6), S.sang, LM)
		P(g, V(2.6,5,14), CF(s*19,2.5,45.6), S.tuong, LM) P(g, V(2.6,5,12), CF(s*19,7.4,46.4), S.tuong, LM, {lop="WedgePart"}) THANH(g, V(s*19,5.4,39.6), V(s*19,10.6,52.2), {3.2,0.6}, S.sang, LM)
		-- lư đồng
		LOFT(g, {VONG(CF(s*19,9.9,36.6),0,1.3,1.3,8), VONG(CF(s*19,9.9,36.6),1.2,0.45,0.45,8), VONG(CF(s*19,9.9,36.6),2.6,0.6,0.6,8), VONG(CF(s*19,9.9,36.6),4.2,2,2,8), VONG(CF(s*19,9.9,36.6),4.8,2.15,2.15,8)}, 0.18, S.dong2, M.Concrete)
		COT(g, CF(s*19,13.6,36.6), 3.4, 0.4, S.toi, M.Slate) end
	-- cổng lùi năm lớp
	local w0, h0, y = 6, 11, 18 local r0 = (w0*w0+h0*h0)/(2*w0) local cc = r0-w0 local function HH(d) return math.sqrt((r0+d)^2-cc^2) end
	local function lo(d, W, H, D, z, n, mau) local f = ARC(w0+d+0.5, HH(d+0.5)) TLO(g, CF(0,7,z), W, H, D, {w=w0+d, tren=function(u) return 11+f(u) end}, n, mau, LM) end
	lo(0.3, 32, 30, 3, 64.5, 16, S.tuong) lo(4.95, 32, 29.6, 1.6, 58.75, 18, S.tuong)
	MACH(g, CF(0,7,58.75), 32, 29, 1.6, function(y) local d = 6.4 if y < 11 then return 0, w0+d elseif y < 11+HH(d) then return 0, math.sqrt(math.max(0,(r0+d)^2-(y-11)^2))-cc end end)
	P(g, V(29,0.7,2.6), CF(0,36.7,57.6), S.sang, LM) P(g, V(29,0.5,2), CF(0,36.1,57.8), S.bong, LM)
	for i = 0, 4 do local d, z = i*1.2, 62.6-i*1.05 local m = i%2==0 and S.sang or S.nga
		CUNG(g, CF(0,y,z), w0+d, HH(d), 1.25, i == 4 and 1.6 or 1.2, 9, m, LM)
		for s = -1, 1, 2 do P(g, V(1.3,11,1.1), CF(s*(w0+d+0.65),12.5,z), S.tuong, LM) COT(g, CF(s*(w0+d+0.1),8.2,z-0.62), 0.72, 9.2, S.sang, MB)
			P(g, V(1.25,0.9,1.2), CF(s*(w0+d+0.2),17.8,z-0.6), S.sang, LM) P(g, V(0.95,0.35,0.95), CF(s*(w0+d+0.1),17.1,z-0.62), S.vang2, ME) P(g, V(1.2,1.2,1.2), CF(s*(w0+d+0.15),7.6,z-0.6), S.nga, LM) end
		if i%2==1 then local _, r, cx = ARC(w0+d, HH(d)) local th = math.acos(-cx/r) for k = 1, 9 do local a = (k-0.5)/9*th for s = -1, 1, 2 do -- hoa đá dọc vòm
			P(g, V(0.42,0.42,0.42), CF(s*(cx+(r+0.6)*cos(a)),y+(r+0.6)*sin(a),z-0.75)*G(45,0,45), S.nga, LM) end end end end
	-- đầu hồi nhọn chạm rỗng
	for s = -1, 1, 2 do local a, b = V(s*12.4,36.8,57.2), V(0,59,57.2) THANH(g, a, b, {1.2,1.3}, S.sang, LM) THANH(g, V(s*9.4,37,57.4), V(0,54.4,57.4), {0.7,0.5}, S.nga, LM)
		for k = 1, 9 do local p = a:Lerp(b,k/10) P(g, V(1,1.2,1.2), CF(p+V(s*0.95,0.7,0))*G(0,0,45-s*12), S.nga, LM) P(g, V(0.5,0.9,0.7), CF(p+V(s*1.55,1.4,0))*G(0,0,-s*30), S.sang, LM) end
		NHON(g, CF(s*14.6,31,56.8), 2.3, 21, true, true) P(g, V(3,24,3), CF(s*14.6,19,56.8), S.nga, LM) P(g, V(3.6,1,3.6), CF(s*14.6,31,56.8), S.sang, LM) P(g, V(3.8,2,3.8), CF(s*14.6,8,56.8), S.chan, LM)
		HOC(g, CF(s*14.6,17.4,55.3), 2.1, 7.2) end
	VANH(g, CF(0,43.6,56.9), 3.2, 0.6, 0.9, 16, S.sang, LM) for i = 0, 5 do local F = CF(0,43.6,56.9)*G(0,0,60*i) VANH(g, F*CF(1.75,0,0), 0.95, 0.3, 0.6, 6, S.nga, LM) end
	P(g, V(0.4,5,0.4), CF(0,61,57.2), S.vang2, ME) for i = -1, 1 do TAMG(g, CF(0,61.6,57.2)*G(0,0,i*52), 0.42, 2.3, 0.35, S.vang, ME) end P(g, V(1.5,0.4,0.7), CF(0,61.4,57.2), S.vang2, ME)
	-- tường trên và cửa hoa hồng
	local cy, r = 58, 8.2 local function cung(u) return math.sqrt(math.max(0,(r+0.7)^2-u*u)) end
	GO(g, 0, -50, 62, 1, 0.1)
	P(g, V(32,0.7,4.6), CF(0,37.4,63.4), S.sang, LM)
	TLO(g, CF(0,37,64), 32, 38, 2.4, {w=r, tron=true, tren=function(u) return cy-37+cung(u) end, duoi=function(u) return cy-37-cung(u) end}, 14, S.tuong, LM)
	MACH(g, CF(0,37,64), 32, 37, 2.4, function(y) local k = (r+2.4)^2-(y-21)^2 if k > 0 then return 0, math.sqrt(k) end end)
	local H = CF(0,cy,63.2)
	VANH(g, H, r+0.7, 1.6, 2.6, 28, S.sang, LM) VANH(g, H*CF(0,0,-0.9), r+1.7, 0.5, 1.6, 28, S.nga, LM) VANH(g, H*CF(0,0,0.2), r-0.6, 0.6, 1, 28, S.nga, LM) VANH(g, H*CF(0,0,0.2), 2.1, 0.55, 1, 12, S.sang, LM)
	for i = 0, 11 do local F = H*G(0,0,30*i) P(g, V(5,0.4,0.8), F*CF(4.8,0,0.2), S.nga, LM) CUNG(g, F*G(0,0,15)*CF(5.7,0,0.2)*G(0,0,-90), 1.15, 1.5, 0.28, 0.7, 3, S.nga, LM) end
	for i = 0, 5 do P(g, V(1.7,0.26,0.6), H*G(0,0,60*i)*CF(1,0,0.2), S.vang2, ME) end
	for s = -1, 1, 2 do HOC(g, CF(s*12.6,40.5,62.8), 2.6, 9) HOC(g, CF(s*12.6,57,62.8), 2.6, 9) end
	-- hàng cột đứng đỉnh tường
	P(g, V(32,0.8,4), CF(0,75.4,64), S.sang, LM) P(g, V(32,0.6,3), CF(0,74.7,64), S.bong, LM)
	for i = -5, 5 do if i ~= -4 and i ~= -3 then COT(g, CF(i*2.9,75.8,63.4), 0.6, 4.4, S.sang, LM) if i < 5 and i ~= -5 then CUNG(g, CF(i*2.9+1.45,79.6,63.4), 1.15, 1.7, 0.35, 0.8, 3, S.nga, LM) P(g, V(2.9,0.9,1.2), CF(i*2.9+1.45,82.1,63.4), S.sang, LM)
		TAMG(g, CF(i*2.9+1.45,82.5,63.4), 1, 1.6, 0.8, S.nga, LM) end end end
	NHON(g, CF(0,75.6,65), 2.8, 20, true, true)
	task.wait()
	-- lòng nhà nguyện không mái
	local n = NHOM("Long")
	for s = -1, 1, 2 do for i = 0, 2 do local z = 73.5+i*13 local F = CF(s*14,7,z)*G(0,s*-90,0)
		CUASO(n, F, 13, i == 1 and s == 1 and 30 or 38, 2, {w=3.6,be=8,chan=22,vuon=7,k=0.8,ho=i==1 and 3 or 1,n=7})
		if i < 2 then local z2 = z+6.5 P(n, V(2.6,38,2.6), CF(s*15.2,26,z2), S.nga, LM) P(n, V(4.4,30,3), CF(s*30,15,z2+6), S.nga, LM) P(n, V(5,3,3.6), CF(s*30,8.5,z2+6), S.chan, LM) NHON(n, CF(s*30,30,z2+6), 2.8, 15, true)
			local a, b = V(s*28.6,27,z2+6), V(s*15.6,40,z2) local p = a for k = 1, 5 do local t = k/5 local q = a:Lerp(b,t)+V(0,sin(t*pi)*3,0) THANH(n, p, q+(q-p).Unit*0.3, {1.5,1.6}, S.nga, LM) p = q end end end end
	for i = 0, 2 do local z = 80+i*13 local full = i ~= 1 for s = -1, 1, 2 do COT(n, CF(s*12.4,7,z), 1.5, 29, S.nga, LM) P(n, V(2.2,1.2,2.2), CF(s*12.4,36,z), S.sang, LM) end
		if full then CUNG(n, CF(0,36.5,z), 11.4, 15, 1.2, 1.4, 8, S.nga, LM) end end
	CUASO(n, CF(0,7,112), 28, 42, 2.4, {w=7,be=9,chan=22,vuon=12,k=1.1,ho=1,n=10,v=7}) TAMG(n, CF(0,49,112), 14.4, 13, 2.2, S.tuong, LM)
	for s = -1, 1, 2 do for k = 0, 3 do local a, b = V(s*15.8,44.5,99+k*3.4), V(0,62.6,99+k*3.4) P(n, V((b-a).Magnitude+0.5,0.4,3.3), CFrame.fromMatrix((a+b)/2,(b-a).Unit*s*-1,V(0,1,0):Cross(V(0,0,1)):Cross((b-a).Unit).Magnitude>0 and V(s*18.1,15.8,0).Unit or V(0,1,0)), k%2==0 and S.dong or S.dong2, M.Concrete) end end
	do local X = CF(0,7.2,100) for i = 0, 3 do P(n, V(15-i*2.4,0.9,12-i*2), X*CF(0,0.45+i*0.9,0), i%2==0 and S.chan or S.nga, LM) end
		P(n, V(5,2.6,4), X*CF(0,4.9,0.4), S.tuong, LM) P(n, V(5,11,1), X*CF(0,9.1,2.2), S.bong, LM) CUNG(n, X*CF(0,14.6,2.1), 2.1, 4.4, 0.7, 1.5, 4, S.nga, LM) TAMG(n, X*CF(0,14.6,2.2), 2.2, 4, 0.9, S.bong, LM)
		for s = -1, 1, 2 do NHON(n, X*CF(s*3,3.6,2), 1.2, 17, true, true) P(n, V(1,1.4,4), X*CF(s*2.7,6.9,0.2), S.nga, LM) VAIPHU(n, X*CF(s*0.9,14,1.45), 1.5, 9.5) end end
	P(n, V(24,0.3,46), CF(0,7.1,90), S.bong, M.Pavement) DATANG(NHOM("VunLong",n), 0, 200, 0, 0, 1)
end
---------------------------------------------------------------- nhà
local function NHA()
	local g, B = NHOM("Nha"), CF(-48,0,-10)
	local function k(sx,sy,sz,x,y,z,m,vl,r,o) return P(g, V(sx,sy,sz), B*CF(x,y,z)*(r or CF()), m, vl, o) end
	k(26,2.4,30,0,1.2,0,S.chan,LM) k(25.2,0.6,29.2,0,2.6,0,S.sang,LM) k(20,15,24,0,8.4,0,S.toi,M.Slate)
	local F = B*CF(0,2.6,-13)
	CUASO(g, F*CF(-6,0,0), 12, 14.6, 2, {mach=true,w=2.4,x=-0.4,be=0,chan=7,vuon=3.6,k=0.9,n=6,den=true})
	CUASO(g, F*CF(6,0,0), 12, 14.6, 2, {mach=true,w=2.6,be=3.4,chan=8,vuon=3.8,k=0.8,ho=1,n=6,den=true,zho=-0.3})
	for f = -1, 1, 2 do local X = B*CF(f*11,2.6,0)*G(0,f*-90,0)
		if f == 1 then for i = -1, 1 do CUASO(g, X*CF(i*8,0,0), 8, 14.6, 2, {mach=true,w=1.7,be=4,chan=8.6,vuon=2.8,k=0.65,ho=2,n=5,den=true,mden=i==0 and C3(94,66,34) or nil,zho=-0.3}) end
		else P(g, V(24,14.6,2), X*CF(0,7.3,0), S.tuong, LM) end
		for i = 0, 3 do TRU(g, X*CF(-12.6+i*8.4,-2.6,-1), 1.7, {{0,8.6,2.2},{8.6,14.4,1.2}}) end end
	P(g, V(24,14.6,2), B*CF(0,9.9,13), S.tuong, LM)
	for s = -1, 1, 2 do TRU(g, B*CF(s*11,0,-14), 1.9, {{0,8.6,2.2},{8.6,14.4,1.2}}) end
	k(25.4,0.7,1.4,0,17.4,-13.6,S.sang,LM) k(25,0.6,1,0,16.8,-13.6,S.bong,LM) for s = -1, 1, 2 do k(1.4,0.7,26.6,s*12,17.4,0.2,S.sang,LM) end
	-- đầu hồi: nền vữa lùi, viền đá giật cấp
	TAMG(g, B*CF(0,17.7,-12.6), 11.6, 13, 1.2, C3(150,136,110), M.Plaster) TAMG(g, B*CF(0,17.7,12.8), 12, 13.4, 1.6, S.tuong, LM)
	for s = -1, 1, 2 do for i = 0, 6 do k(2,2.5,2.1,s*(11.9-i*1.72),18.6+i*1.93,-13.1,S.nga,LM) k(2.2,0.4,2.5,s*(11.9-i*1.72),20+i*1.93,-13.1,S.sang,LM) end end
	NHON(g, B*CF(0,29.6,-13.1), 1.7, 6.6, true, true)
	for i = -1, 1 do local h = i == 0 and 6 or 4.4 k(1.9,h-1.2,0.3,i*2.7,18.6+h/2-0.6,-13.3,S.toi,M.Slate) CUNG(g, B*CF(i*2.7,17.6+h,-13.6), 0.95, 1.4, 0.45, 0.9, 3, S.sang, LM) for s = -1, 1, 2 do k(0.42,h-1.3,0.9,i*2.7+s*1.16,18.6+h/2-0.5,-13.6,S.sang,LM) end end
	k(8.8,0.5,1.4,0,18.4,-13.6,S.sang,LM)
	for _, q in {{-7,19.2,2.4,1},{6.8,19.4,2,1.2},{-4.6,23.6,1.2,1.5}} do for i = 0, 3 do k(R(0.9,1.5),0.42,0.16,q[1]+R(-0.5,0.5),q[2]+i*0.48,-13.24,C3(118,96,76),M.Brick) end end
	-- mái đồng xanh có gân
	local dai, goc = 18.9, 46.2
	for s = -1, 1, 2 do local X = B*CF(0,31,0)*G(0,0,s*-goc) -- trục X đi xuống theo dốc
		for j = 0, 6 do for i = 0, 2 do local thung = s == 1 and ((j == 3 and i < 2) or (j == 4 and i == 0) or (j==4 and i==1))
			if not thung then P(g, V(6.5,0.34,3.72), X*CF(s*(3.1+i*6.2),0.12*(2-i),-9.6+j*3.76)*G(R(-0.6,0.6),0,s*-0.9), DO(({S.dong,S.dong2,S.dong})[(i+j)%3+1],R(0.95,1.05)), M.Concrete) end end end
		for j = 0, 7 do if not (s == 1 and j == 4) then P(g, V(dai-0.3,0.55,0.4), X*CF(s*(dai/2),0.34,-11.5+j*3.76), S.dong2, ME) end end
		for j = 0, 9 do P(g, V(dai-0.6,0.6,0.5), X*CF(s*dai/2,-0.55,-10.6+j*2.6), S.go2, WD) end
		for i = 1, 5 do P(g, V(0.35,0.25,25), X*CF(s*i*3.2,-0.2,1.4), S.go, WD) end end
	THANH(g, (B*CF(0,31.2,-11.4)).Position, (B*CF(0,31.2,14)).Position, {1.2,0.7}, S.dong3, ME)
	for i = 0, 7 do k(0.25,1.2,0.7,0,32,-10.4+i*3.3,S.vang2,ME,G(0,0,0)) end
	-- ống khói
	k(3.4,18,3.8,-6,26,6,S.tuong,LM) k(4.2,0.7,4.6,-6,35,6,S.sang,LM) k(3.8,0.8,4.2,-6,34.2,6,S.bong,LM) for s = -1, 1, 2 do k(1.1,2,1.1,-6,36.2,6+s,S.nga,LM) end
	-- cửa gỗ hé, bậc cửa, mái che, băng đá, cờ
	k(2.35,9.4,0.35,-7.6,7.2,-13.4,S.go,WP) k(2.3,8.8,0.35,-4.6,7,-14.9,S.go,WP,G(0,58,0)) for i = 0, 2 do k(2.3,0.35,0.5,-7.6,4.4+i*2.8,-13.5,S.thep2,ME) end
	k(8,1.8,3,-6.4,0.9,-16,S.nga,LM) k(9,0.9,5,-6.4,0.45,-17,S.chan,LM)
	k(6,0.6,1.8,6,2,-15.8,S.nga,LM) for s = -1, 1, 2 do k(0.9,1.8,1.5,6+s*2.2,0.9,-15.8,S.chan,LM) end
	for i = 1, 14 do local a = R(0,1) k(0.75,0.75,R(3,3.8),13.7+R(0,1.4),0.45+math.floor(i/5)*0.66,-1+R(-0.6,3),DO(S.go,R(0.8,1.1)),WD,G(0,R(-7,7),R(0,90))) end
	DATANG(g, -33, -4, 4, 14, 1.6) DATANG(g, -52, -27, 3, 6, 1.1)
end
---------------------------------------------------------------- tường gãy
local function TUONGGAY()
	local g = NHOM("TuongGay")
	local cao = {24,18,13,7} -- hạ ô thứ hai để nắng chiếu tới trùm
	for i = 0, 3 do local B = CF(50,0,-22+i*14.6)*G(0,90,0)*CF(0,0,0) local H = cao[4-i]
		P(g, V(14.6,2.2,5), B*CF(0,1.1,0), S.chan, LM) P(g, V(14.6,0.5,4.4), B*CF(0,2.4,0), S.sang, LM)
		if H <= 12 then else end if H > 12 then local ch = math.min(9, H-7) CUASO(g, B*CF(0,2.6,0), 14.6, H-2.6, 2.6, {mach=true,w=4.1,be=0.4,chan=ch,vuon=H > 20 and 7 or 4.6,k=0.95,ho=H > 22 and 1 or H > 20 and 3 or nil,n=8})
			P(g, V(14.7,0.7,3.6), B*CF(0,H+0.3,0), S.sang, LM)
			for k = 0, 6 do if R(0,1) > 0.35 then local h = R(0.8,2.6) P(g, V(1.7,h,2.2), B*CF(-6+k*2,H+0.6+h/2,0)*G(0,R(-3,3),0), S.nga, LM) end end
		else for k = 0, 6 do local h = ({5.6,4.8,4,2.6,3.2,1.6,0.8})[7-k] P(g, V(2.08,h,2.6), B*CF(-6.25+k*2.08,2.6+h/2,0), S.tuong, LM) P(g, V(1.7,0.9,2), B*CF(-6.25+k*2.08,2.9+h,0)*G(R(-6,6),R(-15,15),R(-9,9)), S.nga, LM) end end
		local X = B*CF(7.3,0,-1.3) TRU(g, X, 2.6, H > 20 and {{0,9,4},{9,18,2.4}} or {{0,math.max(5,H*0.6),3.2}})
		if H > 20 then NHON(g, B*CF(7.3,H-3,-1), 2.3, 13, true) end end
	DATANG(g, 45, -27, 5, 22, 2) DATANG(g, 50, -34, 5, 12, 2.4) DATANG(g, 45, -8, 3, 8, 1.4)
	for i = 0, 2 do COT(g, CF(41.5+i*0.4,1.1,-33+i*3.4)*G(0,20*i,88), 2.2, 3, S.nga, LM) end
end
---------------------------------------------------------------- tượng nữ hoàng gục đầu
local function TUONGLON()
	local g, B = NHOM("Tuong"), CF(-22,0,-38)*G(0,-28,0)
	local m, m2 = C3(136,122,98), C3(150,135,108)
	local function k(sx,sy,sz,x,y,z,c,vl,r,o) return P(g, V(sx,sy,sz), B*CF(x,y,z)*(r or CF()), c, vl, o) end
	k(10.4,1.2,10.4,0,0.6,0,S.chan,LM) k(9,1,9,0,1.7,0,S.nga,LM) k(7.2,4.2,7.2,0,4.3,0,S.tuong,LM) k(8.2,0.6,8.2,0,6.6,0,S.sang,LM) k(7.7,0.5,7.7,0,6.1,0,S.bong,LM)
	for f = 0, 3 do local F = B*G(0,90*f,0) P(g, V(5,3,0.3), F*CF(0,4.2,-3.6), S.bong, LM) CUNG(g, F*CF(-1.25,4.5,-3.75), 0.95, 1, 0.25, 0.3, 3, S.nga, LM) CUNG(g, F*CF(1.25,4.5,-3.75), 0.95, 1, 0.25, 0.3, 3, S.nga, LM)
		for _, x in {-2.4,0,2.4} do P(g, V(0.3,1.9,0.35), F*CF(x,3.6,-3.75), S.nga, LM) end end
	local C = B*CF(0,6.9,0)
	LOFT(g, {VONG(C,0,3.3,2.9,14,0,0.3,0.13), VONG(C,2.6,2.7,2.35,14,0,0.25,0.12), VONG(C,6.6,1.8,1.6,14,0,0.1,0.08), VONG(C,8.8,1.3,1.1,14,0,0,0.03)}, 0.2, m, LM)
	LOFT(g, {VONG(C,8.7,1.32,1.12,12), VONG(C,10.8,1.7,1.4,12,0,-0.08), VONG(C,12.4,1.75,1.05,12,0,-0.1), VONG(C,13.5,0.75,0.75,12,0,-0.3)}, 0.2, m, LM)
	-- áo choàng hai vạt đổ xuống từ vai
	for s = -1, 1, 2 do local pt = {} for i = 0, 5 do pt[i] = {} for j = 0, 3 do local a = (0.4+j*0.19)*pi local rr = (i==0 and 0.72 or 1)+i*0.11+(j%2==0 and 0.12 or -0.05)
		pt[i][j] = (C*CF(s*sin(a)*2.25*rr, 13-i*2.5-(i==0 and j==0 and 0 or 0)-(i==5 and (j%2)*0.7 or 0), 0.1-cos(a)*1.75*rr)).Position end end
		for i = 0, 4 do for j = 0, 2 do TRI(g, pt[i][j], pt[i][j+1], pt[i+1][j], 0.24, m2, LM) TRI(g, pt[i][j+1], pt[i+1][j+1], pt[i+1][j], 0.24, m2, LM) end end
		-- tay chắp trên chuôi kiếm
		LOFT(g, {VONG(C*CF(s*1.95,12.5,-0.2)*G(24,0,s*-7),0,0.75,0.8,6), VONG(C*CF(s*2.1,9.6,-1.4)*G(40,0,s*-10),0,0.62,0.7,6)}, 0.18, m, LM)
		local e1, e2 = CFrame.lookAt((C*CF(s*2.15,9.7,-1)).Position,(C*CF(s*0.3,9.9,-3)).Position), nil e2 = e1*CF(0,0,-2.5) local u1, u2 = {}, {} for i = 1, 8 do local a = pi*i/4 u1[i] = (e1*CF(cos(a)*0.85,sin(a)*1.15-0.35,0)).Position u2[i] = (e2*CF(cos(a)*0.5,sin(a)*0.6-0.05,0)).Position end LOFT(g, {u1,u2}, 0.16, m, LM) k(0.7,0.8,0.9,s*0.32,16.9,-3,m2,LM,G(0,s*20,0)) end
	-- đầu cúi trong khăn
	local D = C*CF(0,13.4,-0.4)*G(-22,0,0)
	local function kh(X, y, rx, rz, cz, mo, ha) local q = {} for i = 1, 18 do local a = 2*pi*(i-0.5)/18 local s = -sin(a) local r = 1+(i%2==0 and 0.035 or -0.035) local tr = s > 0.75 and (1-mo) or 1 q[i] = (X*CF(cos(a)*rx*r, y-(ha or 0)*math.max(0,s)^2, cz+sin(a)*rz*r*tr)).Position end return q end
	LOFT(g, {kh(C,11.3,2.5,1.75,0.05,0,1.9), kh(C,12.6,1.95,1.45,-0.1,0,0.6), kh(D,-0.35,1.12,1,0,0,0), kh(D,0.45,1.32,1.32,-0.1,0.5), kh(D,1.5,1.36,1.4,-0.1,0.5), kh(D,2.4,1.12,1.25,0,0.25), kh(D,3,0.6,0.7,0.1,0), kh(D,3.15,0.08,0.08,0.1,0)}, 0.2, m2, LM)
	LOFT(g, {VONG(D,-0.15,0.2,0.25,8,0,-0.75), VONG(D,0.25,0.5,0.45,8,0,-0.72), VONG(D,1.1,0.68,0.55,8,0,-0.66), VONG(D,2.05,0.6,0.5,8,0,-0.6)}, 0.12, m, LM)
	for s = -1, 1, 2 do TRI(g, (D*CF(0,1.45,-1.16)).Position, (D*CF(0,0.72,-1.42)).Position, (D*CF(s*0.2,0.68,-1.12)).Position, 0.05, m, LM) P(g, V(0.4,0.14,0.2), D*CF(s*0.31,1.2,-1.1)*G(0,s*-16,s*-6), S.bong, LM) P(g, V(0.48,0.12,0.26), D*CF(s*0.31,1.42,-1.12)*G(0,s*-16,s*-8), m, LM) end P(g, V(0.36,0.08,0.14), D*CF(0,0.42,-1.14), S.bong, LM)
	VANH(g, D*CF(0,2.42,0.02)*G(90,0,0), 1.14, 0.16, 0.3, 14, S.vang2, ME) for i = 0, 11 do if i ~= 3 and i ~= 4 and i ~= 8 then TAMG(g, D*CF(0,2.5,0.02)*G(0,30*i,0)*CF(0,0,-1.15), 0.24, i%2==0 and 0.8 or 0.4, 0.12, S.vang2, ME) end end
	-- kiếm đá chống xuống
	k(0.95,9.8,0.3,0,11.4,-3.4,m2,LM) k(0.3,9.4,0.5,0,11.4,-3.4,m,LM) for s = -1, 1, 2 do THANH(g, (B*CF(0,16.3,-3.4)).Position, (B*CF(s*1.3,16.15,-3.4)).Position, {0.6,0.6}, m2, LM) THANH(g, (B*CF(s*1.2,16.2,-3.4)).Position, (B*CF(s*2,15.4,-3.4)).Position, {0.5,0.45}, m2, LM) end k(0.5,1.9,0.5,0,17.3,-3.4,m,LM) k(0.9,0.9,0.9,0,18.5,-3.4,m2,LM,G(45,0,45))
	DATANG(g, -22, -38, 8, 9, 0.9)
end
---------------------------------------------------------------- cây cổ thụ
local function CONG3(ps, n) -- đường cong mượt qua các điểm, trả về {điểm, t từ 0 tới 1}
	local r, m = {}, #ps for i = 1, m-1 do local a, b, c, d = ps[math.max(i-1,1)], ps[i], ps[i+1], ps[math.min(i+2,m)]
		for k = 0, n-1 do local t = k/n table.insert(r, {0.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t*t*t), (i-1+t)/(m-1)}) end end
	table.insert(r, {ps[m],1}) return r end
local function SOI(cha, ps, ds, n, mau, vl) -- một thớ gỗ cong thon dần: ds = các đường kính theo điểm
	local q = CONG3(ps, n) local function dk(t) local x = t*(#ds-1) local i = math.min(math.floor(x), #ds-2) return ds[i+1]+(ds[i+2]-ds[i+1])*(x-i) end
	for i = 1, #q-1 do local a, b, d = q[i][1], q[i+1][1], dk((q[i][2]+q[i+1][2])/2) local u = (b-a).Unit
		TRON(cha, a-u*d*0.12, b+u*d*0.12, d, mau, vl or WD) if d > 0.7 then P(cha, V(d,d,d), CF(b), mau, vl or WD, {hinh="Ball"}) end end
	return q end
local LAMAU = {C3(180,130,62),C3(164,112,50),C3(146,98,46),C3(150,120,68),C3(120,84,44)}
local function TANLA(la, p, r, n, to) -- một cụm lá: ruột tối đặc, ngoài phủ lá xếp vảy, trên sáng dưới tối
	local F = CF(p)*G(0,R(0,360),0)
	for k = 0, 3 do P(la, V(r*0.62,r*0.44,r*0.62), F*CF(R(-0.26,0.26)*r,(k-1.5)*r*0.1,R(-0.26,0.26)*r)*G(R(-40,40),k*37,R(-40,40)), DO(LAMAU[5],0.85), M.Grass, {va=false}) end
	for k = 1, n do local a, y = R(0,2*pi), R(-0.95,1) local s = math.sqrt(1-y*y) local u = V(cos(a)*s,y,sin(a)*s) local x = p+V(u.X*r,u.Y*r*0.66,u.Z*r)*R(0.6,1.14)
		local xuong = (V(cos(a),0,sin(a))*0.8+V(0,-0.75,0)+V(R(-0.5,0.5),R(-0.4,0.4),R(-0.5,0.5))) local c = R(0.8,1.25)*to
		P(la, V(0.07,c*0.8,c*1.5), CFrame.lookAt(x,x+xuong,u)*G(R(-20,20),0,90+R(-28,28)), DO(LAMAU[k%5+1],(0.98+0.2*y)*R(0.88,1.12)), M.Sand, {lop="WedgePart",va=false,bong=k%2==0}) end end
local function CAY()
	local g, la = NHOM("Cay"), NHOM("La") local O = V(34,0,-42) local vo = C3(112,95,74)
	local huong = {{200,19,31},{172,21,37},{238,16,35},{285,15,38},{320,15,33},{15,14,36},{50,16,31},{85,14,38},{122,17,34},{148,12,42},{0,3,44}} -- góc, tầm vươn, độ cao từng cành
	SOI(g, {O+V(0,-1,0),O+V(0.6,7,0.3),O+V(0,14,0.8),O+V(-0.6,19,0.8)}, {5.4,3.6,3.4,2.4}, 4, DO(vo,0.8))
	for i, h in huong do local a = rad(h[1]) local function q(goc, r, y) return O+V(cos(goc)*r,y,sin(goc)*r) end
		local v = 0.85 local m = DO(vo, R(0.84,1.08)) local xa = R(8.5,14)
		local than = {q(a-v-0.35,xa,-0.9), q(a-v-0.12,xa*0.55,0.5), q(a-v,3.1,2.9), q(a-v*0.6,2.15,8.5), q(a-v*0.2,1.9,14), q(a,2.6,18.5), q(a+0.05,h[2]*0.42,h[3]*0.72), q(a+0.16,h[2]*0.74,h[3]*0.84), q(a+0.1,h[2],h[3])}
		local s = SOI(g, than, {0.5,1.5,2.3,2.2,2,1.9,1.5,1,0.35}, 4, m)
		if i%2 == 0 then SOI(g, {than[2], q(a-v+0.4,xa*0.62,-0.1), q(a-v+0.62,xa*0.85,-0.8)}, {1.2,0.8,0.4}, 3, m) end
		TANLA(la, than[9], R(3.8,4.8), 150, 0.95)
		for k, t in {0.72,0.81,0.9} do local p = s[math.floor(t*#s)][1] local b = a+(k%2==0 and 0.9 or -0.9)*R(0.7,1.2) local l = R(5.5,8.5)
			local e = p+V(cos(b)*l,R(1.8,4.6),sin(b)*l) SOI(g, {p, p:Lerp(e,0.5)+V(0,R(-0.6,1.2),0), e}, {0.95,0.6,0.24}, 3, m) TANLA(la, e, R(3.1,4.2), 112, 0.92)
			local e2 = p:Lerp(e,0.55)+V(cos(b+1.3)*3,R(1,2.6),sin(b+1.3)*3) SOI(g, {p:Lerp(e,0.5)+V(0,0.3,0), e2}, {0.45,0.18}, 2, m) if k < 3 then TANLA(la, e2, R(2.2,3), 56, 0.88) end end end
end
local function CAYNHO(x, y, z, h) -- cây hổ phách nhỏ ở xa, rẻ
	local g, la = NHOM("CayXa"), NHOM("LaXa") local O, vo = V(x,y,z), C3(96,82,66)
	for i = 0, 3 do local a = i*1.6+R(-0.3,0.3) local e = O+V(cos(a)*h*0.3,h*R(0.68,0.95),sin(a)*h*0.3) SOI(g, {O+V(cos(a)*h*0.07,-1,sin(a)*h*0.07), O+V(cos(a+0.6)*h*0.025,h*0.25,sin(a+0.6)*h*0.025), O+V(cos(a)*h*0.1,h*0.5,sin(a)*h*0.1), e}, {h*0.075,h*0.06,h*0.045,0.2}, 2, vo)
		TANLA(la, e, h*0.2, 74, h*0.042) TANLA(la, O:Lerp(e,0.78)+V(sin(a)*h*0.17,0,cos(a)*h*0.17), h*0.16, 48, h*0.04) end end
---------------------------------------------------------------- người giáp (trùm và hiệp sĩ)
local function GIAP(B, s, q)
	local g = NHOM(q.ten) local kl, kl2, vg, vai, vai2 = q.kl, q.kl2, q.vg, q.vai, q.vai2
	local function E(x, y, z) return (B*CF(x*s,y*s,z*s)).Position end
	local function k(sx,sy,sz,x,y,z,c,vl,r,o) return P(g, V(sx,sy,sz)*s, B*CF(x*s,y*s,z*s)*(r or CF()), c, vl or ME, o) end
	local function v(y, rx, rz, n, cx, cz, gap) return VONG(B, y*s, rx*s, rz*s, n, (cx or 0)*s, (cz or 0)*s, gap) end
	local function t(a,b,c,d,m,vl) TRI(g, a, b, c, d*s, m, vl or ME) end
	local function n(a,b,d,m,vl) return THANH(g, a, b, type(d)=="table" and {d[1]*s,d[2]*s} or d*s, m, vl or ME) end
	local function ong(a, b, r1, r2, m, vl, c) local F = CFrame.lookAt(a, b, math.abs((b-a).Unit.Z)>0.9 and V(1,0,0) or V(0,0,1)) local L = (b-a).Magnitude local u, w = {}, {} for i = 1, c do local x = 2*pi*i/c u[i] = (F*CF(cos(x)*r1*s,sin(x)*r1*s,0)).Position w[i] = (F*CF(cos(x)*r2*s,sin(x)*r2*s,-L)).Position end LOFT(g, {u,w}, 0.1*s, m, vl or ME) TRON(g, a, b, math.min(r1,r2)*1.7*s, kl2, ME) end
	local c = q.c
	-- chân
	for d = -1, 1, 2 do local z = d == q.truoc and -0.55 or 0.45 local x = d*1.15
		do local ch = {} for i, r in {{0.75,0.5,0.8},{0.1,0.62,1.15},{-0.7,0.66,0.95},{-1.5,0.56,0.62},{-2.3,0.1,0.2}} do ch[i] = {} for j = 1, 8 do local a = 2*pi*(j-0.5)/8 ch[i][j] = E(x+cos(a)*r[2], math.max(0,r[3]*0.5+sin(a)*r[3]*0.62), z+r[1]) end end LOFT(g, ch, 0.09*s, kl2, ME)
			for i = 2, 4 do for j = 1, 4 do n(ch[i][j], ch[i][j+1], {0.12,0.12}, vg) end end end
		do local r1, r2, r3, r4 = v(0.75,0.5,0.52,c,x,z), v(2.4,0.7,0.8,c,x,z*0.85+0.12), v(3.5,0.78,0.78,c,x,z*0.75), v(4.3,0.64,0.66,c,x,z*0.7) LOFT(g, {r1,r2,r3,r4}, 0.1*s, kl, ME) for i = 1, c do n(r1[i], r1[i%c+1], {0.18,0.2}, vg) end TRON(g, E(x,0.6,z), E(x,4.3,z*0.7), 0.95*s, kl2, ME) end n(E(x,1,z-0.52), E(x,4,z*0.75-0.8), {0.16,0.16}, vg)
		P(g, V(1.35,1.35,1.35)*s, CF(E(x,4.55,z*0.7-0.12)), kl, ME, {hinh="Ball"}) TAMG(g, B*CF(x*s,4.5*s,(z*0.7-0.82)*s)*G(8,0,0), 0.42*s, 1.2*s, 0.16*s, vg, ME) ong(E(x,4.3,z*0.7), E(x*0.75,8,0), 0.75, 1, kl2, nil, c) end
	-- váy dưới giáp và vạt trước
	LOFT(g, {v(8.2,1.4,1.1,10), v(5.6,2,1.7,10,0,0.1,0.09), v(3.2,2.5,2.2,10,0,0.25,0.15)}, 0.1*s, vai2, FB)
	for i = 0, 9 do local a = 2*pi*(i+0.5)/10 local x, z = cos(a), sin(a) local l = ({1.6,0.7,2.1,1.1,0.5,1.9,0.9,1.5,0.6,1.8})[i+1] t(E(x*2.9,3.3,0.25+z*2.5), E(cos(a+0.62)*2.3,3.3,0.25+sin(a+0.62)*1.95), E(cos(a+0.3)*2.8,3.3-l,0.25+sin(a+0.3)*2.4), 0.08, vai2, FB) end
	for i = 0, 2 do t(E(-0.75,7.8-i*1.9,-1.35-i*0.35), E(0.75,7.8-i*1.9,-1.35-i*0.35), E(0.85,5.9-i*1.9,-1.7-i*0.35), 0.09, vai, FB) t(E(-0.75,7.8-i*1.9,-1.35-i*0.35), E(0.85,5.9-i*1.9,-1.7-i*0.35), E(-0.85,5.9-i*1.9,-1.7-i*0.35), 0.09, vai, FB) end
	t(E(-0.85,2.1,-2.4), E(0,2.1,-2.4), E(-0.5,0.9,-2.5), 0.09, vai, FB) t(E(0.1,2.1,-2.4), E(0.85,2.1,-2.4), E(0.6,1.4,-2.45), 0.09, vai, FB)
	if q.dai then local Q = {} for i = 0, 4 do Q[i] = {} local tt = i/4 for j = 0, 18 do local a = rad(28+j*304/18) local r = 1.45+tt*1.75+(j%2==0 and 0.2 or -0.14)*tt local y = 7.9-tt*6.9 if i == 4 then y += ({0,0.8,0.2,1.5,0.4,1,0.1})[j%7+1] end Q[i][j] = E(-sin(a)*r*1.05, y, 0.15+tt*0.35-cos(a)*r*0.95) end end
		for i = 0, 3 do for j = 0, 17 do local m = DO(j%2==0 and vai2 or DO(vai2,0.8), 1.06-i*0.06) t(Q[i][j], Q[i][j+1], Q[i+1][j], 0.1, m, FB) t(Q[i][j+1], Q[i+1][j+1], Q[i+1][j], 0.1, m, FB) end end for _, j in {0,18} do for i = 0, 3 do n(Q[i][j], Q[i+1][j], {0.16,0.16}, vg) end end end
	if q.khan then local K = {v(13.2,0.95,0.95,16), v(12.7,1.9,1.45,16,0,0.05,0.03), v(11.6,3.25,2,16,0,0.1,0.05), v(10.3,3.75,2.3,16,0,0.15,0.08)} LOFT(g, K, 0.12*s, q.khan, FB)
		for i = 1, 16 do local a, b = K[4][i], K[4][i%16+1] t(a, b, a:Lerp(b,0.5)-V(0,({0.9,0.4,1.3,0.6})[i%4+1]*s,0), 0.1, DO(q.khan,0.9), FB) end end
	-- tấm hông xếp lớp
	for i = 0, 7 do local a = (i-3.5)*0.7+(i > 3 and 0.42 or -0.42)*1 for j = 0, 2 do local r = 1.55+j*0.26 local X = B*G(0,math.deg(a),0)*CF(0,(7.7-j*0.92)*s,-r*s*0.94)*G(-14,0,0) P(g, V(1.12+j*0.1,1.12,0.12)*s, X, j == 2 and kl2 or kl, ME) P(g, V(1.16+j*0.1,0.13,0.17)*s, X*CF(0,-0.52*s,0), vg, ME) end end
	-- thân
	LOFT(g, {v(8,1.35,1.05,c+2), v(9,1.6,1.25,c+2), v(10.8,2.15,1.65,c+2,0,-0.05), v(12.1,2.05,1.35,c+2), v(12.9,0.95,0.85,c+2)}, 0.14*s, kl, ME)
	TRON(g, E(0,8,0), E(0,12.6,0), 1.9*s, kl2, ME)
	VANH(g, B*CF(0,8.1*s,0)*G(90,0,0), 1.5*s, 0.24*s, 0.5*s, 12, S.da, M.Leather) k(0.9,0.9,0.3,0,8.1,-1.5,vg,nil,G(0,0,45))
	n(E(0,8.5,-1.35), E(0,12.2,-1.62), {0.28,0.3}, vg) for d = -1, 1, 2 do for i = 0, 2 do n(E(d*0.12,9+i*0.85,-1.42-i*0.12), E(d*(1.5-i*0.1),10.2+i*0.75,-1.12-i*0.03), {0.16,0.14}, vg) end n(E(d*0.3,12.5,-1.25), E(d*1.6,12.35,-0.75), {0.2,0.24}, vg) end
	-- cổ, vai, tay
	VANH(g, B*CF(0,12.95*s,0)*G(90,0,0), 1.08*s, 0.18*s, 0.9*s, 10, kl2, ME)
	for d = -1, 1, 2 do local to = d == q.vaito and 1.25 or 1
		local X = B*CF(d*2.25*s,11.75*s,0)*G(0,0,d*-20) local function w(y,rr) return VONG(X, y*s*to, rr*1.08*s*to, rr*1.12*s*to, 10) end
		LOFT(g, {w(-1.55,1.12), w(-0.8,1)}, 0.1*s, kl2, ME) LOFT(g, {w(-0.95,1.2), w(-0.2,1.06)}, 0.1*s, kl, ME) LOFT(g, {w(-0.35,1.26), w(0.3,1.12), w(0.8,0.72), w(1,0.1)}, 0.1*s, kl, ME)
		for _, e in {{-1.55,1.12},{-0.95,1.2},{-0.35,1.26}} do local a = w(e[1],e[2]) for i = 1, 10 do n(a[i], a[i%10+1], {0.16,0.16}, vg) end end
		do local a = w(0.34,1.12) for i = 1, 10, 2 do n(a[i], (X*CF(0,1.02*s*to,0)).Position, {0.12,0.14}, vg) end end
		if to > 1 and q.mien then for i = 0, 2 do local h = ({1.9,1.5,0.5})[i+1] TAMG(g, X*CF(d*(-0.75+i*0.62)*s*to,(0.75-i*0.12)*s*to,0)*G(0,0,d*(4-i*13)), 0.3*s, h*s, 0.16*s, vg, ME) end end
		local vt, ku, tay = E(d*2.55,11.7,0), q.ku[d], q.tay[d] ku, tay = E(ku[1],ku[2],ku[3]), E(tay[1],tay[2],tay[3])
		ong(vt, ku, 0.72, 0.6, kl2, nil, c) ong(ku, tay, 0.66, 0.5, kl, nil, c) P(g, V(1.35,1.35,1.35)*s, CF(ku), kl, ME, {hinh="Ball"})
		local H = CFrame.lookAt(tay, tay+(tay-ku)) local function vh(z, r) local q = {} for i = 1, 10 do local a = 2*pi*i/10 q[i] = (H*CF(cos(a)*r*s,sin(a)*r*s,z*s)).Position end return q end
		local w1, w2 = vh(0.75,0.82), vh(-0.15,0.5) LOFT(g, {w1,w2}, 0.1*s, kl, ME) for i = 1, 10 do n(w1[i], w1[i%10+1], {0.14,0.14}, vg) end P(g, V(1.12,1.12,1.12)*s, H*CF(0,0,-0.45*s), kl2, ME, {hinh="Ball"})
		for i = 0, 3 do for j = 0, 1 do TRON(g, (H*CF((i-1.5)*0.27*s,(0.3-j*0.5)*s,(-0.86-j*0.12)*s)).Position, (H*CF((i-1.5)*0.27*s,(-0.2-j*0.25)*s,(-0.98+j*0.5)*s)).Position, 0.27*s, kl, ME) end end end
	-- mũ
	local D = B*CF(0,12.8*s,-0.15*s)*G(q.cui or -6,0,0) local function dv(y,rx,rz,cz) return VONG(D, y*s, rx*s, rz*s, c+2, 0, (cz or 0)*s) end
	LOFT(g, {dv(0.1,0.85,0.9), dv(1,1,1.12,-0.08), dv(2.1,0.98,1.1), dv(2.9,0.62,0.72,0.1), dv(3.35,0.08,0.1,0.25)}, 0.12*s, kl, ME)
	local function dk(sx,sy,sz,x,y,z,m,vl,r) return P(g, V(sx,sy,sz)*s, D*CF(x*s,y*s,z*s)*(r or CF()), m, vl or ME) end
	for d = -1, 1, 2 do TRI(g, (D*CF(0,0.05*s,-1.55*s)).Position, (D*CF(0,1.75*s,-1.5*s)).Position, (D*CF(d*0.98*s,1.2*s,-0.6*s)).Position, 0.12*s, kl, ME) TRI(g, (D*CF(0,0.05*s,-1.55*s)).Position, (D*CF(d*0.98*s,1.2*s,-0.6*s)).Position, (D*CF(d*0.8*s,0.1*s,-0.5*s)).Position, 0.12*s, kl, ME)
		THANH(g, (D*CF(d*0.05*s,2.1*s,-1.42*s)).Position, (D*CF(d*1.05*s,1.8*s,-0.55*s)).Position, {0.34*s,0.26*s}, vg, ME)
		local e = THANH(g, (D*CF(d*0.14*s,1.86*s,-1.36*s)).Position, (D*CF(d*0.8*s,1.6*s,-0.78*s)).Position, {0.09*s,0.12*s}, q.mat or S.toi, q.mat and M.Neon or M.Slate) if q.mat and d == 1 then DEN(e, C3(255,170,80), 6, 0.5) end
		for i = 0, 3 do dk(0.07,0.4,0.1,d*(0.2+i*0.13),0.75,-1.42+i*0.1,S.toi,M.Slate,G(0,0,d*8)) end end
	dk(0.16,2.6,0.3,0,1.9,-1.3,vg,ME,G(14,0,0))
	if q.mien then -- vương miện gãy
		VANH(g, D*CF(0,2.25*s,0)*G(90,0,0), 1.12*s, 0.16*s, 0.42*s, 14, vg, ME)
		for i, h in {2.6,1.5,2.2,0.5,0.3,1.3,2.4,1.6,2.9,0.6} do local X = D*CF(0,2.4*s,0)*G(0,36*(i-1)+18,0)*CF(0,0,-1.14*s)*G(9,0,0) TAMG(g, X, 0.3*s, h*s, 0.13*s, vg, ME) if h > 2 then P(g, V(0.4,0.4,0.16)*s, X*CF(0,h*0.55*s,0)*G(0,0,45), vg, ME) end end end
	-- áo choàng rách
	local H, C, A = q.ao[1], q.ao[2], {} for i = 0, H do A[i] = {} local tt = i/H for j = 0, C do local u = j/C*2-1 local w = 2.2+tt*q.ao[4] local y = 12.6-tt*q.ao[3]
		if i == H then y += ({0,1.9,0.5,2.6,0.2,1.4,0.1,2.2,0.7,1.6,0.3})[j%11+1]*0.8 end
		A[i][j] = E(u*w+(q.lech or 0)*tt*tt, math.max(y,0.12), 1.15+tt*1.6+tt*tt*q.ao[5]-u*u*(1.1-tt*0.7)+(j%2==0 and 0.3 or -0.22)*(0.4+tt)*(q.nep or 1)+sin(i*1.4+j)*0.1) end end
	for i = 0, H-1 do for j = 0, C-1 do local h = i*7+j*5 if not (i >= H-2 and h%11==3) and not (i == H-1 and h%7==2) then local m = j%2==0 and vai or DO(vai,0.86) t(A[i][j], A[i][j+1], A[i+1][j], 0.1, m, FB) t(A[i][j+1], A[i+1][j+1], A[i+1][j], 0.1, m, FB) end end end
	for d = -1, 1, 2 do k(0.8,0.8,0.35,d*1.75,12.6,-0.95,vg,nil,G(0,0,45)) end
	return g, E, n, t, k
end
local function TRUM()
	local g, E, n, t, k = GIAP(CF(14,0.2,18)*G(0,17,0), 1.02, {ten="Trum", c=8, dai=true, kl=C3(140,122,90), kl2=C3(98,88,72), vg=C3(134,106,60), vai=C3(58,82,82), vai2=C3(72,74,70), truoc=1, vaito=-1, cui=-10, mat=C3(116,88,56), mien=true, lech=-0.8,
		ku={[1]={3.7,9.4,-0.5},[-1]={-3.3,9,0.5}}, tay={[1]={3.9,9.2,-3},[-1]={-3.2,6.4,-0.7}}, ao={8,14,12.4,4.4,4.6}})
	-- trượng đao nghi lễ gãy một nhánh
	local x, z = 3.9, -3.5 TRON(g, E(x,0,z), E(x,13.4,z), 0.46, C3(92,76,60), WD) for _, y in {1.2,5.4,7.2,10.8,12.9} do for i, e in {{0.66,0.5},{0.84,0.16}} do TRON(g, E(x,y-e[2]/2,z), E(x,y+e[2]/2,z), e[1], S.vang2, ME) end end k(0.5,1,0.5,x,0.4,z,S.thep2)
	TRON(g, E(x,13,z), E(x,14.2,z), 0.95, S.vang2, ME) for d = -1, 1, 2 do t(E(x,13,z), E(x+d*1.5,14.3,z), E(x,14.3,z), 0.5, S.vang2) t(E(x+d*0.9,13.9,z), E(x+d*1.9,14.4,z), E(x+d*1.7,15.3,z), 0.3, S.vang) end
	local function luoi(p, m, d) local cx, cy = 0, 0 for _, q in p do cx += q[1]/#p cy += q[2]/#p end for i = 1, #p do local a, b = p[i], p[i%#p+1] for f = -1, 1, 2 do t(E(x+cx,cy,z+f*d), E(x+a[1],a[2],z), E(x+b[1],b[2],z), 0.07, m) end end end
	luoi({{0,14},{0.6,14},{1.5,15.4},{1.9,17.4},{1.5,19.6},{0.3,21.6},{-0.3,19},{-0.5,16}}, C3(112,108,98), 0.24) luoi({{0,14.2},{0.35,14.4},{0.7,16.4},{0.55,18.8},{0.1,20.4},{-0.15,18}}, S.vang2, 0.36)
	luoi({{-0.4,14},{-2.1,14.6},{-2.7,16.2},{-1.7,15.5},{-0.4,15}}, C3(112,108,98), 0.24)
	-- dải vải buộc
	for i = 0, 2 do t(E(x+0.2,12.6,z), E(x+0.4,12.1,z+0.2), E(x+0.5+i*0.4,8.6+i*1.1,z+0.7-i*0.3), 0.08, S.vai, FB) end
end
local function HIEPSI()
	local g, E, n, t, k = GIAP(CF(3,0.17,-62)*G(0,176,0), 0.325, {ten="HiepSi", c=8, nep=0.6, khan=C3(64,48,42), kl=C3(128,126,120), kl2=C3(88,87,86), vg=C3(104,88,58), vai=C3(80,56,47), vai2=C3(74,62,54), truoc=1, vaito=-1, cui=0, lech=0.5,
		ku={[1]={3.4,9.3,0.2},[-1]={-3.3,9.2,0.1}}, tay={[1]={3.8,6.9,-1.2},[-1]={-3.6,7.4,-1.7}}, ao={7,12,10.4,1.5,1.6}})
	local a, b = E(3.8,6.7,-1.9), E(4.8,0.6,-6.4) n(a, b, {0.85,0.2}, C3(150,150,146)) n(a, a:Lerp(b,0.8), {0.25,0.3}, S.thep) n(E(3.6,7.8,-1.1), a, 0.4, S.da, M.Leather) n(E(2.8,6.7,-2.1), E(4.8,6.7,-1.8), 0.4, S.thep2)
end
---------------------------------------------------------------- kệ vật phẩm
local function VATPHAM()
	local g, B = NHOM("VatPham"), CF(78,0,-70)
	local function k(sx,sy,sz,x,y,z,c,vl,r,o) return P(g, V(sx,sy,sz), B*CF(x,y,z)*(r or CF()), c, vl, o) end
	local function E(x,y,z) return (B*CF(x,y,z)).Position end
	k(27,0.9,11,0,0.35,0.5,S.chan,LM) k(24,1,8.6,0,1.2,1,S.nga,LM) k(20,1.8,5.6,0,2.5,2,S.tuong,LM) k(20.8,0.5,6.4,0,3.6,2,S.sang,LM) for i = -3, 3 do k(0.5,1.5,0.3,i*3,2.5,-0.9,S.sang,LM) if i < 3 then CUNG(g, B*CF(i*3+1.5,2.7,-0.88), 1, 0.7, 0.22, 0.2, 3, S.nga, LM) end end
	-- vách sau gãy có hai ô vòm mù, vải xanh rủ
	for i = -1, 1 do CUASO(g, B*CF(i*7,1.6,6.2), 7, ({12,14,8.4})[i+2], 1.4, {w=2.2,be=3,chan=({7,8,4.4})[i+2],vuon=3.4,k=0.5,ho=i==1 and 3 or 1,n=6,den=true,mden=S.bong}) end
	for _, q in {{-7,13.6},{0,15.6},{7,10}} do for j = -1, 1 do local h = R(0.8,1.3) if R(0,1) > 0.12 then k(2.1,h,1.7,q[1]+j*2.28,q[2]+h/2-0.08,6.2,S.nga,LM,G(R(-1,1),R(-6,6),0)) if q[1] == 0 and j == 1 then k(1.7,1,1.5,q[1]+j*2.2,q[2]+h+0.4,6.2,S.nga,LM,G(0,14,0)) end end end end
	local V0 = {} for i = 0, 6 do V0[i] = {} for j = 0, 6 do V0[i][j] = E(-3+j*0.95+(i==6 and 0.2 or 0), 12-i*1.35+(i==6 and ({0,0.9,0.2,1.2,0.4,0.8,0})[j+1] or 0)-sin(j/6*pi)*(i==0 and 0.5 or 0.35), 5-(j%2==0 and 0.42 or 0)-i*0.03) end end
	for i = 0, 5 do for j = 0, 5 do local m = j%2==0 and S.vai or S.vai2 TRI(g, V0[i][j], V0[i][j+1], V0[i+1][j], 0.1, m, FB) TRI(g, V0[i][j+1], V0[i+1][j+1], V0[i+1][j], 0.1, m, FB) end end
	k(7,0.3,0.3,-0.1,12.1,4.8,S.vang2,ME)
	local y = 3.86
	-- đại kiếm cắm vào bệ
	local K = B*CF(0,y,0.6)*G(-5,0,4) local function kk(sx,sy,sz,x,yy,z,c,vl,r) return P(g, V(sx,sy,sz), K*CF(x,yy,z)*(r or CF()), c, vl or ME) end local st = C3(120,120,114)
	for s = -1, 1, 2 do for f = -1, 1, 2 do TRI(g, (K*CF(0,-0.6,f*0.16)).Position, (K*CF(0,6.4,f*0.16)).Position, (K*CF(s*0.68,6.4,0)).Position, 0.05, st, ME) TRI(g, (K*CF(0,-0.6,f*0.16)).Position, (K*CF(s*0.68,6.4,0)).Position, (K*CF(s*0.5,-0.6,0)).Position, 0.05, st, ME) end
		THANH(g, (K*CF(0,6.7,0)).Position, (K*CF(s*1.7,7.2,0)).Position, {0.5,0.42}, S.vang, ME) THANH(g, (K*CF(s*1.6,7.15,0)).Position, (K*CF(s*2.05,6.5,0)).Position, {0.42,0.34}, S.vang2, ME) kk(0.5,0.5,0.5,s*2.05,6.4,0,S.vang2,ME,G(45,0,45)) end
	kk(0.26,4.4,0.4,0,4.1,0,S.vang2) kk(1,0.9,0.7,0,6.8,0,S.vang2) kk(0.5,0.5,0.8,0,6.8,0,S.dong,ME,G(0,0,45)) COT(g, K*CF(0,7.2,0), 0.42, 2.2, S.da, M.Leather) for i = 0, 4 do COT(g, K*CF(0,7.35+i*0.42,0)*G(6,0,0), 0.5, 0.12, S.vang2, ME) end P(g, V(0.85,0.85,0.85), K*CF(0,9.75,0), S.vang2, ME, {hinh="Ball"}) VANH(g, K*CF(0,9.75,0), 0.5, 0.2, 0.34, 10, S.vang, ME) for s = -1, 1, 2 do THANH(g, (K*CF(s*0.5,0,0)).Position, (K*CF(s*0.68,6.4,0)).Position, {0.1,0.13}, C3(188,182,166), ME) for i = 0, 2 do kk(0.34,0.1,0.5,0,1.6+i*1.5,0,S.vang,ME,G(0,0,s*38)) end end
	-- khiên diều
	local X = B*CF(5.1,y+2.55,1.6)*G(16,12,0) local kh = {{-1.5,2.2},{0,2.7},{1.5,2.2},{1.65,0.6},{1.05,-1.4},{0,-2.9},{-1.05,-1.4},{-1.65,0.6}}
	for i = 1, 8 do local a, b = kh[i], kh[i%8+1] TRI(g, (X*CF(0,0.3,-0.5)).Position, (X*CF(a[1],a[2],0)).Position, (X*CF(b[1],b[2],0)).Position, 0.12, i%2==0 and S.vai or S.vai2, ME) THANH(g, (X*CF(a[1],a[2],-0.03)).Position, (X*CF(b[1],b[2],-0.03)).Position, {0.34,0.26}, S.vang2, ME) P(g, V(0.24,0.24,0.24), X*CF(a[1],a[2],-0.2)*G(45,0,45), S.vang, ME) THANH(g, (X*CF(0,0.3,-0.58)).Position, (X*CF(a[1]*0.92,a[2]*0.92,-0.12)).Position, {0.13,0.12}, S.vang2, ME) end
	P(g, V(0.75,0.75,0.4), X*CF(0,0.3,-0.6)*G(0,0,45), S.vang, ME)
	-- rương
	local Q = B*CF(-5.6,y,1.4)*G(0,-14,0) local function q(sx,sy,sz,x,yy,z,c,vl,r) return P(g, V(sx,sy,sz), Q*CF(x,yy,z)*(r or CF()), c, vl or ME) end
	for i = 0, 3 do q(4.2,0.46,2.6,0,0.3+i*0.48,0,DO(S.go,0.92+i%2*0.1),WP) end for i = 0, 5 do local a = -75+i*30 P(g, V(4.2,0.72,0.2), Q*CF(0,2.05,0)*G(a,0,0)*CF(0,0,-1.28)*G(0,0,0), DO(S.go,0.9+i%2*0.12), WP) end
	for _, x in {-2,-0.75,0.75,2} do q(0.32,2.05,2.78,x,1.02,0,S.vang2) for i = 0, 5 do P(g, V(0.34,0.78,0.16), Q*CF(x,2.05,0)*G(-75+i*30,0,0)*CF(0,0,-1.4), S.vang2, ME) end end
	q(4.4,0.24,2.8,0,2.05,0,S.vang2) q(4.4,0.3,2.8,0,0.12,0,S.thep2) q(0.95,1.1,0.3,0,1.8,-1.5,S.vang) q(0.2,0.45,0.1,0,1.7,-1.68,S.toi,M.Slate) for s = -1, 1, 2 do VANH(g, Q*CF(s*2.25,1.2,0)*G(0,90,0), 0.42, 0.14, 0.14, 8, S.thep2, ME) end
	-- đèn lồng
	local N = B*CF(-2.3,y,-0.3)*G(0,20,0) local function l(sx,sy,sz,x,yy,z,c,vl,r) return P(g, V(sx,sy,sz), N*CF(x,yy,z)*(r or CF()), c, vl or ME) end
	l(1.3,0.24,1.3,0,0.12,0,S.vang2) l(1.05,0.2,1.05,0,0.32,0,S.dong2) for a = -1, 1, 2 do for b = -1, 1, 2 do l(0.14,1.7,0.14,a*0.46,1.2,b*0.46,S.dong2) end end for i = 0, 3 do CUNG(g, N*G(0,90*i,0)*CF(0,1.5,-0.46), 0.36, 0.45, 0.1, 0.1, 3, S.vang2, ME) end
	THAP4(g, N*CF(0,2.1,0), 1.35, 0.95, S.dong, M.Concrete) l(1.35,0.16,1.35,0,2.05,0,S.vang2) VANH(g, N*CF(0,3.3,0), 0.32, 0.1, 0.1, 8, S.vang2, ME) COT(g, N*CF(0,0.4,0), 0.42, 0.5, C3(196,176,138), MB) CHOP(g, N*CF(0,1.05,0), 0.17, 0.62, 6, 0.05, C3(176,96,42), M.Neon) local fl = l(0.1,0.1,0.1,0,1,0,S.sang,LM) DEN(fl, C3(255,190,124), 10, 0.75)
	-- bình thuốc
	local b = B*CF(2.5,y,-0.5) P(g, V(1.35,1.35,1.35), b*CF(0,0.78,0), C3(120,72,30), M.Glass, {hinh="Ball",trong=0.12}) COT(g, b*CF(0,1.3,0), 0.42, 0.85, C3(92,104,96), M.Glass, {trong=0.25}) COT(g, b*CF(0,2.1,0), 0.52, 0.3, S.go2, WD) COT(g, b*CF(0,1.5,0), 0.62, 0.16, S.vang2, ME) COT(g, b, 0.95, 0.18, S.vang2, ME)
	for i = 0, 4 do for j = 0, 3 do local a1, a2 = rad(-62+j*31), rad(-31+j*31) local F = b*CF(0,0.78,0)*G(0,72*i+36,0) THANH(g, (F*CF(0,sin(a1)*0.72,-cos(a1)*0.72)).Position, (F*CF(0,sin(a2)*0.72,-cos(a2)*0.72)).Position, {0.11,0.09}, S.vang2, ME) end end
	-- chuông thánh tích
	local U = B*CF(8.3,y,1) LOFT(g, {VONG(U,0.35,1.25,1.25,12), VONG(U,0.75,1.05,1.05,12), VONG(U,1.8,0.8,0.8,12), VONG(U,2.3,0.55,0.55,12), VONG(U,2.5,0.12,0.12,12)}, 0.1, S.dong, M.Concrete) VANH(g, U*CF(0,0.4,0)*G(90,0,0), 1.24, 0.16, 0.26, 12, S.vang2, ME) VANH(g, U*CF(0,1.5,0)*G(90,0,0), 0.9, 0.1, 0.14, 12, S.vang2, ME) VANH(g, U*CF(0,2.85,0), 0.34, 0.14, 0.18, 8, S.vang, ME) COT(g, U, 2.1, 0.25, S.go2, WD)
	-- thùng, hòm gỗ dưới nền
	local W0 = B*CF(-10.4,1.7,-1.4) for i = 0, 11 do local F = W0*G(0,30*i,0) for j = -1, 1 do P(g, V(j==0 and 0.92 or 0.86,1.5,0.18), F*CF(0,1.95+j*1.38,-(j==0 and 1.62 or 1.5))*G(j*11,0,0), DO(S.go,0.9+i%3*0.07), WP) end end
	for _, h in {{0.3,2.95},{1.15,3.36},{2.6,3.36},{3.45,2.95}} do COT(g, W0*CF(0,h[1],0), h[2]+0.12, 0.26, S.thep2, ME) end COT(g, W0*CF(0,0.1,0), 2.9, 3.86, DO(S.go,1.25), WP)
	local Z = B*CF(10.6,0.8,-3)*G(0,17,0) P(g, V(2.7,2.7,2.7), Z*CF(0,1.5,0), S.go2, WP) for f = 0, 3 do local F = Z*G(0,90*f,0) for i = 0, 3 do P(g, V(0.62,2.4,0.16), F*CF(-0.99+i*0.66,1.5,-1.38), DO(S.go,0.94+i%2*0.1), WD) end THANH(g, (F*CF(-1.1,0.5,-1.5)).Position, (F*CF(1.1,2.5,-1.5)).Position, {0.14,0.4}, S.go2, WD) P(g, V(2.98,0.42,0.3), F*CF(0,0.3,-1.42), S.go2, WD) P(g, V(2.98,0.42,0.3), F*CF(0,2.75,-1.42), S.go2, WD) P(g, V(0.45,3,0.45), F*CF(1.4,1.5,-1.4), S.thep2, ME) for _, y in {0.35,2.7} do P(g, V(0.16,0.16,0.16), F*CF(1.4,y,-1.64)*G(45,45,0), S.thep, ME) end end
	P(g, V(2.9,0.16,2.9), Z*CF(0,2.93,0), S.go, WP) DATANG(g, 90, -67, 3, 6, 1.1) DATANG(g, 66, -64, 3, 7, 1.2)
end
---------------------------------------------------------------- phía xa, cỏ, lá, khí trời
local function XA()
	local g = NHOM("Xa") local o = {bong=false} local function th(x, z, w, h, ch, gay) local m, b = S.tuong, 0
		for i, q in {{1,0.5},{0.8,0.8},{0.6,1}} do local W0, y1 = w*q[1], h*q[2] if gay and i == 3 then P(g, V(W0*0.5,h*0.18,W0), CF(x-W0*0.25,y1-h*0.13,z), m, LM, {lop="WedgePart",bong=false}) break end
			P(g, V(W0,y1-b+6,W0), CF(x,(y1+b-6)/2,z), m, LM, o) P(g, V(W0*1.14,w*0.07,W0*1.14), CF(x,y1,z), S.nga, LM, o)
			for f = 0, 1 do for s = -1, 1, 2 do P(g, V(W0*0.13,(y1-b)*0.66,W0*1.03), CF(x,(y1+b)/2,z)*G(0,f*90,0)*CF(s*W0*0.2,0,0), S.toi, M.Slate, o) end end
			for a = -1, 1, 2 do for c = -1, 1, 2 do local X = CF(x+a*W0*0.5,0,z+c*W0*0.5) P(g, V(W0*0.2,y1-b+w*0.2,W0*0.2), X*CF(0,(y1+b)/2,0), S.nga, LM, o) THAP4(g, X*CF(0,y1+w*0.1,0), W0*0.24, w*0.75, S.nga, LM) end end
			b = y1 end
		if not gay then CHOP(g, CF(x,h,z), w*0.36, ch, 6, 0.8, S.dong, M.Concrete) end end
	for _, q in {{-126,300,22,128,70},{-158,318,17,96,50},{-98,322,15,84,46},{-196,352,24,130,20,true},{-232,360,17,92,44},{132,342,23,140,74},{166,360,17,92,46},{206,396,26,120,20,true},{98,360,15,86,44},{-56,396,18,128,58},{64,420,20,136,66}} do th(table.unpack(q)) end
	for _, q in {{-158,340,110,34},{160,380,100,32}} do for i = 0, 7 do local w = q[3]/8 local x = q[1]+(i-3.5)*w P(g, V(w+0.1,q[4],14), CF(x,q[4]*0.4,q[2]), S.tuong, LM, o) P(g, V(2.6,q[4]*1.2,18), CF(x-w/2,q[4]*0.45,q[2]), S.nga, LM, o) THAP4(g, CF(x-w/2,q[4]*1.05,q[2]-7), 3.2, 11, S.nga, LM) P(g, V(w*0.35,q[4]*0.6,14.4), CF(x,q[4]*0.42,q[2]), S.toi, M.Slate, o) end
	end
	for i = 0, 4 do P(g, V(7,66,9), CF(-268-i*28,29,350), S.tuong, LM, o) CUNG(g, CF(-282-i*28,44,350), 10.6, 13, 4, 7, 3, S.tuong, LM, o) P(g, V(28,7,10), CF(-282-i*28,64,350), S.tuong, LM, o) end
end
local function VAICO(g, cf, w, h, nx, ny, mau) local q = {} for i = 0, ny do q[i] = {} for j = 0, nx do local rach = i == ny and ({0,0.9,0.3,1.3,0.2,0.7,0})[j%7+1]*h/ny*0.8 or 0
	q[i][j] = (cf*CF((j/nx-0.5)*w*(1-0.1*i/ny),-h*i/ny+rach,(j%2==0 and -0.32 or 0)-0.15*sin(i*0.9))).Position end end
	for i = 0, ny-1 do for j = 0, nx-1 do local m = DO(mau,(j%2==0 and 1 or 0.86)*(1-0.12*i/ny)) TRI(g, q[i][j], q[i][j+1], q[i+1][j], 0.08, m, FB) TRI(g, q[i][j+1], q[i+1][j+1], q[i+1][j], 0.08, m, FB) end end
	P(g, V(w+0.8,0.3,0.3), cf*CF(0,0.1,0), S.vang2, ME) for s = -1, 1, 2 do P(g, V(0.45,0.45,0.45), cf*CF(s*(w/2+0.4),0.1,0)*G(45,0,45), S.vang, ME) end end
local function LEO(g, cf, w, h, n) local mau = {C3(104,96,54),C3(126,92,48),C3(88,82,48),C3(140,100,50)} -- cf: chân tường, -Z ra ngoài
	for d = 1, n do local x, y, p = R(-w/2,w/2), 0, nil local cao = R(h*0.4,h) while y < cao do local q = (cf*CF(x,y,-0.08)).Position if p then THANH(g, p, q, {0.16,0.14}, S.go2, WD, {va=false}) end p = q
		for k = 1, 11 do local z = R(0.4,0.85) P(g, V(0.07,z,z*0.85), cf*CF(x+R(-1,1),y+R(-0.8,0.8),-0.14-R(0,0.16))*G(R(-35,20),90+R(-25,25),R(0,360)), DO(mau[(k+d)%4+1],R(0.85,1.1)), M.Sand, {lop="WedgePart",va=false}) end
		x = math.clamp(x+R(-0.9,0.9),-w/2,w/2) y += R(1,1.7) end end end
local function TRANGTRI() local g = NHOM("Deo")
	VAICO(g, CF(26,33.6,56.6), 3.4, 19, 6, 7, S.vai) 
	LEO(g, CF(-32.6,14,54.6), 1.6, 17, 3) LEO(g, CF(-32.6,7.2,53.4), 1.6, 7, 3) LEO(g, CF(-25,7.2,56.7), 2.4, 4, 2) LEO(g, CF(34.6,7.2,53), 1.6, 7, 3) LEO(g, CF(34.6,14,54.2), 1.6, 12, 2) LEO(g, CF(-37.5,2.8,-24.1), 2.6, 15, 4) LEO(g, CF(-35.9,2.8,-20)*G(0,-90,0), 5, 13, 4)
	LEO(g, CF(48.4,2.6,-15)*G(0,90,0), 3, 9, 3) LEO(g, CF(48.4,2.6,14)*G(0,90,0), 4, 20, 5) LEO(g, CF(0,0,51.9)*CF(-30,0,0), 22, 6, 9) LEO(g, CF(30,0,51.9), 20, 6, 8)
	for _, q in {{0,24,80,0.45},{0,20,100,0.6}} do local p = P(nil, V(1,1,1), CF(q[1],q[2],q[3]), S.nga, M.Slate, {trong=1,va=false,bong=false}) DEN(p, C3(255,214,168), 34, q[4]) end
	-- vệt nước cũ dưới gờ tường
	for _, q in {{0,36,57.9,26,20},{26,34.6,57.95,17,20},{26,60.4,58.4,16,20},{-25,32.6,57.95,15,18},{0,74,62.75,27,20}} do for i = 1, q[5] do local h = R(1.2,6) P(g, V(R(0.3,1.1),h,0.05), CF(q[1]+R(-q[4]/2,q[4]/2),q[2]-h/2-0.3,q[3]), S.bong, LM, {trong=0.62,va=false,bong=false}) end end
end
local function CODAI()
	local g = NHOM("Co") local r = RaycastParams.new() r.FilterDescendantsInstances = {T} r.FilterType = Enum.RaycastFilterType.Include
	local function mat(x, z) local h = W:Raycast(V(x,60,z), V(0,-90,0), r) return h and h.Position.Y or 0 end
	local mau = {S.co, C3(128,116,70), C3(92,86,54), C3(140,122,76)}
	local n = 0 for _ = 1, 900 do if n >= 120 then break end local x, z = R(-70,98), R(-108,40)
		local trong = math.abs(x) < 33 and z > -32 or math.abs(x) < 8.6 or (x < -33 and x > -63 and z > -28 and z < 6) or (x > 62 and x < 94 and z > -78 and z < -61) or math.abs(x-49) < 4 and math.abs(z) < 32
		if not trong then n += 1 local y = mat(x,z) local a0 = R(0,360) for i = 1, 5 do local h = R(1,2.7) P(g, V(0.06,h,0.3), CF(x+R(-0.7,0.7),y-0.15,z+R(-0.7,0.7))*G(0,a0+i*72,0)*G(R(8,30),0,0)*CF(0,h/2,0), mau[(n+i)%4+1], M.Grass, {lop="WedgePart",va=false,bong=false}) end end end
	-- cỏ mọc theo khe sân, rìa sân
	for i = 1, 45 do local s = i%2==0 and 1 or -1 local x, z = s*R(29,35), R(-32,34) if i%3==0 then x, z = R(-31,31), -33+R(-1.5,1.5) end for j = 1, 4 do local h = R(0.7,1.7) P(g, V(0.06,h,0.26), CF(x+R(-0.5,0.5),0,z+R(-0.5,0.5))*G(0,j*90+R(0,60),0)*G(R(8,30),0,0)*CF(0,h/2,0), mau[(i+j)%4+1], M.Grass, {lop="WedgePart",va=false,bong=false}) end end
	for _, q in {{-84,-62,20},{-104,18,25},{-74,74,22},{-128,-22,18},{112,-8,24},{128,52,26},{74,96,20},{-60,-98,17},{150,-60,22},{-150,70,24},{96,34,17}} do CAYNHO(q[1], mat(q[1],q[2]), q[2], q[3]) end
	for i = 1, 90 do local x, z = (i%2==0 and 1 or -1)*(i%5==0 and R(4.8,8) or R(8,8.6)), R(-108,-36) for j = 1, 5 do local h = R(0.4,1.25) P(g, V(0.06,h,0.22), CF(x+R(-0.4,0.4),-0.05,z+R(-0.4,0.4))*G(0,j*72+R(0,50),0)*G(R(8,34),0,0)*CF(0,h/2,0), mau[(i+j)%4+1], M.Grass, {lop="WedgePart",va=false,bong=false}) end end
	for i = 1, 190 do local s = i%2==0 and 1 or -1 local x, z = i%4==0 and R(-8,8) or s*R(5.5,10), i%3==0 and R(-34,-28) or R(-75,-34) if i%3==0 then x = R(-10,33) end P(g, V(0.05,R(0.3,0.6),R(0.3,0.55)), CF(x,math.abs(x) < 8.4 and 0.25 or z > -32 and 0.25 or 0.12,z)*G(R(-14,14),R(0,360),90+R(-14,14)), LAMAU[i%5+1], M.Sand, {lop="WedgePart",va=false,bong=false}) end
	-- lá rụng
	local la = {S.ho,S.ho2,S.ho3} for i = 1, 170 do local a, d = R(0,2*pi), 30*math.sqrt(R(0,1)) local x, z = 26+cos(a)*d, -36+sin(a)*d if i > 130 then x, z = R(-30,30), R(20,35.5) end
		local san = (math.abs(x) < 8 and z < -33) or (math.abs(x) < 33 and z > -31) P(g, V(0.05,R(0.35,0.7),R(0.3,0.55)), CF(x,(san and 0.24 or mat(x,z)+0.1),z)*G(0,R(0,360),90+R(-9,9)), la[i%3+1], M.Sand, {lop="WedgePart",va=false,bong=false}) end
	for i = 1, 34 do local a, d = R(0,2*pi), R(62,190) local x, z = cos(a)*d, -20+sin(a)*d if math.abs(x) > 46 or z < -118 or z > 130 then local y, k = mat(x,z), R(2,6.5) if not (x > 52 and x < 104 and z > -98 and z < -48) then local B, vs, n = CF(x,y-0.8,z)*G(R(-14,14),R(0,360),R(-14,14)), {}, 7
		for t, q in {{0,1.15},{0.45,1.05},{0.8,0.78},{0.98,0.45},{1.03,0.03}} do vs[t] = {} for j = 1, n do local a = 2*pi*j/n local rr = k*0.6*q[2]*R(0.82,1.2) vs[t][j] = (B*CF(cos(a)*rr*1.25,k*0.72*q[1]*R(0.92,1.08),sin(a)*rr)).Position end end LOFT(g, vs, 0.2, DO(S.chan,R(0.85,1)), M.Rock) end end end
	for i = 1, 22 do local x, z = (i%2==0 and -1 or 1)*R(13,30)-(i%2==0 and 2 or -4), R(-112,-70) if x < 58 then local y, h = mat(x,z), R(2.2,4) local cf = CF(x,y-0.3,z)*G(R(-9,9),R(-16,16),R(-8,8)) P(g, V(1.7,h,0.45), cf*CF(0,h/2,0), DO(S.tuong,R(0.88,1)), LM) if i%3 > 0 then TAMG(g, cf*CF(0,h,0), 0.85, 1.1, 0.45, DO(S.tuong,0.94), LM) else P(g, V(0.45,1.8,0.45), cf*CF(0,h+0.8,0), S.nga, LM) P(g, V(1.5,0.4,0.42), cf*CF(0,h+1,0), S.nga, LM) end P(g, V(2.5,0.5,1.3), cf*CF(0,0.25,0), S.chan, LM) end end
	for _, q in {{88,10,30,16},{104,-18,-20,12},{-88,-40,14,14},{-94,24,70,18},{74,52,10,20}} do local y = mat(q[1],q[2]) for i = 0, 5 do local h = R(2,9)*(i%3==0 and 1.2 or 0.7) P(g, V(q[4]/6+0.05,h+4,1.8), CF(q[1],y,q[2])*G(0,q[3],0)*CF((i-2.5)*q[4]/6,h/2-2,0), S.tuong, LM) P(g, V(q[4]/6*0.8,0.8,1.5), CF(q[1],y,q[2])*G(0,q[3],0)*CF((i-2.5)*q[4]/6,h+0.3,0)*G(0,R(-8,8),R(-3,3)), S.nga, LM) end DATANG(g, q[1], q[2], 0, 0, 1) end
	DATANG(g, -13, -60, 3, 6, 1.2) DATANG(g, 14, -78, 3, 7, 1.5) DATANG(g, -27, 30, 4, 8, 1.8) DATANG(g, -29, 45, 4, 12, 2.4) DATANG(g, 31, 44, 3, 6, 1.6)
	-- cột gãy khung cận cảnh
	for _, q in {{13.5,-54,7}} do if q[3] > 0 then P(g, V(3.4,1.6,3.4), CF(q[1],0.6,q[2]), S.chan, LM) P(g, V(2.8,0.5,2.8), CF(q[1],1.6,q[2]), S.sang, LM) COT(g, CF(q[1],1.8,q[2]), 1.9, q[3], S.nga, LM) for i = 0, 11 do P(g, V(0.26,q[3],0.16), CF(q[1],1.8+q[3]/2,q[2])*G(0,30*i,0)*CF(0,0,-0.95), S.sang, LM) end P(g, V(1.5,0.8,1.4), CF(q[1],2+q[3],q[2])*G(12,20,10), S.nga, LM) end end
end
local function KHITROI()
	TRANGSANG({LightingStyle = Enum.LightingStyle.Realistic, PrioritizeLightingQuality = true, GlobalShadows = true, ShadowSoftness = 0.12, Brightness = 4.4, Ambient = C3(54,54,58), OutdoorAmbient = C3(86,88,95), EnvironmentDiffuseScale = 0.55, EnvironmentSpecularScale = 0.45, ExposureCompensation = -0.05, ColorShift_Top = C3(70,38,6), FogColor = C3(176,160,134)})
	local muon, tot, a, b = V(0.86,0.38,-0.4).Unit, -2, 16, 0
	for t = 5, 19, 0.2 do for l = -85, 85, 5 do L.ClockTime = t L.GeographicLatitude = l local d = L:GetSunDirection():Dot(muon) if d > tot then tot, a, b = d, t, l end end end
	L.ClockTime, L.GeographicLatitude = a, b print("nắng", a, b, tot, L:GetSunDirection())
	local tr = "rbxasset://textures/AvatarEditorImages/LightPixel.png" HIEUUNG("Sky", {SkyboxBk=tr,SkyboxDn=tr,SkyboxFt=tr,SkyboxLf=tr,SkyboxRt=tr,SkyboxUp=tr,SunAngularSize = 14, StarCount = 0})
	HIEUUNG("Atmosphere", {Density = 0.36, Offset = 0.02, Color = C3(178,168,152), Decay = C3(140,113,86), Glare = 0.2, Haze = 2.3})
	HIEUUNG("ColorCorrectionEffect", {Saturation = 0.02, Contrast = 0.24, Brightness = -0.04, TintColor = C3(255,245,231)}) HIEUUNG("BloomEffect", {Intensity = 0.25, Size = 22, Threshold = 1.5}) HIEUUNG("SunRaysEffect", {Intensity = 0.09, Spread = 0.7})
	HIEUUNG("Clouds", {Cover = 0.7, Density = 0.6, Color = C3(168,154,138)}, T)
	local function hat(x, y, z, sx, sy, sz, t) local p = P(nil, V(sx,sy,sz), CF(x,y,z), S.nga, M.Slate, {trong=1,va=false,bong=false}) HIEUUNG("ParticleEmitter", t, p) end
	local N = NumberSequence.new local Kp = NumberSequenceKeypoint.new
	local mo = {Texture="rbxasset://textures/particles/smoke_main.dds", Rate=5, Lifetime=NumberRange.new(9,14), Speed=NumberRange.new(0.3,0.9), Size=N(13,20), Rotation=NumberRange.new(0,360), RotSpeed=NumberRange.new(-4,4), Color=ColorSequence.new(C3(206,190,160)), Transparency=N({Kp(0,1),Kp(0.4,0.93),Kp(1,1)}), LightInfluence=0.6, SpreadAngle=Vector2.new(60,60)}
	hat(0,9,58,50,4,8,mo) hat(0,3,120,120,6,20,mo) hat(-30,2,34,30,3,14,mo) hat(45,2,20,20,3,40,mo)
	local bui = {Texture="rbxasset://textures/particles/sparkles_main.dds", Rate=26, Lifetime=NumberRange.new(6,11), Speed=NumberRange.new(0.2,0.8), Size=N(0.09,0.14), Color=ColorSequence.new(C3(238,206,150)), Transparency=N({Kp(0,1),Kp(0.3,0.35),Kp(1,1)}), LightEmission=0.4, SpreadAngle=Vector2.new(180,180)}
	hat(4,8,-50,40,14,40,bui) hat(8,9,8,40,14,30,bui)
	hat(22,30,-34,34,4,30,{Texture="rbxasset://textures/particles/SquareParticle.png", Rate=7, Lifetime=NumberRange.new(11,14), Speed=NumberRange.new(1.8,2.8), EmissionDirection=Enum.NormalId.Bottom, Size=N(0.2,0.24), Squash=N(0.6,0.6), Rotation=NumberRange.new(0,360), RotSpeed=NumberRange.new(-90,90), Acceleration=V(-0.25,0,0.1), Color=ColorSequence.new(C3(170,116,50)), LightInfluence=1, SpreadAngle=Vector2.new(24,24)})
end
KHO.Parent = W
for _, q in {{"đất",LAMDAT},{"nền",LATNEN},{"tháp cao",THAPCAO},{"tháp vỡ",THAPVO},{"cổng",CONG},{"nhà",NHA},{"tường",TUONGGAY},{"tượng",TUONGLON},{"cây",CAY},{"trùm",TRUM},{"hiệp sĩ",HIEPSI},{"vật",VATPHAM},{"xa",XA},{"treo",TRANGTRI},{"cỏ",CODAI},{"trời",KHITROI}} do
	NGAU = Random.new(#q[1]*37+5) local n0, t0 = dem, os.clock() local ok, e = pcall(q[2]) print(q[1], dem-n0, math.floor((os.clock()-t0)*100)/100, ok and "" or e) task.wait() end
local t1 = os.clock()
for _, q in {{"ThapCao",11},{"ThapVo",11},{"Cong",9},{"Long",13},{"Nha",9},{"TuongGay",10},{"Tuong",30},{"Cay",12},{"La",9},{"CayXa",60},{"LaXa",60},{"Trum",30},{"HiepSi",30},{"VatPham",3.4},{"Xa",60},{"Co",14},{"Nen",8},{"Deo",12}} do for _, m in KHO:GetDescendants() do if m:IsA("Model") and m.Name == q[1] then GOP(m, q[2], 45) end end end
for _, q in {{0,0},{0,-90},{78,-75}} do local h = T and W:Raycast(V(q[1],0.9,q[2]-29.9),V(0,-20,0)) print("đất",h and h.Position.Y, h and h.Instance.Name) end
while CHO > 0 and os.clock()-t1 < 50 do task.wait(0.2) end print("gộp", GOPOK, GOPHONG, "còn", CHO, os.clock()-t1)
local DEM, SANG = 0, 0 for _, x in KHO:GetDescendants() do if x:IsA("BasePart") then x.Locked = true DEM += 1 elseif x:IsA("Light") then SANG += 1 end end
if true then return "khối "..DEM.." đèn "..SANG.."\n"..table.concat(LOG,"\n") end
