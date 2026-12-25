-- CHỈ có trong place test chayMo (tools/autotest.ps1 nạp): tay mắt phía client cho bài test hầm mộ, lò rèn.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local me = game:GetService("Players").LocalPlayer
local rf = ReplicatedStorage:WaitForChild("ThuMo", 60)
local net = ReplicatedStorage:WaitForChild("Mang"):WaitForChild("DoCap")
local client = me:WaitForChild("PlayerScripts"):WaitForChild("Client")
local U, Hud, Fog, Am = require(client:WaitForChild("BagUi")), require(client.Hud), require(client.FogView), require(client.AmThanh)
local Lang = require(ReplicatedStorage.Shared.Lang)

local tins, fxs = {}, {}
net.OnClientEvent:Connect(function(name, a, ...)
	if name == "tin" then
		table.insert(tins, { a, ... })
	elseif name == "fx" then
		table.insert(fxs, a.kind)
	elseif name == "ren" then
		table.insert(tins, { "ren", a.id, a.tier })
	end
end)

-- hầm, lò nằm trong workspace.DiaDiem, còn lại trong DoTranDau
local function find(name)
	return workspace.DiaDiem:FindFirstChild(name) or workspace.DoTranDau:FindFirstChild(name)
end

local cmd = {}
-- các dòng báo nhận được từ lần hỏi trước
function cmd.tins()
	local out, fx = tins, fxs
	tins, fxs = {}, {}
	return out, fx
end
function cmd.fire(...)
	net:FireServer(...)
end
-- hack: nhảy cóc tới chỗ đó, gửi lệnh (hoặc bấm lời nhắc của món name) rồi về, trong nháy mắt
function cmd.snatch(at, frames, name, ...)
	local root = game:GetService("Players").LocalPlayer.Character.HumanoidRootPart
	local home = root.CFrame
	root.CFrame = CFrame.new(at)
	for _ = 1, frames do game:GetService("RunService").Heartbeat:Wait() end
	if name then
		local pr = find(name):FindFirstChildWhichIsA("ProximityPrompt", true)
		pr.MaxActivationDistance, pr.HoldDuration = 1e5, 0
		pr:InputHoldBegin()
		task.wait(0.1)
		pr:InputHoldEnd()
	else
		net:FireServer(...)
	end
	root.CFrame = home
end
function cmd.fires(times, ...) -- bấm liên tục trong 1 khung hình
	for _ = 1, times do net:FireServer(...) end
end
function cmd.showing()
	return U.showing()
end
function cmd.click(name) -- chữ trên nút, nút có bấm được không
	local b = Hud.root:FindFirstChild(name, true)
	return b and b.Text, b and b.AutoButtonColor
end
function cmd.prompt(name)
	local m = find(name)
	local pr = m and m:FindFirstChildWhichIsA("ProximityPrompt", true)
	return pr and pr.ActionText, pr and pr.ObjectText, pr and pr.Enabled
end
function cmd.tomb(name)
	local h = find(name).Hinh
	return h:FindFirstChild("Xich") ~= nil, h.CanhTrai:GetPivot().Position.Y, h:FindFirstChild("ChanCua") ~= nil
end
function cmd.chest(name)
	local m = find(name)
	return m:FindFirstChild("ChiaXoay") ~= nil, m:FindFirstChild("CotSang") ~= nil
end
function cmd.marks()
	local n = { ham = 0, lo = 0 }
	for _, f in Fog.info().map:GetChildren() do
		local k = f.Name:match("^Dau_(.+)$")
		if k then n[k] += 1 end
	end
	return n
end
-- mở bảng này với dữ liệu giả dài nhất ở cỡ màn w x h, trả về chỗ hỏng
function cmd.phone(name, w, h, code)
	local was, touch, bad, seen = Lang.code, Hud.touch, {}, 0
	Hud.setLang(code)
	Hud.touch = true
	Hud.root.Size = UDim2.fromOffset(w, h)
	task.wait(0.1)
	Hud.layout(w, h)
	U.demo(name)
	task.wait(0.2)
	local boxes = {}
	for _, d in Hud.root["Bang_" .. name]:GetDescendants() do
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			local at, size = d.AbsolutePosition - Hud.root.AbsolutePosition, d.AbsoluteSize
			seen += 1
			local roll = d:FindFirstAncestorWhichIsA("ScrollingFrame") -- ô cuộn được thì thò xuống dưới là bình thường
			if not roll and (at.X < -1 or at.Y < -1 or at.X + size.X > w + 1 or at.Y + size.Y > h + 1) then table.insert(bad, d.Text .. " ra ngoài màn") end
			if d.Text ~= "" and not d.TextFits then table.insert(bad, "chữ tràn: " .. d.Text) end
			if d:IsA("TextButton") and math.min(size.X, size.Y) < 43.5 then table.insert(bad, d.Name .. " nhỏ") end
			for _, o in boxes do
				if o[3].Text ~= "" and d.Text ~= "" and at.X < o[1].X + o[2].X - 1 and o[1].X < at.X + size.X - 1 and at.Y < o[1].Y + o[2].Y - 1 and o[1].Y < at.Y + size.Y - 1 then
					table.insert(bad, d.Text .. " đè " .. o[3].Text)
				end
			end
			table.insert(boxes, { at, size, d })
		end
	end
	local num = Hud.root["Bang_" .. name]:FindFirstChild("DoDem", true)
	U.close()
	Hud.touch = touch
	Hud.setLang(was)
	Hud.root.Size = UDim2.fromScale(1, 1)
	return table.concat(bad, "; "), seen, num and num.Text
end
-- mọi dòng báo mới có nằm vừa 1 dòng ở góc màn không
function cmd.toasts(w, h, code)
	local was, bad = Lang.code, {}
	Hud.setLang(code)
	Hud.root.Size = UDim2.fromOffset(w, h)
	task.wait(0.1)
	for key, t in require(ReplicatedStorage.Shared.Chu.DiaDiem) do
		if key:sub(1, 3) == "TB_" or key:sub(1, 3) == "DD_" and key:sub(1, 5) ~= "DD_BD" and key ~= "DD_DO" and key ~= "DD_DA" then
			local text = key == "TB_REN" and Lang.get(key, Lang.get("VK_GiaoDai"), Lang.get("BAC_4")) or (t[code]:gsub("%%d", "55"))
			U.toast(text)
			task.wait()
			for _, l in Hud.root.TinNho:GetChildren() do
				if l:IsA("TextLabel") and l.Text == text and not l.TextFits then table.insert(bad, text) end
			end
		end
	end
	Hud.setLang(was)
	Hud.root.Size = UDim2.fromScale(1, 1)
	return table.concat(bad, "; ")
end
-- bấm lời nhắc của món tên đó
function cmd.press(name)
	local m = find(name)
	local pr = m and m:FindFirstChildWhichIsA("ProximityPrompt", true)
	if not pr or not pr.Enabled then return false end
	pr:InputHoldBegin()
	task.wait(pr.HoldDuration + 0.25)
	pr:InputHoldEnd()
	return true
end
-- bản đồ mở to: chú thích có tràn không
function cmd.legend(w, h, code)
	local was, bad = Lang.code, {}
	Hud.setLang(code)
	Hud.root.Size = UDim2.fromOffset(w, h)
	task.wait(0.1)
	Fog.toggleMap()
	task.wait(0.2)
	local map = Fog.info().map
	for _, d in map:GetDescendants() do
		if d:IsA("TextLabel") then
			if not d.TextFits then table.insert(bad, "tràn: " .. d.Text) end
			local at = d.AbsolutePosition - map.AbsolutePosition
			if at.Y < 0 or at.Y + d.AbsoluteSize.Y > map.AbsoluteSize.Y + 1 then table.insert(bad, "ra ngoài: " .. d.Text) end
		end
	end
	Fog.toggleMap()
	Hud.setLang(was)
	Hud.root.Size = UDim2.fromScale(1, 1)
	return table.concat(bad, "; ")
end
function cmd.map()
	Fog.toggleMap()
end
-- tải, nghe thử từng tiếng: độ to gốc lúc âm lượng 1
function cmd.sounds()
	local out = {}
	local group = game:GetService("SoundService")
	for _, s in ReplicatedStorage.DoHoa.DiaDiem.Tieng:GetDescendants() do
		if s:IsA("Sound") then
			local k = s:Clone()
			k.Volume, k.PlaybackSpeed, k.SoundGroup, k.Name, k.Parent = 1, 1, nil, "ThuTieng", group
			local t0 = os.clock()
			while not k.IsLoaded and os.clock() - t0 < 12 do task.wait(0.1) end
			local loud = 0
			for _ = 1, 2 do
				k.TimePosition = 0
				k:Play()
				t0 = os.clock()
				while os.clock() - t0 < math.min(3, k.TimeLength + 0.2) do
					loud = math.max(loud, k.PlaybackLoudness)
					task.wait()
				end
			end
			table.insert(out, { name = s:GetFullName():match("Tieng%.(.+)$"), id = s.SoundId, ok = k.IsLoaded, len = k.TimeLength, loud = loud, vol = s.Volume })
			k:Destroy()
		end
	end
	return out
end
-- 4 tên tiếng có trong máy phát chưa
function cmd.kits()
	local bad = {}
	for _, n in { "MoHam", "LoRen", "NhatChia", "NhatDa" } do
		if not Am.play(n) then table.insert(bad, n) end
	end
	return table.concat(bad, ", ")
end
function cmd.look(from, to)
	local cam = workspace.CurrentCamera
	local RunService = game:GetService("RunService")
	RunService:UnbindFromRenderStep("NhinMo")
	if from then
		RunService:BindToRenderStep("NhinMo", Enum.RenderPriority.Camera.Value + 9, function() cam.CFrame = CFrame.lookAt(from, to) end)
	end
end

rf.OnClientInvoke = function(name, ...)
	return cmd[name](...)
end
