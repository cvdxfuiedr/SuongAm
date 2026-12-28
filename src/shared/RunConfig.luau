-- Nhịp một trận: 2 ngày chạy sương + 1 trại nghỉ, 3 đêm boss, map 2.400 stud, mỗi ngày 15 phút. R.DAY tính bằng giây từ đầu ngày.
local R = {}

R.MAP = script and tonumber(workspace:GetAttribute("MapSo")) or 1 -- map mấy, đặt thuộc tính MapSo trên workspace trong file place
local RUNG = R.MAP == 2
R.HALF = RUNG and 1800 or 1200 -- nửa cạnh map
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
R.R0 = RUNG and 2560 or 1720 -- bán kính lúc mở: trùm cả góc map
R.R1 = RUNG and 990 or 660 -- 55% đường kính map
R.R2 = 140 -- trùm sân boss và một dải quanh, tới đêm thì cả đội được đưa vào sân
-- mất máu / giây theo số giây đứng trong sương. Đầy máu thì sống khoảng 70 giây, đủ chạy gần 2.000 stud. Vào lại vòng sáng thì tính lại từ đầu
R.PAIN = { { upTo = 20, frac = 0.005 }, { upTo = 45, frac = 0.01 }, { upTo = 65, frac = 0.02 }, { upTo = math.huge, frac = 0.04 } }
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
