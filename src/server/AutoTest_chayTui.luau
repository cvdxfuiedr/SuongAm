-- Autotest túi Đốm Sáng của người chết: nằm đúng tầng (hầm, sân, lầu, nóc), không lên mái, không treo giữa trời, không mất dưới vực. tools\autotest.ps1 -Phan chayTui
return function(t)
	local check, until_, Fight, Run, Mobs, Loot, p = t.check, t.until_, t.Fight, t.Run, t.Mobs, t.Loot or require(script.Parent.Loot), t.p
	require(script.Parent.CanhGac).NEAR = 0 -- quái canh địa điểm: tắt, bài này tự cho chết
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 40), Run.stage)
	task.wait(1)
	local mid = workspace.BanDo.Moc.TamBanDo.Position
	local function me() return (Fight.debug())[p] end
	local spots = {} -- { tên, chỗ thả, độ cao túi phải nằm }
	local function add(name, m, up)
		if m then table.insert(spots, { name, m.Position + Vector3.new(0, 3.2 + (up or 0), 0), m.Position.Y }) else check("có mốc: " .. name, false) end
	end
	local moc = workspace.BanDo.Moc
	for _, r in { { "phố trong thành", "Trai19" }, { "sân duyệt binh", "BossNho2" }, { "nền tháp", "Trai23" }, { "nóc tháp", "BossNho1" }, { "đáy mỏ đá", "BossNho4" }, { "gò giá treo", "BossNho5" } } do
		add(r[1], moc:FindFirstChild(r[2]))
	end
	local start, pit = moc.XuatPhat1, moc.BossNho4
	table.insert(spots, { "đang bay cao 40", start.Position + Vector3.new(0, 40, 0), start.Position.Y, true })
	table.insert(spots, { "đang rơi xuống mỏ", pit.Position + Vector3.new(0, 22, 0), pit.Position.Y, true })
	-- trên mặt đất đứng được: không nóc nhà, không đồi viền, không dưới đất. out: phải ở ngoài thành
	local Dat = require(script.Parent.DatDung)
	local function open(at, out: boolean?)
		return Dat.vien(at.X, at.Z) > 0 and at.Y > -30 and at.Y < Dat.NOC and (not out or math.sqrt(at.X ^ 2 + at.Z ^ 2) > 600) and Mobs.env.clear(at.X, at.Y, at.Z, 1.5)
	end
	for _, s in spots do
		local at = s[2]
		until_(function() return not me().f.dead end, 10)
		Mobs.clear()
		Fight.refill(p)
		Loot.souls(p, 200)
		pcall(p.RequestStreamAroundAsync, p, at, 6)
		p.Character:PivotTo(CFrame.new(at))
		if not s[4] then task.wait(0.8) end
		local pos = me().root.Position
		Fight.knock(p)
		until_(function() local st = Loot.debug()[p] return st and st.bag ~= nil end, 3)
		local st = Loot.debug()[p]
		local bag = st and st.bag and st.bag.model:GetPivot().Position
		local why = ("chết ở (%.0f %.1f %.0f), túi %s, sàn %.1f"):format(pos.X, pos.Y, pos.Z, bag and ("(%.0f %.1f %.0f)"):format(bag.X, bag.Y, bag.Z) or "không có", s[3])
		check("túi nằm đúng tầng: " .. s[1], bag ~= nil and math.abs(bag.Y - s[3]) < 2.5, why)
		-- trụ chuông trong phố, trên nền tháp cũng là chỗ dậy, nên chết trong thành thì dậy trong thành. Đừng dậy sát đội quân của thành
		local up = until_(function() return not me().f.dead end, 10)
		local here, gap = me().root.Position, math.huge
		for _, m in moc:GetChildren() do
			if m:GetAttribute("Doi") or m.Name:match("^BossNho") then gap = math.min(gap, (m.Position - here).Magnitude) end
		end
		check("dậy trên mặt đất, không sát quân của thành hay boss: " .. s[1], up and open(here - Vector3.new(0, 3, 0)) and gap > 45, ("%s, quân gần nhất %.0f"):format(tostring(here), gap))
	end
	-- vòng sương nằm ngay tháp chuông, không còn trụ chuông nào sáng: vẫn phải dậy ngoài thành, trên mặt đất
	local Fog, BoCuc = require(script.Parent.Fog), require(script.Parent.BoCuc)
	local bell, state, bad, n = Loot.nearestBell, Fog.state, {}, 0
	for x = -1500, 1500, 250 do
		for z = -1500, 1500, 250 do
			local cf = Run.outdoor({ x = mid.X + x, z = mid.Z + z, r = 300 })
			n += 1
			if not cf or not open(cf.Position, math.sqrt(x * x + z * z) + 300 > 760) or (cf.Position - mid - Vector3.new(x, cf.Position.Y - mid.Y, z)).Magnitude > 300 then table.insert(bad, ("(%d %d) ra %s"):format(x, z, cf and tostring(cf.Position) or "không có")) end
		end
	end
	check(("chỗ dậy dự phòng: %d tâm vòng, trong vòng, trên đất đứng được, vòng với ra ngoài thành thì ở ngoài thành"):format(n), #bad == 0, table.concat(bad, "; "):sub(1, 500))
	Loot.nearestBell = function() return nil end
	Fog.state = function() return { x = mid.X, z = mid.Z, r = 260, shrinking = false } end
	Fight.knock(p)
	until_(function() return me().f.dead end, 3)
	local up = until_(function() return not me().f.dead end, 10)
	task.wait(0.5)
	local pos = me().root.Position
	check("vòng quanh tháp: dậy trong vòng sáng chứ không trên nóc", up and open(pos - Vector3.new(0, 3, 0)) and (pos - mid).Magnitude < 260, pos)
	Loot.nearestBell, Fog.state = bell, state
end
