-- CHỈ có trong place test chayHack (tools/autotest.ps1 nạp): giả làm máy khách bị hack để xem server có bắt được không.
local RunService = game:GetService("RunService")
local me = game:GetService("Players").LocalPlayer
local net = game:GetService("ReplicatedStorage"):WaitForChild("Mang")
local rf = game:GetService("ReplicatedStorage"):WaitForChild("ThuHack", 60)

local function root(): BasePart
	return me.Character.HumanoidRootPart
end
-- làm mỗi khung hình trong secs giây
local function every(secs: number, fn: (number, number) -> ())
	local t0 = os.clock()
	while os.clock() - t0 < secs do
		local dt = RunService.Heartbeat:Wait()
		fn(dt, os.clock() - t0)
	end
end

local cmd = {}
function cmd.where()
	return root().Position
end
function cmd.jump()
	me.Character.Humanoid.Jump = true
end
function cmd.blink(v: Vector3)
	root().CFrame += v
end
-- trượt theo hướng v với tốc độ |v|, mặc kệ luật
function cmd.slide(v: Vector3, secs: number)
	every(secs, function(dt)
		root().CFrame += v * dt
	end)
end
-- chạy qua chạy lại quanh chỗ đứng, biên độ wide, tốc độ speed
function cmd.pace(speed: number, wide: number, secs: number)
	local at, x, dir = root().Position, 0, 1
	every(secs, function(dt)
		x += dir * speed * dt
		if math.abs(x) > wide then
			x, dir = math.sign(x) * wide, -dir
		end
		root().CFrame = CFrame.new(at.X + x, root().Position.Y, at.Z)
	end)
end
-- neo đúng chỗ at, như client/DoiDat lúc chờ đất tải
function cmd.neo(at: Vector3, secs: number)
	every(secs, function()
		root().CFrame = CFrame.new(at)
		root().AssemblyLinearVelocity = Vector3.zero
	end)
end
-- treo lơ lửng cao hơn chỗ đứng up stud
function cmd.hover(up: number, secs: number)
	local y = root().Position.Y + up
	every(secs, function()
		local r = root()
		r.CFrame = CFrame.new(r.Position.X, y, r.Position.Z)
		r.AssemblyLinearVelocity = Vector3.zero
	end)
end
-- bay lên đều đều v stud/giây
function cmd.climb(v: number, secs: number)
	local y = root().Position.Y
	every(secs, function(_, t)
		local r = root()
		r.CFrame = CFrame.new(r.Position.X, y + v * t, r.Position.Z)
		r.AssemblyLinearVelocity = Vector3.zero
	end)
end
-- tắt va chạm của mình rồi đi xuyên tường
function cmd.noclip(v: Vector3, secs: number)
	local off = {}
	local con = RunService.Stepped:Connect(function()
		for _, p in me.Character:GetDescendants() do
			if p:IsA("BasePart") and p.CanCollide then
				off[p] = true
				p.CanCollide = false
			end
		end
	end)
	local at = root().Position
	every(secs, function(_, t)
		local r = root()
		r.CFrame = CFrame.new(at + v * t)
		r.AssemblyLinearVelocity = Vector3.zero
	end)
	con:Disconnect()
	for p in off do
		p.CanCollide = true
	end
end
-- server đặt đâu cũng cãi, bám lấy chỗ này
function cmd.stubborn(at: Vector3, secs: number)
	every(secs, function()
		root().CFrame = CFrame.new(at)
	end)
end
local thao: RBXScriptConnection?
function cmd.bad(kind: string)
	-- hacker thật gỡ luôn phần tự neo của client/DoiDat, không thì toạ độ hỏng chẳng gửi đi được
	thao = thao or RunService.Heartbeat:Connect(function()
		local r = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		if r and r.Anchored then r.Anchored = false end
	end)
	every(0.3, function()
		root().CFrame = CFrame.new(kind == "nan" and 0 / 0 or 1e9, 5, 0)
	end)
end
function cmd.fire(channel: string, ...)
	net[channel]:FireServer(...)
end
-- đống rác gửi lên mọi kênh
function cmd.garbage()
	local deep = {}
	local at = deep
	for _ = 1, 60 do
		at.x = {}
		at = at.x
	end
	local big = table.create(3000, 1)
	local junk = { 0 / 0, 1 / 0, -1 / 0, -1, 1e308, 0.5, "", ("x"):rep(5000), true, false, deep, big, Vector3.new(0 / 0, 0, 0), workspace, Enum.KeyCode.A }
	local names = {
		HanhDong = { "act", "guard", "sprint", "swap", "lag", "la", 5 },
		DoCap = { "san sang", "cam", "bo", "len", "chon", "thay", "mua", "khong", "__index" },
		Sanh = { "san sang", "di", "nv", "trum", "deo", "thoi", "nau" },
		Suong = { "san sang" }, QuaiTin = { "san sang" }, SuKien = { "me" },
	}
	local n = 0
	for channel, list in names do
		for _, name in list do
			for i, a in junk do
				net[channel]:FireServer(name, a, junk[i % #junk + 1], junk[(i + 4) % #junk + 1])
				n += 1
			end
			task.wait(0.06)
		end
		for _, a in junk do
			net[channel]:FireServer(a)
			n += 1
		end
	end
	for _, channel in { "NhipBoss", "QuaiNhip" } do
		for _ = 1, 50 do
			net[channel]:FireServer(big)
			n += 1
		end
	end
	return n
end
-- gửi dồn dập n tin
function cmd.flood(channel: string, n: number, ...)
	for _ = 1, n do
		net[channel]:FireServer(...)
	end
	return n
end
-- bấm lời nhắc từ xa
function cmd.prompt(path: Instance)
	local pr = path:FindFirstChildWhichIsA("ProximityPrompt", true)
	pr.RequiresLineOfSight, pr.MaxActivationDistance, pr.HoldDuration = false, 1e5, 0
	pr:InputHoldBegin()
	task.wait(0.1)
	pr:InputHoldEnd()
end
-- nhảy cóc tới, bấm, nhảy về, tất cả trong nháy mắt
function cmd.snatch(at: Vector3, thing: Instance, frames: number)
	local home = root().CFrame
	root().CFrame = CFrame.new(at)
	for _ = 1, frames do
		RunService.Heartbeat:Wait()
	end
	cmd.prompt(thing)
	root().CFrame = home
end
rf.OnClientInvoke = function(name, ...)
	return cmd[name](...)
end
