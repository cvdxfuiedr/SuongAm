-- CHỈ có trong place test tranNgan (tools/autotest.ps1 nạp): tay mắt phía client cho bài test trận ngắn.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local me = game:GetService("Players").LocalPlayer
local rf = ReplicatedStorage:WaitForChild("ThuNgan", 60)
local net = ReplicatedStorage:WaitForChild("Mang"):WaitForChild("ChonTran")
local client = me:WaitForChild("PlayerScripts"):WaitForChild("Client")
local U, Hud, Tran, RunView = require(client:WaitForChild("BagUi")), require(client.Hud), require(client.TranView), require(client.RunView)
local Lang = require(ReplicatedStorage.Shared.Lang)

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
	task.wait(0.25)
end
local cmd = {}
function cmd.xin(v)
	net:FireServer(v)
end
function cmd.hien()
	return shown(Tran.debug().bar)
end
function cmd.bao(key)
	return said[Lang.get(key)] == true
end
function cmd.co(w, h, code)
	size(w, h, code)
end
-- hai nút vừa màn, đủ to để bấm, chữ không tràn, không đè lên thứ gì đang hiện ở sảnh
function cmd.do_(w, h, code)
	size(w, h, code)
	local bad, v, goc = {}, Tran.debug(), Hud.root.AbsolutePosition
	for _, b in { v.du, v.ngan } do
		local at, r = b.AbsolutePosition - goc, b.AbsoluteSize
		if math.min(r.X, r.Y) < 43.5 then table.insert(bad, b.Name .. " nhỏ") end
		if not b.TextFits or b.Text == "" then table.insert(bad, b.Name .. " chữ tràn") end
		if at.X < 0 or at.Y < 0 or at.X + r.X > w or at.Y + r.Y > h then table.insert(bad, b.Name .. " ra ngoài") end
		for _, d in Hud.root:GetDescendants() do
			if (d:IsA("TextLabel") or d:IsA("GuiButton")) and not d:IsDescendantOf(v.bar) and d.Name ~= "VienSuong" and shown(d) and (d:IsA("GuiButton") or d.Text ~= "" and d.TextTransparency < 1) then
				local a, s = d.AbsolutePosition - goc, d.AbsoluteSize
				if d:IsA("TextLabel") then
					local tb = d.TextBounds
					local lech = d.TextXAlignment == Enum.TextXAlignment.Left and 0 or d.TextXAlignment == Enum.TextXAlignment.Right and s.X - tb.X or (s.X - tb.X) / 2
					a, s = a + Vector2.new(lech, (s.Y - tb.Y) / 2), tb
				end
				if a.X < at.X + r.X - 1 and at.X < a.X + s.X - 1 and a.Y < at.Y + r.Y - 1 and at.Y < a.Y + s.Y - 1 then
					table.insert(bad, b.Name .. " đè " .. d.Name)
				end
			end
		end
	end
	size()
	return table.concat(bad, "; ")
end
-- chữ bảng tổng kết: đủ, không tràn
function cmd.ketqua()
	local p = Hud.root:FindFirstChild("TongKet")
	local all, bad = {}, ""
	for _, d in p:GetDescendants() do
		if d:IsA("TextLabel") and d.Text ~= "" then
			table.insert(all, d.Text)
			if not d.TextFits and d.TextTruncate == Enum.TextTruncate.None then bad ..= d.Text end
		end
	end
	return { hien = shown(p), chu = table.concat(all, " | "), tran = bad, ngan = RunView.ngan }
end
rf.OnClientInvoke = function(name, ...)
	return cmd[name == "do" and "do_" or name](...)
end
