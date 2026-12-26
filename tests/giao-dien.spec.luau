-- Bảng mẫu giao diện (Theme.KHUNG, Theme.ICON): đủ tên cho mọi thứ trong game, số liệu hợp lệ, mọi mẫu code gọi đều có.
-- Chạy: luau tests/giao-dien.spec.luau
local T = require("../src/shared/Theme")
local Hero = require("../src/shared/NhanVat")
local Weapons = require("../src/shared/Weapons")
local Dung = require("../src/shared/DoDungLogic")
local Loot = require("../src/shared/LootLogic")
local BanDo = require("../src/shared/BanDoLogic")
local Touch = require("../src/shared/TouchLayout")
local pass, fail = 0, 0
local function check(name, ok, got)
	if ok then pass += 1 else fail += 1 end
	print(ok and "PASS" or "FAIL", name, ok and "" or got)
end

local mau, trung, xau = {}, {}, {}
local function so(v, a, b) return type(v) == "number" and v >= a and v <= b end
local function mauOk(c) return type(c) == "table" and #c == 3 and so(c[1], 0, 255) and so(c[2], 0, 255) and so(c[3], 0, 255) end
for _, d in T.KHUNG do
	if mau[d.ten] then table.insert(trung, d.ten) end
	mau[d.ten] = d
	local ok = so(d.trong, 0, 1) and #d.co == 2 and (d.nen == nil or mauOk(d.nen)) and (d.vien == nil or mauOk(d.vien[1]) and so(d.vien[3], 0, 1)) and (d.day == nil or mauOk(d.day[1]) and so(d.day[2], 0, 1))
		and (d.chu == nil or mauOk(d.chu[1]) and #d.chu[2] > 0) and #d.moTa > 0 and d.ten:match("^%a+$") ~= nil
	local con = {}
	for _, c in d.con or {} do
		ok = ok and not con[c.ten] and mauOk(c.mau) and c.w % 1 == 0 and c.h % 1 == 0 -- cỡ chấm phải là số nguyên, Roblox không nhận số lẻ
		con[c.ten] = true
	end
	if not ok then table.insert(xau, d.ten) end
end
check("tên mẫu không trùng", #trung == 0, table.concat(trung, ", "))
check("số liệu mẫu hợp lệ", #xau == 0, table.concat(xau, ", "))

local icon, thieu, dem = {}, {}, 0
for _, d in T.ICON do
	if icon[d[1]] or #d[2] == 0 then table.insert(thieu, "trùng / thiếu mô tả " .. d[1]) end
	icon[d[1]] = true
	dem += 1
end
local can = 0
local function phai(ten)
	can += 1
	if not icon[ten] then table.insert(thieu, ten) end
end
for _, n in { "Danh", "Ne", "Do", "Khoa", "Binh", "Doi" } do phai("Nut_" .. n) end
for n in Touch.OFFSETS do -- nút cảm ứng mới thì cũng phải có icon
	if n ~= "KyNang" and n ~= "ChieuCuoi" and not icon["Nut_" .. n] then table.insert(thieu, "Nut_" .. n) end
end
for _, id in Hero.ORDER do
	phai("ChieuCuoi_" .. id)
	local h = Hero.LIST[id]
	if h.An then
		for _, a in h.An.order do phai("KyNang_" .. id .. "_" .. a) end
	elseif h.mask then
		for m in h.mask do phai("KyNang_" .. id .. "_" .. m) end
	else
		phai("KyNang_" .. id)
	end
end
for id in Weapons do phai("VuKhi_" .. id) end
for id in Dung.KINDS do phai("Du_" .. id) end
for id in Loot.FX do phai("Bua_" .. id) end
for id in BanDo.ICON do phai("DiaDiem_" .. id) end
for _, n in { "da", "chia", "binh" } do phai("Do_" .. n) end
check(("đủ icon cho nhân vật, vũ khí, đồ dùng, bùa, địa điểm (%d)"):format(dem), #thieu == 0, table.concat(thieu, ", "))
check("không có icon thừa", dem == can, dem .. " / " .. can)

-- cặp tình trạng phải khác nhau, không thì người chơi không biết bấm được hay chưa
local function khac(a, b)
	local x, y = mau[a], mau[b]
	return x ~= nil and y ~= nil and (x.nen ~= y.nen or x.trong ~= y.trong or (x.vien and x.vien[1]) ~= (y.vien and y.vien[1]))
end
local giong = {}
for _, c in { { "Nut", "NutChinh" }, { "Nut", "NutTat" }, { "NutKyNang", "NutKyNangSan" }, { "NutChieuCuoi", "NutChieuCuoiSan" }, { "KhungGoiY", "KhungGoiYXong" }, { "KhungDongDoi", "KhungDongDoiGuc" } } do
	if not khac(c[1], c[2]) then table.insert(giong, c[1] .. " = " .. c[2]) end
end
check("cặp tình trạng nhìn khác nhau", #giong == 0, table.concat(giong, ", "))
local baoMau = {}
for _, n in { "TheVien", "MuiTen", "MuiTenSuong", "DauDongDoi", "VachKinh" } do
	local d, co = mau[n], false
	for _, c in d.con or {} do co = co or c.ten:sub(1, 5) == "Nhuom" end
	if not (co or d.vien and d.vien[4] == "Nhuom") then table.insert(baoMau, n) end
end
check("mẫu có màu do code báo đều có phần Nhuom", #baoMau == 0, table.concat(baoMau, ", "))
print(("KẾT QUẢ: %d đạt, %d hỏng"):format(pass, fail))
if fail > 0 then error("hỏng") end
