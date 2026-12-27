-- CHỈ có trong place test chayDoLang: tay mắt phía client cho bài test đồ dùng, bùa có luật.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local me = game:GetService("Players").LocalPlayer
local rf = ReplicatedStorage:WaitForChild("ThuDoLang", 90)
local net = ReplicatedStorage:WaitForChild("Mang"):WaitForChild("DoCap")
local client = me:WaitForChild("PlayerScripts"):WaitForChild("Client")
local U, Hud = require(client:WaitForChild("BagUi")), require(client.Hud)
require(ReplicatedStorage.Shared.Lang).code = "vi"
local cmd = {}
function cmd.dung(i, id)
	local look = me.Character.HumanoidRootPart.CFrame.LookVector
	net:FireServer("dung", i, id, math.atan2(-look.X, -look.Z))
end
function cmd.bang()
	return tostring(U.showing())
end
function cmd.chu(text)
	for _, d in Hud.root:GetDescendants() do
		if d:IsA("TextLabel") and d.Text:find(text, 1, true) then
			return true
		end
	end
	return false
end
function cmd.chon(i)
	local st = U.state()
	net:FireServer("chon", st.pending[1].id, i)
end
rf.OnClientInvoke = function(name, ...)
	return cmd[name](...)
end
