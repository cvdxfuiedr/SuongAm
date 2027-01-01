-- CHỈ có trong place test chayNhe, chayMap2Y, chayMap3Y: đo kho hình, số khối đang giữ, tam giác và lượt vẽ theo góc nhìn, thời gian tải lúc vào trận
local RunService, Stats = game:GetService("RunService"), game:GetService("Stats")
local me = game:GetService("Players").LocalPlayer
local rf = game:GetService("ReplicatedStorage"):WaitForChild("DoNhe", 60)
local held = 0
local function dem(d, n) if d:IsA("BasePart") then held += n end end
workspace.DescendantAdded:Connect(function(d) dem(d, 1) end)
workspace.DescendantRemoving:Connect(function(d) dem(d, -1) end)
for _, d in workspace:GetDescendants() do dem(d, 1) end
local cmd = {}
function cmd.kho()
	local all, csg, tag = 0, 0, {}
	for _, d in game:GetService("ReplicatedStorage").DoHoa:GetDescendants() do
		all += 1
		csg += d:IsA("PartOperation") and 1 or 0
	end
	for _, t in Enum.DeveloperMemoryTag:GetEnumItems() do
		local mb = Stats:GetMemoryUsageMbForTag(t)
		if mb > 8 then table.insert(tag, ("%s %.0f"):format(t.Name, mb)) end
	end
	return { all = all, csg = csg, mb = Stats:GetTotalMemoryUsageMb(), tag = table.concat(tag, ", ") }
end
function cmd.giu() return held end
function cmd.xa() return me.CameraMaxZoomDistance end
-- nhìn quanh 4 hướng, máy quay cách người zoom stud, chúi xuống một chút như lúc chơi
function cmd.nhin(zoom: number)
	local cam, out = workspace.CurrentCamera, { 0, 0, 0, 0 }
	cam.CameraType = Enum.CameraType.Scriptable
	local head = me.Character.HumanoidRootPart.Position + Vector3.new(0, 2, 0)
	for i = 0, 3 do
		local look = CFrame.Angles(0, math.rad(i * 90), 0) * CFrame.Angles(math.rad(-14), 0, 0)
		cam.CFrame = CFrame.new(head) * look * CFrame.new(0, 0, zoom)
		task.wait(0.55)
		local tri, draw = 0, 0
		for _ = 1, 4 do
			RunService.RenderStepped:Wait()
			tri += Stats.SceneTriangleCount / 4
			draw += Stats.SceneDrawcallCount / 4
		end
		out[1] += tri / 4
		out[2] += draw / 4
		out[3], out[4] = math.max(out[3], tri), math.max(out[4], draw)
	end
	cam.CameraType = Enum.CameraType.Custom
	return out
end
-- vào trận: từ lúc bị dời đi tới lúc có đất, tới lúc đủ 90% số khối trong 200 stud
local ray = RaycastParams.new()
ray.RespectCanCollide = true
local ghi
function cmd.canh()
	ghi = nil
	local r = me.Character.HumanoidRootPart
	local last = r.Position
	local con
	local t0, dat, khung, dem_
	con = RunService.Heartbeat:Connect(function(dt)
		r = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		if not r then return end
		if not t0 and (r.Position - last).Magnitude > 100 then
			t0, dem_, khung = os.clock(), {}, 0
		end
		last = r.Position
		if t0 then
			ray.FilterDescendantsInstances = { me.Character }
			khung = math.max(khung, dt)
			if not dat and workspace:Raycast(r.Position + Vector3.new(0, 2, 0), Vector3.new(0, -60, 0), ray) then dat = os.clock() - t0 end
			table.insert(dem_, { os.clock() - t0, held })
			if os.clock() - t0 > 9 then
				con:Disconnect()
				local z, a, du = dem_[#dem_][2], dem_[1][2], nil
				for _, e in dem_ do
					if not du and e[2] >= z * 0.9 then du = e[1] end
				end
				ghi = { dat = dat or -1, dau = a, cuoi = z, du = du or -1, khung = khung * 1000 }
			end
		end
	end)
end
function cmd.ghi() return ghi end
-- con này đang hiện bằng mấy khối (khối xám thay thế chỉ có vài khối)
function cmd.hinh(kind: string)
	local n = 0
	for _, m in workspace:GetDescendants() do
		if m.Name == kind and m:IsA("Model") then
			local k = 0
			for _, d in m:GetDescendants() do k += d:IsA("BasePart") and 1 or 0 end
			n = math.max(n, k)
		end
	end
	return n
end
rf.OnClientInvoke = function(name, ...) return cmd[name](...) end
