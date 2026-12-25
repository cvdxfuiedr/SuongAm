-- CHỈ có trong place test chayNang (tools/autotest.ps1 nạp): đếm phía máy khách. Đếm tin và cỡ gói theo từng kênh, khối tạo / hủy,
-- thời gian hàm vẽ mỗi khung, bộ nhớ Lua.
local RunService = game:GetService("RunService")
local net = game:GetService("ReplicatedStorage"):WaitForChild("Mang")
local rf = game:GetService("ReplicatedStorage"):WaitForChild("DoTai", 60)

local function size(v: any): number -- áng chừng số byte trên đường truyền
	local t = typeof(v)
	if t == "number" then
		return 9
	elseif t == "string" then
		return #v + 2
	elseif t == "boolean" or t == "nil" then
		return 1
	elseif t == "buffer" then
		return buffer.len(v) + 3
	elseif t == "table" then
		local n = 2
		for k, x in v do
			n += size(x) + (type(k) == "string" and #k + 2 or 0)
		end
		return n
	end
	return 13
end

local tin, frames = {}, {}
local born, gone, again = {}, 0, 0 -- again: khối cũ lấy từ kho gắn lại, không phải tạo mới
local seen = setmetatable({}, { __mode = "k" })
local on = false
for _, r in net:GetChildren() do
	if r:IsA("RemoteEvent") or r:IsA("UnreliableRemoteEvent") then
		r.OnClientEvent:Connect(function(...)
			if not on then
				return
			end
			local first = ...
			local name = r.Name .. (type(first) == "string" and ":" .. first or "")
			local e = tin[name] or { 0, 0 }
			tin[name] = e
			e[1] += 1
			for i = 1, select("#", ...) do
				e[2] += size((select(i, ...)))
			end
		end)
	end
end
for _, d in workspace:GetDescendants() do
	seen[d] = true
end
workspace.DescendantAdded:Connect(function(d)
	local old = seen[d]
	seen[d] = true
	if on and old then
		again += 1
	elseif on then
		local top = d
		while top.Parent and top.Parent ~= workspace do
			top = top.Parent
		end
		born[top.Name] = (born[top.Name] or 0) + 1
	end
end)
workspace.DescendantRemoving:Connect(function()
	gone += on and 1 or 0
end)
-- so ngay trong cùng một lần chạy: cứ 1 giây tắt, 1 giây bật cách "diễn thưa quái ngoài khung nhìn"
local ab = {}
local function abStep(V, old, ...)
	local side = os.clock() % 2 < 1 and "tat" or "bat"
	V.unseen = side == "tat" and math.huge or 30
	local t = os.clock()
	old(...)
	local e = ab[side] or { 0, 0, 0 }
	ab[side] = e
	e[1] += 1
	e[2] += os.clock() - t
	e[3] += V.moved
end
-- bọc hàm step của từng phần để biết phần nào tốn (module dùng chung với Main.client nên bọc là ăn)
local spent = {}
for _, m in script.Parent:GetDescendants() do
	if m:IsA("ModuleScript") and m.Name:find("View$") then
		local ok, V = pcall(require, m)
		if ok and type(V) == "table" and type(V.step) == "function" then
			local old = V.step
			V.step = function(...)
				local t = os.clock()
				if m.Name == "MobView" and V.unseen then
					abStep(V, old, ...)
				else
					old(...)
				end
				spent[m.Name] = (spent[m.Name] or 0) + os.clock() - t
			end
		end
	end
end
-- kẹp trước và sau SuongAmLuat
local t0 = 0
RunService:BindToRenderStep("DoTruoc", Enum.RenderPriority.Character.Value - 2, function()
	t0 = os.clock()
end)
RunService:BindToRenderStep("DoSau", Enum.RenderPriority.Character.Value, function(dt)
	if on then
		table.insert(frames, { os.clock() - t0, dt })
	end
end)

local cmd = {}
function cmd.start()
	tin, frames, born, gone, again, spent, ab, on = {}, {}, {}, 0, 0, {}, {}, true
end
function cmd.stop()
	on = false
	local sum, all = 0, {}
	for _, f in frames do
		sum += f[1]
		table.insert(all, f[1])
	end
	table.sort(all)
	return {
		tin = tin, born = born, gone = gone, again = again, spent = spent, ab = ab, n = #all,
		avg = sum / math.max(1, #all) * 1000, p95 = (all[math.ceil(#all * 0.95)] or 0) * 1000, max = (all[#all] or 0) * 1000,
	}
end
function cmd.count()
	local parts, all, gui = 0, 0, 0
	for _, d in workspace:GetDescendants() do
		all += 1
		parts += d:IsA("BasePart") and 1 or 0
	end
	for _ in game:GetService("Players").LocalPlayer.PlayerGui:GetDescendants() do
		gui += 1
	end
	return { parts = parts, all = all, gui = gui, lua = gcinfo() }
end
rf.OnClientInvoke = function(name)
	return cmd[name]()
end
