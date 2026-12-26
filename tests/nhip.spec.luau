-- Nhịp lên cấp trên map lớn: đội 1, 2, 3 người đi vòng vòng KHÔNG vào lâu đài. Đích của hợp đồng bước 9: hết ngày 1 khoảng cấp 7, hết ngày 2 khoảng 12-13.
local S = require("./lib/sim-nhip")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end

local N = 150
print("  đội | ngày | cấp TB (thấp 10% - cao 90%) | chỗ ghé | bậc vũ khí | Đốm Sáng")
for team = 1, 3 do
	local lv, vis, tier, souls = { {}, {} }, { 0, 0 }, { 0, 0 }, { 0, 0 }
	for seed = 1, N do
		local m = S.match(seed, team)
		for d = 1, 2 do local r = m[d]; table.insert(lv[d], r.level); vis[d] += r.visits / N; tier[d] += r.tier / N; souls[d] += r.souls / N end
	end
	for d = 1, 2 do
		table.sort(lv[d])
		local sum = 0
		for _, v in lv[d] do sum += v / N end
		local lo, hi = lv[d][math.floor(N * 0.1)], lv[d][math.floor(N * 0.9)]
		print(("   %d  |  %d   | %4.1f (%d - %d)               | %.1f    | %.1f        | %.0f"):format(team, d, sum, lo, hi, vis[d], tier[d], souls[d]))
		check(("đội %d, hết ngày %d khoảng cấp %s"):format(team, d, d == 1 and "7" or "12-13"), d == 1 and sum >= 6.2 and sum <= 8 or d == 2 and sum >= 11.5 and sum <= 13.5, ("%.1f"):format(sum))
	end
end
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
