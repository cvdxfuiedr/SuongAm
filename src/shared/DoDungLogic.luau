-- Đồ dùng một lần: mỗi người mang tối đa 4 LOẠI, mỗi loại chồng được vài cái. Hàm thuần, server và client dùng chung.
-- s.dung = { { id, n }, ... } nằm trong trạng thái của LootLogic. Server quyết định hết, client chỉ gửi "dùng ô này, mình đang thấy món kia".
local D = {}

D.SLOTS = 4
D.COOL = 0.7 -- giây giữa 2 lần dùng
D.SOULS = 20 -- món thừa (chồng đủ rồi) đổi ra chừng này Đốm Sáng

-- max: chồng mấy cái | gia: giá ở lái buôn | nem: ném đi, phải có hướng | tu: tự dùng khi cần, bấm không được | motMinh: chỉ có tác dụng khi chơi một mình | thang: ném thẳng tới chỗ đang nhìn, không tự nhắm | ngay: chỉ dùng được ban ngày, boss đêm không mắc
D.KINDS = {
	theluc = { max = 3, gia = 70, secs = 15, regen = 22 }, -- đầy thể lực ngay, rồi hồi thêm regen mỗi giây trong secs
	bom = { max = 4, gia = 90, nem = true, far = 30, r = 9, damage = 85, poise = 16, speed = 42 }, -- nổ quanh r stud
	dao = { max = 8, gia = 30, nem = true, far = 52, half = 1.7, damage = 34, poise = 5, speed = 110 }, -- bay thẳng, trúng con đầu tiên
	mo = { max = 3, gia = 110, secs = 30, dmg = 0.2, chat = "lua" }, -- Mỡ Đổi Chất: bôi vào thì đòn mang chất in trên lọ, đè lên chất sẵn có. 5 lọ còn lại (mo_<chất>) thêm ở dưới
	bui = { max = 2, gia = 130, ult = 45 },
	suong = { max = 2, gia = 100, secs = 60, cut = 0.65 },
	sanh = { max = 4, gia = 25, nem = true, thang = true, ngay = true, far = 28, speed = 46, r = 34 }, -- vỡ kêu: quái đang rảnh trong r stud đi tới xem
	keo = { max = 2, gia = 90, ngay = true, secs = 20, thay = 0.4, nghe = 5 }, -- quái chỉ thấy từ thay phần tầm nhìn, nghe từ nghe stud. Ra đòn là hết
	dau = { max = 2, gia = 110, nem = true, thang = true, ngay = true, far = 24, speed = 40, moi = 6, tam = 40 }, -- lính trong tam stud bỏ người mà vây lấy nó trong moi giây
	tuva = { max = 2, gia = 70, ngay = true, r = 95 }, -- riêng Map 1: thổi thì lính đang rảnh trong r stud kéo cả tới chỗ mình đứng xem
	phaotep = { max = 4, gia = 40, nem = true, ngay = true, thang = true, far = 30, speed = 44, r = 14, damage = 12, poise = 3, giat = 1.8 }, -- riêng Map 2: nổ lách tách, thú trong r stud giật mình đứng im giat giây (con to thì không)
	giaidoc = { max = 3, gia = 45, secs = 25 }, -- riêng Map 3: hết độc ngay, trong secs giây không ngấm độc lại (Mobs đọc thuộc tính Dung_giaidoc)
	hoisinh = { max = 1, gia = 400, tu = true, motMinh = true },
}
D.THU = { ChoTro = true, NaiSo = true } -- Pháo Tép làm giật mình cả mấy con này, ngoài các loài có cờ thu trong MobConfig
D.ORDER = { "theluc", "bom", "dao", "mo", "bui", "suong", "sanh", "keo", "dau", "tuva", "phaotep", "giaidoc", "hoisinh" }
D.MO = { "mo" } -- 6 lọ mỡ, bôi lọ mới thì lọ cũ hết
for _, chat in { "set", "thanh", "mau", "bang", "doc" } do
	local id = "mo_" .. chat
	D.KINDS[id] = table.clone(D.KINDS.mo)
	D.KINDS[id].chat = chat
	table.insert(D.MO, id)
	table.insert(D.ORDER, id)
end

-- món dùng xong còn tác dụng một lúc: thuộc tính Dung_<món> trên người và đồng hồ trên màn hình
D.BUFFS = { "theluc", "suong", "keo", "giaidoc", table.unpack(D.MO) }

-- tỉ lệ từng món theo chỗ rơi: { món, phần, số cái mỗi lần }. "mo" = một trong 6 lọ, đều nhau
D.ODDS = {
	quai = { { "theluc", 3, 1 }, { "dao", 4, 2 }, { "bom", 2, 1 }, { "mo", 1, 1 }, { "sanh", 2, 2 } },
	thung = { { "theluc", 3, 1 }, { "dao", 4, 2 }, { "bom", 3, 1 }, { "mo", 2, 1 }, { "suong", 1, 1 }, { "sanh", 3, 2 }, { "keo", 1, 1 } },
	ruong = { { "bom", 3, 2 }, { "mo", 3, 1 }, { "bui", 3, 1 }, { "suong", 2, 1 }, { "keo", 2, 1 }, { "dau", 2, 1 }, { "hoisinh", 1, 1 } },
}

-- món riêng của map: chỉ map đó mới rơi
D.RIENG = {
	[1] = { quai = { "tuva", 1, 1 }, thung = { "tuva", 2, 1 }, ruong = { "tuva", 2, 1 } },
	[2] = { quai = { "phaotep", 2, 2 }, thung = { "phaotep", 3, 2 }, ruong = { "phaotep", 2, 3 } },
	[3] = { quai = { "giaidoc", 2, 1 }, thung = { "giaidoc", 2, 1 }, ruong = { "giaidoc", 2, 2 } },
}
function D.themMap(map: number)
	for from, row in D.RIENG[map] or {} do
		table.insert(D.ODDS[from], row)
	end
end
if script then
	D.themMap(require(script.Parent.RunConfig).MAP)
end

local function whole(v: any): number?
	return type(v) == "number" and v == v and v % 1 == 0 and v or nil
end

local function find(s, id: string): (any, number?)
	for i, x in s.dung do
		if x.id == id then
			return x, i
		end
	end
	return nil, nil
end

function D.count(s, id: string): number
	local x = find(s, id)
	return x and x.n or 0
end

-- thêm n cái. Trả về số vào túi, số thừa, và lý do ("day" = đủ 4 loại rồi | "chong" = loại này đủ rồi | nil)
function D.add(s, id: string, n: number): (number, number, string?)
	local k = D.KINDS[id]
	n = math.max(0, math.floor(n))
	if not k or n == 0 then
		return 0, n, nil
	end
	local x = find(s, id)
	if not x then
		if #s.dung >= D.SLOTS then
			return 0, n, "day"
		end
		x = { id = id, n = 0 }
		table.insert(s.dung, x)
	end
	local got = math.min(n, k.max - x.n)
	x.n += got
	return got, n - got, got < n and "chong" or nil
end

-- bớt 1 cái, hết thì ô đó trống ra
function D.take(s, id: string): boolean
	local x, i = find(s, id)
	if not x then
		return false
	end
	x.n -= 1
	if x.n <= 0 then
		table.remove(s.dung, i)
	end
	return true
end

-- bỏ cả ô. seen: món người chơi đang thấy ở ô đó, túi vừa đổi thì thôi
function D.drop(s, slot: any, seen: any): any
	local i = whole(slot)
	local x = i and s.dung[i]
	if not x or x.id ~= seen then
		return nil
	end
	return table.remove(s.dung, i)
end

-- dùng món ở ô này được không. f = { stamina, staminaMax, ult, hero } tình trạng lúc bấm. Trả về món, hoặc nil + lý do
-- "doi" túi vừa đổi | "tu" món tự dùng | "day" đang đầy rồi, dùng phí
function D.check(s, slot: any, seen: any, f): (string?, string?)
	local i = whole(slot)
	local x = i and s.dung[i]
	if not x or x.id ~= seen then
		return nil, "doi"
	end
	local k = D.KINDS[x.id]
	if k.tu then
		return nil, "tu"
	elseif x.id == "bui" and (not f.hero or f.ult >= 100) then
		return nil, "day"
	end
	return x.id, nil
end

local function pick(rand, rows): (string, number)
	local sum = 0
	for _, r in rows do
		sum += r[2]
	end
	local x = rand() * sum
	for _, r in rows do
		x -= r[2]
		if x < 0 then
			return r[1], r[3]
		end
	end
	return rows[1][1], rows[1][3]
end

-- lọ mỡ bất kỳ
function D.jar(rand): string
	return D.MO[math.min(#D.MO, math.floor(rand() * #D.MO) + 1)]
end

-- bốc 1 món theo chỗ rơi. alone = đội chỉ có 1 người: không thì đừng cho bùa tự hồi sinh
function D.roll(rand, from: string, alone: boolean): (string, number)
	local id, n = pick(rand, D.ODDS[from])
	if D.KINDS[id].motMinh and not alone then
		return "bui", 1
	end
	return id == "mo" and D.jar(rand) or id, n
end

-- hệ số sát thương sương khi đang có bùa trốn sương
function D.fogCut(till: number?, now: number): number
	return till and now < till and 1 - D.KINDS.suong.cut or 1
end

-- lọ mỡ đang bôi: hệ số sát thương và chất của nó. dung = { [món] = lúc hết }
function D.grease(dung, now: number): (number, string?)
	for _, id in dung and D.MO or {} do
		if dung[id] and now < dung[id] then
			return 1 + D.KINDS[id].dmg, D.KINDS[id].chat
		end
	end
	return 1, nil
end

-- quái nhìn người này kém đi bao nhiêu khi đang ngậm kẹo lặng: { thay, nghe }, nil = như thường (MobLogic, CoQuanLogic đọc p.kin)
function D.hidden(till: number?, now: number): any
	return till and now < till and D.KINDS.keo or nil
end

-- chỗ rơi của món ném: nhắm con địch gần hướng nhìn nhất trong tầm, không có thì ném ra trước mặt. foes = { { x, y, z, radius } }
function D.aim(id: string, x: number, y: number, z: number, yaw: number, foes): (number, number, number, any)
	local k = D.KINDS[id]
	local fx, fz = -math.sin(yaw), -math.cos(yaw)
	local best, score
	for _, e in k.thang and {} or foes do
		local dx, dz = e.x - x, e.z - z
		local d = math.sqrt(dx * dx + dz * dz)
		if d > 0.1 and d - e.radius <= k.far and math.abs(e.y - y) < 18 then
			local dot = (dx * fx + dz * fz) / d
			if dot > 0.6 then
				local s = d * (2.2 - dot)
				if not score or s < score then
					best, score = e, s
				end
			end
		end
	end
	if best then
		return best.x, best.y, best.z, best
	end
	local far = (id == "dao" or k.thang) and k.far or 18
	return x + fx * far, y, z + fz * far, nil
end

-- những con dính bom nổ ở (x, y, z)
function D.blast(id: string, x: number, y: number, z: number, foes)
	local k, out = D.KINDS[id], {}
	for _, e in foes do
		if (e.x - x) ^ 2 + (e.z - z) ^ 2 <= (k.r + e.radius) ^ 2 and math.abs(e.y - y) < 9 then
			table.insert(out, e)
		end
	end
	return out
end

return D
