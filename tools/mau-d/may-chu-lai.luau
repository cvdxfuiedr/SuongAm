-- Chỉ để đi thử: mặc bộ giáp hiệp sĩ mẫu C lên nhân vật R15
local Players, RSx = game:GetService("Players"), game:GetService("ReplicatedStorage")
local BO = { "GiapThu", "GiapA", "GiapD" }
local doi = Instance.new("RemoteEvent") doi.Name, doi.Parent = "DoiGiap", RSx
local CHA = { LowerTorso = { "HumanoidRootPart", "Root" }, UpperTorso = { "LowerTorso", "Waist" }, Head = { "UpperTorso", "Neck" } }
for _, b in { "Left", "Right" } do
	CHA[b .. "UpperArm"], CHA[b .. "LowerArm"], CHA[b .. "Hand"] = { "UpperTorso", b .. "Shoulder" }, { b .. "UpperArm", b .. "Elbow" }, { b .. "LowerArm", b .. "Wrist" }
	CHA[b .. "UpperLeg"], CHA[b .. "LowerLeg"], CHA[b .. "Foot"] = { "LowerTorso", b .. "Hip" }, { b .. "UpperLeg", b .. "Knee" }, { b .. "LowerLeg", b .. "Ankle" }
end
local function mac(char)
	local cu = char:FindFirstChild("Giap") if cu then cu:Destroy() end
	local kho = RSx:WaitForChild(BO[Players:GetPlayerFromCharacter(char):GetAttribute("Bo") or 1])
	local hum = char:WaitForChild("Humanoid") for t in CHA do char:WaitForChild(t) end char:WaitForChild("HumanoidRootPart")
	local nghi = { HumanoidRootPart = CFrame.new() } -- tư thế đứng thẳng của từng bộ phận so với gốc
	local function tu(t) if nghi[t] then return nghi[t] end local c = CHA[t] local r = c[2] .. "RigAttachment" nghi[t] = tu(c[1]) * char[c[1]]:WaitForChild(r).CFrame * char[t]:WaitForChild(r).CFrame:Inverse() return nghi[t] end
	local day = tu("LeftFoot").Position.Y - char.LeftFoot.Size.Y / 2
	for t in CHA do char[t].Transparency = 1 end
	for _, d in char.Head:GetChildren() do if d:IsA("Decal") then d:Destroy() end end
	local m = Instance.new("Model") m.Name = "Giap"
	for _, x in kho:GetChildren() do local p = x:Clone() local t = p:GetAttribute("Khop") local b = char[t]
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, false, true
		local cf = tu(t):Inverse() * CFrame.new(0, day, 0) * p:GetAttribute("Cho") p.CFrame = b.CFrame * cf
		local w = Instance.new("Weld") w.Part0, w.Part1, w.C0, w.Parent = b, p, cf, p p.Parent = m end
	m.Parent = char
end
local function vao(p)
	local function tai() local d = Instance.new("HumanoidDescription") d.WidthScale, d.DepthScale, d.HeadScale = 0.75, 0.75, 0.95 p:LoadCharacterWithHumanoidDescription(d) end
	p.CharacterAdded:Connect(function(c) mac(c) c:WaitForChild("Humanoid").Died:Once(function() task.wait(2) if p.Parent then tai() end end) end) tai()
end
Players.PlayerAdded:Connect(vao) for _, p in Players:GetPlayers() do task.spawn(vao, p) end

local luc = {} doi.OnServerEvent:Connect(function(p) if luc[p] and os.clock() - luc[p] < 0.4 then return end luc[p] = os.clock() p:SetAttribute("Bo", (p:GetAttribute("Bo") or 1) % #BO + 1) if p.Character then mac(p.Character) end end)
Players.PlayerRemoving:Connect(function(p) luc[p] = nil end)
