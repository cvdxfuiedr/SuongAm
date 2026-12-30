-- Đo người chơi: đúng bước, đúng thứ tự, không gửi trùng. Phần gửi thật thử ở AutoTest_tranDoLuong.
local D = require("../src/server/DoLuongLogic")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
local function chay(buoc, viec)
	local r, out = D.moi(buoc), {}
	for _, v in viec do
		for _, i in D.lam(r, v) do table.insert(out, i) end
	end
	return table.concat(out, " ")
end
local du, ngan = D.PHEU.du.buoc, D.PHEU.ngan.buoc
check("trận đủ: đi hết 6 bước", chay(du, { "vao", "quai", "ruong", "dem1", "dem2", "trum" }) == "1 2 3 4 5 6")
check("trận ngắn: 4 bước", chay(ngan, { "vao", "quai", "ruong", "trum" }) == "1 2 3 4")
check("mở rương trước khi hạ quái: bước rương chờ, không làm bước quái qua oan", chay(du, { "vao", "ruong" }) == "1" and chay(du, { "vao", "ruong", "quai" }) == "1 2 3")
check("làm lại nhiều lần chỉ gửi một lần", chay(du, { "vao", "quai", "quai", "ruong", "quai", "ruong", "vao" }) == "1 2 3")
check("chưa mở rương nào mà qua đêm", chay(du, { "vao", "quai", "dem1", "ruong", "quai" }) == "1 2 4")
check("mở rương mà không hạ quái, rồi qua đêm: không gửi lùi", chay(du, { "vao", "ruong", "dem1", "quai" }) == "1 4")
check("việc lạ thì bỏ qua", chay(ngan, { "vao", "dem1", "gi do" }) == "1")
check("người mới", chay(D.NGUOI_MOI, { "sanh", "vao", "quai", "ruong", "dem", "dem" }) == "1 2 3 4 5")
check("chỗ đứng", D.cho("lobby", 1) == "Sanh" and D.cho("day", 2) == "Ngay 2" and D.cho("night", 3, "VuaSuong") == "Dem 3 - VuaSuong" and D.cho("dusk", 1) == "Dem 1" and D.cho("dawn", 1) == "Sau dem 1" and D.cho("camp", 3) == "Trai nghi" and D.cho("result", 3) == "Tong ket")
check("cỡ đội", D.doi(0, 0) == "Doi 1 - Bac 0" and D.doi(9, 5) == "Doi 3 - Bac 5")
local n = 1
for _ in D.PHEU do n += 1 end
check("không quá 10 phễu của Roblox", n <= 10, n)
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
