-- Bước 3: gục, cứu, dậy (DownLogic + CombatLogic.wake), quái theo số người. Mô phỏng boss đêm 1: doi-1, doi-2, doi-3.
local C = require("../src/shared/CombatConfig")
local L = require("../src/shared/CombatLogic")
local D = require("../src/shared/DownLogic")
local M = require("../src/shared/MobConfig")
local ML = require("../src/shared/MobLogic")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end
local function near(a, b, e) return math.abs(a - b) < (e or 1e-6) end
local function with(t)
	local m = table.clone(C.MODS)
	for k, v in t do m[k] = v end
	return m
end

-- ===== điểm cứu =====
do
	local function hits(count, kind)
		local r, n = D.new(count, 0, false), 0
		repeat n += 1 until D.hit(r, kind, n * 0.4) or n > 99
		return n
	end
	check("đòn nhẹ cần để gọi dậy: 6 / 12 / 22", hits(1, "light") == 6 and hits(2, "light") == 12 and hits(3, "light") == 22 and hits(9, "light") == 22)
	check("đòn nặng cần để gọi dậy: 3 / 6 / 10", hits(1, "heavy") == 3 and hits(2, "heavy") == 6 and hits(3, "heavy") == 10)
	local r = D.new(1, 0, false)
	check("né, uống bình không cộng điểm", not D.hit(r, "dodge", 1) and not D.hit(r, "heal", 1) and r.points == 0)
	for i = 1, 3 do D.hit(r, "light", i) end
	D.step(r, 3 + D.HOLD, false)
	check("ngừng chưa quá 4 giây thì giữ điểm", r.points == 30 and near(D.frac(r), 0.5), r.points)
	D.step(r, 3 + D.HOLD + 1, false)
	check("quá 4 giây thì tụt 10 điểm mỗi giây", near(r.points, 20), r.points)
	D.step(r, 90, false)
	check("tụt không xuống dưới 0", r.points == 0)
	local q = D.new(1, 0, false)
	D.hit(q, "heavy", 0)
	D.step(q, D.HOLD + 1, false) -- server khựng: 1 nhịp dài 5 giây chỉ tụt 1 giây
	check("khựng server không tụt điểm oan", near(q.points, D.GAIN.heavy - D.DECAY), q.points)
end
-- ===== giờ chờ cứu =====
do
	local function last(timed, fog)
		local r, t = D.new(1, 100, timed), 100
		while t < 200 do t += 0.2; if D.step(r, t, fog) then return t - 100 end end
		return nil
	end
	check("ban ngày chờ được 20 giây", near(last(true, false), D.SECS, 0.21), last(true, false))
	check("nằm trong sương thì còn một nửa", near(last(true, true), D.SECS / D.FOG_MULT, 0.21), last(true, true))
	check("ban đêm không đếm giờ", last(false, true) == nil)
	local r = D.new(1, 0, true)
	D.step(r, 10, false); D.step(r, 14, true)
	check("vào sương giữa chừng thì chỉ phần sau chạy nhanh", near(r.left, D.SECS - 10 - 8), r.left)
	-- đủ điểm đúng lúc hết giờ: Fight chấm đòn trước rồi mới đếm giờ nên vẫn kịp
	local k = D.new(1, 0, true)
	for _ = 1, 5 do D.hit(k, "light", D.SECS - 1) end
	check("đòn cuối trúng đúng lúc hết giờ thì vẫn đủ điểm", D.hit(k, "light", D.SECS) and D.frac(k) == 1)
end
check("tầm cứu: với tới người nằm, không xa hơn tầm đánh boss", D.reach(C.RANGE.light) > 6 and D.reach(C.RANGE.light) <= C.RANGE.light, D.reach(C.RANGE.light))

-- ===== dậy tại chỗ =====
do
	local f = L.new(0, with({ hpMax = 417, flasks = 4, cut = 0.2 }))
	f.flasks = 1
	L.start(f, "light", 1)
	L.setSprint(f, true, 2)
	local r = L.takeHit(f, 9999, 5, false)
	check("hết máu thì không đứng, không làm gì được", r == "dead" and f.dead and select(2, L.start(f, "light", 9)) == "dead" and not L.guardDown(f, 9))
	check("đang nằm thì không trúng đòn, không uống bình", (L.takeHit(f, 50, 9, true)) == "none" and select(2, L.start(f, "heal", 9)) == "dead")
	L.wake(f, 10, D.WAKE_HP, D.WAKE_INVULN)
	check("dậy với nửa máu, giữ bình và chỉ số", not f.dead and f.hp == 209 and f.flasks == 1 and f.mods.cut == 0.2 and f.hpMax == 417, f.hp)
	check("dậy thì thể lực đầy, hết choáng, không còn việc dở", f.stamina == C.STAMINA and f.act == nil and not f.guard and not f.sprint and f.stunUntil <= 10)
	check("vừa dậy không trúng đòn trong 1,5 giây", (L.takeHit(f, 60, 11.49, false)) == "invuln" and (L.takeHit(f, 60, 11.51, false)) == "hit")
	-- đòn chấm lùi giờ (trễ mạng) rơi vào trước lúc dậy cũng không được tính
	local g = L.new(0)
	L.drain(g, 1e9)
	L.wake(g, 10, D.WAKE_HP, D.WAKE_INVULN)
	check("đòn cũ chấm muộn không trúng người vừa dậy", (L.takeHit(g, 60, 9.9, false)) == "invuln")
	local a = L.start(g, "light", 10.05)
	check("dậy là đánh được ngay, từ đòn 1", a and a.step == 1)
	L.settle(g, 12)
	check("không được cộng dồn thể lực lúc nằm", g.stamina <= C.STAMINA)
	L.drain(g, 1e9)
	check("gục lại được", g.dead)
end

-- ===== quái theo số người, đổi giữa ngày =====
do
	local w = ML.world(1)
	local a, b, c = ML.add(w, "LinhDaoNgu", false, 2, 0, 0, 0, 0, 1), ML.add(w, "LinhDaoNgu", true, 1, 0, 0, 0, 0, 1), ML.add(w, "ChoTro", false, 1, 0, 0, 0, 0, 1)
	local a1, b1, dmg1 = a.maxHp, b.maxHp, b.dmg
	b.hp = b.maxHp * 0.25
	c.state, c.hp = "dead", 0
	ML.setTeam(w, 3)
	local fresh = ML.add(ML.world(3), "LinhDaoNgu", false, 2, 0, 0, 0, 0, 1)
	check("thêm người: máu và sát thương bằng con sinh ra lúc đủ người", a.maxHp == fresh.maxHp and a.hp == a.maxHp and near(a.dmg, fresh.dmg) and a.maxHp > a1, a1 .. " -> " .. a.maxHp)
	check("con đang bị thương giữ phần trăm máu", near(b.hp / b.maxHp, 0.25) and near(b.dmg / dmg1, M.TEAM.dmg[3]))
	check("con đã chết không sống lại", c.hp == 0)
	ML.setTeam(w, 1)
	check("bớt người thì về như cũ", a.maxHp == a1 and b.maxHp == b1 and near(b.dmg, dmg1) and near(b.hp / b.maxHp, 0.25))
	ML.setTeam(w, 7)
	check("đông hơn bảng thì dùng số cuối", a.maxHp == fresh.maxHp)
end

print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
