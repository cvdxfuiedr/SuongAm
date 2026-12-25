-- Autotest 2 người thật (tools/autotest.ps1 -Phan chayN1 -Nguoi 2). "chayN1": gục, cứu, chết hẳn ban ngày. "chayN2": đêm, boss, cả đội gục, có người rời. "chayN3" / "chayN4": hai máy tự chơi ban ngày / ban đêm.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage").Shared
local R = require(Shared.RunConfig)
local B = require(Shared.BossConfig)
local D = require(Shared.DownLogic)
local N = {}

function N.run(only, t)
	local check, until_, Fight, Run, Mobs, Loot, rf, shot = t.check, t.until_, t.Fight, t.Run, t.Mobs, t.Loot, t.rf, t.shot
	check("đủ 2 người vào", until_(function() return #Players:GetPlayers() >= 2 and t.readyCount() >= 2 end, 30), #Players:GetPlayers())
	local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
	local fighters = Fight.debug()
	local function F(p) return fighters[p] end
	local function ask(p, ...) return rf:InvokeClient(p, ...) end
	check("cả 2 vào trận", until_(function() return F(a) and F(b) and F(a).root and F(b).root and Run.stage == "day" end, 15), Run.stage)
	task.wait(1.5)
	local function put(p, at: Vector3, face: Vector3?)
		local from = at + Vector3.new(0, 3.2, 0)
		p.Character:PivotTo(face and CFrame.lookAt(from, Vector3.new(face.X, from.Y, face.Z)) or CFrame.new(from))
	end
	local function feet(p) return F(p).root.Position - Vector3.new(0, F(p).restY, 0) end
	local api = Fight.api(Instance.new("Folder"))
	local function knock(p) api.hurt(p, 1e6, "test") end
	local function state(p) return ("Guc %s ChoCuu %s điểm %.2f hết %.0f máu %.0f"):format(tostring(p:GetAttribute("Guc")), tostring(p:GetAttribute("ChoCuu")), p:GetAttribute("CuuDiem") or -1, p:GetAttribute("CuuHet") or -1, p:GetAttribute("Mau") or -1) end
	local function down(p) return p:GetAttribute("ChoCuu") == true and F(p).f.dead end
	local function up(p) return not F(p).f.dead and p:GetAttribute("Guc") == false and p:GetAttribute("ChoCuu") ~= true end
	-- b đứng cạnh a, quay lưng lại, bấm nút Đánh tới khi a dậy
	local function rescue(maxHits: number): number
		local s = feet(a)
		put(b, s + Vector3.new(6, 0, 0), s + Vector3.new(30, 0, 0))
		task.wait(0.5)
		local n = 0
		while n < maxHits and down(a) do
			ask(b, "tap", "Danh")
			n += 1
			task.wait(0.5)
		end
		return n
	end
	local dist = (feet(a) - feet(b)).Magnitude
	check("2 người xuất phát cạnh nhau", dist < 14 and dist > 2, ("%.1f"):format(dist))

	if only == "chayN3" or only == "chayN4" then
		local function both(secs)
			local out, n = {}, 0
			for i, p in { a, b } do
				task.spawn(function()
					local ok, r = pcall(ask, p, "play", secs)
					out[i] = ok and r or { err = tostring(r) }
					n += 1
				end)
			end
			until_(function() return n == 2 end, secs + 8)
			return out
		end
		local rescued, downs, died = 0, 0, 0
		for _, p in { a, b } do
			p:GetAttributeChangedSignal("ChoCuu"):Connect(function()
				if p:GetAttribute("ChoCuu") then
					downs += 1
				elseif p:GetAttribute("Guc") == false then
					rescued += 1
				else
					died += 1
				end
			end)
		end
		local function camp(kind)
			local at = workspace.BanDo.Moc[kind].Position
			put(a, at + Vector3.new(8, 0, 0), at)
			put(b, at + Vector3.new(-8, 0, 0), at)
		end
		if only == "chayN3" then
		camp("Trai1")
		local d1 = both(16)
		camp("Trai6")
		local d2 = both(16)
		for i, r in { d1[1] or {}, d1[2] or {}, d2[1] or {}, d2[2] or {} } do
			check("tự chơi ban ngày lượt " .. i, r.hits ~= nil and r.err == nil, r.err or ("%d đòn, %d đòn cứu, %d nhịp bò, %.0f khung, %d lần trôi"):format(r.hits or 0, r.rescues or 0, r.crawls or 0, r.fps or 0, r.slides or 0))
		end
		local sa, sb = Loot.summary(a), Loot.summary(b)
		check("cả đội hạ được quái", sa.kills + sb.kills > 0, ("%d + %d mạng, %d + %d đốm"):format(sa.kills, sb.kills, sa.souls, sb.souls))
		return
		end
		Run.toNight()
		until_(function() return Run.stage == "night" end, 6)
		task.wait(1)
		-- ít máu, hết bình: để có người gục thật giữa trận, người kia phải cứu
		for _, p in { a, b } do
			F(p).f.hp, F(p).f.flasks = p == a and 40 or 200, 0
		end
		local n1 = both(32)
		for i, r in n1 do
			check("tự chơi ban đêm máy " .. i, r.err == nil, r.err or ("%d đòn, %d đòn cứu, %d nhịp bò, %d lần trôi"):format(r.hits, r.rescues, r.crawls, r.slides))
		end
		check("có người bị boss đánh gục", downs > 0, downs)
		check("người gục được bạn cứu giữa trận", rescued > 0 and (n1[1].rescues or 0) + (n1[2].rescues or 0) > 0, ("%d lần dậy, %s / %s"):format(rescued, state(a), state(b)))
		local _, boss = Fight.debug()
		check("trận còn chạy đúng chặng", Run.stage == "night" or Run.stage == "result" or Run.stage == "day", Run.stage)
		print(("[AUTOTEST] gục %d lần, được cứu %d, chết hẳn hoặc hết trận %d, boss còn %s"):format(downs, rescued, died, boss and ("%.0f/%.0f"):format(boss.hp, boss.maxHp) or "-"))
	elseif only == "chayN1" then
		local hp2 = 0
		for _, m in Mobs.list() do hp2 = math.max(hp2, m.maxHp or m.hpMax or m.hp) end
		print("[AUTOTEST] máu quái trâu nhất khi 2 người: " .. math.floor(hp2))
		Mobs.clear()
		local flasks = F(a).f.flasks
		knock(a)
		check("hết máu thì gục, chưa chết hẳn", until_(function() return down(a) end, 2), state(a))
		check("có đếm giờ chờ cứu", (a:GetAttribute("CuuHet") or 0) - Fight.clock() > D.SECS - 4, state(a))
		check("máy người gục biết mình gục", until_(function() return ask(a, "status").dead end, 2))
		local s0 = feet(a)
		local v = ask(a, "runTo", s0 + Vector3.new(0, 0, 40), 2)
		check("gục thì bò chậm được", v.top > D.CRAWL * 0.5 and v.top < D.CRAWL * 1.7 and (feet(a) - s0).Magnitude > 3, ("%.1f stud/giây, đi %.1f"):format(v.top, (feet(a) - s0).Magnitude))
		ask(a, "tap", "Danh")
		ask(a, "tap", "Ne")
		task.wait(0.3)
		check("gục thì không đánh, không né được", F(a).f.act == nil and down(a))
		put(b, feet(a) + Vector3.new(14, 0, 10), feet(a))
		task.wait(0.5)
		shot("dong-doi-guc", b)
		shot("minh-guc", a)
		local n = rescue(12)
		check("đánh thường vào đồng đội thì dậy", up(a), ("%d đòn, %s"):format(n, state(a)))
		check("lần đầu cần khoảng 6 đòn", n >= 5 and n <= 8, n)
		check("dậy với nửa máu, giữ số bình", math.abs(F(a).f.hp / F(a).f.hpMax - D.WAKE_HP) < 0.06 and F(a).f.flasks == flasks, ("%.0f/%.0f, %d bình"):format(F(a).f.hp, F(a).f.hpMax, F(a).f.flasks))
		check("máy người dậy cũng dậy", until_(function() local st = ask(a, "status") return not st.dead and st.hp > 0 end, 2))
		check("người cứu không mất máu, đồng đội đứng không bị đánh trúng", F(b).f.hp == F(b).f.hpMax)
		local v2 = ask(a, "runTo", feet(a) + Vector3.new(0, 0, -60), 2)
		check("dậy rồi chạy lại bình thường", v2.top > 15, ("%.1f"):format(v2.top))
		-- lần 2 cần gấp đôi
		task.wait(D.WAKE_INVULN)
		knock(a)
		until_(function() return down(a) end, 2)
		check("lần 2 cần nhiều điểm hơn", F(a).down and F(a).down.need == D.NEED[2], F(a).down and F(a).down.need)
		rescue(2)
		local got = a:GetAttribute("CuuDiem") or 0
		check("thanh cứu chạy", got > 0.05 and got < 0.5, got)
		task.wait(D.HOLD + 2.2)
		check("ngừng đánh thì điểm tụt", (a:GetAttribute("CuuDiem") or 0) < got, state(a))
		-- hết giờ thì chết hẳn, dậy ở trụ chuông
		local died = feet(a)
		F(a).down.left = 0.3
		check("hết giờ thì chết hẳn", until_(function() return a:GetAttribute("ChoCuu") ~= true and F(a).f.dead end, 3), state(a))
		check("dậy lại ở chỗ khác, đầy máu", until_(function() return up(a) end, R.RESPAWN + 3) and F(a).f.hp == F(a).f.hpMax and (feet(a) - died).Magnitude > 5, state(a))
		check("trận vẫn chạy", Run.stage == "day", Run.stage)
		-- cả đội gục ban ngày
		knock(a)
		until_(function() return down(a) end, 2)
		knock(b)
		check("cả đội gục ban ngày thì chết hẳn hết", until_(function() return a:GetAttribute("ChoCuu") ~= true and b:GetAttribute("ChoCuu") ~= true and F(a).f.dead and F(b).f.dead end, 2), state(a) .. " / " .. state(b))
		check("rồi cùng dậy, trận không mất", until_(function() return up(a) and up(b) end, R.RESPAWN + 3) and Run.stage == "day", Run.stage)
	else
		Run.toNight()
		check("sang đêm", until_(function() return Run.stage == "night" end, 5), Run.stage)
		task.wait(1)
		local _, boss = Fight.debug()
		check("boss theo 2 người", boss and math.abs(boss.maxHp - B.HP * B.HP_MULT[2] * require(Shared.NightConfig)[1].hp) < 2, boss and boss.maxHp)
		dist = (feet(a) - feet(b)).Magnitude
		check("2 người đứng cạnh nhau trong sân", dist > 2 and dist < 14, ("%.1f"):format(dist))
		Fight.hold()
		knock(a)
		check("đêm: gục, không đếm giờ", until_(function() return down(a) end, 2) and (a:GetAttribute("CuuHet") or 0) == 0, state(a))
		check("còn người đứng thì trận tiếp", Run.stage == "night")
		-- boss đứng xa hơn đồng đội, b đang khóa boss: đánh vẫn trúng đồng đội
		local at = feet(a) - workspace.SanDau.TamSan.Position
		Fight.setBoss({ x = at.X, z = at.Z - 16 })
		ask(b, "lockBoss", true)
		local n = rescue(12)
		check("đang khóa boss vẫn cứu được", up(a), ("%d đòn, %s"):format(n, state(a)))
		shot("dem-2-nguoi", b)
		-- cứu ngay cạnh boss: 1 cú vung trúng cả hai
		task.wait(D.WAKE_INVULN)
		Fight.hold()
		-- nhân vật mất ban đêm thì vẫn gục, không được đầy máu
		local old = a.Character
		old.Humanoid.Health = 0
		check("đêm: mất nhân vật rồi nạp lại thì vẫn gục", until_(function() return a.Character ~= old and F(a).root and F(a).root.Parent and down(a) end, 14), state(a))
		task.wait(0.6)
		local s = feet(a)
		put(b, s + Vector3.new(5, 0, 0), s)
		check("vẫn cứu được", rescue(26) > 0 and up(a), state(a))
		-- cả đội gục
		task.wait(D.WAKE_INVULN)
		Fight.hold()
		knock(a)
		until_(function() return down(a) end, 2)
		knock(b)
		check("đêm: cả đội gục thì thua", until_(function() return Run.stage == "result" end, 4), Run.stage)
		check("bảng tổng kết hiện trên cả 2 máy", until_(function() return ask(a, "seen", "TongKet") and ask(b, "seen", "TongKet") end, 5))
		shot("tong-ket-2-nguoi", b)
		check("sang trận mới, ai cũng đứng dậy", until_(function() return Run.stage == "day" and up(a) and up(b) end, R.RESULT_SECS + 4), Run.stage)
		check("trận mới: số lần gục về 0", (function() knock(a) until_(function() return down(a) end, 2) return F(a).down and F(a).down.need == D.NEED[1] end)())
		-- người còn đứng rời game trong lúc bạn đang gục: không còn ai đứng nên chết hẳn, rồi dậy
		ask(b, "leave")
		check("bạn rời game", until_(function() return #Players:GetPlayers() == 1 end, 8), #Players:GetPlayers())
		check("người còn lại không kẹt ở trạng thái gục", until_(function() return up(a) end, R.RESPAWN + 5) and Run.stage == "day", state(a))
	end
end

-- "tranN": 2 người đi từ cổng sảnh qua 3 đêm, sẵn sàng ở trại, cùng nhận thưởng
function N.tran(t)
	local check, until_, Fight, Run, Loot, rf = t.check, t.until_, t.Fight, t.Run, t.Loot, t.rf
	local Night, K, Kho = require(Shared.NightConfig), require(Shared.KinhLogic), require(script.Parent.Kho)
	check("đủ 2 người vào", until_(function() return #Players:GetPlayers() >= 2 and t.readyCount() >= 2 end, 30), #Players:GetPlayers())
	local a, b = Players:GetPlayers()[1], Players:GetPlayers()[2]
	local fighters = Fight.debug()
	local function ask(p, ...) return rf:InvokeClient(p, ...) end
	local function boss() local _, x = Fight.debug() return x end
	local function stage(name, secs) return until_(function() return Run.stage == name end, secs) end
	check("cả 2 đứng ở sảnh", stage("lobby", 15) and until_(function() return fighters[a] and fighters[a].root and fighters[b] and fighters[b].root and Kho.get(a) and Kho.get(b) end, 10), Run.stage)
	task.wait(1)
	local gate = workspace.Sanh.Moc.CongTran.Position + Vector3.new(0, 3.2, 0)
	a.Character:PivotTo(CFrame.new(gate + Vector3.new(3, 0, 0)))
	until_(function() return (workspace:GetAttribute("CongLuc") or 0) > 0 end, 3)
	local wait1 = workspace:GetAttribute("CongLuc") - Fight.clock()
	check("1 trong 2 người vào cổng: chờ lâu", wait1 > 20 and workspace:GetAttribute("CongTrong") == 1 and workspace:GetAttribute("CongTong") == 2, wait1)
	b.Character:PivotTo(CFrame.new(gate - Vector3.new(3, 0, 0)))
	check("đủ 2 người: còn khoảng 5 giây", until_(function() return workspace:GetAttribute("CongTrong") == 2 and workspace:GetAttribute("CongLuc") - Fight.clock() < R.GATE.hold + 0.5 end, 3))
	check("vào ngày 1", stage("day", R.GATE.hold + 2), Run.stage)
	task.wait(1)
	for n = 1, 3 do
		if n == 3 then
			check("tới trại nghỉ", Run.stage == "camp", Run.stage)
			ask(a, "fire", "Sanh", "di")
			task.wait(1)
			check("1 người sẵn sàng thì chưa đi", Run.stage == "camp" and a:GetAttribute("SanSang") == true and b:GetAttribute("SanSang") ~= true)
			ask(b, "fire", "Sanh", "di")
		else
			Run.toNight()
		end
		check("đêm " .. n, stage("night", 5), Run.stage)
		task.wait(1)
		local x = boss()
		check(("đêm %d: đúng boss, máu theo 2 người"):format(n), x.cfg.id == Night[n].boss and math.abs(x.maxHp - x.cfg.HP * x.cfg.HP_MULT[2] * Night[n].hp) < 2, x.maxHp)
		check(("đêm %d: cả 2 máy dựng đúng boss"):format(n), ask(a, "bossName") == Night[n].boss and ask(b, "bossName") == Night[n].boss)
		if n == 3 then
			Fight.setBoss({ phase = 2 })
			Fight.force(a, "TachHinh", 14)
			check("tách hình: cả 2 máy thấy 3 hình", until_(function() return boss().clones ~= nil end, 4) and until_(function() return ask(a, "figures") == 3 and ask(b, "figures") == 3 end, 2))
			task.wait(1)
		end
		Fight.hold()
		Fight.refill(a)
		local at = fighters[a].root.Position - workspace.SanDau.TamSan.Position
		Fight.setBoss({ hp = 5, x = at.X, z = at.Z - x.cfg.RADIUS - 3 })
		task.wait(1)
		for _ = 1, 4 do
			ask(a, "tap", "Danh")
			if until_(function() return Run.stage ~= "night" end, 1.5) then break end
		end
		if n < 3 then
			check(("đêm %d: bình minh, cả 2 có thưởng"):format(n), stage("dawn", 3) and until_(function() return #Loot.debug()[a].pending > 0 and #Loot.debug()[b].pending > 0 end, 2), Run.stage)
			check("sang chặng kế", until_(function() return Run.stage ~= "dawn" end, R.DAWN_SECS + 2) and Run.day == n + 1, Run.stage)
			task.wait(1)
		end
	end
	check("tổng kết", stage("result", 4), Run.stage)
	for i, p in { a, b } do
		local d = Kho.get(p)
		check("người " .. i .. " nhận đủ xu và mảnh", d.xu == K.XU[3] and #d.kinh == K.GIVE[3], ("%d xu, %d mảnh"):format(d.xu, #d.kinh))
		check("người " .. i .. " thấy bảng tổng kết", until_(function() return ask(p, "seen", "TongKet") end, 5) and ask(p, "resultFits") == "", ask(p, "resultFits"))
	end
	check("cùng về sảnh", stage("lobby", R.RESULT_SECS + 3) and until_(function() return fighters[a].root.Position.Z < -700 and fighters[b].root.Position.Z < -700 end, 4), Run.stage)
end

return N
