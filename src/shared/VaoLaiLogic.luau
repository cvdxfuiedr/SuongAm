-- Vào lại sau rớt mạng, phần thuần: giữ trận bao lâu, rời lúc nguy hiểm mấy lần thì tính như chết, đứng yên mấy giây. Server làm ở server/VaoLai.luau.
local V = {}

V.GIU = 300 -- giây. Cả đội vắng thì trận đứng yên chờ chừng này; một người vắng thì thưởng của họ cũng được cất chừng này
V.CHANG = { day = true, dusk = true, night = true, dawn = true, camp = true } -- những chặng đáng giữ
V.THA = 2 -- rời lúc đang bị quái đuổi hoặc trong sương: mấy lần đầu trong trận thì tha, từ lần sau tính như chết
V.BOSS_CHO = 4 -- cả đội vắng lúc đánh boss: vào lại thì boss đứng yên chừng này giây

-- lan = những lần đã rời lúc nguy hiểm của người này. Trả về số lần mới, có phạt không
function V.roi(lan: number?, nguy: boolean): (number, boolean)
	local n = lan or 0
	if not nguy then
		return n, false
	end
	return n + 1, n + 1 > V.THA
end

function V.conHan(luc: number, now: number): boolean
	return now - luc <= V.GIU
end

-- trận đứng yên bao lâu: từ lúc người cuối cùng rời, hoặc từ lúc chặng mới bắt đầu nếu nó bắt đầu sau đó
function V.vang(luc: number, stageAt: number, now: number): number
	return math.max(0, now - math.max(luc, stageAt))
end

return V
