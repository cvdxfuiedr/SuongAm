-- Sự kiện trong ngày, hàm thuần: trận này có sự kiện gì, ngày mấy, giờ nào, xe tang đi đường nào, tàn lửa rơi đâu, kẻ săn nhắm ai.
-- Mỗi trận tối đa 1 sự kiện (Sương Đặc bậc 3 trở lên: mỗi ngày 1), tính theo seed của TRẬN (Run.seed), nên cùng seed thì lúc nào cũng ra y như nhau.
-- Toạ độ trong bảng tính từ mốc TamBanDo. Server chạy ở server/SuKien, hình ở client/SuKienView, chữ ở Chu/SuKien.
local FogLogic = script and require(script.Parent.FogLogic) or require("./FogLogic")
local DoKho = script and require(script.Parent.DoKhoLogic) or require("./DoKhoLogic")
local R = script and require(script.Parent.RunConfig) or require("./RunConfig")
local Rung = script and require(script.Parent.BanDoRung) or require("./BanDoRung")
local Dam = script and require(script.Parent.BanDoDam) or require("./BanDoDam")
local S = {}
local N = R.NHANH -- bài test cho ngày trôi nhanh thì giờ của sự kiện cũng phải theo

S.TIN = "SuKienTin" -- tên remote trong ReplicatedStorage.Mang
S.CHANCE = 0.7
S.DAYS = 2 -- rơi vào ngày 1 hoặc 2
S.ORDER = { "xetang", "tanlua", "kesan" }

-- Đoàn xe tang: đi từ đầu ngày, trước khi vòng 1 khép xong. Đang bị đánh thì xe đứng lại
S.XE = {
	at = 20 / N, speed = 6 * N,
	fog = 6, -- xe tan đi khi đã lún vào sương chừng này stud mà không ai đánh
	rest = 25, -- tới cuối đường thì đợi thêm chừng này giây rồi tan
	bac = 3, stones = 1, -- hạ hết lính: rương bậc này, mỗi người trong tầm chừng này viên đá mài
	range = 80,
	view = 120, -- xe đi ngang trong khoảng này thì mới hiện hình cho đỡ nặng máy
}
-- lính đi theo xe: { loại, lệch ngang, lệch dọc (dương = phía trước xe) }, theo số người trong đội
S.LINH = {
	{ { "LinhDaoNgu", -5.5, 3 }, { "LinhDaoNgu", 5.5, 3 }, { "XaThu", 0, -9 } },
	{ { "LinhDaoNgu", -5.5, 3 }, { "LinhDaoNgu", 5.5, 3 }, { "XaThu", 0, -9 }, { "LinhDaoNgu", 0, 11 } },
	{ { "LinhDaoNgu", -5.5, 3 }, { "LinhDaoNgu", 5.5, 3 }, { "XaThu", -4, -9 }, { "XaThu", 4, -9 }, { "LinhDaoNgu", 0, 11 } },
}
-- Map 2: thợ rừng và chó đưa xe gỗ chở quan tài. Đường ở BanDoRung (đã dò trên map thật: không vướng, không bậc)
S.LINH_RUNG = {
	{ { "ThoDotThan", -6, 3 }, { "ThoDotThan", 6, 3 }, { "ThoNemRiu", 0, -11 } },
	{ { "ThoDotThan", -6, 3 }, { "ThoDotThan", 6, 3 }, { "ThoNemRiu", 0, -11 }, { "ChoTro", 0, 12 } },
	{ { "ThoDotThan", -6, 3 }, { "ThoDotThan", 6, 3 }, { "ThoNemRiu", -4, -11 }, { "ThoNemRiu", 4, -11 }, { "ChoTro", 0, 12 } },
}
S.DUONG_RUNG = Rung.XE
-- Map 3: lính chèo thuyền đưa thuyền tang đi trên đường khô, nước cao hay rút đều đi được
S.LINH_DAM = {
	{ { "LinhCheoThuyen", -6, 3 }, { "LinhCheoThuyen", 6, 3 }, { "XaThu", 0, -11 } },
	{ { "LinhCheoThuyen", -6, 3 }, { "LinhCheoThuyen", 6, 3 }, { "XaThu", 0, -11 }, { "NamDiBo", 0, 12 } },
	{ { "LinhCheoThuyen", -6, 3 }, { "LinhCheoThuyen", 6, 3 }, { "XaThu", -4, -11 }, { "XaThu", 4, -11 }, { "NamDiBo", 0, 12 } },
}
S.DUONG_DAM = Dam.XE
-- Đường xe đi: theo mấy con đường lát đá của Map 1 (Map1Data.DUONG), một đầu ở rìa, một đầu ở cổng thành hay ngã ba lớn. Dài 1.500-2.300 stud:
-- đi 6 stud/giây từ giây 20 thì tới nơi trước lúc vòng 1 khép xong (giây 450). Bài Studio chayM1 kiểm đường trống
S.DUONG = {
	{ { -1470, 588 }, { -1235, 1117 }, { -639, 1205 }, { 20, 896 }, { 0, 640 } }, -- đường làng cháy -> cổng nam
	{ { 1354, 863 }, { 1230, 850 }, { 1060, 775 }, { 955, 775 }, { 925, 740 }, { 930, 560 }, { 928, 328 }, { 905, 180 }, { 896, 0 }, { 640, -14 } }, -- vườn quả -> tường vỡ phía đông. Cầu thu phí thì thấp quá, xe không lọt
	{ { 1235, -1058 }, { 1441, -500 }, { 896, 0 }, { 640, -14 } }, -- đường đông -> tường vỡ phía đông
	{ { -860, -777 }, { -560, -900 }, { -300, -930 }, { -270, -905 }, { -230, -905 }, { -195, -935 }, { -60, -1000 }, { 420, -900 }, { 600, -640 }, { 735, -210 }, { 740, -20 } }, -- vòng phía bắc thành, né trụ đá giữa ngã ba (-250, -960)
	{ { -1480, 240 }, { -1494, 86 }, { -1477, -60 }, { -1410, -411 }, { -860, -777 }, { -480, -430 } }, -- đường tây -> cổng phụ tây bắc
}

if R.MAP == 2 then
	S.LINH, S.DUONG = S.LINH_RUNG, S.DUONG_RUNG
elseif R.MAP == 3 then
	S.LINH, S.DUONG = S.LINH_DAM, S.DUONG_DAM
end

-- Mưa tàn lửa: chọn 1 trong 2 lúc, đều là lúc sương đang đứng yên
S.MUA = {
	at = { 100 / N, 470 / N }, secs = 45, warn = 4, -- báo trước chừng này giây rồi mới rơi
	every = 1.15, faster = { 1, 0.7, 0.55 }, -- giãn cách giữa 2 tàn lửa, nhân theo số người
	tell = 1.6, r = 6, damage = 34, -- vòng báo hiện chừng này giây rồi mới nổ
	near = 24, -- rơi quanh người chơi trong khoảng này
	aim = 0.35, -- phần rơi thẳng vào chỗ người đang đứng
	souls = 12, -- Đốm Sáng mỗi chỗ rơi (cả đội đều nhận)
	stones = { 7, 19 }, -- tàn lửa thứ mấy có đá mài
	keep = 25, reach = 5.5, -- nằm lại chừng này giây, đi vào khoảng này là nhặt
}

-- Kẻ săn: lúc sương đứng yên giữa ngày
S.SAN = {
	at = 470 / N, warn = 5, secs = 60,
	tries = 8, -- tới giờ mà không có chỗ nào cho nó đứng thì thử lại chừng này giây
	from = { 24, 34 }, -- hiện ra cách con mồi chừng này
	lost = 62, -- xa con mồi hơn chừng này thì nhảy tới gần
	souls = 260, stones = 1, bac = 3, range = 80,
	mate = 90, -- con mồi gục: đổi sang đồng đội đứng trong khoảng này, không có ai thì nó bỏ đi
}

-- bộ số ngẫu nhiên lặp lại được. salt: mỗi việc một dãy riêng
function S.rng(seed: number, salt: number): () -> number
	local h = (math.floor(math.abs(seed)) % 1000003 * 48271 + salt * 7919 + 11) % 2147483647
	h = math.max(1, h)
	for _ = 1, 6 do
		h = h * 16807 % 2147483647
	end
	return function()
		h = h * 16807 % 2147483647
		return (h - 1) / 2147483646
	end
end

local function pickOf(rand, list)
	return list[math.min(#list, math.floor(rand() * #list) + 1)]
end

-- sự kiện của trận: { kind, day, at } hoặc nil
function S.pick(seed: number)
	local rand = S.rng(seed, 1)
	if rand() >= S.CHANCE then
		return nil
	end
	local kind = pickOf(rand, S.ORDER)
	local day = math.min(S.DAYS, math.floor(rand() * S.DAYS) + 1)
	return { kind = kind, day = day, at = S.timeOf(kind, rand()) }
end

-- mọi sự kiện của trận. Thường thì nhiều nhất 1, Sương Đặc từ bậc 3: ngày 1 và ngày 2 mỗi ngày một loại khác nhau
function S.list(seed: number, kho: number?): { any }
	local first = S.pick(seed)
	if not DoKho.has(kho or 0, "sukien") then
		return first and { first } or {}
	end
	local rand, left = S.rng(seed * 31 + 17, 6), table.clone(S.ORDER) -- trộn lại seed: hai dãy chỉ khác salt thì ra số đi đôi với nhau
	local function take(kind: string, day: number)
		table.remove(left, table.find(left, kind))
		return { kind = kind, day = day, at = S.timeOf(kind, rand()) }
	end
	first = first or take(pickOf(rand, left), 1)
	if #left == #S.ORDER then
		table.remove(left, table.find(left, first.kind))
	end
	local second = take(pickOf(rand, left), S.DAYS + 1 - first.day)
	return first.day == 1 and { first, second } or { second, first }
end

function S.timeOf(kind: string, roll: number): number
	return kind == "xetang" and S.XE.at or kind == "kesan" and S.SAN.at or S.MUA.at[roll < 0.5 and 1 or 2]
end

-- ===== xe tang =====
local function length(route): number
	local n = 0
	for i = 2, #route do
		n += math.sqrt((route[i][1] - route[i - 1][1]) ^ 2 + (route[i][2] - route[i - 1][2]) ^ 2)
	end
	return n
end
S.length = length

-- xe đi được gone stud thì ở đâu, quay hướng nào (yaw = 0 nhìn về -Z), đã hết đường chưa
function S.along(route, gone: number): (number, number, number, boolean)
	local left = math.max(0, gone)
	for i = 2, #route do
		local a, b = route[i - 1], route[i]
		local dx, dz = b[1] - a[1], b[2] - a[2]
		local d = math.sqrt(dx * dx + dz * dz)
		if left < d or i == #route then
			local k = math.min(1, left / d)
			return a[1] + dx * k, a[2] + dz * k, math.atan2(-dx, -dz), left >= d
		end
		left -= d
	end
	return route[1][1], route[1][2], 0, true
end

-- hướng xe quay từ từ ở khúc cua, server và client tính như nhau
function S.heading(route, gone: number): number
	local x1, z1 = S.along(route, gone - 3)
	local x2, z2 = S.along(route, gone + 3)
	local dx, dz = x2 - x1, z2 - z1
	if dx * dx + dz * dz < 0.01 then
		local _, _, yaw = S.along(route, gone)
		return yaw
	end
	return math.atan2(-dx, -dz)
end

-- đường của trận này: bốc 1 trong S.DUONG, đi chiều nào mà cuối đường gần vòng sương 1 nhất, để càng về cuối càng còn trong vùng sáng.
-- ring = vòng 1 { x, z, r } cùng hệ toạ độ với bảng. Đầu đường nào nằm ngoài vòng thì vẫn kịp vì sương chưa khép tới
function S.route(seed: number, ring): { any }
	local list = pickOf(S.rng(seed, 2), S.DUONG)
	local function far(p): number
		return FogLogic.outside(ring, p[1], p[2])
	end
	local out = {}
	if far(list[1]) < far(list[#list]) then
		for i = #list, 1, -1 do
			table.insert(out, list[i])
		end
	else
		out = table.clone(list)
	end
	return out
end

-- ===== mưa tàn lửa =====
-- chỗ rơi kế tiếp quanh một người còn sống. ok(x, z) = chỗ đó rơi được (trong vùng sáng, có đất, không chồng lên vòng khác)
function S.ember(rand: () -> number, people: { any }, ok: (number, number) -> boolean): (number?, number?)
	local up = {}
	for _, p in people do
		if not p.dead then
			table.insert(up, p)
		end
	end
	if #up == 0 then
		return nil
	end
	for try = 1, 8 do
		local p = pickOf(rand, up)
		local a, k = rand() * 2 * math.pi, rand()
		local r = try == 1 and k < S.MUA.aim and k * 4 or 5 + math.sqrt(rand()) * (S.MUA.near - 5)
		local x, z = p.x + math.cos(a) * r, p.z + math.sin(a) * r
		if ok(x, z) then
			return x, z
		end
	end
	return nil
end

-- ===== kẻ săn =====
-- nhắm ai: bốc theo seed trong những người còn đứng, xếp theo UserId để thứ tự vào game không đổi kết quả
function S.hunted(seed: number, people: { any }): any
	local up = {}
	for _, p in people do
		if not p.dead then
			table.insert(up, p)
		end
	end
	if #up == 0 then
		return nil
	end
	table.sort(up, function(a, b)
		return a.id < b.id
	end)
	return pickOf(S.rng(seed, 3), up)
end

-- con mồi gục hoặc rời game: đồng đội gần chỗ kẻ săn nhất còn trong tầm. nil = nó bỏ đi
function S.nextPrey(x: number, z: number, people: { any }): any
	local best, far = nil, S.SAN.mate
	for _, p in people do
		local d = math.sqrt((p.x - x) ^ 2 + (p.z - z) ^ 2)
		if not p.dead and d <= far then
			best, far = p, d
		end
	end
	return best
end

return S
