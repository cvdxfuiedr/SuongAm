-- độ cao mặt đất tại (x, z), đơn vị stud. Bằng đúng 0 trong thành (và 40 stud ngoài tường), đúng số "cao" trong mọi bãi của BC.bang; nền tháp 39, mỏ đá -14/-28, gò 24; gò tro 0-45 giữa các lối; núi đá sát viền.
-- Dưới sông, hào thì H là ĐÁY; mặt nước ở y = MATNUOC. Cầu ("cau") không nâng đất. Dốc ("doc") ngoài thành là đất thật; bậc thang lên nền tháp là khối, H không tính.
-- CACH(x, z) trả về: tới mép đường gần nhất, tới chỗ phẳng gần nhất, tới viền map (dương = ra ngoài), tới tường thành (âm = trong), tới mép "tang" gần nhất, tang đó, kiểu đường gần nhất, tới mép nước
local MATNUOC = -1.2
local H, CACH do
	local noise, abs, sqrt, min, max, floor = math.noise, math.abs, math.sqrt, math.min, math.max, math.floor
	local XA = 1e4
	-- chỗ núi viền từng lấn sâu vào trong map: {x, z, bán kính} trong đó chân núi lùi ra tận viền rồi dựng đứng thành vách, cao ít nhất chừng 100
	local LUI = {{1560, 1489, 190}, {-10, -1686, 190}}
	-- bãi nới thêm quanh sân boss 6: phẳng tới bán kính thứ ba, rồi vuốt lên gò cũ trong đoạn thứ tư. Không đẩy gò phía ngoài đi chỗ khác
	local NOI = {{637, 867, 178, 28}}
	local function em(t) if t <= 0 then return 0 elseif t >= 1 then return 1 end return t * t * (3 - 2 * t) end
	local function doan(s, x, z) -- khoảng cách tới đoạn thẳng {ax, az, dx, dz, 1/dài², nửa rộng}
		local px, pz = x - s[1], z - s[2]
		local t = (px * s[3] + pz * s[4]) * s[5]
		t = if t < 0 then 0 elseif t > 1 then 1 else t
		px -= s[3] * t pz -= s[4] * t
		return sqrt(px * px + pz * pz)
	end
	local function taodoan(a, b, r) local dx, dz = b[1] - a[1], b[2] - a[2] return {a[1], a[2], dx, dz, 1 / max(dx * dx + dz * dz, 1e-6), r or 0} end
	local function vong(ds) local r = {} for i, a in ds do r[i] = taodoan(a, ds[i % #ds + 1]) end return r end
	local function dau(ds, x, z) -- khoảng cách có dấu tới đa giác: âm = bên trong
		local d, trong = XA, false
		for _, s in ds do
			d = min(d, doan(s, x, z))
			local z1, z2 = s[2], s[2] + s[4]
			if (z1 > z) ~= (z2 > z) and x < s[1] + (z - z1) / s[4] * s[3] then trong = not trong end
		end
		return if trong then -d else d
	end
	-- viền, thành, tang (nền tháp, mỏ đá, gò)
	local t0 = {} for _, t in BC.tuong do if string.find(t.ten, "Tường thành", 1, true) then for _, p in t.diem do t0[#t0 + 1] = p end end end
	local THANHVONG, VIEN, TANG = vong(t0), vong(BC.vien), {}
	for i, t in BC.tang do TANG[i] = {vong(t.vung), t.cao, t.suon or 0, t} end
	-- đường, dốc, nước
	local DUONG, DOC, NUOC = {}, {}, {}
	for _, d in BC.duong do for i = 1, #d.diem - 1 do
		local a, b = d.diem[i], d.diem[i + 1]
		local s = taodoan(a, b, d.rong / 2) s.kieu = d.kieu
		if not d.cau then DUONG[#DUONG + 1] = s end
		if d.doc and max(abs(a[1]), abs(a[2])) > 620 then DOC[#DOC + 1] = s end
	end end
	for _, n in BC.nuoc do for i = 1, #n.diem - 1 do local s = taodoan(n.diem[i], n.diem[i + 1], n.rong / 2) s.bo, s.day = n.bo or 12, MATNUOC - (n.sau or 2.5) NUOC[#NUOC + 1] = s end end
	-- bãi phẳng {x, z, bán kính, cao, phụ}: phụ = chỗ nhỏ, chịu thua mặt nước. Bãi nằm trong tang thì để tang lo độ cao
	local BAI = {}
	local function trongtang(x, z) for _, t in TANG do if dau(t[1], x, z) < t[3] + 4 then return true end end return false end
	local function them(x, z, r, cao, phu) if not trongtang(x, z) then BAI[#BAI + 1] = {x, z, r, cao, phu} end end
	for _, b in BC.bang or {} do if b.loai == "thanh" then BAI[#BAI + 1] = {b.x, b.z, b.r, b.cao or 0} else them(b.x, b.z, if b.loai == "SanBoss" then max(b.r, 152) else b.r, b.cao or 0) end end
	local CO = {TruChuong = 20, LaiBuon = 20, Ruong = 13} if not BC.bang then CO.SanBoss, CO.BossNho, CO.Trai, CO.XuatPhat, CO.NhaNguyen = 152, 50, 40, 40, 38 end
	for _, d in BC.diem do if CO[d.loai] and d.x * d.x + d.z * d.z > 640 ^ 2 then them(d.x, d.z, CO[d.loai], 0, CO[d.loai] < 25) end end
	-- sống gò chủ ý, nằm phía trong các đường vòng ngoài: đi qua thì tháp chuông khuất, hết sống gò tháp hiện lại
	local SONG = {} for _, q in {{640, 1222, 770, 1190}, {-630, 1098, -960, 1048}, {1335, 760, 1165, 1110}, {985, -165, 1270, -425}, {1335, -560, 1200, -930}, {-1300, -375, -1090, -510}, {1090, -1015, 850, -1115}, {430, -1268, 200, -1282}, {-500, -1285, -1010, -1150}, {-1385, 250, -1392, 420}} do SONG[#SONG + 1] = taodoan({q[1], q[2]}, {q[3], q[4]}) end
	-- lưới ô 80 stud: mỗi ô chỉ nhớ những thứ ở gần, tính khi cần
	local O, TAM, LUOI = 80, 170 + 57, {}
	local function o(x, z)
		local i, k = floor(x / O), floor(z / O)
		local ma = i * 4096 + k
		local c = LUOI[ma]
		if not c then
			local cx, cz = (i + 0.5) * O, (k + 0.5) * O
			c = {d = {}, b = {}, s = {}, n = {}, g = {}, r = {}}
			for _, s in DUONG do if doan(s, cx, cz) - s[6] < TAM then table.insert(c.d, s) end end
			for _, s in NUOC do if doan(s, cx, cz) - s[6] < TAM then table.insert(c.n, s) end end
			for _, s in DOC do if doan(s, cx, cz) - s[6] < 70 then table.insert(c.r, s) end end
			for _, s in SONG do if doan(s, cx, cz) < 165 then table.insert(c.s, s) end end
			for _, b in BAI do if sqrt((cx - b[1]) ^ 2 + (cz - b[2]) ^ 2) - b[3] < TAM then table.insert(c.b, b) end end
			for _, e in TANG do if dau(e[1], cx, cz) < TAM then table.insert(c.g, e) end end
			local t = dau(THANHVONG, cx, cz) c.t = if t < 300 then (if t < -60 then -XA else nil) else XA
			local v = dau(VIEN, cx, cz) c.v = if v < -330 then -XA else nil
			LUOI[ma] = c
		end
		return c
	end
	-- khoảng cách tới chỗ phẳng gần nhất, tới bãi gần nhất (bỏ và kể cả bãi phụ), tới mép nước
	local function gan(c, x, z, t)
		local dd, db, dp, cao, kieu = XA, t - 40, XA, 0, nil
		for _, s in c.d do local d = doan(s, x, z) - s[6] if d < dd then dd, kieu = d, s.kieu end end
		for _, b in c.b do local px, pz = x - b[1], z - b[2] local d = sqrt(px * px + pz * pz) - b[3] if b[5] then dp = min(dp, d) elseif d < db then db, cao = d, b[4] end end
		return dd, db, dp, cao, kieu
	end
	function CACH(x, z)
		local c = o(x, z)
		local t = c.t or dau(THANHVONG, x, z)
		local dd, db, dp, _, kieu = gan(c, x, z, t)
		local dt, tg, dn = XA, nil, XA
		for _, e in c.g do local q = dau(e[1], x, z) if q < dt or q <= 0 then dt, tg = q, e[4] end end
		for _, s in c.n do dn = min(dn, doan(s, x, z) - s[6]) end
		return dd, min(dd - 4, db, dp), c.v or dau(VIEN, x, z), t, dt, tg, kieu, dn
	end
	local function nen(c, x, z) -- chưa tính tang và dốc
		local t = c.t or dau(THANHVONG, x, z)
		if t <= 40 then return 0 end
		local dd, db, dp, cao = gan(c, x, z, t)
		if db <= 0 then return cao end
		for _, e in c.g do db = min(db, dau(e[1], x, z) - e[3] - 10) end
		local dn, sn = XA, nil
		for _, s in c.n do local d = doan(s, x, z) - s[6] if d < dn then dn, sn = d, s end end
		local v = c.v or dau(VIEN, x, z)
		if sn and v > -10 then dn += (v + 10) * 3 end -- ra tới viền thì sông chui vào chân núi, không để hở khe
		local d = min(db, dd - 4, dp, dn - (if sn then sn.bo else 0))
		-- mặt đường lượn nhẹ, ra tới bãi thì phẳng hẳn
		local y = cao * (1 - em(db / 60)) + (noise(x / 240, z / 240, 8.3) + 0.5) * 4 * em(min(db, dp + 40) / 100) * em((dn - 6) / 60)
		if d > 0 then
			-- gò tro: sống gò dài, khe trũng cắt ngang, gợn nhỏ
			local bx, bz = noise(x / 190, z / 190, 11.5) * 90, noise(x / 190, z / 190, 27.1) * 90
			local song = 1 - abs(noise((x + bx) / 330, (z + bz) / 330, 2.7)) * 2.2
			local khe = em(abs(noise((x - bz) / 230, (z + bx) / 230, 40.2)) / 0.34)
			local go = (13 + 34 * max(0, song) ^ 1.2) * (0.5 + 0.5 * khe)
			go += noise(x / 54, z / 54, 5.9) * 5 + noise(x / 17, z / 17, 9.1) * 1.4
			go = max(0, go) * em(d / 125)
			for _, s in c.s do local k = em(1 - doan(s, x, z) / 104) if k > 0 then local c2 = (40 + noise(x / 60, z / 60, 61) * 10) * k * em((d + 4) / 88) go = max(go, c2) + min(go, c2) * 0.12 end end
			y += if go > 34 then 34 + (go - 34) * 0.6 else go
			-- núi đá sát viền: vách dựng, đỉnh lởm chởm, chừa bãi và đường
			if v > -120 then
				local m = (v + 62 + noise(x / 85, z / 85, 14.6) * 62 + noise(x / 27, z / 27, 6.2) * 16) / 52
				local kl = 0 for _, q in LUI do kl = max(kl, em((q[3] - sqrt((x - q[1]) ^ 2 + (z - q[2]) ^ 2)) / 80)) end
				if kl > 0 then m = min(m, 1) * (1 - kl) + (v + 1 + noise(x / 22, z / 22, 6.2) * 9 + noise(x / 9, z / 9, 12.8) * 4) / 13 * kl end
				if m > 0 then
					m = min(m, 1) * em((d - 4) / 26)
					local dinh = 1 - abs(noise(x / 105, z / 105, 19.4)) * 2
					local cn = 74 + 92 * dinh * dinh + 60 * noise(x / 250, z / 250, 33) + 22 * noise(x / 31, z / 31, 3.3) + 10 * noise(x / 12, z / 12, 7.7)
					if kl > 0 then cn += max(0, 104 + 46 * noise(x / 38, z / 38, 3.3) + 24 * noise(x / 14, z / 14, 7.7) - cn) * kl end
					local n = m * max(40, cn) * (1 - 0.6 * em((v - 60) / 120)) * (0.5 + 0.5 * max(kl, em(d / 170)))
					-- bậc đá nằm ngang: vách dựng xen gờ hẹp
					local q = n / 19 + noise(x / 60, z / 60, 24.2) * 1.2
					local f = q - floor(q)
					y += max(0, n + (em((f - 0.28) / 0.44) - f) * 19 * 0.75 * min(1, n / 30))
				end
			end
		end
		for _, q in NOI do local r = sqrt((x - q[1]) ^ 2 + (z - q[2]) ^ 2) if r < q[3] + q[4] then y *= em((r - q[3]) / q[4]) end end
		-- lòng sông, hào: đáy phẳng, bờ thoải
		if sn and dn < sn.bo then local k = em((dn + 2) / (sn.bo + 2)) y = sn.day * (1 - k) + y * k end
		return y
	end
	local function coTang(c, x, z)
		local y = nen(c, x, z)
		for _, e in c.g do
			local d = dau(e[1], x, z)
			if d <= 0 then y = e[2]
			elseif e[3] > 0 then if d < e[3] then local k = d / e[3] k = k * 0.8 + em(k) * 0.2 y = e[2] * (1 - k) + y * k end
			else local w = (if e[2] > 0 then 8.5 else 5) + floor(noise(x / 15, z / 15, 4.4) * 5) * (if e[2] > 0 then 0.9 else 0.6) -- vách đá: chân lấn ra ngoài mép
				if d < w then local k = d / w k = if k < 0.45 then k * 0.55 else 0.2475 + (k - 0.45) * 1.368 y = e[2] * (1 - k) + y * k end end
		end
		return y
	end
	function H(x, z)
		local c = o(x, z)
		local y = coTang(c, x, z)
		for _, s in c.r do -- dốc đất: thẳng đều từ đầu này sang đầu kia, hai bên sạt trong 5 stud
			if not s.y1 then local x2, z2 = s[1] + s[3], s[2] + s[4] s.y1, s.y2 = coTang(o(s[1], s[2]), s[1], s[2]), coTang(o(x2, z2), x2, z2) end
			local px, pz = x - s[1], z - s[2]
			local t = (px * s[3] + pz * s[4]) * s[5]
			if t > 0 and t < 1 then
				local k = (abs(px * s[4] - pz * s[3]) * sqrt(s[5]) - s[6]) / 5
				if k < 1 then local q = s.y1 + (s.y2 - s.y1) * t y = if k <= 0 then q else q + (y - q) * k end
			end
		end
		return y
	end
end
