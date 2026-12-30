-- cây khổng lồ: 24 thớ vỏ xoắn, ba cửa hốc là chỗ thớ tách ra thành vòm nhọn, chảng ba, cành gãy, khe than còn đỏ
--@nap ve-chung.luau
local m = MOI("CoThu", "Model") m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- luôn thấy từ xa
local X, Z, Y = -380, -420, 41 local O = V(X, Y, Z)
local function D(g, r, y) local a = rad(g) return V(X + cos(a) * r, Y + y, Z + sin(a) * r) end
local CUA = {-90, 0, 135} local function LECH(g) for _, q in CUA do local e = (g - q + 180) % 360 - 180 if math.abs(e) < 22 then return e, q end end end
NG = Random.new(77)
local function MAUCAO(y) return if y < 70 then (if R(0, 1) < 0.7 then CHAY1 else CHAY2) elseif y < 190 then (if R(0, 1) < 0.5 then CHAY2 else VO1) elseif y < 330 then (if R(0, 1) < 0.5 then VO1 else VO2) else (if R(0, 1) < 0.6 then TRO1 else VO2) end
local function VLCAO(y) return if y < 60 + R(0, 230) then CB else BS end
-- một thớ qua các điểm {góc, bán kính, cao, dày}
local function THOCAY(ds, nhon) for i = 1, #ds - 1 do local a, b = ds[i], ds[i + 1] local p, q = D(a[1], a[2], a[3]), D(b[1], b[2], b[3]) local u = (q - p).Unit local cuoi = nhon and i == #ds - 1 local k = b[4] / a[4]
	TH(m, if cuoi then "nhon" elseif k < 0.8 then (if i % 2 == 0 then "thon" else "thon2") elseif i % 2 == 0 then "deu" else "deu2", p - u * (if i > 1 then a[4] * 0.3 else 0), q + u * (if cuoi then 0 else b[4] * 0.25), a[4] * 1.06, MAUCAO((a[3] + b[3]) / 2), VLCAO(a[3]), a[3] < 170) end end
-- thân: mốc cao, bán kính vòng, dày thớ, góc xoắn
local MOC = {{-8, 80, 13, -4}, {22, 71, 11.5, 0}, {52, 67, 10.5, 5}, {105, 64, 10, 13}, {165, 60, 9.5, 21}, {225, 51, 9, 29}, {285, 38, 8, 37}, {340, 26, 7, 45}}
for i = 0, 23 do local g = i * 15 - 180 local e, q = LECH(g) local ds = {} local lui = (if i % 2 == 0 then 3 else -3) + R(-2, 2) local dinh = if i % 4 == 0 then 0 else R(-46, 10)
	for k, c in MOC do local gg, r, y, d = g + c[4], c[2] + lui, c[1], c[3] * R(0.92, 1.1) if k == #MOC then y += dinh end
		if e then if math.abs(e) > 8 then local s = math.sign(e) if k == 1 then gg = q + s * 29 elseif k == 2 then gg = q + s * 27 elseif k == 3 then gg = q + s * 11 + 1 y = 49 end elseif k == 1 then continue elseif k == 2 then continue elseif k == 3 then ds[1] = {gg - 3, r + 1, 39, 4} y = 58 d *= 0.95 end end
		ds[#ds + 1] = {gg, r, y, d} end
	THOCAY(ds, false)
	-- ngọn gãy lởm chởm; bốn thớ vươn tiếp thành ngọn
	local t = ds[#ds] if i % 6 == 0 then THOCAY({{t[1], t[2], t[3], 7.5}, {t[1] + 20, 20, t[3] + 46, 6.5}, {t[1] + 10, 30, t[3] + 84, 5}, {t[1] + 34, 27, t[3] + R(120, 150), 4}}, true) else THOCAY({{t[1], t[2], t[3], 7}, {t[1] + 7, t[2] - 3, t[3] + R(16, 44), 4}}, true) end
	if i % 6 == 3 then task.wait() end end
-- thớ nhỏ vắt chéo bên ngoài
for i = 0, 15 do local g, s = i * 22.5 + R(-8, 8), if i % 3 == 0 then -1 else 1 local y0 = if LECH(g) then R(56, 70) else R(-4, 30) local ds = {} for k = 0, 5 do local y = y0 + k * R(26, 34) local r = 78 - y * 0.05 - (if y > 180 then (y - 180) * 0.19 else 0) ds[k + 1] = {g + s * k * 9 + R(-2, 2), r, y, 5.2 - k * 0.6} end THOCAY(ds, true) end
-- khe than: nằm sâu ở rãnh giữa hai thớ
for i = 0, 23 do local g = i * 15 - 172.5 if true then for _, c in {{16, 0}, {54, 4.5}, {100, 11}, {150, 18}} do if R(0, 1) < 0.5 and (c[1] > 40 or not (LECH(g) or LECH(g + 8) or LECH(g - 8))) then local y = c[1] + R(-14, 18) local dai = R(16, 40) local a, b = D(g + c[2], 69.2 - y * 0.035, y), D(g + c[2] + dai * 0.13, 69.2 - (y + dai) * 0.035, y + dai) TH(m, "nhon", a, b, R(1.1, 1.9), LUAT, M.Neon) TH(m, "nhon", a, a + (a - b) * 0.45, 1.3, DO(LUAT, 0.7), M.Neon) end end end end
task.wait()
-- rễ nổi tỏa ra từ chân
local RAMP0, RAMP1 = 178, 316
local function LON(g) g %= 360 return g > RAMP0 and g < RAMP1 end
local nre = 0 for i = 0, 35 do local g = i * 10 + R(-3, 3) if LECH(g) and math.abs(LECH(g)) < 30 then continue end local ho = i % 2 == 0 local ds = {{g, 70, if ho then 58 else 24, if ho then 8 else 5}, {g, 82, if ho then 22 else 8, if ho then 8.5 else 5}} local w = g local n = 0
	for r = 92, 176, 14 do w += R(-6, 6) local p = D(w, r, 0) local d = math.max(2.2, (if ho then 8 else 5) * (1 - (r - 85) / 130)) if CACHLUNG(p.X, p.Z) < d + 1 or (LON(w) and r > 88 and r < 116) or (select(4, CACH(p.X, p.Z))) > -14 then break end ds[#ds + 1] = {w, r, H(p.X, p.Z) - Y - d * (if r < 100 then 0.1 else 0.45), d} n += 1 end
	if n > 0 then THOCAY(ds, true) nre += 1 end end print("rễ nổi", nre)
task.wait()
-- cành lớn: thân cành gãy khúc, chẻ đôi dần
local function CANH(p, d, l, r, bac) local ds, q, h = {p}, p, d for i = 1, 3 do h = (h + V(R(-0.32, 0.32), R(-0.1, 0.34), R(-0.32, 0.32))).Unit q += h * l / 3 ds[i + 1] = q end
	DAI(m, ds, r, r * 0.62, if bac > 1 then {VO1, VO2, TRO1} else {TRO1, TRO2}, BS, false, bac == 0)
	if bac > 0 then for s = -1, 1, 2 do local x = h:Cross(V(0, 1, 0)).Unit CANH(q - h * r * 0.3, (h + x * s * R(0.45, 0.85) + V(0, R(0.05, 0.6), 0)).Unit, l * R(0.55, 0.8), r * 0.6, bac - 1) end if bac > 1 then local x = h:Cross(V(0, 1, 0)).Unit CANH(ds[3], (h * 0.5 - x * 0.7 + V(0, 0.6, 0)).Unit, l * 0.45, r * 0.42, 0) end end end
for i, c in {{30, 205, 190, 16, 2, 0.32}, {112, 250, 170, 15, 2, 0.5}, {170, 196, 200, 17, 2, 0.22}, {238, 275, 170, 14, 2, 0.6}, {318, 235, 175, 15, 2, 0.4}, {70, 310, 120, 11, 1, 0.8}, {270, 330, 120, 11, 1, 0.9}, {200, 330, 100, 10, 1, 1}} do local a = rad(c[1]) local d = V(cos(a), c[6], sin(a)).Unit
	CANH(D(c[1], 32, c[2]), d, c[3], c[4], c[5]) TH(m, "thon", D(c[1] + 6, 50 - math.max(0, c[2] - 230) * 0.16, c[2] - 46), D(c[1], 64, c[2] + 12), c[4] * 0.8, VO1, BS) end
task.wait()
-- gốc cành gãy trên thân: mặt gãy lộ ruột, dăm nhọn
local function DAM(p, d, r, n, chan) for i = 1, n do local a = i * 2.4 local x = d:Cross(if math.abs(d.Y) > 0.9 then V(1, 0, 0) else V(0, 1, 0)).Unit local y = d:Cross(x) local e = (x * cos(a) + y * sin(a)) * r * math.sqrt(i / n) * 0.75 TH(m, "nhon", p + e - d * r * 0.4, p + e * 1.15 + d * r * R(0.5, 1.7), r * 0.34, if i % 3 == 0 then CHAY2 else RUOT, WD, chan) end end
for _, c in {{75, 128, 14}, {345, 150, 11}, {150, 118, 9}} do local d = V(cos(rad(c[1])), 0.35, sin(rad(c[1]))).Unit local p = D(c[1], 58, c[2]) TH(m, "deu", p, p + d * 38, c[3], VO1, CB) DAM(p + d * 38, d, c[3], 9) end
-- cành gãy nằm dưới đất trên gò
local nam = 0 for i = 1, 400 do if nam >= 3 then break end local g, r, h, l = R(0, 360), R(112, 150), R(0, 6.28), ({78, 60, 46})[nam + 1] local p = D(g, r, 0) local d = V(cos(h), 0, sin(h)) local ok, rr = true, ({8, 6.5, 5})[nam + 1] for k = 0, 10 do local q = p + d * l * k / 10 local a = math.deg(math.atan2(q.Z - Z, q.X - X)) local xa = V(q.X - X, 0, q.Z - Z).Magnitude if CACHLUNG(q.X, q.Z) < rr + 5 or xa < 100 + rr or (LON(a) and xa < 122) or select(4, CACH(q.X, q.Z)) > -rr - 8 then ok = false break end end
	if ok then for _, e in m:GetChildren() do if e.Name == "Nam" and (e.Position - p - d * l / 2).Magnitude < 70 then ok = false break end end end
	if ok then nam += 1 local function N(t, s) local q = p + d * l * t return V(q.X, H(q.X, q.Z) + rr * (s or 0.55), q.Z) end local t = Instance.new("Folder") t.Name = "Tam"
		TH(m, "deu", N(0), N(0.5), rr, CHAY2, CB, true).Name = "Nam" TH(m, "thon", N(0.48), N(1), rr * 0.95, VO1, CB, true) DAM(N(0), -d, rr, 8, true) local x = d:Cross(V(0, 1, 0)) for s = -1, 1, 2 do local b = N(0.45 + s * 0.12) DAI(m, {b, b + x * s * 10 + V(0, 9, 0) + d * 6, b + x * s * 15 + V(0, 20, 0) + d * 16}, rr * 0.45, rr * 0.2, {VO1, TRO1}, BS, true, true) end end end print("cành nằm", nam)
-- lối lên chảng ba: khối chặn tàng hình y như khối thô, ván và thớ rễ phủ ngoài
local vc = Instance.new("Folder") vc.Name = "VaCham" vc.Parent = m XOAN(vc, X, Z, 100, 186, 299, Y, 120, 20, VO1, SL) --[[ dừng ở mép sàn (299 độ): đi quá thì chui gầm sàn, cụng đầu không lên được ]] P(vc, V(56, 3, 56), CF(-306, 118.5, -494) * CFrame.Angles(0, 0.78, 0), VO1, SL) for _, p in vc:GetChildren() do p.Transparency, p.CastShadow = 1, false end
local function DOC2(t, r) local a = rad(186 + 113 * t) return V(X + cos(a) * r, Y + 79 * t, Z + sin(a) * r) end
for i = 0, 83 do local t = i / 83 local p, q = DOC2(t, 100), DOC2(t + 0.004, 100) local w = 19.5 + R(-1.4, 1.6) if R(0, 1) < 0.95 then P(m, V(w, 0.7, 2.35), CFrame.lookAt(p, q) * CF(R(-0.5, 0.5), -0.27, 0) * CFrame.Angles(0, R(-0.05, 0.05), R(-0.012, 0.012)), if i % 3 == 0 then DO(RUOT, 0.62) elseif i % 3 == 1 then DO(RUOT, 0.5) else DO(RUOT, 0.74), WD, true).Locked = true end end
for s = 0, 1 do local r = 90.5 + s * 19 for i = 0, 11 do local a, b = DOC2(i / 12, r + R(-1, 1)), DOC2((i + 1) / 12, r) TH(m, if i % 2 == 0 then "deu" else "deu2", a - V(0, 2.6, 0), b - V(0, 2.4, 0) + (b - a).Unit, 2.9, if i % 2 == 0 then CHAY2 else VO1, CB) end end
for i = 0, 10 do local t = (i + 0.6) / 11 local p = DOC2(t, 100) - V(0, 3.6, 0) TH(m, "deu", DOC2(t, 91) - V(0, 3.4, 0), DOC2(t, 110) - V(0, 3.2, 0), 1.5, VO1, CB) if p.Y > Y + 14 then local g = 186 + 113 * t TH(m, "thon", D(g, 68, p.Y - Y - 26), DOC2(t, 106) - V(0, 4, 0), 4, CHAY2, CB, true) end end
-- chảng ba: cành to đỡ sàn rồi chẻ làm ba
do local g = CF(-306, 120, -494) * CFrame.Angles(0, 0.78, 0) for i = 0, 22 do local w = 56 + R(-3, 3) P(m, V(w, 0.7, 2.3), g * CF(R(-1, 1), -0.27, -26.9 + i * 2.44) * CFrame.Angles(0, R(-0.02, 0.02), 0), DO(RUOT, ({0.5, 0.62, 0.72})[i % 3 + 1]), WD, true).Locked = true end
	for s = -1, 1, 2 do TH(m, "deu", (g * CF(s * 17, -3, -29)).Position, (g * CF(s * 17, -3, 29)).Position, 2.4, VO1, CB) end
	local v = V(-306, 114, -494) DAI(m, {D(315, 58, 18), D(315, 84, 46), v + V(0, -9, 0)}, 14, 11, {CHAY1, CHAY2}, CB, true) for i, c in {{V(34, 6, -4), V(60, 46, -16), V(72, 92, -40)}, {V(4, 4, -34), V(18, 40, -62), V(50, 78, -82)}, {V(28, 2, -30), V(48, 22, -50), V(84, 34, -70)}} do DAI(m, {v + V(0, -9, 0), v + c[1], v + c[2], v + c[3]}, 9, 4, {CHAY2, VO1, TRO1}, CB, true, true) end end
task.wait()
-- trong hốc: bàn bản đồ, tro, vài đốm than, thớ rủ
do local b = CF(X, H(X, -400), -400) * CFrame.Angles(0, 0.12, 0) local function K(s, c, mau, vl, chan) local p = P(m, s, b * c, mau, vl, not chan) p.Locked = true return p end
	DATME(m, "thon2", b * CF(0, -1, 0), V(1.25, 0.42, 0.95), CHAY2, CB, true) for i = 0, 6 do local a = i * 0.9 TH(m, "nhon", (b * CF(cos(a) * 4, 2, sin(a) * 3)).Position, (b * CF(cos(a) * 9, -0.6, sin(a) * 7)).Position, 1.4, CHAY1, CB) end
	for i = 0, 5 do K(V(2.35, 0.7, 9 + R(-0.6, 0.5)), CF(-6.1 + i * 2.43, 3.6, R(-0.2, 0.2)), DO(RUOT, 0.6 + i % 3 * 0.1), WD, true) end K(V(9.6, 0.08, 6), CF(0.3, 4, 0) * CFrame.Angles(0, 0.06, 0), C3(150, 132, 100), M.Plaster) K(V(9.2, 0.09, 0.14), CF(0.3, 4.01, 0.6) * CFrame.Angles(0, 0.5, 0), C3(84, 34, 30), M.Plaster) K(V(4.4, 0.09, 0.14), CF(-1.4, 4.01, -0.8) * CFrame.Angles(0, -0.9, 0), C3(84, 34, 30), M.Plaster) K(V(3.6, 0.09, 0.14), CF(2, 4.01, -1) * CFrame.Angles(0, 1.6, 0), C3(84, 34, 30), M.Plaster)
	for i, c in {{-5.4, -3}, {5.8, 2.6}, {5.2, 3.3}} do K(V(0.5, 1.2 - i * 0.2, 0.5), CF(c[1], 4.5 - i * 0.1, c[2]), C3(170, 158, 132), M.Plaster) K(V(0.16, 0.36, 0.16), CF(c[1], 5.25 - i * 0.2, c[2]), C3(255, 150, 60), M.Neon) end K(V(0.9, 0.9, 0.9), CF(-4.4, 4.4, 2.4) * CFrame.Angles(0.4, 0.6, 0), C3(96, 92, 88), SL) K(V(0.24, 0.24, 3), CF(3, 4.15, 0.8) * CFrame.Angles(0, 2.2, 0), C3(120, 112, 100), M.Metal)
	local d = Instance.new("PointLight") d.Color, d.Range, d.Brightness, d.Parent = C3(255, 176, 110), 44, 1.2, K(V(0.2, 0.2, 0.2), CF(0, 7, 0), C3(0, 0, 0), SL) d.Parent.Transparency = 1
	-- ánh sáng nhạt lọt qua kẽ thớ, để vách trong hốc vẫn thấy hình
	for i = 0, 3 do local g = i * 90 + 45 local p = P(m, V(0.2, 0.2, 0.2), CF(D(g, 34, if i % 2 == 0 then 26 else 58)), C3(0, 0, 0), SL, true) p.Transparency = 1 local l = Instance.new("PointLight") l.Color, l.Range, l.Brightness, l.Parent = C3(196, 186, 176), 60, 1.5, p end
	for i = 0, 13 do local g = i * 25.7 + 10 if LECH(g) then continue end local p = D(g, R(46, 53), 0) p = V(p.X, H(p.X, p.Z), p.Z) DATME(m, "da" .. i % 3 + 1, CF(p) * CFrame.Angles(0, i, 0.2), V(1, 0.5, 0.9) * R(0.7, 1.4), CHAY1, CB, true) if i % 3 == 0 then DATME(m, "vo" .. i % 3 + 1, CF(p + (O - p).Unit * V(7, 0, 7) + V(0, 0.1, 0)) * CFrame.Angles(0, i, 0), V(0.9, 0.5, 0.6), C3(120, 44, 20), M.CrackedLava) local l = Instance.new("PointLight") l.Color, l.Range, l.Brightness, l.Parent = C3(255, 120, 60), 30, 1.4, m:GetChildren()[#m:GetChildren()] end end
	for i = 0, 17 do local g = i * 20 + 6 local y = R(70, 150) TH(m, "nhon", D(g, 56 - y * 0.03, y), D(g + R(-6, 6), R(34, 50), y - R(20, 50)), R(1.2, 2.6), CHAY2, CB) end end
m.Parent = KHO DEM(m)
