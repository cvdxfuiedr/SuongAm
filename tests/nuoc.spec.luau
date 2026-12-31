-- Luật nước Map 3: đúng giờ, báo trước 20 giây, không nhảy bậc, không giết ai. Chạy: luau tests/nuoc.spec.luau
local N = require("../src/shared/NuocLogic")
local R = require("../src/shared/RunConfig")
local T = require("../src/shared/TranNganLogic")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
local DEM = R.DAY[#R.DAY].at
local gan = function(a, b) return math.abs(a - b) < 0.01 end
check("ngày 1: đầy, rút, giữ, dâng lại", gan(N.muc("ngay1", 0), 4) and gan(N.muc("ngay1", 439), 4) and gan(N.muc("ngay1", 460), -29) and gan(N.muc("ngay1", 629), -29) and gan(N.muc("ngay1", 655), 4) and gan(N.muc("ngay1", DEM), 4))
check("ngày 2: cạn, dâng giữa ngày khoảng 2 phút, cạn lại", gan(N.muc("ngay2", 0), -29) and gan(N.muc("ngay2", 475), 4) and gan(N.muc("ngay2", 569), 4) and gan(N.muc("ngay2", 590), -29) and gan(N.muc("ngay2", DEM), -29))
check("trận ngắn: rút rồi dâng xong trước khi vòng cuối thu", gan(N.muc("ngan", 370), -29) and gan(N.muc("ngan", T.DAY[5].at), 4) and gan(N.muc("ngan", T.NIGHT), 4))
check("bình minh cạn xong trước ngày 2", N.BANG.lui[1].secs < R.DAWN_SECS and gan(N.muc("lui", R.DAWN_SECS), -29) and gan(N.muc("lui", 0), 4))
for ten, b in N.BANG do
	local truoc, nhay = N.muc(ten, 0), 0
	for t = 0, 900, 0.1 do
		local y = N.muc(ten, t)
		nhay = math.max(nhay, math.abs(y - truoc))
		truoc = y
	end
	check(ten .. ": không nhảy bậc", nhay < (ten == "lui" and 0.6 or 0.3), nhay)
	for i, d in ipairs(b) do
		if ten ~= "lui" then
			check(("%s lần %d: chuông trước 20 giây, xong rồi mới tới lần sau"):format(ten, i), d.at - d.chuong == 20 and (not b[i + 1] or b[i + 1].chuong >= d.at + d.secs))
		end
	end
end
check("chỗ khô: lúc đầy phải là đất 8, lúc cạn đáy -30 đứng được, Rãnh thì không", N.kho("ngay1", 0) > 4 and N.kho("ngay1", 0) < 8 and N.kho("ngay1", 500) < -30 and N.kho("ngay1", 500) > -60)
check("chuông đã báo dâng thì chỗ khô phải là đất cao", N.kho("ngay1", 609) < 0 and N.kho("ngay1", 611) > 4 and N.kho("ngay1", 640) > 4)
check("đang rút thì chưa coi đáy là khô", N.kho("ngay1", 450) > -20)
check("ngập sâu", N.sau(4, -30) and not N.sau(4, 1.5) and N.sau(-29, -60) and not N.sau(-29, -30))
check("mất 8%, lặn lại mất 12%, lâu rồi thì lại 8%", N.mat(400, 400) == 32 and N.mat(400, 400, 10) == 48 and N.mat(400, 400, 31) == 32)
local chet = false
for hp = 1, 400 do for _, tr in { 5, 99 } do chet = chet or hp - N.mat(hp, 400, tr) < math.min(hp, 400 * 0.3) end end
local roi = 400
for _ = 1, 50 do roi -= N.mat(roi, 400, 1) end
check("rơi 50 lần liền vẫn còn 30% máu", roi == 120, roi)
check("không bao giờ chết vì nước, đang yếu thì không mất thêm", not chet and N.mat(1, 400, 5) == 0 and N.mat(0.4, 400) == 0)
check("cửa Nhà Thờ: chặn ngày 1 và trận ngắn, mở ngày 2", not N.moCua(1, false) and not N.moCua(1, true) and N.moCua(2, false))
check("bảng giờ theo ngày", N.ngay(1, false) == "ngay1" and N.ngay(2, false) == "ngay2" and N.ngay(1, true) == "ngan" and N.ngay(3, false) == "rut")
print(("%d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("FAIL") end
