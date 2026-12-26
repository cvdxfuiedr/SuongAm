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
	local seen = {}
	for _, m in workspace.BanDo.Moc:GetChildren() do
		local khu, loai, kind = m:GetAttribute("Khu"), m:GetAttribute("DiaDiem"), m.Name:match("^%a+")
		local key = kind == "Trai" and (khu and "lâu đài " .. khu or loai == "HamMo" and "hầm mỏ") or kind == "BossNho" and (khu == "noc" and "nóc cao nhất" or loai == "PheTich" and "hầm phế tích")
		if key and not seen[key] then
			seen[key] = true
			add(key, m)
		end
	end
	check("đủ 6 tầng để thử", #spots == 6, #spots)
	local start = workspace.BanDo.Moc.XuatPhat1
	table.insert(spots, { "đang bay cao 40", start.Position + Vector3.new(0, 40, 0), start.Position.Y, true })
	table.insert(spots, { "đang rơi xuống vực", mid + Vector3.new(380, -20, -660), mid.Y, true })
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
		check("dậy trên mặt đất: " .. s[1], until_(function() return not me().f.dead end, 10) and math.abs(me().root.Position.Y - mid.Y - 3) < 6, me().root.Position)
	end
	-- vòng sương nằm ngay lâu đài, không còn trụ chuông nào sáng: vẫn phải dậy ngoài trời, ngang mặt đất
	local Fog, BoCuc = require(script.Parent.Fog), require(script.Parent.BoCuc)
	local bell, state, bad, n = Loot.nearestBell, Fog.state, {}, 0
	local function open(at) -- trên đầu không có mái, và đứng ở mặt đất
		local ray = RaycastParams.new()
		ray.FilterType, ray.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.BanDo, workspace.DoTranDau, workspace.DiaDiem }
		return math.abs(at.Y - mid.Y) < 1.6 and math.max(math.abs(at.X - mid.X), math.abs(at.Z - mid.Z)) > 180 and workspace:Raycast(at + Vector3.new(0, 1, 0), Vector3.new(0, 200, 0), ray) == nil
	end
	for x = -900, 900, 150 do
		for z = -900, 900, 150 do
			local cf = Run.outdoor({ x = mid.X + x, z = mid.Z + z, r = 300 })
			n += 1
			if not cf or not open(cf.Position) then table.insert(bad, ("(%d %d) ra %s"):format(x, z, cf and tostring(cf.Position) or "không có")) end
		end
	end
	check(("chỗ dậy dự phòng: %d tâm vòng, đều ngoài trời, ngang mặt đất"):format(n), #bad == 0, table.concat(bad, "; "):sub(1, 500))
	Loot.nearestBell = function() return nil end
	Fog.state = function() return { x = mid.X, z = mid.Z, r = 260, shrinking = false } end
	Fight.knock(p)
	until_(function() return me().f.dead end, 3)
	local up = until_(function() return not me().f.dead end, 10)
	task.wait(0.5)
	local pos = me().root.Position
	check("vòng quanh lâu đài: dậy ngoài trời chứ không trên nóc", up and open(pos - Vector3.new(0, 3, 0)), pos)
	Loot.nearestBell, Fog.state = bell, state
end
