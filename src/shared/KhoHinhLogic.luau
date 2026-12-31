-- Hình quái, boss nằm ở kho nào, map nào cần con nào. Hàm thuần: server (KhoHinh) dùng để cất hình thừa, client dùng để tìm hình.
-- Vì sao: mọi thứ trong ReplicatedStorage gửi hết cho từng máy lúc vào game, kể cả hình của hai map kia.
local M = script and require(script.Parent.MobConfig) or require("./MobConfig")
local A = script and require(script.Parent.ArtNames) or require("./ArtNames")
local N = script and require(script.Parent.NightConfig) or require("./NightConfig")
local K = {}

-- kho đứng trước thắng: Map1_*, Map2_*, Map3_* là bản vẽ lại, Quai / SuKien / QuaiMoi là bản cũ.
-- Map3_* đứng đầu ở Map 3, đứng cuối ở map khác: Xạ Thủ, Khổng Lồ bản đầm chỉ Map 3 mới mặc
local QUAI = { "Map1_BossVo", "Map1_Quai", "Map1_Quai2", "Map1_Quai3", "Map1_Trum", "Map2_Quai", "Map2_Trum", "Quai", "SuKien", "QuaiMoi", "CoQuan", "Map3_Quai", "Map3_Trum" }
local BOSS = { "Map1_BossVo", "Map1_Trum", "Map2_Trum" } -- hết mấy kho này thì tới hình nằm thẳng trong DoHoa
local QUAI3, BOSS3 = { "Map3_Quai", "Map3_Trum", table.unpack(QUAI) }, { "Map3_Trum", table.unpack(BOSS) }

K.BO = { "CongTrinh" } -- công trình rời của bản đồ cũ: không code nào đọc nữa
K.MON = { Map2_Quai = 2, Map2_Trum = 2, Map2_DoRong = 2, Map3_Quai = 3, Map3_Trum = 3 } -- món lẻ trong kho này (bẫy, rìu, lưới, xe tang) chỉ map đó dùng
K.LUON = { LaiBuonRong = true } -- lái buôn rong đi trên cả ba map

function K.quai(map: number): { string }
	return map == 3 and QUAI3 or QUAI
end

function K.boss(map: number, id: string): { string }
	return (map == 3 or id == "LaoLaiDoChim") and BOSS3 or BOSS
end

function K.laBoss(name: string): boolean
	return name == "KeGacChuong" or A.BOSS[name] ~= nil
end

-- nhặt mọi tên quái ghi trong bảng dữ liệu của map (mốc trại, boss nhỏ, lính đưa xe...) bỏ vào out
function K.nhat(t: any, out)
	if type(t) == "string" then
		for _, kind in M.CAP[t] or { t } do
			if M.KINDS[kind] then
				out[kind] = true
			end
		end
	elseif type(t) == "table" then
		for _, v in t do
			K.nhat(v, out)
		end
	end
	return out
end

-- đòn của con này ném ra hình con khác (quạ của Bà Mối Tơ Quạ): phải giữ cả con đó
function K.kem(kind: string, out)
	out[kind] = true
	for name in M.KINDS[kind] and M.KINDS[kind].attacks or {} do
		local h = M.ATTACKS[name] and M.ATTACKS[name].hinh
		if h and M.KINDS[h] then
			out[h] = true
		end
	end
	return out
end

-- can: { [tên] = true } quái map này gọi ra. Thêm boss ba đêm và hình kèm
function K.du(map: number, can)
	local out = {}
	for kind in can do
		K.kem(kind, out)
	end
	for n = 1, 3 do
		for _, id in N.listOf(n, map) do
			out[id] = true
		end
	end
	return out
end

-- co: { [kho] = { tên con... } }, goc: tên nằm thẳng trong DoHoa. Trả về { { kho (nil = nằm thẳng trong DoHoa), ten } } những món cất đi được
function K.cat(map: number, can, co, goc: { string })
	local out, thang = {}, {}
	local function chu(name: string): string? -- kho có bản thắng
		if thang[name] == nil then
			thang[name] = ""
			for _, kho in K.laBoss(name) and K.boss(map, name) or K.quai(map) do
				if co[kho] and table.find(co[kho], name) then
					thang[name] = kho
					break
				end
			end
		end
		return thang[name]
	end
	for kho, list in co do
		for _, name in list do
			local bo
			if K.LUON[name] then
				bo = false
			elseif K.laBoss(name) or M.KINDS[name] then
				bo = not can[name] or chu(name) ~= kho
			else
				bo = K.MON[kho] ~= nil and K.MON[kho] ~= map
			end
			if bo then
				table.insert(out, { kho = kho, ten = name })
			end
		end
	end
	for _, name in goc do
		if table.find(K.BO, name) or K.laBoss(name) and (not can[name] or chu(name) ~= "") then
			table.insert(out, { ten = name })
		end
	end
	return out
end

return K
