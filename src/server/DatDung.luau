-- Tìm chỗ đứng được trên map: trong viền, trên mặt đất thật (Terrain, không phải mái nhà), quanh người không vướng gì.
-- Dùng cho chỗ dậy sau khi chết, túi rơi, người lọt khỏi map. Đất cao thấp khác nhau (đáy mỏ -28, nền tháp 39) nên không so với tâm map.
local Shared = game:GetService("ReplicatedStorage").Shared
local MAP = require(Shared.RunConfig).MAP
local RUNG, DAM = MAP == 2, MAP == 3
local D = DAM and { TAM = { x = 0, z = 0, cao = 0 }, VIEN = require(Shared.BanDoDam).VIEN } or RUNG and { TAM = { x = 0, z = 0, cao = 0 }, VIEN = { { -1700, -1700 }, { 1700, -1700 }, { 1700, 1700 }, { -1700, 1700 } } } or require(Shared.Map1Data) -- Map 2: vách núi chặn ở khoảng 1.576-1.724
local MatDat = require(Shared.MatDat)

local Dat = { CAO = 420, SAU = 560 } -- tia từ trên trời xuống: bắt đầu trên ngọn tháp (345), tới dưới đáy mỏ
Dat.NOC = DAM and 30 or RUNG and 18 or 48 -- đất đi lại được cao nhất là nền tháp 41, cao hơn là sườn núi ở rìa: đừng thả người lên đó
Dat.DAY = DAM and -90 or RUNG and -75 or -45 -- thấp hơn chừng này so với mặt phố là đã lọt khỏi map (đáy mỏ -28, không có hầm nào sâu hơn). Map 3: đê cao 26, đáy Rãnh Sâu -60
Dat.KHO = nil :: number? -- Map 3: Nuoc ghi mặt đất phải cao từ đây trở lên mới tính là chỗ khô. nil = không có nước

local earth, solid, near = RaycastParams.new(), RaycastParams.new(), OverlapParams.new()
for _, q in { earth, solid, near } do
	q.FilterType = Enum.RaycastFilterType.Include
	q.RespectCanCollide = true
end
earth.IgnoreWater, solid.IgnoreWater = true, true

-- vật tính là đất, tường lúc này (đồ dựng sau cũng tính)
local function refresh()
	local list = MatDat.list({ "DoTranDau" })
	earth.FilterDescendantsInstances = { workspace.Terrain }
	solid.FilterDescendantsInstances, near.FilterDescendantsInstances = list, list
end

-- khoảng cách từ (x, z) vào trong viền map. Âm = đã ở ngoài
function Dat.vien(x: number, z: number): number
	x, z = x - D.TAM.x, z - D.TAM.z
	local inside, best, j = false, math.huge, #D.VIEN
	for i = 1, #D.VIEN do
		local a, b = D.VIEN[i], D.VIEN[j]
		if (a[2] > z) ~= (b[2] > z) and x < (b[1] - a[1]) * (z - a[2]) / (b[2] - a[2]) + a[1] then
			inside = not inside
		end
		local ux, uz = b[1] - a[1], b[2] - a[2]
		local t = math.clamp(((x - a[1]) * ux + (z - a[2]) * uz) / math.max(ux * ux + uz * uz, 1e-6), 0, 1)
		best = math.min(best, (x - a[1] - ux * t) ^ 2 + (z - a[2] - uz * t) ^ 2)
		j = i
	end
	return inside and math.sqrt(best) or -math.sqrt(best)
end

-- mặt sàn ngay dưới (x, y, z), sàn nào cũng tính: nhà, nóc tháp, cầu. nil = không có gì trong deep stud
function Dat.duoi(x: number, y: number, z: number, deep: number?): number?
	refresh()
	local hit = workspace:Raycast(Vector3.new(x, y, z), Vector3.new(0, -(deep or 60), 0), solid)
	return hit and hit.Position.Y
end

-- mặt đất Terrain ở (x, z) nếu đứng được ở đó, không thì nil. Phải gọi refresh trước
local function stand(x: number, z: number, wide: number): number?
	local hit = workspace:Raycast(Vector3.new(x, D.TAM.cao + Dat.CAO, z), Vector3.new(0, -Dat.SAU, 0), earth)
	if not hit or hit.Normal.Y < 0.9 then
		return nil
	end
	local y = hit.Position.Y
	if y > D.TAM.cao + Dat.NOC or Dat.KHO and y < Dat.KHO then
		return nil
	end
	if #workspace:GetPartBoundsInBox(CFrame.new(x, y + 4.2, z), Vector3.new(wide, 6.6, wide), near) > 0 then
		return nil
	end
	-- sàn lát, bậc thềm phủ trên đất thì đứng trên nó
	local top = workspace:Raycast(Vector3.new(x, y + 6, z), Vector3.new(0, -8, 0), solid)
	return top and top.Position.Y or y
end

-- chỗ đứng được gần (x, z) nhất. ok: điều kiện thêm. from: cách ít nhất chừng này. wide: chỗ trống phải rộng chừng này
function Dat.gan(x: number, z: number, ok: ((number, number) -> boolean)?, from: number?, far: number?, wide: number?): Vector3?
	if x ~= x or z ~= z then
		x, z = D.TAM.x, D.TAM.z
	end
	refresh()
	local edge = Dat.vien(x, z)
	if edge < 0 then -- ở ngoài thì kéo về phía tâm map trước cho đỡ dò
		local dx, dz = D.TAM.x - x, D.TAM.z - z
		local d = math.max(1, math.sqrt(dx * dx + dz * dz))
		local go = math.min(d, 24 - edge)
		x, z = x + dx / d * go, z + dz / d * go
	end
	local r = from or 0
	while r <= (far or 900) do
		local n = r < 1 and 1 or math.clamp(math.ceil(r / 4), 8, 24)
		for i = 1, n do
			local a = (i / n + r * 0.013) * math.pi * 2
			local px, pz = x + math.cos(a) * r, z + math.sin(a) * r
			if Dat.vien(px, pz) > 14 and (not ok or ok(px, pz)) then
				local y = stand(px, pz, wide or 6)
				if y then
					return Vector3.new(px, y, pz)
				end
			end
		end
		r += r < 60 and 6 or r < 240 and 14 or 30
	end
	return nil
end

return Dat
