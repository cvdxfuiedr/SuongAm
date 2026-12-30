-- Lái buôn đi rong của Map 2, hàm thuần: mỗi ngày đi tới đi lui trên lưng một cái rễ. Server ở server/BuonRong, hình ở client/BuonRongView.
-- Server chỉ gửi lúc đổi hướng hay dừng lại, hai bên tự tính chỗ đứng theo giờ chung.
local S = script and require(script.Parent.SuKienLogic) or require("./SuKienLogic")
local D = script and require(script.Parent.BanDoRung) or require("./BanDoRung")
local L = {}

L.TIN = "BuonRong" -- thuộc tính của workspace: chữ của L.viet
L.speed = 5 -- stud mỗi giây
L.dung, L.di = 18, 25 -- có người trong khoảng dung thì đứng lại bán, ra xa hơn di thì đi tiếp
L.cao = 14 -- người đứng dưới rừng không gọi được ông ở trên rễ
L.san = 42 -- độ cao áng chừng của lưng rễ
L.suong = 15 -- mép sương còn cách chừng này thì quay về phía vùng sáng
L.nghi = 4 -- quay đầu vì sương rồi thì đi chừng này giây mới xét lại

-- ngày 1 rễ Nam (mốc trên map nằm ở đó), ngày 2 rễ Đông hoặc rễ Tây tùy trận
function L.re(day: number, seed: number): number
	return day <= 1 and 1 or 2 + (seed + day) % 2
end

function L.dai(re: number): number
	return S.length(D.RE[re])
end

-- đang ở đâu: s = số stud tính từ gốc cây
function L.cho(re: number, s: number): (number, number)
	local x, z = S.along(D.RE[re], s)
	return x, z
end

-- chỗ gần (x, z) nhất trên rễ
function L.gan(re: number, x: number, z: number): number
	local best, far = 0, math.huge
	for s = 0, L.dai(re), 4 do
		local px, pz = L.cho(re, s)
		local d = (px - x) ^ 2 + (pz - z) ^ 2
		if d < far then
			best, far = s, d
		end
	end
	return best
end

-- t = { re, s, dir (1 ra ngọn, -1 về gốc, 0 đứng), luc }
function L.toi(t, now: number): number
	return math.clamp(t.s + t.dir * L.speed * math.max(0, now - t.luc), 0, L.dai(t.re))
end

-- mặt quay về đâu khi đang đi (yaw = 0 nhìn về -Z)
function L.huong(re: number, s: number, dir: number): number
	return S.heading(D.RE[re], math.clamp(s, 3, L.dai(re) - 3)) + (dir < 0 and math.pi or 0)
end

function L.viet(t): string
	return ("%d;%.2f;%d;%.3f"):format(t.re, t.s, t.dir, t.luc)
end

function L.doc(v: any)
	if type(v) ~= "string" then
		return nil
	end
	local re, s, dir, luc = v:match("^(%d+);([%d%.%-]+);(%-?%d);([%d%.%-]+)$")
	return re and D.RE[tonumber(re)] and { re = tonumber(re), s = tonumber(s), dir = tonumber(dir), luc = tonumber(luc) } or nil
end

-- nên đi hướng nào: tới đầu đường thì quay, sương tới gần thì về phía ít sương hơn. ngoai(x, z) = cách mép sương (âm là còn trong sáng), nil = chưa có sương
function L.chon(re: number, s: number, dir: number, ngoai: ((number, number) -> number)?): number
	local dai = L.dai(re)
	if s >= dai - 1 then
		return -1
	elseif s <= 1 then
		return 1
	elseif not ngoai then
		return dir
	end
	local x, z = L.cho(re, s)
	if ngoai(x, z) < -L.suong then
		return dir
	end
	local ax, az = L.cho(re, math.min(dai, s + 40))
	local bx, bz = L.cho(re, math.max(0, s - 40))
	return ngoai(ax, az) < ngoai(bx, bz) and 1 or -1
end

return L
