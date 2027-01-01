-- Viết lại đất ở vùng nước nông và hai dốc Khe Nứt Cháy, không đụng phần còn lại. Dùng khi sửa cao.luau mà không muốn chạy lại cả "dat" (dat xóa sạch Terrain).
--   node tools/map2/dung.mjs XemMap2 dat-lai
-- Bụi, đá, cành của rừng đứng trên chỗ đất đổi độ cao thì nhấc theo; đồ rừng đứng giữa lòng dốc thì bỏ.
local T0 = T local T = {Clear = function() end, SetMaterialColor = function() end, WriteVoxelChannels = function(_, r, b, k) return T0:WriteVoxelChannels(r, b, k) end}
--@chep dat.luau | local noise, abs | local N, B, GOC
local DOCMOI = {} for _, d in BC.duong do if d.ten:find("Khe Nứt$") and d.doc then DOCMOI[#DOCMOI + 1] = d end end
local function CACHDOC(x, z) local t = 1e9 for _, d in DOCMOI do local a, b = d.diem[1], d.diem[2] local dx, dz = b[1] - a[1], b[2] - a[2] local k = math.clamp(((x - a[1]) * dx + (z - a[2]) * dz) / (dx * dx + dz * dz), 0, 1) t = math.min(t, math.sqrt((x - a[1] - dx * k) ^ 2 + (z - a[2] - dz * k) ^ 2) - d.rong / 2) end return t end
local function CAN(x, z) if CACHDOC(x, z) < 10 then return true end local _, _, _, _, _, dn, _, vuc = CACH(x, z) return dn < 14 and not vuc end
local rp = RaycastParams.new() rp.FilterType, rp.FilterDescendantsInstances, rp.IgnoreWater = Enum.RaycastFilterType.Include, {T0}, true
local function DATCU(x, z) local r = W:Raycast(V(x, 300, z), V(0, -500, 0), rp) return r and r.Position.Y end
-- đồ rừng: nhớ độ cao đất cũ dưới chân trước khi viết. Một cây gồm nhiều khối đặt liền nhau, gốc ở cùng một chỗ nên lấy theo khối chặn hoặc tâm khối
local NHO = {} for _, p in KHO.Rung:GetDescendants() do if p:IsA("BasePart") and CAN(p.Position.X, p.Position.Z) then NHO[#NHO + 1] = {p, DATCU(p.Position.X, p.Position.Z)} end end
local oDat, doi = 0, 0
for x0 = -1760, 1632, 128 do for z0 = -1760, 1632, 128 do local co = false for i = 0, 8 do for k = 0, 8 do if CAN(x0 + i * 16, z0 + k * 16) then co = true end end end if not co then continue end
	local n = 32 local y0, ny = -64, 40 local R3 = Region3.new(V(x0, y0, z0), V(x0 + 128, y0 + ny * 4, z0 + 128)) local cu = T0:ReadVoxelChannels(R3, 4, {"SolidMaterial", "SolidOccupancy", "LiquidOccupancy"}) local mm, oo, nn = cu.SolidMaterial, cu.SolidOccupancy, cu.LiquidOccupancy
	for i = 1, n do for k = 1, n do local px, pz = x0 + i * 4 - 2, z0 + k * 4 - 2 if not CAN(px, pz) then continue end local y = H(px, pz) if y > 90 then continue end
		local v = VL(px, pz, abs(H(px + 4, pz) - H(px - 4, pz)) / 2 + abs(H(px, pz + 4) - H(px, pz - 4)) / 2) local c, w = (y - 2 - y0) / 4, 0
		if y < MATNUOC + 0.6 and y > -8 then local _, _, _, _, _, dn, _, vuc = CACH(px, pz) if dn < 14 and not vuc then w = (MATNUOC - y0) / 4 end end
		for j = 1, ny do local e = c - j + 1 local m, s = AIR, 0 if e > 0 then m, s = v, math.min(e, 1) end if abs(oo[i][j][k] - s) > 0.02 then doi += 1 end mm[i][j][k], oo[i][j][k], nn[i][j][k] = m, s, math.clamp(w - j + 1, 0, 1) end oDat += 1 end end
	T:WriteVoxelChannels(R3, 4, {SolidMaterial = mm, SolidOccupancy = oo, LiquidOccupancy = nn}) end task.wait() end
task.wait(0.5) local nhac, bo = 0, 0 for _, e in NHO do local p = e[1] local x, z = p.Position.X, p.Position.Z if CACHDOC(x, z) < 5 then p:Destroy() bo += 1 continue end local y = DATCU(x, z) if y and e[2] and abs(y - e[2]) > 0.15 and abs(y - e[2]) < 4 then p.CFrame += V(0, y - e[2], 0) nhac += 1 end end
print("cột đất viết lại", oDat, "ô đổi", doi, "đồ rừng nhấc theo", nhac, "bỏ", bo)
