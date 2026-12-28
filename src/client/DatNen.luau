-- Tia dò đất, dò vách phía máy khách: danh sách vật lấy ở Shared/MatDat (Terrain, Map1, BanDo, sân boss...).
-- Map nạp dần theo khoảng cách nên lúc vào game có thể chưa có đủ Model gốc: thứ nào tới, thứ nào đi thì tự cập nhật danh sách.
local MatDat = require(game:GetService("ReplicatedStorage").Shared.MatDat)
local V = {}
local all = {} -- { { ray, them } }

local function refresh()
	for _, r in all do
		r.ray.FilterDescendantsInstances = MatDat.list(r.them)
	end
end

-- RaycastParams luôn đủ vật là đất. collide: chỉ tính khối chặn người. them: tên thêm trong workspace
function V.ray(collide: boolean, them: { string }?): RaycastParams
	local ray = RaycastParams.new()
	ray.FilterType, ray.RespectCanCollide = Enum.RaycastFilterType.Include, collide
	ray.FilterDescendantsInstances = MatDat.list(them)
	table.insert(all, { ray = ray, them = them })
	return ray
end

local function watch(x: Instance)
	for _, r in all do
		if table.find(MatDat.TEN, x.Name) or r.them and table.find(r.them, x.Name) then
			task.defer(refresh)
			return
		end
	end
end
workspace.ChildAdded:Connect(watch)
workspace.ChildRemoved:Connect(watch)

return V
