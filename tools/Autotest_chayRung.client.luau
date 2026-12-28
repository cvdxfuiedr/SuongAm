-- CHỈ có trong place test chayRung (tools/autotest.ps1 nạp): tay mắt phía client cho bài thử cơ quan của rừng.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local me = game:GetService("Players").LocalPlayer
local rf = ReplicatedStorage:WaitForChild("ThuCoQuan", 90)
local V = require(me:WaitForChild("PlayerScripts"):WaitForChild("Client"):WaitForChild("CoQuanRungView"))

local view = nil
local function find(name)
	return workspace.DiaDiem.CoQuan:WaitForChild(name, 5)
end
local cmd = {}
function cmd.bam(name, neo)
	local pr = find(name):WaitForChild(neo, 5):WaitForChild("ProximityPrompt", 5)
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
-- bộ phận này đã dời khỏi chỗ lúc đầu bao xa
function cmd.lech(name, con)
	local r = (V.debug())[find(name)]
	local m = r and (con and r.hinh:FindFirstChild(con) or r.hinh)
	return m and (m:GetPivot().Position - r.home.Position).Magnitude or -1
end
function cmd.nhanhcham()
	return me.Character.Humanoid.WalkSpeed
end
function cmd.thanh(name)
	local r = (V.debug())[find(name)]
	return r ~= nil and r.g ~= nil
end
function cmd.san(name)
	local r = (V.debug())[find(name)]
	local h, c = me.Character.Humanoid, r.san.Chan
	return ("%.1f %s %s %s"):format(c.Position.Y, tostring(c.CanCollide), h:GetState().Name, h.FloorMaterial.Name)
end
function cmd.tro()
	return workspace:GetAttribute("Tro")
end
function cmd.di(dir, secs)
	local t0 = os.clock()
	local on = RunService.RenderStepped:Connect(function()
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
rf.OnClientInvoke = function(name, ...)
	return cmd[name](...)
end
