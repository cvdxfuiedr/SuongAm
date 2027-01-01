local R = require("../src/shared/RunConfig")
local F = require("../src/shared/FogLogic")
local D = require("../src/shared/Map1Data")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
local function dist(a, b) return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2) end

local RUN = 28 -- tốc độ chạy, stud / giây
local VONG = 1.3 -- đường vòng qua cổng thành, vách, nhà (đo trong Studio: trung bình 1,1, 99% dưới 1,65)
local C = { x = 0, z = 2000 }
-- 6 sân của Map 1, đo từ tâm map
local SITES = {}
for i, p in D.DIEM.SanBoss do SITES[i] = { x = C.x + p.x, z = C.z + p.z } end
local SEEDS = 100
local LAST = R.DAY[#R.DAY].at

-- vòng lồng nhau, nằm trong map, mép không chạy nhanh hơn người
do
	local nested, inMap, onSite, nestedMid, fastest, spread = true, true, true, true, 0, 0
	for _, site in SITES do
		local first
		for seed = 1, SEEDS do
			local p = F.plan(seed * 7919, C, site)
			local r0, r1, r2 = p.rings[1], p.rings[2], p.rings[3]
			nested = nested and dist(r1, r2) + r2.r <= r1.r + 1e-6
			inMap = inMap and math.abs(r1.x - C.x) + r1.r <= R.HALF + 1e-6 and math.abs(r1.z - C.z) + r1.r <= R.HALF + 1e-6
			onSite = onSite and r2.x == site.x and r2.z == site.z and r2.r == R.R2 and r0.r == R.R0
			first = first or r1
			spread = math.max(spread, dist(first, r1))
			-- điểm trên mép lùi nhanh nhất = tốc độ co + tốc độ dời tâm
			for t = 0, LAST, 2 do
				local a, b = F.at(p, t), F.at(p, t + 0.1)
				fastest = math.max(fastest, (math.abs(a.r - b.r) + dist(a, b)) / 0.1)
				if a.next then nestedMid = nestedMid and dist(a, a.next) + a.next.r <= a.r + 1e-6 end
			end
		end
	end
	check("vòng 1 chứa trọn vòng 2", nested)
	check("lúc đang thu vẫn chứa trọn vòng kế", nestedMid)
	check("vòng 1 nằm trong map", inMap)
	check("vòng 2 ngay sân boss", onSite)
	check("seed khác thì vòng 1 khác chỗ", spread > 40, ("lệch tối đa %.0f stud"):format(spread))
	check("mép vòng chậm hơn tốc độ chạy", fastest < RUN, ("nhanh nhất %.2f / %d stud/giây"):format(fastest, RUN))
end
do
	local a, b = F.plan(12345, C, SITES[2]), F.plan(12345, C, SITES[2])
	check("cùng seed ra cùng vòng", a.rings[2].x == b.rings[2].x and a.rings[2].z == b.rings[2].z)
	local ok = true
	for _, s in { 0, -5, 1.5, 2 ^ 40, 0 / 0, math.huge } do
		local r = F.plan(s, C, SITES[1]).rings[2]
		ok = ok and r.x == r.x and r.z == r.z and dist(r, SITES[1]) <= R.R1 - R.R2 + 1e-6
	end
	check("seed lạ không hỏng", ok)
	local far = { x = C.x + 1690, z = C.z + 1690 }
	local r1 = F.plan(3, C, far).rings[2]
	check("sân sát góc map vẫn nằm trong vòng 1", dist(r1, far) + R.R2 <= R.R1 + 1e-6)
end

-- các chặng
do
	local p = F.plan(1, C, SITES[1])
	local ok, bad = true, ""
	for i, e in R.DAY do
		local s = F.at(p, e.at)
		local nextAt = e.till or (R.DAY[i + 1] and R.DAY[i + 1].at) or e.at
		if s.stage ~= e.kind or math.abs(s.till - (nextAt - e.at)) > 1e-6 or (s.next ~= nil) ~= (e.kind == "warn" or e.kind == "shrink") then
			ok, bad = false, e.kind .. " " .. e.at
		end
		if e.kind == "shrink" then
			local h, ring = F.at(p, e.till), p.rings[e.ring + 1]
			ok = ok and h.stage == "hold" and h.r == ring.r and h.x == ring.x and h.next == nil
			local m = F.at(p, (e.at + e.till) / 2)
			local from = p.rings[e.ring]
			ok = ok and math.abs(m.r - (from.r + ring.r) / 2) < 1e-6 and math.abs(m.x - (from.x + ring.x) / 2) < 1e-6
		end
	end
	check("đúng chặng, đúng giờ, thu đều", ok, bad ~= "" and bad or nil)
	local jump = 0
	for t = 0, LAST + 5, 0.05 do
		local a, b = F.at(p, t), F.at(p, t + 0.05)
		jump = math.max(jump, math.abs(a.r - b.r) + dist(a, b))
	end
	check("vòng không nhảy cóc", jump < RUN * 0.05, jump)
	local early, late = F.at(p, -5), F.at(p, LAST + 999)
	check("trước giờ và quá giờ không lỗi", early.stage == "open" and early.r == R.R0 and early.till == 5 and late.stage == "night" and late.till == 0 and late.r == R.R2)
	local corner = true
	for _, sx in { -1, 1 } do for _, sz in { -1, 1 } do corner = corner and F.outside(F.at(p, 0), C.x + sx * R.HALF, C.z + sz * R.HALF) < 0 end end
	check("lúc mở không ai đứng trong sương", corner)
	check("outside đúng dấu", F.outside({ x = 0, z = 0, r = 10 }, 13, 0) == 3 and F.outside({ x = 0, z = 0, r = 10 }, 4, 0) == -6)
end

-- mất máu: đứng lì 90-105 giây mới gục (map 3.600), máu nhiều hay ít cũng vậy
do
	for _, hpMax in { 300, 321, 613 } do
		local rec, hp, secs = { secs = 0, rest = 0 }, hpMax, 0
		while hp > 0 and secs < 200 do
			hp -= F.soak(rec, hpMax, 0.5)
			secs += 0.5
		end
		check(("đứng lì trong sương, %d máu"):format(hpMax), secs >= 90 and secs <= 105, secs .. " giây")
	end
	check("mức đau theo giây", F.pain(0) == 0.004 and F.pain(25) == 0.008 and F.pain(60) == 0.014 and F.pain(90) == 0.03 and F.pain(999) == 0.03)
end

-- nhịp 15 phút, tính theo quãng chạy của Map 1
do
	local d = R.DAY
	check("nhịp ngày: chuông 4:00, thu 4:30-7:30, báo sân 10:30, thu 11:00-14:00, đêm 15:00", d[2].at == 240 and d[3].at == 270 and d[3].till == 450 and d[4].at == 630 and d[5].at == 660 and d[5].till == 840 and d[6].at == 900)
	check("vòng 1 khoảng 55% đường kính map", math.abs(R.R1 / R.HALF - 0.55) < 0.01, R.R1 / R.HALF)
	check("vòng lúc mở trùm góc map", R.R0 > R.HALF * math.sqrt(2), R.R0)
	check("vòng 2 trùm lòng sân bán kính 140", R.R2 >= 150, R.R2)
	-- người đứng ở viền xa nhất lúc sương BẮT ĐẦU khép, đi ngay: vào kịp trước khi khép xong, và dọc đường không bị mép sương vượt qua
	local one, two, caught, mean, n = 0, 0, -math.huge, 0, 0
	local step = RUN / VONG
	for i, s in SITES do for seed = 1, SEEDS do
		local p = F.plan(seed * 31 + i, C, s)
		local far = 0
		for _, v in D.VIEN do
			local x, z = C.x + v[1], C.z + v[2]
			local gap = F.outside(p.rings[2], x, z)
			far = math.max(far, gap)
			if gap > 0 then
				local len = math.sqrt((p.rings[2].x - x) ^ 2 + (p.rings[2].z - z) ^ 2)
				local ux, uz = (p.rings[2].x - x) / len, (p.rings[2].z - z) / len
				for t = 0, gap / step, 5 do caught = math.max(caught, F.outside(F.at(p, d[3].at + t), x + ux * step * t, z + uz * step * t)) end
			end
		end
		one, mean, n = math.max(one, far), mean + far, n + 1
		two = math.max(two, dist(p.rings[2], p.rings[3]) + p.rings[2].r - p.rings[3].r)
	end end
	check("đi ngay lúc sương khép thì vào kịp vòng 1", one / step < (d[3].till - d[3].at) * 0.75, ("%.0f stud = %.0f giây / %d"):format(one, one / step, d[3].till - d[3].at))
	check("đi ngay thì vào kịp vòng 2", two / step < (d[5].till - d[5].at) * 0.75, ("%.0f stud = %.0f giây / %d"):format(two, two / step, d[5].till - d[5].at))
	check("chạy vào vòng 1 thì sương không đuổi kịp", caught <= 0, ("sát nhất %.0f"):format(-caught))
	-- lỡ cả lúc khép: máu đầy vẫn đủ chạy từ góc xa nhất của một trận trung bình
	local rec, hp, secs = { secs = 0, rest = 0 }, 300, 0
	while hp > 0 do hp -= F.soak(rec, 300, 0.5); secs += 0.5 end
	check("lỡ cả vòng mà chạy ngay thì vẫn còn cửa sống", secs * step >= mean / n - 40, ("chạy được %.0f, cần trung bình %.0f"):format(secs * step, mean / n))
end

print(("SƯƠNG: %d qua, %d lỗi"):format(pass, fail))
if fail > 0 then error("fog spec FAIL") end
