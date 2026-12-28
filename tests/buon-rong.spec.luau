-- Lái buôn đi rong và xe tang Map 2: đường liền, không nhảy, quay đầu đúng lúc, tránh sương. Chạy: luau tests/buon-rong.spec.luau
local L = require("../src/shared/BuonRongLogic")
local S = require("../src/shared/SuKienLogic")
local D = require("../src/shared/BanDoRung")
local B = require("../src/shared/BoCucLogic")
local F = require("../src/shared/FogLogic")
local M = require("../src/shared/MobConfig")
local R = require("../src/shared/RunConfig")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
check("ngày 1 rễ Nam, ngày 2 một trong hai rễ kia", #D.RE == 3 and L.re(1, 7) == 1 and L.re(2, 7) ~= L.re(2, 8) and L.re(2, 7) + L.re(2, 8) == 5)
for re = 1, #D.RE do
	check("rễ " .. re .. " đủ dài để đi rong", L.dai(re) > 900, math.floor(L.dai(re)))
	local jump, px, pz = 0, L.cho(re, 0)
	for s = 1, L.dai(re) do
		local x, z = L.cho(re, s)
		jump = math.max(jump, math.sqrt((x - px) ^ 2 + (z - pz) ^ 2))
		px, pz = x, z
	end
	check("đi đều, không nhảy, rễ " .. re, jump < 1.01, jump)
	-- đi trọn 12 phút không sương: chạm đầu nào cũng quay lại, không đứng chết
	local t, xa, gan = { re = re, s = L.dai(re) / 2, dir = 1, luc = 0 }, 0, 1e9
	for now = 0.25, 1500, 0.25 do
		local s = L.toi(t, now)
		xa, gan = math.max(xa, s), math.min(gan, s)
		local dir = L.chon(re, s, t.dir)
		if dir ~= t.dir then t = { re = re, s = s, dir = dir, luc = now } end
	end
	check("tới cả hai đầu rễ " .. re, xa > L.dai(re) - 2 and gan < 2, ("%.0f tới %.0f"):format(gan, xa))
end
do -- sương thu về phía gốc cây: đang đi ra thì quay vào
	local x0, z0 = L.cho(1, 0)
	local function ngoai(x, z) return math.sqrt((x - x0) ^ 2 + (z - z0) ^ 2) - 600 end
	check("trong vùng sáng thì đi thẳng", L.chon(1, 200, 1, ngoai) == 1 and L.chon(1, 200, -1, ngoai) == -1)
	check("chạm mép sương thì quay vào", L.chon(1, 900, 1, ngoai) == -1 and L.chon(1, 900, -1, ngoai) == -1)
end
do
	local t = { re = 2, s = 123.456, dir = -1, luc = 1767000000.123 }
	local u = L.doc(L.viet(t))
	check("gửi qua thuộc tính rồi đọc lại đúng", u and u.re == 2 and math.abs(u.s - 123.46) < 0.01 and u.dir == -1 and math.abs(u.luc - t.luc) < 0.002)
	check("chữ hỏng thì bỏ qua", L.doc(nil) == nil and L.doc("x") == nil and L.doc("9;1;1;1") == nil)
	check("đứng yên thì không trôi", L.toi({ re = 1, s = 50, dir = 0, luc = 0 }, 999) == 50)
end
local moc
for _, m in D.MOC do
	if m[1] == "LaiBuonRong" then moc = m end
end
do
	local x, z = L.cho(1, L.gan(1, moc[2], moc[4]))
	check("mốc trên map nằm đúng đường rễ Nam", math.sqrt((x - moc[2]) ^ 2 + (z - moc[4]) ^ 2) < 6)
end

-- ===== xe tang Map 2 =====
for i, d in D.XE do
	local len = S.length(d)
	check("đường xe " .. i .. " vừa một ngày", len > 1200 and S.XE.at + len / S.XE.speed < 450, math.floor(len))
	local turn = 0
	for g = 0.5, len, 0.5 do
		local a = math.abs(S.heading(d, g) - S.heading(d, g - 0.5)) % (2 * math.pi)
		turn = math.max(turn, math.min(a, 2 * math.pi - a))
	end
	check("xe quay từ từ ở đường " .. i, math.deg(turn) < 25, ("%.0f độ"):format(math.deg(turn)))
	for _, m in D.MOC do -- đi ngang bãi boss nhỏ thì hai trận dính vào nhau
		if m[1] == "BossNho" then
			local near = 1e9
			for g = 0, len, 4 do
				local x, z = S.along(d, g)
				near = math.min(near, math.sqrt((x - m[2]) ^ 2 + (z - m[4]) ^ 2))
			end
			if near < 45 then check(("đường %d cách boss nhỏ %s"):format(i, m[5].Loai), false, math.floor(near)) end
		end
	end
end
for n, l in S.LINH_RUNG do
	for _, g in l do
		check("lính đi theo xe có trong game: " .. g[1] .. " (đội " .. n .. ")", M.KINDS[g[1]] ~= nil and g[1] ~= "RetRe")
	end
end
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có mục hỏng") end
