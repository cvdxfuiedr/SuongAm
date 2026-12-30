-- CHỈ có trong place test chayMap2A..E, chayMap3*: chạy theo các điểm server dò sẵn, ghi lại chỗ kẹt
local RunService = game:GetService("RunService")
local me = game:GetService("Players").LocalPlayer
local rf = game:GetService("ReplicatedStorage"):WaitForChild("ThuDuong", 60)
local function flat(v) return Vector3.new(v.X, 0, v.Z) end
rf.OnClientInvoke = function(list, secs: number)
	if list == "hinh" then -- hình lái buôn đi rong, xe tang, mảnh nanh gạc đang hiện ở đâu
		local function cho(o, ten) local m = o and o:FindFirstChild(ten, true) return m and m:GetPivot().Position, m and m:GetExtentsSize() or nil end
		local ra = {}
		ra.buon, ra.buonCo = cho(workspace:FindFirstChild("BuonRongTam"), "LaiBuonRong")
		ra.xe, ra.xeCo = cho(workspace:FindFirstChild("SuKienTam"), "XeTang")
		ra.manh, ra.manhCo = cho(workspace:FindFirstChild("QuaiTam"), "ManhGay")
		return ra
	end
	if list == "nuoc" then -- Map 3: mặt nước đang vẽ ở đâu, dòng đếm giờ, đã đổ mấy hồi chuông
		local V = require(me.PlayerScripts.Client.NuocView)
		local mat, hud = {}, me.PlayerGui.Hud:FindFirstChild("GioNuoc", true)
		for _, x in game:GetService("CollectionService"):GetTagged("Map3_MatNuoc") do table.insert(mat, x.Position.Y + 0.5) end
		return { muc = V.muc, mat = mat, chuong = V.chuong, dat = V.dat, chu = hud and hud.Visible and hud.Text or "" }
	end
	if list == "co" then return true end -- server hỏi: phần máy khách có được gắn không
	require(me:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetControls():Disable()
	local hum, r = me.Character.Humanoid, me.Character.HumanoidRootPart
	if type(list) == "number" then -- lơ lửng cao chừng này, đi ngang chậm
		local t0, y = os.clock(), r.Position.Y + list
		while os.clock() - t0 < secs do
			r.CFrame = CFrame.new(r.Position.X + 0.1, y, r.Position.Z)
			r.AssemblyLinearVelocity = Vector3.zero
			RunService.Heartbeat:Wait()
		end
		return nil
	end
	local ray = RaycastParams.new()
	ray.FilterDescendantsInstances = { me.Character }
	local t0, jumps, stuckAt, at = os.clock(), 0, {}, 0
	for i, w in list do
		at = i
		local since, last, hop = os.clock(), r.Position, 0
		while flat(w - r.Position).Magnitude > 3.5 or w.Y + 3 - r.Position.Y > 7 do -- đứng cao hơn điểm (lỡ trèo lên gò đá) thì cứ đi tiếp
			if os.clock() - t0 > secs then break end
			if flat(r.Position - last).Magnitude > 3 then since, last = os.clock(), r.Position end
			local wait = os.clock() - since
			if wait > 0.4 and os.clock() - hop > 0.6 then
				hum.Jump, hop = true, os.clock()
				jumps += 1
			end
			local d = flat(w - r.Position)
			if wait > 4 then
				local hit = workspace:Raycast(r.Position - Vector3.new(0, 1.5, 0), d.Unit * 6, ray)
				table.insert(stuckAt, ("(%.0f %.0f %.0f) tới (%.0f %.0f %.0f) vướng %s"):format(r.Position.X, r.Position.Y, r.Position.Z, w.X, w.Y, w.Z, hit and hit.Instance:GetFullName() or "không thấy gì"))
				break
			end
			hum:Move(d.Magnitude > 0.1 and d.Unit or Vector3.zero)
			RunService.Heartbeat:Wait()
		end
		if #stuckAt > 0 or os.clock() - t0 > secs then break end
	end
	hum:Move(Vector3.zero)
	return { secs = os.clock() - t0, jumps = jumps, stuck = table.concat(stuckAt, "; "), at = at, of = #list }
end
