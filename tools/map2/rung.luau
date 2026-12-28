-- rừng ba vùng: bắc = cây cháy như sừng, đông nam = rừng rêu còn sống, tây = gốc than. Kèm cỏ, đá, gốc cụt dưới đất
-- Tán rừng rêu phải thấp hơn lưng rễ (42) để đứng trên rễ nhìn được xa
--@nap ve-chung.luau
local LA1, LA2, LA3 = C3(46, 56, 34), C3(58, 68, 40), C3(74, 80, 46)
local function H3(g, r, y) return V(cos(g) * r, y, sin(g) * r) end
local function CHANRE(m, n, r, ra, mau, vl) for i = 0, n - 1 do local g = i * 2 * pi / n + R(-0.3, 0.3) TH(m, "nhon", H3(g, r * 0.35, r * 1.5), H3(g, ra * R(0.75, 1.15), -1.2), r * 0.5, mau, vl) end end
-- khối chặn: thân, và hai hộp thấp xoay lệch che chân rễ bạnh
local function BANH(r, h, w, k) local t = {{V(w, h, w), CF(0, h / 2 - 2, 0)}} for i = 0, 1 do t[i + 2] = {V(r * 2 * k, 2.6, r * 2 * k * 0.72), CF(0, 0.4, 0) * CFrame.Angles(0, i * pi / 2, 0)} end return t end
-- sừng: một nhánh cong ra rồi vút lên, mọc chĩa
local function SUNG(m, p, g, l, r, n) local d = H3(g, 1, 0) local a, b, c = p + d * l * 0.42 + V(0, l * 0.2, 0), p + d * l * 0.68 + V(0, l * 0.62, 0), p + d * l * 0.56 + V(0, l * 1.12, 0)
	TH(m, "thon", p, a, r, CHAY2, CB) TH(m, "thon", a, b, r * 0.74, VO1, CB) TH(m, "nhon", b - (b - a).Unit * 0.4, c, r * 0.52, XUONGC, WD) local e = H3(g + 1.3, 1, 0) for i = 1, n do local q = if i % 2 == 1 then a:Lerp(b, 0.25 * i) else b:Lerp(c, 0.3) TH(m, "nhon", q, q + (d * R(0.1, 0.7) + e * (if i % 2 == 0 then 0.7 else -0.7) + V(0, R(0.9, 1.4), 0)).Unit * l * R(0.36, 0.52), r * 0.4, if i > 1 then XUONGC else TRO1, WD) end end
for v = 1, 5 do local h, r = ({17, 22, 14, 26, 19})[v], ({2.5, 2.9, 2.2, 3.3, 2})[v] KHUON("sung" .. v, function(m) local x = V(R(-2.5, 2.5), h, R(-2.5, 2.5)) for i = 0, 2 do local g = i * 2.1 DAI(m, {H3(g, r * 0.62, -2), H3(g + 0.5, r * 0.42, h * 0.45) + x * V(0.4, 0, 0.4), x + H3(g + 1.1, r * 0.25, 0)}, r * 0.72, r * 0.5, {CHAY1, CHAY2}, CB) end CHANRE(m, 5, r, r * 2.6, CHAY1, CB)
	local g = R(0, 6) SUNG(m, x - V(0, 1, 0), g, h * R(0.72, 0.9), r * 0.66, 3) SUNG(m, x - V(0, 2, 0), g + pi + R(-0.5, 0.5), h * R(0.66, 0.85), r * 0.62, 3) if v % 2 == 0 then SUNG(m, x * 0.7, g + 1.6, h * 0.5, r * 0.45, 1) end end, BANH(r, h, r * 1.8, 1.7)) end
-- cây rêu: thân vặn, rễ bạnh, tán là các mảng lá dẹt nhiều cạnh, rêu rủ
for v = 1, 5 do local h, r = ({21, 24, 19, 23, 25})[v], ({2.2, 2.7, 1.9, 2.4, 3})[v] local T1, T2 = C3(92, 74, 57), C3(74, 62, 48) KHUON("reu" .. v, function(m) local a, b, c = V(0, -2, 0), V(R(-1.5, 1.5), h * 0.42, R(-1.5, 1.5)), V(R(-3, 3), h * 0.8, R(-3, 3)) DAI(m, {a, b, c}, r, r * 0.62, {T1, T2}, CB) TH(m, "deu2", V(r * 0.7, -2, r * 0.3), b + V(-r * 0.6, 3, r * 0.5), r * 0.6, T2, CB) CHANRE(m, 6, r * 1.05, r * 3.2, T2, CB)
	for i = 0, 5 do local g = i * 1.7 + v TH(m, "thon", a:Lerp(b, i * 0.17) + H3(g, r * 0.74, 0), a:Lerp(b, i * 0.17 + 0.34) + H3(g + 0.6, r * 0.8, 0), r * 0.46, REU1, M.Grass) end
	for i = 0, 4 do local g = i * 1.257 + v local q = c + H3(g, R(6, 11), if i % 2 == 0 then R(-3.5, -1) else R(2.5, 5)) TH(m, "nhon", c - V(0, if i % 2 == 0 then 6 else 2, 0), q + H3(g, 2, 1), r * 0.42, T2, CB) DATME(m, "da" .. (i + v) % 3 + 1, CF(q) * CFrame.Angles(R(-0.2, 0.2), g * 3, R(-0.2, 0.2)), V(R(0.95, 1.45), R(0.36, 0.62), R(0.85, 1.25)), if i % 2 == 0 then LA1 else LA2, M.LeafyGrass)
		DATME(m, "da" .. (i + v + 1) % 3 + 1, CF(q + H3(g + 1.4, R(3.5, 5), R(-2, 2))) * CFrame.Angles(R(-0.3, 0.3), g, R(-0.3, 0.3)), V(R(0.5, 0.8), 0.4, R(0.5, 0.8)), LA3, M.LeafyGrass) for k = 0, 1 do local w = q + H3(g + k * 2.6, R(2, 4.5), -0.8) TH(m, "nhon", w, w - V(R(-0.8, 0.8), R(2, 6), R(-0.8, 0.8)), R(0.5, 0.95), LA1, M.LeafyGrass, false, nil, 0.2) end end
	DATME(m, "da" .. v % 3 + 1, CF(c + V(0, 4.6, 0)) * CFrame.Angles(0, v, 0.1), V(1.4, 0.66, 1.25), LA2, M.LeafyGrass) end, BANH(r, h, r * 1.8, 1.7)) end
-- gốc than: vành thớ gãy cao thấp, ruột còn đỏ
for v = 1, 4 do local h, r = ({9, 15, 6.5, 21})[v], ({4.2, 3.6, 5, 3})[v] KHUON("than" .. v, function(m) for i = 0, 6 do local g = i * 0.898 local hh = h * (0.55 + 0.45 * math.abs(cos(g / 2 + v))) + R(-1, 1) local q = H3(g + 0.15, r * 0.6, hh) TH(m, "deu", H3(g, r * 0.78, -2), q, r * 0.44, if i % 2 == 0 then CHAY1 else CHAY2, CB) TH(m, "nhon", q - V(0, 0.4, 0), H3(g + 0.2, r * 0.62, hh + R(1.5, 4.5)), r * 0.4, CHAY1, CB) end CHANRE(m, 6, r, r * 2.2, CHAY1, CB)
	TH(m, "deu", V(0, 0, 0), V(0, h * 0.5, 0), r * 0.66, C3(150, 56, 24), M.CrackedLava) for i = 0, 2 do local g = i * 2.1 + 0.45 TH(m, "nhon", H3(g, r * 1.02, h * 0.1), H3(g + 0.06, r * 0.86, h * R(0.4, 0.6)), 0.34, LUAT, M.Neon) end if v == 4 then DAI(m, {V(0, h * 0.7, 0), V(5, h * 0.85, 2), V(9, h * 1.15, 1)}, 1.3, 0.8, {CHAY2, VO1}, CB, false, true) end end, BANH(r, h + 1, r * 1.75, 1.35)) end
KHUON("nam", function(m) TH(m, "deu", V(-12, 1.6, 0), V(1, 1.8, 0.6), 2.3, CHAY1, CB) TH(m, "thon", V(0, 1.7, 0.5), V(13, 1.4, 0), 2.2, CHAY2, CB) for i = 0, 5 do TH(m, "nhon", V(-11, 1.6 + cos(i) * 1.2, sin(i) * 1.2), V(-14 - i % 3, 1.6 + cos(i) * 1.5, sin(i) * 1.5), 0.7, RUOT, WD) end TH(m, "nhon", V(4, 2, 0), V(8, 7, 3), 0.9, CHAY2, CB) TH(m, "nhon", V(-4, 2, 0), V(-2, 6.5, -4), 0.9, VO1, CB) end, {{V(25, 5.2, 4.4), CF(0, 1.6, 0.3)}})
-- đồ dưới đất
for v = 1, 3 do KHUON("tang" .. v, function(m) for i = 0, 2 do DATME(m, "da" .. (i + v) % 3 + 1, CF(H3(i * 2.3 + v, i * 3.2, 0.6 - i * 0.3)) * CFrame.Angles(R(-0.3, 0.3), R(0, 6), R(-0.3, 0.3)), V(1, R(0.8, 1.2), 0.9) * (1 - i * 0.27) * (0.62 + v * 0.14), if i == 1 then C3(108, 104, 99) else C3(90, 87, 83), SL) end end, {{V(6, 5, 6) * (0.62 + v * 0.14), CF(0, 1.6, 0)}}) end
KHUON("cut", function(m) TH(m, "thon", V(0, -1, 0), V(0.3, 3, 0.2), 2.4, CHAY2, CB) TH(m, "deu", V(0.3, 2.7, 0.2), V(0.3, 3.15, 0.2), 1.5, RUOT, WD) CHANRE(m, 5, 2, 4.8, CHAY1, CB) TH(m, "nhon", V(1, 2.6, 0.6), V(1.5, 5.2, 0.9), 0.6, RUOT, WD) end, {{V(3.8, 3.4, 3.8), CF(0, 1.4, 0)}})
local function BUI(n, cao, toe, r, mau, vl) return function(m) for i = 1, n do local g = i * 2.4 local d = math.sqrt(i / n) TH(m, "nhon", H3(g, d * toe * 0.4, -0.3), H3(g, toe * d * R(0.8, 1.3), cao * R(0.6, 1.1)), r, mau[i % #mau + 1], vl, false, nil, 0.35) end end end
KHUON("co1", BUI(9, 2.6, 2.2, 0.3, {C3(124, 112, 84), C3(100, 90, 68)}, M.Grass)) KHUON("co2", BUI(12, 2, 3, 0.32, {C3(110, 100, 78), C3(84, 76, 60)}, M.Grass)) KHUON("dx1", BUI(9, 2.2, 3.8, 0.62, {LA2, LA3}, M.LeafyGrass)) KHUON("dx2", BUI(7, 3.4, 2.6, 0.5, {LA3, LA1}, M.LeafyGrass))
KHUON("que", function(m) for i = 0, 4 do local a = H3(i * 1.3, R(0, 2), 0.25) TH(m, "nhon", a, a + H3(i * 2.2, R(3, 6), R(-0.1, 1)), 0.34, if i % 2 == 0 then CHAY2 else TRO1, CB) end end)
KHUON("tro", function(m) for i = 0, 3 do DATME(m, "da" .. i % 3 + 1, CF(H3(i * 1.7, R(0.5, 2.4), 0)) * CFrame.Angles(0, i, R(-0.4, 0.4)), V(0.3, 0.22, 0.26) * R(0.8, 1.5), CHAY1, CB) end DATME(m, "da1", CF(0, -0.35, 0), V(0.3, 0.2, 0.3), C3(160, 58, 24), M.CrackedLava) end)
task.wait()
NG = Random.new(5) local B, n, dem, nho = 34, 0, {bac = 0, dong = 0, tay = 0}, 0
local vat = OverlapParams.new() vat.FilterType, vat.FilterDescendantsInstances = Enum.RaycastFilterType.Include, {} do local l = {} for _, c in KHO:GetChildren() do if c.Name ~= "Rung" and c.Name ~= "Thu" then l[#l + 1] = c end end vat.FilterDescendantsInstances = l end
local m = MOI("Rung") m.Parent = KHO local fo = {} local function OO(x, z) local k = x // 256 .. "_" .. z // 256 if not fo[k] then local f = Instance.new("Folder") f.Name = "O" .. k f.Parent = m fo[k] = f end return fo[k] end
local function VUNG(x, z) local k = MIEN(x, z) return if k == "dong" or k == "tay" then k else "bac" end
-- nghiêng theo mặt đất
local function KHUNG(x, z, g, k) local y = H(x, z) local nn = V(H(x - 3, z) - H(x + 3, z), 6 / k, H(x, z - 3) - H(x, z + 3)).Unit local r = CFrame.Angles(0, g, 0).RightVector r = (r - nn * r:Dot(nn)).Unit return CFrame.fromMatrix(V(x, y, z), r, nn) end
local cay = {} local function GANCAY(x, z, r) for a = -1, 1 do for b = -1, 1 do for _, q in cay[(x // 40 + a) * 1000 + z // 40 + b] or {} do if (q[1] - x) ^ 2 + (q[2] - z) ^ 2 < r * r then return true end end end end return false end
for a = -26, 26 do for b = -52, 52 do for h = 0, 1 do
	local x, z = (a * 2 + h) * B + R(-13, 13), b * B + R(-13, 13) if math.noise(x / 130, z / 130, 60) < -0.28 then continue end
	local dd, db, v, dt, tg, dn, dr = CACH(x, z)
	if v > -6 or dd < 7 or db < 3 or dn < 7 or dr < 9 or (tg and (if tg.loai == "re" then dt < 27 elseif tg.loai == "khe" then math.abs(dt) < 14 or (dt < 0 and R(0, 1) < 0.6) else dt < 30)) then continue end
	local y = H(x, z) if y > 40 then continue end if #W:GetPartBoundsInRadius(V(x, y + 8, z), 9, vat) > 0 then continue end
	local k, g = VUNG(x, z), R(0, 6.28) dem[k] += 1 n += 1 local o = x // 40 * 1000 + z // 40 cay[o] = cay[o] or {} table.insert(cay[o], {x, z}) local cf = CF(x, y, z) * CFrame.Angles(R(-0.05, 0.05), g, R(-0.05, 0.05)) local f = OO(x, z)
	if k == "bac" then DAT(f, "sung" .. NG:NextInteger(1, 5), cf, R(0.85, 1.25)) elseif k == "dong" then DAT(f, "reu" .. NG:NextInteger(1, 5), cf, math.min(R(0.88, 1.12), (39 - y) / 27))
	elseif n % 6 == 0 and dd > 20 then DAT(f, "nam", KHUNG(x, z, g, 1), R(0.8, 1.2)) else DAT(f, "than" .. NG:NextInteger(1, 4), cf, R(0.8, 1.3)) end
end end if a % 4 == 0 then task.wait() end end
local DUOI = {bac = {"co1", "co2", "co1", "que", "tang1", "tang2", "cut", "co2", "co1"}, dong = {"dx1", "dx2", "dx1", "dx2", "dx1", "tang1", "tang3", "que", "cut"}, tay = {"tro", "que", "tro", "tang1", "tang2", "cut", "tro", "co2"}}
for x = -1650, 1650, 22 do for z = -1650, 1650, 22 do local u, w = x + R(-10, 10), z + R(-10, 10) local dd, db, v, dt, tg, dn, dr = CACH(u, w) if v > -4 or dd < 1.5 or db < -6 or dn < 2 or dr < 3 or (tg and tg.loai == "re" and dt < 21) or (tg and tg.loai ~= "re" and math.abs(dt) < 12) then continue end
	local k = VUNG(u, w) if math.noise(u / 55, w / 55, 12) < (if k == "tay" then 0 else -0.12) then continue end local l = DUOI[k] local ten = l[NG:NextInteger(1, #l)] local cung = ten:sub(1, 2) == "ta" or ten == "cut" if cung and (dd < 7 or db < 3 or GANCAY(u, w, 7)) then ten = l[1] cung = false end if GANCAY(u, w, 3.4) then continue end
	if #W:GetPartBoundsInRadius(V(u, H(u, w) + 2, w), if cung then 5 else 2, vat) > 0 then continue end nho += 1 DAT(OO(u, w), ten, KHUNG(u, w, R(0, 6.28), 1), R(0.8, 1.35), not cung) end if x % 4 == 0 then task.wait() end end
print("cây", n, "bắc", dem.bac, "đông", dem.dong, "tây", dem.tay, "đồ dưới đất", nho) BAOKHUON() DEM(m)
