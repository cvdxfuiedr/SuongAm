-- Hình của đồ trên map: chữ lời nhắc theo thứ tiếng, cột sáng theo bậc, đồ xoay nhẹ, nắp rương, chuông đung đưa, hiệu ứng.
-- Server dựng khối trong workspace.DoTranDau, ở đây chỉ trang trí tại máy mình.
local LootView = {}
local ctx, world, places -- workspace.DoTranDau, workspace.DiaDiem (hầm mộ, lò rèn)
local items = {} -- [Model] = { kind, prompt, beam, hinh, home, at, lid, openAt }
local near = {} -- đồ gần người, tính lại mỗi 0,25 giây
local stones, keys = 0, 0 -- đá mài của mình, chìa của đội
local taken = {} -- [tên] = true: giá vũ khí, kho bùa, kho báu mình đã lấy phần
local opened, chapels, match = {}, {}, nil -- match: trận + ngày, đổi thì rương mới
local nextScan, lang = 0, nil
local NEAR = 90

LootView.TIER = { { 168, 146, 124 }, { 176, 200, 220 }, { 240, 240, 255 }, { 190, 120, 255 } } -- màu 4 bậc, sáng dần
local SOUL = { 255, 206, 120 }
local KEY = { 255, 214, 96 } -- cột sáng của rương có chìa

local function part(size: Vector3, color, transparency: number): BasePart
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Material, p.Color, p.Transparency, p.Size = Enum.Material.Neon, ctx.Hud.rgb(color), transparency, size
	return p
end

-- cột sáng: 1 khối trụ mỏng, món càng xịn càng cao
local function beam(at: Vector3, color, height: number): BasePart
	local p = part(Vector3.new(height, 0.45, 0.45), color, 0.55)
	p.Shape = Enum.PartType.Cylinder
	p.CFrame = CFrame.new(at + Vector3.new(0, height / 2, 0)) * CFrame.Angles(0, 0, math.rad(90))
	p.Name = "CotSang"
	return p
end

local CHEST = { quy = "P_RUONG_QUY", laudai = "P_RUONG_LAUDAI", kho = "P_RUONG_KHO", boss = "P_RUONG_BOSS" }
local TAKE = { gia = { "P_GIA", "P_GIA_TEN" }, khobau = { "P_DAO", "P_KHOBAU_TEN" }, khobua = { "P_KHOBUA", "P_KHOBUA_TEN" } } -- mỗi người lấy 1 lần
local BARE = { thung = true, quang = true, an = true, tuong = true } -- để đập, không có lời nhắc

-- rương phòng ẩn (An): đứng bên kia vách thì không hiện lời nhắc, kẻo lộ chỗ giấu
local sight = RaycastParams.new()
sight.RespectCanCollide = true
local function seen(m: Model, r): boolean
	local root = m:GetAttribute("An") and ctx.root()
	if not root then
		return m:GetAttribute("An") ~= true
	elseif (root.Position - r.at).Magnitude > 20 then
		return false
	end
	sight.FilterDescendantsInstances = { ctx.me.Character, m }
	local from = root.Position + Vector3.new(0, 0.6, 0)
	return workspace:Raycast(from, r.at + Vector3.new(0, 3.4, 0) - from, sight) == nil
end

local function label(m: Model, r)
	local pr, L = r.prompt, ctx.Lang
	if not pr then
		return
	end
	if r.kind == "tru" then
		pr.ActionText, pr.ObjectText = L.get("P_TRU"), L.get("P_TRU_TEN")
	elseif r.kind == "ruong" then
		pr.ActionText, pr.ObjectText = L.get("P_RUONG"), L.get(m:GetAttribute("Chia") and "P_RUONG_CHIA" or CHEST[m:GetAttribute("Kieu")] or "P_RUONG_TEN")
		pr.Enabled = not opened[m.Name] and seen(m, r)
	elseif r.kind == "nha" then
		pr.ActionText, pr.ObjectText = L.get("P_NHA"), L.get("P_NHA_TEN")
		pr.Enabled = not chapels[m.Name]
	elseif r.kind == "buon" then
		pr.ActionText, pr.ObjectText = L.get("P_BUON"), L.get("P_BUON_TEN")
	elseif r.kind == "ham" then
		pr.ActionText, pr.ObjectText = keys > 0 and L.get("P_HAM", keys) or L.get("P_HAM_THIEU"), L.get("P_HAM_TEN")
		pr.Enabled = m:GetAttribute("TrangThai") == "dong"
	elseif r.kind == "lo" then
		pr.ActionText, pr.ObjectText = L.get("P_REN", stones), L.get("P_REN_TEN")
	elseif r.kind == "tui" then
		pr.ActionText, pr.ObjectText = L.get("P_NHAT"), L.get("P_DOM_TEN", m:GetAttribute("SoDom") or 0)
		pr.Enabled = m:GetAttribute("Chu") == ctx.me.UserId
	elseif TAKE[r.kind] then
		pr.ActionText, pr.ObjectText = L.get(TAKE[r.kind][1]), L.get(TAKE[r.kind][2])
		pr.Enabled = not taken[m.Name]
	elseif r.kind == "cho" then
		pr.ActionText, pr.ObjectText = L.get("P_CHO"), L.get(m:GetAttribute("Rong") and "P_CHO_RONG" or m:GetAttribute("Hiem") and "P_CHO_HIEM" or "P_CHO_TEN")
	elseif r.kind == "bando" then
		pr.ActionText, pr.ObjectText = L.get("P_BANDO"), L.get("P_BANDO_TEN")
		pr.Enabled = not m:GetAttribute("Doc")
	elseif r.kind == "cua" then
		local tower = m:GetAttribute("Cua") == "CuaThap"
		pr.ActionText, pr.ObjectText = tower and L.get("P_THAP", m:GetAttribute("Con") or 0) or L.get("P_KHO"), L.get(tower and "P_THAP_TEN" or "P_KHO_TEN")
	elseif r.kind == "do" then
		pr.Enabled = (m:GetAttribute("Chu") or ctx.me.UserId) == ctx.me.UserId
		pr.ActionText = L.get("P_NHAT")
		pr.ObjectText = L.mon({ id = tostring(m:GetAttribute("VuKhi")), chat = m:GetAttribute("Chat") }) .. ", " .. L.get("BAC_" .. tostring(m:GetAttribute("Bac")))
	end
end

local function lidOf(hinh: Instance?): PVInstance?
	local d = hinh and hinh:FindFirstChild("Nap", true)
	return d and d:IsA("PVInstance") and d or nil
end

-- vũ khí nằm trên bệ: lấy đúng mẫu vũ khí, dựng đứng, xoay chậm
local function showWeapon(m: Model, r, id: string)
	local art, src = game:GetService("ReplicatedStorage"):FindFirstChild("DoHoa"), nil
	for _, file in require(game:GetService("ReplicatedStorage").Shared.ArtNames).VU_KHI_FILE do
		local kit = art and art:FindFirstChild(file)
		src = src or kit and kit:FindFirstChild(id)
	end
	if not src or not src:IsA("Model") then
		return
	end
	local w = src:Clone()
	local cam = w:FindFirstChild("Cam", true)
	for _, d in w:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false
		end
	end
	local pivot = w:GetPivot()
	local grip = cam and cam:IsA("BasePart") and cam.CFrame or pivot
	r.hinh, r.home = w, CFrame.new(r.at + Vector3.new(0, 2.8, 0)) * grip:ToObjectSpace(pivot)
	w:PivotTo(r.home)
	w.Name = "VuKhiTrungBay"
	w.Parent = m
end

local BELL = { "VaiChuong", "ThanChuong", "LoeChuong", "QuaLac" }
local function ring(r, now: number)
	if not r.bell then
		r.bell = {}
		for _, name in BELL do
			local p = r.hinh and r.hinh:FindFirstChild(name)
			if p and p:IsA("BasePart") then
				table.insert(r.bell, { p, p.CFrame })
			end
		end
		local hook = r.hinh and r.hinh:FindFirstChild("Mong")
		r.hook = hook and hook:IsA("BasePart") and hook.CFrame or nil
	end
	r.ringAt = r.hook and now or nil
end

-- bản sao 1 món nhỏ trong art/DiaDiem để bay lên, xoay
local function piece(name: string): Model?
	local art = game:GetService("ReplicatedStorage"):FindFirstChild("DoHoa")
	art = art and art:FindFirstChild("DiaDiem")
	local src = art and art:FindFirstChild(name)
	if not src or not src:IsA("Model") then
		return nil
	end
	local m = src:Clone()
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow = true, false, false, false, false
		end
	end
	return m
end

local function chestBeam(m: Model, r)
	if r.kind ~= "ruong" then
		return
	end
	local key = m:GetAttribute("Chia") == true
	if r.beam and r.key ~= key then
		r.beam:Destroy()
		r.beam = nil
	end
	if not opened[m.Name] and not r.beam and not r.openAt and not m:GetAttribute("An") then -- rương ẩn: cột sáng thò qua mái thì lộ
		local bac = math.clamp(m:GetAttribute("Bac") or 1, 1, 3)
		r.beam = beam(r.at, key and KEY or LootView.TIER[bac + 1], key and 30 or 6 + bac * 5)
		r.beam.Parent = m
	end
	r.key = key
	if key and not r.float then -- chìa xoay trên nắp rương, còn chìa thì ai cũng thấy kể cả người đã mở rương
		r.float = piece("ChiaKhoa")
		if r.float then
			r.float.Name, r.float.Parent = "ChiaXoay", m
			r.float:PivotTo(CFrame.new(r.at + Vector3.new(0, 3.4, 0)))
		end
	elseif not key and r.float then
		r.float:Destroy()
		r.float = nil
	end
end

-- đá mài, chìa vừa nhận: bay lên khỏi chỗ đó rồi mất
local function pop(name: string, from: () -> Vector3?)
	local m = piece(name)
	if not m then
		return
	end
	m.Parent = workspace
	task.spawn(function()
		local t0 = os.clock()
		while os.clock() - t0 < 1.4 do
			local at = from()
			if not at then
				break
			end
			local u = (os.clock() - t0) / 1.4
			m:PivotTo(CFrame.new(at + Vector3.new(0, 1 + 3.2 * (1 - (1 - u) ^ 2), 0)) * CFrame.Angles(0, u * 7, 0))
			task.wait()
		end
		m:Destroy()
	end)
end

-- cửa hầm mở: xích mất, 2 cánh lún xuống đất. Khối chắn vô hình ở lại để không ai chui vào trong ruột nhà mồ
local SINK = 7.4
local function openTomb(r, quick: boolean)
	if r.sunk or not r.hinh then
		return
	end
	r.sunk = true
	local chain = r.hinh:FindFirstChild("Xich")
	if chain then
		chain:Destroy()
	end
	local leaves = {}
	for _, name in { "CanhTrai", "CanhPhai" } do
		local leaf = r.hinh:FindFirstChild(name)
		if leaf and leaf:IsA("Model") then
			table.insert(leaves, { leaf, leaf:GetPivot() })
			for _, d in leaf:GetDescendants() do
				if d:IsA("BasePart") and d.CanCollide then
					local wall = Instance.new("Part")
					wall.Name, wall.Anchored, wall.Transparency, wall.CanQuery, wall.CanTouch = "ChanCua", true, 1, false, false
					wall.Size, wall.CFrame, wall.Parent = d.Size, d.CFrame, r.hinh
					d.CanCollide = false
				end
			end
		end
	end
	task.spawn(function()
		local t0 = os.clock()
		local u = quick and 1 or 0
		repeat
			u = quick and 1 or math.min(1, (os.clock() - t0) / 1.8)
			for i, l in leaves do
				if l[1].Parent then
					l[1]:PivotTo(CFrame.new((u < 1 and math.sin(os.clock() * 60 + i) * 0.05 or 0), -SINK * u * u, 0) * l[2])
				end
			end
			task.wait()
		until u >= 1
	end)
end

-- đồ của riêng người khác: giấu đi cho đỡ rối
local function hide(m: Model)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") or d:IsA("Decal") then
			d.Transparency = 1
		elseif d:IsA("ParticleEmitter") or d:IsA("Light") or d:IsA("Beam") or d:IsA("BillboardGui") then
			d.Enabled = false
		end
	end
end

local function openChest(m: Model, r, now: number)
	r.openAt = now
	r.lid = lidOf(r.hinh)
	if r.lid then
		local khop = r.lid:FindFirstChild("Khop") -- điểm xoay do bên đồ họa đặt
		local box = r.lid:IsA("Model") and r.lid:GetBoundingBox() or r.lid.CFrame
		local size = r.lid:IsA("Model") and r.lid:GetExtentsSize() or r.lid.Size
		r.lidHome = r.lid:GetPivot()
		r.hinge = khop and khop:IsA("BasePart") and khop.CFrame or box * CFrame.new(0, -size.Y / 2, size.Z / 2) -- mép sau của nắp (mẫu quay mặt về -Z)
	end
	if r.beam then
		r.beam:Destroy()
		r.beam = nil
	end
	near[m] = r
end

local function add(m: Instance)
	if not m:IsA("Model") or items[m] or BARE[m:GetAttribute("Loai")] then
		return
	end
	local neo = m:WaitForChild("Neo", 5) :: BasePart?
	local pr = neo and neo:WaitForChild("ProximityPrompt", 5)
	if not neo or not pr or not m.Parent or items[m] then
		return
	end
	local hinh = m:FindFirstChild("Hinh")
	local foot = neo.Position - Vector3.new(0, 3, 0)
	local r = { kind = m:GetAttribute("Loai"), prompt = pr, hinh = hinh, at = foot, home = hinh and hinh:IsA("PVInstance") and hinh:GetPivot() or nil, lid = nil, openAt = nil, beam = nil }
	items[m] = r
	if r.kind == "ham" then
		if m:GetAttribute("TrangThai") ~= "dong" then
			openTomb(r, true) -- vào giữa trận
		end
		m:GetAttributeChangedSignal("TrangThai"):Connect(function()
			if m:GetAttribute("TrangThai") ~= "dong" then
				openTomb(r, false)
			end
			label(m, r)
		end)
	elseif r.kind == "ruong" then
		m:GetAttributeChangedSignal("Chia"):Connect(function()
			chestBeam(m, r)
			label(m, r)
		end)
	elseif r.kind == "tui" and m:GetAttribute("Chu") ~= ctx.me.UserId then
		hide(m)
		r.home = nil
	elseif r.kind == "do" and (m:GetAttribute("Chu") or ctx.me.UserId) ~= ctx.me.UserId then
		hide(m) -- vũ khí quái rơi riêng cho người khác
		r.home = nil
	elseif r.kind == "tui" then
		r.beam = beam(foot, SOUL, 26)
	elseif r.kind == "do" then
		local tier = math.clamp(m:GetAttribute("Bac") or 1, 1, 4)
		local own = hinh and hinh:FindFirstChild("CotSang")
		if own and own:IsA("BasePart") then
			own.Color = ctx.Hud.rgb(LootView.TIER[tier]) -- bệ có sẵn cột sáng thì chỉ đổi màu
		else
			r.beam = beam(foot, LootView.TIER[tier], 5 + tier * 3)
		end
		r.home = nil
		showWeapon(m, r, tostring(m:GetAttribute("VuKhi")))
	end
	if r.kind == "bando" or r.kind == "cua" then
		m.AttributeChanged:Connect(function()
			label(m, r)
		end)
	elseif r.kind == "khobau" and not taken[m.Name] then
		r.beam = beam(foot, SOUL, 14)
	elseif r.kind == "ruong" and opened[m.Name] then
		openChest(m, r, ctx.now() - 9) -- map nạp dần: đi xa rồi quay lại thì rương được dựng lại
	end
	if r.beam then
		r.beam.Parent = m
	end
	chestBeam(m, r)
	label(m, r)
end

local function remove(m: Instance)
	items[m] = nil
	near[m] = nil
end

local function relabel()
	for m, r in items do
		label(m, r)
	end
end

-- nhà nguyện này mình đã dùng chưa (bản đồ làm mờ đi)
function LootView.usedChapel(name: string): boolean
	return chapels[name] == true
end

-- tt: gói trạng thái server gửi cho riêng mình
local function onState(tt)
	if stones ~= (tt.stones or 0) or keys ~= (tt.keys or 0) then
		stones, keys = tt.stones or 0, tt.keys or 0
		for m, r in items do
			if r.kind == "ham" or r.kind == "lo" then
				label(m, r)
			end
		end
	end
	for _, name in tt.lay or {} do
		if not taken[name] then
			taken[name] = true
			for m, r in items do
				if m.Name == name then
					label(m, r)
					if r.beam then
						r.beam:Destroy()
						r.beam = nil
					end
				end
			end
		end
	end
	local key = tt.match .. "/" .. (tt.day or 1)
	if match and match:match("^[^/]+") ~= tostring(tt.match) then
		table.clear(taken)
	end
	local fresh = match ~= key
	match = key
	local n1, n2 = 0, 0
	for _ in opened do n1 += 1 end
	for _ in chapels do n1 += 1 end
	n2 = #tt.opened + #tt.chapels
	if not fresh and n1 == n2 then
		return
	end
	table.clear(opened)
	table.clear(chapels)
	for _, name in tt.opened do
		opened[name] = true
	end
	for _, name in tt.chapels do
		chapels[name] = true
	end
	relabel()
	for m, r in items do
		chestBeam(m, r)
		if r.kind == "ruong" and opened[m.Name] and not r.openAt then
			openChest(m, r, ctx.now() - 9) -- vào lại giữa trận
		end
	end
end

-- mảnh vỡ văng ra rồi biến mất. Chỉ ở máy mình, có rơi xuống đất thật
local BITS = {
	thung = { { 104, 78, 54 }, Enum.Material.WoodPlanks }, quang = { { 92, 96, 112 }, Enum.Material.Slate }, an = { { 120, 200, 230 }, Enum.Material.Neon },
	tuong = { { 84, 84, 92 }, Enum.Material.Brick }, cua = { { 70, 74, 90 }, Enum.Material.Slate },
}
local function shatter(what: string, at: Vector3, n: number, spread: number)
	local look = BITS[what] or BITS.quang
	local root = ctx.root()
	if root and (root.Position - at).Magnitude > 160 then
		return
	end
	for _ = 1, n do
		local s = math.random() * 0.8 + 0.4
		local p = Instance.new("Part")
		p.Size, p.Color, p.Material = Vector3.new(s, s * 0.6, s * 1.3), ctx.Hud.rgb(look[1]), look[2]
		p.CanQuery, p.CanTouch, p.CastShadow = false, false, false
		p.CFrame = CFrame.new(at + Vector3.new((math.random() - 0.5) * spread, math.random() * spread * 0.6, (math.random() - 0.5) * spread)) * CFrame.Angles(math.random() * 6, math.random() * 6, 0)
		p.AssemblyLinearVelocity = Vector3.new((math.random() - 0.5) * 26, 14 + math.random() * 16, (math.random() - 0.5) * 26)
		p.CollisionGroup = "Default"
		p.Parent = workspace
		task.delay(1 + math.random() * 0.5, function()
			game:GetService("TweenService"):Create(p, TweenInfo.new(0.35), { Transparency = 1, Size = p.Size * 0.3 }):Play()
			task.wait(0.4)
			p:Destroy()
		end)
	end
end

local function find(name: string)
	local m = world and world:FindFirstChild(name) or places and places:FindFirstChild(name)
	return m, m and items[m]
end

local function onFx(d)
	local Fx = ctx.Fx
	if d.kind == "ruong" then
		opened[d.name] = true
		local m, r = find(d.name)
		if m and r then
			openChest(m, r, ctx.now())
			label(m, r)
			Fx.play(d.tier >= 3 and "DoChuan" or "DoThuong", r.at + Vector3.new(0, 2.5, 0))
			Fx.play("NeBui", r.at + Vector3.new(0, 1, 0))
		end
	elseif d.kind == "nguyen" then
		chapels[d.name] = true
		local m, r = find(d.name)
		if m and r then
			label(m, r)
			Fx.play("HoiMau", r.at + Vector3.new(0, 4, 0))
		end
	elseif d.kind == "chuong" then
		local _, r = find(d.name)
		if r then
			ring(r, ctx.now())
			Fx.play("DoChuan", r.at + Vector3.new(0, 6, 0))
		end
	elseif d.kind == "ham" then
		local _, r = find(d.name)
		if r then
			Fx.play("NeBui", r.at + Vector3.new(0, 1, 0))
			Fx.play("SongDat", r.at)
			local root = ctx.root()
			if root and (root.Position - r.at).Magnitude < 60 then
				Fx.kick(0.4)
			end
		end
	elseif d.kind == "ren" then
		Fx.play("DoChuan", Vector3.new(d.x, d.y + 4, d.z))
		Fx.play("TrungDon", Vector3.new(d.x, d.y + 4, d.z))
	elseif d.kind == "da" then
		pop("DaMai", function()
			local root = ctx.root()
			return root and root.Position + Vector3.new(0, 1.5, 0)
		end)
	elseif d.kind == "chia" then
		local at = Vector3.new(d.x, d.y + 2, d.z)
		Fx.play("DoChuan", at)
		pop("ChiaKhoa", function()
			return at
		end)
	elseif d.kind == "vo" then
		local at = Vector3.new(d.x, d.y + 1.6, d.z)
		shatter(d.what, at, d.what == "tuong" and 14 or 7, d.what == "tuong" and 8 or 2.4)
		Fx.play("NeBui", at, "VoThung")
	elseif d.kind == "me" then
		Fx.play("TrungDon", Vector3.new(d.x, d.y + 2, d.z))
		shatter("quang", Vector3.new(d.x, d.y + 2, d.z), 2, 1.5)
	elseif d.kind == "cua" then
		local at = Vector3.new(d.x, d.y, d.z)
		shatter("cua", at, 14, math.max(d.sx, d.sy))
		Fx.play("NeBui", at, d.how == "xich" and "PhaCua" or "VoThung")
		Fx.play("SongDat", at - Vector3.new(0, d.sy / 2, 0))
	elseif d.kind == "dao" then
		Fx.play("NeBui", Vector3.new(d.x, d.y + 1, d.z))
		Fx.play("DoChuan", Vector3.new(d.x, d.y + 2, d.z), "MoRuong")
	elseif d.kind == "mua" then
		Fx.play("DoThuong", Vector3.new(d.x, d.y + 5, d.z))
	elseif d.kind == "tui" then
		Fx.play("HoiMau", Vector3.new(d.x, d.y + 2, d.z))
	elseif d.kind == "cap" then
		local p = game:GetService("Players"):GetPlayerByUserId(d.userId)
		local root = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if root then
			Fx.play("HoiMau", root.Position)
			Fx.play("DoChuan", root.Position + Vector3.new(0, 2, 0))
			if p == ctx.me then
				Fx.kick(0.25)
			end
		end
	end
end

function LootView.start(c)
	ctx = c
	local ch = ctx.Net.channel("DoCap")
	ch.on(function(name, d)
		if name == "tt" then
			onState(d)
		elseif name == "fx" then
			onFx(d)
		end
	end)
	task.spawn(function()
		world = workspace:WaitForChild("DoTranDau", 30)
		if not world then
			return
		end
		world.ChildAdded:Connect(add)
		world.ChildRemoved:Connect(remove)
		for _, m in world:GetChildren() do
			task.spawn(add, m)
		end
		places = workspace:WaitForChild("DiaDiem", 30)
		local more = places and places:WaitForChild("KhamPha", 10) -- giá vũ khí, lái buôn, cửa khóa...
		for _, f in { places, more } do
			f.ChildAdded:Connect(add)
			f.ChildRemoved:Connect(remove)
			for _, m in f:GetChildren() do
				task.spawn(add, m)
			end
		end
	end)
	ch.send("san sang")
end

-- túi Đốm Sáng của mình đang nằm ở đâu (cho bản đồ nhỏ), nil nếu không có
function LootView.bag(): Vector3?
	for m, r in items do
		if r.kind == "tui" and m:GetAttribute("Chu") == ctx.me.UserId then
			return r.at
		end
	end
	return nil
end

function LootView.step(now: number, _dt: number)
	if not ctx then
		return
	end
	if now >= nextScan then
		nextScan = now + 0.25
		if lang ~= ctx.Lang.code then
			lang = ctx.Lang.code
			relabel()
		end
		local root = ctx.root()
		local pos = root and root.Position
		table.clear(near)
		for m, r in items do
			if r.kind == "ruong" and m:GetAttribute("An") then
				r.prompt.Enabled = not opened[m.Name] and seen(m, r)
			end
			local moves = r.float or r.home and (r.kind == "do" or r.kind == "tui") or r.openAt and now - r.openAt < 1 or r.ringAt
			if pos and moves and (r.at - pos).Magnitude < NEAR then
				near[m] = r
			elseif r.openAt and r.lid and now - r.openAt >= 1 and not r.lidDone then
				near[m] = r -- mở lúc đứng xa: đặt nắp về đúng chỗ 1 lần
			end
		end
	end
	for _, r in near do
		if r.float then
			r.float:PivotTo(CFrame.new(r.at + Vector3.new(0, 3.4 + math.sin(now * 2) * 0.25, 0)) * CFrame.Angles(0, now * 1.4 % (2 * math.pi), 0))
		end
		if r.ringAt then
			local t = now - r.ringAt
			local a = t < 4 and math.rad(20) * math.exp(-0.9 * t) * math.sin(5 * t) or 0
			for _, b in r.bell do
				b[1].CFrame = r.hook * CFrame.Angles(a, 0, 0) * r.hook:Inverse() * b[2]
			end
			if t >= 4 then
				r.ringAt = nil
			end
		elseif r.openAt then
			if r.lid and not r.lidDone then
				local u = math.clamp((now - r.openAt) / 0.45, 0, 1)
				local e = 1 - (1 - u) ^ 3
				r.lid:PivotTo(r.hinge * CFrame.Angles(math.rad(105) * e, 0, 0) * r.hinge:Inverse() * r.lidHome)
				r.lidDone = u >= 1
			end
		elseif r.home and r.hinh then
			local lift = r.kind == "do" and math.sin(now * 2) * 0.25 or 0.12 + math.sin(now * 2) * 0.1
			-- xoay quanh trục đứng đi qua chân đồ
			local foot = CFrame.new(r.at)
			r.hinh:PivotTo(foot * CFrame.new(0, lift, 0) * CFrame.Angles(0, now * 0.9 % (2 * math.pi), 0) * foot:Inverse() * r.home)
		end
	end
end

return LootView
