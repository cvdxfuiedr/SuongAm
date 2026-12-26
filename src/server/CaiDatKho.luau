-- Cài đặt và gợi ý đã học của từng người: nhận từ client, cất chung với Xu Cổ trong Kho. Luật ở shared/KinhLogic (K.set, K.learn).
-- Không ghi kho ngay: kéo thanh âm lượng qua lại thì vẫn chỉ ghi theo nhịp tự lưu của Kho và lúc rời game.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage").Shared
local K = require(Shared.KinhLogic)
local Kho = require(script.Parent.Kho)

local M = {}
local PER_SEC, BURST = 5, 10
local remote
local recs = {} -- [player] = { n, at, asked = client đã nghe, wait = K.new() rút gọn: đổi trong lúc kho còn đang đọc }

local function send(p: Player)
	local r, d = recs[p], Kho.get(p)
	if r and r.asked and d then
		remote:FireClient(p, "co", d.caiDat, d.daHoc)
	end
end

local function recOf(p: Player)
	local r = recs[p]
	if not r then
		r = { n = BURST, at = os.clock(), asked = false, wait = nil }
		recs[p] = r
	end
	return r
end

local function allow(r): boolean
	local now = os.clock()
	r.n, r.at = math.min(BURST, r.n + (now - r.at) * PER_SEC), now
	if r.n < 1 then
		return false
	end
	r.n -= 1
	return true
end

-- d = { caiDat, daHoc }. Chỉ hỏi những tên mình biết, không duyệt bảng của client
local DO = {
	dat = function(d, list)
		for key in type(list) == "table" and K.CAI_DAT or {} do
			K.set(d, key, list[key])
		end
	end,
	hoc = function(d, id)
		K.learn(d, id)
	end,
	quen = function(d)
		table.clear(d.daHoc)
		d.forgot = d.wait -- chỉ bảng chờ mới có wait
	end,
}

function M.receive(p: Player, what: any, a: any)
	if not p.Parent then
		return -- tin tới sau khi đã rời
	end
	local r = recOf(p)
	if not allow(r) then
		return
	end
	if what == "san sang" then
		r.asked = true
		send(p)
		return
	end
	local fn = type(what) == "string" and DO[what]
	if not fn then
		return
	end
	local d = Kho.get(p)
	if not d then -- còn đang đọc kho: nhớ lại, đọc xong mới áp vào
		r.wait = r.wait or { caiDat = {}, daHoc = {}, wait = true }
		d = r.wait
	end
	fn(d, a)
end

-- kho vừa đọc xong: điều người chơi mới đổi thắng điều đọc được
function M.ready(p: Player)
	local r, d = recs[p], Kho.get(p)
	local w = r and r.wait
	if w and d then
		r.wait = nil
		if w.forgot then
			table.clear(d.daHoc)
		end
		DO.dat(d, w.caiDat)
		for id in w.daHoc do
			K.learn(d, id)
		end
	end
	send(p)
end

-- net: thư mục Mang
function M.init(net: Instance)
	remote = Instance.new("RemoteEvent")
	remote.Name = "CaiDat"
	remote.OnServerEvent:Connect(M.receive)
	remote.Parent = net
	Kho.onReady = M.ready
	Players.PlayerRemoving:Connect(function(p)
		recs[p] = nil
	end)
end

return M
