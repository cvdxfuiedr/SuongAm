-- Autotest vào lại sau rớt mạng: một mình rớt thì trận đứng yên chờ, vào lại còn nguyên cấp, đồ, máu; không lợi dụng được.
-- Fight.leave / Fight.enter chạy đúng đường của PlayerRemoving / PlayerAdded. Chạy: tools\autotest.ps1 -Phan tranVaoLai -TimeoutSec 240
local V = require(game:GetService("ReplicatedStorage").Shared.VaoLaiLogic)
local FogLogic = require(game:GetService("ReplicatedStorage").Shared.FogLogic)
local DoLuong = require(script.Parent.DoLuong)
local VaoLai = require(script.Parent.VaoLai)
local Kho = require(script.Parent.Kho)
local SuKien = require(script.Parent.SuKien)
local ChonTran = require(script.Parent.ChonTran)

return function(t)
	local check, until_, Fight, Run, Loot, p = t.check, t.until_, t.Fight, t.Run, t.Loot, t.p
	local ghi = {}
	DoLuong.gui.suKien = function(_, ten, so, o) table.insert(ghi, ("%s|%s|%s|%s"):format(ten, so, o[2], o[3])) end
	local function me() return (Fight.debug())[p] end
	local function boss() local _, b = Fight.debug() return b end
	local function st() return (Loot.debug())[p] end
	local function stage(s, secs) return until_(function() return Run.stage == s end, secs) end
	local function roi(vang) -- rớt mạng, coi như vắng thêm vang giây
		Fight.leave(p)
		task.wait(0.4)
		if vang then VaoLai.luiGio(vang) end
		task.wait(0.4)
	end
	local function vao()
		Fight.enter(p)
		local ok = until_(function() return me() ~= nil and me().ready and Kho.get(p) ~= nil end, 10)
		task.wait(0.4)
		return ok
	end
	local function tui() -- mọi thứ mang theo, gộp thành một dòng
		local s, vk = st().s, {}
		for _, w in s.weapons do table.insert(vk, w.id .. w.tier) end
		return ("%s cấp %d, %d Đốm, đá %d, vũ khí %s, chờ %d"):format(s.hero, s.level, s.souls, s.stones, table.concat(vk, "+"), #st().pending)
	end
	local function gan(a, b, e) return math.abs(a - b) <= e end

	check("vào sảnh", stage("lobby", 15), Run.stage)
	until_(function() return Kho.get(p) ~= nil end, 8)
	roi()
	check("rời lúc ở sảnh: không giữ gì, sảnh dọn như cũ", VaoLai.debug().dung == nil and Run.stage == "wait", Run.stage)
	vao()
	check("vào lại thì ở sảnh", stage("lobby", 5) and not Loot.back(p))

	-- ===== ban ngày =====
	Run.startMatch(7)
	check("vào ngày 1", stage("day", 5))
	task.wait(0.5)
	st().s.level, st().s.stones = 6, 2
	Loot.give(p, 333)
	local moc = workspace.BanDo.Moc
	local tru = moc.TruChuong1.Position
	p.Character:PivotTo(CFrame.new(tru + Vector3.new(30, 4, 0)))
	task.wait(0.5)
	local f = me().f
	f.hp, f.flasks, f.skillAt = 37, 1, Fight.clock() + 50
	Run.startAt -= 60
	local so = st() -- Loot cất đúng bảng này lúc vắng
	so.bell.TruChuong1 = Fight.clock() + 15
	SuKien.force = { kind = "kesan", day = 1, at = 9999 }
	SuKien.start(Run.seed, 1, 1, Run.plan)
	SuKien.debug().till = Fight.clock() + 40 -- như đang bị kẻ săn đuổi, còn 40 giây
	local coMat = Fight.clock() - Run.beganAt
	local truoc, con, hoi = tui(), Run.plan.day[#Run.plan.day].at - (Fight.clock() - Run.startAt), f.skillAt - Fight.clock()
	Kho.get(p).nv = "KichSi" -- kho nói khác nhân vật đang chơi (kho hỏng, dùng dữ liệu tạm): vào lại không được mất đồ
	roi(100)
	f.skillAt -= 100
	so.bell.TruChuong1 -= 100
	SuKien.debug().till -= 100
	ChonTran.doi(-100)
	check("cả đội vắng: trận đứng yên, chưa bị xóa", Run.stage == "day" and Fight.paused and VaoLai.debug().dung ~= nil, Run.stage)
	local dang = Run.startAt
	check("vào lại được", vao())
	check("cấp, đồ, đá, Đốm Sáng còn nguyên, không nhân đôi", tui() == truoc, truoc .. " -> " .. tui())
	check("máu, bình giữ nguyên, không được hồi", me().f.hp == 37 and me().f.flasks == 1, ("%s máu, %s bình"):format(tostring(me().f.hp), tostring(me().f.flasks)))
	check("giờ của ngày đứng yên lúc vắng", gan(Run.plan.day[#Run.plan.day].at - (Fight.clock() - Run.startAt), con, 4) and Run.startAt - dang > 100 and Run.startAt - dang < 103, ("còn %.0f giây, trước %.0f"):format(Run.plan.day[#Run.plan.day].at - (Fight.clock() - Run.startAt), con))
	check("chiêu không hồi trong lúc vắng", gan(me().f.skillAt - Fight.clock(), hoi, 4), ("%.0f / %.0f"):format(me().f.skillAt - Fight.clock(), hoi))
	local pos = p.Character.PrimaryPart.Position
	check("đứng cạnh trụ chuông gần chỗ cũ, trong vòng sáng", (pos - tru).Magnitude < 40 and FogLogic.outside(FogLogic.at(Run.plan, Fight.clock() - Run.startAt), pos.X, pos.Z) < 0, ("cách %.0f stud"):format((pos - tru).Magnitude))
	check("trụ chuông, sự kiện cũng đứng yên", gan(st().bell.TruChuong1 - Fight.clock(), 15, 4) and gan(SuKien.debug().till - Fight.clock(), 40, 4), ("%.0f, %.0f"):format(st().bell.TruChuong1 - Fight.clock(), SuKien.debug().till - Fight.clock()))
	check("lúc vắng không tính là có mặt", ChonTran.du(p.UserId, 2 * coMat) and not ChonTran.du(p.UserId, 2 * coMat + 60), coMat)
	SuKien.stop()
	SuKien.force = nil
	check("trận chạy tiếp", not Fight.paused and Fight.stage() == "roam" and Run.stage == "day")
	check("có ghi số đo vào lại", table.concat(ghi, " "):find("VaoLai|10%d|Ngay 1|Ca doi vang") ~= nil, ghi[#ghi])

	-- ===== map hai tầng: sàn thật ở dưới, sàn trên cao 42 stud như lưng rễ Map 2 =====
	local nen = Run.outdoor(FogLogic.at(Run.plan, 0), 60).Position
	local san = Instance.new("Part")
	san.Name, san.Anchored, san.Size, san.Position, san.Parent = "TangTren", true, Vector3.new(60, 2, 60), nen + Vector3.new(0, 41, 0), workspace.BanDo
	local _, truList = Loot.debug()
	local giuTru = table.clone(truList)
	local function dungO(y, bells)
		table.clear(truList)
		for _, b in bells do table.insert(truList, b) end
		p.Character:PivotTo(CFrame.new(nen + Vector3.new(0, y + 3.2, 0)))
		task.wait(0.4)
		roi()
		vao()
		return p.Character.PrimaryPart.Position - nen
	end
	local d = dungO(0, {})
	check("hai tầng, không có trụ: ở tầng dưới thì về đúng tầng dưới", d.Y < 8 and (d * Vector3.new(1, 0, 1)).Magnitude < 8, d)
	d = dungO(42, {})
	check("ở tầng trên thì về tầng trên", d.Y > 40 and d.Y < 50, d)
	local tren, duoi = { name = "a", x = nen.X + 12, y = nen.Y + 42, z = nen.Z }, { name = "b", x = nen.X - 18, y = nen.Y, z = nen.Z }
	d = dungO(0, { tren, duoi })
	check("trụ tầng trên gần hơn nhưng khác tầng: chọn trụ cùng tầng", d.Y < 8 and d.X < 0, d)
	d = dungO(42, { { name = "c", x = nen.X + 26, y = nen.Y + 42, z = nen.Z } })
	check("trụ sát mép tầng trên: không bị thả xuống dưới", d.Y > 40, d)
	local function khoi(size, at)
		local k = Instance.new("Part")
		k.Name, k.Anchored, k.Size, k.Position, k.Parent = "KhoiThu", true, size, nen + at, workspace.BanDo
		return k
	end
	local bit = khoi(Vector3.new(22, 12, 22), Vector3.new(-24, 5, 0))
	d = dungO(0, { tren, { name = "b", x = nen.X - 24, y = nen.Y, z = nen.Z }, { name = "e", x = nen.X, y = nen.Y, z = nen.Z + 32 } })
	check("trụ gần nhất cùng tầng bị bịt: sang trụ cùng tầng kế tiếp", d.Y < 8 and d.Z > 15, d)
	bit:Destroy()
	san:Destroy()
	table.clear(truList)
	for _, b in giuTru do table.insert(truList, b) end

	-- ===== lợi dụng rời ra để né chết =====
	local trongTran = Fight.inCombat
	Fight.inCombat = function() return true end
	local cap, doi = st().s.level, {}
	for i = 1, V.THA + 1 do
		me().f.hp = 20
		roi()
		vao()
		table.insert(doi, ("cấp %d máu %d"):format(st().s.level, me().f.hp))
		if i == V.THA then
			check("rời lúc nguy hiểm: mấy lần đầu tha, máu vẫn thấp", st().s.level == cap and me().f.hp == 20, table.concat(doi, " | "))
		end
	end
	Fight.inCombat = trongTran
	check("quá số lần tha: tính như chết, tụt cấp, rơi Đốm Sáng", st().s.level == cap - 1 and st().s.souls == 0, table.concat(doi, " | "))

	-- ===== ban đêm =====
	Run.toNight()
	stage("night", 5)
	until_(function() return boss() ~= nil and me().ready end, 5)
	task.wait(0.5)
	local ten, dau = boss().cfg.id, math.floor(boss().maxHp * 0.6)
	Fight.setBoss({ hp = dau })
	if boss().cfg.PAIR then boss().own, boss().clones[1].own = dau // 2, dau - dau // 2 end
	me().f.hp, me().f.flasks = 45, 2
	roi(120)
	check("một mình rớt mạng lúc đánh boss: không bị tính thua", Run.stage == "night" and boss() ~= nil, Run.stage)
	vao()
	check("boss giữ nguyên máu, mình cũng vậy", boss().cfg.id == ten and gan(boss().hp, dau, 2) and me().f.hp == 45 and me().f.flasks == 2, ("boss %d/%d, mình %d"):format(boss().hp, dau, me().f.hp))
	check("đang đứng trong sân", (p.Character.PrimaryPart.Position - workspace.SanDau.TamSan.Position).Magnitude < 60)
	local function win()
		local b = boss()
		if b.cfg.PAIR then b.own, b.clones[1].own, b.clones[1].fallen = 5, 0, true end
		Fight.strikeFoe(p, { foe = { boss = true, ref = b, x = 0, y = 0, z = 0 }, damage = 1e7, poise = 0, kind = "light" }, Fight.clock())
	end
	win()
	check("đánh tiếp và thắng được", stage("dawn", 6), Run.stage)
	roi(60)
	check("rớt lúc bình minh: chờ, không tự sang ngày", Run.stage == "dawn")
	vao()
	check("vào lại rồi mới sang ngày 2", stage("day", 25) and Run.day == 2, Run.stage .. Run.day)

	-- ===== quá hạn, người lạ, thưởng cất =====
	task.wait(0.5)
	st().s.level = 5
	roi(V.GIU + 1)
	check("quá 5 phút: trận bị xóa", Run.stage == "wait" and not Fight.paused and VaoLai.debug().dung == nil, Run.stage)
	vao()
	check("vào sau đó là người mới ở sảnh", stage("lobby", 6) and st().s.level == 1, st().s.level)
	Run.startMatch(8)
	stage("day", 5)
	task.wait(0.5)
	st().s.level = 5
	roi()
	table.clear(VaoLai.debug().vang) -- không phải người của trận này
	vao()
	check("người lạ vào lúc trận đang giữ: bỏ trận cũ, về sảnh, không nhận đồ của ai", stage("lobby", 6) and st().s.level == 1 and not Fight.paused, Run.stage)
	Run.startMatch(9)
	stage("day", 5)
	task.wait(0.5)
	local xu = Kho.get(p).xu
	roi()
	VaoLai.cat(function(uid) return { xu = uid == p.UserId and 70 or 0, kinh = {}, dem = 2, bac = 0 } end)
	vao()
	check("trận xong lúc đang vắng: vào lại nhận đúng thưởng, một lần", Kho.get(p).xu == xu + 70 and next(VaoLai.debug().cho) == nil, Kho.get(p).xu - xu)
	roi()
	vao()
	check("rời ra vào lại nữa thì không nhận thêm", Kho.get(p).xu == xu + 70, Kho.get(p).xu - xu)
end
