-- Mức hình theo sức máy (luật ở shared/MucHinhLogic): ẩn đồ trang trí nhỏ ở xa, bớt đèn, hạt, khói mù, mây, quầng sáng.
-- Để tự động thì máy giật tự hạ, máy thừa sức tự lên. Người chơi chọn tay ở bảng cài đặt (phím N) thì giữ đúng mức đó.
-- Ẩn bằng LocalTransparencyModifier để không giẫm lên Transparency mà script xa gần của map đang dùng.
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local M = require(game:GetService("ReplicatedStorage").Shared.MucHinhLogic)
local CaiDat = require(script.Parent.CaiDat)

local V = { muc = 3, an = 0, den = 0 } -- muc: đang dùng. an, den: số vật đang ẩn, số đèn đang tắt (autotest xem)
local O = 48 -- gom vật theo ô cho đỡ phải xét từng cái
local o, cua = {}, {} -- o[khóa] = { x, z, ds = { [vật] = cỡ }, an = { [hạng] = true } } | cua[vật] = ô
local den, tatDen = {}, {} -- đèn của map | đèn do đây tắt
local map, noi = nil, {}
local auto = nil
local CHUA = { CoQuan = true, PhongAn = true, CoThu = true, NetRieng = true, Cau = true } -- đèn, hình trong mấy nhóm này là một phần của luật chơi, code khác đang bật tắt, giấu đi

local function hang(co: number): number? -- thuộc hạng nào của bảng xa
	for i, e in M.MUC[V.muc].xa do
		if co < e[1] then
			return i
		end
	end
	return nil
end
local function dat(p: BasePart, an: boolean)
	local v = an and 1 or 0
	if p.LocalTransparencyModifier ~= v then
		p.LocalTransparencyModifier = v
		V.an += an and 1 or -1
	end
end
local function chua(d: Instance): boolean
	local q = d.Parent
	while q and q ~= workspace do
		if CHUA[q.Name] then
			return true
		end
		q = q.Parent
	end
	return false
end
local function them(d: Instance)
	if d:IsA("Light") then
		if not chua(d) then
			den[d] = true
		end
	elseif d:IsA("BasePart") and not cua[d] and not (d.Transparency >= 1 and d.CanCollide) then
		local co = d.Size.Magnitude
		if co < M.TO and not chua(d) then
			local x, z = d.Position.X // O, d.Position.Z // O
			local k = x * 4096 + z
			local q = o[k]
			if not q then
				q = { x = (x + 0.5) * O, z = (z + 0.5) * O, n = 0, ds = {}, an = {} }
				o[k] = q
			end
			q.ds[d], cua[d] = co, q
			q.n += 1
			local h = hang(co)
			if h and q.an[h] then
				dat(d, true)
			end
		end
	end
end
local function bot(d: Instance)
	local q = cua[d]
	if q then
		dat(d :: BasePart, false)
		cua[d], q.ds[d] = nil, nil
		q.n -= 1
		if q.n == 0 then
			o[q.x // O * 4096 + q.z // O] = nil
		end
	elseif den[d] then
		if tatDen[d] then
			(d :: Light).Enabled = true
		end
		den[d], tatDen[d] = nil, nil
	end
end

-- ẩn hiện theo chỗ máy quay. Mỗi khung chỉ đổi vài ô cho khỏi khựng
local function quet()
	local xa = M.MUC[V.muc].xa
	local c, dem = workspace.CurrentCamera.CFrame.Position, 0
	for _, q in o do
		local d = Vector2.new(c.X - q.x, c.Z - q.z).Magnitude
		local doi = nil
		for h, e in xa do
			local an = M.an(V.muc, e[1] - 0.01, d, q.an[h])
			if an ~= (q.an[h] or false) then
				q.an[h] = an
				doi = true
			end
		end
		if doi then
			for p, co in q.ds do
				local h = hang(co)
				dat(p, h ~= nil and q.an[h] == true)
			end
			dem += 1
			if dem % 10 == 0 then
				task.wait()
			end
		end
	end
end
-- chỉ giữ mấy đèn gần nhất
local function locDen()
	local toi, c = M.MUC[V.muc].den, workspace.CurrentCamera.CFrame.Position
	local ds = {}
	for d in den do
		local p = d.Parent
		local at = p and (p:IsA("BasePart") and p.Position or p:IsA("Attachment") and p.WorldPosition)
		if at and ((d :: Light).Enabled or tatDen[d]) then
			table.insert(ds, { d, (at - c).Magnitude })
		end
	end
	table.sort(ds, function(a, b) return a[2] < b[2] end)
	local n = 0
	for i, e in ds do
		local d = e[1]
		if i > toi then
			d.Enabled, tatDen[d] = false, true
			n += 1
		elseif tatDen[d] then
			d.Enabled, tatDen[d] = true, nil
		end
	end
	V.den = n
end

-- mưa, khói của script thời tiết: nó chỉ chỉnh Rate, ở đây chỉ chỉnh Enabled nên không giẫm nhau
local troi = {} -- [chùm hạt] = true: do đây tắt
local function locTroi()
	local m, kho, i = M.MUC[V.muc], workspace:FindFirstChild("ThoiTiet"), 0
	for _, e in kho and kho:GetDescendants() or {} do
		if e:IsA("ParticleEmitter") then
			local to = 0
			for _, k in e.Size.Keypoints do
				to = math.max(to, k.Value)
			end
			local an = to >= 8 and not m.khoi -- khói to phủ kín màn: thứ làm card yếu chậm nhất
			if e.EmissionDirection == Enum.NormalId.Bottom then
				i += 1
				an = not m.mua and i % 2 == 0
			end
			if an and e.Enabled then
				e.Enabled, troi[e] = false, true
			elseif not an and troi[e] then
				e.Enabled, troi[e] = true, nil
			end
		end
	end
end
local goc = nil
local function locSang()
	local m, dat_ = M.MUC[V.muc], workspace.Terrain
	local may, loe = dat_:FindFirstChildOfClass("Clouds"), Lighting:FindFirstChildOfClass("BloomEffect")
	goc = goc or { spec = Lighting.EnvironmentSpecularScale, nuoc = dat_.WaterReflectance }
	if may then
		may.Enabled = m.may
	end
	if loe then
		loe.Enabled = m.loe
	end
	Lighting.EnvironmentSpecularScale = m.guong and goc.spec or 0
	dat_.WaterReflectance = m.guong and goc.nuoc or 0
end

local function timMap(): Instance?
	return workspace:FindFirstChild("Map" .. (workspace:GetAttribute("MapSo") or 1))
end
local function tha() -- mức đẹp: trả lại hết, không theo dõi gì nữa
	for _, c in noi do
		c:Disconnect()
	end
	table.clear(noi)
	for p in cua do
		dat(p, false)
	end
	for d in tatDen do
		d.Enabled = true
	end
	table.clear(o)
	table.clear(cua)
	table.clear(den)
	table.clear(tatDen)
	map, V.den = nil, 0
end
local function theo()
	map = timMap()
	if not map then
		return
	end
	table.insert(noi, map.DescendantAdded:Connect(them))
	table.insert(noi, map.DescendantRemoving:Connect(bot))
	for i, d in map:GetDescendants() do
		them(d)
		if i % 2000 == 0 then
			RunService.Heartbeat:Wait()
			if not map then
				return
			end
		end
	end
end

local ban, luot = false, 0
function V.dat(muc: number)
	if V.muc == muc then
		return
	end
	V.muc = muc
	workspace:SetAttribute("MucHinh", muc)
	for _, q in o do
		table.clear(q.an) -- hạng đổi theo mức, xét lại từ đầu
		for p in q.ds do
			dat(p, false)
		end
	end
	if muc == 3 then
		tha()
	end
	locSang()
	locTroi()
	luot += 1
end

-- số hạt phun một phát, Fx gọi
function V.hat(n: number): number
	return M.hat(V.muc, n)
end

local function chon() -- người chơi chọn gì: 0 = tự động
	local v = CaiDat.to.doHoa
	if v > 0 then
		auto = nil
		V.dat(v)
	elseif not auto then
		auto = M.moi(V.dauVao)
		V.dat(V.dauVao)
	end
end

function V.start()
	local ok, chat = pcall(function()
		return UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value
	end)
	V.dauVao = M.dau(UserInputService.TouchEnabled and not UserInputService.MouseEnabled, ok and chat or 0)
	CaiDat.listen(function(key)
		if key == "doHoa" then
			chon()
		end
	end)
	chon()
	-- đếm khung mỗi giây. Đang mở cửa sổ khác thì Roblox tự giảm khung, đừng tưởng là máy yếu
	local nhin, n, t = true, 0, os.clock()
	UserInputService.WindowFocused:Connect(function() nhin = true end)
	UserInputService.WindowFocusReleased:Connect(function() nhin = false end)
	local studio = RunService:IsStudio() -- Studio chạy ẩn chỉ 15 khung, không tính (bài thử đặt MucHinhThu để bật)
	RunService.RenderStepped:Connect(function()
		n += 1
		local now = os.clock()
		if now - t >= 1 then
			local khung = n / (now - t)
			n, t = 0, now
			if auto and nhin and game:IsLoaded() and (not studio or workspace:GetAttribute("MucHinhThu")) then
				local to = M.giay(auto, khung)
				if to then
					V.dat(to)
				end
			end
		end
	end)
	task.spawn(function()
		while true do
			if V.muc < 3 and not ban then
				ban = true
				if not map or not map.Parent then
					tha()
					theo()
				end
				quet()
				luot += 1
				if luot % 3 == 0 then
					locDen()
					locTroi()
				end
				ban = false
			end
			task.wait(0.25)
		end
	end)
end

return V
