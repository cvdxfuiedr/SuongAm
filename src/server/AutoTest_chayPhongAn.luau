-- Autotest phòng ẩn của Map 1: tường giả, rương, quái canh, thử đúng chỗ trên map thật. Place test phải ghép Map 1 trước như chayMap1CQ.
local CoQuan = require(script.Parent.CoQuan)
local Fog = require(script.Parent.Fog)

return function(t)
	local check, until_, Fight, Run, Mobs, Loot, p = t.check, t.until_, t.Fight, t.Run, t.Mobs, t.Loot, t.p
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "ThuCoQuan", game:GetService("ReplicatedStorage")
	local function may(...) return rf:InvokeClient(p, ...) end
	local function me() return (Fight.debug())[p] end
	local map1 = workspace:FindFirstChild("Map1")
	check("place có Map 1", map1 ~= nil)
	if not map1 then return end
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 70), Run.stage)
	task.wait(1.5)
	Fog.stop()
	Mobs.clear()
	local hinh = workspace.BanDo.Hinh -- cất map cũ, cho Map 1 vào đúng chỗ code coi là đất
	hinh:ClearAllChildren()
	workspace.BanDo.CongTrinh:ClearAllChildren()
	map1.Parent = hinh
	CoQuan.start(1)
	local _, by, mem = CoQuan.debug()
	local n = {}
	for k, l in by do table.insert(n, k .. " " .. #l) end
	check("đọc hết thẻ, không mốc nào sai", #CoQuan.bad == 0, table.concat(CoQuan.bad, "; ") .. table.concat(n, ", "))
	local ray = RaycastParams.new()
	ray.RespectCanCollide = true
	local function go(pos: Vector3, look: Vector3, wait: number?) -- đặt chân xuống đúng mặt đất ở đó
		ray.FilterDescendantsInstances = { p.Character }
		local hit = workspace:Raycast(pos + Vector3.new(0, 5, 0), Vector3.new(0, -30, 0), ray)
		local foot = hit and hit.Position or pos
		Fight.revive(p, CFrame.lookAt(foot, Vector3.new(look.X, foot.Y, look.Z)))
		task.wait(wait or 1.2)
		return foot
	end
	local function pos() return p.Character.HumanoidRootPart.Position end
	local function flat(v: Vector3) return v * Vector3.new(1, 0, 1) end
	local function ten(e) return e.src.Name end
	local cham = game:GetService("ServerStorage").AutoTestRequest:GetAttribute("Cham")
	local function chup(name, from: Vector3, to: Vector3)
		if cham then
			may("cam", from, to)
			print("[AUTOTEST] CHUP " .. name)
			task.wait(cham)
			may("quayve")
		end
	end
	-- đi bộ thẳng từ a sang b, trả về đã qua mặt phẳng của cửa chưa
	local function qua(e, side: number): boolean
		local look, c = flat(e.cf.LookVector).Unit, e.cf.Position
		local low = c - Vector3.new(0, e.size.Y / 2, 0)
		go(low + look * 7 * side, c)
		may("di", -look * side, 1.1)
		return (pos() - c):Dot(look) * side < -1
	end

	-- ===== phòng ẩn =====
	local function daMo(e) return Loot.debug()[p].opened[e.model.Name] == true end
	check("phòng ẩn: đủ 2 tường giả, 7 rương, 1 quái canh", #(by.TuongGia or {}) == 2 and #(by.RuongAn or {}) == 7 and #(by.QuaiAn or {}) == 1, ("%d %d %d"):format(#(by.TuongGia or {}), #(by.RuongAn or {}), #(by.QuaiAn or {})))
	for i, e in table.clone(by.TuongGia or {}) do
		local look, c = flat(e.cf.LookVector).Unit, e.cf.Position
		local low = c - Vector3.new(0, e.size.Y / 2, 0)
		local kin = not qua(e, 1)
		go(low + look * 5, c)
		if i == 1 then chup("tuonggia-" .. ten(e), c + look * 16 + Vector3.new(0, 3, 0), c) end
		Fight.refill(p)
		Fight.act(p, "light", Fight.clock(), math.atan2(look.X, look.Z))
		task.wait(0.9)
		check(ten(e) .. ": chặn thật, đánh thường một cái là tan, đi vào được", kin and mem[e.key] == true and e.model.Parent == nil and qua(e, 1), ("kín %s tan %s"):format(tostring(kin), tostring(mem[e.key])))
	end
	for i, e in by.RuongAn or {} do
		local look, c = flat(e.cf.LookVector).Unit, e.cf.Position
		local low = c - Vector3.new(0, 1.5, 0)
		local m = e.model
		local lun = math.abs(m:GetBoundingBox().Position.Y - c.Y)
		-- đứng xa hơn 20 stud mà bấm
		Fight.revive(p, CFrame.new(low + Vector3.new(0, 60, 0)))
		p.Character.HumanoidRootPart.Anchored = true
		task.wait(1.2)
		may("moruong", m.Name)
		local xa = daMo(e)
		p.Character.HumanoidRootPart.Anchored = false
		-- bên kia vách: tìm hướng có vách trong 8 stud, đứng ngay sau vách
		ray.FilterDescendantsInstances = { p.Character, m }
		local vach, lo
		for a = 0, 345, 15 do
			local d = CFrame.Angles(0, math.rad(a), 0).LookVector
			local h = workspace:Raycast(c + Vector3.new(0, 2.5, 0), d * 6, ray)
			for _, xa2 in h and { 8, 10.5, 13 } or {} do
				local cho = c + Vector3.new(0, 1.5, 0) + d * xa2
				if not vach and not Mobs.env.see(cho.X, low.Y, cho.Z, c.X, low.Y, c.Z) then vach = cho end
			end
		end
		if vach then
			Fight.revive(p, CFrame.new(vach))
			p.Character.HumanoidRootPart.Anchored = true
			task.wait(1.2)
			lo = may("ruong", m.Name)
			may("moruong", m.Name)
			p.Character.HumanoidRootPart.Anchored = false
		end
		local xuyen = daMo(e)
		go(low + look * 5, c, 1.4)
		local r = may("ruong", m.Name)
		if i <= 4 then chup("ruong-" .. ten(e), c + look * 11 + Vector3.new(0, 5, 0), c) end
		local dom = Loot.state(p).souls
		may("moruong", m.Name)
		local mo = until_(function() return daMo(e) end, 2)
		local duoc = Loot.state(p).souls - dom
		local sau = Loot.state(p).souls
		may("moruong", m.Name)
		check(ten(e) .. ": đứng trước thì mở được, có đồ, rương nằm đúng sàn", mo and r.hien and duoc > 0 and lun < 1.2, ("hiện %s Đốm %d lệch %.1f bậc %s kiểu %s"):format(tostring(r.hien), duoc, lun, tostring(m:GetAttribute("Bac")), tostring(m:GetAttribute("Kieu"))))
		check(ten(e) .. ": từ xa, từ bên kia vách không mở được, không lộ lời nhắc và cột sáng", not xa and not xuyen and (not lo or not lo.hien) and not r.cot, ("xa %s xuyên %s vách %s hiện %s kèm %s"):format(tostring(xa), tostring(xuyen), tostring(vach ~= nil), tostring(lo and lo.hien), r.them))
		check(ten(e) .. ": bấm lần hai không được thêm", Loot.state(p).souls == sau)
	end
	for _, e in by.QuaiAn or {} do
		local look, c = flat(e.cf.LookVector).Unit, e.cf.Position
		Mobs.clear()
		go(c + look * 14 - Vector3.new(0, 3, 0), c, 0.2)
		local ra = until_(function() return e.mob ~= nil end, 4)
		local lech = ra and math.abs(e.mob.y - (c.Y - 3)) or 99
		me().f.invulnUntil = math.huge
		chup("quai-an", c + look * 20 + Vector3.new(0, 6, 0), c)
		check(ten(e) .. ": quái canh đứng trên sàn, thấy người thì đánh", ra and lech < 1.5 and until_(function() return e.mob and e.mob.state ~= "idle" end, 6), ("%s lệch %.1f"):format(ra and e.mob.kind or "không ra", lech))
		if e.mob then Mobs.strike(p, e.mob, { damage = 99999, poise = 0 }, Fight.clock(), c.X, c.Z) end
		check(ten(e) .. ": hạ rồi thì thôi hẳn", until_(function() return mem[e.key] == true end, 3) and not until_(function() return e.mob ~= nil end, 2))
		me().f.invulnUntil = 0
	end
	do -- sang ngày hôm sau: tường đã tan vẫn mở, rương đã mở vẫn là đã mở
		CoQuan.start(2)
		local con = 0
		for _, e in by.RuongAn or {} do con += daMo(e) and 1 or 0 end
		check("phòng ẩn ngày 2: tường vẫn mở, rương không mở lại được, quái không sống lại", #(by.TuongGia or {}) == 0 and con == 7 and until_(function() return true end, 1) and by.QuaiAn[1].mob == nil, con)
	end
end
