-- Đồ riêng của map cần server theo dõi: Vỏ Ốc Chìm (Map 3, đứng yên thì hồi máu), Búa Xích, Rìu Đôi (Mobs hỏi người đánh đang cầm gì), rìu bay đi bay về của Rìu Đôi (chỉ là hình), món cầm hai tay.
local Players = game:GetService("Players")
local Luat = require(game:GetService("ReplicatedStorage").Shared.BuaLuat)
local VK = require(game:GetService("ReplicatedStorage").Shared.Weapons)
local Fight = require(script.Parent.Fight)
local Loot = require(script.Parent.Loot)
local Mobs = require(script.Parent.Mobs)

local BuaMap = {}
local NHIP = 1
local XE = 1.2 -- nhích dưới chừng này stud trong một nhịp thì vẫn tính là đứng yên
local cho = setmetatable({}, { __mode = "k" }) -- [player] = { yen, x, z, hp }

local function nhip(p: Player)
	local d, s = Fight.fighter(p), Loot.state(p)
	if not d or not d.root or not s or s.luat ~= "vooc" or d.f.dead then
		cho[p] = nil
		return
	end
	local at, o = d.root.Position, cho[p]
	if not o or (at.X - o.x) ^ 2 + (at.Z - o.z) ^ 2 > XE * XE or d.f.hp < o.hp - 0.5 or d.f.act then
		cho[p] = { yen = 0, x = at.X, z = at.Z, hp = d.f.hp }
		return
	end
	o.yen += NHIP
	local them = Luat.oc(s.luat, o.yen, d.f.hp, d.f.hpMax)
	if them > 0 then
		d.f.hp += them
		Fight.sync(p)
	end
	o.hp = d.f.hp
end

-- Rìu Đôi vung nặng: rìu bay ra đúng tầm rồi quay về. Sát thương vẫn do Fight chấm lúc hitAt
local ria = setmetatable({}, { __mode = "k" }) -- [player] = đòn đã vẽ
local function riu(p: Player, now: number)
	local d = Fight.fighter(p)
	local a = d and d.f.act
	if not a or a.kind ~= "heavy" or a == ria[p] or d.f.mods.weapon ~= "RiuDoi" or now < a.hitAt - 0.16 or not d.root then
		return
	end
	ria[p] = a
	local at, look, xa = d.root.Position, d.root.CFrame.LookVector, VK.RiuDoi.range.heavy
	local tx, tz = at.X + look.X * xa, at.Z + look.Z * xa
	Loot.fx({ kind = "nem", id = "riu", userId = p.UserId, x = at.X, y = at.Y + 0.5, z = at.Z, tx = tx, ty = at.Y, tz = tz, secs = 0.2 })
	task.delay(0.2, function()
		if d.root and d.root.Parent then
			local ve = d.root.Position
			Loot.fx({ kind = "nem", id = "riu", userId = p.UserId, x = tx, y = at.Y, z = tz, tx = ve.X, ty = ve.Y + 0.5, tz = ve.Z, secs = 0.25 })
		end
	end)
end

-- Khiên Gươm, Rìu Đôi: Fight hàn cả món vào tay phải. Model nào trong món có khối CamTrai (khiên, rìu thứ hai) thì chuyển sang tay trái.
local TAY = CFrame.new(0, -0.15, 0) * CFrame.Angles(math.rad(-90), 0, 0) -- như tay phải (Fight.giveWeapon)
local function tayTrai(char: Model)
	local w, hand = char:FindFirstChild("VuKhi"), char:FindFirstChild("LeftHand")
	local cam, goc = w and w:FindFirstChild("Cam", true), w and w:FindFirstChild("CamTrai", true)
	if not cam or not goc or not hand then
		return
	end
	local han = goc:FindFirstChild("HanTay")
	if not han then
		local mon = goc.Parent
		for _, j in cam:GetChildren() do
			if j:IsA("WeldConstraint") and j.Part1 and j.Part1:IsDescendantOf(mon) then
				j:Destroy()
			end
		end
		for _, x in mon:GetDescendants() do
			if x:IsA("BasePart") and x ~= goc then
				local j = Instance.new("WeldConstraint")
				j.Part0, j.Part1, j.Parent = goc, x, goc
			end
		end
		han = Instance.new("Weld")
		han.Name, han.C0, han.Part1 = "HanTay", TAY, goc
		han.Parent = goc
	end
	han.Part0 = hand
end
local function theoTay(p: Player)
	local function vao(char: Model)
		char.ChildAdded:Connect(function(x)
			if x.Name == "VuKhi" or x.Name == "LeftHand" then -- ngoại hình tải xong thì Roblox thay cả bàn tay
				tayTrai(char)
			end
		end)
		tayTrai(char)
	end
	p.CharacterAdded:Connect(vao)
	if p.Character then
		vao(p.Character)
	end
end

function BuaMap.start()
	Players.PlayerAdded:Connect(theoTay)
	for _, p in Players:GetPlayers() do
		theoTay(p)
	end
	game:GetService("RunService").Heartbeat:Connect(function()
		local now = Fight.clock()
		for _, p in Players:GetPlayers() do
			riu(p, now)
		end
	end)
	Mobs.vuKhi = function(p: Player): string?
		local s = Loot.state(p)
		local w = s and s.weapons[s.equip]
		return w and w.id
	end
	task.spawn(function()
		while true do
			task.wait(NHIP)
			local stage = Fight.stage()
			if stage == "roam" or stage == "fight" then
				for _, p in Players:GetPlayers() do
					nhip(p)
				end
			end
		end
	end)
end

return BuaMap
