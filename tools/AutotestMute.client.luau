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
