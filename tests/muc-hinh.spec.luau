-- Mức hình theo sức máy (shared/MucHinhLogic). Chạy: luau tests/muc-hinh.spec.luau
local M = require("../src/shared/MucHinhLogic")
local bad = 0
local function check(name, ok, d)
	if not ok then bad += 1 end
	print((ok and "ĐẠT   " or "HỎNG  ") .. name .. (d ~= nil and "  " .. tostring(d) or ""))
end
local function chay(s, khung, giay) -- chạy chừng này giây ở mức khung đó, trả về số lần đổi
	local n = 0
	for _ = 1, giay do if M.giay(s, khung) then n += 1 end end
	return n
end
-- đầu vào
check("máy tính để tự động: bắt đầu ở đẹp", M.dau(false, 0) == 3)
check("điện thoại: bắt đầu ở vừa", M.dau(true, 0) == 2)
check("tự kéo đồ họa Roblox xuống thấp: bắt đầu ở nhẹ, kể cả điện thoại", M.dau(false, 2) == 1 and M.dau(true, 1) == 1)
check("đồ họa Roblox để cao: đẹp", M.dau(false, 10) == 3)
-- xuống
local s = M.moi(3)
check("máy yếu 18 khung: xuống tới nhẹ rồi đứng yên", chay(s, 18, 60) == 2 and s.muc == 1, s.muc)
s = M.moi(3)
chay(s, 60, M.NGHI)
check("khựng 2 giây rồi hết thì không hạ", chay(s, 15, 2) == 0 and chay(s, 60, 3) == 0 and chay(s, 15, 3) == 0 and s.muc == 3)
s = M.moi(3)
check("máy khóa 30 khung (điện thoại tiết kiệm pin) thì không hạ oan", chay(s, 30, 300) == 0 and s.muc == 3)
-- lên
s = M.moi(1)
check("máy khỏe 60 khung: lên tới đẹp", chay(s, 60, 120) == 2 and s.muc == 3, s.muc)
-- lên mà không nổi thì thôi
s = M.moi(2)
local doi = 0
for _ = 1, 1200 do if M.giay(s, s.muc == 3 and 20 or 60) then doi += 1 end end
check("nấc 3 không nổi: thử đúng một lần rồi ở yên nấc 2 suốt 20 phút", doi == 2 and s.muc == 2, doi)
-- ẩn đồ
for muc, e in M.MUC do
	local cu = 0
	local tang = true
	for _, x in e.xa do tang = tang and x[1] > cu and x[1] <= M.TO cu = x[1] end
	check("nấc " .. muc .. ": bảng ẩn xếp từ nhỏ tới to, không quá cỡ TO", tang)
end
check("vật to không bao giờ ẩn", not M.an(1, M.TO, 1e4) and not M.an(1, 200, 1e4))
check("nấc đẹp không ẩn gì", not M.an(3, 1, 1e4))
check("trong tầm đánh (57 stud sân boss + 40 máy quay) nấc vừa không ẩn gì", not M.an(2, 1, 97))
check("trong tầm đánh 60 stud nấc nhẹ không ẩn gì", not M.an(1, 1, 60) and not M.an(1, 1, 60, true))
check("đứng ngay mép thì không nháy", M.an(1, 5, 95, true) and not M.an(1, 5, 95, false))
check("nấc thấp thì bớt nhiều hơn nấc cao", M.MUC[1].den < M.MUC[2].den and M.MUC[2].den < M.MUC[3].den and M.MUC[1].hat < M.MUC[2].hat and M.MUC[2].hat < M.MUC[3].hat)
-- hạt
check("hạt: bớt nhưng không mất", M.hat(1, 1) == 1 and M.hat(1, 10) == 4 and M.hat(3, 10) == 10 and M.hat(1, 0) == 0)
if bad > 0 then error(bad .. " mục HỎNG") end
print("TẤT CẢ ĐẠT")
