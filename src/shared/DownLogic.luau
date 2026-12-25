-- Gục và cứu: luật thuần, server chấm. Đánh vào đồng đội đang gục để gọi dậy.
local B = script and require(script.Parent.BossConfig) or require("./BossConfig")
local D = {}

D.NEED = { 60, 120, 220 } -- điểm cần để gọi dậy ở lần gục 1 / 2 / 3 trở lên
D.GAIN = { light = 10, heavy = 22, finish = 22 } -- điểm mỗi đòn trúng đồng đội
D.HOLD = 4 -- ngừng đánh chừng này giây thì điểm bắt đầu tụt
D.DECAY = 10 -- điểm tụt mỗi giây
D.SECS = 20 -- ban ngày: chờ cứu tối đa. Ban đêm không đếm
D.FOG_MULT = 2 -- nằm trong sương thì giờ chạy nhanh gấp mấy
D.CRAWL = 4 -- tốc độ bò (stud / giây)
D.WAKE_HP = 0.5
D.WAKE_INVULN = 1.5 -- vừa dậy không trúng đòn ngay
D.SELF_WAKE = 3 -- chơi một mình ban đêm: gục lần đầu thì sau chừng này giây tự dậy
D.REACH = 1 -- cộng thêm vào tầm vũ khí khi đánh vào người nằm (stud)
D.RADIUS = 1.5 -- nửa bề dày thân người nằm
D.HIGH = 7 -- chênh cao hơn chừng này thì đánh không tới

-- đứng cách TÂM người nằm bao xa thì đánh tới. range: tầm vũ khí, đo tới tâm boss nên trừ bề dày thân boss (như khi đánh quái)
function D.reach(range: number): number
	return range - B.RADIUS + 0.5 + D.RADIUS + D.REACH
end

-- count: đây là lần gục thứ mấy | timed: có đếm giờ chết hẳn không
function D.new(count: number, now: number, timed: boolean)
	return { need = D.NEED[math.clamp(count, 1, #D.NEED)], points = 0, hitAt = now, left = timed and D.SECS or nil, at = now }
end

-- trả về true nếu đủ điểm để dậy
function D.hit(r, kind: string, now: number): boolean
	r.points = math.min(r.need, r.points + (D.GAIN[kind] or 0))
	r.hitAt = now
	return r.points >= r.need
end

-- trả về true nếu hết giờ (chết hẳn)
function D.step(r, now: number, inFog: boolean): boolean
	local dt = math.max(0, now - r.at)
	r.at = now
	if now - r.hitAt > D.HOLD then
		r.points = math.max(0, r.points - D.DECAY * math.min(dt, now - r.hitAt - D.HOLD))
	end
	if r.left then
		r.left -= dt * (inFog and D.FOG_MULT or 1)
		return r.left <= 0
	end
	return false
end

function D.frac(r): number
	return r.points / r.need
end

return D
