-- Xếp lính trong ServerStorage.Map1_Quai ra xem ở thế đứng trong game, cạnh hiệp sĩ người chơi. Xem xong chạy lại với Map1:SetAttribute("XemLinh", "tat") hoặc xóa workspace.XemLinh
local cu = workspace:FindFirstChild("XemLinh") if cu then cu:Destroy() end local g = Instance.new("Folder") g.Name = "XemLinh"
do local t = workspace:FindFirstChild("ThuCQ") if t then t:Destroy() end end
local cho = KHO:GetAttribute("XemLinhCho") or V(-2,0.45,408) if KHO:GetAttribute("XemLinh") ~= "tat" then
local DANG = {LinhDaoNgu={TayPhai={28,0,8},TayTrai={30,0,-10},VuKhi={-78,0,0}}, XaThu={TayPhai={38,0,0},TayTrai={50,0,14},VuKhi={-62,0,0}}, HiepSiSat={TayPhai={28,0,8},TayTrai={30,0,-10},VuKhi={-78,0,0}}}
local CHA = {VuKhi="TayPhai"} DANG.LinhCanh = {TayPhai={118,0,-32},TayTrai={40,0,-10},VuKhi={-175,0,0}} DANG.LinhCanh2 = DANG.LinhDaoNgu local TEN = {"LinhDaoNgu","XaThu","HiepSiSat","LinhCanh"} local SS = game:GetService("ServerStorage")
local GT = game:GetService("ReplicatedStorage"):FindFirstChild("GiapThu") local function HS(cf) for _, p in GT:GetChildren() do local c = p:Clone() c.CFrame = cf*p:GetAttribute("Cho") c.Parent = g end end
for i, ten in TEN do for luot = 0, 1 do local m = (SS.Map1_Quai:FindFirstChild(ten) or SS[ten]):Clone() local d = luot == 1 and DANG[ten.."2"] or DANG[ten] local goc = CF(cho)*CF((i-2)*5.4,0,luot*9)*G(0,luot*180+(i-2)*-8,0)
	for _, bp in m:GetChildren() do local function doi(t) local k = m[t].Khop:GetAttribute("G") or m[t].Khop.CFrame local a = d[t] or {0,0,0} return CF(k.Position)*G(a[1],a[2],a[3])*CF(k.Position):Inverse() end local X = doi(bp.Name) if CHA[bp.Name] then X = doi(CHA[bp.Name])*X end bp:SetAttribute("X", X) end
	for _, bp in m:GetChildren() do local X = bp:GetAttribute("X") for _, p in bp:GetChildren() do if p.Name ~= "Khop" then p.CFrame = goc*X*p.CFrame end end end for _, bp in m:GetChildren() do bp.Khop:Destroy() end m.Parent = g end end
if GT then HS(CF(cho)*CF(-11,0,0)*G(0,16,0)) HS(CF(cho)*CF(-11,0,9)*G(0,180,0)) end g.Parent = workspace end
