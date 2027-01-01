-- Map 2 "Rừng Tro Tàn": thay các bảng của BoCucLogic bằng của map này. Hàm thuần, BoCucLogic gọi khi workspace.MapSo = 2. Khung chung ở MapRieng.
local D = script and require(script.Parent.BanDoRung) or require("./BanDoRung")
local tao = script and require(script.Parent.MapRieng) or require("./MapRieng")

local VUNG = { bac = "nui", dong = "rung", tay = "dong" } -- màu trên bản đồ mượn tên vùng của map cũ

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

return tao(D, function(x: number, z: number): string
	for _, k in { "bac", "dong", "tay" } do
		if inside(D.MIEN[k], x, z) then
			return VUNG[k]
		end
	end
	return "dong"
end)
