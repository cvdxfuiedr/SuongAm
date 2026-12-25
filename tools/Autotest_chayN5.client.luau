-- CHỈ có trong place test chayN5: đọc dấu trên đầu người bị săn và mũi tên mép màn
local Players = game:GetService("Players")
local rf = game:GetService("ReplicatedStorage"):WaitForChild("ThuN5", 60)
if rf then
	rf.OnClientInvoke = function()
		local gui = Players.LocalPlayer:WaitForChild("PlayerGui")
		local mark, arrow = gui:FindFirstChild("BiSan", true), gui:FindFirstChild("MuiTenSuKien", true)
		local head = mark and mark.Enabled and mark.Adornee
		return { found = mark ~= nil and arrow ~= nil, mark = head and head.Parent.Name or nil, arrow = arrow ~= nil and arrow.Visible }
	end
end
