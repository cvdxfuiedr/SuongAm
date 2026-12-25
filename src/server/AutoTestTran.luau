-- Autotest cả trận (sảnh, 2 đêm, trại, trùm cuối, thưởng), AutoTestRun gọi. Phần: "tranA" sảnh + lò kính + cổng,
-- "tranB" đi hết trận và thắng, "tranC" thua giữa chừng + mất nhân vật ở các chặng nghỉ, "tranX1" / "tranX2" chụp cảnh.
local Shared = game:GetService("ReplicatedStorage").Shared
local Night = require(Shared.NightConfig)
local BossConfig = require(Shared.BossConfig)
local R = require(Shared.RunConfig)
local K = require(Shared.KinhLogic)
local T = {}

function T.run(only: string, x)
	local check, until_, ask, Fight, Run, Mobs, Loot, p, shot = x.check, x.until_, x.ask, x.Fight, x.Run, x.Mobs, x.Loot, x.p, x.shot
	local Kho = require(script.Parent.Kho)
	local moc = workspace.Sanh.Moc
	local function me() return (Fight.debug())[p] end
	local function boss() local _, b = Fight.debug() return b end
	local function stage(name: string, secs: number): boolean
		return until_(function() return Run.stage == name end, secs)
	end
	local function flat(v: Vector3) return Vector3.new(v.X, 0, v.Z) end
	local function gap(a: Vector3, b: Vector3) return (flat(a) - flat(b)).Magnitude end
	local function stand(at: Vector3, face: Vector3?)
		local pos = Vector3.new(at.X, at.Y + 3.2, at.Z)
		p.Character:PivotTo(face and CFrame.lookAt(pos, Vector3.new(face.X, pos.Y, face.Z)) or CFrame.new(pos))
		task.wait(0.4)
	end
	-- hạ boss bằng cú đánh thật: để boss gần chết đứng trước mặt rồi bấm nút Đánh
	local function kill(): boolean
		Fight.refill(p)
		local b, at = boss(), me().root.Position - workspace.SanDau.TamSan.Position
		local far = (b.cfg or BossConfig).RADIUS + 3
		Fight.setBoss({ hp = 5, state = "recover", untilT = Fight.clock() + 99, x = at.X, z = at.Z - far })
		task.wait(0.8)
		for _ = 1, 4 do
			ask("tap", "Danh")
			if until_(function() return boss() == nil or boss().state == "dead" end, 1.2) then
				return true
			end
		end
		return false
	end
	local function reset()
		local old = p.Character
		old.Humanoid.Health = 0
		return until_(function() return p.Character ~= old and me().root and me().root.Parent and Fight.hasBody(p) and not me().f.dead end, 14)
	end
	local function mang(name: string) return game:GetService("ReplicatedStorage").Mang[name] end

	check("vào game thì ở sảnh", stage("lobby", 15), Run.stage)
	until_(function() return Kho.get(p) ~= nil end, 8)
	task.wait(1)
	if only == "tranA" then
		check("đứng ở chỗ vào sảnh, trên mặt sân", gap(me().root.Position, moc.DiemVao.Position) < 12 and math.abs(me().root.Position.Y - me().restY - moc.DiemVao.Position.Y) < 1.5, me().root.Position)
		local s = ask("sanh")
		check("client hiện dòng chỉ đường, xu; không có thanh boss, túi, bản đồ", s.strip and s.coins and s.boss == "none" and not s.bag and not s.map, ("%s | %s"):format(s.hint, s.shown))
		-- người rơm
		local rom = moc.NguoiRom.Position
		stand(rom + Vector3.new(0, 0, 5), rom)
		local hits = 0
		local old = Fight.mobs.hit
		Fight.mobs.hit = function(...)
			local r = old(...)
			hits += #r
			return r
		end
		for _ = 1, 3 do ask("tap", "Danh") task.wait(0.5) end
		Fight.mobs.hit = old
		check("đánh trúng người rơm", hits >= 2, hits)
		check("đánh ở sảnh không ai mất máu", me().f.hp == me().f.hpMax)
		-- lò kính: thổi, đeo, nấu
		local d = Kho.get(p)
		d.xu = 200
		Kho.touch(p)
		local lo = moc.LoKinh.Position
		ask("fire", "Sanh", "thoi")
		task.wait(0.5)
		check("đứng xa thì không thổi được", #d.kinh == 0 and d.xu == 200, d.xu)
		local side = (moc.TamSanh.Position - lo) * Vector3.new(1, 0, 1)
		stand(lo + side.Unit * 8, lo)
		check("bấm lời nhắc lò kính thì mở bảng", ask("promptAt", "NeoLoKinh") and until_(function() return ask("bagOpen") end, 3))
		ask("fire", "Sanh", "thoi")
		check("thổi được 1 mảnh, trừ đúng xu", until_(function() return #d.kinh == 1 end, 2) and d.xu == 200 - K.FORGE, d.xu)
		table.insert(d.kinh, { i = d.so, f = { { "mau", 3 } } })
		d.so += 1
		local m, hp0 = d.kinh[#d.kinh], me().f.hpMax
		Kho.touch(p)
		ask("fire", "Sanh", "deo", m.i)
		check("đeo mảnh máu thì máu tối đa tăng", until_(function() return me().f.hpMax > hp0 end, 2), ("%d -> %d"):format(hp0, me().f.hpMax))
		ask("fire", "Sanh", "nau", m.i)
		task.wait(0.4)
		check("mảnh đang đeo thì không nấu được", #d.kinh == 2)
		ask("fire", "Sanh", "nau", d.kinh[1].i)
		check("nấu mảnh thừa ra xu", until_(function() return #d.kinh == 1 end, 2) and d.xu > 200 - K.FORGE, d.xu)
		ask("fire", "Sanh", "nau", 0 / 0)
		ask("fire", "Sanh", "deo", "x")
		task.wait(0.4)
		check("lệnh bậy không làm hỏng dữ liệu", #d.kinh == 1 and #d.deo == 1)
		task.wait(0.5)
		check("client thấy đúng kho", ask("sanh").kinh == 1, ask("sanh").kinh)
		ask("bag", nil)
		-- mất nhân vật ở sảnh
		check("mất nhân vật ở sảnh thì dậy lại ở sảnh", reset() and until_(function() return gap(me().root.Position, moc.DiemVao.Position) < 14 end, 4) and Run.stage == "lobby", me().root.Position)
		-- cổng
		local cong = moc.CongTran.Position
		stand(cong)
		check("vào vòng cổng thì đếm ngược", until_(function() return (workspace:GetAttribute("CongLuc") or 0) > 0 end, 2))
		stand(moc.DiemVao.Position)
		check("bước ra thì thôi đếm", until_(function() return workspace:GetAttribute("CongLuc") == 0 end, 2))
		stand(cong)
		check("đứng đủ 5 giây thì vào ngày 1", stage("day", R.GATE.hold + 2) and Run.day == 1, Run.stage)
		check("mảnh kính vẫn có tác dụng trong trận", me().f.hpMax > hp0, me().f.hpMax)
		check("dời tới map", until_(function() return me().root.Position.Z > 300 end, 3), me().root.Position)
	elseif only == "tranB" then
		T.full(x, { me = me, boss = boss, stage = stage, kill = kill, gap = gap, Kho = Kho, stand = stand })
	elseif only == "tranC" then
		T.lose(x, { me = me, boss = boss, stage = stage, kill = kill, gap = gap, Kho = Kho, reset = reset, moc = moc })
	else
		T.look(only, x, { me = me, boss = boss, stage = stage, kill = kill, stand = stand, moc = moc })
	end
end

-- đi hết trận và thắng
function T.full(x, h)
	local check, until_, ask, Fight, Run, Mobs, Loot, p = x.check, x.until_, x.ask, x.Fight, x.Run, x.Mobs, x.Loot, x.p
	local me, stage = h.me, h.stage
	local xu0 = h.Kho.get(p).xu
	Run.startMatch(7)
	check("vào ngày 1", stage("day", 2) and Run.day == 1)
	task.wait(1)
	local sites, bac1 = {}, 0
	for _, m in Mobs.list() do bac1 = math.max(bac1, m.bac) end
	local low = 9
	for _, m in Mobs.list() do low = math.min(low, m.bac) end
	Loot.give(p, 3000, { id = "GiaoDai", tier = 1, fx = "satthuong", val = 0.05 })
	for n = 1, 3 do
		sites[n] = Run.site
		if n == 2 then
			check("ngày 2: giữ cấp và đồ", Loot.summary(p).level == h.level and #Loot.summary(p).weapons >= 2, Loot.summary(p).level)
			local low2 = 9
			for _, m in Mobs.list() do low2 = math.min(low2, m.bac) end
			check("ngày 2: quái lên bậc", low2 == math.min(3, low + 1), ("%d -> %d"):format(low, low2))
			check("ngày 2: rương đóng lại", (function()
				local r = workspace.DoTranDau:FindFirstChild("Ruong1")
				return r ~= nil and r:GetAttribute("Bac") >= 2
			end)())
			check("ngày 2: có sương", until_(function() return ask("sanh").map end, 4))
		elseif n == 3 then
			T.camp(x, h)
		end
		if n < 3 then
			Run.toNight()
		end
		check("tới đêm " .. n, stage("night", 5), Run.stage)
		task.wait(1)
		local cfg, b = Night[n], h.boss()
		check(("đêm %d ra đúng boss, máu đúng"):format(n), b and (b.cfg.id or "KeGacChuong") == cfg.boss and math.abs(b.maxHp - b.cfg.HP * cfg.hp) < 1, b and b.maxHp)
		local s = ask("status")
		check(("đêm %d: client dựng đúng boss"):format(n), s.boss ~= "none" and s.built > 20 and ask("bossName") == cfg.boss, ask("bossName"))
		check(("đêm %d: đứng trong sân"):format(n), h.gap(me().root.Position, workspace.SanDau.TamSan.Position) < 60)
		if n == 1 then
			-- lên cấp trước khi qua ngày để biết có giữ không
			local st = Loot.debug()[p]
			st.s.level = 5
			h.level = 5
		end
		check(("đêm %d: đánh hạ được boss"):format(n), h.kill())
		if n < 3 then
			check(("đêm %d xong thì bình minh"):format(n), stage("dawn", 4), Run.stage)
			check("có thưởng chờ chọn, bảng mở được", until_(function() return #Loot.debug()[p].pending > 0 end, 2) and until_(function() ask("openPending") return ask("bagOpen") end, 3))
			local w = Loot.debug()[p].pending[1]
			local had = #Loot.summary(p).weapons + #Loot.debug()[p].s.charms
			ask("fire", "DoCap", "chon", w.id, 1)
			check("chọn thưởng thì vào túi", until_(function() return #Loot.summary(p).weapons + #Loot.debug()[p].s.charms > had end, 2))
			ask("bag", nil)
			check("hết bình minh thì sang chặng kế", until_(function() return Run.stage ~= "dawn" end, R.DAWN_SECS + 2) and Run.day == n + 1, Run.stage .. Run.day)
			task.wait(1)
		end
	end
	check("3 ngày 3 sân khác nhau", sites[1] ~= sites[2] and sites[2] ~= sites[3] and sites[1] ~= sites[3])
	check("hạ trùm cuối thì tổng kết", stage("result", 4), Run.stage)
	local d = h.Kho.get(p)
	check("nhận đúng xu, 2 mảnh, kỷ lục", d.xu == xu0 + K.XU[3] and #d.kinh == K.GIVE[3] and d.kl.trum == 1 and d.kl.xa == 3, ("%d xu, %d mảnh"):format(d.xu - xu0, #d.kinh))
	task.wait(3)
	check("bảng tổng kết hiện, chữ vừa khung", ask("resultFits") == "", ask("resultFits"))
	check("rồi về sảnh", stage("lobby", R.RESULT_SECS + 3), Run.stage)
	task.wait(1)
	check("về sảnh thì sạch đồ trong trận", Loot.summary(p).level == 1 and #Loot.summary(p).weapons == 1)
	check("client cất boss, hiện dòng sảnh", ask("status").boss == "none" and ask("sanh").strip)
	check("đứng ở sảnh", me().root.Position.Z < -700, me().root.Position)
end

-- trại nghỉ: trụ chuông, lái buôn, sẵn sàng
function T.camp(x, h)
	local check, until_, ask, Fight, Run, Loot, p = x.check, x.until_, x.ask, x.Fight, x.Run, x.Loot, x.p
	check("ngày 3 là trại nghỉ", Run.stage == "camp", Run.stage)
	local world = workspace.DoTranDau
	check("có trụ chuông và xe hàng, không có quái", world:FindFirstChild("TruChuong1") ~= nil and world:FindFirstChild("XeHang") ~= nil and next(x.Mobs.list()) == nil)
	local d = h.me().root.Position
	check("đứng ngoài cổng sân, trên đất", d.Y > -3 and d.Y < 30, d)
	Loot.give(p, 9000)
	local neo = world.XeHang.Neo.Position
	h.stand(neo - Vector3.new(0, 3, 0) + (d - neo) * Vector3.new(1, 0, 1) / math.max(1, h.gap(d, neo)) * 4, neo)
	check("bấm lái buôn thì mở bảng", ask("prompt", "XeHang") and until_(function() return ask("bagOpen") end, 3))
	local st = Loot.debug()[p]
	local souls, tier = st.s.souls, st.s.weapons[st.s.equip].tier
	ask("fire", "DoCap", "mua", "binh")
	check("mua bình", until_(function() return st.s.prayed == 1 end, 2) and h.me().f.flasks == 4, h.me().f.flasks)
	ask("fire", "DoCap", "mua", "binh")
	ask("fire", "DoCap", "mua", "bua", 1)
	check("mua bùa", until_(function() return #st.s.charms >= 1 and st.shop.charms[1].sold end, 2))
	ask("fire", "DoCap", "mua", "mai")
	check("mài vũ khí", until_(function() return st.s.weapons[st.s.equip].tier == tier + 1 end, 2), tier)
	check("bình chỉ bán 1 lần, trừ đúng tiền", st.s.prayed == 1 and souls - st.s.souls < 2000, souls - st.s.souls)
	ask("bag", nil)
	ask("fire", "Sanh", "di")
end

-- thua đêm 2, và mất nhân vật ở bình minh / trại
function T.lose(x, h)
	local check, until_, ask, Fight, Run, p = x.check, x.until_, x.ask, x.Fight, x.Run, x.p
	Run.startMatch(11)
	h.stage("day", 2)
	Run.toNight()
	h.stage("night", 4)
	task.wait(1)
	h.kill()
	check("qua đêm 1", h.stage("dawn", 4))
	check("mất nhân vật lúc bình minh vẫn chơi tiếp được", h.reset() and until_(function() return Run.stage == "day" and Run.day == 2 end, R.DAWN_SECS + 4) and not h.me().f.dead, Run.stage)
	task.wait(1)
	Run.toNight()
	h.stage("night", 4)
	task.wait(1)
	Fight.knock(p)
	check("một mình: tự dậy 1 lần", until_(function() return not h.me().f.dead end, 6) and Run.stage == "night")
	task.wait(1.8)
	Fight.knock(p)
	check("gục lần 2 thì thua", h.stage("result", 5), Run.stage)
	local d = h.Kho.get(p)
	check("thua vẫn có xu theo số đêm đã qua", d.xu == K.XU[1] and #d.kinh == K.GIVE[1] and d.kl.xa == 1 and d.kl.trum == 0, d.xu)
	check("mất nhân vật lúc tổng kết: không nhận thưởng 2 lần", h.reset() and d.xu == K.XU[1])
	check("về sảnh, đứng dậy bình thường", h.stage("lobby", R.RESULT_SECS + 6) and until_(function() return not h.me().f.dead and h.me().root.Position.Z < -700 end, 4), Run.stage)
	local st = ask("status")
	check("client cũng đứng dậy", not st.dead and st.boss == "none")
	-- nút DEV: từ sảnh nhảy thẳng tới boss
	task.wait(1)
	Fight.onDev(p, "toboss")
	check("nút Tới boss từ sảnh", h.stage("night", 5) and Run.day == 1, Run.stage)
	task.wait(1)
	h.kill()
	h.stage("dawn", 4)
	Fight.onDev(p, "toboss")
	check("nút Tới boss từ bình minh", h.stage("night", 5) and Run.day == 2, Run.day)
	task.wait(1)
	h.kill()
	h.stage("dawn", 4)
	check("tới trại nghỉ", h.stage("camp", R.DAWN_SECS + 3))
	check("mất nhân vật ở trại thì dậy lại ở trại", h.reset() and Run.stage == "camp" and h.gap(h.me().root.Position, workspace.SanDau.TamSan.Position) < 90, h.me().root.Position)
	Fight.onDev(p, "again")
	check("nút Đánh lại thì về sảnh", h.stage("lobby", 3))
end

-- dựng cảnh để chụp
function T.look(only, x, h)
	local ask, Fight, Run, Loot, p, shot = x.ask, x.Fight, x.Run, x.Loot, x.p, x.shot
	if only == "tranX1" then
		shot("1-sanh")
		h.stand(h.moc.TamSanh.Position, h.moc.CongTran.Position)
		ask("aim", h.moc.CongTran.Position)
		shot("2-cong")
		h.stand(h.moc.LoKinh.Position + ((h.moc.TamSanh.Position - h.moc.LoKinh.Position) * Vector3.new(1, 0, 1)).Unit * 11, h.moc.LoKinh.Position)
		ask("aim", h.moc.LoKinh.Position)
		shot("3-lo-kinh")
		for _, name in { "lo", "buon", "bia" } do
			ask("bag", name)
			shot("4-bang-" .. name)
		end
		ask("small", 667, 317)
		for _, name in { "lo", "buon" } do
			ask("bag", name)
			shot("5-dien-thoai-" .. name)
		end
		ask("bag", nil)
		Run.startMatch(7)
		h.stage("day", 2)
		Run.day = 2
		Run.stage = "dawn"
		task.wait(R.DAWN_SECS > 0 and 0.5 or 0)
		h.stage("camp", 5)
		task.wait(2)
		shot("6-trai")
		ask("result")
		shot("7-tong-ket")
		return
	end
	Run.startMatch(7)
	h.stage("day", 2)
	for n, list in only == "tranX3" and { [3] = { { "TachHinh", 10, 2.6 } } } or { [2] = { { "CanhQuat", 9, 0.7 }, { "ReTroi", 12, 1 }, { "TanLua", 14, 1 }, { "SongRe", 16, 1.5 } }, [3] = { { "ChemNgang", 8, 0.6 }, { "ManhGuong", 14, 0.8 }, { "LuotGuong", 16, 0.8 }, { "HienHinh", 9, 1.3 }, { "TachHinh", 10, 2.6 } } } do
		Run.day, Run.stage = n, "day"
		Run.toNight()
		h.stage("night", 4)
		task.wait(3)
		Fight.hold()
		Fight.refill(p)
		shot(n .. "-0-dung")
		for i, a in list do
			Fight.refill(p)
			Fight.force(p, a[1], a[2])
			task.wait(math.max(0.05, a[3] - 0.4))
			shot(("%d-%d-%s"):format(n, i, a[1]))
			task.wait(1.5)
			Fight.hold()
		end
	end
end

return T
