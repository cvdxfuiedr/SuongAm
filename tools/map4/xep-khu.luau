-- Xếp đồ cho một cặp khu, dùng chung cho mọi khu. Không chạy một mình: các phần ve-<khu>.luau nạp vào
-- KU.mo(tên khu bờ Thật, tên thư mục) rồi nhà, đồ thợ, đèn, rìa quảng trường, vành ngoài, cuối cùng KU.xong(). Đặt một chỗ thì bờ kia có chỗ soi
--@nap kho.luau
local HOP_ = HO -- đoạn chép dưới có hàm khác cùng tên HO
--@chep khoi.luau | local rnd, boqua | -- rải n cặp
local HODAT = HO -- hàm dò chỗ hở của khối thô
local HO = HOP_
local khu, pk, A, B, a, b
local KU, so = {}, {}
function KU.mo(ten, thu, giu) for _, k in BC.khu do if k.ten == ten then khu = k end end for _, k in BC.pho.khu do if k.khu == ten then pk = k end end A, B = KHO.Khu[thu .. "_that"], KHO.Khu[thu .. "_guong"]
	for _, m in {A, B} do for _, e in m:GetChildren() do if not (giu and giu[e.Name]) then e:Destroy() end end end a, b = Instance.new("Model"), Instance.new("Model") a.Name, b.Name = "Ve", "Ve" end
function KU.doi(ten, x, z, g, tl, dy) local s, t = LAT(x, z) DAT(a, ten .. "_t", QUAY(x, H(x, z) + (dy or 0), z, g), tl) DAT(b, ten .. "_g", QUAY(s, H(s, t) + (dy or 0), t, SOI(g)), tl) return V(s, H(s, t), t) end
function KU.den(p, tam, sang, mau, cha) local d = P(cha or b, V(0.4, 0.4, 0.4), CF(p), DEN, SL, true) d.Transparency, d.CastShadow, d.Name = 1, false, "Den" local l = Instance.new("PointLight") l.Color, l.Brightness, l.Range, l.Shadows, l.Parent = mau or C3(255, 186, 104), sang or 1.15, tam or 30, false, d end
-- khung của khu: u dọc hồ, v ra xa hồ
function KU.uv(u, v) return khu.x + nz * u + nx * v, khu.z - nx * u + nz * v end
function KU.xa(x, z, r, quang) local s, t = LAT(x, z) for _, q in {{x, z}, {s, t}} do if CACH(q[1], q[2]) < r or not quang and select(2, PHOX(q[1], q[2])) then return false end for _, d in TRONG do if (q[1] - d[1]) ^ 2 + (q[2] - d[2]) ^ 2 < (d[3] + r) ^ 2 then return false end end end return true end
-- nhà theo pho.json; ds: tên khuôn. rieng[loai](e): công trình không phải nhà
function KU.nha(ds, rieng) local N, i = {}, 0 for _, e in BC.pho.nha do if e.khu ~= khu.ten then continue end if e.loai ~= "nha" then rieng[e.loai](e) continue end i += 1 N[i] = e KU.doi(ds[(i * 3 + i // 4) % #ds + 1], e.x, e.z, e.g, V(e.r / 18, 0.94 + (i * 7) % 5 * 0.035, e.d / 20)) end so.nha = i KU.N = N end
-- đồ tựa tường hông, tường sau; chỉ đặt khi trước mặt còn đủ ngõ
function KU.tuong(ds, bo) local n0 = 0 for j, e in KU.N do for _, f in {1, 3, 2} do if (j * 5 + f) % (bo or 3) == 0 then continue end local c = QUAY(e.x, 0, e.z, e.g) * CFrame.Angles(0, (f + 2) * pi / 2, 0) local n = c.ZVector local p = c.Position + n * (if f % 2 == 0 then e.d else e.r) / 2 + c.XVector * (if f == 2 then -2.6 else 1.5) local ok = true for k = 1, 13 do if PHOX(p.X + n.X * k, p.Z + n.Z * k) < k - 0.3 then ok = false break end end
	local q = p + n * 2.5 if not ok or not KU.xa(q.X, q.Z, 5) then continue end n0 += 1 KU.doi(ds[n0 % #ds + 1], q.X, q.Z, math.atan2(-n.X, -n.Z)) TRONG[#TRONG + 1] = {q.X, q.Z, 5} end end so.tuong = n0 end
-- cột đèn dọc hai bên đường trong khu, so le
function KU.cotden(ten, cach, bk) local n, g0 = 0, math.atan2(-nx, -nz) for _, d in BC.duong do for i = 1, #d.diem - 1 do local p, q = d.diem[i], d.diem[i + 1] local dx, dz = q[1] - p[1], q[2] - p[2] local l = math.sqrt(dx * dx + dz * dz) if l < 1 then continue end for s = -1, 1, 2 do local w = d.rong / 2 + 3 local x, z = (p[1] + q[1]) / 2 - dz / l * w * s, (p[2] + q[2]) / 2 + dx / l * w * s
	if (x - khu.x) ^ 2 + (z - khu.z) ^ 2 > bk * bk or BEN(x, z) < 0 or PHOX(x, z) < 2.4 or not KU.xa(x, z, 1.8, true) then continue end local ok = true for _, o in KU.D or {} do if (x - o[1]) ^ 2 + (z - o[2]) ^ 2 < cach * cach then ok = false break end end if not ok then continue end KU.D = KU.D or {} table.insert(KU.D, {x, z}) n += 1 local v = KU.doi(ten, x, z, g0) KU.den(v + V(0, 14, 0), 34) end end end for _, o in KU.D or {} do TRONG[#TRONG + 1] = {o[1], o[2], 3} end so.den = n end
-- rìa quảng trường: đồ quay mặt vào sân, giữa sân để trống. n: số món; quầng sáng giữa sân Bờ Gương để thấy rõ quái và vòng báo đòn
function KU.ria(ds, n, sau) local n0 = 0 if pk.qt then local X, Z = pk.qt[1], pk.qt[2] local ung = {} for _, lui in {5, 8, 3} do for _, q in {{1, 0}, {-1, 0}, {0, 1}, {0, -1}} do local dai = if q[1] ~= 0 then Z else X for t = -dai + 6, dai - 6, 4 do ung[#ung + 1] = {q[1] * (X - lui) + q[2] * t, q[2] * (Z - lui) + q[1] * t, q[1], q[2]} end end end
		table.sort(ung, function(p, q) return math.abs(p[1] * p[2]) > math.abs(q[1] * q[2]) end) -- góc trước, giữa cạnh sau
		for _, q in ung do if n0 >= n then break end local x, z = KU.uv(q[1], q[2]) if PHOX(x, z) < 6.4 or not KU.xa(x, z, 4.6, true) then continue end n0 += 1 local ox, oz = nz * q[3] + nx * q[4], -nx * q[3] + nz * q[4] KU.doi(ds[n0 % #ds + 1], x, z, math.atan2(ox, oz)) TRONG[#TRONG + 1] = {x, z, 8} end
	else local R_ = pk.tron - (sau or 6) for i = 0, 47 do if n0 >= n then break end local g = i * 5 * 2 * pi / 48 + (i // 48) * 0.1 local x, z = pk.tx + cos(g) * R_, pk.tz + sin(g) * R_ if PHOX(x, z) < 6.4 or not KU.xa(x, z, 4.6, true) then continue end n0 += 1 KU.doi(ds[n0 % #ds + 1], x, z, math.atan2(cos(g), sin(g))) TRONG[#TRONG + 1] = {x, z, 13} end end so.ria = n0 end
function KU.sangsan(ds) for _, q in ds do local x, z = LAT(KU.uv(q[1], q[2])) KU.den(V(x, H(x, z) + (q[3] or 22), z), 60, q[4] or 1.1, C3(190, 206, 240)) end end
-- rải đồ quanh khu (vành từ r0 tới r1), thưa để còn chỗ chạy. loai: bậc đất
local op = OverlapParams.new() op.FilterType = Enum.RaycastFilterType.Include op.FilterDescendantsInstances = {KHO} op.RespectCanCollide = true
function KU.phang(x, z, r) local lo, hi = 1e9, -1e9 for i = 0, 8 do local g, q = i * pi / 4, if i == 8 then 0 else r local y = H(x + cos(g) * q, z + sin(g) * q) lo, hi = math.min(lo, y), math.max(hi, y) end return hi - lo end
function KU.rai(ten, n, r, doc, loai, r0, r1, thua, sang, ham) local ok = 0 for _ = 1, n * 70 do if ok >= n then break end local g, q = R(0, 2 * pi), R(r0 or 178, r1 or 380) local x, z = khu.x + cos(g) * q, khu.z + sin(g) * q if BEN(x, z) < 50 then continue end local s, t = LAT(x, z) if not DUOC(x, z, r, loai) or not DUOC(s, t, r, loai) or KU.phang(x, z, r * 0.8) > doc or KU.phang(s, t, r * 0.8) > doc then continue end local th = thua or 13
		if #W:GetPartBoundsInRadius(V(x, H(x, z) + 3, z), r + th, op) > 0 or #W:GetPartBoundsInRadius(V(s, H(s, t) + 3, t), r + th, op) > 0 then continue end
		local y0 = KU.phang(x, z, r * 0.8) TRONG[#TRONG + 1] = {x, z, r + th} TRONG[#TRONG + 1] = {s, t, r + th} local p = (ham or KU.doi)(ten, x, z, R(0, 2 * pi), 1, -y0 * 0.3) if sang then KU.den(p + V(0, sang, 0), 34) end ok += 1 end so[ten] = ok .. "/" .. n end
function KU.xong() a.Parent, b.Parent = A, B end -- gọi trước khi rải vành ngoài để bài dò va chạm thấy nhà
function KU.bao() local s = "" for k, v in so do s ..= k .. " " .. v .. ", " end print(khu.ten, s) BAOKHUON() BAOSOI() DEM(A) DEM(B) end

---- bảng màu nhà theo khu: vữa, gỗ, hai màu ngói, chất vách; và màu đá bờ Thật
local GOCMAU = {GT, GO_, MI1, MI2, PL, T1, T2, T3}
local function MAUNHA(t) GT, GO_, MI1, MI2, PL, T1, T2, T3 = table.unpack(t or GOCMAU) end
-- khối mồi: khối đầu của mỗi chất phải để thẳng
local function MOI_(m, x, y, z, ds) for _, v in ds do HO(m, 0.01, 0.01, 0.01, x, y, z, G1, v) end end
-- vòng tròn n đoạn trong mặt phẳng XY của khung X
local function VONG_(m, X, r, n, d, day, mau, vl) for i = 0, n - 1 do local g = i * 2 * pi / n P(m, V(d, 2 * r * math.tan(pi / n) + d * 0.5, day or d), X * CFrame.Angles(0, 0, g) * CF(r, 0, 0), mau, vl or SL) end end
-- hai mái dốc 5 lớp ngói, tuyết đọng mép; nửa rộng bw, cao h, dài d, chân mái ở c
local function MAI_(m, bw, h, d, c, n) local L, g = math.sqrt(bw * bw + h * h), math.deg(math.atan2(h, bw)) for q = -1, 1, 2 do for i = 0, n - 1 do local t = (i + 0.5) / n HO(m, L / n + 1, 0.7, d - i % 2 * 0.3, q * bw * (1 - t), c + h * t + 0.1, 0, if i % 2 == 0 then MI1 else MI2, SL, 0, 0, -q * (g - 4)) end for i = 0, 3 do local t = 0.12 + (i * 7) % 5 * 0.03 HO(m, L * (0.18 + t), 0.5, d / 4 + 0.1, q * bw * (0.9 - t / 2), c + h * (0.1 + t / 2) + 0.8, -d * 0.375 + i * d / 4, TUY, TU, 0, 0, -q * (g - 4)) end end HO(m, 1.4, 1, d + 1.4, 0, c + h + 0.5, 0, G3) HO(m, 1.6, 0.4, d + 0.6, 0, c + h + 1.1, 0, TUY, TU) end

-- một hình vẽ ra hai bản: _g nguyên, _t là chính nó xỉn màu, tắt đèn, nghiêng, lún, có tuyết và đá vụn dưới chân
local function NAP_(m, f, song) local t = Instance.new("Model") f(t, song) local co, ds = {}, t:GetChildren() for _, p in ds do if not co[p.Material] then co[p.Material] = true HO(m, 0.01, 0.01, 0.01, 0, 1, 0, G1, p.Material) end end return ds end
local function HAIBAN(ten, chan, f, rx, rz, lun, mau) KHUON(ten .. "_g", function(m) for _, p in NAP_(m, f, true) do p.Parent = m end end, chan) local T_, ch = CF(0, -(lun or 0.3), 0) * CFrame.Angles(rx or 0, 0, rz or 0), {} for i, c in chan do ch[i] = {c[1], T_ * c[2]} end
	KHUON(ten .. "_t", function(m) for _, p in NAP_(m, f, false) do p.CFrame = T_ * p.CFrame if p.Material == NE then p.Material, p.Color = SL, C3(60, 62, 70) elseif p.Material ~= TU then p.Color = p.Color:Lerp(mau or C3(98, 92, 86), 0.6) end p.Parent = m end for i = 0, 2 do HO(m, 1.1, 0.7, 0.9, cos(i * 2.2) * 3, 0.2, sin(i * 2.2) * 3, if i == 1 then T3 else T1, SL, 0, i * 50) end HO(m, 3.4, 0.4, 2.6, -1, 0.1, -2.4, TUT, TU, 0, 25) end, ch) end
-- cột đá gãy cao h, rộng w: đế, thân, đỉnh răng cưa
local function GAY(m, w, h, a_, b_, c_) local LM = M.Limestone HO(m, w + 1.4, 2.6, w + 1.4, 0, 0, 0, c_, LM) HO(m, w + 0.7, 0.7, w + 0.7, 0, 1.6, 0, b_, LM) HO(m, w, h - 1, w, 0, (h - 1) / 2, 0, a_, LM)
	for i = 0, 2 do local l = w / 3 local cao = ({2.6, 1.7, 0.9})[i + 1] * math.min(1.4, w / 5) NEM(m, CF((i - 1) * l, 0, 0), -l / 2, l / 2, h - 1, cao, w * (1 - i * 0.04), 0, DO(a_, 0.94 + i * 0.05), LM) end NEM(m, CF(0, 0, w * 0.24) * CFrame.Angles(0, pi / 2, 0), -w * 0.24, w * 0.24, h - 1, 2.2, w * 0.7, -w * 0.1, b_, LM)
	for f = 0, 3 do local X = MAT(f, w, w) for i = 0, math.max(1, h // 3) - 1 do local s = i % 2 * 2 - 1 local r_ = if (i + f) % 3 == 0 then w * 0.34 else w * 0.24 if (i * 3 + f) % 5 ~= 4 and 3 + i * 3 < h - 1.6 then HX(m, X, r_, 1.7, 0.4, s * (w / 2 - r_ / 2), 3 + i * 3, 0.06, if i % 2 == 0 then b_ else c_, LM) end if 4.4 + i * 3 < h - 1 then HX(m, X, w * 0.9, 0.12, 0.1, 0, 4.4 + i * 3, 0.03, c_, LM) end end end HO(m, w * 0.62, 0.5, w * 0.5, w * 0.12, h + 0.2, -w * 0.16, TUT, TU, 0, 0, -12) end
-- khung đứng ở chỗ lệch (u, v) của một điểm; hai bờ cùng u, v thì soi nhau
local function KDIEM(d, u, v) local s = if d.ben == "guong" then -1 else 1 local x, z = d.x + nz * u + nx * v * s, d.z - nx * u + nz * v * s return CFrame.fromMatrix(V(x, H(x, z), z), V(nz * s, 0, -nx * s), V(0, 1, 0), V(nx * s, 0, nz * s)) end
local function VONGD(d, n, r, w, lam) local y = H(d.x, d.z) for i = 0, n - 1 do local g = (i + 0.5) * 2 * pi / n local c = KDIEM(d, cos(g) * r, sin(g) * r) if HODAT(c.X, c.Z, w) and math.abs(c.Y - y) < 5 then lam(c * CFrame.Angles(0, -g + pi / 2, 0), i) end end end
