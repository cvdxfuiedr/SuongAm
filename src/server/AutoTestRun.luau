-- Autotest trận chạy sương, chỉ chạy trong place test. Phần: "chayA1" đồ họa + sân, "chayA2" sương, "chayD" chạy bộ khắp map, "chayB" quái + đồ, "chayC" giao diện + đêm + tổng kết,
-- "xem1" / "xem2": dựng cảnh để chụp hình (tools/autotest.ps1 -Phan xem1 -Chup).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StudioTestService = game:GetService("StudioTestService")
local Shared = ReplicatedStorage.Shared
local C = require(Shared.CombatConfig)
local R = require(Shared.RunConfig)
local B = require(Shared.BossConfig)
local FogLogic = require(Shared.FogLogic)
local MobConfig = require(Shared.MobConfig)
local ArtNames = require(Shared.ArtNames)
local A = {}

function A.run(Fight, Run)
	local Fog, Mobs, Loot = require(script.Parent.Fog), require(script.Parent.Mobs), require(script.Parent.Loot)
	local only = game:GetService("ServerStorage").AutoTestRequest:GetAttribute("Phan") or ""
	if not workspace.BanDo:FindFirstChild("Hinh") then -- nhiều bài dựng sàn thử ở đây: nằm trong BanDo thì được tính là đất
		local f = Instance.new("Folder")
		f.Name, f.Parent = "Hinh", workspace.BanDo
	end
	local pass, fail = 0, 0
	local function check(name, ok, d)
		if ok then pass += 1 else fail += 1 end
		print(("[AUTOTEST] %s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
	end
	local function until_(fn, secs)
		local t = os.clock()
		while os.clock() - t < secs do
			if fn() then return true end
			task.wait()
		end
		return false
	end
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "ThuNghiem", ReplicatedStorage
	local ready, readyBy = false, {}
	ReplicatedStorage.Mang.HanhDong.OnServerEvent:Connect(function(who, m)
		if m == "testReady" then ready, readyBy[who] = true, true end
	end)
	local shot = function(name, who: Player?)
		task.wait(0.4)
		local json = ReplicatedStorage.ThuNghiem:InvokeClient(who or game:GetService("Players"):GetPlayers()[1], "scene")
		local n = math.ceil(#json / 900)
		for i = 1, n do
			print(("[CANH] %s %d/%d %s"):format(name, i, n, json:sub((i - 1) * 900 + 1, i * 900)))
		end
		task.wait(0.2)
	end
	local ok, err = xpcall(function()
		check("client sẵn sàng", until_(function() return ready end, 40))
		local p = Players:GetPlayers()[1]
		local function ask(...) return rf:InvokeClient(p, ...) end
		if only:sub(1, 4) ~= "tran" then
			Run.forceBoss = "KeGacChuong" -- các phần này ép đòn của Kẻ Gác Chuông, trận sau bốc ra Cặp Chó Xích thì hỏng
		end
		local rieng = script.Parent:FindFirstChild("AutoTest_" .. only) or script.Parent:FindFirstChild("AutoTest_" .. only:gsub("^(chayMap[23])%u$", "%1")) -- mỗi phần mới 1 file riêng, khỏi sửa chung file này
		if only == "chayM1do" then
			rieng = script.Parent:FindFirstChild("AutoTest_chayM1") -- cùng một file, chỉ phần đo mốc
		end
		if rieng then
			require(rieng)({ check = check, until_ = until_, ask = ask, Fight = Fight, Run = Run, Mobs = Mobs, Loot = Loot, p = p, rf = rf, shot = shot })
			return
		end
		if only:sub(1, 5) == "tranN" then
			require(script.Parent.AutoTestNhom)[only == "tranNP" and "hero" or "tran"]({ check = check, until_ = until_, Fight = Fight, Run = Run, Loot = Loot, rf = rf, moi = only == "tranNB", readyCount = function()
				local n = 0
				for _ in readyBy do n += 1 end
				return n
			end })
			return
		end
		if only:sub(1, 4) == "tran" then
			require(script.Parent.AutoTestTran).run(only, { check = check, until_ = until_, ask = ask, Fight = Fight, Run = Run, Mobs = Mobs, Loot = Loot, p = p, shot = shot })
			return
		end
		check("vào ngày 1", until_(function() return Run.stage == "day" end, 12), Run.stage)
		task.wait(1)
		local moc = workspace.BanDo.Moc
		local function me() return (Fight.debug())[p] end
		local function put(x, z, face: Vector3?)
			local open = require(script.Parent.DatDung).gan(x, z) or Vector3.new(x, 0, z) -- chỗ trống gần nhất trên mặt đất, không phải mái nhà
			local at = open + Vector3.new(0, 3.2, 0)
			pcall(p.RequestStreamAroundAsync, p, at, 5)
			p.Character:PivotTo(face and CFrame.lookAt(at, Vector3.new(face.X, at.Y, face.Z)) or CFrame.new(at))
			task.wait(0.4)
		end
		local function camp(kind: string): any
			for _, m in Mobs.list() do
				if m.kind == kind and not m.elite then
					return m
				end
			end
			local at = Run.site.Position -- map lớn: quái chỉ ra khi có người tới gần, nên gọi 1 con ở sân boss trống
			return Mobs.spawn(kind, at.X, at.Y, at.Z, { bac = 1, thuong = true })
		end
		-- dọn mấy con đứng cạnh để chỉ còn m đánh mình. Con cuối của mỗi loại thì để lại cho bài sau
		local function alone(m)
			local count, near = {}, {}
			for _, o in Mobs.list() do
				count[o.kind] = (count[o.kind] or 0) + 1
				if o ~= m and (o.x - m.x) ^ 2 + (o.z - m.z) ^ 2 < 70 ^ 2 then
					table.insert(near, o)
				end
			end
			for _, o in near do
				if count[o.kind] > 1 then
					count[o.kind] -= 1
					Mobs.remove(o)
				end
			end
		end

		if only:sub(1, 5) == "chayN" then
			require(script.Parent.AutoTestNhom).run(only, { check = check, until_ = until_, Fight = Fight, Run = Run, Mobs = Mobs, Loot = Loot, rf = rf, shot = shot, readyCount = function()
				local n = 0
				for _ in readyBy do n += 1 end
				return n
			end })
		elseif only == "chayA1" then
			for file, names in { BanDo = ArtNames.MOC, Quai = ArtNames.QUAI, DoVat = ArtNames.DO_VAT, VuKhiMoi = ArtNames.VU_KHI_MOI } do
				local miss = ArtNames.missing(file == "BanDo" and workspace.BanDo or ReplicatedStorage.DoHoa:FindFirstChild(file), names)
				check("đồ họa đủ tên: " .. file, #miss == 0, table.concat(miss, ","))
			end
			local at = workspace.SanDau.TamSan.Position
			check("sân boss dời đúng mốc", (at - Run.site.Position).Magnitude < 0.1, Run.site.Name)
			local open = true
			for _, d in workspace.SanDau:GetDescendants() do
				if d:IsA("BasePart") and d.CanCollide then open = false end
			end
			check("ban ngày sân boss mở toang", open)
			local start = me().root.Position
			check("xuất phát trong map, đứng trên đất", math.abs(start.X - moc.TamBanDo.Position.X) < R.HALF and math.abs(start.Z - moc.TamBanDo.Position.Z) < R.HALF and start.Y > -30 and start.Y < 48, start)
		elseif only == "chayD" then
			local mid = moc.TamBanDo.Position
			local v1 = ask("runTo", mid, 1.6)
			check("ngoài giao tranh tự chạy nhanh", v1.top > 25 and v1.top < 31, ("%.1f stud/giây"):format(v1.top))
			-- đi từ chỗ xuất phát tới sân boss bằng chân: có mắc kẹt không
			-- máy khách chỉ có map quanh mình nên đi một chặng 200 stud (quãng xa xem ở chayMap)
			for i = 1, 6 do -- đường thẳng nào quanh đó cũng được, miễn có hướng chạy thông 200 stud
				local s, r = moc["XuatPhat" .. i].Position, nil
				local to = moc.TamBanDo.Position - s
				for _, turn in { 0, 30, -30, 60, -60 } do
					put(s.X, s.Z)
					Mobs.clear()
					Fight.refill(p)
					r = ask("walk", s + CFrame.Angles(0, math.rad(turn), 0):VectorToWorldSpace(Vector3.new(to.X, 0, to.Z).Unit) * 200, 200 / 28 * 1.5 + 2)
					if r.left < 25 then break end
				end
				check(("chạy bộ từ XuatPhat%d vào trong map"):format(i), r.left < 25, ("còn %.0f/200 stud, %.0f giây"):format(r.left, r.secs))
			end
		elseif only == "chayA2" then
			local mid = moc.TamBanDo.Position
			Fight.refill(p)
			local s = Fog.state(Fight.clock())
			check("có trạng thái sương", s ~= nil and s.r > 100, s and s.stage)
			Run.startAt = Fight.clock() - R.DAY[3].till - 5 -- nhảy tới lúc thu xong vòng 1
			Fog.start(Run.plan, Run.startAt)
			task.wait(0.5)
			s = Fog.state(Fight.clock())
			check("vòng 1 thu xong", math.abs(s.r - R.R1) < 3, ("%.0f %s"):format(s.r, s.stage))
			put(s.x, s.z + 5)
			Fight.refill(p) -- lúc nhảy giờ có thể đang đứng ngoài vòng
			task.wait(0.3)
			local h0 = me().f.hp
			task.wait(2)
			check("trong vùng sáng không mất máu", me().f.hp == h0, me().f.hp)
			local dir = Vector3.new(mid.X - s.x, 0, mid.Z - s.z)
			dir = dir.Magnitude > 1 and dir.Unit or Vector3.xAxis
			local out = Vector3.new(s.x, 0, s.z) + dir * (s.r + 25)
			put(out.X, out.Z)
			Mobs.clear()
			h0 = me().f.hp
			task.wait(3)
			local lost = h0 - me().f.hp
			check("vòng 1, vừa vào sương: mất khoảng 0,5% mỗi giây", lost >= 3 and lost <= 12, lost)
			Fight.refill(p).hp = 5
			check("gục vì sương", until_(function() return me().f.dead end, 4))
			check("dậy ở vùng sáng", until_(function() return not me().f.dead end, 8) and FogLogic.outside(Fog.state(Fight.clock()), me().root.Position.X, me().root.Position.Z) < 0, me().root.Position)
			local st = ask("status")
			check("client dậy theo", not st.dead and st.hp == me().f.hp, st.hp)
			-- chết kiểu Roblox (nút Reset): phải tính là gục, trận vẫn còn nguyên
			local old, began = p.Character, Run.startAt
			old.Humanoid.Health = 0
			check("tự sát kiểu Reset thì tính là gục", until_(function() return me().f.dead end, 2))
			check("nạp lại nhân vật, trận vẫn còn", until_(function() return p.Character ~= old and me().root and me().root.Parent and not me().f.dead end, 12) and Run.stage == "day" and Run.startAt == began, Run.stage)
			task.wait(1)
			local w = p.Character:FindFirstChild("VuKhi")
			check("nhân vật mới vẫn cầm vũ khí", w and (w:FindFirstChild("Cam", true).Position - p.Character.RightHand.Position).Magnitude < 1)
			print(("[AUTOTEST] khung hình client: %.0f"):format(st.fps))
		elseif only == "chayB" then
			require(script.Parent.CanhGac).NEAR = 0 -- quái canh địa điểm thì bài chayDo9 lo
			Mobs.clear()
			pcall(p.RequestStreamAroundAsync, p, Run.site.Position, 6)
			put(Run.site.Position.X, Run.site.Position.Z + 20)
			task.wait(1)
			-- đánh từng loại
			for _, kind in ArtNames.QUAI do
				local m = camp(kind)
				check("có " .. kind, m ~= nil)
				if m then
					alone(m)
					Fight.refill(p)
					put(m.x, m.z + 9, Vector3.new(m.x, 0, m.z))
					check(kind .. ": thấy người thì vào đánh", until_(function() return Mobs.engaged(p) end, 5))
					check(kind .. ": client dựng hình", until_(function() return ask("mobSeen", m.id) end, 4))
					-- phải là đòn của chính loại này (trong trại còn con khác đánh chen vào)
					local seen = {}
					Fight.lastResult = nil
					local hit = until_(function()
						if me().f.hp < 120 then Fight.refill(p) end
						local x = Fight.lastResult
						if x then
							table.insert(seen, x.attack .. " " .. x.result)
							Fight.lastResult = nil
							-- "tough": Tiên Phong giữa đám đông mất máu mà không bị ngắt
							return (x.result == "hit" or x.result == "tough") and MobConfig.KINDS[kind].attacks[x.attack] ~= nil
						end
						return false
					end, 15)
					local at = me().root.Position
					check(kind .. ": đứng yên thì ăn đòn", hit, ("%s | %s, quái (%.0f %.0f %.0f), người (%.0f %.0f %.0f)"):format(table.concat(seen, ", "), tostring(m.state), m.x, m.y, m.z, at.X, at.Y, at.Z))
					local id, t0 = m.id, os.clock()
					local dead = until_(function()
						local x = Mobs.list()[id]
						if not x or x.hp <= 0 then return true end
						if me().f.hp < 150 then Fight.refill(p) end
						ask("chase", id)
						return false
					end, 25)
					check(kind .. ": đánh chết được bằng nút Đánh", dead, ("%.1f giây"):format(os.clock() - t0))
				end
			end
			-- né và đỡ đòn quái
			local m = camp("LinhDaoNgu")
			if m then
				local tally = {}
				for _, how in { "Ne", "Do" } do
					for _ = 1, 4 do
						Fight.refill(p)
						if not Mobs.list()[m.id] then m = camp("LinhDaoNgu") end
						alone(m)
						put(m.x, m.z + 6, Vector3.new(m.x, 0, m.z))
						Fight.lastResult = nil
						local pressed = ask("mobReact", how)
						until_(function() return Fight.lastResult ~= nil end, 1.2)
						local r = Fight.lastResult and Fight.lastResult.result or "không chạm"
						tally[how .. " " .. r] = (tally[how .. " " .. r] or 0) + 1
						local x = Fight.lastResult
						if x and how == "Do" then
							print(("[AUTOTEST] đỡ: %s %s | bấm đỡ trước lúc trúng %.2f | quay mặt %s | chờ %.2f khựng %.2f | bot bấm trước %s"):format(r, tostring(x.attack), x.guardAgo, tostring(x.facing), x.waited, x.hitch, tostring(pressed)))
						end
					end
				end
				local text = {}
				for k, v in tally do table.insert(text, k .. " x" .. v) end
				check("né được đòn quái", ((tally["Ne dodge"] or 0) + (tally["Ne không chạm"] or 0)) >= 3, table.concat(text, ", "))
				check("đỡ được đòn quái", ((tally["Do parry"] or 0) + (tally["Do block"] or 0)) >= 3)
			end
			Mobs.clear()
			-- đồ
			local sum = Loot.summary(p)
			check("hạ quái được Đốm Sáng", sum.kills >= 3 and sum.souls > 0, ("%d mạng, %d đốm"):format(sum.kills, sum.souls))
			A.loot(check, until_, ask, put, p, Fight, Run, Loot, Mobs, me)
		elseif only == "chayC" then
			for _, z in { { 667, 317 }, { 740, 302 }, { 844, 332 } } do
				for _, code in { "vi", "en" } do
					local bad = ask("phone", z[1], z[2], code)
					check(("giao diện điện thoại %dx%d tiếng %s"):format(z[1], z[2], code), bad == "", bad)
				end
			end
			Run.startAt -= R.DAY[#R.DAY].at - 2
			Fog.start(Run.plan, Run.startAt)
			check("hết ngày thì sang đêm", until_(function() return Run.stage == "night" end, 6), Run.stage)
			task.wait(1)
			local _, boss = Fight.debug()
			check("boss ra, trâu hơn bản thử", boss and boss.maxHp == B.HP * require(Shared.NightConfig)[1].hp, boss and boss.maxHp)
			local d = me().root.Position - workspace.SanDau.TamSan.Position
			check("người được đưa vào sân", math.abs(d.X) < 48 and math.abs(d.Z) < 48, d)
			check("hết quái, hết sương", next(Mobs.list()) == nil and workspace:GetAttribute("CoBoss") == true)
			check("client thấy boss", until_(function() return ask("status").boss ~= "none" end, 3))
			Fight.refill(p)
			Fight.setBoss({ hp = 5, state = "recover", untilT = Fight.clock() + 99, x = d.X, z = d.Z - 6 })
			task.wait(0.8)
			ask("tap", "Danh")
			check("hạ boss đêm 1 thì bình minh", until_(function() return Run.stage == "dawn" end, 4), Run.stage)
			Run.startMatch()
			task.wait(1)
			check("trận mới xóa cấp cũ", Loot.summary(p).level == 1 and me().f.hpMax == math.floor(C.HP * require(Shared.NhanVat).LIST[me().f.mods.hero].mods.hpMax + 0.5) and me().f.hp == me().f.hpMax, ("cấp %d, máu %d/%d"):format(Loot.summary(p).level, me().f.hp, me().f.hpMax))
			check("về lại ban ngày ở client", ask("status").boss == "none")
			-- thua
			Run.toNight()
			until_(function() return Run.stage == "night" end, 5)
			task.wait(0.5)
			Fight.refill(p).hp = 1
			Fight.force(p, "BoChuy", 8)
			check("một mình ban đêm: gục lần đầu thì tự dậy", until_(function() return me().f.dead end, 5) and until_(function() return not me().f.dead end, 6) and Run.stage == "night", Run.stage)
			task.wait(1.8)
			Fight.knock(p)
			check("cả đội gục thì tổng kết thua", until_(function() return Run.stage == "result" end, 5), Run.stage)
		else
			A.look(only, shot, ask, put, p, Fight, Run, Fog, Mobs, Loot, me, moc)
		end
	end, debug.traceback)
	if not ok then
		check("autotest chạy hết", false, err)
	end
	print(("[AUTOTEST] KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
	task.wait(0.5)
	StudioTestService:EndTest(("%d PASS, %d FAIL"):format(pass, fail))
end

-- đồ, cấp, trụ chuông: bấm lời nhắc như người chơi thật
function A.loot(check, until_, ask, put, p, Fight, Run, Loot, _Mobs, me)
	local moc = workspace.BanDo.Moc
	local world = workspace.DoTranDau
	local function near(name)
		local m = world[name]
		local neo = m:FindFirstChild("Neo")
		local back = neo.Position + Vector3.new(0, 0, 6)
		pcall(p.RequestStreamAroundAsync, p, back, 6)
		local spot = require(script.Parent.DatDung).gan(neo.Position.X, neo.Position.Z, nil, 4, 12)
		if spot and math.abs(spot.Y + 3 - neo.Position.Y) < 6 then
			back = spot + Vector3.new(0, 3.2, 0)
		end
		p.Character:PivotTo(CFrame.lookAt(back, Vector3.new(neo.Position.X, back.Y, neo.Position.Z)))
		task.wait(0.6)
		return m
	end
	local before = Loot.summary(p)
	near("Ruong1")
	check("mở rương bằng lời nhắc", ask("prompt", "Ruong1") and until_(function() return #Loot.summary(p).weapons > #before.weapons end, 3), #Loot.summary(p).weapons)
	local souls = Loot.summary(p).souls
	ask("prompt", "Ruong1")
	task.wait(0.6)
	check("rương chỉ mở được 1 lần", Loot.summary(p).souls == souls and #Loot.summary(p).weapons == #before.weapons + 1)
	-- cấp
	Loot.give(p, 5000)
	Fight.refill(p).hp = 50
	me().f.flasks = 0
	near("TruChuong1")
	local lv, hpMax = Loot.summary(p).level, me().f.hpMax
	check("trụ chuông hồi máu và bình", ask("prompt", "TruChuong1") and until_(function() return me().f.hp == me().f.hpMax and me().f.flasks == 3 end, 3), me().f.hp)
	check("bảng trụ chuông tự mở", until_(function() return ask("bagOpen") end, 3))
	ask("level")
	check("lên cấp ở trụ chuông", until_(function() return Loot.summary(p).level > lv end, 3) and me().f.hpMax > hpMax, me().f.hpMax)
	task.wait(0.4)
	local st = ask("status")
	check("client nhận chỉ số mới", st.hpMax == me().f.hpMax, st.hpMax)
	ask("bag", nil)
	put(Run.site.Position.X, Run.site.Position.Z)
	lv = Loot.summary(p).level
	ask("level")
	task.wait(0.6)
	check("xa trụ thì không lên cấp được", Loot.summary(p).level == lv)
	-- vũ khí
	Loot.give(p, nil, { id = "GiaoDai", tier = 1, fx = "mau", val = 0.06 })
	local was = me().mods.weapon
	ask("tap", "Doi")
	check("nút ĐỔI đổi vũ khí", until_(function() return me().mods.weapon ~= was end, 2), me().mods.weapon)
	for _ = 1, 4 do
		if me().mods.weapon == "GiaoDai" then break end
		ask("tap", "Doi")
		task.wait(0.5)
	end
	check("cầm giáo, hình trên tay đổi theo", me().mods.weapon == "GiaoDai" and until_(function()
		local w = p.Character:FindFirstChild("VuKhi")
		local cam = w and w:FindFirstChild("Cam", true)
		return cam and (cam.Position - p.Character.RightHand.Position).Magnitude < 1
	end, 2), me().mods.weapon)
	-- nhà nguyện
	local ten = "NhaNguyen1" -- mỗi trận chỉ vài nhà nguyện còn đèn
	for i = 1, 7 do ten = world:FindFirstChild("NhaNguyen" .. i) and "NhaNguyen" .. i or ten end
	local nha = world[ten].Neo.Position
	pcall(p.RequestStreamAroundAsync, p, nha, 6)
	p.Character:PivotTo(CFrame.new(nha))
	task.wait(0.5)
	check("nhà nguyện thêm bình", ask("prompt", ten) and until_(function() return me().f.flasks == 4 end, 3), me().f.flasks)
	-- chết: tụt cấp, rơi túi, nhặt lại. Bỏ đồ dùng trước, lỡ nhặt được Bùa Hồi Sinh thì không gục
	table.clear(Loot.state(p).dung)
	Loot.give(p, 77)
	souls, lv = Loot.summary(p).souls, Loot.summary(p).level
	local at = me().root.Position
	Fight.api(game:GetService("ReplicatedStorage").Mang).hurt(p, 99999, "test")
	check("gục thì tụt cấp, rơi hết Đốm Sáng", until_(function() return Loot.summary(p).souls == 0 and Loot.summary(p).level == lv - 1 end, 2))
	until_(function() return not me().f.dead end, 8)
	check("dậy cạnh trụ chuông", until_(function() return (me().root.Position - at).Magnitude > 8 end, 3))
	local bag
	for _, m in world:GetChildren() do
		if m.Name:match("^TuiSang") then bag = m end
	end
	if bag then
		p.Character:PivotTo(CFrame.new(bag.Neo.Position + Vector3.new(0, 2, 4)))
		task.wait(0.6)
		ask("prompt", bag.Name)
	end
	check("nhặt lại túi Đốm Sáng", bag ~= nil and until_(function() return Loot.summary(p).souls == souls end, 3), Loot.summary(p).souls .. "/" .. souls)
end

-- dựng cảnh để chụp
function A.look(only, shot, ask, put, p, Fight, Run, Fog, Mobs, Loot, me, moc)
	if only == "xem1" then
		shot("1-xuat-phat")
		local mid = moc.TamBanDo.Position
		ask("runTo", mid, 2)
		shot("2-chay")
		local n = 2
		for _, t in { "Trai1", "Trai4", "Trai7" } do
			n += 1
			local at = moc[t].Position
			Fight.refill(p)
			put(at.X + 4, at.Z + 24, at)
			ask("tap", "Khoa")
			task.wait(1.2)
			shot(n .. "-" .. t)
		end
		local bell = moc.TruChuong3.Position
		put(bell.X + 3, bell.Z + 16, bell)
		shot("6-tru-chuong")
		Mobs.clear()
		-- dáng đánh nhìn ngang
		for _, a in { { "light", 1, 0.6 }, { "light", 1, 1 }, { "light", 2, 1 }, { "light", 3, 1 }, { "heavy", 0, 0.7 }, { "heavy", 0, 1 }, { "dodge", 0, 0.4 }, { "guard", 0, 0 } } do
			ask("pose", a[1], a[2], a[3])
			shot(("7-dang-%s%d-%d"):format(a[1], a[2], a[3] * 100))
		end
	else
		local s = Fog.state(Fight.clock())
		Run.startAt -= (R.DAY[3].at + R.DAY[3].till) / 2 -- đang thu vòng 1
		Fog.start(Run.plan, Run.startAt)
		task.wait(0.5)
		s = Fog.state(Fight.clock())
		Mobs.clear()
		local mid = moc.TamBanDo.Position
		local dir = Vector3.new(mid.X - s.x, 0, mid.Z - s.z)
		dir = dir.Magnitude > 1 and dir.Unit or Vector3.xAxis
		local edge = Vector3.new(s.x, 0, s.z) + dir * (s.r - 40)
		put(edge.X, edge.Z, edge + dir * 50)
		ask("aim", edge + dir * 50)
		shot("1-tuong-suong")
		local out = Vector3.new(s.x, 0, s.z) + dir * (s.r + 40)
		Fight.refill(p)
		put(out.X, out.Z, Vector3.new(s.x, 0, s.z))
		ask("aim", Vector3.new(s.x, 0, s.z))
		task.wait(3)
		shot("2-trong-suong")
		Fight.refill(p)
		put(s.x, s.z + 6)
		for _, name in { "tui", "tru", "thuong", "thay" } do
			ask("bag", name)
			shot("3-bang-" .. name)
		end
		ask("bag", nil)
		ask("small", 667, 317)
		shot("4-dien-thoai")
		ask("bag", "tui")
		shot("4-dien-thoai-tui")
		ask("bag", nil)
		Run.toNight()
		task.wait(4)
		Fight.hold()
		shot("5-dem")
		Fight.refill(p)
		Fight.force(p, "BoChuy", 9)
		task.wait(0.2)
		shot("6-boss")
		ask("result")
		shot("7-tong-ket")
	end
end

return A
