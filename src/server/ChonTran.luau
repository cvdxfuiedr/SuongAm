-- Chọn trận đủ hay trận ngắn ở sảnh, và nhớ ai vào trận lúc nào. Run cầm nhịp, số ở shared/TranNganLogic.
-- Lựa chọn nằm ở thuộc tính workspace TranNgan (server đặt, client đọc), chung cả đội, giữ nguyên qua các trận tới lúc có người đổi.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage").Shared
local T = require(Shared.TranNganLogic)
local B = require(Shared.BossConfig)

local ChonTran = {}
local NGHI = 0.25 -- mỗi người đổi cách nhau ít nhất chừng này giây
local api, run
local luc = setmetatable({}, { __mode = "k" }) -- [player] = lần đổi gần nhất
local vao = {} -- [UserId] = lúc vào trận này. Rời ra vào lại vẫn tính từ lần đầu
local tu = 0

-- map đang nạp khai gì cho trận ngắn: thuộc tính trên workspace, cạnh MapSo; workspace.BanDo có khai thì đè lên (docs/tran-ngan.md)
local daNhac = {}
function ChonTran.map()
	local tt, m = workspace:GetAttributes(), workspace:FindFirstChild("BanDo")
	for ten, v in m and m:GetAttributes() or {} do
		tt[ten] = v
	end
	local k = T.khai(tt, B.LIST)
	for _, loi in k.loi do
		if not daNhac[loi] then
			daNhac[loi] = true
			warn("[TRAN NGAN] " .. loi .. ". Lấy số mặc định")
		end
	end
	return k
end

-- cổng sắp mở: thôi nhận, để cả đội khỏi bị đổi trận vào giây chót
function ChonTran.khoa(now: number): boolean
	local till = workspace:GetAttribute("CongLuc") or 0
	return till > 0 and till - now <= T.KHOA_CONG
end

local function onRemote(p: Player, want: any)
	if type(want) ~= "boolean" or not p.Parent or run.stage ~= "lobby" or run.loading then
		return
	end
	local now = api.clock()
	if now - (luc[p] or -1) < NGHI or ChonTran.khoa(now) then
		return
	end
	luc[p] = now
	workspace:SetAttribute(T.CO, want)
end

-- Run gọi lúc rời sảnh: trận này có phải trận ngắn không
function ChonTran.lock(): boolean
	tu = api.clock()
	table.clear(vao)
	for _, p in Players:GetPlayers() do
		vao[p.UserId] = tu
	end
	return workspace:GetAttribute(T.CO) == true
end

function ChonTran.join(p: Player)
	vao[p.UserId] = vao[p.UserId] or api.clock()
end

-- VaoLai: trận vừa đứng yên dt giây, lúc đó không tính là có mặt
function ChonTran.doi(dt: number)
	for uid in vao do
		vao[uid] += dt
	end
end

-- có mặt đủ lâu để nhận thưởng thắng không. secs = trận dài bao lâu
function ChonTran.du(uid: number, secs: number): boolean
	return api.clock() - (vao[uid] or math.huge) >= secs * T.CO_MAT
end

function ChonTran.init(a, r)
	api, run = a, r
	workspace:SetAttribute(T.CO, workspace:GetAttribute(T.CO) == true)
	local remote = Instance.new("RemoteEvent")
	remote.Name = "ChonTran"
	remote.OnServerEvent:Connect(onRemote)
	remote.Parent = api.net
end

return ChonTran
