-- Autotest trận ngắn: chọn ở sảnh, chốt lúc đi, 1 ngày 1 đêm rồi tổng kết, thưởng riêng; rồi đi lại trận đủ xem có còn như cũ.
-- Chạy: tools\autotest.ps1 -Phan tranNgan -TimeoutSec 240
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local T = require(Shared.TranNganLogic)
local R = require(Shared.RunConfig)

local B = require(Shared.BossConfig)
local Lang = require(Shared.Lang)
local SuKien = require(script.Parent.SuKien)
local Kho = require(script.Parent.Kho)
local ChonTran = require(script.Parent.ChonTran)

return function(t)
	local check, until_, Fight, Run, Loot, p = t.check, t.until_, t.Fight, t.Run, t.Loot, t.p
	local rf = Instance.new("RemoteFunction") -- tools/Autotest_tranNgan.client.luau
	rf.Name, rf.Parent = "ThuNgan", ReplicatedStorage
	local function tay(...) return rf:InvokeClient(p, ...) end
	local function co() return workspace:GetAttribute(T.CO) end
	local function boss() local _, b = Fight.debug() return b end
	local function st() return (Loot.debug())[p] end
	local function stage(s, secs) return until_(function() return Run.stage == s end, secs) end
	local function want(v) tay("xin", v) task.wait(0.4) return co() end
	local function win()
		until_(function() return Run.stage == "night" and boss() ~= nil end, 6)
		task.wait(0.5)
		local b = boss()
		if b.cfg.PAIR then b.own, b.clones[1].own, b.clones[1].fallen = 5, 0, true end
		Fight.strikeFoe(p, { foe = { boss = true, ref = b, x = 0, y = 0, z = 0 }, damage = 1e7, poise = 0, kind = "light" }, Fight.clock())
	end

	check("vào game thì ở sảnh, mặc định trận đủ", stage("lobby", 15) and co() == false, tostring(co()))
	until_(function() return Kho.get(p) ~= nil end, 8)
	task.wait(0.5)

	-- ===== nút ở sảnh =====
	check("thấy hai nút", until_(function() return tay("hien") end, 3))
	for _, z in { { 568, 262 }, { 667, 317 }, { 844, 332 }, { 1024, 710 } } do
		for _, code in { "vi", "en" } do
			local bad = tay("do", z[1], z[2], code)
			check(("nút %dx%d %s: vừa, đủ to, không đè"):format(z[1], z[2], code), bad == "", bad)
		end
	end
	for _, bad in { "true", 1, 0 / 0, { true } } do
		check("tin rác bị bỏ qua: " .. typeof(bad), want(bad) == false)
	end
	check("chọn trận ngắn", want(true) == true)
	check("máy khách báo cho cả đội biết trận ngắn là gì", tay("bao", "TB_TRAN_NGAN") and tay("bao", "TB_TRAN_NGAN2"))
	t.shot("sanh-ngan-pc")
	tay("co", 667, 317, "vi")
	t.shot("sanh-ngan-dt")
	tay("co")
	local dau = p.Character:GetPivot()
	p.Character:PivotTo(CFrame.new(workspace.Sanh.Moc.CongTran.Position + Vector3.new(0, 3.2, 0)))
	check("cổng còn dưới 5 giây: không đổi được", until_(function() return ChonTran.khoa(Fight.clock()) end, 3) and want(false) == true and Run.stage == "lobby")
	p.Character:PivotTo(dau)
	check("bước ra khỏi cổng: đổi lại được", until_(function() return not ChonTran.khoa(Fight.clock()) end, 3) and want(false) == false and want(true) == true)

	-- ===== trong trận =====
	SuKien.force = nil
	Run.startMatch(7)
	check("vào ngày 1 của trận ngắn", stage("day", 5) and Run.ngan == true and Run.plan.ngan == true)
	check("đêm xuống sau 780 giây", Run.plan.day[#Run.plan.day].at == T.NIGHT and T.NIGHT * R.NHANH == 780, Run.plan.day[#Run.plan.day].at)
	check("giữa trận xin đổi không được", want(false) == true and Run.ngan)
	check("đang trong trận thì hai nút ẩn", not tay("hien"))
	st().s.souls = 0
	Loot.souls(p, 100)
	check("Đốm Sáng nhân lên", st().s.souls == math.floor(100 * st().mods.souls * T.DOM + 0.5), st().s.souls)
	local sai, n = 0, 0
	for _, part in Run.site.Parent:GetChildren() do
		local ruong = part.Name:match("^Ruong%d+$") and workspace.DoTranDau:FindFirstChild(part.Name)
		if ruong then
			n += 1
			sai += ruong:GetAttribute("Bac") == math.min(3, (part:GetAttribute("Bac") or 1) + T.RUONG) and 0 or 1
		end
	end
	check("rương tốt hơn một bậc", n > 5 and sai == 0, ("%d rương, %d sai"):format(n, sai))
	-- kéo giờ tới sát đêm: phải tự tối, không đợi tới 900
	Run.startAt = Fight.clock() - (T.NIGHT - 1.5)
	check("còn 1,5 giây: vẫn là ngày", Run.stage == "day")
	check("đúng giờ thì tối", stage("night", 5), Run.stage)
	until_(function() return boss() ~= nil end, 3)
	check("trùm thuộc trận ngắn, đúng máu", T.HP[Run.boss] ~= nil and Run.boss == T.pick(7, ChonTran.map()) and math.abs(boss().maxHp - B.get(Run.boss).HP * T.HP[Run.boss] * B.get(Run.boss).HP_MULT[1]) < 2, ("%s %s"):format(Run.boss, tostring(boss().maxHp)))
	local d = Kho.get(p)
	local truoc = { xu = d.xu, manh = #d.kinh, trum = d.kl.trum, kho = d.kho, tran = d.kl.tran }
	Run.te = false
	win()
	check("hạ trùm là xong trận, không có bình minh", until_(function() return Run.stage == "result" or Run.stage == "dawn" end, 6) and Run.stage == "result", Run.stage)
	local mong = T.award(7, p.UserId, true, 0, false)
	check("thưởng thắng trận ngắn", d.xu == truoc.xu + mong.xu and mong.xu == T.THANG.xu and #d.kinh == truoc.manh + #mong.kinh, ("+%d xu, %d mảnh"):format(d.xu - truoc.xu, #d.kinh - truoc.manh))
	check("không mở bậc Sương Đặc, không tính hạ trùm cuối", d.kl.trum == truoc.trum and d.kho == truoc.kho and d.kl.tran == truoc.tran + 1)
	task.wait(3)
	local kq = tay("ketqua")
	check("bảng tổng kết nói đúng trận ngắn", kq.hien and kq.ngan and kq.tran == "" and not kq.chu:find("/3", 1, true), kq.chu)
	t.shot("tong-ket-ngan")

	-- ===== vào ké lúc cuối =====
	check("về sảnh, đội vẫn đang chọn trận ngắn", stage("lobby", 25) and co() == true)
	Run.startMatch(8)
	stage("day", 5)
	Run.beganAt -= 900 -- trận đã chạy 15 phút mà người này mới vào vài giây
	Run.toNight()
	local xu = d.xu
	win()
	check("mới vào lúc cuối: chỉ nhận mức thua", stage("result", 6) and d.xu == xu + T.THUA, d.xu - xu)
	stage("lobby", 25)

	-- ===== cấu hình map thứ hai: cỡ 3.600, trùm và vòng sương khai riêng =====
	local map, goc = workspace.BanDo, { R.HALF, R.R0, R.R1 }
	R.HALF, R.R0, R.R1 = 1800, 2580, 990
	map:SetAttribute("TenMap", "Map 2")
	map:SetAttribute("NganBoss", "LaoTuong=0.9")
	map:SetAttribute("NganR1", 800)
	Run.startMatch(7)
	check("map 2: vào ngày, sương theo số map khai", stage("day", 5) and Run.plan.map.half == 1800 and Run.plan.rings[1].r == 2580 and Run.plan.rings[2].r == 800, Run.plan.rings[2].r)
	Run.toNight()
	until_(function() return Run.stage == "night" and boss() ~= nil end, 6)
	check("map 2: đúng trùm, đúng máu map khai", Run.boss == "LaoTuong" and math.abs(boss().maxHp - B.get("LaoTuong").HP * 0.9 * B.get("LaoTuong").HP_MULT[1]) < 2, Run.boss)
	win()
	check("map 2: thắng thì tổng kết", stage("result", 6), Run.stage)
	stage("lobby", 25)
	R.HALF, R.R0, R.R1 = table.unpack(goc)
	for _, ten in { "TenMap", "NganBoss", "NganR1" } do map:SetAttribute(ten, nil) end

	-- ===== trận đủ còn như cũ =====
	task.wait(0.4)
	check("đổi lại trận đủ", want(false) == false)
	Run.startMatch(7)
	check("trận đủ: 900 giây, hệ số 1", stage("day", 5) and not Run.ngan and Run.plan.ngan == nil and Run.plan.day[#Run.plan.day].at == R.DAY[#R.DAY].at and Loot.dom == 1 and Loot.ruong == 0)
	st().s.souls = 0
	Loot.souls(p, 100)
	check("trận đủ: Đốm Sáng không nhân", st().s.souls == math.floor(100 * st().mods.souls + 0.5), st().s.souls)
	Run.toNight()
	win()
	check("trận đủ: hạ boss đêm 1 thì sang bình minh", stage("dawn", 6), Run.stage)
	check("rồi ngày 2", stage("day", 25) and Run.day == 2, Run.day)
	check("chữ trận ngắn đủ hai tiếng", Lang.get("TRAN_NGAN") ~= "TRAN_NGAN")
end
