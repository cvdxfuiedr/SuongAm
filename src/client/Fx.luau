-- Hiệu ứng: lấy mẫu theo TÊN trong art/HieuUng.rbxm, rồi art/HieuUngMoi.rbxm. Thiếu mẫu thì bỏ qua, không lỗi.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Theme = require(ReplicatedStorage.Shared.Theme)
local AmThanh = require(script.Parent.AmThanh)
local CaiDat = require(script.Parent.CaiDat)
local MucHinh = require(script.Parent.MucHinh)
local Fx = { shake = 0 }
local art = ReplicatedStorage:WaitForChild("DoHoa")
local libs = {}
for _, n in { "HieuUng", "HieuUngMoi", "HieuUngNhanVat", "HieuUngBoss", "HieuUng10" } do -- mẫu trùng tên thì file đứng trước được dùng
	table.insert(libs, art:FindFirstChild(n))
end

local holder = Instance.new("Folder")
holder.Name = "HieuUngTam"
holder.Parent = workspace

function Fx.template(name: string): Instance?
	for _, lib in libs do
		local t = lib:FindFirstChild(name)
		if t then
			return t
		end
	end
	return nil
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

-- khối dùng lại nhiều lần (dấu báo đòn, lửa, sóng): mượn bằng take, trả bằng give, không hủy. Thiếu mẫu thì ra khối trơn
local pool = {}
local AWAY = CFrame.new(0, -300, 0)
local ROUND = { VongBao = true, VongDay = true, LuaVong = true, BongDen = true, VienBong = true, DauAn = true, NuocSau = true }
local BULK = { ReNhon = Vector3.new(1.3, 5, 1.6), SongRe = Vector3.new(3, 2, 1.6), VongSong = Vector3.new(3, 1, 1.6), ManhBay = Vector3.new(1.3, 0.3, 3.6), KhienSat = Vector3.new(3.6, 5, 0.5), MuiTen = Vector3.new(0.18, 0.18, 3), MuiTenXuyen = Vector3.new(0.4, 0.4, 5), CocDay = Vector3.new(0.3, 3, 0.3), SoiDay = Vector3.new(16, 0.08, 0.08), TenRoi = Vector3.new(0.18, 3, 0.18), BongMua = Vector3.new(2, 5, 1), MatXich = Vector3.new(0.5, 0.25, 1.1), SongBun = Vector3.new(3, 2.4, 1.6), DocBay = Vector3.new(1.6, 1.6, 2.4), TiaSet = Vector3.new(0.8, 0.8, 7), LuoiSuong = Vector3.new(3.2, 0.3, 2.4), SongGio = Vector3.new(3, 2, 1.4) }
local function smoke(p: BasePart, on: boolean)
	for _, d in p:GetDescendants() do
		if d:IsA("ParticleEmitter") then
			d.Enabled = on
		end
	end
end
local co = setmetatable({}, { __mode = "k" }) -- [khối] = { cỡ, màu } lúc mới sinh. Khối dùng lại mà giữ cỡ của đòn trước thì vòng báo hiện mảng sai chỗ
function Fx.take(name: string): BasePart
	local free = pool[name]
	local p = free and table.remove(free)
	if not p then
		p = Fx.clone(name)
		if not p then
			p = Instance.new("Part")
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			p.Shape = ROUND[name] and Enum.PartType.Cylinder or Enum.PartType.Block
			p.Size, p.Color = BULK[name] or Vector3.new(0.12, 0.12, 0.5), name == "BongDen" and Color3.new() or Color3.new(1, 1, 1)
			p.Material, p.Transparency, p.Parent = Enum.Material.Neon, 0.4, holder
		end
		p:SetAttribute("Mau", name)
		p.CFrame = AWAY
		co[p] = { p.Size, p.Color }
	else
		p.Size, p.Color = co[p][1], co[p][2]
	end
	smoke(p, true)
	return p
end
function Fx.give(p: BasePart)
	local name = p:GetAttribute("Mau")
	smoke(p, false)
	p.CFrame = AWAY
	pool[name] = pool[name] or {}
	table.insert(pool[name], p)
end

-- vòng báo dưới đất: nền nhạt đủ cỡ + ruột lớn dần, ruột đầy là lúc trúng. Mượn bằng ring, trả bằng ringOff
local FLAT = CFrame.Angles(0, 0, math.rad(90)) -- khối trụ nằm dọc trục X, lật xuống mặt đất
local function disc(p: BasePart, at: Vector3, r: number)
	p.Size, p.CFrame = Vector3.new(p.Size.X, r * 2, r * 2), CFrame.new(at) * FLAT
end
function Fx.ring(at: Vector3, r: number)
	local h = { back = Fx.take("VongBao"), fill = Fx.take("VongDay") }
	Fx.ringAt(h, at, r, 0)
	return h
end
function Fx.ringAt(h, at: Vector3, r: number, u: number)
	disc(h.back, at + Vector3.new(0, 0.12, 0), r)
	disc(h.fill, at + Vector3.new(0, 0.2, 0), math.max(0.3, r * math.clamp(u, 0, 1)))
end
function Fx.ringOff(h)
	Fx.give(h.back)
	Fx.give(h.fill)
end

-- phun hạt + kêu một phát. Tiếng lấy trong art/AmThanh theo tên hiệu ứng, chưa có thì dùng Sound để sẵn trong mẫu.
-- tieng: kêu tên khác thay cho tên hiệu ứng. false = để im, chỗ gọi tự lo tiếng
local shots = {} -- [tên] = mẫu đã xong, dùng lại cho lần sau
function Fx.play(name: string, pos: Vector3, tieng: (string | boolean)?)
	local quiet = tieng == false and AmThanh.has or tieng ~= false and AmThanh.play((tieng or name) :: string, pos)
	local free = shots[name]
	local c = free and table.remove(free)
	if not c then
		local p = Fx.clone(name)
		if not p then
			return
		end
		c = { p = p, hat = {}, keu = {} }
		for _, d in p:GetDescendants() do
			if d:IsA("ParticleEmitter") then
				table.insert(c.hat, d)
			elseif d:IsA("Sound") then
				AmThanh.adopt(d)
				table.insert(c.keu, d)
			end
		end
	end
	c.p.CFrame = CFrame.new(pos)
	for _, d in c.hat do
		d:Emit(MucHinh.hat(d:GetAttribute("SoHat") or 10))
	end
	for _, d in quiet and {} or c.keu do
		d:Play()
	end
	task.delay(4, function()
		c.p.CFrame = AWAY
		shots[name] = shots[name] or {}
		table.insert(shots[name], c)
	end)
end

function Fx.kick(amount: number)
	if CaiDat.to.rung then
		Fx.shake = math.max(Fx.shake, amount)
	end
end

-- số sát thương bay lên: dùng lại khối cũ, không tạo mới mỗi nhát chém
local RISE, HIGH = 0.7, 3
local SCALE = { 0.75, 1, 1.4 } -- cỡ số trong cài đặt: nhỏ, vừa, to
local numbers, spare = {}, {} -- đang bay | đang rảnh
local function newNumber()
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.Size = "So", true, false, false, false, 1, Vector3.one * 0.2
	local g = Instance.new("BillboardGui")
	g.Size, g.AlwaysOnTop, g.Parent = UDim2.fromOffset(160, 50), true, p
	local t = Instance.new("TextLabel")
	t.Size, t.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	t.FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold)
	t.Parent = g
	p.Parent = holder
	return { p = p, g = g, t = t, at = Vector3.zero, from = 0 }
end

function Fx.number(pos: Vector3, text: string, color, big: boolean?)
	local size = CaiDat.to.so
	if size == 0 and text:match("^%-?%d") then
		return -- tắt số sát thương. Chữ (ĐỠ CHUẨN, VỠ THẾ...) và "+điểm" cứu đồng đội vẫn hiện
	end
	local n = table.remove(spare) or newNumber()
	n.at, n.from = pos + Vector3.new(math.random() * 3 - 1.5, 0, math.random() * 3 - 1.5), os.clock()
	n.p.CFrame = CFrame.new(n.at)
	n.t.Text, n.t.TextSize, n.t.TextColor3 = text, math.floor((big and 34 or 22) * (SCALE[size] or 1) + 0.5), Color3.fromRGB(table.unpack(color or Theme.SAT_THUONG))
	n.t.TextTransparency, n.t.TextStrokeTransparency = 0, 0.4
	n.g.Enabled = true
	table.insert(numbers, n)
end

RunService.PreRender:Connect(function()
	local now = os.clock()
	for i = #numbers, 1, -1 do
		local n = numbers[i]
		local u = (now - n.from) / RISE
		if u >= 1 then
			n.g.Enabled, n.p.CFrame = false, AWAY
			table.remove(numbers, i)
			table.insert(spare, n)
		else
			n.p.CFrame = CFrame.new(n.at + Vector3.new(0, HIGH * u * (2 - u), 0)) -- lên nhanh rồi chậm lại, mờ dần về cuối
			n.t.TextTransparency, n.t.TextStrokeTransparency = u * u, 0.4 + 0.6 * u * u
		end
	end
end)

return Fx
