-- Bản đồ: khung nhìn, kéo, phóng, cắt đường, biểu tượng, bảng to trên các cỡ màn
local M = require("../src/shared/BanDoLogic")
local B = require("../src/shared/BoCucLogic")
local D = require("../src/shared/Map1Data")
local Lang = require("../src/shared/Lang")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
local function near(a, b) return math.abs(a - b) < 1e-6 end

do
	local seen, most = {}, 0
	local ok = true
	for name, icon in M.ICON do
		ok = ok and #icon == 7
		local cells, area = 0, 0
		for _, row in icon do
			ok = ok and #row == 7
			for _ in row:gmatch("#") do cells += 1 end
		end
		local r = M.rects(icon)
		for _, q in r do area += q.w * q.h end
		ok = ok and area == cells
		most = math.max(most, #r)
		seen[table.concat(icon)] = (seen[table.concat(icon)] or 0) + 1
	end
	check("biểu tượng đủ 7 x 7, ghép khối đúng hình", ok, "nhiều nhất " .. most .. " khối")
	local twin = false
	for _, n in seen do twin = twin or n > 1 end
	check("không có hai biểu tượng giống nhau", not twin)
	local all = true
	for _, l in M.LEGEND do all = all and M.ICON[l[1]] ~= nil and Lang.TEXT[l[2]] ~= nil end
	check("chú thích có đủ hình và chữ", all)
end

do
	local bad, count = nil, 0
	for seed = 1, 60 do
		local list = M.sites(B.plan(seed))
		count = math.max(count, #list)
		for _, s in list do
			if not M.ICON[s.loai] then bad = s.loai end
		end
	end
	check("mọi địa điểm trên bản đồ đều có biểu tượng", bad == nil, bad or ("nhiều nhất " .. count))
	local area, vung = 0, {}
	for _, r in M.bands(60) do area += r.w * r.h vung[r.vung] = true end
	check("các dải vùng phủ kín map, chừa lòng thành cho hình tròn", area < (2 * M.HALF) ^ 2 - 0.8 * math.pi * M.THANH ^ 2 and area > (2 * M.HALF) ^ 2 - math.pi * M.THANH ^ 2 and vung.dong and vung.nui and vung.rung and vung.lang and not vung.thanh, #M.bands(60) .. " dải")
	local ngoai, dung = 0, true
	for _, r in M.ngoai(45) do ngoai += r.w * r.h dung = dung and not M.trong(r.x + 22, r.z + 22) end
	local ten, moc = M.names(), M.sites(B.plan(5))
	M.canh(ten, moc)
	local dinh, xa, chung = 0, 0, {}
	for _, n in ten do
		xa = math.max(xa, math.sqrt((n.x - n.x0) ^ 2 + (n.z - n.z0) ^ 2))
		if n.x ~= n.x0 or n.z ~= n.z0 then
			dinh += 1
			local k = n.x .. "," .. n.z
			chung[k] = (chung[k] or 0) + 1
		end
	end
	local doi = true
	for _, k in chung do doi = doi and k == 1 end
	check("tên dời về biểu tượng gần, không quá 130, mỗi biểu tượng một tên", dinh >= 6 and xa < 130 and doi, dinh .. " tên, xa nhất " .. math.floor(xa))
	check("phần tối chỉ nằm ngoài viền", dung and ngoai > 0 and ngoai < (2 * M.HALF) ^ 2 * 0.2, #M.ngoai(45) .. " dải")
end

-- ===== nét của Map 1 =====
do
	local list, dem, xa = M.lines(), {}, 0
	for _, l in list do
		dem[l[6]] = (dem[l[6]] or 0) + 1
		for i = 1, 4 do xa = math.max(xa, math.abs(l[i])) end
	end
	check("đủ loại nét, không nét nào ra ngoài map", dem.nuoc and dem.lat and dem.mon and dem.tuong == #D.TUONG and dem.cau and dem.vien and xa <= M.HALF, #list .. " nét")
	check("nhẹ: dưới 230 nét", #list <= 230, #list)
	-- mọi điểm của đường, sông gốc vẫn nằm sát nét đã bỏ bớt điểm
	local lech, noi = 0, ""
	for _, nhom in { D.DUONG, D.NUOC, D.TUONG } do
		for _, d in nhom do
			for _, p in d.diem do
				local best = math.huge
				for _, l in list do
					local dx, dz = l[3] - l[1], l[4] - l[2]
					local t = math.clamp(((p[1] - l[1]) * dx + (p[2] - l[2]) * dz) / math.max(1, dx * dx + dz * dz), 0, 1)
					best = math.min(best, math.sqrt((p[1] - l[1] - dx * t) ^ 2 + (p[2] - l[2] - dz * t) ^ 2))
				end
				if best > lech then lech, noi = best, ("%d, %d"):format(p[1], p[2]) end
			end
		end
	end
	check("bỏ bớt điểm mà đường vẫn đúng chỗ (lệch dưới 40 stud)", lech <= 40, ("%.1f ở %s"):format(lech, noi))
	local g = M.gon({ { 0, 0 }, { 50, 2 }, { 100, 0 }, { 100, 100 } }, 5)
	check("bỏ điểm thẳng hàng, giữ góc", #g == 3 and g[2][1] == 100 and g[2][2] == 0, #g)
	-- cầu dẫn nước chừa đúng đoạn sập
	local ho = true
	for _, c in D.CAU_DAN do
		for _, e in c.gay do
			for _, l in list do
				if l[6] == "cau" then
					local dx, dz = l[3] - l[1], l[4] - l[2]
					local t = math.clamp(((e[1] - l[1]) * dx + (e[2] - l[2]) * dz) / (dx * dx + dz * dz), 0, 1)
					ho = ho and math.sqrt((e[1] - l[1] - dx * t) ^ 2 + (e[2] - l[2] - dz * t) ^ 2) > e[3] - 8
				end
			end
		end
	end
	check("cầu dẫn nước chừa chỗ sập", ho)
	check("trong viền, ngoài viền", M.trong(0, 0) and M.trong(1700, 0) and not M.trong(1750, 0) and not M.trong(1700, 1700))
	local mo = false
	for _, n in M.nen() do mo = mo or n.cao < -20 and math.abs(n.x - 930) < 5 and math.abs(n.z + 640) < 5 end
	check("nền cao, hố mỏ nằm đúng chỗ", mo and #M.nen() == #D.TANG)
end

check("mặt đất: tháp 39, phố 0, đáy mỏ -28, bậc mỏ -14, gò 24, sườn gò lưng chừng", M.cao(0, 0) == 39 and M.cao(300, 0) == 0 and M.cao(930, -640) == -28 and M.cao(930, -520) == -14 and M.cao(-905, -150) == 24 and M.cao(-905, -60) > 5 and M.cao(-905, -60) < 23)

-- ===== tên khu =====
do
	local bad, all = {}, M.names()
	for i, k in D.KHU do local t = Lang.TEXT["KHU_" .. i] if not t or t.vi ~= k.ten then table.insert(bad, k.ten) end end
	for i, k in D.NOI do local t = Lang.TEXT["NOI_" .. i] if not t or t.vi ~= k.ten then table.insert(bad, k.ten) end end
	check("khu nào, chỗ nào cũng có tên hai thứ tiếng, đúng thứ tự", #bad == 0 and #all == #D.KHU + #D.NOI, table.concat(bad, ", "))
	local wide = {}
	for i, n in all do wide[i] = #Lang.TEXT[n.chu].en * 7 end
	local xau, it = 0, 99
	for _, s in { 0.084, 0.12, 0.2, 0.3, 0.5 } do
		local on = M.fit(all, wide, 14, s, s >= 0.2)
		local n = 0
		for i, a in all do
			n += on[i] and 1 or 0
			for j = i + 1, #all do
				local b = all[j]
				if on[i] and on[j] and math.abs(a.x - b.x) * s < (wide[i] + wide[j]) / 2 and math.abs(a.z - b.z) * s < 14 then xau += 1 end
			end
		end
		it = math.min(it, n)
	end
	check("tên khu không đè nhau, cỡ nào cũng còn đọc được vài khu", xau == 0 and it >= 8, "ít nhất " .. it)
end

do
	local v = { cx = 0, cz = 0, s = 0, w = 460, h = 300 }
	M.clamp(v)
	check("thấy cả map lúc mở", near(v.s, 300 / 3600) and v.cx == 0 and v.cz == 0)
	M.zoom(v, 3, 100, 60)
	local x, z = M.toWorld(v, 100, 60)
	local px, py = M.toView(v, x, z)
	check("đổi qua lại đúng", near(px, 100) and near(py, 60))
	local ax, az = M.toWorld(v, 200, 150)
	M.zoom(v, 1.5, 200, 150)
	local bx, bz = M.toWorld(v, 200, 150)
	check("phóng giữ chỗ dưới ngón tay", near(ax, bx) and near(az, bz))
	v.cx, v.cz = 9999, -9999
	M.clamp(v)
	local x1 = M.toWorld(v, v.w, 0)
	local _, z0 = M.toWorld(v, 0, 0)
	check("kéo hết cỡ dừng ở mép map", near(x1, M.HALF) and near(z0, -M.HALF))
	M.zoom(v, 99, 0, 0)
	check("phóng có giới hạn", near(v.s, M.base(v.w, v.h) * M.ZOOM))
	M.zoom(v, 0.001, 0, 0)
	check("thu nhỏ có giới hạn, về giữa", near(v.s, M.base(v.w, v.h)) and near(v.cx, 0) and near(v.cz, 0))
end

do
	local x0, y0, x1, y1 = M.clip(-50, 50, 150, 50, 100, 100)
	check("cắt ngang", x0 == 0 and y0 == 50 and x1 == 100 and y1 == 50)
	check("ngoài hẳn thì bỏ", M.clip(-50, -50, -10, 200, 100, 100) == nil and M.clip(120, 0, 120, 90, 100, 100) == nil)
	x0, y0, x1, y1 = M.clip(-50, -50, 150, 150, 100, 100)
	check("cắt chéo", near(x0, 0) and near(y0, 0) and near(x1, 100) and near(y1, 100))
	x0 = M.clip(10, 10, 20, 90, 100, 100)
	check("nằm trong thì giữ nguyên", x0 == 10)
end

for _, s in { { 667, 317 }, { 568, 262 }, { 844, 332 }, { 1024, 710 }, { 1920, 1022 } } do
	local l = M.layout(s[1], s[2])
	local last = l.btn.Toi + M.BTN
	check(("bảng to vừa màn %dx%d"):format(s[1], s[2]), l.x >= 0 and l.y >= 0 and l.x + l.w <= s[1] and l.y + l.h <= s[2] and l.view.w >= 260 and last <= l.h and M.BTN >= 44 and l.row >= 16 and l.row * (#M.LEGEND + 2) <= l.h,
		("khung nhìn %dx%d, dòng %d"):format(l.view.w, l.view.h, l.row))
end
-- bản đồ nhỏ ở góc: to hơn bản cũ (một phần tư chiều cao, nhiều nhất 100), không đè đồng hồ, máu boss, thông báo, nút đánh
do
	local T = require("../src/shared/TouchLayout")
	local bad = {}
	for _, z in { { 568, 262 }, { 667, 317 }, { 780, 332 }, { 844, 350 }, { 932, 390 }, { 1024, 710 }, { 1180, 780 }, { 1280, 660 }, { 1366, 720 }, { 1920, 1000 }, { 2560, 1400 } } do
		local w, h = z[1], z[2]
		local mw, mh = T.mapSize(w, h)
		local cu = math.clamp(math.floor(h * 0.24), 64, 100)
		local x, y2 = w - 8 - mw, 8 + mh
		if mw * mh < cu * cu * (h < 300 and 1 or 1.2) then table.insert(bad, ("%dx%d chưa to hơn: %dx%d, cũ %d"):format(w, h, mw, mh, cu)) end
		if x < w * 0.71 then table.insert(bad, ("%dx%d đè đồng hồ"):format(w, h)) end
		for name, b in (T.layout(w, h)) do
			if h >= 300 and b.x + b.size / 2 > x and b.y - b.size / 2 < y2 then table.insert(bad, ("%dx%d đè nút %s"):format(w, h, name)) end
		end
		for _, mates in { false, true } do
			local b = T.banner(w, h, mates)
			if b.x + b.w > x and b.y < y2 or b.w < 150 and h >= 300 then table.insert(bad, ("%dx%d thông báo"):format(w, h)) end
		end
		print(("  %dx%d: bản đồ nhỏ %dx%d, cũ %d"):format(w, h, mw, mh, cu))
	end
	check("bản đồ nhỏ to hơn bản cũ, không đè gì, 11 cỡ màn", #bad == 0, table.concat(bad, "; "))
end
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("ban-do-nhin FAIL") end
