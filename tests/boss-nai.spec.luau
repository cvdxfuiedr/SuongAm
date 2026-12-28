-- Chúa Nai Ba Bóng: luật của hai bóng (BossLogic, cfg.BONG). Độ khó ở boss-nai-1, 2, 3.
local L = require("../src/shared/BossLogic")
local B = require("../src/shared/BossConfig")
local N = require("../src/shared/NightConfig")
local C = B.get("ChuaNaiBaBong")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
local DT = 1 / 60
local function may(seed) local s = seed return function() s = (s * 1103515245 + 12345) % 2147483648; return s / 2147483648 end end
local function dist(a, b) return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2) end
-- đưa tới pha: đánh tụt máu rồi chạy qua tiếng gầm
local function toi(pha, n)
	local b, now, rand, evs = L.new(0, 0, 0, n, 0, C), 0, may(pha * 31 + n), {}
	local ps = {}
	for i = 1, n do ps[i] = { x = math.sin(i * 2) * 10, z = math.cos(i * 2) * 10 } end
	while b.phase < pha and now < 60 do
		now += DT
		if b.phase < pha and not b.roarDue then L.hurt(b, b.hp - b.maxHp * (C.PHASE_AT[b.phase] - 0.01), 0, now) end
		for _, e in L.step(b, ps, now, DT, rand) do table.insert(evs, e) end
	end
	return b, now, rand, ps, evs
end
local function chay(b, now, rand, ps, secs, fn)
	for _ = 1, secs / DT do
		now += DT
		local ev = L.step(b, ps, now, DT, rand)
		if fn then fn(now, ev) end
	end
	return now
end

do
	local b, now, rand, ps, evs = toi(1, 1)
	chay(b, now, rand, ps, 40, function(_, ev) for _, e in ev do table.insert(evs, e) end end)
	local la = 0
	for _, e in evs do la += (e.type == "phu" or e.type == "bong" or e.by or e.name == "BaLao" or e.name == "BongLao" or e.name == "BongGac") and 1 or 0 end
	check("pha 1: một mình, không bóng, không đòn ba con", #L.bodies(b) == 1 and la == 0, la)
end
do
	local b, now, rand, ps, evs = toi(2, 1)
	local e
	for _, v in evs do e = v.type == "bong" and v or e end
	check("sang pha 2: hai bóng bước ra, gửi đủ chỗ", e and #e.figs == 2 and #L.bodies(b) == 3)
	local phu, ai, gan, sai = 0, { [0] = 0, 0, 0 }, 99, 0
	local truoc = {}
	chay(b, now + 0, rand, ps, 90, function(t, ev)
		for _, v in ev do
			phu += v.type == "phu" and 1 or 0
			if v.type == "attack" then ai[v.by or 0] += 1 end
		end
		local o = b.actor or b
		for i, k in { b, b.clones[1], b.clones[2] } do
			if t > now + 4 and k ~= o and b.state ~= "charge" then gan = math.min(gan, dist(k, ps[1])) end
			if truoc[i] and dist(k, truoc[i]) > 1.5 then sai += 1 end
			truoc[i] = { x = k.x, z = k.z }
			if math.sqrt(k.x * k.x + k.z * k.z) > C.ARENA_RADIUS then sai += 1 end
		end
		b.poise = C.POISE
	end)
	check("đánh một mình, pha 2: không có đòn phụ", phu == 0, phu)
	check("ba con thay phiên ra đòn", ai[0] >= 4 and ai[1] >= 3 and ai[2] >= 3, ai[0] .. ", " .. ai[1] .. ", " .. ai[2])
	check("con đang chờ đứng vòng ngoài, không dính vào người", gan > 6, ("gần nhất %.1f"):format(gan))
	check("không con nào nhảy cóc hay ra khỏi sân", sai == 0, sai)
end
for _, n in { 2, 3 } do
	local b, now, rand, ps = toi(2, n)
	local phu, bao, cung, nhieu, trung, lech = 0, 99, {}, 0, 0, 0
	local cho = {}
	chay(b, now, rand, ps, 90, function(t, ev)
		for _, e in ev do
			if e.type == "phu" then
				phu += 1; bao = math.min(bao, e.hitAt - e.startAt); cung[e] = true; cho[e.by] = e
			elseif e.type == "strike" and e.phu then
				trung += 1
				local w = cho[e.by]
				if not w or w.x ~= e.x or w.yaw ~= e.yaw or math.abs(w.hitAt - e.t) > 1e-6 then lech += 1 end
			end
		end
		local k = 0
		for e in cung do if t > e.endAt then cung[e] = nil else k += 1 end end
		nhieu = math.max(nhieu, k)
		b.poise = C.POISE
	end)
	check(n .. " người: bóng có đánh phụ, báo trước đủ lâu", phu >= 8 and bao >= 0.9, phu .. " đòn, báo " .. bao)
	check(n .. " người: cùng lúc nhiều nhất " .. n - 1 .. " đòn phụ", nhieu == n - 1, nhieu)
	check(n .. " người: đòn phụ ra đúng chỗ, đúng hướng, đúng lúc đã báo", trung >= phu - 2 and lech == 0, lech)
end
do
	local b, now, rand, ps = toi(3, 1)
	local lan, sai, xa = 0, 0, 0
	local gio, chinh = {}, nil
	chay(b, now, rand, ps, 120, function(t, ev)
		for _, e in ev do
			if e.type == "attack" and e.name == "BaLao" then
				lan += 1; gio, chinh = { e.hitAt }, e
			elseif e.type == "phu" then
				if e.name ~= "BaLao" then sai += 1 end
				table.insert(gio, e.hitAt)
				if #gio == 3 then
					if gio[2] - gio[1] < 0.3 or gio[3] - gio[2] < 0.3 or gio[1] - chinh.startAt < 0.9 then sai += 1 end
				end
				-- vạch phải đi qua chỗ người
				local fx, fz = L.forward(e.yaw)
				xa = math.max(xa, math.abs((ps[1].x - e.x) * fz - (ps[1].z - e.z) * fx))
			end
		end
		b.poise = C.POISE
	end)
	check("pha 3: ba con cùng lao, con sau trễ hơn con trước", lan >= 3 and sai == 0, lan .. " lần")
	check("vạch lao nhắm đúng chỗ người đứng", xa < 0.5, xa)
end
do
	local b, now, rand, ps = toi(2, 2)
	check("chém bóng chỉ ăn một nửa, chém hình thật ăn đủ", L.chiu(b, b.clones[1]) == 0.5 and L.chiu(b, b) == 1 and L.chiu(b, nil) == 1)
	local hp = b.hp
	L.hurt(b, 100, 0, now, b.clones[2])
	check("bóng chung máu với hình thật", math.abs(hp - b.hp - 100) < 1e-6)
	now = chay(b, now, rand, ps, 20, function() b.poise = C.POISE end)
	while not (b.clones[1].giu or b.clones[2].giu) do now = chay(b, now, rand, ps, DT) end
	L.hurt(b, 1, 1e6, now)
	local la = 0
	now = chay(b, now, rand, ps, C.STAGGER - 0.1, function(_, ev) la += #ev end)
	check("phá thế: cả ba khựng, đòn đang giơ tắt hết", la == 0 and b.state == "stagger" and #L.bodies(b) == 3, la)
	now = chay(b, now, rand, ps, 10)
	L.calm(b)
	check("cả đội gục rồi có người dậy: vẫn đủ ba con", #L.bodies(b) == 3 and b.atk == nil and b.actor == nil)
	check("vào giữa trận: gửi chỗ hai bóng", L.splitEvent(b).type == "bong" and #L.splitEvent(b).figs == 2)
	local ev = L.hurt(b, 1e9, 0, now)
	check("hạ được: bóng tan theo", ev[#ev].type == "bossDead" and b.clones == nil and #L.step(b, ps, now + 1, DT, rand) == 0)
end
do -- luật chung: đòn nào, pha nào cũng báo trước ít nhất 0,5 giây; đòn nối cũng vậy
	local it, ten = 99, ""
	for pha = 1, 3 do
		local b = toi(pha, 1)
		for name, a in C.ATTACKS do
			for _, w in { L.windupOf(b, name), a.comboTo and L.windupOf(b, a.comboTo, a.comboWindup) or 99 } do
				if w < it then it, ten = w, name .. " pha " .. pha end
			end
		end
	end
	check("đòn nào cũng báo trước ít nhất 0,5 giây", it >= 0.5, it .. " " .. ten)
end
do
	local dung = true
	for i = 1, 20 do dung = dung and N.pick(3, i, "VuaSuong", 2) == "ChuaNaiBaBong" and N.pick(3, i) ~= "ChuaNaiBaBong" and N.pick(1, i, nil, 2) == N.pick(1, i) end
	check("đêm cuối Map 2 gặp Chúa Nai, Map 1 thì không", dung)
end
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
