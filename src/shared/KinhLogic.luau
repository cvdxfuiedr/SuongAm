-- Mảnh Kính Màu và Xu Cổ: thưởng mang về giữa các trận. Hàm thuần, server và client dùng chung. Lưu trữ ở server/Kho.luau.
-- mảnh = { i = số thứ tự trong kho, f = { { hiệu ứng, số nấc }, ... } } | d (dữ liệu 1 người) = xem K.new
local Loot = script and require(script.Parent.LootLogic) or require("./LootLogic")
local Hero = script and require(script.Parent.NhanVat) or require("./NhanVat")
local Tips = script and require(script.Parent.HuongDanLogic) or require("./HuongDanLogic")
local K = {}

-- bản 2: thêm caiDat, daHoc, kho. Tăng số để server còn chạy code cũ không đọc rồi ghi lại, làm rơi mất 3 phần đó
K.VERSION = 2
K.MAX = 40 -- kho chứa tối đa
K.WORN = 3 -- đeo tối đa
K.FORGE = 60 -- giá thổi 1 mảnh
K.MELT = { 15, 22, 32 } -- nấu lại được bao nhiêu xu, theo số hiệu ứng
K.XU = { [0] = 10, 30, 70, 150 } -- theo số đêm đã qua
K.GIVE = { [0] = 0, 1, 1, 2 } -- số mảnh thưởng theo số đêm đã qua

-- độ khó "Sương Đặc" bậc 1..5: nhân xu, thêm mảnh khi qua đủ 3 đêm, dời chừng này % từ mảnh 1 hiệu ứng sang mảnh 3 hiệu ứng.
-- Bậc 0 y như cũ. Chưa qua đêm nào thì không nhân: khỏi vào bậc cao chết ngay để lấy xu
K.KHO_MAX = 5
K.KHO = { [0] = { xu = 1, them = 0, doi = 0 }, { xu = 1.25, them = 0, doi = 5 }, { xu = 1.5, them = 1, doi = 10 }, { xu = 1.8, them = 1, doi = 15 }, { xu = 2.1, them = 2, doi = 20 }, { xu = 2.5, them = 2, doi = 25 } }

-- cài đặt của từng người. so: cỡ số sát thương, 0 = tắt, 1..3 = nhỏ, vừa, to
K.CAI_DAT = { nhac = 0.6, tieng = 0.8, rung = true, tuKhoa = true, so = 2, goiY = true, banDo = true, doHoa = 0 }
K.SO = 3
K.DO_HOA = 3 -- 0 tự động, 1 nhẹ, 2 vừa, 3 đẹp (MucHinhLogic)

-- mỗi nấc được bao nhiêu (cùng loại hiệu ứng với đồ trong LootLogic.FX, cộng chung và chịu chung trần)
K.STEP = { mau = 0.01, satthuong = 0.01, giap = 0.01, phathe = 0.02, theluc = 0.02, nere = 0.02, hutmau = 1, domsang = 0.02, chanhanh = 0.01 }
K.STRONG = { mau = true, satthuong = true, giap = true } -- 1 mảnh có tối đa 2 hiệu ứng loại này
K.STEPS = { { 3 }, { 2, 1 }, { 2, 1, 1 } } -- số nấc theo số hiệu ứng
K.ODDS = { -- tỉ lệ ra 1 / 2 / 3 hiệu ứng
	thoi = { 55, 32, 13 },
	{ 70, 25, 5 }, { 40, 40, 20 }, { 15, 45, 40 }, -- thưởng theo số đêm
}
-- màu kính theo hiệu ứng chính
K.COLOR = { satthuong = "do", phathe = "do", mau = "lam", giap = "lam", theluc = "luc", nere = "luc", chanhanh = "luc", hutmau = "vang", domsang = "vang" }

function K.new()
	return {
		v = K.VERSION, xu = 0, nv = Hero.DEFAULT, so = 1, -- nv: nhân vật đang chọn | so: số thứ tự cấp cho mảnh kế tiếp
		kinh = {}, deo = {}, -- deo: số thứ tự các mảnh đang đeo
		kl = { tran = 0, xa = 0, trum = 0 }, -- kỷ lục: số trận, qua nhiều nhất mấy đêm, số lần hạ trùm cuối
		kho = -1, -- bậc Sương Đặc cao nhất đã thắng, -1 = chưa thắng trận nào
		caiDat = table.clone(K.CAI_DAT), daHoc = {}, -- daHoc: [mã gợi ý] = true, mã ở HuongDanLogic.TIPS
	}
end

-- ===== đọc dữ liệu cũ =====
local function whole(v: any, hi: number): number
	return type(v) == "number" and v == v and math.clamp(math.floor(v), 0, hi) or 0
end

local function bac(v: any): number?
	return type(v) == "number" and v == v and v >= -1 and v <= K.KHO_MAX and math.floor(v) or nil
end

-- 1 giá trị cài đặt: trả về bản đúng, nil nếu tên lạ hoặc sai kiểu. Client gửi lên cũng đi qua đây
function K.setting(key: any, v: any): any
	local std = type(key) == "string" and K.CAI_DAT[key]
	if std == nil or type(v) ~= type(std) or v ~= v then
		return nil
	elseif key == "so" then
		return math.clamp(math.floor(v), 0, K.SO)
	elseif key == "doHoa" then
		return math.clamp(math.floor(v), 0, K.DO_HOA)
	elseif type(v) == "number" then
		return math.floor(math.clamp(v, 0, 1) * 20 + 0.5) / 20
	end
	return v
end

local function cleanFx(list: any): any
	if type(list) ~= "table" then
		return nil
	end
	local out, used = {}, {}
	for i = 1, 3 do
		local e = list[i]
		if type(e) == "table" and K.STEP[e[1]] and not used[e[1]] then
			used[e[1]] = true
			table.insert(out, { e[1], math.clamp(whole(e[2], 3), 1, 3) })
		end
	end
	return #out > 0 and out or nil
end

-- dữ liệu đọc từ kho: giữ phần đúng, bỏ phần hỏng. Bản mới hơn game đang chạy thì trả về nil (đừng đụng vào)
function K.clean(raw: any): any
	if raw == nil then
		return K.new()
	end
	if type(raw) ~= "table" or type(raw.v) ~= "number" or raw.v > K.VERSION then
		return nil
	end
	local d, seen = K.new(), {}
	d.xu = whole(raw.xu, 1e9)
	d.nv = Hero.get(raw.nv) and raw.nv or Hero.DEFAULT
	for _, m in type(raw.kinh) == "table" and raw.kinh or {} do
		local f = type(m) == "table" and cleanFx(m.f)
		local i = type(m) == "table" and whole(m.i, 1e9) or 0
		if f and i > 0 and not seen[i] and #d.kinh < K.MAX then
			seen[i] = true
			table.insert(d.kinh, { i = i, f = f })
			d.so = math.max(d.so, i + 1)
		end
	end
	d.so = math.max(d.so, whole(raw.so, 1e9))
	for _, i in type(raw.deo) == "table" and raw.deo or {} do
		if seen[i] and #d.deo < K.WORN and not table.find(d.deo, i) then
			table.insert(d.deo, i)
		end
	end
	local kl = type(raw.kl) == "table" and raw.kl or {}
	d.kl = { tran = whole(kl.tran, 1e9), xa = whole(kl.xa, 3), trum = whole(kl.trum, 1e9) }
	d.kho = bac(raw.kho) or -1
	if d.kho < 0 and d.kl.trum > 0 then
		d.kho = 0 -- bản cũ chưa có số này, mà đã từng hạ trùm cuối: tính là thắng bậc 0
	end
	local set = type(raw.caiDat) == "table" and raw.caiDat or {}
	for key in K.CAI_DAT do
		local v = K.setting(key, set[key])
		if v ~= nil then -- false là "đang tắt", chỉ nil mới là hỏng
			d.caiDat[key] = v
		end
	end
	for id in Tips.BY do
		d.daHoc[id] = type(raw.daHoc) == "table" and raw.daHoc[id] == true or nil
	end
	return d
end

-- ===== khóa phiên: mỗi lúc chỉ 1 server được ghi dữ liệu của 1 người =====
-- raw = bảng trong kho, ma = mã riêng của lần vào game này. Trả về bảng để ghi (nil = đừng ghi)
K.LOCK_OLD = 180 -- server giữ khóa mà im quá chừng này giây thì coi như đã sập

local function pack(d, ma: string?, now: number)
	local kinh = {}
	for _, m in d.kinh do
		local f = {}
		for _, e in m.f do
			table.insert(f, { e[1], e[2] })
		end
		table.insert(kinh, { i = m.i, f = f })
	end
	return { v = K.VERSION, xu = d.xu, nv = d.nv, so = d.so, kinh = kinh, deo = table.clone(d.deo), kl = table.clone(d.kl), kho = d.kho, caiDat = table.clone(d.caiDat), daHoc = table.clone(d.daHoc), khoa = ma and { ma = ma, luc = now } or nil }
end

-- mở: trả về bảng ghi, dữ liệu, hoặc lý do "hong" (đừng đụng vào) | "ban" (server khác chưa nhả)
function K.open(raw: any, ma: string, now: number): (any, any, string?)
	local d = K.clean(raw)
	if not d then
		return nil, nil, "hong"
	end
	local k = raw and raw.khoa
	if type(k) == "table" and k.ma ~= ma and type(k.luc) == "number" and now - k.luc < K.LOCK_OLD then
		return nil, nil, "ban"
	end
	return pack(d, ma, now), d, nil
end

-- ghi: chỉ khi mình còn giữ khóa. release = ghi xong thì nhả
function K.save(raw: any, ma: string, d, now: number, release: boolean?): any
	local k = type(raw) == "table" and raw.khoa
	if type(k) ~= "table" or k.ma ~= ma then
		return nil
	end
	return pack(d, not release and ma or nil, now)
end

-- ===== mảnh =====
function K.roll(rand: () -> number, odds)
	local x, n = rand() * (odds[1] + odds[2] + odds[3]), 3
	for k = 1, 2 do
		x -= odds[k]
		if x < 0 then
			n = k
			break
		end
	end
	local f, used, strong = {}, {}, 0
	while #f < n do
		local fx = Loot.FX_ORDER[math.min(#Loot.FX_ORDER, math.floor(rand() * #Loot.FX_ORDER) + 1)]
		if not used[fx] and not (K.STRONG[fx] and strong >= 2) then
			used[fx] = true
			strong += K.STRONG[fx] and 1 or 0
			table.insert(f, { fx, K.STEPS[n][#f + 1] })
		end
	end
	return { i = 0, f = f }
end

function K.find(d, id: any): (any, number?)
	for at, m in d.kinh do
		if m.i == id then
			return m, at
		end
	end
	return nil, nil
end

function K.meltValue(m): number
	return K.MELT[math.clamp(#m.f, 1, #K.MELT)]
end

function K.color(m): string
	return K.COLOR[m.f[1][1]]
end

-- hiệu ứng của 1 mảnh theo kiểu LootLogic: { { fx, val }, ... }
function K.fx(m)
	local out = {}
	for _, e in m.f do
		table.insert(out, { fx = e[1], val = e[2] * K.STEP[e[1]] })
	end
	return out
end

-- mọi hiệu ứng đang đeo, cho LootLogic cộng vào chỉ số
function K.worn(d)
	local out = {}
	for _, id in d.deo do
		local m = K.find(d, id)
		if m then
			table.move(K.fx(m), 1, #m.f, #out + 1, out)
		end
	end
	return out
end

-- cất 1 mảnh vào kho. Đầy thì nấu luôn thành xu, trả về số xu
function K.add(d, m): number?
	if #d.kinh >= K.MAX then
		local n = K.meltValue(m)
		d.xu += n
		return n
	end
	table.insert(d.kinh, { i = d.so, f = m.f })
	d.so += 1
	return nil
end

-- ===== lò kính. Trả về true, hoặc false + lý do =====
function K.forge(d, rand: () -> number): (boolean, any)
	if #d.kinh >= K.MAX then
		return false, "day"
	elseif d.xu < K.FORGE then
		return false, "thieu"
	end
	d.xu -= K.FORGE
	K.add(d, K.roll(rand, K.ODDS.thoi))
	return true, d.kinh[#d.kinh]
end

function K.melt(d, id: any): (boolean, any)
	local m, at = K.find(d, id)
	if not m then
		return false, "la"
	elseif table.find(d.deo, id) then
		return false, "deo"
	end
	table.remove(d.kinh, at)
	d.xu += K.meltValue(m)
	return true, K.meltValue(m)
end

-- đeo vào, đang đeo thì tháo ra
function K.wear(d, id: any): (boolean, string?)
	if not K.find(d, id) then
		return false, "la"
	end
	local at = table.find(d.deo, id)
	if at then
		table.remove(d.deo, at)
	elseif #d.deo >= K.WORN then
		return false, "du"
	else
		table.insert(d.deo, id)
	end
	return true, nil
end

-- ===== cài đặt, gợi ý đã học. Trả về đúng nếu có đổi =====
function K.set(d, key: any, v: any): boolean
	v = K.setting(key, v)
	if v == nil or d.caiDat[key] == v then
		return false
	end
	d.caiDat[key] = v
	return true
end

function K.learn(d, id: any): boolean
	if type(id) ~= "string" or not Tips.BY[id] or d.daHoc[id] then
		return false
	end
	d.daHoc[id] = true
	return true
end

-- ===== thưởng cuối trận =====
-- tỉ lệ ra 1 / 2 / 3 hiệu ứng sau n đêm ở độ khó này: lấy bớt của mảnh 1 hiệu ứng, hết thì của mảnh 2 hiệu ứng, dồn cho mảnh 3
function K.odds(n: number, bac: number)
	local o = table.clone(K.ODDS[n])
	local left = K.KHO[bac].doi
	for i = 1, 2 do
		local take = math.min(o[i], left)
		o[i] -= take
		o[3] += take
		left -= take
	end
	return o
end

-- nights: số đêm đã qua lúc có mặt | kho: bậc Sương Đặc của trận (bỏ trống = 0) | te: mảnh thêm vì hạ trùm cuối đã được dâng Vật Tế, chỉ cho người có mặt đủ 3 đêm
function K.award(seed: any, userId: number, nights: number, kho: number?, te: number?)
	local n, k = math.clamp(nights, 0, 3), math.max(0, bac(kho) or 0)
	local rand, list = Loot.rng(seed, "kinh", userId), {}
	for _ = 1, K.GIVE[n] + (n == 3 and K.KHO[k].them + (te or 0) or 0) do
		table.insert(list, K.roll(rand, K.odds(n, k)))
	end
	return { xu = n > 0 and math.floor(K.XU[n] * K.KHO[k].xu + 0.5) or K.XU[n], kinh = list, dem = n, bac = k }
end

-- a: gói từ K.award, thêm trum = có hạ trùm cuối. Trả về số xu nấu ra từ mảnh thừa
function K.receive(d, a): number
	local extra = 0
	d.xu += a.xu
	for _, m in a.kinh do
		extra += K.add(d, m) or 0
	end
	d.kl.tran += 1
	d.kl.xa = math.max(d.kl.xa, a.dem)
	d.kl.trum += a.trum and 1 or 0
	if a.trum then
		d.kho = math.max(d.kho, bac(a.bac) or 0)
	end
	return extra
end

return K
