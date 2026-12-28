-- Trận ngắn: nhịp sương chạy kịp, lên cấp đủ để đánh trùm, thưởng theo phút không hơn trận đủ, trận đủ không đổi. Phần đánh boss ở tran-ngan-boss.spec.luau
local T = require("../src/shared/TranNganLogic")
local R = require("../src/shared/RunConfig")
local F = require("../src/shared/FogLogic")
local D = require("../src/shared/DoKhoLogic")
local K = require("../src/shared/KinhLogic")
local S = require("../src/shared/SuKienLogic")
local N = require("../src/shared/NightConfig")
local Nhip = require("./lib/sim-nhip")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end

-- ===== sương =====
local mid = { x = 0, z = 0 }
local nhanh, tre, sai = 0, -math.huge, 0
for seed = 1, 60 do
	local a = seed * 2.4
	local site = { x = math.cos(a) * 800, z = math.sin(a) * 800 }
	for bac = 0, 5, 5 do
		local plan = D.fog(T.plan(F.plan(seed, mid, site)), bac)
		local goc = F.plan(seed, mid, site)
		for i, r in goc.rings do
			if plan.rings[i].x ~= r.x or plan.rings[i].r ~= r.r then sai += 1 end
		end
		local truoc = nil
		for t = 0, T.NIGHT, 5 do
			local s = F.at(plan, t)
			if truoc and s.stage == "shrink" and truoc.stage == "shrink" then
				-- mép sương đi nhanh nhất ở phía đối diện hướng dời tâm
				nhanh = math.max(nhanh, (truoc.r - s.r + math.sqrt((s.x - truoc.x) ^ 2 + (s.z - truoc.z) ^ 2)) / 5)
			end
			truoc = s
		end
		-- đứng ở góc xa vòng 1 nhất lúc chuông báo, chạy bộ thì tới mép lúc nào
		local xa = 0
		for _, g in { { -1150, -1150 }, { 1150, -1150 }, { -1150, 1150 }, { 1150, 1150 } } do
			xa = math.max(xa, F.outside(plan.rings[2], g[1], g[2]))
		end
		local bao, xong = plan.day[2].at, plan.day[3].till
		tre = math.max(tre, xa / 20 - (xong - bao))
		for i = 2, #plan.day do
			if plan.day[i].at <= plan.day[i - 1].at or plan.day[i - 1].till and plan.day[i - 1].till >= plan.day[i].at then sai += 1 end
		end
	end
end
check("mốc giờ đúng thứ tự, vòng sương y như trận đủ (cả bậc 0 và 5)", sai == 0, sai)
check("mép sương chậm hơn người chạy (28 stud/giây)", nhanh < 14, ("%.1f stud/giây"):format(nhanh))
check("ở góc map xa nhất, nghe chuông mới đi bộ vẫn kịp vào vòng 1", tre <= 0, ("%.0f giây"):format(tre))
local dai = T.NIGHT + 0.7 + 105 + R.RESULT_SECS
check("cả trận kèm 4 phút ở sảnh khoảng 20 phút", dai / 60 + 4 >= 17 and dai / 60 + 4 <= 21, ("%.1f phút"):format(dai / 60 + 4))

-- ===== sự kiện =====
local co, xau = 0, 0
for seed = 1, 300 do
	for bac = 0, 5, 5 do
		local list = S.list(seed, bac)
		local plan = T.plan(F.plan(seed, mid, mid))
		local moi = T.suKien(list, plan)
		if #list > 0 then co += 1 end
		if #moi ~= math.min(1, #list) or moi[1] and (moi[1].day ~= 1 or moi[1].kind ~= list[1].kind) then xau += 1 end
		if moi[1] and moi[1].kind ~= "xetang" then
			local s = F.at(plan, moi[1].at + 5)
			if s.stage == "shrink" or moi[1].at + 65 > T.NIGHT then xau += 1 end
		end
		if T.suKien(list, F.plan(seed, mid, mid)) ~= list then xau += 1 end
	end
end
check("sự kiện dời về ngày 1, đúng lúc sương đứng yên; trận đủ giữ nguyên bảng cũ", xau == 0 and co > 50, ("%d sai / %d"):format(xau, co))

-- ===== lên cấp =====
for team = 1, 3 do
	local a = { level = 0, hp = 0, dmg = 0, binh = 0 }
	for seed = 1, 200 do
		local r = Nhip.match(seed, team, nil, nil, T)[1]
		a.level += r.level / 200; a.hp += r.mods.hpMax / 200; a.dmg += r.mods.dmg / 200; a.binh += r.mods.flasks / 200
	end
	check(("đội %d: vào đêm gần đúng chỉ số boss cân theo"):format(team), math.abs(a.hp / T.who.hpMax - 1) < 0.1 and math.abs(a.dmg / T.who.dmg - 1) < 0.1 and a.binh >= T.who.flasks,
		("cấp %.1f, máu %.0f, sát thương %.2f, bình %.1f"):format(a.level, a.hp, a.dmg, a.binh))
	local cham = Nhip.match(3, team, nil, nil, T)
	check(("đội %d: mô phỏng chỉ có một đêm"):format(team), #cham == 1)
end

-- ===== thưởng =====
local function tb(award)
	local xu, manh, tot = 0, 0, 0
	for u = 1, 3000 do
		local a = award(u)
		xu += a.xu / 3000; manh += #a.kinh / 3000
		for _, m in a.kinh do tot += #m.f / 3000 end
	end
	return { xu = xu, manh = manh, hieuUng = tot }
end
-- giây thật của từng kết cục. Trận đủ lấy bản NGẮN nhất có thể (bỏ trại nghỉ, hạ boss nhanh), trận ngắn cũng hạ boss nhanh: so khắt khe nhất
local boss = { 60, 75, 85 }
local DU = R.DAY[#R.DAY].at
local kc = {
	thang = { du = 2 * DU + boss[1] + boss[2] + boss[3] + 2 * R.DAWN_SECS + R.RESULT_SECS, dem = 3, ngan = T.NIGHT + boss[1] + R.RESULT_SECS, won = true },
	thua1 = { du = DU + 30 + R.RESULT_SECS, dem = 0, ngan = T.NIGHT + 30 + R.RESULT_SECS, won = false },
}
for bac = 0, 5 do
	for ten, c in kc do
		for _, te in { false, true } do
			if te and not c.won then continue end
			local a, b = tb(function(u) return K.award(9, u, c.dem, bac, te and 1 or 0) end), tb(function(u) return T.award(9, u, c.won, bac, te) end)
			local ok, chu = true, {}
			for _, k in { "xu", "manh", "hieuUng" } do
				local d, n = a[k] / c.du * 60, b[k] / c.ngan * 60
				ok = ok and n <= d + 1e-9
				table.insert(chu, ("%s %.3f <= %.3f"):format(k, n, d))
			end
			check(("bậc %d %s%s: mỗi phút không lời hơn trận đủ"):format(bac, ten, te and " + Vật Tế" or ""), ok, table.concat(chu, ", "))
		end
	end
end
local w, l = T.award(1, 5, true, 0, true), T.award(1, 5, false, 5, true)
check("thua: đúng mức thua, không mảnh, không nhân theo bậc", l.xu == T.THUA and #l.kinh == 0 and l.dem == 0)
check("dâng Vật Tế mà thắng: chắc chắn có mảnh", #w.kinh == 1 and w.xu == T.THANG.xu)
local d = K.new()
local gave = T.award(1, 5, true, 3, false)
gave.trum = false
K.receive(d, gave)
check("cất thưởng: không mở bậc Sương Đặc, không tính hạ trùm cuối", d.kho == -1 and d.kl.trum == 0 and d.kl.tran == 1 and d.kl.xa == 1)

-- ===== trùm =====
local gap = {}
for seed = 1, 400 do gap[T.pick(seed)] = (gap[T.pick(seed)] or 0) + 1 end
local deu = true
for _, id in T.BOSS do deu = deu and (gap[id] or 0) > 60 and T.HP[id] ~= nil and not table.find(N[3].list, id) end
check("bốn trùm ra đều nhau, không lẫn trùm cuối", deu)
check("trùm lạ thì bỏ qua, ép đúng tên thì được", T.pick(3, "VuaSuong") == T.pick(3) and T.pick(3, "QuyDaBao") == "QuyDaBao")
check("trận đủ còn nguyên nhịp 900 giây", R.DAY[#R.DAY].at == 900 and #N == 3 and F.plan(1, mid, mid).ngan == nil)
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
