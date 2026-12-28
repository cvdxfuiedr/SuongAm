-- CHỈ có trong place test chayCoQuan (tools/autotest.ps1 nạp): tay mắt phía client cho bài test cơ quan.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local me = game:GetService("Players").LocalPlayer
local rf = ReplicatedStorage:WaitForChild("ThuCoQuan", 90)
local client = me:WaitForChild("PlayerScripts"):WaitForChild("Client")
local V = require(client:WaitForChild("CoQuanView"))

local logs = {}
ReplicatedStorage.Mang:WaitForChild("DoCap").OnClientEvent:Connect(function(name, d)
	if name == "fx" and d.kind:match("^cq_") then
		table.insert(logs, d.kind .. (d.id or ""))
	end
end)
local view = nil
local function find(name)
	return workspace.DiaDiem.CoQuan:WaitForChild(name, 5)
end
local cmd = {}
function cmd.bam(name, neo)
	local pr = find(name):WaitForChild(neo, 5):WaitForChild("ProximityPrompt", 5)
	local at = pr.Parent.Position
	local old = view
	view = CFrame.lookAt(me.Character.HumanoidRootPart.Position + Vector3.new(0, 5, 0.1), at)
	pr.MaxActivationDistance = 30
	local on = RunService.RenderStepped:Connect(function() -- lời nhắc bị tắt ở phía này thì ép bật lại, như máy đã bị sửa
		pr.Enabled = true
	end)
	task.wait(0.3)
	pr:InputHoldBegin()
	task.wait(pr.HoldDuration + 0.2)
	pr:InputHoldEnd()
	task.wait(0.3)
	on:Disconnect()
	view = old
end
local function ruong(name)
	return workspace.DoTranDau:WaitForChild(name, 5)
end
function cmd.ruong(name) -- lời nhắc của rương ẩn có hiện không, có cột sáng làm lộ không
	task.wait(0.7)
	local m = ruong(name)
	local pr = m and m:FindFirstChildWhichIsA("ProximityPrompt", true)
	local n, cot = {}, false
	for _, d in m and m:GetChildren() or {} do
		if d.Name ~= "Hinh" and d.Name ~= "Neo" then table.insert(n, d.Name) end
		cot = cot or d.Name == "CotSang"
	end
	return { hien = pr ~= nil and pr.Enabled, them = table.concat(n, " "), cot = cot }
end
function cmd.moruong(name) -- bấm mở, ép lời nhắc bật và với xa như máy đã bị sửa
	local pr = ruong(name):FindFirstChildWhichIsA("ProximityPrompt", true)
	local old = view
	view = CFrame.lookAt(me.Character.HumanoidRootPart.Position + Vector3.new(0, 5, 0.1), pr.Parent.Position)
	pr.MaxActivationDistance = 60
	local on = RunService.RenderStepped:Connect(function()
		pr.Enabled = true
	end)
	task.wait(0.3)
	pr:InputHoldBegin()
	task.wait(pr.HoldDuration + 0.2)
	pr:InputHoldEnd()
	task.wait(0.3)
	on:Disconnect()
	view = old
end
function cmd.nhac(name)
	task.wait(0.4)
	local out = {}
	for _, d in find(name):GetDescendants() do
		if d:IsA("ProximityPrompt") and d.Enabled then
			table.insert(out, d.Parent.Name)
		end
	end
	return table.concat(out, " ")
end
function cmd.mo(name)
	local r = (V.debug())[find(name)]
	return r and r.u
end
function cmd.soi()
	local _, _, _, marks = V.debug()
	local n = 0
	for _ in marks do n += 1 end
	return n
end
function cmd.mat()
	local _, _, eyes = V.debug()
	local n = 0
	for _ in eyes do n += 1 end
	return n
end
function cmd.log()
	return table.concat(logs, " ")
end
-- tiếng nền khu nào đang chạy
function cmd.tieng()
	local _, _, _, _, _, hums = V.debug()
	for name, h in hums do
		if h and h.s.IsPlaying and h.v > 0 then
			return name
		end
	end
	return nil
end
-- chạy chung với script thời tiết của map: ai to bao nhiêu (độ to đang phát x âm lượng), lớp màu nào đang có
function cmd.chung()
	local out, SS = {}, game:GetService("SoundService")
	local top = {}
	for _ = 1, 40 do
		for _, s in SS:GetDescendants() do
			if s:IsA("Sound") and s.IsPlaying and (s.Name == "Mua" or s.Name == "NenKhu") then
				local k = s.Name
				top[k] = top[k] or { 0, 0, s.Volume, s.SoundGroup and s.SoundGroup.Name }
				top[k][1] += s.PlaybackLoudness * s.Volume
				top[k][2] += 1
				top[k][3] = s.Volume
			end
		end
		task.wait(0.05)
	end
	for k, v in top do
		out[k] = { to = v[1] / v[2], volume = v[3], nhom = v[4] }
	end
	local L = game:GetService("Lighting")
	out.khuMau = L:FindFirstChild("KhuMau") ~= nil and L.KhuMau.Enabled
	out.chop = workspace.CurrentCamera:FindFirstChild("ChopSang") ~= nil
	out.anh = ("%.3f %.3f %s %s"):format(L.Brightness, L.ClockTime, tostring(L.Ambient), tostring(L.OutdoorAmbient))
	out.thoiTiet = workspace:FindFirstChild("ThoiTiet") ~= nil
	return out
end
-- hình thật của lính canh đang nghi: tên mẫu, số khối của tù và, đầu tù và cách miệng bao xa
function cmd.canh()
	local MV = require(client:WaitForChild("MobView"))
	for id in (select(3, V.debug())) do
		local m = MV.model(id)
		local tu = m and m:FindFirstChild("VuKhi")
		local than = m and m:FindFirstChild("Dau")
		if tu and than then
			local function to(g) -- khối to nhất của bộ phận
				local b
				for _, d in g:GetDescendants() do
					if d:IsA("BasePart") and (not b or d.Size.Magnitude > b.Size.Magnitude) then b = d end
				end
				return b
			end
			local mu, ong = to(than), to(tu)
			local at, best, n = mu.CFrame * Vector3.new(0, -0.5, -0.7), math.huge, 0
			for _, dau in { -0.5, 0.5 } do
				best = math.min(best, (ong.CFrame * Vector3.new(0, ong.Size.Y * dau, 0) - at).Magnitude)
			end
			for _, d in tu:GetDescendants() do
				if d:IsA("BasePart") then
					n += 1
				end
			end
			return m.Name, n, best
		end
	end
	return nil
end
function cmd.khu()
	return V.khu and V.khu.ten
end
function cmd.troi()
	local e = game:GetService("Lighting"):FindFirstChild("KhuMau")
	return e ~= nil and e.Enabled
end
function cmd.di(dir, secs)
	local t0 = os.clock()
	local on = RunService.RenderStepped:Connect(function() -- đè lên bộ điều khiển của máy khách
		me.Character.Humanoid:Move(dir)
	end)
	while os.clock() - t0 < secs do
		me.Character.Humanoid:Move(dir)
		RunService.Heartbeat:Wait()
	end
	on:Disconnect()
	me.Character.Humanoid:Move(Vector3.zero)
end
RunService:BindToRenderStep("MayThu", Enum.RenderPriority.Last.Value, function()
	if view then
		workspace.CurrentCamera.CFrame = view
	end
end)
function cmd.cam(from, to)
	view = CFrame.lookAt(from, to)
end
function cmd.quayve()
	view = nil
end
-- mọi khối đang thấy quanh một điểm: cỡ, chỗ, hướng, màu, độ trong
function cmd.khoi(at, r)
	local out = {}
	for _, d in workspace:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 0.95 and (d.Position - at).Magnitude < r then
			local c, s = { d.CFrame:GetComponents() }, d.Size
			for i, v in c do
				c[i] = ("%.3g"):format(i <= 3 and v - at[({ "X", "Y", "Z" })[i]] or v)
			end
			table.insert(out, ("%.4g,%.4g,%.4g,%s,%d,%d,%d,%.2f,%d"):format(s.X, s.Y, s.Z, table.concat(c, ","), d.Color.R * 255, d.Color.G * 255, d.Color.B * 255, d.Transparency, d.Material == Enum.Material.Neon and 1 or 0))
		end
	end
	return out
end
rf.OnClientInvoke = function(name, ...)
	return cmd[name](...)
end
