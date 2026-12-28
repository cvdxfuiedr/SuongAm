-- Lái buôn đi rong của Map 2 phía người chơi: hình người gánh hàng tự đi theo công thức chung, có người tới thì đứng lại quay mặt nhìn.
-- Mẫu: art/Map2_DoRong.rbxm, Model LaiBuonRong gồm Than, Dau, TayTrai, Den (treo ở tay trái), TayPhai, ChanTrai, ChanPhai, mỗi phần có khối Khop ở khớp.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local L = require(ReplicatedStorage.Shared.BuonRongLogic)
local ArtNames = require(ReplicatedStorage.Shared.ArtNames)
local Nen = require(ReplicatedStorage.Shared.Nen)

local V = {}
local ctx, folder
local hinh = nil -- { model, phan = { [tên] = { khop, cha, parts, offs } }, thu = tên cha trước con }
local chu, tin = nil, nil -- chữ thuộc tính đang có và bản đã đọc
local y, goalY, lookAt, yaw = nil, nil, 0, nil
local di = 0 -- 0 đứng, 1 đang đi
local ray = RaycastParams.new()
ray.FilterType, ray.RespectCanCollide = Enum.RaycastFilterType.Include, true
local FAR = 260
local THU = { "Than", "Dau", "TayTrai", "Den", "TayPhai", "ChanTrai", "ChanPhai" }
local CHA = { Dau = "Than", TayTrai = "Than", TayPhai = "Than", Den = "TayTrai" }

local function dung()
	local kit = ReplicatedStorage.DoHoa:FindFirstChild("Map2_DoRong")
	local src = kit and kit:FindFirstChild("LaiBuonRong")
	if not src then
		return nil
	end
	local m = src:Clone()
	local o = { model = m, phan = {} }
	for _, ten in THU do
		local g = m:FindFirstChild(ten)
		local khop = g and g:FindFirstChild(ArtNames.KHOP)
		if khop then
			local p = { khop = CFrame.new(khop.Position), cha = CHA[ten], parts = {}, offs = {} }
			khop:Destroy()
			for _, d in g:GetDescendants() do
				if d:IsA("BasePart") then
					d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false
					table.insert(p.parts, d)
					table.insert(p.offs, p.khop:ToObjectSpace(d.CFrame))
				end
			end
			o.phan[ten] = p
		end
	end
	local den = o.phan.Den and o.phan.Den.parts[1]
	if den then
		local a = Instance.new("PointLight")
		a.Color, a.Range, a.Brightness, a.Shadows, a.Parent = Color3.fromRGB(255, 190, 112), 14, 0.6, false, den
	end
	m.Name = "LaiBuonRong"
	return o
end

local function doc()
	local v = workspace:GetAttribute(L.TIN)
	if v ~= chu then
		chu, tin = v, L.doc(v)
	end
	return tin
end

-- chỗ ông đang đứng (bản đồ nhỏ cũng hỏi), nil nếu không có
function V.at(now: number): Vector3?
	local t = doc()
	if not t then
		return nil
	end
	local x, z = L.cho(t.re, L.toi(t, now))
	return Vector3.new(x, y or L.san, z)
end

function V.start(c)
	ctx = c
	folder = Instance.new("Folder")
	folder.Name = "BuonRongTam"
	folder.Parent = workspace
	Nen.gan(ray)
end

local function xoay(x: number, yy: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(yy), math.rad(z))
end

function V.step(now: number, dt: number)
	local cam = workspace.CurrentCamera
	local at = V.at(now)
	if not at or not cam or (at - cam.CFrame.Position).Magnitude > FAR then
		if hinh then
			hinh.model.Parent = nil
		end
		y, yaw = nil, nil
		return
	end
	hinh = hinh or dung()
	if not hinh then
		return
	end
	local t = tin
	if now >= lookAt or not y then
		lookAt = now + 0.15
		local hit = workspace:Raycast(Vector3.new(at.X, L.san + 7, at.Z), Vector3.new(0, -30, 0), ray)
		goalY = hit and hit.Position.Y or goalY or L.san
	end
	y = y and y + (goalY - y) * (1 - math.exp(-8 * dt)) or goalY
	at = Vector3.new(at.X, y, at.Z)
	local s = L.toi(t, now)
	local muon = L.huong(t.re, s, t.dir)
	local root = ctx.root()
	if t.dir == 0 and root then
		local to = root.Position - at
		if to.X * to.X + to.Z * to.Z > 1 then
			muon = math.atan2(-to.X, -to.Z)
		end
	end
	yaw = yaw or muon
	yaw += ((muon - yaw + math.pi) % (2 * math.pi) - math.pi) * (1 - math.exp(-5 * dt))
	di += ((t.dir ~= 0 and 1 or 0) - di) * (1 - math.exp(-7 * dt))
	local a = s * 0.95 -- nhịp chân theo quãng đường
	local buoc, tho = math.sin(a) * di, math.sin(now * 1.7) * (1 - di)
	local goc = {
		Than = xoay(-7 * di + tho * 1.2, buoc * 4, math.sin(a) * 2 * di),
		Dau = xoay(6 * di - tho * 2, -buoc * 4, 0),
		TayPhai = xoay(24 - buoc * 16, 0, 5),
		TayTrai = xoay(62 + math.sin(a * 2) * 3 * di + tho * 2, 0, -6),
		ChanTrai = xoay(-buoc * 24, 0, 0),
		ChanPhai = xoay(buoc * 24, 0, 0),
	}
	local base = CFrame.new(at + Vector3.new(0, math.abs(math.cos(a)) * 0.12 * di, 0)) * CFrame.Angles(0, yaw, 0)
	local khung = {}
	local parts, cfs = {}, {}
	for _, ten in THU do
		local p = hinh.phan[ten]
		if p then
			local cha = p.cha and hinh.phan[p.cha]
			local g = cha and khung[p.cha] * cha.khop:ToObjectSpace(p.khop) or base * p.khop
			-- đèn lúc nào cũng treo thẳng xuống, chỉ đung đưa nhẹ
			khung[ten] = ten == "Den" and CFrame.new(g.Position) * base.Rotation * xoay(math.sin(now * 2.3) * 4 + buoc * 7, 0, math.sin(now * 1.6) * 3) or g * goc[ten]
			for i, d in p.parts do
				table.insert(parts, d)
				table.insert(cfs, khung[ten] * p.offs[i])
			end
		end
	end
	hinh.model.Parent = folder
	workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
end

return V
