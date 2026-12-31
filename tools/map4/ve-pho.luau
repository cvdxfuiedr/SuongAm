-- vẽ cặp Phố Thổi Kính / Phố Không Người: thay khối thô trong Khu.Pho_that, Pho_guong. Chạy sau khoi. Vị trí nhà lấy ở pho.json nên hai bờ luôn soi nhau
--@nap kho.luau
--@chep khoi.luau | local rnd, boqua | -- rải n cặp
local RONG, SAU, CAOG, CAOT = 18, 20, {28, 34, 30, 37}, {25, 30, 24, 31}
for k = 1, 4 do KHUON("nha" .. k .. "_g", VENHAG(RONG, SAU, CAOG[k], k), CHANNHAG(RONG, SAU, CAOG[k])) local ch = {} KHUON("nha" .. k .. "_t", VENHAT(RONG, SAU, CAOT[k], k, ch), ch) end
KHUON("lo_g", LOG_, {{V(18.4, 16, 18.4), CF(0, 4.6, 0)}, {V(9.6, 58, 9.6), CF(0, 42, 0)}}) KHUON("lo_t", LOT_, {{V(18, 10, 18), CF(0, 2, 0)}, {V(10, 8, 17), CF(-3.4, 8, 0)}, {V(8.6, 34, 8.6), CF(-1, 11, 0) * CFrame.Angles(rad(7), 0, rad(6)) * CF(0, 16, 0)}})
local khu for _, k in BC.khu do if k.ten == "Phố Thổi Kính" then khu = k end end
local A, B = KHO.Khu.Pho_that, KHO.Khu.Pho_guong A:ClearAllChildren() B:ClearAllChildren()
local a, b = Instance.new("Model"), Instance.new("Model") a.Name, b.Name = "Ve", "Ve"
local function DOI(ten, x, z, g, tl, dy) local s, t = LAT(x, z) DAT(a, ten .. "_t", QUAY(x, H(x, z) + (dy or 0), z, g), tl) DAT(b, ten .. "_g", QUAY(s, H(s, t) + (dy or 0), t, SOI(g)), tl) return V(s, H(s, t), t) end
local function DEN_(p, tam) local d = P(b, V(0.4, 0.4, 0.4), CF(p), DEN, SL, true) d.Transparency, d.CastShadow, d.Name = 1, false, "Den" local l = Instance.new("PointLight") l.Color, l.Brightness, l.Range, l.Shadows, l.Parent = C3(255, 186, 104), 1.5, tam or 30, false, d end
-- nhà và lò
local NHA, i = {}, 0 for _, e in BC.pho.nha do if e.khu ~= khu.ten then continue end if e.loai == "lo" then local p = DOI("lo", e.x, e.z, e.g) DEN_(p + V(0, 5, 0) + QUAY(0, 0, 0, SOI(e.g)).LookVector * 11, 34) continue end i += 1 NHA[i] = e DOI("nha" .. i % 4 + 1, e.x, e.z, e.g, V(e.r / RONG, 0.94 + (i * 7) % 5 * 0.035, e.d / SAU)) end
-- đồ thợ tựa vào tường hông, tường sau; chỉ đặt khi phía trước vẫn còn đủ ngõ 20 stud, cách đường, cổng, sân, chỗ có việc
local function THUNGO(p, n, can) for k = 1, can / 2, 1 do if PHOX(p.X + n.X * k, p.Z + n.Z * k) < k - 0.3 then return false end end return true end
local function XA(x, z, r) local s, t = LAT(x, z) for _, q in {{x, z}, {s, t}} do if CACH(q[1], q[2]) < r or select(2, PHOX(q[1], q[2])) then return false end for _, d in TRONG do if (q[1] - d[1]) ^ 2 + (q[2] - d[2]) ^ 2 < (d[3] + r) ^ 2 then return false end end end return true end
local TEN, nd = {"thung", "gia", "ban", "xe"}, 0 for j, e in NHA do for _, f in {1, 3, 2} do if (j * 5 + f) % 3 == 0 then continue end local c = QUAY(e.x, 0, e.z, e.g) * CFrame.Angles(0, (f + 2) * pi / 2, 0) local n = c.ZVector local nua = (if f % 2 == 0 then e.d else e.r) / 2 local p = c.Position + n * nua + c.XVector * (if f == 2 then -2.6 else 1.5)
	if not THUNGO(p, n, 26) then continue end local q = p + n * 2.5 if not XA(q.X, q.Z, 5) then continue end nd += 1 DOI("do_" .. TEN[nd % 4 + 1], q.X, q.Z, math.atan2(-n.X, -n.Z)) TRONG[#TRONG + 1] = {q.X, q.Z, 5} end end
-- khung của khu: u dọc phố, v ngang phố. Đèn góc quảng trường và hai đầu phố, dây đèn vắt ngang phố chính
local function UV(u, v) return khu.x + nz * u + nx * v, khu.z - nx * u + nz * v end local g0 = math.atan2(-nx, -nz) local ndc, ngd = 0, 0
for _, q in {{-40, -42}, {40, -42}, {-40, 42}, {40, 42}, {-150, -17}, {-150, 17}, {150, -17}, {150, 17}, {-95, 17}, {95, -17}, {-20, 118}, {60, 128}, {-70, -110}, {40, -120}} do local x, z = UV(q[1], q[2]) local ok = false for _, h in {{0, 0}, {5, 0}, {-5, 0}, {0, 5}, {0, -5}, {8, 6}, {-8, -6}} do local u, w = UV(q[1] + h[1], q[2] + h[2]) if PHOX(u, w) > 2 and XA(u, w, 2.4) then x, z, ok = u, w, true break end end
	if ok then ndc += 1 local p = DOI("den", x, z, g0) DEN_(p + V(0, 14, 0), 34) TRONG[#TRONG + 1] = {x, z, 3} end end
local cuoi = -999 for u = -165, 165, 3 do if u - cuoi < 27 or math.abs(u) < 34 then continue end local x1, z1 = UV(u, -15.5) local x2, z2 local ok = PHOX(x1, z1) < 1 if ok then ok = false for _, d in {0, 4, -4, 8, -8, 12, -12} do x2, z2 = UV(u + d, 15.5) if PHOX(x2, z2) < 1 then ok = true break end end end if not ok then continue end cuoi = u ngd += 1
	for bo = 0, 1 do if bo == 1 then x1, z1 = LAT(x1, z1) x2, z2 = LAT(x2, z2) end local y = H((x1 + x2) / 2, (z1 + z2) / 2) + 20 local p, q = V(x1, y, z1), V(x2, y + 1, z2) local truoc = p for i = 1, 8 do local t = i / 8 local c = p:Lerp(q, t) - V(0, 5 * 4 * t * (1 - t), 0) if bo == 0 then local m = p:Lerp(q, t) local lech = (i % 3 - 1) * 1.3 m += V(nz * lech, 0, -nx * lech) c = V(m.X, H(m.X, m.Z) + 0.12, m.Z) if i == 1 then truoc = V(p.X, H(p.X, p.Z) + 0.12, p.Z) end if i == 5 then truoc = c continue end if i % 3 == 1 then P(a, V(1.1, 1.1, 1.1), CF(c + V(0, 0.4, 0)) * CFrame.Angles(0.3, i, 0.5), G4, SL, true) end end THANH(if bo == 1 then b else a, truoc, c, 0.18, 0.18, G4, SL, true).CastShadow = false truoc = c
		if bo == 1 and i % 2 == 1 then P(b, V(1.1, 1.5, 1.1), CF(c - V(0, 1.1, 0)), if i % 4 == 1 then DEN else C3(170, 84, 70), NE, true) P(b, V(1.4, 0.3, 1.4), CF(c - V(0, 0.25, 0)), VG, SL, true) end end if bo == 1 then DEN_(p:Lerp(q, 0.5) - V(0, 6, 0), 30) end end end
a.Parent, b.Parent = A, B
-- vành ngoài phố: đồ hợp cảnh cho khoảng đất trống, thưa tối thiểu 30 stud để còn chỗ chạy và đánh
local op = OverlapParams.new() op.FilterType = Enum.RaycastFilterType.Include op.FilterDescendantsInstances = {KHO} op.RespectCanCollide = true local dat = {}
local function PHANG(x, z, r) local lo, hi = 1e9, -1e9 for i = 0, 8 do local g, q = i * pi / 4, if i == 8 then 0 else r local y = H(x + cos(g) * q, z + sin(g) * q) lo, hi = math.min(lo, y), math.max(hi, y) end return hi - lo end
local function RAI(ten, n, r, doc, sang) local ok = 0 for _ = 1, n * 60 do if ok >= n then break end local g, q = R(0, 2 * pi), R(178, 380) local x, z = khu.x + cos(g) * q, khu.z + sin(g) * q if BEN(x, z) < 60 then continue end local s, t = LAT(x, z) if not DUOC(x, z, r, "bo") or not DUOC(s, t, r, "bo") or PHANG(x, z, r * 0.8) > doc or PHANG(s, t, r * 0.8) > doc then continue end
		if #W:GetPartBoundsInRadius(V(x, H(x, z) + 3, z), r + 13, op) > 0 or #W:GetPartBoundsInRadius(V(s, H(s, t) + 3, t), r + 13, op) > 0 then continue end
		local y0 = PHANG(x, z, r * 0.8) TRONG[#TRONG + 1] = {x, z, r + 15} TRONG[#TRONG + 1] = {s, t, r + 15} local p = DOI(ten, x, z, R(0, 2 * pi), 1, -y0 * 0.3) if sang then DEN_(p + V(0, 14, 0), 34) end ok += 1 end dat[#dat + 1] = ten .. " " .. ok .. "/" .. n end
a, b = Instance.new("Model"), Instance.new("Model") a.Name, b.Name = "VanhNgoai", "VanhNgoai" RAI("ruong", 8, 11, 2) RAI("kinh", 7, 5, 2.4) RAI("gieng", 1, 4, 1.5) RAI("do_xe", 4, 4, 1.4) RAI("den", 8, 2, 2, true) a.Parent, b.Parent = A, B
print("đồ thợ", nd, "đèn", ndc, "dây đèn", ngd, "| vành ngoài:", table.concat(dat, ", ")) BAOKHUON() BAOSOI() DEM(A) DEM(B)
