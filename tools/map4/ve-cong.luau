-- vẽ Cổng Gương phủ lên khung khối thô: khối cũ giữ nguyên để chặn người, chỉ ẩn hình. DS: tên các cổng đã vẽ
--@nap kho.luau
local DS = nil -- nil: vẽ mọi cổng
-- khối chặn thật nằm ở cong.luau, ghi lại đây để soi hình có khớp không
local function COT(a, b) return {{V(5, 26, 5), CF(-10, a, 0)}, {V(5, 26, 5), CF(10, b, 0)}} end local SOIT = COT(11, 1) SOIT[3] = {V(5, 5, 5), CF(14.5, 1.5, 3) * CFrame.Angles(0.3, 0.5, 0.2)}
KHUON("cong_g", function(m) HO(m, 25, 0.5, 9, 0, 0, -1, G2) HO(m, 19, 0.5, 6, 0, 0.24, -1.6, G1)
	for q = -1, 1, 2 do local x = q * 10 HO(m, 7, 3, 7, x, 1, 0, G3) HO(m, 6.2, 1.4, 6.2, x, 3.1, 0, G2) HO(m, 5.1, 24, 5.1, x, 15, 0, G2) HO(m, 6.4, 1, 6.4, x, 27.4, 0, G1) HO(m, 5.6, 0.6, 5.6, x, 26.5, 0, VG) for f = 0, 3 do local X = CF(x, 0, 0) * MAT(f, 5.1, 5.1) for s = -1, 1, 2 do HX(m, X, 0.9, 21, 0.7, s * 2, 14.4, 0.1, G1) HX(m, X, 0.6, 2.6, 0.7, s * 0.9, 24.4, 0.1, G1, SL, s * 40) end HX(m, X, 0.4, 16, 0.4, 0, 13, 0.1, VG) for i = 0, 2 do HX(m, X, 1.5, 1.5, 0.5, 0, 8 + i * 6, 0.12, VG, SL, 45) end HX(m, X, 5.4, 0.4, 0.8, 0, 3.9, 0.3, TUY, TU) end
		HO(m, 4, 5, 4, x, 30.4, 0, G3) for f = 0, 3 do HX(m, CF(x, 0, 0) * MAT(f, 4, 4), 0.5, 6, 0.5, 2, 30.5, 0, G1) HX(m, CF(x, 0, 0) * MAT(f, 4, 4), 3, 3, 0.6, 0, 33, -0.4, G1, SL, 45) end TH(m, "nhon", V(x, 32.6, 0), V(x, 43, 0), 2.2, MI1, SL) HO(m, 0.4, 3, 0.4, x, 43.6, 0, VG) HO(m, 1.6, 0.4, 0.4, x, 43.8, 0, VG)
		-- khung vàng quanh gương, răng băng, đèn lồng
		HO(m, 1, 25, 1.8, q * 7.3, 12.6, 0, VG) HO(m, 0.5, 24.6, 2.4, q * 6.6, 12.4, 0, G4) for i = 0, 5 do TH(m, "nhon", V(q * 7, 2 + i * 4, -0.9), V(q * (5 - i % 2), 3.6 + i * 4, -1.3), 0.45, C3(170, 204, 228), SL) end HO(m, 0.3, 0.3, 2.6, x, 20, -3.6, G4) HO(m, 1.6, 2.4, 1.6, x, 17.8, -4.6, DEN, NE) HO(m, 2.2, 0.4, 2.2, x, 19.2, -4.6, VG) HO(m, 1.9, 0.4, 1.9, x, 16.5, -4.6, VG) HO(m, 0.3, 1, 0.3, x, 19.8, -4.6, G4)
		-- vòm nhọn hai lớp, tuyết
		HO(m, 13.6, 1.6, 3.4, q * 5.2, 32.4, 0, G1, SL, 0, 0, -q * 43) HO(m, 12.4, 0.8, 4.2, q * 5, 30.9, 0, VG, SL, 0, 0, -q * 43) HO(m, 12, 0.4, 3, q * 5.4, 33.6, 0, TUY, TU, 0, 0, -q * 43) end
	HO(m, 16, 2.6, 4.2, 0, 26.8, 0, G3) HO(m, 16.4, 0.7, 5, 0, 28.3, 0, VG) HO(m, 15, 0.3, 3.8, 0, 28.8, 0, TUY, TU) HO(m, 4.4, 4.4, 1, 0, 31.4, -0.8, VG, SL, 0, 0, 45) HO(m, 3.4, 3.4, 1.2, 0, 31.4, -0.9, C3(150, 200, 226), SL, 0, 0, 45) HO(m, 1.4, 4, 1.4, 0, 38, 0, VG) for i = 0, 6 do NHU(m, CF(), -6 + i * 2, 25.6, -1.6, 1.4 + i * 3 % 4) end
	for a = 0, 3 do HX(m, CF(19, 0, -4) * MAT(a, 7.2, 7.2), 7.6, 0.5, 0.6, 0, 0.3, 0, VG) HX(m, CF(19, 0, -4) * MAT(a, 7.2, 7.2), 1.2, 0.8, 1.2, 3.6, 0.3, 0, G1) end end, {}, COT(13, 13))
KHUON("cong_t", function(m) HO(m, 25, 0.5, 9, 0, 0, -1, T3) HO(m, 12, 0.5, 6, -3, 0.24, -1.6, T2) HO(m, 5, 0.5, 5, 7, 0.2, -2.4, T2, SL, 4, 14, 3)
	for q = -1, 1, 2 do local x, h = q * 10, if q < 0 then 24 else 14 HO(m, 7, 3, 7, x, 1, 0, T3) HO(m, 6.2, 1.4, 6.2, x, 3.1, 0, T2) HO(m, 5.1, h - 3, 5.1, x, 3 + (h - 3) / 2, 0, T2) for f = 0, 3 do local X = CF(x, 0, 0) * MAT(f, 5.1, 5.1) for s = -1, 1, 2 do local c = h - 5 - (f + s) % 3 * 1.6 HX(m, X, 0.9, c, 0.7, s * 2, 4 + c / 2, 0.1, T1) end if (f + q) % 2 == 0 then HX(m, X, 0.4, h * 0.45, 0.4, 0, 4 + h * 0.24, 0.1, C3(126, 104, 64)) HX(m, X, 1.5, 1.5, 0.5, 0, 8, 0.12, C3(126, 104, 64), SL, 45) end HX(m, X, 5.4, 0.4, 0.8, 0, 3.9, 0.3, TUT, TU) end
		for i = 0, 3 do HO(m, R(1.8, 2.6), R(1.4, 3), R(1.8, 2.6), x + (i % 2 * 2 - 1) * 1.2, h + 0.4 + i % 3 * 0.4, (i // 2 * 2 - 1) * 1.2, if i % 2 == 0 then T1 else T3, SL, 0, i * 20) end HO(m, 1, if q < 0 then 14.6 else 9, 1.8, q * 7.3, if q < 0 then 7.6 else 4.8, 0, C3(126, 104, 64)) HO(m, 0.5, if q < 0 then 14.8 else 12, 2.4, q * 6.7, if q < 0 then 7.4 else 6, 0, T4) end
	-- xà rơi nghiêng, vòm chỉ còn mẩu
	local C = CF(-1, 21, 0) * CFrame.Angles(0, 0, 0.32) P(m, V(26, 3.6, 4.8), C, T2, SL) P(m, V(26.4, 0.7, 5.4), C * CF(0, 1.6, 0), T1, SL) P(m, V(22, 0.5, 5.2), C * CF(-1, -1.7, 0), C3(126, 104, 64), SL) P(m, V(20, 0.4, 4.6), C * CF(-2, 2.1, 0), TUT, TU) for i = 0, 4 do P(m, V(2.6, 1.6, 0.6), C * CF(-9 + i * 4.4, 0, -2.5), if i % 2 == 0 then T1 else T3, SL) end
	-- băng mọc từ chân cột, ôm lấy gương
	for i = 0, 13 do local q = i % 2 * 2 - 1 local h = 9 - i * 0.5 TH(m, "nhon", V(q * (8.4 + i % 3 * 1.5), -0.5, -1.6 - i % 4 * 0.4), V(q * (6.6 + i % 5 * 1.3), h, -2.2 - i % 3 * 0.5), 1 - i * 0.03, C3(150, 188, 208), SL, false, nil, 0.7) end for i = 0, 8 do NHU(m, C, -11 + i * 2.6, -1.8, 1.4 - i % 2 * 2.6, 1.6 + i * 5 % 4) end
	-- khối đá rơi cạnh cột cụt
	DATME(m, "da1", CF(14.5, 0.4, 3) * CFrame.Angles(0.3, 0.5, 0.2), V(0.56, 0.6, 0.56), T3, SL) DONG(m, 12, -3.4, 1.8, 5) DONG(m, -13, 2, 1.6, 5) HO(m, 6, 0.6, 3, 11, 0.3, 4.4, TUT, TU)
	for a = 0, 3 do HX(m, CF(19, 0, -4) * MAT(a, 7.2, 7.2), if a == 1 then 4 else 7.6, 0.5, 0.6, 0, 0.3, 0, T1) end end, {}, SOIT)
local ra = MOI("CongVe", "Model") local n = 0 for i, c in BC.cong do local g = KHO.CongGuong:FindFirstChild("Cong" .. i) if DS and not DS[c.ten] or not g then continue end for _, p in g:GetChildren() do if p:IsA("BasePart") and p.Name == "Part" then p.Transparency, p.CastShadow = 1, false end end
	local y = H(c.x, c.z) DAT(ra, if c.ben == "that" then "cong_t" else "cong_g", CFrame.lookAt(V(c.x, y, c.z), V(c.x + c.fx, y, c.z + c.fz))) n += 1 end
ra.Parent = KHO print("cổng đã vẽ", n) BAOKHUON() BAOSOI() DEM(ra)
