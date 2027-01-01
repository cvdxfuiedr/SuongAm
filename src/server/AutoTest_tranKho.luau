-- Autotest độ khó Sương Đặc: chọn bậc ở bia đá (server kiểm đã mở chưa, đứng đâu), chốt lúc rời sảnh, từng luật áp thật vào trận,
-- thắng thì mở bậc kế, bảng bia đá vừa mọi cỡ màn. Chạy: tools\autotest.ps1 -Phan tranKho -TimeoutSec 330, rồi node tools/xem-canh.mjs tranKho để xem hình.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local C = require(Shared.CombatConfig)
local R = require(Shared.RunConfig)
local B = require(Shared.BossConfig)
local M = require(Shared.MobConfig)
local K = require(Shared.KinhLogic)
local S = require(Shared.SuKienLogic)
local FogLogic = require(Shared.FogLogic)
local Night = require(Shared.NightConfig)
local DoKho = require(Shared.DoKhoLogic)
local SuKien = require(script.Parent.SuKien)
local Sanh = require(script.Parent.Sanh)
local Kho = require(script.Parent.Kho)

return function(t)
	local check, until_, ask, Fight, Run, Mobs, Loot, p = t.check, t.until_, t.ask, t.Fight, t.Run, t.Mobs, t.Loot, t.p
	local rf = Instance.new("RemoteFunction") -- tools/Autotest_tranKho.client.luau
	rf.Name, rf.Parent = "ThuKho", ReplicatedStorage
	local function kho(...) return rf:InvokeClient(p, ...) end
	local function me() return (Fight.debug())[p] end
	local function boss() local _, b = Fight.debug() return b end
	local function st() return (Loot.debug())[p] end
	local function at(name: string) return workspace:GetAttribute(name) end
	local function stage(name: string, secs: number): boolean
		return until_(function() return Run.stage == name end, secs)
	end
	local function stand(pos: Vector3)
		p.Character:PivotTo(CFrame.new(pos + Vector3.new(0, 3.2, 0)))
		task.wait(0.6)
	end
	-- coi như đã thắng tới bậc này
	local function won(bac: number)
		Kho.get(p).kho = bac
		Kho.touch(p)
		task.wait(0.2)
	end
	-- gửi thẳng tin xin bậc như máy hack, chờ rồi đọc bậc đang chọn
	local function want(v: any): number
		kho("xin", v)
		task.wait(0.35)
		return at("BacKho")
	end
	local function kill(): boolean
		Fight.refill(p)
		local b, pos = boss(), me().root.Position - workspace.SanDau.TamSan.Position
		Fight.setBoss({ hp = 5, state = "recover", untilT = Fight.clock() + 99, x = pos.X, z = pos.Z - b.cfg.RADIUS - 3 })
		if b.cfg.PAIR then
			b.own, b.clones[1].own, b.clones[1].fallen = 5, 0, true
		end
		task.wait(0.8)
		for _ = 1, 4 do
			ask("tap", "Danh")
			if until_(function() return boss() == nil or boss().state == "dead" end, 1.2) then
				return true
			end
		end
		return false
	end

	check("vào game thì ở sảnh", stage("lobby", 15), Run.stage)
	until_(function() return Kho.get(p) ~= nil end, 8)
	task.wait(1)
	local moc = workspace.Sanh.Moc

	-- ===== chọn bậc =====
	check("người mới: chỉ có bậc 0", at("BacKho") == 0 and at("BacKhoMo") == 0, ("%s/%s"):format(tostring(at("BacKho")), tostring(at("BacKhoMo"))))
	stand(moc.BiaDa.Position)
	check("chưa mở thì xin bậc nào cũng không được", want(1) == 0 and want(5) == 0)
	won(1)
	check("thắng bậc 1 rồi: chọn được tới bậc 2", at("BacKhoMo") == 2, at("BacKhoMo"))
	check("xin bậc 3 không được", want(3) == 0, at("BacKho"))
	for _, bad in { 1.5, -1, "2", true, 0 / 0, math.huge, { 2 } } do
		check("tin rác bị bỏ qua: " .. tostring(typeof(bad)) .. " " .. tostring(bad):sub(1, 8), want(bad) == 0, at("BacKho"))
	end
	stand(moc.LoKinh.Position)
	check("đứng xa bia đá thì không chọn được", want(2) == 0, ("cách %.0f stud"):format((moc.LoKinh.Position - moc.BiaDa.Position).Magnitude))
	stand(moc.BiaDa.Position)
	check("ở bia đá, bậc đã mở: được", want(2) == 2, at("BacKho"))
	local s = kho("nhan")
	check("máy khách hiện nhãn bậc đang chọn", until_(function() s = kho("nhan") return s.visible and s.text:find("2", 1, true) ~= nil end, 2), s.text)
	won(0)
	check("người mở bậc không còn: tự hạ xuống bậc cao nhất còn chọn được", at("BacKhoMo") == 1 and at("BacKho") == 1, at("BacKho"))
	won(4)
	check("thắng bậc 4: nút bậc 5 trên bảng sáng lên, chọn được", at("BacKhoMo") == 5 and kho("bam", 5) and until_(function() return at("BacKho") == 5 end, 2), at("BacKho"))
	check("Studio: người chơi có quyền bảng thử", p:GetAttribute("Dev") == true and Fight.canDev(p))

	-- ===== giao diện =====
	for _, x in { { "bia-pc", 5, nil, nil, "vi" }, { "bia-dt", 5, 667, 317, "vi" }, { "bia-dt-nho", 4, 568, 262, "en" }, { "bia-khoa", 4, 667, 317, "vi" } } do -- xem hình: node tools/xem-canh.mjs tranKho
		won(x[1] == "bia-khoa" and 1 or 4)
		want(x[1] == "bia-khoa" and 2 or x[2])
		kho("bang", x[2], x[3], x[4], x[5])
		t.shot(x[1])
		kho("bang")
	end
	won(4)
	want(5)
	for _, z in { { 568, 262 }, { 667, 317 }, { 780, 332 }, { 844, 332 }, { 1024, 710 } } do
		for _, code in { "vi", "en" } do
			local bad = kho("do", z[1], z[2], code)
			check(("bia đá %dx%d tiếng %s: chữ vừa, nút đủ to, không ra ngoài"):format(z[1], z[2], code), bad == "", bad)
		end
	end

	-- ===== bậc 5 trong trận =====
	Run.forceBoss = "KeGacChuong"
	Run.startMatch(Run.forceSeed)
	check("vào ngày 1", stage("day", 5), Run.stage)
	task.wait(1)
	check("bậc chốt lúc rời sảnh", Run.bac == 5 and Fight.bac == 5 and at("BacKho") == 5, Run.bac)
	check("giữa trận xin đổi bậc không được", want(0) == 5 and Run.bac == 5)
	won(-1)
	check("giữa trận người mở bậc rời đi: bậc vẫn giữ", at("BacKho") == 5 and Run.bac == 5, at("BacKho"))
	won(4)
	check("trong trận thấy đang ở bậc mấy", until_(function() s = kho("nhan") return s.visible and s.text:find("5", 1, true) ~= nil end, 2), s.text)
	check("máy khách đã báo luật mới", kho("daBao", "KHO_LUAT_dienSom"))
	t.shot("tran-bac5")
	-- map lớn: quái chỉ hiện khi có người tới gần, nên đếm theo danh sách canh gác của cả map (lâu đài có quân riêng, không tính)
	local n, heads, wrong = 0, 0, ""
	for _ in Mobs.list() do n += 1 end
	for _, g in require(script.Parent.CanhGac).debug() do
		if g.what == "trai" and not g.khu and not g.doi then -- g.doi: quân trong thành, đã mạnh sẵn nên không thêm đội trưởng
			local c = 0
			for _, one in g.men do c += one.elite and 1 or 0 end
			heads += c
			if c < 1 then wrong ..= " " .. g.id end
		end
	end
	check("bậc 2: trại nào cũng có đội trưởng", heads >= 8 and wrong == "", ("%d đội trưởng%s"):format(heads, wrong))
	check("số quái dưới trần", n <= M.MAX_TOTAL, ("%d/%d"):format(n, M.MAX_TOTAL))
	local early = true
	local plain = FogLogic.plan(R.daySeed(Run.seed, 1), { x = 0, z = 0 }, { x = 0, z = 0 })
	for i, e in plain.day do
		early = early and Run.plan.day[i].at == e.at - (e.ring and DoKho.SUONG or 0)
	end
	check("bậc 1: sương sớm hơn 20 giây, đêm đúng giờ", early and Run.plan.day[#Run.plan.day].at == R.DAY[#R.DAY].at)
	check("bậc 4: bớt 1 bình", me().f.flasks == C.FLASKS - 1 and st().mods.flasks == C.FLASKS - 1, me().f.flasks)
	Fight.refill(p)
	check("hồi đầy cũng chỉ chừng đó bình", me().f.flasks == C.FLASKS - 1, me().f.flasks)
	local list = S.list(Run.seed, 5)
	for day = 1, 2 do
		SuKien.start(Run.seed, day, 1, Run.plan, Run.bac)
		local e = SuKien.debug()
		check(("bậc 3: ngày %d có sự kiện"):format(day), e ~= nil and e.kind == list[day].kind, e and e.kind)
		SuKien.stop()
	end
	-- đêm
	Run.toNight()
	check("sang đêm", stage("night", 6), Run.stage)
	task.wait(1)
	local b, k = boss(), DoKho.at(5)
	local hp = B.HP * Night[1].hp * k.bossMau
	check("boss trâu hơn theo bậc", math.abs(b.maxHp - hp) < 1, ("%.0f, tính ra %.0f"):format(b.maxHp, hp))
	check("bậc 5: boss đổi pha sớm, máy khách cũng biết", math.abs(b.cfg.PHASE_AT[1] - B.PHASE_AT[1] - DoKho.DIEN) < 1e-6 and math.abs(kho("pha") - b.cfg.PHASE_AT[1]) < 1e-6, b.cfg.PHASE_AT[1])
	check("bảng gốc của boss không bị sửa", B.DAU == nil and B.get("KeGacChuong") == B)
	Fight.refill(p)
	local h0 = me().f.hp
	Fight.force(p, "BoChuy", 8)
	until_(function() return me().f.hp < h0 end, 4)
	local lost, plainHit = h0 - me().f.hp, B.ATTACKS.BoChuy.damage
	check("boss đánh đau hơn theo bậc", math.abs(lost - plainHit * k.bossDau) <= 2, ("mất %.0f, bậc 0 mất %.0f"):format(lost, plainHit))
	-- thua: không mở thêm gì
	won(1)
	Fight.refill(p)
	Fight.knock(p)
	until_(function() return not me().f.dead end, 6) -- một mình được tự dậy 1 lần
	task.wait(1.8)
	Fight.knock(p)
	check("thua thì tổng kết, không mở bậc", stage("result", 8) and Kho.get(p).kho == 1, Kho.get(p).kho)
	Run.toLobby()
	task.wait(1)
	check("về sảnh: bình đủ lại, bậc chọn hạ theo người còn ở đây", me().f.mods.flasks == C.FLASKS and Run.bac == 0 and at("BacKho") == 2, ("bình %d, bậc %d"):format(me().f.mods.flasks, at("BacKho")))

	-- ===== thắng bậc 2 thì mở bậc 3 =====
	Run.startMatch(Run.forceSeed)
	stage("day", 5)
	task.wait(0.5)
	check("trận bậc 2: chưa bớt bình, chưa đổi pha sớm", Run.bac == 2 and me().f.flasks == C.FLASKS, me().f.flasks)
	Run.forceBoss = "NuHoangGuong"
	Run.day = 3 -- nhảy thẳng tới trùm cuối
	Run.toNight()
	check("vào đêm trùm cuối", stage("night", 6), Run.stage)
	task.wait(1)
	b = boss()
	check("trùm cuối giữ mốc đổi pha thường ở bậc 2", b.cfg.PHASE_AT[1] == B.get("NuHoangGuong").PHASE_AT[1] and b.cfg.DAU == DoKho.at(2).bossDau, b.cfg.PHASE_AT[1])
	local xu, gift = Kho.get(p).xu, K.award(Run.seed, p.UserId, 1, 2).xu
	check("hạ trùm cuối", kill() and stage("result", 6), Run.stage)
	check("thưởng nhân theo bậc", Kho.get(p).xu - xu >= gift and gift > K.award(Run.seed, p.UserId, 1, 0).xu, ("+%d, bậc 0 được %d"):format(Kho.get(p).xu - xu, K.award(Run.seed, p.UserId, 1, 0).xu))
	check("thắng bậc 2 thì nhớ là đã thắng bậc 2", Kho.get(p).kho == 2, Kho.get(p).kho)
	Run.toLobby()
	task.wait(1)
	check("về sảnh: chọn được bậc 3, bậc cũ vẫn đang chọn", at("BacKhoMo") == 3 and at("BacKho") == 2, ("%d/%d"):format(at("BacKho"), at("BacKhoMo")))
	check("máy khách báo mở bậc mới", kho("daBao", "TB_KHO_MO", 3))
	check("chốt lại bậc khi chưa đọc được ai", Sanh.lock() == 2 and at("BacKho") == 2)
end
