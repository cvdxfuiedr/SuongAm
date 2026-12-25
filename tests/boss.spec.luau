-- Luật từng đòn của boss mới: luau tests/boss.spec.luau. Phần mô phỏng cân bằng nằm ở boss-*.spec.luau
local B = require("../src/shared/BossConfig")
local L = require("../src/shared/BossLogic")
local C = require("../src/shared/CombatConfig")
local N = require("../src/shared/NightConfig")
local CHU = require("../src/shared/Chu/Boss")
local bad = 0
local function ok(name: string, cond: any, note: any?)
	print((cond and "PASS " or "FAIL ") .. name .. (note and "  " .. tostring(note) or ""))
	bad += cond and 0 or 1
end
local function near(a, b, eps)
	return math.abs(a - b) <= (eps or 1e-6)
end
local seed = 7
local function rand()
	seed = (seed * 1103515245 + 12345) % 2147483648
	return seed / 2147483648
end
local CAY, NU = B.get("CoThuTro"), B.get("NuHoangGuong")
local DT = 1 / 60
-- boss đứng giữa sân, đang rảnh
local function fresh(cfg, phase: number?)
	local b = L.new(0, 0, 0, 1, 0, cfg)
	b.state, b.untilT, b.phase, b.splitAt = "chase", 0, phase or 1, 1e9
	return b
end
-- chạy từ from tới to, gom sự kiện
local function run(b, targets, from: number, to: number, each: any?)
	local out, now = {}, from
	while now < to do
		for _, e in L.step(b, targets, now, DT, rand) do
			table.insert(out, e)
			if each then
				each(e, now)
			end
		end
		now += DT
	end
	return out, now
end
local function find(list, kind: string)
	for _, e in list do
		if e.type == kind then
			return e
		end
	end
	return nil
end
local function strikeOf(b, name: string, x: number?, z: number?, extra: any?)
	local s = { name = name, cfg = b.cfg.ATTACKS[name], t = 10, x = x or 0, z = z or 0, yaw = 0 }
	for k, v in extra or {} do
		s[k] = v
	end
	return s
end

-- ===== khung nhiều boss =====
ok("không nói tên thì ra Kẻ Gác Chuông", B.get() == B and B.get("la hoac") == B and B.id == "KeGacChuong")
ok("tên lấy đúng bảng", CAY.id == "CoThuTro" and NU.id == "NuHoangGuong")
for i, n in ipairs(N) do
	for _, id in n.list or { n.boss } do
		ok("đêm " .. i .. " có bảng boss và chữ", B.get(id).id == id and CHU["BOSS_" .. id] and CHU["B_WON_" .. id] and CHU["B_ROAR_" .. id], id)
	end
	local seen, all = {}, true
	for s = 1, 40 do seen[N.pick(i, s)] = true end
	for _, id in n.list or { n.boss } do all = all and seen[id] and N.pick(i, 1, id) == id end
	ok("đêm " .. i .. ": boss nào trong danh sách cũng gặp được, chọn trước thì đúng con đó", all and N.pick(i, 3, "la hoac") == N.pick(i, 3))
end
for _, cfg in B.LIST do
	local low, miss = math.huge, {}
	for phase = 1, #cfg.PHASE_SPEED do
		for name, a in cfg.ATTACKS do
			local b = fresh(cfg, phase)
			low = math.min(low, L.windupOf(b, name))
			if a.comboTo then
				low = math.min(low, L.windupOf(b, a.comboTo, a.comboWindup))
			end
		end
	end
	ok(cfg.id .. ": đòn nào, pha nào cũng báo trước ≥ 0,55 giây", low >= 0.55 - 1e-9, ("ngắn nhất %.2f"):format(low))
	ok(cfg.id .. ": đủ số cho mọi pha", #cfg.PHASE_AT == #cfg.PHASE_SPEED - 1 and #cfg.SPEED == #cfg.PHASE_SPEED and #cfg.REST == #cfg.PHASE_SPEED and #cfg.HP_MULT == 3)
	for _, row in cfg.CHOICES do
		for name in row do
			if name ~= "upTo" and not cfg.ATTACKS[name] then
				table.insert(miss, name)
			end
		end
	end
	ok(cfg.id .. ": bảng chọn đòn không nhắc tên lạ", #miss == 0, table.concat(miss, " "))
	-- bốc 60 đòn khi không còn ai đứng: không lỗi
	local b = L.new(0, 0, 0, 1, 0, cfg)
	b.phase = #cfg.PHASE_SPEED
	run(b, {}, 0, 20)
	for name in cfg.ATTACKS do
		L.calm(b)
		L.begin(b, name, 100)
		run(b, {}, 100, 106)
	end
	ok(cfg.id .. ": không còn ai đứng thì đòn nào cũng chạy êm", b.x == b.x and b.state ~= "dead")
end

-- ===== Cổ Thụ Tro =====
do
	local b = fresh(CAY)
	local s = strikeOf(b, "ReTroi", 0, 0, { yaws = { 0, math.pi / 2 } }) -- vạch về -Z và về -X
	ok("rễ trồi: đứng trên vạch thì trúng, đúng lúc rễ tới", (function()
		local r, t = L.testStrike(s, 10.6, 0, -30, false, 10.4)
		return r == "hit" and near(t, 10.5)
	end)())
	ok("rễ trồi: rễ chưa tới thì chờ", L.testStrike(s, 10.2, 0, -30, false, 10.1) == "wait")
	ok("rễ trồi: đứng giữa hai vạch thì không sao", L.testStrike(s, 11.5, -10, -10, false, 11.4) == "miss")
	ok("rễ trồi: vạch thứ hai cũng trúng", L.testStrike(s, 10.4, -20, 1, false, 10.3) == "hit")
	ok("rễ trồi: rễ qua rồi mới bước vào thì không sao", L.testStrike(s, 10.6, 0, -10, false, 10.58) ~= "hit")
	ok("rễ trồi: sau lưng gốc không dính", L.testStrike(s, 10.1, 0, 6, false, 10) ~= "hit")
	local e = L.begin(fresh(CAY), "ReTroi", 0, nil, { { x = 0, z = 20 } }, rand)
	ok("rễ trồi: vạch đầu nhắm người, chia đều quanh gốc", #e.yaws == 4 and near(math.abs(L.angleDiff(e.yaws[1], math.pi)), 0, 1e-6) and near(e.yaws[2] - e.yaws[1], math.pi / 2))
	local two = fresh(CAY, 2)
	ok("rễ trồi: pha 2 thêm vạch", #L.begin(two, "ReTroi", 0, nil, {}, rand).yaws == 5)
end
do
	local b = fresh(CAY)
	local people = { { x = 10, z = 0 }, { x = -10, z = 5 } }
	local e = L.begin(b, "TanLua", 0, nil, people, rand)
	ok("tàn lửa: mỗi người một vòng + vài vòng rải", #e.spots == 2 + 3 and e.spots[1].x == 10 and e.spots[2].z == 5)
	local far = 0
	for i = 1, 200 do
		for _, p in L.begin(fresh(CAY, 2), "TanLua", 0, nil, {}, rand).spots do
			far = math.max(far, math.sqrt(p.x ^ 2 + p.z ^ 2))
		end
	end
	ok("tàn lửa: vòng rải không văng khỏi sân", far <= CAY.ARENA_RADIUS, ("xa nhất %.1f"):format(far))
	local s = strikeOf(b, "TanLua", 0, 0, { spots = { { x = 10, z = 0 } } })
	ok("tàn lửa: trong vòng trúng, ngoài vòng không", L.testStrike(s, 10, 14, 0, false) == "hit" and L.testStrike(s, 10, 15.5, 0, false) == "miss")
	local w = L.windupOf(fresh(CAY, 2), "TanLua")
	ok("tàn lửa: đi bộ cũng kịp ra khỏi vòng", w * C.WALK_SPEED > CAY.ATTACKS.TanLua.radius + 2, ("đi được %.1f"):format(w * C.WALK_SPEED))
end
do
	local b, a = fresh(CAY), CAY.ATTACKS.SongRe
	local s = strikeOf(b, "SongRe")
	ok("sóng rễ: sát gốc là chỗ an toàn", L.testStrike(s, 10.4, 9, 0, false) == "miss")
	ok("sóng rễ: vòng an toàn đủ chỗ đứng đánh", a.inner - CAY.RADIUS >= 3)
	local r, t = L.testStrike(s, 10.6, 13, 0, false)
	ok("sóng rễ: ra ngoài thì trúng đúng lúc sóng tới", r == "hit" and near(t, 10.5))
	ok("sóng rễ: nhảy qua được", L.testStrike(s, 10.6, 13, 0, true) == "jump")
	ok("sóng rễ: né xuyên sóng tính theo chỗ bắt đầu né", select(2, L.testStrike(s, 10.75, 18, 0, false, 10.7, 13, 0)) < 10.6)
	local round = strikeOf(b, "DapGoc")
	ok("dập gốc: trước sau trái phải đều trúng", (function()
		for i = 0, 7 do
			if L.testStrike(round, 10, math.sin(i * 0.8) * 12, math.cos(i * 0.8) * 12, false) ~= "hit" then
				return false
			end
		end
		return L.testStrike(round, 10, 13.5, 0, false) == "miss"
	end)())
	local fan = strikeOf(b, "CanhQuat")
	ok("cành quật: trước mặt trúng, vòng ra sau lưng thì không", L.testStrike(fan, 10, 0, -12, false) == "hit" and L.testStrike(fan, 10, 0, 12, false) == "miss")
end
do -- lửa
	local b = fresh(CAY)
	L.begin(b, "ReTroi", 0, nil, { { x = 0, z = -20 } }, rand)
	ok("pha 1 không để lại lửa", find(run(b, { { x = 0, z = -20 } }, 0, 1.4), "fire") == nil and #b.zones == 0)
	b = fresh(CAY, 2)
	L.begin(b, "ReTroi", 0, nil, { { x = 0, z = -20 } }, rand)
	local z = find(run(b, { { x = 0, z = -20 } }, 0, 1.4), "fire")
	ok("pha 2 để lại lửa", z ~= nil and #b.zones == 1)
	ok("lửa cháy sau khi rễ đã chạy hết vạch", z.from >= L.windupOf(b, "ReTroi") + 40 / 60 and near(z.till - z.from, 6))
	ok("đứng trong lửa thì mất máu dần, bước ra là hết", L.burning(b, 0, -20, z.from + 1) == CAY.BURN and L.burning(b, 4, -20, z.from + 1) == 0)
	ok("chưa cháy và đã tàn thì không sao", L.burning(b, 0, -20, z.from - 0.01) == 0 and L.burning(b, 0, -20, z.till) == 0)
	local most, share = 0, 0
	b = fresh(CAY, 2)
	b.hp, b.maxHp = 1e9, 1e9
	run(b, { { x = 0, z = -12 } }, 0, 120, function()
		most = math.max(most, #b.zones)
	end)
	ok("không bao giờ quá " .. CAY.FIRES .. " đám lửa", most == CAY.FIRES, most)
	-- lúc cháy nhiều nhất vẫn còn chỗ đứng đánh quanh gốc
	local worst, now = 1, 200
	while now < 400 do
		L.step(b, { { x = 0, z = -12 } }, now, DT, rand)
		if math.floor(now * 60) % 20 == 0 then
			local free = 0
			for i = 1, 72 do
				free += L.burning(b, b.x + math.sin(i / 72 * 2 * math.pi) * 9, b.z + math.cos(i / 72 * 2 * math.pi) * 9, now) == 0 and 1 or 0
			end
			worst = math.min(worst, free / 72)
		end
		now += DT
	end
	ok("lửa dày nhất vẫn chừa chỗ đứng đánh quanh gốc", worst >= 0.25, ("%.0f%% vòng còn trống"):format(worst * 100))
	ok("lửa không giết quá nhanh", CAY.BURN <= 0.1)
	L.calm(b)
	ok("hết trận là lửa tắt", #b.zones == 0 and #b.later == 0)
end
do -- gần như đứng một chỗ
	local b = fresh(CAY)
	b.hp, b.maxHp = 1e9, 1e9
	run(b, { { x = 40, z = 0 } }, 0, 30)
	ok("cây gần như đứng một chỗ", math.sqrt(b.x ^ 2 + b.z ^ 2) < 20, ("30 giây đi %.1f"):format(math.sqrt(b.x ^ 2 + b.z ^ 2)))
end

-- ===== Nữ Hoàng Gương =====
do
	local b = fresh(NU)
	local hits, gaps = {}, {}
	for _ = 1, 40 do
		L.calm(b)
		b.x, b.z, b.last, b.repeats = 0, 0, nil, 0
		L.begin(b, "ChemNgang", 0)
		local n, last = 0, nil
		for _, e in run(b, { { x = 0, z = -20 } }, 0, 4) do
			if e.type == "strike" and (e.name == "ChemNgang" or e.name == "ChemNguoc" or e.name == "ChemBo") and (n == 0 or e.t - last < 1.05) then
				n += 1
				if last then
					gaps[e.name] = e.t - last
				end
				last = e.t
			end
		end
		hits[n] = (hits[n] or 0) + 1
	end
	ok("chuỗi chém 1 tới 3 nhát", (hits[3] or 0) > 5 and (hits[2] or 0) > 3 and not hits[4], ("1: %d, 2: %d, 3: %d"):format(hits[1] or 0, hits[2] or 0, hits[3] or 0))
	ok("nhịp trong chuỗi lệch nhau: nhát hai nhanh, nhát ba khựng", gaps.ChemNguoc < 0.65 and gaps.ChemBo > 0.95, ("%.2f rồi %.2f"):format(gaps.ChemNguoc, gaps.ChemBo))
	b = fresh(NU)
	L.begin(b, "ChemNgang", 0)
	run(b, { { x = 0, z = -30 } }, 0, 0.75)
	ok("lướt tới trong lúc giơ gươm, dừng ở tầm chém", b.z < -15 and b.z >= -30 + NU.CLOSE - 1e-6, ("tới %.1f"):format(b.z))
	local s = strikeOf(b, "ManhGuong", 0, 0, { yaws = L.begin(fresh(NU, 2), "ManhGuong", 0, nil, { { x = 0, z = -20 } }, rand).yaws })
	ok("mảnh gương: xòe 5 vạch quanh hướng nhắm", #s.yaws == 5 and near(L.angleDiff(0, s.yaws[3]), 0, 1e-6) and near(s.yaws[4] - s.yaws[3], math.rad(16)))
	ok("mảnh gương: né xuyên mảnh tính là đã qua", (function()
		-- bắt đầu né ở z = -10 rồi văng lùi tới -22: mảnh chạm lúc đi qua chỗ cũ, còn đang bất tử
		local r, t = L.testStrike(s, 10.3, 0, -22, false, 10.2, 0, -10)
		return r == "hit" and t < 10.22
	end)())
end
for _, far in { 10, 25, 38 } do -- biến mất rồi hiện ra
	local b = fresh(NU)
	b.x, b.z = 0, 0
	local a, me = NU.ATTACKS.HienHinh, { x = 0, z = -far }
	local e = L.begin(b, "HienHinh", 0)
	ok("biến mất: không chém tới được, cách " .. far, b.state == "hidden" and #L.bodies(b) == 0)
	local markAt, shownAt, hitAt, place = nil, nil, nil, nil
	local now = 0
	while now < 2.2 and not hitAt do
		for _, x in L.step(b, { me }, now, DT, rand) do
			if x.type == "mark" then
				markAt, place = now, x
			elseif x.type == "strike" then
				hitAt = x.t
			end
		end
		shownAt = shownAt or b.state ~= "hidden" and now or nil
		now += DT
	end
	ok("dấu chỗ hiện có trước khi hiện hình ≥ 0,6 giây", shownAt - markAt >= 0.6, ("%.2f"):format(shownAt - markAt))
	ok("hiện hình trước lúc chém ≥ 0,5 giây", e.hitAt - shownAt >= 0.5, ("%.2f"):format(e.hitAt - shownAt))
	ok("giờ báo cho client khớp", near(place.showAt, e.hitAt - NU.SHOW_BEFORE))
	ok("hiện trong sân, sát người", math.sqrt(b.x ^ 2 + b.z ^ 2) <= NU.ARENA_RADIUS and math.sqrt((b.x - me.x) ^ 2 + (b.z - me.z) ^ 2) < a.range)
end
do -- pha 3 vẫn đủ giờ
	local b = fresh(NU, 3)
	local e = L.begin(b, "HienHinh", 0)
	ok("pha 3: dấu chỗ hiện vẫn đủ giờ", e.hitAt >= NU.MARK_BEFORE and NU.MARK_BEFORE - NU.SHOW_BEFORE >= 0.6)
	L.calm(b)
	ok("cả đội gục lúc đang biến mất: hiện lại một mình", b.state == "chase" and #L.bodies(b) == 1 and b.atk == nil)
end

-- ===== tách hình =====
local function splitting(phase: number?, tx: number?, tz: number?)
	local b = fresh(NU, phase or 2)
	local me = { x = tx or 0, z = tz or -12 }
	L.begin(b, "TachHinh", 0)
	local ev = run(b, { me }, 0, 1.5)
	return b, find(ev, "split"), me
end
do
	local b, e, me = splitting()
	ok("tách ra 3 hình", e ~= nil and #e.figs == 2 and #L.bodies(b) == 3)
	ok("client chỉ biết có tách, không có cờ thật/giả nào khác", e.figs[1].gone == nil and e.real == nil)
	local gapOk, inside = true, true
	local seen = {}
	for i = 1, 60 do
		local k = splitting(2, math.sin(i) * 40, math.cos(i) * 40)
		local all = L.bodies(k)
		for n, o in all do
			inside = inside and math.sqrt(o.x ^ 2 + o.z ^ 2) <= NU.ARENA_RADIUS - NU.RADIUS + 1e-6
			for m, p in all do
				gapOk = gapOk and (m == n or math.sqrt((o.x - p.x) ^ 2 + (o.z - p.z) ^ 2) > 2 * NU.RADIUS)
			end
		end
	end
	for _ = 1, 60 do
		local k = splitting(2, 0, 0)
		seen[math.floor((k.yaw % (2 * math.pi)) / (2 * math.pi) * 3)] = true
	end
	ok("tách sát mép sân vẫn đủ 3 hình trong sân, không chồng nhau", inside and gapOk)
	ok("hình thật đứng chỗ nào là ngẫu nhiên", seen[0] and seen[1] and seen[2])

	local id = 1
	local k = b.clones[id]
	local hp = b.hp
	local out = L.shatter(b, id, 2)
	ok("chém hình giả: vỡ, boss không mất máu", out[1].type == "shatter" and k.gone and b.hp == hp and #L.bodies(b) == 2)
	ok("mảnh vỡ bắn ra có báo trước ≥ 0,55 giây", out[1].hitAt - 2 >= 0.55, ("%.2f"):format(out[1].hitAt - 2))
	ok("chém lại hình đã vỡ thì không có gì", #L.shatter(b, id, 2.1) == 0 and #L.shatter(b, 9, 2.1) == 0)
	local boom
	for _, x in run(b, { me }, 2, 3) do
		boom = x.type == "strike" and x.name == "VoGuong" and x or boom
	end
	ok("vòng mảnh nổ đúng giờ, đúng chỗ hình vỡ", boom and near(boom.t, out[1].hitAt) and boom.x == k.x and boom.z == k.z)
	L.shatter(b, 2, 3)
	ok("vỡ hết hình giả thì thôi tách", b.clones == nil and b.splitAt > 3)
end
do
	local b = splitting()
	local ev = L.hurt(b, 30, 10, 2)
	ok("chém hình thật: cả đám tan, cô choáng ngắn", ev[1].type == "reveal" and b.state == "daze" and b.clones == nil and near(b.untilT, 2 + NU.SPLIT.daze))
	b = splitting()
	ok("đỡ chuẩn không làm lộ hình thật", #L.hurt(b, 0, C.PARRY_POISE, 2) == 0 and b.clones ~= nil)
	b = splitting()
	b.poise = 5
	ok("gãy trụ lúc tách hình: choáng bình thường, hình giả tan", L.hurt(b, 30, 10, 2)[1].type == "stagger" and b.clones == nil and b.state == "stagger")
	b = splitting()
	L.shatter(b, 1, 2)
	local ev2 = L.hurt(b, 1e9, 10, 2.1)
	ok("chết giữa lúc tách hình: hình giả, mảnh hẹn giờ, lửa đều dọn", ev2[#ev2].type == "bossDead" and b.clones == nil and #b.later == 0 and b.state == "dead" and #L.step(b, {}, 3, DT, rand) == 0)
	b = splitting()
	L.calm(b)
	ok("cả đội gục lúc tách hình: còn một mình cô", b.clones == nil and #L.bodies(b) == 1)
end
do -- hình giả ra đòn
	local b, _, me = splitting()
	local by, stay = {}, true
	local at = {}
	for i, k in L.bodies(b) do
		at[i] = { k.x, k.z }
	end
	local ev = run(b, { me }, 1.5, 11, function(e)
		if e.type == "strike" then
			by[e.by or 0] = true
			stay = stay and (e.by == nil or L.damageOf(b, e) < NU.ATTACKS[e.name].damage * 0.6)
		end
	end)
	ok("hình giả cũng ra đòn, đánh nhẹ hơn", (by[1] or by[2]) and stay)
	local over = find(run(b, { me }, 11, 16), "merge") or find(ev, "merge")
	ok("hết giờ không ai tìm ra thì tự nhập lại", over ~= nil and b.clones == nil)
	-- vỡ đúng hình đang giơ đòn: đòn đó mất
	b = splitting()
	b.actor = b.clones[1]
	L.begin(b, "ManhGuong", 2, nil, { me }, rand)
	L.shatter(b, 1, 2.2)
	ok("chém vỡ hình đang giơ đòn thì đòn đó mất", b.atk == nil and b.actor == nil and find(run(b, { me }, 2.2, 2.5), "strike") == nil)
end
do -- pha
	local b = L.new(0, 0, 0, 1, 0, NU)
	local me = { { x = 0, z = -9 } }
	b.maxHp, b.hp = 1000, 1000
	L.hurt(b, 360, 0, 0.1)
	local ev, now = run(b, me, 0.1, 9)
	ok("65% máu: gầm, sang pha 2, tách hình ngay", find(ev, "roar").phase == 2 and find(ev, "split") ~= nil)
	L.hurt(b, 345, 0, now)
	ev = run(b, me, now, now + 12)
	ok("30% máu: sang pha 3", (find(ev, "roar") or {}).phase == 3 and b.phase == 3)
	ok("pha 3 tách thường hơn, đi nhanh hơn", NU.SPLIT.every[3] < NU.SPLIT.every[2] and NU.SPEED[3] > NU.SPEED[1] and NU.PHASE_SPEED[3] < NU.PHASE_SPEED[2])
	b = L.new(0, 0, 0, 1, 0, NU)
	L.hurt(b, b.maxHp * 0.8, 0, 0.1)
	_, now = run(b, me, 0.1, 12)
	local two = b.phase
	L.hurt(b, 1, 0, now)
	run(b, me, now, now + 12)
	ok("mất máu một phát qua hai mốc: vẫn lần lượt pha 2, trúng thêm đòn nữa mới pha 3", two == 2 and b.phase == 3)
end

print(bad == 0 and "BOSS: 0 lỗi" or "BOSS: " .. bad .. " lỗi")
if bad > 0 then
	error("boss.spec có lỗi")
end
