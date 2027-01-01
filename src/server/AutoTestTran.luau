-- Autotest cả trận (sảnh, 2 đêm, trại, trùm cuối, thưởng), AutoTestRun gọi. Phần: "tranA" sảnh + lò kính + cổng,
-- "tranH" 4 nhân vật (chọn, kỹ năng, trùm cuối, điện thoại), "tranB" đi hết trận và thắng, "tranC" thua giữa chừng + mất nhân vật ở các chặng nghỉ, "tranX1" / "tranX2" chụp cảnh.
local Shared = game:GetService("ReplicatedStorage").Shared
local Night = require(Shared.NightConfig)
local BossConfig = require(Shared.BossConfig)
local R = require(Shared.RunConfig)
local K = require(Shared.KinhLogic)
local T = {}

function T.run(only: string, x)
	local check, until_, ask, Fight, Run, Mobs, Loot, p, shot = x.check, x.until_, x.ask, x.Fight, x.Run, x.Mobs, x.Loot, x.p, x.shot
	local Kho = require(script.Parent.Kho)
	local moc = workspace.Sanh.Moc
	local function me() return (Fight.debug())[p] end
	local function boss() local _, b = Fight.debug() return b end
	local function stage(name: string, secs: number): boolean
		return until_(function() return Run.stage == name end, secs)
	end
	local function flat(v: Vector3) return Vector3.new(v.X, 0, v.Z) end
	local function gap(a: Vector3, b: Vector3) return (flat(a) - flat(b)).Magnitude end
	local function stand(at: Vector3, face: Vector3?)
		local pos = Vector3.new(at.X, at.Y + 3.2, at.Z)
		p.Character:PivotTo(face and CFrame.lookAt(pos, Vector3.new(face.X, pos.Y, face.Z)) or CFrame.new(pos))
		task.wait(0.4)
	end
	-- hạ boss bằng cú đánh thật: để boss gần chết đứng trước mặt rồi bấm nút Đánh
	local function kill(): boolean
		Fight.refill(p)
		local b, at = boss(), me().root.Position - workspace.SanDau.TamSan.Position
		local far = (b.cfg or BossConfig).RADIUS + 3
		Fight.setBoss({ hp = 5, state = "recover", untilT = Fight.clock() + 99, x = at.X, z = at.Z - far })
		if b.cfg and b.cfg.PAIR then -- cặp chó: mỗi con giữ máu riêng, coi như con kia đã ngã
			b.own, b.clones[1].own, b.clones[1].fallen = 5, 0, true
		end
		task.wait(0.8)
		for _ = 1, 4 do
			ask("tap", "Danh")
			if until_(function() return boss() == nil or boss().state == "dead" end, 1.2) then
				return true
			end
		end
		return false
	end
	local function reset()
		local old = p.Character
		old.Humanoid.Health = 0
		return until_(function() return p.Character ~= old and me().root and me().root.Parent and Fight.hasBody(p) and not me().f.dead end, 14)
	end
	local function mang(name: string) return game:GetService("ReplicatedStorage").Mang[name] end

	check("vào game thì ở sảnh", stage("lobby", 15), Run.stage)
	until_(function() return Kho.get(p) ~= nil end, 8)
	task.wait(1)
	if only == "tranA" then
		check("đứng ở chỗ vào sảnh, trên mặt sân", gap(me().root.Position, moc.DiemVao.Position) < 12 and math.abs(me().root.Position.Y - me().restY - moc.DiemVao.Position.Y) < 1.5, me().root.Position)
		local s = ask("sanh")
		check("client hiện dòng chỉ đường, xu; không có thanh boss, túi, bản đồ", s.strip and s.coins and s.boss == "none" and not s.bag and not s.map, ("%s | %s"):format(s.hint, s.shown))
		-- người rơm
		local rom = moc.NguoiRom.Position
		stand(rom + Vector3.new(0, 0, 5), rom)
		local hits = 0
		local old = Fight.mobs.hit
		Fight.mobs.hit = function(...)
			local r = old(...)
			hits += #r
			return r
		end
		for _ = 1, 3 do ask("tap", "Danh") task.wait(0.5) end
		Fight.mobs.hit = old
		check("đánh trúng người rơm", hits >= 2, hits)
		check("đánh ở sảnh không ai mất máu", me().f.hp == me().f.hpMax)
		-- lò kính: thổi, đeo, nấu
		local d = Kho.get(p)
		d.xu = 200
		Kho.touch(p)
		local lo = moc.LoKinh.Position
		ask("fire", "Sanh", "thoi")
		task.wait(0.5)
		check("đứng xa thì không thổi được", #d.kinh == 0 and d.xu == 200, d.xu)
		local side = (moc.TamSanh.Position - lo) * Vector3.new(1, 0, 1)
		stand(lo + side.Unit * 8, lo)
		check("bấm lời nhắc lò kính thì mở bảng", ask("promptAt", "NeoLoKinh") and until_(function() return ask("bagOpen") end, 3))
		ask("fire", "Sanh", "thoi")
		check("thổi được 1 mảnh, trừ đúng xu", until_(function() return #d.kinh == 1 end, 2) and d.xu == 200 - K.FORGE, d.xu)
		table.insert(d.kinh, { i = d.so, f = { { "mau", 3 } } })
		d.so += 1
		local m, hp0 = d.kinh[#d.kinh], me().f.hpMax
		Kho.touch(p)
		ask("fire", "Sanh", "deo", m.i)
		check("đeo mảnh máu thì máu tối đa tăng", until_(function() return me().f.hpMax > hp0 end, 2), ("%d -> %d"):format(hp0, me().f.hpMax))
		ask("fire", "Sanh", "nau", m.i)
		task.wait(0.4)
		check("mảnh đang đeo thì không nấu được", #d.kinh == 2)
		ask("fire", "Sanh", "nau", d.kinh[1].i)
		check("nấu mảnh thừa ra xu", until_(function() return #d.kinh == 1 end, 2) and d.xu > 200 - K.FORGE, d.xu)
		ask("fire", "Sanh", "nau", 0 / 0)
		ask("fire", "Sanh", "deo", "x")
		task.wait(0.4)
		check("lệnh bậy không làm hỏng dữ liệu", #d.kinh == 1 and #d.deo == 1)
		task.wait(0.5)
		check("client thấy đúng kho", ask("sanh").kinh == 1, ask("sanh").kinh)
		ask("bag", nil)
		-- mất nhân vật ở sảnh
		check("mất nhân vật ở sảnh thì dậy lại ở sảnh", reset() and until_(function() return gap(me().root.Position, moc.DiemVao.Position) < 14 end, 4) and Run.stage == "lobby", me().root.Position)
		-- cổng
		local cong = moc.CongTran.Position
		stand(cong)
		check("vào vòng cổng thì đếm ngược", until_(function() return (workspace:GetAttribute("CongLuc") or 0) > 0 end, 2))
		stand(moc.DiemVao.Position)
		check("bước ra thì thôi đếm", until_(function() return workspace:GetAttribute("CongLuc") == 0 end, 2))
		stand(cong)
		check("đứng đủ 5 giây thì vào ngày 1", stage("day", R.GATE.hold + 2) and Run.day == 1, Run.stage)
		check("mảnh kính vẫn có tác dụng trong trận", me().f.hpMax > hp0, me().f.hpMax)
		check("dời tới map", until_(function() return me().root.Position.Z > 300 end, 3), me().root.Position)
	elseif only == "tranH" then
		T.hero(x, { me = me, boss = boss, stage = stage, stand = stand, gap = gap, reset = reset, moc = moc, Kho = Kho })
	elseif only == "tranB" then
		T.full(x, { me = me, boss = boss, stage = stage, kill = kill, gap = gap, Kho = Kho, stand = stand })
	elseif only == "tranC" then
		T.lose(x, { me = me, boss = boss, stage = stage, kill = kill, gap = gap, Kho = Kho, reset = reset, moc = moc })
	else
		T.look(only, x, { me = me, boss = boss, stage = stage, kill = kill, stand = stand, moc = moc })
	end
end

-- đồ nhân vật đang mặc có đúng chỗ không (chỉ xét khi đã có art/NhanVat.rbxm). Trả về số khối và chỗ lệch
function T.outfit(char: Model, id: string): (number, string)
	local art = game:GetService("ReplicatedStorage").DoHoa.NhanVat:FindFirstChild(id)
	local worn, bad, n = char:FindFirstChild("TrangPhuc"), {}, 0
	if not worn or worn:GetAttribute("Ten") ~= id then
		return 0, "chưa mặc"
	end
	for _, m in worn:GetChildren() do
		local limb, khop, src = char:FindFirstChild(m.Name), m:FindFirstChild("Khop"), art[m.Name]
		if (khop.Position - limb.Position).Magnitude > 0.05 then
			table.insert(bad, m.Name .. " lệch khớp")
		end
		if m:FindFirstChild("NguoiMau", true) then
			table.insert(bad, m.Name .. " mặc cả người mẫu")
		end
		local k = m:GetScale()
		for _, s in src:GetDescendants() do
			local w = s:IsA("BasePart") and s.Name ~= "Khop" and s.Name ~= "NguoiMau" and m:FindFirstChild(s.Name, true)
			if w then
				n += 1
				local want, is = src.Khop.CFrame:PointToObjectSpace(s.Position) * k, khop.CFrame:PointToObjectSpace(w.Position)
				if (want - is).Magnitude > 0.05 then
					table.insert(bad, ("%s/%s lệch %.2f"):format(m.Name, s.Name, (want - is).Magnitude))
				end
			end
		end
	end
	return n, table.concat(bad, ", ")
end

-- 4 nhân vật: chọn ở sảnh, thử lên người rơm, chọn trùm cuối, vào trận đánh quái và boss, chết sống lại
function T.hero(x, h)
	local check, until_, ask, Fight, Run, Mobs, Loot, p, shot = x.check, x.until_, x.ask, x.Fight, x.Run, x.Mobs, x.Loot, x.p, x.shot
	local Hero, Phep = require(Shared.NhanVat), require(script.Parent.PhepNhanVat)
	local me, moc = h.me, h.moc
	local art = game:GetService("ReplicatedStorage").DoHoa:FindFirstChild("NhanVat")
	local function f() return me().f end
	local function zones(kind: string): number
		local n = 0
		for _, z in Phep.debug().zones do n += z.type == kind and 1 or 0 end
		return n
	end
	-- máy người chơi và server nghĩ giống nhau
	local function same(name: string)
		local why = ""
		local ok = until_(function()
			local a, b = ask("hero"), f()
			why = ("id %s/%s, hồi %.2f/%.2f, chiêu cuối %.1f/%.1f, mặt %s/%s, ấn %s/%s, máu %d/%d"):format(a.id, b.mods.hero, a.skillAt, b.skillAt, a.ult, b.ult, a.mask, b.mask, a.seal, b.seal, a.hp, b.hp)
			return a.id == b.mods.hero and math.abs(a.skillAt - b.skillAt) < 0.25 and math.abs(a.ult - b.ult) < 0.1 and a.mask == b.mask and a.seal == b.seal and math.abs(a.hp - b.hp) < 1 and a.weapon == b.mods.weapon
		end, 2)
		check(name .. ": máy người chơi khớp server", ok, not ok and why or nil)
	end
	-- đếm đòn kỹ năng gây ra
	local dealt = {}
	local function count(tbl)
		local old = tbl.strike
		tbl.strike = function(who, m, hit, ...)
			local r = old(who, m, hit, ...)
			if r then dealt[hit.kind] = (dealt[hit.kind] or 0) + hit.damage end
			return r
		end
		return function() tbl.strike = old end
	end
	local ZONE = { TienPhong_ult = "khien", ThoSan_skill = "day", ThoSan_ult = "mua", ThoKhacAn_skill = "an", KichSi_ult = "bong" }
	local HIT = { TienPhong_skill = "skill", TienPhong_ult = "ult", ThoSan_skill = "skill", ThoSan_ult = "tick", ThoKhacAn_ult = "ult", KichSi_ult = "tick" }
	-- bấm nút thật, chờ server tính và máy người chơi vẽ
	local function press(id: string, what: string, where: string, prey: any?)
		table.clear(dealt)
		local key, was = id .. "_" .. what, ask("hero")
		local mask = f().mask
		f().skillAt = what == "skill" and 0 or f().skillAt
		if what == "ult" then f().ult = 100 end
		Fight.sync(p)
		task.wait(0.2)
		ask("tap", what == "skill" and "KyNang" or "ChieuCuoi")
		check(("%s: %s %s, máy vẽ"):format(where, id, what), until_(function() return ask("hero").casts > was.casts end, 2), ("choáng tới %.2f"):format(f().stunUntil - Fight.clock()))
		if ZONE[key] then
			check(("%s: %s %s để lại đồ dưới đất, máy vẽ đúng"):format(where, id, what), until_(function() return zones(ZONE[key]) >= 1 and (ask("hero").kinds[ZONE[key]] or 0) == zones(ZONE[key]) end, 1.5), zones(ZONE[key]))
		end
		if key == "ThoSan_skill" and prey then -- quái đang bị giữ không lao vào nên dời một con vào chỗ đặt dây
			for _, z in Phep.debug().zones do
				if z.type == "day" then prey.x, prey.z = z.x, z.z end
			end
		end
		if HIT[key] then
			check(("%s: %s %s gây sát thương"):format(where, id, what), until_(function() return (dealt[HIT[key]] or 0) > 0 end, 4), dealt[HIT[key]])
		elseif key == "KichSi_skill" then
			check(where .. ": đổi mặt nạ", f().mask ~= mask, f().mask)
		end
	end

	check("chưa chọn thì là Tiên Phong", f().mods.hero == Hero.DEFAULT and Loot.debug()[p].s.hero == Hero.DEFAULT, f().mods.hero)
	local neo = workspace.NeoTuAo.Position - Vector3.new(0, 3, 0)
	local mid = moc.TamSanh.Position
	local rom = moc.NguoiRom.Position
	local dir = ((mid - rom) * Vector3.new(1, 0, 1)).Unit
	h.stand(rom + dir * 8, rom)
	ask("fire", "Sanh", "nv", "KichSi")
	task.wait(0.5)
	check("đứng xa tủ áo thì không đổi được", f().mods.hero == Hero.DEFAULT, f().mods.hero)
	local stop = count(Fight.mobs)
	for i, id in { "ThoSan", "ThoKhacAn", "KichSi", "TienPhong" } do
		local def = Hero.LIST[id]
		h.stand(neo + ((mid - neo) * Vector3.new(1, 0, 1)).Unit * 7, neo)
		check(id .. ": bấm tủ áo thì mở bảng", ask("promptAt", "NeoTuAo") and until_(function() return ask("bagOpen") end, 3))
		check(id .. ": trang có nút chọn", ask("heroPage", id) ~= nil)
		if i <= 4 then shot("bang-" .. id) end
		ask("fire", "Sanh", "nv", id)
		check(id .. ": đổi được, máu và vũ khí đổi theo", until_(function() return f().mods.hero == id end, 2) and f().hpMax == math.floor(300 * (def.mods.hpMax or 1) + 0.5) and f().mods.weapon == def.weapon and f().hp == f().hpMax, ("%s %d/%d %s"):format(tostring(f().mods.hero), f().hp, f().hpMax, f().mods.weapon))
		check(id .. ": nhớ trong kho, mọi người thấy", h.Kho.get(p).nv == id and p:GetAttribute("NhanVat") == id)
		ask("bag", nil)
		task.wait(0.4)
		same(id .. " vừa đổi")
		local s = ask("hero")
		check(id .. ": có nút kỹ năng và chiêu cuối (đầy sẵn ở sảnh)", s.buttons and s.word ~= "" and s.ult == 100, ("%s | %s"):format(s.word, s.word2))
		if art then
			local n, bad = T.outfit(p.Character, id)
			check(id .. ": đồ mặc đúng chỗ", n > 0 and bad == "", ("%d khối %s"):format(n, bad))
		end
		h.stand(rom + dir * 8, rom)
		ask("aim", rom)
		press(id, "skill", "sảnh")
		if id == "ThoKhacAn" then
			for _ = 1, 3 do
				task.wait(0.6)
				press(id, "skill", "sảnh")
			end
			check("đặt 4 ấn thì còn 3", zones("an") == 3, zones("an"))
		end
		shot("ky-nang-" .. id)
		task.wait(0.5)
		press(id, "ult", "sảnh")
		task.wait(0.3)
		shot("chieu-cuoi-" .. id)
		check(id .. ": ở sảnh chiêu cuối tự đầy lại", until_(function() return f().ult == 100 end, 3), f().ult)
		task.wait(0.4)
		same(id .. " sau khi tung")
		if id == "ThoSan" then
			h.stand(rom + dir * 26, rom)
			local was = ask("hero").shots
			table.clear(dealt)
			f().focus = 0
			for _ = 1, 4 do
				ask("aim", rom)
				task.wait(0.05)
				ask("tap", "Danh")
				task.wait(0.75)
			end
			check("đứng xa bấm Đánh thì bắn cung, 3 mũi thường rồi 1 mũi xuyên", dealt.shot == Hero.LIST.ThoSan.shot.damage * 3 and (dealt.xuyen or 0) > dealt.shot / 3, ("%s / %s"):format(tostring(dealt.shot), tostring(dealt.xuyen)))
			check("máy vẽ đủ 4 mũi tên", ask("hero").shots - was == 4, ask("hero").shots - was)
		end
		Phep.clear()
		task.wait(0.3)
		check(id .. ": dọn thì máy cũng hết vẽ", ask("hero").live == 0, ask("hero").live)
	end
	stop()
	-- lệnh bậy
	h.stand(neo + ((mid - neo) * Vector3.new(1, 0, 1)).Unit * 7, neo)
	ask("fire", "Sanh", "nv", "ConMeo")
	ask("fire", "Sanh", "nv", 0 / 0)
	task.wait(0.5)
	check("tên nhân vật bậy thì bỏ qua", f().mods.hero == "TienPhong")

	-- trùm cuối ở bia đá
	local bia = workspace.NeoBiaDa.Position - Vector3.new(0, 3, 0)
	h.stand(bia + ((mid - bia) * Vector3.new(1, 0, 1)).Unit * 7, bia)
	check("bấm bia đá thì mở bảng", ask("promptAt", "NeoBiaDa") and until_(function() return ask("bagOpen") end, 3))
	for _, id in Night[3].list do
		ask("fire", "Sanh", "trum", id)
		check("chọn trùm cuối " .. id, until_(function() return workspace:GetAttribute("TrumCuoi") == id end, 2) and Night.pick(3, 7, id) == id)
		task.wait(0.3)
	end
	ask("fire", "Sanh", "trum", "KeGacChuong")
	task.wait(0.4)
	check("boss không thuộc đêm 3 thì không chọn được", table.find(Night[3].list, workspace:GetAttribute("TrumCuoi")) ~= nil, workspace:GetAttribute("TrumCuoi"))
	shot("bang-bia")
	ask("bag", nil)

	-- điện thoại
	for _, z in { { 667, 317 }, { 844, 332 } } do
		for _, code in { "vi", "en" } do
			local bad = ask("phone", z[1], z[2], code)
			check(("điện thoại %dx%d tiếng %s"):format(z[1], z[2], code), bad == "", bad)
		end
	end

	-- vào trận
	Run.startMatch(7)
	check("vào ngày 1", h.stage("day", 2))
	task.wait(1)
	check("vào trận: giữ nhân vật, chiêu cuối về 0", f().mods.hero == "TienPhong" and f().ult == 0 and ask("hero").ult == 0, f().ult)
	same("vào trận")
	stop = count(Fight.mobs)
	for _, id in Hero.ORDER do
		Loot.setHero(p, id)
		task.wait(0.3)
		Fight.refill(p)
		local best, near = nil, math.huge
		for _, m in Mobs.list() do
			local d = h.gap(me().root.Position, Vector3.new(m.x, 0, m.z))
			if m.kind == "LinhDaoNgu" and not m.elite and m.state ~= "dead" and d < near then best, near = m, d end
		end
		if not best then -- Map 1 thả quái theo chỗ người đứng, lúc mới vào trận chưa có con nào
			local at = me().root.Position
			best = Mobs.spawn("LinhDaoNgu", at.X, at.Y - 3, at.Z + 12, { quiet = true })
		end
		check(id .. ": có quái để thử", best ~= nil)
		if best then
			best.hp, best.maxHp = 5000, 5000
			local function by()
				-- quái tạm không ra đòn: bị chém trúng đúng lúc bấm thì khựng, không ra được chiêu (đúng luật), phép thử này chỉ đo kỹ năng
				for _, m in Mobs.list() do
					m.cool = Fight.clock() + 20
				end
				task.wait(1.2) -- đòn đang giơ dở bay nốt
				Fight.refill(p)
				f().hp, f().hpMax = 9000, 9000
				h.stand(Vector3.new(best.x, best.y, best.z) + Vector3.new(0, 0, 7), Vector3.new(best.x, best.y, best.z))
			end
			by()
			press(id, "skill", "quái", best)
			by()
			press(id, "ult", "quái")
			best.hp = 1
			Phep.clear()
		end
	end
	stop()
	Mobs.clear()
	Phep.clear()
	Loot.setHero(p, "KichSi")
	task.wait(0.3)
	Fight.refill(p)
	f().ult = 40
	Fight.sync(p)
	check("chết sống lại vẫn là nhân vật đó, giữ điểm chiêu cuối", h.reset() and f().mods.hero == "KichSi" and f().mods.weapon == "GuomDai" and f().ult == 40, ("%s %s"):format(tostring(f().mods.hero), tostring(f().ult)))
	if art then
		check("sống lại vẫn mặc đồ", until_(function() return p.Character:FindFirstChild("TrangPhuc") ~= nil end, 3))
		task.wait(1)
		local n, bad = T.outfit(p.Character, "KichSi")
		check("sống lại: đồ đúng chỗ", n > 0 and bad == "", ("%d khối %s"):format(n, bad))
	end
	same("sống lại")

	-- boss
	Run.toNight()
	check("vào đêm", h.stage("night", 5))
	task.wait(1.5)
	local function hold(far: number)
		Fight.hold()
		Fight.refill(p)
		local at = me().root.Position - workspace.SanDau.TamSan.Position
		Fight.setBoss({ x = at.X, z = at.Z - far, hp = h.boss().maxHp })
		task.wait(0.5)
	end
	for _, id in Hero.ORDER do
		Loot.setHero(p, id)
		task.wait(0.3)
		for _, what in { "skill", "ult" } do
			hold(8)
			local key = id .. "_" .. what
			if key ~= "ThoKhacAn_ult" then
				Phep.clear() -- đồ của lần trước còn nằm đó thì đo nhầm (ấn thì phải giữ để kích)
			end
			local h0 = h.boss().hp
			local WANT = { TienPhong_skill = Hero.LIST.TienPhong.Quat.damage, TienPhong_ult = Hero.LIST.TienPhong.Khien.damage, ThoSan_skill = Hero.LIST.ThoSan.Day.damage, ThoSan_ult = Hero.LIST.ThoSan.Mua.damage * 3, ThoKhacAn_skill = Hero.LIST.ThoKhacAn.An.lua.damage * 2, ThoKhacAn_ult = Hero.LIST.ThoKhacAn.An.lua.no, KichSi_ult = Hero.LIST.KichSi.Bong.damage * 3 }
			if key == "ThoKhacAn_skill" then
				f().seal = 0 -- cho ra ấn lửa
			end
			f().skillAt, f().ult = 0, 100
			Fight.sync(p)
			task.wait(0.2)
			ask("tap", what == "skill" and "KyNang" or "ChieuCuoi")
			if key == "KichSi_skill" then
				check("boss: đổi mặt nạ", until_(function() return f().mask == "trang" end, 1))
			else
				check(("boss: %s %s trừ đủ máu boss"):format(id, what), until_(function() return h0 - h.boss().hp >= WANT[key] end, 3), ("%.0f, cần %d"):format(h0 - h.boss().hp, WANT[key]))
			end
			task.wait(0.8)
		end
		same("boss, " .. id)
	end
	-- Vở Cuối: người chạy đi xa, boss ở lại với bóng
	check("còn bóng múa trên sân", zones("bong") == 1)
	hold(8)
	f().ult = 100
	Fight.sync(p)
	task.wait(0.1)
	Phep.clear()
	ask("tap", "ChieuCuoi")
	until_(function() return zones("bong") == 1 end, 2)
	local z = Phep.debug().zones[1]
	local tam = workspace.SanDau.TamSan.Position
	h.stand(tam + (Vector3.new(z.x, tam.Y, z.z) - tam).Unit * -30 + Vector3.new(0, 0.2, 0))
	Fight.setBoss({ state = "chase", untilT = 0 })
	local farthest = 0
	local ends = os.clock() + 3.5
	while os.clock() < ends do
		farthest = math.max(farthest, h.gap(Vector3.new(h.boss().x, 0, h.boss().z) + tam, Vector3.new(z.x, 0, z.z)))
		f().hp = f().hpMax
		task.wait()
	end
	check("Vở Cuối: boss bám bóng, không đuổi theo người", farthest < 20, ("xa bóng nhất %.0f"):format(farthest))
	check("bóng tan thì boss quay lại người", until_(function()
		f().hp = f().hpMax
		return zones("bong") == 0 and h.gap(Vector3.new(h.boss().x, 0, h.boss().z) + tam, me().root.Position) < 18
	end, 10))
	check("máy hết vẽ bóng", ask("hero").live == 0, ask("hero").live)
end

-- đi hết trận và thắng
function T.full(x, h)
	local check, until_, ask, Fight, Run, Mobs, Loot, p = x.check, x.until_, x.ask, x.Fight, x.Run, x.Mobs, x.Loot, x.p
	local me, stage = h.me, h.stage
	local xu0 = h.Kho.get(p).xu
	Run.startMatch(7)
	check("vào ngày 1", stage("day", 2) and Run.day == 1)
	task.wait(1)
	local sites = {}
	-- bậc thấp nhất của quái ở trại bậc 1 đầu tiên: quái chỉ ra khi có người tới gần, nên ghé qua rồi quay về chỗ cũ
	local function lowest(): number
		local mark
		for _, m in workspace.BanDo.Moc:GetChildren() do
			if m.Name:match("^Trai") and m:GetAttribute("Bac") == 1 and not m:GetAttribute("Doi") and (not mark or m.Name < mark.Name) then mark = m end
		end
		local home, at = p.Character:GetPivot(), require(script.Parent.DatDung).gan(mark.Position.X + 130, mark.Position.Z)
		pcall(p.RequestStreamAroundAsync, p, at, 5)
		p.Character:PivotTo(CFrame.new(at + Vector3.new(0, 3.2, 0)))
		until_(function() return #Mobs.list() > 0 end, 4)
		local n = 9
		for _, m in Mobs.list() do
			if (m.x - mark.Position.X) ^ 2 + (m.z - mark.Position.Z) ^ 2 < 60 ^ 2 then n = math.min(n, m.bac) end
		end
		p.Character:PivotTo(home)
		return n
	end
	local low = lowest()
	Loot.give(p, 3000, { id = "GiaoDai", tier = 1, fx = "satthuong", val = 0.05 })
	for n = 1, 3 do
		sites[n] = Run.site
		if n == 2 then
			check("ngày 2: giữ cấp và đồ", Loot.summary(p).level == h.level and #Loot.summary(p).weapons >= 2, Loot.summary(p).level)
			local low2 = lowest()
			check("ngày 2: quái lên bậc", low == 1 and low2 == 2, ("%d -> %d"):format(low, low2))
			check("ngày 2: rương đóng lại", (function()
				local r = workspace.DoTranDau:FindFirstChild("Ruong1")
				return r ~= nil and r:GetAttribute("Bac") >= 2
			end)())
			check("ngày 2: có sương", until_(function() return ask("sanh").map end, 4))
		elseif n == 3 then
			T.camp(x, h)
		end
		if n < 3 then
			Run.toNight()
		end
		check("tới đêm " .. n, stage("night", 5), Run.stage)
		task.wait(1)
		local cfg, b = Night[n], h.boss()
		check(("đêm %d ra đúng boss, máu đúng"):format(n), b and (b.cfg.id or "KeGacChuong") == Run.boss and table.find(cfg.list or { cfg.boss }, Run.boss) and math.abs(b.maxHp - b.cfg.HP * cfg.hp) < 1, b and b.maxHp)
		local s = ask("status")
		check(("đêm %d: client dựng đúng boss"):format(n), s.boss ~= "none" and s.built > 20 and ask("bossName") == Run.boss, ask("bossName"))
		check(("đêm %d: đứng trong sân"):format(n), h.gap(me().root.Position, workspace.SanDau.TamSan.Position) < 60)
		if n == 1 then
			-- lên cấp trước khi qua ngày để biết có giữ không
			local st = Loot.debug()[p]
			st.s.level = 5
			h.level = 5
		end
		check(("đêm %d: đánh hạ được boss"):format(n), h.kill())
		if n < 3 then
			check(("đêm %d xong thì bình minh"):format(n), stage("dawn", 4), Run.stage)
			check("có thưởng chờ chọn, bảng mở được", until_(function() Loot.moHom(p) return #Loot.debug()[p].pending > 0 end, 2) and until_(function() ask("openPending") return ask("bagOpen") end, 3))
			local w = Loot.debug()[p].pending[1]
			local had = #Loot.summary(p).weapons + #Loot.debug()[p].s.charms
			ask("fire", "DoCap", "chon", w.id, 1)
			check("chọn thưởng thì vào túi", until_(function() return #Loot.summary(p).weapons + #Loot.debug()[p].s.charms > had end, 2))
			ask("bag", nil)
			check("hết bình minh thì sang chặng kế", until_(function() return Run.stage ~= "dawn" end, R.DAWN_SECS + 2) and Run.day == n + 1, Run.stage .. Run.day)
			task.wait(1)
		end
	end
	check("3 ngày 3 sân khác nhau", sites[1] ~= sites[2] and sites[2] ~= sites[3] and sites[1] ~= sites[3])
	check("hạ trùm cuối thì tổng kết", stage("result", 4), Run.stage)
	local d = h.Kho.get(p)
	check("nhận đúng xu, 2 mảnh, kỷ lục", d.xu == xu0 + K.XU[3] and #d.kinh == K.GIVE[3] and d.kl.trum == 1 and d.kl.xa == 3, ("%d xu, %d mảnh"):format(d.xu - xu0, #d.kinh))
	task.wait(3)
	check("bảng tổng kết hiện, chữ vừa khung", ask("resultFits") == "", ask("resultFits"))
	check("rồi về sảnh", stage("lobby", R.RESULT_SECS + 3), Run.stage)
	task.wait(1)
	check("về sảnh thì sạch đồ trong trận", Loot.summary(p).level == 1 and #Loot.summary(p).weapons == 1)
	check("client cất boss, hiện dòng sảnh", ask("status").boss == "none" and ask("sanh").strip)
	check("đứng ở sảnh", me().root.Position.Z < -700, me().root.Position)
end

-- trại nghỉ: trụ chuông, lái buôn, sẵn sàng
function T.camp(x, h)
	local check, until_, ask, Fight, Run, Loot, p = x.check, x.until_, x.ask, x.Fight, x.Run, x.Loot, x.p
	check("ngày 3 là trại nghỉ", Run.stage == "camp", Run.stage)
	local world = workspace.DoTranDau
	check("có trụ chuông và xe hàng, không có quái", world:FindFirstChild("TruChuong1") ~= nil and world:FindFirstChild("XeHang") ~= nil and next(x.Mobs.list()) == nil)
	local d = h.me().root.Position
	check("đứng ngoài cổng sân, trên đất", d.Y > -3 and d.Y < 30, d)
	Loot.give(p, 9000)
	local neo = world.XeHang.Neo.Position
	h.stand(neo - Vector3.new(0, 3, 0) + (d - neo) * Vector3.new(1, 0, 1) / math.max(1, h.gap(d, neo)) * 4, neo)
	check("bấm lái buôn thì mở bảng", ask("prompt", "XeHang") and until_(function() return ask("bagOpen") end, 3))
	local st = Loot.debug()[p]
	local souls, tier = st.s.souls, st.s.weapons[st.s.equip].tier
	ask("fire", "DoCap", "mua", "binh")
	check("mua bình", until_(function() return st.s.prayed == 1 end, 2) and h.me().f.flasks == 4, h.me().f.flasks)
	ask("fire", "DoCap", "mua", "binh")
	ask("fire", "DoCap", "mua", "bua", 1)
	check("mua bùa", until_(function() return #st.s.charms >= 1 and st.shop.charms[1].sold end, 2))
	ask("fire", "DoCap", "mua", "mai")
	check("mài vũ khí", until_(function() return st.s.weapons[st.s.equip].tier == tier + 1 end, 2), tier)
	check("bình chỉ bán 1 lần, trừ đúng tiền", st.s.prayed == 1 and souls - st.s.souls < 2000, souls - st.s.souls)
	ask("bag", nil)
	ask("fire", "Sanh", "di")
end

-- thua đêm 2, và mất nhân vật ở bình minh / trại
function T.lose(x, h)
	local check, until_, ask, Fight, Run, p = x.check, x.until_, x.ask, x.Fight, x.Run, x.p
	Run.startMatch(11)
	h.stage("day", 2)
	Run.toNight()
	h.stage("night", 4)
	task.wait(1)
	h.kill()
	check("qua đêm 1", h.stage("dawn", 4))
	check("mất nhân vật lúc bình minh vẫn chơi tiếp được", h.reset() and until_(function() return Run.stage == "day" and Run.day == 2 end, R.DAWN_SECS + 4) and not h.me().f.dead, Run.stage)
	task.wait(1)
	Run.toNight()
	h.stage("night", 4)
	task.wait(1)
	Fight.knock(p)
	check("một mình: tự dậy 1 lần", until_(function() return not h.me().f.dead end, 6) and Run.stage == "night")
	task.wait(1.8)
	Fight.knock(p)
	check("gục lần 2 thì thua", h.stage("result", 5), Run.stage)
	local d = h.Kho.get(p)
	check("thua vẫn có xu theo số đêm đã qua", d.xu == K.XU[1] and #d.kinh == K.GIVE[1] and d.kl.xa == 1 and d.kl.trum == 0, d.xu)
	check("mất nhân vật lúc tổng kết: không nhận thưởng 2 lần", h.reset() and d.xu == K.XU[1])
	check("về sảnh, đứng dậy bình thường", h.stage("lobby", R.RESULT_SECS + 6) and until_(function() return not h.me().f.dead and h.me().root.Position.Z < -700 end, 4), Run.stage)
	local st = ask("status")
	check("client cũng đứng dậy", not st.dead and st.boss == "none")
	-- nút DEV: từ sảnh nhảy thẳng tới boss
	task.wait(1)
	Fight.onDev(p, "toboss")
	check("nút Tới boss từ sảnh", h.stage("night", 5) and Run.day == 1, Run.stage)
	task.wait(1)
	h.kill()
	h.stage("dawn", 4)
	Fight.onDev(p, "toboss")
	check("nút Tới boss từ bình minh", h.stage("night", 5) and Run.day == 2, Run.day)
	task.wait(1)
	h.kill()
	h.stage("dawn", 4)
	check("tới trại nghỉ", h.stage("camp", R.DAWN_SECS + 3))
	check("mất nhân vật ở trại thì dậy lại ở trại", h.reset() and Run.stage == "camp" and h.gap(h.me().root.Position, workspace.SanDau.TamSan.Position) < 90, h.me().root.Position)
	Fight.onDev(p, "again")
	check("nút Đánh lại thì về sảnh", h.stage("lobby", 3))
end

-- dựng cảnh để chụp
function T.look(only, x, h)
	local ask, Fight, Run, Loot, p, shot = x.ask, x.Fight, x.Run, x.Loot, x.p, x.shot
	workspace:SetAttribute("TrumCuoi", "NuHoangGuong") -- cảnh đêm 3 bên dưới là của con này
	if only == "tranX1" then
		shot("1-sanh")
		h.stand(h.moc.TamSanh.Position, h.moc.CongTran.Position)
		ask("aim", h.moc.CongTran.Position)
		shot("2-cong")
		h.stand(h.moc.LoKinh.Position + ((h.moc.TamSanh.Position - h.moc.LoKinh.Position) * Vector3.new(1, 0, 1)).Unit * 11, h.moc.LoKinh.Position)
		ask("aim", h.moc.LoKinh.Position)
		shot("3-lo-kinh")
		for _, name in { "lo", "buon", "bia" } do
			ask("bag", name)
			shot("4-bang-" .. name)
		end
		ask("small", 667, 317)
		for _, name in { "lo", "buon" } do
			ask("bag", name)
			shot("5-dien-thoai-" .. name)
		end
		ask("bag", nil)
		Run.startMatch(7)
		h.stage("day", 2)
		Run.day = 2
		Run.stage = "dawn"
		task.wait(R.DAWN_SECS > 0 and 0.5 or 0)
		h.stage("camp", 5)
		task.wait(2)
		shot("6-trai")
		ask("result")
		shot("7-tong-ket")
		return
	end
	Run.startMatch(7)
	h.stage("day", 2)
	for n, list in only == "tranX3" and { [3] = { { "TachHinh", 10, 2.6 } } } or { [2] = { { "CanhQuat", 9, 0.7 }, { "ReTroi", 12, 1 }, { "TanLua", 14, 1 }, { "SongRe", 16, 1.5 } }, [3] = { { "ChemNgang", 8, 0.6 }, { "ManhGuong", 14, 0.8 }, { "LuotGuong", 16, 0.8 }, { "HienHinh", 9, 1.3 }, { "TachHinh", 10, 2.6 } } } do
		Run.day, Run.stage = n, "day"
		Run.toNight()
		h.stage("night", 4)
		task.wait(3)
		Fight.hold()
		Fight.refill(p)
		shot(n .. "-0-dung")
		for i, a in list do
			Fight.refill(p)
			Fight.force(p, a[1], a[2])
			task.wait(math.max(0.05, a[3] - 0.4))
			shot(("%d-%d-%s"):format(n, i, a[1]))
			task.wait(1.5)
			Fight.hold()
		end
	end
end

return T
