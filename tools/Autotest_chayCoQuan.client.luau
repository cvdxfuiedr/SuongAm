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
function cmd.troi()
	local e = game:GetService("Lighting"):FindFirstChild("KhuMau")
	return e ~= nil and e.Enabled
end
function cmd.di(dir, secs)
	local t0 = os.clock()
	while os.clock() - t0 < secs do
		me.Character.Humanoid:Move(dir)
		RunService.RenderStepped:Wait()
	end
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
