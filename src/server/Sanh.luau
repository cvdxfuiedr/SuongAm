-- Sảnh: chỗ đứng, vòng cổng lên đường, người rơm, lò kính. Kèm nút sẵn sàng ở trại nghỉ. Run cầm nhịp.
local Shared = game:GetService("ReplicatedStorage").Shared
local ArtNames = require(Shared.ArtNames)
local R = require(Shared.RunConfig)
local K = require(Shared.KinhLogic)
local MobLogic = require(Shared.MobLogic)
local Hero = require(Shared.NhanVat)
local Night = require(Shared.NightConfig)
local DoKho = require(Shared.DoKhoLogic)
local Kho = require(script.Parent.Kho)
local Loot = require(script.Parent.Loot)

-- mode: "lobby" | "camp" | nil, Run gán. Chỉ đổi mảnh kính ở lobby, chỉ bấm sẵn sàng ở camp
local Sanh = { mode = nil }
local FORGE_RANGE = 22
local PER_SEC = 6
local ORIGIN = Vector3.new(0, 0, -5000) -- Map 1 nằm ở giữa thế giới, cảnh xa ra tới 2.525: sảnh phải dời hẳn ra ngoài
-- tâm từng bộ phận của người đứng thẳng, chân ở y = 0
local STAND = {
	Head = Vector3.new(0, 4.6, 0), UpperTorso = Vector3.new(0, 3.2, 0), LowerTorso = Vector3.new(0, 2.2, 0),
	LeftUpperArm = Vector3.new(-1.5, 3.4, 0), RightUpperArm = Vector3.new(1.5, 3.4, 0), LeftLowerArm = Vector3.new(-1.5, 2.4, 0), RightLowerArm = Vector3.new(1.5, 2.4, 0),
	LeftHand = Vector3.new(-1.5, 1.7, 0), RightHand = Vector3.new(1.5, 1.7, 0),
}
-- thiếu art/Sanh.rbxm thì đặt mốc tạm ở đây
local SPARE = { TamSanh = Vector3.zero, DiemVao = Vector3.new(0, 0, 30), CongTran = Vector3.new(0, 0, -34), LoKinh = Vector3.new(-26, 0, 0), NguoiRom = Vector3.new(26, 0, 6), BiaDa = Vector3.new(14, 0, 34), TuAo = Vector3.new(-13, 0, 17) }

local api, remote
local marks = {} -- [tên mốc] = CFrame
local dummy = nil
local gate = {} -- xem R.gate
local tokens = {} -- [player] = { n, at }
local stands

local function flat(cf: CFrame): Vector3
	return cf.Position * Vector3.new(1, 0, 1)
end

local function findMarks()
	local model = workspace:FindFirstChild("Sanh")
	local moc = model and model:FindFirstChild("Moc")
	local mid0 = moc and moc:FindFirstChild("TamSanh")
	if model and model:IsA("PVInstance") and mid0 and mid0:IsA("BasePart") then -- file vẽ đặt sảnh ở (0, 0, -900), giữa map mới
		model:PivotTo(model:GetPivot() + (ORIGIN - mid0.Position))
	end
	for name, at in SPARE do
		local p = moc and moc:FindFirstChild(name)
		marks[name] = p and p:IsA("BasePart") and p.CFrame or CFrame.new(ORIGIN + at)
	end
	local mid = flat(marks.TamSanh)
	marks.TuAo = CFrame.lookAt(marks.TuAo.Position, Vector3.new(mid.X, marks.TuAo.Y, mid.Z))
	if not moc then
		local miss = ArtNames.missing(model, ArtNames.SANH)
		warn("[DO HOA] art/Sanh.rbxm thiếu, dựng nền xám: " .. table.concat(miss, ", "))
		local floor = Instance.new("Part")
		floor.Name, floor.Anchored, floor.Size, floor.Material, floor.Color = "NenSanh", true, Vector3.new(130, 4, 130), Enum.Material.Slate, Color3.fromRGB(70, 72, 78)
		floor.Position = ORIGIN - Vector3.new(0, 2, 0)
		floor.Parent = workspace
	end
end

-- chỗ đứng của người thứ i, nhìn về cổng
function Sanh.spawnCF(i: number): CFrame
	local at, look = marks.DiemVao.Position, flat(marks.CongTran) - flat(marks.DiemVao)
	local dir = look.Magnitude > 1 and look.Unit or -Vector3.zAxis
	local side = dir:Cross(Vector3.yAxis)
	local pos = at + side * (((i - 1) % 3 - 1) * 5) - dir * ((i - 1) // 3 * 5)
	return CFrame.lookAt(pos, pos + dir)
end

-- đếm người trong vòng cổng, trả về mốc lên đường (nil = chưa ai vào). Client đọc 3 thuộc tính để hiện chữ
function Sanh.gate(now: number, total: number): number?
	local at, n = marks.CongTran.Position, 0
	for _, m in api.players() do
		if not m.dead and (m.x - at.X) ^ 2 + (m.z - at.Z) ^ 2 <= R.GATE.radius ^ 2 and math.abs(m.y - at.Y) < 14 then
			n += 1
		end
	end
	local till = R.gate(gate, n, total, now)
	workspace:SetAttribute("CongTrong", n)
	workspace:SetAttribute("CongTong", total)
	workspace:SetAttribute("CongLuc", till or 0)
	return till
end

-- ===== độ khó Sương Đặc =====
-- bậc cao nhất chọn được = bậc cao nhất có người đang ở đây đã thắng, cộng 1. Ai chưa đọc xong dữ liệu thì chưa tính
local function khoTop(): number
	local won = {}
	for _, p in game:GetService("Players"):GetPlayers() do
		local d = Kho.get(p)
		if d then
			table.insert(won, d.kho)
		end
	end
	return DoKho.open(won)
end

-- ở sảnh: người mở bậc vừa vào hay vừa rời thì tính lại. Client đọc BacKho (đang chọn) và BacKhoMo (cao nhất chọn được)
local function refreshKho()
	if Sanh.mode == "lobby" then
		local top = khoTop()
		workspace:SetAttribute("BacKhoMo", top)
		workspace:SetAttribute("BacKho", math.min(DoKho.clamp(workspace:GetAttribute("BacKho")), top))
	end
end

-- Run gọi lúc rời sảnh: chốt bậc của trận. Từ đây tới lúc về sảnh BacKho không đổi nữa
function Sanh.lock(force: number?): number
	local bac = force or math.min(DoKho.clamp(workspace:GetAttribute("BacKho")), khoTop())
	workspace:SetAttribute("BacKho", bac)
	return bac
end

function Sanh.setMode(mode: string?)
	Sanh.mode = mode
	refreshKho()
	table.clear(gate)
	workspace:SetAttribute("CongTrong", 0)
	workspace:SetAttribute("CongLuc", 0)
	for _, p in game:GetService("Players"):GetPlayers() do
		p:SetAttribute("SanSang", false)
	end
end

-- ở trại: mọi người đã bấm sẵn sàng chưa
function Sanh.allReady(): boolean
	local n = 0
	for _, p in game:GetService("Players"):GetPlayers() do
		if p:GetAttribute("SanSang") ~= true then
			return false
		end
		n += 1
	end
	return n > 0
end

-- ===== người rơm: thay chỗ Mobs khi không có quái =====
function Sanh.hit(_player: Player, x: number, y: number, z: number, lookX: number, lookZ: number, range: number, minDot: number, damage: number, _poise: number, _now: number, _maxTargets: number)
	if Sanh.mode ~= "lobby" or #MobLogic.inReach({ dummy }, x, y, z, lookX, lookZ, range, minDot, 1) == 0 then
		return {}
	end
	return { { id = 0, dealt = damage, dead = false, weak = false, x = dummy.x, y = dummy.y, z = dummy.z } }
end

function Sanh.foes()
	return Sanh.mode == "lobby" and { { x = dummy.x, y = dummy.y, z = dummy.z, radius = dummy.radius, ref = dummy } } or {}
end

function Sanh.see(): boolean
	return true
end

function Sanh.strike(_player: Player, _m, h)
	return h.damage > 0 and { id = 0, dealt = h.damage, dead = false, weak = false, x = dummy.x, y = dummy.y, z = dummy.z } or nil
end

function Sanh.engaged(_player: Player): boolean
	return false
end

-- ===== kho đồ mang về =====
local function sync(p: Player)
	local d, state = Kho.get(p)
	remote:FireClient(p, "kho", { state = state, xu = d and d.xu or 0, nv = d and d.nv, kinh = d and d.kinh or {}, deo = d and d.deo or {}, kl = d and d.kl or { tran = 0, xa = 0, trum = 0 } })
end

local function reach(p: Player, mark: CFrame, range: number): boolean
	for _, m in api.players() do
		if m.player == p then
			return not m.dead and (m.x - mark.X) ^ 2 + (m.z - mark.Z) ^ 2 <= range * range and math.abs(m.y - mark.Y) < 16 and api.trust(p)
		end
	end
	return false
end

local function wear(p: Player)
	local d = Kho.get(p)
	if d then
		Loot.setKinh(p, K.worn(d))
	end
end

-- vừa về sảnh: Loot.clear mới chỉ xóa sổ, phải tính lại chỉ số thì máu, bình, vũ khí của trận trước mới hết
function Sanh.undress()
	for _, p in game:GetService("Players"):GetPlayers() do
		wear(p)
	end
end

-- đổi nhân vật (chiêu cuối ở sảnh luôn đầy, Run gọi Fight.topUp)
local function pickHero(p: Player, id: any)
	local d = Kho.get(p)
	if d and type(id) == "string" and Hero.get(id) and d.nv ~= id then
		d.nv = id
		Loot.setHero(p, id)
		Kho.touch(p)
	end
end

-- 3 lệnh của lò kính. Trả về đúng nếu dữ liệu đã đổi
local LO = {
	deo = function(p, d, id)
		local ok = K.wear(d, id)
		if ok then
			wear(p)
		end
		return ok
	end,
	thoi = function(p, d)
		local ok, m = K.forge(d, api.rand)
		if ok then
			remote:FireClient(p, "moi", m)
		end
		return ok
	end,
	nau = function(p, d, id)
		local ok, xu = K.melt(d, id)
		if ok then
			remote:FireClient(p, "nau", xu)
		end
		return ok
	end,
}

local function allow(p: Player): boolean
	local now, t = api.clock(), tokens[p]
	if not t then
		t = { n = PER_SEC, at = now }
		tokens[p] = t
	end
	t.n = math.min(PER_SEC, t.n + (now - t.at) * PER_SEC)
	t.at = now
	if t.n < 1 then
		return false
	end
	t.n -= 1
	return true
end

local function onRemote(p: Player, what: any, id: any)
	if type(what) ~= "string" or not p.Parent or not allow(p) then
		return
	end
	if what == "san sang" then
		sync(p)
	elseif what == "di" then
		if Sanh.mode == "camp" then
			p:SetAttribute("SanSang", p:GetAttribute("SanSang") ~= true)
		end
	elseif what == "nv" and Sanh.mode == "lobby" and reach(p, marks.TuAo, FORGE_RANGE) then
		pickHero(p, id)
	elseif what == "trum" and Sanh.mode == "lobby" and reach(p, marks.BiaDa, FORGE_RANGE) then
		if id == "" or table.find(Night.listOf(3, workspace:GetAttribute("MapSo")), id) then
			workspace:SetAttribute("TrumCuoi", id)
		end
	elseif what == "bac" and Sanh.mode == "lobby" and reach(p, marks.BiaDa, FORGE_RANGE) then
		local bac = DoKho.pick(id, khoTop())
		if bac then
			workspace:SetAttribute("BacKho", bac)
		end
	elseif LO[what] and Sanh.mode == "lobby" and reach(p, marks.LoKinh, FORGE_RANGE) then
		local d = Kho.get(p)
		if d and LO[what](p, d, id) then
			Kho.touch(p) -- tự gửi lại cho client
		end
	end
end

-- lời nhắc cạnh lò kính và bia đá. Client tự đặt chữ
local function prompt(name: string, mark: CFrame, what: string)
	local neo = Instance.new("Part")
	neo.Name, neo.Transparency, neo.Size, neo.Anchored = name, 1, Vector3.one, true
	neo.CanCollide, neo.CanQuery, neo.CanTouch = false, false, false
	neo.CFrame = mark * CFrame.new(0, 3, 0)
	local pr = Instance.new("ProximityPrompt")
	pr.ActionText, pr.ObjectText = "...", ""
	pr.KeyboardKeyCode, pr.GamepadKeyCode = Enum.KeyCode.E, Enum.KeyCode.ButtonX
	pr.MaxActivationDistance, pr.RequiresLineOfSight = 13, false
	pr.Triggered:Connect(function(p)
		if Sanh.mode == "lobby" and allow(p) and reach(p, mark, FORGE_RANGE) then
			sync(p)
			remote:FireClient(p, "mo", what)
		end
	end)
	pr.Parent = neo
	neo.Parent = workspace
end

-- bốn bộ đồ treo trên cọc quanh chỗ chọn nhân vật
function stands()
	local art = game:GetService("ReplicatedStorage").DoHoa:FindFirstChild("NhanVat")
	local out = Instance.new("Model")
	out.Name = "GiaAo"
	for i, id in Hero.ORDER do
		local cf = marks.TuAo * CFrame.new((i - 2.5) * 4.2, 0, math.abs(i - 2.5) * -0.9)
		local base = Instance.new("Part")
		base.Name, base.Size, base.Shape, base.Material, base.Color = "Be", Vector3.new(0.6, 3, 3), Enum.PartType.Cylinder, Enum.Material.Slate, Color3.fromRGB(68, 70, 79)
		base.CFrame, base.Anchored, base.Parent = cf * CFrame.new(0, 0.3, 0) * CFrame.Angles(0, 0, math.rad(90)), true, out
		local post = Instance.new("Part")
		post.Name, post.Size, post.Material, post.Color = "Coc", Vector3.new(0.5, 4.2, 0.5), Enum.Material.Wood, Color3.fromRGB(52, 42, 38)
		post.CFrame, post.Anchored, post.CanCollide, post.Parent = cf * CFrame.new(0, 2.6, 0), true, false, out
		for _, m in art and art:FindFirstChild(id) and art[id]:GetChildren() or {} do
			local at = STAND[m.Name]
			local khop = m:FindFirstChild(ArtNames.KHOP)
			if at and khop then
				local c = m:Clone()
				local to = cf * CFrame.new(at.X, at.Y + 0.6, at.Z)
				ArtNames.dropModel(c)
				for _, x in c:GetDescendants() do
					if x:IsA("BasePart") then
						x.CFrame = to * khop.CFrame:ToObjectSpace(x.CFrame)
						x.Anchored, x.CanCollide, x.CanTouch, x.CanQuery = true, false, false, false
					end
				end
				c.Name, c.Parent = id .. "_" .. m.Name, out
			end
		end
	end
	out.Parent = workspace
end

function Sanh.join(p: Player)
	Kho.join(p)
	p:SetAttribute("SanSang", false)
end

function Sanh.leave(p: Player)
	Kho.leave(p)
	tokens[p] = nil
	refreshKho()
end

function Sanh.init(a)
	api = a
	findMarks()
	local at = marks.NguoiRom.Position
	dummy = { id = 0, x = at.X, y = at.Y, z = at.Z, radius = 1.4, state = "idle" }
	remote = Instance.new("RemoteEvent")
	remote.Name = "Sanh"
	remote.OnServerEvent:Connect(onRemote)
	remote.Parent = api.net
	prompt("NeoLoKinh", marks.LoKinh, "lo")
	prompt("NeoBiaDa", marks.BiaDa, "bia")
	prompt("NeoTuAo", marks.TuAo, "nhanvat")
	workspace:SetAttribute("TrumCuoi", "")
	workspace:SetAttribute("BacKho", 0)
	workspace:SetAttribute("BacKhoMo", 0)
	stands()
	local given = {} -- [player] = đã gắn mảnh kính lúc đọc xong dữ liệu
	Kho.onChange = function(p)
		if not given[p] then
			given[p] = true
			wear(p) -- vào giữa trận cũng được dùng mảnh đang đeo
			Loot.setHero(p, (Kho.get(p)).nv)
		end
		refreshKho()
		sync(p)
	end
	game:GetService("Players").PlayerRemoving:Connect(function(p)
		given[p] = nil
	end)
	Kho.init()
end

return Sanh
