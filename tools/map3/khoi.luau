-- khối thô: cầu, mái, Nhà Thờ, 12 khu, sân boss, trại. Chỉ để thử tỉ lệ và lối đi, chưa phải hình thật
local CS = game:GetService("CollectionService")
local GO, GOT, DA, DAT, MAI, SAT, VAI, NAM = C3(112, 88, 62), C3(70, 54, 40), C3(128, 128, 120), C3(92, 94, 90), C3(74, 86, 92), C3(80, 74, 68), C3(112, 40, 36), C3(150, 104, 96)
local W1, D1, pi, cos, sin = M.WoodPlanks, M.Slate, math.pi, math.cos, math.sin
local rnd, boqua, dem = Random.new(31), {}, {}
local function R(a, b) return rnd:NextNumber(a, b) end
local khu = {} for _, k in BC.khu do khu[k.ten] = k end
local TRONG = {} for _, d in BC.diem do local r = ({SanBoss = 144, BossNho = 44, Trai = 20, XuatPhat = 22, NhaNguyen = 16, LoRen = 16, TamBanDo = 10})[d.loai] if r then TRONG[#TRONG + 1] = {d.x, d.z, r} end end
for _, d in BC.noi do TRONG[#TRONG + 1] = {d.x, d.z, 12} end
local CAU = {} for _, d in BC.duong do if d.cau then local a, b = V(d.diem[1][1], 0, d.diem[1][2]), V(d.diem[2][1], 0, d.diem[2][2]) CAU[#CAU + 1] = {a, (b - a).Unit, (b - a).Magnitude, d.rong / 2} end end
local function xaCau(x, z) local m = 1e9 local p = V(x, 0, z) for _, c in CAU do local t = math.clamp((p - c[1]):Dot(c[2]), 0, c[3]) m = math.min(m, (p - c[1] - c[2] * t).Magnitude - c[4]) end return m end
local NT = BC.nhaTho local ntc, nts = cos(NT.goc), sin(NT.goc)
local function NTW(a, b) return NT.x + a * ntc - b * nts, NT.z + a * nts + b * ntc end
-- chỗ này đặt được vật bán kính r không: tránh đường, dốc, cầu, bãi, mép cao thấp
local function DUOC(x, z, r, loai) local dd, _, v, l, dt, dr = CACH(x, z) if l ~= loai or dd < r + 3 or dr < r + 4 or dt < r + 8 or v > -r - 10 or xaCau(x, z) < r + 3 then return false end
	if (x - NT.x) ^ 2 + (z - NT.z) ^ 2 < (128 + r) ^ 2 then return false end for _, t in TRONG do if (x - t[1]) ^ 2 + (z - t[2]) ^ 2 < (t[3] + r) ^ 2 then return false end end return true end
-- rải n vật bán kính r trong vòng tròn (x, z, R): lam(x, y, z, góc)
local function RAI(ten, x, z, bk, n, r, loai, lam) local ok = 0 for _ = 1, n * 40 do if ok >= n then break end local a, q = R(0, 2 * pi), bk * math.sqrt(R(0, 1)) local u, w = x + cos(a) * q, z + sin(a) * q if DUOC(u, w, r, loai) then TRONG[#TRONG + 1] = {u, w, r + 3} lam(u, H(u, w), w, R(0, 2 * pi)) ok += 1 end end dem[ten] = ok if ok < n * 0.6 then boqua[#boqua + 1] = ten .. " " .. ok .. "/" .. n end end
local function QUAY(x, y, z, g) return CF(x, y, z) * CFrame.Angles(0, g, 0) end
-- nhà khối: thân, hai tấm mái; y là mặt đất
local function NHA(m, cf, r, d, c, mau, mm) P(m, V(r, c + 4, d), cf * CF(0, c / 2 - 2, 0), mau, D1) local n = r * 0.32 for s = -1, 1, 2 do P(m, V(math.sqrt((r / 2) ^ 2 + n ^ 2) + 2, 2, d + 4), cf * CF(s * r / 4, c + n / 2, 0) * CFrame.Angles(0, 0, -s * math.atan2(n, r / 2)), mm or MAI, D1) end end

-- lối lên vòng quanh trụ vuông nửa cạnh n (tọa độ trong khung cf), từ cao y0 tới y1, rộng w; hết lối là chiếu nghỉ rộng chạm đỉnh trụ
local function LOILEN(cha, cf, n, y0, y1, w, mau, vl) local m = Instance.new("Model") m.Name = "LoiLen" m.Parent = cha local r = n + w / 2 local g = {V(r, 0, r), V(-r, 0, r), V(-r, 0, -r), V(r, 0, -r)} local len = 2 * r - w local k = math.ceil((y1 - y0) / (len * 0.6)) local len1 = (y1 - y0) / k
	for i = 0, k do local p = g[i % 4 + 1] + V(0, y0 + len1 * i, 0) local s = if i == k then w + 6 else w P(m, V(s, 1.6, s), cf * CF(p - V(0, 0.8, 0)), mau, vl).Name = "Chieu" .. i if i < k then local q = g[(i + 1) % 4 + 1] + V(0, y0 + len1 * (i + 1), 0) local u = Vector3.new(q.X - p.X, 0, q.Z - p.Z).Unit * (w / 2) local a, b = cf * (p + u - V(0, 0.8, 0)), cf * (q - u - V(0, 0.8, 0)) local t = (b - a).Unit * 0.8 THANH(m, a - t, b + t, w, 1.6, mau, vl) end end end
TRONG[#TRONG + 1] = {-1320, 170, 28} TRONG[#TRONG + 1] = {-20, -1500, 30}
-- tới mép đường dưới đáy gần nhất
local function xaDay(x, z) local g = 1e9 for _, d in BC.duong do if d.mat == "day" then for i = 1, #d.diem - 1 do local a, b, p = V(d.diem[i][1], 0, d.diem[i][2]), V(d.diem[i + 1][1], 0, d.diem[i + 1][2]), V(x, 0, z) local u = b - a local t = math.clamp((p - a):Dot(u) / math.max(u:Dot(u), 1e-6), 0, 1) g = math.min(g, (p - a - u * t).Magnitude - d.rong / 2) end end end return g end
do local m = MOI("Cau", "Model") -- cầu: ván phẳng, gờ thấp hai bên, cọc xuống tận đáy
	for _, d in BC.duong do if not d.cau then continue end local y = d.caoDau local a, b = V(d.diem[1][1], y - 1, d.diem[1][2]), V(d.diem[2][1], y - 1, d.diem[2][2]) local u = (b - a).Unit local n = V(-u.Z, 0, u.X) local da = y > 10
		for _, e in {a - u * 4, b + u * 4} do P(m, V(d.rong + 12, 1.8, 14), CFrame.lookAt(e, e + u), if da then DA else GO, if da then D1 else W1).Name = "DauCau" end
		THANH(m, a - u * 3, b + u * 3, d.rong, 2, if da then DA else GO, if da then D1 else W1).Name = "Van" for s = -1, 1, 2 do THANH(m, a + n * s * (d.rong / 2 - 0.5) + V(0, 1.4, 0), b + n * s * (d.rong / 2 - 0.5) + V(0, 1.4, 0), 1, 1, GOT, W1) end
		local l = (b - a).Magnitude for i = 1, l // 36 do local q = a + u * (i * l / (l // 36 + 1)) local h = H(q.X, q.Z) if y - h > 6 then for s = -1, 1, 2 do local e = q + n * s * (d.rong / 2 - 1.5) local _, _, _, _, _, dr = CACH(e.X, e.Z) if dr < 3 or xaDay(e.X, e.Z) < 3 then continue end --[[ không cắm cọc giữa đường bên dưới ]] P(m, V(2.4, y - h + 2, 2.4), CF(e.X, (y + h) / 2 - 2, e.Z), GOT, W1) end end end end
	m.Parent = KHO end

do local m = MOI("NhaTho", "Model") m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- đáy -30, mái dưới mặt nước; chỉ tháp nhô lên
	local y, c = CAO.day, 25 local cf = QUAY(NT.x, y, NT.z, -NT.goc) -- trục X của cf chạy dọc nhà
	for _, t in NT.tuong do local a, b = V(t[1][1], y + c / 2 - 2, t[1][2]), V(t[2][1], y + c / 2 - 2, t[2][2]) THANH(m, a, b, 5, c + 4, DA, D1).Name = "Tuong" end
	local D, Rg = NT.dai / 2, NT.rong / 2 for s = -1, 1, 2 do P(m, V(NT.dai + 6, 2, Rg + 5), cf * CF(0, c + 3.5, s * Rg / 2) * CFrame.Angles(s * 0.12, 0, 0), MAI, D1).Name = "Mai" for i = -2, 2 do if i ~= 0 then P(m, V(5, c + 6, 5), cf * CF(i * 36, c / 2, s * 26), DAT, D1).Name = "Cot" end end end
	for i, q in {{-D, 0, true}, {D, 0, true}, {0, -Rg, false}, {0, Rg, false}} do P(m, V(40, 5, 5.4), cf * CF(q[1], c - 0.5, q[2]) * CFrame.Angles(0, if q[3] then pi / 2 else 0, 0), DA, D1)
		local e = P(m, V(40, c - 2, 3), cf * CF(q[1], c / 2 - 2, q[2]) * CFrame.Angles(0, if q[3] then pi / 2 else 0, 0), GOT, W1) e.Name = "Cua" .. i CS:AddTag(e, "Map3_CuaNhaTho") end
	-- tháp chuông nghiêng, đứng ngoài tường bắc
	local x, z = NTW(75, -Rg - 36) local tn = CF(x, y, z) * CFrame.Angles(0.07, -NT.goc, 0.05) P(m, V(32, 130, 32), tn * CF(0, 59, 0), DA, D1).Name = "Thap" for a = 0, 3 do local g = CFrame.Angles(0, a * pi / 2, 0) P(m, V(6, 26, 6), tn * g * CF(12, 137, 12), DAT, D1) end P(m, V(36, 3, 36), tn * CF(0, 151, 0), MAI, D1) P(m, V(20, 26, 20), tn * CF(0, 164, 0) * CFrame.Angles(0, pi / 4, 0), MAI, D1) P(m, V(12, 14, 12), tn * CF(0, 138, 0), C3(150, 108, 62), M.Metal)
	TRONG[#TRONG + 1] = {x, z, 36} LOILEN(m, tn, 16, 0.5, 124, 8, GO, W1) for _, c in KHO:GetChildren() do if c.Name == "ChuongNuoc" then c:Destroy() end end local e = P(m, V(2, 2, 2), tn * CF(0, 128, 0), DA, D1, true) e.Name, e.Transparency = "ChuongNuoc", 1 CS:AddTag(e, "Map3_ChuongNuoc") m.Parent = KHO e.Parent = KHO
	P(m, V(12, 4, 7), cf * CF(D - 24, 1.5, 0), DAT, D1) end

local m = MOI("Khu", "Model") local function N(ten) local f = Instance.new("Model") f.Name = ten f.Parent = m return f end
do local f = N("PhoChim") -- nhà phố dưới đáy, nóc thấp hơn mặt nước
	local k = khu["Phố Chìm"] RAI("nhà phố", k.x, k.z, 330, 46, 17, "long", function(x, y, z, g) NHA(f, QUAY(x, y, z, math.floor(g / (pi / 2)) * pi / 2 + 0.2), R(20, 26), R(20, 28), R(14, 22), if R(0, 1) < 0.5 then DA else DAT) end)
	RAI("nhà phố nam", 300, 780, 330, 34, 17, "long", function(x, y, z, g) NHA(f, QUAY(x, y, z, math.floor(g / (pi / 2)) * pi / 2 - 0.3), R(20, 26), R(20, 28), R(14, 22), DAT) end)
	-- mái nổi: bờ gờ và ống khói quanh mép làm chỗ nấp
	for _, t in BC.tang do if t.loai == "con" and t.ten:find("^Mái") then for i = 0, 4 do local a = i * 2 * pi / 5 + 0.6 local x, z = t.x + cos(a) * (t.r - 13), t.z + sin(a) * (t.r - 13) if CACH(x, z) > 5 and xaCau(x, z) > 5 then P(f, V(5, 10, 5), CF(x, 12, z), DAT, D1) end end end end end
do local f, k = N("HoChuong"), khu["Hố Chuông"] -- quả chuông lớn nằm nghiêng, vòng tường vỡ
	local y = H(k.x - 30, k.z - 62) P(f, V(26, 30, 26), CF(k.x - 34, y + 12, k.z - 66) * CFrame.Angles(0.5, 0.4, 0.2), C3(132, 98, 60), M.Metal) TRONG[#TRONG + 1] = {k.x - 34, k.z - 66, 20}
	for i = 0, 19 do local a = i * pi / 10 local x, z = k.x + cos(a) * 112, k.z + sin(a) * 112 local dd, _, _, l, dt, dr = CACH(x, z) if l == "long" and dd > 16 and dr > 16 and dt > 12 and xaCau(x, z) > 14 then P(f, V(24, R(8, 18), 6), QUAY(x, H(x, z) + 4, z, -a + pi / 2), DA, D1) end end end
do local f, k = N("RungCotBuom"), khu["Rừng Cột Buồm"] local function THUYEN(x, y, z, g, dai, cot) local cf = QUAY(x, y, z, g) * CFrame.Angles(0, 0, R(-0.25, 0.25)) P(f, V(dai * 0.3, 10, dai), cf * CF(0, 3, 0), GOT, W1) P(f, V(dai * 0.36, 3, dai * 0.3), cf * CF(0, 9, dai * 0.33), GO, W1) if cot then P(f, V(2.6, cot, 2.6), cf * CF(0, cot / 2 + 6, 0), GO, W1) P(f, V(dai * 0.7, 1.6, 1.6), cf * CF(0, cot * 0.75 + 6, 0), GO, W1) end end
	RAI("xác thuyền", k.x, k.z, 300, 16, 19, "long", function(x, y, z, g) THUYEN(x, y, z, g, R(34, 40), R(60, 95)) end) RAI("thuyền tang", khu["Nghĩa Địa Thuyền Tang"].x, khu["Nghĩa Địa Thuyền Tang"].z, 320, 26, 10, "long", function(x, y, z, g) THUYEN(x, y, z, g, R(16, 20)) end)
	RAI("thuyền bến", khu["Bến Phà"].x, khu["Bến Phà"].z, 170, 7, 12, "dat", function(x, y, z, g) THUYEN(x, y, z, g, R(18, 22)) end) RAI("sen khô", 1340, 620, 170, 10, 4, "long", function(x, y, z, g) P(f, V(1.4, 26, 1.4), QUAY(x, y + 12, z, g), GOT, W1) P(f, V(9, 1, 9), QUAY(x, y + 25, z, g), C3(96, 100, 62), D1) end) RAI("thuyền bắc", 170, -900, 180, 6, 14, "long", function(x, y, z, g) THUYEN(x, y, z, g, 26, 50) end)
	-- cột buồm chính trên mạn tàu lớn
	P(f, V(6, 90, 6), CF(k.x + 30, 50, k.z - 40), GO, W1) P(f, V(18, 1.6, 18), CF(k.x + 30, 79.2, k.z - 40), GO, W1) LOILEN(f, CF(k.x + 30, 0, k.z - 40), 9, 8.3, 80, 8, GO, W1) for i = 0, 3 do P(f, V(1.6, 74, 1.6), CF(k.x + 30, 43, k.z - 40) * CFrame.Angles(0, i * pi / 2, 0) * CF(8, 0, 8), GOT, W1) end P(f, V(60, 2, 3), CF(k.x + 30, 76, k.z - 40), GO, W1) end
do local f = N("Lang") local k = khu["Xóm Nhà Sàn"] RAI("nhà sàn", k.x, k.z, 185, 13, 15, "dat", function(x, y, z, g) local cf = QUAY(x, y, z, g) for a = -1, 1, 2 do for b = -1, 1, 2 do P(f, V(2, 11, 2), cf * CF(a * 8, 4, b * 8), GOT, W1) end end NHA(f, cf * CF(0, 11, 0), 20, 20, 9, GO, GOT) end)
	k = khu["Bến Phà"] RAI("nhà kho bến", k.x, k.z, 170, 7, 18, "dat", function(x, y, z, g) NHA(f, QUAY(x, y, z, g), 24, 30, 14, GO, GOT) end)
	k = khu["Ruộng Muối"] RAI("đống muối", k.x, k.z, 190, 14, 9, "dat", function(x, y, z, g) P(f, V(13, 9, 13), QUAY(x, y + 2, z, g), C3(206, 204, 194), M.Salt) P(f, V(7, 6, 7), QUAY(x, y + 8, z, g + 0.6), C3(206, 204, 194), M.Salt) end)
	do local h = H(-1320, 170) P(f, V(20, 80, 20), CF(-1320, 30, 170), C3(206, 204, 194), M.Salt) LOILEN(f, CF(-1320, 0, 170), 10, h + 0.3, 70, 8, GO, W1) end -- tháp muối
	k = khu["Vườn Nấm"] RAI("nấm lớn", k.x, k.z, 210, 26, 9, "dat", function(x, y, z, g) local c = R(18, 40) P(f, V(4, c + 4, 4), QUAY(x, y + c / 2 - 2, z, g), C3(170, 162, 142), D1) local q = P(f, V(4, c * 0.8, c * 0.8), CF(x, y + c, z) * CFrame.Angles(0, 0, pi / 2), NAM, D1, true) q.Shape = Enum.PartType.Cylinder end) end
do local f, k = N("NhaMayNuoc"), khu["Nhà Máy Nước"] RAI("nhà máy", k.x, k.z, 150, 4, 24, "dat", function(x, y, z, g) NHA(f, QUAY(x, y, z, 0), 34, 34, 26, DA) end)
	for i, z in {-360, -190, -120} do local x = 1095 - (if i > 1 then 8 * (i - 1) else 0) local q = P(f, V(8, 62, 62), CF(x, 14, z), GOT, W1) q.Shape = Enum.PartType.Cylinder end end -- bánh xe nước nằm trong rãnh
do local f = N("DapVo") -- lan can phía bắc và hai đầu mặt đập: sau đập là khe núi, rơi xuống không lên được
	for x = -440, 460, 60 do local c = if x > 300 then 95 - (x - 300) * 0.35 else 95 P(f, V(61, 34, 3), CF(x, c - 5, -1533.5), DAT, D1) end for _, x in {-469, 489} do P(f, V(3, 60, 26), CF(x, if x < 0 then 77 else 11, -1522), DAT, D1) end do local h = H(-100, -1503) local a, b = V(-100, h - 0.5, -1503), V(60, 94.2, -1503) THANH(f, a, b, 11, 1.6, GO, W1) P(f, V(16, 1.6, 14), CF(67, 94.2, -1504), GO, W1) for i = 1, 5 do local q = a:Lerp(b, i / 5) P(f, V(2, q.Y - h + 4, 2), CF(q.X, (q.Y + h) / 2 - 3, -1499), GOT, W1) end end for x = -440, 460, 60 do local c = if x > 300 then 95 - (x - 300) * 0.35 else 95 P(f, V(61, c + 10, 26), CF(x, c / 2 - 5, -1522), if x // 60 % 2 == 0 then DA else DAT, D1) end for _, x in {710, 760} do P(f, V(50, 60, 26), CF(x, 28, -1490) * CFrame.Angles(0, -0.4, 0), DA, D1) end
	for i = 0, 8 do local x = 380 + i * 12 local dd = CACH(x, -1490) if dd > 12 then P(f, V(10, 8, 10), QUAY(x, 10, -1492 + i % 3 * 4, i), DA, D1) end end end
do local f, k = N("DeLon"), khu["Đê Lớn"] for i = 0, 5 do local a = i * pi / 3 + 0.3 local x, z = k.x + cos(a) * 88, k.z + sin(a) * 88 local dd, _, _, l = CACH(x, z) if l == "de" and dd > 12 then P(f, V(20, 34, 20), QUAY(x, 41, z, -a), DA, D1) P(f, V(24, 3, 24), QUAY(x, 59, z, -a), DAT, D1) end end end
m.Parent = KHO

do local g = MOI("Diem", "Model") for _, d in BC.diem do local f = Instance.new("Model") f.Name = d.ten f:SetAttribute("Loai", d.loai) f.Parent = g local y = H(d.x, d.z)
		-- vòng n vật cách tâm r, chừa đường, dốc, cầu
		local function VONG(n, r, s, mau, vl, le) for i = 0, n - 1 do local a = i * 2 * pi / n + d.x local x, z = d.x + cos(a) * r, d.z + sin(a) * r local dd, _, _, _, dt, dr = CACH(x, z) local h = H(x, z) if dd > s.X / 2 + 2 and dr > s.X / 2 + 2 and xaCau(x, z) > s.X / 2 + 2 and math.abs(h - y) < 4 then P(f, s, QUAY(x, h + s.Y / 2 - 1, z, -a + (le or 0)), mau, vl) end end end
		if d.loai == "SanBoss" then VONG(14, 148, V(7, 16, 5), DA, D1) elseif d.loai == "BossNho" then VONG(8, 49, V(6, 11, 5), DAT, D1) elseif d.loai == "Trai" then VONG(3, 27, V(10, 8, 9), VAI, M.Fabric) P(f, V(4, 1.4, 4), CF(d.x, y + 0.3, d.z), SAT, D1, true)
		elseif d.loai == "NhaNguyen" then local a = 0 for i = 0, 7 do local u, w = d.x + cos(i * pi / 4) * 22, d.z + sin(i * pi / 4) * 22 if CACH(u, w) < 2 then a = i * pi / 4 break end end local cf = QUAY(d.x, y, d.z, -a + pi / 2) -- cửa quay ra đường
			for i = 0, 3 do local g = cf * CFrame.Angles(0, i * pi / 2, 0) local goc = g * V(10, 0, 10) if CACH(goc.X, goc.Z) > 2 then P(f, V(2.4, 16, 2.4), g * CF(10, 6, 10), DA, D1) end local trong = true for u = -8, 8, 4 do local p = g * V(u, 0, 10) if CACH(p.X, p.Z) < 3 then trong = false end end if trong then P(f, V(18, 16, 2), g * CF(0, 6, 10), DA, D1) end end P(f, V(25, 2, 25), cf * CF(0, 15, 0), MAI, D1)
		elseif d.loai == "XuatPhat" then VONG(4, 24, V(4, 20, 4), DAT, D1) elseif d.loai == "LoRen" then VONG(3, 14, V(8, 9, 6), SAT, D1) elseif d.loai == "TamBanDo" then P(f, V(9, 3.4, 6), CF(d.x + 14, y + 1.4, d.z + 14), DA, D1) end end
	for _, d in BC.noi do local y = H(d.x, d.z) if CACH(d.x, d.z) > 7 and xaCau(d.x, d.z) > 7 then P(g, V(7, 7, 7), QUAY(d.x, y + 2.5, d.z, d.x), if d.mai then VAI else GO, W1).Name = "Noi" end end
	g.Parent = KHO end
-- hốc giữa ao sen và chân núi, rơi vào là kẹt: lấp đá
P(KHO.Khu, V(34, 40, 34), CF(1492, 8, 708) * CFrame.Angles(0.1, 0.5, 0.1), DAT, M.Rock).Name = "DaLap"
-- tường vô hình quanh viền: núi chỗ thoải leo ra được, nên phải chặn
do local m = MOI("TuongVien", "Model") m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent for i, a in BC.vien do local b = BC.vien[i % #BC.vien + 1] local k = 1 + 9 / 1650 local p, q = V(a[1] * k, 100, a[2] * k), V(b[1] * k, 100, b[2] * k) local e = THANH(m, p - (q - p).Unit * 2, q + (q - p).Unit * 2, 4, 340, DA, D1) e.Name, e.Transparency, e.CastShadow, e.CanQuery = "Vien", 1, false, false end m.Parent = KHO end
-- chỗ sinh để đi thử
do local c = W:FindFirstChildOfClass("SpawnLocation") if c then c:Destroy() end local d for _, q in BC.diem do if q.ten == "Cửa nam" then d = q end end local s = Instance.new("SpawnLocation") s.Anchored, s.Size, s.Position, s.Transparency, s.CanCollide = true, V(8, 1, 8), V(d.x, H(d.x, d.z) + 0.5, d.z), 1, false s.Parent = W end
local s = "" for k, n in dem do s ..= k .. " " .. n .. ", " end print("khối:", #KHO:GetDescendants(), "|", s) print("thiếu chỗ:", table.concat(boqua, "; "))
