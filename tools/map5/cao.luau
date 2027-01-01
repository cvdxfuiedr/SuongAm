-- cao mặt đất Map 5, bản Luau của cao.mjs (kiem-cao.mjs so hai bản). H(x, z) -> cao, loại: "pho", "kenh", "doc", "vach", "cat"
local H, XADUONG, TRONG, XAMEP
do
	local sqrt, min, max, abs, cos, sin, pi, huge = math.sqrt, math.min, math.max, math.abs, math.cos, math.sin, math.pi, math.huge
	local function xaDoan(x, z, a, b) local u, v = b[1] - a[1], b[2] - a[2] local l = u * u + v * v local t = if l == 0 then 0 else max(0, min(1, ((x - a[1]) * u + (z - a[2]) * v) / l)) local p, q = x - a[1] - u * t, z - a[2] - v * t return sqrt(p * p + q * q) end
	function TRONG(x, z, v) local t, j = false, #v for i = 1, #v do local a, b, c, d = v[i][1], v[i][2], v[j][1], v[j][2] if (b > z) ~= (d > z) and x < (c - a) * (z - b) / (d - b) + a then t = not t end j = i end return t end
	function XAMEP(x, z, v) local g = huge for i, a in v do g = min(g, xaDoan(x, z, a, v[i % #v + 1])) end return g end
	function XADUONG(x, z, d) local g = huge for i = 2, #d do g = min(g, xaDoan(x, z, d[i - 1], d[i])) end return g end
	function H(x, z)
		for _, p in BC.phuong do if abs(x - p.x) > 385 or abs(z - p.z) > 365 then continue end
			for _, d in p.doc do local a, b = d.diem[1], d.diem[2] local u, v = b[1] - a[1], b[2] - a[2] local l = sqrt(u * u + v * v) local t, n = ((x - a[1]) * u + (z - a[2]) * v) / l, abs((z - a[2]) * u - (x - a[1]) * v) / l if t > 0 and t < l and n < d.rong / 2 + 2 then return max(p.cao, p.cao * t / l - 1.4), "doc", p end end
			if TRONG(x, z, p.vien) or XAMEP(x, z, p.vien) < 2 then if p.kenh then local d = XADUONG(x, z, p.kenh.diem) if d < p.kenh.rong / 2 then return p.cao - p.kenh.sau * min(1, (p.kenh.rong / 2 - d) / 10), "kenh", p end end return p.cao, "pho", p end end
		if not TRONG(x, z, BC.vien) then return min(64, 10 + XAMEP(x, z, BC.vien) * 3) + 7 * sin(x / 61) * sin(z / 47), "vach" end
		local c = 0 for _, g in BC.go do local d = if g.vuong then max(abs(x - g.x), abs(z - g.z)) elseif g.doan then xaDoan(x, z, g.doan[1], g.doan[2]) else sqrt((x - g.x) ^ 2 + (z - g.z) ^ 2) if d < g.ngoai then local t = min(1, (g.ngoai - d) / (g.ngoai - g.trong)) c += g.cao * (if g.em then (1 - cos(t * pi)) / 2 else t) end end
		return c, "cat"
	end
end
