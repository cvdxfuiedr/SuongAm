-- Dáng đánh / đỡ / né của người chơi: xoay khớp R15 đè lên hoạt ảnh gốc. Số liệu dáng ở Shared/Poses.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Poses = require(ReplicatedStorage.Shared.Poses)
local V = { list = {} } -- [player] = { joints, act, hold, w }

local function jointsOf(char: Model)
	local out = {}
	for _, d in char:GetDescendants() do
		if d:IsA("Motor6D") or d:IsA("AnimationConstraint") then
			out[d.Name] = d
		end
	end
	return out
end

local function rec(p: Player)
	local r = V.list[p]
	if not r or r.char ~= p.Character then
		r = { char = p.Character, joints = nil, act = nil, hold = nil, cur = {}, w = 0, lift = 0, crawl = 0.5 }
		V.list[p] = r
		-- ngoại hình tải xong thì Roblox thay tay chân (có khi mỗi bàn tay), khớp cũ hết tác dụng: tìm lại
		if r.char then
			r.char.DescendantAdded:Connect(function(d)
				if d:IsA("Motor6D") or d:IsA("AnimationConstraint") then
					r.joints = nil
				end
			end)
		end
	end
	return r
end

-- act = { kind, step, startAt, hitAt, freeAt }
function V.play(p: Player, act)
	local r = rec(p)
	r.act, r.hero = act, p:GetAttribute("NhanVat")
end

function V.hold(p: Player, name: string?)
	rec(p).hold = name
end

function V.stop(p: Player)
	rec(p).act = nil
end

-- autotest: người này đang làm dáng gì (đọc đúng thứ step đang vẽ)
function V.doing(p: Player): string?
	local a = rec(p).act
	return a and a.kind
end

local function wanted(r, now: number)
	local a = r.act
	if r.hold == "dead" or r.hold == "stun" then
		return Poses.eval(Poses.NGUOI[r.hold], 0)
	elseif r.hold == "guc" then
		return Poses.eval(Poses.NGUOI.guc, r.crawl)
	end
	if a and now < a.freeAt then
		if a.kind == "dodge" then
			local u = math.clamp((now - a.startAt) / 0.5, 0, 1)
			return { Root = { -360 * u, 0, 0 }, Waist = { -40, 0, 0 }, Neck = { -20, 0, 0 }, RightShoulder = { 70, 0, 0 }, LeftShoulder = { 70, 0, 0 } }, true
		end
		local own = a.kind == "skill" or a.kind == "ult"
		local track = Poses.NGUOI[a.kind == "light" and "light" .. a.step or own and a.kind .. "_" .. (r.hero or "") or a.kind]
		if track then
			local u = now < a.hitAt and (now - a.startAt) / (a.hitAt - a.startAt) or 1 + (now - a.hitAt) / (a.freeAt - a.hitAt)
			return Poses.eval(track, math.clamp(u, 0, 2))
		end
	end
	if r.hold then
		return Poses.eval(Poses.NGUOI[r.hold], 0)
	end
	return nil
end

local STRIDE = 1.2 -- bò được chừng này stud thì đổi tay chân
-- bò: nhịp tay chân theo quãng đường đi thật, đứng yên thì dừng ở dáng đang có
local function crawl(r, dt: number)
	local root = r.char:FindFirstChild("HumanoidRootPart")
	local v = root and root.AssemblyLinearVelocity or Vector3.zero
	local speed = math.min(8, math.sqrt(v.X * v.X + v.Z * v.Z))
	if speed > 0.5 then
		r.crawl = (r.crawl + speed * dt / STRIDE) % 2
	end
end

function V.step(now: number, dt: number)
	for _, p in Players:GetPlayers() do
		local r = rec(p)
		if r.char and r.char.Parent then
			if not r.joints or not next(r.joints) then
				r.joints = jointsOf(r.char)
			end
			if r.hold == "guc" then
				crawl(r, dt)
			end
			local want, hard = wanted(r, now)
			local a = hard and 1 or 1 - math.exp(-30 * dt)
			r.lift += ((want and want.cao or 0) - r.lift) * a
			if math.abs(r.lift) < 0.01 then
				r.lift = 0
			end
			for name, j in r.joints do
				local w, c = want and want[name], r.cur[name]
				if w or c then
					c = c or { 0, 0, 0, 0 }
					local on = w and 1 or 0
					w = w or c
					c = { c[1] + (w[1] - c[1]) * a, c[2] + (w[2] - c[2]) * a, c[3] + (w[3] - c[3]) * a, c[4] + (on - c[4]) * (hard and 1 or 1 - math.exp(-22 * dt)) }
					r.cur[name] = c[4] > 0.02 and c or nil
					local turn = CFrame.Angles(math.rad(c[1]), math.rad(c[2]), math.rad(c[3]))
					if name == "Root" and r.lift ~= 0 then -- hạ cả người xuống đất, người cao thấp khác nhau thì theo chiều cao chân
						local hum = r.char:FindFirstChildOfClass("Humanoid")
						turn += Vector3.new(0, r.lift * (hum and hum.HipHeight > 0.5 and hum.HipHeight / 2 or 1), 0)
					end
					j.Transform = j.Transform:Lerp(turn, c[4])
				end
			end
		end
	end
end

Players.PlayerRemoving:Connect(function(p)
	V.list[p] = nil
end)
RunService.PreSimulation:Connect(function(dt)
	V.step(V.fixed or workspace:GetServerTimeNow(), dt) -- fixed: autotest dừng giờ để chụp dáng
end)

return V
