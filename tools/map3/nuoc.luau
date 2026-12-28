-- mặt nước. Code nước chỉ đổi độ cao bốn tấm MatNuoc1..4 cùng lúc (docs/map3-mat-bang.md, mục Quy ước); lớp sâu, vân sóng, bọt bờ, vật nổi tự chạy theo nhờ script NuocDep ở máy khách
--@nap kho.luau
local CS = game:GetService("CollectionService") NG = Random.new(77)
local m = MOI("Nuoc", "Model") m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
local i = 0 for _, x in {-900, 900} do for _, z in {-900, 900} do i += 1 local p = P(m, V(1800, 1, 1800), CF(x, NUOC.cao - 0.5, z), C3(22, 38, 37), M.SmoothPlastic, true) p.Name, p.Transparency, p.Reflectance, p.CastShadow = "MatNuoc" .. i, 0.28, 0.06, false CS:AddTag(p, "Map3_MatNuoc")
	for q = 0, 1 do local t = Instance.new("Texture") t.Name = "Song" .. q t.Texture, t.Face, t.StudsPerTileU, t.StudsPerTileV, t.Transparency, t.Color3 = "rbxasset://textures/water/normal_0" .. (q * 6 + 1) .. ".dds", Enum.NormalId.Top, 46 + q * 41, 46 + q * 41, 0.84, C3(140, 92, 128) t.Parent = p end end end
m.Parent = KHO local pk = MOI("NuocTrangTri", "Model") pk.Parent = KHO -- bọt bờ, vật nổi: để riêng, thư mục Nuoc chỉ có đúng bốn tấm mặt nước
-- viền bọt: dò nơi mặt đất cắt mực nước trên lưới 10 stud, đặt dải mỏng. Đồ chỉ để nhìn, không chặn gì
local function VIEN(ten, muc, B, toiDa) local f = Instance.new("Model") f.Name = ten local n = 0 local N = 3400 // B local truoc = {}
	for a = 0, N do local hang = {} for b = 0, N do local x, z = -1700 + a * B, -1700 + b * B hang[b] = if x * x + z * z < 1640 ^ 2 then H(x, z) - muc else 99 end
		if a > 0 then for b = 0, N - 1 do local h = {truoc[b], hang[b], hang[b + 1], truoc[b + 1]} local d = {} local x0, z0 = -1700 + (a - 1) * B, -1700 + b * B local g = {{0, 0}, {1, 0}, {1, 1}, {0, 1}} for k = 1, 4 do local u, v = h[k], h[k % 4 + 1] if (u > 0) ~= (v > 0) then local t = u / (u - v) local p, q = g[k], g[k % 4 + 1] d[#d + 1] = V(x0 + (p[1] + (q[1] - p[1]) * t) * B, muc + 0.05, z0 + (p[2] + (q[2] - p[2]) * t) * B) end end
			if #d == 2 and (d[1] - d[2]).Magnitude > 1.5 and n < toiDa then n += 1 local w = R(0.9, 2.2) local p = P(f, V(w, 0.12, (d[1] - d[2]).Magnitude + 1.2), CFrame.lookAt((d[1] + d[2]) / 2, d[2]) * CFrame.Angles(0, R(-0.12, 0.12), 0), C3(104, 114, 104), M.SmoothPlastic, true) p.CastShadow, p.Transparency, p.Name = false, R(0.68, 0.86), "Bot" end end end truoc = hang if a % 40 == 0 then task.wait() end end f.Parent = pk return n end
local n1, n2 = VIEN("BotCao", NUOC.cao, 10, 2500), VIEN("BotThap", NUOC.thap, 14, 2500)
-- vật nổi lúc nước cao: lá sen, ván, thùng; tránh cầu
KHUON("lasen", function(k) for j = 0, 6 do local g = j * 2.4 local r = R(1.2, 2.6) local x, z = cos(g) * j * 1.3, sin(g) * j * 1.3 DATME(k, "mu2", CF(x, 0, z) * CFrame.Angles(0, j, 0), V(r / 5, 0.016, r / 5), if j % 3 == 0 then C3(84, 84, 54) else C3(58, 70, 46), SL) end TH(k, "deu", V(1, 0, 1), V(1.6, 1.8, 1), 0.12, RE2, SL) DATME(k, "nhon", CF(1.6, 1.6, 1), V(0.12, 0.13, 0.12), C3(112, 84, 88), SL) end)
KHUON("vannoi", function(k) for j = 0, 3 do HO(k, 1.5, 0.4, R(5, 9), j * 1.8 - 2.7, 0.1, R(-1, 1), GO(j), WD, 0, R(-9, 9), 0) end DATME(k, "deu2", CF(4.6, 0.3, 2) * CFrame.Angles(pi / 2, 0, 0.5), V(0.26, 0.34, 0.26), GO(1), WD) end)
local f = Instance.new("Model") f.Name = "NoiCao" local CAU = {} for _, d in BC.duong do if d.cau then CAU[#CAU + 1] = {V(d.diem[1][1], 0, d.diem[1][2]), V(d.diem[2][1], 0, d.diem[2][2]), d.rong / 2} end end
local dat = 0 for _ = 1, 4000 do if dat >= 130 then break end local x, z = R(-1500, 1650), R(-1500, 1300) if H(x, z) > -20 or (x - BC.nhaTho.x) ^ 2 + (z - BC.nhaTho.z) ^ 2 < 170 ^ 2 then continue end local xa = 1e9 for _, c in CAU do local u, p = c[2] - c[1], V(x, 0, z) local t = math.clamp((p - c[1]):Dot(u) / u:Dot(u), 0, 1) xa = math.min(xa, (p - c[1] - u * t).Magnitude - c[3]) end if xa < 9 then continue end dat += 1 DAT(f, if dat % 4 == 0 then "vannoi" else "lasen", QUAY(x, NUOC.cao + 0.06, z, R(0, 6)), R(0.8, 1.5), true) end f.Parent = pk
-- script ở máy khách
local NGUON = [==[
-- Làm đẹp mặt nước Map 3, chỉ ở máy khách: đọc độ cao Map3.Nuoc.MatNuoc1 rồi lo lớp sâu, vân sóng trôi, bọt bờ, vật nổi, và cảnh khi máy quay ở dưới nước. Không đụng luật chơi
local W, L, RS = workspace, game:GetService("Lighting"), game:GetService("RunService") local kho = W:WaitForChild("Map3"):WaitForChild("Nuoc") local mat = {} for i = 1, 4 do mat[i] = kho:WaitForChild("MatNuoc" .. i) end local phu = W.Map3:WaitForChild("NuocTrangTri")
local CAO, THAP = %d, %d local sau = {} for i, p in mat do local q = Instance.new("Part") q.Name, q.Anchored, q.CanCollide, q.CanQuery, q.CanTouch, q.CastShadow, q.Material, q.Color, q.Transparency, q.Size = "NuocSau", true, false, false, false, false, Enum.Material.SmoothPlastic, Color3.fromRGB(20, 33, 33), 0.42, Vector3.new(1800, 0.2, 1800) q.Position = p.Position - Vector3.new(0, 6, 0) q.Parent = W sau[i] = q end
local cc = Instance.new("ColorCorrectionEffect") cc.Name, cc.Enabled, cc.TintColor, cc.Brightness, cc.Contrast, cc.Saturation, cc.Parent = "DuoiNuoc", false, Color3.fromRGB(120, 160, 150), -0.06, -0.08, -0.2, L local mo = Instance.new("BlurEffect") mo.Name, mo.Size, mo.Enabled, mo.Parent = "MoDuoiNuoc", 5, false, L
local NHOM, goc = {BotCao = CAO, NoiCao = CAO, BotThap = THAP}, {} local hien = {}
local function AP(p, on) if p:IsA("BasePart") then if not goc[p] then goc[p] = p.Transparency end p.Transparency = if on then goc[p] else 1 end end
for ten, muc in NHOM do local f = phu:WaitForChild(ten) f.DescendantAdded:Connect(function(p) AP(p, hien[ten]) end) f.DescendantRemoving:Connect(function(p) goc[p] = nil end) end
local cu = 0 RS.Heartbeat:Connect(function(dt) local y, t = mat[1].Position.Y + 0.5, os.clock() local c = W.CurrentCamera.CFrame.Position
	local duoi = c.Y < y - 0.1 and y > THAP + 2 if cc.Enabled ~= duoi then cc.Enabled, mo.Enabled = duoi, duoi end
	cu += dt if cu < 0.05 then return end cu = 0
	for i, p in mat do local a, b = p:FindFirstChild("Song0"), p:FindFirstChild("Song1") if a then a.OffsetStudsU, a.OffsetStudsV = t * 1.3 %% 46, t * 0.7 %% 46 end if b then b.OffsetStudsU, b.OffsetStudsV = -t * 0.9 %% 87, t * 1.1 %% 87 end local s = Vector3.new(p.Position.X, y - 6, p.Position.Z) if (sau[i].Position - s).Magnitude > 0.02 then sau[i].Position = s end end
	for ten, muc in NHOM do local on = math.abs(y - muc) < 0.4 if hien[ten] ~= on then hien[ten] = on for _, p in phu[ten]:GetDescendants() do AP(p, on) end end end end)
]==]
local sp = game:GetService("StarterPlayer").StarterPlayerScripts local cu = sp:FindFirstChild("NuocDep") if cu then cu:Destroy() end local s = Instance.new("LocalScript") s.Name, s.Source, s.Parent = "NuocDep", NGUON:format(NUOC.cao, NUOC.thap), sp
print("mặt nước", i, "tấm, mực", NUOC.cao, "| bọt bờ cao", n1, "thấp", n2, "| vật nổi", dat)
