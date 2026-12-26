-- Dáng đánh / đỡ / né của người chơi: xoay khớp R15 đè lên hoạt ảnh gốc. Số liệu dáng ở Shared/Poses, có động tác cùng tên trong art/DongTac.rbxm thì dùng cái đó.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Poses = require(ReplicatedStorage.Shared.Poses)
local DT = require(ReplicatedStorage.Shared.DongTacLogic)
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

-- động tác mới của người này: light1_GuomDai thắng light1. Nhớ lại tới khi đổi động tác hoặc đổi vũ khí
local function clipOf(r, name: string)
	if not DT.co("NGUOI") then
		return nil
	end
	local w = r.char:FindFirstChild("VuKhi")
	if r.clipName ~= name or r.clipFor ~= w then
		local id = w and w:GetAttribute("Ten") -- server ghi trong giveWeapon (Fight)
		r.clip = id and DT.lay("NGUOI", name .. "_" .. id) or DT.lay("NGUOI", name)
		r.clipName, r.clipFor = name, w
	end
	return r.clip
end

-- dáng giữ (đỡ, choáng, chết): động tác mới thì chạy từ lúc bắt đầu giữ rồi đứng ở mốc cuối
local function held(r, name: string, now: number)
	if r.heldName ~= name then
		r.heldName, r.heldAt = name, now
	end
	local clip = clipOf(r, name)
	return clip and DT.theoGiay(clip, now - r.heldAt) or Poses.eval(Poses.NGUOI[name], 0)
end

local function wanted(r, now: number)
	local a = r.act
	if r.hold == "dead" or r.hold == "stun" then
		return held(r, r.hold, now)
	elseif r.hold == "guc" then
		r.heldName = nil
		local clip = clipOf(r, "guc")
		return clip and DT.theoVong(clip, r.crawl / 2) or Poses.eval(Poses.NGUOI.guc, r.crawl)
	end
	if a and now < a.freeAt then
		r.heldName = nil
		if a.kind == "dodge" then
			local u = math.clamp((now - a.startAt) / 0.5, 0, 1)
			local clip = clipOf(r, "dodge")
			return clip and DT.mau(clip, u * clip.dai) or Poses.eval(Poses.NGUOI.dodge, u), true
		end
		local own = a.kind == "skill" or a.kind == "ult"
		local name = a.kind == "light" and "light" .. a.step or own and a.kind .. "_" .. (r.hero or "") or a.kind
		local track = Poses.NGUOI[name]
		if track then
			local u = now < a.hitAt and (now - a.startAt) / (a.hitAt - a.startAt) or 1 + (now - a.hitAt) / (a.freeAt - a.hitAt)
			local clip = clipOf(r, name)
			return clip and DT.theoU(clip, math.clamp(u, 0, 2)) or Poses.eval(track, math.clamp(u, 0, 2))
		end
	end
	if r.hold then
		return held(r, r.hold, now)
	end
	r.heldName = nil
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
			local fresh = want ~= nil and want.dongTac == true
			local k = nil -- khung diễn cao hông 2 stud, người cao thấp thì phần dời chỗ theo chiều cao chân
			for name, j in r.joints do
				local w, c = want and want[name], r.cur[name]
				if fresh and w or c and c.cf then -- đang theo động tác mới, hoặc đang từ đó trở về dáng cũ
					local hum = not k and r.char:FindFirstChildOfClass("Humanoid")
					k = k or hum and hum.HipHeight > 0.5 and hum.HipHeight / 2 or 1
					local root = name == "Root"
					c = c or { 0, 0, 0, 0 }
					if root and not c.cf then
						c.cf = CFrame.new(0, r.lift * k, 0) * DT.xoay(c)
					end
					if w then
						DT.chuyen(c, fresh and DT.coGian(w, k) or w, fresh, a, root and (want.cao or 0) * k or 0)
						if root and not c.cf then
							r.lift = want.cao or 0
						end
					end
					c[4] += ((w and 1 or 0) - c[4]) * (hard and 1 or 1 - math.exp(-22 * dt))
					r.cur[name] = c[4] > 0.02 and c or nil
					j.Transform = j.Transform:Lerp(c.cf or CFrame.new(0, root and r.lift * k or 0, 0) * DT.xoay(c), c[4])
				elseif w or c then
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
-- đọc art/DongTac.rbxm đúng 1 lần cho cả người, quái, boss. Chưa đọc xong thì ai cũng dùng dáng cũ
function V.napDongTac(root: Instance?): { string }
	local loi = root and DT.nap(root) or { "thiếu file" }
	if #loi > 0 then
		warn("[DO HOA] art/DongTac.rbxm, chỗ này dùng dáng cũ: " .. table.concat(loi, " | "))
	end
	return loi
end
task.spawn(function()
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end
	V.napDongTac(ReplicatedStorage:WaitForChild("DoHoa"):FindFirstChild("DongTac"))
end)
RunService.PreSimulation:Connect(function(dt)
	V.step(V.fixed or workspace:GetServerTimeNow(), dt) -- fixed: autotest dừng giờ để chụp dáng
end)

return V
