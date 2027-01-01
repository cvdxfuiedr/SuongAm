-- Đồ nghề vẽ chi tiết Map 2. Không chạy một mình: phần khác nạp bằng "--@nap ve-chung.luau".
-- Mọi thớ gỗ, cành, đá là vài khối lồi nhiều cạnh ("khối mẹ") gọt bằng CSG rồi nhân bản, đổi cỡ. Cùng khối mẹ + cùng vật liệu thì máy vẽ chung một lượt.
local cos, sin, rad, pi = math.cos, math.sin, math.rad, math.pi
local NG = Random.new(2026) local function R(a, b) return NG:NextNumber(a, b) end
local function DO(c, k) return Color3.new(math.clamp(c.R * k, 0, 1), math.clamp(c.G * k, 0, 1), math.clamp(c.B * k, 0, 1)) end
-- CB vỏ cháy = Basalt, BS vỏ sần = Rock (chất này tự tối nên DATME nhân sáng), WD gỗ chết = Wood. Đừng dùng Cobblestone: nhìn gần thành đá lát
local CB, BS, WD, SL = M.Basalt, M.Rock, M.Wood, M.Slate
local CHAY1, CHAY2, VO1, VO2, TRO1, TRO2, RUOT, LUAT, REU1, REU2, XUONGC = C3(64, 55, 49), C3(84, 71, 62), C3(100, 85, 73), C3(116, 104, 93), C3(136, 129, 121), C3(164, 156, 146), C3(84, 71, 58), C3(214, 80, 22), C3(74, 84, 48), C3(98, 106, 60), C3(164, 154, 134)
local ME = {} -- khối mẹ: {khối, cỡ gốc, tâm gốc}
-- gọt khối lồi: ds = {{điểm, pháp tuyến}} trong hộp cỡ s quanh tâm c
local function GOT(ten, s, c, ds) local a = P(nil, s, CF(c), C3(255, 255, 255), WD) a.Parent = W local cat = {}
	for i, q in ds do local n = q[2].Unit local x = (if math.abs(n.Y) > 0.9 then V(1, 0, 0) else V(0, 1, 0)):Cross(n).Unit local k = P(W, V(60, 60, 60), CFrame.fromMatrix(q[1] + n * 30, x, n:Cross(x), n), C3(255, 255, 255), WD) cat[i] = k end
	local ok, u = pcall(function() return a:SubtractAsync(cat, Enum.CollisionFidelity.Hull, Enum.RenderFidelity.Automatic) end) for _, k in cat do k:Destroy() end a:Destroy() if not ok then print("gọt hỏng", ten, u) return end
	u.UsePartColor, u.Anchored, u.CanTouch, u.Parent = true, true, false, nil ME[ten] = {u, u.Size, u.Position} end
-- thớ: chân tâm (0,0,0) bán kính 5, cao 10, ngọn bán kính 5*k; n cạnh lệch nhau
local function THO(ten, n, k, seed) local r, ds = Random.new(seed), {} for i = 0, n - 1 do local a = (i + r:NextNumber(-0.22, 0.22)) * 2 * pi / n local q = r:NextNumber(0.84, 1) local d = V(cos(a), 0, sin(a)) local n1 = d * 10 + V(0, 5 * (1 - k) * q, 0) ds[#ds + 1] = {d * 5 * q, n1} end
	GOT(ten, V(12, 10, 12), V(0, 5, 0), ds) end
THO("deu", 6, 0.94, 1) THO("thon", 6, 0.68, 2) THO("nhon", 5, 0.06, 3) THO("deu2", 7, 0.9, 4) THO("thon2", 5, 0.6, 5)
do local r = Random.new(9) for i = 1, 3 do local ds = {} for k = 0, 10 do local a = k * 2.4 + r:NextNumber(-0.3, 0.3) local y = -0.35 + 1.3 * k / 10 local n = V(cos(a) * math.sqrt(1 - math.min(1, y * y) * 0.9), y, sin(a) * math.sqrt(1 - math.min(1, y * y) * 0.9)).Unit ds[#ds + 1] = {n * r:NextNumber(3.6, 5), n} end GOT("da" .. i, V(10, 8, 10), V(0, 1, 0), ds) end end
-- mảnh vỏ: tấm dẹt nhiều cạnh, dài theo Z, mặt trên hơi vát
do local r = Random.new(17) for i = 1, 3 do local ds = {{V(0, 0.42, 0), V(r:NextNumber(-0.05, 0.05), 1, r:NextNumber(-0.04, 0.04))}} for k = 0, 6 do local a = k * 2 * pi / 7 + r:NextNumber(-0.25, 0.25) ds[#ds + 1] = {V(cos(a) * r:NextNumber(2, 2.6), 0, sin(a) * r:NextNumber(4, 5)), V(cos(a), 0.35, sin(a) * 0.55)} end GOT("vo" .. i, V(6, 1, 11), V(0, 0, 0), ds) end end
-- thân cây nằm làm cầu: trục Y, mặt trên phẳng (+Z) để chạy, ba phía kia vát
do local ds = {} for _, q in {{4, 2, 0, 1}, {4, 2, 0.8, 0.6}, {-4, 2, -0.8, 0.6}, {4.9, 0, 1, -0.05}, {-4.9, 0, -1, -0.05}, {4, -2.6, 0.75, -0.66}, {-4, -2.6, -0.75, -0.66}, {0, -4.4, 0, -1}} do ds[#ds + 1] = {V(q[1], 5, q[2]), V(q[3], 0, q[4])} end GOT("cau", V(12, 10, 12), V(0, 5, 0), ds) end
-- đặt khối mẹ: khung cf (gốc ở chân thớ), tỉ lệ tl
local function DATME(cha, ten, cf, tl, mau, vl, chan) local m = ME[ten] local p = m[1]:Clone() p.Size, p.CFrame, p.Color, p.Material = m[2] * tl, cf * CF(m[3] * tl), if vl == M.Rock then DO(mau, 1.45) else mau, vl or WD p.CanCollide, p.CanQuery, p.Locked = chan or false, chan or false, true p.Name = "Khoi" p.Parent = cha return p end
-- khung có trục Y đi từ a tới b
local function TRUC(a, b, xoay) local d = (b - a).Unit local x = (if math.abs(d.Y) > 0.98 then V(1, 0, 0) else V(0, 1, 0)):Cross(d).Unit return CFrame.fromMatrix(a, x, d, x:Cross(d)) * CFrame.Angles(0, xoay or 0, 0) end
-- một đoạn thớ từ a (bán kính r) tới b; det = bóp dẹt
local function TH(cha, ten, a, b, r, mau, vl, chan, xoay, det) return DATME(cha, ten, TRUC(a, b, xoay or R(0, 6.28)), V(r / 5, (b - a).Magnitude / 10, r * (det or 1) / 5), mau, vl, chan) end
-- cả dải thớ uốn qua các điểm, bán kính giảm r0 -> r1; ngọn nhọn nếu nhon
local function DAI(cha, ds, r0, r1, mau, vl, chan, nhon) local n = #ds - 1 local ten for i = 1, n do local ra, rb = r0 + (r1 - r0) * (i - 1) / n, r0 + (r1 - r0) * i / n local a, b = ds[i], ds[i + 1] local u = (b - a).Unit
	ten = if i == n and nhon then "nhon" else if rb / ra > 0.8 then (if i % 2 == 0 then "deu" else "deu2") else (if i % 2 == 0 then "thon" else "thon2") TH(cha, ten, a - u * ra * (if i > 1 then 0.35 else 0), b + u * (if ten == "nhon" then 0 else rb * 0.2), ra, if type(mau) == "table" then mau[(i - 1) % #mau + 1] else mau, vl, chan) end end
-- khuôn: vẽ một lần ở trên trời rồi gộp theo vật liệu (theo cả thuộc tính Bong), nhân bản khắp map
local KH = {}
-- khối chặn đúng theo hình: gộp mọi mảnh đặc có phần thấp hơn 5 stud (thân, chân rễ, đá), tách mảnh lồi. Cả map dùng chung một lưới va chạm
local MEM = {[M.Grass] = 1, [M.LeafyGrass] = 1, [M.Neon] = 1, [M.CrackedLava] = 1}
local function CHANHINH(ten, m) local l = {} for _, p in m:GetChildren() do local a, s = p.CFrame, p.Size local thap = p.Position.Y - (math.abs(a.XVector.Y) * s.X + math.abs(a.YVector.Y) * s.Y + math.abs(a.ZVector.Y) * s.Z) / 2 if not MEM[p.Material] and thap < 5 then l[#l + 1] = p end end
	local a = table.remove(l, 1) local ok, u = pcall(function() return a:UnionAsync(l, Enum.CollisionFidelity.PreciseConvexDecomposition, Enum.RenderFidelity.Automatic) end) if not ok then print("khối chặn hỏng", ten, u) return end
	u.Anchored, u.CanCollide, u.CanQuery, u.CanTouch, u.Transparency, u.CastShadow, u.Locked, u.Name, u.Material, u.Parent = true, true, true, false, 1, false, true, "Chan", SL, nil return {u, u.CFrame, u.Size} end
-- chan = danh sách hộp, hoặc "HINH" = theo đúng hình
local function KHUON(ten, f, chan) local m = Instance.new("Model") m.Parent = W NG = Random.new(#ten * 131 + string.byte(ten, 1) * 7 + string.byte(ten, -1) * 31) f(m) local hinh if chan == "HINH" then hinh, chan = CHANHINH(ten, m), {} end local nh, ra, tg = {}, {}, 0 for _, p in m:GetChildren() do local q = p.Material.Name nh[q] = nh[q] or {} table.insert(nh[q], p) end
	for q, t in nh do local a = table.remove(t, 1) local u = a if #t > 0 then local ok, e = pcall(function() return a:UnionAsync(t, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic) end) if ok then u = e u.UsePartColor, u.Anchored, u.Material = false, true, a.Material else print("khuôn hỏng", ten, q, e) end end u.CanCollide, u.CanQuery, u.CanTouch, u.Locked, u.Name, u.Parent = false, false, false, true, ten, nil ra[#ra + 1] = {u, u.CFrame, u.Size} tg += if u:IsA("PartOperation") then u.TriangleCount else 12 end
	m:Destroy() KH[ten] = {ds = ra, chan = chan or {}, hinh = hinh, tg = tg, n = 0} end
-- đặt khuôn; chan = {{cỡ, khung}} là khối tàng hình chặn người
local function DAT(cha, ten, cf, tl, khongBong) local k = KH[ten] tl = tl or 1 k.n += 1 for _, x in k.ds do local p = x[1]:Clone() p.Size, p.CFrame = x[3] * tl, cf * CF(x[2].Position * tl) * x[2].Rotation if khongBong then p.CastShadow = false end p.Parent = cha end
	if k.hinh then local x = k.hinh local p = x[1]:Clone() p.Size, p.CFrame = x[3] * tl, cf * CF(x[2].Position * tl) * x[2].Rotation p.Parent = cha end
	for _, c in k.chan do local p = P(cha, c[1] * tl, cf * CF(c[2].Position * tl) * c[2].Rotation, C3(90, 90, 90), SL) p.Transparency, p.CastShadow, p.Name, p.Locked = 1, false, "Chan", true end end
local function BAOKHUON() local s = "" for t, k in KH do s ..= t .. " " .. k.tg .. "x" .. k.n .. "  " end print("khuôn:", s) end
local function DEM(m) local n, tg, c = 0, 0, 0 for _, p in m:GetDescendants() do if p:IsA("BasePart") then n += 1 if p.Transparency < 1 then tg += if p:IsA("PartOperation") then p.TriangleCount else 12 end if p.CanCollide then c += 1 end end end print(m.Name, "khối", n, "chặn", c, "tam giác", tg) end
-- chỗ trống: cách đường, lưng rễ, dốc, nước, sân, bãi một khoảng r
local LUNG = {} for _, d in BC.duong do if d.tren then for i = 1, #d.diem - 1 do local a, b = d.diem[i], d.diem[i + 1] local n = math.max(1, math.floor(math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2) / 8)) for k = 0, n do local x, z = a[1] + (b[1] - a[1]) * k / n, a[2] + (b[2] - a[2]) * k / n local o = x // 40 * 1000 + z // 40 LUNG[o] = LUNG[o] or {} table.insert(LUNG[o], {x, z, d.rong / 2}) end end end end
local function CACHLUNG(x, z) local t = 60 for a = -1, 1 do for b = -1, 1 do for _, q in LUNG[(x // 40 + a) * 1000 + z // 40 + b] or {} do t = math.min(t, math.sqrt((x - q[1]) ^ 2 + (z - q[2]) ^ 2) - q[3]) end end end return t end
local function THOANG(x, z, r) local dd, db, v, dt, tg, dn, dr = CACH(x, z) return dd > r and dn > r and dr > r and CACHLUNG(x, z) > r and db > r, dt, tg end
local function H3(g, r, y) return V(cos(g) * r, y, sin(g) * r) end
local function CHANRE(m, n, r, ra, mau, vl) for i = 0, n - 1 do local g = i * 2 * pi / n + R(-0.3, 0.3) TH(m, "nhon", H3(g, r * 0.35, r * 1.5), H3(g, ra * R(0.75, 1.15), -1.2), r * 0.5, mau, vl) end end
-- khối chặn: thân, và hai hộp thấp xoay lệch che chân rễ bạnh
local function BANH(r, h, w, k) local t = {{V(w, h, w), CF(0, h / 2 - 2, 0)}} for i = 0, 1 do t[i + 2] = {V(r * 2 * k, 2.6, r * 2 * k * 0.72), CF(0, 0.4, 0) * CFrame.Angles(0, i * pi / 2, 0)} end return t end
-- sừng: một nhánh cong ra rồi vút lên, mọc chĩa
local function SUNG(m, p, g, l, r, n) local d = H3(g, 1, 0) local a, b, c = p + d * l * 0.42 + V(0, l * 0.2, 0), p + d * l * 0.68 + V(0, l * 0.62, 0), p + d * l * 0.56 + V(0, l * 1.12, 0)
	TH(m, "thon", p, a, r, CHAY2, CB) TH(m, "thon", a, b, r * 0.74, VO1, CB) TH(m, "nhon", b - (b - a).Unit * 0.4, c, r * 0.52, XUONGC, WD) local e = H3(g + 1.3, 1, 0) for i = 1, n do local q = if i % 2 == 1 then a:Lerp(b, 0.25 * i) else b:Lerp(c, 0.3) TH(m, "nhon", q, q + (d * R(0.1, 0.7) + e * (if i % 2 == 0 then 0.7 else -0.7) + V(0, R(0.9, 1.4), 0)).Unit * l * R(0.36, 0.52), r * 0.4, if i > 1 then XUONGC else TRO1, WD) end end
