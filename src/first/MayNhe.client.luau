-- Chạy trước mọi script khác: người chơi tự kéo đồ họa Roblox xuống thấp (1-3) thì báo cho script hình xa gần của map dùng bản máy nhẹ.
-- Điện thoại thì script của map tự nhận ra. Phần còn lại ở client/MucHinh.
local Muc = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("MucHinhLogic"))
local ok, v = pcall(function()
	return UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value
end)
if ok and Muc.dau(false, v) == 1 and workspace:GetAttribute("XaGanNhe") == nil then
	workspace:SetAttribute("XaGanNhe", true)
end
