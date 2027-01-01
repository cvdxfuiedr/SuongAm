-- Hai nút TRẬN ĐỦ / TRẬN NGẮN ở sảnh, nằm ngay dưới dòng "bước vào vòng sáng" (SanhView, DongSanh). Server giữ lựa chọn (ChonTran).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local T = require(ReplicatedStorage.Shared.TranNganLogic)
local Touch = require(ReplicatedStorage.Shared.TouchLayout)
local V = {}
local BagUi, Hud, RunView, Lang, Theme, remote
local bar, du, ngan
local Y, H, HO = 54, 44, 6 -- dưới DongSanh (y 6, cao 44)
local ve = ""
local nhoLai = nil -- lựa chọn lần trước, để biết vừa đổi

local function chon(): boolean
	return workspace:GetAttribute(T.CO) == true
end

local function nut(name: string, x: number, want: boolean): TextButton
	local b = BagUi.btn(bar, name, 0, 0, 10, H, "", "thuong", function()
		if chon() ~= want then
			remote:FireServer(want)
		end
	end)
	b.Position, b.Size = UDim2.new(x, x > 0 and HO / 2 or 0, 0, 0), UDim2.new(0.5, -HO / 2, 0, H)
	return b
end

function V.start(c)
	BagUi, Hud, RunView, Lang, Theme = c.BagUi or require(script.Parent.BagUi), c.Hud, c.RunView or require(script.Parent.RunView), c.Lang, c.Theme
	remote = ReplicatedStorage:WaitForChild("Mang"):WaitForChild("ChonTran")
	bar = Hud.new("Frame", { Name = "ChonTran", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, Y), Size = UDim2.new(0.42, 0, 0, H), BackgroundTransparency = 1, Visible = false }, Hud.root)
	du, ngan = nut("TranDu", 0, false), nut("TranNgan", 0.5, true)
end

-- rộng bằng dòng sảnh ở trên, màn nhỏ thì thu lại để không đè cụm nút đánh bên phải
local choRong = ""
local function xep()
	local s = Hud.root.AbsoluteSize
	local key = ("%d|%d|%s"):format(s.X, s.Y, tostring(Hud.touch))
	if key == choRong then
		return
	end
	choRong = key
	local left, right = math.floor(s.X * 0.29), math.floor(s.X * 0.71)
	for _, b in Hud.touch and (Touch.layout(s.X, s.Y)) or {} do
		local r = b.size / 2
		if b.x + r > left and b.y - r < Y + H + 4 and b.y + r > Y then
			right = math.min(right, math.floor(b.x - r) - 6)
		end
	end
	bar.AnchorPoint, bar.Position, bar.Size = Vector2.zero, UDim2.fromOffset(left, Y), UDim2.fromOffset(right - left, H)
end

function V.step(now: number)
	if not bar then
		return
	end
	local hien = RunView.stage == "lobby" and not BagUi.isOpen()
	if bar.Visible ~= hien then
		bar.Visible = hien
	end
	if RunView.stage ~= "lobby" then
		nhoLai = nil
		return
	end
	xep()
	local co, till = chon(), workspace:GetAttribute("CongLuc") or 0
	local khoa = till > 0 and till - now <= T.KHOA_CONG
	if nhoLai ~= nil and nhoLai ~= co then
		BagUi.toast(Lang.get(co and "TB_TRAN_NGAN" or "TB_TRAN_DU"), Theme.KET_LIEU)
		if co then
			BagUi.toast(Lang.get("TB_TRAN_NGAN2"))
		end
	end
	nhoLai = co
	local key = ("%s|%s|%s"):format(tostring(co), tostring(khoa), Lang.code)
	if key ~= ve then
		ve = key
		du.Text, ngan.Text = Lang.get("TRAN_DU"), Lang.get("TRAN_NGAN")
		Hud.G.da(du, co and (khoa and "NutTat" or "Nut") or "NutChinh")
		Hud.G.da(ngan, co and "NutChinh" or khoa and "NutTat" or "Nut")
	end
end

-- cho autotest
function V.debug()
	return { bar = bar, du = du, ngan = ngan }
end

return V
