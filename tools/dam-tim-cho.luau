-- Dò chỗ đặt rương, trụ chuông, chỗ đứng của lái buôn trên Map 3 thật. Chạy ở chế độ Edit trong place có workspace.Map3; in ra JSON để lưu vào tools/dam-moc-them.json.
-- Cần biến BC = bảng bo-cuc.json (nối vào đầu file trước khi chạy).
local W = workspace
local map = W.Map3
local ray, over = RaycastParams.new(), OverlapParams.new()
for _, q in { ray, over } do q.FilterType, q.RespectCanCollide = Enum.RaycastFilterType.Include, true end
ray.FilterDescendantsInstances, ray.IgnoreWater = { W.Terrain, map }, true
over.FilterDescendantsInstances = { map }
local V = Vector3.new
local function dat(x, z, y) local h = W:Raycast(V(x, y + 6, z), V(0, -14, 0), ray) return h and h.Position.Y, h and h.Normal.Y end
local lay = {} -- chỗ đã dùng
-- chỗ trống rộng r, cao 7, sàn phẳng, gần (x, z), cùng tầng y. le: né tâm chừng này
local function cho(x, z, y, r, xa, le)
	for d = le or 0, xa, 3 do
		for k = 0, d == 0 and 0 or 15 do
			local a = k * math.pi / 8 + d
			local u, w = x + math.cos(a) * d, z + math.sin(a) * d
			local h, n = dat(u, w, y)
			if not h or math.abs(h - y) > 2.5 or n < 0.95 then continue end
			local ok = #W:GetPartBoundsInBox(CFrame.new(u, h + 4, w), V(r * 2, 7, r * 2), over) == 0
			for i = 0, 7 do
				local b = i * math.pi / 4
				local q = ok and dat(u + math.cos(b) * r, w + math.sin(b) * r, h)
				ok = ok and q ~= nil and math.abs(q - h) < 0.9
			end
			for _, l in lay do ok = ok and (l - V(u, h, w)).Magnitude > 9 end
			if ok then return u, h, w end
		end
	end
	return nil
end
-- hướng thoáng nhất (độ), mặt trước là -Z
local function thoang(x, y, z)
	local best, yaw = -1, 0
	for i = 0, 15 do
		local free = 0
		for k = -1, 1 do
			local a = math.rad(i * 22.5 + k * 14)
			local h = W:Raycast(V(x, y + 2.5, z), V(-math.sin(a), 0, -math.cos(a)) * 20, ray)
			free += h and h.Distance or 20
		end
		if free > best + 0.5 then best, yaw = free, i * 22.5 end
	end
	return yaw, best
end
local ra, thieu = {}, {}
local function them(m) table.insert(ra, m) table.insert(lay, V(m.x, m.cao, m.z)) end
local function tron(v) return math.round(v * 10) / 10 end
-- lái buôn: thuyền dựng sẵn, người mua đứng cách tâm 8,5 về phía thoáng
for _, m in map.Diem:GetChildren() do
	if m:GetAttribute("Loai") == "LaiBuon" then
		local p = m:GetPivot().Position
		local den = m:FindFirstChild("Den", true)
		if den then p = den.Position end
		local y = 8
		local best, yaw = nil, 0
		for i = 0, 23 do
			local a = math.rad(i * 15)
			local u, w = p.X - math.sin(a) * 8.5, p.Z - math.cos(a) * 8.5
			local h, n = dat(u, w, y)
			if h and n > 0.9 and math.abs(h - y) < 2.5 then
				local trong = #W:GetPartBoundsInBox(CFrame.new(u, h + 4, w), V(4, 6, 4), over)
				local far = W:Raycast(V(u, h + 3, w), V(-math.sin(a), 0, -math.cos(a)) * 25, ray)
				local diem = (trong == 0 and 100 or 0) + (far and far.Distance or 25)
				if not best or diem > best then best, yaw = diem, i * 15 end
			end
		end
		them({ loai = "LaiBuon", ten = m.Name, x = tron(p.X), z = tron(p.Z), cao = y, yaw = yaw, diem = best })
	end
end
-- trụ chuông: 16 chỗ khô, trải đều khắp map, né sân boss, trại, boss nhỏ
local cu = {}
for _, d in BC.noi do if not d.ngap and not d.mai then table.insert(cu, { d.x, d.z, d.ten }) end end
for _, k in BC.khu do if not k.ngap then table.insert(cu, { k.x, k.z, k.ten }) end end
for _, d in BC.duong do if d.mat == "dat" and not d.ten:find("^Nối") then local p = d.diem[#d.diem // 2 + 1] table.insert(cu, { p[1], p[2], d.ten }) end end
local tru = {}
local function xa(x, z) local r = 1e9 for _, t in tru do r = math.min(r, math.sqrt((t.x - x) ^ 2 + (t.z - z) ^ 2)) end return r end
local function vuong(x, z)
	for _, d in BC.diem do
		local r = ({ SanBoss = 175, Trai = 60, BossNho = 80, NhaNguyen = 40, XuatPhat = 60, LoRen = 60 })[d.loai]
		if r and (d.x - x) ^ 2 + (d.z - z) ^ 2 < r * r then return true end
	end
	return false
end
for _ = 1, 16 do
	local best, at = -1, nil
	for _, c in cu do
		if not vuong(c[1], c[2]) then
			local d = #tru == 0 and 1e5 - math.sqrt(c[1] ^ 2 + c[2] ^ 2) or xa(c[1], c[2])
			if d > best and not c.bo then best, at = d, c end
		end
	end
	if not at then break end
	at.bo = true
	local cao = dat(at[1], at[2], 30) or 8
	local x, y, z = cho(at[1], at[2], (at[3] == "Đê Lớn") and 26 or 8, 3.4, 45, 0)
	if x and not vuong(x, z) then
		local m = { loai = "TruChuong", ten = at[3], x = tron(x), z = tron(z), cao = tron(y), yaw = (thoang(x, y, z)), cach = best // 1 }
		table.insert(tru, m) them(m)
	else table.insert(thieu, "trụ " .. at[3]) table.insert(tru, { x = at[1], z = at[2], gia = true }) end
end
-- rương: chỗ nhỏ nào cũng một cái; khu khó thêm rương tốt
local function ruong(ten, x, z, y, bac, kieu, ngap, xa_)
	local u, h, w = cho(x, z, y, 2.6, xa_ or 24, 4)
	if not u then table.insert(thieu, "rương " .. ten) return end
	them({ loai = "Ruong", ten = ten, x = tron(u), z = tron(w), cao = tron(h), ngap = ngap or nil, yaw = (thoang(u, h, w)), Bac = bac, Kieu = kieu })
end
-- từ khi còn một hồ sâu: hai cồn cao 23, Quầy chợ lên bãi đất ẩm 5
local CAO_RIENG = { ["Rừng Cột Buồm"] = 23, ["Nghĩa Địa Thuyền Tang"] = 23, ["Quầy chợ ngập"] = 5 }
for _, d in BC.noi do
	if d.trongNhaTho then continue end
	local mai = d.mai
	ruong(d.ten, d.x, d.z, d.ngap and -30 or CAO_RIENG[d.ten] or 8, (mai or d.ngap or CAO_RIENG[d.ten]) and 2 or 1, "go", d.ngap, mai and 44 or 26)
end
for _, k in BC.khu do
	local de = k.ten == "Đê Lớn"
	ruong(k.ten .. " A", k.x, k.z, k.ngap and -30 or de and 26 or CAO_RIENG[k.ten] or 8, 2, "go", k.ngap, k.r * 0.7)
end
local N = BC.nhaTho
for _, q in { { 0.22, "Nhà Thờ, gian thờ", 3 }, { -0.3, "Nhà Thờ, cuối gian", 3 } } do
	ruong(q[2], N.x + math.cos(-N.goc) * N.dai * q[1], N.z + math.sin(N.goc) * N.dai * q[1], -30, q[3], "quy", true, 34)
end
ruong("Hố Chuông, dưới vành", 455, 905, -30, 3, "quy", true, 40)
ruong("Phố Chìm, giếng chợ", 0, 130, -30, 3, "quy", true, 60)
return game:GetService("HttpService"):JSONEncode({ ra = ra, thieu = thieu })
