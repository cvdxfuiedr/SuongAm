local T0 = os.clock()
KHO.Parent = W
-- ===== bảng màu =====
local DA, DAV, DAD = C3(98, 92, 84), C3(77, 72, 67), C3(54, 52, 50)
local GO, GOD, SAT = C3(52, 45, 39), C3(43, 36, 30), C3(50, 49, 50)
local REU, RUOU, DEN1, TOI = C3(74, 78, 52), C3(76, 25, 29), C3(230, 194, 150), C3(18, 17, 17)
local VUA = C3(88, 82, 73)
local VAI = M.Fabric
local function R(a, b) return NGAU:NextNumber(a, b) end
local function TON(c, k) return Color3.new(math.clamp(c.R * k, 0, 1), math.clamp(c.G * k, 0, 1), math.clamp(c.B * k, 0, 1)) end
local function BI(c, d) d = d or 0.05 return TON(c, 1 + R(-d, d)) end
local WG, CW = {lop = "WedgePart"}, {lop = "CornerWedgePart"}
-- dò hướng đỉnh của CornerWedge
local NX, NZ = 1, -1
do
	local p, best = P(KHO, V(4, 4, 4), CF(0, 900, 0), DA, M.Slate, CW), -1
	for _, s in {{1, 1}, {1, -1}, {-1, 1}, {-1, -1}} do
		local r = W:Raycast(V(s[1] * 1.7, 910, s[2] * 1.7), V(0, -30, 0))
		if r and r.Position.Y > best then best, NX, NZ = r.Position.Y, s[1], s[2] end
	end
	p:Destroy()
end
-- khối chóp cụt: cf = tâm đáy
local function NON(cha, cf, w1, d1, w2, d2, h, mau, vl, o)
	local c = cf * CF(0, h / 2, 0)
	if w2 < 0.16 and d2 < 0.16 and w1 > 0.3 then w2, d2 = 0, 0 end
	local a, b = (w1 - w2) / 2, (d1 - d2) / 2
	local ow, oc = {lop = "WedgePart"}, {lop = "CornerWedgePart"}
	for k, v in o or {} do ow[k] = v oc[k] = v end
	if w2 > 0.03 and d2 > 0.03 then P(cha, V(w2, h, d2), c, mau, vl, o) end
	if b > 0.03 and w2 > 0.03 then
		P(cha, V(w2, h, b), c * CF(0, 0, -(d2 + b) / 2), mau, vl, ow)
		P(cha, V(w2, h, b), c * CF(0, 0, (d2 + b) / 2) * G(0, 180, 0), mau, vl, ow)
	end
	if a > 0.03 and d2 > 0.03 then
		P(cha, V(d2, h, a), c * CF((w2 + a) / 2, 0, 0) * G(0, -90, 0), mau, vl, ow)
		P(cha, V(d2, h, a), c * CF(-(w2 + a) / 2, 0, 0) * G(0, 90, 0), mau, vl, ow)
	end
	if a > 0.03 and b > 0.03 then
		for sx = -1, 1, 2 do for sz = -1, 1, 2 do
			for k = 0, 3 do
				local x, z = NX, NZ
				for _ = 1, k do x, z = z, -x end
				if x == -sx and z == -sz then
					P(cha, k % 2 == 1 and V(b, h, a) or V(a, h, b), c * CF(sx * (w2 + a) / 2, 0, sz * (d2 + b) / 2) * G(0, 90 * k, 0), mau, vl, oc)
				end
			end
		end end
	end
end
-- trục Y chạy từ a tới b
local function TRUC(a, b, xoay)
	local d = (b - a).Unit
	return CFrame.lookAt(a, b, math.abs(d.Z) > 0.95 and V(0, 1, 0) or V(0, 0, 1)) * G(-90, 0, 0) * G(0, xoay or 0, 0)
end
local function TRU(cha, a, b, w1, d1, w2, d2, mau, vl, xoay)
	if w2 > w1 then a, b, w1, w2, d1, d2 = b, a, w2, w1, d2, d1 end
	NON(cha, TRUC(a, b, xoay), w1, d1, w2, d2, (b - a).Magnitude, mau, vl)
end
-- nếp vải: lăng trụ tiết diện thoi
local function NEP(cha, a, b, w, mau, xoay, vl, det)
	return P(cha, V(w, (b - a).Magnitude, w * (det or 0.6)), TRUC(a, b, xoay or 45) * CF(0, (b - a).Magnitude / 2, 0), mau, vl or VAI)
end
-- lưỡi kiếm tiết diện nhọn. cf = gốc lưỡi, Y dọc lưỡi, X bề rộng
local function LUOI(cha, cf, l, w, t, mau, vl, nhon)
	P(cha, V(w * 0.24, l, t * 0.8), cf * CF(0, l / 2, 0), TON(mau, 0.72), vl)
	for e = -1, 1, 2 do for s = -1, 1, 2 do
		local x = -e * s
		P(cha, V(l, t / 2, w * 0.38), cf * CFrame.fromMatrix(V(e * w * 0.31, l / 2, s * t / 4), V(0, x, 0), V(0, 0, s), V(-e, 0, 0)), mau, vl, WG)
	end end
	NON(cha, cf * CF(0, l, 0), w, t, 0, 0, nhon or w * 1.6, mau, vl)
end
local function TRON(cha, a, b, d, mau, vl, o) -- trụ tròn nối hai điểm
	o = o or {} o.hinh = "Cylinder"
	return P(cha, V((b - a).Magnitude, d, d), TRUC(a, b) * CF(0, (b - a).Magnitude / 2, 0) * G(0, 0, 90), mau, vl, o)
end
-- dựng một lần, gộp theo vật liệu, rồi nhân bản: đỡ tốn khối, vẫn giữ màu từng viên
local KHUON, GOPLOI = {}, 0
local function GOP(cha, ma, cf, dung, tc)
	tc = tc or {}
	local k = KHUON[ma]
	if not k then
		local g0, m = CF(0, 700, 0), Instance.new("Model")
		m.Parent = W
		dung(m, g0)
		local nhom, ra, demn = {}, {}, {}
		for _, p in m:GetDescendants() do if p:IsA("BasePart") then
			local n0 = p.Material.Name .. (p.Transparency > 0 and "t" or "")
			demn[n0] = (demn[n0] or 0) + 1
			local n = n0 .. demn[n0] // 70
			nhom[n] = nhom[n] or {} table.insert(nhom[n], p)
		end end
		for _, t in nhom do
			local a = table.remove(t, 1)
			local u = a
			if #t > 0 then
				local ok, e = pcall(function() return a:UnionAsync(t, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic) end)
				if ok then u = e u.UsePartColor = false u.Anchored, u.Material, u.Transparency, u.CastShadow = true, a.Material, a.Transparency, a.Transparency == 0 if tc.goc then pcall(function() u.SmoothingAngle = tc.goc end) end
				else GOPLOI += 1 for _, p in t do table.insert(ra, {p, g0:ToObjectSpace(p.CFrame)}) p.Parent = nil end end
			end
			u.Parent = nil
			table.insert(ra, {u, g0:ToObjectSpace(u.CFrame)})
		end
		m:Destroy()
		k = ra KHUON[ma] = k
	end
	local ra = {}
	for i, x in k do local p = x[1]:Clone() if tc.ti then p.Size *= tc.ti p.CFrame = cf * CF(x[2].Position * tc.ti) * x[2].Rotation else p.CFrame = cf * x[2] end if tc.va == false then p.CanCollide = false end if tc.phan then p.Reflectance = tc.phan end p.Parent = cha ra[i] = p end
	return ra
end
-- vỏ cong ghép từ các tấm chồng mép: pr = {{bán kính, cao},...}; góc 270 là mặt trước (-Z); ez = bóp dẹt theo Z
local function VO(cha, cf, pr, n, a0, a1, day, ez, mau, vl)
	local da = rad(a1 - a0) / n
	for k = 1, #pr - 1 do
		local r1, y1, r2, y2 = pr[k][1], pr[k][2], pr[k + 1][1], pr[k + 1][2]
		local rm = math.max(r1, r2) * 0.75 + math.min(r1, r2) * 0.25
		for i = 0, n - 1 do
			local a = rad(a0) + da * (i + 0.5)
			local p1, p2 = V(math.cos(a) * r1, y1, math.sin(a) * r1 * ez), V(math.cos(a) * r2, y2, math.sin(a) * r2 * ez)
			local q = V(math.cos(a + da / 2) - math.cos(a - da / 2), 0, (math.sin(a + da / 2) - math.sin(a - da / 2)) * ez) * rm
			local up = (p2 - p1).Unit
			local x = (q - up * q:Dot(up)).Unit
			P(cha, V(q.Magnitude * 1.05 + day * 0.2, (p2 - p1).Magnitude + day * 0.35, day), cf * CFrame.fromMatrix((p1 + p2) / 2, x, up, x:Cross(up)), mau, vl)
		end
	end
end
-- lưỡi cong một cạnh: sống đi theo cung bán kính r0, cạnh bén ở phía ngoài
local function LUOICONG(cha, cf, r0, g0, g1, n, rong, day, mau, vl)
	for i = 0, n - 1 do
		local t = (i + 0.5) / n
		local g, w = g0 + (g1 - g0) * t, rong(t)
		local l = (r0 + w) * rad(math.abs(g1 - g0)) / n * 1.08
		local q = cf * G(0, 0, g) * CF(r0, 0, 0)
		P(cha, V(w * 0.6, l, day), q * CF(w * 0.3, 0, 0), TON(mau, 0.62), vl)
		for e = -1, 1, 2 do P(cha, V(l, day / 2, w * 0.42), q * CFrame.fromMatrix(V(w * 0.79, 0, e * day / 4), V(0, -e, 0), V(0, 0, e), V(-1, 0, 0)), mau, vl, WG) end
	end
end
-- ===== kiến trúc =====
local function CUNG(a, h, n)
	local r = (a * a + h * h) / (2 * a)
	local g2, t = math.atan2(h, a - r), {}
	for i = 0, n do local g = math.pi + (g2 - math.pi) * i / n t[i] = Vector2.new(r - a + r * math.cos(g), r * math.sin(g)) end
	return t, r
end
local function CAO(a, h, x) -- độ cao lòng vòm tại x
	x = math.min(math.abs(x), a)
	local r = (a * a + h * h) / (2 * a)
	return math.sqrt(math.max(0, r * r - (x + r - a) ^ 2))
end
local function VOM(cha, cf, a, h, n, day, sau, mau, vl, giu)
	local t, r = CUNG(a, h, n)
	for i = 0, n - 1 do
		local p, q = t[i], t[i + 1]
		local d, m = (q - p).Unit, (p + q) / 2
		local nx, ny = -d.Y, d.X
		local l = (q - p).Magnitude * (r + day) / r + 0.05
		for s = -1, 1, 2 do
			if not giu or giu(i, s) then
				P(cha, V(l, day, sau + (i % 2) * 0.1), cf * CF(s * (m.X + nx * day / 2) * 1, m.Y + ny * day / 2, 0) * G(0, 0, s * math.deg(math.atan2(d.Y, d.X))), BI(mau, 0.05), vl)
			end
		end
	end
end
-- cửa sổ nhọn gắn lên mặt tường: cf = giữa mép dưới, -Z ra ngoài
local function CUA0(cha, cf, a, hj, h, day, nho, mau, o)
	o = o or {}
	local n = o.n or 3
	P(cha, V(a * 2 + 0.4, hj + 0.2, 0.5), cf * CF(0, hj / 2, 0.05), o.nen or TOI, M.Slate, {bong = false})
	for i = 1, 3 do
		local x = (i - 2) * a * 2.1 / 3
		local c = CAO(a, h, math.max(0, math.abs(x) - a * 0.2)) + 0.25
		P(cha, V(a * 0.72, c, 0.5), cf * CF(x, hj + c / 2, 0.06), o.nen or TOI, M.Slate, {bong = false})
	end
	VOM(cha, cf * CF(0, hj, -nho / 2 + 0.1), a, h, n, day, nho, mau, M.Slate)
	for s = -1, 1, 2 do
		P(cha, V(day, hj, nho), cf * CF(s * (a + day / 2), hj / 2, -nho / 2 + 0.1), mau, M.Slate)
		P(cha, V(day + 0.4, 0.5, nho + 0.4), cf * CF(s * (a + day / 2), hj, -nho / 2 + 0.05), TON(mau, 0.86), M.Slate)
	end
	P(cha, V(a * 2 + day * 2 + 0.8, 0.7, nho + 0.7), cf * CF(0, -0.35, -nho / 2 + 0.1), TON(mau, 1.05), M.Slate)
	P(cha, V(a * 2 + day * 2 + 0.4, 0.5, nho + 0.5), cf * CF(0, -0.95, -nho / 2 + 0.1) * G(0, 0, 180), TON(mau, 0.8), M.Slate, WG)
	if o.song then P(cha, V(0.32, hj + h * 0.92, 0.35), cf * CF(0, (hj + h * 0.92) / 2, -0.38), mau, M.Slate) end
	if o.chop then for i = 1, o.chop do P(cha, V(a * 2, 0.18, 0.9), cf * CF(0, i * hj / (o.chop + 0.4), -0.4) * G(-32, 0, 0), GOD, M.Wood) end end
	if o.sat then for i = 1, 2 do P(cha, V(0.14, hj + h * 0.6, 0.14), cf * CF((i - 1.5) * a * 0.9, (hj + h * 0.6) / 2, -0.4), SAT, M.Metal) end for i = 1, 3 do P(cha, V(a * 2, 0.14, 0.14), cf * CF(0, hj * i / 3.4, -0.46), SAT, M.Metal) end end
end
local function CUA(cha, cf, a, hj, h, day, nho, mau, o)
	o = o or {}
	return GOP(cha, table.concat({"cua", a, hj, h, day, nho, tostring(o.song), tostring(o.chop), tostring(o.sat)}, "_"), cf, function(m, g) CUA0(m, g, a, hj, h, day, nho, mau, o) end)
end
-- trụ chống giật cấp: cf ở chân, -Z ra ngoài. bac = {{cao, sâu},...}
local function CHONG(cha, cf, w, bac, mau)
	local y = 0
	for i, b in bac do
		local n = math.max(1, math.floor(b[1] / 6.5 + 0.5))
		for k = 1, n do
			local hh = b[1] / n
			local j = R(0, 0.14)
			P(cha, V(w + j, hh, b[2] + j + 1), cf * CF(0, y + (k - 0.5) * hh, -(b[2] + j) / 2 + 0.5), BI(mau, 0.05), M.Slate)
		end
		y += b[1]
		local sau = bac[i + 1] and bac[i + 1][2] or 0
		local dd = b[2] - sau
		if dd > 0.1 then
			P(cha, V(w + 0.5, 0.4, b[2] + 0.4), cf * CF(0, y + 0.1, -b[2] / 2 - 0.05), TON(mau, 1.06), M.Slate)
			P(cha, V(w, dd * 1.5, dd), cf * CF(0, y + 0.3 + dd * 0.75, -sau - dd / 2), TON(mau, 0.9), M.Slate, WG)
		end
	end
end
-- gờ ngang quanh một mặt
local function GO1(cha, cf, w, nho, mau)
	P(cha, V(w, 0.8, nho + 0.6), cf * CF(0, 0, -nho / 2 + 0.3), TON(mau, 1.06), M.Slate)
	P(cha, V(w - 0.1, 0.7, nho * 0.75), cf * CF(0, -0.74, -nho * 0.375) * G(0, 0, 180), TON(mau, 0.82), M.Slate, WG)
end
-- chóp nhọn
local function CHOP0(cha, cf, w, h, mau, it)
	P(cha, V(w, h * 0.34, w), cf * CF(0, h * 0.17, 0), BI(mau), M.Slate)
	P(cha, V(w * 1.28, h * 0.035, w * 1.28), cf * CF(0, h * 0.355, 0), TON(mau, 1.06), M.Slate)
	NON(cha, cf * CF(0, h * 0.37, 0), w * 0.98, w * 0.98, math.max(0.17, w * 0.09), math.max(0.17, w * 0.09), h * 0.6, TON(mau, 0.93), M.Slate)
	if not it then
		for i = 0, 3 do for k = 1, w > 2.8 and 2 or 1 do
			local r = w * 0.7 * (1 - k * 0.32)
			P(cha, V(w * 0.16, w * 0.26, w * 0.34), cf * G(0, 45 + 90 * i, 0) * CF(0, h * (0.37 + k * 0.17), -r + w * 0.05) * G(28, 0, 0), TON(mau, 0.78), M.Slate)
		end end
	end
	P(cha, V(w * 0.34, w * 0.34, w * 0.34), cf * CF(0, h * 0.95, 0) * G(45, 0, 35), mau, M.Slate)
	P(cha, V(w * 0.1, h * 0.09, w * 0.1), cf * CF(0, h * 1.0, 0), SAT, M.Metal)
end
local function CHOP(cha, cf, w, h, mau, it) return GOP(cha, "chop" .. w .. "_" .. h, cf, function(m, g) CHOP0(m, g, w, h, mau, it) end) end
-- tường đá xếp hàng có lỗ, có mép vỡ
local function TUONG(cha, cf, dai, ch, th, dinh, lo, mau, vl, lb)
	local y, i = 0, 0
	while y < 60 do
		local x, co = -dai / 2, false
		if i % 2 == 1 then x -= lb * 0.5 end
		while x < dai / 2 do
			local l = lb * R(0.75, 1.3)
			local a, b = math.max(x, -dai / 2), math.min(x + l, dai / 2)
			if dai / 2 - b < 0.8 then b = dai / 2 end
			local m = (a + b) / 2
			if b - a > 0.25 and y + ch * 0.6 < dinh(m) then
				co = true
				if not (lo and lo(m, y + ch / 2, (b - a) / 2)) then
					local j = R(0, 0.22)
					P(cha, V(b - a, ch, th + j), cf * CF(m, y + ch / 2, R(-0.04, 0.04)), BI(mau, 0.055), vl)
				end
			end
			x = b
			if x >= dai / 2 - 0.01 then break end
		end
		y += ch i += 1
		if not co then break end
	end
end
-- đèn lồng sắt
local function LONG0(cha, cf, k, sang)
	local m = NHOM("DenLong", cha)
	P(m, V(1.45, 0.3, 1.45) * k, cf * CF(0, 0.15 * k, 0), SAT, M.Metal)
	for sx = -1, 1, 2 do for sz = -1, 1, 2 do P(m, V(0.13, 1.5, 0.13) * k, cf * CF(sx * 0.5 * k, 1.05 * k, sz * 0.5 * k), SAT, M.Metal) end end
	for i = 0, 3 do P(m, V(0.07, 1.5, 0.07) * k, cf * G(0, 90 * i, 0) * CF(0, 1.05 * k, 0.5 * k), SAT, M.Metal) end
	P(m, V(0.92, 1.4, 0.92) * k, cf * CF(0, 1.05 * k, 0), C3(120, 92, 62), M.Glass, {trong = 0.72, bong = false})
	local n = P(m, V(0.2, 0.42, 0.2) * k, cf * CF(0, 1.05 * k, 0) * G(0, 45, 0), C3(214, 172, 128), M.Neon, {bong = false})
	P(m, V(0.34, 0.5, 0.34) * k, cf * CF(0, 0.55 * k, 0), C3(176, 164, 138), M.Sandstone)
	P(m, V(1.4, 0.16, 1.4) * k, cf * CF(0, 1.86 * k, 0), SAT, M.Metal)
	NON(m, cf * CF(0, 1.94 * k, 0), 1.7 * k, 1.7 * k, 0, 0, 0.95 * k, TON(SAT, 0.85), M.Metal)
	P(m, V(0.12, 0.5, 0.42) * k, cf * CF(0, 2.95 * k, 0), SAT, M.Metal)
	return n
end
local function LONG(cha, cf, k, sang)
	for _, p in GOP(cha, "long" .. k, cf, function(m, g) LONG0(m, g, k) end) do if p.Material == M.Neon then p.CastShadow = false if sang then DEN(p, DEN1, sang[1], sang[2], false) end end end
end
local function NEN(cha, p, h)
	TRON(cha, p, p + V(0, h, 0), 0.34, C3(170, 158, 132), M.Sandstone)
	P(cha, V(0.09, 0.26, 0.09), CF(p + V(0, h + 0.2, 0)) * G(0, 45, 0), C3(214, 178, 138), M.Neon, {bong = false})
end
-- cờ rách: cf = giữa mép trên, -Z ra ngoài
local function CO(cha, cf, w, l, n, mau)
	P(cha, V(w + 1.2, 0.3, 0.3), cf, SAT, M.Metal)
	for i = 1, n do
		local x, d = (i - 0.5 - n / 2) * w / n, l * (0.86 + 0.14 * math.sin(i * 2.3)) - (i == 2 and l * 0.12 or 0)
		local g = G(0, i % 2 == 0 and 24 or -24, 0)
		P(cha, V(w / n * 1.12, d, 0.14), cf * CF(x, -d / 2, -0.3) * g, TON(mau, i % 2 == 0 and 1.08 or 0.82), VAI)
		P(cha, V(0.14, w / n * (1.2 + (i % 3) * 0.5), w / n * 1.1), cf * CF(x, -d - w / n * (0.6 + (i % 3) * 0.25), -0.3) * g * G(0, 90, 0) * G(180, 0, 0), TON(mau, i % 2 == 0 and 0.95 or 0.75), VAI, WG)
	end
end
-- ấn ký "Đá Thở": vành gãy bị một sống dao dọc xẻ đôi
local function AN0(cha, cf, r, day, mau, vl)
	for i = 0, 11 do if i ~= 2 and i ~= 3 and i ~= 9 then
		local l = 2 * math.pi * r / 12 * 1.12
		P(cha, V(l, r * 0.17, day), cf * G(0, 0, i * 30 + 15) * CF(0, r, 0), mau, vl)
	end end
	NON(cha, cf * CF(0, 0, 0), r * 0.32, day * 1.3, 0, 0, r * 1.55, mau, vl)
	NON(cha, cf * G(0, 0, 180), r * 0.32, day * 1.3, 0, 0, r * 1.35, mau, vl)
	for s = -1, 1, 2 do P(cha, V(r * 0.62, r * 0.1, day * 0.8), cf * CF(s * r * 0.5, -r * 0.1, 0) * G(0, 0, s * 24), mau, vl) end
end
local function AN(cha, cf, r, day, mau, vl) return GOP(cha, "an" .. r .. "_" .. mau:ToHex() .. vl.Name, cf, function(m, g) AN0(m, g, r, day, mau, vl) end) end

-- ===== mặt đất =====
local function H(x, z)
	local d = math.min(
		math.sqrt(x * x + (z - 5) ^ 2) - 38,
		math.max(math.abs(x) - 11, z - 60),
		math.max(math.abs(x + 48) - 19, math.abs(z + 10) - 20),
		math.max(math.abs(x + 22) - 6, math.abs(z + 38) - 6),
		math.max(math.abs(x - 50) - 5, math.abs(z) - 34),
		math.max(math.abs(x - 78) - 15, math.abs(z + 72) - 18),
		math.max(math.abs(x - 34) - 5, math.abs(z + 42) - 5),
		math.max(math.abs(x) - 48, math.abs(z - 92) - 42))
	local k = math.clamp(d / 22, 0, 1) k = k * k * (3 - 2 * k)
	local n = math.noise(x / 34, z / 34, 3.7) * 6 + math.noise(x / 13, z / 13, 9.1) * 2.2
	local y = k * (2.5 + n)
	local xa = math.max(0, z - 165) / 60 + math.max(0, math.abs(x) - 135) / 60
	if xa > 0 then
		local g = 1 - math.abs(math.noise(x / 60, z / 60, 1.3)) * 2
		y += math.min(1.25, xa) * (18 + 62 * g * g + 14 * math.noise(x / 17, z / 17, 5)) * (z > 165 and math.clamp(math.abs(x + 10) / 70, 0.25, 1) or 0.42 + 0.4 * math.clamp((math.abs(x) - 170) / 60, 0, 1))
	end
	return y
end
do
	local x0, z0, nx, nz, y0, ny = -260, -160, 142, 125, -12, 28
	local mm, oo = table.create(nx), table.create(nx)
	for i = 1, nx do
		mm[i], oo[i] = table.create(ny), table.create(ny)
		for j = 1, ny do mm[i][j], oo[i][j] = table.create(nz, M.Air), table.create(nz, 0) end
	end
	for i = 1, nx do
		local x = x0 + i * 4 - 2
		for k = 1, nz do
			local z = z0 + k * 4 - 2
			local h = H(x, z)
			local doc = math.abs(H(x + 3, z) - h) + math.abs(H(x, z + 3) - h)
			local n1, n2 = math.noise(x / 19, z / 19, 21), math.noise(x / 9, z / 9, 31)
			local v
			local san = math.sqrt(x * x + (z - 5) ^ 2)
			if doc > 3.6 then v = M.Rock
			elseif san < 34 or (math.abs(x) < 7 + n2 * 4 and z < 40) then v = M.Cobblestone
			elseif san < 39 or math.abs(x) < 11 then v = n2 > 0.3 and M.Grass or n2 < -0.35 and M.Mud or M.Ground
			elseif doc > 2.4 then v = n2 > 0 and M.Rock or M.Ground
			elseif n1 > 0.02 and math.max(math.abs(x - 78) - 18, math.abs(z + 74) - 18) > 0 and math.max(math.abs(x + 26), math.abs(z + 40)) > 14 then v = M.Grass
			elseif n1 > -0.1 then v = n2 > 0 and M.Grass or M.Ground
			elseif n2 > 0.35 then v = M.Mud else v = M.Ground end
			if math.abs(x) < 46 and z > 52 and z < 132 then v = n2 > 0.1 and M.Ground or M.Mud end
			for j = 1, ny do
				local yb = y0 + (j - 1) * 4
				local o = math.clamp((h - 2 - yb) / 4, 0, 1) -- mặt đất hiện ra cao hơn mức ô 2 stud
				if o > 0 then mm[i][j][k], oo[i][j][k] = v, o end
			end
		end
	end
	T:WriteVoxels(Region3.new(V(x0, y0, z0), V(x0 + nx * 4, y0 + ny * 4, z0 + nz * 4)), 4, mm, oo)
end
for n, c in {Mud = C3(46, 42, 37), Ground = C3(76, 68, 57), Cobblestone = C3(84, 81, 77), Rock = C3(76, 74, 71), Brick = C3(92, 86, 78), Grass = C3(68, 70, 46), LeafyGrass = C3(78, 80, 54), Slate = C3(80, 77, 73)} do T:SetMaterialColor(M[n], c) end
pcall(function() (T :: any).Decoration = true end)
pcall(function() (T :: any).GrassLength = 0.12 end)
local YS = 0.03

-- ===== nhà nguyện cổng =====
local function NHANGUYEN()
	local c = NHOM("NhaNguyen")
	local function DAT(x0, x1, y0, y1, z0, z1, v) T:FillBlock(CF((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), V(x1 - x0, y1 - y0, z1 - z0), v or M.Brick) end
	DAT(16, 40, -4, 88, 56, 80) DAT(-36, -16, -4, 64, 60, 80) DAT(-16, 16, -4, 64, 60, 68)
	DAT(-16, -12, -4, 48, 68, 128) DAT(12, 16, -4, 48, 68, 128) DAT(-16, 16, -4, 48, 124, 128)
	DAT(-20, 20, -4, 4, 52, 60)
	DAT(-8, 8, 8, 28, 56, 68, M.Air) DAT(-4, 4, 28, 32, 56, 68, M.Air)
	P(c, V(26, 40, 1), CF(0, 24, 71), TOI, M.Slate)
	-- thềm và bậc
	P(c, V(38, 8, 8), CF(0, 4 - 0.04, 57), DAV, M.Slate)
	for i = 0, 9 do
		local x = -18
		while x < 18 do
			local l = math.min(R(6, 11), 18 - x) if 18 - x - l < 2.5 then l = 18 - x end
			P(c, V(l - 0.05, 0.8 * (i + 1), 1.75), CF(x + l / 2, 0.4 * (i + 1) + R(-0.05, 0.03), 38.4 + i * 1.6 + R(-0.08, 0.08)), BI(DA, 0.05), M.Slate, {phan = 0.03})
			x += l
		end
	end
	for s = -1, 1, 2 do
		for i = 0, 3 do P(c, V(3.4, 3.4 + i * 2.2, 4.1), CF(s * 19.8, (3.4 + i * 2.2) / 2, 39.4 + i * 4.1), BI(DAV), M.Slate) P(c, V(4.2, 0.6, 4.3), CF(s * 19.8, 3.7 + i * 2.2, 39.4 + i * 4.1), DA, M.Slate) end
		P(c, V(4.6, 5.4, 4.6), CF(s * 19.8, 2.7, 37.2), DA, M.Slate) P(c, V(5.4, 0.7, 5.4), CF(s * 19.8, 5.7, 37.2), TON(DA, 1.05), M.Slate) P(c, V(5.4, 1, 5.4), CF(s * 19.8, 0.5, 37.2), DAV, M.Slate)
		LONG(c, CF(s * 19.8, 6.05, 37.2), 1.35, s == 1 and {22, 0.8} or {22, 0.8})
	end
	-- cổng: bốn lớp vòm lùi dần, trụ nhỏ ở góc
	for k = 0, 3 do
		local a, z = 10.2 - k * 1.5, 55 + k * 1.75
		VOM(c, CF(0, 21, z), a, 12.5 - k * 1.3, 9, 1.6, 2, k % 2 == 0 and DA or DAV, M.Slate)
		for s = -1, 1, 2 do
			for j = 0, 2 do P(c, V(1.6, 4.4, 2 + j % 2 * 0.1), CF(s * (a + 0.8), 8 + 2.2 + j * 4.33, z), BI(k % 2 == 0 and DA or DAV), M.Slate) end
			TRON(c, V(s * (a - 0.05), 9.3, z - 1), V(s * (a - 0.05), 20, z - 1), 0.8, TON(DA, 1.06), M.Slate)
			for q = 0, 1 do P(c, V(1.5 - q * 0.35, 0.7, 1.5 - q * 0.35), CF(s * (a - 0.05), 8.35 + q * 0.7, z - 1), DAV, M.Slate) P(c, V(1.65 - q * 0.4, 0.65, 1.65 - q * 0.4), CF(s * (a - 0.05), 20.9 - q * 0.6, z - 1), TON(DA, 1.05), M.Slate) end
		end
	end
	-- cánh cửa gỗ, một cánh hé
	P(c, V(12, 14, 0.8), CF(0, 28, 63), DAD, M.Slate) P(c, V(11.6, 1.2, 1.6), CF(0, 21, 62.6), DA, M.Slate)
	AN(c, CF(0, 26, 62.4), 3, 0.5, DA, M.Slate)
	for s = -1, 1, 2 do
		local cf = CF(s * 5.7, 8.1, 63) * G(0, s == 1 and -48 or 4, 0)
		for i = 0, 4 do P(c, V(1.08, 12.4, 0.5 + i % 2 * 0.08), cf * CF(-s * (0.56 + i * 1.12), 6.2, 0), BI(GO, 0.1), M.Wood) end
		for i = 0, 2 do P(c, V(5.5, 0.55, 0.75), cf * CF(-s * 2.8, 2 + i * 4.2, 0), SAT, M.Metal) for q = 1, 2 do P(c, V(0.26, 0.26, 0.98), cf * CF(-s * (q * 2.3 - 0.6), 2 + i * 4.2, 0) * G(0, 0, 45), TON(SAT, 1.2), M.Metal) end end
	end
	local tr = P(c, V(1, 1, 1), CF(3, 13, 67.6), TOI, M.Slate, {trong = 1, bong = false}) DEN(tr, DEN1, 20, 1.1)
	-- mái cổng nhọn
	for i = 0, 11 do
		local x = -11 + (i + 0.5) * 22 / 12
		local d, t = 21 + CAO(11.4, 13.4, math.max(0, math.abs(x) - 0.9)) - 0.2, 42.5 - math.abs(x) * 1.36
		if t > d then P(c, V(22 / 12, t - d, 1.4), CF(x, (t + d) / 2, 55.3), DAV, M.Slate) end
	end
	for s = -1, 1, 2 do
		local a, b = V(s * 12.6, 26.4, 54.7), V(0, 43.6, 54.7)
		THANH(c, a + V(0, 0, 2.2), b + V(0, 0, 2.2), {6.4, 1}, DA, M.Slate) THANH(c, a + V(0, -1, 2.6), b + V(0, -1, 2.6), {6, 0.8}, DAD, M.Slate)
		for i = 1, 6 do local p = a:Lerp(b, i / 7) P(c, V(0.8, 1.3, 1), CF(p + V(s * 0.45, 0.75, -0.4)) * G(0, 0, -s * 22), BI(DA), M.Slate) end
		CHONG(c, CF(s * 13.5, 8, 56), 3.7, {{12, 3}, {8, 2.2}}, DA)
		CHOP(c, CF(s * 13.3, 28, 55), 2.7, 16, DA)
	end
	CHOP(c, CF(0, 42.8, 54.7), 1.3, 7, DA, true)
	AN(c, CF(0, 37.4, 54.5), 1.5, 0.4, TON(DA, 1.08), M.Slate)
	-- dãy vòm mù và cửa sổ bánh xe
	GO1(c, CF(0, 41, 60), 32, 1.6, DA)
	for i = -3, 3 do if math.abs(i) > 0 then CUA(c, CF(i * 4.1, 42.4, 60), 1.15, 3.6, 2, 0.6, 1.2, DA, {n = 3}) end end
	GO1(c, CF(0, 49.6, 60), 32, 1.8, DA)
	do
		local o = CF(0, 59, 59.8)
		P(c, V(0.8, 14.6, 14.6), o * G(0, 90, 0), TOI, M.Slate, {hinh = "Cylinder", bong = false})
		for k = 0, 1 do for i = 0, 23 do local r = 7.3 + k * 1.2 P(c, V(r * 0.275, 1.2, 1.8 - k * 0.9), o * G(0, 0, i * 15) * CF(0, r, -0.5 + k * 0.45), BI(k == 0 and DA or DAV, 0.06), M.Slate) end end
		for i = 0, 9 do if i ~= 3 then
			P(c, V(0.42, 4.6, 0.7), o * G(0, 0, i * 36) * CF(0, 4.3, -0.55), DA, M.Slate)
			for s = -1, 1, 2 do P(c, V(0.36, 2.4, 0.6), o * G(0, 0, i * 36 + 18) * CF(s * 0.95, 5.9, -0.55) * G(0, 0, s * 42), DA, M.Slate) end
		end end
		for i = 0, 7 do P(c, V(1.4, 0.5, 0.9), o * G(0, 0, i * 45) * CF(0, 1.7, -0.55), DA, M.Slate) end
		for _, i in {0, 1, 5, 6, 8} do P(c, V(1.5, 2.6, 0.12), o * G(0, 0, i * 36 + 18) * CF(0, 4, -0.48), C3(46, 40, 34), M.Neon, {bong = false}) end
	end
	-- đầu hồi
	for s = -1, 1, 2 do
		P(c, V(4, 17, 16), CF(s * 8, 72.5, 62) * G(0, -s * 90, 0), DAV, M.Slate, WG)
		THANH(c, V(s * 17, 63.4, 61), V(0, 82, 61), {6, 1.3}, DA, M.Slate)
		for i = 1, 6 do local p = V(s * 17, 63.4, 58.6):Lerp(V(0, 82, 58.6), i / 7) P(c, V(1, 1.7, 1.2), CF(p + V(s * 0.6, 1, 0)) * G(0, 0, -s * 24), BI(DA), M.Slate) end
		CHONG(c, CF(s * 14.6, 8, 60), 2.8, {{33, 2.4}, {22, 1.5}}, DA)
	end
	CHOP(c, CF(0, 81, 61), 2, 11, DA)
	CUA(c, CF(0, 69.6, 60), 1.1, 3.4, 2.2, 0.6, 1, DA, {n = 3})
	task.wait()
	-- tháp: mặt = {cf, rộng}
	local function MAT(x, z, r, q) return CF(x, 0, z) * G(0, q, 0) * CF(0, 0, -r) end
	local function THAP(x, z, r, cao, gio, cuaso, mats)
		for _, q in mats do
			local f = MAT(x, z, r, q)
			local an = q == 90 and x > 0
			if not an then P(c, V(r * 2 + 3, 5, 3.4), f * CF(0, 2.5, 0), DAV, M.Slate) P(c, V(r * 2 + 3, 1.3, 1.3), f * CF(0, 5.6, -1.05), DA, M.Slate, WG) end
			for _, g in gio do if not an or g > 60 then GO1(c, f * CF(0, g, 0), r * 2 + 1.6, 1.5, DA) end end
			for s = -1, 1, 2 do
				CHONG(c, f * CF(s * (r - 1.7), an and 62 or 0, 0), 3.6, an and {{19, 1.5}} or q == 180 and {{cao * 0.67, 2.4}, {cao * 0.25, 1.5}} or {{cao * 0.34, 3.4}, {cao * 0.33, 2.4}, {cao * 0.25, 1.5}}, DA)
			end
			cuaso(f, q)
		end
	end
	THAP(28, 68, 12, 88, {30, 58}, function(f, q)
		if math.abs(q) < 91 and q ~= 90 then
			CUA(c, f * CF(0, 13, 0), 1.3, 7, 3, 0.9, 1.4, DA, {sat = true})
			for s = -1, 1, 2 do CUA(c, f * CF(s * 3.1, 34, 0), 1.7, 13, 4, 0.9, 1.6, DA, {song = true}) end
		end
		VOM(c, f * CF(0, 73, -0.6), 6.3, 8, 7, 1, 1.4, DAV, M.Slate)
		for s = -1, 1, 2 do CUA(c, f * CF(s * 3, 62, 0), 2, 11, 5, 0.9, 1.7, DA, {chop = 6}) end
	end, {0, 90, -90, 180})
	THAP(-26, 70, 10, 64, {26, 46}, function(f, q)
		if q == 180 then return end
		CUA(c, f * CF(0, 11, 0), 1.2, 6, 3, 0.9, 1.4, DA, {sat = true})
		CUA(c, f * CF(0, 29.5, 0), 2.2, 9, 4.5, 1, 1.6, DA, {song = true})
		CUA(c, f * CF(0, 49.5, 0), 2.4, 6, 4.5, 1, 1.6, DA, {chop = 3})
	end, {0, 90, 180})
	task.wait()
	-- đỉnh tháp lớn
	for q = 0, 270, 90 do
		local f = MAT(28, 68, 12, q)
		GOP(c, "lancan", f, function(m, g)
			for i = -5, 5 do P(m, V(1.1, 1.2, 1.8), g * CF(i * 2.15, 85.9, -0.7), BI(DAV), M.Slate) end
			P(m, V(28, 1.4, 3.2), g * CF(0, 87.5, -0.6), DA, M.Slate) P(m, V(29, 0.6, 3.8), g * CF(0, 88.4, -0.7), TON(DA, 1.06), M.Slate)
			for i = -4, 4 do P(m, V(0.7, 3.2, 1), g * CF(i * 2.5, 90.3, -1.2), DA, M.Slate) end
			P(m, V(26, 0.8, 1.6), g * CF(0, 92.2, -1.2), TON(DA, 1.05), M.Slate)
		end)
		CHOP(c, CF(28, 88.6, 68) * G(0, q, 0) * CF(11.6, 0, -11.6), 3.6, 17, DA)
		-- cửa mái trên chóp
		CUA(c, CF(28, 93.5, 68) * G(0, q, 0) * CF(0, 0, -8.2), 1.3, 3.4, 2.6, 0.6, 2.4, DA, {n = 3, chop = 2})
		for i = 1, 5 do local t = i / 6 P(c, V(0.8, 1.5, 1.6), CF(28, 89 + t * 32, 68) * G(0, q + 45, 0) * CF(0, 0, -8.6 * math.sqrt(2) * (1 - t) - 0.2) * G(20, 0, 0), DA, M.Slate) end
		THANH(c, (CF(28, 89, 68) * G(0, q + 45, 0) * CF(0, 0, -12.2)).Position, V(28, 121.4, 68), 0.7, DAV, M.Slate)
	end
	DAT(20, 36, 86, 90, 60, 76)
	for i = 0, 3 do local a, b = 17.2 * (1 - i / 4), 17.2 * (1 - (i + 1) / 4) NON(c, CF(28, 89 + i * 8, 68), a + 0.5, a + 0.5, b + 0.1, b + 0.1, 8, TON(DAD, 1 - i * 0.02), M.RoofShingles) end
	P(c, V(0.3, 5, 0.3), CF(28, 123, 68), SAT, M.Metal) P(c, V(2, 0.3, 0.3), CF(28, 123.6, 68) * G(0, 30, 12), SAT, M.Metal)
	-- đỉnh tháp nhỏ: gãy, còn một góc
	for _, q in {0, 90, 180, 270} do
		TUONG(c, MAT(-26, 70, 8.6, q) * CF(0, 63.5, 0), 19.6, 2, 2.6, function(x) local w = (CF(-26, 0, 70) * G(0, q, 0) * CF(x, 0, -8.6)).Position return math.max(0.8, 5.5 + (w.X + 26) * 0.62 + (w.Z - 70) * 0.25 + 3 * math.noise(w.X / 3, w.Z / 3, 7)) end, nil, DA, M.Slate, 3.6)
	end
	GO1(c, MAT(-26, 70, 10, 0) * CF(0, 63.4, 0), 21.6, 1.6, DA) GO1(c, MAT(-26, 70, 10, 90) * CF(0, 63.4, 0), 21.6, 1.6, DA)
	CHOP(c, CF(-17.6, 72, 61.6), 3, 15, DA)
	for i = 1, 4 do THANH(c, V(-33 + i * 3, 64, 76 - i), V(-30 + i * 3.3, 74 + i % 2 * 3, 66 + i), 0.7, GOD, M.Wood) end
	-- thân dài, mái, trụ bay
	for s = -1, 1, 2 do
		for k = 0, 5 do for i = 0, 3 do
			if not (s == -1 and i == 2 and k > 1 and k < 5) then
				local t = (k + 0.5) / 6
				P(c, V(15, 0.5, 4.8), CF(s * (17.6 * (1 - t)), 47.6 + 20 * t + R(-0.1, 0.1), 75.5 + i * 14.9) * G(0, -s * 90, 0) * G(-48.6 + 3, 0, 0) * G(0, 180, 0) * G(0, 0, 0), BI(DAD, 0.07), M.RoofShingles)
			end
		end end
		for i = 0, 4 do local z = 84 + i * 10.4 if z < 128 then
			local f = CF(s * 16, 0, z) * G(0, -s * 90, 0)
			CHONG(c, f, 2.6, {{20, 5}, {14, 3.4}, {8, 1.6}}, DA)
			CUA(c, f * CF(s * 5.2, 18, 0), 1.6, 14, 4, 0.8, 1.2, DA, {song = true})
		end end
		P(c, V(1.6, 1, 62), CF(s * 16.8, 47.6, 98), DA, M.Slate)
	end
	for s = -1, 1, 2 do for i = 0, 4 do THANH(c, V(s * 17, 47.2, 98 + i * 3.6), V(0, 67, 98 + i * 3.6), 0.7, GOD, M.Wood) end end
	P(c, V(1.2, 1.4, 58), CF(0, 68, 98.6), DA, M.Slate)
	for i = 0, 10 do P(c, V(0.3, 2, 1.2), CF(0, 69.4, 72 + i * 5.2), SAT, M.Metal) end
	-- cờ rách hai bên cổng, đèn, rêu
	CO(c, CF(33, 28.6, 54.4), 3, 17, 4, RUOU) CO(c, CF(23, 28.6, 54.4), 3, 12.5, 4, RUOU)
	CO(c, CF(-21.6, 25, 58.4), 2.8, 13, 4, RUOU) CO(c, CF(-30.4, 25, 58.4), 2.8, 9, 4, RUOU)
	for s = -1, 1, 2 do
		THANH(c, V(s * 13.3, 19, 53.2), V(s * 13.3, 19.6, 50.6), 0.3, SAT, M.Metal) THANH(c, V(s * 13.3, 16.6, 53.2), V(s * 13.3, 19.3, 51), 0.2, SAT, M.Metal)
		P(c, V(0.12, 1.2, 0.12), CF(s * 13.3, 18.9, 50.8), SAT, M.Metal)
		LONG(c, CF(s * 13.3, 14.6, 50.8), 1.2, {24, 1})
	end
	for i = 1, 14 do NEN(c, V((i % 2 == 0 and 1 or -1) * R(8.2, 11.4), 8, R(52, 53.2)), R(0.4, 1.3)) end
end
NHANGUYEN()
task.wait()

-- ===== tường gãy có vòm =====
local function TUONGGAY()
	local c, cf = NHOM("TuongGay"), CF(50, 0, 0) * G(0, 90, 0)
	local function dinh(x) return 9 + (x + 32) / 64 * 19 + 4 * math.noise(x / 5, 2.2, 1) + (math.abs(x + 18) < 6 and 2 or 0) end
	local vv = {{-19, 0}, {0, 0}, {19, 0}}
	TUONG(c, cf, 66, 2, 3.4, dinh, function(x, y, n)
		for _, v in vv do if math.abs(x - v[1]) - n * 0.4 < 6.3 and y < 9 + CAO(6.6, 9.5, math.max(0, math.abs(x - v[1]) - n * 0.3)) then return true end end
	end, DA, M.Slate, 4.4)
	for i, v in vv do
		VOM(c, cf * CF(v[1], 9, 0), 5.4, 8.2, 8, 1.9, 4.3, DA, M.Slate, i == 1 and function(k, s) return not (s == -1 and k > 3) and not (k > 6) end or nil)
		VOM(c, cf * CF(v[1], 9, 0), 4.9, 7.6, 8, 0.6, 2, DAV, M.Slate, i == 1 and function(k, s) return not (s == -1 and k > 2) and not (k > 5) end or nil)
	end
	for _, x in {-32, -9.5, 9.5, 32} do
		CHONG(c, cf * CF(x, 0, -1.7), 3.2, x > 0 and {{8, 2.8}, {7, 1.6}} or {{7, 2.6}}, DAV)
		CHONG(c, cf * CF(x, 0, 1.7) * G(0, 180, 0), 3.2, {{8, 2.8}}, DAV)
		P(c, V(8.6, 0.8, 4.6), cf * CF(x, 8.7, 0), TON(DA, 1.06), M.Slate) P(c, V(8.8, 2, 5), cf * CF(x, 1, 0), DAV, M.Slate)
	end
	CHOP(c, cf * CF(32, 26, 0), 2.6, 11, DA)
end
TUONGGAY()

-- ===== đá vụn =====
local function DAVUN(cha, p, r, n, to, mau)
	for _ = 1, n do
		local g, k = R(0, 6.28), math.sqrt(R(0, 1)) * r
		local x, z, s = p.X + math.cos(g) * k, p.Z + math.sin(g) * k, to * R(0.35, 1) * (1.2 - 0.6 * k / r)
		P(cha, V(s * R(0.8, 1.6), s * R(0.5, 0.9), s * R(0.8, 1.3)), CF(x, p.Y + H(x, z) + s * 0.22 + math.max(0, (1 - k / r)) * to * 0.35, z) * G(R(-22, 22), R(0, 360), R(-22, 22)), BI(mau or DAV, 0.08), M.Slate, NGAU:NextInteger(1, 3) == 1 and WG or nil)
	end
end
-- ===== ngôi nhà =====
local function NHA()
	local c, o = NHOM("Nha"), CF(-48, 0, -10) * G(0, -90, 0) -- mặt trước (-Z riêng) nhìn ra đường (+X)
	local W2, D2 = 15, 12
	P(c, V(28.6, 9, 22.6), o * CF(0, 4.5, 0), TOI, M.Slate) P(c, V(29, 1, 23), o * CF(0, 9, 0), GOD, M.Wood)
	local function cua(x, y, n) return x > -8.6 and x < -3.4 and y < 8 or (x > 4 and x < 8.6 and y > 3 and y < 7) end
	TUONG(c, o * CF(0, 0, -D2 + 0.8), 30, 1.5, 1.7, function() return 9.2 end, cua, DAV, M.Slate, 3)
	TUONG(c, o * CF(0, 0, D2 - 0.8), 30, 1.8, 1.7, function() return 9.2 end, nil, DAV, M.Slate, 6)
	for s = -1, 1, 2 do TUONG(c, o * CF(s * (W2 - 0.8), 0, 0) * G(0, 90, 0), 21, 1.5, 1.7, function() return 9.2 end, nil, DAV, M.Slate, 5)
		for i = 0, 5 do for z = -1, 1, 2 do P(c, V(i % 2 == 0 and 3 or 2, 1.52, i % 2 == 0 and 2 or 3), o * CF(s * (W2 - (i % 2 == 0 and 1.3 or 0.8)), 0.75 + i * 1.5, z * (D2 - (i % 2 == 0 and 0.8 or 1.3))), BI(DA), M.Slate) end end
	end
	P(c, V(31.4, 1.3, 25.4), o * CF(0, 0.5, 0), DAD, M.Slate)
	-- cửa, bậc
	for s = -1, 1, 2 do P(c, V(0.8, 7.6, 2.2), o * CF(-6 + s * 2.6, 4.2, -D2 + 0.5), GO, M.Wood) end
	P(c, V(6.6, 1, 2.4), o * CF(-6, 8.1, -D2 + 0.4), GO, M.Wood)
	for i = 0, 3 do P(c, V(1.06, 6.9, 0.35 + i % 2 * 0.06), o * CF(-3.8, 0, -D2 - 0.1) * G(0, 38, 0) * CF(-0.55 - i * 1.08, 4.4, 0), BI(GO, 0.1), M.Wood) end
	for i = 0, 1 do P(c, V(4.2, 0.35, 0.5), o * CF(-3.8, 0, -D2 - 0.1) * G(0, 38, 0) * CF(-2.2, 2.6 + i * 3.6, 0), SAT, M.Metal) end
	P(c, V(6.4, 0.7, 2.6), o * CF(-6, 0.7, -D2 - 1.7), DA, M.Slate) P(c, V(7.6, 0.4, 4), o * CF(-6, 0.2, -D2 - 2.2), DAV, M.Slate)
	local function CS(cf, w, h, sang) -- cửa sổ gỗ
		P(c, V(w, h, 0.4), cf * CF(0, 0, 0.1), sang and C3(56, 51, 45) or TOI, sang and M.Neon or M.Slate, {bong = false})
		for s = -1, 1, 2 do P(c, V(0.45, h + 0.9, 0.8), cf * CF(s * (w / 2 + 0.2), 0, -0.2), GOD, M.Wood) P(c, V(w + 1.3, 0.45, 1), cf * CF(0, s * (h / 2 + 0.2), -0.25), GOD, M.Wood) end
		P(c, V(0.2, h, 0.3), cf * CF(0, 0, -0.15), GOD, M.Wood) P(c, V(w, 0.2, 0.3), cf * CF(0, h * 0.1, -0.15), GOD, M.Wood)
		if w > 2 then local g = R(20, 70) for k = 0, 2 do P(c, V(0.62, h + 0.4, 0.2), cf * CF(w / 2 + 0.4, 0, -0.5) * G(0, g, 0) * CF(0.4 + k * 0.64, 0, 0), BI(GO, 0.12), M.Wood) end end
	end
	CS(o * CF(6.3, 5, -D2 + 0.2), 3.6, 3, true)
	-- tầng gỗ nhô ra
	local Z, X, y1, y2 = D2 + 1.1, W2 + 0.9, 9.6, 18
	local function VACH(f, w, cs)
		P(c, V(w, y2 - y1, 0.7), f * CF(0, (y1 + y2) / 2, 0.75), VUA, M.Plaster)
		P(c, V(w + 0.6, 1.1, 1.2), f * CF(0, y1 + 0.1, 0.3), GO, M.Wood) P(c, V(w + 0.6, 0.9, 1.1), f * CF(0, y2 - 0.4, 0.35), GO, M.Wood) P(c, V(w, 0.55, 0.8), f * CF(0, 13, 0.3), GO, M.Wood)
		local n = math.floor(w / 5 + 0.5)
		for i = 0, n do P(c, V(0.85, y2 - y1, 1), f * CF(-w / 2 + i * w / n, (y1 + y2) / 2, 0.3), BI(GO, 0.07), M.Wood)
			if i < n then local x = -w / 2 + (i + 0.5) * w / n
				if cs and cs[i] ~= nil then CS(f * CF(x, 15.3, 0.4), 2.6, 3, cs[i])
				else THANH(c, (f * CF(x - 2, i % 2 == 0 and 13.2 or 17.2, 0.4)).Position, (f * CF(x + 2, i % 2 == 0 and 17.2 or 13.2, 0.4)).Position, {0.75, 0.6}, BI(GO, 0.08), M.Wood) end
				P(c, V(0.55, 4.6, 0.6), f * CF(x, 11.4, 0.42) * G(0, 0, i % 2 == 0 and 52 or -52), BI(GO, 0.08), M.Wood)
			end end
		for i = 0, n do P(c, V(0.8, 0.9, 2.2), f * CF(-w / 2 + i * w / n, 8.9, 0.9), GOD, M.Wood) end
	end
	VACH(o * CF(0, 0, -Z), X * 2, {[1] = false, [4] = false}) VACH(o * CF(0, 0, Z) * G(0, 180, 0), X * 2, {[2] = false})
	VACH(o * CF(X, 0, 0) * G(0, -90, 0), Z * 2, {[2] = false}) VACH(o * CF(-X, 0, 0) * G(0, 90, 0), Z * 2, {[1] = false})
	P(c, V(X * 2 - 2, y2 - y1 - 0.4, Z * 2 - 2), o * CF(0, (y1 + y2) / 2, 0), TOI, M.Slate)
	-- mái: hàng ván đá lợp võng, một mảng sập
	local sd, cr = Z + 1.8, 12.4
	local dai, doc = math.sqrt(sd * sd + cr * cr), math.deg(math.atan2(cr, sd))
	for s = -1, 1, 2 do
		for i = 0, 8 do local x = -X + 0.6 + i * (X * 2 - 1.2) / 8 if i == 0 or i == 8 or i < 6 then THANH(c, (o * CF(x, 17.2, s * (sd - 0.4))).Position, (o * CF(x, 17 + cr - 0.7, 0)).Position, 0.6, GOD, M.Wood) end end
		for k = 0, 7 do for i = 0, 6 do
			local x = (i - 3) * 5.05
			if not ((i == 1 and k > 2 and k < 6) or (i == 2 and k > 3 and k < 7) or (i == 0 and k == 4 and s == 1)) then
				local t = (k + 0.45) / 8
				local vong = -1.1 * math.cos(x / 17 * 1.5) * t
				P(c, V(5.1, 0.45, 2.95), o * CF(x, 17.5 + cr * t + vong + R(-0.1, 0.12), s * sd * (1 - t)) * G(0, s == 1 and 180 or 0, 0) * G(5 - doc, 0, 0) * G(0, R(-1.2, 1.2), 0), BI(C3(62, 58, 55), 0.12), M.RoofShingles)
			end
		end end
	end
	for i = 0, 6 do local x = (i - 3) * 5.05 P(c, V(5.2, 0.7, 1.3), o * CF(x, 17.9 + cr - 1.1 * math.cos(x / 17 * 1.5), 0) * G(0, R(-2, 2), 0), DAD, M.Slate) end
	for s = -1, 1, 2 do
		for q = -1, 1, 2 do
			P(c, V(0.7, cr - 1.2, Z - 0.6), o * CF(s * (X - 0.6), 18 + (cr - 1.2) / 2, q * (Z - 0.6) / 2) * G(0, q == -1 and 0 or 180, 0), VUA, M.Plaster, WG)
			THANH(c, (o * CF(s * (X + 0.9), 16.4, q * (sd + 0.3))).Position, (o * CF(s * (X + 0.9), 17.2 + cr, 0)).Position, {0.6, 1.3}, GO, M.Wood)
			THANH(c, (o * CF(s * (X - 0.2), 18, q * 6)).Position, (o * CF(s * (X - 0.2), 24, q * 1)).Position, 0.7, GO, M.Wood)
		end
		P(c, V(0.7, cr - 1, 0.8), o * CF(s * (X - 0.2), 18 + (cr - 1) / 2, 0), GO, M.Wood)
		for _, v in {{3.1, 20.6, 2.6, 3}, {-3.4, 19.6, 2.2, 1.9}, {-2.2, 23.4, 1.6, 1.7}} do
			P(c, V(0.12, v[4], v[3]), o * CF(s * (X - 0.22), v[2], v[1]) * G(R(-6, 6), 0, 0), C3(38, 33, 29), M.Slate, {bong = false})
			for k = 0, math.floor(v[4] / 0.42) - 1 do P(c, V(0.12, 0.17, v[3] * R(0.8, 1.05)), o * CF(s * (X - 0.12), v[2] - v[4] / 2 + 0.3 + k * 0.42, v[1] + R(-0.15, 0.15)) * G(R(-3, 3), 0, 0), BI(GO, 0.15), M.Wood) end
		end
	end
	TUONG(c, o * CF(X + 1.4, 0, 3), 5, 2.1, 3.8, function() return 34 end, nil, DAV, M.Slate, 4)
	P(c, V(6, 0.8, 5), o * CF(X + 1.4, 34.4, 3), DA, M.Slate) for s = -1, 1, 2 do P(c, V(1.6, 2, 1.8), o * CF(X + 1.4 + s * 1.4, 35.6, 3), DAV, M.Slate) end
	-- đèn treo, đống củi, dây leo khô
	THANH(c, (o * CF(-1.6, 8, -D2)).Position, (o * CF(-1.6, 8.2, -D2 - 2.4)).Position, 0.25, SAT, M.Metal)
	LONG(c, o * CF(-1.6, 4.7, -D2 - 2.2), 1.1, {20, 1})
	for i = 0, 11 do TRON(c, (o * CF(9.4 + (i % 4) * 1.1 + (i // 4 % 2) * 0.5, 0.6 + (i // 4) * 0.95, -D2 - 0.4)).Position, (o * CF(9.4 + (i % 4) * 1.1 + (i // 4 % 2) * 0.5, 0.6 + (i // 4) * 0.95, -D2 - 3 - i % 3 * 0.3)).Position, 1.05, BI(GO, 0.12), M.Wood) end
	for k = 1, 3 do local x, y = 13.4 + R(-1, 1), 0
		for _ = 1, 9 do local x2, yy = math.clamp(x + R(-1.6, 1.3), 6, 15), y + R(1.2, 2.3) local zf = yy > 9 and -Z - 0.25 or -D2 - 0.25 THANH(c, (o * CF(x, y, y > 9 and -Z - 0.25 or -D2 - 0.25)).Position, (o * CF(x2, yy, zf)).Position, 0.24, C3(50, 46, 36), M.Wood) if NGAU:NextInteger(1, 2) == 1 then P(c, V(1.3, 1, 0.3), o * CF(x2, yy, zf - 0.1) * G(R(-20, 20), R(-20, 20), R(0, 90)), BI(REU, 0.15), M.Grass) end x, y = x2, yy end end
	DAVUN(c, V(-35, 0, -20), 4, 14, 1.3)
end
NHA()
task.wait()

-- ===== tượng người gác =====
local function TUONGDA()
	local c, o0 = NHOM("Tuong"), CF(-22, 0, -38) * G(0, -38, 0)
	local S, v = C3(108, 102, 93), M.Slate
	GOP(c, "tuongbe", o0, function(m, o)
		P(m, V(11, 1.4, 11), o * CF(0, 0.6, 0), DAD, v) P(m, V(9.2, 1.2, 9.2), o * CF(0, 1.8, 0), DAV, v)
		NON(m, o * CF(0, 2.4, 0), 8, 8, 6.6, 6.6, 0.9, DA, v) P(m, V(6.4, 3, 6.4), o * CF(0, 4.7, 0), DAV, v)
		NON(m, o * CF(0, 7, 0) * G(180, 0, 0), 8, 8, 6.4, 6.4, 0.8, DA, v) P(m, V(8, 0.5, 8), o * CF(0, 7.2, 0), DA, v)
		for q = 0, 270, 90 do AN0(m, o * G(0, q, 0) * CF(0, 4.7, -3.25), 1.05, 0.3, DA, v) for s = -1, 1, 2 do P(m, V(0.7, 3, 0.7), o * G(0, q, 0) * CF(s * 3.1, 4.7, -3.1), DA, v) end end
	end)
	GOP(c, "tuongnguoi", o0 * CF(0, 7.4, 0), function(m, b)
		local function D(x, y, z) return (b * CF(x, y, z)).Position end
		-- áo dài xếp nếp, thắt ở eo
		NON(m, b, 4.2, 3.6, 2.2, 1.8, 8.8, TON(S, 0.6), v)
		for i = 0, 23 do local g, le = i / 24 * 6.283, i % 2 == 0
			local r1, r2 = le and 2.5 or 2.2, le and 1.3 or 1.1
			local giua = D(math.cos(g) * (r2 + 0.45), 4.6, math.sin(g) * (r2 + 0.4) * 0.85)
			NEP(m, D(math.cos(g) * r1, 0, math.sin(g) * r1 * 0.92), giua, 0.86, BI(TON(S, le and 1 or 0.74), 0.03), 45 - math.deg(g), v, 1)
			NEP(m, giua - V(0, 0.2, 0), D(math.cos(g) * r2, 9, math.sin(g) * r2 * 0.75), 0.66, BI(TON(S, le and 1.02 or 0.76), 0.03), 45 - math.deg(g), v, 1) end
		VO(m, b * CF(0, 8.5, 0), {{1.62, 0}, {1.62, 0.6}}, 14, 0, 360, 0.3, 0.76, TON(S, 0.7), v)
		for s = -1, 1, 2 do P(m, V(0.5, 4.4 + s * 0.5, 0.25), b * CF(s * 0.4, 6.4 - s * 0.2, -1.85) * G(7, s * 14, s * 2), TON(S, 0.85), v) end
		-- ngực giáp, cổ, vai vòm
		VO(m, b * CF(0, 9, 0), {{1.4, 0}, {1.75, 1.2}, {2.1, 2.5}, {1.85, 3.4}, {1.1, 4.1}}, 14, 0, 360, 0.3, 0.7, S, v)
		for k = 0, 2 do for s = -1, 1, 2 do P(m, V(1.5 - k * 0.15, 0.3, 0.2), b * CF(s * 0.72, 12 - k * 0.75, -1.55 + k * 0.12) * G(0, s * 22, s * 24), TON(S, 0.8), v) end end
		for s = -1, 1, 2 do
			for k = 0, 0 do local q = b * CF(s * 2.2, 12.2, 0) * G(0, 0, -s * 24)
				VO(m, q, {{1.2, -0.45}, {1.08, 0.1}, {0.7, 0.45}, {0.32, 0.6}}, 12, 0, 360, 0.24, 1.1, TON(S, 1.08 - k * 0.12), v) end
			local vai, ku, tay = D(s * 2.6, 11.9, -0.1), D(s * 3.3, 8.7, -1), D(s * 0.45, 9.8, -3.3)
			VO(m, TRUC(ku, vai), {{0.72, 0}, {0.82, 3.2}}, 9, 0, 360, 0.25, 1, TON(S, 0.95), v)
			VO(m, TRUC(tay, ku), {{0.24, 0.05}, {0.42, 0.35}, {0.55, 1.6}, {0.8, 3.7}}, 9, 0, 360, 0.25, 1, S, v)
			VO(m, CFrame.new(ku) * b.Rotation * G(0, 0, -s * 70), {{0.8, 0}, {0.65, 0.4}, {0.3, 0.6}}, 9, 0, 360, 0.2, 1, S, v)
			-- tay áo rủ
			for k = 0, 4 do local p = ku:Lerp(tay, k * 0.13) NEP(m, p - V(s * 0.25, 4.6 - k * 0.8, 0), p, 0.5, TON(S, k % 2 == 0 and 0.95 or 0.72), 45, v, 1) end
			P(m, V(0.62, 0.62, 0.62), CFrame.lookAt(tay, ku) * CF(0, 0, -0.35), TON(S, 0.9), v)
			for k = 0, 2 do P(m, V(0.85, 0.3, 0.85), CFrame.new(D(s * 0.18, 9.35 + (s + 1) * 0.5 + k * 0.3, -3.5)) * b.Rotation * G(0, 0, s * 4), TON(S, 0.95 + k * 0.05), v) end
		end
		-- áo choàng chỉ phủ lưng: nhìn trước vẫn thấy hai tay
		for i = 0, 16 do local g = rad(-4 + i * 188 / 16) local k = TON(S, i % 2 == 0 and 0.92 or 0.66)
			local tr, gi = D(math.cos(g) * 2.2, 12.6, math.sin(g) * 1.3 + 0.3), D(math.cos(g) * 2.35, 6.4, math.sin(g) * 2.1 + 0.7)
			NEP(m, gi, tr, 0.9, k, 45 - math.deg(g), v, 0.9) NEP(m, D(math.cos(g) * 3.3, R(0, 0.5), math.sin(g) * 2.8 + 0.8), gi + V(0, 0.2, 0), 1.15, k, 45 - math.deg(g), v, 0.9) end
		-- mũ trùm hở mặt, mặt nạ trong bóng
		local h = b * CF(0, 12.9, -0.45) * G(-14, 0, 0)
		VO(m, h, {{1.5, -0.3}, {1.22, 0.5}, {1.25, 1.5}, {1.02, 2.4}, {0.5, 3.1}}, 12, -42, 222, 0.28, 1.1, S, v)
		NON(m, h * CF(0, 3, 0.1) * G(16, 0, 0), 0.95, 1, 0.17, 0.17, 0.9, S, v)
		for s = -1, 1, 2 do NEP(m, (h * CF(s * 1, 0.2, -0.85)).Position, (h * CF(s * 0.92, 2, -0.95)).Position, 0.42, TON(S, 1.08), 45, v, 1) NEP(m, (h * CF(s * 0.92, 1.9, -0.95)).Position, (h * CF(0, 3.2, -0.75)).Position, 0.42, TON(S, 1.08), 45, v, 1) end
		P(m, V(1.6, 2.5, 0.9), h * CF(0, 1.2, 0.2), TON(S, 0.3), v)
		NON(m, h * CF(0, 2, -0.5) * G(180, 0, 0), 1.15, 0.7, 0.5, 0.45, 1.75, TON(S, 1.02), v)
		P(m, V(0.2, 0.8, 0.3), h * CF(0, 1.4, -0.95) * G(8, 0, 0), S, v) for s = -1, 1, 2 do P(m, V(0.36, 0.15, 0.1), h * CF(s * 0.28, 1.62, -0.84), TON(S, 0.3), v) end
		-- vành gãy sau đầu
		for i = 0, 26 do local g = i * 360 / 27 if i < 5 or i > 8 then P(m, V(0.86, 0.5, 0.42), b * CF(0, 14.7, 1.3) * G(0, 0, g) * CF(0, 3.05, 0), BI(TON(S, 0.95)), v) if i % 3 == 0 then NON(m, b * CF(0, 14.7, 1.3) * G(0, 0, g) * CF(0, 3.2, 0), 0.42, 0.34, 0.06, 0.06, i % 2 == 0 and 1.7 or 1, S, v) end end end
		for _, g in {45, -45, -90} do P(m, V(0.26, 2.2, 0.26), b * CF(0, 14.7, 1.3) * G(0, 0, g) * CF(0, 1.9, 0), TON(S, 0.8), v) end
		-- đại kiếm đá chống trước mặt
		LUOI(m, b * CF(0, 8.4, -3.5) * G(180, 0, 0), 6.7, 1.5, 0.7, TON(S, 1.45), v, 1.6)
		P(m, V(3.9, 0.55, 0.7), b * CF(0, 8.6, -3.5), TON(S, 1.3), v) for s = -1, 1, 2 do NON(m, b * CF(s * 1.95, 8.6, -3.5) * G(0, 0, -s * 90), 0.55, 0.6, 0.9, 0.7, 0.5, S, v) end
		P(m, V(0.42, 3, 0.42), b * CF(0, 10.2, -3.5), S, v) P(m, V(0.85, 0.85, 0.85), b * CF(0, 11.9, -3.5) * G(45, 0, 45), S, v)
	end, {goc = 32})
	for i = 1, 5 do P(c, V(R(0.8, 1.6), 0.24, R(0.8, 1.6)), o0 * CF(R(-3, 3), 7.5, R(-3.5, -2.8)) * G(R(-5, 5), R(0, 90), 0), BI(REU, 0.1), M.Grass) end
	for i = 1, 8 do NEN(c, (o0 * CF(R(-3.6, 3.6), 2.4, -4.2)).Position, R(0.3, 1)) end
	local l = P(c, V(0.2, 0.2, 0.2), o0 * CF(0, 5.6, -8.5), TOI, M.Slate, {trong = 1, bong = false}) DEN(l, C3(226, 192, 150), 20, 0.5)
end
TUONGDA()

-- ===== cây cổ thụ =====
local function CAY()
	local c, g0 = NHOM("Cay"), V(34, 0, -42)
	local V1, V2 = C3(70, 61, 52), C3(54, 47, 41)
	GOP(c, "caylon", CF(g0), function(m, o)
		local function KH(p, q, w, mau)
			local l = (q - p).Magnitude + w * 0.45
			for k = 0, w > 0.55 and 1 or 0 do P(m, V(w, l, w) * V(1 - k * 0.04, 1, 1 - k * 0.04), TRUC(p, q, k * 45) * CF(0, (q - p).Magnitude / 2, 0), k == 0 and mau or TON(mau, 0.9), M.Rock) end
		end
		local function CANH(p, d, l, w, cap)
			local n = ({6, 4, 3, 2, 1})[cap]
			local cong = V(R(-1, 1), R(-0.3, 0.5), R(-1, 1)) * 0.2
			for i = 1, n do
				local q = p + d * (l / n)
				KH(p, q, w, BI(cap < 3 and V1 or V2, 0.05))
				if cap < 4 and i > 1 and i < n and NGAU:NextNumber() < 0.75 then CANH(q, (d + V(R(-1, 1), R(-0.2, 0.7), R(-1, 1)).Unit * 1.1).Unit, l * R(0.4, 0.6), w * 0.45, math.min(5, cap + 2)) end
				p, w = q, w * (cap < 3 and 0.86 or 0.78)
				d = (d + cong + V(R(-0.2, 0.2), R(-0.12, 0.16), R(-0.2, 0.2))).Unit
			end
			if cap >= 5 then return end
			for k = 1, 2 do CANH(p, (d * 0.8 + V(R(-1, 1), R(-0.25, 0.5), R(-1, 1)).Unit * 0.85).Unit, l * R(0.6, 0.8), w * R(0.68, 0.86), cap + 1) end
		end
		local b = o.Position
		for i = 0, 8 do -- thân: chín bó xoắn, phình ở gốc
			local a, ph = i / 9 * 6.283, R(0.85, 1.2)
			local p
			for k = 0, 9 do
				local t = k / 9
				local rr = (1.4 + 2 * (1 - t) ^ 4 - 0.7 * t ^ 3) * ph
				local aa = a + t * 2.1
				local q = b + V(math.cos(aa) * rr + math.sin(t * 2.4) * 1.1, -0.8 + t * (14.4 + i % 3 * 0.9), math.sin(aa) * rr + math.sin(t * 4) * 0.5)
				if p then KH(p, q, (1.75 - t * 0.35) * ph, BI(i % 2 == 0 and V1 or V2, 0.04)) end
				p = q
			end
			local d2, w2 = V(math.cos(a), -0.2, math.sin(a)), 1.5 * ph -- rễ
			local p2 = b + V(math.cos(a) * 2.6, 1.2, math.sin(a) * 2.6)
			for k = 1, 5 do local q = p2 + d2 * R(1.1, 1.9) q = V(q.X, b.Y + math.max(-0.5, 1 - k * 0.3), q.Z) KH(p2, q, w2, BI(V2, 0.06)) p2, w2 = q, w2 * 0.76 d2 = (d2 + V(R(-0.45, 0.45), 0, R(-0.45, 0.45))).Unit end
		end
		P(m, V(2.4, 14, 2.4), CF(b + V(0.7, 7, 0.3)), V2, M.Rock)
		NGAU = Random.new(41)
		local dd = b + V(0.8, 12.2, -0.3)
		CANH(dd, V(-0.75, 0.62, 0.1).Unit, 18.5, 2.3, 1) CANH(dd, V(0.72, 0.66, -0.25).Unit, 17.5, 2.2, 1) CANH(dd, V(0.05, 1, 0.42).Unit, 19, 2.3, 1) CANH(dd, V(-0.1, 0.72, -0.7).Unit, 14, 1.6, 2)
	end, {goc = 50, va = false})
	P(c, V(16, 4.6, 4.6), CF(g0 + V(0.6, 7.6, 0.2)) * G(0, 0, 90), V2, M.Rock, {trong = 1, bong = false, hinh = "Cylinder"})
end
CAY()
task.wait()

-- ===== giáp =====
local GIA, GIA2, RI = C3(92, 88, 84), C3(50, 51, 53), C3(74, 56, 46)
local function TAM(cha, cf, w, h, t, mau, vien, gap)
	gap = gap or 34
	P(cha, V(w * 0.5, h, t), cf, mau, M.Metal)
	for s = -1, 1, 2 do P(cha, V(w * 0.34, h * 0.96, t), cf * CF(s * w * 0.24, 0, 0) * G(0, -s * gap, 0) * CF(s * w * 0.16, 0, 0), TON(mau, 0.9), M.Metal) end
	if vien then
		P(cha, V(w * 0.52, h * 0.13, t * 1.7), cf * CF(0, -h * 0.45, 0), RI, M.Slate)
		for s = -1, 1, 2 do P(cha, V(w * 0.35, h * 0.13, t * 1.7), cf * CF(s * w * 0.24, -h * 0.44, 0) * G(0, -s * gap, 0) * CF(s * w * 0.16, 0, 0), RI, M.Slate) end
	end
end
-- ===== boss: Kẻ Giữ Hơi Tàn =====
local function BOSS()
	local c, o0 = NHOM("Boss"), CF(14, YS, 18) * G(0, 10, 0)
	local G1, G2, GS, KM = C3(100, 95, 88), C3(66, 64, 62), C3(76, 57, 47), M.Metal
	local va = C3(72, 24, 28)
	local goc, U, Hh = 32, CF(0, 9, 0) * G(-10, 0, 0), CF(0, 5, -0.45) * G(4, 0, 0)
	GOP(c, "boss", o0, function(m, g)
		local function D(x, y, z) return (g * CF(x, y, z)).Position end
		for s = -1, 1, 2 do -- chân
			local ho, go, co = D(s * 1.1, 8.3, 0), D(s * 1.65, 4.6, -0.6 - s * 0.35), D(s * 1.85, 0.8, -0.1)
			VO(m, TRUC(go, ho), {{0.85, 0}, {1.05, 1.2}, {1.15, 3.6}}, 9, 0, 360, 0.22, 1, G2, KM)
			VO(m, TRUC(co, go), {{0.74, 0}, {0.7, 0.5}, {1.02, 2}, {0.92, 3.1}, {1.1, 3.7}}, 10, 0, 360, 0.2, 1, G1, KM)
			for _, y in {0.35, 3.45} do VO(m, TRUC(co, go), {{y < 1 and 0.82 or 1.14, y}, {y < 1 and 0.8 or 1.2, y + 0.28}}, 10, 0, 360, 0.2, 1, GS, M.Slate) end
			local kn = CFrame.new(go) * g.Rotation * G(-90, 0, 0)
			VO(m, kn * CF(0, 0.7, 0), {{0.95, 0}, {0.8, 0.4}, {0.45, 0.62}}, 9, 0, 360, 0.2, 1.1, G1, KM) NON(m, kn * CF(0, 1.1, 0), 1, 1.1, 0.05, 0.05, 1.1, TON(G1, 0.9), KM)
			for k = 0, 3 do P(m, V(1.5 - k * 0.14, 1 - k * 0.2, 0.8), g * CF(s * 1.88, (1 - k * 0.2) / 2, 0.3 - k * 0.62) * G(0, -s * 9, 0), k % 2 == 0 and G2 or G1, KM) end
			P(m, V(1, 0.4, 0.8), g * CF(s * 2.02, 0.2, -2.25) * G(0, -s * 9, 0), G1, KM, WG)
			-- giáp hông: ba lá chồng
			for k = 0, 2 do local a0 = s == 1 and 287 or 165 VO(m, g * CF(0, 8.7 - k * 0.8, 0), {{1.8 + k * 0.2, 0}, {2.15 + k * 0.22, -1.05}}, 5, a0, a0 + 88, 0.18, 0.86, k == 1 and GS or G1, k == 1 and M.Slate or KM) VO(m, g * CF(0, 8.7 - k * 0.8, 0), {{2.16 + k * 0.22, -0.95}, {2.2 + k * 0.22, -1.12}}, 5, a0, a0 + 88, 0.24, 0.86, TON(GS, 0.6), M.Slate) end
		end
		for i = 0, 25 do local a = rad(i * 360 / 26 + 7) local x, z = math.cos(a), math.sin(a) -- váy ướt
			if not (z < -0.5 and math.abs(x) > 0.2) then local day = 0.9 + 2.6 * math.abs(math.noise(i * 0.77, 4.1)) * 2
				NEP(m, D(x * 2.7, day, z * 2.4), D(x * 1.4, 8.7, z * 1.15), 0.9, TON(va, i % 2 == 0 and 1.1 or 0.85), 45 - math.deg(a), VAI, 0.9) end end
		for i = -1, 1 do local l = 6 - math.abs(i) * 1.2 P(m, V(0.66, l, 0.14), g * CF(i * 0.56, 8.4 - l / 2, -1.75 - l * 0.045) * G(5, i * 18, 0), TON(va, i == 0 and 1.15 or 0.88), VAI) P(m, V(0.14, 1.2, 0.66), g * CF(i * 0.56, 7.85 - l, -1.8 - l * 0.088) * G(0, 90, 0) * G(180, 0, 0), TON(va, 0.95), VAI, WG) end
		VO(m, g * CF(0, 8.6, 0), {{1.82, 0}, {1.82, 0.55}}, 14, 0, 360, 0.24, 0.8, GOD, M.Leather) P(m, V(1, 1, 0.3), g * CF(0, 8.85, -1.6) * G(0, 0, 45), GS, KM)
		-- thân
		local u = g * U
		NON(m, u, 2.7, 1.9, 3, 2, 4.4, TOI, M.Leather)
		for k = 0, 2 do VO(m, u, {{1.62 + k * 0.07, 0.15 + k * 0.52}, {1.75 + k * 0.08, 0.8 + k * 0.52}}, 14, 0, 360, 0.18, 0.76, k == 1 and GS or G2, k == 1 and M.Slate or KM) end
		VO(m, u, {{1.75, 1.55}, {2.2, 2.3}, {2.45, 3.2}, {2.2, 4}, {1.45, 4.7}}, 16, 0, 360, 0.24, 0.72, G1, KM)
		for s = -1, 1, 2 do for k = 0, 2 do P(m, V(1.75 - k * 0.2, 0.42, 0.18), u * CF(s * 1.12, 4.15 - k * 0.72, ({-1.52, -1.78, -1.72})[k + 1]) * G(({20, 4, -14})[k + 1], s * 24, s * 22), G2, KM) end
			P(m, V(0.24, 3, 0.36), u * CF(s * 0.24, 3, -1.88) * G(-3, 0, s * 3), G2, KM) end
		VO(m, u * CF(0, 4.35, -0.1), {{1.75, 0}, {1.3, 0.6}, {1.42, 1.2}}, 12, 0, 360, 0.18, 0.88, G2, KM) VO(m, u * CF(0, 4.35, -0.1), {{1.46, 1.12}, {1.5, 1.3}}, 12, 0, 360, 0.24, 0.88, GS, M.Slate)
		-- vai: vòm chồng lớp, vai phải to lệch
		for _, w in {{-1, 0.92, 2}, {1, 1.38, 4}} do local s, kc = w[1], w[2]
			for k = w[3] - 1, 0, -1 do
				local q = u * CF(s * (2.35 + k * 0.42 * kc), 4.55 - k * 0.68 * kc + 0.3 * kc, 0) * G(0, 0, -s * (14 + k * 17))
				local f = kc * (1 - k * 0.06)
				VO(m, q, {{1.45 * f, -0.4 * kc}, {1.32 * f, 0.12 * kc}, {0.9 * f, 0.5 * kc}, {0.35 * f, 0.68 * kc}}, 12, 0, 360, 0.18, 1.12, k % 2 == 0 and G1 or GS, k % 2 == 0 and KM or M.Slate)
				VO(m, q, {{1.5 * f, -0.5 * kc}, {1.5 * f, -0.3 * kc}}, 12, 0, 360, 0.24, 1.12, TON(GS, 0.6), M.Slate)
			end
			if s == 1 then for i = 0, 3 do NON(m, u * CF(2.5, 5.2, 0) * G(0, 0, -14) * G(-38 + i * 25, 0, 0) * CF(0, 0.55, 0), 0.5, 0.5, i == 2 and 0.26 or 0.05, i == 2 and 0.26 or 0.05, ({1.5, 2.1, 0.9, 1.4})[i + 1], G2, KM) end end
		end
		-- tay
		for _, t in {{-1, V(-3.95, 9.9, -0.6), V(-4.75, 8, -2.7)}, {1, V(4.3, 9.4, -0.1), V(4.7, 6.3, -1.3)}} do
			local s, vai, ku, tay = t[1], (u * CF(t[1] * 2.6, 3.9, 0)).Position, D(t[2].X, t[2].Y, t[2].Z), D(t[3].X, t[3].Y, t[3].Z)
			local l1, l2 = (vai - ku).Magnitude, (ku - tay).Magnitude
			VO(m, TRUC(ku, vai), {{0.7, 0}, {0.85, l1}}, 9, 0, 360, 0.2, 1, G2, KM)
			VO(m, TRUC(tay, ku), {{0.62, 0.25}, {0.66, 0.7}, {1, l2 - 0.4}, {1.15, l2 + 0.1}}, 10, 0, 360, 0.2, 1, G1, KM) VO(m, TRUC(tay, ku), {{1.12, l2 - 0.2}, {1.2, l2 + 0.12}}, 10, 0, 360, 0.24, 1, GS, M.Slate) VO(m, TRUC(tay, ku), {{0.72, 0.2}, {0.72, 0.45}}, 10, 0, 360, 0.24, 1, GS, M.Slate)
			NON(m, CFrame.new(ku) * g.Rotation * G(0, 0, -s * 60) * CF(0, 0.6, 0), 1.1, 1.1, 0.1, 0.1, 1.3, G1, KM)
			for k = 0, 3 do P(m, V(1.25, 0.28, 1.2), CFrame.new(tay) * g.Rotation * CF(0, -0.45 + k * 0.3, 0) * G(0, s * 12, 0), k % 2 == 0 and G2 or TON(G1, 0.85), KM) end
		end
		-- mũ khe dọc, vành gai gãy
		local h = u * Hh
		VO(m, h, {{1, 0}, {1.06, 0.7}, {1.1, 1.5}, {0.98, 2.2}, {0.55, 2.8}}, 12, 0, 360, 0.18, 1.12, G1, KM) NON(m, h * CF(0, 2.7, 0), 1, 1.1, 0.2, 0.3, 0.5, G2, KM)
		for s = -1, 1, 2 do P(m, V(0.95, 2.5, 0.2), h * CF(s * 0.5, 1.05, -1.18) * G(-2, s * 34, 0), G2, KM) P(m, V(0.17, 2.6, 0.3), h * CF(s * 0.17, 1.05, -1.5) * G(-2, 0, s * 1.5), GS, M.Slate)
			P(m, V(1, 0.34, 0.24), h * CF(s * 0.55, 2.15, -1.2) * G(0, s * 34, s * 16), GS, KM) end
		VO(m, h, {{1.2, 1.95}, {1.26, 2.35}}, 14, -20, 270, 0.22, 1.14, TON(GS, 0.8), KM)
		for i = 0, 8 do local g2, l = -14 + i * 34, ({1.2, 2.6, 1.9, 3.3, 2.9, 1.1, 2.4, 1.5, 0.9})[i + 1] local a = rad(g2) NON(m, h * CF(math.cos(a) * 1.24, 2.25, math.sin(a) * 1.4) * G(math.sin(a) * 10, 0, -math.cos(a) * 10) * G(0, -g2, 0), 0.26, 0.46, 0.05, 0.05, l, G2, KM) end
		-- áo choàng nặng nước, vạt quét đất
		for i = 0, 18 do local a = rad(-8 + i * 196 / 18) local x, z = math.cos(a), math.sin(a) local k = TON(va, (i % 2 == 0 and 1 or 0.76) * R(0.94, 1.06))
			local y = 0.15 + 2 * math.abs(math.noise(i * 0.63, 9.4)) * (math.abs(x) > 0.5 and 1.6 or 0.6)
			local tr, gi = (u * CF(x * 2.1, 4.9, z * 1.2 + 0.3)).Position, D(x * 3.05, 6.6, z * 2.5 + 0.8)
			NEP(m, gi, tr, 1.05, k, 45 - math.deg(a), VAI, 0.8) NEP(m, D(x * 3.9, y, z * 4.4 + 1), gi + V(0, 0.25, 0), 1.25, k, 45 - math.deg(a), VAI, 0.8) end
		-- câu liêm chuông: cán dài, lưỡi cong lớn, chuông nứt
		local p0, p1 = D(-5, 0.1, -2.9), D(-4.75, 14, -2.7)
		TRON(m, p0, p1, 0.44, GOD, M.Wood) local f = TRUC(p0, p1)
		NON(m, f * CF(0, 0.9, 0) * G(180, 0, 0), 0.75, 0.75, 0.1, 0.1, 0.9, SAT, KM)
		for i = 0, 11 do P(m, V(0.54, 0.2, 0.54), f * CF(0, 5.2 + i * 0.42, 0) * G(0, 20 * i, 5), GO, M.Leather) end
		local kf = CFrame.new((f * CF(0, 12.2, 0)).Position) * g.Rotation
		VO(m, kf, {{0.46, 0}, {0.6, 0.3}, {0.5, 1.6}, {0.62, 2.2}, {0.3, 2.6}}, 8, 0, 360, 0.2, 1, G2, KM)
		LUOICONG(m, kf * CF(5.3, 2.4, 0), 5.5, 205, 98, 44, function(t) return t < 0.12 and 0.9 + t * 9 or (t > 0.4 and t < 0.46) and 1.7 or 2.35 * (1 - ((t - 0.25) / 0.78) ^ 2) + 0.15 end, 0.36, C3(112, 108, 101), KM)
		P(m, V(1.6, 0.3, 0.3), kf * CF(-0.9, 0.35, 0), SAT, KM) P(m, V(0.12, 0.9, 0.12), kf * CF(-1.55, -0.1, 0), SAT, KM)
		VO(m, kf * CF(-1.55, -0.5, 0), {{0.2, 0}, {0.42, -0.15}, {0.5, -0.9}, {0.62, -1.4}, {0.85, -1.75}}, 12, 0, 360, 0.12, 1, C3(96, 82, 60), KM) P(m, V(0.24, 0.5, 0.24), kf * CF(-1.55, -2.1, 0), SAT, KM)
		-- xích ở tay kia
		for i = 0, 12 do P(m, V(0.36, 0.52, 0.13), g * CF(4.75, 5.8 - i * 0.38, -1.3) * G(0, i * 90, 0), SAT, KM) end
		VO(m, g * CF(4.75, 0.05, -1.3), {{0.5, 0}, {0.72, 0.4}, {0.5, 0.9}, {0.2, 1.15}}, 8, 0, 360, 0.2, 1, GS, M.Slate)
	end, {goc = goc})
	local u = o0 * U
	P(c, V(0.17, 2.4, 0.1), u * CF(0, 3, -1.94) * G(-3, 0, 0), C3(104, 80, 62), M.Neon, {bong = false})
	P(c, V(0.13, 1.8, 0.1), u * Hh * CF(0, 1.05, -1.52) * G(-2, 0, 0), C3(112, 88, 70), M.Neon, {bong = false})
	local l = P(c, V(0.2, 0.2, 0.2), u * CF(0, 4, -3.4), TOI, M.Slate, {trong = 1, bong = false}) DEN(l, C3(236, 176, 120), 8, 0.4)
	return c
end
BOSS()

-- ===== hiệp sĩ người chơi =====
local function KIEM(cha, cf, l, w) -- cf: chỗ chắn tay, Y dọc lưỡi
	LUOI(cha, cf, l, w, w * 0.26, C3(120, 118, 114), M.Metal)
	P(cha, V(w * 0.3, l * 0.5, w * 0.31), cf * CF(0, l * 0.3, 0), C3(70, 66, 62), M.Metal)
	for s = -1, 1, 2 do TRU(cha, (cf * CF(0, 0, 0)).Position, (cf * CF(s * w * 1.7, w * 0.35, 0)).Position, w * 0.45, w * 0.45, w * 0.26, w * 0.26, C3(70, 62, 55), M.Metal) end
	P(cha, V(w * 0.8, w * 0.7, w * 0.5), cf, SAT, M.Metal)
	TRON(cha, cf.Position, (cf * CF(0, -l * 0.3, 0)).Position, w * 0.32, GOD, M.Leather)
	for i = 1, 6 do P(cha, V(w * 0.38, w * 0.09, w * 0.38), cf * CF(0, -l * 0.045 * i, 0) * G(0, i * 30, 12), GO, M.Leather) end
	NON(cha, cf * CF(0, -l * 0.3, 0) * G(180, 0, 0), w * 0.3, w * 0.3, w * 0.62, w * 0.62, w * 0.02, C3(70, 62, 55), M.Metal) P(cha, V(w * 0.55, w * 0.55, w * 0.55), cf * CF(0, -l * 0.31, 0) * G(45, 0, 45), C3(70, 62, 55), M.Metal)
end
local function KHIEN(cha, cf, r, gon) -- cf: tâm, mặt -Z
	for i = -4, 4 do local x = i * r * 2 / 9 local hh = math.sqrt(math.max(0.05, r * r - (math.abs(x) - r * 0.03) ^ 2)) * 2 P(cha, V(r * 2 / 9 * 0.97, hh, r * 0.1), cf * CF(x, 0, (i * i) * r * 0.008) * G(0, -i * 2.4, 0), BI(TON(GO, 0.92), 0.13), M.Wood) end
	if gon then for i = 0, 13 do P(cha, V(r * 0.47, r * 0.15, r * 0.2), cf * G(0, 0, i * 360 / 14) * CF(0, r * 0.96, r * 0.06), SAT, M.Metal) end end
	for i = 0, gon and -1 or 21 do P(cha, V(r * 0.3, r * 0.13, r * 0.18), cf * G(0, 0, i * 360 / 22) * CF(0, r * 0.98, r * 0.06), BI(SAT, 0.08), M.Metal) if i % 2 == 0 then P(cha, V(r * 0.06, r * 0.06, r * 0.24), cf * G(0, 0, i * 360 / 22) * CF(0, r * 0.98, r * 0.06), RI, M.Metal) end end
	for i = 0, 2 do P(cha, V(r * 0.14, r * 1.9, r * 0.07), cf * G(0, 0, i * 60) * CF(0, 0, -r * 0.07), SAT, M.Metal) end
	NON(cha, cf * CF(0, 0, -r * 0.05) * G(-90, 0, 0), r * 0.62, r * 0.62, r * 0.16, r * 0.16, r * 0.26, TON(SAT, 1.15), M.Metal) NON(cha, cf * CF(0, 0, -r * 0.05) * G(-90, 45, 0), r * 0.62, r * 0.62, r * 0.16, r * 0.16, r * 0.24, SAT, M.Metal)
end
local function HIEPSI()
	local c, o0 = NHOM("HiepSi"), CF(3, YS, -62) * G(0, 180, 0)
	local G1, G2, va, KM, PL = C3(112, 107, 100), C3(74, 72, 70), C3(58, 24, 27), M.Metal, M.Plaster
	GOP(c, "hiepsi", o0, function(m, g)
		local function D(x, y, z) return (g * CF(x, y, z)).Position end
		for s = -1, 1, 2 do
			local ho, go, co = D(s * 1.1, 8.3, 0), D(s * 1.5, 4.7, -0.5 - s * 0.5), D(s * 1.7, 0.8, 0.1 - s * 0.7)
			VO(m, TRUC(go, ho), {{0.8, 0}, {0.98, 1.4}, {1.05, 3.6}}, 8, 0, 360, 0.22, 1, G2, KM)
			VO(m, TRUC(co, go), {{0.66, 0}, {0.64, 0.5}, {0.95, 2.2}, {0.82, 3.2}, {0.98, 3.7}}, 9, 0, 360, 0.2, 1, G1, KM)
			NON(m, CFrame.new(go) * g.Rotation * G(-90, 0, 0) * CF(0, 0.6, 0), 1.3, 1.4, 0.2, 0.2, 0.9, G1, KM)
			for k = 0, 2 do P(m, V(1.35 - k * 0.14, 0.95 - k * 0.22, 0.95), g * CF(s * 1.72, (0.95 - k * 0.22) / 2, 0.55 - s * 0.7 - k * 0.75) * G(0, -s * 8, 0), k == 1 and G2 or G1, KM) end
			for k = 0, 1 do local a0 = s == 1 and -75 or 165 VO(m, g * CF(0, 8.7 - k * 0.8, 0), {{1.75 + k * 0.2, 0}, {2.05 + k * 0.2, -1}}, 5, a0, a0 + 90, 0.18, 0.86, k == 0 and G1 or G2, KM) end
		end
		for i = 0, 17 do local a = rad(i * 20 + 5) local x, z = math.cos(a), math.sin(a) NEP(m, D(x * 2.2, 5.4 + 0.6 * (i % 3), z * 2), D(x * 1.4, 8.7, z * 1.15), 0.95, TON(va, i % 2 == 0 and 0.85 or 0.7), 45 - math.deg(a), PL, 0.9) end
		VO(m, g * CF(0, 8.6, 0), {{1.75, 0}, {1.75, 0.5}}, 12, 0, 360, 0.24, 0.8, GOD, M.Leather)
		local u = g * CF(0, 9, 0) * G(-3, 0, 0)
		NON(m, u, 2.5, 1.8, 2.8, 1.9, 4.3, TOI, M.Leather)
		VO(m, u, {{1.55, 0}, {1.7, 1.2}, {2.1, 2.3}, {2.15, 3.3}, {1.4, 4.4}}, 14, 0, 360, 0.24, 0.74, G1, KM)
		VO(m, u * CF(0, 4.1, 0), {{1.5, 0}, {1.15, 0.6}, {1.2, 1}}, 10, 0, 360, 0.18, 0.9, G2, KM)
		for s = -1, 1, 2 do
			for k = 2, 0, -1 do local q = u * CF(s * (2.2 + k * 0.3), 4.25 - k * 0.55, 0) * G(0, 0, -s * (14 + k * 18)) local f = 1 - k * 0.07
				VO(m, q, {{1.3 * f, -0.35}, {1.18 * f, 0.1}, {0.8 * f, 0.45}, {0.35 * f, 0.6}}, 11, 0, 360, 0.18, 1.1, k == 1 and G2 or G1, KM) end
			local vai, ku, tay = (u * CF(s * 2.45, 3.7, 0)).Position, D(s * 3.35, 9.8, 0.6), D(s * 3.7, 7.3, -1.1)
			VO(m, TRUC(ku, vai), {{0.62, 0}, {0.75, 3}}, 8, 0, 360, 0.2, 1, G2, KM) VO(m, TRUC(tay, ku), {{0.55, 0.25}, {0.6, 0.7}, {0.95, 2.7}, {1.05, 3.1}}, 9, 0, 360, 0.2, 1, G1, KM)
			NON(m, CFrame.new(ku) * g.Rotation * G(70, 0, 0) * CF(0, 0.4, 0), 1, 1, 0.1, 0.1, 0.9, G1, KM)
			for k = 0, 2 do P(m, V(1.05, 0.34, 1), CFrame.new(tay) * g.Rotation * CF(0, -0.36 + k * 0.36, 0), k % 2 == 0 and G2 or G1, KM) end
		end
		-- mũ nhọn có gờ, chùm lông
		local h = u * CF(0, 4.75, 0)
		VO(m, h, {{1.02, 0}, {1.12, 0.8}, {1.1, 1.5}, {0.85, 2.2}, {0.4, 2.7}}, 12, 0, 360, 0.18, 1.12, G1, KM) NON(m, h * CF(0, 2.6, 0.05), 0.75, 0.9, 0.1, 0.1, 0.7, G1, KM)
		VO(m, h, {{1.2, 0.95}, {1.2, 1.25}}, 12, 0, 360, 0.2, 1.12, G2, KM)
		P(m, V(0.2, 2.2, 0.3), h * CF(0, 1.5, 1.12) * G(-20, 0, 0), G2, KM)
		for i = 0, 5 do NEP(m, (h * CF((i % 3 - 1) * 0.16, 2.9 - i * 0.1, 0.1 + i * 0.12)).Position, (h * CF((i % 3 - 1) * 0.3, 0.9 - i * 0.35, 1.7 + i * 0.16)).Position, 0.42, TON(va, 0.8 + i % 2 * 0.25), 45, PL) end
		-- áo choàng: ba khúc mỗi nếp, xòe nhẹ, vạt rách
		for i = 0, 14 do local a = rad(4 + i * 172 / 14) local x, z = math.cos(a), math.sin(a)
			local k = TON(va, (i % 2 == 0 and 1 or 0.84) * R(0.96, 1.04))
			local tr, gi, d2 = (u * CF(x * 1.95, 4.7, z * 1.15 + 0.35)).Position, D(x * 2.25, 9.2, z * 1.9 + 0.5), D(x * 2.5, 5.6, z * 2.2 + 0.8)
			NEP(m, gi, tr, 0.95, k, 45 - math.deg(a), PL, 0.75) NEP(m, d2, gi + V(0, 0.2, 0), 0.98, k, 45 - math.deg(a), PL, 0.75)
			local q = D(x * 2.95, 2 + 1.7 * math.abs(math.noise(i * 0.71, 3.3)) * 2, z * 2.7 + 1.3) NEP(m, q, d2 + V(0, 0.2, 0), 1.05, TON(k, 0.93), 45 - math.deg(a), PL, 0.75)
			P(m, V(0.2, 1, 0.8), CFrame.new(q) * g.Rotation * G(0, 90 - math.deg(a) + 90, 0) * G(180, 0, 0) * CF(0, 0.35, 0), TON(k, 0.9), PL, WG)
		end
		KIEM(m, CFrame.new(D(-3.7, 7.3, -1.2)) * g.Rotation * G(-14, 0, 158), 7.4, 1)
		KHIEN(m, CFrame.new(D(4.35, 7.8, -0.5)) * g.Rotation * G(0, -72, 0), 2.4, true)
	end, {ti = 5.2 / 17.4})
end
HIEPSI()
task.wait()

-- ===== vật phẩm trên bàn thờ gãy =====
local function VATPHAM()
	local c, o = NHOM("VatPham"), CF(78, 0, -68)
	P(c, V(24, 0.7, 11), o * CF(0, 0.3, 0), DAD, M.Slate)
	TUONG(c, o * CF(0, 0.6, -0.4), 21, 0.9, 8, function() return 0.9 end, nil, DAV, M.Slate, 4)
	for _, k in {{-5.5, 9.5}, {4.8, 8.4}} do P(c, V(k[2], 1.9, 4.2), o * CF(k[1], 2.4, 0.8), DAV, M.Slate) P(c, V(k[2] + 0.8, 0.55, 5.2), o * CF(k[1], 3.6, 0.8) * G(0, 0, k[1] > 0 and -1.2 or 0), DA, M.Slate) for i = -1, 1 do P(c, V(0.5, 1.9, 0.3), o * CF(k[1] + i * k[2] * 0.46, 2.4, -1.4), DA, M.Slate) end AN(c, o * CF(k[1] - 1.9, 2.4, -1.35), 0.75, 0.16, DA, M.Slate) if k[1] < 0 then AN(c, o * CF(k[1] + 2, 2.4, -1.35), 0.75, 0.16, DA, M.Slate) end end
	-- bia sau có vòm gãy
	TUONG(c, o * CF(-1, 0.6, 4.4), 17, 1.7, 1.8, function(x) return 9.2 - math.abs(x + 1) * 0.42 + 1.6 * math.noise(x / 2, 5) end, function(x, y, n) return false end, DAV, M.Slate, 3)
	VOM(c, o * CF(-2.4, 6.4, 3.2), 3, 4, 6, 0.8, 0.9, DA, M.Slate, function(i, s) return not (s == -1 and i > 3) end) for s = -1, 1, 2 do P(c, V(0.8, 3, 0.9), o * CF(-2.4 + s * 3.4, 4.9, 3.2), DA, M.Slate) end
	local y = 3.9
	-- đại kiếm dựng tựa bia
	KIEM(c, o * CF(-2.4, y + 8.3, 2.1) * G(-10, 0, 180) * CF(0, 0, 0), 7.6, 1.15)
	-- khiên tựa
	KHIEN(c, o * CF(-7.4, y + 2.1, 1.7) * G(16, 0, 0), 2.15)
	-- rương
	local r = o * CF(4.6, y, 0.6) * G(0, -10, 0)
	for k = 0, 2 do P(c, V(5, 0.78, 3.2), r * CF(0, 0.6 + k * 0.78, 0), BI(GO, 0.1), M.Wood) end
	P(c, V(5.3, 0.4, 3.5), r * CF(0, 0.2, 0), GOD, M.Wood) P(c, V(4.6, 0.1, 2.8), r * CF(0, 2.38, 0), TOI, M.Slate)
	local nap = r * CF(0, 2.4, 1.6) * G(24, 0, 0)
	for k = 0, 4 do local g = math.rad(k * 36 + 18) P(c, V(5, 1.06, 0.3), nap * CF(0, math.sin(g) * 1.4, -1.6 - math.cos(g) * 1.6) * G(90 - math.deg(g) + 90, 0, 0) * G(0, 0, 0), BI(GO, 0.1), M.Wood) for _, x in {-2.1, 0, 2.1} do P(c, V(0.42, 1.2, 0.2), nap * CF(x, math.sin(g) * 1.56, -1.6 - math.cos(g) * 1.77) * G(180 - math.deg(g), 0, 0), SAT, M.Metal) end end
	P(c, V(4.7, 0.1, 3), nap * CF(0, 0.1, -1.6), TOI, M.Slate)
	for s = -1, 1, 2 do NON(c, nap * CF(s * 2.45, 0, -1.6), 0.24, 3, 0.24, 1.2, 1.35, GOD, M.Wood) end
	for _, x in {-2.1, 0, 2.1} do P(c, V(0.42, 2.5, 3.4), r * CF(x, 1.2, 0), SAT, M.Metal) P(c, V(0.2, 0.2, 0.2), r * CF(x, 0.6, -1.75) * G(0, 0, 45), RI, M.Metal) P(c, V(0.2, 0.2, 0.2), r * CF(x, 1.9, -1.75) * G(0, 0, 45), RI, M.Metal) end
	for sx = -1, 1, 2 do for sz = -1, 1, 2 do P(c, V(0.55, 2.5, 0.55), r * CF(sx * 2.45, 1.25, sz * 1.55), SAT, M.Metal) end end
	P(c, V(1, 1.15, 0.3), r * CF(0, 1.85, -1.8), RI, M.Metal) P(c, V(0.2, 0.42, 0.34), r * CF(0, 1.75, -1.84), TOI, M.Slate)
	for i = 1, 9 do P(c, V(0.08, 0.34, 0.34), r * CF(R(-1.9, 1.9), 2.44, R(-1, 0.7)) * G(R(-20, 20), R(0, 90), 90), C3(150, 122, 70), M.Metal, {hinh = "Cylinder"}) end
	-- đèn lồng
	LONG(c, o * CF(0.6, y, -0.6) * G(0, 18, 0), 1.05, {15, 1.1})
	-- bình thuốc
	local b = o * CF(-4.3, y, -0.6)
	NON(c, b, 1.2, 1.2, 1.2, 1.2, 0.12, SAT, M.Metal)
	for k = 0, 1 do local q = b * CF(0, 0.12, 0) * G(0, 45 * k, 0)
		NON(c, q * CF(0, 0.5, 0) * G(180, 0, 0), 1.5, 1.5, 0.95, 0.95, 0.5, C3(52, 12, 15), M.Marble) NON(c, q * CF(0, 0.5, 0), 1.5, 1.5, 0.55, 0.55, 0.9, C3(62, 14, 17), M.Marble) end
	
	TRON(c, (b * CF(0, 1.45, 0)).Position, (b * CF(0, 2.05, 0)).Position, 0.5, C3(120, 104, 88), M.Glass, {trong = 0.2}) TRON(c, (b * CF(0, 2, 0)).Position, (b * CF(0, 2.35, 0)).Position, 0.42, GO, M.Wood)
	for i = 0, 1 do TRON(c, (b * CF(0, 1.5 + i * 0.4, 0)).Position, (b * CF(0, 1.62 + i * 0.4, 0)).Position, 0.66, SAT, M.Metal) end
	for i = 0, 3 do THANH(c, (b * G(0, 90 * i + 22, 0) * CF(0, 0.1, -0.62)).Position, (b * G(0, 90 * i + 22, 0) * CF(0, 0.62, -0.83)).Position, 0.1, SAT, M.Metal) THANH(c, (b * G(0, 90 * i + 22, 0) * CF(0, 0.62, -0.83)).Position, (b * G(0, 90 * i + 22, 0) * CF(0, 1.55, -0.3)).Position, 0.1, SAT, M.Metal) end
	-- chuông thánh tích treo trên giá gỗ (bên phải)
	local h = o * CF(-13.2, 0.2, 0.6) * G(0, 14, 0)
	for s = -1, 1, 2 do P(c, V(0.7, 7, 0.7), h * CF(s * 2.1, 3.5, 0) * G(0, 0, s * 3), GO, M.Wood) P(c, V(1, 0.6, 3), h * CF(s * 2.3, 0.3, 0), GOD, M.Wood) for q = -1, 1, 2 do THANH(c, (h * CF(s * 2.2, 2.4, 0)).Position, (h * CF(s * 2.3, 0.5, q * 1.3)).Position, 0.4, GOD, M.Wood) end end
	P(c, V(5.8, 0.8, 0.9), h * CF(0, 7.1, 0), GO, M.Wood) P(c, V(1, 1.1, 1.05), h * CF(0, 7, 0), SAT, M.Metal)
	local DO = C3(70, 60, 45)
	GOP(c, "chuong", h * CF(0, 3.1, 0), function(m, g) VO(m, g, {{1.62, 0}, {1.42, 0.35}, {1.12, 1}, {0.95, 1.9}, {0.86, 2.5}, {0.62, 2.95}, {0.2, 3.15}}, 18, 0, 360, 0.16, 1, DO, M.Metal) for _, k in {{1.6, 0.16}, {1.03, 1.5}, {0.92, 2.25}} do VO(m, g, {{k[1] + 0.06, k[2]}, {k[1] + 0.05, k[2] + 0.13}}, 18, 0, 360, 0.16, 1, TON(DO, 1.25), M.Metal) end end, {goc = 40})
	AN(c, h * CF(0, 4.75, -1.12) * G(-6, 0, 0), 0.42, 0.12, TON(DO, 1.45), M.Metal) P(c, V(0.3, 1.1, 0.3), h * CF(0, 2.9, 0), SAT, M.Metal) P(c, V(0.6, 0.6, 0.6), h * CF(0, 2.5, 0) * G(45, 0, 45), SAT, M.Metal)
	CO(c, h * CF(1.55, 6.6, -0.35), 0.8, 2.6, 2, RUOU)
	-- thùng tròn và hòm gỗ
	local t = o * CF(12.4, 0.25, -1)
	for i = 0, 13 do for k = 0, 2 do local r1, r2 = ({1.38, 1.68, 1.68, 1.38})[k + 1], ({1.38, 1.68, 1.68, 1.38})[k + 2] local q = t * G(0, i * 360 / 14, 0) local p1, p2 = (q * CF(0, 0.1 + k * 1.4, -r1)).Position, (q * CF(0, 0.1 + (k + 1) * 1.4, -r2)).Position P(c, V(0.77, 1.46, 0.25), CFrame.fromMatrix((p1 + p2) / 2, q.RightVector, (p2 - p1).Unit), BI(GO, 0.1), M.Wood) end end
	for _, k in {{0.55, 3.2}, {1.5, 3.54}, {2.9, 3.54}, {3.85, 3.2}} do P(c, V(0.3, k[2], k[2]), t * CF(0, k[1], 0) * G(0, 0, 90), SAT, M.Metal, {hinh = "Cylinder"}) end
	P(c, V(0.2, 2.6, 2.6), t * CF(0, 4.02, 0) * G(0, 0, 90), GOD, M.Wood, {hinh = "Cylinder"})
	local k = o * CF(9.4, 0.62, -3.9) * G(0, 20, 0)
	P(c, V(2.9, 2.9, 2.9), k * CF(0, 1.6, 0), GOD, M.Wood)
	for q = 0, 270, 90 do local f = k * CF(0, 1.6, 0) * G(0, q, 0) * CF(0, 0, -1.5) for i = -1, 1 do P(c, V(0.88, 2.9, 0.2), f * CF(i * 0.93, 0, 0), BI(GO, 0.12), M.Wood) end for s = -1, 1, 2 do P(c, V(3.4, 0.55, 0.3), f * CF(0, s * 1.35, -0.12), BI(GO, 0.06), M.Wood) P(c, V(0.5, 2.4, 0.3), f * CF(s * 1.4, 0, -0.12), BI(GO, 0.06), M.Wood) P(c, V(0.6, 0.6, 0.34), f * CF(s * 1.42, 1.35, -0.14), SAT, M.Metal) end THANH(c, (f * CF(-1.2, -1.1, -0.1)).Position, (f * CF(1.2, 1.1, -0.1)).Position, {0.45, 0.22}, GO, M.Wood) end
	for i = -1, 1 do P(c, V(1, 0.22, 3.2), k * CF(i * 1.05, 3.12, 0), BI(GO, 0.12), M.Wood) end
	-- vải phủ, nến, đá vụn
	for i = 0, 5 do P(c, V(0.62, 2.1 + (i % 3) * 0.5, 0.12), o * CF(3 + i * 0.56, 3.75 - (2.1 + (i % 3) * 0.5) / 2, -1.92) * G(0, i % 2 == 0 and 22 or -22, 0), TON(RUOU, i % 2 == 0 and 0.66 or 0.52), M.Plaster) end
	P(c, V(3.6, 0.1, 2.6), o * CF(4.4, y - 0.02, -0.7) * G(0, 0, -1.2), TON(RUOU, 0.6), M.Plaster)
	for _, x in {-9.6, -9, -5.6, -0.9, 8.4} do NEN(c, (o * CF(x, x < -8.8 and y - 0.02 or y - 0.05, -1.1)).Position, R(0.4, 1.2)) end
	DAVUN(c, V(88, 0, -62), 4, 12, 1.4) DAVUN(c, V(68, 0, -61), 4, 12, 1.4)
end
VATPHAM()
task.wait()

-- ===== lối đi, sân, cảnh vật =====
local function CANHVAT()
	local c = NHOM("CanhVat")
	for _, v in {{30.5, 40, 2.2}, {21, 28, 1.7}, {8, 12, 1.5}} do for i = 0, v[2] - 1 do if NGAU:NextNumber() < 0.9 then P(c, V(2 * math.pi * v[1] / v[2] * 0.96, 0.5, v[3]), CF(0, -0.15 + R(0, 0.06), 5) * G(0, i * 360 / v[2], 0) * CF(0, 0, -v[1]), BI(C3(92, 87, 81), 0.06), M.Slate, {phan = 0.035}) end end end
	AN(c, CF(0, 0.08, 5) * G(-90, 0, 0), 4.6, 0.16, C3(74, 70, 66), M.Slate)
	-- đá lát lớn mòn trên lối, dựng ba đoạn rồi nhân bản
	for i = 0, 6 do GOP(c, "lat" .. i % 3, CF(0, 0, -106 + i * 11.4) * G(0, i % 2 * 180, 0), function(m, g)
		local z = -5.6
		while z < 5 do local d, x = R(1.9, 3.3), -7 + R(-1.4, 1.6)
			while x < 6.4 do local l = R(1.9, 3.9)
				if NGAU:NextNumber() < 0.7 then
					local mm = BI(C3(76, 71, 65), 0.15)
					P(m, V(l - 0.3, 0.6, d - 0.3), g * CF(x + l / 2, -0.17 + R(0, 0.06), z + d / 2) * G(R(-0.7, 0.7), R(-3, 3), R(-0.7, 0.7)), mm, M.Slate)
				end
				x += l end
			z += d end
	end, {phan = 0.015}) end
	-- cây khô, tường đồng xa cho cảnh rộng khỏi trống
	for i, v in {{-96, 34, 0.42}, {-88, -52, 0.36}, {104, 26, 0.5}, {118, -34, 0.38}, {-70, 84, 0.46}, {76, 78, 0.44}, {150, 60, 0.5}, {-126, -4, 0.4}} do GOP(c, "caylon", CF(v[1], H(v[1], v[2]) - 0.3, v[2]) * G(0, i * 73, 0), function() end, {ti = v[3], va = false}) end
	for i, v in {{-82, 6, 20}, {-92, -20, 100}, {92, -8, 70}, {108, 8, 15}, {96, 52, 95}, {-78, 58, 60}, {120, -60, 120}, {-104, 60, 10}, {70, 40, 160}} do
		GOP(c, "bo" .. i % 3, CF(v[1], H(v[1], v[2]) - 0.8, v[2]) * G(0, v[3], 0), function(m, g) for k = -8, 8 do for j = 0, NGAU:NextInteger(0, 3) - (math.abs(k) > 6 and 1 or 0) do P(m, V(R(1.5, 1.8), 1.05, R(1.8, 2.2)), g * CF(k * 1.6 + j % 2 * 0.6, 0.6 + j, R(-0.15, 0.15)) * G(R(-3, 3), R(-7, 7), R(-3, 3)), BI(DAV, 0.08), M.Slate) end end end)
	end
	-- vũng nước
	for _, v in {{-9, -8, 5, 3}, {6, -52, 3.2, 2}, {-3, -76, 3.6, 2.2}, {-14, 14, 4, 2.6}, {19, -2, 3.6, 2.4}, {1, -24, 4, 2.2}} do
		local ds = {}
		for i = 0, 3 do ds[i + 1] = P(c, V(0.08, v[3] * R(0.9, 1.4), v[3] * R(0.8, 1.2)), CF(v[1] + (i - 1.5) * v[4] * 0.55, 0.07, v[2] + R(-0.7, 0.7) * v[4] * 0.5) * G(0, 0, 90), C3(34, 35, 37), M.Marble, {hinh = "Cylinder"}) end
		local u = CSG(c, ds) u.Transparency, u.Reflectance, u.CastShadow, u.CanCollide = 0.42, 0.28, false, false
	end
	-- bờ tường thấp dọc lối
	for _, v in {{12.5, -100, 14}, {-12.5, -92, 16}, {13, -72, 9}, {-13, -62, 10}} do
		local p = v[2] - v[3] / 2
		while p < v[2] + v[3] / 2 do local l = R(1.1, 2)
			if NGAU:NextNumber() < 0.88 then local h = R(0.75, 1.1) for k = 0, NGAU:NextInteger(0, 1) do P(c, V(R(1.7, 2.1), h, l - 0.06), CF(v[1] + R(-0.12, 0.12), H(v[1], p) - 0.2 + (k + 0.5) * h, p + l / 2) * G(R(-2, 2), R(-5, 5), R(-2, 2)), BI(DAV, 0.07), M.Slate) end end
			p += l end
	end
	-- cụm đá vụn và bụi khô nhân bản
	for i, v in {{12, -108}, {-14, -84}, {15, -76}, {-15, -57}, {44, -36}, {42, -14}, {44, 8}, {57, 20}, {43, 30}, {-33, 8}, {-30, 40}, {27, 45}, {-60, -30}, {66, -78}, {90, -76}, {30, -60}, {24, -30}, {-31, -46}} do
		GOP(c, "vun" .. i % 3, CF(v[1], H(v[1], v[2]) + 0.1, v[2]) * G(0, i * 67, 0), function(m, g) for _ = 1, 13 do local a, k = R(0, 6.28), math.sqrt(R(0, 1)) * 3.6 local z = R(0.35, 1.5) * (1.2 - k * 0.2) P(m, V(z * R(0.8, 1.6), z * R(0.5, 0.9), z * R(0.8, 1.3)), g * CF(math.cos(a) * k, z * 0.2, math.sin(a) * k) * G(R(-22, 22), R(0, 360), R(-22, 22)), BI(DAV, 0.09), M.Slate) end end)
	end
	for i = 1, 26 do local x, z = R(-95, 95), R(-115, 40) if math.sqrt(x * x + (z - 5) ^ 2) > 42 and math.abs(x) > 16 and math.max(math.abs(x + 48) - 18, math.abs(z + 10) - 20) > 0 and math.max(math.abs(x - 78) - 16, math.abs(z + 72) - 16) > 0 then
		GOP(c, "bui" .. i % 3, CF(x, H(x, z), z) * G(0, i * 50, 0), function(m, g) for _ = 1, 9 do local a = V(R(-1, 1), R(0.7, 1.4), R(-1, 1)).Unit * R(1.6, 3.4) local o = g.Position + V(0, -0.3, 0) THANH(m, o, o + a, 0.17, C3(66, 56, 45), M.Wood) local q = o + a * R(0.45, 0.7) THANH(m, q, q + (a.Unit + V(R(-0.8, 0.8), R(0, 0.5), R(-0.8, 0.8))) * R(0.6, 1.4), 0.11, C3(58, 50, 41), M.Wood) end end) end end
	-- bia mộ
	for i = 1, 13 do local x, zz = -R(16, 40), -R(52, 96) if i > 10 then x = R(18, 30) end local y = H(x, zz)
		GOP(c, "bia" .. i % 3, CF(x, y - 0.4, zz) * G(R(-9, 9), R(-22, 22), R(-9, 9)), function(m, f) local h = 3.6 + i % 3 * 0.8
			P(m, V(2.5, h, 0.7), f * CF(0, h / 2, 0), DA, M.Slate) for s = -1, 1, 2 do P(m, V(0.7, 1.2, 1.25), f * CF(s * 0.625, h + 0.6, 0) * G(0, -s * 90, 0), DA, M.Slate, WG) P(m, V(0.34, h, 0.95), f * CF(s * 1.15, h / 2, 0), DAV, M.Slate) end
			P(m, V(3.4, 1.1, 1.8), f * CF(0, 0.3, 0), DAV, M.Slate) AN0(m, f * CF(0, h * 0.62, -0.38), 0.72, 0.16, DAD, M.Slate) end) end
	-- cọc sắt có xích
	for s = -1, 1, 2 do for i = 0, 3 do local p = V(s * 10.2, 0, -52 + i * 7) if not (s == -1 and i > 2) and not (s == 1 and i > 1) then
		P(c, V(1.3, 0.8, 1.3), CF(p + V(0, 0.3, 0)), DAV, M.Slate) P(c, V(0.24, 3.4, 0.24), CF(p + V(0, 2.1, 0)) * G(0, 45, 0), SAT, M.Metal) P(c, V(0.44, 0.14, 0.44), CF(p + V(0, 3.75, 0)), SAT, M.Metal) NON(c, CF(p + V(0, 3.8, 0)) * G(0, 45, 0), 0.34, 0.34, 0, 0, 0.8, SAT, M.Metal)
		if i < 3 and i ~= 1 and s == -1 or i == 0 then local function X(t) return p + V(0, 3.4 - 6 * t * (1 - t), 7 * t) end for k = 0, 7 do THANH(c, X(k / 8 - 0.01), X((k + 1) / 8 + 0.01), k % 2 == 0 and {0.26, 0.12} or {0.12, 0.26}, SAT, M.Metal) end end end end end
	-- đá, khối đổ
	DAVUN(c, V(-42, 0, 52), 9, 26, 3) DAVUN(c, V(-40, 0, 62), 6, 12, 2.4) DAVUN(c, V(48, 0, -26), 5, 14, 2) DAVUN(c, V(42, 0, 50), 6, 10, 2)
	P(c, V(3.4, 3.4, 3.4), CF(-38, 1.3, 47) * G(14, 30, 24), DA, M.Slate) NON(c, CF(-35.5, 1.4, 43) * G(82, 40, 0), 3, 3, 0.4, 0.4, 9, DA, M.Slate)
	for _ = 1, 50 do local x, zz = R(-110, 110), R(-125, 45) if H(x, zz) > 0.7 and math.abs(x) > 13 then local s = R(0.6, 2.6) P(c, V(s * 1.5, s, s * 1.2), CF(x, H(x, zz) + s * 0.12, zz) * G(R(-30, 30), R(0, 360), R(-30, 30)), BI(C3(88, 84, 78), 0.08), M.Rock, NGAU:NextInteger(1, 2) == 1 and WG or nil) end end
	-- lá rụng
	for i = 1, 75 do local x, zz if i < 45 then x, zz = 34 + R(-24, 20), -42 + R(-22, 24) elseif i < 62 then x, zz = R(-11, 11), R(-85, -28) else x, zz = R(-30, -12), R(-50, -24) end
		P(c, V(R(0.4, 0.75), 0.06, R(0.3, 0.55)), CF(x, H(x, zz) + 0.1, zz) * G(R(-14, 14), R(0, 360), R(-14, 14)), BI(i % 3 == 0 and C3(66, 42, 32) or C3(78, 64, 42), 0.15), VAI, {bong = false, va = false}) end
	for _ = 1, 60 do local f = ({CF(28, 0, 53.4), CF(-26, 0, 57.4), CF(0, 0, 57)})[NGAU:NextInteger(1, 3)] P(c, V(R(1, 3), 0.22, R(0.5, 1)), f * CF(R(-10, 10), ({6.35, 6.35, 6.3})[1], R(-0.2, 0.2)) * G(R(-4, 4), R(-10, 10), 0), BI(REU, 0.15), M.Grass, {bong = false, va = false}) end
	local function LEO(f, n, cao)
		for _ = 1, n do local x, y = R(-1.4, 1.4), 0
			local ca = cao * R(0.7, 1)
			while y < ca - 1.6 do local x2, yy = math.clamp(x + R(-1.5, 1.5), -1.2, 1.2), y + R(1.8, 3.2)
				THANH(c, (f * CF(x, y, -0.16)).Position, (f * CF(x2, yy, -0.16)).Position, 0.28 * (1.3 - y / cao * 0.7), C3(52, 47, 38), M.Wood)
				GOP(c, "la" .. NGAU:NextInteger(1, 3), f * CF(x2, yy, -0.2) * G(0, 0, R(-40, 40)), function(m, g) for _ = 1, 16 do local z = R(0.35, 0.75) NON(m, g * CF(R(-1.1, 1.1), R(-1.6, 1), R(-0.16, 0)) * G(R(-30, 5), R(-35, 35), R(110, 250)), z, 0.07, z * 0.15, 0.07, z * 1.1, BI(C3(58, 62, 42), 0.2), M.Grass) end end, {va = false})
				x, y = x2, yy end end
	end
	LEO(CF(-32.6, 6, 59.9), 3, 16) LEO(CF(37.2, 6, 52.6), 2, 14) LEO(CF(45.4, 0, -9.5) * G(0, 90, 0), 2, 6) LEO(CF(45.4, 0, -32) * G(0, 90, 0), 2, 6.4)
	-- bóng xa
	local xa = NHOM("Xa")
	local o = {bong = false, va = false}
	local X = C3(88, 86, 85)
	for _, v in {{-62, 210, 16, 92, 1}, {-98, 232, 13, 74, 0}, {74, 226, 15, 104, 1}, {106, 205, 12, 66, 0}, {-128, 285, 24, 128, 1}, {140, 250, 18, 90, 0}, {-150, 250, 18, 100, 1}} do
		local y = H(v[1], v[2]) - 6 local f = CF(v[1], y, v[2]) * G(0, 20, 0)
		P(xa, V(v[3], v[4] * 0.67, v[3]), f * CF(0, v[4] * 0.33, 0), X, M.Plaster, o) for a = -1, 1, 2 do for b = -1, 1, 2 do P(xa, V(2.6, v[4] * 0.6, 2.6), f * CF(a * v[3] * 0.5, v[4] * 0.3, b * v[3] * 0.5), X, M.Plaster, o) end end P(xa, V(v[3] * 1.25, 2.4, v[3] * 1.25), f * CF(0, v[4] * 0.67, 0), X, M.Plaster, o)
		if v[5] == 1 then NON(xa, f * CF(0, v[4] * 0.67, 0), v[3], v[3], 0, 0, v[4] * 0.38, X, M.Plaster, o) for a = -1, 1, 2 do for b = -1, 1, 2 do NON(xa, f * CF(a * v[3] * 0.52, v[4] * 0.67, b * v[3] * 0.52), 2.6, 2.6, 0, 0, v[4] * 0.16, X, M.Plaster, o) end end else for a = -1, 1 do P(xa, V(v[3] * 0.24, 5 + a * 2, v[3]), f * CF(a * v[3] * 0.4, v[4] * 0.67 + 2, 0), X, M.Plaster, o) end end
	end
	for _, v in {{-80, 221, 40, 34, -58}, {88, 216, 44, 30, 60}, {30, 258, 90, 40, 10}} do P(xa, V(v[3], v[4], 6), CF(v[1], 20, v[2]) * G(0, v[5] / 3, 0), X, M.Plaster, o) end
	-- khói sương thấp
	local function SUONG(p, s, n, to, tr, mau)
		local q = P(c, s, CF(p), DA, M.Slate, {trong = 1, bong = false, va = false})
		local e = HIEUUNG("ParticleEmitter", {Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(mau or C3(150, 147, 143)), Size = NumberSequence.new(to), Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, tr), NumberSequenceKeypoint.new(0.8, tr), NumberSequenceKeypoint.new(1, 1)}), Lifetime = NumberRange.new(14, 20), Rate = n / 16, Speed = NumberRange.new(0.2, 0.7), SpreadAngle = Vector2.new(180, 6), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-3, 3), LightInfluence = 1, Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, EmissionDirection = Enum.NormalId.Front}, q)
		e:Emit(n)
	end
	do local q = P(c, V(150, 50, 4), CF(10, 60, 330), DA, M.Slate, {trong = 1, bong = false, va = false})
		HIEUUNG("ParticleEmitter", {Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(C3(236, 226, 208)), Size = NumberSequence.new(150), Transparency = NumberSequence.new(0.68), Lifetime = NumberRange.new(20), Rate = 0.5, Speed = NumberRange.new(0), LightInfluence = 0, LightEmission = 0.45, Rotation = NumberRange.new(0, 360), Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume}, q):Emit(10) end
	SUONG(V(0, 3, 32), V(90, 2, 10), 22, 16, 0.93) SUONG(V(0, 8, 150), V(240, 10, 30), 26, 60, 0.86) SUONG(V(-60, 3, -40), V(50, 2, 60), 14, 18, 0.94) SUONG(V(70, 3, -20), V(50, 2, 60), 14, 18, 0.94) SUONG(V(170, 8, 60), V(40, 8, 160), 16, 46, 0.88) SUONG(V(-150, 8, 60), V(40, 8, 120), 12, 40, 0.9)
end
CANHVAT()

-- ===== ánh sáng =====
HIEUUNG("Sky", {SkyboxBk = "rbxasset://textures/AvatarEditorImages/LightPixel.png", SkyboxDn = "rbxasset://textures/AvatarEditorImages/LightPixel.png", SkyboxFt = "rbxasset://textures/AvatarEditorImages/LightPixel.png", SkyboxLf = "rbxasset://textures/AvatarEditorImages/LightPixel.png", SkyboxRt = "rbxasset://textures/AvatarEditorImages/LightPixel.png", SkyboxUp = "rbxasset://textures/AvatarEditorImages/LightPixel.png", CelestialBodiesShown = false})
TRANGSANG({ClockTime = 15.4, GeographicLatitude = -4, Brightness = 7, ColorShift_Top = C3(20, 12, 0), Ambient = C3(58, 61, 71), OutdoorAmbient = C3(82, 86, 98), EnvironmentDiffuseScale = 0.5, EnvironmentSpecularScale = 0.7, ExposureCompensation = -0.28, ShadowSoftness = 0.3})
HIEUUNG("Atmosphere", {Density = 0.33, Offset = 0.15, Color = C3(142, 140, 138), Decay = C3(92, 92, 97), Glare = 0.1, Haze = 2.1})
HIEUUNG("Clouds", {Cover = 0.76, Density = 0.7, Color = C3(80, 80, 84)}, T)
HIEUUNG("ColorCorrectionEffect", {Brightness = 0.01, Contrast = 0.18, Saturation = -0.16, TintColor = C3(255, 250, 243)})
HIEUUNG("BloomEffect", {Intensity = 0.35, Size = 20, Threshold = 1.4})
do local s = {} for _, m in KHO:GetChildren() do local k = 0 for _, x in m:GetDescendants() do if x:IsA("BasePart") then k += 1 end end table.insert(s, m.Name .. "=" .. k) end local k = 0 for _, x in KHO:GetDescendants() do if x:IsA("BasePart") then k += 1 end end return table.concat(s, " ") .. " | tổng " .. k .. " đèn " .. (function() local n = 0 for _, x in KHO:GetDescendants() do if x:IsA("Light") then n += 1 end end return n end)() .. " gộp lỗi " .. GOPLOI .. " thời gian " .. math.floor((os.clock() - T0) * 10) / 10 end
