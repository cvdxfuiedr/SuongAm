-- mặt đất khối thô cả map. Xóa sạch Terrain nên chạy trước mọi phần khác. Hai bờ dùng hai bộ chất liệu riêng để tô màu riêng
local t0 = os.clock() T:Clear()
for n, c in {Snow = C3(206, 210, 214), Ground = C3(120, 110, 98), Rock = C3(104, 100, 96), Cobblestone = C3(142, 134, 122), Glacier = C3(120, 132, 152), Limestone = C3(96, 106, 124), Pavement = C3(140, 154, 178), Ice = C3(172, 202, 218), Salt = C3(214, 226, 234), Slate = C3(50, 60, 88)} do T:SetMaterialColor(M[n], c) end
local noise, abs, floor, AIR = math.noise, math.abs, math.floor, M.Air
local function VL(x, z, doc)
	local n1, n2 = noise(x / 41, z / 41, 21), noise(x / 11, z / 11, 31) local dd, _, v, loai, dt, dr = CACH(x, z) local that = BEN(x, z) > 0
	if dr < 1 then return if that then M.Cobblestone else M.Pavement end
	if loai == "khe" then return M.Slate end
	if doc > 4.4 then return if that then M.Rock else M.Slate end
	if loai == "ho" then return if v > -20 then M.Salt elseif n1 + n2 * 0.4 > 0.34 then M.Salt else M.Ice end
	if loai == "dao" then return if dd < 1 then M.Pavement elseif that then (if n1 + n2 > 0.1 then M.Cobblestone else M.Snow) else M.Pavement end
	do local p, qt = PHOX(x, z) if qt or p < 11 + n2 * 4 then if not that then return M.Pavement end return if n1 + n2 * 0.7 > 0.3 then M.Snow else M.Cobblestone end end -- phố và quảng trường lát đá
	if that then return if dd < n2 * 5 then M.Cobblestone elseif noise(x / 90, z / 90, 21) + n2 * 0.25 > 0.36 then M.Ground else M.Snow end
	return if dd < 0 then M.Pavement elseif n1 > 0.2 then M.Limestone else M.Glacier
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
