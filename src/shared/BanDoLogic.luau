-- Luật của bản đồ (hàm thuần): khung nhìn, kéo, phóng, cắt đường, biểu tượng, nét vẽ của Map 1, tên khu, bố cục bảng to. Phần vẽ ở client/BanDoView.
-- Khung nhìn = { cx, cz = chỗ thế giới nằm giữa khung (đo từ tâm map), s = px mỗi stud, w, h = cỡ khung px }
-- Địa hình, đường, tường, nước, tên lấy từ Map1Data (tự sinh từ tools/map1/bo-cuc.json). Dấu địa điểm lấy từ BoCucLogic.plan.
local B = script and require(script.Parent.BoCucLogic) or require("./BoCucLogic")
local D: any = script and require(script.Parent.Map1Data) or require("./Map1Data")
local Cao = script and require(script.Parent.Map1Cao) or require("./Map1Cao")
local R = script and require(script.Parent.RunConfig) or require("./RunConfig")
local RIENG = R.RIENG -- Map 2, 3: vùng và nét lấy từ BoCucLogic (RungMap, DamMap), không có tường thành, nền cao
local DAM = R.MAP == 3 -- Map 3 có thêm viền, tên khu, độ cao từng tầng
if DAM then
	D = require(script.Parent.BanDoDam)
end
local HALF = D.HALF
local M = { HALF = HALF }

M.NEAR = 340 -- bản đồ nhỏ: thấy chừng này stud mỗi phía
M.ZOOM = 8 -- phóng to nhất, so với lúc thấy cả map
M.TAP = 9 -- nhấc tay mà chưa kéo quá chừng này px thì là chạm

-- ===== biểu tượng 7 x 7 =====
M.ICON = {
	TruChuong = { ".#####.", ".#####.", ".#####.", ".#####.", "#######", ".......", "...#..." },
	NhaNguyen = { "...#...", "...#...", ".#####.", "...#...", "...#...", "...#...", "...#..." },
	Trai = { "...#...", "...#...", "..###..", "..###..", "..###..", "#######", "#######" },
	BossNho = { ".#####.", "#######", "#..#..#", "#..#..#", "###.###", ".#####.", ".#.#.#." },
	LaiBuon = { "..#.#..", "...#...", "..###..", ".#####.", "#######", "#######", ".#####." },
	LoRen = { ".......", "#######", ".######", "...##..", "...##..", "..####.", ".######" },
	BossMap = { "#.....#", "##...##", ".#####.", ".#.#.#.", ".#####.", "..###..", "..#.#.." },
	Dau = { ".#####.", ".#####.", ".#####.", "..###..", "...#...", "...#...", "...#..." },
}
-- so với cỡ dấu chung. Trại, trụ có nhiều nên vẽ nhỏ, không có miếng nền: đỡ rối, đỡ khung
M.CO = { Trai = 0.6, TruChuong = 0.85 }
-- thứ tự ghi trong chú thích. Mỗi dòng: loại, chữ
M.LEGEND = {
	{ "TruChuong", "BD_TRU" }, { "NhaNguyen", "BD_NGUYEN" }, { "LoRen", "BD_LOREN" }, { "LaiBuon", "BD_BUON" },
	{ "Trai", "BD_TRAI" }, { "BossNho", "BD_BOSSNHO" }, { "BossMap", "BD_BOSS" },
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
		if M.ICON[o.loai] then
			table.insert(out, { id = o.id, loai = o.loai, x = o.x, z = o.z, chat = o.chat })
		end
	end
	return out
end

-- điểm nằm trong viền map (đa giác Map1Data.VIEN)
function M.trong(x: number, z: number, da: any?): boolean
	local vung = da or D.VIEN
	local ok, a = false, vung[#vung]
	for _, b in vung do
		if (a[2] > z) ~= (b[2] > z) and x < a[1] + (z - a[2]) / (b[2] - a[2]) * (b[1] - a[1]) then
			ok = not ok
		end
		a = b
	end
	return ok
end

-- mặt đất ở (x, z) cao bao nhiêu theo số liệu của map (chưa kể nhà cửa, lòng sông). Chạy được cả khi chỗ đó chưa nạp về máy
local bao = {} -- khung chữ nhật bao từng nền, loại nhanh chỗ ở xa
for i, t in D.TANG do
	local b = { math.huge, -math.huge, math.huge, -math.huge }
	for _, p in t.vung do
		b[1], b[2], b[3], b[4] = math.min(b[1], p[1]), math.max(b[2], p[1]), math.min(b[3], p[2]), math.max(b[4], p[2])
	end
	bao[i] = b
end
local function luoi(x: number, z: number): number -- đất ngoài các nền: nội suy giữa 4 điểm của lưới đo sẵn
	local n = Cao.N
	local u, v = math.clamp((x + HALF) / Cao.BUOC, 0, n - 1.001), math.clamp((z + HALF) / Cao.BUOC, 0, n - 1.001)
	local i, j = math.floor(u), math.floor(v)
	u, v = u - i, v - j
	local function o(a: number, b: number): number
		return string.byte(Cao.HANG[b + 1], a + 1) - Cao.GOC
	end
	return (o(i, j) * (1 - u) + o(i + 1, j) * u) * (1 - v) + (o(i, j + 1) * (1 - u) + o(i + 1, j + 1) * u) * v
end
function M.cao(x: number, z: number): number
	if RIENG then
		return DAM and B.RIENG.cao(x, z) or 0
	end
	for i = #D.TANG, 1, -1 do -- nền sau đè nền trước. Mép nền là vách đứng nên phải xét đúng đa giác, còn sườn dốc thì lưới đã đo sẵn
		local b = bao[i]
		if x >= b[1] and x <= b[2] and z >= b[3] and z <= b[4] and M.trong(x, z, D.TANG[i].vung) then
			return D.TANG[i].cao
		end
	end
	return luoi(x, z)
end

-- ô vuông cùng loại gom thành dải chữ nhật: { vung, x, z, w, h }. loai(x, z) trả về nil thì bỏ trống. step phải chia hết cạnh map
local function gom(step: number, loai)
	local out, n, open = {}, 2 * HALF / step, {}
	local function vung(i: number, j: number): string?
		return loai(-HALF + (i + 0.5) * step, -HALF + (j + 0.5) * step)
	end
	for j = 0, n - 1 do
		local now, i = {}, 0
		while i < n do
			local from, v = i, vung(i, j)
			while i + 1 < n and vung(i + 1, j) == v do
				i += 1
			end
			if v then
				local key = v .. from .. "_" .. i
				local r = open[key]
				if r then
					r.h += step
				else
					r = { vung = v, x = -HALF + from * step, z = -HALF + j * step, w = (i - from + 1) * step, h = step }
					table.insert(out, r)
				end
				now[key] = r
			end
			i += 1
		end
		open = now
	end
	return out
end
M.THANH = 640 -- bán kính vùng thành (BoCucLogic.vung): vẽ bằng một hình tròn, nên ở đây chừa trống trong lòng, mép tròn thì lấy màu của vùng bao quanh
function M.bands(step: number)
	return gom(step, function(x, z)
		if RIENG then
			return B.vung(x, z)
		end
		local d = math.sqrt(x * x + z * z)
		if d + step * 0.71 < M.THANH then
			return nil
		end
		local k = d < M.THANH + 1 and (M.THANH + 1) / math.max(1, d) or 1
		return B.vung(x * k, z * k)
	end)
end
-- phần ngoài viền map, phủ tối
function M.ngoai(step: number)
	if RIENG and not DAM then
		return {}
	end
	return gom(step, function(x, z)
		return not M.trong(x, z) and "ngoai" or nil
	end)
end

-- bỏ bớt điểm của đường gãy khúc: điểm nào lệch khỏi đoạn thẳng nối hai bên không quá sai stud thì bỏ
function M.gon(diem, sai: number)
	if #diem < 3 then
		return diem
	end
	local a, b, far, at = diem[1], diem[#diem], 0, 0
	local dx, dz = b[1] - a[1], b[2] - a[2]
	local dai = dx * dx + dz * dz
	for i = 2, #diem - 1 do
		local p = diem[i]
		local t = dai > 0 and math.clamp(((p[1] - a[1]) * dx + (p[2] - a[2]) * dz) / dai, 0, 1) or 0
		local d = math.sqrt((p[1] - a[1] - dx * t) ^ 2 + (p[2] - a[2] - dz * t) ^ 2)
		if d > far then
			far, at = d, i
		end
	end
	if far <= sai then
		return { a, b }
	end
	local out = M.gon(table.move(diem, 1, at, 1, {}), sai)
	for i, p in M.gon(table.move(diem, at, #diem, 1, {}), sai) do
		if i > 1 then
			table.insert(out, p)
		end
	end
	return out
end

-- mọi nét trên bản đồ: { x0, z0, x1, z1, rộng (stud), loại }. Loại: nuoc | mon (lối mòn) | lat (đường lát) | tuong | cau (cầu dẫn nước) | vien
function M.lines()
	if RIENG then
		return B.NET
	end
	local out = {}
	local function net(diem, rong: number, loai: string, sai: number)
		local d = M.gon(diem, sai)
		for i = 1, #d - 1 do
			table.insert(out, { d[i][1], d[i][2], d[i + 1][1], d[i + 1][2], rong, loai })
		end
	end
	for _, n in D.NUOC do
		net(n.diem, n.rong, "nuoc", 24)
	end
	for _, d in D.DUONG do
		local a, b = d.diem[1], d.diem[#d.diem]
		if #d.diem > 2 or math.abs(a[1] - b[1]) + math.abs(a[2] - b[2]) > 60 then -- mẩu nối ngắn hơn chừng này thì mấy đường hai bên đã che kín
			net(d.diem, d.rong, d.kieu == "mon" and "mon" or "lat", 16)
		end
	end
	for _, t in D.TUONG do
		net(t.diem, t.day, "tuong", 0)
	end
	for _, c in D.CAU_DAN do -- chừa đúng mấy đoạn đã sập
		for i = 1, #c.diem - 1 do
			local a, b = c.diem[i], c.diem[i + 1]
			local dx, dz = b[1] - a[1], b[2] - a[2]
			local dai = math.sqrt(dx * dx + dz * dz)
			local ho = {}
			for _, g in c.gay do
				local t = ((g[1] - a[1]) * dx + (g[2] - a[2]) * dz) / dai
				if t > 0 and t < dai and math.abs((g[1] - a[1]) * dz - (g[2] - a[2]) * dx) / dai < 30 then
					table.insert(ho, { t - g[3], t + g[3] })
				end
			end
			table.sort(ho, function(p, q)
				return p[1] < q[1]
			end)
			local from = 0
			table.insert(ho, { dai, dai })
			for _, h in ho do
				if h[1] > from then
					table.insert(out, { a[1] + dx * from / dai, a[2] + dz * from / dai, a[1] + dx * h[1] / dai, a[2] + dz * h[1] / dai, c.rong, "cau" })
				end
				from = math.max(from, h[2])
			end
		end
	end
	local vien = table.clone(D.VIEN)
	table.insert(vien, vien[1])
	net(vien, 10, "vien", 8)
	return out
end

-- chỗ cao, chỗ trũng: { x, z, rộng, dài, cao }, vẽ thành hình tròn, bầu dục
function M.nen()
	local out = {}
	if RIENG then
		return out
	end
	for _, t in D.TANG do
		local x0, x1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge
		for _, p in t.vung do
			x0, x1, z0, z1 = math.min(x0, p[1]), math.max(x1, p[1]), math.min(z0, p[2]), math.max(z1, p[2])
		end
		table.insert(out, { x = (x0 + x1) / 2, z = (z0 + z1) / 2, w = x1 - x0, h = z1 - z0, cao = t.cao })
	end
	return out
end

-- tên khu, tên chỗ nhỏ: { { chu = tên trong Lang, x, z, to = khu lớn } }. Khu lớn đứng trước nên được giành chỗ trước
function M.names()
	local out = {}
	if RIENG and not DAM then
		return out
	end
	for i, k in D.KHU do
		table.insert(out, { chu = (DAM and "DAM_" or "KHU_") .. i, x = k.x, z = k.z, x0 = k.x, z0 = k.z, to = true })
	end
	for i, k in D.NOI or {} do
		table.insert(out, { chu = "NOI_" .. i, x = k.x, z = k.z, x0 = k.x, z0 = k.z, to = false })
	end
	return out
end

-- tên có biểu tượng lớn ở gần thì dời về đúng chỗ biểu tượng (mỗi biểu tượng một tên): phóng to nhỏ cỡ nào chữ cũng nằm ngay trên hình, không đè lên hình
function M.canh(names, sites)
	local lay = {}
	for _, n in names do
		local gan, best = 130, nil
		for _, s in sites do
			local d = math.sqrt((s.x - n.x0) ^ 2 + (s.z - n.z0) ^ 2)
			if d < gan and not M.CO[s.loai] and not lay[s] then
				gan, best = d, s
			end
		end
		n.x, n.z = best and best.x or n.x0, best and best.z or n.z0
		if best then
			lay[best] = true
		end
	end
end

M.TEN_NHO = 2.4 -- phóng từ chừng này lần thì hiện cả tên chỗ nhỏ
-- tên nào được hiện ở tỉ lệ s: xếp lần lượt, đè lên tên đã xếp thì thôi. wide[i], high = cỡ chữ của tên thứ i (px)
function M.fit(names, wide: { number }, high: number, s: number, near: boolean): { boolean }
	local out, taken = {}, {}
	for i, n in names do
		local x, y, w = n.x * s, n.z * s, wide[i] / 2 + 3
		local ok = n.to or near
		for _, r in ok and taken or {} do
			if math.abs(x - r[1]) < w + r[3] and math.abs(y - r[2]) < high + 1 then
				ok = false
				break
			end
		end
		out[i] = ok
		if ok then
			table.insert(taken, { x, y, w })
		end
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
	local row = math.min(22, math.floor((H - 12) / (#M.LEGEND + 2))) -- các loại + sự kiện + câu chỉ cách cắm dấu
	return {
		x = math.floor((w - W) / 2), y = math.floor((h - H) / 2), w = W, h = H,
		view = { x = key, y = 0, w = W - key - side, h = H },
		row = row, key = key,
		btn = { Dong = 5, To = 5 + (M.BTN + 6), Nho = 5 + 2 * (M.BTN + 6), Toi = 5 + 3 * (M.BTN + 6) }, -- y của từng nút
	}
end

return M
