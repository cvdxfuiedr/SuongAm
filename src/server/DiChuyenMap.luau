-- Các kiểu đi lại của map lớn phía server: cột gió, dây gió, trèo gờ, rơi vực, và dấu cắm trên bản đồ. Client tự bay cho mượt (client/DiChuyenMap),
-- server chỉ kiểm rồi cấp "phép" cho ChongHack để khỏi kéo oan. Số liệu ở DiChuyenLogic (GIO, DAY, TREO).
local Shared = game:GetService("ReplicatedStorage").Shared
local M = require(Shared.DiChuyenLogic)
local B = require(Shared.BoCucLogic)
local R = require(Shared.RunConfig)
local ChongHack = require(script.Parent.ChongHack)

local Di = { onFall = nil } -- onFall(player): cho bài test
local KENH = "DiChuyen"
local VUC_DAU = 0.15 -- rơi vực mất chừng này máu, không bao giờ chết vì rơi
local VUC_Y = -24 -- thấp hơn mặt đất chừng này trong vùng vực là rơi rồi

local api, remote
local winds, ropes = {}, {} -- { x, y, z } | { { x, y, z } đầu a, đầu b }
local center = Vector3.zero
local asked = {} -- [player] = lần xin gần nhất

local solid = RaycastParams.new()
solid.FilterType = Enum.RaycastFilterType.Include
solid.RespectCanCollide = true

local function readMap()
	table.clear(winds)
	table.clear(ropes)
	local moc = workspace:FindFirstChild("BanDo") and workspace.BanDo:FindFirstChild("Moc")
	if not moc or not moc:FindFirstChild("TamBanDo") then
		return
	end
	center = moc.TamBanDo.Position
	for i = 1, 40 do
		local m = moc:FindFirstChild("CotGio" .. i)
		if m then
			table.insert(winds, m.Position)
		end
		local a, b = moc:FindFirstChild(`DayGio{i}a`), moc:FindFirstChild(`DayGio{i}b`)
		if a and b then
			ropes[i] = { a = a.Position, b = b.Position }
		end
	end
	solid.FilterDescendantsInstances = { workspace.BanDo, workspace:FindFirstChild("SanDau") }
end

local function who(p: Player)
	for _, e in api.players() do
		if e.player == p then
			return e
		end
	end
	return nil
end

local function flat(a: Vector3, x: number, z: number): number
	return math.sqrt((a.X - x) ^ 2 + (a.Z - z) ^ 2)
end

function Di.init(a)
	api = a
	readMap()
	remote = Instance.new("RemoteEvent")
	remote.Name = KENH
	remote.Parent = api.net
	remote.OnServerEvent:Connect(function(p: Player, what: any, i: any, side: any)
		local now = os.clock()
		if asked[p] and now - asked[p] < 0.15 then
			return
		end
		asked[p] = now
		if what == "dau" then -- cắm 1 dấu trên bản đồ, cả đội thấy (Attribute Dau trên Player). Không kèm chỗ = nhổ
			if type(i) == "number" and type(side) == "number" and math.abs(i - center.X) <= R.HALF and math.abs(side - center.Z) <= R.HALF then
				local hit = workspace:Raycast(Vector3.new(i, center.Y + 150, side), Vector3.new(0, -220, 0), solid)
				p:SetAttribute("Dau", Vector3.new(i, hit and hit.Position.Y or center.Y, side))
			elseif i == nil then
				p:SetAttribute("Dau", nil)
			end
			return
		end
		local e = who(p)
		if not e or e.dead then
			return
		end
		if what == "day" and type(i) == "number" and ropes[i] and (side == "a" or side == "b") then
			local from, to = ropes[i][side], ropes[i][side == "a" and "b" or "a"]
			if flat(from, e.x, e.z) <= M.DAY.near and math.abs(e.y - from.Y) < 12 and ChongHack.trust(p) then
				ChongHack.grant(p, { kind = "day", ax = from.X, az = from.Z, bx = to.X, bz = to.Z, y = from.Y + 3 })
			end
		elseif what == "treo" and typeof(i) == "Vector3" and i == i and flat(i, e.x, e.z) <= M.TREO.near then
			local floor = ChongHack.floor(p)
			local hit = workspace:Raycast(i + Vector3.new(0, 2, 0), Vector3.new(0, -3.5, 0), solid)
			if floor and hit and hit.Position.Y - floor <= M.TREO.high + 1 then
				ChongHack.grant(p, { kind = "treo", y = hit.Position.Y + 3.2 })
			end
		end
	end)
end

function Di.start()
	readMap()
	for _, p in game:GetService("Players"):GetPlayers() do
		p:SetAttribute("Dau", nil)
	end
end

-- mép vực gần nhất, đứng trên đất được
function Di.edge(x: number, z: number): Vector3?
	local best, gap
	for _, v in B.VUC do
		if x > v[1] - 6 and x < v[3] + 6 and z > v[2] - 6 and z < v[4] + 6 then
			for _, c in { { v[1] - 9, z }, { v[3] + 9, z }, { x, v[2] - 9 }, { x, v[4] + 9 } } do
				local inside = false
				for _, q in B.VUC do
					inside = inside or c[1] > q[1] - 4 and c[1] < q[3] + 4 and c[2] > q[2] - 4 and c[2] < q[4] + 4
				end
				local d = math.abs(c[1] - x) + math.abs(c[2] - z)
				if not inside and (not gap or d < gap) then
					best, gap = Vector3.new(c[1], 0, c[2]), d
				end
			end
		end
	end
	return best
end

local nextAt = 0
function Di.step(now: number)
	if now < nextAt then
		return
	end
	nextAt = now + 0.1
	for _, e in api.players() do
		local p = e.player
		if e.y < center.Y + VUC_Y then
			local at = Di.edge(e.x - center.X, e.z - center.Z)
			if at then
				local to = center + at
				local hit = workspace:Raycast(to + Vector3.new(0, 60, 0), Vector3.new(0, -80, 0), solid)
				ChongHack.place(p, CFrame.new(to.X, (hit and hit.Position.Y or to.Y) + 3.2, to.Z))
				if e.root then
					e.root.AssemblyLinearVelocity = Vector3.zero
				end
				if not e.dead then
					api.hurt(p, math.min(e.f.hp - 1, math.ceil(e.f.hpMax * VUC_DAU)), "vuc")
				end
				remote:FireClient(p, "vuc")
				if Di.onFall then
					Di.onFall(p)
				end
			end
		elseif not e.dead then
			for _, w in winds do
				if flat(w, e.x, e.z) < M.GIO.near and e.y < w.Y + 7 and e.y > w.Y - 4 then
					ChongHack.grant(p, { kind = "gio", y = w.Y + 3 })
					break
				end
			end
		end
	end
end

function Di.leave(p: Player)
	asked[p] = nil
end

return Di
