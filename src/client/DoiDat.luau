-- Server vừa đưa người đi xa mà máy chưa tải kịp đất ở đó thì người lọt thẳng xuống lòng đất.
-- Chạy trên máy từng người: vừa bị dời xa mà dưới chân chưa có gì thì neo tại chỗ, có đất (hoặc chờ quá lâu) thì thả.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local me = Players.LocalPlayer
local XA = 40 -- một khung hình mà đi xa hơn chừng này stud là bị dời
local SAU = 300 -- dò xuống sâu chừng này (bị thả từ trên cao xuống đáy đầm vẫn là có đất)
local LAU = 6 -- chờ lâu nhất. Server (ChongHack.CHO_DAT) cho đứng yên lơ lửng đúng chừng này, sửa thì sửa cả hai

local DoiDat = { doi = 0 } -- doi: đã phải chờ mấy lần (bài thử đọc)
local ray = RaycastParams.new()
ray.RespectCanCollide, ray.IgnoreWater = true, true
local truoc: Vector3?, giu: BasePart?, het = nil, nil, 0

local function coDat(root: BasePart): boolean
	ray.FilterDescendantsInstances = { root.Parent }
	return workspace:Raycast(root.Position + Vector3.new(0, 2, 0), Vector3.new(0, -SAU, 0), ray) ~= nil
end

local function tha()
	if giu then
		giu.Anchored = false
		giu = nil
	end
end

function DoiDat.start()
	RunService.PreSimulation:Connect(function()
		local char = me.Character
		local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
		if giu and giu ~= root then
			tha()
		end
		if not root then
			truoc = nil
			return
		end
		local at = root.Position
		local xa = truoc == nil or (at - truoc).Magnitude > XA
		truoc = at
		if giu then
			if coDat(root) or os.clock() > het then
				tha()
			elseif xa then
				het = os.clock() + LAU
			end
		elseif xa and not root.Anchored and not coDat(root) then
			giu, het = root, os.clock() + LAU
			root.Anchored = true
			DoiDat.doi += 1
		end
	end)
end

return DoiDat
