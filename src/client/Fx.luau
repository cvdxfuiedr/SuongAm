-- Hiệu ứng: lấy mẫu theo TÊN trong art/HieuUng.rbxm. Thiếu mẫu thì bỏ qua, không lỗi.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local Theme = require(ReplicatedStorage.Shared.Theme)
local Fx = { shake = 0 }
local lib = ReplicatedStorage:WaitForChild("DoHoa"):FindFirstChild("HieuUng")

local holder = Instance.new("Folder")
holder.Name = "HieuUngTam"
holder.Parent = workspace

function Fx.template(name: string): Instance?
	return lib and lib:FindFirstChild(name)
end

function Fx.clone(name: string): BasePart?
	local t = Fx.template(name)
	if not t or not t:IsA("BasePart") then
		return nil
	end
	local c = t:Clone()
	c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch = true, false, false, false
	c.Parent = holder
	return c
end

function Fx.play(name: string, pos: Vector3)
	local c = Fx.clone(name)
	if not c then
		return
	end
	c.CFrame = CFrame.new(pos)
	for _, d in c:GetDescendants() do
		if d:IsA("ParticleEmitter") then
			d:Emit(d:GetAttribute("SoHat") or 10)
		elseif d:IsA("Sound") then
			d:Play()
		end
	end
	Debris:AddItem(c, 4)
end

function Fx.kick(amount: number)
	Fx.shake = math.max(Fx.shake, amount)
end

function Fx.number(pos: Vector3, text: string, color, big: boolean?)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.Size = true, false, false, false, 1, Vector3.one * 0.2
	p.CFrame = CFrame.new(pos + Vector3.new(math.random() * 3 - 1.5, 0, math.random() * 3 - 1.5))
	local g = Instance.new("BillboardGui")
	g.Size, g.AlwaysOnTop, g.Parent = UDim2.fromOffset(160, 50), true, p
	local t = Instance.new("TextLabel")
	t.Size, t.BackgroundTransparency, t.Text = UDim2.fromScale(1, 1), 1, text
	t.FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold)
	t.TextSize, t.TextColor3, t.TextStrokeTransparency = big and 34 or 22, Color3.fromRGB(table.unpack(color or Theme.SAT_THUONG)), 0.4
	t.Parent = g
	p.Parent = holder
	TweenService:Create(p, TweenInfo.new(0.7), { CFrame = p.CFrame + Vector3.new(0, 3, 0) }):Play()
	TweenService:Create(t, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	Debris:AddItem(p, 0.8)
end

return Fx
