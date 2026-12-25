-- Sương phía server: giữ kế hoạch, trừ máu người đứng ngoài vòng. Client nhận plan + giờ bắt đầu rồi tự vẽ.
local Logic = require(game:GetService("ReplicatedStorage").Shared.FogLogic)
local C = require(game:GetService("ReplicatedStorage").Shared.CombatConfig)
local Fog = {}

local TICK = 0.5
local CHANNEL = "Suong"

local api, remote
local plan, startAt = nil, 0
local nextTick = 0
local soaked = {} -- [player] = { secs = đã ở trong sương, rest = phần lẻ máu chưa trừ }
local asked = {} -- [player] = lần xin gửi lại gần nhất

function Fog.init(a)
	api = a
	remote = api.net:FindFirstChild(CHANNEL)
	if not remote then
		remote = Instance.new("RemoteEvent")
		remote.Name = CHANNEL
		remote.Parent = api.net
	end
	remote.OnServerEvent:Connect(function(player: Player, what: any)
		if what ~= "san sang" then
			return
		end
		local now = api.clock()
		if asked[player] and now - asked[player] < 0.5 then
			return
		end
		asked[player] = now
		for p in asked do
			if not p.Parent then
				asked[p] = nil
			end
		end
		Fog.sync(player)
	end)
end

function Fog.start(newPlan, at: number)
	plan, startAt, nextTick = newPlan, at, 0
	table.clear(soaked)
	remote:FireAllClients("plan", plan, startAt)
end

function Fog.stop()
	if not plan then
		return
	end
	plan = nil
	table.clear(soaked)
	remote:FireAllClients("stop")
end

function Fog.sync(player: Player)
	if plan then
		remote:FireClient(player, "plan", plan, startAt)
	else
		remote:FireClient(player, "stop")
	end
end

function Fog.state(now: number)
	return plan and Logic.at(plan, now - startAt) or nil
end

-- số giây người này đã đứng trong sương (0 = đang an toàn)
function Fog.soaked(player: Player): number
	local rec = soaked[player]
	return rec and rec.secs or 0
end

function Fog.step(now: number, _dt: number)
	-- đánh boss thì sương ngưng, khớp với bên client đang ẩn
	if not plan or now < startAt or now < nextTick then
		return
	end
	if workspace:GetAttribute("CoBoss") then
		table.clear(soaked)
		return
	end
	-- giữ đúng 2 nhịp / giây, nhưng server khựng lâu thì không trừ dồn
	nextTick = now - nextTick > TICK and now + TICK or nextTick + TICK
	local st = Logic.at(plan, now - startAt)
	local still = {}
	for _, e in api.players() do
		if not e.dead and Logic.outside(st, e.x, e.z) > 0 then
			local rec = soaked[e.player] or { secs = 0, rest = 0 }
			still[e.player] = rec
			local f = e.f or api.fighter(e.player)
			local lost = Logic.soak(rec, f and f.hpMax or C.HP, TICK)
			if lost > 0 then
				api.hurt(e.player, lost, "fog")
			end
		end
	end
	soaked = still -- ai vào vùng sáng, chết hoặc rời game thì tính lại từ đầu
end

return Fog
