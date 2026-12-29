-- Đồ nghề vẽ quái và boss Map 3, chép từ tools/map2 rồi thêm bảng màu đầm, rong, hà, trai, dây, lưới và bộ dò khối lơ lửng. Không chạy một mình: phần khác nạp bằng "--@nap quai-do-nghe.luau".
-- Khác Map 1: thân, chân, sừng là khối lồi nhiều cạnh gọt bằng CSG ("khối mẹ", cất sẵn ở ServerStorage.KhoiMe) rồi bóp theo cỡ, không ráp từ hộp.
local SS = game:GetService("ServerStorage") local cos, sin, rad, pi, abs = math.cos, math.sin, math.rad, math.pi, math.abs
local FB, ME, WD, LE, SL, BA, NE = M.Plaster, M.Metal, M.Wood, M.Leather, M.Slate, M.Basalt, M.Neon
local function G(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end
local function DO(c, k) return Color3.new(math.clamp(c.R*k,0,1), math.clamp(c.G*k,0,1), math.clamp(c.B*k,0,1)) end
local function P(cha, s, cf, mau, vl, o) o = o or {} local p = Instance.new(o.lop or "Part") p.Anchored, p.Size, p.CFrame, p.Color, p.Material = true, s, cf, mau, vl or SL p.TopSurface, p.BottomSurface = 0, 0 p.CanCollide, p.CanQuery, p.CanTouch = false, false, false p.Parent = cha return p end
--@chep ../mau-d/C.luau | local function TRI( | local function LOFT(
--@chep ../mau-d/lai.luau | local function PAN( | local function LOFTN(
-- màu: gỗ cháy, vỏ cây, tro, xương, da thuộc, vải, sắt. LUA là than trên người quái: chọn tối vì Neon hiện sáng hơn nhiều
local CHAY, CHAY2, VO1, VO2, TRO1, TRO2 = C3(58,51,47), C3(78,68,61), C3(98,84,72), C3(118,104,90), C3(120,114,107), C3(150,143,133)
local XUONG, XUONG2, XUONG3, LUA, LUA2, TOI = C3(196,184,156), C3(166,153,127), C3(128,115,95), C3(126,82,50), C3(96,56,32), C3(20,18,18)
local DA1, DA2, DA3, REU, REU2, DO1, DO2 = C3(92,70,52), C3(70,54,42), C3(112,88,66), C3(80,77,57), C3(61,61,48), C3(96,32,34), C3(66,26,29)
local SAT, SAT2, THEP, DONG, DAY = C3(74,71,68), C3(54,52,51), C3(142,136,126), C3(146,106,62), C3(110,95,74)

-- màu riêng của đầm: đồng xỉn, rong, trai, gỗ mục, da ngâm nước, vải ướt, buồm, bùn. DEN là đèn tang lục nhợt (không phải xanh ấn)
local XIN, XIN2, XIN3, DONGC, DONGT = C3(86,116,102), C3(62,88,78), C3(120,146,128), C3(128,104,70), C3(88,74,54)
local RO1, RO2, RO3, RO4 = C3(66,80,48), C3(46,58,38), C3(98,108,64), C3(82,88,52)
local TRAI1, TRAI2, TRAI3 = C3(52,56,68), C3(78,82,94), C3(150,150,144)
local GO1, GO2, GO3, GO4 = C3(88,76,60), C3(64,55,45), C3(116,102,82), C3(144,130,106)
local DX1, DX2, DX3 = C3(150,156,142), C3(118,128,116), C3(88,98,92)
local VU1, VU2, VU3, BUOM1, BUOM2, BUOM3 = C3(74,82,80), C3(54,61,62), C3(98,104,98), C3(156,144,118), C3(130,119,97), C3(100,92,77)
local BUN1, BUN2, BUN3, SAY1, SAY2, SAY3, THUNGD, THUNGT = C3(78,68,54), C3(56,49,41), C3(100,88,68), C3(158,142,96), C3(128,114,76), C3(96,62,42), C3(142,124,92), C3(104,90,68)
local DEN, RI1, RI2 = C3(104,122,78), C3(104,66,46), C3(82,58,46)

---------------------------------------------------------------- khối mẹ
local KM = SS:FindFirstChild("KhoiMe") if not KM then KM = Instance.new("Folder") KM.Name = "KhoiMe" KM.Parent = SS end
local function GOT(ten, s, c, ds) local a = P(W, s, CF(c), C3(255,255,255), WD) local cat = {}
	for i, q in ds do local n = q[2].Unit local x = (if abs(n.Y) > 0.9 then V(1,0,0) else V(0,1,0)):Cross(n).Unit cat[i] = P(W, V(60,60,60), CFrame.fromMatrix(q[1]+n*30, x, n:Cross(x), n), C3(255,255,255), WD) end
	local ok, u = pcall(function() return a:SubtractAsync(cat, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic) end) for _, k in cat do k:Destroy() end a:Destroy() if not ok then error("gọt hỏng "..ten.." "..tostring(u)) end
	u.UsePartColor, u.Anchored, u.CanCollide, u.CanTouch, u.CanQuery, u.Name = true, true, false, false, false, ten u:SetAttribute("Tam", u.Position/10) u.Parent = KM return u end
-- thớ n cạnh, chân bán kính 1, cao 1, ngọn bán kính k (phần trăm)
local function THO(n, k) local ten = "t"..n.."_"..k local u = KM:FindFirstChild(ten) if u then return u end k /= 100 local r, ds = Random.new(n*7+k*31), {}
	for i = 0, n-1 do local a = (i+0.5+r:NextNumber(-0.16,0.16))*2*pi/n local q = r:NextNumber(0.9,1) local d = V(cos(a),0,sin(a)) ds[#ds+1] = {d*10*q, d*10+V(0,10*(1-k)*q,0)} end return GOT(ten, V(26,10,26), V(0,5,0), ds) end
-- thùng: phình to nhất ở độ cao m, hai đầu thon k1 và k2 (phần trăm)
local function THUNG(n, m, k1, k2) local ten = "b"..n.."_"..m.."_"..k1.."_"..k2 local u = KM:FindFirstChild(ten) if u then return u end m, k1, k2 = m/10, k1/100, k2/100 local r, ds = Random.new(n+m*100+k1*10), {}
	for i = 0, n-1 do local a = (i+0.5+r:NextNumber(-0.12,0.12))*2*pi/n local d = V(cos(a),0,sin(a)) ds[#ds+1] = {d*10+V(0,m,0), d*m-V(0,10*(1-k1),0)} local a2 = a+pi/n*0.5 local e = V(cos(a2),0,sin(a2)) ds[#ds+1] = {e*10+V(0,m,0), e*(10-m)+V(0,10*(1-k2),0)} end
	return GOT(ten, V(26,10,26), V(0,5,0), ds) end
local function LAM(ten) local u = KM:FindFirstChild(ten) if u then return u end -- la: lá nhọn một đầu, sống giữa; tam: tấm vát mép; manh: mảnh vỡ lệch
	if ten == "la" then return GOT(ten, V(10,10,10), V(0,5,0), {{V(0,0,5),V(0.7,0,1)},{V(0,0,5),V(-0.7,0,1)},{V(0,10,0),V(1,0.46,0)},{V(0,10,0),V(-1,0.46,0)},{V(3.4,0,0),V(1,-0.3,0)},{V(-3.4,0,0),V(-1,-0.3,0)}})
	elseif ten == "tam" then return GOT(ten, V(10,10,10), V(0,0,0), {{V(5,0,1),V(0.75,0,1)},{V(-5,0,1),V(-0.75,0,1)},{V(0,5,1),V(0,0.75,1)},{V(0,-5,1),V(0,-0.75,1)},{V(5,3.2,0),V(1,0.8,0)},{V(-5,3.2,0),V(-1,0.8,0)},{V(5,-3.2,0),V(1,-0.8,0)},{V(-5,-3.2,0),V(-1,-0.8,0)}})
	else return GOT(ten, V(10,10,10), V(0,5,0), {{V(0.8,0,5),V(0.6,0.15,1)},{V(-0.6,0,5),V(-0.5,-0.1,1)},{V(-1.5,10,0),V(1,0.55,0.1)},{V(-1.5,10,0),V(-1,0.18,0)},{V(3.6,0,0),V(1,-0.25,0)},{V(-3.2,0,0),V(-1,-0.4,0)},{V(0,1,0),V(0.3,-1,0)}}) end end
---------------------------------------------------------------- đặt khối. m là bộ phận đang vẽ, L là tập đặt thêm (gương)
local m, GUONG = nil, 1
local function DAT(u, cf, s, c, vl) local p = u:Clone() local g = u:GetAttribute("Tam") p.Size = V(math.max(u.Size.X/10*s.X,0.03), math.max(u.Size.Y/10*s.Y,0.03), math.max(u.Size.Z/10*s.Z,0.03)) p.CFrame, p.Color, p.Material, p.Parent = cf*CF(g*s), c, vl or WD, m return p end
local function g_(v) return V(v.X*GUONG, v.Y, v.Z) end -- phần vẽ trong VE2 được lật gương theo GUONG
local function KHUNG(a, b, h, xoay) local y = (b-a).Unit h = h or V(0,0,-1) if abs(y:Dot(h.Unit)) > 0.97 then h = if abs(y.X) < 0.8 then V(1,0,0) else V(0,1,0) end local z = (h-y*h:Dot(y)).Unit return CFrame.fromMatrix(a, y:Cross(z), y, z)*CFrame.Angles(0, xoay or 0, 0) end
local MUC = {95,80,62,40,4}
-- CO: khúc thon từ a (bán kính ra) tới b (rb). o = {n số cạnh, d bóp dày (hướng h), h hướng dày, x xoay}
local function CO(a, b, ra, rb, c, vl, o) a, b, o = g_(a), g_(b), o or {} if rb > ra then a, b, ra, rb = b, a, rb, ra end local k, t = MUC[1], rb/ra*100 for _, q in MUC do if abs(q-t) < abs(k-t) then k = q end end
	return DAT(THO(o.n or 6, k), KHUNG(a, b, o.h and g_(o.h), o.x), V(ra, (b-a).Magnitude, ra*(o.d or 1)), c, vl) end
-- BU: khối phình từ a tới b, bán kính r
local function BU(a, b, r, c, vl, o) a, b, o = g_(a), g_(b), o or {} return DAT(THUNG(o.n or 7, o.m or 4, o.k1 or 50, o.k2 or 55), KHUNG(a, b, o.h and g_(o.h), o.x), V(r, (b-a).Magnitude, r*(o.d or 1)), c, vl) end
-- LA: lá, mảnh nhọn từ a tới b, bề rộng w, dày t, mặt có sống quay về h
local function LA(a, b, w, t, c, vl, h, ten) a, b = g_(a), g_(b) return DAT(LAM(ten or "la"), KHUNG(a, b, h and g_(h)), V(w, (b-a).Magnitude, t), c, vl) end
local function TAM(cf, sx, sy, sz, c, vl) if GUONG < 0 then local p = cf.Position local x, y, z = cf:ToEulerAnglesXYZ() cf = CF(-p.X,p.Y,p.Z)*CFrame.Angles(x,-y,-z) end return DAT(LAM("tam"), cf*G(0,180,0), V(sx,sy,sz), c, vl) end
local function HOP(cf, sx, sy, sz, c, vl) if GUONG < 0 then local p = cf.Position local x, y, z = cf:ToEulerAnglesXYZ() cf = CF(-p.X,p.Y,p.Z)*CFrame.Angles(x,-y,-z) end return P(m, V(sx,sy,sz), cf, c, vl) end
local function NOI(a, b, w, d, c, vl, h) a, b = g_(a), g_(b) return P(m, V(w,(b-a).Magnitude,d), KHUNG(a,b,h and g_(h))*CF(0,(b-a).Magnitude/2,0), c, vl) end
-- DAI: dải khúc thon uốn qua các điểm; c là màu hoặc danh sách màu
local function DAI(ds, r0, r1, c, vl, o) o = o or {} local n = #ds-1 for i = 1, n do local ra, rb = r0+(r1-r0)*(i-1)/n, r0+(r1-r0)*i/n local u = (ds[i+1]-ds[i]).Unit CO(ds[i]-u*(i > 1 and ra*0.3 or 0), ds[i+1]+u*(i < n and rb*0.25 or 0), ra, rb, type(c) == "table" and c[(i-1)%#c+1] or c, type(vl) == "table" and vl[(i-1)%#vl+1] or vl, o) end end
local function VONGT(cf, rx, rz, n, w, d, c, vl, tu, den) for i = tu or 0, (den or n)-1 do local a, e = 2*pi*i/n, 2*pi*(i+1)/n local p, q = (cf*CF(cos(a)*rx,0,sin(a)*rz)).Position, (cf*CF(cos(e)*rx,0,sin(e)*rz)).Position local t = ((p+q)/2-cf.Position) NOI(p-(q-p)*0.04, q+(q-p)*0.04, w, d, c, vl, t) end end -- vòng đai: w cao theo trục, d dày
local function VE2(f) for s = -1, 1, 2 do GUONG = s f(s) end GUONG = 1 end
-- VAITAM: tấm vải nhiều hàng điểm, hàng cuối rách nhọn
local function VAITAM(A, c1, c2, day, rach) for i = 1, #A-1 do for j = 1, #A[i]-1 do local c = j%2 == 0 and c1 or c2 if i%2 == 0 then c = DO(c,0.94) end local a, b, d, e = g_(A[i][j]), g_(A[i][j+1]), g_(A[i+1][j]), g_(A[i+1][j+1]) PAN(m, a, b, d, e, day, c, FB)
	if i == #A-1 and rach then local l = rach[(j-1)%#rach+1] local h = ((d-a)+(e-b)).Unit if l > 0.05 then TRI(m, d-h*day, e-h*day, d:Lerp(e,0.3+((j*5)%4)*0.13)+h*l, day, c, FB) end end end end end
---------------------------------------------------------------- ráp một con: gộp khối theo vật liệu, khối lấn nhau xếp khác nhóm cho đỡ vụn mặt
local function LAN(a, b) local r = a.CFrame:ToObjectSpace(b.CFrame) local d, A, B = r.Position, a.Size*0.42, b.Size*0.42 local X, Y, Z = r.XVector, r.YVector, r.ZVector
	return abs(d.X) < A.X+B.X*abs(X.X)+B.Y*abs(Y.X)+B.Z*abs(Z.X) and abs(d.Y) < A.Y+B.X*abs(X.Y)+B.Y*abs(Y.Y)+B.Z*abs(Z.Y) and abs(d.Z) < A.Z+B.X*abs(X.Z)+B.Y*abs(Y.Z)+B.Z*abs(Z.Z) and abs(d:Dot(X)) < B.X+A.X*abs(X.X)+A.Y*abs(X.Y)+A.Z*abs(X.Z) and abs(d:Dot(Y)) < B.Y+A.X*abs(Y.X)+A.Y*abs(Y.Y)+A.Z*abs(Y.Z) and abs(d:Dot(Z)) < B.Z+A.X*abs(Z.X)+A.Y*abs(Z.Y)+A.Z*abs(Z.Z) end
-- đồ đầm dùng chung. Mọi hàm đều lật gương được trong VE2
local function RONG(p, l, w, i, h, t) local q = p+V(sin(i*2.3)*l*0.13, -l, cos(i*1.7)*l*0.09) LA(p+V(0,w*0.3,0), q, w, t or w*0.22, ({RO1,RO2,RO3,RO1,RO4})[i%5+1], FB, h or V(0,0,-1)) end -- một dải rong rủ
local function HAU(p, d, r, i) d = d.Unit CO(p-d*r*0.5, p+d*r*1.1, r, r*0.62, (i or 0)%2 == 0 and TRAI3 or XUONG3, SL, {n=6,x=i or 0}) CO(p+d*r*0.9, p+d*r*1.16, r*0.42, r*0.4, TOI, SL, {n=5}) end -- con hà
local function TRAI(p, d, r, i) d = d.Unit for s = -1, 1, 2 do local n = V(d.Y*s+0.2*s, 0.3, d.Z*s*0.4) LA(p-d*r*0.3, p+d*r*1.7+n*r*0.25, r*1.1, r*0.5, s < 0 and TRAI1 or (i or 0)%2 == 0 and TRAI2 or TRAI1, SL, n) end end -- con trai há miệng
local function CUON(cf, r, n, d, c) for i = 0, n-1 do VONGT(cf*CF((i%2)*d*0.25,i*d*0.95,0), r-(i%2)*d*0.2, r-(i%2)*d*0.2, 8, d, d, i%2 == 0 and (c or THUNGD) or THUNGT, FB) end end -- cuộn dây thừng
-- LUOI: lưới căng trong bốn góc a b (trên) d e (dưới), võng ra phía h; nx, ny số mắt
local function LUOI(a, b, d, e, nx, ny, r, vong, h, c) h = (h or V(0,0,-1)).Unit local function Q(i, j) local u, v = i/nx, j/ny return a:Lerp(b,u):Lerp(d:Lerp(e,u),v)+h*vong*sin(u*pi)*sin(math.min(v*1.15,1)*pi*0.75) end
	for j = 0, ny do for i = 0, nx-1 do NOI(Q(i,j), Q(i+1,j), r, r, c or THUNGT, FB, h) end end for i = 0, nx do for j = 0, ny-1 do NOI(Q(i,j), Q(i,j+1), r, r, c or THUNGD, FB, h) end end end
local function BANCHAN(x, z1, z2, r, c, vl) BU(V(x,r*0.62,z1), V(x,r*0.56,z2), r, c, vl or LE, {n=7,m=3,k1=70,k2=60,h=V(0,1,0),d=0.62}) end -- bàn chân, đế đúng y = 0
-- khối nào không chạm khối nào nối về thân thì in ra: đo trước khi gộp
local function DOLO(ds, ten) local n, cha_ = #ds, {} for i = 1, n do cha_[i] = i end local function g(i) while cha_[i] ~= i do cha_[i] = cha_[cha_[i]] i = cha_[i] end return i end local function to(p) return p.Size.Magnitude/2 end
	local gia = {} for i, p in ds do gia[i] = {CFrame = p.CFrame, Size = (p.Size+V(0.05,0.05,0.05))/0.84} end for i = 1, n do for j = i+1, n do if g(i) ~= g(j) and (ds[i].Position-ds[j].Position).Magnitude < to(ds[i])+to(ds[j])+0.1 and LAN(gia[i], gia[j]) then cha_[g(i)] = g(j) end end end
	local dem, to_, lon = {}, 0, nil for i = 1, n do local k = g(i) dem[k] = (dem[k] or 0)+1 if dem[k] > to_ then to_, lon = dem[k], k end end local lo, s = 0, "" for i = 1, n do if g(i) ~= lon then lo += 1 if lo <= 6 then local p = ds[i].Position s ..= string.format(" %s(%.1f %.1f %.1f)", ds[i]:GetAttribute("Phan") or "?", p.X, p.Y, p.Z) end end end
	if lo > 0 then print("LƠ LỬNG", ten, lo, s) end return lo end
local function CON(cha, ten, phan, tyle) tyle = tyle or 1 local cu = cha:FindFirstChild(ten) if cu then cu:Destroy() end local con = Instance.new("Model") con.Name = ten local so, tg, cho, chi, tho = 0, 0, 0, {}, {}
	for _, q in phan do local bp = Instance.new("Model") bp.Name = q[1] bp.Parent = con m = Instance.new("Model") m.Parent = W GUONG = 1 q[3]() for _, p in m:GetChildren() do p:SetAttribute("Phan", q[1]) tho[#tho+1] = {Size = p.Size, CFrame = p.CFrame, Position = p.Position, GetAttribute = function() return q[1] end} end local nh, k = {}, (q[4] or 2)-1
		for _, p in m:GetChildren() do local t = nh[p.Material] or {} nh[p.Material] = t local tot, it = 1, 1e9 for i = 1, k do local n = 0 for _, x in t[i] or {} do if LAN(p, x) then n += 1 end end n += #(t[i] or {})*0.04 if n < it then tot, it = i, n end end t[tot] = t[tot] or {} table.insert(t[tot], p) end
		local mm = m cho += 1 task.spawn(function() local viec = 0 for vl, t in nh do for _, ds in t do for tu = 1, #ds, 60 do viec += 1 task.spawn(function() local a, r = ds[tu], {} for i = tu+1, math.min(tu+59, #ds) do table.insert(r, ds[i]) end local u = a
			if #r > 0 then local ok, e = pcall(function() return a:UnionAsync(r, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic) end) if ok then u = e u.UsePartColor = false else print("GỘP HỎNG", ten, q[1], vl.Name, e) end end
			u.Anchored, u.CanCollide, u.CanTouch, u.CanQuery, u.Material, u.Name, u.CastShadow, u.Parent = true, false, false, false, vl, vl.Name, vl ~= NE, bp so += 1 local n = u:IsA("PartOperation") and u.TriangleCount or 12 tg += n chi[q[1]] = (chi[q[1]] or 0)+n viec -= 1 end) end end end
			while viec > 0 do task.wait() end mm:Destroy() cho -= 1 end)
		local kh = P(bp, V(0.3,0.3,0.3), CF(q[2]), C3(255,255,255), SL) kh.Name, kh.Transparency, kh.CastShadow = "Khop", 1, false end
	local t = os.clock() while cho > 0 and os.clock()-t < 80 do task.wait() end if tyle ~= 1 then for _, p in con:GetDescendants() do if p:IsA("BasePart") then local c = p.CFrame if p.Name ~= "Khop" then p.Size *= tyle end p.CFrame = c-c.Position+c.Position*tyle end end end -- vẽ theo cỡ người rồi phóng cả khớp
	con:SetAttribute("Lo", DOLO(tho, ten)) con.Parent = cha local s = "" for a, b in chi do s ..= " "..a.."="..b end print(ten, "khối", so, "tam giác", tg, "|"..s, cho > 0 and "CHƯA XONG" or "") return con end
local function KHO_(ten) local k = SS:FindFirstChild(ten) if not k then k = Instance.new("Folder") k.Name = ten k.Parent = SS end return k end
