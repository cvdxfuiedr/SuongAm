-- Chặng của trận: tối màn lúc chuyển chặng, thông báo ngày / đêm, bảng tổng kết cuối trận.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Shared = game:GetService("ReplicatedStorage").Shared
local Kinh = require(Shared.KinhLogic)
local Loot = require(Shared.LootLogic)
local V = { stage = "wait", day = 1, nextAt = nil } -- nextAt: giờ hết chặng (dawn, camp, result)
local Hud, Theme, Lang, now
local veil, panel, title, nights, rows, mine, nextLabel
local info

local W, H = 480, 252
local BANNER = { day = { "B_day", "B_day2" }, dusk = { "B_night", "B_night2", "B_night3" }, camp = { [3] = "B_camp" } }

local function fade(to: number, secs: number)
	TweenService:Create(veil, TweenInfo.new(secs), { BackgroundTransparency = to }):Play()
end

-- chữ tự co trong khung
local function lab(x: number, y: number, w: number, h: number, max: number, align, color): TextLabel
	local t = Hud.text({
		Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), Text = "", TextScaled = true, TextWrapped = true, ZIndex = 21,
		TextXAlignment = align or Enum.TextXAlignment.Left, TextColor3 = Hud.rgb(color or Theme.CHU),
	}, panel)
	Hud.new("UITextSizeConstraint", { MaxTextSize = max, MinTextSize = 9 }, t)
	return t
end

function V.start(ctx)
	Hud, Theme, Lang, now = ctx.Hud, ctx.Theme, ctx.Lang, ctx.now
	V.me = ctx.me.UserId
	-- lớp tối phủ cả thanh trên của Roblox
	local gui = Hud.new("ScreenGui", { Name = "ManToi", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 5 }, Players.LocalPlayer:WaitForChild("PlayerGui"))
	veil = Hud.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0 }, gui)
	panel = Hud.new("Frame", { Name = "TongKet", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W, H), Visible = false, ZIndex = 20 }, Hud.root)
	Hud.G.da(panel, "BangTongKet")
	local mid, right = Enum.TextXAlignment.Center, Enum.TextXAlignment.Right
	title = Hud.G.chu(lab(12, 8, W - 24, 32, 24, mid), "ChuTieuDe")
	nights = lab(16, 42, W - 32, 22, 16, mid)
	rows = {}
	for i = 1, 3 do -- mỗi người 1 dòng: tên, cấp + số quái, thưởng mang về
		local y = 42 + i * 28
		rows[i] = { lab(16, y, 140, 24, 16), lab(162, y, 146, 24, 14, mid), lab(314, y, W - 330, 24, 14, right, Theme.DIEM_TRU) }
		rows[i][1].TextScaled, rows[i][1].TextWrapped = false, false
		rows[i][1].TextSize, rows[i][1].TextTruncate = 16, Enum.TextTruncate.AtEnd -- tên dài thì cắt
	end
	mine = lab(16, 156, W - 32, 60, 14, mid, Theme.KET_LIEU)
	nextLabel = lab(12, H - 30, W - 24, 22, 14, mid)
end

-- "Kính Đỏ (+2% sát thương, +1% máu tối đa)"
local function shard(m): string
	local parts = {}
	for _, e in Kinh.fx(m) do
		table.insert(parts, Lang.get("FX_" .. e.fx, Loot.FX[e.fx].flat and e.val or math.floor(e.val * 100 + 0.5)))
	end
	return ("%s (%s)"):format(Lang.get("KINH_" .. Kinh.color(m)), table.concat(parts, ", "))
end

local function fill()
	title.Text = Lang.get(info.won and "KQ_won" or "KQ_lost")
	title.TextColor3 = Hud.rgb(info.won and Theme.KET_LIEU or Theme.MAU_CHU)
	nights.Text = info.ngan and Lang.get("KQ_NGAN", info.secs // 60, info.secs % 60) or Lang.get("KQ_dem", info.night or 0, info.secs // 60, info.secs % 60)
	mine.Text = ""
	for i = 1, 3 do
		local r = info.rows[i]
		local kinh = r and r.kinh or {}
		rows[i][1].Text = r and r.name or ""
		rows[i][2].Text = r and ("%s  ·  %s"):format(Lang.get("KQ_level", r.level), Lang.get("KQ_kills", r.kills)) or ""
		rows[i][3].Text = r and (#kinh > 0 and Lang.get("KQ_xu_manh", r.xu or 0, #kinh) or Lang.get("KQ_xu", r.xu or 0)) or ""
		if r and r.userId == V.me then
			local names = {}
			for _, m in kinh do
				table.insert(names, shard(m))
			end
			mine.Text = #names > 0 and Lang.get("KQ_nhan", table.concat(names, "; ")) or Lang.get(info.ngan and (info.won and "KQ_NGAN_HUT" or "KQ_NGAN_THUA") or "KQ_khong")
		end
	end
end

function V.event(d)
	if d.stage == "wake" then
		if V.stage == "day" then
			Hud.banner(Lang.get("B_respawn"), 2, Theme.CHU)
		end
		return
	end
	V.stage, V.day, V.nextAt, V.won, V.ngan = d.stage, d.day or 1, d.nextAt, d.won, d.ngan == true
	panel.Visible = false
	Hud.showKeys(d.stage ~= "result")
	local key = BANNER[d.stage] and BANNER[d.stage][V.day]
	if key then
		Hud.banner(Lang.get(key), d.stage == "dusk" and 2.6 or 3, d.stage == "dusk" and Theme.KET_LIEU or Theme.CHU)
	end
	if d.stage == "dusk" then
		fade(0, 0.5)
	elseif d.stage == "night" then
		task.delay(0.35, fade, 1, 0.7)
		if d.te then
			task.delay(1.6, function()
				if V.stage == "night" then
					Hud.banner(Lang.get("B_TE_DEM"), 2.6, Theme.GUC)
				end
			end)
		end
	elseif d.stage == "day" or d.stage == "camp" or d.stage == "lobby" then
		veil.BackgroundTransparency = 0.2 -- vừa bị dời chỗ: tối rồi sáng dần
		fade(1, 0.6)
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

local shownLeft = nil
function V.step()
	if panel.Visible and info then
		local left = math.max(0, math.ceil(info.nextAt - now()))
		if left ~= shownLeft then
			shownLeft = left
			nextLabel.Text = Lang.get("KQ_next", left)
		end
	end
end

-- autotest: mở bảng với chữ dài nhất
function V.demo(on: boolean)
	panel.Visible = on
	Hud.showKeys(not on)
	shownLeft = nil
	if on then
		local m = { i = 1, f = { { "giap", 2 }, { "theluc", 1 }, { "nere", 1 } } }
		local r = { name = "NguoiChoiTenRatDai20", userId = V.me, level = 15, kills = 120, xu = 150, kinh = { m, m } }
		info = { won = false, night = 2, secs = 1199, nextAt = now() + 10, rows = { r, r, r } }
		fill()
		V.step()
	end
end

return V
