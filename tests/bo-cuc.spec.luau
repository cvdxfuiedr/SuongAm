-- Bố cục map: 200 seed đủ số địa điểm, không đè nhau, cùng loại không sát nhau, chỗ bắt đầu có việc làm.
-- Chạy: luau tests/bo-cuc.spec.luau
local B = require("../src/shared/BoCucLogic")
local pass, fail = 0, 0
local function check(name, ok, got)
	if ok then pass += 1 else fail += 1 end
	if not ok then print("FAIL", name, got) end
end
local function dist(a, b) return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2) end
local LIM = {
	LauDai = { 1, 1 }, Trai = { 8, 10 }, TraiChinh = { 2, 2 }, NhaNguyen = { 3, 4 }, NhaThoLon = { 2, 2 }, PhaoDai = { 2, 2 }, PheTich = { 4, 4 },
	HamMo = { 2, 3 }, Thap = { 3, 3 }, ThiTran = { 0, 1 }, Choi = { 4, 6 }, Nguc = { 5, 5 }, LoRen = { 2, 2 }, TruChuong = { 10, 12 }, BossMap = { 7, 8 },
}
-- bảng ô: không đè nhau, nằm trong map
local all = {}
for kind, list in B.O do
	for i, p in list do table.insert(all, { id = kind .. i, x = p[1], z = p[2], h = B.NUA[kind] }) end
end
for i, p in B.SAN_BOSS do table.insert(all, { id = "SB" .. i, x = p[1], z = p[2], h = B.NUA.SB }) end
for i, p in B.XUAT_PHAT do table.insert(all, { id = "XP" .. i, x = p[1], z = p[2], h = B.NUA.XP }) end
for i, p in B.KHO do table.insert(all, { id = "K" .. i, x = p[1], z = p[2], h = B.NUA.K }) end
local over = {}
for i, a in all do
	if math.max(math.abs(a.x), math.abs(a.z)) + a.h > 1130 then table.insert(over, a.id .. " ra rìa") end
	if math.max(math.abs(a.x), math.abs(a.z)) - a.h < 240 then table.insert(over, a.id .. " sát lâu đài") end
	for j = i + 1, #all do
		local b = all[j]
		if math.max(math.abs(a.x - b.x), math.abs(a.z - b.z)) < a.h + b.h then table.insert(over, a.id .. "-" .. b.id) end
	end
end
check("các ô không đè nhau", #over == 0, table.concat(over, ", "))
local function seg(p, a)
	local dx, dz = a[3] - a[1], a[4] - a[2]
	local t = math.clamp(((p.x - a[1]) * dx + (p.z - a[2]) * dz) / (dx * dx + dz * dz), 0, 1)
	return math.sqrt((p.x - a[1] - t * dx) ^ 2 + (p.z - a[2] - t * dz) ^ 2)
end
local hit = {}
for _, o in all do
	if not o.id:match("^XP") then
		for _, d in B.DUONG do
			if seg(o, d) < o.h then table.insert(hit, o.id) end
		end
	end
end
check("đường mòn không cắt qua ô nào", #hit == 0, table.concat(hit, ", "))

local seen, starts, count, worst = {}, {}, {}, { trai = math.huge, v = math.huge }
local kinds, sites = {}, {}
for seed = 1, 200 do
	local p = B.plan(seed)
	local n, ids, camps = {}, {}, {}
	for _, o in p.o do
		n[o.loai] = (n[o.loai] or 0) + 1
		check("ô không dùng hai lần", not ids[o.id], seed .. " " .. o.id)
		ids[o.id] = true
		check("kiểu hợp lệ", o.loai == "LauDai" or o.kieu >= 1 and o.kieu <= B.KIEU[o.loai], o.id)
		check("góc vuông", o.yaw % 90 == 0, o.yaw)
		kinds[o.id] = kinds[o.id] or {}
		kinds[o.id][o.loai] = true
		if o.loai == "Trai" then table.insert(camps, o) end
	end
	for loai, lim in LIM do
		local c = n[loai] or 0
		check("đủ số " .. loai, c >= lim[1] and c <= lim[2], seed .. ": " .. c)
		count[loai] = count[loai] or { 99, 0 }
		count[loai][1], count[loai][2] = math.min(count[loai][1], c), math.max(count[loai][2], c)
	end
	-- cùng loại không sát nhau
	for i, a in p.o do
		for j = i + 1, #p.o do
			local b = p.o[j]
			if a.loai == b.loai then
				local d = dist(a, b)
				if a.loai == "Trai" then worst.trai = math.min(worst.trai, d) end
				if a.loai == "PheTich" or a.loai == "NhaThoLon" or a.loai == "TraiChinh" or a.loai == "Thap" or a.loai == "NhaNguyen" then worst.v = math.min(worst.v, d) end
				check("cùng loại không sát nhau", d > 230, `{seed} {a.loai} {a.id}-{b.id} {d // 1}`)
			end
		end
	end
	-- quanh chỗ bắt đầu
	local s = p.xuatPhat
	local easy, bell = math.huge, math.huge
	for _, o in p.o do
		local d = dist(o, s)
		if o.loai == "Trai" and o.quan.Bac == 1 and not o.quan.TinhNhue then easy = math.min(easy, d) end
		if o.loai == "NhaNguyen" or o.loai == "TruChuong" then bell = math.min(bell, d) end
	end
	check("chỗ bắt đầu có trại dễ trong 10 giây chạy", easy <= 280, seed .. ": " .. easy)
	check("chỗ bắt đầu có nhà nguyện hoặc trụ trong 11 giây chạy", bell <= 300, seed .. ": " .. bell)
	starts[s.i] = true
	check("3 sân boss khác nhau", p.sanBoss[1].i ~= p.sanBoss[2].i and p.sanBoss[2].i ~= p.sanBoss[3].i and p.sanBoss[1].i ~= p.sanBoss[3].i)
	sites[p.sanBoss[1].i] = true
	local day1 = 0
	for _, o in p.o do if o.ngay == 1 then day1 += 1 end end
	check("ngày 1 có 2-3 boss ngoài map", day1 == 2 or day1 == 3, day1)
	check("bọ 2-3 con, kho báu 2", #p.bo >= 2 and #p.bo <= 3 and #p.khoBau == 2, #p.bo)
	-- cùng seed ra y như nhau, seed khác ra khác
	local key = {}
	for _, o in p.o do table.insert(key, o.id .. o.loai .. o.yaw .. o.kieu) end
	local q, key2 = B.plan(seed), {}
	for _, o in q.o do table.insert(key2, o.id .. o.loai .. o.yaw .. o.kieu) end
	local k = table.concat(key, ",")
	check("cùng seed ra y như nhau", k == table.concat(key2, ","), seed)
	check("seed khác ra bố cục khác", not seen[k], seed)
	seen[k] = true
end
local function size(t) local c = 0 for _ in t do c += 1 end return c end
check("chỗ bắt đầu nào cũng có lúc được chọn", size(starts) == #B.XUAT_PHAT, size(starts))
check("sân boss nào cũng có lúc được chọn", size(sites) == #B.SAN_BOSS, size(sites))
local same = 0
for id, list in kinds do if id:match("^[NV]") and size(list) < 3 then same += 1 end end
check("ô nhỏ, ô vừa đều đổi loại giữa các trận", same == 0, same)
for _, bad in { 0 / 0, math.huge, -5, 1.5, 2 ^ 60 } do
	check("seed lạ không làm hỏng", pcall(B.plan, bad), tostring(bad))
end
local txt = {}
for loai, c in count do table.insert(txt, `{loai} {c[1]}-{c[2]}`) end
table.sort(txt)
print("số lượng qua 200 seed:", table.concat(txt, ", "))
print("gần nhất: trại-trại", worst.trai // 1, "| cùng loại khác", worst.v // 1)
print(`KẾT QUẢ: {pass} PASS, {fail} FAIL`)
assert(fail == 0)
