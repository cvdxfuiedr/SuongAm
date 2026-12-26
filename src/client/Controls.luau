-- Nút bấm qua Input Action System: phím, tay cầm và nút cảm ứng chung một hành động.
local K = Enum.KeyCode
local M = { actions = {}, bindings = {} }

-- MouseLeftButton chỉ có ở Input Action System đời mới; không có thì quay về UserInputService
local okMouse, mouse = pcall(function()
	return (K :: any).MouseLeftButton
end)
M.mouse = okMouse and mouse or nil

local MAP = {
	Danh = { M.mouse, K.ButtonR1 },
	Nang = { K.V, K.ButtonR2 },
	Ne = { K.LeftShift, K.ButtonB },
	Do = { K.F, K.ButtonL1 },
	Binh = { K.R, K.DPadUp },
	Khoa = { K.Q, K.ButtonR3 },
	Doi = { K.X, K.DPadRight },
	KyNang = { K.C, K.ButtonY },
	ChieuCuoi = { K.Z, K.ButtonL2 },
}

M.MAP = MAP -- gợi ý (HuongDan) đọc để nói đúng tên nút

-- holder: ScreenGui không bị xóa khi hồi sinh (Hud.gui)
function M.start(holder: Instance, buttons, onDown, onUp)
	local ctx = Instance.new("InputContext")
	ctx.Name, ctx.Priority = "ChienDau", 1000
	for name, keys in MAP do
		local a = Instance.new("InputAction")
		a.Name, a.Type = name, Enum.InputActionType.Bool
		M.bindings[name] = {}
		for _, k in { 1, 2 } do
			if keys[k] then
				local b = Instance.new("InputBinding")
				b.KeyCode, b.Parent = keys[k], a
				table.insert(M.bindings[name], b)
			end
		end
		if buttons[name] then
			local b = Instance.new("InputBinding")
			b.UIButton, b.Parent = buttons[name], a
			table.insert(M.bindings[name], b)
		end
		a.Pressed:Connect(function()
			onDown(name)
		end)
		a.Released:Connect(function()
			onUp(name)
		end)
		a.Parent = ctx
		M.actions[name] = a
	end
	ctx.Parent = holder -- nằm thẳng trong PlayerGui thì Roblox xóa mỗi lần có nhân vật mới, mất hết phím
	if not M.mouse then
		local uis = game:GetService("UserInputService")
		uis.InputBegan:Connect(function(i, gp)
			if not gp and i.UserInputType == Enum.UserInputType.MouseButton1 then
				onDown("Danh")
			end
		end)
		uis.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 then
				onUp("Danh")
			end
		end)
	end
end

return M
