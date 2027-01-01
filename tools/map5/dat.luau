-- mặt đất khối thô Map 5. Xóa sạch Terrain nên chạy trước mọi phần khác. Bốn phường luôn là hố thật; cát vùi là tấm riêng (cat-vui.luau)
local t0 = os.clock() T:Clear()
for n, c in {Sand = C3(176, 146, 104), Sandstone = C3(150, 122, 88), Limestone = C3(150, 128, 98), Slate = C3(96, 84, 72), Cobblestone = C3(112, 100, 86), Ground = C3(150, 116, 74), Pavement = C3(70, 112, 96)} do T:SetMaterialColor(M[n], c) end
local noise, abs, floor, max, min, AIR = math.noise, math.abs, math.floor, math.max, math.min, M.Air
local N, B, GOC, dem = 60, 4, -1920, {}
for a = 0, 15 do for b = 0, 15 do
	local x0, z0, h, lo, hi = GOC + a * 240, GOC + b * 240, {}, 1e9, -1e9 local loai, chu = {}, {}
	-- chỉ giữ đoạn đường và bãi sâu chạm ô này cho nhanh
	local DG, BAI = {}, {} for _, d in BC.duong do for i = 2, #d.diem do local p, q = d.diem[i - 1], d.diem[i] if max(p[1], q[1]) > x0 - 20 and min(p[1], q[1]) < x0 + 260 and max(p[2], q[2]) > z0 - 20 and min(p[2], q[2]) < z0 + 260 then DG[#DG + 1] = {{p, q}, d.rong / 2} end end end
	for _, e in BC.bai do if abs(e.x - x0 - 120) < 120 + e.r and abs(e.z - z0 - 120) < 120 + e.r then BAI[#BAI + 1] = e end end
	for i = 0, N + 1 do local r, s, u = table.create(N + 2, 0), {}, {} h[i], loai[i], chu[i] = r, s, u local x = x0 + i * B - 2 for k = 0, N + 1 do local y, l, p = H(x, z0 + k * B - 2) r[k + 1], s[k + 1], u[k + 1] = y, l, p lo, hi = min(lo, y), max(hi, y) end end
	local function VL(x, z, l, p, doc)
		local n1 = noise(x / 23, z / 23, 7)
		if l == "kenh" then return M.Pavement elseif l == "pho" then for _, s in p.san do if (x - s.x) ^ 2 + (z - s.z) ^ 2 < s.r ^ 2 then return M.Limestone end end for _, f in p.pho do if XADUONG(x, z, f.diem) < f.rong / 2 then return M.Cobblestone end end return if n1 > 0.25 then M.Sand else M.Slate elseif l == "vach" then return if doc > 2.5 then M.Sandstone else M.Sand end
		for _, e in BAI do if (x - e.x) ^ 2 + (z - e.z) ^ 2 < (e.r + n1 * 6) ^ 2 then return M.Ground end end
		for _, d in DG do if XADUONG(x, z, d[1]) < d[2] + n1 * 2 then return if n1 > 0.3 then M.Sand else M.Limestone end end
		return if doc > 3 then M.Sandstone else M.Sand
	end
	local y0 = floor((lo - 16) / 4) * 4 local ny = math.ceil((hi - 2 - y0) / 4) + 1 local mm, oo, nn = table.create(N), table.create(N), table.create(N)
	for i = 1, N do local mi, oi, ni = table.create(ny), table.create(ny), table.create(ny) for j = 1, ny do mi[j], oi[j], ni[j] = table.create(N, AIR), table.create(N, 0), table.create(N, 0) end
		local x = x0 + i * B - 2
		for k = 1, N do local y, z = h[i][k + 1], z0 + k * B - 2 local v = VL(x, z, loai[i][k + 1], chu[i][k + 1], abs(h[i + 1][k + 1] - h[i - 1][k + 1]) / 2 + abs(h[i][k + 2] - h[i][k]) / 2) dem[v.Name] = (dem[v.Name] or 0) + 1
			local c, thap = (y - 2 - y0) / 4, min(y, h[i + 1][k + 1], h[i - 1][k + 1], h[i][k + 2], h[i][k]) local day = max(1, floor((thap - 12 - y0) / 4) + 1)
			for j = day, min(ny, floor(c) + 1) do local e = c - j + 1 if e > 0 then mi[j][k], oi[j][k] = v, min(1, e) end end end
		mm[i], oo[i], nn[i] = mi, oi, ni end
	T:WriteVoxelChannels(Region3.new(V(x0, y0, z0), V(x0 + 240, y0 + ny * 4, z0 + 240)), 4, {SolidMaterial = mm, SolidOccupancy = oo, LiquidOccupancy = nn}) if b % 4 == 3 then task.wait() end
end end
local s = "" for k, n in dem do s ..= k .. " " .. floor(n / 9216 + 0.5) .. "%  " end print("đất xong, giây", floor(os.clock() - t0), s)
