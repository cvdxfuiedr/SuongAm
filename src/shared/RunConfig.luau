-- Nhịp một trận: 2 ngày chạy sương + 1 trại nghỉ, 3 đêm boss, map 3.600 stud, mỗi ngày 15 phút. R.DAY tính bằng giây từ đầu ngày.
local R = {}

R.MAP = script and tonumber(workspace:GetAttribute("MapSo")) or 1 -- map mấy: 1 Thành Chuông Câm, 2 Rừng Tro Tàn, 3 Đầm Chuông Chìm. Đặt thuộc tính MapSo trên workspace trong file place
R.RIENG = R.MAP == 2 or R.MAP == 3 -- map dựng sẵn cả sân boss, mốc đứng yên, bảng riêng (MapRieng). Map 1 thì không
R.HALF = 1800 -- nửa cạnh map. Người đi được tới viền khoảng 1.717, góc xa tâm nhất 2.195
-- ===== vì sao vòng sương và mốc giờ là mấy số dưới đây (Map 1) =====
-- Chạy 28 stud/giây lúc không đánh nhau. Đường vòng qua cổng thành, vách, nhà: đo trong Studio từ 6 chỗ xuất phát và 6 sân thì trung bình 1,1 lần đường thẳng, 99% dưới 1,65.
-- Tính theo hệ số 1,3, tức là mỗi giây gần đích thêm 28 / 1,3 = 21,5 stud.
-- Vòng 1: người ở góc xa nhất còn cách mép 2.350 stud, cần 2.350 / 21,5 = 109 giây. Sương thu trong 180 giây, đi ngay lúc nó bắt đầu thì dư 71 giây.
--   Mép sương lùi nhanh nhất 15,3 stud/giây (< 21,5) nên người đang chạy vào không bị sương đuổi kịp.
-- Vòng 2: từ mép xa của vòng 1 còn 1.640 stud = 76 giây, cũng thu trong 180 giây.
-- Hai chỗ đều dư nên giữ ngày 15 phút như trước, không cần dài thêm. tests/fog.spec.luau tính lại đúng mấy số này.
-- bài test cho ngày trôi nhanh: đặt Attribute NHANH trên workspace từ trong file place (trước khi script nào chạy). Người chơi thật luôn là 1
R.NHANH = script and tonumber(workspace:GetAttribute("NHANH")) or 1
R.DAY = {
	{ at = 0, kind = "open" }, -- map mở hết
	{ at = 240, kind = "warn", ring = 1 }, -- chuông báo, hiện vòng 1
	{ at = 270, kind = "shrink", ring = 1, till = 450 },
	{ at = 630, kind = "warn", ring = 2 }, -- hiện sân boss
	{ at = 660, kind = "shrink", ring = 2, till = 840 },
	{ at = 900, kind = "night" }, -- boss ra
}
for _, e in R.DAY do
	e.at /= R.NHANH
	e.till = e.till and e.till / R.NHANH
end
R.R0 = 2600 -- bán kính lúc mở: trùm cả góc map (1.800 x 1,414 = 2.546)
R.R1 = 990 -- 55% đường kính map
R.R2 = R.RIENG and 140 or 170 -- trùm trọn lòng sân boss (bán kính 140) và một dải quanh, tới đêm thì cả đội được đưa vào sân
-- mất máu / giây theo số giây đứng trong sương. Đầy máu thì sống khoảng 97 giây, chạy được 97 x 21,5 = 2.080 stud: bằng quãng từ góc map xa nhất
-- vào vòng 1 tính trung bình các trận, tức là lỡ cả lúc sương thu mà chạy ngay thì vẫn còn cửa sống. Vào lại vòng sáng thì tính lại từ đầu
R.PAIN = { { upTo = 25, frac = 0.004 }, { upTo = 60, frac = 0.008 }, { upTo = 90, frac = 0.014 }, { upTo = math.huge, frac = 0.03 } }
R.GATHER = 5 -- người đầu tiên vào rồi thì đợi thêm chừng này giây cho đồng đội vào cùng
R.RESPAWN = 4
R.RESULT_SECS = 14
R.DAWN_SECS = 12 -- hạ boss đêm xong, chọn thưởng rồi sang ngày mới
R.CAMP_SECS = 90
R.CAMP_DAY = 3 -- ngày này không farm, chỉ nghỉ ở trại

-- trại nghỉ, đo theo sân boss (x sang phải, z về phía giữa map), đứng ngay ngoài vòng sương (bán kính ngoài 61). tests/sanh.mjs đọc các số này để kiểm chỗ trống
R.CAMP = {
	TRU = { x = -17, z = 72, yaw = -90 },
	XE = { x = 17, z = 72, yaw = 90 },
	NGUOI = { x = 0, z = 73 },
}

-- cổng lên đường ở sảnh
R.GATE = { radius = 9, hold = 5, wait = 30 } -- đủ người thì chờ hold giây, mới có vài người thì wait giây

-- tính lại mốc lên đường mỗi nhịp. rec = { first = lúc có người đầu tiên, full = lúc đủ người }. nil = chưa ai vào vòng
function R.gate(rec, inside: number, total: number, now: number): number?
	if inside <= 0 then
		rec.first, rec.full = nil, nil
		return nil
	end
	rec.first = rec.first or now
	rec.full = inside >= total and (rec.full or now) or nil
	local till = rec.first + R.GATE.wait
	if rec.full then
		return math.min(till, rec.full + R.GATE.hold)
	end
	return till
end

-- mỗi ngày một seed riêng, ngày 1 giữ nguyên seed của trận
function R.daySeed(seed: number, day: number): number
	return seed + (day - 1) * 104729
end

return R
