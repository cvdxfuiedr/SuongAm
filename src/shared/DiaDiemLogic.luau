-- Hầm mộ khóa, lò rèn: chỗ đặt lấy từ mốc Nguc<n>, LoRen<n> của map (server/BoCuc). Ở đây chỉ còn luật: ai canh, sân đánh nằm đâu, thưởng bậc mấy.
-- (Trước bước 9 file này giữ cả toạ độ và cách bốc chỗ của map cũ.)
local K = script and require(script.Parent.LootLogic) or require("./LootLogic")
local D = {}

D.SAN = 21 -- từ tâm nhà mồ ra tâm sân đánh trước cửa (mặt trước của hình là -Z)
D.SAN_R = 16 -- sân trống chừng này
D.CANH = { "CanhMoBua", "CanhMoKiem", "CanhMoDen" } -- kẻ canh mộ, Mobs lo phần đánh
D.DAYS = 2 -- ngày 3 chỉ có trại nghỉ
D.MAX = 20 -- tìm tối đa chừng này mốc mỗi loại

-- tâm sân đánh trước cửa hầm. yaw: độ
function D.yard(x: number, z: number, yaw: number): (number, number)
	local a = math.rad(yaw)
	return x - math.sin(a) * D.SAN, z - math.cos(a) * D.SAN
end

-- kẻ canh của từng hầm, theo seed của TRẬN. Hết một lượt cả 3 loại rồi mới lặp lại
function D.keepers(seed: number, n: number): { string }
	local rng, out, bag = K.rng(seed, "canh mo"), {}, {}
	for i = 1, n do
		if #bag == 0 then
			bag = table.clone(D.CANH)
		end
		local j = math.min(#bag, math.floor(rng() * #bag) + 1)
		if #bag > 1 and bag[j] == out[i - 1] then
			j = j % #bag + 1
		end
		out[i] = table.remove(bag, j) :: string
	end
	return out
end

return D
