-- Bố cục một trận trên Map 1 (BoCucLogic.plan): đủ địa điểm, không đè nhau, cùng seed ra y như nhau, trận này khác trận kia.
-- Chỗ có thật sự trống, có đứng được không thì bài Studio chayM1 đo.
local B = require("../src/shared/BoCucLogic")
local D = require("../src/shared/Map1Data")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
local function dist(a, b) return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2) end
local function dump(v)
	if type(v) ~= "table" then return tostring(v) end
	local keys, out = {}, {}
	for k in v do table.insert(keys, k) end
	table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
	for _, k in keys do table.insert(out, tostring(k) .. "=" .. dump(v[k])) end
	return "{" .. table.concat(out, ",") .. "}"
end
-- điểm có nằm trong viền map không, cách viền bao xa
local function inside(x, z)
	local ok, near, j = false, math.huge, #D.VIEN
	for i = 1, #D.VIEN do
		local a, b = D.VIEN[i], D.VIEN[j]
		if (a[2] > z) ~= (b[2] > z) and x < (b[1] - a[1]) * (z - a[2]) / (b[2] - a[2]) + a[1] then ok = not ok end
		local ux, uz = b[1] - a[1], b[2] - a[2]
		local t = math.clamp(((x - a[1]) * ux + (z - a[2]) * uz) / (ux * ux + uz * uz), 0, 1)
		near = math.min(near, math.sqrt((x - a[1] - ux * t) ^ 2 + (z - a[2] - uz * t) ^ 2))
		j = i
	end
	return ok, near
end

-- ===== bảng chỗ cố định =====
check("nửa cạnh map 1800, lấy từ Map1Data", B.HALF == 1800 and B.HALF == D.HALF)
check("bảng của map cũ để rỗng cho chỗ nào còn đọc", #B.VUC == 0 and #B.CAU == 0 and #B.COT_GIO == 0 and #B.DAY_GIO == 0)
do
	local bad, near = {}, math.huge
	for i, p in B.BAI do
		local ok, edge = inside(p.x, p.z)
		if not ok or edge < 60 then table.insert(bad, i .. " sát viền") end
		for _, t in D.DIEM.Trai do
			near = math.min(near, dist(p, t))
			if dist(p, t) < 110 then table.insert(bad, ("%d cách trại %d có %.0f"):format(i, t.i, dist(p, t))) end
		end
		for _, t in D.DIEM.BossNho do if dist(p, t) < 200 then table.insert(bad, i .. " sát boss nhỏ " .. t.i) end end
		for _, t in D.DIEM.LaiBuon do if dist(p, t) < 90 then table.insert(bad, i .. " sát lái buôn " .. t.i) end end
	end
	check("bãi của boss ngoài map: trong viền, cách trại từ 110, xa boss nhỏ, lái buôn", #bad == 0, #bad == 0 and ("%d bãi, gần trại nhất %.0f"):format(#B.BAI, near) or table.concat(bad, "; "))
end
do
	local n, all = {}, true
	for x = -1700, 1700, 50 do for z = -1700, 1700, 50 do local v = B.vung(x, z); n[v] = (n[v] or 0) + 1 end end
	for _, v in { "thanh", "dong", "nui", "rung", "lang" } do all = all and (n[v] or 0) > 100 end
	check("năm vùng, vùng nào cũng có đất", all, dump(n))
	check("đúng vùng: tháp, mỏ đá, làng cháy, rừng cây khô, vườn quả", B.vung(0, 0) == "thanh" and B.vung(930, -640) == "nui" and B.vung(-970, 1485) == "lang" and B.vung(-1575, 720) == "rung" and B.vung(928, 328) == "dong")
end
do -- hướng nhìn ra đường: quay mặt trước theo góc đó thì đi về phía đường gần nhất
	local yaw = math.rad(B.raDuong(1524, -204))
	check("góc quay ra đường là số thật", yaw == yaw and math.abs(yaw) <= math.pi)
	check("huong: nhìn về bắc là 0, về đông là -90", math.abs(B.huong(0, 0, 0, -5)) < 1e-6 and math.abs(B.huong(0, 0, 5, 0) + 90) < 1e-6)
end

-- ===== từng trận =====
local N = 400
local bad, first = {}, nil
local start, sites, order, chat, camp = {}, {}, {}, {}, {}
local lo, hi, near1, elite = 99, 0, math.huge, 0
local function no(seed, why) if #bad < 6 then table.insert(bad, seed .. ": " .. why) end end
for seed = 1, N do
	local p = B.plan(seed)
	if dump(p) ~= dump(B.plan(seed)) then no(seed, "cùng seed mà khác") end
	local s = dump(p.o)
	if s == first then no(seed, "giống trận trước") end
	first = s
	start[p.xuatPhat.i] = (start[p.xuatPhat.i] or 0) + 1
	local real = D.DIEM.XuatPhat[p.xuatPhat.i]
	if real.x ~= p.xuatPhat.x or real.z ~= p.xuatPhat.z then no(seed, "chỗ bắt đầu lệch Map1Data") end
	local a, b, c = p.sanBoss[1], p.sanBoss[2], p.sanBoss[3]
	if #p.sanBoss ~= 3 or a.i == b.i or b.i == c.i or a.i == c.i then no(seed, "sân boss trùng") end
	order[a.i .. b.i .. c.i] = true
	for _, x in p.sanBoss do
		sites[x.i] = (sites[x.i] or 0) + 1
		if D.DIEM.SanBoss[x.i].x ~= x.x or x.yaw % 90 ~= 0 then no(seed, "sân boss lệch") end
	end
	local n, ids, d1, seen = {}, {}, 0, {}
	for _, o in p.o do
		n[o.loai] = (n[o.loai] or 0) + 1
		if ids[o.id] then no(seed, "trùng id " .. o.id) end
		ids[o.id] = o
		if type(o.y) ~= "number" or type(o.yaw) ~= "number" or o.yaw ~= o.yaw or type(o.ten) ~= "string" or o.vung ~= B.vung(o.x, o.z) then no(seed, "thiếu trường ở " .. o.id) end
		if (o.chat ~= nil) ~= (B.CHAT[o.loai] == true) then no(seed, "chất đặt sai ở " .. o.id) end
		if o.chat then seen[o.chat] = true; chat[o.id .. o.chat] = true end
		if o.loai == "Trai" then
			local q, src = o.quan, D.DIEM.Trai[o.i]
			if o.id ~= "T" .. o.i or q.Linh + q.Cho + q.Xa + (q.Qua or 0) < 2 or q.Linh + q.Cho + q.Xa + (q.Qua or 0) > 9 then no(seed, "quân lạ ở " .. o.id) end
			if src.Linh and (q.Linh ~= src.Linh or q.Qua ~= (src.Qua or 0) or q.Cho ~= src.Cho or q.Xa ~= (src.Xa or 0) or q.TinhNhue ~= (src.TinhNhue == true)) then no(seed, "đổi quân người vẽ đã ghi " .. o.id) end
			if (q.Doi == true) ~= (src.DiaDiem == "LauDai") then no(seed, "đội quân của thành đứng lạ chỗ " .. o.id) end
			camp[o.id .. q.Linh .. q.Cho .. q.Xa] = true
			elite += q.TinhNhue and 1 or 0
		elseif o.loai == "BossMap" then
			d1 += o.ngay == 1 and 1 or 0
			if dist(o, p.xuatPhat) < B.XA_XUAT_PHAT then no(seed, "boss ngoài map sát chỗ bắt đầu") end
			for _, x in p.sanBoss do if dist(o, x) < B.XA_SAN then no(seed, "boss ngoài map sát sân đêm") end end
			for _, q in p.o do if q ~= o and q.loai == "BossMap" then near1 = math.min(near1, dist(o, q)) end end
			local bai = B.BAI[o.i]
			if not bai or bai.x ~= o.x or bai.y ~= o.y then no(seed, "boss ngoài map đứng lạ chỗ") end
		end
	end
	for _, loai in B.THU_TU do local need = loai == "NhaNguyen" and B.NHA_NGUYEN or #D.DIEM[loai]; if n[loai] ~= need then no(seed, ("%s: %s/%d"):format(loai, tostring(n[loai]), need)) end end
	if n.Ruong then no(seed, "rương không được nằm trong o") end
	if d1 < 2 or d1 > 3 or n.BossMap < 7 or n.BossMap > 8 then no(seed, ("boss ngoài map %d rồi %d"):format(d1, n.BossMap)) end
	lo, hi = math.min(lo, n.BossMap), math.max(hi, n.BossMap)
	local k = 0
	for _ in seen do k += 1 end
	if k ~= 6 then no(seed, "không đủ 6 chất") end
	if #p.khoBau ~= 0 or #p.bo ~= 0 then no(seed, "Map 1 không có kho báu, bọ") end
	-- trại gần chỗ bắt đầu nhất (không ghi sẵn quân) phải dễ
	local easy
	for _, o in p.o do if o.loai == "Trai" and not D.DIEM.Trai[o.i].Linh and (not easy or dist(o, p.xuatPhat) < dist(easy, p.xuatPhat)) then easy = o end end
	if easy and (easy.quan.Bac ~= 1 or easy.quan.TinhNhue or easy.quan.Linh ~= 3) then no(seed, "trại đầu tiên không dễ") end
end
check(("%d trận: đủ địa điểm, đúng chỗ, đúng luật"):format(N), #bad == 0, table.concat(bad, "; "))
local function count(t) local n = 0 for _ in t do n += 1 end return n end
local function even(t, want) for i = 1, 6 do if (t[i] or 0) < want * 0.6 or (t[i] or 0) > want * 1.4 then return false end end return true end
check("6 chỗ bắt đầu chia đều", even(start, N / 6), dump(start))
check("6 sân boss chia đều", even(sites, N / 2), dump(sites))
check("thứ tự 3 sân trận này khác trận kia", count(order) > 90, count(order) .. "/120 kiểu")
local authored = true
for _, p in D.DIEM.Trai do authored = authored and p.Linh ~= nil end
check("chỗ boss nhỏ đổi chất theo trận; trại nào người vẽ chưa ghi quân thì cũng đổi", count(chat) == 36 and (authored and count(camp) == #D.DIEM.Trai or count(camp) >= 100), count(chat) .. " / " .. count(camp))
check("có đội trưởng, không quá nhiều", elite / N > 6 and elite / N < 20, ("%.1f mỗi trận"):format(elite / N))
check("hai boss ngoài map không đứng sát nhau", near1 > 300, ("%.0f"):format(near1))
for _, x in { 0 / 0, math.huge, -3.5, "x" } do
	if not pcall(B.plan, x) then no(0, "seed lạ") end
end
check("seed lạ vẫn ra bố cục", #bad == 0)
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
