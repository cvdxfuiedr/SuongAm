-- Máy quay không xuyên tường. Hình của map không va chạm, khối va chạm thì tàng hình, nên bộ chặn sẵn của Roblox (chỉ tính khối nhìn thấy) bỏ qua gần hết nhà cửa.
-- Main.client gọi block mỗi khung, sau khi máy quay đã đặt xong chỗ. Vướng thì vào ngay, hết vướng thì ra từ từ. Vật mảnh như thân cây, cột đèn thì bỏ qua cho đỡ giật.
local DatNen = require(script.Parent.DatNen)
local V = { near = nil, far = nil } -- near: đang bị ép còn cách đầu chừng này stud, nil = không vướng. far: người chơi muốn đứng xa chừng nào

local ray = DatNen.ray(true, { "Sanh", "NenSanh" })
local BALL = 0.6 -- máy quay to chừng này, để góc màn không lọt qua vách
local THIN = 2.5 -- hai cạnh đều mỏng hơn thế này là cột, thân cây
local TIGHT, LIFT = 6, 4.5 -- bị ép gần hơn TIGHT thì nhấc máy quay lên dần, cao nhất LIFT: đứng sát tường vẫn nhìn qua đầu mình thấy boss
local GHOST = 3.4 -- sát quá thì ẩn thân mình cho khỏi che màn
local ghost = false

local function thin(p: Instance): boolean
	local san = workspace:FindFirstChild("SanDau")
	if not p:IsA("BasePart") or p:IsA("Terrain") or san and p:IsDescendantOf(san) then -- song sắt cổng sân boss: từng thanh thì mảnh nhưng cả cổng che kín màn
		return false
	end
	local s = p.Size
	return s.X + s.Y + s.Z - math.max(s.X, s.Y, s.Z) - math.min(s.X, s.Y, s.Z) < THIN
end

-- từ from nhìn theo dir (đơn vị) xa nhất far: tường chặn ở đâu
function V.reach(from: Vector3, dir: Vector3, far: number): number
	local gone = 0
	for _ = 1, 4 do
		local hit = workspace:Spherecast(from + dir * gone, BALL, dir * (far - gone), ray)
		if not hit then
			return far
		end
		gone += hit.Distance
		if not thin(hit.Instance) then
			return gone
		end
		gone += THIN + BALL * 2 -- qua khỏi cột rồi dò tiếp
		if gone >= far then
			return far
		end
	end
	return far
end

local function hideBody(char: Model?, on: boolean)
	if ghost == on and not on then
		return
	end
	ghost = on
	for _, p in char and char:GetDescendants() or {} do
		if p:IsA("BasePart") then
			p.LocalTransparencyModifier = on and 1 or 0
		end
	end
end

function V.block(cam: Camera, root: BasePart, dt: number)
	if cam.CameraType == Enum.CameraType.Scriptable then -- đang quay cảnh riêng
		V.near = nil
		hideBody(root.Parent :: Model, false) -- lỡ đang ẩn thân thì hiện lại
		return
	end
	local from = root.Position + Vector3.new(0, 2, 0)
	local to = cam.CFrame.Position - from
	local far = to.Magnitude
	V.far = far
	if far < 1.5 then -- đang ngắm bằng mắt nhân vật
		V.near = nil
		return
	end
	local dir = to / far
	local free = V.reach(from, dir, far)
	local near = V.near or far
	near = free < near and free or near + (free - near) * (1 - math.exp(-7 * dt))
	V.near = far - near > 0.05 and near or nil
	if V.near then
		local at = from + dir * math.max(0.5, near)
		local up = math.min(LIFT, math.min(TIGHT, far) - near)
		if up > 0 then
			at += Vector3.new(0, V.reach(at, Vector3.yAxis, up), 0)
		end
		cam.CFrame = cam.CFrame.Rotation + at
	end
	hideBody(root.Parent :: Model, V.near ~= nil and (cam.CFrame.Position - from).Magnitude < GHOST)
end

return V
