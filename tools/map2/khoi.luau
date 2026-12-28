-- khối thô: cây khổng lồ, cầu, 12 khu, sân boss, trại. Chỉ để thử tỉ lệ và lối đi, chưa phải hình thật
local GO, THAN, DA, XUONG, VAI, REU = C3(74, 57, 45), C3(34, 30, 29), C3(98, 94, 90), C3(176, 168, 150), C3(104, 34, 28), C3(52, 64, 38)
local W1, D1 = M.Wood, M.Slate
local rnd = Random.new(11) local dat, boqua = {}, 0
-- tìm chỗ trống gần (x, z) cho vật bán kính r: tránh đường, sân boss, nước, dốc, vật đã đặt
local TRONG = {} for _, d in BC.diem do local r = ({SanBoss = 142, BossNho = 40, Trai = 15})[d.loai] if r then TRONG[#TRONG + 1] = {d.x, d.z, r} end end
local TREN = {} for _, d in BC.duong do if d.tren then for _, q in d.diem do TREN[#TREN + 1] = q end end end -- lưng rễ phải chừa lối giữa
local function TIM(x, z, r, xa)
	for k = 0, (xa or 60) // 4 do for a = 0, if k == 0 then 0 else 15 do
		local u, w = x + math.cos(a * math.pi / 8) * k * 4, z + math.sin(a * math.pi / 8) * k * 4
		local dd, _, v, dt, tg, dn, dr = CACH(u, w) local ok = dd > r + 2 and dn > r + 3 and dr > r + 3 and v < -r and math.abs(dt) > r + (if tg and tg.loai == "re" then 13 else 6)
		if ok then for _, t in TRONG do if (u - t[1]) ^ 2 + (w - t[2]) ^ 2 < (t[3] + r) ^ 2 then ok = false break end end end
		if ok and tg and tg.loai == "re" and dt < 0 then for _, q in TREN do if (u - q[1]) ^ 2 + (w - q[2]) ^ 2 < (r + 9) ^ 2 then ok = false break end end end
		if ok then TRONG[#TRONG + 1] = {u, w, r} return u, H(u, w), w end
	end end boqua += 1 return nil end
local function goc(x, z, u, w) return math.atan2(u - x, w - z) end -- quay mặt +Z về (u, w)

do local m = MOI("CoThu", "Model") m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- cây khổng lồ luôn thấy từ xa
	local x, z, y = -380, -420, 41
	local mo = {[-90] = true, [0] = true, [135] = true}
	for i = 0, 23 do local g = i * 15 - 180 + 0 local hoc = false for q in mo do local e = math.abs((g - q + 180) % 360 - 180) if e < 16 then hoc = true end end
		local a = math.rad(g) local h, day = 210 + rnd:NextNumber(-12, 12), if hoc then 24 else -4
		P(m, V(21, h - day, 26), CF(x + math.cos(a) * 66, y + day + (h - day) / 2, z + math.sin(a) * 66) * CFrame.Angles(0, -a + math.pi / 2, 0), if i % 3 == 0 then THAN else GO, W1)
		if not hoc and i % 2 == 0 then local c = V(math.cos(a), 0, math.sin(a)) THANH(m, V(x, y + 62, z) + c * 72, V(x, y - 6, z) + c * 88, 16, 14, GO, W1) end end
	for t = 0, 2 do for i = 0, 9 do local a = math.rad(i * 36 + t * 14) local r = 56 - t * 11 P(m, V(r * 0.7, 74, 22), CF(x - t * 6, y + 238 + t * 66, z + t * 5) * CFrame.Angles(0, -a + math.pi / 2, 0) * CF(0, 0, r - 10) * CFrame.Angles(-0.09, 0, 0), if (i + t) % 4 == 0 then THAN else GO, W1) end end
	for i = 0, 6 do local a = math.rad(i * 51) THANH(m, V(x - 12 + math.cos(a) * 24, y + 390, z + 10 + math.sin(a) * 24), V(x - 12 + math.cos(a) * 34, y + 430 + (i * 37) % 60, z + 10 + math.sin(a) * 34), 14, 12, THAN, W1) end
	for i, c in {{20, 215, 260, 70, 30}, {110, 260, 210, 90, 26}, {165, 200, 280, 40, 32}, {235, 290, 230, 110, 26}, {310, 240, 250, 60, 28}, {265, 330, 150, 120, 20}} do local a = math.rad(c[1]) local d = V(math.cos(a), 0, math.sin(a))
		local p0 = V(x, y + c[2], z) + d * 30 local p1 = p0 + d * c[3] * 0.55 + V(0, c[4] * 0.3, 0) local p2 = p0 + d * c[3] + V(0, c[4], 0) THANH(m, p0, p1, c[5], c[5], GO, W1, true) THANH(m, p1, p2, c[5] * 0.6, c[5] * 0.6, THAN, W1, true)
		for s = -1, 1, 2 do local e = V(math.cos(a + s * 0.7), 0.5, math.sin(a + s * 0.7)) THANH(m, p1, p1 + e * c[3] * 0.45, c[5] * 0.4, c[5] * 0.4, THAN, W1, true) end end
	for i = 0, 5 do local a = math.rad(i * 60 + 30) P(m, V(3, 60, 3), CF(x + math.cos(a) * 80, y + 130, z + math.sin(a) * 80), C3(255, 110, 40), M.Neon, true) end
	XOAN(m, x, z, 100, 186, 312, y, 120, 20, GO, M.WoodPlanks) P(m, V(56, 3, 56), CF(-306, 118.5, -494) * CFrame.Angles(0, 0.78, 0), GO, M.WoodPlanks)
	P(m, V(14, 4, 9), CF(-380, y + 2, -400), DA, D1) m.Parent = KHO end

do local m = MOI("Cau") for _, d in BC.duong do if not d.cau then continue end local a, b = d.diem[1], d.diem[#d.diem] local A, B = V(a[1], d.caoDau, a[2]), V(b[1], d.caoCuoi, b[2]) local u = (B - A).Unit
	if d.caoDau > 10 then THANH(m, A - u * 12 - V(0, 8, 0), B + u * 12 - V(0, 8, 0), d.rong, 16, GO, W1) else THANH(m, A - u * 8 - V(0, 1.2, 0), B + u * 8 - V(0, 1.2, 0), d.rong, 3, GO, M.WoodPlanks) for s = -1, 1, 2 do local n = V(-u.Z, 0, u.X) * (s * (d.rong / 2 - 0.5)) THANH(m, A + n + V(0, 3.4, 0), B + n + V(0, 3.4, 0), 1, 1, GO, W1) end end end m.Parent = KHO end
task.wait()

local K = MOI("Khu")
do local x, z = 150, -1200 for i = 0, 15 do local a = i * math.pi / 8 local u, y, w = TIM(x + math.cos(a) * (82 + i % 3 * 16), z + math.sin(a) * (82 + i % 3 * 16), 6, 24) if u then local h = 46 + i % 4 * 9 P(K, V(9, h, 9), CF(u, y + h / 2 - 3, w), THAN, W1) for s = -1, 1, 2 do local p = V(u, y + h * 0.7, w) local q = p + V(math.cos(a + s) * 20, 14, math.sin(a + s) * 20) THANH(K, p, q, 5, 5, THAN, W1, true) THANH(K, q, q + V(math.cos(a + s) * 3, 20, math.sin(a + s) * 3), 3, 3, XUONG, W1, true) end end end end
do local x, z, y = -962, -1076, 60 P(K, V(48, 44, 56), CF(x, y + 40, z), XUONG, D1) P(K, V(30, 26, 44), CF(x, y + 30, z + 44), XUONG, D1) for s = -1, 1, 2 do P(K, V(10, 34, 12), CF(x + s * 19, y + 9, z + 12), XUONG, D1) P(K, V(10, 34, 12), CF(x + s * 19, y + 9, z - 20), XUONG, D1) P(K, V(12, 12, 2), CF(x + s * 12, y + 44, z + 28.5), THAN, D1, true)
	local p = V(x + s * 20, y + 60, z - 12) for i, q in {V(34, 26, -8), V(22, 40, 10), V(4, 34, 14)} do local r = p + V(q.X * s, q.Y, q.Z) THANH(K, p, r, 9 - i * 2, 9 - i * 2, XUONG, D1, true) THANH(K, r, r + V(s * -6, 22, 16), 4, 4, XUONG, D1, true) p = r end end
	XOAN(K, x, z, 45, 100, 330, y, y + 62, 13, DA, D1) end
do local u, y, w = TIM(975, -1125, 40, 60) if u then THANH(K, V(u, y - 4, w), V(u + 4, y + 118, w - 6), 20, 20, GO, W1) THANH(K, V(u + 4, y + 114, w - 6), V(u - 60, y + 134, w + 40), 14, 14, GO, W1) XOAN(K, u, w, 24, 0, 470, y, y + 90, 14, GO, M.WoodPlanks) local a = math.rad(470) P(K, V(50, 3, 50), CF(u + math.cos(a) * 44, y + 88.5, w + math.sin(a) * 44), GO, M.WoodPlanks) for i = 0, 5 do P(K, V(12, 12, 12), CF(u - 14 - i * 9, y + 104 + i * 2, w + 8 + i * 6), THAN, W1, true) end end end
local function nha(x, z, s, mau, cao, u0, w0) local u, y, w = TIM(x, z, s * 0.62, 40) if not u then return end local g = CF(u, y, w) * CFrame.Angles(0, goc(u, w, u0, w0), 0)
	P(K, V(1.5, cao, s), g * CF(-s / 2, cao / 2 - 1, 0), mau, W1) P(K, V(1.5, cao, s), g * CF(s / 2, cao / 2 - 1, 0), mau, W1) P(K, V(s, cao, 1.5), g * CF(0, cao / 2 - 1, -s / 2), mau, W1) for q = -1, 1, 2 do P(K, V(s / 2 - 5, cao, 1.5), g * CF(q * (s / 4 + 2.5), cao / 2 - 1, s / 2), mau, W1) P(K, V(s * 0.72, 1.5, s + 4), g * CF(q * s * 0.27, cao + s * 0.2, 0) * CFrame.Angles(0, 0, -q * 0.75), THAN, W1) end end
for i = 0, 9 do local a = i * 0.628 nha(620 + math.cos(a) * 78, -130 + math.sin(a) * 78, 24 + i % 3 * 4, GO, 14, 620, -130) end nha(690, -190, 30, DA, 18, 620, -130)
nha(835, 565, 54, GO, 26, 760, 520) do local u, y, w = TIM(860, 480, 8, 60) if u then P(K, V(7, 60, 7), CF(u, y + 28, w), GO, W1) THANH(K, V(u - 20, y + 56, w), V(u + 60, y + 62, w), 5, 5, GO, W1, true) end end
do local x, z = 1110, 1000 for i = 0, 2 do local g = CF(x, H(x, z) - 4, z) * CFrame.Angles(0, i * 1.05 + 0.5, 0) local t for k = 0, 10 do local a = math.pi * k / 10 local p = (g * CF(math.cos(a) * 92, math.sin(a) * 84, 0)).Position if t then THANH(K, t, p, 14, 14, GO, W1, k > 2 and k < 9) end t = p end end end
for i = 0, 17 do local a = i * 0.35 local u, y, w = TIM(500 + math.cos(a) * (40 + i % 3 * 22), 1250 + math.sin(a) * (40 + i % 3 * 22), 3, 16) if u then local g = CF(u, y, w) * CFrame.Angles(0, goc(u, w, 500, 1250), 0) P(K, V(4, 5, 5), g * CF(0, 1.5, 0), THAN, D1) P(K, V(3.4, 5, 2.4), g * CF(0, 6, 0.5) * CFrame.Angles(0.3, 0, 0), THAN, D1) P(K, V(2, 2, 2), g * CF(0, 9, 1.6), THAN, D1) end end
do local u, y, w = TIM(500, 1250, 8, 60) if u then for i = 0, 7 do local a = i * math.pi / 4 P(K, V(6, 5, 2), CF(u + math.cos(a) * 7, y + 1.5, w + math.sin(a) * 7) * CFrame.Angles(0, -a + math.pi / 2, 0), DA, D1) end end end
for i = 0, 11 do local a = i * 0.52 local u, y, w = TIM(-450 + math.cos(a) * 130, 560 + math.sin(a) * 130, 9, 40) if u then local h = 14 + i * 7 % 22 P(K, V(16, h, 13), CF(u, y + h / 2 - 3, w) * CFrame.Angles(0.12, a, 0.1), THAN, D1) P(K, V(1.2, h * 0.6, 1), CF(u, y + h * 0.35, w) * CFrame.Angles(0.12, a, 0.1) * CF(0, 0, 6.6), C3(255, 96, 30), M.Neon, true) end end
for i, c in {{-1060, 1140, 80}, {-930, 1035, 66}, {-920, 1165, 14}} do local u, y, w = TIM(c[1], c[2], if i < 3 then 42 else 26, 80) if not u then print("thiếu lò", i) continue end for k = 0, 7 do local a = k * math.pi / 4 P(K, V(25, c[3] + 4, 7), CF(u, y + c[3] / 2 - 2, w) * CFrame.Angles(0, -a + math.pi / 2, 0) * CF(0, 0, 24), if k % 3 == 0 then DA else THAN, D1) end P(K, V(42, 2, 42), CF(u, y + c[3] - 5, w), C3(170, 64, 24), M.CrackedLava)
	if i < 3 then XOAN(K, u, w, 36, 0, 380, y, y + c[3] + 0.5, 13, GO, M.WoodPlanks) end end
local function leu(x, z, u0, w0, mau) local u, y, w = TIM(x, z, 8, 24) if not u then return end local g = CF(u, y, w) * CFrame.Angles(0, goc(u, w, u0, w0), 0) for s = -1, 1, 2 do P(K, V(1, 14, 14), g * CF(s * 4.4, 4.6, 0) * CFrame.Angles(0, 0, s * 0.72), mau, M.Fabric) end end
for i = 0, 7 do local a = i * 0.785 leu(-1250 + math.cos(a) * 62, 250 + math.sin(a) * 62, -1250, 250, C3(84, 70, 56)) end
for i = 0, 5 do local u, y, w = TIM(-1250 + i * 16 - 40, 214, 6, 40) if u then for a = 0, 3 do for b = -1, 1 do P(K, V(0.8, 9, 0.8), CF(u, y + 4, w) * CFrame.Angles(0, a * math.pi / 2, 0) * CF(b * 3.5, 0, 4), THAN, M.Metal) end end P(K, V(9, 0.8, 9), CF(u, y + 8.8, w), THAN, M.Metal) end end
for i = 0, 15 do local a = i * 0.392 local r = 66 + i % 4 * 16 local u, y, w = TIM(-780 + math.cos(a) * r, 30 + math.sin(a) * r, 13, 40) if u then local h = 50 + i * 13 % 30 local b = a + 0.9 + i % 3 local d = V(math.cos(b), 0.12, math.sin(b)) * 13 THANH(K, V(u, y + 3.5, w) - d, V(u, y + 3.5, w) + d, 9, 9, GO, W1) P(K, V(12, 12, 5), CFrame.lookAt(V(u, y + 5, w) - d, V(u, y + 5, w)), THAN, W1) end end
K.Parent = KHO task.wait()

do local m = MOI("Diem") local mauSan = {C3(150, 146, 140), C3(110, 100, 90), C3(92, 92, 96), C3(70, 84, 54), C3(92, 74, 56), C3(60, 50, 48)} local ns = 0
	for _, d in BC.diem do local y = H(d.x, d.z)
		if d.loai == "SanBoss" then ns += 1 for i = 0, 23 do local a = i * math.pi / 12 local u, w = d.x + math.cos(a) * 147, d.z + math.sin(a) * 147 if CACH(u, w) > 7 then local h = 18 + i * 7 % 16 P(m, V(12, h, 9), CF(u, H(u, w) + h / 2 - 3, w) * CFrame.Angles(0, -a, 0), mauSan[ns], D1) end end
		elseif d.loai == "Trai" then K = m for i = 0, 2 do local a = i * 2.1 + d.x leu(d.x + math.cos(a) * 24, d.z + math.sin(a) * 24, d.x, d.z, C3(96, 82, 66)) end P(m, V(5, 1.4, 5), CF(d.x, y + 0.5, d.z), C3(255, 120, 44), M.Neon, true) P(m, V(1, 18, 1), CF(d.x + 5, y + 8, d.z + 5), GO, W1) P(m, V(5, 8, 0.4), CF(d.x + 7.5, y + 13, d.z + 5), VAI, M.Fabric, true)
		elseif d.loai == "NhaNguyen" then K = m nha(d.x, d.z, 26, DA, 20, 0, 0)
		elseif d.loai == "BossNho" then for i = 0, 7 do local a = i * math.pi / 4 + 0.2 local u, w = d.x + math.cos(a) * 46, d.z + math.sin(a) * 46 if CACH(u, w) > 4 then P(m, V(4, 9, 3), CF(u, H(u, w) + 3, w) * CFrame.Angles(0, -a, 0.1), DA, D1) end end
		elseif d.loai == "XuatPhat" then local g = CF(d.x, y, d.z) * CFrame.Angles(0, goc(d.x, d.z, 0, 0), 0) for s = -1, 1, 2 do P(m, V(5, 26, 5), g * CF(s * 13, 12, 14), DA, D1) end P(m, V(34, 5, 5), g * CF(0, 27, 14), DA, D1) end end
	for _, d in BC.noi do local u, y, w = TIM(d.x, d.z, 7, 24) if u then P(m, V(9, 8, 7), CF(u, y + 3, w) * CFrame.Angles(0, d.x, 0.15), DA, D1) P(m, V(3, 16, 3), CF(u + 5, y + 7, w + 3) * CFrame.Angles(0.1, 0, 0.2), GO, W1) end end
	local s = Instance.new("SpawnLocation") s.Anchored, s.Size, s.Transparency, s.CanCollide, s.Position, s.Parent = true, V(12, 1, 12), 1, false, V(-280, H(-280, 1580) + 1, 1580), m m.Parent = KHO end
local n = 0 for _, x in KHO:GetDescendants() do if x:IsA("BasePart") then n += 1 end end print("khối", n, "không có chỗ đặt", boqua)
