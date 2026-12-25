local C = require("../src/shared/CombatConfig")
local L = require("../src/shared/CombatLogic")
local B = require("../src/shared/BossConfig")
local BL = require("../src/shared/BossLogic")
local T = require("../src/shared/TouchLayout")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
local function near(a, b) return math.abs(a - b) < 1e-6 end

-- nối đòn, thể lực
do
	local f = L.new(0)
	local a = L.start(f, "light", 1)
	check("đòn nhẹ 1", a and a.step == 1 and near(f.stamina, 90))
	local _, why = L.start(f, "light", 1.1)
	check("đang đánh thì không đánh chồng", why == "busy", why)
	local b = L.start(f, "light", 1.45)
	local c = L.start(f, "light", 1.9)
	check("chuỗi 3 đòn", b and b.step == 2 and c and c.step == 3 and c.move.damage == 30)
	local d = L.start(f, "light", 5)
	check("nghỉ lâu thì về đòn 1", d and d.step == 1)
	check("hủy đòn bằng né sau khi trúng", (L.start(f, "dodge", 5.25)) ~= nil)
end
do
	local f = L.new(0)
	local n, t = 0, 1
	while L.start(f, "dodge", t) do n += 1; t += 0.6 end
	check("né liên tục tối đa 5 lần rồi hụt hơi", n == 5, n)
	L.settle(f, t + 5)
	check("thể lực hồi đầy", f.stamina == C.STAMINA)
end
-- né
do
	local f = L.new(0)
	L.start(f, "dodge", 1)
	check("né trong khung bất tử", (L.takeHit(f, 90, 1.4, false)) == "dodge")
	check("hết khung bất tử thì trúng", (L.takeHit(f, 90, 1.41, false)) == "hit" and f.hp == 210)
	check("vừa trúng thì chưa trúng tiếp ngay", (L.takeHit(f, 90, 1.6, false)) == "invuln")
end
-- đỡ
do
	local f = L.new(0)
	L.guardDown(f, 1)
	check("đỡ chuẩn trong 0,2 giây", (L.takeHit(f, 90, 1.19, true)) == "parry" and f.hp == 300)
	local r, d = L.takeHit(f, 90, 1.5, true)
	check("đỡ thường giảm 70%", r == "block" and d == 27, d)
	check("đỡ sai hướng vẫn trúng", (L.takeHit(f, 90, 1.7, false)) == "hit")
	local g = L.new(0)
	L.guardDown(g, 1); L.guardUp(g, 1.05); L.guardDown(g, 1.2)
	check("bấm đỡ liên tục không ăn đỡ chuẩn", (L.takeHit(g, 90, 1.3, true)) == "block")
	local h = L.new(0)
	h.stamina = 5; h.restUntil = 99
	L.guardDown(h, 1)
	check("hết thể lực thì vỡ thế đỡ", (L.takeHit(h, 90, 1.6, true)) == "guardbreak" and h.stunUntil > 2.7)
	local k = L.new(0)
	L.guardDown(k, 1); L.guardUp(k, 1.1)
	check("thả đỡ trước đòn thì trúng", (L.takeHit(k, 90, 1.15, true)) == "hit")
end
-- bình máu
do
	local f = L.new(0)
	check("máu đầy không uống", select(2, L.start(f, "heal", 1)) == "full")
	f.hp = 100
	L.start(f, "heal", 1)
	check("uống xong mới hồi", not L.tickHeal(f, 1.9) and L.tickHeal(f, 2.0) and f.hp == 250 and not L.tickHeal(f, 2.1))
	f.hp = 100
	L.start(f, "heal", 3)
	L.takeHit(f, 60, 3.5, false)
	check("bị đánh giữa chừng thì mất bình, không hồi", not L.tickHeal(f, 4.1) and f.hp == 40 and f.flasks == 1)
end
check("chết khi hết máu", (function() local f = L.new(0); f.hp = 50; return (L.takeHit(f, 90, 1, false)) == "dead" and f.dead end)())
check("giờ gửi lên bị kẹp", L.clampTime(5, 10) == 10 - C.MAX_REWIND and L.clampTime(11, 10) == 10 and L.clampTime("x", 10) == 10 and L.clampTime(0 / 0, 10) == 10)

-- đòn chấm theo đúng lúc chạm người, kể cả khi server khựng
do
	local ring = { name = "DamChan", t = 10, x = 0, z = 0, yaw = 0 }
	local r, t = BL.testStrike(ring, 10.9, 0, 8, false)
	check("sóng đất: xét trễ vẫn tính đúng lúc sóng tới", r == "hit" and near(t, 10 + 8 / B.ATTACKS.DamChan.speed))
	-- bấm né 0,2 giây trước khi sóng tới, chạy lùi 14 stud trong 0,45 giây
	local function roll(useFrom)
		local start = 10 + 8 / B.ATTACKS.DamChan.speed - 0.2
		local prev
		for i = 0, 200 do
			local now = 10 + i / 60
			local run = math.clamp((now - start) / 0.45, 0, 1) * C.DODGE.distance
			local on = now >= start and now <= start + C.DODGE.iframe
			local a, hitT = BL.testStrike(ring, now, 0, 8 + run, false, prev, useFrom and on and 0 or nil, useFrom and on and 8 or nil)
			prev = now
			if a == "hit" then return hitT >= start and hitT <= start + C.DODGE.iframe end
			if a == "miss" then return true end
		end
		return false
	end
	check("né lùi khỏi sóng đất: thoát", roll(true) and not roll(false))
	local fx, fz = BL.forward(0)
	local lane = { name = "LaoVai", t = 10, x = 0, z = 0, yaw = 0 }
	local a = BL.testStrike(lane, 10.4, fx * 12, fz * 12, false)
	local b, bt = BL.testStrike(lane, 10.4, fx * 12, fz * 12, false, 10.05)
	check("đòn lao: server khựng không bị nhảy cóc qua người", a ~= "hit" and b == "hit" and near(bt, 10 + 8 / B.ATTACKS.LaoVai.speed), a .. " " .. b .. " " .. bt)
end
check("khoảng chờ độ trễ nằm trong giới hạn", L.grace(0) == C.MIN_GRACE and L.grace(1) == C.MAX_REWIND and near(L.grace(0.07), 0.13))

-- hình học đòn boss (boss ở gốc, nhìn -Z)
local function S(name) return { name = name, t = 0, x = 0, z = 0, yaw = 0 } end
check("bổ chùy trúng trước mặt", BL.testStrike(S("BoChuy"), 0, 0, -9, false) == "hit")
check("bổ chùy né ngang được", BL.testStrike(S("BoChuy"), 0, 8, -6, false) == "miss")
check("quét trúng bên hông", BL.testStrike(S("QuetVong"), 0, 8, 0, false) == "hit")
check("quét hở sau lưng", BL.testStrike(S("QuetVong"), 0, 0, 8, false) == "miss")
check("sóng đất chưa tới", BL.testStrike(S("DamChan"), 0.2, 0, 15, false) == "wait")
check("sóng đất tới nơi", BL.testStrike(S("DamChan"), 0.51, 0, 15, false) == "hit")
check("nhảy qua sóng đất", BL.testStrike(S("DamChan"), 0.51, 0, 15, true) == "jump")
check("ngoài tầm sóng đất", BL.testStrike(S("DamChan"), 1.2, 0, 40, false) == "miss")
check("lao trúng giữa đường", BL.testStrike(S("LaoVai"), 0.25, 0, -14, false) == "hit")
check("lao né sang bên", BL.testStrike(S("LaoVai"), 0.25, 6, -14, false) == "wait" and BL.testStrike(S("LaoVai"), 0.7, 6, -14, false) == "miss")
for name, a in B.ATTACKS do
	check("báo trước >= " .. B.MIN_WINDUP .. " cả pha 2: " .. name, BL.windupOf({ phase = 2 }, name, false) >= B.MIN_WINDUP and a.damage < C.HP)
end

-- phá thế
do
	local b = BL.new(0, 0, 0, 1, 0)
	b.state = "chase"
	local got
	for i = 1, 7 do for _, e in BL.hurt(b, 1, 15, i) do got = e.type end end
	check("7 đòn nặng thì choáng", got == "stagger" and b.state == "stagger")
	BL.step(b, { { x = 0, z = -9 } }, 7 + B.STAGGER, 0.016, math.random)
	check("hết choáng thì đầy điểm trụ", b.poise == B.POISE and b.state ~= "stagger")
end

-- mô phỏng cả trận: người chơi né đúng với xác suất skill, đánh lúc boss hở
local function sim(seed, skill)
	local s = seed
	local function rand() s = (s * 1103515245 + 12345) % 2147483648; return s / 2147483648 end
	local f, b, now, dt = L.new(0), BL.new(0, 0, 0, 1, 0), 0, 1 / 60
	local px, pz, strikes, dodgePlan = 0, 12, {}, nil
	while now < 900 do
		now += dt
		for _, e in BL.step(b, { { x = px, z = pz } }, now, dt, rand) do
			if e.type == "strike" then table.insert(strikes, e)
			elseif e.type == "attack" then
				local ring = B.ATTACKS[e.name].shape == "ring"
				local d = math.sqrt((px - b.x) ^ 2 + (pz - b.z) ^ 2)
				dodgePlan = e.hitAt + (ring and d / B.ATTACKS[e.name].speed or 0) - (rand() < skill and 0.15 or 0.7)
			end
		end
		-- nhớ nút bấm sớm như client: bấm hụt vì đang vung đòn thì thử lại trong C.BUFFER giây
		if dodgePlan and now >= dodgePlan and (L.start(f, "dodge", now) or now > dodgePlan + C.BUFFER) then dodgePlan = nil end
		for i = #strikes, 1, -1 do
			local r = BL.testStrike(strikes[i], now, px, pz, false)
			if r ~= "wait" then
				if r == "hit" then L.takeHit(f, B.ATTACKS[strikes[i].name].damage, now, true) end
				table.remove(strikes, i)
			end
		end
		if f.dead then return "thua", now, b.hp / b.maxHp end
		local dx, dz = b.x - px, b.z - pz
		local d = math.sqrt(dx * dx + dz * dz)
		if d > 7.5 then px += dx / d * C.WALK_SPEED * dt; pz += dz / d * C.WALK_SPEED * dt end
		L.tickHeal(f, now)
		local open = b.state == "recover" or b.state == "stagger" or b.state == "roar"
		if open and f.hp < 130 and f.flasks > 0 then L.start(f, "heal", now)
		elseif d < 9 and b.state == "stagger" and not b.finished then if L.start(f, "finish", now) then b.finished = true end
		elseif d < 9 and f.stamina > 35 and (open or (b.state == "chase" and rand() < 0.05)) then L.start(f, "light", now) end
		local a = f.act
		if a and a.move.damage and not a.done and now >= a.hitAt then
			a.done = true
			for _, e in BL.hurt(b, a.move.damage, a.move.poise, now) do if e.type == "bossDead" then return "thắng", now, 0 end end
		end
	end
	return "hết giờ", now, b.hp / b.maxHp
end
local function rate(skill)
	local win, tsum = 0, 0
	for i = 1, 200 do local r, t = sim(i * 7919, skill); if r == "thắng" then win += 1; tsum += t end end
	return win / 200, win > 0 and tsum / win or 0
end
for _, sk in { 0.3, 0.6, 0.8, 0.95 } do
	local w, t = rate(sk)
	print(("SIM né đúng %d%%: thắng %.0f%%, trận thắng dài %.0f giây"):format(sk * 100, w * 100, t))
end
do
	local w, t = rate(0.95)
	check("người chơi giỏi thắng đa số", w > 0.7, w)
	check("trận dài 100-220 giây", t >= 100 and t <= 220, t)
	check("bấm bừa thì thua", (rate(0.1)) < 0.1)
end

-- nút cảm ứng
for _, z in { { 667, 375 }, { 740, 360 }, { 812, 375 }, { 844, 390 }, { 1024, 768 } } do
	local w, h = z[1], z[2] - 58
	local lay, j = T.layout(w, h)
	local list, ok, why = { { "Nhảy", j } }, true, ""
	for n, r in lay do table.insert(list, { n, r }) end
	for i, a in list do
		local r = a[2]
		if r.size < T.MIN or r.x - r.size / 2 < w * 0.45 or r.x + r.size / 2 > w or r.y - r.size / 2 < 60 or r.y + r.size / 2 > h then ok = false; why ..= a[1] .. " lệch; " end
		for k = i + 1, #list do
			local q = list[k][2]
			if math.sqrt((r.x - q.x) ^ 2 + (r.y - q.y) ^ 2) < (r.size + q.size) / 2 + 4 then ok = false; why ..= a[1] .. "/" .. list[k][1] .. " đè; " end
		end
	end
	check(("nút điện thoại %dx%d"):format(z[1], z[2]), ok, why)
end
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
