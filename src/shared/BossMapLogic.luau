-- Ai canh chỗ nào: đội quân sân lâu đài, boss nhỏ, boss ngoài map, boss hầm, boss nóc. Hàm thuần, cùng seed của TRẬN thì ra y như nhau.
-- Mốc do MAP đặt (server/BoCuc), số máu và đòn của từng con ở MobConfig, phần thưởng ở LootLogic.PRIZE.
local K = script and require(script.Parent.LootLogic) or require("./LootLogic")
local M = script and require(script.Parent.MobConfig) or require("./MobConfig")
local ML = script and require(script.Parent.MobLogic) or require("./MobLogic")
local B = {}

B.NGOAI = { "KhongLoDa", "SoiXam", "PhuThuyTro", "KySiGiao" } -- boss ngoài map
B.HAM = { "DoTe", "CaiNgucXich" } -- hầm lâu đài
B.HAM_MANH = 1.55 -- boss hầm lâu đài gắt hơn chừng này (MobLogic.add). Cùng con đó mà đứng ở phế tích, hầm mỏ thì vẫn như thường
B.NOC = { "VuaGiaSat", "DaiTuTe" } -- nóc lâu đài
B.NHO = { -- boss nhỏ theo loại địa điểm
	NhaThoLon = { "CanhMoDen", "CanhMoKiem" },
	PhaoDai = { "CanhMoKiem", "CanhMoBua" },
	PheTich = { "CanhMoBua", "CaiNgucXich", "DoTe" },
	HamMo = { "CanhMoBua", "DoTe" },
}
B.NHO_CHUNG = { "CanhMoBua", "CanhMoKiem", "CanhMoDen" }
B.NGAY1 = { 2, 3 } -- ngày 1 có từng này boss ngoài map
B.NGAY2 = { 7, 8 } -- ngày 2: cả con còn sống từ ngày 1

-- 3 đội quân ở sân lâu đài: ai đứng vào chỗ Linh / Xa / Cho ghi trên mốc trại, truong = đội trưởng. manh: cả đội gắt hơn chừng này (MobLogic.add), cân bằng tests/boss-map.spec.luau
B.QUAN = {
	sat = { Linh = "HiepSiSat", Xa = "XaThu", Cho = "HiepSiSat", truong = "HiepSiSat", manh = 0.95 },
	vac = { Linh = "LinhDaoNgu", Xa = "KeNemVac", Cho = "ChoTro", truong = "KeNemVac", manh = 2.15 },
	le = { Linh = "VeBinhLe", Xa = "XaThu", Cho = "VeBinhLe", truong = "VeBinhLe", manh = 1.41 },
}
B.QUAN_ORDER = { "sat", "vac", "le" }

-- bậc tối thiểu của quái trong lâu đài theo ngày. Mức khuyên: sân 5+, hầm 6+, nóc 8+
B.LAU_DAI = { san = { 2, 3 }, ham = { 2, 3 }, noc = { 2, 3 } }

local function one(rand, list)
	return list[math.min(#list, math.floor(rand() * #list) + 1)]
end

function B.army(seed: number): string
	return one(K.rng(seed, "doi quan"), B.QUAN_ORDER)
end

function B.cellar(seed: number): string
	return one(K.rng(seed, "boss ham"), B.HAM)
end

function B.roof(seed: number): string
	return one(K.rng(seed, "boss noc"), B.NOC)
end

-- boss nhỏ ở ô này. o: id ô, dd: mã địa điểm, khu: khu lâu đài
function B.small(seed: number, o: any, dd: any, khu: any): string
	if dd == "LauDai" then
		return khu == "noc" and B.roof(seed) or khu == "ham" and B.cellar(seed) or one(K.rng(seed, "boss nho", o), B.NHO_CHUNG)
	end
	return one(K.rng(seed, "boss nho", o), B.NHO[dd] or B.NHO_CHUNG)
end

-- boss ngoài map. n: số mốc có trên map. days[i]: ngày do MAP ghi trên mốc (nil thì tự chia)
-- trả về { [số mốc] = { kind, ngay } }, mốc nào không dùng thì không có. Hai con liền số không trùng loại
function B.field(seed: number, n: number, days: { number? }?)
	local rand, out = K.rng(seed, "boss map"), {}
	local order, first = {}, B.NGAY1[1] + math.floor(rand() * (B.NGAY1[2] - B.NGAY1[1] + 1))
	local total = math.min(n, B.NGAY2[1] + math.floor(rand() * (B.NGAY2[2] - B.NGAY2[1] + 1)))
	for i = 1, n do
		order[i] = i
	end
	for i = n, 2, -1 do
		local j = math.floor(rand() * i) + 1
		order[i], order[j] = order[j], order[i]
	end
	local at = math.floor(rand() * #B.NGOAI)
	local given = days and next(days) ~= nil
	for k, i in order do
		local day = given and (days :: any)[i] or not given and k <= total and (k <= first and 1 or 2) or nil
		if day then
			out[i] = { kind = B.NGOAI[(at + k) % #B.NGOAI + 1], ngay = day }
		end
	end
	return out
end

-- mốc trại -> danh sách quái { kind, elite, gần nhất, xa nhất }. them: số đội trưởng thêm (Sương Đặc). quan: tên đội quân lâu đài, nil = trại thường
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
	for _, one in c.loai or {} do -- mốc ghi thẳng loại quái (Quai1, So1...)
		for _ = 1, one.so do
			table.insert(out, { one.kind, false, table.unpack(ML.quanh(one.kind)) })
		end
	end
	return out
end

-- bậc quái: mốc ghi bậc ngày 1, ngày 2 chỗ chưa dọn lên 1 bậc
function B.tier(bac: any, day: number, khu: string?): number
	local b = (type(bac) == "number" and math.floor(bac) or 1) + day - 1
	local low = khu and B.LAU_DAI[khu]
	return math.clamp(low and math.max(b, low[math.min(day, #low)]) or b, 1, #M.BAC.hp)
end

return B
