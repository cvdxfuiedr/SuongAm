-- độ cao mặt đất Map 2. Rễ cao 42 (đất thật), khe than -45, gò sọ 60, sàn rừng lượn 0-18, viền là núi.
-- CACH(x, z): tới mép đường, tới mép bãi trống, tới viền (dương = ngoài), tới mép tang gần nhất, tang đó, tới mép nước, tới dốc
local MATNUOC, H, CACH, MIEN, RANH = -1.2, nil, nil, nil, nil
do
	local noise, abs, sqrt, min, max, floor = math.noise, math.abs, math.sqrt, math.min, math.max, math.floor
	local XA = 1e4
	local function em(t) if t <= 0 then return 0 elseif t >= 1 then return 1 end return t * t * (3 - 2 * t) end
	local function doan(s, x, z) local px, pz = x - s[1], z - s[2] local t = (px * s[3] + pz * s[4]) * s[5] t = if t < 0 then 0 elseif t > 1 then 1 else t px -= s[3] * t pz -= s[4] * t return sqrt(px * px + pz * pz), t end
	local function td(a, b, r) local dx, dz = b[1] - a[1], b[2] - a[2] return {a[1], a[2], dx, dz, 1 / max(dx * dx + dz * dz, 1e-6), r or 0} end
	local function vong(ds) local r = {} for i, a in ds do r[i] = td(a, ds[i % #ds + 1]) end return r end
	local function dau(ds, x, z) local d, trong = XA, false for _, s in ds do d = min(d, (doan(s, x, z))) local z1, z2 = s[2], s[2] + s[4] if (z1 > z) ~= (z2 > z) and x < s[1] + (z - z1) / s[4] * s[3] then trong = not trong end end return if trong then -d else d end
	local VIEN, TANG, DUONG, DOC, NUOC, HO, BAI = vong(BC.vien), {}, {}, {}, {}, {}, {}
	for i, t in BC.tang do TANG[i] = {vong(t.vung), t.cao, t} end
	for _, d in BC.duong do if d.cau or d.tren then continue end for i = 1, #d.diem - 1 do local s = td(d.diem[i], d.diem[i + 1], d.rong / 2) if d.doc then s.y1, s.y2 = d.caoDau, d.caoCuoi DOC[#DOC + 1] = s end DUONG[#DUONG + 1] = s end end
	for _, n in BC.nuoc do if n.loai == "ho" then HO[1] = vong(n.diem) else for i = 1, #n.diem - 1 do local s = td(n.diem[i], n.diem[i + 1], n.rong / 2) s.vuc = n.loai == "vuc" NUOC[#NUOC + 1] = s end end end
	local R = {SanBoss = 152, BossNho = 50, Trai = 38, XuatPhat = 42, NhaNguyen = 34, LoRen = 24}
	for _, d in BC.diem do if R[d.loai] then BAI[#BAI + 1] = {d.x, d.z, R[d.loai]} end end
	for _, d in BC.noi do BAI[#BAI + 1] = {d.x, d.z, d.r} end
	for _, k in BC.khu do BAI[#BAI + 1] = {k.x, k.z, k.r * 0.62} end
	local O, TAM, LUOI = 80, 157, {}
	local function o(x, z)
		local i, k = floor(x / O), floor(z / O) local ma = i * 4096 + k local c = LUOI[ma]
		if not c then local cx, cz = (i + 0.5) * O, (k + 0.5) * O c = {d = {}, b = {}, n = {}, g = {}, r = {}}
			for _, s in DUONG do if doan(s, cx, cz) - s[6] < TAM then table.insert(c.d, s) end end
			for _, s in NUOC do if doan(s, cx, cz) - s[6] < TAM then table.insert(c.n, s) end end
			for _, s in DOC do if doan(s, cx, cz) - s[6] < 80 then table.insert(c.r, s) end end
			for _, b in BAI do if sqrt((cx - b[1]) ^ 2 + (cz - b[2]) ^ 2) - b[3] < TAM then table.insert(c.b, b) end end
			for _, e in TANG do if dau(e[1], cx, cz) < TAM then table.insert(c.g, e) end end
			c.ho = dau(HO[1], cx, cz) < TAM c.v = if dau(VIEN, cx, cz) < -330 then -XA else nil LUOI[ma] = c end
		return c
	end
	function CACH(x, z)
		local c = o(x, z) local dd, db, dt, tg, dn, vuc, dr = XA, XA, XA, nil, XA, false, XA
		for _, s in c.d do dd = min(dd, doan(s, x, z) - s[6]) end
		for _, b in c.b do local px, pz = x - b[1], z - b[2] db = min(db, sqrt(px * px + pz * pz) - b[3]) end
		for _, e in c.g do local q = dau(e[1], x, z) if q < dt then dt, tg = q, e[3] end end
		for _, s in c.n do local d = doan(s, x, z) - s[6] if d < dn then dn, vuc = d, s.vuc end end
		if c.ho then local d = dau(HO[1], x, z) if d < dn then dn, vuc = d, false end end
		for _, s in c.r do dr = min(dr, doan(s, x, z) - s[6]) end
		return dd, db, c.v or dau(VIEN, x, z), dt, tg, dn, dr, vuc
	end
	function RANH(x, z, dt) return math.sin(dt * 0.4 + noise(x / 60, z / 60, 2.2) * 5) end -- thớ dọc trên lưng rễ
	function H(x, z)
		local dd, db, v, dt, tg, dn, dr, vuc = CACH(x, z)
		local d = min(dd - 3, db) local y = (noise(x / 210, z / 210, 3.1) + 0.5) * 2 * em(min(db, dn) / 60)
		if d > 0 then
			y += em(d / 60) * max(0, noise(x / 95, z / 95, 7.7) * 17 + 6 + noise(x / 24, z / 24, 9.4) * 3)
			if v > -90 then local m = min(1, max(0, (v + 45 + noise(x / 85, z / 85, 14.6) * 50) / 50)) * em((d - 4) / 26) local g = 1 - abs(noise(x / 105, z / 105, 19.4)) * 2 y += m * max(45, 70 + 80 * g * g + 20 * noise(x / 31, z / 31, 3.3)) end
		end
		-- lòng suối, hồ, khe nứt: ra tới viền thì chui vào chân núi
		if v > -10 then dn += (v + 10) * 3 end
		if vuc then if dn < 5 then local k = em((dn + 4) / 9) y = -42 * (1 - k) + y * k end elseif dn < 12 then local k = em((dn + 3) / 15) y = -2.7 * (1 - k) + y * k end -- đáy -2,7, mặt nước -1,2: sâu 1,5 thì lội bộ được, sâu hơn là phải bơi rồi kẹt ở bờ
		if tg then local w = if tg.loai == "go" then 26 elseif tg.loai == "re" then 13 else 9 w += noise(x / 15, z / 15, 4.4) * 4
			if dt <= 0 then y = tg.cao if tg.loai == "re" then y -= 4 * em(1 + dt / 11) - RANH(x, z, dt) * 0.55 * em((-dt - 6) / 8) end elseif dt < w then local k = dt / w if tg.loai == "re" then k = 1 - (1 - k) * em((dd - 1) / 7) end -- chân rễ không lấn ra đường chui dưới
				y = (if tg.loai == "re" then tg.cao - 4 else tg.cao) * (1 - k) + y * k end end
		if dr < 6 then local tot, yy = XA, 0 for _, s in o(x, z).r do local q, t = doan(s, x, z) q -= s[6] if q < tot then tot, yy = q, s.y1 + (s.y2 - s.y1) * t end end local k = em(tot / 6) y = yy * (1 - k) + y * k end
		return y
	end
	local MV = {} for k, p in BC.mien do MV[k] = vong(p) end
	function MIEN(x, z) for k, p in MV do if dau(p, x, z) <= 0 then return k end end return "bac" end
end
