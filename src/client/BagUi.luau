-- Giao diện đồ: dòng cấp + nút TÚI, dòng báo nhỏ, 6 bảng: "tui" (túi), "tru" (trụ chuông), "thuong" (chọn thưởng), "thay" (túi đầy),
-- "buon" (lái buôn ở trại nghỉ), "cho" (lái buôn ngoài map), "ren" (lò rèn). Phần khác thêm bảng của mình bằng U.add (SanhView: "lo", "bia", AmThanh: "am" = cài đặt).
-- Bảng dựng lại mỗi lần mở và xóa hẳn khi đóng. Chỉ hiện trạng thái server gửi, bấm nút là gửi yêu cầu.
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage").Shared
local K = require(Shared.LootLogic)
local Level = require(Shared.LevelLogic)
local C = require(Shared.CombatConfig)
local DoKho = require(Shared.DoKhoLogic)
local RunView = require(script.Parent.RunView)
local AmThanh = require(script.Parent.AmThanh)
local DoDungView = require(script.Parent.DoDungView)
local Dung = require(Shared.DoDungLogic)
local Chat = require(Shared.ChatLogic)

local U = {}
local ctx, Hud, Lang, Theme, channel
local S = nil -- gói trạng thái mới nhất từ server
local cur = nil -- { name, id (món đang chờ), demo, at (chỗ đứng lúc mở) }
local panel, sign = nil, ""
local strip, bagBtn, capLabel, soulLabel, toastLabels, toastBox
local toasts = {} -- { text, color, till }
local shown = {} -- món chờ đã tự mở bảng 1 lần rồi
local pulseTill = 0
local closeCtx

local TIER = { { 176, 154, 132 }, { 168, 194, 216 }, { 238, 238, 250 }, { 200, 146, 255 } } -- màu chữ 4 bậc (luôn kèm tên bậc)
local MO = { 150, 148, 142 }
local SIZE = { tui = { 760, 400 }, tru = { 480, 310 }, thuong = { 740, 330 }, thay = { 760, 400 }, buon = { 720, 360 }, cho = { 760, 400 }, ren = { 700, 300 } }
local TITLE = { tui = "T_TUI", tru = "T_TRU", thuong = "T_THUONG", thay = "T_THAY", buon = "T_BUON", cho = "T_CHO", ren = "T_REN" }
local SPOT = { tru = true, buon = true, cho = true, ren = true } -- bảng của đồ đặt ở 1 chỗ: đi xa thì tự đóng
local extra = {} -- [tên] = { draw, sign } của bảng do phần khác thêm
local loose = {} -- bảng mở lúc nào cũng được, kể cả đang gục hay đang đánh boss

-- dữ liệu giả dài nhất cho autotest
local FAKE = {
	match = 0, level = 9, souls = 99999, kills = 120, equip = 1, prayed = 2, opened = {}, chapels = {}, stones = 1, keys = 2, te = 1,
	shop = { flask = false, charms = { { fx = "giap", val = 0.09, sold = false }, { fx = "theluc", val = 0.18, sold = true }, { fx = "nere", val = 0.13, sold = false } } },
	weapons = {
		{ id = "KiemBan", tier = 4, fx = "giap", val = 0.09, chat = "thanh" }, { id = "GuomDai", tier = 4, fx = "theluc", val = 0.18, chat = "doc" },
		{ id = "LuoiHai", chat = "bang", tier = 3, fx = "nere", val = 0.1 }, { id = "ChuyDai", tier = 1 },
	},
	dung = { { id = "theluc", n = 3 }, { id = "dao", n = 8 }, { id = "hoisinh", n = 1 }, { id = "suong", n = 2 } },
	cho = { name = "LaiBuon1", hiem = true, list = {
		{ what = "da", gia = 170, left = 3 }, { what = "chia", gia = 380, left = 1 }, { what = "bua", fx = "giap", val = 0.09, gia = 420, left = 0 },
		{ what = "bua", fx = "theluc", val = 0.18, gia = 420, left = 1 }, { what = "do", id = "hoisinh", n = 1, gia = 400, left = 2 }, { what = "vukhi", item = { id = "KiemBan", tier = 4, fx = "giap", val = 0.09, chat = "doc" }, gia = 900, left = 1 },
	} },
	charms = { { fx = "domsang", val = 0.24 }, { fx = "hutmau", val = 11 }, { fx = "mau", val = 0.13 } },
	pending = {
		{ id = 1, kind = "thay", item = { id = "KiemBan", tier = 4, fx = "giap", val = 0.09, chat = "bang" } },
		{ id = 2, kind = "thuong", options = {
			{ kind = "vukhi", item = { id = "KiemBan", tier = 4, fx = "giap", val = 0.09, chat = "doc" } }, { kind = "bua", fx = "giap", val = 0.09 }, { kind = "bua", fx = "theluc", val = 0.18 },
		} },
	},
}

-- số bình thật ở độ khó này (Sương Đặc bậc cao bớt bình, xem DoKhoLogic)
local function flasksOf(n: number): number
	return DoKho.flasks(n, workspace:GetAttribute("BacKho") or 0)
end

local function view()
	return cur and cur.demo and FAKE or S
end

-- ===== mảnh ghép =====
-- chữ tự co trong khoảng 10..max để vừa khung ở cả 2 thứ tiếng
local function lab(parent, x: number, y: number, w: number, h: number, str: string, max: number, color, align): TextLabel
	local t = Hud.text({
		Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), Text = str, TextScaled = true, TextWrapped = true,
		TextColor3 = Hud.rgb(color or Theme.CHU), TextXAlignment = align or Enum.TextXAlignment.Left,
	}, parent)
	Hud.new("UITextSizeConstraint", { MaxTextSize = max, MinTextSize = 10 }, t)
	return t
end

local LOOK = { thuong = "Nut", chinh = "NutChinh", tat = "NutTat", dong = "NutDong" } -- mẫu trong art/GiaoDien
local function btn(parent, name: string, x: number, y: number, w: number, h: number, str: string, look: string, fn): TextButton
	local off = look == "tat"
	local b = Hud.text({
		Name = name, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), Text = str, TextScaled = true, TextWrapped = true, AutoButtonColor = not off,
	}, parent, "TextButton")
	Hud.new("UITextSizeConstraint", { MaxTextSize = 15, MinTextSize = 10 }, b)
	Hud.new("UIPadding", { PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5), PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3) }, b)
	Hud.G.da(b, LOOK[look])
	if fn and not off then
		b.Activated:Connect(function()
			AmThanh.play("NutBam")
			fn(b)
		end)
	end
	return b
end

local function box(parent, x: number, y: number, w: number, h: number, edge): Frame
	local f = Hud.new("Frame", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h) }, parent)
	return Hud.G.da(f, edge and "TheVien" or "The", { mau = edge })
end

-- icon ở góc phải trên của thẻ. Trả về bề rộng chữ phải chừa, chưa có ảnh thì 0
local function hinh(f, ten: string, w: number): number
	return Hud.G.icon(f, ten, { Position = UDim2.fromOffset(w - 42, 5), Size = UDim2.fromOffset(36, 36) }) and 36 or 0
end

local function send(...: any)
	if not (cur and cur.demo) then
		channel.send(...)
	end
end

local function pct(x: number): string
	return ("%d%%"):format(math.floor(x * 100 + 0.5))
end

local function fxText(fx: string?, val: number?): string
	local def = fx and K.FX[fx]
	if not def or not val then
		return Lang.get("FX_khong")
	end
	return Lang.get("FX_" .. fx, def.flat and val or math.floor(val * 100 + 0.5))
end

local function weaponLines(f, w: number, item)
	local pad = hinh(f, "VuKhi_" .. item.id, w)
	lab(f, 10, 5, w - 20 - pad, 19, Lang.mon(item), 16, item.chat and Chat.MAU[item.chat])
	lab(f, 10, 24, w - 20 - pad, 16, Lang.get("BAC_" .. item.tier), 13, TIER[item.tier])
	lab(f, 10, 41, w - 20, 17, fxText(item.fx, item.val), 13, Theme.DIEM_TRU)
end

-- món có chất thì nói chất đó làm gì, không thì nói cách đánh của loại vũ khí
local function moTa(item): string
	return Lang.get(item.chat and "CHM_" .. item.chat or "VKM_" .. item.id)
end

local function need(item): string
	return Lang.get("N_CAN_CAP", Level.TIER_AT[item.tier])
end

local function firstPending(kind: string?)
	local v = view()
	for _, p in v and v.pending or {} do
		if not kind or p.kind == kind then
			return p
		end
	end
	return nil
end

-- chỗ đặt 4 ô vũ khí xếp 2 hàng. Màn thấp quá (điện thoại nhỏ) thì cho cuộn, không bóp ô tới mức nút đè lên chữ
local CARD = 110
local function cards(x: number, top: number, w: number, bh: number, low: number?): (GuiObject, number, number, number) -- low: ô thấp nhất chừng này
	local CARD = low or CARD
	local ch = math.floor((bh - 8) / 2)
	if ch >= CARD then
		return panel, x, top, ch
	end
	local s = Hud.new("ScrollingFrame", {
		Name = "Cuon", Position = UDim2.fromOffset(x - 2, top), Size = UDim2.fromOffset(w + 10, bh), CanvasSize = UDim2.fromOffset(0, CARD * 2 + 12),
		ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 5, ElasticBehavior = Enum.ElasticBehavior.Never,
	}, panel)
	return Hud.G.da(s, "KhungCuon"), 2, 2, CARD
end

-- ===== các bảng =====
local draw = {}

function draw.tui(w: number, h: number)
	local v = view()
	local n = #v.pending
	lab(panel, 134, 6, w - 134 - (n > 0 and 198 or 60), 40, Lang.get("DD_DO", v.stones or 0, K.MAX_STONES, v.keys or 0, K.MAX_KEYS) .. ((v.te or 0) > 0 and "  ·  " .. Lang.get("DD_TE", v.te) or ""), 14, Theme.DIEM_TRU).Name = "DoDem"
	if n > 0 then
		btn(panel, "Cho", w - 52 - 138, 4, 130, 44, Lang.get("N_CHO", n), "chinh", function()
			local p = firstPending()
			if p then
				U.open(p.kind, p)
			end
		end)
	end
	local top, sw = 54, 212
	local dh = 52 -- hàng đồ dùng ở đáy: mỗi ô có hình, tên, số cái, nút bỏ
	local bh = h - top - 8 - dh
	local dw = math.floor((w - 16 - 3 * 6) / Dung.SLOTS)
	for i = 1, Dung.SLOTS do
		local x = v.dung and v.dung[i]
		local f = box(panel, 8 + (i - 1) * (dw + 6), h - dh, dw, 44)
		f.Name = "ODung" .. i
		if not x then
			lab(f, 6, 0, dw - 12, 44, i == 1 and #(v.dung or {}) == 0 and Lang.get("DU_TRONG") or Lang.get("O_TRONG"), 12, MO, Enum.TextXAlignment.Center)
		else
			DoDungView.icon(f, x.id, 3, 7, 30)
			lab(f, 36, 2, dw - 36 - 48, 40, x.n .. " " .. Lang.get("DU_" .. x.id), 13)
			local sure = 0
			btn(f, "BoDung" .. i, dw - 46, 0, 46, 44, Lang.get("DU_BO"), "thuong", function(b)
				if os.clock() < sure then
					send("bo dung", i, x.id)
					return
				end
				sure = os.clock() + 2.5
				b.Text = Lang.get("N_CHAC")
				task.delay(2.5, function()
					if b.Parent and os.clock() >= sure then
						b.Text = Lang.get("DU_BO")
					end
				end)
			end)
		end
	end
	local cw = math.floor((w - sw - 32) / 2)
	local host, x0, y0, ch = cards(8, top, cw * 2 + 8, bh)
	for i = 1, K.SLOTS do
		local item = v.weapons[i]
		local x, y = x0 + (i - 1) % 2 * (cw + 8), y0 + (i - 1) // 2 * (ch + 8)
		local held = i == v.equip
		local f = box(host, x, y, cw, ch, held and Theme.DIEM_TRU or nil)
		if not item then
			lab(f, 10, 0, cw - 20, ch, Lang.get("O_TRONG"), 14, MO, Enum.TextXAlignment.Center)
			continue
		end
		weaponLines(f, cw, item)
		local can, by, half = K.canHold(v, item), ch - 50, math.floor((cw - 24) / 2)
		if held then
			lab(f, 10, by, cw - 20, 44, can and Lang.get("N_DANG_CAM") or Lang.get("N_YEU", Level.TIER_AT[item.tier]), 14, can and Theme.DIEM_TRU or Theme.MAU_CHU)
		else
			btn(f, "Cam" .. i, 8, by, half, 44, can and Lang.get("N_CAM") or need(item), can and "chinh" or "tat", function()
				send("cam", i)
			end)
			local sure = 0
			btn(f, "Bo" .. i, 16 + half, by, half, 44, Lang.get("N_BO"), "thuong", function(b)
				if os.clock() < sure then
					send("bo", i)
					return
				end
				sure = os.clock() + 2.5
				b.Text = Lang.get("N_CHAC")
				task.delay(2.5, function()
					if b.Parent and os.clock() >= sure then
						b.Text = Lang.get("N_BO")
					end
				end)
			end)
		end
	end
	local m = K.mods(v)
	local rows = {
		{ "CS_CAP", v.level }, { "CS_MAU", m.hpMax }, { "CS_DANH", pct(m.dmg) }, { "CS_PHATHE", pct(m.poise) }, { "CS_THELUC", pct(m.stamina) },
		{ "CS_NE", pct(m.dodge) }, { "CS_GIAP", pct(m.cut) }, { "CS_HUTMAU", m.heal }, { "CS_CHAN", pct(m.speed) }, { "CS_DOM", pct(m.souls) },
		{ "CS_BINH", flasksOf(m.flasks) }, { "CS_BUA", #v.charms },
	}
	if v.luat then
		table.insert(rows, { "LUAT_" .. v.luat, "✓" })
	end
	if v.nhua then
		table.insert(rows, { "NHUA_" .. v.nhua, "✓" })
	end
	local f = box(panel, w - sw - 8, top, sw, bh)
	local rh = math.min(26, (bh - 4) / #rows)
	for i, r in rows do
		local y = 2 + (i - 1) * rh
		lab(f, 10, y, sw - 84, rh, Lang.get(r[1]), 14, MO)
		lab(f, sw - 72, y, 62, rh, tostring(r[2]), 14, Theme.CHU, Enum.TextXAlignment.Right)
	end
end

function draw.tru(w: number, h: number)
	local v = view()
	local cost = Level.cost(v.level)
	local now, nxt = K.mods(v), nil
	if cost then
		local up = table.clone(v)
		up.level += 1
		nxt = K.mods(up)
	end
	lab(panel, 12, 54, w - 24, 26, cost and Lang.get("TRU_CAP", v.level, v.level + 1) or Lang.get("TRU_CAP_MAX", v.level), 20, Theme.DIEM_TRU)
	lab(panel, 12, 82, w - 24, 20, Lang.get("TRU_CO", v.souls, (Level.afford(v.level, v.souls))), 14)
	local rows = { { "CS_MAU", tostring(now.hpMax), nxt and tostring(nxt.hpMax) }, { "CS_DANH", pct(now.dmg), nxt and pct(nxt.dmg) } }
	local f = box(panel, 12, 108, w - 24, 60)
	for i, r in rows do
		local y = 4 + (i - 1) * 26
		lab(f, 12, y, 170, 26, Lang.get(r[1]), 15, MO)
		lab(f, 190, y, w - 24 - 202, 26, r[3] and r[2] .. "  >  " .. r[3] or r[2], 16, Theme.CHU, Enum.TextXAlignment.Right)
	end
	local nextTier = Level.maxTier(v.level) + 1
	lab(panel, 12, 174, w - 24, 22, Level.TIER_AT[nextTier] and Lang.get("TRU_MO", Level.TIER_AT[nextTier], Lang.get("BAC_" .. nextTier)) or Lang.get("TRU_MO_HET"), 14, MO)
	local ok = cost ~= nil and v.souls >= cost
	local str = not cost and Lang.get("N_TOI_DA") or ok and Lang.get("N_LEN_CAP", cost) or Lang.get("N_THIEU", cost - v.souls)
	btn(panel, "LenCap", 12, h - 66, w - 24, 54, str, ok and "chinh" or "tat", function()
		send("len")
	end)
end

local function bagButton(w: number)
	btn(panel, "XemTui", w - 52 - 118, 4, 110, 44, Lang.get("N_XEM_TUI"), "thuong", function()
		U.open("tui")
	end)
end

function draw.thuong(w: number, h: number)
	local v, p = view(), cur.pending
	bagButton(w)
	local n = #p.options
	local cw, ch = math.floor((w - 8 - 8 * n) / n), h - 62
	local host, x0, y0, cot = panel, 8, 54, n
	if n > 3 and cw < 165 then -- 4 món (đã dâng Vật Tế) trên màn hẹp: xếp 2 hàng, thấp quá thì cuộn
		cw, cot = math.floor((w - 32) / 2), 2
		host, x0, y0, ch = cards(8, 54, cw * 2 + 8, h - 62, 160)
	end
	for i, o in p.options do
		local item = o.item
		local f = box(host, x0 + (i - 1) % cot * (cw + 8), y0 + (i - 1) // cot * (ch + 8), cw, ch, item and TIER[item.tier] or Theme.DIEM_TRU)
		if item then
			weaponLines(f, cw, item)
			lab(f, 10, 62, cw - 20, 34, moTa(item), 13, MO)
			if not K.canHold(v, item) then
				lab(f, 10, 98, cw - 20, 18, need(item), 13, Theme.MAU_CHU)
			end
		elseif o.kind == "dom" then
			lab(f, 10, 5, cw - 20, 19, Lang.get("D9_DOM"), 16)
			lab(f, 10, 26, cw - 20, 34, Lang.get("TB_DOM", math.floor(o.n * K.mods(v).souls + 0.5)), 15, Theme.DIEM_TRU)
			lab(f, 10, 62, cw - 20, 34, Lang.get("D9_DOM_MOTA"), 13, MO)
		elseif o.kind == "luat" then
			local old = v.luat and v.luat ~= o.id
			lab(f, 10, 5, cw - 20, 19, Lang.get("LUAT_" .. o.id), 16)
			lab(f, 10, 26, cw - 20, ch - 26 - 60 - (old and 34 or 0), Lang.get("LUATM_" .. o.id), 14, Theme.DIEM_TRU)
			if old then
				lab(f, 10, ch - 92, cw - 20, 34, Lang.get("LUAT_THAY", Lang.get("LUAT_" .. v.luat)), 13, Theme.MAU_CHU)
			end
		else
			local pad = hinh(f, "Bua_" .. o.fx, cw)
			lab(f, 10, 5, cw - 20 - pad, 19, Lang.get("BUA"), 16)
			lab(f, 10, 26, cw - 20 - pad, 34, fxText(o.fx, o.val), 15, Theme.DIEM_TRU)
			lab(f, 10, 62, cw - 20, 34, Lang.get("BUA_MOTA"), 13, MO)
		end
		btn(f, "Chon" .. i, 8, ch - 56, cw - 16, 48, Lang.get("N_CHON"), "chinh", function()
			send("chon", p.id, i)
		end)
	end
end

function draw.thay(w: number, h: number)
	local v, p = view(), cur.pending
	bagButton(w)
	local top, nw = 54, 194
	local bh = h - top - 8
	local new = p.item
	local f = box(panel, 8, top, nw, bh, TIER[new.tier])
	lab(f, 10, 3, nw - 20, 15, Lang.get("MON_MOI"), 12, MO)
	local inner = Hud.new("Frame", { Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 62), BackgroundTransparency = 1 }, f)
	weaponLines(inner, nw, new)
	if bh > 192 or K.canHold(v, new) then
		lab(f, 10, 80, nw - 20, math.min(34, bh - 140), moTa(new), 13, MO)
	end
	if not K.canHold(v, new) then
		lab(f, 10, math.min(116, bh - 76), nw - 20, 18, need(new), 13, Theme.MAU_CHU) -- màn thấp thì ngồi vào chỗ dòng mô tả
	end
	btn(f, "KhongLay", 8, bh - 56, nw - 16, 48, Lang.get("N_KHONG_LAY"), "thuong", function()
		send("khong", p.id)
	end)
	local cw = math.floor((w - nw - 32) / 2)
	local host, x0, y0, ch = cards(16 + nw, top, cw * 2 + 8, bh)
	for i = 1, K.SLOTS do
		local item = v.weapons[i]
		if item then
			local c = box(host, x0 + (i - 1) % 2 * (cw + 8), y0 + (i - 1) // 2 * (ch + 8), cw, ch, i == v.equip and Theme.DIEM_TRU or nil)
			weaponLines(c, cw, item)
			local ok = K.canReplace(v, i, new)
			btn(c, "Doi" .. i, 8, ch - 50, cw - 16, 44, ok and Lang.get("N_DOI") or need(new), ok and "chinh" or "tat", function()
				send("thay", p.id, i)
			end)
		end
	end
end

-- 5 thẻ hàng: đá mài, bình ở trên, 3 bùa ở dưới
function draw.buon(w: number, h: number)
	local v = view()
	local shop = v.shop
	lab(panel, w - 52 - 138, 4, 130, 44, Lang.get("DO_DOM", v.souls), 16, Theme.DIEM_TRU, Enum.TextXAlignment.Right)
	if not shop then
		return
	end
	local top = 54
	local ch = math.floor((h - top - 16) / 2)
	local function card(name: string, x: number, y: number, cw: number, title: string, note: string, price: number?, why: string, what: string, index: number?, icon: string?)
		local f = box(panel, x, y, cw, ch)
		local pad = icon and hinh(f, icon, cw) or 0
		lab(f, 10, 4, cw - 20 - pad, 19, title, 16)
		lab(f, 10, 24, cw - 20 - pad, ch - 76, note, 13, Theme.DIEM_TRU)
		local ok = price ~= nil and v.souls >= price
		local str = not price and why or ok and Lang.get("N_MUA", price) or Lang.get("N_THIEU_NGAN", (price :: number) - v.souls)
		btn(f, name, 8, ch - 50, cw - 16, 44, str, ok and "chinh" or "tat", function()
			send("mua", what, index)
		end)
	end
	local held = v.weapons[v.equip]
	local price, why = K.sharpenCost(v)
	local half, third = math.floor((w - 24) / 2), math.floor((w - 32) / 3)
	local up = math.min(#K.TIER_DMG, held.tier + 1)
	card("MuaMai", 8, top, half, Lang.get("BUON_MAI", Lang.mon(held)),
		why == "max" and Lang.get("BUON_MAI_HET") or Lang.get("BUON_MAI_MOTA", Lang.get("BAC_" .. held.tier), Lang.get("BAC_" .. up)),
		price, why == "max" and Lang.get("N_HET_BAC") or Lang.get("N_CAN_CAP", Level.TIER_AT[up]), "mai")
	card("MuaBinh", 16 + half, top, half, Lang.get("BUON_BINH"), Lang.get("BUON_BINH_MOTA", flasksOf(K.mods(v).flasks), flasksOf(K.MAX_FLASKS)),
		not shop.flask and C.FLASKS + v.prayed < K.MAX_FLASKS and K.PRICE.binh or nil, Lang.get(shop.flask and "N_DA_MUA" or "N_DU_BINH"), "binh", nil, "Do_binh")
	for i, c in shop.charms do
		card("MuaBua" .. i, 8 + (i - 1) * (third + 8), top + ch + 8, third, Lang.get("BUA"), fxText(c.fx, c.val), not c.sold and K.PRICE.bua or nil, Lang.get("N_DA_MUA"), "bua", i, "Bua_" .. c.fx)
	end
end

-- lái buôn ngoài map: 6 món, 3 cột 2 hàng
function draw.cho(w: number, h: number)
	local v = view()
	lab(panel, w - 52 - 138, 4, 130, 44, Lang.get("DO_DOM", v.souls), 16, Theme.DIEM_TRU, Enum.TextXAlignment.Right)
	local list = v.cho and v.cho.list or {}
	local top = 54
	local cw = math.floor((w - 38) / 3)
	local host, x0, y0, ch = cards(8, top, cw * 3 + 16, h - top - 8) -- màn thấp thì cuộn
	for i, g in list do
		local f = box(host, x0 + (i - 1) % 3 * (cw + 8), y0 + (i - 1) // 3 * (ch + 8), cw, ch, g.item and TIER[g.item.tier] or nil)
		local name, note
		if g.what == "do" then
			name, note = (g.n > 1 and g.n .. " " or "") .. Lang.get("DU_" .. g.id), Lang.get("DUM_" .. g.id)
		elseif g.what == "vukhi" then
			name, note = Lang.mon(g.item), Lang.get("BAC_" .. g.item.tier) .. "\n" .. fxText(g.item.fx, g.item.val)
		elseif g.what == "bua" then
			name, note = Lang.get("BUA"), fxText(g.fx, g.val)
		else
			name, note = Lang.get(g.what == "da" and "D9_DA" or "D9_CHIA"), Lang.get(g.what == "da" and "D9_DA_MOTA" or "D9_CHIA_MOTA")
		end
		local pad = 0
		if g.what == "do" then
			DoDungView.icon(f, g.id, cw - 36, 4, 32)
			pad = 32
		else
			pad = hinh(f, g.what == "vukhi" and "VuKhi_" .. g.item.id or g.what == "bua" and "Bua_" .. g.fx or "Do_" .. g.what, cw)
		end
		lab(f, 10, 4, cw - 20 - pad, 19, g.left > 1 and Lang.get("D9_CON", name, g.left) or name, 16)
		lab(f, 10, 25, cw - 20 - pad, ch - 77, note, 13, g.item and TIER[g.item.tier] or Theme.DIEM_TRU)
		local ok = g.left > 0 and v.souls >= g.gia
		local str = g.left <= 0 and Lang.get("N_HET_HANG") or ok and Lang.get("N_MUA", g.gia) or Lang.get("N_THIEU_NGAN", g.gia - v.souls)
		btn(f, "MuaCho" .. i, 8, ch - 50, cw - 16, 44, str, ok and "chinh" or "tat", function()
			send("cho", i, K.goods(g)) -- gửi kèm món đang nhìn thấy
		end)
	end
end

-- lò rèn: 4 ô như túi, mỗi món 1 nút rèn. Không rèn được thì nút mờ và ghi luôn lý do
function draw.ren(w: number, h: number)
	local v = view()
	local have = v.stones or 0
	lab(panel, w - 52 - 158, 4, 150, 44, Lang.get("DD_DA", have, K.MAX_STONES), 16, Theme.DIEM_TRU, Enum.TextXAlignment.Right).Name = "DoDem"
	local top = 54
	local cw, ch = math.floor((w - 24) / 2), math.floor((h - top - 16) / 2)
	for i = 1, K.SLOTS do
		local item = v.weapons[i]
		local f = box(panel, 8 + (i - 1) % 2 * (cw + 8), top + (i - 1) // 2 * (ch + 8), cw, ch, item and i == v.equip and Theme.DIEM_TRU or nil)
		if not item then
			lab(f, 10, 0, cw - 20, ch, Lang.get("O_TRONG"), 14, MO, Enum.TextXAlignment.Center)
			continue
		end
		local bw = math.min(130, math.floor(cw * 0.46)) -- nút nằm bên phải chữ: màn thấp vẫn đủ chỗ
		weaponLines(f, cw - bw - 4, item)
		local cost, why = K.forgeCost(v, i)
		local ok = cost ~= nil and have >= cost
		if cost then
			lab(f, 10, 59, cw - bw - 24, 18, Lang.get("REN_LEN", Lang.get("BAC_" .. item.tier + 1)), 13, TIER[item.tier + 1])
		end
		local str = ok and Lang.get("N_REN", cost) or cost and Lang.get("N_REN_THIEU", cost, cost - have)
			or why == "max" and Lang.get("N_HET_BAC") or Lang.get("N_CAN_CAP", Level.TIER_AT[item.tier + 1])
		btn(f, "Ren" .. i, cw - bw - 6, math.floor((ch - 60) / 2), bw, 60, str, ok and "chinh" or "tat", function()
			send("ren", i, K.mark(item)) -- gửi kèm món đang nhìn thấy: túi vừa đổi thì server không rèn nhầm
		end)
	end
end

-- ===== mở, đóng, vẽ lại =====
local function pad(): boolean
	return UserInputService:GetLastInputType().Name:match("^Gamepad") ~= nil
end

local function signature(): string
	local more = extra[cur.name]
	if more then
		return table.concat({ cur.name, Lang.code, Hud.root.AbsoluteSize.X, Hud.root.AbsoluteSize.Y, more.sign(cur.demo) }, "|")
	end
	local v = view()
	local t = { cur.name, Lang.code, Hud.root.AbsoluteSize.X, Hud.root.AbsoluteSize.Y, v.level, v.equip, #v.charms, v.luat or "", v.nhua or "", #v.pending, v.prayed, v.stones or 0, v.keys or 0, v.te or 0 }
	if SPOT[cur.name] then
		table.insert(t, v.souls)
	end
	if cur.name == "buon" and v.shop then
		table.insert(t, tostring(v.shop.flask))
		for _, c in v.shop.charms do
			table.insert(t, tostring(c.sold))
		end
	end
	for _, g in cur.name == "cho" and v.cho and v.cho.list or {} do
		table.insert(t, K.goods(g) .. g.left)
	end
	for _, x in cur.name == "tui" and v.dung or {} do
		table.insert(t, x.id .. x.n)
	end
	if cur.pending then
		table.insert(t, cur.pending.id)
	end
	for _, w in v.weapons do
		table.insert(t, K.mark(w))
	end
	return table.concat(t, "|")
end

local function render(force: boolean?)
	if not cur then
		return
	end
	local s = signature()
	if s == sign and not force and panel then
		return
	end
	sign = s
	local sel = GuiService.SelectedObject
	local keep = sel and panel and sel:IsDescendantOf(panel) and sel.Name or nil
	if panel then
		panel:Destroy()
	end
	local full, max = Hud.root.AbsoluteSize, SIZE[cur.name]
	local k = math.clamp(math.min(full.X / 900, full.Y / 520), 1, 1.6)
	local w, h = math.floor(math.min((full.X - 16) / k, max[1])), math.floor(math.min((full.Y - 16) / k, max[2]))
	panel = Hud.new("Frame", {
		Name = "Bang_" .. cur.name, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(w, h), Active = true, ZIndex = 40, SelectionGroup = true,
	}, nil)
	for _, side in { "Up", "Down", "Left", "Right" } do
		panel["SelectionBehavior" .. side] = Enum.SelectionBehavior.Stop
	end
	Hud.new("UIScale", { Scale = k }, panel)
	Hud.G.da(panel, "Bang", { rieng = "Bang_" .. cur.name })
	local side = (cur.name == "tru" or cur.name == "bia" or cur.name == "am") and 64 or 200
	Hud.G.chu(lab(panel, 14, 6, cur.name == "tui" and 114 or w - 14 - side - (cur.name == "ren" and 20 or 0), 40, Lang.get(cur.pending and cur.pending.tua or TITLE[cur.name]), 20), "ChuTieuDe") -- túi: chừa chỗ cho số đá, số chìa
	btn(panel, "Dong", w - 48, 4, 44, 44, Lang.get("N_DONG"), "dong", function()
		U.close()
	end)
	if extra[cur.name] then
		extra[cur.name].draw(panel, w, h, cur.demo)
	else
		draw[cur.name](w, h)
	end
	panel.Parent = Hud.root
	if keep or pad() then
		local to = keep and panel:FindFirstChild(keep, true)
		if not to then
			for _, name in { "LenCap", "Chon1", "Doi1", "Cam1", "Cam2", "MuaMai", "MuaCho1", "Ren1", "Ren2", "Ren3", "Ren4", "Thoi", "NhacGiam", "Dong" } do
				to = to or panel:FindFirstChild(name, true)
			end
		end
		GuiService.SelectedObject = to
	end
end

local function refreshStrip()
	local v = view()
	if not v then
		return
	end
	local up = Level.afford(v.level, v.souls)
	capLabel.Text = up > 0 and Lang.get("DO_CAP_LEN", v.level, up) or Lang.get("DO_CAP", v.level)
	capLabel.TextColor3 = Hud.rgb(up > 0 and Theme.KET_LIEU or Theme.CHU)
	soulLabel.Text = Lang.get("DO_DOM", v.souls)
	local n = #v.pending
	bagBtn.Text = Hud.touch and (n > 0 and Lang.get("DO_TUI_CHO", n) or Lang.get("DO_TUI")) or (n > 0 and Lang.get("DO_TUI_PHIM_CHO", n) or Lang.get("DO_TUI_PHIM"))
	Hud.G.da(bagBtn, n > 0 and "NutChinh" or "Nut")
end

local function drawToasts()
	local now = os.clock()
	for i = #toasts, 1, -1 do
		if now >= toasts[i].till then
			table.remove(toasts, i)
		end
	end
	for i, t in toastLabels do
		local m = toasts[#toasts - #toastLabels + i + math.max(0, #toastLabels - #toasts)]
		t.Text = m and m.text or ""
		if m then
			t.TextColor3 = Hud.rgb(m.color)
		end
	end
end

local function toast(text: string, color)
	table.insert(toasts, { text = text, color = color or Theme.CHU, till = os.clock() + 3.5 })
	if #toasts > 6 then
		table.remove(toasts, 1)
	end
	drawToasts()
end

-- name: "tui" | "tru" | "thuong" | "thay" | "buon" | "ren" hoặc tên đã U.add. data: món đang chờ (thuong, thay), bỏ trống thì lấy món đầu tiên
function U.open(name: string, data: any?, demo: boolean?)
	if not SIZE[name] or not ctx then
		return
	end
	demo = demo or (cur ~= nil and cur.demo) or false
	if not extra[name] and not (demo or S) then -- bảng của sảnh thì không cần đồ trong trận
		return
	end
	local was = cur
	cur = { name = name, demo = demo, pending = nil, at = ctx.root() and ctx.root().Position }
	if name == "thuong" or name == "thay" then
		cur.pending = data or firstPending(name)
		if not cur.pending then
			cur = was
			return
		end
		if not demo then
			shown[cur.pending.id] = true
		end
	end
	if closeCtx then
		closeCtx.Enabled = true
	end
	if not was and not demo then
		AmThanh.play("MoBang")
	end
	render(true)
	refreshStrip()
end

function U.close()
	cur = nil
	if panel then
		local sel = GuiService.SelectedObject
		if sel and sel:IsDescendantOf(panel) then
			GuiService.SelectedObject = nil
		end
		panel:Destroy()
		panel = nil
	end
	if closeCtx then
		closeCtx.Enabled = false
	end
	if ctx then
		refreshStrip()
	end
end

-- bảng của phần khác: draw(panel, w, h, demo) vẽ bên dưới tiêu đề (y >= 54), sign(demo) đổi thì vẽ lại
-- free: không gắn với chỗ đứng, đang gục hay đang đánh boss vẫn mở được
function U.add(name: string, size, title: string, painter, sign, free: boolean?)
	SIZE[name], TITLE[name], SPOT[name], extra[name], loose[name] = size, title, not free, { draw = painter, sign = sign }, free
end

-- dữ liệu của bảng thêm vừa đổi
function U.refresh()
	render()
end

U.lab, U.btn, U.box, U.fxText, U.toast = lab, btn, box, fxText, toast

function U.isOpen(): boolean
	return cur ~= nil
end
-- gói trạng thái đồ mới nhất từ server, nil nếu chưa có
function U.state()
	return S
end
function U.showing(): string?
	return cur and cur.name
end

function U.demo(name: string)
	U.close()
	U.open(name, nil, true)
end

local function dead(): boolean
	return ctx.me:GetAttribute("Guc") == true
end

local function toggle()
	if cur then
		U.close()
		return
	end
	if dead() or RunView.stage == "lobby" then
		return -- đang gục, hoặc ở sảnh chưa có đồ
	end
	local p = firstPending()
	if p then
		U.open(p.kind, p)
	else
		U.open("tui")
	end
end

local function onState(tt)
	local old = S
	S = tt
	if old and old.match ~= tt.match then
		table.clear(shown)
		if cur and not cur.demo then
			U.close()
		end
	elseif old and tt.souls > old.souls then
		soulLabel.TextColor3 = Hud.rgb(Theme.KET_LIEU)
		pulseTill = os.clock() + 0.5
	end
	local had = {}
	for _, p in old and old.match == tt.match and old.pending or {} do
		had[p.id] = true
	end
	for _, p in tt.pending do
		if not had[p.id] then
			toast(Lang.get("TB_CHO"), Theme.KET_LIEU)
			break
		end
	end
	if cur and not cur.demo then
		if cur.pending then
			local still = nil
			for _, p in tt.pending do
				still = p.id == cur.pending.id and p or still
			end
			if not still then -- chọn xong: qua món chờ kế, hết thì đóng
				local p = firstPending()
				if p then
					U.open(p.kind, p)
				else
					U.close()
				end
				return
			end
		end
		render()
	end
	refreshStrip()
end

local function buildStrip()
	strip = Hud.new("Frame", { Name = "DoCap", Position = UDim2.fromOffset(12, 68), Size = UDim2.new(0.24, 0, 0, 50) }, Hud.root)
	Hud.G.da(strip, "KhungDoCap")
	Hud.new("UISizeConstraint", { MinSize = Vector2.new(214, 50), MaxSize = Vector2.new(260, 50) }, strip)
	local bw = Hud.touch and 62 or 92
	bagBtn = btn(strip, "Tui", 0, 3, bw, 44, "", "thuong", nil)
	bagBtn.Selectable = false
	bagBtn.Activated:Connect(function()
		AmThanh.play("NutBam")
		toggle()
	end)
	capLabel = lab(strip, 0, 4, 10, 22, "", 16)
	soulLabel = lab(strip, 0, 26, 10, 20, "", 13)
	for _, t in { capLabel, soulLabel } do
		t.Position = UDim2.fromOffset(bw + 8, t.Position.Y.Offset)
		t.Size = UDim2.new(1, -bw - 8, 0, t.Size.Y.Offset)
	end
	local holder = Hud.new("Frame", { Name = "TinNho", Position = UDim2.fromOffset(12, 122), Size = UDim2.new(0.36, 0, 0, 42), BackgroundTransparency = 1 }, Hud.root)
	toastBox = holder
	Hud.new("UISizeConstraint", { MaxSize = Vector2.new(380, 42) }, holder)
	toastLabels = {}
	for i = 1, 2 do
		local t = lab(holder, 0, (i - 1) * 21, 10, 20, "", 14)
		t.Size = UDim2.new(1, 0, 0, 20)
		t.TextStrokeTransparency = 0.3
		toastLabels[i] = t
	end
end

-- phím / nút tay cầm cho một việc. up: lúc nhả ra
local function action(name: string, priority: number, keys, fn, up): InputContext
	local c = Instance.new("InputContext")
	c.Name, c.Priority = name, priority
	local a = Instance.new("InputAction")
	a.Name, a.Type = name, Enum.InputActionType.Bool
	for _, key in keys do
		local b = Instance.new("InputBinding")
		b.KeyCode, b.Parent = key, a
	end
	a.Pressed:Connect(fn)
	if up then
		a.Released:Connect(up)
	end
	a.Parent = c
	c.Parent = Hud.gui -- nằm thẳng trong PlayerGui thì Roblox xóa mỗi lần có nhân vật mới, mất hết phím
	return c
end
U.action = action

local function buildInput()
	-- Tab vướng bảng người chơi của Roblox nên dùng B
	action("MoTui", 900, { Enum.KeyCode.B, Enum.KeyCode.DPadDown }, function()
		if UserInputService:GetFocusedTextBox() == nil and not (cur and pad()) then -- tay cầm đang mở bảng thì DPad để chọn nút, đóng bằng B
			toggle()
		end
	end)
	closeCtx = action("DongBang", 2000, { Enum.KeyCode.ButtonB }, function()
		if cur then
			U.close()
		end
	end)
	closeCtx.Sink, closeCtx.Enabled = true, false -- đang mở bảng thì nút B của tay cầm là đóng, không phải né
end

function U.start(c)
	ctx, Hud, Lang, Theme = c, c.Hud, c.Lang, c.Theme
	buildStrip()
	buildInput()
	channel = c.Net.channel("DoCap")
	channel.on(function(name, a, ...)
		if name == "tt" then
			onState(a)
		elseif name == "tin" then
			local args = table.pack(...)
			for i = 1, args.n do
				if type(args[i]) == "table" then -- { chu = khóa }: tên món, dịch theo thứ tiếng của máy này
					args[i] = Lang.get(args[i].chu)
				end
			end
			toast(Lang.get(a, table.unpack(args, 1, args.n)))
		elseif name == "mon" then
			toast(Lang.get((...) and "TB_CAM" or "TB_VUKHI", Lang.mon(a), Lang.get("BAC_" .. a.tier)), TIER[a.tier])
		elseif name == "ren" then
			toast(Lang.get("TB_REN", Lang.mon(a), Lang.get("BAC_" .. a.tier)), TIER[a.tier])
		elseif name == "luat" then
			toast(Lang.get("LUAT_LAY", Lang.get("LUAT_" .. a)), Theme.DIEM_TRU)
		elseif name == "bua" then
			toast(Lang.get("TB_BUA", fxText(a, (...))), Theme.DIEM_TRU)
		elseif name == "mo" and not (cur and cur.demo) and not dead() then
			U.open(a)
		end
	end)
	Hud.root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		render()
	end)
	DoDungView.start(c, U)
	Hud.G.nghe(function() -- có thêm icon: vẽ lại bảng đang mở
		render(true)
	end)
	channel.send("san sang")
	local lang = Lang.code
	task.spawn(function()
		while true do
			task.wait(0.2)
			if #toasts > 0 then
				drawToasts()
			end
			local y = math.max(Hud.toastY or 122, Hud.tipEnd or 0) -- có khung đồng đội (MateView), khung gợi ý (HuongDan) thì lùi xuống dưới
			if toastBox.Position.Y.Offset ~= y then
				toastBox.Position = UDim2.fromOffset(12, y)
			end
			if pulseTill > 0 and os.clock() > pulseTill then
				pulseTill = 0
				soulLabel.TextColor3 = Hud.rgb(Theme.CHU)
			end
			local on = RunView.stage ~= "lobby"
			if strip.Visible ~= on then
				strip.Visible = on
			end
			if lang ~= Lang.code then
				lang = Lang.code
				refreshStrip()
				render()
			end
			if cur and not cur.demo and not loose[cur.name] then
				local root = ctx.root()
				if dead() or workspace:GetAttribute("CoBoss") or SPOT[cur.name] and root and cur.at and (root.Position - cur.at).Magnitude > 14 then
					U.close()
				end
			elseif not cur and S and not dead() and ctx.me:GetAttribute("GiaoTranh") ~= true and not workspace:GetAttribute("CoBoss") then
				-- món chờ chọn: tự mở 1 lần khi đã rảnh tay
				for _, p in S.pending do
					if not shown[p.id] then
						U.open(p.kind, p)
						break
					end
				end
			end
		end
	end)
end

return U
