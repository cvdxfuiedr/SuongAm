-- Bố cục nút cảm ứng, hàm thuần. w, h: vùng an toàn của màn hình (đã trừ thanh trên).
-- Các nút xếp quanh nút Nhảy có sẵn của Roblox.
local T = {}

T.MIN = 44
T.OFFSETS = {
	Danh = { -88, -2, 74 },
	Ne = { 0, -76, 58 },
	Do = { -74, -80, 58 },
	Khoa = { 0, -138, 46 },
	Binh = { -74, -144, 50 },
	Doi = { -140, -66, 46 },
}

function T.jump(w: number, h: number)
	if math.min(w, h) <= 500 then
		return { x = w - 60, y = h - 55, size = 70 }
	end
	return { x = w - 110, y = h - 150, size = 120 }
end

function T.layout(w: number, h: number)
	local j = T.jump(w, h)
	local s = j.size > 70 and 1.5 or 1
	local out = {}
	for name, o in T.OFFSETS do
		out[name] = { x = j.x + o[1] * s, y = j.y + o[2] * s, size = o[3] * s }
	end
	return out, j
end

return T
