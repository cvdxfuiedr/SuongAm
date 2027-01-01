-- Độ khó "Sương Đặc" bậc 0..5, hàm thuần. Bậc 0 = game thường: hàm nào ở đây cũng phải trả lại y nguyên thứ được đưa vào.
-- Bậc của trận nằm ở workspace BacKho (server đặt, client đọc). Thưởng theo bậc ở KinhLogic.KHO, chữ ở Chu/DoKho.
local D = {}

D.MAX = 5
-- nhân vào máu, sát thương. Quái tăng ít hơn boss vì từ bậc 2 trại nào cũng đã thêm một đội trưởng. quai: quái ngày, kẻ canh mộ, sự kiện | boss: boss đêm. tests/do-kho*.spec.luau in bảng mô phỏng theo các số này
D.BAC = {
	[0] = { quaiMau = 1, quaiDau = 1, bossMau = 1, bossDau = 1 },
	{ quaiMau = 1.06, quaiDau = 1.05, bossMau = 1.09, bossDau = 1.35 },
	{ quaiMau = 1.12, quaiDau = 1.1, bossMau = 1.18, bossDau = 1.48 },
	{ quaiMau = 1.18, quaiDau = 1.15, bossMau = 1.27, bossDau = 1.6 },
	{ quaiMau = 1.24, quaiDau = 1.2, bossMau = 1.36, bossDau = 1.73 },
	{ quaiMau = 1.3, quaiDau = 1.25, bossMau = 1.45, bossDau = 1.8 },
}
-- mỗi bậc thêm một luật, bậc trên giữ mọi luật của bậc dưới
D.LUAT = { "suong", "tinhnhue", "sukien", "binh", "dienSom" }

D.SUONG = 20 -- sương báo, thu, thu xong đều sớm hơn chừng này giây. Đêm vẫn xuống đúng giờ
D.BINH = 1 -- bớt mấy bình
D.DIEN = 0.15 -- boss đổi pha sớm hơn chừng này phần máu

function D.clamp(bac: any): number
	return type(bac) == "number" and bac == bac and math.clamp(math.floor(bac), 0, D.MAX) or 0
end

function D.at(bac: any)
	return D.BAC[D.clamp(bac)]
end

function D.has(bac: any, luat: string): boolean
	return (table.find(D.LUAT, luat) :: number) <= D.clamp(bac)
end

-- ===== mở bậc, chọn bậc =====
-- won = bậc cao nhất từng người đang có mặt đã thắng (-1 = chưa thắng trận nào). Trả về bậc cao nhất cả đội chọn được
function D.open(won: { any }): number
	local top = -1
	for _, n in won do
		if type(n) == "number" and n == n then
			top = math.max(top, math.floor(n))
		end
	end
	return math.clamp(top + 1, 0, D.MAX)
end

-- client xin bậc này có được không (top = D.open). nil = không
function D.pick(want: any, top: number): number?
	if type(want) ~= "number" or want ~= want or want ~= math.floor(want) or want < 0 or want > math.min(top, D.MAX) then
		return nil
	end
	return want
end

-- ===== từng luật =====
-- kế hoạch sương của ngày (FogLogic.plan): các mốc tới sớm hơn. Sửa thẳng vào plan rồi trả lại nó
function D.fog(plan, bac: number)
	if D.has(bac, "suong") then
		for _, e in plan.day do
			if e.ring then
				e.at -= D.SUONG
				e.till = e.till and e.till - D.SUONG
			end
		end
	end
	return plan
end

-- mấy đội trưởng thêm vào mỗi trại
function D.captains(bac: number): number
	return D.has(bac, "tinhnhue") and 1 or 0
end

-- số bình mang được
function D.flasks(n: number, bac: number): number
	return D.has(bac, "binh") and math.max(1, n - D.BINH) or n
end

-- bảng số của boss ở bậc này. Bậc 0 trả lại đúng bảng gốc. Máu thì Fight nhân riêng (theo đêm và số người)
-- n = số người: đội đông cứu được nhau nên boss đánh đau thêm. Không đưa thì như một người
D.DOI = { 1, 1.07, 1.16 }
function D.boss(cfg, bac: number, n: number?)
	local k = D.at(bac)
	if D.clamp(bac) == 0 then
		return cfg
	end
	local c = table.clone(cfg)
	local dau = k.bossDau * D.DOI[math.clamp(n or 1, 1, #D.DOI)]
	c.DAU = dau
	c.BURN = cfg.BURN and cfg.BURN * dau
	if D.has(bac, "dienSom") then
		c.PHASE_AT = {}
		for i, at in cfg.PHASE_AT do
			c.PHASE_AT[i] = at + D.DIEN
		end
		if cfg.PAIR then -- cặp chó đổi pha khi một con ngã: con đầu ngã sớm, phần máu còn lại dồn cho con kia
			c.PAIR = table.clone(cfg.PAIR)
			c.PAIR.fallAt = D.DIEN
		end
	end
	return c
end

-- ===== bảng thử (DEV) =====
-- ai được dùng: trong Studio thì ai cũng được, ngoài Studio chỉ chủ game. rank = hạng trong nhóm (game của nhóm thì chủ nhóm = 255)
function D.dev(studio: boolean, byGroup: boolean, creatorId: number, userId: number, rank: number?): boolean
	if studio then
		return true
	elseif creatorId <= 0 then
		return false
	end
	return byGroup and rank == 255 or not byGroup and userId == creatorId
end

return D
