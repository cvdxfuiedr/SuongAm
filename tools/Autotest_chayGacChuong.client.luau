-- CHỈ có trong place test chayGacChuong: đo hình Kẻ Gác Chuông đang hiện ở máy người chơi.
local rf = game:GetService("ReplicatedStorage"):WaitForChild("ThuGacChuong", 90)
local V = require(game:GetService("Players").LocalPlayer.PlayerScripts:WaitForChild("Client"):WaitForChild("BossView"))
local cmd = {}
local function chan(d: BasePart): (number, number) -- mép thấp, mép cao
	local c, s = d.CFrame, d.Size / 2
	local h = math.abs(c.RightVector.Y) * s.X + math.abs(c.UpVector.Y) * s.Y + math.abs(c.LookVector.Y) * s.Z
	return c.Y - h, c.Y + h
end
-- khối nào đang hiện theo trạng thái (thuộc tính Hien): "chuong0 pha1"
function cmd.the(kind)
	local m, co, out = workspace:FindFirstChild("Boss"), {}, {}
	for _, d in m and m:GetDescendants() or {} do
		local h = d:IsA("BasePart") and d:GetAttribute("Hien")
		if h and d.Position.Y > -100 and not co[h] then
			co[h] = true
			table.insert(out, h)
		end
	end
	table.sort(out)
	return table.concat(out, " ")
end
function cmd.hinh()
	local m = workspace:FindFirstChild("Boss")
	local out = { phan = 0, union = 0, chan = math.huge, cao = -math.huge, giua = 0 }
	if not m then return out end
	for _, name in { "Than", "Dau", "TayTrai", "TayPhai", "ChanTrai", "ChanPhai", "Chuy" } do out.phan += m:FindFirstChild(name) and 1 or 0 end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and d.Name ~= "Khop" and d.Position.Y > -100 then
			out.union += d:IsA("PartOperation") and 1 or 0
			local a, b = chan(d)
			if d.Parent == m.ChanTrai or d.Parent == m.ChanPhai then out.chan = math.min(out.chan, a - V.pos.Y) end
			out.cao = math.max(out.cao, b - V.pos.Y)
		end
	end
	out.giua = m.Than.Khop.Position.Y - V.pos.Y
	return out
end
-- từ lúc trúng tới 0,1 giây sau: bắn tia thẳng xuống quanh boss xem lưỡi hái phủ tới đâu
function cmd.do_(name)
	local out = { gan = math.huge, xa = 0, thap = math.huge }
	local t0 = os.clock()
	repeat task.wait() local a = V.attack() until a and a.name == name or os.clock() - t0 > 4
	local a = V.attack()
	if not a then return out end
	local chuy = workspace.Boss.Chuy
	local ray = RaycastParams.new()
	ray.FilterType, ray.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { chuy }
	while workspace:GetServerTimeNow() < a.hitAt do task.wait() end
	for _, d in chuy:GetDescendants() do
		if d:IsA("BasePart") and d.Name ~= "Khop" then d.CanQuery = true end
	end
	while workspace:GetServerTimeNow() < a.hitAt + 0.12 do
		local goc = CFrame.new(V.pos) * CFrame.Angles(0, V.yaw, 0)
		for goi = -110, 110, 5 do
			local huong = goc * CFrame.Angles(0, math.rad(goi), 0)
			for r = 8, 21, 0.5 do
				local hit = workspace:Raycast((huong * CFrame.new(0, 0, -r)).Position - Vector3.new(0, 4, 0), Vector3.new(0, 10, 0), ray) -- chỉ kể khúc lưỡi thấp hơn 6 stud
				if hit then
					out.gan, out.xa = math.min(out.gan, r), math.max(out.xa, r)
				end
			end
		end
		for _, d in chuy:GetDescendants() do
			if d:IsA("BasePart") and d.Name ~= "Khop" and d.Position.Y > -100 then out.thap = math.min(out.thap, (chan(d)) - V.pos.Y) end
		end
		if name == "BoChuy" then out.chuong = (goc:ToObjectSpace(chuy.Khop.CFrame * CFrame.new(1.55, 2.3, 0.56))).Position end
		task.wait()
	end
	for _, d in chuy:GetDescendants() do
		if d:IsA("BasePart") then d.CanQuery = false end
	end
	return out
end
function cmd.dang() return V.state end
rf.OnClientInvoke = function(name, ...) return cmd[name](...) end
