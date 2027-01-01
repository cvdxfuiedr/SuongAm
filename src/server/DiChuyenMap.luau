-- Các kiểu đi lại phía server: trèo gờ, dấu cắm trên bản đồ, kéo người lọt khỏi map về. Cột gió, dây gió vẫn còn luật nhưng Map 1 không đặt mốc nào. Client tự bay cho mượt (client/DiChuyenMap),
-- server chỉ kiểm rồi cấp "phép" cho ChongHack để khỏi kéo oan. Số liệu ở DiChuyenLogic (GIO, DAY, TREO).
local Shared = game:GetService("ReplicatedStorage").Shared
local M = require(Shared.DiChuyenLogic)
local MatDat = require(Shared.MatDat)
local R = require(Shared.RunConfig)
local ChongHack = require(script.Parent.ChongHack)
local Dat = require(script.Parent.DatDung)

local Di = { onFall = nil } -- onFall(player): vừa kéo người này về, cho bài test
local KENH = "DiChuyen"
local NGOAI = 6 -- ra ngoài viền quá chừng này là lọt khỏi map

local api, remote
local winds, ropes = {}, {} -- { x, y, z } | { { x, y, z } đầu a, đầu b }
local center = Vector3.zero
local asked = {} -- [player] = lần xin gần nhất
local lostAt = {} -- [player] = lúc bắt đầu thấy lọt khỏi map

local solid = RaycastParams.new()
solid.FilterType = Enum.RaycastFilterType.Include
solid.RespectCanCollide, solid.IgnoreWater = true, true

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
	solid.FilterDescendantsInstances = MatDat.list()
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
				local hit = workspace:Raycast(Vector3.new(i, center.Y + Dat.CAO, side), Vector3.new(0, -Dat.SAU, 0), solid)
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

-- người này có lọt khỏi map không: rơi dưới đáy, hoặc ra ngoài viền
function Di.lost(x: number, y: number, z: number): boolean
	return y < center.Y + Dat.DAY or Dat.vien(x, z) < -NGOAI
end

local nextAt = 0
function Di.step(now: number)
	if now < nextAt then
		return
	end
	nextAt = now + 0.1
	for _, e in api.players() do
		local p = e.player
		if Di.lost(e.x, e.y, e.z) then -- không trừ máu: lỗi của map chứ không phải của người chơi
			-- tự dịch chuyển ra ngoài hay xuống dưới đất để được đặt lên chỗ khác là gian lận: để ChongHack soát và kéo về chỗ cũ trước.
			-- Nó không chê gì (hoặc quá 1,5 giây vẫn còn lọt) thì mới là rơi thật
			lostAt[p] = lostAt[p] or now
			local at = (ChongHack.trust(p) or now - lostAt[p] > 1.5) and Dat.gan(e.x, e.z)
			if at then
				lostAt[p] = nil
				ChongHack.place(p, CFrame.new(at.X, at.Y + 3.2, at.Z))
				if e.root then
					e.root.AssemblyLinearVelocity = Vector3.zero
				end
				remote:FireClient(p, "vuc")
				if Di.onFall then
					Di.onFall(p)
				end
			end
		elseif not e.dead then
			lostAt[p] = nil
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
	asked[p], lostAt[p] = nil, nil
end

return Di
