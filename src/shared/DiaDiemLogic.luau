-- Địa điểm trên map: chỗ đặt hầm mộ, lò rèn và luật chọn mỗi ngày mở chỗ nào. Hàm thuần, chỉ gồm số.
-- x, z đo từ mốc TamBanDo, yaw = góc quay (độ), mặt trước của hình là -Z. Đổi số xong chạy tests/dia-diem.mjs: nó kiểm chỗ trống, lối đi, khoảng cách tới trại.
local F = script and require(script.Parent.FogLogic) or require("./FogLogic")
local K = script and require(script.Parent.LootLogic) or require("./LootLogic")
local D = {}

-- 3 cửa hầm mộ: mỗi cửa gần 1 sân boss, nên hôm nào cũng có cửa còn trong sáng sau khi sương thu
D.HAM = {
	{ x = -96, z = -55, yaw = 240 },
	{ x = 81, z = 75, yaw = 25 },
	{ x = -135, z = 238, yaw = 320 },
}
D.SAN = 21 -- từ tâm nhà mồ ra tâm sân đánh trước cửa
D.SAN_R = 16 -- sân trống chừng này
-- 7 chỗ đặt được lò rèn, mỗi ngày dùng 2
D.LO = {
	{ x = -204, z = 36, yaw = 20 },
	{ x = -126, z = 160, yaw = 85 },
	{ x = 34, z = -110, yaw = 90 },
	{ x = 76, z = -6, yaw = 45 },
	{ x = 134, z = 128, yaw = 220 },
	{ x = 14, z = -222, yaw = 250 },
	{ x = -60, z = 18, yaw = 0 },
}
D.LO_XA = 130 -- 2 lò cùng ngày cách nhau ít nhất chừng này
D.TRONG = 25 -- "còn trong sáng" = nằm sâu trong vòng 1 chừng này
D.OPEN = 2 -- số cửa mở mỗi ngày
D.CANH = { "CanhMoBua", "CanhMoKiem", "CanhMoDen" } -- kẻ canh mộ, Mobs lo phần đánh
D.HAM_BAC = { 3, 4 } -- phần thưởng của hầm theo ngày (xem LootLogic.gift)

-- tâm sân đánh trước cửa hầm, đo từ TamBanDo
function D.yard(h): (number, number)
	local a = math.rad(h.yaw)
	return h.x - math.sin(a) * D.SAN, h.z - math.cos(a) * D.SAN
end

-- chọn cho 1 ngày. ring: vòng sương 1 (đo cùng gốc với bảng trên), nil = bỏ qua sương. chests: tên rương được phép giấu chìa
-- trả về { ham = { số cửa mở }, canh = { [số cửa] = tên kẻ canh }, lo = { 2 số lò }, chest = tên rương có chìa }
function D.pick(seed: number, ring, chests: { string }?)
	local rng = K.rng(seed, "dia diem")
	local function int(n: number): number
		return math.min(n, math.floor(rng() * n) + 1)
	end
	local function depth(at): number
		return ring and -F.outside(ring, at.x, at.z) or 0
	end
	-- 1 cửa nằm sâu trong vòng 1 nhất: tới muộn vẫn vào được. Cửa kia bốc trong 2 cửa còn lại
	local rest, ham = { 1, 2, 3 }, {}
	table.sort(rest, function(a, b)
		local p, q = depth(D.HAM[a]), depth(D.HAM[b])
		return p == q and a < b or p > q
	end)
	table.insert(ham, table.remove(rest, ring and 1 or int(3)))
	while #ham < D.OPEN do
		table.insert(ham, table.remove(rest, int(#rest)))
	end
	table.sort(ham)
	local names, canh = table.clone(D.CANH), {}
	for _, i in ham do
		canh[i] = table.remove(names, int(#names))
	end
	-- lò thứ nhất còn trong sáng sau vòng 1, lò thứ hai ở xa hẳn
	local near, far, deep = {}, {}, 1
	for i, l in D.LO do
		if not ring or depth(l) >= D.TRONG then
			table.insert(near, i)
		end
		deep = depth(l) > depth(D.LO[deep]) and i or deep
	end
	if #near == 0 then -- vòng 1 không có chỗ nào nằm sâu: lấy chỗ sâu nhất
		near = { deep }
	end
	local a = near[int(#near)]
	for i, l in D.LO do
		if i ~= a and (l.x - D.LO[a].x) ^ 2 + (l.z - D.LO[a].z) ^ 2 >= D.LO_XA ^ 2 then
			table.insert(far, i)
		end
	end
	local lo = { a, far[int(#far)] }
	table.sort(lo)
	return { ham = ham, canh = canh, lo = lo, chest = chests and chests[int(math.max(1, #chests))] or nil }
end

return D
