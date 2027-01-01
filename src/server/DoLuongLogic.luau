-- Đo người chơi, phần thuần: trận có những bước nào, việc vừa xảy ra thì gửi bước mấy, đang ở chặng nào thì ghi ra chữ gì. Gửi đi ở DoLuong.
-- Tên bước, tên sự kiện nằm trên bảng thống kê của Roblox: đã đăng game rồi thì đừng đổi số thứ tự hay tên, chỉ thêm vào cuối.
local D = {}

-- viec = tên việc trong code, ten = chữ trên bảng thống kê
D.PHEU = {
	du = { ten = "TranDu", buoc = { { viec = "vao", ten = "Bat dau tran" }, { viec = "quai", ten = "Ha quai dau" }, { viec = "ruong", ten = "Mo ruong dau" }, { viec = "dem1", ten = "Qua dem 1" }, { viec = "dem2", ten = "Qua dem 2" }, { viec = "trum", ten = "Ha trum" } } },
	ngan = { ten = "TranNgan", buoc = { { viec = "vao", ten = "Bat dau tran" }, { viec = "quai", ten = "Ha quai dau" }, { viec = "ruong", ten = "Mo ruong dau" }, { viec = "trum", ten = "Ha trum" } } },
}
-- người mới: chỉ lần đầu của mỗi người được tính (Roblox tự bỏ các lần sau)
D.NGUOI_MOI = { { viec = "sanh", ten = "Vao sanh" }, { viec = "vao", ten = "Bat dau tran" }, { viec = "quai", ten = "Ha quai dau" }, { viec = "ruong", ten = "Mo ruong dau" }, { viec = "dem", ten = "Qua dem dau" } }

local TU_DO = { quai = true, ruong = true } -- hai việc này làm trước làm sau đều được

function D.moi(buoc)
	return { buoc = buoc, toi = 0, xong = {} }
end

-- vừa làm xong một việc: trả về các bước phải gửi, theo thứ tự.
-- Gửi bước sau thì Roblox tự coi như đã qua bước trước, nên mở rương trước khi hạ quái thì bước rương đứng chờ
function D.lam(rec, viec: string): { number }
	local out, at = {}, nil
	for i, b in rec.buoc do
		if b.viec == viec then
			at = i
		end
	end
	if not at or at <= rec.toi or rec.xong[viec] then
		return out
	end
	rec.xong[viec] = true
	if not TU_DO[viec] then -- qua đêm rồi thì mấy bước trước có làm hay không cũng thôi chờ
		rec.toi = at
		table.insert(out, at)
	end
	while rec.buoc[rec.toi + 1] and rec.xong[rec.buoc[rec.toi + 1].viec] do
		rec.toi += 1
		table.insert(out, rec.toi)
	end
	return out
end

-- đang ở đâu, cho "thua ở đâu", "thoát lúc nào"
local CHANG = { wait = "Sanh", lobby = "Sanh", camp = "Trai nghi", result = "Tong ket" }
function D.cho(stage: string, day: number, boss: string?): string
	if CHANG[stage] then
		return CHANG[stage]
	elseif stage == "day" then
		return "Ngay " .. day
	elseif stage == "dawn" then
		return "Sau dem " .. day
	end
	return "Dem " .. day .. (stage == "night" and boss and " - " .. boss or "")
end

function D.doi(n: number, bac: number): string
	return ("Doi %d - Bac %d"):format(math.clamp(n, 1, 3), bac)
end

return D
