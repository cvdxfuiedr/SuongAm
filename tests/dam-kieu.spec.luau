-- Map 3: đầm mỗi trận một kiểu (shared/DamKieu) và nhịp bắn của Kẻ Thổi Phi Tiêu.
local K = require("../src/shared/DamKieu")
local D = require("../src/shared/BanDoDam")
local M = require("../src/shared/MobConfig")
local L = require("../src/shared/MobLogic")
local S = require("./lib/sim-quai")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
do -- bốc kiểu
	local dem = {}
	for seed = 1, 3000 do local k = K.pick(seed, function() return true end) dem[k] = (dem[k] or 0) + 1 end
	check("ba kiểu ra gần đều nhau", dem.tang > 850 and dem.dia > 850 and dem.trong > 850, ("%d %d %d"):format(dem.tang, dem.dia, dem.trong))
	local co, lap = false, true
	for seed = 1, 500 do
		co = co or K.pick(seed, function() return false end) == "tang"
		lap = lap and K.pick(seed, function() return true end) == K.pick(seed, function() return true end)
	end
	check("map chưa có thuyền tang thì không bốc Đêm Đưa Tang; cùng seed cùng kiểu", not co and lap)
end
local trai = {}
for _, m in D.MOC do
	if m[1] == "Trai" then table.insert(trai, { x = m[2], z = m[4], ngap = m[5].Ngap == true, bac = m[5].Bac or 1, loai = L.loai(function(n) return m[5][n] end) }) end
end
local function so(loai, kind) local n = 0 for _, o in loai do if not kind or o.kind == kind then n += o.so end end return n end
do -- đổi quái
	local doi, day = 0, 0
	for _, c in trai do day += c.ngap and 1 or 0 end
	local conLai, tong, kho, them, sua = true, true, true, 0, false
	for _, c in trai do
		local cu = so(c.loai)
		local d, n = K.trai("dia", c.loai, c.ngap, c.x, c.z), K.trai("trong", c.loai, c.ngap, c.x, c.z)
		tong = tong and so(d) == cu
		if so(d, "DiaBun") > so(c.loai, "DiaBun") then
			doi += 1
			kho = kho and not c.ngap
			for _, o in d do conLai = conLai and o.so >= 1 end
		end
		if so(n) > cu then them += 1 kho = kho and c.ngap and so(n) == cu + 1 end
		sua = sua or so(c.loai) ~= cu
		check("kiểu khác giữ nguyên trại", K.trai("tang", c.loai, c.ngap, c.x, c.z) == c.loai and K.trai(nil, c.loai, c.ngap, c.x, c.z) == c.loai)
	end
	check("Mùa Đỉa: nhiều trại khô sát nước có đỉa, số con không tăng, loại cũ vẫn còn", doi >= 8 and conLai and tong and kho, doi)
	check("Nước Trong: mọi trại dưới đáy thêm một con, trại khô giữ nguyên", day > 0 and them == day and kho and not sua, them .. " / " .. day)
end
do -- một mình vẫn thắng được: so tỉ lệ thắng từng trại bị đổi với trại gốc (mốc không ghi bậc = bậc 1; dưới đáy đo ở cấp 4, trên bờ cấp 2)
	for _, kieu in { "dia", "trong" } do
		local te, tu, moi, n = 1, 0, 0, 0
		for _, c in trai do
			local l = K.trai(kieu, c.loai, c.ngap, c.x, c.z)
			if l ~= c.loai and so(l, "DiaBun") + so(l) ~= so(c.loai, "DiaBun") + so(c.loai) then
				local lv = c.ngap and 4 or 2
				local a = S.average({ linh = 0, cho = 0, xa = 0, qua = 0, loai = c.loai }, 0.5, c.bac, S.level(lv), nil, nil, 20)
				local b = S.average({ linh = 0, cho = 0, xa = 0, qua = 0, loai = l }, 0.5, c.bac, S.level(lv), nil, nil, 20)
				te, tu, moi, n = math.min(te, b), tu + a, moi + b, n + 1
			end
		end
		print(("SIM %s: %d trại, gốc thắng %.0f%%, kiểu mới %.0f%%, trại khó nhất %.0f%%"):format(kieu, n, tu / n * 100, moi / n * 100, te * 100))
		check(kieu .. ": một người vẫn dọn được mọi trại, không khó hơn hẳn", moi / n >= 0.6 and moi / n >= tu / n - 0.2 and te >= 0.25)
	end
end
do -- phi tiêu
	local DT = 1 / 60
	local function chay(cungTrai, secs, guc)
		local env, w = S.world(9), L.world(2)
		local a = L.add(w, "KeThoiPhiTieu", false, 1, -8, 0, 0, 0, 1)
		local b = L.add(w, "KeThoiPhiTieu", false, 1, 8, 0, 0, 0, cungTrai and 1 or 2)
		local ps = { S.man(-8, -26), S.man(8, -26) }
		ps[2].player = "B"
		L.engage(w, a, "A", 0, env, {})
		L.engage(w, b, "B", 0, env, {})
		local truoc, gan, phat, sauGuc, lucGuc, dich = {}, 1e9, 0, 0, nil, {}
		for i = 1, secs * 60 do
			local now = i * DT
			for _, e in L.step(w, ps, now, DT, env) do
				if e.type == "attack" then
					local kia = truoc[e.id == a.id and b.id or a.id]
					if kia then gan = math.min(gan, now - kia) end
					truoc[e.id] = now
					phat += 1
					dich[e.id] = w.mobs[e.id].target
					if guc and not lucGuc and dich[e.id] == "A" then lucGuc = now + 0.3 end
				elseif e.type == "strike" and lucGuc and now > lucGuc and dich[e.id] == "A" then
					sauGuc += 1
				end
			end
			if lucGuc and now >= lucGuc then ps[1].dead = true end
		end
		return gan, phat, sauGuc, lucGuc
	end
	local gan, phat = chay(true, 60)
	check("phi tiêu: hai con cùng trại nhắm hai người vẫn thổi lệch nhau ít nhất 1,1 giây", gan >= 1.09 and phat >= 20, ("%.2f giây, %d phát"):format(gan, phat))
	local ganKhac = chay(false, 60)
	check("phi tiêu: hai trại khác nhau thì không đợi nhau (bài đo có bắt được trùng nhịp)", ganKhac < 1, ganKhac)
	local _, _, sau, luc = chay(true, 30, true)
	check("phi tiêu: người bị nhắm gục giữa lúc lấy hơi thì phát đó không bay ra, về sau cũng không nhắm", luc and sau == 0, sau)
end
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
