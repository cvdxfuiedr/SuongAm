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
local BOSS = require("../src/shared/BossConfig").LIST
-- hai cỡ map: đang chạy, và 3.600 stud với số đề xuất ở docs/ke-hoach-6-map.md. Mỗi cỡ chạy cả khi map không khai gì lẫn khi khai vòng riêng
local cu = { R.HALF, R.R0, R.R1, R.R2 }
for _, m in {
	{ ten = "map 2.400", goc = 1150, san = 800, r = cu, tt = {} },
	{ ten = "map 3.600", goc = 1700, san = 1250, r = { 1800, 2580, 990, 140 }, tt = {} },
	{ ten = "map 3.600 khai vòng riêng", goc = 1700, san = 1250, r = { 1800, 2580, 990, 140 }, tt = { NganR1 = 800, NganR2 = 180 } },
} do
	R.HALF, R.R0, R.R1, R.R2 = table.unpack(m.r)
	local khai = T.khai(m.tt, BOSS)
	local nhanh, tre, sai = 0, -math.huge, 0
	for seed = 1, 60 do
		local a = seed * 2.4
		local site = { x = math.cos(a) * m.san, z = math.sin(a) * m.san }
		for bac = 0, 5, 5 do
			local plan = D.fog(T.plan(F.plan(seed, mid, site), khai), bac)
			local goc = F.plan(seed, mid, site)
			for i, r in goc.rings do
				if not khai.r1 and (plan.rings[i].x ~= r.x or plan.rings[i].r ~= r.r) then sai += 1 end
				local sau = plan.rings[i + 1]
				if sau and math.sqrt((plan.rings[i].x - sau.x) ^ 2 + (plan.rings[i].z - sau.z) ^ 2) + sau.r > plan.rings[i].r + 1e-6 and i > 1 then sai += 1 end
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
			for _, g in { { -m.goc, -m.goc }, { m.goc, -m.goc }, { -m.goc, m.goc }, { m.goc, m.goc } } do
				xa = math.max(xa, F.outside(plan.rings[2], g[1], g[2]))
			end
			local bao, xong = plan.day[2].at, plan.day[3].till
			tre = math.max(tre, xa / 20 - (xong - bao))
			for i = 2, #plan.day do
				if plan.day[i].at <= plan.day[i - 1].at or plan.day[i - 1].till and plan.day[i - 1].till >= plan.day[i].at then sai += 1 end
			end
		end
	end
	check(m.ten .. ": mốc giờ đúng thứ tự, vòng sương y như trận đủ (cả bậc 0 và 5)", sai == 0, sai)
	check(m.ten .. ": mép sương chậm hơn người chạy (28 stud/giây)", nhanh < 20, ("%.1f stud/giây"):format(nhanh))
	check(m.ten .. ": ở góc map xa nhất, nghe chuông mới đi bộ vẫn kịp vào vòng 1", tre <= 0, ("%.0f giây"):format(tre))
end
R.HALF, R.R0, R.R1, R.R2 = table.unpack(cu)
do
	local p = T.plan(F.plan(5, mid, { x = 700, z = 0 }), T.khai({ NganR0 = 2700, NganR1 = 500, NganR2 = 160 }, BOSS))
	check("map khai bán kính nào thì vòng đúng bán kính đó", p.rings[1].r == 2700 and p.rings[2].r == 500 and p.rings[3].r == 160)
	local g, q = F.plan(5, mid, mid), T.plan(F.plan(5, mid, mid), T.khai({ NganR1 = 100 }, BOSS))
	check("khai vòng 1 nhỏ hơn vòng cuối: bỏ qua, giữ như trận đủ", q.rings[2].r == g.rings[2].r and q.rings[3].r == g.rings[3].r)
	local nho = T.khai({ NganR0 = 900 }, BOSS)
	check("vòng mở không trùm góc map, vòng sai thứ tự: bỏ và có nhắc", nho.r0 == nil and #nho.loi == 1 and #T.khai({ NganR1 = 100 }, BOSS).loi == 1, nho.loi[1])
end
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
	check(("đội %d: vào đêm gần đúng chỉ số boss cân theo"):format(team), math.abs(a.hp / T.who.hpMax - 1) < 0.1 and math.abs(a.dmg / T.who.dmg - 1) < 0.1 and math.abs(a.binh - T.who.flasks) < 0.6,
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
local mac = T.khai({}, BOSS)
local gap = {}
for seed = 1, 400 do local id = T.pick(seed, mac) gap[id] = (gap[id] or 0) + 1 end
local deu = #mac.boss == 4 and #mac.loi == 0 and mac.ten == "Map 1" and T.khai({ MapSo = 2 }, BOSS).ten == "Map 2"
for _, id in mac.boss do deu = deu and (gap[id] or 0) > 60 and mac.hp[id] == T.HP[id] and not table.find(N[3].list, id) end
check("map không khai: bốn trùm đêm 1, 2 ra đều nhau, không lẫn trùm cuối", deu)
check("trùm lạ thì bỏ qua, ép đúng tên thì được", T.pick(3, mac, "VuaSuong") == T.pick(3, mac) and T.pick(3, mac, "QuyDaBao") == "QuyDaBao")
local k = T.khai({ TenMap = "Map 2 | Rừng", NganBoss = "CoThuTro=1.3, LaoTuong,KhongCo, QuyDaBao=abc", NganR1 = "to", NganR2 = 0 / 0 }, BOSS)
check("map khai trùm riêng: đúng con, đúng máu, con chưa cân thì tính từ đêm của nó", #k.boss == 3 and k.hp.CoThuTro == 1.3 and math.abs(k.hp.LaoTuong - N[3].hp * T.HP_DEM[3]) < 1e-9 and k.hp.QuyDaBao == T.HP.QuyDaBao)
check("khai sai thì nhắc và lấy mặc định, không hỏng trận", #k.loi == 4 and k.r1 == nil and k.r2 == nil, table.concat(k.loi, "; "))
check("tên map lên bảng thống kê chỉ còn chữ không dấu", k.ten:match("^[%w%s%-_]+$") ~= nil, k.ten)
local chi = true
for seed = 1, 100 do chi = chi and k.hp[T.pick(seed, k)] ~= nil end
check("chỉ ra trùm map đã khai", chi)
local nCu = N[1].list
N[1].list = { "MeDamLay" }
check("map đổi NightConfig thì trận ngắn đổi theo", T.khai({}, BOSS).boss[1] == "MeDamLay" and #T.khai({}, BOSS).boss == 3)
N[1].list = nCu
local mapCu = N.MAP
N.MAP = { [2] = { [1] = { "LaoTuong" }, [3] = { "ChuaNaiBaBong" } } }
local m2 = T.khai({ MapSo = 2 }, BOSS)
check("Map 2 có boss đêm riêng thì trận ngắn dùng boss đó, Map 1 không đổi", table.concat(m2.boss, " ") == "LaoTuong CoThuTro QuyDaBao" and #T.khai({}, BOSS).boss == 4, table.concat(m2.boss, " "))
check("boss riêng của map chưa cân: tính máu theo đêm của nó", math.abs(T.khai({ NganBoss = "ChuaNaiBaBong" }, BOSS).hp.ChuaNaiBaBong - N[3].hp * T.HP_DEM[3]) < 1e-9)
N.MAP = mapCu
check("trận đủ còn nguyên nhịp 900 giây", R.DAY[#R.DAY].at == 900 and #N == 3 and F.plan(1, mid, mid).ngan == nil)
print(("KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
