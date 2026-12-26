-- Cấp: giá, chỉ số theo cấp, cấp cần cho từng bậc đồ. Hàm thuần.
local L = {}

L.MAX = 15
L.HP = 0.05 -- mỗi cấp thêm chừng này máu tối đa (so với cấp 1). Map lớn lên nhiều cấp hơn nên mỗi cấp cho ít hơn bản cũ (0,07), máu vào từng đêm vẫn như cũ
L.DMG = 0.06
L.TIER_AT = { 1, 3, 6, 10 } -- cấp cần để cầm Sắt Gỉ / Thép / Bạc / Hắc Kim

-- giá từ cấp n lên n + 1. nil nếu đã tối đa
function L.cost(n: number): number?
	-- map lớn: ngày 15 phút, ghé chừng 15 chỗ. Hết ngày 1 tới cấp 7, từ đó mỗi cấp chỉ đắt thêm chút ít để ngày 2 tới 12-13 (tests/nhip.spec.luau)
	return n < L.MAX and (n < 7 and 100 + 130 * n or 880 + 50 * (n - 7)) or nil
end

function L.hpMult(n: number): number
	return 1 + L.HP * (n - 1)
end

function L.dmgMult(n: number): number
	return 1 + L.DMG * (n - 1)
end

-- có bấy nhiêu Đốm Sáng thì lên được mấy cấp, tốn bao nhiêu
function L.afford(level: number, souls: number): (number, number)
	local n, spent = 0, 0
	while true do
		local c = L.cost(level + n)
		if not c or spent + c > souls then
			return n, spent
		end
		n, spent = n + 1, spent + c
	end
end

function L.down(level: number): number
	return math.max(1, level - 1)
end

function L.maxTier(level: number): number
	local t = 1
	for i, need in L.TIER_AT do
		if level >= need then
			t = i
		end
	end
	return t
end

return L
