-- Kiểm mọi phần đã dựng bằng NB/VC: vật lơ lửng, vật đi xuyên qua được, khối chặn cắn vào nhau, khối đặt sai chỗ. Không sửa gì trong map
--   node tools/map1/dung.mjs XemMap1 kiem-vat
local PHAN = {"PhongAn","LoiOmThap","LangChay","DonCanh","MoDa","GoTreoCo","TraiVay","CauDanNuoc","CauSong","TruChuong","LaiBuon","NhaNguyen","TraiLinh","CoiXay","XuatPhat","ChoGhe","CayDa","TuongThanh","SanTap","NghiaDia","SanBoss1","SanBoss2","SanBoss3","SanBoss4","SanBoss5","ChuongLon"}
local moi = OverlapParams.new() moi.FilterType, moi.FilterDescendantsInstances = Enum.RaycastFilterType.Include, {KHO}
local ran = OverlapParams.new() ran.FilterType, ran.FilterDescendantsInstances, ran.RespectCanCollide = Enum.RaycastFilterType.Include, {KHO}, true
local function VT(p) return math.floor(p.X)..","..math.floor(p.Y)..","..math.floor(p.Z) end
local function IN(ten, b) local l, n = {}, 0 for k, v in b do n += v.n table.insert(l, {k, v}) end table.sort(l, function(a, c) return a[2].n > c[2].n end) print("  "..ten, n) for i = 1, math.min(#l, 9) do print("     ", l[i][1], l[i][2].n, "vd", l[i][2].vd) end end
local function GHI(b, k, p) b[k] = b[k] or {n=0,vd=VT(p)} b[k].n += 1 end
local mo = {} for _, p in KHO:GetDescendants() do if p:IsA("BasePart") and not p.CanQuery then p.CanQuery = true table.insert(mo, p) end end -- vật trang trí không dò được, mở tạm
-- lan từ các khối chạm đất ra khối chạm nhau; khối nhìn thấy mà không lan tới là lơ lửng
local toi, hang = {}, {} local function CAO2(p) local a, s = p.CFrame, p.Size return math.abs(a.XVector.Y)*s.X/2+math.abs(a.YVector.Y)*s.Y/2+math.abs(a.ZVector.Y)*s.Z/2 end
for _, p in KHO:GetDescendants() do if p:IsA("BasePart") and (p.Transparency < 1) and p.Position.Y-CAO2(p) < H(p.Position.X,p.Position.Z)+0.6 then toi[p] = true table.insert(hang, p) end end
local dau = 1 while dau <= #hang do local p = hang[dau] dau += 1 for _, e in W:GetPartBoundsInBox(p.CFrame, p.Size+V(0.4,0.4,0.4), moi) do if not toi[e] and e.Transparency < 1 then toi[e] = true table.insert(hang, e) end end if dau%1500 == 0 then task.wait() end end
for _, ten in PHAN do local m = KHO:FindFirstChild(ten) if m then print(ten) local lo, xuyen, can, sai, chim = {}, {}, {}, {}, {}
	for _, p in m:GetDescendants() do if p:IsA("BasePart") then local cx, cy, cz = p.CFrame:GetComponents() local a = p.CFrame local s = p.Size
		local hy = math.abs(a.XVector.Y)*s.X/2+math.abs(a.YVector.Y)*s.Y/2+math.abs(a.ZVector.Y)*s.Z/2 local day, dinh, dat = cy-hy, cy+hy, H(cx,cz)
		if p.Transparency < 1 then if p.CanCollide and p.Parent.Name ~= "Loi" then GHI(sai, "hình chặn người "..p.Name, p.Position) end
			if not toi[p] then GHI(lo, p.Name, p.Position) end
			if dinh < dat-0.2 then GHI(chim, p.Name, p.Position) end
			if day < dat+3 and dinh > dat+3 and math.min(s.X,s.Z) > 1.2 and #W:GetPartBoundsInBox(a, s, ran) == 0 then GHI(xuyen, p.Name, p.Position) end
		elseif p.CanCollide then if p.Parent.Name ~= "VaCham" and p.Parent.Name ~= "Loi" and p.Parent.Name ~= "Chan" then GHI(sai, "chặn ở "..p.Parent.Name, p.Position) end
			for _, e in W:GetPartBoundsInBox(a, Vector3.new(math.max(s.X-1.5,0.2),math.max(s.Y-1.5,0.2),math.max(s.Z-1.5,0.2)), ran) do if not e:IsDescendantOf(m) and e.Name ~= "BacNen" then GHI(can, e.Parent.Parent.Name.."/"..e.Parent.Name, p.Position) end end end end end
	IN("lơ lửng", lo) IN("chìm hẳn", chim) IN("đi xuyên được", xuyen) IN("cắn vào phần khác", can) IN("sai thư mục/va chạm", sai) end end
for _, p in mo do p.CanQuery = false end
