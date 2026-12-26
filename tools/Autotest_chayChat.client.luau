-- CHỈ có trong place test chayChat (tools/autotest.ps1 nạp): mắt phía client cho bài chất vũ khí.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local me = game:GetService("Players").LocalPlayer
local rf = ReplicatedStorage:WaitForChild("ThuChat", 60)
local client = me:WaitForChild("PlayerScripts"):WaitForChild("Client")
local Hud, Fog, Map = require(client:WaitForChild("Hud")), require(client:WaitForChild("FogView")), require(client:WaitForChild("BanDoView"))
local Lang = require(ReplicatedStorage.Shared.Lang)

-- nhớ mọi chữ bay ra (số sát thương, chữ trạng thái)
local seen = {}
local holder = workspace:WaitForChild("HieuUngTam")
local function watch(p)
	if p.Name ~= "So" then return end
	local t = p:WaitForChild("BillboardGui"):WaitForChild("TextLabel")
	local function note() if t.Text ~= "" then table.insert(seen, { t.Text, t.TextColor3 }) end end
	t:GetPropertyChangedSignal("Text"):Connect(function() task.defer(note) end)
	task.defer(note)
end
for _, p in holder:GetChildren() do task.spawn(watch, p) end
holder.ChildAdded:Connect(watch)

local cmd = {}
function cmd.seen()
	local out = {}
	for _, x in seen do table.insert(out, { x[1], math.round(x[2].R * 255), math.round(x[2].G * 255), math.round(x[2].B * 255) }) end
	seen = {}
	return out
end
function cmd.word(key) return Lang.get(key) end
-- chữ điểm yếu trên thanh boss, bia đá
function cmd.weak()
	local out = {}
	for _, d in Hud.root:GetDescendants() do
		if d.Name == "ChuDiemYeu" then table.insert(out, { text = d.ContentText, fits = d.TextFits }) end
	end
	return out
end
-- bản đồ to: mốc nào có chữ chất, chữ có tràn không
function cmd.map(on)
	if Map.zoomed ~= on then Fog.toggleMap() end
	task.wait(0.6)
	local n, dots, bad = 0, 0, {}
	for _, d in Hud.root:GetDescendants() do
		if d.Name == "ChuChat" and d.Visible then
			n += 1
			if not d.TextFits then table.insert(bad, d.Text) end
		elseif d.Name == "ChamChat" then
			dots += 1
		end
	end
	return n, dots, table.concat(bad, ", ")
end
rf.OnClientInvoke = function(name, ...) return cmd[name](...) end
