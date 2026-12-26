-- Khoác hình của người vẽ (art/GiaoDien.rbxm, thư mục Mau và Icon) lên khung, nút, thanh do code dựng. Cách sửa file đó: docs/moc-giao-dien.md
-- Code giữ chỗ đặt, cỡ, chữ, việc bấm. Mẫu chỉ cho màu, độ trong, bo góc, viền, gradient, font và ảnh trang trí.
-- Thiếu file hay thiếu mẫu nào thì dựng mẫu đó từ Theme.KHUNG, nên chỉ có một đường chạy. Mẫu đọc một lần rồi nhớ.
--   G.da(obj, "Nut")                      khoác mẫu. Gọi lại với tên khác = đổi tình trạng, cùng tên thì không làm gì
--   G.da(khung, "ThanhMau", { day = f })  day: phần đầy, chu: nhãn chữ nằm riêng, mau: màu tình trạng (phần tên Nhuom...), rieng: mẫu riêng nếu có
--   G.icon(cha, "Du_bom", { Size = ... }) nil nếu chưa có ảnh (hoặc ảnh không tải được): cứ dùng cách cũ
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Theme"))

local G = {}
G.FONT = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold)

local GOC = {} -- [tên] = dòng trong Theme.KHUNG
for _, d in Theme.KHUNG do
	GOC[d.ten] = d
end
local BO = { UICorner = true, UIStroke = true, UIGradient = true }
local HINH = { Frame = true, CanvasGroup = true, ImageLabel = true, TextLabel = true, ViewportFrame = true } -- loại được làm trang trí: không cướp cú bấm
local CHU = { "FontFace", "TextColor3", "TextTransparency", "TextStrokeTransparency", "TextStrokeColor3" }
local CUON = { "ScrollBarImageColor3", "ScrollBarImageTransparency", "TopImage", "MidImage", "BottomImage" }

local lib: Instance? = nil
local khuon = {} -- [tên] = mẫu đã đọc, false = không có
local dang = {} -- [khung đang khoác] = { ten, o, them, nhuom, noi, mo, goc, k, guong }
local chuRieng = {} -- [nhãn] = tên mẫu chữ
local anh = {} -- [tên icon] = ImageLabel mẫu, chỉ những cái tải được
local loi = {} -- chuyện cần báo người vẽ, gom lại báo 1 lần
local ngheAnh = {}
local lan = 0

local function c3(t): Color3
	return Color3.fromRGB(t[1], t[2], t[3])
end
local function new(class: string, props, parent: Instance?): any
	local i = Instance.new(class) :: any
	for k, v in props do
		i[k] = v
	end
	i.Parent = parent
	return i
end

-- ===== mẫu gốc: dựng từ Theme.KHUNG, y như tools/tao-giao-dien.mjs viết ra file =====
local function boVien(i: Instance, goc, vien)
	if goc then
		new("UICorner", { CornerRadius = UDim.new(goc[1], goc[2]) }, i)
	end
	if vien then
		new("UIStroke", { Name = vien[4] or "UIStroke", Color = c3(vien[1]), Thickness = vien[2], Transparency = vien[3], ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, i)
	end
end
local GIUA = Vector2.new(0.5, 0.5)
function G.dung(d): GuiObject
	local i = new(d.lop or "Frame", { Name = d.ten, Size = UDim2.fromOffset(d.co[1], d.co[2]), BackgroundColor3 = c3(d.nen or Theme.NEN), BackgroundTransparency = d.trong, BorderSizePixel = 0 })
	boVien(i, d.goc, d.vien)
	if d.cuon then
		i.ScrollBarImageColor3 = c3(d.cuon)
	end
	if d.day then
		local tron = d.day[4] == true
		local f = new("Frame", { Name = "Day", AnchorPoint = tron and GIUA or Vector2.zero, Position = tron and UDim2.fromScale(0.5, 0.5) or UDim2.new(), Size = UDim2.fromScale(0.7, tron and 0.7 or 1), BackgroundColor3 = c3(d.day[1]), BackgroundTransparency = d.day[2], BorderSizePixel = 0, ZIndex = 5 }, i)
		boVien(f, d.day[3])
	end
	if d.chu then
		local t = d.lop == "TextLabel" and i or new("TextLabel", { Name = "Chu", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = d.day and 8 or 5 }, i)
		t.FontFace, t.TextColor3, t.TextStrokeTransparency, t.Text, t.TextSize = G.FONT, c3(d.chu[1]), 0.6, d.chu[2], 15
		if t ~= i then
			i.Text = ""
		end
	end
	for z, c in d.con or {} do
		local f = new("Frame", {
			Name = c.ten, AnchorPoint = GIUA, Position = UDim2.fromScale(0.5 + c.x, 0.5 + c.y), Size = UDim2.new(c.phu and 1 or 0, c.w, c.phu and 1 or 0, c.h), Rotation = c.xoay or 0, ZIndex = z,
			BackgroundColor3 = c3(c.mau), BorderSizePixel = 0,
		}, i)
		boVien(f, c.goc, c.vien)
	end
	return i
end

-- ===== đọc một mẫu =====
local function laNhuom(i: Instance): boolean
	return i.Name:sub(1, 5) == "Nhuom"
end
-- bản sạch của một hình trang trí: không chặn bấm, không mang theo script
local function sach(c: GuiObject, la: string): GuiObject
	local m = c:Clone()
	local bo = {}
	for _, x in m:GetDescendants() do
		if x:IsA("LuaSourceContainer") or x:IsA("GuiObject") and not HINH[x.ClassName] then
			table.insert(bo, x)
		elseif x:IsA("GuiObject") then
			x.Active, x.Selectable = false, false
		end
	end
	for _, x in bo do
		table.insert(loi, la .. "/" .. x.Name .. " bị bỏ qua (trang trí chỉ dùng ImageLabel, Frame)")
		x:Destroy()
	end
	m.Active, m.Selectable = false, false
	return m
end

local function doc(src: any, la: string)
	local k = { nen = src.BackgroundColor3, trong = src.BackgroundTransparency, cat = src.ClipsDescendants, bo = {}, lop = { [0] = {}, [1] = {}, [100] = {} }, nhuom = false }
	local day, chu = src:FindFirstChild("Day"), src:IsA("TextLabel") and src or src:FindFirstChild("Chu")
	day = day and day:IsA("GuiObject") and day or nil
	chu = chu and chu:IsA("TextLabel") and chu or nil
	local z0 = day and day.ZIndex or chu and chu ~= src and chu.ZIndex or 5
	local z1 = day and chu and chu.ZIndex or z0
	for _, c in src:GetChildren() do
		if c == day or c == chu then
			continue
		elseif BO[c.ClassName] then
			table.insert(k.bo, c)
		elseif HINH[c.ClassName] then
			-- dưới chữ / giữa phần đầy và chữ / trên cùng
			table.insert(k.lop[c.ZIndex <= z0 and 0 or c.ZIndex <= z1 and 1 or 100], sach(c, la))
		elseif c:IsA("GuiObject") or c:IsA("LuaSourceContainer") then
			table.insert(loi, la .. "/" .. c.Name .. " bị bỏ qua (trang trí chỉ dùng ImageLabel, Frame)")
		end
		k.nhuom = k.nhuom or laNhuom(c)
	end
	if chu then
		k.chu = { bo = {} }
		for _, p in CHU do
			k.chu[p] = chu[p]
		end
		for _, c in chu ~= src and chu:GetChildren() or {} do
			if c.ClassName == "UIStroke" or c.ClassName == "UIGradient" then
				table.insert(k.chu.bo, c)
			end
		end
	end
	if day then
		k.day = doc(day, la .. "/Day")
	end
	if src:IsA("ScrollingFrame") then
		k.cuon = {}
		for _, p in CUON do
			k.cuon[p] = src[p]
		end
	end
	return k
end

local function mau(ten: string)
	if khuon[ten] ~= nil then
		return khuon[ten]
	end
	local d = GOC[ten]
	local kho = lib and lib:FindFirstChild("Mau")
	local src = kho and kho:FindFirstChild(ten)
	src = src and src:IsA("GuiObject") and src or nil
	local k = src and doc(src, ten)
	if d then
		local g = doc(G.dung(d), ten)
		if k then
			-- lỡ xóa mất phần đầy, chữ, phần báo màu thì lấy lại của mẫu gốc: người chơi vẫn đọc được tình trạng
			k.day, k.chu = k.day or g.day, k.chu or g.chu
			if g.nhuom and not k.nhuom then
				k.nhuom = true
				for _, c in g.bo do
					if laNhuom(c) then
						table.insert(k.bo, c)
					end
				end
				for _, c in g.lop[0] do
					if laNhuom(c) then
						table.insert(k.lop[0], c)
					end
				end
			end
		else
			k = g
		end
	end
	khuon[ten] = k or false
	return khuon[ten]
end

-- ===== chữ =====
local function khac(f: Font): boolean
	return f.Family ~= G.FONT.Family or f.Weight ~= G.FONT.Weight or f.Style ~= G.FONT.Style
end
-- chữ cỡ cố định mà font lạ thì có thể rộng hơn khung: cho tự co lại, không bao giờ to hơn cỡ code đặt. Chữ vốn tự co thì cho co thêm
local NHO = 6
local function vua(t: any)
	if not t.Parent or not khac(t.FontFace) then
		return
	end
	local san = t:FindFirstChildOfClass("UITextSizeConstraint")
	if t.TextScaled then
		if san and san.MinTextSize > NHO then
			san:SetAttribute("NhoGoc", san.MinTextSize)
			san.MinTextSize = NHO
		end
		return
	elseif t.TextTruncate ~= Enum.TextTruncate.None then
		return
	end
	local c = new("UITextSizeConstraint", { Name = "Vua", MaxTextSize = t.TextSize }, t)
	t.TextScaled = true
	t:GetPropertyChangedSignal("TextSize"):Connect(function()
		c.MaxTextSize = t.TextSize
	end)
end
-- kiểu chữ chung, Hud.text dùng cho mọi nhãn
function G.chuChung()
	local k = mau("Chu").chu
	return k.FontFace, k.TextStrokeTransparency, k.TextStrokeColor3
end
function G.vuaSau(t: TextLabel | TextButton)
	if khac(t.FontFace) then
		task.defer(vua, t) -- đợi code đặt xong TextScaled, TextTruncate
	elseif lan > 1 then -- autotest đổi về font gốc
		local c = t:FindFirstChildOfClass("UITextSizeConstraint")
		if c and c.Name == "Vua" then
			c:Destroy()
			t.TextScaled = false
		elseif c and c:GetAttribute("NhoGoc") then
			c.MinTextSize = c:GetAttribute("NhoGoc")
		end
	end
end
local function matChu(t: any, ten: string)
	local k = mau(ten).chu
	t.FontFace, t.TextStrokeColor3 = k.FontFace, k.TextStrokeColor3
	G.vuaSau(t)
end
-- mẫu chữ riêng (ChuTieuDe, ChuThongBao...): chỉ lấy font và màu viền chữ
function G.chu(t: TextLabel, ten: string): TextLabel
	if not chuRieng[t] then
		t.Destroying:Once(function()
			chuRieng[t] = nil
		end)
	end
	chuRieng[t] = ten
	matChu(t, ten)
	return t
end

-- ===== khoác =====
local function to(i: any, mauSac: Color3)
	if i:IsA("UIStroke") then
		i.Color = mauSac
	elseif i:IsA("ImageLabel") then
		i.ImageColor3 = mauSac
	elseif i:IsA("TextLabel") then
		i.TextColor3 = mauSac
	elseif i:IsA("GuiObject") then
		i.BackgroundColor3 = mauSac
	end
end
local function sac(m): Color3
	return typeof(m) == "Color3" and m or c3(m)
end

local function them(r, i: Instance, parent: Instance)
	i.Parent = parent
	table.insert(r.them, i)
	return i
end
local function matNa(r, obj: any, k)
	obj.BackgroundColor3, obj.BackgroundTransparency, obj.BorderSizePixel = k.nen, k.trong, 0
	for _, b in k.bo do
		local c = them(r, b:Clone(), obj)
		if laNhuom(c) then
			table.insert(r.nhuom, c)
		end
	end
	for z, list in k.lop do
		if #list == 0 or obj:FindFirstChildWhichIsA("UIGridStyleLayout") then -- khung tự xếp con thì không chen thêm con lạ
			continue
		end
		-- một khung trong suốt trùm kín, tính cả phần lề chữ (UIPadding) để ảnh nền không bị thụt vào
		local le = obj:FindFirstChildOfClass("UIPadding")
		local x0, x1, y0, y1 = le and le.PaddingLeft.Offset or 0, le and le.PaddingRight.Offset or 0, le and le.PaddingTop.Offset or 0, le and le.PaddingBottom.Offset or 0
		local f = new("Frame", { Name = "TrangTri", Position = UDim2.fromOffset(-x0, -y0), Size = UDim2.new(1, x0 + x1, 1, y0 + y1), BackgroundTransparency = 1, BorderSizePixel = 0, Active = false, ZIndex = z })
		for _, c in list do
			local m = c:Clone()
			m.Parent = f
			if laNhuom(m) then
				table.insert(r.nhuom, m)
			end
		end
		them(r, f, obj)
	end
end

-- con luôn vẽ đè lên chữ của cha: có ảnh nền thì chép chữ ra một nhãn nằm trên ảnh
local SOI = { Text = 1, FontFace = 1, TextColor3 = 1, TextTransparency = 1, TextStrokeTransparency = 1, TextStrokeColor3 = 1, TextSize = 1, TextScaled = 1, TextWrapped = 1, TextXAlignment = 1, TextYAlignment = 1 }
local function guong(r, t: any, bo)
	local g = new("TextLabel", { Name = "ChuTren", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Active = false, ZIndex = 1 })
	for p in SOI do
		g[p] = t[p]
	end
	local function gioiHan()
		local cu, c = g:FindFirstChildOfClass("UITextSizeConstraint"), t:FindFirstChildOfClass("UITextSizeConstraint")
		if cu then
			cu:Destroy()
		end
		if c then
			c:Clone().Parent = g
		end
	end
	gioiHan()
	for _, b in bo do
		b:Clone().Parent = g
	end
	table.insert(r.noi, t.Changed:Connect(function(p)
		if SOI[p] then
			g[p] = t[p]
			if p == "TextSize" or p == "TextScaled" then
				task.defer(gioiHan)
			end
		end
	end))
	them(r, g, t)
end

local function apMo(obj: any, r)
	if not r.goc then
		if r.mo == 0 then
			return
		end
		r.goc = {}
		local list = {}
		if r.k.nhuom then -- có phần báo màu thì chỉ phần đó mờ đi
			list = r.nhuom
		else
			list = { obj }
			for _, i in r.them do
				if i.Name == "TrangTri" then
					table.move(i:GetDescendants(), 1, #i:GetDescendants(), #list + 1, list)
				end
			end
		end
		for _, i in list do
			if i:IsA("GuiObject") then
				local e = { BackgroundTransparency = i.BackgroundTransparency }
				if i:IsA("ImageLabel") then
					e.ImageTransparency = i.ImageTransparency
				end
				r.goc[i] = e
			end
		end
	end
	for i, e in r.goc do
		for p, v in e do
			i[p] = v + (1 - v) * r.mo
		end
	end
end

local function lam(obj: any, r)
	local k = mau(r.ten)
	local rg = r.o.rieng and mau(r.o.rieng)
	if rg then -- mẫu riêng thiếu phần đầy, chữ thì mượn của mẫu chung
		rg.day, rg.chu = rg.day or k.day, rg.chu or k.chu
		k = rg
	end
	r.k = k
	matNa(r, obj, k)
	if r.o.day and k.day then
		matNa(r, r.o.day, k.day)
		r.o.day.ClipsDescendants = k.day.cat
	end
	if k.cuon and obj:IsA("ScrollingFrame") then
		for p, v in k.cuon do
			obj[p] = v
		end
	end
	local t = k.chu and (r.o.chu or (obj:IsA("TextButton") or obj:IsA("TextLabel")) and obj)
	if t then
		for _, p in CHU do
			t[p] = k.chu[p]
		end
		if r.giau then
			t.TextTransparency, t.TextStrokeTransparency = 1, 1
		end
		G.vuaSau(t)
		if t == obj and (#k.lop[0] > 0 or #k.chu.bo > 0) then
			guong(r, t, k.chu.bo)
		elseif t ~= obj then
			for _, b in k.chu.bo do
				them(r, b:Clone(), t)
			end
		end
	end
	if r.mauSac then
		for _, i in r.nhuom do
			to(i, r.mauSac)
		end
	end
	apMo(obj, r)
end
local function go(r)
	for _, c in r.noi do
		c:Disconnect()
	end
	for _, i in r.them do
		i:Destroy()
	end
	r.noi, r.them, r.nhuom, r.goc = {}, {}, {}, nil
end

function G.da(obj: any, ten: string, o: any?): any
	local r = dang[obj]
	if not r then
		r = { o = o or {}, noi = {}, them = {}, nhuom = {}, mo = 0 }
		dang[obj] = r
		obj.Destroying:Once(function()
			dang[obj] = nil
		end)
	end
	if o and o.mau then
		G.nhuom(obj, o.mau)
	end
	if r.ten ~= ten then
		go(r)
		r.ten = ten
		lam(obj, r)
	end
	return obj
end

-- màu báo tình trạng: tô các phần tên bắt đầu bằng Nhuom
function G.nhuom(obj: Instance, m)
	local r = dang[obj]
	local c = sac(m)
	if r and r.mauSac ~= c then
		r.mauSac = c
		for _, i in r.nhuom do
			to(i, c)
		end
	end
end
-- mờ đi k phần (0 = như mẫu, 1 = mất hẳn): đang chờ dùng lại, đang nháy
function G.mo(obj: Instance, k: number)
	local r = dang[obj]
	if r and r.mo ~= k then
		r.mo = k
		apMo(obj, r)
	end
end
-- độ trong của nền theo mẫu
function G.trong(obj: Instance): number
	return dang[obj] and dang[obj].k.trong or 0
end
-- nút đã có icon thì cất chữ đi (Text vẫn giữ, chỗ khác còn đọc)
function G.giauChu(obj: any, on: boolean)
	local r = dang[obj]
	if r and (r.giau == true) ~= on then
		r.giau = on
		obj.TextTransparency = on and 1 or r.k.chu.TextTransparency
		obj.TextStrokeTransparency = on and 1 or r.k.chu.TextStrokeTransparency
	end
end

-- ===== icon =====
function G.icon(parent: Instance?, ten: string, props): ImageLabel?
	if not anh[ten] then
		return nil
	end
	local i = anh[ten]:Clone()
	i.Name, i.AnchorPoint, i.Position, i.Size, i.Rotation, i.BackgroundTransparency, i.Visible, i.ZIndex = "Icon", Vector2.zero, UDim2.new(), UDim2.fromScale(1, 1), 0, 1, true, 1
	for k, v in props or {} do
		(i :: any)[k] = v
	end
	i.Parent = parent
	return i
end
-- fn chạy mỗi khi có thêm icon tải xong (hoặc đổi file): vẽ lại chỗ đang dùng chữ
function G.nghe(fn)
	table.insert(ngheAnh, fn)
end
local function bao()
	for _, fn in ngheAnh do
		task.spawn(fn)
	end
end

-- chỉ dùng ảnh đã tải được thật. Ảnh chưa cấp quyền cho game thì vẫn là chữ, và báo tên ra
local function taiAnh(luot: number)
	local viec, hong = {}, {}
	local icon, kho = lib and lib:FindFirstChild("Icon"), lib and lib:FindFirstChild("Mau")
	for _, d in Theme.ICON do
		local i = icon and icon:FindFirstChild(d[1])
		if i and i:IsA("ImageLabel") and i.Image ~= "" then
			table.insert(viec, { i = i, ten = d[1], la = d[1] })
		end
	end
	for _, i in kho and kho:GetDescendants() or {} do
		if i:IsA("ImageLabel") and i.Image ~= "" then
			local cha = i
			while cha.Parent ~= kho do
				cha = cha.Parent
			end
			table.insert(viec, { i = i, la = cha.Name .. "/" .. i.Name })
		end
	end
	local con, moi = #viec, false
	for _, v in viec do
		task.spawn(function()
			local ok = false
			pcall(function()
				ContentProvider:PreloadAsync({ v.i }, function(_, st)
					ok = st == Enum.AssetFetchStatus.Success
				end)
			end)
			con -= 1
			if not ok then
				table.insert(hong, v.la)
			elseif v.ten and luot == lan then
				anh[v.ten] = sach(v.i, v.la)
				moi = true
			end
		end)
	end
	while luot == lan and (con > 0 or moi) do
		if moi then
			moi = false
			bao()
		end
		task.wait(0.3)
	end
	if #hong > 0 and luot == lan then
		table.sort(hong)
		warn("[DO HOA] GiaoDien: ảnh không tải được (chưa cấp quyền cho game?), tạm dùng hình cũ: " .. table.concat(hong, ", "))
	end
end

-- đổi cả bộ mẫu. x = nil: không có file. Lúc vào game gọi 1 lần, autotest gọi để thử mẫu lạ
function G.nap(x: Instance?)
	local cu = khuon.Chu and khuon.Chu.chu.FontFace
	lib, lan = x, lan + 1
	table.clear(khuon)
	table.clear(anh)
	table.clear(loi)
	local thieu = {}
	local kho, icon = x and x:FindFirstChild("Mau"), x and x:FindFirstChild("Icon")
	for _, d in Theme.KHUNG do
		local m = kho and kho:FindFirstChild(d.ten)
		if not (m and m:IsA("GuiObject")) then
			table.insert(thieu, d.ten)
		end
		mau(d.ten)
	end
	for _, d in Theme.ICON do
		local i = icon and icon:FindFirstChild(d[1])
		if not d.moi and not (i and i:IsA("ImageLabel")) then
			table.insert(thieu, d[1])
		end
	end
	if not x then
		warn("[DO HOA] Thiếu art/GiaoDien.rbxm: giao diện dùng hình gốc trong code")
	elseif #thieu + #loi > 0 then
		warn("[DO HOA] GiaoDien: " .. (#thieu > 0 and "thiếu mẫu, dùng hình gốc: " .. table.concat(thieu, ", ") .. ". " or "") .. table.concat(loi, "; "))
	end
	for obj, r in dang do
		go(r)
		lam(obj, r)
	end
	local gui = cu and Players.LocalPlayer:FindFirstChild("PlayerGui")
	local font = mau("Chu").chu.FontFace
	for _, t in gui and cu ~= font and gui:GetDescendants() or {} do
		if (t:IsA("TextLabel") or t:IsA("TextButton")) and t.FontFace == cu then
			t.FontFace = font
			G.vuaSau(t)
		end
	end
	for t, ten in chuRieng do
		matChu(t, ten)
	end
	bao()
	task.spawn(taiAnh, lan)
end

-- cho autotest: mẫu đã đọc của một tên, và số khung đang khoác
function G.debug()
	local n = 0
	for _ in dang do
		n += 1
	end
	return { mau = mau, doc = doc, so = n, anh = anh, lib = lib }
end

-- file mẫu tới cùng lúc với game: đợi chép xong (không quá 8 giây) để khỏi đọc nhầm nửa chừng thành "thiếu mẫu"
local t0 = os.clock()
while not game:IsLoaded() and os.clock() - t0 < 8 do
	task.wait()
end
local doHoa = ReplicatedStorage:FindFirstChild("DoHoa")
G.nap(doHoa and doHoa:FindFirstChild("GiaoDien"))

return G
