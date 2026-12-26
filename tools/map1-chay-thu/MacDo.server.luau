-- Chỉ dùng trong XemMap1.rbxlx (tools/mo-map1.mjs), không vào game thật: cho nhân vật Tiên Phong vào map để chạy thử.
local Players = game:GetService("Players")
local TrangPhuc = require(script.Parent.TrangPhuc)
local MAU = Color3.fromRGB(52, 50, 54)

local function thanNguoi(): HumanoidDescription
	local d = Instance.new("HumanoidDescription")
	d.HeadColor, d.TorsoColor, d.LeftArmColor, d.RightArmColor, d.LeftLegColor, d.RightLegColor = MAU, MAU, MAU, MAU, MAU, MAU
	return d
end

local function vao(p: Player)
	local function tai()
		p:LoadCharacterWithHumanoidDescription(thanNguoi())
	end
	p.CharacterAdded:Connect(function(char)
		local hum = char:WaitForChild("Humanoid") :: Humanoid
		char:WaitForChild("Head")
		TrangPhuc.wear(char, "TienPhong")
		TrangPhuc.watch(char, function()
			return "TienPhong"
		end)
		hum.Died:Once(function()
			task.wait(2)
			if p.Parent then
				tai()
			end
		end)
	end)
	tai()
end

Players.PlayerAdded:Connect(vao)
for _, p in Players:GetPlayers() do
	task.spawn(vao, p)
end
