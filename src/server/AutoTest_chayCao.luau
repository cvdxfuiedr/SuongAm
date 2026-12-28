-- Không phải bài thử: đo độ cao Terrain của Map 1 thành lưới cho Shared/Map1Cao (máy khách chưa nạp đất ở xa vẫn biết cao thấp).
-- Map đổi đất thì chạy lại: tools\autotest.ps1 -Phan chayCao, rồi node tools/map1/xuat-cao.mjs tmp/autotestchayCao.txt
local BUOC, HALF, GOC = 40, 1800, 70

return function(t)
	local ray = RaycastParams.new()
	ray.FilterType, ray.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
	local n, thap, cao = 2 * HALF / BUOC + 1, 1e9, -1e9
	for j = 0, n - 1 do
		local hang = {}
		for i = 0, n - 1 do
			local hit = workspace:Raycast(Vector3.new(-HALF + i * BUOC, 400, -HALF + j * BUOC), Vector3.new(0, -500, 0), ray)
			local y = hit and hit.Position.Y or 0
			thap, cao = math.min(thap, y), math.max(cao, y)
			hang[i + 1] = string.char(math.clamp(math.floor(y + 0.5) + GOC, 36, 126))
		end
		print(("[AUTOTEST] CAO %d %s"):format(j, table.concat(hang)))
	end
	print(("[AUTOTEST] đất thấp nhất %.1f, cao nhất %.1f"):format(thap, cao))
	t.check("đo xong", true)
end
