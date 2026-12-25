-- Nhịp một trận: 2 ngày chạy sương + 1 trại nghỉ, 3 đêm boss, map 600 stud. R.DAY tính bằng giây từ đầu ngày.
local R = {}

R.HALF = 300 -- nửa cạnh map
R.DAY = {
	{ at = 0, kind = "open" }, -- map mở hết
	{ at = 60, kind = "warn", ring = 1 }, -- chuông báo, hiện vòng 1
	{ at = 80, kind = "shrink", ring = 1, till = 140 },
	{ at = 190, kind = "warn", ring = 2 }, -- hiện sân boss
	{ at = 210, kind = "shrink", ring = 2, till = 270 },
	{ at = 290, kind = "night" }, -- boss ra
}
R.R0 = 430 -- bán kính lúc mở: trùm cả góc map
R.R1 = 165
R.R2 = 80 -- trùm sân boss và một dải quanh tường, tới đêm thì cả đội được đưa vào sân
R.PAIN = { { upTo = 15, frac = 0.02 }, { upTo = 30, frac = 0.04 }, { upTo = math.huge, frac = 0.08 } } -- mất máu / giây theo số giây đứng trong sương
R.GATHER = 5 -- người đầu tiên vào rồi thì đợi thêm chừng này giây cho đồng đội vào cùng
R.RESPAWN = 4
R.RESULT_SECS = 14
R.DAWN_SECS = 12 -- hạ boss đêm xong, chọn thưởng rồi sang ngày mới
R.CAMP_SECS = 90
R.CAMP_DAY = 3 -- ngày này không farm, chỉ nghỉ ở trại

-- trại nghỉ, đo theo sân boss (x sang phải, z ra phía cổng). tests/sanh.mjs đọc các số này để kiểm chỗ trống
R.CAMP = {
	TRU = { x = -17, z = 62, yaw = -90 },
	XE = { x = 17, z = 62, yaw = 90 },
	NGUOI = { x = 0, z = 63 },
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
