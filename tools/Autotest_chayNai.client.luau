-- CHỈ có trong place test chayNai: đo hình Chúa Nai và hai bóng đang hiện ở máy người chơi.
local rf = game:GetService("ReplicatedStorage"):WaitForChild("ThuNai", 90)
local V = require(game:GetService("Players").LocalPlayer.PlayerScripts:WaitForChild("Client"):WaitForChild("BossView"))
local PHAN = { "Than", "Ao", "Dau", "MatTrai", "MatPhai", "TayTrai", "TayPhai", "Gay", "ChanTrai", "ChanPhai" }
local cmd = {}
local function than(): { Model } -- con thật (có tim, có chân) đứng đầu
	local out = {}
	for _, m in workspace:GetChildren() do
		if m.Name == "Boss" and m:IsA("Model") and m:FindFirstChild("Than") then table.insert(out, m:FindFirstChild("ChanTrai") and 1 or #out + 1, m) end
	end
	return out
end
local function thap(d: BasePart): (number, number)
	local c, s = d.CFrame, d.Size / 2
	local h = math.abs(c.RightVector.Y) * s.X + math.abs(c.UpVector.Y) * s.Y + math.abs(c.LookVector.Y) * s.Z
	return c.Y - h, c.Y + h
end
function cmd.hinh(i)
	local m = than()[i]
	local out = { phan = 0, union = 0, chan = math.huge, thap = math.huge, cao = -math.huge, giua = 0, mat = 0, trong = true }
	if not m then return out end
	for _, name in PHAN do out.phan += m:FindFirstChild(name) and 1 or 0 end
	for _, name in { "MatTrai", "MatPhai" } do
		local x = m:FindFirstChild(name)
		out.mat += x and (x.Khop.Position - m.Dau.Khop.Position).Magnitude < 6 and 1 or 0
	end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and d.Name ~= "Khop" and d.Position.Y > V.pos.Y - 100 then
			out.union += d:IsA("PartOperation") and 1 or 0
			out.trong = out.trong and d.Transparency >= 0.2
			local a, b = thap(d)
			if d.Parent.Name:sub(1, 4) == "Chan" then out.chan = math.min(out.chan, a - V.pos.Y) end
			out.thap, out.cao = math.min(out.thap, a - V.pos.Y), math.max(out.cao, b - V.pos.Y)
		end
	end
	out.giua = m.Than.Khop.Position.Y - V.pos.Y
	return out
end
function cmd.bong() -- mấy bóng đang hiện trong sân
	local n = 0
	for i, m in than() do n += i > 1 and m.Than.Khop.Position.Y > V.pos.Y - 50 and 1 or 0 end
	return n
end
-- trong secs giây: nhiều nhất bao nhiêu khối dấu dưới đất, tay phải dời xa nhất bao nhiêu so với thân
function cmd.dang(secs, i)
	local m, out, t0 = than()[i], { dau = 0, lech = 0 }, os.clock()
	local dau
	while os.clock() - t0 < secs + 0.4 do
		local at = m.Than.Khop.CFrame:PointToObjectSpace(m.Gay.Khop.Position)
		dau = dau or at
		out.lech = math.max(out.lech, (at - dau).Magnitude)
		for _, x in V.marks do if x.tag == "don" then out.dau = math.max(out.dau, #x.parts) end end
		task.wait()
	end
	return out
end
function cmd.vach()
	local best, t0 = 0, os.clock()
	while os.clock() - t0 < 1 do
		local n = 0
		for _, x in V.marks do n += (x.tag == "don" or x.tag == "phu") and 1 or 0 end
		best = math.max(best, n)
		task.wait()
	end
	return best
end
function cmd.lech(...)
	local a, ds, xa = { ... }, V.targets(), 0
	for i, b in ds do xa = math.max(xa, (b.pos - V.origin() - Vector3.new(a[i * 2 - 1], 0, a[i * 2])).Magnitude) end
	return #ds == 3 and xa or 999
end
rf.OnClientInvoke = function(name, ...) return cmd[name](...) end
