-- Bố cục map lớn, hàm thuần: chỗ nào cố định, chỗ nào xáo theo seed của TRẬN. Cùng seed thì lúc nào cũng ra y như nhau.
-- Mọi toạ độ ở đây đo từ mốc TamBanDo (x sang đông, z xuống nam). tools/tao-map-lon.mjs đọc chính các bảng này để dựng địa hình,
-- server/BoCuc dựng công trình theo B.plan. Đổi vị trí ô thì phải chạy lại tools/tao-map-lon.mjs rồi tests/map-lon.mjs.
local R = script and require(script.Parent.RunConfig) or require("./RunConfig")
local B = {}

B.HALF = 1200
B.LAU_DAI = 150 -- nửa cạnh lâu đài (kể cả tường). Vùng quanh nó tới 280 không có ô nào
B.NUA = { L = 100, V = 60, M = 60, N = 40, G = 40, B = 40, T = 20, R = 20, SB = 80, XP = 20, K = 10 } -- nửa cạnh từng cỡ ô

-- Các ô. Tên ô = chữ + số thứ tự (N5). Không ô nào đè nhau, đè đường, suối hay vực
B.O = {
	L = { -- lớn: pháo đài, thị trấn
		{ 620, 180 }, { -260, -700 }, { -300, 500 },
	},
	V = { -- vừa: trại chính, nhà thờ lớn, phế tích
		{ 180, -420 }, { 980, 620 }, { -1020, -140 }, { -900, 1060 }, { 940, -1060 }, { -20, 580 }, { -660, -1060 }, { 1060, -300 },
		{ 460, 1060 },
	},
	M = { -- chân núi: hầm mỏ
		{ 580, -500 }, { -740, 780 }, { 460, 820 }, { -1060, -1060 },
	},
	N = { -- nhỏ: trại, nhà nguyện, tháp ấn, chòi. Ô 2i-1 và 2i nằm cạnh chỗ bắt đầu thứ i
		{ -920, -800 }, { -1080, -480 }, { -480, -1000 }, { -80, -1080 }, { 600, -1000 }, { 280, -1080 }, { 920, -680 }, { 1080, -1000 },
		{ 1000, 280 }, { 960, -120 }, { 600, 1000 }, { 1000, 960 }, { -480, 1000 }, { -80, 1080 }, { -1000, 840 }, { -960, 440 },
		{ 360, 200 }, { -120, -400 }, { -560, 0 }, { 440, -400 }, { -120, 440 }, { -600, -480 },
	},
	G = { -- nghĩa địa: hầm mộ khóa
		{ -600, -120 }, { 120, 840 }, { 520, -760 }, { -1080, 1080 }, { 1080, 480 }, { -960, -920 }, { 360, 80 },
	},
	B = { -- bãi trống: boss ngoài map
		{ 480, -200 }, { 240, 1080 }, { -800, -160 }, { -880, 880 }, { -200, -1080 }, { 800, -1080 }, { 1080, 800 }, { -1080, -920 },
		{ 120, 400 }, { 1080, 40 }, { -240, -480 }, { 320, -760 },
	},
	T = { -- Trụ Chuông
		{ 780, 740 }, { -340, -220 }, { 340, -860 }, { -780, 900 }, { 20, 900 }, { 20, 420 }, { 300, -340 }, { -860, -700 },
		{ 820, -700 }, { -820, 100 }, { -260, -860 }, { 780, 60 },
	},
	R = { -- lò rèn
		{ 260, 540 }, { -1060, 140 }, { 1020, -500 }, { -140, -940 }, { -580, 1100 },
	},
}
B.SAN_BOSS = {
	{ 720, -240 }, { 160, -840 }, { -760, -480 }, { -800, 240 }, { -160, 760 }, { 560, 560 },
}
B.XUAT_PHAT = {
	{ -1060, -740 }, { -340, -1060 }, { 460, -1060 }, { 1060, -740 }, { 1060, 140 }, { 740, 1060 }, { -340, 1060 }, { -1060, 700 },
}
B.KHO = { -- góc khuất: kho báu, bọ đeo bùa
	{ -700, -300 }, { -60, -840 }, { 760, -920 }, { 960, -560 }, { 830, 290 }, { 380, 640 },
	{ 840, 860 }, { -60, 940 }, { -410, 900 }, { -860, 600 }, { -1080, 300 }, { 380, -120 },
	{ -290, 350 }, { -560, -820 },
}

-- Địa hình cố định
B.SUOI = { { -840, -1240 }, { -840, -960 }, { -680, -800 }, { -440, -560 }, { -440, 240 }, { -560, 400 }, { -560, 800 }, { -680, 960 }, { -680, 1240 } }
B.VUC = { { 320, -680, 560, -640 }, { 520, -640, 800, -600 } } -- x0, z0, x1, z1. Rơi xuống thì được đưa về mép (server/DiChuyenMap)
B.VUC_SAU = 60
B.CAU = { { 420, -660, 14 } } -- cầu bắc qua vực: x, z, rộng
-- đoạn đường mòn: x0, z0, x1, z1
B.DUONG = {
	{ -1100, -780, -1100, -620 }, { -1100, -780, -1020, -860 }, { -1100, -620, -660, -180 }, { -1100, 660, -1100, 700 }, { -1100, 660, -940, 500 },
	{ -1020, -860, -800, -860 }, { -940, 500, -540, 500 }, { -900, -420, -900, 500 }, { -800, -860, -720, -940 }, { -720, -940, -420, -940 },
	{ -660, -180, -400, -180 }, { -540, 500, -220, 180 }, { -540, 500, -380, 660 }, { -420, -940, -380, -980 }, { -420, 380, -420, 500 },
	{ -400, -180, -220, 0 }, { -380, -1060, -380, -500 }, { -380, -1020, 380, -1020 }, { -380, -500, -100, -220 }, { -380, 660, -380, 1060 },
	{ -380, 780, -220, 620 }, { -220, -180, -220, 180 }, { -220, -180, -180, -220 }, { -220, 180, -180, 220 }, { -220, 620, -180, 620 },
	{ -180, -220, 180, -220 }, { -180, 220, 180, 220 }, { -180, 380, -180, 620 }, { -180, 380, -20, 220 }, { 0, -400, 260, -660 },
	{ 0, -400, 0, -220 }, { 60, 220, 180, 340 }, { 180, -220, 220, -180 }, { 180, 220, 220, 180 }, { 180, 340, 180, 380 },
	{ 180, 380, 700, 900 }, { 220, -180, 220, 180 }, { 220, -60, 500, -340 }, { 220, 0, 880, 0 }, { 260, -900, 420, -1060 },
	{ 260, -900, 260, -660 }, { 400, 0, 420, 20 }, { 420, -1060, 420, -1020 }, { 420, -1020, 700, -740 }, { 420, 20, 420, 100 },
	{ 420, 100, 500, 180 }, { 500, -340, 700, -340 }, { 700, -740, 1020, -740 }, { 700, -340, 1020, -660 }, { 700, 460, 1020, 140 },
	{ 700, 460, 700, 1060 }, { 880, -520, 880, 0 }, { 880, 0, 1020, 140 }, { 1020, -740, 1020, -660 },
}
B.COT_GIO = { -- đứng vào là bị hất lên. Hai cái đầu nằm sát tường lâu đài, đủ cao để đáp lên mặt tường
	{ -172, -100 }, { 172, 104 },
	{ 490, -596 }, { 490, -732 }, { 660, -560 }, { 660, -680 }, { -660, -560 }, { -700, 560 },
	{ 700, 320 }, { 80, 720 }, { -60, -620 }, { -1040, -300 },
}
B.DAY_GIO = { -- hai đầu dây, đi được cả hai chiều
	{ { -1000, -820 }, { -300, -360 } }, { { -1020, 540 }, { -320, 320 } }, { { 1000, -820 }, { 300, -260 } },
	{ { 860, 940 }, { 300, 300 } }, { { -550, -590 }, { -930, 120 } }, { { 640, -900 }, { 960, -420 } },
}

B.LOAI_LON = { PhaoDai = true, ThiTran = true, NhaThoLon = true, PheTich = true, TraiChinh = true, HamMo = true, Thap = true } -- thấy trên bản đồ từ đầu trận
B.KIEU = { Trai = 3, TraiChinh = 2, NhaNguyen = 2, NhaThoLon = 1, PhaoDai = 2, PheTich = 2, HamMo = 1, Thap = 2, ThiTran = 1, Choi = 3, Nguc = 2, LoRen = 1, TruChuong = 2, BossMap = 2 }

B.CHAT = { TraiChinh = true, NhaThoLon = true, PhaoDai = true, PheTich = true } -- mấy loại này mang chất (ChatLogic): đồ trong đó hay ra đúng chất đó, bản đồ có chấm màu
local CHAT = { "lua", "set", "thanh", "mau", "bang", "doc" } -- như ChatLogic.ORDER

-- vùng của một chỗ: rung (rừng chết) | dam (đầm) | nui (đá) | dong (đồng tro) | thanh (quanh lâu đài)
function B.vung(x: number, z: number): string
	if math.max(math.abs(x), math.abs(z)) < 380 and x > -440 then
		return "thanh"
	elseif x < -440 or x < -560 and z > 300 then
		return z < 60 and "rung" or "dam"
	end
	return z < 40 and "nui" or "dong"
end

-- bộ số ngẫu nhiên lặp lại được, mỗi việc (salt) một dãy riêng để thêm việc mới không làm xáo việc cũ
function B.rng(seed: number, salt: number): () -> number
	local s = type(seed) == "number" and seed == seed and math.abs(seed) < 2 ^ 52 and math.floor(math.abs(seed)) or 1
	local h = (s % 1000003 * 48271 + salt * 104729 + 7) % 2147483646 + 1
	for _ = 1, 8 do
		h = h * 48271 % 2147483647
	end
	return function()
		h = h * 48271 % 2147483647
		return (h - 1) / 2147483646
	end
end

local function int(rand, a: number, b: number): number
	return math.min(b, a + math.floor(rand() * (b - a + 1)))
end

local function shuffled(rand, list)
	local out = table.clone(list)
	for i = #out, 2, -1 do
		local j = int(rand, 1, i)
		out[i], out[j] = out[j], out[i]
	end
	return out
end

local function dist(a, b): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

-- bốc n ô trong free, cố cho các ô cùng loại xa nhau (kể cả các ô already). Bốc rồi thì lấy ra khỏi free
local function spread(rand, free, n: number, already, gap: number)
	local out = {}
	local order = shuffled(rand, free)
	while #out < n and #order > 0 do
		local best, score
		for i, o in order do
			local near = math.huge
			for _, list in { already, out } do
				for _, q in list do
					near = math.min(near, dist(o, q))
				end
			end
			if near >= gap then
				best = i
				break
			elseif not score or near > score then
				best, score = i, near
			end
		end
		local o = table.remove(order, best :: number)
		table.insert(out, o)
		table.remove(free, table.find(free, o) :: number)
	end
	return out
end

-- quân của một trại, theo độ khó 1..3 của chỗ đó (Attribute của mốc Trai)
local QUAN = {
	{ { 3, 2, 0 }, { 4, 0, 1 }, { 2, 3, 0 }, { 3, 1, 1 } },
	{ { 3, 1, 2 }, { 4, 1, 1 }, { 3, 2, 1 } },
	{ { 4, 2, 2 }, { 5, 1, 2 }, { 4, 3, 1 } },
}
function B.quan(rand, bac: number, elite: boolean?)
	local q = QUAN[bac][int(rand, 1, #QUAN[bac])]
	return { Bac = bac, Linh = q[1], Cho = q[2], Xa = q[3], TinhNhue = elite or bac >= 3 or bac == 2 and rand() < 0.4 }
end

local function slots(kind: string)
	local out = {}
	for i, p in B.O[kind] do
		table.insert(out, { id = kind .. i, x = p[1], z = p[2] })
	end
	return out
end

-- quay mặt trước (-Z) về giữa map, tròn theo góc vuông
local function inward(x: number, z: number): number
	if math.abs(x) > math.abs(z) then
		return x > 0 and 90 or -90
	end
	return z > 0 and 0 or 180
end

-- ===== bố cục của một trận =====
-- { seed, xuatPhat = { i, x, z, yaw }, sanBoss = { { i, x, z, yaw } x3 },
--   o = { { id, loai, x, z, yaw, vung, kieu, quan = { Bac, Linh, Cho, Xa, TinhNhue }?, ngay = 1|2 (boss ngoài map) } },
--   khoBau = { { x, z, o = id pháo đài } }, bo = { { x, z, o } }, lauDai = { san, ham, noc } số 1..3 / 0..1 để bốc quân và boss }
function B.plan(seed: number)
	local out: any = { seed = seed, o = {}, sanBoss = {}, khoBau = {}, bo = {} }
	local yawRand, kindRand, quanRand = B.rng(seed, 2), B.rng(seed, 3), B.rng(seed, 4)
	local function put(slot, loai: string, extra)
		local o: any = {
			id = slot.id, loai = loai, x = slot.x, z = slot.z, yaw = (int(yawRand, 1, 4) - 1) * 90,
			vung = B.vung(slot.x, slot.z), kieu = int(kindRand, 1, B.KIEU[loai]),
		}
		for k, v in extra or {} do
			o[k] = v
		end
		table.insert(out.o, o)
		return o
	end

	-- chỗ bắt đầu, sân boss từng đêm
	local rand = B.rng(seed, 1)
	local xp = int(rand, 1, #B.XUAT_PHAT)
	local start = { x = B.XUAT_PHAT[xp][1], z = B.XUAT_PHAT[xp][2] }
	out.xuatPhat = { i = xp, x = start.x, z = start.z, yaw = inward(start.x, start.z) }
	local sites = {}
	for i, p in B.SAN_BOSS do
		sites[i] = { i = i, x = p[1], z = p[2], yaw = inward(p[1], p[2]) }
	end
	sites = shuffled(rand, sites)
	for i = 1, 3 do
		out.sanBoss[i] = sites[i]
	end

	-- lâu đài
	rand = B.rng(seed, 5)
	out.lauDai = { san = int(rand, 1, 3), ham = rand(), noc = rand() }
	table.insert(out.o, { id = "LD", loai = "LauDai", x = 0, z = 0, yaw = 0, vung = "thanh", kieu = out.lauDai.san })

	-- ô nhỏ: cạnh chỗ bắt đầu luôn có một trại dễ và một nhà nguyện
	rand = B.rng(seed, 6)
	local n = slots("N")
	local easy, chapel = n[xp * 2 - 1], n[xp * 2]
	table.remove(n, xp * 2)
	table.remove(n, xp * 2 - 1)
	local chapels = spread(rand, n, rand() < 0.15 and 3 or 2, { chapel }, 700)
	table.insert(chapels, 1, chapel)
	local towers = spread(rand, n, 3, {}, 700)
	local camps = spread(rand, n, int(rand, 7, 9), { easy }, 330)
	table.insert(camps, 1, easy)
	local huts = spread(rand, n, math.min(#n, int(rand, 4, 6)), {}, 500)
	for i, s in camps do
		local d = math.max(math.abs(s.x), math.abs(s.z)) -- càng gần lâu đài càng khó
		put(s, "Trai", { quan = i == 1 and { Bac = 1, Linh = 3, Cho = 1, Xa = 0, TinhNhue = false } or B.quan(quanRand, d < 520 and 3 or d < 900 and 2 or 1) })
	end
	for _, s in chapels do
		put(s, "NhaNguyen")
	end
	for _, s in towers do
		put(s, "Thap")
	end
	for _, s in huts do
		put(s, "Choi")
	end

	-- ô vừa, ô lớn
	rand = B.rng(seed, 7)
	local v = slots("V")
	for _, s in spread(rand, v, 2, {}, 900) do
		put(s, "TraiChinh", { quan = B.quan(quanRand, math.max(math.abs(s.x), math.abs(s.z)) < 700 and 3 or 2, true) })
	end
	for _, s in spread(rand, v, 2, {}, 900) do
		put(s, "NhaThoLon")
	end
	for _, s in spread(rand, v, 4, {}, 500) do
		put(s, "PheTich")
	end
	local forts = shuffled(rand, slots("L"))
	put(forts[1], "PhaoDai")
	put(forts[2], "PhaoDai")
	if rand() < 0.6 then
		put(forts[3], "ThiTran")
	end
	for _, s in spread(rand, slots("M"), int(rand, 2, 3), {}, 700) do
		put(s, "HamMo")
	end
	for _, s in spread(rand, slots("G"), 5, {}, 500) do
		put(s, "Nguc")
	end
	for _, s in spread(rand, slots("R"), 2, {}, 900) do
		put(s, "LoRen")
	end

	-- Trụ Chuông: bỏ bớt nhiều nhất 2 trụ, không bỏ trụ gần chỗ bắt đầu
	rand = B.rng(seed, 8)
	local bells = slots("T")
	for _ = 1, int(rand, 0, 2) do
		local i = int(rand, 1, #bells)
		if dist(bells[i], start) > 450 then
			table.remove(bells, i)
		end
	end
	for _, s in bells do
		put(s, "TruChuong")
	end

	-- boss ngoài map: ngày 1 có 2-3 con, ngày 2 thêm cho đủ 7-8 con. Không đứng ngay chỗ bắt đầu
	rand = B.rng(seed, 9)
	local fields = {}
	for _, s in slots("B") do
		if dist(s, start) > 300 then
			table.insert(fields, s)
		end
	end
	local early = spread(rand, fields, int(rand, 2, 3), {}, 900)
	local late = spread(rand, fields, int(rand, 7, 8) - #early, early, 450)
	for day, list in { early, late } do
		for _, s in list do
			put(s, "BossMap", { ngay = day })
		end
	end

	-- kho báu và bọ đeo bùa: chỗ khuất gần pháo đài, chỉ hiện khi đọc bản đồ trong đó
	rand = B.rng(seed, 10)
	local hide = {}
	for i, p in B.KHO do
		hide[i] = { x = p[1], z = p[2] }
	end
	local function closest(o)
		table.sort(hide, function(a, b)
			return dist(a, o) < dist(b, o)
		end)
		local p = table.remove(hide, int(rand, 1, 2)) :: any
		return { x = p.x, z = p.z, o = o.id }
	end
	for i, s in { forts[1], forts[2] } do
		table.insert(out.khoBau, closest(s))
		table.insert(out.bo, closest(s))
		if i == 2 and rand() < 0.5 then
			table.insert(out.bo, closest(s))
		end
	end

	-- chất của địa điểm: xáo cả 6 rồi chia lần lượt, trận nào cũng đủ 6 chất
	rand = B.rng(seed, 11)
	local pool = {}
	for _, o in out.o do
		if B.CHAT[o.loai] then
			if #pool == 0 then
				pool = shuffled(rand, CHAT)
			end
			o.chat = table.remove(pool)
		end
	end
	return out
end

-- tên Model trong art/CongTrinh.rbxm
function B.model(o): string
	return o.loai .. "_" .. o.kieu
end

if R.MAP == 2 then
	require(script.Parent.RungMap).apply(B)
end

return B
