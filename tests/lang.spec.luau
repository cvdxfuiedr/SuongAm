-- Mỗi chữ phải có đủ 2 thứ tiếng và cùng số chỗ điền (%d, %s).
local M = require("../src/shared/Lang")
local bad = 0
local function check(ok, msg) if not ok then bad += 1 print("FAIL | " .. msg) end end
local function slots(s) local t = {} for x in string.gmatch(s, "%%%a") do table.insert(t, x) end return table.concat(t) end
for k, t in M.TEXT do
	check(type(t.vi) == "string" and t.vi ~= "" and type(t.en) == "string" and t.en ~= "", k .. " thiếu tiếng")
	if t.vi and t.en then check(slots(t.vi) == slots(t.en), k .. " lệch chỗ điền") end
	for _, s in t do check(slots(s) ~= "" or not s:find("%%", 1, true), k .. " không điền số mà viết hai dấu phần trăm: màn hình hiện cả hai") end
end
check(M.pick("en-us", "vi-vn") == "vi" and M.pick("vi-vn") == "vi" and M.pick("en-us") == "en" and M.pick("fr-fr", "ja-jp") == "en", "chọn tiếng theo máy")
M.code = "vi"; check(M.get("FLASKS", 3) == "Bình máu: 3", "điền số"); M.code = "en"; check(M.get("FLASKS", 3) == "Flasks: 3", "điền số en")
print(("CHỮ: %d lỗi"):format(bad))
if bad > 0 then error("Lang.luau có lỗi") end
