-- Autotest cơ quan đã gắn trong Map 1. Place test phải ghép Map 1 vào trước: tools/map1/ghep-thu.mjs. Đi thử từng món đúng chỗ của nó trên map thật.
local C = require(game:GetService("ReplicatedStorage").Shared.CoQuanLogic)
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
	check("đọc hết thẻ, không mốc nào sai", #CoQuan.bad == 0 and #(by.CuaTat or {}) == 2 and #(by.BaoDong or {}) == 9 and #(by.BanDap or {}) == 10, table.concat(CoQuan.bad, "; ") .. table.concat(n, ", "))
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

	for _, e in by.CuaTat do
		local look, c = flat(e.cf.LookVector).Unit, e.cf.Position
		local low = c - Vector3.new(0, e.size.Y / 2, 0)
		check(ten(e) .. ": đóng thì hai phía đều không qua được", not qua(e, 1) and not qua(e, -1), pos())
		go(low - look * 5, c)
		check(ten(e) .. ": phía trong thấy lời nhắc rút then", until_(function() return may("nhac", e.model.Name) == "NeoTrong" end, 3), may("nhac", e.model.Name))
		chup("dong-" .. ten(e), c + look * 34 + Vector3.new(6, 2 - e.size.Y / 4, 0), c)
		may("bam", e.model.Name, "NeoTrong")
		check(ten(e) .. ": mở từ trong được", until_(function() return e.open end, 2))
		task.wait(1.5)
		check(ten(e) .. ": mở rồi đi xuyên qua được cả hai chiều", qua(e, 1) and qua(e, -1), pos())
	end

	local cua, can = by.Cua[1], by.CanGat[1]
	check("Đồn Canh: cổng đóng thì không qua được", not qua(cua, 1) and not qua(cua, -1))
	go(can.cf.Position + can.cf.LookVector * 5, can.cf.Position)
	chup("cong-don", cua.cf.Position + Vector3.new(20, 5, -52), cua.cf.Position)
	may("bam", can.model.Name, "Neo")
	check("Đồn Canh: gạt cần thì cổng mở", until_(function() return cua.open end, 2))
	task.wait(1.2)
	check("Đồn Canh: cổng mở thì đi qua được", qua(cua, 1) and qua(cua, -1))

	for i, e in table.clone(by.TuongNut) do -- vỡ thì nó tự rút khỏi danh sách
		local kin = not qua(e, 1) and not qua(e, -1)
		local look, c = flat(e.cf.LookVector).Unit, e.cf.Position
		go(c - Vector3.new(0, 6, 0) + look * 5, c)
		if i == 1 or i == 3 then
			chup("tuong-" .. i, c + look * 24 + Vector3.new(0, 4, 0), c)
		end
		for _ = 1, 3 do
			if e.left > 0 then
				Fight.refill(p)
				Fight.act(p, "heavy", Fight.clock(), math.atan2(-(c - pos()).X, -(c - pos()).Z))
				task.wait(1.7)
			end
		end
		check(ten(e) .. ": bịt kín ngõ, đòn nặng thì vỡ, vỡ rồi đi qua được", kin and e.left == 0 and qua(e, 1), ("kín %s còn %d"):format(tostring(kin), e.left))
	end

	for i, e in by.BanDap do
		local lo = e.to[1]
		local c = e.cf.Position
		go(c + flat(e.cf.LookVector).Unit * -9, c, 1.4)
		if i == 1 or i == 5 then
			local side = lo.cf.RightVector
			chup("bay-" .. ten(e), c + side * 26 + Vector3.new(0, 13, 0), (c + lo.cf.Position) / 2)
		end
		Fight.refill(p)
		go(c, lo.cf.Position, 0.1)
		local hp = me().f.hp
		check(ten(e) .. ": giẫm lên, đứng yên thì trúng tên", until_(function() return me().f.hp < hp end, 3.5), e.trap.state)
	end

	for _, e in by.DenTru do
		local c = e.cf.Position
		go(c + Vector3.new(4, -4, 0), c)
		may("bam", e.model.Name, "Neo")
		check(ten(e) .. ": thắp được, soi ra bẫy", mem[e.key] == true and until_(function() return may("soi") >= 2 end, 4), may("soi"))
	end

	for i, e in by.BaoDong do
		local look, c = flat(e.cf.LookVector).Unit, e.cf.Position
		go(c - look * 14, c, 1.5) -- sau lưng nó
		local ra = until_(function() return e.mob ~= nil end, 4)
		local lech = ra and math.abs(e.mob.y - (c.Y - 3)) or 99
		go(c + look * 20, c, 0.3)
		local nghi = until_(function() return may("mat") >= 1 end, 4)
		if i == 1 or i == 5 then
			chup("canh-" .. ten(e), c + look * 26 + Vector3.new(5, 9, 0), c)
		end
		check(ten(e) .. ": ra đứng trên đất, thấy người trước mặt thì nghi", ra and lech < 1.5 and nghi, ("ra %s lệch %.1f nghi %s"):format(tostring(ra), lech, tostring(nghi)))
		if e.mob then Mobs.remove(e.mob) end
		mem[e.key] = true
		go(c + look * 60, c, 0.6)
	end

	local anh = nil
	for _, e in by.Khu do
		local c = e.cf.Position
		local cho = ({ TrongThanh = Vector3.new(6, 2, 480), Thap = Vector3.new(14, 42, 110), MoDa = Vector3.new(944, -26, -626) })[e.o.ten] or Vector3.new(c.X + 14, 6, c.Z + 14)
		go(cho, c, 0.5)
		check(ten(e) .. ": trời đổi, có tiếng", until_(function() return may("troi") and may("khu") == e.o.ten and may("tieng") ~= nil end, 9), tostring(may("khu")) .. " " .. tostring(may("tieng")) .. " " .. tostring(pos()))
		task.wait(3)
		local c2 = may("chung")
		if c2.thoiTiet then -- place có script thời tiết của map: hai bên không giành ánh sáng, cùng nhóm âm lượng
			anh = anh or c2.anh
			check(ten(e) .. ": chạy chung thời tiết, Lighting không ai đổi", c2.khuMau and c2.chop and c2.anh == anh, c2.anh)
			local a, b = c2.Mua or { to = 0 }, c2.NenKhu or { to = 0 }
			check(ten(e) .. ": mưa và tiếng khu cùng nhóm Tieng", a.nhom == "Tieng" and b.nhom == "Tieng", tostring(a.nhom) .. " " .. tostring(b.nhom))
			print(("[AUTOTEST] DO TIENG %s mưa %.1f (âm lượng %.2f) khu %.1f (âm lượng %.2f)"):format(ten(e), a.to, a.volume or 0, b.to, b.volume or 0))
		end
	end
end
