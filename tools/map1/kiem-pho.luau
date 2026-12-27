-- Kiểm khu trong thành sau khi dựng: node tools/map1/dung.mjs XemMap1 kiem-pho     Không sửa gì trong map
local q = OverlapParams.new() q.FilterType, q.FilterDescendantsInstances, q.RespectCanCollide = Enum.RaycastFilterType.Include, {KHO}, true
-- 1. dọc mọi đường trong thành: lòng đường (giữa ± nửa rộng trừ 1) có khối chặn cao trên 1,6 không
local loi, oxet, tenloi = 0, 0, {}
for _, d in BC.duong do if not d.doc and (d.ten:find("^Phố ") or d.ten:find("^Lối qua") or d.ten:find("xác tháp")) then for i = 1, #d.diem-1 do local a, b = V(d.diem[i][1],0,d.diem[i][2]), V(d.diem[i+1][1],0,d.diem[i+1][2]) local L = (b-a).Magnitude local B = CFrame.lookAt(a,b)
	for t = 2, L-2, 4 do oxet += 1 for _, p in W:GetPartBoundsInBox(B*CF(0,5.2,-t), V(d.rong-2,7,4), q) do loi += 1 local k = d.ten.." vướng "..p.Parent.Parent.Name.."/"..p.Name.." tại "..math.floor(p.Position.X)..","..math.floor(p.Position.Z) tenloi[k] = (tenloi[k] or 0)+1 end end end end end
print("đường trong thành: ô xét", oxet, "ô vướng", loi) for k, n in tenloi do print("   ", k, n) end
-- 2. vòng trống quanh trại, lái buôn, rương, boss nhỏ
local RR = {Trai=28, LaiBuon=10, Ruong=6, TruChuong=9, BossNho=22} for _, d in BC.diem do local r = RR[d.loai] if r and math.sqrt(d.x^2+d.z^2) < 470 and not (d.x > 200 and d.z < -150) and not (d.x < -200 and d.z < -180) then local y = d.cao > 100 and 199 or d.cao > 30 and 39 or 0
	local n, ch, ai = 0, 0, {} for x = -r, r, 3 do for z = -r, r, 3 do if x*x+z*z <= r*r then n += 1 local l = W:GetPartBoundsInBox(CF(d.x+x,y+7,d.z+z), V(3,7,3), q) if #l > 0 then ch += 1 ai[l[1].Parent.Parent.Name] = true end end end end local s = "" for k in ai do s ..= k.." " end if ch > 0 then print(d.ten, "trống %", math.floor((1-ch/n)*100), s) end end end
-- 3. chân nhà có chạm đất, có bị nhà khác cắn vào không
local P0s = KHO:FindFirstChild("Pho") if P0s then local nha, can, ho = {}, 0, 0 for _, p in P0s.VaCham:GetChildren() do if p.Size.Y > 12 and p.Size.X > 15 then table.insert(nha, p) end end
	local qn = OverlapParams.new() qn.FilterType, qn.FilterDescendantsInstances = Enum.RaycastFilterType.Include, {KHO.Pho.VaCham, KHO:FindFirstChild("Cong") and KHO.Cong.Loi or KHO.Pho.VaCham, KHO.PhoCong.VaCham, KHO.Thap.VaCham}
	for _, p in nha do for _, e in W:GetPartBoundsInBox(p.CFrame, p.Size-V(1.4,1,1.4), qn) do if e ~= p then can += 1 print("cắn nhau", p.Position, e.Parent.Parent.Name, e.Position, e.Size) end end
		for sx = -1, 1, 2 do for sz = -1, 1, 2 do local c = (p.CFrame*CF(sx*p.Size.X*0.45,0,sz*p.Size.Z*0.45)).Position if math.abs(H(c.X,c.Z)) > 0.6 then ho += 1 end end end end print("nhà", #nha, "cắn nhau", can, "góc lệch đất", ho) end
-- 4. lên nóc tháp: dò từng bước theo sáu vế thang, mỗi điểm phải có mặt đứng và khoảng trống trên đầu
do local rp = RaycastParams.new() rp.FilterType, rp.FilterDescendantsInstances, rp.RespectCanCollide = Enum.RaycastFilterType.Include, {KHO}, true local hong, n, truoc = 0, 0, nil
	local GOCT = {{-1,1},{-1,-1},{1,-1},{1,1}} for v = 0, 5 do local a, b = GOCT[v%4+1], GOCT[(v+1)%4+1] for t = 0, 1, 0.02 do local x, z = (a[1]+(b[1]-a[1])*t)*29, -32+(a[2]+(b[2]-a[2])*t)*29 local y = 42+v*26+math.clamp((t*58-5)/48,0,1)*26 local r = W:Raycast(V(x,y+4,z), V(0,-7,0), rp) n += 1
		local vuong = r and #W:GetPartBoundsInBox(CF(r.Position+V(0,3.9,0)), V(3,5,3), q) or 9 if not r or vuong > 0 or (truoc and math.abs(r.Position.Y-truoc) > 2) then hong += 1 if hong < 8 then local e = r and W:GetPartBoundsInBox(CF(r.Position+V(0,3.9,0)), V(3,5,3), q)[1] print("thang hỏng vế", v+1, "t", math.floor(t*100)/100, r and r.Position or "hẫng", e and e.Position, e and e.Size) end end truoc = r and r.Position.Y end end print("thang lên nóc: điểm", n, "hỏng", hong) end
-- 5. khối ghép hỏng, khối nhìn thấy mà chặn người
local s1, s2 = 0, 0 for _, m in {"Pho","Thap","ThapXa"} do local k = KHO:FindFirstChild(m) if k then for _, p in k:GetDescendants() do if p:IsA("BasePart") then if p.Transparency < 1 and p.CanCollide then s1 += 1 end if p.Transparency >= 1 and p.CanCollide and p.Parent.Name ~= "VaCham" then s2 += 1 end end end end end print("khối hình mà chặn người", s1, "khối chặn sai thư mục", s2)
