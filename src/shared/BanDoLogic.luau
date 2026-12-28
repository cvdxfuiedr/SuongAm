-- Luật của bản đồ (hàm thuần): khung nhìn, kéo, phóng, cắt đường, biểu tượng, bố cục bảng to. Phần vẽ ở client/BanDoView.
-- Khung nhìn = { cx, cz = chỗ thế giới nằm giữa khung (đo từ tâm map), s = px mỗi stud, w, h = cỡ khung px }
local B = script and require(script.Parent.BoCucLogic) or require("./BoCucLogic")
local R = script and require(script.Parent.RunConfig) or require("./RunConfig")
local HALF = R.HALF
local M = { HALF = HALF }

M.NEAR = 340 -- bản đồ nhỏ: thấy chừng này stud mỗi phía
M.ZOOM = 6 -- phóng to nhất, so với lúc thấy cả map
M.TAP = 9 -- nhấc tay mà chưa kéo quá chừng này px thì là chạm

-- ===== biểu tượng 7 x 7 =====
M.ICON = {
	TruChuong = { "..###..", ".#####.", ".#####.", ".#####.", "#######", ".......", "...#..." },
	LauDai = { "#..#..#", "##.#.##", "#######", "#######", "##...##", "##...##", "##...##" },
	PhaoDai = { "#.#.#.#", "#######", ".#####.", ".#####.", ".##.##.", ".##.##.", ".##.##." },
	ThiTran = { "...#...", "..###..", ".#####.", "#######", ".#####.", ".##..#.", ".##..#." },
	NhaThoLon = { "...#...", "..###..", "...#...", "..###..", ".#####.", ".##.##.", ".##.##." },
	NhaNguyen = { "...#...", "...#...", ".#####.", "...#...", "...#...", "...#...", "...#..." },
	PheTich = { "##.....", "##...#.", "##..##.", "##..##.", "##..##.", ".......", "#######" },
	TraiChinh = { ".#.....", ".####..", ".######", ".####..", ".#.....", ".#.....", "###...." },
	HamMo = { "..####.", ".....##", "....#.#", "...#..#", "..#...#", ".#.....", "#......" },
	Thap = { "#.#.#..", "#####..", ".###...", ".#.#...", ".###...", ".###...", "#####.." },
	Nguc = { ".#####.", "#######", "#..#..#", "#..#..#", "###.###", ".#####.", ".#.#.#." },
	LoRen = { ".......", "#######", ".######", "...##..", "...##..", "..####.", ".######" },
	BossMap = { "#.....#", "##...##", ".#####.", ".#.#.#.", ".#####.", "..###..", "..#.#.." },
	KhoBau = { ".......", ".#####.", "#######", "###.###", "#######", "#######", "......." },
	Bo = { "#.....#", ".#.#.#.", "..###..", "#######", "..###..", ".#.#.#.", "#.....#" },
	CotGio = { "...#...", "..###..", ".##.##.", "...#...", "..###..", ".##.##.", "......." },
	Dau = { ".#####.", ".#####.", ".#####.", "..###..", "...#...", "...#...", "...#..." },
}
-- thứ tự ghi trong chú thích. Mỗi dòng: loại, chữ
M.LEGEND = {
	{ "TruChuong", "BD_TRU" }, { "NhaNguyen", "BD_NGUYEN" }, { "LauDai", "BD_LAUDAI" }, { "PhaoDai", "BD_PHAODAI" }, { "ThiTran", "BD_THITRAN" },
	{ "NhaThoLon", "BD_NHATHO" }, { "PheTich", "BD_PHETICH" }, { "TraiChinh", "BD_TRAI" }, { "HamMo", "BD_HAMMO" }, { "Thap", "BD_THAP" },
	{ "Nguc", "BD_NGUC" }, { "LoRen", "BD_LOREN" }, { "CotGio", "BD_GIO" }, { "BossMap", "BD_BOSS" }, { "KhoBau", "BD_KHO" }, { "Bo", "BD_BO" },
}

-- hình 7 x 7 thành ít khối chữ nhật nhất có thể: { x, y, w, h } theo ô
function M.rects(icon: { string })
	local open, out = {}, {}
	for y, row in icon do
		local now = {}
		local x = 1
		while x <= #row do
			if row:sub(x, x) == "#" then
				local from = x
				while row:sub(x + 1, x + 1) == "#" do
					x += 1
				end
				local key = from * 100 + x
				local r = open[key]
				if r then
					r.h += 1
				else
					r = { x = from - 1, y = y - 1, w = x - from + 1, h = 1 }
					table.insert(out, r)
				end
				now[key] = r
			end
			x += 1
		end
		open = now
	end
	return out
end

-- ===== những gì có trên bản đồ của một trận: { { id, loai, x, z } }, toạ độ đo từ tâm map =====
function M.sites(plan)
	local out = {}
	for _, o in plan.o do
		if B.LOAI_LON[o.loai] or o.loai == "LauDai" or o.loai == "NhaNguyen" or o.loai == "TruChuong" or o.loai == "Nguc" or o.loai == "LoRen" or o.loai == "BossMap" or R.MAP == 2 and o.loai == "BossNho" then
			table.insert(out, { id = o.id, loai = o.loai == "BossNho" and "BossMap" or o.loai, x = o.x, z = o.z, chat = o.chat })
		end
	end
	for i, p in B.COT_GIO do
		table.insert(out, { id = "gio" .. i, loai = "CotGio", x = p[1], z = p[2] })
	end
	return out
end

-- vùng đất gom thành các dải chữ nhật: { vung, x, z, w, h }. step phải chia hết cạnh map
function M.bands(step: number)
	local out, n, open = {}, 2 * HALF / step, {}
	for j = 0, n - 1 do
		local now, i = {}, 0
		while i < n do
			local z = -HALF + (j + 0.5) * step
			local from, v = i, B.vung(-HALF + (i + 0.5) * step, z)
			while i + 1 < n and B.vung(-HALF + (i + 1.5) * step, z) == v do
				i += 1
			end
			local key = v .. from .. "_" .. i
			local r = open[key]
			if r then
				r.h += step
			else
				r = { vung = v, x = -HALF + from * step, z = -HALF + j * step, w = (i - from + 1) * step, h = step }
				table.insert(out, r)
			end
			now[key] = r
			i += 1
		end
		open = now
	end
	return out
end

-- đường, suối, dây gió: { x0, z0, x1, z1, rộng (stud), loại }
function M.lines()
	local out = {}
	for i = 1, #B.SUOI - 1 do
		local a, b = B.SUOI[i], B.SUOI[i + 1]
		table.insert(out, { a[1], a[2], b[1], b[2], 30, "suoi" })
	end
	for _, d in B.DUONG do
		table.insert(out, { d[1], d[2], d[3], d[4], 12, "duong" })
	end
	for _, d in B.NET or {} do -- map mới ghi sẵn từng đoạn
		table.insert(out, d)
	end
	for _, d in B.DAY_GIO do
		table.insert(out, { d[1][1], d[1][2], d[2][1], d[2][2], 0, "gio" })
	end
	return out
end

-- ===== khung nhìn =====
function M.base(w: number, h: number): number -- tỉ lệ để thấy cả map
	return math.min(w, h) / (2 * HALF)
end

function M.toView(v, x: number, z: number): (number, number)
	return v.w / 2 + (x - v.cx) * v.s, v.h / 2 + (z - v.cz) * v.s
end

function M.toWorld(v, px: number, py: number): (number, number)
	return v.cx + (px - v.w / 2) / v.s, v.cz + (py - v.h / 2) / v.s
end

-- không cho kéo map ra khỏi khung. Chiều nào map lọt trong khung thì nằm giữa
function M.clamp(v)
	v.s = math.clamp(v.s, M.base(v.w, v.h), M.base(v.w, v.h) * M.ZOOM)
	local rx, rz = math.max(0, HALF - v.w / 2 / v.s), math.max(0, HALF - v.h / 2 / v.s)
	v.cx, v.cz = math.clamp(v.cx, -rx, rx), math.clamp(v.cz, -rz, rz)
	return v
end

-- phóng k lần, giữ nguyên chỗ đang nằm dưới điểm px, py
function M.zoom(v, k: number, px: number, py: number)
	local x, z = M.toWorld(v, px, py)
	local base = M.base(v.w, v.h)
	v.s = math.clamp(v.s * k, base, base * M.ZOOM)
	v.cx, v.cz = x - (px - v.w / 2) / v.s, z - (py - v.h / 2) / v.s
	return M.clamp(v)
end

-- cắt đoạn thẳng vào trong khung w x h (Roblox không cắt hộ khung đã xoay). nil = nằm ngoài hẳn
function M.clip(x0: number, y0: number, x1: number, y1: number, w: number, h: number): (number?, number, number, number)
	local a, b = 0, 1
	local dx, dy = x1 - x0, y1 - y0
	for _, e in { { -dx, x0 }, { dx, w - x0 }, { -dy, y0 }, { dy, h - y0 } } do
		local p, q = e[1], e[2]
		if p == 0 then
			if q < 0 then
				return nil, 0, 0, 0
			end
		elseif p < 0 then
			a = math.max(a, q / p)
		else
			b = math.min(b, q / p)
		end
	end
	if a >= b then
		return nil, 0, 0, 0
	end
	return x0 + dx * a, y0 + dy * a, x0 + dx * b, y0 + dy * b
end

-- ===== bảng to =====
M.BTN = 46
function M.layout(w: number, h: number)
	local W, H = math.min(w - 16, 1000), math.min(h - 16, 660)
	local key = 134 -- cột chú thích bên trái
	local side = M.BTN + 10 -- cột nút bên phải
	local row = math.min(20, math.floor((H - 12) / 18)) -- 16 loại + sự kiện + câu chỉ cách cắm dấu
	return {
		x = math.floor((w - W) / 2), y = math.floor((h - H) / 2), w = W, h = H,
		view = { x = key, y = 0, w = W - key - side, h = H },
		row = row, key = key,
		btn = { Dong = 5, To = 5 + (M.BTN + 6), Nho = 5 + 2 * (M.BTN + 6), Toi = 5 + 3 * (M.BTN + 6) }, -- y của từng nút
	}
end

return M
