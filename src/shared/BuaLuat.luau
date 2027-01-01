-- Bùa có luật riêng: không cộng chỉ số như bùa thường mà đổi cách đánh. Mỗi người đeo 1 lá (s.luat), lấy lá mới thì lá cũ mất.
-- Hàm thuần. LootLogic bốc và đưa vào mods.luat, CombatLogic / Fight đọc từ đó.
local W = {}

W.ORDER = { "cucdo", "daydoi", "vokiem" }
W.KINDS = {
	cucdo = { dmg = 0.12, cuu = 1.5 }, -- mạnh hơn, đang vung không bị ngắt. Đổi lại: Bùa Hồi Sinh không cháy, đồng đội phải đánh lâu hơn mới gọi dậy (cuu: nhân điểm cần)
	daydoi = { hoi = 0.4, chia = 0.25, tam = 20, doi = true }, -- uống bình: mình hồi hoi (thay cho một nửa), đồng đội trong tam stud hồi chia. doi: chỉ ra khi có đồng đội
	vooc = { yen = 3, hoi = 0.012, tran = 0.7, binh = 0.4 }, -- riêng Map 3, không nằm trong ORDER (LootLogic.rieng phát). Đứng yên yen giây không trúng đòn thì mỗi giây hồi hoi phần máu, tới tran phần là thôi. Đổi lại: bình chỉ hồi binh phần (server/BuaMap)
	linhgia = { theluc = 40, ne = 1.25 }, -- riêng Map 1. Đỡ chuẩn trả nhiều thể lực. Đổi lại né tốn hơn (nhân ne)
	rangsoi = { secs = 3, nhanh = 1.25, do_ = 1.3 }, -- riêng Map 2. Né sát đòn thì chân nhanh trong secs giây. Đổi lại đỡ tốn hơn (nhân do_)
	vokiem = { theluc = 15, do_ = 1.2 }, -- đỡ chuẩn trả thể lực, đỡ thường tốn hơn (nhân do_)
}
W.CHANCE = 0.35 -- tháp ấn, kho báu: khả năng lá thứ 3 là bùa có luật. Kho bùa lâu đài thì chắc chắn có

-- lá nào ra được. rand: số ngẫu nhiên 0..1 | co: lá đang đeo, khỏi mời lại
function W.pick(rand: () -> number, alone: boolean, co: string?): string
	local list = {}
	for _, id in W.ORDER do
		if id ~= co and not (alone and W.KINDS[id].doi) then
			table.insert(list, id)
		end
	end
	return list[math.min(#list, math.floor(rand() * #list) + 1)]
end

function W.dmg(luat: string?): number
	return luat == "cucdo" and 1 + W.KINDS.cucdo.dmg or 1
end

-- uống bình hồi được mấy phần máu
function W.heal(luat: string?, base: number): number
	return luat == "daydoi" and W.KINDS.daydoi.hoi or luat == "vooc" and W.KINDS.vooc.binh or base
end

function W.guard(luat: string?): number
	return luat == "vokiem" and W.KINDS.vokiem.do_ or luat == "rangsoi" and W.KINDS.rangsoi.do_ or 1
end

function W.ne(luat: string?): number
	return luat == "linhgia" and W.KINDS.linhgia.ne or 1
end

-- đỡ chuẩn trả mấy thể lực
function W.parry(luat: string?): number
	return luat == "vokiem" and W.KINDS.vokiem.theluc or luat == "linhgia" and W.KINDS.linhgia.theluc or 0
end

-- chân nhanh gấp mấy lúc t. f: trạng thái của CombatLogic. Máy khách đi và server chấm (DiChuyenLogic) cùng hỏi hàm này
function W.chan(f, t: number): number
	return t < (f.soiTill or 0) and W.KINDS.rangsoi.nhanh or 1
end
function W.neSat(f, t: number)
	if f.mods.luat == "rangsoi" then
		f.soiTill = t + W.KINDS.rangsoi.secs
	end
end

-- Vỏ Ốc Chìm: giây này hồi mấy máu. yen: đã đứng yên, không trúng đòn bao lâu
function W.oc(luat: string?, yen: number, hp: number, hpMax: number): number
	local k = W.KINDS.vooc
	if luat ~= "vooc" or yen < k.yen or hp <= 0 or hp >= hpMax * k.tran then
		return 0
	end
	return math.min(hpMax * k.tran - hp, hpMax * k.hoi)
end

-- đang vung mà trúng đòn thì có bị ngắt không. act: đòn đang làm của CombatLogic
function W.firm(luat: string?, act, t: number): boolean
	return luat == "cucdo" and act ~= nil and act.move.damage ~= nil and t < act.hitAt
end

return W
