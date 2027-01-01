-- Mức hình theo sức máy: 1 nhẹ, 2 vừa, 3 đẹp. Ở đây chỉ có số và luật tự lên xuống, client/MucHinh lo phần bật tắt.
-- Chỉ bớt đồ trang trí. Quái, boss, vòng báo đòn, đồ nhặt mức nào cũng hiện đủ.
local M = {}
M.TEN = { "NHE", "VUA", "DEP" }

-- xa: { cỡ vật dưới chừng này stud, cách máy quay quá chừng này thì ẩn }, xếp từ nhỏ tới to
-- den: số đèn của map được sáng | hat: phần hạt phun ra mỗi phát | mua: bỏ bớt ô mưa xen kẽ | khoi: khói mù cỡ lớn | loe, may, guong: quầng sáng, mây, phản chiếu
M.MUC = {
	{ xa = { { 12, 90 }, { 24, 140 }, { 48, 240 } }, den = 6, hat = 0.4, mua = false, khoi = false, loe = false, may = false, guong = false },
	{ xa = { { 12, 150 }, { 24, 260 } }, den = 16, hat = 0.7, mua = true, khoi = false, loe = true, may = true, guong = true },
	{ xa = {}, den = math.huge, hat = 1, mua = true, khoi = true, loe = true, may = true, guong = true },
}
M.TO = 48 -- vật to hơn thế này không bao giờ ẩn

-- vật cỡ này, cách chừng này, đang ẩn hay không: có nên ẩn. Chừa 12 stud cho khỏi nháy lúc đứng ngay mép
function M.an(muc: number, co: number, xa: number, dangAn: boolean?): boolean
	for _, e in M.MUC[muc].xa do
		if co < e[1] then
			return xa > e[2] + (dangAn and -12 or 12)
		end
	end
	return false
end

-- số hạt phun một phát: bớt đi nhưng không bao giờ mất hẳn
function M.hat(muc: number, n: number): number
	return n <= 0 and 0 or math.max(1, math.floor(n * M.MUC[muc].hat + 0.5))
end

-- ===== tự chỉnh =====
M.CHAM, M.CHAM_LAU = 27, 4 -- dưới 27 khung/giây suốt 4 giây thì hạ một nấc
M.NHANH, M.NHANH_LAU = 52, 25 -- trên 52 khung/giây suốt 25 giây thì thử lên một nấc
M.NGHI = 6 -- vừa đổi xong thì chừng này giây sau mới đếm lại: lúc đổi máy khựng nhẹ

-- mức lúc mới vào. cham: màn cảm ứng. chat: mức đồ họa Roblox người chơi tự đặt (1 tới 10), 0 = để tự động
function M.dau(cham: boolean, chat: number): number
	if chat >= 1 and chat <= 3 then
		return 1
	end
	return (cham or chat >= 4 and chat <= 6) and 2 or 3
end

function M.moi(muc: number)
	return { muc = muc, cham = 0, nhanh = 0, nghi = M.NGHI, tran = 3 } -- tran: nấc cao nhất còn được thử
end

-- mỗi giây gọi một lần với số khung của giây đó. Trả về nấc mới nếu cần đổi
function M.giay(s, khung: number): number?
	if s.nghi > 0 then
		s.nghi -= 1
		return nil
	end
	s.cham = khung < M.CHAM and s.cham + 1 or 0
	s.nhanh = khung > M.NHANH and s.nhanh + 1 or 0
	local to = nil
	if s.cham >= M.CHAM_LAU and s.muc > 1 then
		to = s.muc - 1
		if s.len then
			s.tran = to -- vừa thử lên mà không nổi: thôi, đừng nhảy qua nhảy lại
		end
		s.len = nil
	elseif s.nhanh >= M.NHANH_LAU and s.muc < s.tran then
		to = s.muc + 1
		s.len = true
	end
	if to then
		s.muc, s.cham, s.nhanh, s.nghi = to, 0, 0, M.NGHI
	end
	return to
end

return M
