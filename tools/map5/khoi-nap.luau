-- nạp một nhóm khối từ DS (sinh bởi khoi.mjs). Mỗi khối: hình, x, y, z, rộng, cao, sâu, màu, chất, không chặn, tên, góc quay (0, 1 hoặc 4 số)
local HINH = {[0] = "Part", "WedgePart", "Part", "Part"} local cha = MOI(TEN, "Model") local nhom, n = {}, 0
for i, t in DS.ten do local f = Instance.new("Folder") f.Name = t f.Parent = cha nhom[i] = f end
for _, k in DS.khoi do local p = Instance.new(HINH[k[1]]) p.Anchored = true if k[1] == 2 then p.Shape = Enum.PartType.Cylinder elseif k[1] == 3 then p.Shape = Enum.PartType.Ball end
	p.Size = V(k[5], k[6], k[7]) p.CFrame = if #k == 15 then CF(k[2], k[3], k[4], k[12], k[13], k[14], k[15]) elseif #k == 12 then CF(k[2], k[3], k[4]) * CFrame.Angles(0, k[12], 0) else CF(k[2], k[3], k[4])
	local c = CHUNG.mau[k[8] + 1] p.Color, p.Material = C3(c[1], c[2], c[3]), M[CHUNG.vl[k[9] + 1]] p.TopSurface, p.BottomSurface = 0, 0
	local khong = k[10] == 1 p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = not khong, not khong, false, not khong or p.Material == M.Fabric
	if p.Material == M.Glass then p.Transparency = 0.35 end if TEN == "vien" then p.Transparency, p.CastShadow = 1, false end
	p.Name = DS.ten[k[11] + 1] p.Parent = nhom[k[11] + 1] n += 1 if n % 800 == 0 then task.wait() end end
if TEN:match("^vui") then cha:SetAttribute("ChiKhiVui", true) end cha.Parent = KHO print(TEN, n, "khối")
