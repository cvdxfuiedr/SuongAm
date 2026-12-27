-- mặt đất cả map: Terrain dựng từ H(x, z), từng ô 240 stud, nghỉ giữa các ô để Studio không đứng
local t0 = os.clock()
T:Clear()
for n, c in {Mud = C3(46, 42, 37), Ground = C3(76, 68, 57), Cobblestone = C3(84, 81, 77), Rock = C3(76, 74, 71), Brick = C3(92, 86, 78), Grass = C3(68, 70, 46), LeafyGrass = C3(64, 64, 45), Slate = C3(80, 77, 73)} do T:SetMaterialColor(M[n], c) end
pcall(function() (T :: any).Decoration = true end)
pcall(function() (T :: any).GrassLength = 0.12 end)
local noise, abs, floor, clamp = math.noise, math.abs, math.floor, math.clamp
local san = {} for _, d in BC.diem do if d.loai == "SanBoss" then san[#san + 1] = {d.x, d.z, 66} end end
for _, k in BC.khu do if k.ten == "Sân Duyệt Binh" then san[#san + 1] = {k.x, k.z, 96} end end
local AIR, ROCK, SLATE, COB, GROUND, MUD, GRASS, LEAF = M.Air, M.Rock, M.Slate, M.Cobblestone, M.Ground, M.Mud, M.Grass, M.LeafyGrass
-- chọn vật liệu mặt. doc = tổng chênh cao trên 4 stud hai chiều
local function VL(x, z, h, doc)
	local n1, n2, n3 = noise(x / 41, z / 41, 21), noise(x / 11, z / 11, 31), noise(x / 150, z / 150, 51)
	if doc > 4.6 then return if n2 + n1 * 0.6 > 0.44 then SLATE else ROCK end
	local dd, d, v, t, nt, tg, kieu, dn = CACH(x, z)
	if dn < 13 + n2 * 9 then return if n2 + n1 > 0.3 then GROUND else MUD end
	if nt > -3 and nt < 16 and tg.cao == 39 and h > 0.5 then return ROCK end
	if nt <= 0 and tg.cao < 0 then -- lòng mỏ đá: nền đá đục, bụi đất, vệt xe
		if dd < 1 + n2 * 4 then return if kieu == "lat" then COB else GROUND end
		return if n1 + n2 * 0.7 > 0.12 then SLATE elseif n2 < -0.3 then MUD else GROUND
	end
	if nt <= 0 and tg.cao == 39 then return if n1 + n2 * 0.5 > 0.2 then GROUND elseif n1 + n2 < -0.5 then MUD else COB end
	for _, s in san do local r = math.sqrt((x - s[1]) ^ 2 + (z - s[2]) ^ 2) if r < 104 and r > s[3] + n2 * 14 + n1 * 12 then return if n2 + n1 < -0.3 then MUD elseif n3 + n1 > 0.15 then LEAF else GROUND end if r < s[3] + n2 * 14 + n1 * 12 then return if n2 < -0.42 then MUD else COB end end
	if t < -12 then -- trong thành: phố lát, sân sau đất lẫn đá
		if dd < 1.5 + n2 * 4 then return COB end
		if dd < 7 then return if n2 > 0.12 then GROUND else MUD end
		if n1 > 0.34 and n2 > -0.1 then return GRASS end
		return if n3 + n1 * 0.7 > 0.12 then COB elseif n2 < -0.3 then MUD else GROUND
	end
	if kieu == "mon" and dd < 1 + n2 * 5 then return if n2 + n1 * 0.6 < -0.1 then MUD elseif n2 > 0.44 then COB else GROUND end -- lối mòn đất
	if dd < -5 and n2 > -0.4 then return COB end
	if dd < -1 + n2 * 7 + n1 * 5 then return if n1 + n2 * 0.8 < -0.42 then MUD else COB end
	if dd < 5 + n2 * 5 then return if n2 < -0.12 then MUD else GROUND end
	if doc > 3.1 then return if n2 > -0.05 then ROCK else GROUND end
	if v > -40 and doc > 1.8 then return if n2 > 0 then ROCK else GROUND end
	if d < 58 then -- gần lối chơi: cỏ có lá, chỉ thành cụm
		if n1 + n2 * 0.55 > 0.25 then return GRASS end
		if n1 < -0.24 and n2 < 0.1 then return MUD end
		return if n1 * 0.6 + n3 + n2 * 0.3 > 0.06 then LEAF else GROUND
	end
	if n1 < -0.3 then return MUD end
	return if n1 * 0.7 + n3 + n2 * 0.35 > -0.06 then LEAF else GROUND
end
local N, B, GOC = 60, 4, -1920
local dem, tam, cao, nuoc = {}, 0, 0, 0
T.WaterColor, T.WaterTransparency, T.WaterReflectance, T.WaterWaveSize, T.WaterWaveSpeed = C3(40, 42, 38), 0.8, 0.12, 0.03, 4
for a = 0, 15 do
	for b = 0, 15 do
		local x0, z0 = GOC + a * 240, GOC + b * 240
		local h, lo, hi = {}, 1e9, -1e9
		for i = 0, N + 1 do local r = table.create(N + 2, 0) h[i] = r local x = x0 + i * B - 2
			for k = 0, N + 1 do local y = H(x, z0 + k * B - 2) r[k + 1] = y if y < lo then lo = y end if y > hi then hi = y end end end
		local y0 = if lo < -8 then -44 else -12 local ny = math.ceil((hi - 2 - y0) / 4) + 1
		local mm, oo, nn = table.create(N), table.create(N), table.create(N)
		for i = 1, N do local mi, oi, ni = table.create(ny), table.create(ny), table.create(ny) for j = 1, ny do mi[j], oi[j], ni[j] = table.create(N, AIR), table.create(N, 0), table.create(N, 0) end
			local x = x0 + i * B - 2
			for k = 1, N do
				local y = h[i][k + 1]
				local doc = abs(h[i + 1][k + 1] - h[i - 1][k + 1]) / 2 + abs(h[i][k + 2] - h[i][k]) / 2
				local v = VL(x, z0 + k * B - 2, y, doc) dem[v.Name] = (dem[v.Name] or 0) + 1
				if y > cao then cao = y end
				local c = (y - 2 - y0) / 4
				if y < MATNUOC + 0.6 and select(8, CACH(x, z0 + k * B - 2)) < 26 then -- nước nông
					local w = (MATNUOC - y0) / 4 -- mặt nước hiện đúng mức ô, không cao thêm 2 như đất
					for j = 1, math.min(ny, floor(w) + 1) do ni[j][k] = math.min(1, w - j + 1) end nuoc += 1
				end
				for j = 1, math.min(ny, floor(c) + 1) do local o = c - j + 1 if o > 0 then mi[j][k], oi[j][k] = v, if o > 1 then 1 else o end end
			end
			mm[i], oo[i], nn[i] = mi, oi, ni
		end
		T:WriteVoxelChannels(Region3.new(V(x0, y0, z0), V(x0 + 240, y0 + ny * 4, z0 + 240)), 4, {SolidMaterial = mm, SolidOccupancy = oo, LiquidOccupancy = nn})
		tam += 1 if tam % 4 == 0 then task.wait() end
	end
end
local s = "" for k, n in dem do s ..= k .. " " .. floor(n / 9216 + 0.5) / 100 .. "  " end
print("đất: ô", tam, "cao nhất", floor(cao), "giây", floor(os.clock() - t0), "ô nước", nuoc, "tỉ lệ", s)
