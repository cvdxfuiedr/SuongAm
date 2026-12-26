-- Luật riêng của hai trùm bước 10: tiếng vọng của Vua Sương, bổ nhào và sét của Quỷ Đá. Cân bằng thắng thua ở boss-quyda-*, boss-vua-*.
local L, B, N, Chat = require("../src/shared/BossLogic"), require("../src/shared/BossConfig"), require("../src/shared/NightConfig"), require("../src/shared/ChatLogic")
local C = require("../src/shared/CombatConfig")
local bad, DT, seed = 0, 1 / 60, 5
local function rand() seed = (seed * 1103515245 + 12345) % 2147483648; return seed / 2147483648 end
local function ok(name, v, d)
	if not v then bad += 1 end
	print((v and "PASS" or "FAIL") .. " | " .. name .. " | " .. tostring(d or ""))
end
local VUA, QUY = B.get("VuaSuong"), B.get("QuyDaBao")
local function fresh(cfg, phase, hp)
	local b = L.new(0, 0, 0, 1, 0, cfg)
	b.phase, b.roarDue, b.state = phase or 1, false, "chase"
	b.hp, b.maxHp = hp or 1e9, 1e9
	return b
end
-- cho trùm ra một đòn rồi gom mọi sự kiện trong secs giây
local function go(b, name, secs, spot, during)
	local me, ev = spot or { x = 0, z = -8 }, {}
	local first = L.begin(b, name, 0, nil, { me }, rand)
	table.insert(ev, first)
	for i = 1, math.floor(secs / DT) do
		if during then during(i * DT) end
		for _, e in L.step(b, { me }, i * DT, DT, rand) do table.insert(ev, e) end
	end
	return ev
end
local function pick(ev, kind, name)
	local out = {}
	for _, e in ev do if e.type == kind and (not name or e.name == name) then table.insert(out, e) end end
	return out
end

-- ===== tiếng vọng =====
for phase = 1, 3 do
	for _, name in { "ChemXuong", "CamKiem", "XeSuong" } do
		local ev = go(fresh(VUA, phase), name, VUA.ATTACKS[name].windup + VUA.ECHO.delay * 2 + 0.3)
		local hit, tell = {}, pick(ev, "echo", name)
		for _, e in pick(ev, "strike", name) do table.insert(hit, e) end
		local n = VUA.ECHO.times[phase]
		local same, first = true, hit[1]
		local vong = 0
		for _, e in hit do
			if e.echo then
				vong += 1
				same = same and e.x == first.x and e.z == first.z and e.yaw == first.yaw and math.abs(e.t - first.t - VUA.ECHO.delay * vong) < 0.02
			end
		end
		ok(("pha %d, %s: vọng lại %d lần, đúng chỗ cũ, có dấu báo trước"):format(phase, name, n), vong == n and #tell == n and same and tell[1].hitAt - tell[1].startAt >= 1, ("%d vọng, %d dấu"):format(vong, #tell))
	end
end
do
	local b = fresh(VUA)
	local s = { name = "ChemXuong", t = 0 }
	local e = { name = "ChemXuong", t = 0, echo = true }
	ok("tiếng vọng đánh nhẹ hơn nhát thật", math.abs(L.damageOf(b, e) / L.damageOf(b, s) - VUA.ECHO.weak) < 0.03, L.damageOf(b, s) .. " / " .. L.damageOf(b, e))
	-- đứng giữa đường chém, đi bộ ngang ra kịp trước khi vọng lại
	local a = VUA.ATTACKS.ChemXuong
	local need = 0
	for d = 2, a.range do need = math.max(need, d * math.sin(a.half) + 0.5) end
	local can = (VUA.ECHO.delay - 0.35) * C.WALK_SPEED
	ok("ra khỏi vệt chém trước tiếng vọng: đi bộ kịp", can > need, ("đi được %.1f, cần %.1f"):format(can, need))
	local gone = go(b, "QuetKiem", 3)
	local n = 0
	for _, x in pick(gone, "echo") do n += x.name == "QuetKiem" and 1 or 0 end
	ok("nhát quét rộng không vọng", n == 0)
	b = fresh(VUA)
	local hits = 0
	local ev = go(b, "ChemXuong", 4, nil, function(t)
		if t > VUA.ATTACKS.ChemXuong.windup + 0.2 and hits == 0 then
			hits = 1
			L.hurt(b, 1, 1e6, t)
		end
	end)
	local late = 0
	for _, x in pick(ev, "strike") do late += x.echo and 1 or 0 end
	ok("phá thế thì tiếng vọng tắt", b.state == "stagger" and late == 0, late)
end

-- ===== Quỷ Đá =====
do
	local me = { x = 10, z = -12 }
	local ev = go(fresh(QUY), "BoNhao", 2.4, me)
	local mark, hit = pick(ev, "mark")[1], pick(ev, "strike", "BoNhao")[1]
	ok("bổ nhào: có vòng báo đúng chỗ rơi", mark and hit and mark.name == "BoNhao" and mark.x == hit.x and mark.z == hit.z)
	local a = QUY.ATTACKS.BoNhao
	local can = (QUY.MARK_BEFORE - 0.35) * C.WALK_SPEED + C.DODGE.distance
	ok("bổ nhào: thấy vòng rồi đi và né một cái là ra ngoài", can > a.range + 1, ("%.1f / %.1f"):format(can, a.range))
	for phase = 1, 2 do
		local s = pick(go(fresh(QUY, phase), "GoiSet", 1.6), "attack")[1]
		local walk = (L.windupOf(fresh(QUY, phase), "GoiSet") - 0.35) * C.WALK_SPEED
		ok(("gọi sét pha %d: rơi vào người và mấy chỗ quanh, đi bộ ra kịp"):format(phase), #s.spots == 1 + QUY.ATTACKS.GoiSet.extra[phase] and walk > QUY.ATTACKS.GoiSet.radius + 0.5, #s.spots .. (" chỗ, đi được %.1f"):format(walk))
		ok(("tia sét pha %d: đủ số tia"):format(phase), #pick(go(fresh(QUY, phase), "TiaSet", 1.6), "attack")[1].yaws == QUY.ATTACKS.TiaSet.count[phase])
	end
end

-- ===== khai báo =====
for n = 1, #N do
	local seen, kinds = {}, 0
	for s = 1, 400 do seen[N.pick(n, s)] = (seen[N.pick(n, s)] or 0) + 1 end
	local low = 1
	for _, c in seen do kinds += 1; low = math.min(low, c / 400) end
	ok(("đêm %d: trùm nào cũng có lượt ra"):format(n), kinds == #N[n].list and low > 0.5 / kinds, kinds .. " trùm, ít nhất " .. math.floor(low * 100) .. "%")
	for _, id in N[n].list do ok(id .. ": có trong danh sách trùm, có điểm yếu", B.LIST[id] ~= nil and #Chat.traits(id) > 0) end
end
if bad > 0 then error("có test FAIL") end
