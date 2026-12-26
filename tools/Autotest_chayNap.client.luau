-- CHỈ có trong place test chayNap: đếm khối máy khách đang giữ theo nhóm, ghi từng khung chậm và số khối tới trong khung đó
local RunService = game:GetService("RunService")
local me = game:GetService("Players").LocalPlayer
local rf = game:GetService("ReplicatedStorage"):WaitForChild("ThuNap", 60)
local phase, added, slow, frames, worst = "mở máy", 0, {}, 0, 0
workspace.DescendantAdded:Connect(function(d)
	if d:IsA("BasePart") then added += 1 end
end)
RunService.RenderStepped:Connect(function(dt)
	frames += 1
	worst = math.max(worst, dt)
	if dt > 0.1 then table.insert(slow, ("%s %.0f ms, %d khối tới"):format(phase, dt * 1000, added)) end
	added = 0
end)
local function flat(v) return Vector3.new(v.X, 0, v.Z) end
local cmd = {}
function cmd.phase(name: string)
	phase, frames, worst = name, 0, 0
	local s = slow
	slow = {}
	return s
end
local heavy, undo = {}, {}
local function wrap()
for _, m in me:WaitForChild("PlayerScripts"):GetDescendants() do
	if m:IsA("ModuleScript") and not m:FindFirstAncestor("PlayerModule") and m.Name ~= "PlayerModule" and not m.Name:match("^AutoTest") then
		local ok, mod = pcall(require, m)
		for name, fn in ok and type(mod) == "table" and not table.isfrozen(mod) and mod or {} do
			if type(fn) == "function" then
				table.insert(undo, function() mod[name] = fn end)
				mod[name] = function(...)
					local t0 = os.clock()
					local out = table.pack(fn(...))
					local ms = (os.clock() - t0) * 1000
					if ms > 15 then table.insert(heavy, ("%s: %s.%s %.0f"):format(phase, m.Name, name, ms)) end
					return table.unpack(out, 1, out.n)
				end
			end
		end
	end
end
end
function cmd.wrap() wrap() end
function cmd.heavy() for _, f in undo do f() end table.clear(undo) return heavy end
function cmd.count()
	local n, by = 0, {}
	for _, d in workspace:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
			local top = d
			while top.Parent ~= workspace and not (top.Parent and top.Parent.Parent == workspace and top.Parent.Name == "BanDo") and not (top.Parent and top.Parent.Name == "Hinh" and top.Parent.Parent and top.Parent.Parent.Name == "BanDo") do top = top.Parent end
			local k = top.Name:gsub("_?%d+$", "")
			by[k] = (by[k] or 0) + 1
		end
	end
	local out = {}
	for k, v in by do table.insert(out, { k, v }) end
	table.sort(out, function(a, b) return a[2] > b[2] end)
	local s = {}
	for i = 1, math.min(#out, 14) do table.insert(s, out[i][1] .. " " .. out[i][2]) end
	return { n = n, by = table.concat(s, ", "), frames = frames, worst = worst }
end
function cmd.run(list, secs: number)
	require(me:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetControls():Disable()
	local hum, r = me.Character.Humanoid, me.Character.HumanoidRootPart
	local t0, most = os.clock(), 0
	for _, w in list do
		local since, last = os.clock(), r.Position
		while flat(w - r.Position).Magnitude > 4 and os.clock() - t0 < secs do
			if (r.Position - last).Magnitude > 3 then since, last = os.clock(), r.Position end
			if os.clock() - since > 0.5 then hum.Jump = true end
			if os.clock() - since > 4 then break end
			hum:Move(flat(w - r.Position).Unit)
			RunService.Heartbeat:Wait()
		end
	end
	hum:Move(Vector3.zero)
	return os.clock() - t0
end
-- sảnh: hình đã tới chưa, chữ có đủ không, có rơi khỏi sàn không
function cmd.lobby()
	local n, bad = 0, {}
	local s = workspace:FindFirstChild("Sanh")
	for _, d in s and s:GetDescendants() or {} do if d:IsA("BasePart") then n += 1 end end
	for _, name in { "NeoLoKinh", "NeoBiaDa", "NeoTuAo" } do
		local pr = workspace:FindFirstChild(name) and workspace[name]:FindFirstChild("ProximityPrompt")
		if not pr or pr.ObjectText == "" then table.insert(bad, name .. " thiếu chữ") end
	end
	local signs = 0
	for _, d in workspace:GetChildren() do
		local t = d.Name == "Bien" and d:FindFirstChildWhichIsA("TextLabel", true)
		if t and t.Text ~= "" then signs += 1 end
	end
	local bia = s and s:FindFirstChild("ChuBia", true)
	if s and s:FindFirstChild("MatBia", true) and not (bia and bia:FindFirstChildWhichIsA("TextLabel").Text ~= "") then table.insert(bad, "bia đá thiếu chữ") end
	return { n = n, signs = signs, bad = table.concat(bad, ", "), y = me.Character.HumanoidRootPart.Position.Y }
end
rf.OnClientInvoke = function(name, ...) return cmd[name](...) end
