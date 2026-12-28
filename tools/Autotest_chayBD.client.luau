-- CHỈ có trong place test chayBD, anhM1: tay chân phía client cho bài bản đồ, ánh sáng, sương, máy quay của Map 1
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local Shared = game:GetService("ReplicatedStorage").Shared
local me = game:GetService("Players").LocalPlayer
local rf = game:GetService("ReplicatedStorage"):WaitForChild("ThuBD", 90)
local function mod(name) return require(me.PlayerScripts:FindFirstChild(name, true)) end
local cmd = {}

function cmd.sang()
	local n = {}
	for _, x in Lighting:GetChildren() do n[x.ClassName] = (n[x.ClassName] or 0) + 1 end
	local lop = {}
	for _, x in Lighting:GetChildren() do if x:IsA("ColorCorrectionEffect") then table.insert(lop, x.Name) end end
	local a = Lighting:FindFirstChildOfClass("Atmosphere")
	local dem = Lighting:FindFirstChild("DemMau")
	return { n = n, lop = table.concat(lop, " "), gio = Lighting.ClockTime, sang = Lighting.Brightness, phoi = Lighting.ExposureCompensation, day = a and a.Density, dem = dem and dem.Enabled and dem.TintColor or nil }
end

-- ===== bản đồ =====
function cmd.banDo(on: boolean, phong: number?)
	local V = mod("BanDoView")
	V.set(on)
	task.wait(0.3)
	local d = V.debug()
	if phong then
		d.zoom(phong)
		task.wait(0.3)
	end
	local loai, dau, khung, hien, ten = {}, 0, 0, 0, {}
	for _, r in d.icons do
		if r.show then loai[r.loai] = (loai[r.loai] or 0) + 1 end
	end
	for _, x in d.ui.map:GetDescendants() do
		if x:IsA("GuiObject") then khung += 1 end
	end
	for _, x in d.ui.roads:GetChildren() do if x.Visible then hien += 1 end end
	for _, x in d.ui.top:GetChildren() do if x.Name == "Ten" and x.Visible then table.insert(ten, x.Text) end end
	return { loai = loai, khung = khung, net = #d.ui.roads:GetChildren(), hien = hien, ten = ten, s = d.view.s, w = d.view.w, h = d.view.h }
end
-- vẽ lại n lần ở nhiều chỗ: tốn mấy ms một lần
function cmd.veLai(to: boolean, n: number)
	local V = mod("BanDoView")
	V.set(to)
	task.wait(0.2)
	local d, cam = V.debug(), workspace.CurrentCamera
	local was = { d.view.cx, d.view.cz, d.view.s }
	local dai, tong = 0, 0
	if to then d.zoom(3) end
	for i = 1, n do
		local t0 = os.clock()
		if to then
			d.view.cx, d.view.cz = math.sin(i) * 600, math.cos(i) * 600
			d.zoom(1)
			V.step(nil, cam, os.clock())
		else
			V.step(Vector3.new(math.sin(i / 9) * 1200, 0, math.cos(i / 9) * 1200), cam, os.clock())
		end
		local ms = (os.clock() - t0) * 1000
		dai, tong = math.max(dai, ms), tong + ms
		if i % 20 == 0 then task.wait() end
	end
	d.view.cx, d.view.cz, d.view.s = was[1], was[2], was[3]
	V.set(false)
	return { tb = tong / n, dai = dai }
end
-- chữ trên bản đồ to ở cỡ điện thoại, và phóng như hai ngón: chỗ dưới ngón giữ nguyên
function cmd.dienThoai(w: number, h: number, code: string)
	local H, V, M = mod("Hud"), mod("BanDoView"), require(Shared.BanDoLogic)
	local was = require(Shared.Lang).code
	H.setLang(code)
	H.touch = true
	H.root.Size = UDim2.fromOffset(w, h)
	task.wait(0.2)
	V.set(true)
	task.wait(0.4)
	local xau, d = {}, V.debug()
	for n, b in d.ui.btn do
		if b.Visible and (b.AbsoluteSize.X < 44 or b.AbsoluteSize.Y < 44) then table.insert(xau, n .. " nhỏ hơn 44") end
		if not b.TextFits then table.insert(xau, n .. " tràn chữ") end
	end
	for _, r in d.ui.rows do
		local t = r.Visible and r:FindFirstChildWhichIsA("TextLabel")
		if t and not t.TextFits then table.insert(xau, r.Name .. " tràn chữ") end
	end
	local function ten()
		local list = {}
		for _, x in d.ui.top:GetChildren() do if x.Name == "Ten" and x.Visible then table.insert(list, x) end end
		for i, a in list do
			for j = i + 1, #list do
				local b = list[j]
				local p = a.AbsolutePosition + a.AbsoluteSize / 2 - b.AbsolutePosition - b.AbsoluteSize / 2
				if math.abs(p.X) < (a.TextBounds.X + b.TextBounds.X) / 2 - 1 and math.abs(p.Y) < 12 then table.insert(xau, a.Text .. " đè " .. b.Text) end
			end
		end
		return #list
	end
	local n1 = ten()
	local v = d.view
	local px, py = v.w * 0.55, v.h * 0.45
	local x0, z0 = M.toWorld(v, px, py)
	local rong, dai = v.w, v.h
	d.zoom(3, px, py)
	task.wait(0.3)
	local x1, z1 = M.toWorld(v, px, py)
	if math.abs(x1 - x0) + math.abs(z1 - z0) > 2 then table.insert(xau, "phóng lệch chỗ ngón tay") end
	local n2 = ten()
	local size = d.ui.map.AbsoluteSize
	if size.X > w or size.Y > h then table.insert(xau, "bản đồ to hơn màn") end
	V.set(false)
	H.setLang(was)
	return { xau = table.concat(xau, "; "), n1 = n1, n2 = n2, w = rong, h = dai }
end
function cmd.coMan(w: number?, h: number?, cham: boolean?)
	local H = mod("Hud")
	if cham ~= nil then H.touch = cham end
	H.root.Size = w and UDim2.fromOffset(w, h) or UDim2.fromScale(1, 1)
	task.wait(0.2)
	H.layout(H.root.AbsoluteSize.X, H.root.AbsoluteSize.Y)
	task.wait(0.2)
end
function cmd.tieng(code: string) mod("Hud").setLang(code) end

-- ===== sương =====
function cmd.suong(x: number, z: number, r: number)
	local tam, ms = mod("FogView").thuTuong({ x = x, z = z, r = r })
	return tam, ms
end

-- ===== máy quay =====
local DatNen
local soi
local function huong(yaw: number, pitch: number, far: number)
	local cam, root = workspace.CurrentCamera, me.Character.HumanoidRootPart
	me.CameraMinZoomDistance, me.CameraMaxZoomDistance = far, far
	local look = CFrame.Angles(0, math.rad(yaw), 0) * CFrame.Angles(math.rad(pitch), 0, 0)
	cam.CameraType = Enum.CameraType.Custom
	cam.CFrame = look + root.Position + Vector3.new(0, 2, 0) - look.LookVector * far
end
-- quay đủ các hướng ở chỗ đang đứng: có khung nào máy quay nằm bên kia tường không, gần nhất, xa nhất
function cmd.quay(far: number)
	DatNen = DatNen or mod("DatNen")
	soi = soi or DatNen.ray(true, { "Sanh", "NenSanh" })
	local cam, root, May = workspace.CurrentCamera, me.Character.HumanoidRootPart, mod("MayQuay")
	local xau, gan, xa, khung, vuong, noi = 0, 1e9, 0, 0, 0, ""
	for _, pitch in { -12, -40 } do
		for yaw = 0, 330, 30 do
			huong(yaw, pitch, far)
			for i = 1, 8 do
				RunService.RenderStepped:Wait()
				RunService.Heartbeat:Wait()
				if i > 2 then
					khung += 1
					local from = root.Position + Vector3.new(0, 2, 0)
					local to = cam.CFrame.Position - from
					local hit = to.Magnitude > 0.6 and workspace:Raycast(from, to, soi)
					local s = hit and hit.Instance:IsA("BasePart") and not hit.Instance:IsA("Terrain") and hit.Instance.Size
					if hit and not (s and s.X + s.Y + s.Z - math.max(s.X, s.Y, s.Z) - math.min(s.X, s.Y, s.Z) < 2.5) then
						xau += 1
						noi = hit.Instance:GetFullName():sub(-60) .. (" quay %d ngửa %d"):format(yaw, pitch)
					end
					gan, xa = math.min(gan, to.Magnitude), math.max(xa, to.Magnitude)
					if May.near then vuong += 1 end
				end
			end
		end
	end
	return { xau = xau, khung = khung, gan = gan, xa = xa, vuong = vuong, noi = noi }
end
-- đứng quay lưng ra tường, nhìn vào tam: máy quay ở đâu, có gì chắn giữa máy quay và chỗ boss đứng không
function cmd.lung(tam: Vector3, far: number)
	soi = soi or mod("DatNen").ray(true, { "Sanh", "NenSanh" })
	local cam, root = workspace.CurrentCamera, me.Character.HumanoidRootPart
	local d = tam - root.Position
	huong(math.deg(math.atan2(-d.X, -d.Z)), -12, far)
	task.wait(0.5)
	local at, boss = cam.CFrame.Position, tam + Vector3.new(0, 6, 0)
	local hit = workspace:Raycast(at, boss - at, soi)
	local _, thay = cam:WorldToViewportPoint(boss)
	return at, hit and hit.Instance:GetFullName() or "", thay
end
function cmd.quayXong()
	me.CameraMinZoomDistance, me.CameraMaxZoomDistance = 0.5, 20
end
-- máy quay trở ra khi hết vướng
function cmd.raLai(far: number)
	huong(0, -12, far)
	task.wait(1.6)
	local root = me.Character.HumanoidRootPart
	return (workspace.CurrentCamera.CFrame.Position - root.Position - Vector3.new(0, 2, 0)).Magnitude, mod("MayQuay").near
end

-- ===== nặng nhẹ =====
function cmd.nang(secs: number)
	local khoi, hien = 0, 0
	for _, d in workspace:GetDescendants() do
		if d:IsA("BasePart") then
			khoi += 1
			if d.Transparency < 1 then hien += 1 end
		end
	end
	local n, tong, dai, t0 = 0, 0, 0, os.clock()
	while os.clock() - t0 < secs do
		local dt = RunService.RenderStepped:Wait()
		n += 1
		tong += dt
		dai = math.max(dai, dt)
	end
	local them = ""
	for _, k in { "SceneDrawcallCount", "SceneTriangleCount", "ShadowsDrawcallCount", "HeartbeatTime", "RenderCPUFrameTime", "RenderGPUFrameTime" } do
		local ok, v = pcall(function() return (Stats :: any)[k] end)
		if ok and type(v) == "number" and v > 0 then them ..= (", %s %.4g"):format(k, v) end
	end
	return { khoi = khoi, hien = hien, tb = tong / n * 1000, dai = dai * 1000, ram = Stats:GetTotalMemoryUsageMb(), them = them }
end

-- ===== chụp ảnh =====
function cmd.cam(from: Vector3, to: Vector3)
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	for _ = 1, 15 do cam.CFrame = CFrame.lookAt(from, to) RunService.RenderStepped:Wait() end
end
function cmd.sau(yaw: number, pitch: number, far: number) -- máy quay sau lưng như lúc chơi
	huong(yaw, pitch, far)
	task.wait(1)
end
function cmd.tha()
	workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	cmd.quayXong()
end
function cmd.anHud(on: boolean) mod("Hud").gui.Enabled = not on end

rf.OnClientInvoke = function(name, ...) return cmd[name](...) end
rf:SetAttribute("San", true)
