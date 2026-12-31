-- Dựng cảnh để chụp hình Map 3 bằng Studio mở trên màn hình thật (không phải bài thử, chạy ẩn thì ảnh trống).
-- Đặt workspace:SetAttribute("Canh", "hom" | "ho" | "nong" | "quai" | "di:x,y,z" | "ban" | "xong") từ phía server để đổi cảnh; xong cảnh thì in "CANH <tên>".
local RS = game:GetService("ReplicatedStorage")
local MatDat = require(RS.Shared.MatDat)
local D = require(RS.Shared.BanDoDam)

return function(t)
	local Fight, Run, Mobs, Loot, p = t.Fight, t.Run, t.Mobs, t.Loot, t.p
	local CanhGac, Fog, Nuoc = require(script.Parent.CanhGac), require(script.Parent.Fog), require(script.Parent.Nuoc)
	local function me() return (Fight.debug())[p] end
	t.check("vào ngày 1", t.until_(function() return Run.stage == "day" and me() and me().root end, 90), Run.stage)
	task.wait(1)
	local function dauNgay() Run.startAt = Fight.clock() Fog.start(Run.plan, Run.startAt) end -- sương về lúc đầu ngày. Đừng Fog.stop: bản đồ nhỏ, đồng hồ ẩn theo
	local ray = RaycastParams.new()
	ray.FilterType, ray.RespectCanCollide, ray.IgnoreWater = Enum.RaycastFilterType.Include, true, true
	ray.FilterDescendantsInstances = MatDat.list()
	local function dat(x, z) local h = workspace:Raycast(Vector3.new(x, 90, z), Vector3.new(0, -160, 0), ray) return h and h.Position.Y end
	local function go(x, y, z, nx, nz)
		pcall(p.RequestStreamAroundAsync, p, Vector3.new(x, y, z), 5)
		local at = Vector3.new(x, y + 3.2, z)
		Fight.revive(p, nx and CFrame.lookAt(at, Vector3.new(nx, at.Y, nz)) or CFrame.new(at))
		Fight.refill(p)
		me().f.invulnUntil = math.huge
		task.wait(0.5)
	end
	local function cam(x, y, z, nx, nz, lui, cao) -- máy quay sau lưng người, nhìn về (nx, nz)
		local d = Vector3.new(nx - x, 0, nz - z).Unit
		workspace:SetAttribute("CamL", Vector3.new(x, y + 2, z) + d * 12)
		workspace:SetAttribute("CamP", Vector3.new(x, y + cao, z) - d * lui + Vector3.new(-d.Z, 0, d.X) * 7)
	end
	local lam = {}
	local daHa = {} -- boss đã hạ ở lần chụp trước
	function lam.hom()
		for _, g in CanhGac.debug() do
			if g.what == "trai" or g.y < 0 or daHa[g.id] then continue end
			daHa[g.id] = true
			go(g.x + 16, g.y, g.z, g.x, g.z)
			t.until_(function() return g.men[1].m ~= nil end, 6)
			task.wait(2)
			for _, o in g.men do if o.m then Mobs.strike(p, o.m, { damage = 1e7, poise = 0 }, Fight.clock(), o.m.x, o.m.z) end end
			task.wait(0.35)
			for _, h in select(4, Loot.debug()) do
				if math.abs(h.x - g.x) + math.abs(h.z - g.z) > 60 then continue end -- hòm của boss khác
				local x, z = (h.x + g.x) / 2, (h.z + g.z) / 2
				workspace:SetAttribute("CamL", Vector3.new(x, h.y + 2.5, z))
				workspace:SetAttribute("CamP", Vector3.new(g.x + 26, h.y + 13, g.z + 12))
				return ("%s hòm %.0f %.1f %.0f"):format(g.id, h.x, h.y, h.z)
			end
			return "không có hòm " .. g.id
		end
		return "không có boss"
	end
	function lam.ho()
		Nuoc.doi("cao")
		local s
		for _, o in workspace.BanDo.Moc:GetChildren() do if o:IsA("BasePart") and o.Name:match("^Ruong") and o.Position.Y < -20 then s = s or o.Position end end
		local b = Nuoc.bo(s.X, s.Z, true)
		go(b.X, b.Y, b.Z, 450, 450)
		cam(b.X, b.Y, b.Z, 450, 450, 26, 17)
		return ("bờ %s, hồ %s"):format(tostring(b), tostring(s))
	end
	function lam.nong()
		Nuoc.doi("cao")
		for _, o in D.TANG do
			if o.loai ~= "nong" then continue end
			for _, v in o.vung do
				for k = 1, 12 do
					local x, z = v[1] + math.cos(k) * 25, v[2] + math.sin(k) * 25
					local y = dat(x, z)
					if y and y > 0.8 and y < 3.2 then go(x, y, z, v[1], v[2]) cam(x, y, z, v[1], v[2], 15, 7) return ("%s %.0f %.1f %.0f"):format(o.ten, x, y, z) end
				end
			end
		end
		return "không thấy chỗ nông"
	end
	function lam.ban() -- giữa sân boss, để chụp bản đồ nhỏ
		local s = workspace.BanDo.Moc.SanBoss1.Position
		go(s.X, s.Y, s.Z)
		return tostring(s)
	end
	function lam.quai()
		local g = me().root.Position
		workspace:SetAttribute("CamL", Vector3.new(g.X, g.Y - 1, g.Z - 6))
		workspace:SetAttribute("CamP", Vector3.new(g.X + 17, g.Y + 11, g.Z + 9))
		local m = Mobs.spawn(workspace:GetAttribute("Con") or "CuaMangMo", g.X, g.Y - 3, g.Z - (workspace:GetAttribute("Xa") or 9), { target = p, yaw = math.pi })
		return m and "ra" or "không ra"
	end
	workspace:SetAttribute("Canh", "")
	print("[AUTOTEST] CANH san-sang")
	while true do
		local c = workspace:GetAttribute("Canh")
		if c == "xong" then break end
		if c ~= "" then
			workspace:SetAttribute("Canh", "")
			workspace:SetAttribute("CamP", nil)
			dauNgay()
			local a, b, d = c:match("^di:([^,]+),([^,]+),([^,]+)$")
			local ok, kq
			if a then ok, kq = pcall(go, tonumber(a), tonumber(b), tonumber(d)) else ok, kq = pcall(lam[c]) end
			print("[AUTOTEST] CANH " .. c .. " | " .. tostring(ok) .. " | " .. tostring(kq))
			workspace:SetAttribute("KetQua", c .. " | " .. tostring(kq))
		end
		if me() and me().f then me().f.invulnUntil = math.huge end
		task.wait(0.1)
	end
end
