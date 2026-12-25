-- Chặng của trận: tối màn lúc chuyển đêm, bảng tổng kết cuối trận.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local V = { stage = "wait" }
local Hud, Theme, Lang, now
local veil, panel, title, lines, stats, nextLabel
local info

local function fade(to: number, secs: number)
	TweenService:Create(veil, TweenInfo.new(secs), { BackgroundTransparency = to }):Play()
end

function V.start(ctx)
	Hud, Theme, Lang, now = ctx.Hud, ctx.Theme, ctx.Lang, ctx.now
	-- lớp tối phủ cả thanh trên của Roblox
	local gui = Hud.new("ScreenGui", { Name = "ManToi", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 5 }, Players.LocalPlayer:WaitForChild("PlayerGui"))
	veil = Hud.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0 }, gui)
	panel = Hud.new("Frame", { Name = "TongKet", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.48), Size = UDim2.fromOffset(380, 210), BackgroundColor3 = Hud.rgb(Theme.NEN), BackgroundTransparency = 0.12, BorderSizePixel = 0, Visible = false, ZIndex = 20 }, Hud.root)
	Hud.new("UICorner", { CornerRadius = UDim.new(0, 6) }, panel)
	Hud.new("UIStroke", { Color = Hud.rgb(Theme.VIEN), Transparency = 0.3 }, panel)
	title = Hud.text({ Position = UDim2.fromOffset(12, 10), Size = UDim2.new(1, -24, 0, 32), TextScaled = true, ZIndex = 21 }, panel)
	Hud.new("UITextSizeConstraint", { MaxTextSize = 24, MinTextSize = 14 }, title)
	lines = {}
	stats = {}
	for i = 1, 4 do
		lines[i] = Hud.text({ Position = UDim2.fromOffset(16, 24 + i * 28), Size = UDim2.new(1, -32, 0, 24), TextSize = 16, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 21 }, panel)
		if i > 1 then -- mỗi người 1 dòng: tên bên trái (dài thì cắt), cấp + số quái bên phải luôn đọc được
			lines[i].Size, lines[i].TextXAlignment = UDim2.new(0.5, -20, 0, 24), Enum.TextXAlignment.Left
			stats[i] = Hud.text({ Position = UDim2.new(0.5, 0, 0, 24 + i * 28), Size = UDim2.new(0.5, -16, 0, 24), Text = "", TextScaled = true, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 21 }, panel)
			Hud.new("UITextSizeConstraint", { MaxTextSize = 15, MinTextSize = 9 }, stats[i])
		end
	end
	nextLabel = Hud.text({ Position = UDim2.new(0, 12, 1, -32), Size = UDim2.new(1, -24, 0, 22), TextSize = 14, TextTransparency = 0.25, ZIndex = 21 }, panel)
end

local function fill()
	title.Text = Lang.get(info.won and "KQ_won" or "KQ_lost")
	title.TextColor3 = Hud.rgb(info.won and Theme.KET_LIEU or Theme.MAU_CHU)
	lines[1].Text = Lang.get("KQ_time", info.secs // 60, info.secs % 60)
	for i = 1, 3 do
		local r = info.rows[i]
		lines[i + 1].Text = r and r.name or ""
		stats[i + 1].Text = r and ("%s  ·  %s"):format(Lang.get("KQ_level", r.level), Lang.get("KQ_kills", r.kills)) or ""
	end
end

function V.event(d)
	if d.stage == "wake" then
		Hud.banner(Lang.get("B_respawn"), 2, Theme.CHU)
		return
	end
	V.stage = d.stage
	panel.Visible = false
	Hud.showKeys(d.stage ~= "result")
	if d.stage == "dusk" then
		Hud.banner(Lang.get("B_night"), 2.6, Theme.KET_LIEU)
		fade(0, 0.5)
	elseif d.stage == "night" then
		task.delay(0.35, fade, 1, 0.7)
	elseif d.stage == "day" then
		fade(1, 0.4)
		Hud.banner(Lang.get("B_day"), 3, Theme.CHU)
	elseif d.stage == "result" then
		info = d
		fill()
		-- để xem cảnh boss ngã / chữ thắng đã rồi mới hiện bảng
		task.delay(d.won and 2.5 or 1.5, function()
			panel.Visible = V.stage == "result" and info == d
			if panel.Visible then
				Hud.banner("", 0) -- cất thông báo cũ, không thì chữ thò ra sau bảng
			end
		end)
	end
end

function V.step()
	if panel.Visible and info then
		nextLabel.Text = Lang.get("KQ_next", math.max(0, math.ceil(info.nextAt - now())))
	end
end

-- autotest: mở bảng với chữ dài nhất
function V.demo(on: boolean)
	panel.Visible = on
	Hud.showKeys(not on)
	if on then
		info = { won = false, secs = 1199, nextAt = now() + 10, rows = { { name = "NguoiChoiTenRatDai20", level = 15, kills = 120 }, { name = "NguoiChoiTenRatDai20", level = 15, kills = 120 }, { name = "NguoiChoiTenRatDai20", level = 15, kills = 120 } } }
		fill()
		V.step()
	end
end

return V
