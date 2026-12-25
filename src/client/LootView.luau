-- Hình của đồ trên map: chữ lời nhắc theo thứ tiếng, cột sáng theo bậc, đồ xoay nhẹ, nắp rương, chuông đung đưa, hiệu ứng.
-- Server dựng khối trong workspace.DoTranDau, ở đây chỉ trang trí tại máy mình.
local LootView = {}
local ctx, world
local items = {} -- [Model] = { kind, prompt, beam, hinh, home, at, lid, openAt }
local near = {} -- đồ gần người, tính lại mỗi 0,25 giây
local opened, chapels, match = {}, {}, nil -- match: trận + ngày, đổi thì rương mới
local nextScan, lang = 0, nil
local NEAR = 90

LootView.TIER = { { 168, 146, 124 }, { 176, 200, 220 }, { 240, 240, 255 }, { 190, 120, 255 } } -- màu 4 bậc, sáng dần
local SOUL = { 255, 206, 120 }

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

local function label(m: Model, r)
	local pr, L = r.prompt, ctx.Lang
	if not pr then
		return
	end
	if r.kind == "tru" then
		pr.ActionText, pr.ObjectText = L.get("P_TRU"), L.get("P_TRU_TEN")
	elseif r.kind == "ruong" then
		pr.ActionText, pr.ObjectText = L.get("P_RUONG"), L.get("P_RUONG_TEN")
		pr.Enabled = not opened[m.Name]
	elseif r.kind == "nha" then
		pr.ActionText, pr.ObjectText = L.get("P_NHA"), L.get("P_NHA_TEN")
		pr.Enabled = not chapels[m.Name]
	elseif r.kind == "buon" then
		pr.ActionText, pr.ObjectText = L.get("P_BUON"), L.get("P_BUON_TEN")
	elseif r.kind == "tui" then
		pr.ActionText, pr.ObjectText = L.get("P_NHAT"), L.get("P_DOM_TEN", m:GetAttribute("SoDom") or 0)
		pr.Enabled = m:GetAttribute("Chu") == ctx.me.UserId
	elseif r.kind == "do" then
		pr.ActionText = L.get("P_NHAT")
		pr.ObjectText = L.get("VK_" .. tostring(m:GetAttribute("VuKhi"))) .. ", " .. L.get("BAC_" .. tostring(m:GetAttribute("Bac")))
	end
end

local function lidOf(hinh: Instance?): PVInstance?
	local d = hinh and hinh:FindFirstChild("Nap", true)
	return d and d:IsA("PVInstance") and d or nil
end

-- vũ khí nằm trên bệ: lấy đúng mẫu vũ khí, dựng đứng, xoay chậm
local function showWeapon(m: Model, r, id: string)
	local art, src = game:GetService("ReplicatedStorage"):FindFirstChild("DoHoa"), nil
	for _, file in { "VuKhi", "VuKhiMoi" } do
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

local function chestBeam(m: Model, r)
	if r.kind == "ruong" and not opened[m.Name] and not r.beam and not r.openAt then
		local bac = math.clamp(m:GetAttribute("Bac") or 1, 1, 3)
		r.beam = beam(r.at, LootView.TIER[bac + 1], 6 + bac * 5)
		r.beam.Parent = m
	end
end

local function add(m: Instance)
	if not m:IsA("Model") or items[m] then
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
	if r.kind == "tui" and m:GetAttribute("Chu") ~= ctx.me.UserId then
		-- túi của người khác: giấu đi cho đỡ rối, chỉ chủ mới nhặt được
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") or d:IsA("Decal") then
				d.Transparency = 1
			elseif d:IsA("ParticleEmitter") or d:IsA("Light") or d:IsA("Beam") or d:IsA("BillboardGui") then
				d.Enabled = false
			end
		end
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

-- tt: gói trạng thái server gửi cho riêng mình
local function onState(tt)
	local key = tt.match .. "/" .. (tt.day or 1)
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

local function find(name: string)
	local m = world and world:FindFirstChild(name)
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
			local moves = r.home and (r.kind == "do" or r.kind == "tui") or r.openAt and now - r.openAt < 1 or r.ringAt
			if pos and moves and (r.at - pos).Magnitude < NEAR then
				near[m] = r
			elseif r.openAt and r.lid and now - r.openAt >= 1 and not r.lidDone then
				near[m] = r -- mở lúc đứng xa: đặt nắp về đúng chỗ 1 lần
			end
		end
	end
	for _, r in near do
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
