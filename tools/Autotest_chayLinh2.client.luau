-- CHỈ có trong place test chayLinh2: đo hình lính đang hiện ở máy người chơi.
local RS = game:GetService("ReplicatedStorage")
local rf = RS:WaitForChild("ThuLinh2", 90)
local MP = require(RS.Shared.MobPoses)
-- boss nhỏ có hình vỡ giáp (art/Map1_BossVo): khối của trạng thái chưa tới bị MobView cất xuống dưới 300 stud, không được tính
local function cat(d) return d:GetAttribute("Hien") ~= nil and d.Position.Y < -150 end
local function giua(m)
	local lo, hi, an = nil, nil, false
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			if cat(d) then
				an = true
			else
				lo, hi = lo and lo:Min(d.Position) or d.Position, hi and hi:Max(d.Position) or d.Position
			end
		end
	end
	return an and lo and (lo + hi) / 2 or (m:GetBoundingBox()).Position
end
local function tim(kind)
	local toi = game:GetService("Players").LocalPlayer.Character:GetPivot().Position
	for _, d in workspace.QuaiTam:GetChildren() do
		if d.Name == kind and d:FindFirstChild("Than") and math.abs(giua(d.Than).Y - toi.Y) < 40 then return d end
	end
	return nil
end
local function bien(m) -- thấp nhất, cao nhất
	local lo, hi = math.huge, -math.huge
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 0.95 and not cat(d) then
			local c, s = d.CFrame, d.Size / 2
			local h = math.abs(c.RightVector.Y) * s.X + math.abs(c.UpVector.Y) * s.Y + math.abs(c.LookVector.Y) * s.Z
			lo, hi = math.min(lo, c.Y - h), math.max(hi, c.Y + h)
		end
	end
	return lo, hi
end
local cmd = {}
function cmd.do_(kind)
	local m = tim(kind)
	if not m then return nil end
	local out = { khoi = 0, dau = giua(m.Dau).Y }
	local tat
	tat, out.cao = bien(m)
	out.chan, out.ai = math.huge, ("cả hình %.2f"):format(tat)
	for _, n in { "ChanTrai", "ChanPhai", "ChanTT", "ChanTP", "ChanST", "ChanSP" } do -- mũi giáo chúc xuống đất không tính là chân
		if m:FindFirstChild(n) then out.chan = math.min(out.chan, (bien(m[n]))) end
	end
	for _, n in { "VuKhi" } do
		if m:FindFirstChild(n) then out.ai ..= (", vũ khí %.2f"):format((bien(m[n]))) end
	end
	for _, d in m:GetDescendants() do out.khoi += d:IsA("BasePart") and d:GetAttribute("Hien") == nil and 1 or 0 end
	-- khối cứng CSG chép từ file: cùng AssetId hoặc cùng cỡ với file mới, file cũ thì khác số khối
	local vo = RS.DoHoa:FindFirstChild("Map1_BossVo")
	local src, n = vo and vo:FindFirstChild(kind) or RS.DoHoa.Map1_Quai2:FindFirstChild(kind), 0
	for _, d in src and src:GetDescendants() or {} do n += d:IsA("BasePart") and d.Name ~= "Khop" and d:GetAttribute("Hien") == nil and 1 or 0 end
	out.moi = n == out.khoi and m:FindFirstChildWhichIsA("PartOperation", true) ~= nil
	-- trái sang phải xoay 90 độ ra hướng mặt; bài thử đặt nó nhìn về +Z
	local set = MP.BO[kind]
	local t, p = "TayTrai", "TayPhai"
	if set == "QUA" then t, p = "ChanTrai", "ChanPhai" elseif MP.THU[set] then t, p = "ChanTT", "ChanTP" end
	out.huong = Vector3.yAxis:Cross((giua(m[p]) - giua(m[t])) * Vector3.new(1, 0, 1)).Unit.Z
	return out
end
-- theo dõi secs giây: di = hai chân (cánh quạ: đầu cánh lên xuống) dời bao nhiêu, vung = bộ phận ten dời bao xa so với thân
function cmd.theo(kind, secs, ten)
	local m, t0 = tim(kind), os.clock()
	if not m then return nil end
	local set = MP.BO[kind]
	local a, b = "ChanTrai", "ChanPhai"
	if set == "QUA" then a, b = "CanhTraiNgoai", "Than" elseif MP.THU[set] then a, b = "ChanTT", "ChanST" end
	local o, d0, v0 = { di = 0, vung = 0, cao = -math.huge, thap = math.huge }, nil, nil
	while os.clock() - t0 < secs and m.Parent do
		local d, v = giua(m[a]) - giua(m[b]), giua(m[ten]) - giua(m.Than)
		d0, v0 = d0 or d, v0 or v
		o.di, o.vung = math.max(o.di, (d - d0).Magnitude), math.max(o.vung, (v - v0).Magnitude)
		local lo, hi = bien(m)
		o.cao = math.max(o.cao, hi)
		o.thap = os.clock() - t0 > 0.8 and math.min(o.thap, lo) or o.thap
		task.wait()
	end
	return o
end
function cmd.thanh(kind)
	local m = tim(kind)
	local g = m and m:FindFirstChild("Mau", true)
	return g ~= nil and g:IsA("BillboardGui") and g.Enabled
end
rf.OnClientInvoke = function(name, ...) return cmd[name](...) end
