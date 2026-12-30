-- mặt đất khối thô cả map. Xóa sạch Terrain nên chạy trước mọi phần khác
local t0 = os.clock() T:Clear()
for n, c in {Mud = C3(38, 33, 30), Ground = C3(84, 79, 74), Rock = C3(66, 62, 60), Slate = C3(74, 70, 68), Grass = C3(62, 72, 42), LeafyGrass = C3(50, 62, 38), Basalt = C3(36, 33, 33), CrackedLava = C3(150, 62, 26), Pavement = C3(104, 100, 95), Sandstone = C3(66, 56, 49), Sand = C3(76, 70, 64)} do T:SetMaterialColor(M[n], c) end
T.WaterColor, T.WaterTransparency, T.WaterReflectance, T.WaterWaveSize = C3(30, 30, 30), 0.6, 0.15, 0.03
local noise, abs, floor = math.noise, math.abs, math.floor
local AIR = M.Air
local san = {} for _, d in BC.diem do if d.loai == "SanBoss" then san[#san + 1] = d end end
-- trại, boss nhỏ dưới khe: nền không có than nứt, kẻo tưởng đứng vào là cháy
local NGUOI = {} for _, d in BC.diem do if d.loai == "Trai" or d.loai == "BossNho" then NGUOI[#NGUOI + 1] = d end end
local function NENTRAI(x, z, n) for _, d in NGUOI do if (x - d.x) ^ 2 + (z - d.z) ^ 2 < (27 + n * 6) ^ 2 then return true end end return false end
local function VL(x, z, doc)
	local n1, n2 = noise(x / 41, z / 41, 21), noise(x / 11, z / 11, 31)
	local dd, _, v, dt, tg, dn, dr, vuc = CACH(x, z)
	if dr < 1 then return if n2 > 0.1 then M.Mud else M.Sand end
	-- lưng rễ: vỏ cây, rãnh sẫm chạy dọc, chỗ đọng tro; mặt bên là đá sẫm nấp sau các thớ rễ
	if tg and tg.loai == "re" and dt < 13 then if dt > -3 then return M.Rock end local r = RANH(x, z, dt) + n2 * 0.7 return if r < -0.8 then M.Mud elseif n1 + n2 * 0.4 > 0.22 then M.Sand else M.Sandstone end
	if doc > 4.6 then return if vuc or (tg and tg.loai == "khe" and dt < 12) then M.Basalt else M.Rock end
	if tg and tg.loai == "khe" and dt <= 0 then return if abs(n1) < 0.045 and dd > 2 and not NENTRAI(x, z, n2) then M.CrackedLava elseif n2 > 0 then M.Basalt else M.Mud end
	if vuc and dn < 4 then return M.Basalt end
	for _, s in san do if (x - s.x) ^ 2 + (z - s.z) ^ 2 < 142 ^ 2 then return if n2 + n1 > 0.4 then M.Mud else M.Slate end end
	if dd < n2 * 4 then return if n1 > 0.2 then M.Mud else M.Sand end
	local m = MIEN(x, z)
	if m == "dong" then return if n1 + n2 * 0.5 > 0.28 then M.Mud elseif n1 > -0.1 then M.LeafyGrass else M.Grass end
	if m == "tay" then return if n1 + n2 * 0.5 > 0.25 then M.Ground elseif n2 < -0.2 then M.Basalt else M.Mud end
	return if n1 + n2 * 0.5 < -0.3 then M.Mud else M.Ground
end
local N, B, GOC, tam, dem = 60, 4, -1920, 0, {}
for a = 0, 15 do for b = 0, 15 do
	local x0, z0, h, lo, hi = GOC + a * 240, GOC + b * 240, {}, 1e9, -1e9
	for i = 0, N + 1 do local r = table.create(N + 2, 0) h[i] = r local x = x0 + i * B - 2 for k = 0, N + 1 do local y = H(x, z0 + k * B - 2) r[k + 1] = y if y < lo then lo = y end if y > hi then hi = y end end end
	local y0 = floor((lo - 10) / 4) * 4 local ny = math.ceil((hi - 2 - y0) / 4) + 1
	local mm, oo, nn = table.create(N), table.create(N), table.create(N)
	for i = 1, N do local mi, oi, ni = table.create(ny), table.create(ny), table.create(ny) for j = 1, ny do mi[j], oi[j], ni[j] = table.create(N, AIR), table.create(N, 0), table.create(N, 0) end
		local x = x0 + i * B - 2
		for k = 1, N do local y, z = h[i][k + 1], z0 + k * B - 2
			local v = VL(x, z, abs(h[i + 1][k + 1] - h[i - 1][k + 1]) / 2 + abs(h[i][k + 2] - h[i][k]) / 2) dem[v.Name] = (dem[v.Name] or 0) + 1
			local c = (y - 2 - y0) / 4
			if y < MATNUOC + 0.6 and y > -8 then local _, _, _, _, _, dn, _, vuc = CACH(x, z) if dn < 14 and not vuc then local w = (MATNUOC - y0) / 4 for j = 1, math.min(ny, floor(w) + 1) do ni[j][k] = math.min(1, w - j + 1) end end end
			for j = 1, math.min(ny, floor(c) + 1) do local e = c - j + 1 if e > 0 then mi[j][k], oi[j][k] = v, if e > 1 then 1 else e end end
		end
		mm[i], oo[i], nn[i] = mi, oi, ni
	end
	T:WriteVoxelChannels(Region3.new(V(x0, y0, z0), V(x0 + 240, y0 + ny * 4, z0 + 240)), 4, {SolidMaterial = mm, SolidOccupancy = oo, LiquidOccupancy = nn})
	tam += 1 if tam % 4 == 0 then task.wait() end
end end
local s = "" for k, n in dem do s ..= k .. " " .. floor(n / 9216 + 0.5) .. "%  " end print("đất: ô", tam, "giây", floor(os.clock() - t0), s)
