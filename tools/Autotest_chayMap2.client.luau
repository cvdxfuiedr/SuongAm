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
		local troi = game:GetService("Lighting"):FindFirstChildOfClass("Atmosphere")
		return { doiDat = require(me.PlayerScripts.Client.DoiDat).doi, trong = game:GetService("CollectionService"):GetTagged("Map3_MatNuoc")[1].Transparency, mu = troi and troi.Density or -1, muc = V.muc, mat = mat, chuong = V.chuong, dat = V.dat, chu = hud and hud.Visible and hud.Text or "" }
	end
	if list == "quai" then -- Map 3: từng con đang hiện: mấy bộ phận, hình lấy từ kho nào, thấp nhất, cao nhất (tính từ chỗ đứng)
		local V = require(me.PlayerScripts.Client.MobView)
		local ra = {}
		for _, d in game:GetService("ReplicatedStorage").DoHoa.Map3_Quai:GetChildren() do ra["kho" .. d.Name] = true end
		for _, id in secs :: any do
			local b, goc = V.hinh(id)
			if not b then ra[tostring(id)] = { phan = 0 } continue end
			local o = { phan = 0, khoi = 0, thap = math.huge, cao = -math.huge }
			for _, x in b:GetChildren() do o.phan += x:IsA("Model") and 1 or 0 end
			for _, x in b:GetDescendants() do
				if x:IsA("BasePart") and x.Transparency < 0.9 and x.Name ~= "Khop" then
					local c, s = x.CFrame, x.Size / 2
					local h = math.abs(c.RightVector.Y) * s.X + math.abs(c.UpVector.Y) * s.Y + math.abs(c.LookVector.Y) * s.Z
					o.khoi += 1
					o.thap, o.cao = math.min(o.thap, c.Y - h - goc.Y), math.max(o.cao, c.Y + h - goc.Y)
				end
			end
			ra[tostring(id)] = o
		end
		return ra
	end
	if list == "vat" then -- vật đang bay, đang rơi: tên -> số
		local ra = {}
		for _, d in workspace.QuaiTam:GetChildren() do if d.Name ~= "Boss" then ra[d.Name] = (ra[d.Name] or 0) + 1 end end
		return ra
	end
	if list == "boss" then -- boss đêm: phần nào đang hiện, thấp nhất, cao nhất
		local V, ra = require(me.PlayerScripts.Client.BossView), { pha = 0, hien = {}, khoi = 0, thap = math.huge, cao = -math.huge }
		ra.pha = V.pha
		local m = workspace:FindFirstChild("Boss")
		for _, n in m and m:GetChildren() or {} do
			local co = false
			for _, x in n:GetDescendants() do
				if x:IsA("BasePart") and x.Name ~= "Khop" and math.abs(x.Position.Y - V.pos.Y) < 60 then
					co = true
					local c, s = x.CFrame, x.Size / 2
					local h = math.abs(c.RightVector.Y) * s.X + math.abs(c.UpVector.Y) * s.Y + math.abs(c.LookVector.Y) * s.Z
					ra.khoi += 1
					ra.thap, ra.cao = math.min(ra.thap, c.Y - h - V.pos.Y), math.max(ra.cao, c.Y + h - V.pos.Y)
				end
			end
			ra.hien[n.Name] = co
		end
		return ra
	end
	if list == "bam" or list == "xemCQ" then -- cơ quan Map 3: giữ nút (secs = { tên Model, tên khối hay tên nút }), hoặc xem hình đang vẽ ở đâu
		local m = workspace.DiaDiem.CoQuan:FindFirstChild(secs[1])
		if not m then return "chưa nạp " .. secs[1] end
		if list == "bam" then
			for _, pr in m:GetDescendants() do
				if pr:IsA("ProximityPrompt") and (pr.Name == secs[2] or pr.Parent.Name == secs[2]) then
					local chu = pr.ActionText .. "|" .. pr.ObjectText
					if not pr.Enabled then return "tắt|" .. chu end
					-- nút ngoài khung hình thì engine không hiện: xoay máy quay về phía nó
					local cam, cu = workspace.CurrentCamera, workspace.CurrentCamera.CameraType
					local nut = pr.Parent:IsA("Attachment") and pr.Parent.WorldPosition or pr.Parent.Position
					local dau = me.Character.HumanoidRootPart.Position + Vector3.new(0, 3, 0)
					local hien, bam = false, false
					local a, b = pr.PromptShown:Connect(function() hien = true end), pr.Triggered:Connect(function() bam = true end)
					cam.CameraType = Enum.CameraType.Scriptable
					for _ = 1, 20 do
						cam.CFrame = CFrame.lookAt(dau + (dau - nut).Unit * 8 + Vector3.new(0, 3, 0), nut)
						RunService.RenderStepped:Wait()
					end
					pr:InputHoldBegin()
					local t0 = os.clock()
					while os.clock() - t0 < pr.HoldDuration + 0.25 do
						cam.CFrame = CFrame.lookAt(dau + (dau - nut).Unit * 8 + Vector3.new(0, 3, 0), nut)
						RunService.RenderStepped:Wait()
					end
					pr:InputHoldEnd()
					cam.CameraType = cu
					a:Disconnect()
					b:Disconnect()
					return chu .. ("|cách %.1f / %.0f|hiện %s|ăn %s"):format((nut - me.Character.HumanoidRootPart.Position).Magnitude, pr.MaxActivationDistance, tostring(hien), tostring(bam)) .. (function()
						if bam then return "" end
						local gan = {}
						for _, k in workspace:GetDescendants() do
							if k:IsA("ProximityPrompt") and k ~= pr and k.Enabled then
								local q = k.Parent
								local v = q:IsA("Attachment") and q.WorldPosition or q:IsA("BasePart") and q.Position or q:IsA("Model") and q:GetPivot().Position
								local xa = v and (v - me.Character.HumanoidRootPart.Position).Magnitude or 1e9
								if xa < 30 then table.insert(gan, ("%s %.1f/%.0f"):format(k:GetFullName(), xa, k.MaxActivationDistance)) end
							end
						end
						return "|gần: " .. table.concat(gan, ", ") .. "|bật " .. tostring(pr.Enabled)
					end)()
				end
			end
			return "không có nút " .. secs[2]
		end
		local o = m:FindFirstChild("Hinh")
		for ten in (secs[2] or ""):gmatch("[^/]+") do o = o and o:FindFirstChild(ten) end
		if not o then return "không có " .. tostring(secs[2]) end
		local p = o:IsA("BasePart") and o or o:FindFirstChildWhichIsA("BasePart", true)
		local an, n = 0, 0
		for _, d in o:GetDescendants() do if d:IsA("BasePart") then n += 1; an += d.LocalTransparencyModifier > 0.9 and 1 or 0 end end
		return { cf = p.CFrame, an = n > 0 and an / n or p.Transparency, v = p.AssemblyLinearVelocity, toi = me.Character.HumanoidRootPart.Position }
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
