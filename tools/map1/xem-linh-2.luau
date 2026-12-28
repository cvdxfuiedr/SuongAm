-- Bày quái trong ServerStorage.Map1_Quai2 ra workspace.XemLinh cạnh hiệp sĩ, ráp khớp như MobView. Xem xong xóa workspace.XemLinh.
-- Map1:SetAttribute("XemCon", "VeBinhLe,KeNemVac,ChoTro") chọn con, "XemDang" = "Dung" | "Danh"
local cu = workspace:FindFirstChild("XemLinh") if cu then cu:Destroy() end local g = Instance.new("Folder") g.Name = "XemLinh" g.Parent = workspace local SS = game:GetService("ServerStorage")
local RINH = {cao=-0.7,Than={-26,-16,0},Dau={20,14,0},TayPhai={34,0,14},TayTrai={56,0,6},ChanTrai={28,0,0},ChanPhai={-24,0,0},VuKhi={-106,0,0}}
local VAC = {cao=-0.2,Than={-8,6,0},Dau={4,-6,0},TayPhai={62,0,4},TayTrai={24,0,-12},VuKhi={-22,0,0}}
local BUABO = {cao=-0.8,Than={-40,0,0},Dau={14,0,0},TayPhai={84,0,2},TayTrai={70,0,14},ChanTrai={36,0,0},ChanPhai={-24,0,0},VuKhi={-146,0,0}}
local LAO = {cao=-0.7,Than={-40,16,0},Dau={28,-10,0},TayPhai={98,0,0},TayTrai={-40,0,-20},ChanTrai={44,0,0},ChanPhai={-50,0,0},VuKhi={-148,0,0}}
local DANG = {VeBinhLe={Dung=RINH,Danh=LAO}, KeNemVac={Dung=VAC,Danh=BUABO}, CanhMoBua={Dung=VAC,Danh=BUABO},
	CanhMoKiem={Dung={Than={-4,-22,0},Dau={0,20,0},TayPhai={8,0,16},TayTrai={24,0,-14},ChanTrai={10,0,0},ChanPhai={-10,0,0},VuKhi={-120,0,0}},Danh=LAO},
	CanhMoDen={Dung={Than={-8,0,0},Dau={-6,0,0},TayPhai={52,0,12},TayTrai={14,0,-10},VuKhi={-44,0,0}},Danh={cao=-0.3,Than={-18,0,0},Dau={-4,0,0},TayPhai={100,0,6},TayTrai={60,0,-20},ChanTrai={18,0,0},ChanPhai={-14,0,0},VuKhi={-118,0,0}}},
	ChoTro={Dung={Dau={-4,0,0}},Danh={cao=0.9,Dau={24,0,0},ChanTT={74,0,0},ChanTP={66,0,0},ChanST={-66,0,0},ChanSP={-72,0,0},Duoi={30,0,0}}},
	CapChoXich={Dung={Than={-4,0,0},Dau={-6,0,0},Ham={-6,0,0},Duoi={24,0,0}},Danh={cao=-0.52,Than={11,-18,0},Dau={28,-22,12},Ham={-48,0,0},Duoi={-16,0,0},ChanTT={32,0,0},ChanTP={32,0,0},ChanST={32,0,0},ChanSP={32,0,0}}},
	QuaChanSat={Dung={CanhTrai={74,0,-80},CanhPhai={74,0,80},CanhTraiNgoai={0,34,0},CanhPhaiNgoai={0,-34,0}},Danh={cao=3,Than={-34,0,0},Dau={16,0,0},CanhTrai={0,16,-34},CanhPhai={0,-16,34},CanhTraiNgoai={0,10,22},CanhPhaiNgoai={0,-10,-22},ChanTrai={58,0,0},ChanPhai={48,0,0},Duoi={-14,0,0}}}}
local CHA = {Dau="Than",TayTrai="Than",TayPhai="Than",VuKhi="TayPhai",Ham="Dau",Duoi="Than",CanhTrai="Than",CanhPhai="Than",CanhTraiNgoai="CanhTrai",CanhPhaiNgoai="CanhPhai"} local THU2 = {ChanTT="Than",ChanTP="Than",ChanST="Than",ChanSP="Than"}
local function DAT(ten, dang, goc) local m, d = (SS.Map1_Quai2:FindFirstChild(ten) or SS[ten]):Clone(), DANG[ten][dang] local kh, w = {}, {} for _, bp in m:GetChildren() do kh[bp.Name] = CF(bp.Khop.Position) end local base = goc*CF(0,d.cao or 0,0)
	local function khung(t) if w[t] then return w[t] end local a, c = d[t] or {0,0,0}, CHA[t] or (ten == "ChoTro" and THU2[t]) w[t] = (c and khung(c)*kh[c]:ToObjectSpace(kh[t]) or base*kh[t])*G(a[1],a[2],a[3]) return w[t] end
	local lo, cao = 1e9, 0 for _, bp in m:GetChildren() do local t = bp.Name for _, p in bp:GetChildren() do if p.Name ~= "Khop" then p.CFrame = khung(t)*kh[t]:ToObjectSpace(p.CFrame) for i = 0, 7 do local q = goc:PointToObjectSpace((p.CFrame*CF(p.Size*V(i%2-0.5,i//2%2-0.5,i//4-0.5))).Position) lo, cao = math.min(lo,q.Y), math.max(cao,q.Y) end end end bp.Khop:Destroy() end
	m.Parent = g print(ten, dang, string.format("thấp %.1f cao %.1f", lo, cao)) end
local GT = game:GetService("ReplicatedStorage"):FindFirstChild("GiapThu") local function HS(cf) for _, p in GT:GetChildren() do local c = p:Clone() c.CFrame = cf*p:GetAttribute("Cho") c.Parent = g end end
local ds = (KHO:GetAttribute("XemCon") or "VeBinhLe,KeNemVac,ChoTro"):split(",") local X0 = CF(-2,0.45,408) local rong = KHO:GetAttribute("XemRong") or 7
for i, t in ds do local x = (i-(#ds+1)/2)*rong DAT(t, "Dung", X0*CF(x,0,0)) DAT(t, "Dung", X0*CF(x,0,26)*G(0,180,0)) DAT(t, "Danh", X0*CF(x,0,-26)*G(0,60,0)) end for _, q in {{0,0},{26,180}} do HS(X0*CF(-(#ds+1)/2*rong+1,0,q[1])*G(0,q[2],0)) end
