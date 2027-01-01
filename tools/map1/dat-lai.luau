-- Dựng lại đất ở vài chỗ, không đụng phần còn lại. Dùng khi sửa cao.luau hay bo-cuc.json mà không muốn chạy lại cả "dat" (dat xóa sạch Terrain).
--   sửa bảng CHO: {x, z, bán kính bị đổi} rồi: node tools/map1/dung.mjs XemMap1 dat-lai
local CHO = {{1560, 1489, 200}, {-10, -1686, 200}} -- hai chỗ này đã xong
CHO = {{-680, 0, 190}, {-560, 30, 90}} -- lối tường sập phía tây
local T0 = T local T = {Clear = function() end, SetMaterialColor = function() end, WriteVoxelChannels = function(_, r, b, k) return T0:WriteVoxelChannels(r, b, k) end}
--@chep dat.luau | local noise, abs | local N, B, GOC = 60, 4, -1920
local TREN = 260 local oDat, doi = 0, 0
for _, c in CHO do local x0, z0 = math.floor((c[1] - c[3]) / 4) * 4, math.floor((c[2] - c[3]) / 4) * 4 local n = math.ceil(c[3] * 2 / 4)
	for a = 0, n - 1, 32 do for b = 0, n - 1, 32 do local na, nb = math.min(32, n - a), math.min(32, n - b) local X, Z = x0 + a * 4, z0 + b * 4
		local h, lo = {}, 1e9 for i = 0, na + 1 do h[i] = {} for k = 0, nb + 1 do local y = H(X + i * 4 - 2, Z + k * 4 - 2) h[i][k] = y lo = math.min(lo, y) end end
		local y0 = if lo < -8 then -44 else -12 local ny = (TREN - y0) // 4 local R3 = Region3.new(V(X, y0, Z), V(X + na * 4, y0 + ny * 4, Z + nb * 4))
		local cu = T0:ReadVoxelChannels(R3, 4, {"SolidMaterial", "SolidOccupancy", "LiquidOccupancy"}) local mm, oo, nn = cu.SolidMaterial, cu.SolidOccupancy, cu.LiquidOccupancy
		for i = 1, na do for k = 1, nb do local px, pz = X + i * 4 - 2, Z + k * 4 - 2 if (px - c[1]) ^ 2 + (pz - c[2]) ^ 2 > c[3] ^ 2 then continue end local y = h[i][k]
			local v = VL(px, pz, y, abs(h[i + 1][k] - h[i - 1][k]) / 2 + abs(h[i][k + 1] - h[i][k - 1]) / 2) local cc = (y - 2 - y0) / 4 local w = if y < MATNUOC + 0.6 and select(8, CACH(px, pz)) < 26 then (MATNUOC - y0) / 4 else 0
			for j = 1, ny do local e = cc - j + 1 local m, s = AIR, 0 if e > 0 then m, s = v, math.min(e, 1) end if math.abs(oo[i][j][k] - s) > 0.02 then doi += 1 end mm[i][j][k], oo[i][j][k], nn[i][j][k] = m, s, math.clamp(w - j + 1, 0, 1) end oDat += 1 end end
		T:WriteVoxelChannels(R3, 4, {SolidMaterial = mm, SolidOccupancy = oo, LiquidOccupancy = nn}) end task.wait() end end
print("cột đất viết lại", oDat, "ô đổi", doi)
