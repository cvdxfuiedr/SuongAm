-- phần kèm mặt đất: vách đá nền tháp, núi và tháp xa ngoài viền, tường chặn vô hình ở viền, dải sương thấp
local t0 = os.clock()
local g = MOI("DatPhu")
NGAU = Random.new(41)
local DA1, DA2, DA3 = C3(90, 87, 84), C3(78, 76, 73), C3(64, 62, 60)
local TAT = {bong = false, va = false}

-- ===== vách nền tháp: cụm trụ đá nứt dọc, ba kiểu, nhân bản quanh mép. Gốc = mép nền ở cao độ 0, -Z ra ngoài =====
local function VACH(kieu) return function(m, cf)
	NGAU = Random.new(100 + kieu)
	-- ba tầng: mảng lưng cao, trụ nứt lệch nhau, đá sạt ở chân
	local function KHOI(x, z, w, d, h, ngh, xoay, mau) local k = R(0.62, 0.85)
		HA.NON(m, cf * CF(x, -2.5, z) * G(ngh, xoay, R(-4, 4)), w, d, w * k, d * k * 0.8, h * 0.72, mau, M.Rock)
		HA.NON(m, cf * CF(x, -2.5, z) * G(ngh, xoay, R(-4, 4)) * CF(R(-0.8, 0.8), h * 0.68, 0.8), w * k * 0.92, d * k * 0.7, w * k * R(0.2, 0.55), d * k * 0.25, h * 0.32, DA1, M.Rock) end
	local x = -14
	while x < 12 do local w = R(7, 13) KHOI(x + w / 2, -R(2.5, 5), w * 1.25, R(9, 12), R(34, 40), R(1, 5), R(-24, 24), DA2) x += w * 0.82 end
	for _ = 1, 4 do KHOI(R(-13, 13), -R(6.5, 9), R(5, 9), R(6, 9), R(13, 27), R(3, 9), R(-40, 40), DA2) end
	for _ = 1, 4 do HA.NON(m, cf * CF(R(-14, 14), -1.5, -R(10, 14)) * G(R(-12, 12), R(0, 90), R(-12, 12)), R(3, 6), R(3, 5), R(1, 2.4), R(0.8, 2), R(3.5, 7.5), DA3, M.Rock) end
end end
local vach = 0
-- chừa đầu các bậc thang và dốc lên nền
local function vuong(p) for _, d in BC.duong do if d.doc then for _, q in {d.diem[1], d.diem[#d.diem]} do if (V(q[1], 0, q[2]) - p).Magnitude < d.rong / 2 + 17 then return true end end end end return false end
for _, t in BC.tang do if t.cao == 39 then
	local v, du = t.vung, 0
	for i, a in v do
		local b = v[i % #v + 1]
		local pa, pb = V(a[1], 0, a[2]), V(b[1], 0, b[2])
		local l, u = (pb - pa).Magnitude, (pb - pa).Unit
		local ra = V(u.Z, 0, -u.X) if ra:Dot(pa) < 0 then ra = -ra end
		local q = du
		while q < l do
			local p = pa + u * q
			if not vuong(p) then
				vach += 1
				HA.GOP(g, "vach" .. vach % 3, CFrame.lookAt(p, p + ra) * CF(0, 0, -2.6), VACH(vach % 3))
			end
			q += 24
		end
		du = q - l
	end
end end

-- ===== phía xa: một màu, rất thô, không bóng, không chặn. Chân nằm sau núi viền =====
local XAM = C3(66, 65, 66)
local function THAPXA(m, cf, w, h, nhon, gay)
	local b, w0 = 0, w
	for i, q in {{1, 0.46}, {0.82, 0.78}, {0.66, 1}} do
		local W0, y = w * q[1], h * q[2]
		if gay and i == 3 then HA.NON(m, cf * CF(-W0 * 0.22, b, 0), W0 * 0.55, W0, W0 * 0.2, W0 * 0.7, (y - b) * 0.8, XAM, M.Slate, TAT) return end
		P0(m, V(W0, y - b, W0), cf * CF(0, (y + b) / 2, 0), XAM, M.Slate, TAT)
		P0(m, V(W0 * 1.13, w * 0.07, W0 * 1.13), cf * CF(0, y, 0), XAM, M.Slate, TAT)
		for a = -1, 1, 2 do for c = -1, 1, 2 do HA.NON(m, cf * CF(a * W0 * 0.5, y - w * 0.3, c * W0 * 0.5), W0 * 0.2, W0 * 0.2, 0, 0, w * 0.85, XAM, M.Slate, TAT) end end
		b, w0 = y, W0
	end
	HA.NON(m, cf * CF(0, b, 0), w0 * 0.96, w0 * 0.96, 0, 0, nhon, XAM, M.Slate, TAT)
end
local XAKIEU = {
	function(m, cf) THAPXA(m, cf, 46, 250, 130) THAPXA(m, cf * CF(58, 0, 14), 34, 190, 84) THAPXA(m, cf * CF(-52, 0, -8), 30, 168, 70) THAPXA(m, cf * CF(100, 0, -6), 28, 140, 0.4, true)
		P0(m, V(190, 105, 30), cf * CF(20, 52, 20), XAM, M.Slate, TAT) end,
	function(m, cf) THAPXA(m, cf, 38, 210, 0.4, true) THAPXA(m, cf * CF(-64, 0, 10), 40, 235, 118) for i = 0, 4 do P0(m, V(9, 120, 20), cf * CF(40 + i * 34, 60, 4), XAM, M.Slate, TAT) P0(m, V(36, 12, 16), cf * CF(57 + i * 34, 118 - i % 2 * 0.2, 4), XAM, M.Slate, TAT) end end,
	function(m, cf) -- sống núi nhọn
		for _, q in {{0, 0, 170, 300, 12}, {-120, 20, 150, 215, -18}, {115, 30, 160, 240, 25}, {-215, 10, 130, 140, 8}, {210, -10, 140, 150, -9}} do HA.NON(m, cf * CF(q[1], 0, q[2]) * G(0, q[5], q[5] * 0.2), q[3], q[3] * 0.8, q[3] * 0.09, q[3] * 0.16, q[4], XAM, M.Slate, TAT) end end}
local xa = 0
do
	local dem2 = 0
	local v = BC.vien
	for i, a in v do
		local r = math.sqrt(a[1] ^ 2 + a[2] ^ 2)
		dem2 += 1
		local ux, uz = a[1] / r, a[2] / r
		local k = ({3, 1, 3, 2, 3})[dem2 % 5 + 1]
		local xaR = r + (k == 3 and 330 or 300) + R(-20, 60)
		local p = V(ux * xaR + uz * R(-60, 60), -20, uz * xaR - ux * R(-60, 60))
		HA.GOP(g, "xa" .. k, CFrame.lookAt(p, V(0, -20, 0)) * G(0, R(-14, 14), 0), XAKIEU[k], {va = false, ti = R(0.8, 1.12)}) xa += 1
	end
end

-- ===== tường chặn vô hình ngay ở viền: mặt trong trùng đúng đường viền =====
-- Game coi ra ngoài viền quá 6 stud là lọt khỏi map rồi kéo về (NGOAI trong server/DiChuyenMap), nên tường phải đứng trong mức đó
do
	local v, day, d = BC.vien, 8, {} local n = #v
	local function PHAP(a, b) local u = V(b[2] - a[2], 0, a[1] - b[1]).Unit return if u:Dot(V(a[1], 0, a[2])) < 0 then -u else u end
	for i = 1, n do local a, b, c = v[(i - 2) % n + 1], v[i], v[i % n + 1] local p, q = PHAP(a, b), PHAP(b, c) local m = (p + q).Unit d[i] = V(b[1], 0, b[2]) + m * (day / 2 / m:Dot(p)) end
	for i = 1, n do local pa, pb = d[i], d[i % n + 1]
		local p = P0(g, V(day, 420, (pb - pa).Magnitude + 8), CFrame.lookAt((pa + pb) / 2, pb) * CF(0, 200, 0), XAM, M.SmoothPlastic, {trong = 1, bong = false}) p.Name = "TuongVien" p.CanQuery, p.CanTouch = false, false end
end

-- ===== đá lấp khe giữa cầu thang bắc và vách nền tháp (rơi xuống đó rất khó ra) =====
do
	for _, q in {{V(6.5, 41, 13.5), CF(20.7, 16.4, -217.3) * G(3, 4, 0), DA2}, {V(4.6, 25, 5), CF(22.9, 8.5, -225) * G(6, -20, 3), DA1}, {V(4, 9, 4), CF(25.6, 2, -227.6) * G(-9, 33, -8), DA3}} do
		local p = P0(g, q[1], q[2], q[3], M.Rock) p.Name = "DaLapKhe" p.CanCollide, p.CanQuery, p.CanTouch = true, true, false end
end

-- ===== sương thấp: dải Beam mềm nằm ở khe trũng và chân núi =====
local suong = 0
do
	local neo = P0(g, V(1, 1, 1), CF(0, -30, 0), XAM, M.SmoothPlastic, {trong = 1, bong = false, va = false}) neo.Name = "NeoSuong" neo.CanQuery, neo.CanTouch = false, false
	local function DAI(p, u, l, r, mo)
		local a, b = Instance.new("Attachment"), Instance.new("Attachment") a.Parent, b.Parent = neo, neo
		a.WorldPosition, b.WorldPosition = p - u * l / 2, p + u * l / 2
		local e = Instance.new("Beam") e.Attachment0, e.Attachment1 = a, b
		e.Texture, e.TextureMode, e.TextureLength, e.TextureSpeed = "rbxasset://textures/particles/smoke_main.dds", Enum.TextureMode.Stretch, 1, 0
		e.Color, e.LightEmission, e.LightInfluence, e.FaceCamera, e.Width0, e.Width1, e.Segments = ColorSequence.new(C3(164, 163, 163)), 0, 1, true, r, r, 5
		e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, mo), NumberSequenceKeypoint.new(0.7, mo), NumberSequenceKeypoint.new(1, 1)})
		e.Parent = neo suong += 1
	end
	for _, a in BC.vien do -- lùi dần vào trong tới khi cả dải nằm trên đất thấp, không cắt vào vách núi
		local r = math.sqrt(a[1] ^ 2 + a[2] ^ 2) local ra, u = V(a[1] / r, 0, a[2] / r), V(-a[2] / r, 0, a[1] / r)
		for lui = 60, 300, 15 do
			local p, cao = ra * (r - lui), 0
			for q = -130, 130, 26 do local e = p + u * q cao = math.max(cao, H(e.X, e.Z), H(e.X + ra.X * 18, e.Z + ra.Z * 18)) end
			if cao < 24 then DAI(p + V(0, 24, 0), u, 330, 62, 0.64) break end
		end
	end
	for _, n in BC.nuoc do for i = 1, #n.diem - 1, 2 do local a, b = V(n.diem[i][1], 0, n.diem[i][2]), V(n.diem[i + 1][1], 0, n.diem[i + 1][2]) DAI((a + b) / 2 + V(0, 9, 0), (b - a).Unit, math.min(260, (b - a).Magnitude * 1.2), 30, 0.55) end end
	for _ = 1, 600 do if suong >= 84 then break end local x, z = R(-1450, 1450), R(-1450, 1450) local _, d = CACH(x, z) if d > 55 and H(x, z) < 11 then local t = R(0, 6.28) DAI(V(x, H(x, z) + 13, z), V(math.cos(t), 0, math.sin(t)), R(180, 280), 38, 0.6) end end
end
local k = 0 for _, x in g:GetDescendants() do if x:IsA("BasePart") then x.Locked = true k += 1 if x.Name ~= "TuongVien" and x.Position.Magnitude > 700 then x.CastShadow = false x.CanCollide = false x.CanQuery = false end end end
print("DatPhu khối", k, "vách", vach, "xa", xa, "sương", suong, "giây", math.floor(os.clock() - t0))
