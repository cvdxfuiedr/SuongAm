-- tấm cát của bốn phường. Mỗi phường một lưới tấm đá cát dày 8, nằm khuất dưới đáy hố lúc lộ, dâng lên ngang mặt cát lúc vùi. Nhà, tháp, tượng đứng yên.
-- Thuộc tính của Map5/CatVui/<số phường>: DinhLo, DinhVui (cao mặt tấm), Vui (đang vùi). Đổi trạng thái bằng doi-cat.luau
local cha, n = MOI("CatVui"), 0 local O = 128
for i, p in BC.phuong do local a, b, c, d = 1e9, -1e9, 1e9, -1e9 for _, q in p.vien do a, b, c, d = math.min(a, q[1]), math.max(b, q[1]), math.min(c, q[2]), math.max(d, q[2]) end a, b, c, d = a - 6, b + 6, c - 6, d + 6
	local m = Instance.new("Model") m.Name = tostring(i - 1) m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent local lo = p.cao - (if p.kenh then p.kenh.sau else 0) - 2 local vui = i > 2 m:SetAttribute("DinhLo", lo) m:SetAttribute("DinhVui", -0.5) m:SetAttribute("Vui", vui)
	local nx, nz = math.ceil((b - a) / O), math.ceil((d - c) / O) local sx, sz = (b - a) / nx, (d - c) / nz
	for e = 0, nx - 1 do for f = 0, nz - 1 do local t = Instance.new("Part") t.Name, t.Anchored, t.Size, t.Color, t.Material, t.CanTouch = "CatVui", true, V(sx, 8, sz), C3(176, 146, 104), M.Sand, false t.TopSurface, t.BottomSurface = 0, 0 t.CFrame = CF(a + (e + 0.5) * sx, (if vui then -0.5 else lo) - 4, c + (f + 0.5) * sz) t.Parent = m n += 1 end end m.Parent = cha end
cha.Parent = KHO for i = 0, 3 do local v = KHO:FindFirstChild("vui" .. i) if v then for _, p in v:GetDescendants() do if p:IsA("BasePart") then local h = KHO.CatVui[tostring(i)]:GetAttribute("Vui") p.Transparency = if h then 0 else 1 p.CanCollide, p.CanQuery = h, h end end end end print("tấm cát", n)
