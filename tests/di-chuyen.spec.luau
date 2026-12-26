-- Chống hack di chuyển (DiChuyenLogic): mô phỏng 1 máy người chơi + mạng trễ, giật, dồn gói + server kiểm mỗi 0,1 giây.
-- Kịch bản bình thường phải không bị kéo lần nào, kịch bản hack phải bị bắt.
local C = require("../src/shared/CombatConfig")
local L = require("../src/shared/CombatLogic")
local M = require("../src/shared/DiChuyenLogic")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
local seed = 7
local function rand()
	seed = seed * 16807 % 2147483647
	return (seed - 1) / 2147483646
end
local function among(a, b) return a + (b - a) * rand() end

-- ===== thế giới: sàn theo hàm floor(x, z), tường là các hộp { x1, z1, x2, z2, cao } =====
local STEP, CLIENT = 1 / 60, 1 / 60
local function flatFloor() return 0 end
local function segBox(ax, ay, az, bx, by, bz, w)
	local t0, t1 = 0, 1
	for _, k in { { ax, bx, w[1], w[3] }, { ay, by, -50, w[5] }, { az, bz, w[2], w[4] } } do
		local d = k[2] - k[1]
		if math.abs(d) < 1e-9 then
			if k[1] < k[3] or k[1] > k[4] then return false end
		else
			local a, b = (k[3] - k[1]) / d, (k[4] - k[1]) / d
			if a > b then a, b = b, a end
			t0, t1 = math.max(t0, a), math.min(t1, b)
			if t0 > t1 then return false end
		end
	end
	return t0 > 0 -- tia bắt đầu từ trong khối thì không trúng khối đó, như Raycast của Roblox
end

local NETS = {
	{ name = "mạng tốt", rtt = 0.04, jit = 0.01, stall = 0, gap = 0 },
	{ name = "trễ 150 ms", rtt = 0.15, jit = 0.04, stall = 0.05, gap = 0.2 },
	{ name = "trễ 300 ms, giật", rtt = 0.3, jit = 0.08, stall = 0.15, gap = 0.45 }, -- mỗi giây 15% khựng tới 0,45 giây rồi dồn gói
	{ name = "trễ 300 ms, giật nặng", rtt = 0.3, jit = 0.15, stall = 0.35, gap = 0.6 },
}

-- chạy 1 kịch bản. s = { secs, floor, walls, think(c, now, api): đặt c.vx, c.vz, c.jump..., server(S, now, api), speed (chỉ số chân nhanh), smooth }
local function play(s, net, secs)
	local floor, walls = s.floor or flatFloor, s.walls or {}
	local mods = table.clone(C.MODS)
	mods.speed = s.speed or 1
	local c = { x = s.x or 0, y = 3 + floor(s.x or 0, s.z or 0), z = s.z or 0, vx = 0, vy = 0, vz = 0, f = L.new(0, mods), ground = true, fighting = false }
	local S = { x = c.x, y = c.y, z = c.z, f = L.new(0, mods), fighting = false, crawl = false }
	local r = M.new(0, c.x, c.y, c.z)
	local up, down = {}, {} -- hàng đợi theo thứ tự: { at, fn }
	local holdTill, lastUp, lastDown = 0, 0, 0
	local pulls, whys, first, moved = 0, {}, nil, 0
	local now, nextCheck, nextPos = 0, 0, 0
	local newest = nil
	local function delay_() return net.rtt / 2 + rand() * net.jit end
	local api = {}
	function api.up(fn) -- client -> server, đúng thứ tự, khựng thì dồn
		lastUp = math.max(lastUp, now + delay_(), holdTill)
		table.insert(up, { lastUp, fn })
	end
	function api.down(fn)
		lastDown = math.max(lastDown, now + delay_(), holdTill)
		table.insert(down, { lastDown, fn })
	end
	function api.act(kind) -- bấm nút: client chạy luật trước, server chạy lại
		local t = now
		local a = L.start(c.f, kind, t)
		if not a then return nil end
		api.up(function() if L.start(S.f, kind, L.clampTime(t, now)) then S.want = false end end)
		return a
	end
	function api.guard(on)
		local t = now
		if on then
			if not L.guardDown(c.f, t) then return end -- như Main.client: máy mình không cho thì không gửi
		else
			L.guardUp(c.f, t)
		end
		api.up(function()
			if on then L.guardDown(S.f, L.clampTime(t, now)) else L.guardUp(S.f, L.clampTime(t, now)) end
		end)
	end
	function api.sprint(on)
		local t = now
		L.setSprint(c.f, on, t)
		api.up(function() S.want = on L.setSprint(S.f, on, L.clampTime(t, now)) end)
	end
	function api.stun(secs_) -- trúng đòn: server biết trước, client biết sau
		local till = now + secs_
		S.f.stunUntil, S.f.act, S.f.guard = till, nil, false
		api.down(function() c.f.stunUntil, c.f.act, c.f.guard = math.max(till, now + 0.1), nil, false c.dash = nil end)
	end
	function api.fight(on)
		S.fighting = on
		api.down(function() c.fighting = on end)
	end
	function api.dead(on)
		S.f.dead, S.crawl, S.f.act, S.f.guard = on, on, nil, false
		api.down(function() c.f.dead, c.f.act, c.f.guard, c.dash = on, nil, false, nil end)
	end
	function api.warp(x, z, pull) -- server dời người
		local y = 3 + floor(x, z) + (pull and 0 or 0.2)
		if not pull then
			M.move(r, now, S.x, S.y, S.z, x, y, z)
		end
		S.x, S.y, S.z = x, y, z
		newest = nil
		api.down(function()
			if c.stubborn then return end
			c.x, c.y, c.z, c.vy, c.dash = x, y, z, 0, nil
		end)
	end
	local function clear(ax, ay, az, bx, by, bz)
		for _, w in walls do
			if segBox(ax, ay, az, bx, by, bz, w) then return false end
		end
		return true
	end
	local function inWall(x, y, z)
		for _, w in walls do
			if x > w[1] - 1 and x < w[3] + 1 and z > w[2] - 1 and z < w[4] + 1 and y - 3 < w[5] then return true end
		end
		return false
	end
	local still, asked, doubt, wronged, lastX, lastZ = 0, 0, 0, 0, nil, nil
	while now < secs do
		now += STEP
		if rand() < net.stall * STEP then holdTill = math.max(holdTill, now + net.gap * among(0.4, 1)) end
		while down[1] and down[1][1] <= now do table.remove(down, 1)[2]() end
		-- máy người chơi
		L.settle(c.f, now)
		s.think(c, now, api)
		if not c.cheat then
			local a = c.f.act
			local busy = a and now < a.freeAt
			local run = c.f.sprint or not c.fighting
			local sp = (run and C.RUN_SPEED or C.WALK_SPEED) * mods.speed
			if c.f.dead then sp = 4 elseif now < c.f.stunUntil then sp = 0 elseif busy then sp = a.kind == "heal" and 6 or 4 elseif c.f.guard then sp = 8 end
			local m = math.sqrt(c.vx ^ 2 + c.vz ^ 2)
			local vx, vz = m > 0 and c.vx / m * sp or 0, m > 0 and c.vz / m * sp or 0
			if c.dash and now < c.dash.till then vx, vz = c.dash.x, c.dash.z else c.dash = nil end
			if c.push then vx += c.push[1] vz += c.push[2] end
			local nx, nz = c.x + vx * STEP, c.z + vz * STEP
			if not inWall(nx, c.y, c.z) then c.x = nx end
			if not inWall(c.x, c.y, nz) then c.z = nz end
			if c.jump and c.ground then c.vy, c.ground = 53, false end
			c.jump = false
			c.vy -= 196.2 * STEP
			c.y += c.vy * STEP
			local g = 3 + floor(c.x, c.z)
			if c.y <= g or (c.ground and c.y - g < 1.2) then c.y, c.vy, c.ground = g, 0, true else c.ground = false end
		end
		if now >= nextPos then -- gói vị trí 30 lần / giây, rớt thì mất luôn
			nextPos = now + 1 / 30
			local x, y, z = c.x, c.y, c.z
			if rand() > 0.03 then api.up(function() newest = { x, y, z } if not s.smooth then S.x, S.y, S.z = x, y, z end end) end
		end
		-- server
		while up[1] and up[1][1] <= now do table.remove(up, 1)[2]() end
		if s.smooth and newest then -- máy chủ trượt dần tới gói mới nhất
			local k = math.min(1, STEP / 0.05)
			S.x += (newest[1] - S.x) * k S.y += (newest[2] - S.y) * k S.z += (newest[3] - S.z) * k
		end
		L.settle(S.f, now)
		if s.server then s.server(S, now, api, c) end
		if now >= nextCheck then
			nextCheck = now + M.EVERY
			if S.want and not S.f.sprint then L.setSprint(S.f, true, now) end -- như Fight.step
			local g = 3 + floor(S.x, S.z)
			local gap = S.y - g
			local ground = gap < 1.4 and "dat" or gap < M.JUMP and "gan" or nil
			for _, w in walls do -- đứng trên nóc tường
				if S.x > w[1] - 0.5 and S.x < w[3] + 0.5 and S.z > w[2] - 0.5 and S.z < w[4] + 0.5 and math.abs(S.y - 3 - w[5]) < 1.4 then ground = "dat" end
			end
			local why = M.step(r, now, S.x, S.y, S.z, { cap = M.cap(S, now), push = S.push or 0, late = net.rtt, ground = ground, gap = gap, clear = clear })
			if not why and not r.move then -- lúc này mà bấm rương, rèn, mua thì server có nhận không
				still = lastX and math.abs(S.x - lastX) + math.abs(S.z - lastZ) < 0.05 and still + M.EVERY or 0
				asked += 1
				if not M.trusted(r, S.x, S.z) then
					doubt += 1
					if still >= 0.6 then wronged += 1 end
				end
			end
			lastX, lastZ = S.x, S.z
			if why then
				pulls += 1
				whys[why] = (whys[why] or 0) + 1
				first = first or now
				local ox, oy, oz = S.x, S.y, S.z
				M.move(r, now, ox, oy, oz, r.sx, r.sy, r.sz, true)
				api.warp(r.x, r.z, true)
			end
		end
	end
	return { asked = asked, doubt = doubt, wronged = wronged, pulls = pulls, whys = whys, first = first, x = S.x, y = S.y, z = S.z, r = r, moved = moved }
end

local function show(whys)
	local out = {}
	for k, v in whys do table.insert(out, k .. " x" .. v) end
	return table.concat(out, ", ")
end

-- ===== kịch bản bình thường =====
local function wander(c, now)
	if now >= (c.turnAt or 0) then
		c.turnAt = now + among(0.2, 2.5)
		local a = rand() * 2 * math.pi
		c.vx, c.vz = math.cos(a), math.sin(a)
		if rand() < 0.15 then c.vx, c.vz = 0, 0 end
	end
end
local function dodge(c, now, api)
	local a = api.act("dodge")
	if a then
		local m = math.max(0.01, math.sqrt(c.vx ^ 2 + c.vz ^ 2))
		c.dash = { x = c.vx / m * 14 / 0.45, z = c.vz / m * 14 / 0.45, till = now + 0.45 + STEP }
	end
end
local HILL = function(x, z) return 6 * math.sin(x / 9) + 4 * math.sin(z / 7) end -- dốc tới khoảng 45 độ
local PIT = function(x) return x % 60 < 30 and 0 or -45 end
local ROOMS = {}
for i = -4, 4 do
	table.insert(ROOMS, { i * 24, -8, i * 24 + 2, 8, 14 }) -- vách ngăn mỏng, phải đi vòng đầu
	table.insert(ROOMS, { i * 24 + 10, 14, i * 24 + 16, 40, 14 })
end
local NORMAL = {
	{ name = "chạy thẳng", think = function(c) c.vx, c.vz = 1, 0 end },
	{ name = "đứng im rồi chạy, đổi hướng liên tục", think = wander },
	{ name = "chân nhanh nhất (+20%), vừa chạy vừa nhảy", speed = 1.2, think = function(c, now) wander(c, now) c.jump = rand() < 0.05 end },
	{ name = "đang đánh: đi, né liên tục, giữ chạy, đỡ, uống bình, vung nhích tới", server = function(S, now, api, c)
		if now < 0.1 then api.fight(true) end
		if S.f.hp > 5 then S.f.hp, c.f.hp = 100, 100 end
	end, think = function(c, now, api)
		wander(c, now)
		if now < (c.next or 0) then return end
		c.next = now + among(0.05, 0.7)
		local k = rand()
		if c.f.guard then api.guard(false) end
		if k < 0.35 then dodge(c, now, api)
		elseif k < 0.55 then
			local a = api.act(rand() < 0.5 and "light" or "heavy")
			if a then c.dash = { x = c.vx * 18, z = c.vz * 18, till = a.hitAt } end
		elseif k < 0.65 then api.guard(true)
		elseif k < 0.7 then c.f.flasks, api.F = 3, 1 api.act("heal")
		elseif k < 0.9 then api.sprint(true) c.next = now + among(0.5, 3) end
	end },
	{ name = "trúng đòn choáng liên tục lúc đang chạy", think = wander, server = function(_, now, api)
		if rand() < STEP * 0.8 then api.stun(rand() < 0.3 and 1.2 or 0.35) end
	end },
	{ name = "đổi qua lại giữa giao tranh và chạy tự do", think = wander, server = function(S, now, api)
		if rand() < STEP * 0.7 then api.fight(not S.fighting) end
	end },
	{ name = "gục lúc đang chạy, bò, được cứu dậy", think = wander, server = function(S, now, api)
		if rand() < STEP * 0.4 then api.dead(not S.f.dead) end
	end },
	{ name = "boss đẩy ra", server = function(S, now, api, c)
		if now < 0.1 then api.fight(true) end
		if now >= (S.pushAt or 1) then S.pushAt, S.pushTill = now + 1.5, now + 0.25 c.push = { among(-24, 24) * 0.7, among(-24, 24) * 0.7 } end
		if now > (S.pushTill or 0) then c.push = nil end
		S.push = now < (S.pushTill or 0) + 0.5 and M.PUSH or 0
	end, think = wander },
	{ name = "chạy, nhảy trên đồi dốc", floor = HILL, think = function(c, now) wander(c, now) c.jump = rand() < 0.03 end },
	{ name = "rơi vực 45 stud", floor = PIT, think = function(c)
		c.vx, c.vz = 1, 0
		if c.x % 60 > 58.5 then c.x += 3 c.y = 3 end -- tới vách đối diện thì cho lên lại (bước nhỏ, trong quỹ)
	end, once = true },
	{ name = "chạy sát góc tường, lách cửa", walls = ROOMS, x = -90, z = 11, think = function(c, now)
		wander(c, now)
		if rand() < 0.02 then c.vx, c.vz = 1, c.z > 11 and -0.4 or 0.4 end
	end },
	{ name = "server dời đi xa liên tục (cổng, đổi chặng, hồi sinh, rơi khỏi map)", think = wander, server = function(S, now, api)
		if now >= (S.warpAt or 1) then S.warpAt = now + among(0.4, 4) api.warp(among(-400, 400), among(-400, 400)) end
	end },
	{ name = "server dời đi một khúc ngắn", think = wander, server = function(S, now, api)
		if now >= (S.warpAt or 1) then S.warpAt = now + among(0.4, 4) api.warp(S.x + among(-15, 15), S.z + among(-15, 15)) end
	end },
}
local SECS = 240
for _, net in NETS do
	local total, bad = 0, {}
	local asked, doubt, wronged = 0, 0, 0
	for _, s in NORMAL do
		for _, smooth in { false, true } do
			s.smooth = smooth
			local secs = s.once and 1.9 or SECS -- vực: chỉ xét một lần rơi
			local out = play(s, net, secs)
			total += out.pulls
			asked, doubt, wronged = asked + out.asked, doubt + out.doubt, wronged + out.wronged
			if out.pulls > 0 then table.insert(bad, ("%s%s: %s"):format(s.name, smooth and " (trượt)" or "", show(out.whys))) end
		end
	end
	check(("%s: %d kịch bản bình thường x %d phút, không kéo oan lần nào"):format(net.name, #NORMAL * 2, SECS / 60), total == 0, total == 0 and nil or total .. " lần: " .. table.concat(bad, "; "))
	check(net.name .. ": đứng yên 0,6 giây là lệnh cần đứng gần luôn được nhận", wronged == 0, ("%d lần oan. Tính cả lúc đang chạy: %.2f%% số lúc bị từ chối"):format(wronged, doubt / asked * 100))
end

-- ===== kịch bản hack =====
local WALL = { { 20, -400, 23, 400, 40 } }
local function cheat(fn) return function(c, now, api) c.cheat = true fn(c, now, api) end end
local HACKS = {
	{ name = "nhảy cóc 100 stud", within = 0.8, think = cheat(function(c, now) if now > 2 and not c.done then c.done = true c.x += 100 end end) },
	{ name = "nhảy cóc 40 stud", within = 0.8, think = cheat(function(c, now) if now > 2 and not c.done then c.done = true c.x += 40 end end) },
	{ name = "nhảy cóc 15 stud mỗi 0,3 giây", within = 2.5, think = cheat(function(c, now) if now > 2 and now >= (c.next or 0) then c.next = now + 0.3 c.x += 15 end end) },
	{ name = "chạy nhanh gấp rưỡi", within = 3, think = cheat(function(c, now) if now > 2 then c.x += 42 * STEP end end) },
	{ name = "chạy nhanh gấp 3", within = 1.2, think = cheat(function(c, now) if now > 2 then c.x += 84 * STEP end end) },
	{ name = "đang đánh mà chạy miễn phí (không báo server)", within = 4, think = cheat(function(c, now) if now > 2 then c.x += 28 * STEP end end), server = function(S) S.fighting = true end },
	{ name = "đang giơ đỡ mà vẫn chạy", within = 3, think = cheat(function(c, now) if now > 2 then c.x += 28 * STEP end end), server = function(S) S.f.guard = true end },
	{ name = "gục mà chạy như thường", within = 3, think = cheat(function(c, now) if now > 2 then c.x += 18 * STEP end end), server = function(S) S.f.dead, S.crawl = true, true end },
	{ name = "bay đứng yên trên không", within = 2.6, think = cheat(function(c, now) if now > 2 then c.y = 11 end end) },
	{ name = "bay lên cao", within = 1.5, think = cheat(function(c, now) if now > 2 then c.y += 30 * STEP end end) },
	{ name = "bay ngang tốc độ chạy", within = 2.6, think = cheat(function(c, now) if now > 2 then c.y = 9 c.x += 26 * STEP end end) },
	{ name = "đi xuyên tường", within = 3, walls = WALL, think = cheat(function(c, now) if now > 2 then c.x += 18 * STEP end end) },
	{ name = "server dời mà không chịu đi", within = 2.2, think = cheat(function(c) c.stubborn = true end), server = function(S, now, api) if now > 2 and not S.done then S.done = true api.warp(200, 0) end end },
	{ name = "vị trí NaN", within = 0.8, think = cheat(function(c, now) if now > 2 then c.x = 0 / 0 end end) },
	{ name = "vị trí vô cực", within = 0.8, think = cheat(function(c, now) if now > 2 then c.z = math.huge end end) },
}
for _, s in HACKS do
	local got, slow, runs, why = 0, 0, 0, {}
	for _, net in NETS do
		for _ = 1, 10 do
			runs += 1
			local out = play(s, net, 2 + s.within + net.rtt * 2 + net.gap)
			if out.first and out.first > 2 then
				got += 1
				slow = math.max(slow, out.first - 2)
			end
			for k, v in out.whys do why[k] = (why[k] or 0) + v end
		end
	end
	check("bắt được: " .. s.name, got == runs, ("%d/%d, chậm nhất %.1f giây (%s)"):format(got, runs, slow, show(why)))
end
-- kéo về rồi thì hacker đi được bao xa
do
	local out = play({ think = cheat(function(c) c.x += 84 * STEP end) }, NETS[2], 30)
	check("chạy gấp 3 suốt 30 giây: không đi xa hơn người chạy thường", out.x < 28 * 30, ("%.0f stud, người thường %d"):format(out.x, 28 * 30))
	out = play({ walls = WALL, think = cheat(function(c) c.x += 28 * STEP end) }, NETS[2], 30)
	check("xuyên tường suốt 30 giây: vẫn ở bên này", out.r.sx < 20, ("%.0f"):format(out.r.sx))
end

-- ===== luật lẻ =====
do
	local r = M.new(0, 0, 3, 0)
	local i = { cap = 28, late = 0.05, ground = "dat", clear = function() return true end }
	check("số bậy thì báo 'so'", M.step(r, 0.1, 0 / 0, 3, 0, i) == "so" and M.step(r, 0.2, 1e9, 3, 0, i) == "so")
	check("server khựng 3 giây, người chạy đúng tốc độ: không sao", M.step(r, 3.1, 28 * 3, 3, 0, i) == nil)
	M.move(r, 4, r.x, 3, 0, 500, 3, 0)
	check("vừa dời: đứng chỗ cũ chưa đáng tin, chỗ mới thì tin", not M.trusted(r, 84, 0) and M.trusted(r, 500, 0))
	check("vừa dời: gói cũ tới muộn không bị tính là hack", M.step(r, 4.1, 86, 3, 0, i) == nil and M.step(r, 4.2, 501, 3, 0, i) == nil)
	check("vừa dời mà nhảy sang chỗ thứ ba thì tính", M.step(r, 4.3, 300, 3, 200, i) == nil and M.step(r, 4.4, 300, 3, 200, i) == "dich")
	-- đúng vết đo trong Studio: nhảy cóc tới lò cách 43 stud, engine trượt dần 43 -> 36 -> 16, lệnh rèn tới lúc còn 16
	r = M.new(0, 43, 3, 0)
	for k = 1, 10 do M.step(r, k * 0.1, 43, 3, 0, i) end
	check("đang trượt dở tới chỗ hack: chưa bị kéo nhưng không tin lệnh", M.step(r, 1.1, 36, 3, 0, i) == nil and M.trusted(r, 36, 0) and M.step(r, 1.2, 16, 3, 0, i) == nil and not M.trusted(r, 16, 0))
	for k = 1, 6 do M.step(r, 1.2 + k * 0.1, 16, 3, 0, i) end
	check("đứng yên 0,6 giây thì tin lại", M.trusted(r, 16, 0))
	r = M.new(0, 0, 3, 0)
	local all = true
	for k = 1, 30 do M.step(r, k * 0.1, 2.8 * k, 3, 0, i) all = all and M.trusted(r, 2.8 * k, 0) end
	M.step(r, 3.5, 2.8 * 35, 3, 0, i)
	check("chạy hết tốc độ, khựng nửa giây rồi dồn gói: bấm được ngay", all and M.trusted(r, 98, 0))
	local f = L.new(0)
	check("tốc độ: chạy, đi lúc đánh, bò, choáng, né", M.cap({ f = f }, 1) == 28 and M.cap({ f = f, fighting = true }, 1) == 18)
	f.sprint = true
	check("giữ nút né: trong giao tranh 28, ngoài giao tranh chạy bứt 40", M.cap({ f = f, fighting = true }, 1) == 28 and M.cap({ f = f }, 1) == 40)
	f.sprint = false
	f.dead = true
	check("gục: bò được, chết hẳn thì không", M.cap({ f = f, crawl = true }, 1) == 4 and M.cap({ f = f }, 1) == 2)
end
-- ===== map lớn: cột gió, dây gió, trèo gờ =====
do
	local open = function() return true end
	local run = { cap = 28, late = 0.1, ground = "dat", clear = open }
	local air = { cap = 28, late = 0.1, ground = nil, clear = open }
	-- bay đúng đường client bay (client/DiChuyenMap): lên up trong rise giây, rồi rơi chậm và lượn ngang. lag = gói tới muộn
	local function wind(grant: boolean, speed: number, lag: number, high: number?): (string?, number)
		local r = M.new(0, 0, 3, 0)
		for k = 1, 5 do M.step(r, k * 0.1, 0, 3, 0, run) end
		local x, last = 0, 0.5
		for k = 6, 60 do
			local t = k * 0.1
			if grant and k == 6 then M.grant(r, t, { kind = "gio", y = 3 }) end
			local s = math.max(0, t - 0.5 - lag)
			local y = s <= M.GIO.rise and 3 + M.GIO.up * s or 3 + M.GIO.up * M.GIO.rise - (s - M.GIO.rise) * M.GIO.fall
			y = high and math.max(y, math.min(high, 3 + M.GIO.up * s)) or y
			if s > 0 then x += speed * (t - last) end
			last = t
			local why = M.step(r, t, x, math.max(3, y), 0, y <= 3 and run or air)
			if why then return why, t end
			if y <= 3 then break end
		end
		return nil, x
	end
	for _, lag in { 0, 0.1, 0.3 } do
		local why, x = wind(true, M.GIO.speed, lag)
		check("cột gió, gói muộn " .. lag, why == nil, why or ("lượn %.0f stud"):format(x))
	end
	check("bay lên mà không có cột gió: bị kéo", (wind(false, 0, 0)) == "bay")
	check("có gió mà lượn nhanh gấp đôi: bị kéo", (wind(true, M.GIO.speed * 2.2, 0)) ~= nil)
	check("có gió rồi treo mãi trên cao: bị kéo", (wind(true, 20, 0, 60)) == "bay")

	local a, b = { x = 0, z = 0 }, { x = 600, z = 300 }
	local function ride(grant: boolean, fast: number, lag: number, side: number): string?
		local r = M.new(0, 0, 3, 0)
		M.step(r, 0.1, 0, 3, 0, run)
		if grant then M.grant(r, 0.2, { kind = "day", ax = a.x, az = a.z, bx = b.x, bz = b.z, y = 3 }) end
		for k = 2, 140 do
			local t = k * 0.1
			local x, y, z, done = M.ride(a, b, math.max(0, t - 0.2 - lag) * fast)
			local why = M.step(r, t, x, done and 3 or y + 3, z + side * math.min(1, k / 10), done and run or air)
			if why then return why end
		end
		return nil
	end
	for _, lag in { 0, 0.15, 0.3 } do check("dây gió, gói muộn " .. lag, ride(true, 1, lag, 0) == nil, ride(true, 1, lag, 0)) end
	check("đi theo dây mà không bám dây: bị kéo", ride(false, 1, 0, 0) ~= nil)
	check("bám dây mà vọt nhanh gấp 3: bị kéo", ride(true, 3, 0, 0) ~= nil)
	check("bám dây mà bay lệch 60 stud: bị kéo", ride(true, 1, 0, 60) ~= nil)

	local function climb(grant: boolean, high: number): string?
		local r = M.new(0, 0, 3, 0)
		for k = 1, 3 do M.step(r, k * 0.1, 0, 3, 0, run) end
		local gap = { cap = 28, late = 0.1, ground = "gan", gap = 0, clear = open }
		for k = 4, 12 do
			local t = (k - 3) / 6
			if grant and k == 5 then M.grant(r, k * 0.1, { kind = "treo", y = high + 3 }) end
			local y = 3 + high * math.min(1, t)
			local why = M.step(r, k * 0.1, 0.4 * k, y, 0, t >= 1 and run or { cap = 28, late = 0.1, ground = "gan", gap = y - 3, clear = open })
			if why then return why end
		end
		return nil
	end
	check("trèo gờ 12 stud: không bị kéo", climb(true, 12) == nil, climb(true, 12))
	check("leo 20 stud: bị kéo dù có xin trèo gờ 12", climb(false, 20) == "bay", climb(false, 20))
end
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có bài hỏng") end
