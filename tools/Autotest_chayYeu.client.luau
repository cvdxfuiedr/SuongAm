-- CHỈ có trong place test chayYeu: đổi mức hình thật rồi đo lượt vẽ, tam giác, và soi xem có trả lại đủ không
local RunService, Stats = game:GetService("RunService"), game:GetService("Stats")
local me = game:GetService("Players").LocalPlayer
local rf = game:GetService("ReplicatedStorage"):WaitForChild("DoYeu", 60)
local C = me:WaitForChild("PlayerScripts"):WaitForChild("Client")
local V, CaiDat = require(C:WaitForChild("MucHinh")), require(C:WaitForChild("CaiDat"))
local head
local CHUA = { "CoQuan", "PhongAn", "CoThu", "NetRieng", "Cau" }
local function chua(d) for _, n in CHUA do if d:FindFirstAncestor(n) then return true end end return false end
local cmd = {}
function cmd.dung()
	workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
	head = me.Character.HumanoidRootPart.Position + Vector3.new(0, 2, 0)
end
local function nhin(i: number)
	workspace.CurrentCamera.CFrame = CFrame.new(head) * CFrame.Angles(0, math.rad(i * 90), 0) * CFrame.Angles(math.rad(-14), 0, 0) * CFrame.new(0, 0, 14)
end
cmd.nhin = nhin
function cmd.muc(v: number)
	CaiDat.set("doHoa", v)
	task.wait(1.6)
	return V.muc
end
function cmd.do_()
	local out = { 0, 0 }
	for i = 0, 3 do
		nhin(i)
		for _ = 1, 5 do RunService.RenderStepped:Wait() end
		for _ = 1, 3 do
			RunService.RenderStepped:Wait()
			out[1] += Stats.SceneDrawcallCount / 12
			out[2] += Stats.SceneTriangleCount / 12000
		end
	end
	return out
end
local nho = {} -- đèn đang sáng lúc chưa đổi mức
function cmd.nho()
	table.clear(nho)
	for _, d in workspace:GetDescendants() do if d:IsA("Light") and d.Enabled then nho[d] = true end end
end
function cmd.soi()
	local mat = 0 -- đèn đã nhớ, vẫn còn trong máy (không phải phần map vừa bị bỏ đi) mà không sáng
	for d in nho do mat += d:IsDescendantOf(workspace) and not d.Enabled and 1 or 0 end
	local sang, khac, an, gan, tat, hat, map = 0, 0, 0, 1e9, 0, 0, workspace:FindFirstChild("Map" .. (workspace:GetAttribute("MapSo") or 1))
	for _, d in map:GetDescendants() do
		if d:IsA("BasePart") and d.LocalTransparencyModifier > 0 then
			if chua(d) then khac += 1 continue end -- cơ quan tự giấu, mức hình không được đụng
			an += 1
			local p = d.Position - workspace.CurrentCamera.CFrame.Position
			gan = math.min(gan, Vector2.new(p.X, p.Z).Magnitude)
		elseif d:IsA("Light") and d.Enabled then
			tat += 1
			sang += chua(d) and 1 or 0
		end
	end
	local kho = workspace:FindFirstChild("ThoiTiet")
	for _, d in kho and kho:GetDescendants() or {} do hat += d:IsA("ParticleEmitter") and d.Enabled and 1 or 0 end
	return { an = an, gan = gan, sang = tat, mat = mat, chua = sang, khac = khac, hat = hat, muc = V.muc }
end
rf.OnClientInvoke = function(ten: string, ...) return cmd[ten](...) end
