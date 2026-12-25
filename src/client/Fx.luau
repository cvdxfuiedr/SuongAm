-- Hiệu ứng: lấy mẫu theo TÊN trong art/HieuUng.rbxm, rồi art/HieuUngMoi.rbxm. Thiếu mẫu thì bỏ qua, không lỗi.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local Theme = require(ReplicatedStorage.Shared.Theme)
local AmThanh = require(script.Parent.AmThanh)
local Fx = { shake = 0 }
local art = ReplicatedStorage:WaitForChild("DoHoa")
local libs = {}
for _, n in { "HieuUng", "HieuUngMoi", "HieuUngNhanVat", "HieuUngBoss" } do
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
local BULK = { ReNhon = Vector3.new(1.3, 5, 1.6), SongRe = Vector3.new(3, 2, 1.6), VongSong = Vector3.new(3, 1, 1.6), ManhBay = Vector3.new(1.3, 0.3, 3.6), KhienSat = Vector3.new(3.6, 5, 0.5), MuiTen = Vector3.new(0.18, 0.18, 3), MuiTenXuyen = Vector3.new(0.4, 0.4, 5), CocDay = Vector3.new(0.3, 3, 0.3), SoiDay = Vector3.new(16, 0.08, 0.08), TenRoi = Vector3.new(0.18, 3, 0.18), BongMua = Vector3.new(2, 5, 1), MatXich = Vector3.new(0.5, 0.25, 1.1), SongBun = Vector3.new(3, 2.4, 1.6), DocBay = Vector3.new(1.6, 1.6, 2.4) }
local function smoke(p: BasePart, on: boolean)
	for _, d in p:GetDescendants() do
		if d:IsA("ParticleEmitter") then
			d.Enabled = on
		end
	end
end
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
		d:Emit(d:GetAttribute("SoHat") or 10)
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
