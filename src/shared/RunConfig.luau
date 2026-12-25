-- Nhịp một trận chạy sương (bản thử 1 ngày, map 600 stud). Thời gian tính bằng giây từ đầu ngày.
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
R.BOSS_HP = 1.15 -- boss cuối ngày trâu hơn bản thử vì người chơi đã lên cấp
R.RESPAWN = 4
R.RESULT_SECS = 10

return R
