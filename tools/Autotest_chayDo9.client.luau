-- CHỈ có trong place test chayDo9 (tools/autotest.ps1 nạp): tay mắt phía client cho bài đồ đạc trên map lớn, đồ dùng, lái buôn.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local me = game:GetService("Players").LocalPlayer
local rf = ReplicatedStorage:WaitForChild("ThuDo9", 60)
local net = ReplicatedStorage:WaitForChild("Mang"):WaitForChild("DoCap")
local client = me:WaitForChild("PlayerScripts"):WaitForChild("Client")
local U, Hud, Dung, RunView = require(client:WaitForChild("BagUi")), require(client.Hud), require(client.DoDungView), require(client.RunView)
local Lang = require(ReplicatedStorage.Shared.Lang)

local tins, fxs = {}, {}
net.OnClientEvent:Connect(function(name, a, ...)
	if name == "tin" then
		table.insert(tins, a)
	elseif name == "fx" then
		table.insert(fxs, a.kind .. (a.what and ":" .. a.what or ""))
	elseif name == "da dung" then
		table.insert(tins, "da dung " .. a)
	end
end)
local function find(name)
	return workspace.DiaDiem.KhamPha:FindFirstChild(name) or workspace.DiaDiem:FindFirstChild(name) or workspace.DoTranDau:FindFirstChild(name)
end
local cmd = {}
function cmd.tins()
	local out, fx = tins, fxs
	tins, fxs = {}, {}
	return out, fx
end
function cmd.fire(...) net:FireServer(...) end
function cmd.fires(times, ...) for _ = 1, times do net:FireServer(...) end end
function cmd.showing() return U.showing() end
function cmd.close() U.close() end
function cmd.see(name) -- món này máy mình thấy chưa, có hình thật không, lời nhắc ghi gì
	local m = find(name)
	if not m then return nil end
	local n = 0
	for _, d in m:GetDescendants() do if d:IsA("BasePart") and d.Transparency < 1 then n += 1 end end
	local pr = m:FindFirstChildWhichIsA("ProximityPrompt", true)
	return { parts = n, text = pr and pr.ActionText, sub = pr and pr.ObjectText, on = pr and pr.Enabled }
end
function cmd.floor(at) -- máy mình đã nạp nền dưới chỗ này chưa. Trả về số giây phải chờ
	local t0, look = os.clock(), RaycastParams.new()
	look.FilterDescendantsInstances = { game:GetService("Players").LocalPlayer.Character } -- không thì tia chạm tay, chân mình
	look.RespectCanCollide = true
	while os.clock() - t0 < 15 do
		if workspace:Raycast(at, Vector3.new(0, -7, 0), look) then return os.clock() - t0 end
		task.wait(0.1)
	end
	return nil
end
function cmd.press(name)
	local m = find(name)
	local pr = m and m:FindFirstChildWhichIsA("ProximityPrompt", true)
	if not pr or not pr.Enabled then return false end
	pr:InputHoldBegin()
	task.wait(pr.HoldDuration + 0.25)
	pr:InputHoldEnd()
	return true
end
-- quay máy nhìn về chỗ này (đồ ném đi theo hướng máy quay)
function cmd.look(at)
	RunService:UnbindFromRenderStep("NhinDo9")
	if at then
		RunService:BindToRenderStep("NhinDo9", Enum.RenderPriority.Camera.Value + 9, function()
			local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
			if root then
				local eye = root.Position + Vector3.new(0, 5, 0) - ((at - root.Position) * Vector3.new(1, 0, 1)).Unit * 12
				workspace.CurrentCamera.CFrame = CFrame.lookAt(eye, at)
			end
		end)
	end
end
function cmd.use(i) Dung.debug().press(i) end
function cmd.bar() -- thanh đồ dùng đang hiện gì
	local d, out = Dung.debug(), {}
	for i, b in d.slots do out[i] = b.Visible and b:FindFirstChild("So") and b.So.Text or "-" end
	local buffs = {}
	for _, t in d.buffs:GetChildren() do table.insert(buffs, t.Name) end
	return table.concat(out, " "), table.concat(buffs, " "), d.use.Visible, d.swap.Visible, d.current()
end
function cmd.click(name)
	local b = Hud.root:FindFirstChild(name, true)
	return b and b.Text, b and b.AutoButtonColor
end
local function squeeze(w, h, code, fn)
	local was, touch = Lang.code, Hud.touch
	Hud.setLang(code)
	Hud.touch = true
	Hud.root.Size = UDim2.fromOffset(w, h)
	task.wait(0.1)
	Hud.layout(w, h)
	local a, b = fn()
	Hud.touch = touch
	Hud.setLang(was)
	Hud.root.Size = UDim2.fromScale(1, 1)
	return a, b
end
-- mở bảng với dữ liệu giả dài nhất ở cỡ màn w x h, trả về chỗ hỏng
function cmd.phone(name, w, h, code, options)
	return squeeze(w, h, code, function()
		local bad, seen, boxes = {}, 0, {}
		if options then
			U.open(name, { id = 99, kind = name, tua = options.tua, options = options.list }, true)
		else
			U.demo(name)
		end
		task.wait(0.25)
		local panel = Hud.root:FindFirstChild("Bang_" .. name)
		if not panel then return "không mở được bảng", 0 end
		for _, d in panel:GetDescendants() do
			if d:IsA("TextLabel") or d:IsA("TextButton") then
				local at, size = d.AbsolutePosition - Hud.root.AbsolutePosition, d.AbsoluteSize
				seen += 1
				if not d:FindFirstAncestorWhichIsA("ScrollingFrame") and (at.X < -1 or at.Y < -1 or at.X + size.X > w + 1 or at.Y + size.Y > h + 1) then table.insert(bad, d.Name .. " '" .. d.Text .. "' ra ngoài màn") end
				if d.Text ~= "" and not d.TextFits then table.insert(bad, "chữ tràn: " .. d.Text) end
				if d:IsA("TextButton") and math.min(size.X, size.Y) < 43.5 then table.insert(bad, d.Name .. " nhỏ") end
				for _, o in boxes do
					if o[3]:FindFirstAncestorWhichIsA("ScrollingFrame") ~= d:FindFirstAncestorWhichIsA("ScrollingFrame") then continue end -- phần cuộn được thì bị cắt ở mép khung
					if o[3].Text ~= "" and d.Text ~= "" and not d:IsDescendantOf(o[3]) and at.X < o[1].X + o[2].X - 1 and o[1].X < at.X + size.X - 1 and at.Y < o[1].Y + o[2].Y - 1 and o[1].Y < at.Y + size.Y - 1 then
						table.insert(bad, d.Text .. " đè " .. o[3].Text)
					end
				end
				table.insert(boxes, { at, size, d })
			end
		end
		U.close()
		return table.concat(bad, "; "), seen
	end)
end
-- nút đồ dùng trên điện thoại: hiện, đủ to, không đè nút, chữ khác đang hiện
function cmd.buttons(w, h, code)
	return squeeze(w, h, code, function()
		task.wait(0.35)
		local d, bad = Dung.debug(), {}
		for _, b in { d.use, d.swap } do
			if not b.Visible then table.insert(bad, b.Name .. " không hiện") continue end
			local at, size = b.AbsolutePosition - Hud.root.AbsolutePosition, b.AbsoluteSize
			if math.min(size.X, size.Y) < 43.5 then table.insert(bad, b.Name .. " nhỏ") end
			if at.X < 0 or at.Y < 0 or at.X + size.X > w or at.Y + size.Y > h then table.insert(bad, b.Name .. " ra ngoài") end
			if b.Text ~= "" and not b.TextFits then table.insert(bad, b.Name .. " chữ tràn") end
			for _, o in Hud.root:GetDescendants() do
				if o:IsA("TextButton") and o ~= b and o.Visible and o.Parent == Hud.root then
					local p, s = o.AbsolutePosition - Hud.root.AbsolutePosition, o.AbsoluteSize
					if at.X < p.X + s.X - 1 and p.X < at.X + size.X - 1 and at.Y < p.Y + s.Y - 1 and p.Y < at.Y + size.Y - 1 then table.insert(bad, b.Name .. " đè " .. o.Name) end
				end
			end
		end
		return table.concat(bad, "; "), ("%s %s"):format(tostring(d.use.Size), tostring(d.swap.Position))
	end)
end
-- mọi dòng báo mới có nằm vừa 1 dòng ở góc màn không
function cmd.toasts(w, h, code)
	return squeeze(w, h, code, function()
		local bad = {}
		for _, part in { "DoDung", "DiaDiem9" } do
			for key, t in require(ReplicatedStorage.Shared.Chu[part]) do
				if key:sub(1, 3) == "D9_" and not key:find("CHON") or part == "DoDung" and t.vi:find("%%s") == nil and key:sub(1, 3) == "DU_" then
					local text = t[code]:gsub("%%d", "55")
					U.toast(text)
					task.wait()
					for _, l in Hud.root.TinNho:GetChildren() do
						if l:IsA("TextLabel") and l.Text == text and not l.TextFits then table.insert(bad, text) end
					end
				end
			end
		end
		return table.concat(bad, "; ")
	end)
end
function cmd.stage() return RunView.stage end
rf.OnClientInvoke = function(name, ...)
	return cmd[name](...)
end
