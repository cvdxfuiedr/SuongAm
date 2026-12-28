-- CHỈ có trong place autotest do D:\tools\tmp\hbtt-art\autotest-hidden.ps1 dựng (không thuộc code game):
-- tắt mọi âm thanh khi chạy test để không làm phiền người dùng đang chơi game khác.
-- Không đổi Sound.Volume / Playing của game (test "nhạc nền đang phát" vẫn đúng): chỉ ép mọi SoundGroup về 0
-- và gom các Sound không thuộc nhóm nào vào 1 nhóm câm.
local SoundService = game:GetService("SoundService")

local mute = Instance.new("SoundGroup")
mute.Name = "AutotestMute"
mute.Volume = 0
mute.Parent = SoundService

local function fix(d: Instance)
	if d:IsA("SoundGroup") then
		if d ~= mute then
			local g = d :: SoundGroup
			g.Volume = 0
			g:GetPropertyChangedSignal("Volume"):Connect(function()
				if g.Volume ~= 0 then
					g.Volume = 0
				end
			end)
		end
	elseif d:IsA("Sound") then
		local s = d :: Sound
		if s.SoundGroup == nil then
			s.SoundGroup = mute
		end
		s:GetPropertyChangedSignal("SoundGroup"):Connect(function()
			if s.SoundGroup == nil then
				s.SoundGroup = mute
			end
		end)
	end
end

for _, root in { workspace, SoundService, game:GetService("ReplicatedStorage"), game:GetService("Players") } do
	for _, d in root:GetDescendants() do
		pcall(fix, d)
	end
end
game.DescendantAdded:Connect(function(d)
	pcall(fix, d)
end)
pcall(function()
	UserSettings():GetService("UserGameSettings").MasterVolume = 0
end)
-- Có người chơi game khác bằng tay cầm trên máy này thì cửa sổ ẩn cũng nhận nút: nhân vật tự chạy, tự chọn thẻ. Nuốt hết.
local pad = Instance.new("InputContext")
pad.Name, pad.Priority, pad.Sink = "ChanTayCam", 1000000, true
local keys = {}
for _, k in Enum.KeyCode:GetEnumItems() do
	if k.Name:match("^Button") or k.Name:match("^DPad") or k.Name:match("^Thumbstick%d$") then
		table.insert(keys, k)
		local a, b = Instance.new("InputAction"), Instance.new("InputBinding")
		a.Name = k.Name
		if pcall(function()
			a.Type = k.Name:match("^Thumb") and Enum.InputActionType.Direction2D or Enum.InputActionType.Bool
			b.KeyCode = k
		end) then
			b.Parent, a.Parent = a, pad
		end
	end
end
pad.Parent = script
game:GetService("ContextActionService"):BindActionAtPriority("ChanTayCam", function()
	return Enum.ContextActionResult.Sink
end, false, 1000000, table.unpack(keys))
game:GetService("GuiService").GuiNavigationEnabled = false
print("[AUTOTEST] AutotestMute: da tat tieng place test")
task.delay(20, function()
	local n, on = 0, 0
	for _, g in SoundService:GetDescendants() do
		if g:IsA("SoundGroup") then
			n += 1
			if g.Volume > 0 then
				on += 1
			end
		end
	end
	print(("[AUTOTEST] AutotestMute: %d SoundGroup, %d con keu"):format(n, on))
end)
