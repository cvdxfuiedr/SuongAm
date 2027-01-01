-- Autotest đường dài trên map lớn: chạy bộ từ các chỗ xuất phát tới sân boss, có kẹt ở đâu không. tools\autotest.ps1 -Phan chayDuong -TimeoutSec 900
local ReplicatedStorage = game:GetService("ReplicatedStorage")

return function(t)
	local check, until_, Fight, Run, Mobs, p = t.check, t.until_, t.Fight, t.Run, t.Mobs, t.p
	local ChongHack = require(script.Parent.ChongHack)
	require(script.Parent.CanhGac).NEAR = 0 -- quái canh địa điểm: tắt, chỉ xem đường
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "ThuDuong", ReplicatedStorage
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 40), Run.stage)
	task.wait(1)
	local moc = workspace.BanDo.Moc
	local pulls = {}
	ChongHack.onPull = function(_, w) table.insert(pulls, w) end
	local function at() return (Fight.debug())[p].root.Position end
	local function flat(a, b) return ((a - b) * Vector3.new(1, 0, 1)).Magnitude end
	for i = 0, 6 do -- 0: đúng chặng của trận này, từ chỗ bắt đầu tới sân đã dựng của đêm 1
		local s = moc["XuatPhat" .. (i > 0 and i or require(script.Parent.BoCuc).plan.xuatPhat.i)].Position
		local goal, far = nil, 1e9
		for k = 1, 6 do -- sân boss gần nhất mà vẫn cách từ 500 stud
			local b = moc["SanBoss" .. k].Position
			local d = flat(b, s)
			if d > 500 and d < far then goal, far = b, d end
		end
		if i == 0 then
			goal = Run.site.Position
			far = flat(goal, s)
		end
		pcall(p.RequestStreamAroundAsync, p, s, 6)
		p.Character:PivotTo(CFrame.new(s.X, s.Y + 4, s.Z))
		task.wait(1)
		Mobs.clear()
		Fight.refill(p)
		table.clear(pulls)
		local path = game:GetService("PathfindingService"):CreatePath({ AgentRadius = 2.6, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 10 })
		-- bộ tìm đường của Roblox không nhận chặng quá dài: đi nối qua các trụ chuông, chặng nào không có đường thì tìm lối khác
		local from, to = at() - Vector3.new(0, 2.5, 0), goal + Vector3.new(0, 0.5, 0)
		local nodes, legs, banned, list, e = { from, to }, {}, {}, {}, nil
		if far > 1700 then
			for _, m in moc:GetChildren() do
				if m.Name:match("^TruChuong") and m.Position.Y < 20 then table.insert(nodes, (m.CFrame * CFrame.new(0, 0.5, -9)).Position) end
			end
		end
		local function route() -- Dijkstra từ nút 1 tới nút 2
			local dist, prev, done = { 0 }, {}, {}
			while true do
				local u
				for k = 1, #nodes do if dist[k] and not done[k] and (not u or dist[k] < dist[u]) then u = k end end
				if not u then return nil end
				if u == 2 then break end
				done[u] = true
				for v = 1, #nodes do
					local d = flat(nodes[u], nodes[v])
					if v ~= u and (#nodes == 2 or d < 1000) and not banned[u .. ">" .. v] and dist[u] + d < (dist[v] or 1e9) then dist[v], prev[v] = dist[u] + d, u end
				end
			end
			local out, k = {}, 2
			while k do table.insert(out, 1, k) k = prev[k] end
			return out
		end
		for _ = 1, 12 do
			local way = route()
			if not way then e = e or "không có lối" break end
			local good = true
			for k = 2, #way do
				local key = way[k - 1] .. ">" .. way[k]
				if not legs[key] then
					local ok, err = pcall(path.ComputeAsync, path, nodes[way[k - 1]], nodes[way[k]])
					local points = ok and path:GetWaypoints() or {}
					if #points == 0 then
						banned[key], good, e = true, false, ("chặng %s: %s"):format(key, ok and path.Status.Name or err)
						break
					end
					legs[key] = points
				end
			end
			if good then
				e = nil
				for k = 2, #way do for _, w in legs[way[k - 1] .. ">" .. way[k]] do table.insert(list, w.Position) end end
				break
			end
		end
		if e then
			check(("đường từ XuatPhat%d"):format(i), false, e)
			continue
		end
		local r = rf:InvokeClient(p, list, far / 28 * 2 + 5)
		check(("chạy bộ XuatPhat%d tới sân boss, %.0f stud"):format(i, far), flat(at(), goal) < 14 and #pulls == 0, ("còn %.0f, %.0f giây, nhảy %d, điểm %d/%d, kéo %s | %s"):format(flat(at(), goal), r.secs, r.jumps, r.at, r.of, table.concat(pulls, " "), r.stuck))
	end
	ChongHack.onPull = nil
end
