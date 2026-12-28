-- CHỈ có trong place test chayUi: chụp mọi khung giao diện ra chữ (để so trước / sau), thử mẫu lạ, bỏ mẫu, soi nút còn bấm được không
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LogService = game:GetService("LogService")
local me = game:GetService("Players").LocalPlayer
local loiHinh = {} -- mọi dòng [DO HOA] từ lúc vào game
for _, m in LogService:GetLogHistory() do
	if m.message:find("[DO HOA]", 1, true) then table.insert(loiHinh, m.message) end
end
LogService.MessageOut:Connect(function(m)
	if m:find("[DO HOA]", 1, true) then table.insert(loiHinh, m) end
end)
local rf = ReplicatedStorage:WaitForChild("ThuUi", 60)
local function mod(name) return require(me.PlayerScripts:FindFirstChild(name, true)) end
local H, U, Lang = mod("Hud"), mod("BagUi"), require(ReplicatedStorage.Shared.Lang)
local G = me.PlayerScripts:FindFirstChild("GiaoDien", true) and mod("GiaoDien") -- bản cũ chưa có
local goc0 = H.root.Position
local cmd = {}

-- ===== chụp ra chữ: mỗi thứ thật sự vẽ ra là 1 dòng, theo đúng thứ tự vẽ =====
local function so(v, k) return math.round(v * (k or 10)) / (k or 10) end
local function mau(c) return ("%d,%d,%d"):format(math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255)) end
local function chup(goc: Instance, o: Vector2, out)
	local list = {}
	for _, x in goc:GetChildren() do
		if x:IsA("GuiObject") and x.Visible then table.insert(list, x) end
	end
	local thu = {}
	for i, x in list do thu[x] = i end
	table.sort(list, function(a, b)
		if a.ZIndex ~= b.ZIndex then return a.ZIndex < b.ZIndex end
		return thu[a] < thu[b]
	end)
	for _, x: any in list do
		local p, s = x.AbsolutePosition - o, x.AbsoluteSize
		local d = {}
		local goc2, vien = x:FindFirstChildOfClass("UICorner"), x:FindFirstChildOfClass("UIStroke")
		local tron = goc2 and so(goc2.CornerRadius.Scale * math.min(s.X, s.Y) + goc2.CornerRadius.Offset) or 0
		if x.BackgroundTransparency < 1 then
			table.insert(d, ("nền %s trong %s bo %s"):format(mau(x.BackgroundColor3), so(x.BackgroundTransparency, 100), tron))
			if x.BorderSizePixel > 0 and not goc2 then table.insert(d, "VIỀN CŨ") end
		end
		if vien and vien.Enabled and vien.Transparency < 1 then
			table.insert(d, ("viền %s dày %s trong %s bo %s"):format(mau(vien.Color), so(vien.Thickness), so(vien.Transparency, 100), tron))
		end
		if (x:IsA("TextLabel") or x:IsA("TextButton")) and x.Text ~= "" and x.TextTransparency < 1 then
			local g = x:FindFirstChildOfClass("UITextSizeConstraint")
			table.insert(d, ("chữ '%s' %s trong %s bóng %s %s font %s %s cỡ %s căn %s %s"):format((x.Text:gsub("%d+", "#"):gsub("\n", "/")), mau(x.TextColor3), so(x.TextTransparency, 100), mau(x.TextStrokeColor3), so(x.TextStrokeTransparency, 100),
				x.FontFace.Family:match("[^/]+$"), x.FontFace.Weight.Name, x.TextScaled and ("co %s-%s"):format(g and g.MinTextSize or 0, g and g.MaxTextSize or 0) or so(x.TextSize), x.TextXAlignment.Name, x.TextTruncate.Name))
		end
		if x:IsA("ImageLabel") then table.insert(d, "ảnh " .. x.Image) end
		if x:IsA("ViewportFrame") then table.insert(d, "hình 3D") end
		if x:IsA("ScrollingFrame") then table.insert(d, ("cuộn %s %s %s"):format(mau(x.ScrollBarImageColor3), so(x.ScrollBarThickness), so(x.ScrollBarImageTransparency))) end
		if x:IsA("GuiButton") then table.insert(d, "nút " .. x.Name .. (x.AutoButtonColor and " tự sáng" or "")) end
		if #d > 0 then
			table.insert(out, ("%s,%s %sx%s xoay %s | %s"):format(so(p.X), so(p.Y), so(s.X), so(s.Y), so(x.AbsoluteRotation), table.concat(d, " ; ")))
		end
		chup(x, o, out)
	end
end
local function manHinh(out, ten: string)
	local d, loc = {}, {}
	chup(H.gui, H.root.AbsolutePosition, d)
	for _, l in d do -- bỏ câu gợi ý tự hiện theo giờ, mũi tên gục đang nháy thì coi như không nháy
		if not (l:find("Bản đồ có #", 1, true) or l:find("Chìa mở lối", 1, true) or l:find("lesser bosses,", 1, true) or l:find("Shortcut keys", 1, true)) then
			table.insert(loc, (l:gsub("nền 240,92,70 trong 0.35", "nền 240,92,70 trong 0")))
		end
	end
	out[ten] = loc
end

local function dat(w: number, h: number, cham: boolean, code: string)
	H.setLang(code)
	H.touch = cham
	H.root.Size = UDim2.fromOffset(w, h)
	task.wait(0.2)
	H.layout(w, h)
	task.wait(0.15)
end
local that = H.touch
local function tra()
	H.setLang("vi")
	H.touch = that
	H.root.Size = UDim2.fromScale(1, 1)
	task.wait(0.15)
	H.layout(H.root.AbsoluteSize.X, H.root.AbsoluteSize.Y)
end
local BANG = { "tui", "tru", "thuong", "thay", "buon", "cho", "ren", "lo", "bia", "am" }
local HERO = require(ReplicatedStorage.Shared.NhanVat).ORDER
-- đồ dùng giả trong túi để hiện ô đồ dùng
local function choDo()
	local s = U.state()
	if s then s.dung = { { id = "theluc", n = 3 }, { id = "dao", n = 8 }, { id = "bom", n = 1 }, { id = "suong", n = 2 } } end
	task.wait(0.35)
end
-- đi hết các cảnh, mỗi cảnh gọi fn(tên)
local function diHet(fn)
	local Mate, Run, Sanh, SuKien, Map, Gy, Dung = mod("MateView"), mod("RunView"), mod("SanhView"), mod("SuKienView"), mod("BanDoView"), mod("HuongDan"), mod("DoDungView")
	U.close()
	choDo()
	fn("đang chơi")
	H.banner("THÔNG BÁO THỬ", 1)
	fn("thông báo")
	H.banner("", 0)
	for i, f in { { "TienPhong", 0, 100 }, { "ThoSan", 5, 40 }, { "ThoKhacAn", 0, 99, 1 }, { "KichSi", 1, 100 } } do -- nhân vật, còn hồi mấy giây, điểm chiêu cuối
		H.hero({ mods = { hero = f[1] }, skillAt = 100 + f[2], ult = f[3], seal = f[4] or 0, mask = "do" }, { cd = 10 }, 100)
		fn("nhân vật " .. f[1])
	end
	for _, now in { 0, 0.5 } do
		H.threat(0.7, now)
		fn("mũi tên báo đòn " .. now)
	end
	H.threat(nil, 0)
	Mate.demo(true)
	fn("đồng đội")
	Mate.demo(false)
	Run.demo(true)
	fn("tổng kết")
	Run.demo(false)
	for _, name in { "lobby", "camp", "dawn" } do
		Sanh.demo(name)
		fn("sảnh " .. name)
	end
	Sanh.demo(nil)
	SuKien.demo(true)
	fn("sự kiện")
	mod("CoQuanView").demo(true) -- cả hai dòng cùng hiện
	fn("giữ chuông")
	mod("CoQuanView").demo(false)
	SuKien.demo(false)
	Gy.force = "tru"
	task.wait(0.4)
	fn("gợi ý")
	Gy.force = nil
	task.wait(0.3)
	Map.set(true)
	task.wait(0.3)
	fn("bản đồ to")
	Map.set(false)
	task.wait(0.1)
	for _, name in BANG do
		U.demo(name)
		task.wait(0.1)
		fn("bảng " .. name)
	end
	U.close() -- đã dâng Vật Tế: 4 món
	U.open("thuong", { id = 2, kind = "thuong", options = {
		{ kind = "vukhi", item = { id = "KiemBan", tier = 4, fx = "giap", val = 0.09, chat = "doc" } }, { kind = "bua", fx = "giap", val = 0.09 },
		{ kind = "bua", fx = "theluc", val = 0.18 }, { kind = "vukhi", item = { id = "GuomDai", tier = 4, fx = "theluc", val = 0.18, chat = "bang" } },
	} }, true)
	task.wait(0.1)
	fn("bảng thuong 4 món")
	for _, id in HERO do
		U.demo("nhanvat")
		Sanh.view(id)
		task.wait(0.1)
		fn("bảng nhân vật " .. id)
	end
	Sanh.view(nil)
	U.close()
	task.wait(0.1)
end
local MAN = { { 1280, 662, false, "vi" }, { 1280, 662, false, "en" }, { 667, 317, true, "vi" }, { 568, 262, true, "en" }, { 1024, 710, true, "vi" } }
function cmd.chup(i: number)
	local m, out = MAN[i], {}
	workspace:SetAttribute("BoCuc", 7) -- ở máy mình thôi: bản đồ vẽ đúng 1 kiểu để so được
	dat(m[1], m[2], m[3], m[4])
	task.wait(0.6)
	diHet(function(ten) manHinh(out, ten) end)
	-- bảng treo trên đầu, và nút cài đặt ở thanh trên
	for _, g in H.gui:GetDescendants() do
		if g:IsA("BillboardGui") then
			local f = g:FindFirstChildWhichIsA("GuiObject")
			local was = f and f.Visible
			if f then f.Visible = true end
			local d = {}
			chup(g, Vector2.zero, d)
			out["treo " .. g.Name] = d
			if f then f.Visible = was end
		end
	end
	local d, g = {}, me.PlayerGui.NutAm
	chup(g, g:FindFirstChildWhichIsA("GuiButton").AbsolutePosition, d)
	out["nút cài đặt"] = d
	tra()
	return out
end

-- ===== các bộ mẫu để thử =====
local goc = ReplicatedStorage.DoHoa:FindFirstChild("GiaoDien")
local ANH = "rbxasset://textures/ui/GuiImagePlaceholder.png"
function cmd.nap(kieu: string)
	table.clear(loiHinh)
	local x = kieu ~= "khong" and goc and goc:Clone() or nil
	if kieu == "la" then -- người vẽ mạnh tay: đổi hết màu, font rất rộng, ảnh phủ kín ở dưới và trên, quên tắt Active, lỡ chép cả script, nút
		local n = 0
		for _, m in x.Mau:GetChildren() do
			n += 1
			m.BackgroundColor3 = Color3.fromHSV(n * 0.37 % 1, 0.8, 0.7)
			m.Active = true
			if m:FindFirstChildOfClass("UICorner") then m:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 11) end
			local a = Instance.new("ImageLabel")
			a.Name, a.Image, a.Size, a.Active, a.ScaleType, a.SliceCenter, a.Parent = "AnhNen", ANH, UDim2.fromScale(1, 1), true, Enum.ScaleType.Slice, Rect.new(8, 8, 24, 24), m
			local b = a:Clone()
			b.Name, b.ZIndex, b.ImageTransparency, b.BackgroundTransparency, b.Parent = "AnhTren", 20, 0.8, 1, m
			local nut = Instance.new("ImageButton")
			nut.Size, nut.ZIndex, nut.Parent = UDim2.fromScale(1, 1), 30, a
			Instance.new("LocalScript", a)
			for _, t in { m, m:FindFirstChild("Chu") } do
				if t:IsA("TextLabel") then
					t.FontFace = Font.new("rbxasset://fonts/families/Michroma.json", Enum.FontWeight.Bold)
					Instance.new("UIStroke", t).Thickness = 1.5
				end
			end
		end
		local b, c = x.Mau.Bang:Clone(), x.Mau.NutTron:Clone() -- mẫu riêng cho bảng túi, nút né. Nút né quên mất chữ
		b.Name, b.BackgroundColor3, b.Parent = "Bang_tui", Color3.new(1, 0, 1), x.Mau
		c.Chu:Destroy()
		c.Name, c.BackgroundColor3, c.Parent = "Nut_Ne", Color3.new(0, 1, 1), x.Mau
		for _, i in x.Icon:GetChildren() do i.Image = ANH end
	elseif kieu == "thieu" then -- xóa lẻ tẻ: cả mẫu, phần đầy, chữ, phần báo màu, một icon; sai loại; ảnh không có thật
		for _, ten in { "Nut", "ThanhMau", "MuiTenSuong", "Chu" } do x.Mau[ten]:Destroy() end
		x.Mau.ThanhBoss.Day:Destroy()
		x.Mau.NutChinh.Chu:Destroy()
		x.Mau.TheVien.Nhuom:Destroy()
		x.Mau.MuiTen.NhuomNen:Destroy()
		x.Mau.Bang:Destroy()
		Instance.new("Folder", x.Mau).Name = "Bang"
		x.Icon.Du_dao:Destroy()
		x.Icon.Nut_Ne.Image = "rbxassetid://1"
	end
	local t0 = os.clock()
	G.nap(x)
	local ms = (os.clock() - t0) * 1000
	task.wait(kieu == "goc" and 0.5 or 3)
	return { ms = ms, loi = loiHinh, anh = (function() local n = 0 for _ in G.debug().anh do n += 1 end return n end)(), so = G.debug().so }
end
function cmd.loiHinh() return loiHinh end
function cmd.coFile() return goc ~= nil end

-- mẫu trong file so với mẫu gốc trong code: từng thuộc tính
function cmd.khopGoc()
	local sai = {}
	local function gan(a, b)
		if typeof(a) == "number" and typeof(b) == "number" then return math.abs(a - b) < 1e-4 end
		if typeof(a) == "Color3" and typeof(b) == "Color3" then return math.abs(a.R - b.R) + math.abs(a.G - b.G) + math.abs(a.B - b.B) < 1e-3 end
		return a == b
	end
	local function soMot(la, a, b)
		if a.ClassName ~= b.ClassName then table.insert(sai, la .. " khác loại") return end
		local ps = a:IsA("GuiObject") and { "BackgroundColor3", "BackgroundTransparency", "BorderSizePixel", "ZIndex", "Rotation", "AnchorPoint" } or a:IsA("UIStroke") and { "Color", "Thickness", "Transparency", "ApplyStrokeMode", "LineJoinMode", "Enabled" } or a:IsA("UICorner") and { "CornerRadius" } or {}
		if a:IsA("TextLabel") then for _, p in { "FontFace", "TextColor3", "TextTransparency", "TextStrokeTransparency", "TextStrokeColor3", "Text" } do table.insert(ps, p) end end
		if a:IsA("ScrollingFrame") then table.insert(ps, "ScrollBarImageColor3") end
		for _, p in ps do if not gan(a[p], b[p]) then table.insert(sai, ("%s.%s %s / %s"):format(la, p, tostring(a[p]), tostring(b[p]))) end end
		if #a:GetChildren() ~= #b:GetChildren() then table.insert(sai, la .. " khác số con") end
		for _, c in b:GetChildren() do
			local d = a:FindFirstChild(c.Name)
			if d then soMot(la .. "/" .. c.Name, d, c) else table.insert(sai, la .. " thiếu " .. c.Name) end
		end
	end
	local T = require(ReplicatedStorage.Shared.Theme)
	for _, d in T.KHUNG do
		local a = goc.Mau:FindFirstChild(d.ten)
		if a then soMot(d.ten, a, G.dung(d)) else table.insert(sai, "thiếu " .. d.ten) end
	end
	local n = 0
	for _, d in T.ICON do
		local i = goc.Icon:FindFirstChild(d[1])
		n += (i or not d.moi) and 1 or 0 -- icon mới, file chưa có: không tính
		if not i and not d.moi or i and i.Image ~= "" then table.insert(sai, "icon " .. d[1]) end
	end
	return { sai = sai, mau = #T.KHUNG, icon = n }
end

-- ===== nút còn bấm được, chữ còn vừa, cỡ từ 44 =====
local function hien(d)
	while d and d ~= H.root do
		if d:IsA("GuiObject") and not d.Visible then return false end
		d = d.Parent
	end
	return true
end
-- thứ đầu tiên nhận cú bấm ở điểm này
local function nhan(x: number, y: number)
	for _, g in me.PlayerGui:GetGuiObjectsAtPosition(x, y) do
		if g:IsA("GuiButton") or g.Active then return g end
	end
	return nil
end
-- cửa sổ Studio nhỏ hơn cỡ đang thử thì phần thò ra ngoài khung nhìn không dò được cú bấm (máy trả về rỗng): dời cả giao diện cho nút lọt vào khung nhìn
local dichX, dichY = 0, 0
local ngoai, rong = 0, 0 -- mấy nút nằm ngoài khung nhìn, trong đó mấy nút dò tại chỗ thì máy trả về rỗng
local function dich(x: number, y: number)
	if dichX ~= x or dichY ~= y then
		dichX, dichY = x, y
		H.root.Position = UDim2.fromOffset(goc0.X.Offset + x, goc0.Y.Offset + y)
		task.wait(0.1)
	end
end
local function choThay(d)
	local nhin = H.gui.AbsoluteSize
	local p, s = d.AbsolutePosition - H.gui.AbsolutePosition, d.AbsoluteSize
	if p.X >= 0 and p.Y >= 0 and p.X + s.X <= nhin.X and p.Y + s.Y <= nhin.Y then return end
	if p.X - dichX >= 0 and p.Y - dichY >= 0 and p.X - dichX + s.X <= nhin.X and p.Y - dichY + s.Y <= nhin.Y then return dich(0, 0) end
	ngoai += 1
	if #me.PlayerGui:GetGuiObjectsAtPosition(p.X + H.gui.AbsolutePosition.X + s.X / 2, p.Y + H.gui.AbsolutePosition.Y + s.Y / 2) == 0 then rong += 1 end
	dich(math.min(0, nhin.X - H.root.AbsoluteSize.X), math.min(0, nhin.Y - H.root.AbsoluteSize.Y))
end
function cmd.soi(w: number, h: number, cham: boolean, code: string)
	dat(w, h, cham, code)
	ngoai, rong = 0, 0
	local xau, nut, chu = {}, 0, 0
	diHet(function(ten)
		task.wait(0.1) -- khung vừa hiện, đợi máy xếp xong mới dò được cú bấm
		for _, d: any in H.root:GetDescendants() do
			if not d:IsA("GuiObject") or not hien(d) then continue end
			local cuon = d:FindFirstAncestorWhichIsA("ScrollingFrame")
			if d:IsA("GuiButton") then
				nut += 1
				local p, s = d.AbsolutePosition, d.AbsoluteSize
				if cham and math.min(s.X, s.Y) < 43.5 then table.insert(xau, ("%s: %s nhỏ %.0fx%.0f"):format(ten, d.Name, s.X, s.Y)) end
				if d:FindFirstAncestor("KhungNhin") or d.Name == "KhungNhin" then continue end
				choThay(d)
				p, s = d.AbsolutePosition, d.AbsoluteSize
				for _, q in { { 0.5, 0.5 }, { 0.2, 0.5 }, { 0.8, 0.5 }, { 0.5, 0.2 }, { 0.5, 0.8 } } do
					local x, y = p.X + s.X * q[1], p.Y + s.Y * q[2]
					if cuon and (y < cuon.AbsolutePosition.Y + 1 or y > cuon.AbsolutePosition.Y + cuon.AbsoluteSize.Y - 1) then continue end
					local g = nhan(x, y)
					if g == nil then -- nút vừa đổi ẩn / hiện ở nhịp này (đồ dùng ở sảnh): đợi 1 nhịp rồi dò lại
						task.wait(0.15)
						if not d:IsDescendantOf(H.root) or not hien(d) then break end
						g = nhan(x, y)
					end
					-- bảng, bản đồ mở to phủ lên nút ở dưới là đúng ý. Chỉ bắt thứ con của chính nút, hoặc hình trang trí
					if g ~= d and (g == nil or g:IsDescendantOf(d) or g:FindFirstAncestor("TrangTri") or g.Name == "TrangTri" or g.Name == "ChuTren") then
						table.insert(xau, ("%s: bấm %s lại trúng %s"):format(ten, d.Name, g and g:GetFullName():sub(-50) or "không gì"))
						break
					end
				end
			end
			if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" and d.TextTransparency < 1 and d.TextTruncate == Enum.TextTruncate.None and d.AbsoluteSize.X > 0 then
				chu += 1
				if not d.TextFits then table.insert(xau, ("%s: chữ tràn %s '%s' (%.0fx%.0f trong %.0fx%.0f)"):format(ten, d.Name, d.Text, d.TextBounds.X, d.TextBounds.Y, d.AbsoluteSize.X, d.AbsoluteSize.Y)) end
			end
		end
		dich(0, 0)
	end)
	tra()
	return { nhin = ("%dx%d, %d lần phải dời giao diện vì nút thò ra ngoài, dò tại chỗ thì %d lần trả về rỗng"):format(H.gui.AbsoluteSize.X, H.gui.AbsoluteSize.Y, ngoai, rong), xau = xau, nut = nut, chu = chu }
end

-- mẫu lạ mà tình trạng vẫn đọc được
function cmd.tinhTrang()
	local ra = {}
	local function luc(hero, cho, ult)
		H.hero({ mods = { hero = hero }, skillAt = 100 + cho, ult = ult, seal = 0, mask = "do" }, { cd = 10 }, 100)
		local a, b = H.buttons.KyNang, H.buttons.ChieuCuoi
		return { a = a.BackgroundColor3, b = b.BackgroundColor3, so = a.Chu.Visible and a.Chu.Text or "", pt = b.Chu.Visible and b.Chu.Text or "", day = b.Day.Size.X.Scale, icon = a:FindFirstChild("Icon") ~= nil, mo = a:FindFirstChild("Icon") and a.Icon.ImageTransparency }
	end
	ra.cho, ra.san = luc("ThoSan", 4, 40), luc("ThoSan", 0, 100)
	local D = mod("DoDungView").debug()
	local trong = function(b) return b.BackgroundTransparency, b.TrangTri.AnhNen.ImageTransparency end
	G.mo(D.slots[1], 0)
	local a1, a2 = trong(D.slots[1])
	G.mo(D.slots[1], 7 / 15)
	local b1, b2 = trong(D.slots[1])
	G.mo(D.slots[1], 0)
	local c1, c2 = trong(D.slots[1])
	ra.o = { a1, a2, b1, b2, c1, c2 }
	U.demo("tui")
	ra.rieng = H.root:FindFirstChild("Bang_tui").BackgroundColor3 == Color3.new(1, 0, 1) and H.buttons.Ne.BackgroundColor3 == Color3.new(0, 1, 1)
	U.demo("tru")
	local p = H.root:FindFirstChild("Bang_tru")
	ra.rieng = ra.rieng and p.BackgroundColor3 ~= Color3.new(1, 0, 1) and H.buttons.Do.BackgroundColor3 ~= Color3.new(0, 1, 1)
	ra.chinh = p.LenCap.BackgroundColor3
	ra.chuTren = p.LenCap:FindFirstChild("ChuTren") and p.LenCap.ChuTren.Text == p.LenCap.Text
	U.close()
	local thu = U.btn(H.root, "ThuTat", 0, 0, 100, 44, "x", "tat", nil)
	ra.tat = thu.BackgroundColor3
	thu:Destroy()
	local the = U.box(H.root, 0, 0, 100, 44, { 10, 200, 30 })
	ra.vien = the.Nhuom.Color
	the:Destroy()
	return ra
end
-- mở đi mở lại một bảng: mất bao lâu, có để lại rác không
function cmd.nang(ten: string, n: number)
	U.close()
	task.wait(0.1)
	local truoc, so0 = #H.gui:GetDescendants(), G and G.debug().so or 0
	local t0, lau = os.clock(), 0
	for _ = 1, n do
		local t1 = os.clock()
		U.demo(ten)
		lau = math.max(lau, os.clock() - t1)
	end
	local ms = (os.clock() - t0) * 1000 / n
	U.close()
	task.wait(0.3)
	return { ms = ms, lau = lau * 1000, rac = #H.gui:GetDescendants() - truoc, so = (G and G.debug().so or 0) - so0 }
end

rf.OnClientInvoke = function(name, ...) return cmd[name](...) end
rf:SetAttribute("San", true)
