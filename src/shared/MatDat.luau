-- Những gì tính là mặt đất, tường, sàn của map: mọi tia dò đất, dò vách đều lấy danh sách ở đây.
-- Cảnh của map là workspace.Map1, Map2 hay Map3 + Terrain; workspace.BanDo chỉ giữ mốc (Moc), TrangThai và công trình dựng lúc chạy.
local M = {}

M.TEN = { "Terrain", "Map1", "Map2", "Map3", "BanDo", "SanDau", "DiaDiem" }

-- them: tên thư mục, Model khác trong workspace cần tính thêm. Thứ nào chưa có thì bỏ qua
function M.list(them: { string }?): { Instance }
	local out = {}
	for _, names in { M.TEN, them or {} } do
		for _, name in names do
			local it = name == "Terrain" and workspace.Terrain or workspace:FindFirstChild(name)
			if it then
				table.insert(out, it)
			end
		end
	end
	return out
end

return M
