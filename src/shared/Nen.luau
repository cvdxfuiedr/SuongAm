-- Những thứ tính là đất, tường khi dò tia: map cũ (BanDo), map mới (Map1, Map2, Terrain), sân boss... Thiếu cái nào thì bỏ qua cái đó.
local Nen = {}
local MAP = { "BanDo", "Map1", "Map2", "Terrain", "SanDau" }

-- them: tên thư mục khác trong workspace cũng tính
function Nen.list(them: { string }?): { Instance }
	local out = {}
	for _, names in { MAP, them or {} } do
		for _, n in names do
			local x = workspace:FindFirstChild(n)
			if x then
				table.insert(out, x)
			end
		end
	end
	return out
end

-- gắn cho params, map tới máy khách trễ thì tự gắn lại
function Nen.gan(params: RaycastParams, them: { string }?)
	params.FilterDescendantsInstances = Nen.list(them)
	workspace.ChildAdded:Connect(function(x)
		if table.find(MAP, x.Name) or them and table.find(them, x.Name) then
			params.FilterDescendantsInstances = Nen.list(them)
		end
	end)
end

return Nen
