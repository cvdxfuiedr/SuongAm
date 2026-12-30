-- Trận ngắn: 1 ngày, 1 đêm, khoảng 20 phút tính cả sảnh. Hàm thuần, server và client dùng chung.
-- Trận đủ không đọc số nào ở đây. Số cân bằng tests/tran-ngan.spec.luau, tài liệu docs/tran-ngan.md.
local R = script and require(script.Parent.RunConfig) or require("./RunConfig")
local K = script and require(script.Parent.KinhLogic) or require("./KinhLogic")
local Night = script and require(script.Parent.NightConfig) or require("./NightConfig")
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

-- Trùm của trận ngắn: map khai (T.khai), không khai thì lấy boss đêm 1 và đêm 2 của trận đủ (NightConfig).
-- HP: hệ số máu đã cân riêng (nhân vào máu gốc, như NightConfig.hp). Con chưa có ở đây thì tính từ đêm nó thuộc về nhân HP_DEM, không thuộc đêm nào thì HP_LA.
-- Trùm cuối chọn ở bia đá không áp dụng ở đây
T.HP_DEM = { 1.5, 0.77, 0.75 }
T.HP_LA = 1.2
T.HP = { KeGacChuong = 2.4, CapChoXich = 2.4, CoThuTro = 1.15, QuyDaBao = 1.1, LaoLaiDoChim = 1.08 }

-- Thưởng: tính theo phút thì không mục nào hơn trận đủ. manh: phần trăm có 1 mảnh kính khi thắng
T.THANG = { xu = 55, manh = 75 }
T.THUA = 8
T.CO_MAT = 0.5 -- có mặt ít hơn chừng này phần của trận thì chỉ nhận mức thua: khỏi vào ké lúc boss sắp chết
T.KHOA_CONG = 5 -- cổng sắp mở (giây) thì thôi đổi

-- sự kiện trong ngày: đều vào ngày 1, dời về lúc sương đứng yên
local GIO = { tanlua = { 100, 400 }, kesan = { 400, 400 } }

-- ===== map khai gì =====
local function so(v: any, lo: number, hi: number): number?
	return type(v) == "number" and v >= lo and v <= hi and v or nil
end

local function mauCua(id: string): number
	if T.HP[id] then
		return T.HP[id]
	end
	local function thuoc(dem: number): boolean
		if table.find(Night.listOf(dem) or { Night[dem].boss }, id) then
			return true
		end
		for _, m in Night.MAP do
			if m[dem] and table.find(m[dem], id) then
				return true
			end
		end
		return false
	end
	for dem, n in ipairs(Night) do
		if thuoc(dem) then
			return n.hp * (T.HP_DEM[dem] or T.HP_DEM[#T.HP_DEM])
		end
	end
	return T.HP_LA
end

-- tt = thuộc tính của map (MapSo, TenMap, Ngan...), coBoss = bảng boss game đang có (BossConfig.LIST). Thiếu hay sai thì lấy mặc định, sai thì ghi vào loi.
-- Trả về { ten, boss = { tên }, hp = { [tên] = hệ số }, r0?, r1?, r2?, loi = { chữ } }
function T.khai(tt: { [string]: any }, coBoss: { [string]: any })
	local map = tonumber(tt.MapSo) or 1
	local macDinh = "Map " .. map
	local out: any = { ten = macDinh, boss = {}, hp = {}, loi = {} }
	if type(tt.TenMap) == "string" and tt.TenMap:match("%S") then
		out.ten = tt.TenMap:gsub("[^%w%s%-_]", ""):sub(1, 30) -- lên bảng thống kê: chỉ chữ không dấu, số
		out.ten = out.ten:match("%S") and out.ten or macDinh
	end
	local function them(id: string, hp: number?)
		if not out.hp[id] then
			table.insert(out.boss, id)
			out.hp[id] = hp or mauCua(id)
		end
	end
	if type(tt.NganBoss) == "string" then -- "CoThuTro, QuyDaBao=1.3"
		for muc in tt.NganBoss:gmatch("[^,]+") do
			local id, dau, hp = muc:match("^%s*([%w_]+)%s*(=?)%s*(.-)%s*$")
			if not id or not coBoss[id] then
				table.insert(out.loi, "NganBoss: không có boss " .. muc)
			else
				local n = so(tonumber(hp), 0.1, 10)
				if dau == "=" and not n then
					table.insert(out.loi, "NganBoss: hệ số máu phải từ 0,1 tới 10: " .. muc)
				end
				them(id, n)
			end
		end
	end
	if #out.boss == 0 then
		for dem = 1, 2 do
			for _, id in Night.listOf(dem, map) or { Night[dem].boss } do
				them(id)
			end
		end
	end
	for khoa, ten in { r0 = "NganR0", r1 = "NganR1", r2 = "NganR2" } do
		out[khoa] = so(tt[ten], 40, 20000)
		if tt[ten] ~= nil and not out[khoa] then
			table.insert(out.loi, ten .. ": phải là số từ 40 tới 20000")
		end
	end
	if out.r0 or out.r1 or out.r2 then -- vòng mở phải trùm cả góc map, các vòng sau nhỏ dần. Sai một số thì bỏ cả ba
		local r0, r1, r2 = out.r0 or R.R0, out.r1 or R.R1, out.r2 or R.R2
		if r0 < R.HALF * math.sqrt(2) or r0 <= r1 or r1 <= r2 then
			table.insert(out.loi, ("NganR0, NganR1, NganR2: %d, %d, %d phải nhỏ dần và NganR0 phải trùm góc map (từ %d)"):format(r0, r1, r2, math.ceil(R.HALF * math.sqrt(2))))
			out.r0, out.r1, out.r2 = nil, nil, nil
		end
	end
	return out
end

-- vòng thứ i phải chứa trọn vòng sau nó và cố nằm trong map, như FogLogic.plan
local function xep(plan, i: number)
	local r, trong, m = plan.rings[i], plan.rings[i + 1], plan.map
	local box, reach = math.max(0, m.half - r.r), math.max(0, r.r - trong.r)
	local x, z = math.clamp(r.x, m.x - box, m.x + box), math.clamp(r.z, m.z - box, m.z + box)
	local dx, dz = x - trong.x, z - trong.z
	local d = math.sqrt(dx * dx + dz * dz)
	if d > reach then
		x, z = trong.x + dx / d * reach, trong.z + dz / d * reach
	end
	r.x, r.z = x, z
end

-- kế hoạch sương của trận đủ -> của trận ngắn. Sửa thẳng vào plan rồi trả lại nó. Gọi TRƯỚC DoKho.fog.
-- Vòng sương giữ như trận đủ của map đó, map khai bán kính riêng (T.khai) thì đổi
function T.plan(plan, khai: any?)
	plan.ngan = true
	local v = plan.rings
	if khai and (khai.r0 or khai.r1 or khai.r2) and #v == 3 then
		v[1].r, v[2].r, v[3].r = khai.r0 or v[1].r, khai.r1 or v[2].r, khai.r2 or v[3].r
		xep(plan, 2)
	end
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

function T.pick(seed: number, khai, want: string?): string
	return want and khai.hp[want] and want or khai.boss[seed * 7 // 5 % #khai.boss + 1]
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
