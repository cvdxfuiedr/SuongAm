-- CHỈ có trong place test chayCam (tools/autotest.ps1 nạp): đo món trên tay theo từng khung hình.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local me = game:GetService("Players").LocalPlayer
local rf = ReplicatedStorage:WaitForChild("ThuCam", 60)
local client = me:WaitForChild("PlayerScripts"):WaitForChild("Client")
local Dung, Hud = require(client:WaitForChild("DoDungView")), require(client.Hud)
local TAY = CFrame.new(0, -0.15, 0) * CFrame.Angles(math.rad(-90), 0, 0)
local cmd = {}

local function moiKhung(secs: number, fn: () -> ())
	local con = RunService.RenderStepped:Connect(fn)
	task.wait(secs)
	con:Disconnect()
end
local function khoiCua(m: Instance): { BasePart }
	local out = {}
	for _, x in m:GetDescendants() do
		if x:IsA("BasePart") and x.Transparency < 1 then
			table.insert(out, x)
		end
	end
	return out
end
-- điểm thấp nhất của một khối
local function day(x: BasePart): number
	local c, s = x.CFrame, x.Size / 2
	return c.Y - math.abs(c.RightVector.Y) * s.X - math.abs(c.UpVector.Y) * s.Y - math.abs(c.LookVector.Y) * s.Z
end

function cmd.do_(secs: number)
	local char = me.Character
	local w, root, hum = char.VuKhi, char.HumanoidRootPart, char.Humanoid
	local ds, r = khoiCua(w), { khung = 0, lech = 0, thap = 99, quang = 0, riu = 0, xoay = 0 }
	local mui, xa = nil, 0 -- khối xa tay nhất: mũi vũ khí
	for _, x in ds do
		local d = (x.Position - w.Cam.Position).Magnitude
		if d > xa then
			mui, xa = x, d
		end
	end
	local trai, cu, truoc = w:FindFirstChild("CamTrai", true), nil, nil
	moiKhung(secs, function()
		r.khung += 1
		local dat = root.Position.Y - hum.HipHeight - root.Size.Y / 2
		for _, x in ds do
			r.thap = math.min(r.thap, day(x) - dat)
		end
		r.lech = math.max(r.lech, ((char.RightHand.CFrame * TAY).Position - w.Cam.Position).Magnitude, trai and ((char.LeftHand.CFrame * TAY).Position - trai.Position).Magnitude or 0)
		local at = root.CFrame:PointToObjectSpace(mui.Position)
		r.quang += cu and (at - cu).Magnitude or 0
		cu = at
		local riu = workspace:FindFirstChild("RiuBay")
		if riu then
			r.riu += 1
			local up = riu:GetPivot().UpVector
			r.xoay += truoc and math.acos(math.clamp(up:Dot(truoc), -1, 1)) or 0
			truoc = up
		else
			truoc = nil
		end
	end)
	return r
end
function cmd.hinh(id: string)
	local g = Dung.icon(Hud.root, id, 0, 0, 40)
	local r = { lop = g.ClassName, khoi = #khoiCua(g) }
	g:Destroy()
	return r
end
function cmd.bay(id: string, secs: number)
	local r = { khung = 0, khoi = 0 }
	moiKhung(secs, function()
		local m = workspace:FindFirstChild("Du_" .. id)
		if m then
			r.khung += 1
			r.khoi = math.max(r.khoi, #khoiCua(m))
		end
	end)
	return r
end
rf.OnClientInvoke = function(name, ...)
	return cmd[name == "do" and "do_" or name](...)
end
