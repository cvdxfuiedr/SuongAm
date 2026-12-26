-- CHỈ có trong place test chayMap: tay chân đi lại trên map lớn, xem bản đồ
local RunService = game:GetService("RunService")
local me = game:GetService("Players").LocalPlayer
local rf = game:GetService("ReplicatedStorage"):WaitForChild("ThuMap", 60)
local controls
local function body()
	controls = controls or require(me:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetControls()
	controls:Disable()
	return me.Character.Humanoid, me.Character.HumanoidRootPart
end
local function flat(v) return Vector3.new(v.X, 0, v.Z) end
local fps, slow, why, added = 60, 0, {}, 0 -- why: khung chậm rơi vào lúc bài test đang làm gì (thuộc tính ViecTest)
workspace.DescendantAdded:Connect(function(d) if d:IsA("BasePart") then added += 1 end end)
RunService.RenderStepped:Connect(function(dt)
	fps = fps * 0.95 + 0.05 / math.max(dt, 1e-3)
	if dt > 0.1 then
		slow += 1
		table.insert(why, ("%s %.0f ms, %d khối tới"):format(workspace:GetAttribute("ViecTest") or "-", dt * 1000, added))
	end
	added = 0
end)

local cmd = {}
-- đi lần lượt qua các điểm. jump: cứ vướng là nhảy
function cmd.follow(list, secs: number)
	local hum, r = body()
	local t0, top, high, at = os.clock(), 0, r.Position.Y, 0
	for i, w in list do
		at = i
		local stuck, last = os.clock(), r.Position
		while flat(w - r.Position).Magnitude > 3 or math.abs(w.Y + 3 - r.Position.Y) > 7 do
			if os.clock() - t0 > secs then break end
			local v = r.AssemblyLinearVelocity
			top, high = math.max(top, flat(v).Magnitude), math.max(high, r.Position.Y)
			if (r.Position - last).Magnitude > 3 then stuck, last = os.clock(), r.Position end
			if os.clock() - stuck > 0.5 then hum.Jump = true end
			if os.clock() - stuck > 4 then break end
			local d = flat(w - r.Position)
			hum:Move(d.Magnitude > 0.1 and d.Unit or Vector3.zero)
			RunService.Heartbeat:Wait()
		end
	end
	hum:Move(Vector3.zero)
	return { secs = os.clock() - t0, top = top, at = at, of = #list, y = r.Position.Y, high = high }
end
-- đẩy cần theo một hướng, báo lại đường đã đi
function cmd.push(dir: Vector3, secs: number, jump: boolean?)
	local hum, r = body()
	local t0, high, low, top, kinds = os.clock(), -1e9, 1e9, 0, {}
	local Di = require(me.PlayerScripts:FindFirstChild("DiChuyenMap", true))
	while os.clock() - t0 < secs do
		if jump and os.clock() - t0 > 0.15 then hum.Jump = true jump = false end
		hum:Move(dir)
		RunService.Heartbeat:Wait()
		high, low = math.max(high, r.Position.Y), math.min(low, r.Position.Y)
		top = math.max(top, flat(r.AssemblyLinearVelocity).Magnitude)
		if Di.kind then kinds[Di.kind] = true end
	end
	hum:Move(Vector3.zero)
	local k = {}
	for n in kinds do table.insert(k, n) end
	return { pos = r.Position, high = high, low = low, top = top, kinds = table.concat(k, " ") }
end
function cmd.count()
	local n = 0
	for _, d in workspace:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
	local s = slow
	local w = table.concat(why, " | ")
	slow = 0
	table.clear(why)
	return { parts = n, fps = fps, slow = s, why = w }
end
local function view() return require(me.PlayerScripts:FindFirstChild("BanDoView", true)) end
local function hud() return me.PlayerGui.Hud.Goc end
function cmd.map(on: boolean)
	view().set(on)
	task.wait(0.4)
	local d, n = view().debug(), 0
	local kinds = {}
	for _, r in d.icons do
		if r.show then n += 1 kinds[r.loai] = (kinds[r.loai] or 0) + 1 end
	end
	return { zoomed = view().zoomed, icons = n, kinds = kinds, seed = d.seed, s = d.view.s }
end
-- chạm vào một chỗ thế giới trên bản đồ to
function cmd.tap(at: Vector3)
	local M = require(game:GetService("ReplicatedStorage").Shared.BanDoLogic)
	local v, c = view().debug().view, workspace.BanDo:GetAttribute("Tam")
	view().tap(M.toView(v, at.X - c.X, at.Z - c.Z))
end
function cmd.flags()
	local out = {}
	for p, r in view().debug().flags do
		table.insert(out, ("%s mũi tên %s, biển %s %s"):format(p.Name, tostring(r.arrow.Visible), tostring(r.bill.Enabled), r.text.Text))
	end
	return out
end
-- mọi cỡ màn, 2 thứ tiếng: chữ vừa khung, nút từ 44, mọi thứ nằm trong bảng, không đè nhau
function cmd.phone(w: number, h: number, code: string)
	local H = require(me.PlayerScripts:FindFirstChild("Hud", true))
	local was = require(game:GetService("ReplicatedStorage").Shared.Lang).code
	H.setLang(code)
	H.root.Size = UDim2.fromOffset(w, h)
	task.wait(0.2)
	view().set(false)
	task.wait(0.2)
	local bad, V = {}, view().debug().ui
	local o = H.root.AbsolutePosition
	local function inside(f, what)
		local a, s = f.AbsolutePosition - o, f.AbsoluteSize
		if a.X < -0.5 or a.Y < -0.5 or a.X + s.X > w + 0.5 or a.Y + s.Y > h + 0.5 then table.insert(bad, what .. " ra ngoài màn") end
	end
	inside(V.map, "bản đồ nhỏ")
	view().set(true)
	task.wait(0.4)
	inside(V.map, "bản đồ to")
	local m0, m1 = V.map.AbsolutePosition, V.map.AbsolutePosition + V.map.AbsoluteSize
	for _, g in H.root:GetChildren() do -- không gì được đè lên bản đồ to
		if g:IsA("GuiObject") and g.Visible and g ~= V.map.Parent and g.ZIndex > V.map.Parent.ZIndex then
			local a, b = g.AbsolutePosition, g.AbsolutePosition + g.AbsoluteSize
			if a.X < m1.X and b.X > m0.X and a.Y < m1.Y and b.Y > m0.Y then table.insert(bad, g.Name .. " đè lên bản đồ") end
		end
	end
	local btns = {}
	for n, b in V.btn do
		inside(b, n)
		if b.AbsoluteSize.X < 44 or b.AbsoluteSize.Y < 44 then table.insert(bad, n .. " nhỏ hơn 44") end
		if not b.TextFits then table.insert(bad, n .. " tràn chữ") end
		for m, q in btns do
			if math.abs(q.AbsolutePosition.Y - b.AbsolutePosition.Y) < 44 then table.insert(bad, n .. " đè " .. m) end
		end
		btns[n] = b
	end
	V.eventText.Text = "Xe tang"
	local hint, last = false, nil
	for _, r in V.rows do
		if not r.Visible then continue end
		hint = hint or r.Name == "CT_Dau"
		if last and r.AbsolutePosition.Y - last.AbsolutePosition.Y > r.AbsoluteSize.Y + 1 then table.insert(bad, "hở chỗ trên " .. r.Name) end
		last = r
		inside(r, r.Name)
		local t = r:FindFirstChildWhichIsA("TextLabel")
		if not t.TextFits then table.insert(bad, ("%s tràn chữ (%.0f/%.0f)"):format(r.Name, t.TextBounds.X, t.AbsoluteSize.X)) end
		if r.AbsolutePosition.X + r.AbsoluteSize.X > V.view.AbsolutePosition.X + 1 then table.insert(bad, r.Name .. " đè khung nhìn") end
	end
	if not hint then table.insert(bad, "thiếu câu chỉ cách cắm dấu") end
	view().set(false)
	H.setLang(was)
	H.root.Size = UDim2.fromScale(1, 1)
	task.wait(0.1)
	return table.concat(bad, "; ")
end
function cmd.size(w: number?, h: number?)
	local H = require(me.PlayerScripts:FindFirstChild("Hud", true))
	H.root.Size = w and UDim2.fromOffset(w, h) or UDim2.fromScale(1, 1)
	task.wait(0.2)
end
function cmd.look(at: Vector3, from: Vector3)
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	for _ = 1, 20 do cam.CFrame = CFrame.lookAt(from, at) RunService.RenderStepped:Wait() end
end
function cmd.free()
	workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
end
rf.OnClientInvoke = function(name, ...)
	return cmd[name](...)
end
