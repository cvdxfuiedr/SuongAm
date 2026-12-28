-- Lái buôn đi rong của Map 2: đi tới đi lui trên lưng rễ, có người tới gần thì đứng lại bán. Hàng như lái buôn thị trấn (chìa, đá mài, bùa).
-- KhamPha gọi start / stop theo ngày. Đường đi ở shared/BuonRongLogic, hình ở client/BuonRongView.
local Shared = game:GetService("ReplicatedStorage").Shared
local L = require(Shared.BuonRongLogic)
local FogLogic = require(Shared.FogLogic)
local Fog = require(script.Parent.Fog)
local Loot = require(script.Parent.Loot)

local B = {}
local cur = nil -- { re, s, dir, luc, di = hướng đang đi, quay = giờ được xét sương lại, quay về ai, model }

local function gui()
	workspace:SetAttribute(L.TIN, cur and L.viet(cur) or nil)
end

local function dat(now: number, dir: number)
	cur.s, cur.luc, cur.dir = L.toi(cur, now), now, dir
	gui()
end

local function ganNhat(x: number, z: number): number
	local far = math.huge
	for _, m in Loot.team() do
		if not m.dead and math.abs(m.y - L.san) < L.cao then
			far = math.min(far, math.sqrt((m.x - x) ^ 2 + (m.z - z) ^ 2))
		end
	end
	return far
end

local function nhip(o, world: Instance)
	local now = workspace:GetServerTimeNow()
	local s = L.toi(o, now)
	local x, z = L.cho(o.re, s)
	local far = ganNhat(x, z)
	if o.dir ~= 0 then
		if far <= L.dung then
			dat(now, 0)
			-- chỉ dựng chỗ bấm: hình do máy người chơi tự vẽ
			local model, neo, at = Loot.place(world, "LaiBuon", "LaiBuonRong1", x, L.san + 4, z, 0, { Loai = "cho", Hiem = true, Rong = true }, CFrame.new(0, 3, 0))
			o.model = model
			Loot.prompt(neo, 0, 14, function(p)
				Loot.market(p, "LaiBuonRong1", true, at.X, at.Y, at.Z)
			end, true)
			return
		end
		local st = Fog.state(now)
		local dir = L.chon(o.re, s, o.dir, st and now >= o.quay and function(px, pz)
			return FogLogic.outside(st, px, pz)
		end or nil)
		if dir ~= o.dir then
			o.di, o.quay = dir, now + L.nghi
			dat(now, dir)
		end
	elseif far > L.di then
		if o.model then
			o.model:Destroy()
			o.model = nil
		end
		dat(now, o.di)
	end
end

function B.stop()
	if cur and cur.model then
		cur.model:Destroy()
	end
	cur = nil
	gui()
end

-- mark: mốc LaiBuonRong, chỗ đứng đầu ngày 1. Ngày khác thì ở giữa rễ của ngày đó
function B.start(day: number, mark: BasePart, world: Instance)
	B.stop()
	local _, seed = Loot.seed()
	local re = L.re(day, seed)
	local o = { re = re, s = re == 1 and L.gan(re, mark.Position.X, mark.Position.Z) or L.dai(re) / 2, dir = -1, di = -1, luc = workspace:GetServerTimeNow(), quay = 0, model = nil }
	cur = o
	gui()
	task.spawn(function()
		while cur == o do
			nhip(o, world)
			task.wait(0.25)
		end
	end)
end

function B.debug()
	return cur
end

return B
