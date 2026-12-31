-- Xếp nhà năm cặp khu thành dãy phố, ngõ, quảng trường. Chạy ngoài Studio bằng luau.exe qua xep-pho.mjs, ghi pho.json
-- Khung của khu: u dọc hồ, v ra xa hồ. Dãy nhà song song phố chính (v = 0), nhà trong dãy sát nhau, cứ 3 nhà chừa một ngõ
-- Luật: hai nhà hoặc sát nhau, hoặc cách ít nhất NGO stud; không bao giờ có khe hẹp ở giữa
local NGO, SAU = 20, 20 local abs, max, min, sqrt, floor = math.abs, math.max, math.min, math.sqrt, math.floor
local nx, nz = math.sin(math.rad(-BC.goc)), math.cos(math.rad(-BC.goc)) math.randomseed(47) local function R(a, b) return a + (b - a) * math.random() end
-- r: bán kính phố, vmax: xa phố chính nhất, qt: nửa cạnh quảng trường theo u, v (tâm du, dv), tron: vùng trống tròn quanh công trình chính
local PHO = {["Phố Thổi Kính"] = {r = 175, vmax = 125, qt = {38, 40}, lo = 4}, ["Bãi Xe Trượt Gãy"] = {r = 165, vmax = 120, qt = {40, 38}, ga = 3}, ["Nhà Hát Sập"] = {r = 170, vmax = 120, tron = 80}, ["Vườn Tượng Vỡ"] = {r = 170, vmax = 120, qt = {44, 42}}, ["Đài Sao Mù"] = {r = 155, vmax = 130, tron = 62, tam = {10, 28}}}
local TRONG = {} local BK = {SanBoss = 156, BossNho = 58, Trai = 44, XuatPhat = 40, NhaNguyen = 34, LoRen = 30, TamBanDo = 26, CongGuong = 26}
for _, d in BC.diem do TRONG[#TRONG + 1] = {d.x, d.z, BK[d.loai]} end for _, d in BC.noi do TRONG[#TRONG + 1] = {d.x, d.z, 22} end for _, d in BC.diemThem do TRONG[#TRONG + 1] = {d.x, d.z, if d.loai == "NgamCanh" then 48 else 24} end
for _, c in BC.cong do TRONG[#TRONG + 1] = {c.x + c.fx * 27, c.z + c.fz * 27, 30} TRONG[#TRONG + 1] = {c.x, c.z, 30} end
local CAU = {} for _, d in BC.duong do if d.cau then CAU[#CAU + 1] = d end end
local function xaCau(x, z) local g = 1e9 for _, d in CAU do local a, b = d.diem[1], d.diem[#d.diem] local ex, ez = b[1] - a[1], b[2] - a[2] local t = max(0, min(1, ((x - a[1]) * ex + (z - a[2]) * ez) / (ex * ex + ez * ez))) g = min(g, sqrt((x - a[1] - ex * t) ^ 2 + (z - a[2] - ez * t) ^ 2) - d.rong / 2) end return g end
local function diemDuoc(x, z, loai) local dd, _, v, l, dt, dr = CACH(x, z) if l ~= loai or dd < 3 or dr < 6 or dt < 14 or v > -14 or xaCau(x, z) < 6 then return false end for _, t in TRONG do if (x - t[1]) ^ 2 + (z - t[2]) ^ 2 < t[3] ^ 2 then return false end end return true end
local ra, bo = {}, {} local function w(k, u, v) return k.x + nz * u + nx * v, k.z - nx * u + nz * v end
-- ô chữ nhật (tâm u, v, nửa a, b) đứng được ở cả hai bờ, đất gần phẳng
local function oDuoc(k, u, v, a, b, loai) local n = {{1e9, -1e9}, {1e9, -1e9}} for i = -1, 1, 0.25 do for j = -1, 1, 0.25 do local x, z = w(k, u + a * i, v + b * j) local s, t = LAT(x, z) if not diemDuoc(x, z, loai) or not diemDuoc(s, t, loai) then return false end for q, y in {H(x, z), H(s, t)} do n[q][1], n[q][2] = min(n[q][1], y), max(n[q][2], y) end end end return n[1][2] - n[1][1] < 3.5 and n[2][2] - n[2][1] < 3.5 end
for _, k in BC.khu do local C = PHO[k.ten] if not C then continue end local _, _, _, loai = CACH(k.x, k.z) local ds = {} local tam = C.tam or {0, 0} local tu, tv = tam[1] * nz - tam[2] * nx, tam[1] * nx + tam[2] * nz
	local function trong(u, v, a, b) if C.qt and abs(u) < C.qt[1] + a and abs(v) < C.qt[2] + b then return false end if C.tron then local p, q = max(0, abs(u - tu) - a), max(0, abs(v - tv) - b) if p * p + q * q < C.tron ^ 2 then return false end end return (abs(u) + a) ^ 2 + (abs(v) + b) ^ 2 < C.r ^ 2 end
	local function xaKhac(u, v, a, b, e) return max(abs(u - e.u) - a - e.a, abs(v - e.v) - b - e.b) end
	local function them(loaiNha, u, v, a, b, mat, day, doc) for _, e in ds do if (not day or e.day ~= day) and xaKhac(u, v, a, b, e) < NGO - 0.01 then return false end end if not trong(u, v, a, b) or not oDuoc(k, u, v, a, b, loai) then return false end ds[#ds + 1] = {u = u, v = v, a = a, b = b, loai = loaiNha, mat = mat, day = day, doc = doc} return true end
	-- công trình lớn trước: nhà ga gần quảng trường
	local n = 0 if C.ga then local tot = {} for u = -150, 150, 5 do for v = -120, 120, 5 do tot[#tot + 1] = {u, v, abs(u) + abs(v)} end end table.sort(tot, function(a, b) return a[3] < b[3] end) for _, e in tot do if n < C.ga and them("ga", e[1], e[2], 21, 32, if e[2] > 0 then -1 else 1) then n += 1 end end end
	local hang = {} if C.qt then hang = {{C.qt[2] + SAU / 2, -1, C.qt[1] + 2}, {-C.qt[2] - SAU / 2, 1, C.qt[1] + 2}, {C.qt[1] + SAU / 2, -1, C.qt[2] + 2, true}, {-C.qt[1] - SAU / 2, 1, C.qt[2] + 2, true}} end -- bốn dãy nhìn vào quảng trường, hai dãy sau chạy theo v
	for i = 0, 4 do local v = 15 + SAU / 2 + i * (SAU + NGO) if v + SAU / 2 <= C.vmax then hang[#hang + 1] = {v, -1} hang[#hang + 1] = {-v, 1} end end
	local lo, day = 0, 0 for lan = 1, 4 do for _, h in hang do -- quét bốn lượt cho kín chỗ hở
		if lan % 2 == 0 and not h[4] and not h[3] then h = {h[1] + (if h[1] > 0 then 10 else -10), h[2]} end local gh = h[3] or C.r -- mỗi dãy: quét từ trái sang, đặt sát nhau, đủ 3 nhà thì chừa ngõ
		day += 1 local u, dem = -gh + (if h[3] then 0 else R(0, 12)), 0 while u < gh do local r = floor(R(16, 21)) local muonLo = C.lo and lo < C.lo and dem == 0 and #ds % 7 == 3 if muonLo then r = 20 end if h[3] and u + r > gh then break end
			local loaiNha = if muonLo then "lo" else "nha" local duoc if h[4] then duoc = them(loaiNha, h[1], u + r / 2, SAU / 2, r / 2, h[2], day, true) else duoc = them(loaiNha, u + r / 2, h[1], r / 2, SAU / 2, h[2], day) end
			if duoc and muonLo then lo += 1 u += r + NGO day += 1 elseif duoc then u += r dem += 1 if dem == 3 then u += NGO dem = 0 day += 1 end else u += if dem > 0 then NGO else 3 dem = 0 day += 1 end end end
	local so = {} for _, e in ds do if e.day then so[e.day] = (so[e.day] or 0) + 1 end end for i = #ds, 1, -1 do local e = ds[i] if e.loai == "nha" and so[e.day] < 2 then table.remove(ds, i) end end end -- bỏ nhà đứng lẻ
	for _, e in ds do local x, z = w(k, e.u, e.v) local fx, fz = nx * e.mat, nz * e.mat if e.doc then fx, fz = nz * e.mat, -nx * e.mat end ra[#ra + 1] = ('{"khu":"%s","loai":"%s","x":%.2f,"z":%.2f,"g":%.4f,"r":%.1f,"d":%.1f}'):format(k.ten, e.loai, x, z, math.atan2(-fx, -fz), (if e.doc then e.b else e.a) * 2, (if e.doc then e.a else e.b) * 2) end
	bo[#bo + 1] = ('{"khu":"%s","r":%d,"n":%d,"lo":%d,"ga":%d,"qt":%s,"tron":%s,"tx":%.1f,"tz":%.1f}'):format(k.ten, C.r, #ds, lo, n, if C.qt then ("[%d,%d]"):format(C.qt[1], C.qt[2]) else "null", if C.tron then tostring(C.tron) else "null", k.x + tam[1], k.z + tam[2]) end
print('{"khu":[' .. table.concat(bo, ",\n") .. '],\n"nha":[\n' .. table.concat(ra, ",\n") .. "\n]}")
