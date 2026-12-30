-- CHỈ có trong place test chayLinhMoi: đo hình lính đang hiện ở máy người chơi.
local rf = game:GetService("ReplicatedStorage"):WaitForChild("ThuLinhMoi", 90)
local PHAN = { "Than", "Dau", "TayTrai", "TayPhai", "VuKhi", "ChanTrai", "ChanPhai" }
local function tim(kind) -- chỉ con trên sân thử (treo cao 90 stud), không lấy nhầm lính canh gác dưới map
	local toi = game:GetService("Players").LocalPlayer.Character:GetPivot().Position
	for _, d in workspace:GetDescendants() do
		if d.Name == kind and d:IsA("Model") and d:FindFirstChild("Than") then
			for _, k in d.Than:GetDescendants() do -- khối của trạng thái khác đang cất dưới sâu, nên không dùng tâm cả con
				if k:IsA("BasePart") and math.abs(k.Position.Y - toi.Y) < 40 then
					return d
				end
			end
		end
	end
	return nil
end
local function giua(m) return (m:GetBoundingBox()).Position end
local cmd = {}
-- khối nào đang hiện theo trạng thái (thuộc tính Hien): "chuong0 pha1"
function cmd.the(kind)
	local m, co, out = tim(kind), {}, {}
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
function cmd.do_(kind)
	local m = tim(kind)
	if not m then return nil end
	local out = { phan = 0, khoi = 0, moi = false, chan = math.huge, cao = -math.huge, dau = giua(m.Dau).Y }
	for _, name in PHAN do out.phan += m:FindFirstChild(name) and 1 or 0 end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 0.9 and d.Position.Y > -100 then
			out.khoi += 1
			out.moi = out.moi or d:IsA("PartOperation")
			local c, s = d.CFrame, d.Size / 2
			local h = math.abs(c.RightVector.Y) * s.X + math.abs(c.UpVector.Y) * s.Y + math.abs(c.LookVector.Y) * s.Z
			out.chan, out.cao = math.min(out.chan, c.Y - h), math.max(out.cao, c.Y + h)
		end
	end
	-- vai phải trừ vai trái, xoay 90 độ ra hướng mặt; bài thử đặt nó nhìn về +Z
	local ngang = (giua(m.TayPhai) - giua(m.TayTrai)) * Vector3.new(1, 0, 1)
	out.huong = Vector3.yAxis:Cross(ngang).Unit.Z
	return out
end
-- theo dõi trong secs giây: hai chân lệch nhau tối đa bao nhiêu, vũ khí dời bao xa so với thân
function cmd.theo(kind, secs)
	local m, t0 = tim(kind), os.clock()
	if not m then return nil end
	local chan, dau, xa = 0, nil, 0
	while os.clock() - t0 < secs and m.Parent do
		chan = math.max(chan, ((giua(m.ChanTrai) - giua(m.ChanPhai)) * Vector3.new(1, 0, 1)).Magnitude)
		local v = giua(m.VuKhi) - giua(m.Than)
		dau = dau or v
		xa = math.max(xa, (v - dau).Magnitude)
		task.wait()
	end
	return { chan = chan, vukhi = xa }
end
function cmd.thanh(kind)
	local m = tim(kind)
	local g = m and m:FindFirstChild("Mau", true)
	return g ~= nil and g:IsA("BillboardGui") and g.Enabled
end
rf.OnClientInvoke = function(name, ...) return cmd[name](...) end
