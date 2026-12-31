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
	local giu = seed -- boss thêm sau không được làm xê dịch chuỗi số ngẫu nhiên của các bài phía dưới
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
	-- cặp chó sang pha 2 khi một con ngã, không có mốc máu
	ok(cfg.id .. ": đủ số cho mọi pha", #cfg.PHASE_AT == (cfg.PAIR and 0 or #cfg.PHASE_SPEED - 1) and #cfg.SPEED == #cfg.PHASE_SPEED and #cfg.REST == #cfg.PHASE_SPEED and #cfg.HP_MULT == 3)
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
	seed = cfg.id == "LaoLaiDoChim" and giu or seed
end

-- ===== Lão Lái Đò Chìm: đòn theo dạng, đổi dạng thì đánh không ăn =====
do
	local cfg, sai, trong = B.get("LaoLaiDoChim"), 0, 0
	local s = 3
	local function r() s = (s * 1103515245 + 12345) % 2147483648; return s / 2147483648 end
	for pha = 1, 2 do
		local b = fresh(cfg, pha)
		for d = 2, 34, 2 do
			for _ = 1, 40 do
				b.last = nil
				local n = L.choose(b, d, r)
				if not n then trong += 1 elseif cfg.ATTACKS[n].pha ~= pha then sai += 1 end
			end
		end
	end
	ok("Lão Lái Đò: dạng nào đánh đòn dạng đó, trong 34 stud lúc nào cũng có đòn", sai == 0 and trong == 0, sai .. " sai, " .. trong .. " trống")
	local b = fresh(cfg)
	L.hurt(b, b.hp * 0.6, 0, 1)
	local giu, ev = seed, nil
	run(b, { { x = 0, z = -40 } }, 1, 1.1, function(e) ev = e.type == "roar" and e or ev end)
	local hp = b.hp
	local out = L.hurt(b, 500, 500, 2)
	ok("Lão Lái Đò: nửa máu thì đổi dạng 4,5 giây, lúc đó đánh không ăn", ev and ev.phase == 2 and near(ev.untilT - 1, 4.5, 0.05) and b.hp == hp and #out == 0 and L.chiu(b, b) == 0)
	local danh = false
	run(b, { { x = 0, z = -5 } }, 1.1, 5.3, function(e) danh = danh or e.type == "attack" end)
	ok("Lão Lái Đò: đang đổi dạng thì không ra đòn", not danh)
	run(b, { { x = 0, z = -5 } }, 5.3, 5.8)
	L.hurt(b, 10, 0, 5.8)
	ok("Lão Lái Đò: dậy rồi thì đánh ăn lại", near(b.hp, hp - 10))
	seed = giu
end

-- ===== Lão Tướng: đòn theo pha =====
do
	local cfg, sai, trong = B.get("LaoTuong"), 0, 0
	for pha = 1, 3 do
		local b = fresh(cfg, pha)
		for d = 2, 32, 2 do
			for _ = 1, 40 do
				b.last = nil
				local n = L.choose(b, d, math.random)
				if not n then trong += 1 elseif cfg.ATTACKS[n].pha ~= pha then sai += 1 end
			end
		end
	end
	ok("Lão Tướng: pha nào chỉ dùng binh khí pha đó, cách 32 stud trở lại lúc nào cũng có đòn", sai == 0 and trong == 0, sai .. " sai, " .. trong .. " trống")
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

-- ===== Cặp Chó Xích =====
local CHO, DAM = B.get("CapChoXich"), B.get("MeDamLay")
local function gap(a, b)
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end
do -- máu
	local b = L.new(0, 0, 0, 1, 0, CHO)
	local mate = b.clones[1]
	ok("cặp chó: ra sân đủ hai con, mỗi con nửa máu", #L.bodies(b) == 2 and near(b.own + mate.own, b.maxHp) and near(b.own, mate.own) and gap(b, mate) > 2 * CHO.RADIUS)
	b = fresh(CHO)
	mate = b.clones[1]
	local a0, m0 = b.own, mate.own
	L.hurt(b, 100, 5, 1, mate)
	ok("cặp chó: chém con nào mất máu con đó, tổng đúng", near(b.own, a0) and near(mate.own, m0 - 100) and near(b.hp, a0 + m0 - 100))
	L.hurt(b, 60, 5, 1.1, b)
	ok("cặp chó: con kia cũng vậy", near(b.own, a0 - 60) and near(mate.own, m0 - 100) and near(b.hp, b.own + mate.own))
	L.scale(b, 2)
	ok("cặp chó: đổi máu theo số người thì từng con vẫn khớp tổng", near(b.hp, b.own + mate.own) and near(b.maxHp, 2 * (a0 + m0)))
	ok("cặp chó: máu còn nhiều thì chưa sang pha 2", not b.roarDue and b.phase == 1)
end
for _, first in { "con đầu", "con sau" } do -- một con ngã
	local b, me = fresh(CHO), { x = 0, z = -8 }
	local dead = first == "con đầu" and b or b.clones[1]
	local left = dead == b and b.clones[1] or b
	local rest = left.own
	local ev = L.hurt(b, dead.own + 500, 5, 1, dead)
	ok(first .. " ngã: báo đúng con, máu dư không trừ sang con kia", ev[1].type == "fallen" and ev[1].id == dead.id and near(b.hp, rest) and b.state ~= "dead")
	ok(first .. " ngã: chỉ còn chém được con kia", #L.bodies(b) == 1 and L.bodies(b)[1] == left)
	local hp = b.hp
	ok(first .. " ngã: chém xác không mất gì", #L.hurt(b, 100, 5, 1.1, dead) == 0 and b.hp == hp)
	local lie = { dead.x, dead.z }
	local other, quay = true, false
	local out, now = run(b, { me }, 1, 40, function(e)
		if e.type == "attack" or e.type == "strike" then
			other = other and e.by == left.id and not CHO.ATTACKS[e.name].both
			quay = quay or e.name == "QuayXich"
		end
	end)
	local roar = find(out, "roar")
	ok(first .. " ngã: con kia gầm, sang pha 2", roar ~= nil and roar.phase == 2 and b.phase == 2)
	ok(first .. " ngã: xác không ra đòn, không nhúc nhích", other and dead.x == lie[1] and dead.z == lie[2])
	ok(first .. " ngã: con còn lại có quay xích", quay)
	L.calm(b)
	run(b, {}, now, now + 5)
	ok(first .. " ngã, cả đội gục rồi có người dậy: chạy tiếp êm", find(run(b, { me }, now + 5, now + 15), "strike") ~= nil and #L.bodies(b) == 1)
	ev = L.hurt(b, 1e9, 5, now + 20, left)
	ok(first .. " ngã, hạ nốt con kia mới thắng", ev[#ev].type == "bossDead" and b.state == "dead" and b.hp == 0)
end
do -- nổi điên
	ok("chó nổi điên: chạy nhanh hơn, giơ đòn nhanh hơn, nghỉ ngắn hơn", CHO.SPEED[2] > CHO.SPEED[1] and CHO.PHASE_SPEED[2] < CHO.PHASE_SPEED[1] and CHO.REST[2] < CHO.REST[1])
	local b = fresh(CHO)
	b.actor = b.clones[1]
	L.begin(b, "Ngoam", 1, nil, { { x = 0, z = -8 } }, rand)
	L.hurt(b, 1e6, 0, 1.2, b.clones[1])
	ok("hạ đúng con đang giơ đòn thì đòn đó mất", b.atk == nil and find(run(b, { { x = 0, z = -8 } }, 1.2, 1.7), "strike") == nil)
	b = fresh(CHO)
	L.begin(b, "GiatXich", 1, nil, { { x = 0, z = 0 } }, rand)
	L.hurt(b, 1e6, 0, 1.2, b.clones[1])
	ok("đang ghì xích mà một con ngã thì thôi giật", b.atk == nil and find(run(b, { { x = 0, z = -8 } }, 1.2, 1.7), "strike") == nil)
	b = fresh(CHO)
	L.begin(b, "Ngoam", 1, nil, { { x = 0, z = -8 } }, rand)
	L.hurt(b, 1e6, 0, 1.2, b.clones[1])
	ok("hạ con đang rình thì con kia vẫn cắn nốt", find(run(b, { { x = 0, z = -8 } }, 1.2, 2), "strike") ~= nil)
end
do -- giật xích
	local b = fresh(CHO)
	b.x, b.z, b.clones[1].x, b.clones[1].z = -9, 0, 9, 0
	local e = L.begin(b, "GiatXich", 0, nil, { { x = 0, z = 3 } }, rand)
	ok("giật xích: vạch đi từ con này tới con kia", #e.yaws == 1 and near(e.len, 18) and near(L.angleDiff(e.yaws[1], L.yawTo(1, 0)), 0, 1e-6))
	local s = find(run(b, { { x = 0, z = 3 } }, 0, 1.2), "strike")
	s.cfg = CHO.ATTACKS.GiatXich
	local function test(x, z)
		return (L.testStrike(s, s.t + 0.2, x, z, false, s.t))
	end
	ok("giật xích: đứng giữa hai con thì trúng", test(0, 0) == "hit" and test(5, 1.5) == "hit" and test(-5, -1.5) == "hit")
	ok("giật xích: đứng lệch ra ngoài sợi xích thì không sao", test(0, 3.5) ~= "hit" and test(0, -3.5) ~= "hit")
	ok("giật xích: đứng sau lưng hai con thì không sao", test(14, 0) ~= "hit" and test(-14, 0) ~= "hit")
	ok("giật xích: hai con đứng yên lúc ghì", near(b.x, -9) and near(b.clones[1].x, 9))
end
do -- chọn đòn, con đang rình
	local two, one, swap = {}, {}, {}
	local b = fresh(CHO)
	b.hp, b.own, b.clones[1].own = 1e9, 5e8, 5e8
	b.maxHp = 1e9
	local me, far, close = { x = 0, z = -8 }, 0, math.huge
	run(b, { me }, 0, 240, function(e, now)
		if e.type == "attack" then
			two[e.name], swap[e.by or 0] = true, true
		end
	end)
	for i = 1, 60 * 120 do -- người chạy vòng quanh sân cho hai con phải đuổi
		local now = 240 + i * DT
		me.x, me.z = math.sin(now * 0.4) * 30, math.cos(now * 0.4) * 30
		L.step(b, { me }, now, DT, rand)
		far, close = math.max(far, gap(b, b.clones[1])), math.min(close, gap(b, b.clones[1]))
	end
	ok("còn hai con: có giật xích, không quay xích", two.GiatXich and not two.QuayXich)
	ok("hai con thay nhau ra đòn", swap[0] and swap[1])
	ok("con đang rình không xa quá sợi xích", far <= CHO.PAIR.chain + 0.01, ("xa nhất %.1f"):format(far))
	ok("hai con không chồng lên nhau", close >= CHO.RADIUS * 1.5, ("gần nhất %.1f"):format(close))
	L.calm(b)
	ok("cả đội gục giữa trận: vẫn đủ hai con", b.state == "chase" and #L.bodies(b) == 2 and b.atk == nil and #run(b, {}, 400, 405) >= 0 and #L.bodies(b) == 2)
	ok("sau đó đánh tiếp được", find(run(b, { me }, 405, 420), "strike") ~= nil)
	local e = L.splitEvent(b)
	ok("vào giữa trận: gửi chỗ của cả hai con", e.type == "pair" and #e.figs == 1 and near(e.figs[1].x, b.clones[1].x))
	b = fresh(CHO)
	b.x, b.z, b.clones[1].x, b.clones[1].z = 0, 0, 0, 14
	b.untilT, me = 1e9, { x = 0, z = 7 }
	b.state = "recover"
	for _, k in { b.clones[1] } do k.x, k.z = 0, -14 end
	run(b, { me }, 0, 6)
	ok("con đang rình vòng ra phía sau lưng người", b.clones[1].z > me.z + 5, ("z %.1f"):format(b.clones[1].z))
	b = fresh(CHO)
	L.hurt(b, 1, 1e6, 1, b.clones[1])
	ok("gãy trụ: cả hai con cùng choáng", b.state == "stagger" and #L.bodies(b) == 2)
end

-- ===== Mẹ Đầm Lầy =====
do -- nước dâng
	local b, me = fresh(DAM), { x = 0, z = -8 }
	local e = L.begin(b, "DangNuoc", 0, nil, { me }, rand)
	local z = find(run(b, { me }, 0, 1.6), "fire")
	ok("dâng nước: pha 1 đã để lại vũng", z ~= nil and #b.zones == 1 and #z.spots >= 1 and #z.spots <= #e.spots)
	ok("dâng nước: đứng trong vũng mất máu dần, bước ra là hết", (function()
		for i = 0, 400 do -- rải điểm khắp sân: trong vũng thì mất máu, ngoài mọi vũng thì không
			local x, zz, under = math.sin(i) * i / 10, math.cos(i) * i / 10, false
			for _, p in z.spots do
				under = under or (x - p.x) ^ 2 + (zz - p.z) ^ 2 <= DAM.ATTACKS.DangNuoc.radius ^ 2
			end
			if (L.burning(b, x, zz, z.from + 1) == DAM.BURN) ~= under then
				return false
			end
		end
		return L.burning(b, 0, -8, z.from + 1) == DAM.BURN
	end)())
	ok("dâng nước: nước rút thì hết", L.burning(b, 0, -8, z.till) == 0)
	local a = DAM.ATTACKS.DangNuoc
	for phase = 1, 3 do
		local walk = (L.windupOf(fresh(DAM, phase), "DangNuoc") - 0.35) * C.WALK_SPEED -- trừ giờ kịp nhận ra
		ok("dâng nước, pha " .. phase .. ": đi bộ kịp ra khỏi vòng", walk > a.radius + 1, ("đi được %.1f / %.1f"):format(walk, a.radius))
	end
	ok("nước không giết quá nhanh", DAM.BURN <= 0.1)
end
for phase = 1, 3 do -- đánh lâu: số vũng, chỗ khô
	for n = 1, 3 do
		local b = fresh(DAM, phase)
		b.hp, b.maxHp, b.roarDue = 1e9, 1e9, false
		local team = {}
		for i = 1, n do
			team[i] = { x = math.sin(i * 2.1) * 8.5, z = math.cos(i * 2.1) * 8.5 }
		end
		local most, worst, sum, count, low = 0, 1, 0, 0, 0
		for i = 1, 60 * 240 do
			local now = i * DT
			L.step(b, team, now, DT, rand)
			most = math.max(most, #b.zones)
			for _, m in team do -- mỗi người tự tìm chỗ khô gần mình nhất quanh mụ
				local best, bx, bz
				for k = 0, 23 do
					local x, z = b.x + math.sin(k / 24 * 2 * math.pi) * 8.4, b.z + math.cos(k / 24 * 2 * math.pi) * 8.4
					if L.burning(b, x, z, now) == 0 and x * x + z * z < 43 ^ 2 then
						local d = (x - m.x) ^ 2 + (z - m.z) ^ 2
						if not best or d < best then
							best, bx, bz = d, x, z
						end
					end
				end
				if best and best > 0.05 then
					local d = math.sqrt(best)
					local s = math.min(d, C.WALK_SPEED * DT)
					m.x, m.z = m.x + (bx - m.x) / d * s, m.z + (bz - m.z) / d * s
				end
			end
			if i % 30 == 0 then
				local dry = L.dryShare(b)
				worst, sum, count, low = math.min(worst, dry), sum + dry, count + 1, low + (dry < 0.15 and 1 or 0)
			end
		end
		ok(("pha %d, %d người: không quá %d lượt nước"):format(phase, n, DAM.FIRES[phase]), most <= DAM.FIRES[phase] and most >= 1, most)
		ok(("pha %d, %d người: luôn còn chỗ khô để đứng đánh"):format(phase, n), worst > 0 and low / count <= 0.01 and sum / count >= 0.55, ("ít nhất %.0f%%, trung bình %.0f%% vòng, %.1f%% thời gian dưới 15%%"):format(worst * 100, sum / count * 100, low / count * 100))
	end
end
do -- các đòn khác
	local b, a = fresh(DAM), DAM.ATTACKS.SongBun
	local s = strikeOf(b, "SongBun")
	ok("sóng bùn: sát người mụ là chỗ an toàn, đủ chỗ đứng đánh", L.testStrike(s, 10.5, a.inner - 0.2, 0, false) == "miss" and a.inner - DAM.RADIUS >= 4)
	ok("sóng bùn: ra ngoài thì trúng, nhảy thì qua", L.testStrike(s, 10.8, 15, 0, false) == "hit" and L.testStrike(s, 10.8, 15, 0, true) == "jump")
	local e = L.begin(fresh(DAM), "PhunDoc", 0, nil, { { x = 0, z = -20 } }, rand)
	ok("phun độc: xòe quanh hướng nhắm, giữa hai tia có khe đứng", #e.yaws == 3 and near(L.angleDiff(0, e.yaws[2]), 0, 1e-6) and 2 * 14 * math.sin(DAM.ATTACKS.PhunDoc.spread / 2) > 2 * DAM.ATTACKS.PhunDoc.half)
	local fan = strikeOf(b, "QuatTay")
	ok("quạt tay: trước mặt trúng, vòng ra sau lưng thì không", L.testStrike(fan, 10, 0, -12, false) == "hit" and L.testStrike(fan, 10, 0, 12, false) == "miss")
	L.begin(b, "DangNuoc", 0, nil, { { x = 0, z = -8 } }, rand)
	run(b, { { x = 0, z = -8 } }, 0, 2)
	L.hurt(b, 1e9, 0, 2)
	ok("hạ được mụ là nước rút hết", b.state == "dead" and #b.zones == 0 and L.burning(b, 0, -8, 3) == 0)
end

-- ===== Kẻ Gác Chuông: tầm lưỡi hái mới, gõ chuông =====
do
	local C = require("../src/shared/CombatConfig")
	local g, bo, quet = B.CHUONG, B.ATTACKS.BoChuy, B.ATTACKS.QuetVong
	local function at(name, r, deg) local a = math.rad(deg or 0) return L.testStrike({ name = name, cfg = B.ATTACKS[name], t = 10, x = 0, z = 0, yaw = 0 }, 10, math.sin(a) * r, -math.cos(a) * r, false) end
	ok("bổ, quét: mũi lưỡi chạm tới đâu trúng tới đó, quá là trượt", at("BoChuy", 15.8) == "hit" and at("BoChuy", 16.3) == "miss" and at("QuetVong", 16.8, 60) == "hit" and at("QuetVong", 17.3, 60) == "miss")
	-- đang đứng ở tầm đánh nhẹ, thấy báo đòn 0,3 giây sau mới chạy: ra kịp ở cả hai pha
	for phase, k in B.PHASE_SPEED do
		local b = L.new(0, 0, 0, 1, 0, B)
		b.phase = phase
		for _, name in { "BoChuy", "QuetVong" } do
			local a, secs = B.ATTACKS[name], L.windupOf(b, name)
			ok(("pha %d, %s: chạy lùi từ %.0f stud ra kịp"):format(phase, name, C.RANGE.light), (secs - 0.3) * C.RUN_SPEED > a.range - C.RANGE.light, ("%.2f giây, cần %.1f stud, chạy được %.1f"):format(secs, a.range - C.RANGE.light, (secs - 0.3) * C.RUN_SPEED))
			ok(("pha %d, %s: áp sát mà lăn thì có khung né"):format(phase, name), secs > C.DODGE.iframe)
		end
	end
	ok("mức chọn đòn không xa hơn tầm lưỡi", B.CHOICES[1].upTo <= math.min(bo.range, quet.range))
	ok("boss đứng lại trong tầm đánh nhẹ", B.CLOSE <= C.RANGE.light)
	local function slam()
		local b = L.new(0, 0, 0, 1, 0, B)
		b.state = "chase"
		L.begin(b, "BoChuy", 0, nil, {}, function() return 0.9 end)
		return b
	end
	local none = function() return 0.9 end
	local b = slam()
	ok("chuông: đang giơ thì đánh không tới", L.bell(b, 0.1) == nil)
	local hitAt = b.atk.hitAt
	L.step(b, {}, hitAt, DT, none)
	local x, z = L.bell(b, hitAt + 0.1)
	ok("chuông nằm trước mặt, lệch tay phải", x and math.abs(x - g.phai) < 1e-6 and math.abs(z + g.truoc) < 1e-6, ("%s %s"):format(tostring(x), tostring(z)))
	ok("chuông: lưỡi nhấc lên rồi thì hết", L.bell(b, hitAt + g.mo + 0.05) == nil)
	for i = 1, g.can - 1 do
		local e = L.ringBell(b, hitAt + 0.1)[1]
		ok("gõ lần " .. i .. ": chưa ngân, boss chưa sao", e.n == i and not e.vang and b.state == "recover")
	end
	local e = L.ringBell(b, hitAt + 0.2)[1]
	ok("gõ đủ thì ngân, boss choáng", e.vang and b.state == "daze" and b.atk == nil and L.bell(b, hitAt + 0.3) == nil)
	L.step(b, {}, hitAt + 0.2 + g.choang - 0.05, DT, none)
	local still = b.state == "daze"
	L.step(b, {}, hitAt + 0.2 + g.choang + 0.05, DT, none)
	ok("choáng đúng số giây rồi đánh tiếp", still and b.state == "chase", b.state)
	b.bellRung = g.lan
	L.begin(b, "BoChuy", 100, nil, {}, none)
	L.step(b, {}, b.atk.hitAt, DT, none)
	ok("hết lượt ngân thì gõ không ăn nữa", L.bell(b, b.atk.hitAt + 0.1) == nil)
	b = slam()
	b.bellHits, b.roarDue = g.can - 1, true
	L.step(b, {}, b.atk.hitAt, DT, none)
	L.ringBell(b, b.atk.hitAt)
	L.step(b, {}, b.untilT + 0.01, DT, none)
	ok("choáng vì chuông lúc vừa nửa máu: tỉnh dậy vẫn gầm sang pha 2", b.phase == 2 and b.state == "roar", b.state)
	for id, cfg in B.LIST do ok("chỉ Kẻ Gác Chuông có chuông: " .. id, (cfg.CHUONG ~= nil) == (id == "KeGacChuong")) end
end

print(bad == 0 and "BOSS: 0 lỗi" or "BOSS: " .. bad .. " lỗi")
if bad > 0 then
	error("boss.spec có lỗi")
end
