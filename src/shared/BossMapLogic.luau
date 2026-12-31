-- Ai canh chỗ nào trên Map 1: đội quân của thành, sáu boss nhỏ, boss ngoài map. Hàm thuần, cùng seed của TRẬN thì ra y như nhau.
local K = script and require(script.Parent.LootLogic) or require("./LootLogic")
local M = script and require(script.Parent.MobConfig) or require("./MobConfig")
local ML = script and require(script.Parent.MobLogic) or require("./MobLogic")
local TL = script and require(script.Parent.TraiLon) or require("./TraiLon")
local B = {}

B.NGOAI = { "KhongLoDa", "SoiXam", "PhuThuyTro", "KySiGiao" } -- boss ngoài map
-- boss nhỏ. Hai chỗ có hình người vẽ dựng sẵn thì luôn đúng con đó, bốn chỗ kia (đồn canh, mỏ đá, gò giá treo, trại vây) bốc theo trận, không trùng nhau
B.RIENG = { noc = "VuaGiaSat", san = "KySiGiao" }
B.NHO_CHUNG = { "CanhMoBua", "CanhMoKiem", "CanhMoDen", "DoTe", "CaiNgucXich" }

-- 3 đội quân của thành (sân duyệt binh, nền tháp): ai đứng vào chỗ Linh / Xa / Cho ghi trên mốc trại, truong = đội trưởng. manh: cả đội gắt hơn chừng này (MobLogic.add), cân bằng tests/boss-map.spec.luau
B.QUAN = {
	sat = { Linh = "HiepSiSat", Xa = "XaThu", Cho = "ChoTro", truong = "HiepSiSat", manh = 0.95 },
	vac = { Linh = "LinhDaoNgu", Xa = "KeNemVac", Cho = "ChoTro", truong = "KeNemVac", manh = 2.15 },
	le = { Linh = "VeBinhLe", Xa = "XaThu", Cho = "ChoTro", truong = "VeBinhLe", manh = 1.41 },
}
B.QUAN_ORDER = { "sat", "vac", "le" }

-- bậc của sáu boss nhỏ ở ngày 1 (ngày 2 lên 1 bậc). Mức khuyên: thường 4+, kỵ sĩ 5+, vua 8+
B.BAC_NHO = 2

local function one(rand, list)
	return list[math.min(#list, math.floor(rand() * #list) + 1)]
end

function B.army(seed: number): string
	return one(K.rng(seed, "doi quan"), B.QUAN_ORDER)
end

-- boss nhỏ chỗ thứ i. khu, con: thuộc tính Khu, Con của mốc. Người vẽ đã ghi tên con thì luôn đúng con đó
function B.small(seed: number, i: number, khu: any, con: any): string
	if type(con) == "string" and M.KINDS[con] then
		return con
	end
	if B.RIENG[khu] then
		return B.RIENG[khu]
	end
	local rand, list = K.rng(seed, "boss nho"), table.clone(B.NHO_CHUNG)
	for k = #list, 2, -1 do
		local j = math.floor(rand() * k) + 1
		list[k], list[j] = list[j], list[k]
	end
	return list[i % #list + 1] -- bốn chỗ bốc mang số 3..6 nên không trùng
end

-- boss ngoài map. days = { [số mốc] = ngày }, chỗ và ngày do BoCucLogic.plan chọn. Trả về { [số mốc] = { kind, ngay } }.
-- Chia đều 4 loại, ngày 1 các con đều khác nhau
function B.field(seed: number, days: { [number]: number })
	local rand, order = K.rng(seed, "boss map"), {}
	for i in days do
		table.insert(order, i)
	end
	table.sort(order, function(a, b)
		if days[a] ~= days[b] then
			return days[a] < days[b]
		end
		return a < b
	end)
	local out, at = {}, math.floor(rand() * #B.NGOAI)
	for k, i in order do
		out[i] = { kind = B.NGOAI[(at + k) % #B.NGOAI + 1], ngay = days[i] }
	end
	return out
end

-- mốc trại -> danh sách quái { kind, elite, gần nhất, xa nhất }. them: số đội trưởng thêm (Sương Đặc). quan: tên đội quân của thành, nil = trại thường
function B.troops(c, quan: string?, them: number?)
	local q = quan and B.QUAN[quan] or { Linh = "LinhDaoNgu", Cho = "ChoTro", Xa = "XaThu", truong = "LinhDaoNgu" }
	local out = {}
	for i = 1, (c.captain and 1 or 0) + (them or 0) do
		table.insert(out, { not quan and c.loai and c.loai[1].kind or q.truong, true, 0, 4 + i })
	end
	for _, row in { { q.Linh, c.linh, 4, 12 }, { q.Cho, c.cho, 5, 14 }, { q.Xa, c.xa, 9, 16 }, { "QuaChanSat", c.qua or 0, 8, 16 } } do
		for _ = 1, row[2] do
			table.insert(out, { row[1], false, row[3], row[4] })
		end
	end
	for _, list in { c.loai or {}, c.them or {} } do -- mốc ghi thẳng loại quái (Quai1, So1...); them: lính riêng ở TraiLon
		for _, one in list do
			for _ = 1, one.so do
				table.insert(out, { one.kind, false, table.unpack(ML.quanh(one.kind)) })
			end
		end
	end
	return out
end

-- quân thêm theo số người: { kind, false, gần, xa } như troops
function B.them(c, quan: string?, team: number)
	local out, kind = {}, TL.loaiThem(c, quan and B.QUAN[quan].Linh or "LinhDaoNgu")
	for _ = 1, TL.so(team) do
		table.insert(out, { kind, false, table.unpack(ML.quanh(kind)) })
	end
	return out
end

-- bậc quái: mốc ghi bậc ngày 1, ngày 2 chỗ chưa dọn lên 1 bậc
function B.tier(bac: any, day: number): number
	return math.clamp((type(bac) == "number" and math.floor(bac) or 1) + day - 1, 1, #M.BAC.hp)
end

return B
