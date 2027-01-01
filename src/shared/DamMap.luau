-- Map 3 "Đầm Chuông Chìm": thay các bảng của BoCucLogic bằng của map này. Hàm thuần, BoCucLogic gọi khi workspace.MapSo = 3. Khung chung ở MapRieng.
-- Đất khô 8, đê 26, lòng Phố Chìm -30 (hồ sâu duy nhất), nước nông 2,5 lội qua được, bãi gò giữa nước nông 5. Mực nước ở NuocLogic.
local D = script and require(script.Parent.BanDoDam) or require("./BanDoDam")
local tao = script and require(script.Parent.MapRieng) or require("./MapRieng")

local box = {} -- khung bao từng tầng, loại nhanh chỗ ở xa
for i, t in D.TANG do
	local b = { math.huge, -math.huge, math.huge, -math.huge }
	for _, p in t.vung do
		b[1], b[2], b[3], b[4] = math.min(b[1], p[1]), math.max(b[2], p[1]), math.min(b[3], p[2]), math.max(b[4], p[2])
	end
	box[i] = b
end

local function inside(poly, x: number, z: number): boolean
	local odd, j = false, #poly
	for i = 1, #poly do
		local a, b = poly[i], poly[j]
		if (a[2] > z) ~= (b[2] > z) and x < (b[1] - a[1]) * (z - a[2]) / (b[2] - a[2]) + a[1] then
			odd = not odd
		end
		j = i
	end
	return odd
end

-- tầng ở (x, z): tầng sau đè tầng trước. nil = đất khô thường
local function tang(x: number, z: number)
	for i = #D.TANG, 1, -1 do
		local b = box[i]
		if x >= b[1] and x <= b[2] and z >= b[3] and z <= b[4] and inside(D.TANG[i].vung, x, z) then
			return D.TANG[i]
		end
	end
	return nil
end

local MAU = { de = "de", long = "chim", nong = "nong", go = "go", con = "con" }
local G = tao(D, function(x: number, z: number): string
	local t = tang(x, z)
	return t and MAU[t.loai] or "dam"
end)

-- mặt đất cao bao nhiêu theo mặt bằng, chưa kể nhà cửa, dốc
function G.cao(x: number, z: number): number
	local t = tang(x, z)
	return t and t.cao or 8
end

return G
