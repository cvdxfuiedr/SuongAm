-- Địa điểm trong ngày: lò rèn ở mốc LoRen<n>, hầm mộ khóa ở mốc Nguc<n> (Map 1 không có hầm nào). Kèm luôn phần quái canh (CanhGac), đồ để bấm để đập (KhamPha), đồ dùng (DoDung).
-- Đá mài, chìa khóa, hình trên map do Loot giữ. Run gọi start SAU Loot.start và Mobs.start, với đúng seed của ngày (R.daySeed).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local D = require(Shared.DiaDiemLogic)
local K = require(Shared.LootLogic)
local Level = require(Shared.LevelLogic)
local Loot = require(script.Parent.Loot)
local Mobs = require(script.Parent.Mobs)
local BoCuc = require(script.Parent.BoCuc)
local CanhGac = require(script.Parent.CanhGac)
local KhamPha = require(script.Parent.KhamPha)
local DoDung = require(script.Parent.DoDung)

local DiaDiem = {}

-- hình nằm riêng 1 thư mục có sẵn từ lúc nạp file: ChongHack.init tìm theo tên này để tính là tường
local world = Instance.new("Folder")
world.Name, world.Parent = "DiaDiem", workspace
KhamPha.init(world)

local FORGE_RANGE = 16 -- đứng trong khoảng này mới rèn được
local LEASH = 46 -- kẻ canh mộ bị kéo xa sân chừng này thì quay về
local HINT_AT = 9 -- vào ngày chừng này giây thì nhắc trên map có gì

local doors = {} -- [số cửa] = { model, state = "dong" | "danh" | "xong", mob, canh = tên kẻ canh, press = bấm cửa }
local forges = {} -- { x, y, z }
local turn = 0 -- tăng mỗi lần bày hay dọn: chuyện của ngày cũ thì bỏ qua
local beganAt, hinted = nil, true
local today = 0
local done = {} -- [số cửa] = true: hầm đã lấy, nhớ suốt trận
local lastSeed = nil

local function setDoor(door, state: string)
	door.state = state
	if door.model.Parent then
		door.model:SetAttribute("TrangThai", state)
	end
end

-- mọi người trong tầm sân, kể cả bạn đang gục ở đó và người vừa hạ nó
local function winners(x: number, z: number, killer: Player?): { Player }
	local out = {}
	for _, m in Loot.team() do
		if m.player == killer or (m.x - x) ^ 2 + (m.z - z) ^ 2 <= K.PICK_RANGE ^ 2 then
			table.insert(out, m.player)
		end
	end
	return out
end

local function open(i: number, x: number, y: number, z: number, p: Player)
	local door = doors[i]
	if not door then
		return
	elseif door.state ~= "dong" then
		Loot.say(p, door.state == "danh" and "DD_HAM_DANH" or "DD_HAM_XONG")
		return
	elseif not Loot.useKey() then
		Loot.say(p, "DD_THIEU_CHIA")
		return
	end
	-- đổi trạng thái ngay: người bấm sát sau thấy cửa đã mở, chỉ tốn 1 chìa
	local mine, bac = turn, math.min(3, today + 1)
	setDoor(door, "danh")
	local m = Mobs.spawn and Mobs.spawn(door.canh, x, y, z, {
		bac = bac, leash = LEASH, target = p,
		onDead = function(_, info)
			if mine ~= turn or door.state ~= "danh" then
				return
			end
			setDoor(door, "xong")
			done[i] = true
			if door.o then
				BoCuc.setState(door.o, "xong")
			end
			local _, seed = Loot.seed()
			for _, who in winners(x, z, info and info.by) do
				Loot.offer(who, K.tomb(seed, i, who.UserId, today), "D9_CHON_MO")
				Loot.say(who, "TB_HAM_XONG")
			end
		end,
	})
	if not m then
		if mine == turn then
			setDoor(door, "dong")
			Loot.backKey()
		end
		Loot.say(p, "DD_HAM_KET")
		return
	end
	door.mob = m
	Loot.fx({ kind = "ham", name = door.model.Name })
	for _, w in Loot.team() do
		if w.player == p or (w.x - x) ^ 2 + (w.z - z) ^ 2 <= K.PICK_RANGE ^ 2 then
			Loot.say(w.player, "TB_HAM_MO")
		end
	end
end

-- lệnh "ren" từ bảng rèn: ô nào, và món người đó đang nhìn thấy (LootLogic.mark)
local function forge(p: Player, st, slot: any, seen: any)
	local at, why = nil, "DD_XA"
	for _, f in forges do
		local ok, no = Loot.reach(p, f.x, f.y, f.z, FORGE_RANGE)
		if ok then
			at = f
			break
		elseif no ~= "DD_XA" then
			why = no
		end
	end
	if not at then
		Loot.say(p, why)
		Loot.sync(p)
		return
	end
	local s = st.s
	local ok, no = K.forge(s, slot, seen)
	if ok then
		local w = s.weapons[slot]
		Loot.changed(p)
		Loot.tell(p, "ren", w)
		Loot.fx({ kind = "ren", x = at.x, y = at.y, z = at.z })
	elseif no == "cap" then
		Loot.say(p, "DD_REN_CAP", Level.TIER_AT[s.weapons[slot].tier + 1])
	elseif no == "thieu" then
		Loot.say(p, "DD_REN_THIEU", K.forgeCost(s, slot), s.stones)
	else
		Loot.say(p, no == "max" and "DD_REN_MAX" or "DD_REN_DOI")
	end
	Loot.sync(p)
end

-- dọn sạch: hết ngày, hết trận. Gọi bao nhiêu lần cũng được
function DiaDiem.stop()
	turn += 1
	CanhGac.stop()
	KhamPha.stop()
	for _, door in doors do
		if door.state == "danh" then -- trời tối lúc đang đánh dở: trả chìa, mai mở lại
			Loot.backKey()
		end
		door.model:Destroy()
	end
	table.clear(doors)
	for _, f in forges do
		f.model:Destroy()
	end
	table.clear(forges)
	Loot.hideKeys(nil, false)
	beganAt, hinted = nil, true
end

function DiaDiem.start(seed: number, day: number, _teamSize: number?)
	DiaDiem.stop()
	if day > D.DAYS then
		return -- ngày cuối chỉ có trại nghỉ
	end
	today = day
	CanhGac.start(seed, day)
	KhamPha.start(day)
	local _, match = Loot.seed()
	if day <= 1 or match ~= lastSeed then
		table.clear(done)
	end
	lastSeed = match
	local moc = workspace.BanDo.Moc
	local keepers = D.keepers(match, D.MAX)
	for i = 1, D.MAX do
		local tomb, forgeAt = moc:FindFirstChild("Nguc" .. i), moc:FindFirstChild("LoRen" .. i)
		if tomb then
			local look, p = tomb.CFrame.LookVector, tomb.Position
			local yaw = math.deg(math.atan2(-look.X, -look.Z))
			local model, neo, at = Loot.place(world, "HamMo", "HamMo" .. i, p.X, p.Y, p.Z, yaw, { Loai = "ham", TrangThai = done[i] and "xong" or "dong" }, CFrame.new(0, 3, -8))
			local x, z = D.yard(p.X, p.Z, yaw)
			doors[i] = { model = model, state = done[i] and "xong" or "dong", canh = keepers[i], mob = nil, o = tomb:GetAttribute("O"), press = function(who)
				open(i, x, at.Y, z, who)
			end }
			Loot.prompt(neo, 0.6, 12, doors[i].press, true)
		end
		if forgeAt then
			local look, p = forgeAt.CFrame.LookVector, forgeAt.Position
			local model, neo, at = Loot.place(world, "LoRen", "LoRen" .. i, p.X, p.Y, p.Z, math.deg(math.atan2(-look.X, -look.Z)), { Loai = "lo" }, CFrame.new(-1, 3, 4), true) -- lò có sẵn trong map, đe ở sau mốc
			table.insert(forges, { model = model, x = neo.Position.X, y = at.Y, z = neo.Position.Z })
			Loot.prompt(neo, 0.2, 11, function(who)
				Loot.sync(who)
				Loot.tell(who, "mo", "ren")
			end, true)
		end
	end
	Loot.hideKeys(nil, true)
	hinted = day > 1
end

local lookAt = 0
function DiaDiem.step(now: number, _dt: number)
	beganAt = beganAt or now
	CanhGac.step(now)
	if now >= lookAt or lookAt > now + 2 then
		lookAt = now + 1
		for _, door in doors do
			if door.state == "danh" and door.mob and Mobs.has and not Mobs.has(door.mob) then
				door.mob = nil -- kẻ canh biến mất mà không phải bị hạ: trả chìa, cho mở lại
				setDoor(door, "dong")
				Loot.backKey()
			end
		end
	end
	if not hinted and now - beganAt >= HINT_AT then
		hinted = true
		for _, m in Loot.team() do
			Loot.say(m.player, "DD_GOI_Y")
			Loot.say(m.player, "DD_GOI_Y2")
		end
	end
end

-- cho autotest
function DiaDiem.debug()
	return doors, forges
end

Loot.command("ren", forge)
DoDung.start()
require(script.Parent.BuaMap).start()

return DiaDiem
