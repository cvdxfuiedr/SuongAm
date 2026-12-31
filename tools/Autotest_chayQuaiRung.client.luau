-- CHỈ có trong place test chayQuaiRung: đo hình quái đang hiện ở máy người chơi.
local me = game:GetService("Players").LocalPlayer
local rf = game:GetService("ReplicatedStorage"):WaitForChild("ThuQuaiRung", 90)
local V = require(me:WaitForChild("PlayerScripts"):WaitForChild("Client"):WaitForChild("MobView"))
local PHAN = { "Than", "Dau", "TayTrai", "TayPhai", "VuKhi", "ChanTrai", "ChanPhai", "ChanTT", "ChanTP", "ChanST", "ChanSP", "Duoi", "NanhTrai", "GacTrai", "SotTrai", "SotPhai" }
local tam = workspace:WaitForChild("QuaiTam")
local function giua(m) return (m:GetBoundingBox()).Position end
local cmd = {}
function cmd.do_(kind)
	local m = nil
	for _, d in tam:GetChildren() do
		m = d.Name == kind and math.abs(d:GetPivot().Position.Y - me.Character:GetPivot().Position.Y) < 40 and d or m
	end
	if not m then return nil end
	local out = { phan = 0, moi = false, chan = math.huge, cao = -math.huge }
	for _, name in PHAN do out.phan += m:FindFirstChild(name) and 1 or 0 end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 0.9 then
			out.moi = out.moi or d:IsA("PartOperation")
			local c, s = d.CFrame, d.Size / 2
			local y = c.Y - math.abs(c.RightVector.Y) * s.X - math.abs(c.UpVector.Y) * s.Y - math.abs(c.LookVector.Y) * s.Z
			out.cao = math.max(out.cao, c.Y)
			if y < out.chan then out.chan, out.thap = y, d.Parent.Name end
		end
	end
	-- cùng phép đo trên hình gốc: hộp của khối nghiêng thò xuống dưới mép thật, nên so với hình gốc chứ không so với đất
	local goc
	for _, kho in { "Map2_Quai", "Map2_Trum" } do -- đừng tìm cả ReplicatedStorage: DongTac cũng có mục trùng tên
		local k = game:GetService("ReplicatedStorage").DoHoa:FindFirstChild(kho)
		goc = goc or k and k:FindFirstChild(kind)
	end
	out.mau = math.huge
	for _, d in goc and goc:GetDescendants() or {} do
		if d:IsA("BasePart") and d.Transparency < 0.9 and d.Name ~= "Khop" then
			local c, s = d.CFrame, d.Size / 2
			out.mau = math.min(out.mau, c.Y - math.abs(c.RightVector.Y) * s.X - math.abs(c.UpVector.Y) * s.Y - math.abs(c.LookVector.Y) * s.Z)
		end
	end
	local ngang = m:FindFirstChild("TayPhai") and giua(m.TayPhai) - giua(m.TayTrai) or giua(m.ChanTP) - giua(m.ChanTT)
	out.huong = Vector3.yAxis:Cross((ngang * Vector3.new(1, 0, 1)).Unit).Z -- bài thử đặt nó nhìn về +Z
	out.x, out.z = giua(m.Than).X, giua(m.Than).Z
	return out
end
function cmd.sot()
	local m = tam:FindFirstChild("NguoiGanhThan")
	if not m then return nil end
	local function hien(name)
		for _, d in m[name]:GetDescendants() do
			if d:IsA("BasePart") and d.Transparency < 0.9 and d.LocalTransparencyModifier < 0.5 then return true end
		end
		return false
	end
	return { trai = hien("SotTrai"), phai = hien("SotPhai") }
end
local function thay(m)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and d.Position.Y > -200 then return true end
	end
	return false
end
-- có vật gì đang bay, đang buộc
function cmd.vat()
	local out = {}
	for _, d in tam:GetChildren() do
		if d.Name == "RiuNem" or d.Name == "ToHong" or d.Name == "QuaChanSat" then out[d.Name] = true end
	end
	return out
end
function cmd.cam(kind)
	local m = tam:FindFirstChild(kind)
	return m ~= nil and m:FindFirstChild("VuKhi") ~= nil and thay(m.VuKhi)
end
function cmd.gan(xa)
	local o = V.nearest(me.Character:GetPivot().Position, xa)
	return o and o.id or nil
end
local function bays()
	local out = {}
	for _, d in tam:GetChildren() do
		if d:FindFirstChild("HamTrai") then table.insert(out, d) end
	end
	return out
end
function cmd.bay() return #bays() end
function cmd.bayCho()
	local b = bays()[1]
	if not b then return nil end
	local cf, co = b:GetBoundingBox()
	return { x = cf.Position.X, z = cf.Position.Z, day = cf.Position.Y - co.Y / 2, mo = (giua(b.HamTrai) - giua(b.HamPhai)).Magnitude }
end
rf.OnClientInvoke = function(name, ...) return cmd[name](...) end
