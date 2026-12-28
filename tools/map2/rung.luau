-- rừng khối thô, ba kiểu cây theo vùng. Tán lá thấp hơn lưng rễ (42) để trên rễ nhìn được xa
local GO, THAN, LA1, LA2, REU = C3(70, 56, 44), C3(36, 32, 31), C3(48, 60, 34), C3(60, 70, 40), C3(58, 66, 42)
local rnd, B, n, dem = Random.new(5), 34, 0, {bac = 0, dong = 0, tay = 0}
local vat = OverlapParams.new() vat.FilterDescendantsInstances, vat.FilterType = {KHO}, Enum.RaycastFilterType.Include
local m = MOI("Rung") m.Parent = KHO
for a = -26, 26 do local f = Instance.new("Folder") f.Name = "Hang" .. a
	for b = -52, 52 do for h = 0, 1 do
		local x, z = (a * 2 + h) * B + rnd:NextNumber(-13, 13), b * B + rnd:NextNumber(-13, 13)
		if math.noise(x / 130, z / 130, 60) < -0.28 then continue end
		local dd, db, v, dt, tg, dn, dr = CACH(x, z)
		if v > -6 or dd < 7 or db < 3 or dn < 7 or dr < 9 or (tg and (if tg.loai == "re" then dt < 24 elseif tg.loai == "khe" then math.abs(dt) < 14 or (dt < 0 and rnd:NextNumber() < 0.6) else dt < 30)) then continue end
		local y = H(x, z) if y > 40 then continue end
		if #W:GetPartBoundsInRadius(V(x, y + 8, z), 9, vat) > 0 then continue end
		local k, g = MIEN(x, z), rnd:NextNumber(0, 6.28) if k ~= "dong" and k ~= "tay" then k = "bac" end dem[k] += 1 n += 1
		if k == "bac" then local c = rnd:NextNumber(30, 44) local w = rnd:NextNumber(3, 5.5) P(f, V(w, c, w), CF(x, y + c / 2 - 2, z) * CFrame.Angles(rnd:NextNumber(-0.06, 0.06), g, 0.04), THAN, M.Wood)
			for s = -1, 1, 2 do local p = V(x, y + c * rnd:NextNumber(0.5, 0.75), z) THANH(f, p, p + V(math.cos(g + s) * 9, 11, math.sin(g + s) * 9), 1.8, 1.8, THAN, M.Wood, true) end
		elseif k == "dong" then local c = rnd:NextNumber(26, 32) local w = rnd:NextNumber(3.5, 6) P(f, V(w, c, w), CF(x, y + c / 2 - 2, z) * CFrame.Angles(0, g, 0), if n % 3 == 0 then REU else GO, M.Wood)
			P(f, V(rnd:NextNumber(20, 27), 6, rnd:NextNumber(16, 22)), CF(x, y + c - 2, z) * CFrame.Angles(0.1, g, 0.08), LA1, M.LeafyGrass, true) if n % 2 == 0 then P(f, V(15, 5, 13), CF(x + 3, y + c + 2.5, z) * CFrame.Angles(-0.1, g + 1, 0), LA2, M.LeafyGrass, true) end
		else local c = rnd:NextNumber(9, 26) local w = rnd:NextNumber(4, 7) P(f, V(w, c, w), CF(x, y + c / 2 - 2, z) * CFrame.Angles(rnd:NextNumber(-0.2, 0.2), g, 0.1), THAN, M.Basalt)
			if n % 4 == 0 then P(f, V(w * 0.5, 0.8, w + 0.3), CF(x, y + c * 0.4, z) * CFrame.Angles(0, g, 0.1), C3(255, 92, 28), M.Neon, true) end if n % 5 == 0 and dd > 20 then P(f, V(4, 4, 24), CF(x + 5, y + 1.6, z) * CFrame.Angles(0, g, 0), THAN, M.Wood) end end
	end end f.Parent = m if a % 3 == 0 then task.wait() end end
print("cây", n, "bắc", dem.bac, "đông", dem.dong, "tây", dem.tay)
