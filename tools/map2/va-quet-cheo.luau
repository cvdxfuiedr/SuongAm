-- Vá sau lần quét chéo mà không trồng lại rừng: thay hộp chặn của cây, gốc than, đá, gốc cụt bằng khối chặn đúng hình; thêm dây cho lồng đèn cột.
--   node tools/map2/dung.mjs XemMap2 dat-lai,va-quet-cheo,vien        Chạy lại bao nhiêu lần cũng được
--@nap ve-chung.luau
--@nap khuon-do.luau
--@chep rung.luau | local LA1, LA2 | task.wait()
local xet, thay, lech, la = 0, 0, 0, {}
-- từ khối hình p suy ra khung đặt và tỉ lệ của cả vật
local function KHUNGCUA(p) local k = KH[p.Name] if not k then return end for _, x in k.ds do if x[1].Material == p.Material then local tl = p.Size.X / x[3].X if math.abs(p.Size.Y / x[3].Y - tl) < 0.01 and math.abs(p.Size.Z / x[3].Z - tl) < 0.01 then return p.CFrame * (CF(x[2].Position * tl) * x[2].Rotation):Inverse(), tl, k end end end end
for _, f in KHO.Rung:GetChildren() do local ds, cu = f:GetChildren(), {} local truoc, khung, tl, k -- trong mỗi thư mục, một vật = các khối hình cùng tên rồi tới các khối Chan của nó
	for _, p in ds do if p.Name == "Chan" then cu[#cu + 1] = p continue end
		local c, t, q = KHUNGCUA(p) if not c then la[p.Name] = (la[p.Name] or 0) + 1 continue end if not q.hinh then continue end
		if truoc == p.Name and khung and (c.Position - khung.Position).Magnitude < 0.05 then continue end truoc, khung, tl, k = p.Name, c, t, q xet += 1
		local x = k.hinh local n = x[1]:Clone() n.Size, n.CFrame = x[3] * tl, c * CF(x[2].Position * tl) * x[2].Rotation n:SetAttribute("Moi", true) n.Parent = f thay += 1 end
	for _, p in cu do p:Destroy() end end
for _, p in KHO.Rung:GetDescendants() do if p.Name == "Chan" then p:SetAttribute("Moi", nil) end end
local s = "" for t, n in la do s ..= t .. " " .. n .. "  " end print("vật có khối chặn", xet, "khối chặn mới", thay, "| tên không có khuôn:", s)
-- đèn cột: thay khối sắt cũ bằng khối có thêm dây
local den, sai, sat = 0, 0, nil for _, x in KH.den.ds do if x[1].Material == Enum.Material.Metal then sat = x end end
for _, p in KHO:GetDescendants() do if p.Name == "den" and p:IsA("BasePart") and p.Material == Enum.Material.Metal then
	local go for _, q in p.Parent:GetChildren() do if q.Name == "den" and q.Material == CB and (q.Position - p.Position).Magnitude < 8 * q.Size.Y / 10 then local c, tl = KHUNGCUA(q) if c and (not go or (q.Position - p.Position).Magnitude < go[3]) then go = {c, tl, (q.Position - p.Position).Magnitude} end end end
	if not go then sai += 1 continue end local n = sat[1]:Clone() n.CastShadow = p.CastShadow n.Size, n.CFrame = sat[3] * go[2], go[1] * CF(sat[2].Position * go[2]) * sat[2].Rotation n.Parent = p.Parent if (n.Position - p.Position).Magnitude > 1.2 * go[2] then lech += 1 end p:Destroy() den += 1 end end
print("đèn cột", den, "không tìm được cột", sai, "lệch chỗ", lech)
