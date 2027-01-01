-- độ cao mặt đất Map 3: đất khô 8, đê 26, hồ sâu -30 (chỉ một hồ), nước nông 2, bãi đất ẩm 5, hai cồn cao 23, viền là núi.
-- CACH(x, z): tới mép đường, tới mép bãi trống, tới viền (dương = ngoài), loại mặt ở đó, tới mép tang gần nhất, tới dốc
local CAO, NUOC, H, CACH = BC.cao, BC.nuoc, nil, nil
do
	local noise, abs, sqrt, min, max, floor = math.noise, math.abs, math.sqrt, math.min, math.max, math.floor
	local XA = 1e4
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
	for _, d in BC.noi do BAI[#BAI + 1] = {d.x, d.z, d.r} end
	for _, k in BC.khu do BAI[#BAI + 1] = {k.x, k.z, k.r * 0.62} end
	local O, TAM, LUOI = 80, 130, {}
	local function o(x, z)
		local i, k = floor(x / O), floor(z / O) local ma = i * 4096 + k local c = LUOI[ma]
		if not c then local cx, cz = (i + 0.5) * O, (k + 0.5) * O c = {d = {}, b = {}, g = {}, r = {}}
			for _, s in DUONG do if doan(s, cx, cz) - s[6] < TAM then table.insert(c.d, s) end end
			for _, s in DOC do if doan(s, cx, cz) - s[6] < 80 then table.insert(c.r, s) end end
			for _, b in BAI do if sqrt((cx - b[1]) ^ 2 + (cz - b[2]) ^ 2) - b[3] < TAM then table.insert(c.b, b) end end
			for _, e in TANG do if dau(e[1], cx, cz) < TAM then table.insert(c.g, e) end end
			c.v = if dau(VIEN, cx, cz) < -330 then -XA else nil LUOI[ma] = c end
		return c
	end
	function CACH(x, z)
		local c = o(x, z) local dd, db, dt, loai, dr, ten = XA, XA, XA, "dat", XA, nil
		for _, s in c.d do dd = min(dd, doan(s, x, z) - s[6]) end
		for _, b in c.b do local px, pz = x - b[1], z - b[2] db = min(db, sqrt(px * px + pz * pz) - b[3]) end
		for _, e in c.g do local q = dau(e[1], x, z) dt = min(dt, abs(q)) if q <= 0 then loai, ten = e[3], e[4] end end
		for _, s in c.r do dr = min(dr, doan(s, x, z) - s[6]) end
		return dd, db, c.v or dau(VIEN, x, z), loai, dt, dr, ten
	end
	function H(x, z)
		local c = o(x, z) local dd, db = XA, XA
		for _, s in c.d do dd = min(dd, doan(s, x, z) - s[6]) end
		for _, b in c.b do local px, pz = x - b[1], z - b[2] db = min(db, sqrt(px * px + pz * pz) - b[3]) end
		local v = c.v or dau(VIEN, x, z) local d = min(dd - 3, db) local y = CAO.dat
		if d > 0 then
			y += em(d / 50) * max(0, noise(x / 95, z / 95, 7.7) * 14 + 4 + noise(x / 24, z / 24, 9.4) * 2)
			if v > -90 then local m = min(1, max(0, (v + 45 + noise(x / 85, z / 85, 14.6) * 50) / 50)) * em((d - 4) / 26) local g = 1 - abs(noise(x / 105, z / 105, 19.4)) * 2 y += m * max(45, 60 + 60 * g * g + 20 * noise(x / 31, z / 31, 3.3)) end
		end
		-- lớp sau đè lớp trước, mép dốc đứng rộng 12 stud nằm giữa đường biên
		for _, e in c.g do local q = dau(e[1], x, z) if v > -10 then q += (v + 10) * 3 end
			if q < 6 then local cao = e[2] if e[3] == "long" then cao += em((d - 2) / 40) * max(0, noise(x / 60, z / 60, 5.5) * 7) elseif e[3] == "nong" then cao += em((d - 2) / 30) * max(0, noise(x / 34, z / 34, 3.1) * 8 - 1.4) end local k = max(0, (q + 6) / 12) y = cao * (1 - k) + y * k end end
		local tot, yy = 3, nil for _, s in c.r do local q, t = doan(s, x, z) q -= s[6] if q < tot then tot, yy = q, s.y1 + (s.y2 - s.y1) * t end end
		if yy then local k = em(tot / 3) y = yy * (1 - k) + y * k end
		return y
	end
end
