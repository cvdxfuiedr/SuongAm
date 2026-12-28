-- Autotest 3 sự kiện trong ngày. Kẻ canh mộ ở bài chayCanh. Xe tang thử đầu tiên: muộn quá thì chỗ xuất phát của nó đã chìm trong sương. Chạy: tools\autotest.ps1 -Phan chaySK -TimeoutSec 330 (thêm -Chup để chụp hình).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local S = require(Shared.SuKienLogic)
local SuKien = require(script.Parent.SuKien)
local ChongHack = require(script.Parent.ChongHack)
local Fog = require(script.Parent.Fog)
local FogLogic = require(Shared.FogLogic)

return function(t)
	local check, until_, ask, Fight, Run, Mobs, Loot, p = t.check, t.until_, t.ask, t.Fight, t.Run, t.Mobs, t.Loot, t.p
	local function me() return (Fight.debug())[p] end
	local function st() return (Loot.debug())[p] end
	local function count()
		local n = 0
		for _ in Mobs.list() do n += 1 end
		return n
	end
	local function banner(key) return until_(function() return ask("skBanner", key) end, 3) end
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 12), Run.stage)
	task.wait(1)
	ask("skWatch")
	local pulls0 = ChongHack.debug()[p].total

	local site = Run.site.Position
	local function put(x, z, look)
		local at = Vector3.new(x, (Mobs.env.ground(x, z, site.Y + 6) or site.Y) + 3.2, z)
		pcall(p.RequestStreamAroundAsync, p, at, 5)
		p.Character:PivotTo(CFrame.lookAt(at, look and Vector3.new(look.X, at.Y, look.Z) or at + Vector3.new(0, 0, -1)))
		task.wait(0.3)
	end
	require(script.Parent.CanhGac).NEAR = 0 -- quái canh địa điểm tự mọc khi có người tới gần: tắt, bài này đếm quái của sự kiện
	Mobs.clear()

	-- ===== sự kiện: theo seed =====
	local want = S.pick(Run.seed)
	SuKien.start(Run.seed, 1, 1, Run.plan)
	local a = SuKien.debug()
	SuKien.start(Run.seed, 1, 1, Run.plan)
	local b = SuKien.debug()
	check("cùng seed thì cùng sự kiện, đúng ngày", want == nil and a == nil or want and (want.day ~= 1 and a == nil or a and a.kind == want.kind and a.at == want.at and b.kind == a.kind), want and (want.kind .. " ngày " .. want.day))
	SuKien.start(Run.seed, 3, 1, Run.plan)
	check("ngày 3 không có sự kiện", SuKien.debug() == nil)
	local function go(kind)
		SuKien.force = { kind = kind, day = Run.day, at = 0 }
		SuKien.start(Run.seed, Run.day, 1, Run.plan)
		until_(function() return SuKien.debug() and SuKien.debug().stage ~= "cho" end, 3)
		return SuKien.debug()
	end
	local sk

	-- ===== đoàn xe tang =====
	Fight.refill(p)
	local e = go("xetang")
	local mid = workspace.BanDo.Moc.TamBanDo.Position
	check("xe tang lên đường, có lính", e.stage == "di" and #e.guards == #S.LINH[1], #(e.guards or {}))
	check("có chữ báo xe tang", banner("B_SK_XE_DI"))
	e.gone = 60
	local x, z = S.along(e.route, 60)
	for _, g in e.guards do Mobs.jump(g.m, mid.X + x + g.spot[2], e.y, mid.Z + z + g.spot[3]) end
	put(mid.X + x + 26, mid.Z + z + 4)
	e.moving, e.movedAt = false, Fight.clock() -- để nó gửi lại chỗ mới cho client
	local worst = 0
	for _ = 1, 10 do
		task.wait(0.4)
		sk = ask("sk")
		if sk.at then
			local x2, z2 = S.along(e.route, e.gone)
			worst = math.max(worst, ((sk.at - Vector3.new(mid.X + x2, 0, mid.Z + z2)) * Vector3.new(1, 0, 1)).Magnitude)
		end
	end
	check("client thấy xe đúng chỗ, dòng báo số lính", sk.cart ~= nil and worst < 2.5 and sk.line ~= "" and sk.fits, ("lệch nhiều nhất %.1f stud, '%s'"):format(worst, sk.line))
	local lag = 0
	for _, g in e.guards do lag = math.max(lag, math.sqrt((g.m.x - g.m.hx) ^ 2 + (g.m.z - g.m.hz) ^ 2)) end
	check("lính đi sát xe, chưa ai đánh thì không gây sự", lag < 8 and not Mobs.engaged(p), ("%.1f"):format(lag))
	if t.shot then
		ask("skLook", sk.cart + Vector3.new(20, 9, 14), sk.cart + Vector3.new(0, 4, 0))
		t.shot("xe-tang")
		ask("skLook")
	end
	local first = e.guards[1].m
	Mobs.hit(p, first.x, first.y, first.z + 3, 0, -1, 9, -1, 5, 1, Fight.clock(), 1)
	check("đánh 1 lính: xe đứng lại, cả đoàn đánh trả", until_(function()
		local up = 0
		for _, g in e.guards do up += g.m.state ~= "idle" and 1 or 0 end
		return up == #e.guards and not e.moving
	end, 3))
	local stones, boxes = st().s.stones, 0
	local function chests()
		local n = 0
		for _, m in workspace.DoTranDau:GetChildren() do n += m:GetAttribute("Loai") == "ruong" and m:GetAttribute("Bac") == 3 and 1 or 0 end
		return n
	end
	boxes = chests()
	for _ = 1, 60 do
		if #e.guards == 0 then break end
		local m = e.guards[1].m
		Fight.refill(p)
		Mobs.hit(p, m.x, m.y, m.z + 3, 0, -1, 9, -1, 1e5, 0, Fight.clock(), 9)
		task.wait(0.05)
	end
	check("hạ hết: rương bậc 3 + 1 đá mài", until_(function() return chests() == boxes + 1 and st().s.stones == math.min(5, stones + 1) end, 3), ("%d rương, %d đá"):format(chests() - boxes, st().s.stones - stones))
	check("xong thì client cất xe, có chữ báo", banner("B_SK_XE_XONG") and until_(function() local s = ask("sk"); return s.cart == nil and s.line == "" end, 3))
	-- tắt giữa chừng
	e = go("xetang")
	SuKien.stop()
	SuKien.stop()
	check("tắt giữa chừng: hết lính, hết xe", count() == 0 and SuKien.debug() == nil and until_(function() local s = ask("sk"); return s.kind == nil and s.cart == nil and s.line == "" end, 3), count())
	-- đi hết đường mà không ai đánh
	e = go("xetang")
	e.gone = e.size - 1
	local rest = S.XE.rest
	S.XE.rest = 1
	check("đi hết đường không ai đánh thì tan êm, không có rương", until_(function() return e.stage == "xong" end, 8) and count() == 0 and chests() == boxes + 1, e.stage)
	S.XE.rest = rest

	-- ===== mưa tàn lửa =====
	put(site.X, site.Z)
	Fight.refill(p)
	local warn, every = S.MUA.warn, S.MUA.every
	S.MUA.warn, S.MUA.every = 2, 0.6
	ask("skRings")
	e = go("tanlua")
	check("có báo trước mưa tàn lửa", banner("B_SK_LUA_SAP") and e.from - Fight.clock() > 0)
	local burned, souls = 0, st().s.souls
	Fight.lastResult = nil
	until_(function()
		if me().f.hp < 150 then Fight.refill(p) end
		local r = Fight.lastResult
		if r and r.attack == "TanLua" then burned += 1; Fight.lastResult = nil end
		return burned >= 2 and e.count >= 12
	end, 22)
	check("tàn lửa rơi trúng người đứng yên", burned >= 1, ("%d lần trên %d chỗ rơi"):format(burned, e.count))
	check("mỗi chỗ rơi có vòng báo dưới đất", ask("skRings") >= 2)
	sk = ask("sk")
	check("client thấy đốm nằm lại, dòng đếm giây", sk.orbs >= 1 and sk.line ~= "" and sk.fits, ("%d đốm, '%s'"):format(sk.orbs, sk.line))
	if t.shot then
		ask("skLook", me().root.Position + Vector3.new(0, 16, 26), me().root.Position)
		t.shot("tan-lua")
		ask("skLook")
	end
	ask("skReask")
	check("vào giữa chừng: xin lại thì được cả trạng thái", until_(function() local s = ask("sk"); return s.kind == "tanlua" and #s.state.live > 0 end, 3))
	local before = e.owed + st().s.souls
	for _ = 1, 4 do
		local o = nil
		for _, q in e.fires do if Fight.clock() > q.t + 0.6 then o = q end end
		if o then
			put(o.x, o.z)
			until_(function() return not table.find(e.fires, o) end, 2)
		end
	end
	check("đi vào đốm là nhặt, được Đốm Sáng", until_(function() return st().s.souls >= before + S.MUA.souls end, 4), st().s.souls - souls)
	e.till = Fight.clock()
	S.MUA.keep = 3
	check("hết mưa, hết đốm thì kết thúc, màn hình sạch", until_(function() return e.stage == "xong" end, 8) and until_(function() local s = ask("sk"); return s.kind == nil and s.embers == 0 and s.orbs == 0 end, 3), e.stage)
	S.MUA.warn, S.MUA.every, S.MUA.keep = warn, every, 25
	-- tắt lúc vòng đang báo: vòng đã báo không được nổ trúng ai nữa
	S.MUA.warn, S.MUA.every = 0, 0.2
	e = go("tanlua")
	until_(function() return #e.fires >= 4 end, 4)
	Fight.refill(p)
	SuKien.stop()
	Fight.lastResult = nil
	task.wait(2.2)
	check("tắt giữa cơn mưa: vòng đang báo không trúng ai nữa", Fight.lastResult == nil and ask("sk").embers == 0)
	S.MUA.warn, S.MUA.every = warn, every

	-- ===== kẻ săn =====
	local function where() -- in kèm để lúc hỏng còn biết đường tìm
		local q, m, s = me().root.Position, e.mob, Fog.state(Fight.clock())
		return ("%s | người (%.0f %.0f %.0f) máu %.0f %s ngoài sương %.0f | nó %s (%.0f %.0f %.0f) %s"):format(e.stage, q.X, q.Y, q.Z, me().f.hp, tostring(me().f.dead),
			s and FogLogic.outside(s, q.X, q.Z) or 0, m and tostring(Mobs.has(m)) or "chưa có", m and m.x or 0, m and m.y or 0, m and m.z or 0, m and m.state or "")
	end
	put(site.X, site.Z)
	Fight.refill(p)
	e = go("kesan")
	local from = Fight.clock()
	local early = e.stage == "bao" and e.prey == p
	check("báo trước ai bị nhắm", early and banner("B_SK_SAN_MINH") and until_(function() sk = ask("sk"); return sk.line ~= "" and sk.fits end, 2), sk and sk.line)
	check("5 giây sau mới hiện ra, cách con mồi một quãng", until_(function() return e.stage == "san" end, 8) and Fight.clock() - from > 4.2 and (function()
		local d = math.sqrt((e.mob.x - me().root.Position.X) ^ 2 + (e.mob.z - me().root.Position.Z) ^ 2)
		return d > 14 and d < 40
	end)(), ("%.1f giây"):format(Fight.clock() - from))
	check("kẻ săn lao vào con mồi", until_(function()
		if me().f.hp < 150 then Fight.refill(p) end
		return Fight.lastResult ~= nil and Fight.lastResult.attack:sub(1, 3) == "San"
	end, 12))
	if t.shot then
		put(e.mob.x + 3, e.mob.z + 8, e.mob)
		t.shot("ke-san")
	end
	Fight.refill(p)
	put(site.X, site.Z + 130)
	check("con mồi chạy mất hút: nó hiện ra gần đó", until_(function()
		if me().f.hp < 150 then Fight.refill(p) end
		return math.sqrt((e.mob.x - me().root.Position.X) ^ 2 + (e.mob.z - me().root.Position.Z) ^ 2) < 45
	end, 9), where())
	-- con mồi rời game: chuyển sang đồng đội ở gần
	e.prey, e.preyId = {}, 1
	check("con mồi rời game: đổi sang đồng đội ở gần, có báo", until_(function() return e.prey == p and e.mob.only == p end, 2) and banner("B_SK_SAN_MINH"))
	-- cả đội gục
	me().f.dead = true
	check("cả đội gục: nó bỏ đi, sự kiện hết", until_(function() return e.stage == "xong" end, 3) and count() == 0 and banner("B_SK_SAN_NO"), e.stage)
	me().f.dead = false
	Fight.refill(p)
	-- hết 60 giây
	local w = S.SAN.warn
	S.SAN.warn = 0.5
	e = go("kesan")
	until_(function() return e.stage == "san" end, 4)
	e.till = Fight.clock() + 0.5
	check("trụ đủ giờ: nó bỏ đi, không có thưởng", until_(function() return e.stage == "xong" end, 3) and count() == 0 and #st().pending == 0 and banner("B_SK_SAN_DI"), where())
	-- hạ được
	e = go("kesan")
	until_(function() return e.stage == "san" end, 4)
	souls, stones = st().s.souls, st().s.stones
	for _ = 1, 40 do
		if e.stage ~= "san" then break end
		Fight.refill(p)
		Mobs.hit(p, e.mob.x, e.mob.y, e.mob.z + 3, 0, -1, 12, -1, 1e5, 0, Fight.clock(), 9)
		task.wait(0.05)
	end
	check("hạ kẻ săn: 1 lần chọn thưởng + Đốm Sáng + đá", #st().pending == 1 and st().s.souls >= souls + S.SAN.souls and st().s.stones == math.min(5, stones + 1) and banner("B_SK_SAN_HA"), ("%d lần chọn, %d đốm, %d đá"):format(#st().pending, st().s.souls - souls, st().s.stones - stones))
	table.clear(st().pending)
	ask("bag", nil) -- bảng chọn thưởng còn mở thì nó nằm đè lên nút là đúng, đừng đo lúc đó
	task.wait(0.5)

	-- ===== máy điện thoại =====
	for _, size in { { 667, 375 }, { 844, 390 }, { 1024, 768 } } do
		for _, code in { "vi", "en" } do
			local bad = ask("phone", size[1], size[2], code)
			check(("màn %dx%d %s: chữ vừa, không đè"):format(size[1], size[2], code), bad == "", bad)
		end
	end

	check("không bị chống hack kéo oan lần nào", ChongHack.debug()[p].total == pulls0, ChongHack.debug()[p].total - pulls0)
	-- ===== đêm xuống giữa chừng =====
	e = go("kesan")
	until_(function() return e.stage == "san" end, 4)
	Mobs.spawn("CanhMoDen", site.X, site.Y, site.Z - 20, { bac = 1, target = p })
	Fight.refill(p)
	Run.toNight()
	check("đêm xuống giữa sự kiện: sang đêm bình thường", until_(function() return Run.stage == "night" end, 8), Run.stage)
	check("đêm xuống: không còn quái, không còn sự kiện", count() == 0 and SuKien.debug() == nil)
	check("đêm xuống: client sạch", until_(function() local s = ask("sk"); return s.kind == nil and s.line == "" and s.cart == nil and ask("skBodies") == 0 end, 5), ask("skBodies"))
	S.SAN.warn = w
end
