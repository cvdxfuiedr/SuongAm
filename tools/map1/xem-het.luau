-- Bày mọi boss và quái mới của Map 1 thành hai hàng có tên, phía bắc sân boss 6 (637, 800), quay mặt về bắc. Xem xong xóa workspace.XemLinh, đừng lưu.
local cu = workspace:FindFirstChild("XemLinh") if cu then cu:Destroy() end local g = Instance.new("Folder") g.Name = "XemLinh" g.Parent = workspace local SS = game:GetService("ServerStorage")
local DUNG, CHAME, HIENP = {}, {}, nil
do
--@chep xem-linh-2.luau | local RINH = | local function DAT(
for k, v in DANG do DUNG[k] = v.Dung end for k, v in CHA do CHAME[k] = v end DUNG.THU2 = THU2 end
do
--@chep xem-trum.luau | local D = { | local CHA =
for k, v in D do DUNG[k] = v.Dung end end
do
--@chep xem-trum-cuoi.luau | local HIEN = | local THU =
for i = 1, 3 do DUNG["LaoTuong" .. i] = DANG["Dung" .. i] end for k, v in CHA do CHAME[k] = v end HIENP = HIEN end
CHAME.Chuy = "TayPhai" DUNG.LinhDaoNgu = {TayPhai={28,0,8},TayTrai={30,0,-10},VuKhi={-78,0,0}} DUNG.XaThu = {TayPhai={38,0,0},TayTrai={50,0,14},VuKhi={-62,0,0}} DUNG.HiepSiSat = DUNG.LinhDaoNgu DUNG.LinhCanh = {TayPhai={118,0,-32},TayTrai={40,0,-10},VuKhi={-175,0,0}}
local DOI = {Choang=1,GiaoLung=1,Guom=1,Giao=1,GangTrai=1,GangPhai=1}
local function DAT(khuon, dang, nhan, goc)
	local m = SS:FindFirstChild(khuon) for _, f in {"Map1_Quai","Map1_Quai2","Map1_Trum"} do m = m or (SS:FindFirstChild(f) and SS[f]:FindFirstChild(khuon)) end if not m then print("THIẾU", khuon) return end
	m = m:Clone() local d, kh, w = DUNG[dang] or {}, {}, {}
	if d.pha then for _, bp in m:GetChildren() do if DOI[bp.Name] and not HIENP[d.pha][bp.Name] then bp:Destroy() end end end
	for _, bp in m:GetChildren() do kh[bp.Name] = CF((bp.Khop:GetAttribute("G") or bp.Khop.CFrame).Position) end
	local base = goc * CF(0, d.cao or 0, 0) local function khung(t) if w[t] then return w[t] end local a, c = d[t] or {0,0,0}, CHAME[t] or (khuon == "ChoTro" and DUNG.THU2[t]) if c and not kh[c] then c = nil end w[t] = (c and khung(c) * kh[c]:ToObjectSpace(kh[t]) or base * kh[t]) * G(a[1], a[2], a[3]) return w[t] end
	local cao = 0 for _, bp in m:GetChildren() do local t = bp.Name for _, p in bp:GetChildren() do if p.Name ~= "Khop" and p:IsA("BasePart") then p.CFrame = khung(t) * kh[t]:ToObjectSpace(p.CFrame) cao = math.max(cao, goc:PointToObjectSpace(p.Position).Y + p.Size.Magnitude * 0.3) end end bp.Khop:Destroy() end
	m.Name = nhan m.Parent = g local c = Instance.new("Part") c.Anchored, c.CanCollide, c.Transparency, c.Size, c.CFrame, c.Parent = true, false, 1, V(1,1,1), goc * CF(0, cao + 1.5, 0), g
	local b = Instance.new("BillboardGui") b.Size, b.AlwaysOnTop, b.Adornee, b.MaxDistance, b.Parent = UDim2.fromScale(9, 1.3), true, c, 220, c local l = Instance.new("TextLabel") l.Size, l.BackgroundTransparency, l.TextColor3, l.TextStrokeTransparency, l.TextScaled, l.Font, l.Text, l.Parent = UDim2.fromScale(1, 1), 1, C3(255, 236, 200), 0, true, Enum.Font.GothamBold, nhan, b end
local X0 = CF(637, 0.45, 800)
for i, q in {{"KeGacChuong","KeGacChuong","Kẻ Gác Chuông"},{"VuaGiaSat","VuaGiaSat","Vua Giáp Sắt"},{"KySiGiao","KySiGiao","Kỵ Sĩ Giáo"},{"CapChoXich","CapChoXich","Cặp Chó Xích"},{"LaoTuong","LaoTuong1","Lão Tướng, pha 1"},{"LaoTuong","LaoTuong2","Lão Tướng, pha 2"},{"LaoTuong","LaoTuong3","Lão Tướng, pha 3"}} do DAT(q[1], q[2], q[3], X0 * CF((4 - i) * 17, 0, 16)) end
for i, q in {{"LinhCanh","Lính Canh"},{"LinhDaoNgu","Lính Đào Ngũ"},{"XaThu","Xạ Thủ"},{"HiepSiSat","Hiệp Sĩ Sắt"},{"VeBinhLe","Vệ Binh Lê"},{"KeNemVac","Kẻ Ném Vạc"},{"ChoTro","Chó Tro"},{"CanhMoBua","Canh Mộ Búa"},{"CanhMoKiem","Canh Mộ Kiếm"},{"CanhMoDen","Canh Mộ Đèn"},{"QuaChanSat","Quạ Chân Sắt"}} do DAT(q[1], q[1], q[2], X0 * (if i <= 8 then CF(68 - i * 17 + 8.5, 0, -12) else CF(({26, -26, -44})[i - 8], 0, -30))) end
local GT = game:GetService("ReplicatedStorage"):FindFirstChild("GiapThu") if GT then for _, p in GT:GetChildren() do local c = p:Clone() c.CFrame = X0 * CF(0, 0, -26) * p:GetAttribute("Cho") c.Parent = g end end
for i = -2, 2 do for _, q in {{-32, 9, 34}, {-2, 16, 40}} do local c = Instance.new("Part") c.Anchored, c.CanCollide, c.Transparency, c.Size, c.CFrame, c.Parent = true, false, 1, V(1,1,1), X0 * CF(i * 25, q[2], q[1]), g local e = Instance.new("PointLight") e.Range, e.Brightness, e.Color, e.Parent = q[3], 0.7, C3(255, 238, 214), c end end
workspace.CurrentCamera.CFrame = CFrame.lookAt(V(637, 20, 742), V(637, 6, 812)) print("đã bày", #g:GetChildren())
