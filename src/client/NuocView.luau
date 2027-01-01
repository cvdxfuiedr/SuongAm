-- Nước lên xuống của Map 3 phía người chơi: tự tính mực nước theo giờ chung rồi đặt bốn tấm mặt nước (bọt, sóng, lớp sâu do script NuocDep của map tự theo),
-- chuông báo trước, dòng đếm giờ dưới đồng hồ, báo khi bị nước cuốn vào bờ. Map khác thì không làm gì.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local N = require(ReplicatedStorage.Shared.NuocLogic)
local K = require(ReplicatedStorage.Shared.DamKieu)
local AmThanh = require(script.Parent.AmThanh)

local V = { muc = N.CAO, chuong = 0, dat = 0 } -- chuong: đã đổ mấy hồi, dat: bị cuốn vào bờ mấy lần (cho bài thử)
local CO = require(ReplicatedStorage.Shared.RunConfig).MAP == 3
local HOI, NHIP = 4, 2.2 -- mỗi hồi mấy tiếng, cách nhau mấy giây
local ctx, nhan
local daBao = nil
local NUOC = { 142, 190, 186 }

-- kiểu đầm của trận: báo một câu sau dòng báo ngày, Nước Trong thì bớt mù và mặt nước trong hơn
local damBao, muGoc, xemLai = nil, nil, 0
local trongGoc = {} -- [tấm mặt nước, lớp sâu] = độ trong lúc đầu
local function kieuDam(kieu: string, tu: number, t: number)
	local dam = workspace:GetAttribute(K.THUOC_TINH)
	local bang = dam and K.BANG[dam]
	if bang and (kieu == "ngay1" or kieu == "ngan") and t >= 4 and t < 40 and damBao ~= tu then
		damBao = tu
		V.dam = dam
		ctx.Hud.banner(ctx.Lang.get(bang.bao), 5, NUOC)
	end
	if os.clock() < xemLai then
		return
	end
	xemLai = os.clock() + 0.5
	-- FogView đang làm dày sương quanh người thì để yên: nó nhớ số cũ rồi trả lại
	local mau, air = Lighting:FindFirstChild("SuongMau"), Lighting:FindFirstChildOfClass("Atmosphere")
	if air and air.Name ~= "SuongKhongKhi" and not (mau and mau.Enabled) then
		muGoc = muGoc or { air.Density, air.Haze }
		local k = bang and bang.mu or 1
		if math.abs(air.Density - muGoc[1] * k) > 0.001 then
			air.Density, air.Haze = muGoc[1] * k, muGoc[2] * k
		end
	end
	local tam = CollectionService:GetTagged(N.THE.mat)
	for _, x in workspace:GetChildren() do -- lớp sâu do script NuocDep của map tạo ở đây
		if x.Name == "NuocSau" and x:IsA("BasePart") then
			table.insert(tam, x)
		end
	end
	for _, x in tam do
		trongGoc[x] = trongGoc[x] or x.Transparency
		local muon = bang and bang.nuoc and math.max(bang.nuoc, trongGoc[x]) or trongGoc[x]
		if math.abs(x.Transparency - muon) > 0.001 then
			x.Transparency = muon
		end
	end
end

local function doChuong()
	V.chuong += 1
	for i = 0, HOI - 1 do
		task.delay(i * NHIP, AmThanh.play, "ThapChuong") -- cả map đều nghe
	end
end

function V.start(c)
	ctx = c
	if not CO then
		return
	end
	nhan = ctx.Hud.text({ Name = "GioNuoc", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 52), Size = UDim2.new(0.4, 0, 0, 18), Text = "", TextScaled = true, TextStrokeTransparency = 0.3, Visible = false }, ctx.Hud.root)
	ctx.Hud.new("UITextSizeConstraint", { MaxTextSize = 15, MinTextSize = 9 }, nhan)
	ctx.Net.channel("Nuoc").on(function(what)
		if what == "bo" then
			V.dat += 1
			ctx.Hud.banner(ctx.Lang.get("B_NUOC_DAT"), 2, NUOC)
		end
	end)
end

function V.step(now: number, _dt: number)
	if not CO then
		return
	end
	local kieu = workspace:GetAttribute(N.KIEU)
	if not kieu then
		return
	end
	local tu = workspace:GetAttribute(N.TU) or 0
	local t = now - tu
	local y = N.muc(kieu, t)
	V.muc = y
	kieuDam(kieu, tu, t)
	for _, p in CollectionService:GetTagged(N.THE.mat) do -- tấm vừa nạp tới, hay server vừa đặt lại, thì cũng về đúng mực
		local cao = y - p.Size.Y / 2
		if math.abs(p.Position.Y - cao) > 0.004 then
			p.Position = Vector3.new(p.Position.X, cao, p.Position.Z)
		end
	end
	local d, con, i = N.sap(kieu, t)
	if kieu == "lui" then
		d = nil -- bình minh: đang chọn thưởng, khỏi báo
	end
	nhan.Visible = d ~= nil
	if not d then
		return
	end
	local dang = d.den > N.RUT
	local khoa = `{kieu}{i}{math.floor(tu)}`
	if khoa ~= daBao then
		daBao = khoa
		if con > 0 then -- vào giữa lúc đang chảy thì thôi
			doChuong()
			ctx.Hud.banner(ctx.Lang.get(dang and "B_NUOC_DANG" or "B_NUOC_RUT"), 4, dang and ctx.Theme.KET_LIEU or NUOC)
		end
	end
	local chu = con > 0 and ctx.Lang.get(dang and "NUOC_CON_DANG" or "NUOC_CON_RUT", math.ceil(con)) or ctx.Lang.get(dang and "NUOC_DANG_DANG" or "NUOC_DANG_RUT")
	if nhan.Text ~= chu then
		nhan.Text, nhan.TextColor3 = chu, ctx.Hud.rgb(dang and ctx.Theme.KET_LIEU or NUOC)
	end
end

return V
