-- Trận ngắn: 1 ngày, 1 đêm, khoảng 20 phút tính cả sảnh. Hàm thuần, server và client dùng chung.
-- Trận đủ không đọc số nào ở đây. Số cân bằng tests/tran-ngan.spec.luau, tài liệu docs/tran-ngan.md.
local R = script and require(script.Parent.RunConfig) or require("./RunConfig")
local K = script and require(script.Parent.KinhLogic) or require("./KinhLogic")
local Loot = script and require(script.Parent.LootLogic) or require("./LootLogic")
local T = {}

T.CO = "TranNgan" -- thuộc tính trên workspace: cả đội đang chọn (ở sảnh) hoặc đang đi (trong trận) trận ngắn

-- giây từ đầu ngày, cùng thứ tự với R.DAY
T.DAY = {
	{ at = 0, kind = "open" },
	{ at = 180, kind = "warn", ring = 1 },
	{ at = 210, kind = "shrink", ring = 1, till = 390 },
	{ at = 540, kind = "warn", ring = 2 },
	{ at = 570, kind = "shrink", ring = 2, till = 720 },
	{ at = 780, kind = "night" },
}
for _, e in T.DAY do
	e.at /= R.NHANH
	e.till = e.till and e.till / R.NHANH
end
T.NIGHT = T.DAY[#T.DAY].at

T.DOM = 1.6 -- nhân vào mọi Đốm Sáng kiếm được
T.RUONG = 1 -- rương tốt hơn ngày 1 của trận đủ chừng này bậc (rương tốt nhất vẫn là bậc 3)
T.who = { hpMax = 460, dmg = 2.22, flasks = 4 } -- chỉ số lúc vào đêm, boss cân theo số này

-- Trùm của trận ngắn: boss đêm 1 và đêm 2 của trận đủ, mỗi con một mức máu (nhân vào máu gốc, như NightConfig.hp).
-- Trùm cuối chọn ở bia đá không áp dụng ở đây
T.BOSS = { "KeGacChuong", "CapChoXich", "CoThuTro", "QuyDaBao" }
T.HP = { KeGacChuong = 2.4, CapChoXich = 2.4, CoThuTro = 1.15, QuyDaBao = 1.1 }

-- Thưởng: tính theo phút thì không mục nào hơn trận đủ. manh: phần trăm có 1 mảnh kính khi thắng
T.THANG = { xu = 55, manh = 75 }
T.THUA = 8
T.CO_MAT = 0.5 -- có mặt ít hơn chừng này phần của trận thì chỉ nhận mức thua: khỏi vào ké lúc boss sắp chết
T.KHOA_CONG = 5 -- cổng sắp mở (giây) thì thôi đổi

-- sự kiện trong ngày: đều vào ngày 1, dời về lúc sương đứng yên
local GIO = { tanlua = { 100, 400 }, kesan = { 400, 400 } }

-- kế hoạch sương của trận đủ -> của trận ngắn. Sửa thẳng vào plan rồi trả lại nó. Gọi TRƯỚC DoKho.fog
function T.plan(plan)
	plan.ngan = true
	plan.day = {}
	for i, e in T.DAY do
		plan.day[i] = table.clone(e)
	end
	return plan
end

-- list = SuKienLogic.list. Trận đủ thì trả lại y nguyên
function T.suKien(list: { any }, plan): { any }
	local e = plan and plan.ngan and list[1]
	if not e then
		return plan and plan.ngan and {} or list
	end
	local gio = GIO[e.kind]
	return { { kind = e.kind, day = 1, at = gio and gio[e.at * R.NHANH < 300 and 1 or 2] / R.NHANH or e.at } }
end

function T.pick(seed: number, want: string?): string
	return want and T.HP[want] and want or T.BOSS[seed * 7 // 5 % #T.BOSS + 1]
end

-- won: thắng và có mặt đủ lâu | te: trùm đã được dâng Vật Tế. Trả về gói cùng kiểu với KinhLogic.award
function T.award(seed: any, userId: number, won: boolean, kho: number?, te: boolean?)
	local k = type(kho) == "number" and math.clamp(kho, 0, K.KHO_MAX) or 0
	local rand, list = Loot.rng(seed, "kinh", userId), {}
	if won and (rand() * 100 < T.THANG.manh or te) then
		table.insert(list, K.roll(rand, K.odds(1, k)))
	end
	return { xu = won and math.floor(T.THANG.xu * K.KHO[k].xu + 0.5) or T.THUA, kinh = list, dem = won and 1 or 0, bac = k }
end

return T
