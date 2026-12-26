-- Bản đồ: khung nhìn, kéo, phóng, cắt đường, biểu tượng, bảng to trên các cỡ màn
local M = require("../src/shared/BanDoLogic")
local B = require("../src/shared/BoCucLogic")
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
	local area = 0
	for _, r in M.bands(40) do area += r.w * r.h end
	check("các dải vùng phủ kín map", area == (2 * M.HALF) ^ 2, #M.bands(40) .. " dải")
end

do
	local v = { cx = 0, cz = 0, s = 0.1, w = 460, h = 300 }
	M.clamp(v)
	check("thấy cả map lúc mở", near(v.s, 300 / 2400) and v.cx == 0 and v.cz == 0)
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
	check(("bảng to vừa màn %dx%d"):format(s[1], s[2]), l.x >= 0 and l.y >= 0 and l.x + l.w <= s[1] and l.y + l.h <= s[2] and l.view.w >= 260 and last <= l.h and M.BTN >= 44 and l.row >= 13 and l.row * 18 <= l.h,
		("khung nhìn %dx%d, dòng %d"):format(l.view.w, l.view.h, l.row))
end
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("ban-do-nhin FAIL") end
