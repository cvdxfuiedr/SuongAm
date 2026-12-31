-- độ cao mặt đất Map 4: hồ băng 0, bờ hồ 12, bậc giữa 40, bậc đỉnh 72, khe -50, viền là núi. Bờ Thật gồ ghề, Bờ Gương phẳng mượt
-- PHOX(x, z): cách nhà phố gần nhất bao xa, có trong quảng trường không (nhà xếp ở pho.json)
-- CACH(x, z): tới mép đường, tới mép bãi trống, tới viền (dương = ngoài), loại mặt, tới mép bậc gần nhất, tới dốc. BEN(x, z) > 0 là Bờ Thật. LAT: điểm soi bên kia
local CAO, H, CACH, BEN, LAT, PHOX = BC.cao, nil, nil, nil, nil, nil
do
	local noise, abs, sqrt, min, max, floor = math.noise, math.abs, math.sqrt, math.min, math.max, math.floor
	local XA = 1e4 local nx, nz = math.sin(math.rad(-BC.goc)), math.cos(math.rad(-BC.goc))
	function BEN(x, z) return x * nx + z * nz end function LAT(x, z) local k = 2 * (x * nx + z * nz) return x - k * nx, z - k * nz end
	local PH = {} for _, k in if BC.pho then BC.pho.khu else {} do local ds, cx, cz = {}, 0, 0 for _, c in BC.khu do if c.ten == k.khu then cx, cz = c.x, c.z end end
		for _, n in BC.pho.nha do if n.khu == k.khu then local doc = abs(-math.sin(n.g) * nx - math.cos(n.g) * nz) < 0.5 ds[#ds + 1] = {n.x * nz - n.z * nx, n.x * nx + n.z * nz, (if doc then n.d else n.r) / 2, (if doc then n.r else n.d) / 2} end end PH[#PH + 1] = {cx * nz - cz * nx, cx * nx + cz * nz, k.r + 40, ds, k.qt} end
	function PHOX(x, z) if BEN(x, z) < 0 then x, z = LAT(x, z) end local u, v, g, qt = x * nz - z * nx, x * nx + z * nz, XA, false
		for _, k in PH do local p, q = abs(u - k[1]), abs(v - k[2]) if p > k[3] or q > k[3] then continue end if k[5] and p < k[5][1] and q < k[5][2] then qt = true end for _, e in k[4] do local a, b = max(0, abs(u - e[1]) - e[3]), max(0, abs(v - e[2]) - e[4]) g = min(g, sqrt(a * a + b * b)) end end return g, qt end
	local function em(t) if t <= 0 then return 0 elseif t >= 1 then return 1 end return t * t * (3 - 2 * t) end
	local function doan(s, x, z) local px, pz = x - s[1], z - s[2] local t = (px * s[3] + pz * s[4]) * s[5] t = if t < 0 then 0 elseif t > 1 then 1 else t px -= s[3] * t pz -= s[4] * t return sqrt(px * px + pz * pz), t end
	local function td(a, b, r) local dx, dz = b[1] - a[1], b[2] - a[2] return {a[1], a[2], dx, dz, 1 / max(dx * dx + dz * dz, 1e-6), r or 0} end
	local function vong(ds) local r = {} for i, a in ds do r[i] = td(a, ds[i % #ds + 1]) end return r end
	local function dau(ds, x, z) local d, trong = XA, false for _, s in ds do d = min(d, (doan(s, x, z))) local z1, z2 = s[2], s[2] + s[4] if (z1 > z) ~= (z2 > z) and x < s[1] + (z - z1) / s[4] * s[3] then trong = not trong end end return if trong then -d else d end
	local VIEN, TANG, DUONG, DOC, BAI = vong(BC.vien), {}, {}, {}, {}
	for i, t in BC.tang do TANG[i] = {vong(t.vung), t.cao, t.loai, t.ten} end
	for _, d in BC.duong do if d.cau then continue end for i = 1, #d.diem - 1 do local s = td(d.diem[i], d.diem[i + 1], d.rong / 2) if d.doc then s.y1, s.y2 = d.caoDau, d.caoCuoi DOC[#DOC + 1] = s end DUONG[#DUONG + 1] = s end end
	local R = {SanBoss = 152, BossNho = 50, Trai = 38, XuatPhat = 42, NhaNguyen = 34, LoRen = 24}
	for _, d in BC.diem do if R[d.loai] then BAI[#BAI + 1] = {d.x, d.z, R[d.loai]} end end
	for _, d in BC.noi do BAI[#BAI + 1] = {d.x, d.z, d.r} end for _, d in BC.diemThem do BAI[#BAI + 1] = {d.x, d.z, 20} end
	for _, c in BC.cong do BAI[#BAI + 1] = {c.x + c.fx * 27, c.z + c.fz * 27, 34} end
	for _, k in BC.khu do BAI[#BAI + 1] = {k.x, k.z, if k.ben then k.r + 25 else k.r * 0.62} end -- năm cặp khu có phố: nền phẳng cả khu
	local O, TAM, LUOI = 80, 130, {}
	local function o(x, z)
		local i, k = floor(x / O), floor(z / O) local ma = i * 4096 + k local c = LUOI[ma]
		if not c then local cx, cz = (i + 0.5) * O, (k + 0.5) * O c = {d = {}, b = {}, g = {}, r = {}}
			for _, s in DUONG do if doan(s, cx, cz) - s[6] < TAM then table.insert(c.d, s) end end
			for _, s in DOC do if doan(s, cx, cz) - s[6] < 80 then table.insert(c.r, s) end end
			for _, b in BAI do if sqrt((cx - b[1]) ^ 2 + (cz - b[2]) ^ 2) - b[3] < TAM then table.insert(c.b, b) end end
			local v = dau(VIEN, cx, cz) local xa = v > -140
			for _, e in TANG do if dau(e[1], cx, cz) < (if xa then 330 else TAM) then table.insert(c.g, e) end end
			c.v = if v < -330 then -XA else nil LUOI[ma] = c end
		return c
	end
	-- ngoài viền thì lấy bậc của điểm ngay trong viền
	local function keo(x, z, v) if v < -6 then return x, z end local r = sqrt(x * x + z * z) local k = max(0, r - v - 6) / r return x * k, z * k end
	function CACH(x, z)
		local c = o(x, z) local dd, db, dt, loai, dr, ten = XA, XA, XA, "bo", XA, nil
		for _, s in c.d do dd = min(dd, doan(s, x, z) - s[6]) end
		for _, b in c.b do local px, pz = x - b[1], z - b[2] db = min(db, sqrt(px * px + pz * pz) - b[3]) end
		local v = c.v or dau(VIEN, x, z) local ax, az = keo(x, z, v)
		for _, e in c.g do local q = dau(e[1], ax, az) dt = min(dt, abs(q)) if q <= 0 then loai, ten = e[3], e[4] end end
		for _, s in c.r do dr = min(dr, doan(s, x, z) - s[6]) end
		return dd, db, v, loai, dt, dr, ten
	end
	function H(x, z)
		local c = o(x, z) local dd, db = XA, XA
		for _, s in c.d do dd = min(dd, doan(s, x, z) - s[6]) end
		for _, b in c.b do local px, pz = x - b[1], z - b[2] db = min(db, sqrt(px * px + pz * pz) - b[3]) end
		local v = c.v or dau(VIEN, x, z) local d = min(dd - 3, db) local that = BEN(x, z) > 0
		local go = 0 if d > 0 then go = em(d / 50) * max(0, if that then noise(x / 80, z / 80, 7.7) * 12 + 3 + noise(x / 22, z / 22, 9.4) * 2.5 else noise(x / 140, z / 140, 4.1) * 7 + 1.5) end
		local ax, az = keo(x, z, v) local y, kg = CAO.bo, 1
		for _, e in c.g do local w = if e[3] == "khe" then 3 else 5 local q = dau(e[1], ax, az) if q < w then local k = max(0, (q + w) / (2 * w)) y = e[2] * (1 - k) + y * k kg = (if e[3] == "ho" or e[3] == "khe" then 0 else 1) * (1 - k) + kg * k end end
		y += go * kg
		if v > -90 and dd > 4 then local m = min(1, max(0, (v + 45 + noise(x / 85, z / 85, 14.6) * 50) / 50)) * em((d - 4) / 26) local g = 1 - abs(noise(x / 105, z / 105, 19.4)) * 2 y += m * max(45, 60 + 60 * g * g + 20 * noise(x / 31, z / 31, 3.3)) end
		local tot, yy = 3, nil for _, s in c.r do local q, t = doan(s, x, z) q -= s[6] if q < tot then tot, yy = q, s.y1 + (s.y2 - s.y1) * t end end
		if yy then local k = em(tot / 3) y = yy * (1 - k) + y * k end
		return y
	end
end
