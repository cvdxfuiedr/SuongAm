-- Luật độ khó Sương Đặc: mở bậc, chọn bậc, từng luật, bậc 0 y như game thường, quyền dùng bảng thử. Bảng thắng thua từng bậc ở do-kho-*.spec.
local D = require("../src/shared/DoKhoLogic")
local B = require("../src/shared/BossConfig")
local BL = require("../src/shared/BossLogic")
local M = require("../src/shared/MobConfig")
local ML = require("../src/shared/MobLogic")
local F = require("../src/shared/FogLogic")
local R = require("../src/shared/RunConfig")
local S = require("../src/shared/SuKienLogic")
local K = require("../src/shared/KinhLogic")
local Lang = require("../src/shared/Lang")
local Q = require("./lib/sim-quai")
local C5 = require("./lib/sim-canh")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
local BOSS = { "KeGacChuong", "CapChoXich", "CoThuTro", "QuyDaBao", "NuHoangGuong", "MeDamLay", "VuaSuong" }

-- ===== bậc 0 so số trực tiếp với game thường =====
do
	local same = true
	for _, id in BOSS do same = same and D.boss(B.get(id), 0) == B.get(id) and D.boss(B.get(id), nil) == B.get(id) end
	check("bậc 0: boss dùng đúng bảng gốc", same)
	local k = D.at(0)
	check("bậc 0: mọi hệ số bằng 1", k.quaiMau == 1 and k.quaiDau == 1 and k.bossMau == 1 and k.bossDau == 1 and D.captains(0) == 0 and D.flasks(3, 0) == 3 and D.flasks(1, 0) == 1)
	local function at(t, i) return t[math.clamp(i, 1, #t)] end
	local ok, n = true, 0
	for kind, base in M.KINDS do
		for bac = 1, 3 do for team = 1, 3 do for day = 1, 2 do for _, elite in { false, true } do
			local w = ML.world(team, 1, day, 0)
			local m, old = ML.add(w, kind, elite, bac, 0, 0, 0, 0, 1), ML.add(ML.world(team, 1, day), kind, elite, bac, 0, 0, 0, 0, 1)
			local hp = math.floor(base.hp * (elite and (base.own and M.ELITE.own.hp or M.ELITE.hp) or 1) * at(M.BAC.hp, bac) * at(base.team or M.TEAM.hp, team) * at(M.DAY.hp, day) + 0.5)
			local dmg = (elite and (base.own and base.dmg * M.ELITE.own.dmg or M.ELITE.dmg) or base.dmg or 1) * at(M.BAC.dmg, bac) * at(M.TEAM.dmg, team) * at(M.DAY.dmg, day)
			ok = ok and m.maxHp == hp and m.dmg == dmg and old.maxHp == hp and old.dmg == dmg
			n += 1
		end end end end
	end
	check("bậc 0: máu, sát thương mọi loại quái đúng công thức cũ", ok, n .. " trường hợp")
	local a, b = F.plan(7, { x = 0, z = 0 }, { x = 50, z = 0 }), D.fog(F.plan(7, { x = 0, z = 0 }, { x = 50, z = 0 }), 0)
	same = #a.day == #b.day
	for i, e in R.DAY do same = same and b.day[i].at == e.at and b.day[i].till == e.till and a.day[i].at == e.at end
	check("bậc 0: mốc sương y như RunConfig", same)
	same = true
	for seed = 1, 3000 do
		local one = S.pick(seed)
		for kho = 0, 2 do
			local list = S.list(seed, kho)
			same = same and #list == (one and 1 or 0) and (not one or list[1].kind == one.kind and list[1].day == one.day and list[1].at == one.at)
		end
	end
	check("bậc 0-2: sự kiện y như cũ", same)
	local e1, e2 = Q.world(5), Q.world(5)
	local w1, w2 = ML.world(1, 1, 1), ML.world(1, 1, 1, 0)
	local function camp(them) return { x = 0, y = 0, z = 0, bac = 2, linh = 3, cho = 1, xa = 1, captain = true, them = them } end
	ML.fill(w1, { camp(nil) }, e1); ML.fill(w2, { camp(D.captains(0)) }, e2)
	same = #w1.mobs == #w2.mobs
	for i, m in w1.mobs do same = same and w2.mobs[i].kind == m.kind and w2.mobs[i].x == m.x and w2.mobs[i].z == m.z and w2.mobs[i].elite == m.elite end
	check("bậc 0: quái rải đúng chỗ cũ", same, #w1.mobs)
	local x, y = K.award(7, 5, 3), K.award(7, 5, 3, 0)
	check("bậc 0: thưởng y như cũ", x.xu == y.xu and #x.kinh == #y.kinh)
end

-- ===== mở và chọn bậc =====
do
	check("chưa ai thắng: chỉ bậc 0", D.open({}) == 0 and D.open({ -1, -1 }) == 0)
	check("lấy người đã mở cao nhất trong đội", D.open({ -1, 2, 0 }) == 3 and D.open({ 0 }) == 1)
	check("thắng bậc 5 rồi thì vẫn là 5", D.open({ 5 }) == 5 and D.open({ 99 }) == 5 and D.open({ 0 / 0, "x" :: any }) == 0)
	local bad = true
	for _, v in { -1, 3, 1.5, 0 / 0, math.huge, "1", {}, true } do bad = bad and D.pick(v, 2) == nil end
	check("xin bậc chưa mở, bậc lẻ, tin rác đều bị từ chối", bad and D.pick(nil, 2) == nil)
	check("xin bậc đã mở thì được", D.pick(0, 0) == 0 and D.pick(2, 2) == 2 and D.pick(5, 5) == 5 and D.pick(6, 9) == nil)
	check("số bậc khớp với bảng thưởng", D.MAX == K.KHO_MAX and #D.LUAT == D.MAX and #D.BAC == D.MAX)
	local d = K.new()
	local ok = d.kho == -1
	for bac = 0, 5 do
		local a = K.award(1, 1, 3, bac)
		a.trum = true
		K.receive(d, a)
		ok = ok and d.kho == bac and D.open({ d.kho }) == math.min(5, bac + 1)
	end
	local a = K.award(1, 1, 2, 5)
	a.trum = false
	local e = K.new()
	K.receive(e, a)
	check("thắng bậc n mở bậc n+1, thua thì không mở", ok and e.kho == -1)
end

-- ===== từng luật, cộng dồn =====
do
	local up = true
	for bac = 1, D.MAX do
		local a, b = D.at(bac - 1), D.at(bac)
		up = up and b.quaiMau > a.quaiMau and b.quaiDau > a.quaiDau and b.bossMau > a.bossMau and b.bossDau > a.bossDau
		for i, luat in D.LUAT do up = up and D.has(bac, luat) == (i <= bac) end
	end
	check("mỗi bậc tăng đủ 4 số và thêm đúng 1 luật, giữ luật cũ", up)
	-- sương
	local plan = D.fog(F.plan(7, { x = 0, z = 0 }, { x = 50, z = 0 }), 1)
	local ok, last = plan.day[1].at == 0 and plan.day[#plan.day].at == R.DAY[#R.DAY].at, -1
	for i, e in plan.day do
		ok = ok and e.at > last and (not e.till or e.till > e.at and e.till <= plan.day[i + 1].at)
		last = e.at
		if R.DAY[i].ring then ok = ok and e.at == R.DAY[i].at - D.SUONG end
	end
	check("bậc 1: sương tới sớm hơn, thứ tự mốc vẫn đúng, đêm vẫn đúng giờ", ok)
	check("sửa kế hoạch không đụng RunConfig", R.DAY[2].at == 240 and R.DAY[3].till == 450)
	local function still(at, secs)
		for _, e in plan.day do if e.till and at < e.till and at + secs > e.at then return false end end
		return true
	end
	check("bậc 1: kẻ săn, tàn lửa vẫn có 40 giây đầu sương không thu", still(S.SAN.at, S.SAN.warn + 40) and still(S.MUA.at[1], 4 + 33) and still(S.MUA.at[2], S.MUA.warn + S.MUA.secs - 4))
	local SAN, low = { { -80, -131 }, { 172, 40 }, { -25, 160 } }, 1e9
	for seed = 1, 300 do
		local site = SAN[seed % 3 + 1]
		local p = D.fog(F.plan(R.daySeed(seed, 1), { x = 0, z = 0 }, { x = site[1], z = site[2] }), 5)
		local route, out = S.route(seed, p.rings[2]), 245
		for t = S.XE.at, 245 do
			local x, z = S.along(route, (t - S.XE.at) * S.XE.speed)
			if F.outside(F.at(p, t), x, z) > S.XE.fog then out = t break end
		end
		low = math.min(low, out - S.XE.at)
	end
	check("bậc 1 trở lên: xe tang vẫn ở trong vùng sáng ít nhất 65 giây", low >= 65, low)
	-- đội trưởng
	local w = ML.world(1, 1, 1, 2)
	ML.fill(w, { { x = 0, y = 0, z = 0, bac = 1, linh = 3, cho = 1, xa = 0, captain = false, them = D.captains(2) }, { x = 90, y = 0, z = 0, bac = 1, linh = 3, cho = 1, xa = 0, captain = true, them = D.captains(2) } }, Q.world(5))
	local n = { 0, 0 }
	for _, m in w.mobs do if m.elite then n[m.camp] += 1 end end
	check("bậc 2: trại thường có 1 đội trưởng, trại đã có sẵn thì 2", n[1] == 1 and n[2] == 2)
	local map = { 5, 5, 5, 5, 6, 7, 7, 11 } -- số quái 8 trại (tools/tao-ban-do-tho.mjs)
	local total = 0
	for _, v in map do total += v + 1 end
	check("bậc 2: cả map vẫn dưới trần số quái", total <= M.MAX_TOTAL, total .. "/" .. M.MAX_TOTAL)
	-- sự kiện
	ok = true
	local kinds = {}
	for seed = 1, 6000 do
		local a, b, one = S.list(seed, 3), S.list(seed, 3), S.pick(seed)
		ok = ok and #a == 2 and a[1].day == 1 and a[2].day == 2 and a[1].kind ~= a[2].kind and a[1].kind == b[1].kind and a[2].kind == b[2].kind and a[1].at == b[1].at and a[2].at == b[2].at
		if one then ok = ok and a[one.day].kind == one.kind and a[one.day].at == one.at end
		for _, e in a do kinds[e.kind .. e.day] = (kinds[e.kind .. e.day] or 0) + 1 end
	end
	local even = true
	for _, k in S.ORDER do for day = 1, 2 do even = even and math.abs((kinds[k .. day] or 0) / 6000 - 1 / 3) < 0.04 end end
	check("bậc 3: ngày nào cũng có đúng 1 sự kiện, hai ngày khác loại, cùng seed cùng kết quả", ok)
	check("bậc 3: ba loại sự kiện vẫn đều nhau mỗi ngày", even)
	-- bình
	check("bậc 4: bớt 1 bình, không bao giờ về 0", D.flasks(3, 3) == 3 and D.flasks(3, 4) == 2 and D.flasks(6, 5) == 5 and D.flasks(1, 5) == 1)
	-- boss đổi pha sớm
	ok = true
	for _, id in BOSS do
		local base = B.get(id)
		for bac = 1, 5 do
			local c = D.boss(base, bac)
			ok = ok and c ~= base and c.id == id and c.ATTACKS == base.ATTACKS and #c.PHASE_AT == #base.PHASE_AT and c.DAU == D.at(bac).bossDau
			for i, at in base.PHASE_AT do ok = ok and c.PHASE_AT[i] == at + (bac == 5 and D.DIEN or 0) and c.PHASE_AT[i] < 1 end
			if base.PAIR then ok = ok and c.PAIR.fallAt == (bac == 5 and D.DIEN or nil) and base.PAIR.fallAt == nil end
		end
	end
	check("bậc 5: boss đổi pha sớm hơn, bảng gốc không bị sửa", ok)
	local b = BL.new(0, 0, 0, 1, 0, D.boss(B.get("KeGacChuong"), 5))
	check("Sương Đặc: đông người thì boss đánh đau hơn, bậc 0 thì không đổi", D.boss(B, 5, 3).DAU > D.boss(B, 5, 2).DAU and D.boss(B, 5, 2).DAU > D.boss(B, 5, 1).DAU and D.boss(B, 5, 1).DAU == D.boss(B, 5).DAU and D.boss(B, 0, 3) == B)
	check("boss đánh đau theo bậc", math.abs(BL.damageOf(b, { name = "BoChuy" }) - 78 * D.at(5).bossDau) < 1e-6)
	-- cặp chó: con đầu ngã sớm, tổng máu không đổi, con còn lại phải bị đánh hết
	local function pair(bac)
		local p = BL.new(0, 0, 0, 1, 0, D.boss(B.get("CapChoXich"), bac))
		p.state = "chase"
		local falls, frac, dealt, i = 0, nil, 0, 0
		while p.state ~= "dead" and i < 5000 do
			i += 1
			dealt += 10
			for _, e in BL.hurt(p, 10, 0, 1, (BL.bodies(p))[1]) do
				if e.type == "fallen" then falls += 1; frac = p.hp / p.maxHp end
			end
		end
		return falls, frac, dealt, p
	end
	local f0, a0, d0, p0 = pair(0)
	local f5, a5, d5, p5 = pair(5)
	check("cặp chó bậc 0: con đầu ngã lúc còn nửa máu", f0 == 1 and math.abs(a0 - 0.5) < 0.01 and p0.state == "dead", a0)
	check("cặp chó bậc 5: con đầu ngã sớm, không mất máu oan", f5 == 1 and math.abs(a5 - 0.65) < 0.01 and p5.state == "dead" and math.abs(d5 - d0) <= 10, ("%.2f, %d và %d"):format(a5, d0, d5))
end

-- ===== quái ngày, kẻ canh mộ ở từng bậc =====
do
	print("\n  bậc | trại 3 lính + 2 chó (+ đội trưởng từ bậc 2), người cấp 4 kịp né 70% rồi 90% | Kẻ canh mộ ngày 2, đội 1 / 2 / 3 né 80%")
	local TEAM = { "TienPhong", "ThoSan", "KichSi" }
	local last
	for kho = 0, D.MAX do
		local mods = Q.level(4)
		mods.flasks = D.flasks(mods.flasks, kho)
		local camp = { linh = 3, cho = 2, xa = 0, captain = false, them = D.captains(kho) }
		local win, t, lost = Q.average(camp, 0.7, 1, mods, 1, kho)
		local good, gt, gl = Q.average(camp, 0.9, 1, mods, 1, kho)
		local cells = {}
		for n = 1, 3 do
			local w, secs = C5.average("CanhMoBua", 2, table.move(TEAM, 1, n, 1, {}), 0.8, 16, kho)
			table.insert(cells, ("%3.0f%% %3.0fs"):format(w * 100, secs))
			last = math.min(n == 1 and 1 or last, w)
		end
		print(("  %d   | thắng %3.0f%%, %2.0f giây, mất %3.0f máu; %3.0f%%, %2.0f giây, %3.0f máu | %s"):format(kho, win * 100, t, lost, good * 100, gt, gl, table.concat(cells, " | ")))
		if kho == D.MAX then
			check("bậc 5: một người né tốt vẫn dọn được trại", good >= 0.8 and win < 1, ("né 90%%: %.0f%%, né 70%%: %.0f%%"):format(good * 100, win * 100))
			check("bậc 5: kẻ canh mộ vẫn hạ được", last >= 0.6, ("%.0f%%"):format(last * 100))
		end
	end
end

-- ===== bảng thử =====
do
	check("Studio: ai cũng dùng được", D.dev(true, false, 0, 5, nil) and D.dev(true, true, 9, 5, 0))
	check("game của một người: chỉ người đó", D.dev(false, false, 77, 77, nil) and not D.dev(false, false, 77, 78, 255) and not D.dev(false, false, 0, 0, nil))
	check("game của nhóm: chỉ chủ nhóm", D.dev(false, true, 9, 5, 255) and not D.dev(false, true, 9, 5, 254) and not D.dev(false, true, 9, 9, nil))
end

-- ===== chữ =====
do
	local miss, long = {}, {}
	for i, luat in D.LUAT do
		if not Lang.TEXT["KHO_LUAT_" .. luat] then table.insert(miss, luat) end
	end
	for key, t in Lang.TEXT do
		if key:match("^TB_KHO") or key:match("^KHO_LUAT_") then
			for _, s in { t.vi, t.en } do if utf8.len(s) > 38 then table.insert(long, key) end end
		end
	end
	check("đủ tên cho mọi luật", #miss == 0, table.concat(miss, " "))
	check("dòng báo nhỏ đủ ngắn cho điện thoại", #long == 0, table.concat(long, " "))
end

print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
