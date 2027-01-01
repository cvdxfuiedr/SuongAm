-- Vào lại sau rớt mạng, phần luật thuần. Phần chạy thật ở AutoTest_tranVaoLai.
local V = require("../src/shared/VaoLaiLogic")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
check("giữ 5 phút", V.GIU == 300 and V.conHan(100, 400) and not V.conHan(100, 400.1))
local n, phat = nil, false
local out = {}
for _, nguy in { false, true, false, true, true, false, true } do
	n, phat = V.roi(n, nguy)
	table.insert(out, n .. (phat and "x" or ""))
end
check("rời lúc nguy hiểm: tha 2 lần, từ lần 3 thì phạt; rời lúc yên thì không sao", table.concat(out, " ") == "0 1 1 2 3x 3 4x", table.concat(out, " "))
check("trận đứng yên từ lúc người cuối rời", V.vang(100, 50, 160) == 60)
check("chặng mới bắt đầu sau lúc rời thì tính từ chặng mới", V.vang(100, 130, 160) == 30)
check("không bao giờ âm", V.vang(100, 200, 160) == 0)
local giu = {}
for s in V.CHANG do table.insert(giu, s) end
table.sort(giu)
check("chỉ giữ những chặng trong trận", table.concat(giu, " ") == "camp dawn day dusk night", table.concat(giu, " "))
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
