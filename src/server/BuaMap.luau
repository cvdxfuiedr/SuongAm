-- Đồ riêng của map cần server theo dõi: Vỏ Ốc Chìm (Map 3, đứng yên thì hồi máu), Búa Xích (Mobs hỏi người đánh đang cầm gì).
local Players = game:GetService("Players")
local Luat = require(game:GetService("ReplicatedStorage").Shared.BuaLuat)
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

function BuaMap.start()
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
