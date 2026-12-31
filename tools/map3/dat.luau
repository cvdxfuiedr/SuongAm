-- mặt đất khối thô cả map. Xóa sạch Terrain nên chạy trước mọi phần khác. Không dùng nước Terrain: mặt nước là khối phẳng ở phần nuoc
local t0 = os.clock() T:Clear()
for n, c in {Mud = C3(56, 51, 43), Ground = C3(88, 80, 64), Rock = C3(76, 76, 72), Slate = C3(82, 84, 82), LeafyGrass = C3(62, 72, 48), Pavement = C3(112, 108, 96), Sand = C3(80, 73, 60), Salt = C3(132, 130, 120), Cobblestone = C3(92, 90, 82), Basalt = C3(40, 42, 42)} do T:SetMaterialColor(M[n], c) end
local noise, abs, floor, AIR = math.noise, math.abs, math.floor, M.Air
local san = {} for _, d in BC.diem do if d.loai == "SanBoss" then san[#san + 1] = d end end
-- mỗi sân boss một nền
local NEN = {["Sân Muối Trắng"] = {M.Salt, M.Sand}, ["Sân Chân Đập"] = {M.Slate, M.Cobblestone}, ["Sân Bánh Xe"] = {M.Ground, M.Mud}, ["Sân Bờ Sen"] = {M.Cobblestone, M.LeafyGrass}, ["Sân Bè Mục"] = {M.Mud, M.Ground}, ["Sân Bãi Lưới"] = {M.Sand, M.Ground}}
local muoi for _, k in BC.khu do if k.ten == "Ruộng Muối" then muoi = k end end
local function VL(x, z, doc)
	local n1, n2 = noise(x / 41, z / 41, 21), noise(x / 11, z / 11, 31)
	local dd, _, v, loai, dt, dr = CACH(x, z)
	if dr < 1 then return if n2 > 0.1 then M.Ground else M.Sand end
	if doc > 4.6 then return if loai == "sau" then M.Basalt else M.Rock end
	if loai == "sau" then return M.Basalt end
	if loai == "de" then return if dd < 2 then M.Cobblestone elseif n1 > 0.1 then M.Ground else M.LeafyGrass end
	if loai == "nong" then return if dd < n2 * 4 then M.Sand elseif n1 + n2 * 0.6 > 0.16 then M.LeafyGrass elseif n2 > 0.2 then M.Ground else M.Mud end
	if loai == "go" then return if dd < n2 * 4 then M.Sand elseif n1 + n2 > 0.05 then M.LeafyGrass else M.Ground end
	if loai == "con" then return if n1 + n2 > 0 then M.Slate else M.Cobblestone end
	if loai == "long" then return if dd < n2 * 4 then M.Cobblestone elseif n1 + n2 * 0.5 > 0.1 then M.Sand else M.Mud end
	for _, s in san do if (x - s.x) ^ 2 + (z - s.z) ^ 2 < 142 ^ 2 then local k = NEN[s.ten] return if n1 + n2 * 0.6 > 0.22 then k[2] else k[1] end end
	if (x - muoi.x) ^ 2 + (z - muoi.z) ^ 2 < (muoi.r + 25 + n1 * 60) ^ 2 then return if n2 > 0.32 then M.Sand else M.Salt end
	if dd < n2 * 4 then return if n1 > 0.2 then M.Mud else M.Ground end
	return if n1 + n2 * 0.5 > 0.3 then M.Mud elseif n1 < -0.3 then M.Ground else M.LeafyGrass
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
			for j = 1, math.min(ny, floor(c) + 1) do local e = c - j + 1 if e > 0 then mi[j][k], oi[j][k] = v, if e > 1 then 1 else e end end
		end
		mm[i], oo[i], nn[i] = mi, oi, ni
	end
	T:WriteVoxelChannels(Region3.new(V(x0, y0, z0), V(x0 + 240, y0 + ny * 4, z0 + 240)), 4, {SolidMaterial = mm, SolidOccupancy = oo, LiquidOccupancy = nn})
	tam += 1 if tam % 4 == 0 then task.wait() end
end end
local s = "" for k, n in dem do s ..= k .. " " .. floor(n / 9216 + 0.5) .. "%  " end print("đất: ô", tam, "giây", floor(os.clock() - t0), s)
