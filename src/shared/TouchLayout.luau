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
	KyNang = { -158, -4, 56 },
	ChieuCuoi = { -138, -124, 54 },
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

-- ===== đồ dùng (DoDungView): nút dùng và nút đổi món =====
-- nằm giữa vùng cần di chuyển (trái) và cụm nút đánh (phải), trên dòng "sương đang rút máu". Lúc gục thì ẩn nên trùng khung "mình đang gục" không sao
function T.items(w: number, h: number)
	local btns = T.layout(w, h)
	local y = math.floor(h * 0.86) - 17 - 4
	local right = w - 12
	for _, b in btns do
		if b.y + b.size / 2 > y - 54 and b.y - b.size / 2 < y + 4 then
			right = math.min(right, b.x - b.size / 2 - 5)
		end
	end
	local room = right - w * 0.4 -- chỗ trống tới vùng cần di chuyển
	local big = math.clamp(math.floor(room - T.MIN - 9), T.MIN, 54)
	local gap = math.clamp(math.floor(room - big - T.MIN), 1, 6)
	return { use = { x = right - big / 2, y = y - big / 2, size = big }, swap = { x = right - big - gap - T.MIN / 2, y = y - T.MIN / 2, size = T.MIN } }
end

-- ===== chỗ của phần đồng đội (MateView) =====
T.MATES = { x = 12, y = 122, w = 170, row = 26, gap = 3 } -- 2 dòng, hết ở y 177
T.ARROW = 24 -- mũi tên chỉ đồng đội đang gục

-- bản đồ nhỏ ở góc trên phải: rộng, cao. Cao tới sát trên cụm nút đánh thì dừng; màn thấp (điện thoại) thì kéo ngang ra cho đỡ bé, chừa đồng hồ ở giữa
T.MAP_GAP = 8
function T.mapSize(w: number, h: number): (number, number)
	local most = math.floor(w * 0.29) - 2 * T.MAP_GAP
	local high = math.min(math.clamp(math.floor(h * 0.3), 84, 240), most)
	for _ = 1, 2 do -- lần hai: đã biết bề ngang thật
		local wide = h < 480 and math.min(math.floor(high * 1.45), most) or high
		for _, b in (T.layout(w, h)) do
			if b.x + b.size / 2 > w - T.MAP_GAP - wide then
				high = math.min(high, math.floor(b.y - b.size / 2) - T.MAP_GAP - 6)
			end
		end
	end
	if high < 64 then -- màn 4 inch hết chỗ: giữ cỡ cũ, thà chạm góc nút KHÓA còn hơn không đọc được
		return 64, 64
	end
	return h < 480 and math.min(math.floor(high * 1.45), most) or high, high
end

-- thông báo giữa màn. Màn thấp mà đang có khung đồng đội thì thu lại cho khỏi chạm khung đó
function T.banner(w: number, h: number, mates: boolean)
	local x, y = w * 0.15, h * 0.34 - 27
	local mw, mh = T.mapSize(w, h)
	local mep = w - mw - 2 * T.MAP_GAP -- mép trái bản đồ nhỏ
	if h < 480 then -- màn thấp: nằm lọt giữa cột cấp + TÚI bên trái và cụm nút bên phải
		local left, right = math.max(x, 17 + math.clamp(w * 0.24, 214, 260)), w * 0.85
		local top = math.max(y, 76) -- chừa dòng sự kiện ở trên, mép dưới giữ nguyên
		local H = y + 54 - top
		right = top < mh + T.MAP_GAP + 2 and math.min(right, mep) or right
		for _, b in (T.layout(w, h)) do
			if b.y + b.size / 2 > top and b.y - b.size / 2 < top + H then
				right = math.min(right, b.x - b.size / 2 - 6)
			end
		end
		return { x = left, y = top, w = right - left, h = H }
	end
	if mates and x < T.MATES.x + T.MATES.w and y < 178 and y + 54 > T.MATES.y then
		return { x = x, y = 80, w = math.min(w * 0.7, mep - x), h = 40 }
	end
	return { x = x, y = y, w = y < mh + T.MAP_GAP + 2 and math.min(w * 0.7, mep - x) or w * 0.7, h = 54 }
end

-- khung "mình đang gục": dưới banner, giữa màn, né cần di chuyển (trái) và nút đánh (phải)
function T.fallen(w: number, h: number, touch: boolean)
	local H = 60
	if not touch then
		return { x = w / 2 - 150, y = math.floor(h * 0.6), w = 300, h = H }
	end
	local btns, jump = T.layout(w, h)
	btns.Nhay = jump
	local out
	for _, y in { math.floor(h * 0.6), math.ceil(h * 0.34) + 30 } do
		local left, right = math.ceil(w * 0.4) + 3, w - 12
		for _, b in btns do
			if b.y + b.size / 2 > y - 4 and b.y - b.size / 2 < y + H + 4 then
				right = math.min(right, math.floor(b.x - b.size / 2) - 6)
			end
		end
		local wide = math.min(right - left, math.max(170, math.floor(w * 0.2)), 300)
		out = { x = math.clamp(math.floor(w / 2 - wide / 2), left, math.max(left, right - wide)), y = y, w = wide, h = H }
		if wide >= 160 then
			break
		end
	end
	return out
end

-- khung gợi ý cho người mới. Không bao giờ hiện cùng lúc với banner, bảng đang mở, khung "mình đang gục".
-- Thường: dưới đồng hồ sương. Đang đánh boss: PC nằm sát dòng gợi ý phím, điện thoại nằm bên trái (dòng báo nhỏ tự lùi xuống), chừa giữa màn cho boss
T.TIP = 44 -- cao
function T.tip(w: number, h: number, touch: boolean, boss: boolean, mates: boolean)
	local H = T.TIP
	if boss and not touch then
		local wide = math.floor(math.min(460, w * 0.5))
		return { x = math.floor((w - wide) / 2), y = h - 36 - H, w = wide, h = H }
	end
	local side = { x = T.MATES.x, y = mates and 180 or T.MATES.y, w = math.floor(math.min(340, w / 2 - h * 0.24 - T.MATES.x)), h = H }
	if boss then
		return side
	end
	local y = 78
	local left, right = math.floor(w / 2 - 210), math.ceil(w / 2 + 210)
	left = math.max(left, math.ceil(14 + math.clamp(w * 0.24, 214, 260)))
	right = math.min(right, w - (T.mapSize(w, h)) - 14)
	for _, b in touch and (T.layout(w, h)) or {} do
		if b.y + b.size / 2 > y - 4 and b.y - b.size / 2 < y + H + 4 then
			right = math.min(right, math.floor(b.x - b.size / 2) - 6)
		end
	end
	if right - left < 180 then
		return side -- màn nhỏ nhất: giữa cột cấp và bản đồ không đủ chỗ cho một câu
	end
	return { x = left, y = y, w = right - left, h = H }
end

-- dòng sự kiện (SuKienView), ngay dưới đồng hồ. Màn thấp thì nút chiêu cuối lên tới đây: thu mép phải lại, lấn sang trái cho đủ chữ
function T.event(w: number, h: number, touch: boolean)
	local y, H = 52, 22
	local left, right = w * 0.29, w * 0.71
	for _, b in touch and (T.layout(w, h)) or {} do
		if b.y + b.size / 2 > y - 2 and b.y - b.size / 2 < y + H + 2 and b.x - b.size / 2 - 4 < right then
			left, right = math.min(left, 16 + w * 0.24), b.x - b.size / 2 - 4
		end
	end
	return { x = left, y = y, w = right - left, h = H }
end

-- những ô đã có chủ trên màn, mũi tên phải tránh: { trái, trên, phải, dưới }
-- event: dòng sự kiện đang hiện, tip: khung gợi ý đang hiện (kết quả T.tip). Không hiện thì khỏi chừa, chừa sẵn làm mũi tên trên điện thoại lệch hướng nhiều
function T.busy(w: number, h: number, touch: boolean, event: boolean?, tip)
	local m, f = T.MATES, T.fallen(w, h, touch)
	local mw, mh = T.mapSize(w, h)
	local e = event and T.event(w, h, touch)
	local list = {
		{ 0, 0, 12 + w * 0.24, 67 }, -- máu, thể lực, bình
		{ 0, 67, 13 + math.clamp(w * 0.24, 214, 260), 120 }, -- cấp, nút TÚI
		{ 0, 120, m.x + m.w + 2, 180 }, -- khung đồng đội
		{ w * 0.29, 0, w * 0.71, 50 }, -- đồng hồ sương / máu boss
		{ w * 0.15, h < 480 and 78 or h * 0.34 - 27, w * 0.85, h * 0.34 + 27 }, -- banner
		{ w - mw - 10, 0, w, mh + 10 }, -- bản đồ nhỏ
		{ w - mw - 60, 0, w - mw - 16, 50 }, -- nút DEV
		{ w * 0.3, h * 0.86 - 17, w * 0.7, h * 0.86 + 17 }, -- "sương đang rút máu"
		{ f.x, f.y, f.x + f.w, f.y + f.h },
	}
	if e then
		table.insert(list, { e.x, 50, e.x + e.w, e.y + e.h + 1 })
	end
	if tip then
		table.insert(list, { tip.x, tip.y, tip.x + tip.w, tip.y + tip.h })
	end
	if touch then
		local btns, jump = T.layout(w, h)
		btns.Nhay = jump
		if h >= 300 then -- màn nhỏ nhất hết chỗ: thà mũi tên lướt qua nút đồ dùng còn hơn đè lên câu gợi ý
			btns.DungDo, btns.DoiDo = T.items(w, h).use, T.items(w, h).swap
		end
		for _, b in btns do
			table.insert(list, { b.x - b.size / 2, b.y - b.size / 2, b.x + b.size / 2, b.y + b.size / 2 })
		end
		table.insert(list, { 0, 180, w * 0.4, h }) -- cần di chuyển
	else
		table.insert(list, { w - 216, h - 190, w, h - 30 }) -- đồ dùng, kỹ năng, chiêu cuối
		table.insert(list, { 0, h - 30, w, h }) -- dòng gợi ý phím
	end
	return list
end

-- đi từ mép màn vào tâm theo góc a (0 = lên, dương = sang phải), trả về chỗ trống đầu tiên và cách tâm bao xa (0 = không có)
local function ray(w: number, h: number, a: number, busy)
	local r = T.ARROW / 2
	local dx, dy = math.sin(a), -math.cos(a)
	local cx, cy = w / 2, h / 2
	local far = math.min(math.abs(dx) > 1e-4 and (cx - r - 1) / math.abs(dx) or math.huge, math.abs(dy) > 1e-4 and (cy - r - 1) / math.abs(dy) or math.huge)
	for d = far, 1, -1 do
		local x, y, free = cx + dx * d, cy + dy * d, true
		for _, b in busy do
			if x + r > b[1] and x - r < b[3] and y + r > b[2] and y - r < b[4] then
				free = false
				break
			end
		end
		if free then
			return { x = x, y = y, d = d }
		end
	end
	return { x = cx + dx * far, y = cy + dy * far, d = 0 }
end

-- chỗ đặt mũi tên ở mép màn: trả về hàm (góc) -> x, y. Hướng đó bị giao diện chiếm hết thì lấy hướng trống gần nhất.
-- Nhớ kết quả theo từng nấc 3 độ, mỗi nấc chỉ dò 1 lần
function T.edges(w: number, h: number, touch: boolean, event: boolean?, tip)
	local busy, rays, best = T.busy(w, h, touch, event, tip), {}, {}
	local need = math.min(w, h) * 0.3
	local function at(i: number)
		i %= 120
		rays[i] = rays[i] or ray(w, h, math.rad(i * 3), busy)
		return rays[i]
	end
	return function(a: number): (number, number)
		local i = math.floor(math.deg(a) / 3 + 0.5) % 120
		local got = best[i]
		if not got then
			got = at(i)
			local room = nil
			for k = 1, 25 do
				if got.d >= need then
					break
				end
				local p, q = at(i + k), at(i - k)
				got = p.d >= need and p or q.d >= need and q or got
				if got.d < need then -- chưa có chỗ xa tâm: tạm giữ chỗ trống xa nhất, còn hơn đè lên thứ khác
					room = (not room or p.d > room.d) and p or room
					room = q.d > room.d and q or room
				end
			end
			if got.d == 0 and room then
				got = room
			end
			best[i] = got
		end
		return got.x, got.y
	end
end

return T
