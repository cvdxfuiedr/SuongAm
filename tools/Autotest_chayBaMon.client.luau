-- CHỈ có trong place test chayBaMon: tay mắt phía client.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local me = game:GetService("Players").LocalPlayer
local rf = ReplicatedStorage:WaitForChild("ThuBaMon", 90)
local net = ReplicatedStorage:WaitForChild("Mang"):WaitForChild("DoCap")
local client = me:WaitForChild("PlayerScripts"):WaitForChild("Client")
local Hud = require(client:WaitForChild("Hud"))
require(ReplicatedStorage.Shared.Lang).code = "vi"
local cmd, view = {}, nil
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
function cmd.fire(...)
	net:FireServer(...)
end
function cmd.dung(i, id)
	local look = me.Character.HumanoidRootPart.CFrame.LookVector
	net:FireServer("dung", i, id, math.atan2(-look.X, -look.Z))
end
function cmd.dongho(id)
	local box = Hud.root:FindFirstChild("TacDung")
	return box ~= nil and box:FindFirstChild(id) ~= nil
end
function cmd.chu(text)
	for _, d in Hud.root:GetDescendants() do
		if d:IsA("TextLabel") and d.Text:find(text, 1, true) then
			return true
		end
	end
	return false
end
function cmd.nut(name)
	local b = Hud.root:FindFirstChild(name, true)
	return b ~= nil and b.AbsoluteSize.Y > 20
end
function cmd.giu()
	local n = 0
	for _, x in workspace.Terrain:GetChildren() do
		n += x.Name == "CocChuong" and 1 or 0
	end
	local l = Hud.root:FindFirstChild("GiuChuong")
	return { coc = n, dong = l.Visible, chu = l.Text }
end
function cmd.bam(name) -- ép lời nhắc bật như máy đã bị sửa
	local m = workspace.DiaDiem.CoQuan:WaitForChild(name, 15)
	if not m then
		local co = {}
		for _, x in workspace.DiaDiem.CoQuan:GetChildren() do table.insert(co, x.Name) end
		error(("máy khách không thấy %s, đang có: %s, đứng ở %s"):format(name, table.concat(co, ", "), tostring(me.Character.HumanoidRootPart.Position)))
	end
	local pr = m:WaitForChild("Neo", 5):WaitForChild("ProximityPrompt", 5)
	local old = view
	view = CFrame.lookAt(me.Character.HumanoidRootPart.Position + Vector3.new(0, 5, 0.1), pr.Parent.Position)
	pr.MaxActivationDistance = 30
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
rf.OnClientInvoke = function(name, ...)
	return cmd[name](...)
end
