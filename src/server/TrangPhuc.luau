-- Mặc đồ nhân vật: art/NhanVat.rbxm, mỗi nhân vật 1 Model, trong đó mỗi bộ phận (Head, UpperTorso...) là 1 Model có khối "Khop"
-- trùng tâm bộ phận đó trên người. Thiếu file hay thiếu món nào thì bỏ qua món đó.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ArtNames = require(ReplicatedStorage.Shared.ArtNames)
local M = {}

-- cỡ bộ phận mà đồ được vẽ theo (người R15 chuẩn)
local REF = { Head = 1.2, UpperTorso = 1.6, LowerTorso = 0.4, LeftUpperArm = 1.17, RightUpperArm = 1.17, LeftLowerArm = 1.05, RightLowerArm = 1.05, LeftHand = 0.3, RightHand = 0.3, LeftUpperLeg = 1.22, RightUpperLeg = 1.22, LeftLowerLeg = 1.19, RightLowerLeg = 1.19 }

local function hideHair(x: Instance, off: boolean?)
	if x:IsA("Accessory") and (x.AccessoryType == Enum.AccessoryType.Hat or x.AccessoryType == Enum.AccessoryType.Hair) then
		local h = x:FindFirstChild("Handle")
		if h and h:IsA("BasePart") then
			h.Transparency = off and 0 or 1
		end
	end
end

function M.wear(char: Model, id: string?)
	local old = char:FindFirstChild("TrangPhuc")
	if old then
		if old:FindFirstChild("Head") then -- bộ cũ có đầu: trả lại tóc mũ
			for _, x in char:GetChildren() do
				hideHair(x, true)
			end
		end
		old:Destroy()
	end
	local art = ReplicatedStorage.DoHoa:FindFirstChild("NhanVat")
	local src = id and art and art:FindFirstChild(id)
	if not src then
		return
	end
	local out = Instance.new("Model")
	out.Name = "TrangPhuc"
	out:SetAttribute("Ten", id)
	for _, m in src:GetChildren() do
		local limb = char:FindFirstChild(m.Name)
		if m:IsA("Model") and limb and limb:IsA("BasePart") and ArtNames.drawn(m) then
			local c = m:Clone()
			ArtNames.dropModel(c)
			local ref = REF[m.Name]
			local k = ref and math.clamp(limb.Size.Y / ref, 0.7, 1.4) or 1
			if m.Name == "Head" then
				k = math.clamp(math.max(limb.Size.X, limb.Size.Z) / 1.2, 0.8, 1.5) -- đầu mỗi người một kiểu, theo bề ngang mới vừa
			end
			c:ScaleTo(k)
			local khop = c:FindFirstChild(ArtNames.KHOP)
			if khop and khop:IsA("BasePart") then
				for _, x in c:GetDescendants() do
					if x:IsA("BasePart") then
						x.Anchored, x.CanCollide, x.CanQuery, x.CanTouch, x.Massless = false, false, false, false, true
						if x ~= khop then
							local j = Instance.new("WeldConstraint")
							j.Part0, j.Part1, j.Parent = khop, x, khop
						end
					end
				end
				local w = Instance.new("Weld")
				w.Part0, w.Part1, w.Parent = limb, khop, khop
				c.Parent = out
			end
		end
	end
	if out:FindFirstChild("Head") then
		for _, x in char:GetChildren() do
			hideHair(x)
		end
	end
	out.Parent = char
end

-- ngoại hình tải xong thì Roblox thay tay chân, thêm tóc mũ: mặc lại
function M.watch(char: Model, idOf: () -> string?)
	local due = false
	char.ChildAdded:Connect(function(x)
		local worn = char:FindFirstChild("TrangPhuc")
		if x:IsA("Accessory") and worn and worn:FindFirstChild("Head") then -- có vẽ đầu thì mới giấu tóc mũ
			hideHair(x)
		end
		if not due and x:IsA("BasePart") and REF[x.Name] then
			due = true
			task.delay(0.3, function()
				due = false
				if char.Parent then
					M.wear(char, idOf())
				end
			end)
		end
	end)
end

return M
