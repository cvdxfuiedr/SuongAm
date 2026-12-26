-- CHỈ có trong place test tranKho (tools/autotest.ps1 nạp): tay mắt phía client cho bài test độ khó.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local me = game:GetService("Players").LocalPlayer
local rf = ReplicatedStorage:WaitForChild("ThuKho", 60)
local net = ReplicatedStorage:WaitForChild("Mang"):WaitForChild("Sanh")
local client = me:WaitForChild("PlayerScripts"):WaitForChild("Client")
local U, Hud, Sanh, Boss = require(client:WaitForChild("BagUi")), require(client.Hud), require(client.SanhView), require(client.BossView)
local Lang = require(ReplicatedStorage.Shared.Lang)
local DoKho = require(ReplicatedStorage.Shared.DoKhoLogic)

-- mọi dòng báo nhỏ đã hiện
local said = {}
local toast = U.toast
U.toast = function(text, ...)
	said[text] = true
	return toast(text, ...)
end

local function shown(d: Instance?): boolean
	while d and d ~= Hud.root do
		if d:IsA("GuiObject") and not d.Visible then
			return false
		end
		d = d.Parent
	end
	return true
end

local cmd = {}
function cmd.xin(v)
	net:FireServer("bac", v)
end
function cmd.nhan()
	local l = Sanh.debug().tier
	return { visible = shown(l), text = l.Text }
end
function cmd.daBao(key, ...)
	return said[Lang.get(key, ...)] == true
end
function cmd.pha()
	return Boss.cfg.PHASE_AT[1]
end
-- đổi cỡ khung như màn điện thoại, không có w = trả lại như cũ
local old = nil
local function size(w, h, code)
	old = old or { Hud.touch, Lang.code }
	Hud.touch = w ~= nil or old[1]
	Hud.setLang(code or old[2])
	Hud.root.Size = w and UDim2.fromOffset(w, h) or UDim2.fromScale(1, 1)
	task.wait(0.1)
	Hud.layout(w or Hud.root.AbsoluteSize.X, h or Hud.root.AbsoluteSize.Y)
	if not w then
		old = nil
	end
end
-- mở bảng bia đá, xem một bậc. Không có bac = đóng
function cmd.bang(bac, w, h, code)
	if bac then
		if w or code then
			size(w, h, code)
		end
		U.open("bia")
		task.wait(0.2)
		Sanh.viewKho(bac)
	else
		Sanh.viewKho(nil)
		U.close()
		size()
	end
end
-- bảng thật có nút bậc này đang bấm được thì gửi đúng tin nút đó gửi (Roblox không cho script bấm nút giả)
function cmd.bam(bac)
	U.open("bia")
	task.wait(0.3)
	local b = Hud.root:FindFirstChild("Bac" .. bac, true)
	local ok = b ~= nil and shown(b) and b.TextTransparency == 0
	U.close()
	if ok then
		net:FireServer("bac", bac)
	end
	return ok
end
-- đo bảng bia đá từng bậc ở một cỡ màn, kèm nhãn bậc và dòng báo
function cmd.do_(w, h, code)
	local bad = {}
	size(w, h, code)
	local function scan(where)
		for _, d in Hud.root:GetDescendants() do
			if not (d:IsA("GuiObject") and shown(d)) or d.AbsoluteSize.X == 0 or d:FindFirstAncestor("VienSuong") or d.Name == "VienSuong" then
				continue
			end
			if d:IsA("GuiButton") and math.min(d.AbsoluteSize.X, d.AbsoluteSize.Y) < 43.5 then
				table.insert(bad, where .. d.Name .. " nhỏ")
			end
			if (d:IsA("TextButton") or d:IsA("TextLabel")) and d.Text ~= "" and d.TextTransparency < 1 and not d.TextFits and d.TextTruncate == Enum.TextTruncate.None then
				table.insert(bad, where .. "chữ tràn: " .. d.Text)
			end
			local at, r = d.AbsolutePosition - Hud.root.AbsolutePosition, d.AbsoluteSize
			if d:FindFirstAncestorWhichIsA("ScrollingFrame") == nil and (at.X < -1 or at.Y < -1 or at.X + r.X > w + 1 or at.Y + r.Y > h + 1) and d.Name:match("^Bac") then
				table.insert(bad, where .. d.Name .. " ra ngoài màn")
			end
		end
	end
	U.demo("bia")
	for bac = 0, DoKho.MAX do
		Sanh.viewKho(bac)
		task.wait(0.1)
		scan(("bậc %d: "):format(bac))
	end
	Sanh.viewKho(nil)
	U.close()
	-- nhãn bậc trong trận không đè chữ nào cạnh nó, dòng báo luật vừa khung
	Sanh.demo("lobby")
	task.wait(0.3)
	local tag = Sanh.debug().tier
	if not shown(tag) then
		table.insert(bad, "không thấy nhãn bậc")
	end
	for _, d in tag.Parent:GetChildren() do
		if d ~= tag and d:IsA("TextLabel") and shown(d) and d.Text ~= "" then
			local left = d.AbsolutePosition.X + (d.TextXAlignment == Enum.TextXAlignment.Left and 0 or (d.AbsoluteSize.X - d.TextBounds.X) / 2)
			local a, b, sb = tag.AbsolutePosition + Vector2.new(tag.AbsoluteSize.X - tag.TextBounds.X, 0), Vector2.new(left, d.AbsolutePosition.Y + (d.AbsoluteSize.Y - d.TextBounds.Y) / 2), d.TextBounds
			if a.X < b.X + sb.X - 1 and b.X < a.X + tag.TextBounds.X - 1 and a.Y < b.Y + sb.Y - 1 and b.Y < a.Y + tag.AbsoluteSize.Y - 1 then
				table.insert(bad, "nhãn bậc đè " .. d.Name .. " '" .. d.Text .. "'")
			end
		end
	end
	Sanh.demo(nil)
	for i, luat in DoKho.LUAT do
		toast(Lang.get("TB_KHO", i))
		toast(Lang.get("KHO_LUAT_" .. luat))
		task.wait(0.15)
		scan("dòng báo: ")
	end
	size()
	return table.concat(bad, "; ")
end

rf.OnClientInvoke = function(name, ...)
	return cmd[name == "do" and "do_" or name](...)
end
