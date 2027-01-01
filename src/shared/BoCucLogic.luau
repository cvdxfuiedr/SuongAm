-- Bố cục một trận trên Map 1 "Thành Chuông Câm", hàm thuần: chỗ nào cố định, chỗ nào xáo theo seed của TRẬN. Cùng seed thì lúc nào cũng ra y như nhau.
-- Công trình, đường, tường nằm sẵn trong map, toạ độ mọi điểm lấy ở Map1Data (x sang đông, z xuống nam, tâm map là 0, 0).
-- Mỗi trận khác nhau ở: chỗ bắt đầu, 3 trong 6 sân boss và thứ tự, quân từng trại, boss nhỏ, chất của chỗ boss nhỏ, chỗ đứng của boss ngoài map.
local D = script and require(script.Parent.Map1Data) or require("./Map1Data")
local R = script and require(script.Parent.RunConfig) or require("./RunConfig")
local B = {}

B.HALF = D.HALF

-- Map 1 không có mấy thứ này (vực, cầu, cột gió, dây gió của map cũ): để bảng rỗng cho chỗ nào còn đọc
B.VUC = {} :: { any }
B.CAU = {} :: { any }
B.COT_GIO = {} :: { any }
B.DAY_GIO = {} :: { any }

B.LOAI_LON = { BossNho = true } -- thấy trên bản đồ từ đầu trận
B.CHAT = { BossNho = true } -- sáu chỗ có boss nhỏ mang chất (ChatLogic): đồ ở đó, rương quanh đó hay ra đúng chất ấy
local CHAT = { "lua", "set", "thanh", "mau", "bang", "doc" } -- như ChatLogic.ORDER

-- Boss ngoài map đứng ở đâu: bãi phẳng trong đĩa bán kính 26 không vướng gì (đo bằng tia trong Studio, bài chayM1 kiểm lại), cách mọi trại từ 110 stud.
-- y = mặt đất. Số thứ tự là id nên chỉ thêm vào cuối. 1-6 là sân boss đêm: sân nào trận này không dùng thì mới tính
B.BAI = {} :: { any }
for i, p in D.DIEM.SanBoss do
	B.BAI[i] = { x = p.x, y = p.cao, z = p.z, san = i, ten = p.ten }
end
for _, p in {
	{ 8, 0.8, 1134, "Cây Treo Xác" }, { 1168, 0, -235, "Trạm Gác Đổ Phía Đông" }, { -1096, 1.2, -619, "Vòng Đá Cổ" },
	{ -1485, 0.3, -164, "Trạm Gác Đổ Phía Tây" }, { 916, 0, -994, "Xe Đá Đổ" }, { 1223, 0, -600, "Ruộng Bù Nhìn" },
	{ 62, 0, -709, "Mảng Tường Bắn Rơi" }, { -1395, 2.1, 1379, "Nghĩa Địa Làng" }, { 311, 6.2, 775, "Bãi Quân Tan" },
	{ -347, 0, -720, "Nhịp Cầu Rơi" }, { -619, 1, -607, "Xe Tiếp Tế Bỏ Lại" }, { 1503, 0, -1409, "Trại Ngựa Chết" },
	{ 660, 0, -1474, "Bãi Đá Tế" }, { -1256, 0, 1076, "Bia Đầu Làng" }, { 297, 0, 1112, "Giếng Khô Ngã Ba" },
} do
	table.insert(B.BAI, { x = p[1], y = p[2], z = p[3], ten = p[4] })
end
B.XA_XUAT_PHAT = 400 -- boss ngoài map cách chỗ bắt đầu ít nhất chừng này
B.XA_SAN = 230 -- và cách tâm sân boss của trận: lòng sân 140 + dây xích 62 + một ít

-- vùng của một chỗ: thanh (trong tường thành và dải chân tường) | dong (đồng, sông phía nam và đông) | nui (đồi đá, mỏ đông bắc) | rung (rừng khô phía tây) | lang (làng cháy tây nam)
function B.vung(x: number, z: number): string
	if x * x + z * z < 640 * 640 then
		return "thanh"
	elseif x < 0 and z < 600 or x < -1300 and z < 900 then
		return "rung"
	elseif x < -300 and z >= 600 then
		return "lang"
	end
	return x > 0 and z < -350 and "nui" or "dong"
end

-- góc quay (độ) để mặt trước (-Z) của vật đứng ở (x, z) nhìn về (tx, tz)
function B.huong(x: number, z: number, tx: number, tz: number): number
	return math.deg(math.atan2(x - tx, z - tz))
end

-- quay ra con đường gần nhất: người vẽ đặt sạp, trụ chuông, nhà nguyện theo đúng luật này (RADUONG trong tools/map1/cho-nho.luau)
function B.raDuong(x: number, z: number): number
	local best, bx, bz = math.huge, 0, 0
	for _, road in D.DUONG do
		for i = 1, #road.diem - 1 do
			local ax, az = road.diem[i][1], road.diem[i][2]
			local ux, uz = road.diem[i + 1][1] - ax, road.diem[i + 1][2] - az
			local t = math.clamp(((x - ax) * ux + (z - az) * uz) / math.max(ux * ux + uz * uz, 1e-6), 0, 1)
			local qx, qz = ax + ux * t, az + uz * t
			local d = math.sqrt((x - qx) ^ 2 + (z - qz) ^ 2)
			if d < best and d > 3 then
				best, bx, bz = d, qx, qz
			end
		end
	end
	return B.huong(x, z, bx, bz)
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

-- quân của một trại, theo độ khó 1..3 của chỗ đó (Bac trong Map1Data)
local QUAN = {
	{ { 3, 2, 0 }, { 4, 0, 1 }, { 2, 3, 0 }, { 3, 1, 1 } },
	{ { 3, 1, 2 }, { 4, 1, 1 }, { 3, 2, 1 } },
	{ { 4, 2, 2 }, { 5, 1, 2 }, { 4, 3, 1 } },
}
function B.quan(rand, bac: number, elite: boolean?)
	local q = QUAN[bac][int(rand, 1, #QUAN[bac])]
	return { Bac = bac, Linh = q[1], Cho = q[2], Xa = q[3], TinhNhue = elite or bac >= 3 or bac == 2 and rand() < 0.4 }
end

-- quay về giữa map, tròn theo góc vuông (dời sân boss chỉ quay từng góc vuông)
local function inward(x: number, z: number): number
	if math.abs(x) > math.abs(z) then
		return x > 0 and 90 or -90
	end
	return z > 0 and 0 or 180
end

-- hướng của mấy thứ dựng sẵn trong map mà không theo luật raDuong
local QUAY = {
	NhaNguyen1 = B.huong(0, 0, 0.669, 0.743), -- nhà nguyện trong nghĩa địa (tools/map1/nghia-dia.luau)
	LoRen1 = B.huong(0, 0, -0.499, 0.867), -- tools/map1/san-tap.luau
	TruChuong1 = 180, -- trên nền tháp
}

local MA = { Trai = "T", BossNho = "BN", LaiBuon = "LB", TruChuong = "TC", NhaNguyen = "NN", LoRen = "LR" }
B.NHA_NGUYEN = 3 -- mỗi trận chừng này nhà nguyện còn đèn trong 7 cái
B.THU_TU = { "Trai", "BossNho", "LaiBuon", "TruChuong", "NhaNguyen", "LoRen" }

-- ===== bố cục của một trận =====
-- { seed, xuatPhat = { i, x, z, yaw }, sanBoss = { { i, x, z, yaw } x3 }, khoBau = {}, bo = {},
--   o = { { id, loai, i, x, y, z, yaw, vung, ten, khu?, chat?, quan = { Bac, Linh, Cho, Xa, Qua, TinhNhue, Doi }?, ngay = 1|2 (boss ngoài map) } } }
function B.plan(seed: number)
	local out: any = { seed = seed, o = {}, sanBoss = {}, khoBau = {}, bo = {} }

	-- chỗ bắt đầu, sân boss từng đêm
	local rand = B.rng(seed, 1)
	local first = D.DIEM.XuatPhat[int(rand, 1, #D.DIEM.XuatPhat)]
	out.xuatPhat = { i = first.i, x = first.x, z = first.z, yaw = B.huong(first.x, first.z, 0, 0) }
	for k, p in shuffled(rand, D.DIEM.SanBoss) do
		if k <= 3 then
			out.sanBoss[k] = { i = p.i, x = p.x, z = p.z, yaw = inward(p.x, p.z) }
		end
	end

	-- trại gần chỗ bắt đầu nhất (mà người vẽ không ghi sẵn quân) luôn dễ
	local easy
	for _, p in D.DIEM.Trai do
		if not p.Linh and p.DiaDiem ~= "LauDai" and (not easy or dist(p, first) < dist(easy, first)) then
			easy = p
		end
	end

	-- trận này nhà nguyện nào còn đèn (cầu nguyện được): map có 7, mở cả thì đêm nào cũng đầy bình
	local lit = {}
	for k, p in shuffled(B.rng(seed, 6), D.DIEM.NhaNguyen) do
		lit[p.i] = k <= B.NHA_NGUYEN
	end

	local quanRand, chatRand, chats = B.rng(seed, 4), B.rng(seed, 11), {}
	for _, loai in B.THU_TU do
		for _, p in D.DIEM[loai] do
			if loai == "NhaNguyen" and not lit[p.i] then
				continue
			end
			local o: any = {
				id = MA[loai] .. p.i, loai = loai, i = p.i, x = p.x, y = p.cao, z = p.z, vung = B.vung(p.x, p.z), ten = p.ten, khu = p.Khu,
				yaw = QUAY[loai .. p.i] or (loai == "Trai" or loai == "BossNho") and B.huong(p.x, p.z, 0, 0) or B.raDuong(p.x, p.z),
			}
			if loai == "Trai" then
				local q = B.quan(quanRand, p.Bac) -- bốc cả khi không dùng, để ghi thêm quân cho một trại không làm xáo các trại sau
				if p.Linh then
					q = { Bac = p.Bac, Linh = p.Linh, Cho = p.Cho or 0, Xa = p.Xa or 0, Qua = p.Qua or 0, TinhNhue = p.TinhNhue == true }
				elseif p == easy then
					q = { Bac = 1, Linh = 3, Cho = 1, Xa = 0, TinhNhue = false }
				end
				q.Doi = p.DiaDiem == "LauDai" or nil -- đội quân của thành (BossMapLogic.QUAN, đổi theo trận) giữ chỗ này
				o.quan = q
			elseif B.CHAT[loai] then -- xáo cả 6 chất rồi chia lần lượt: trận nào cũng đủ
				if #chats == 0 then
					chats = shuffled(chatRand, CHAT)
				end
				o.chat = table.remove(chats)
			end
			table.insert(out.o, o)
		end
	end

	-- boss ngoài map: ngày 1 có 2-3 con, ngày 2 thêm cho đủ 7-8 con
	rand = B.rng(seed, 9)
	local free = {}
	for i, p in B.BAI do
		local ok = dist(p, first) >= B.XA_XUAT_PHAT
		for _, s in out.sanBoss do
			ok = ok and dist(p, s) >= B.XA_SAN
		end
		if ok then
			table.insert(free, { i = i, x = p.x, y = p.y, z = p.z, ten = p.ten })
		end
	end
	local early = spread(rand, free, int(rand, 2, 3), {}, 1100)
	local late = spread(rand, free, int(rand, 7, 8) - #early, early, 600)
	for day, list in { early, late } do
		for _, s in list do
			table.insert(out.o, {
				id = "BM" .. s.i, loai = "BossMap", i = s.i, x = s.x, y = s.y, z = s.z, vung = B.vung(s.x, s.z), ten = s.ten,
				yaw = B.huong(s.x, s.z, 0, 0), ngay = day,
			})
		end
	end
	return out
end

-- Map 2, Map 3: thay cả bố cục bằng bảng của map đó
if R.RIENG then
	require(R.MAP == 2 and script.Parent.RungMap or script.Parent.DamMap).apply(B)
end

return B
