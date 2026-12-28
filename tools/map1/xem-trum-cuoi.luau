-- Bày Lão Tướng (ServerStorage.LaoTuong) ra workspace.XemLinh, ráp khớp như BossView. Xem xong xóa workspace.XemLinh.
-- Map1:SetAttribute("XemTrum", "hang" | "don" | "san"): ba pha trước và sau | dáng đánh | trên sân. Bảng DANG dưới đây là đề xuất dáng cho Poses.luau
local cu = workspace:FindFirstChild("XemLinh") if cu then cu:Destroy() end local g = Instance.new("Folder") g.Name = "XemLinh" g.Parent = workspace local SS = game:GetService("ServerStorage")
local HIEN = {{Guom=1,GiaoLung=1,Choang=1},{Giao=1,Choang=1},{GangTrai=1,GangPhai=1}} -- bộ phận thay đổi: hiện ở pha nào
local DANG = {
	Dung1 = {pha=1,Than={-3,-16,0},Dau={0,14,0},TayPhai={14,0,12},TayTrai={16,0,-12},ChanTrai={8,0,0},ChanPhai={-8,0,0},Guom={-128,0,0}},
	Gio1 = {pha=1,cao=-0.1,Than={14,-14,0},Dau={-10,10,0},TayPhai={168,0,-6},TayTrai={150,0,24},ChanTrai={20,0,0},ChanPhai={-20,0,0},Guom={-128,0,0}},
	Bo1 = {pha=1,cao=-0.5,Than={-26,12,0},Dau={12,-8,0},TayPhai={78,0,-4},TayTrai={60,0,20},ChanTrai={36,0,0},ChanPhai={-34,0,0},Guom={-150,0,0}},
	Do1 = {pha=1,cao=-0.3,Than={-6,20,0},Dau={4,-16,0},TayPhai={82,0,-34},TayTrai={84,0,30},ChanTrai={22,0,0},ChanPhai={-24,0,0},Guom={-82,0,58}},
	Dung2 = {pha=2,cao=-0.2,Than={-6,-40,0},Dau={2,36,0},TayPhai={26,0,18},TayTrai={58,0,-6},ChanTrai={20,0,0},ChanPhai={-20,0,0},Giao={-104,0,0}},
	Dam2 = {pha=2,cao=-0.6,Than={-28,24,0},Dau={18,-18,0},TayPhai={92,0,-8},TayTrai={-36,0,-22},ChanTrai={42,0,0},ChanPhai={-44,0,0},Giao={-158,0,0}},
	Dung3 = {pha=3,cao=-0.4,Than={-14,-18,0},Dau={8,14,0},TayPhai={64,0,26},TayTrai={78,0,-22},ChanTrai={26,0,-6},ChanPhai={-24,0,6}},
	Vat3 = {pha=3,cao=-0.7,Than={-34,0,0},Dau={24,0,0},TayPhai={96,0,-16},TayTrai={96,0,16},ChanTrai={34,0,-8},ChanPhai={-30,0,8}},
	Nga = {pha=3,cao=-2.7,Than={-80,0,6},Dau={-16,0,0},TayPhai={130,0,26},TayTrai={124,0,-30},ChanTrai={-72,0,0},ChanPhai={-78,0,0}}}
local CHA = {Dau="Than",TayTrai="Than",TayPhai="Than",Choang="Than",GiaoLung="Than",Guom="TayPhai",Giao="TayPhai",GangTrai="TayTrai",GangPhai="TayPhai"}
local THU = {"Than","Dau","TayTrai","TayPhai","ChanTrai","ChanPhai","Choang","GiaoLung","Guom","Giao","GangTrai","GangPhai"} local DOI = {Choang=1,GiaoLung=1,Guom=1,Giao=1,GangTrai=1,GangPhai=1}
local function DAT(dang, goc) local m, d = SS.LaoTuong:Clone(), DANG[dang] local kh, w = {}, {} for _, bp in m:GetChildren() do kh[bp.Name] = CF(bp.Khop.Position) end local base = goc*CF(0,d.cao or 0,0)
	local lo, xa, cao = 1e9, 0, 0 for _, t in THU do local bp = m[t] if DOI[t] and not HIEN[d.pha][t] then bp:Destroy() continue end local a, c = d[t] or {0,0,0}, CHA[t] w[t] = (c and w[c]*kh[c]:ToObjectSpace(kh[t]) or base*kh[t])*G(a[1],a[2],a[3])
		for _, p in bp:GetChildren() do if p.Name ~= "Khop" then p.CFrame = w[t]*kh[t]:ToObjectSpace(p.CFrame) for i = 0, 7 do local q = goc:PointToObjectSpace((p.CFrame*CF(p.Size*V(i%2-0.5,i//2%2-0.5,i//4-0.5))).Position) lo, cao = math.min(lo,q.Y), math.max(cao,q.Y) if t == "Guom" or t == "Giao" or t:find("^Gang") then xa = math.max(xa,-q.Z) end end end end bp.Khop:Destroy() end
	m.Parent = g print(dang, string.format("thấp %.1f cao %.1f vươn trước %.1f", lo, cao, xa)) end
local GT = game:GetService("ReplicatedStorage"):FindFirstChild("GiapThu") local function HS(cf) for _, p in GT:GetChildren() do local c = p:Clone() c.CFrame = cf*p:GetAttribute("Cho") c.Parent = g end end
local kieu, X0 = KHO:GetAttribute("XemTrum") or "hang", CF(-2,0.45,408)
if kieu == "hang" then for i = 1, 3 do local x = (i-2)*9 DAT("Dung"..i, X0*CF(x,0,0)) DAT("Dung"..i, X0*CF(x,0,24)*G(0,180,0)) end HS(X0*CF(-4.5,0,-1)) HS(X0*CF(-4.5,0,24)*G(0,180,0))
elseif kieu == "don" then for i, d in {"Gio1","Bo1","Do1","Dam2","Vat3","Nga"} do DAT(d, X0*CF((i-3.5)*10,0,0)*G(0,150,0)) end
else local s = KHO:GetAttribute("XemSan") or V(0,0.45,408) DAT("Dung1", CF(s)*G(0,180,0)) HS(CF(s+V(-3,0,14))) end
