-- Autotest bước 1, chỉ chạy trong place test (có ServerStorage.AutoTestRequest).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StudioTestService = game:GetService("StudioTestService")
local Shared = ReplicatedStorage.Shared
local C = require(Shared.CombatConfig)
local B = require(Shared.BossConfig)
local ArtNames = require(Shared.ArtNames)
local A = {}

function A.run(Fight)
	local pass, fail = 0, 0
	-- "don0" / "don150": né, đỡ từng đòn boss ở độ trễ 0 / 150 ms | "danh": đánh boss, nút, điện thoại, thắng thua | trống: cả hai
	local only = game:GetService("ServerStorage").AutoTestRequest:GetAttribute("Phan") or ""
	local function check(name, ok, d)
		if ok then pass += 1 else fail += 1 end
		print(("[AUTOTEST] %s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
	end
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "ThuNghiem", ReplicatedStorage
	local ready = false
	ReplicatedStorage.Mang.HanhDong.OnServerEvent:Connect(function(_, m)
		if m == "testReady" then ready = true end
	end)
	local function until_(fn, secs)
		local t = os.clock()
		while os.clock() - t < secs do
			if fn() then return true end
			task.wait()
		end
		return false
	end
	local ok, err = xpcall(function()
		check("client sẵn sàng", until_(function() return ready end, 40))
		local p = Players:GetPlayers()[1]
		local function ask(...) return rf:InvokeClient(p, ...) end
		until_(function() local _, b, _, s = Fight.debug(); return b and s == "fight" end, 10)
		local fighters, _, _, state = Fight.debug()
		local function boss() local _, b = Fight.debug(); return b end
		check("trận bắt đầu", state == "fight" and boss() ~= nil, state)
		local art = ReplicatedStorage.DoHoa
		for id, set in ArtNames.BOSS do
			local miss = ArtNames.missing(art:FindFirstChild(id) or art.Map2_Trum:FindFirstChild(id) or art.Map3_Trum:FindFirstChild(id), set.BO_PHAN)
			check("đủ bộ phận " .. id, #miss == 0, table.concat(miss, ", "))
		end
		for file, names in { HieuUngMoi = ArtNames.HIEU_UNG_MOI, HieuUngBoss = ArtNames.HIEU_UNG_BOSS, SanDau = ArtNames.SAN, KeGacChuong = ArtNames.BO_PHAN, VuKhi = ArtNames.VU_KHI, HieuUng = ArtNames.HIEU_UNG } do
			local miss = ArtNames.missing(file == "SanDau" and workspace:FindFirstChild(file) or art:FindFirstChild(file), names)
			check("đồ họa đủ tên: " .. file, #miss == 0, table.concat(miss, ","))
		end
		Fight.hold()
		until_(function() return fighters[p].root ~= nil end, 10)
		task.wait(1.5)
		local s = ask("status")
		check("client dựng boss từ file đồ họa", s.built > 20, s.built)
		task.wait(1)
		local w, hand = p.Character:FindFirstChild("VuKhi"), p.Character:FindFirstChild("RightHand")
		local cam = w and w:FindFirstChild("Cam", true)
		check("vũ khí nằm trong tay", cam and hand and (cam.Position - hand.Position).Magnitude < 1, cam and (cam.Position - hand.Position).Magnitude)
		check("mọi hiệu ứng chạy được", ask("fx") == "", ask("fx"))
		print(("[AUTOTEST] khung hình client: %.0f"):format(s.fps))
		local d = fighters[p]
		local grounded = math.abs(d.root.Position.Y - workspace.SanDau.TamSan.Position.Y - d.restY)
		check("đứng đúng mặt sân (để đo nhảy)", grounded < 0.6, grounded)

		if only:sub(1, 3) == "anh" then
			A.album(only, ask, until_, Fight, p, d, boss)
			return
		end
		local soKhoi = only ~= "danh" and ask("khop") or 0
		if only ~= "danh" then
		-- từng đòn: đứng yên thì trúng, né thì thoát, đỡ chuẩn thì ăn
		local DIST = 8
		local trace = ""
		local function round(attack, button, lead)
			local c = boss().cfg
			local DIST = c.ATTACKS[attack].inner and 14 or c == B and DIST or c.RADIUS + 4.5 -- sóng rễ: đứng sát gốc là an toàn nên phải ra xa
			Fight.hold()
			Fight.refill(p)
			task.wait(0.7)
			local function pairUp() -- cặp đôi: con ra đòn ở trước mặt, con kia sau lưng người
				local q = d.root.Position - workspace.SanDau.TamSan.Position
				boss().x, boss().z = q.X, q.Z - DIST
				boss().clones[1].x, boss().clones[1].z = q.X, q.Z + 10
			end
			if c.PAIR then
				-- đỡ phải quay mặt vào con đang đánh: đang khóa con sau lưng thì bấm KHÓA để đổi, như người chơi thật
				for _ = 1, 3 do
					pairUp()
					task.wait(0.4)
					if d.root.CFrame.LookVector.Z < -0.5 then break end
					ask("tap", "Khoa")
				end
			end
			local late
			if button then
				task.spawn(function() late = ask("react", button, lead, DIST) end)
				task.wait(0.35)
			end
			if c.PAIR then pairUp() end
			Fight.force(p, attack, DIST)
			local t0, last = os.clock(), nil
			trace = ""
			local con = game:GetService("RunService").Heartbeat:Connect(function()
				local q, b = d.root.Position - workspace.SanDau.TamSan.Position, boss()
				local now = ("người %.0f,%.0f boss %.0f,%.0f"):format(q.X, q.Z, b.x, b.z)
				if now ~= last and #trace < 700 then
					last = now
					trace ..= (" [%.2f] %s"):format(os.clock() - t0, now)
				end
			end)
			-- xong khi có kết quả, hoặc đòn đã bay qua mà không chạm ai
			local flew = false
			until_(function()
				local _, _, list = Fight.debug()
				flew = flew or #list > 0
				return Fight.lastResult ~= nil or (flew and #list == 0)
			end, 5)
			con:Disconnect()
			local r = Fight.lastResult
			Fight.hold()
			task.wait(0.5)
			return r and r.result or "không chạm", late
		end
		if only:sub(1, 3) == "lap" then
			-- lặp né rồi đỡ nhiều lần để đo độ ổn định
			local slid = ask("slideCount")
			for i = 1, 6 do
				local n = round("DamChan", "Ne", 0.2)
				local r, late = round("DamChan", "Do", 0.1)
				print("[AUTOTEST] vết " .. i .. " " .. r .. " bấm lệch " .. tostring(late) .. trace)
				local x = Fight.lastResult or {}
				local s = ask("slideCount")
				check("lặp né " .. i .. " không bị văng", s == slid, s)
				slid = s
				check("lặp né " .. i, n == "dodge" or n == "không chạm", n)
				check("lặp đỡ chuẩn " .. i, r == "parry", ("né %s rồi %s | tới server sau %.3f | server chờ %.3f | server khựng %.3f | giơ đỡ trước %.3f"):format(n, r, x.lateRaw or -1, x.waited or -1, x.hitch or -1, x.guardAgo or -1))
			end
			return
		end
		-- "don0CT", "don150NH"...: chữ cuối chọn boss (tools/autotest.ps1 đặt thuộc tính Boss)
		for _, lag in only:match("^don0") and { 0 } or only:match("^don150") and { 0.15 } or { 0, 0.15 } do
			ask("lag", lag)
			task.wait(0.3)
			for name, a in boss().cfg.ATTACKS do
				if a.damage == 0 then continue end -- tách hình: không phải đòn
				local tag = (" %s, trễ %d ms"):format(name, lag * 1000)
				if lag == 0 then
					local r = round(name)
					check("đứng yên thì trúng:" .. tag, r == "hit", r)
				end
				local r2, l2 = round(name, "Ne", 0.2)
				check("né đúng lúc thì thoát:" .. tag, r2 == "dodge" or r2 == "không chạm", r2 .. " lệch " .. tostring(l2))
				local r3, l3 = round(name, "Do", 0.1)
				check("đỡ chuẩn:" .. tag, r3 == "parry", r3 .. " lệch " .. tostring(l3))
			end
		end
		ask("lag", 0)
		end
		if only:sub(1, 3) == "don" then
			if boss().cfg.id == "LaoTuong" then A.binhKhi(check, until_, ask, Fight, p, d, boss) end
			local kh = ask("khopXong")
			check("hình boss liền khớp suốt các đòn: " .. boss().cfg.id, soKhoi > 20 and kh.khung > 300 and kh.khop < 0.05 and kh.khoi < 0.05 and kh.thua == 0, ("%d khối, %d khung, hở khớp %.3f (%s), xô %.3f"):format(soKhoi, kh.khung, kh.khop, kh.dau, kh.khoi))
			if boss().cfg.id == "NuHoangGuong" then A.split(check, until_, ask, Fight, p, d, boss) end
			if boss().cfg.PAIR and only:match("^don0") then A.pair(check, until_, ask, Fight, p, d, boss) end
			if boss().cfg.ECHO and only:match("^don0") then A.echo(check, until_, ask, Fight, p, d, boss) end
			if boss().cfg.POOL and only:match("^don0") then A.pool(check, until_, ask, Fight, p, d, boss) end
			return
		end

		-- đánh boss
		local function near()
			local pos = d.root.Position - workspace.SanDau.TamSan.Position
			local b = boss()
			b.x, b.z = pos.X, pos.Z - 6
		end
		Fight.refill(p); Fight.hold(); near(); task.wait(0.6)
		local h0 = boss().hp
		ask("tap", "Danh"); task.wait(0.5)
		check("đòn nhẹ trừ 20", h0 - boss().hp == 20, h0 - boss().hp)
		task.wait(1); h0 = boss().hp
		ask("tap", "Danh", 1.1); task.wait(0.8)
		check("giữ nút: nhẹ rồi nặng = 75", h0 - boss().hp == 75, h0 - boss().hp)
		boss().poise = 1; task.wait(1)
		ask("tap", "Danh"); task.wait(0.6)
		check("hết điểm trụ thì choáng", boss().state == "stagger", boss().state)
		h0 = boss().hp
		ask("tap", "Danh"); task.wait(1)
		check("kết liễu trừ 150", h0 - boss().hp == 150, h0 - boss().hp)
		Fight.hold(); d.f.hp = 100; ask("tap", "Khoa"); ask("tap", "Khoa")
		local keep = Fight.refill(p); keep.hp = 100
		Fight.force(p, "BoChuy", 8); until_(function() return Fight.lastResult ~= nil end, 2); Fight.hold(); task.wait(0.8)
		local before = d.f.hp
		ask("tap", "Binh"); task.wait(1.5)
		check("uống bình hồi 150", d.f.hp - before == 150 and d.f.flasks == 2, d.f.hp - before)
		local st = ask("status")
		check("client khớp server", st.hp == d.f.hp and st.flasks == d.f.flasks, st.hp .. "/" .. d.f.hp)

		-- né đi được bao xa
		Fight.refill(p); Fight.hold(); boss().x, boss().z = 30, -30; task.wait(0.8)
		local mid = workspace.SanDau.TamSan.Position
		local was = ask("where") - mid -- các bài trước né lùi mãi, có khi đang dựa lưng vào tường
		p.Character:PivotTo(CFrame.new(mid + Vector3.new(0, 3.2, 0))); task.wait(0.8)
		local p0 = ask("where"); ask("tap", "Ne"); task.wait(0.9)
		local gone = (ask("where") - p0).Magnitude
		check("né đi khoảng 14 stud", gone > 10 and gone < 18, ("%.1f, trước đó đứng cách giữa sân %.0f"):format(gone, Vector3.new(was.X, 0, was.Z).Magnitude))

		-- lăn 4 lần vào tường: không ngã, không văng, vẫn ở sát tường
		local s0 = ask("slideCount")
		for _ = 1, 4 do
			Fight.refill(p); Fight.hold()
			local q = d.root.Position - workspace.SanDau.TamSan.Position
			boss().x, boss().z = q.X, q.Z - 10
			task.wait(0.4); ask("tap", "Ne"); task.wait(0.8)
		end
		local wall = d.root.Position - workspace.SanDau.TamSan.Position
		check("lăn vào tường không bị văng", ask("slideCount") == s0 and wall.Z > 44 and math.abs(wall.Y - d.restY) < 1, ("z %.1f, văng %d lần"):format(wall.Z, ask("slideCount") - s0))

		-- nút qua Input Action System
		for _, name in { "Ne", "Do", "Binh" } do
			local got, e, mouse = ask("binding", name)
			check("Input Action System bắn nút " .. name, got, e .. " chuột IAS=" .. tostring(mouse))
		end
		print("[AUTOTEST] tiếng theo máy: " .. ask("lang"))
		-- điện thoại
		for _, z in { { 667, 375 }, { 740, 360 }, { 812, 375 }, { 844, 390 } } do
			for _, code in { "vi", "en" } do
				local bad = ask("phone", z[1], z[2] - 58, code)
				check(("giao diện điện thoại %dx%d tiếng %s"):format(z[1], z[2], code), bad == "", bad)
			end
		end
		-- pha 2, chết, thắng
		Fight.refill(p); Fight.hold(); near()
		local b = boss(); b.hp = b.maxHp * 0.5 + 5; b.untilT = Fight.clock() + 0.9; task.wait(0.3)
		ask("tap", "Danh")
		check("còn nửa máu thì sang pha 2", until_(function() return boss().phase == 2 end, 4))
		Fight.refill(p).hp = 1
		Fight.force(p, "BoChuy", 8)
		check("gục thì thua", until_(function() local _, _, _, x = Fight.debug(); return x == "wiped" end, 3))
		check("tự đánh lại từ đầu", until_(function() local _, bb, _, x = Fight.debug(); return x == "fight" and bb.hp == bb.maxHp and not d.f.dead end, 6))
		task.wait(0.5); Fight.hold(); near(); boss().hp = 5; task.wait(0.6)
		ask("tap", "Danh")
		check("hạ boss thì thắng", until_(function() local _, _, _, x = Fight.debug(); return x == "won" end, 2))
	end, debug.traceback)
	if not ok then
		check("autotest chạy hết", false, err)
	end
	print(("[AUTOTEST] KẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
	task.wait(0.5)
	StudioTestService:EndTest(("%d PASS, %d FAIL"):format(pass, fail))
end

-- Lão Tướng: tụt máu thì đổi binh khí, đúng món của pha đó hiện, chỉ ra đòn của pha đó
function A.binhKhi(check, until_, ask, Fight, p, d, boss)
	local THAN = { "ChanPhai", "ChanTrai", "Dau", "TayPhai", "TayTrai", "Than" }
	local CO = { { "Choang", "GiaoLung", "Guom" }, { "Choang", "Giao" }, { "GangPhai", "GangTrai" } }
	for pha = 1, 3 do
		local b = boss()
		if pha > 1 then
			Fight.refill(p)
			b.hp = b.maxHp * b.cfg.PHASE_AT[pha - 1] - 1
			b.roarDue, b.state, b.untilT = true, "recover", 0
			check(("tụt máu thì sang pha %d"):format(pha), until_(function() return boss().phase == pha end, 4), boss().phase)
			task.wait(0.4)
		end
		local want = table.clone(THAN)
		for _, n in CO[pha] do table.insert(want, n) end
		table.sort(want)
		local got = ask("bossHien")
		check(("pha %d: đúng binh khí hiện"):format(pha), got == table.concat(want, " "), got)
		b.state, b.untilT = "chase", 0
		local seen, sai, n = {}, "", 0
		until_(function()
			d.f.hp = d.f.hpMax or d.f.hp
			local a = boss().atk
			if a and seen.last ~= a.seq then
				seen.last, n = a.seq, n + 1
				if b.cfg.ATTACKS[a.name].pha ~= pha then sai ..= a.name .. " " end
			end
			return n >= 4
		end, 25)
		check(("pha %d: tự ra đòn, đúng đòn của pha"):format(pha), n >= 4 and sai == "", ("%d đòn, sai: %s"):format(n, sai))
		Fight.hold()
	end
	-- đánh nhát cuối thì ngã, không lơ lửng
	Fight.refill(p)
	task.wait(0.8)
	local b, tam = boss(), workspace.SanDau.TamSan.Position
	local truoc = ask("bossCao")
	local pos = d.root.Position - tam
	Fight.setBoss({ hp = 5, state = "recover", untilT = Fight.clock() + 99, x = pos.X, z = pos.Z - b.cfg.RADIUS - 3 })
	task.wait(0.8)
	for _ = 1, 4 do
		ask("tap", "Danh")
		if until_(function() return b.state == "dead" end, 1.2) then break end
	end
	check("đánh hết máu thì chết", b.state == "dead", b.state)
	task.wait(2)
	local sau = ask("bossCao")
	check("chết thì khuỵu xuống, chạm đất, không lơ lửng", sau.than < truoc.than - 1 and sau.chan - tam.Y < 0.6 and sau.chan - tam.Y > -1.5, ("thân %.1f -> %.1f, thấp nhất %.2f %s"):format(truoc.than - tam.Y, sau.than - tam.Y, sau.chan - tam.Y, sau.ai))
end

-- dời hình k tới trước mặt người rồi bấm Đánh
local function cutBody(ask, d, k)
	local q = d.root.Position - workspace.SanDau.TamSan.Position
	local look = d.root.CFrame.LookVector
	k.x, k.z = q.X + look.X * 6, q.Z + look.Z * 6
	task.wait(0.35)
	local cf = d.root.CFrame
	local at = Vector3.new(k.x, 0, k.z) + workspace.SanDau.TamSan.Position
	d.root.Parent:PivotTo(CFrame.lookAt(cf.Position, Vector3.new(at.X, cf.Position.Y, at.Z)))
	ask("tap", "Danh")
	task.wait(0.6)
end

-- những khối client đang vẽ, lọc theo màu và vật liệu mẫu trong art/HieuUngBoss.rbxm: { vị trí so với tâm sân, cỡ }
local function drawn(ask, name: string)
	local src = ReplicatedStorage.DoHoa.HieuUngBoss[name]
	local r, g, b = math.round(src.Color.R * 255), math.round(src.Color.G * 255), math.round(src.Color.B * 255)
	local out = {}
	for _, q in game:GetService("HttpService"):JSONDecode(ask("scene")).parts do
		if q[4][1] == r and q[4][2] == g and q[4][3] == b and q[2][2] > -100 and (q[7] == 1) == (src.Material == Enum.Material.Neon) then
			table.insert(out, { at = Vector3.new(q[2][1], q[2][2], q[2][3]) - workspace.SanDau.TamSan.Position, size = Vector3.new(q[3][1], q[3][2], q[3][3]) })
		end
	end
	return out
end

-- Mũi tên báo đòn từ ngoài khung nhìn. Khóa một thân trước mặt, thân số by giơ đòn sau lưng thì có mũi tên, ở trước mặt thì không.
-- figs: các thân { thân thật, thân 1, thân 2... }. Đang đứng yên (hold / gầm) nên báo đòn gửi thẳng cho client, không ai trúng gì.
-- khóa đúng thân đang ở trước mặt: khóa thân khác thì bấm KHÓA để đổi, như người chơi thật. place: xếp lại chỗ đứng
local function lockFront(until_, ask, d, place)
	place()
	task.wait(0.8)
	return until_(function()
		if d.root.CFrame.LookVector.Z < -0.99 then return true end
		ask("tap", "Khoa")
		place()
		task.wait(0.8)
		return false
	end, 7)
end
local function threat(check, until_, ask, Fight, p, d, figs, attack: string)
	local tam = workspace.SanDau.TamSan.Position
	local function put(front: number, back: number?) -- thân front trước mặt, back sau lưng, còn lại đứng cạnh thân front
		local q = d.root.Position - tam
		local side = 6
		for i, k in figs do
			if i == front then
				k.x, k.z = q.X, q.Z - 10
			elseif i == back then
				k.x, k.z = q.X, q.Z + 20
			else
				k.x, k.z = q.X + side, q.Z - 13
				side = -side
			end
		end
	end
	local function raise(by: number): any
		local t = Fight.clock()
		Fight.toAll("boss", { type = "attack", name = attack, startAt = t, hitAt = t + 1, endAt = t + 2, seq = 0, by = by > 0 and by or nil })
		task.wait(0.4)
		return ask("threat")
	end
	local turns = {}
	for i in figs do
		local front = i % #figs + 1
		check(("khóa được thân %d ở trước mặt"):format(front), lockFront(until_, ask, d, function() put(front, i) end), d.root.CFrame.LookVector.Z)
		Fight.refill(p)
		task.wait(0.5)
		local before, s = ask("threat"), raise(i - 1)
		check(("thân %d ra đòn sau lưng: mũi tên hiện, chỉ xuống dưới"):format(i), not before.on and s.on and s.by == i - 1 and math.abs(s.turn) > 135, ("trước %s, hiện %s, thân %d, góc %d"):format(tostring(before.on), tostring(s.on), s.by, s.turn))
		check(("thân %d ra đòn sau lưng: máy quay không bị giật sang"):format(i), s.look:Dot(before.look) > 0.97 and s.face.Z < -0.9, ("%.2f, mặt %.2f"):format(s.look:Dot(before.look), s.face.Z))
		-- góc mũi tên phải đúng hướng thân đang giơ đòn, nhìn theo máy quay
		local to, right = Vector3.new(figs[i].x, 0, figs[i].z) + tam - d.root.Position, s.look:Cross(Vector3.yAxis)
		local want = math.deg(math.atan2(to:Dot(right), to:Dot(s.look)))
		check(("thân %d: mũi tên chỉ đúng hướng"):format(i), math.abs((s.turn - want + 180) % 360 - 180) <= 4, ("%d, đúng ra %.0f"):format(s.turn, want))
		table.insert(turns, s.turn)
		task.wait(0.75)
		s = ask("threat")
		check(("thân %d: tới lúc chém thì mũi tên tắt"):format(i), not s.on and s.left <= 0, s.left)
		put(front)
		task.wait(0.6)
		s = raise(i - 1)
		check(("thân %d ra đòn trong khung nhìn: không có mũi tên"):format(i), not s.on and s.by == i - 1 and s.left > 0, ("hiện %s, còn %.2f"):format(tostring(s.on), s.left))
		task.wait(0.8)
	end
	return turns
end

-- Cặp Chó Xích: đủ hai con, máu tính riêng, một con ngã con kia vẫn đánh, xích nối hai cổ
function A.pair(check, until_, ask, Fight, p, d, boss)
	local function freeze() -- "gầm" mãi: hai con đứng im mà vẫn chém được
		boss().state, boss().untilT = "roar", Fight.clock() + 999
	end
	Fight.hold()
	Fight.refill(p)
	task.wait(1)
	freeze()
	local b, mate = boss(), boss().clones[1]
	check("server có đủ hai con chó", mate ~= nil and not b.fallen and not mate.fallen)
	check("client thấy đủ hai con chó", ask("figures") == 2, ask("figures"))
	task.wait(0.6)
	threat(check, until_, ask, Fight, p, d, { b, mate }, "Ngoam")
	-- đòn thật do server ra, con đầu ở sau lưng
	local q = d.root.Position - workspace.SanDau.TamSan.Position
	check("khóa con sau, con đầu ở sau lưng", lockFront(until_, ask, d, function()
		b.x, b.z, mate.x, mate.z = q.X, q.Z + 22, q.X, q.Z - 10
	end))
	Fight.refill(p)
	Fight.force(p, "Vo", -22)
	mate.x, mate.z = q.X, q.Z - 10
	task.wait(0.4)
	local s = ask("threat")
	check("đòn thật từ sau lưng: mũi tên hiện", s.on and s.by == 0, ("hiện %s, thân %d, còn %.2f, góc %d"):format(tostring(s.on), s.by, s.left, s.turn))
	Fight.hold()
	task.wait(0.3)
	check("đòn bị hủy thì mũi tên tắt", not ask("threat").on)
	freeze()
	mate.x, mate.z = b.x + 12, b.z
	Fight.refill(p)
	task.wait(0.8)
	local links, far0, far1 = drawn(ask, "MatXich"), math.huge, math.huge
	for _, k in links do
		far0 = math.min(far0, (Vector3.new(k.at.X - b.x, 0, k.at.Z - b.z)).Magnitude)
		far1 = math.min(far1, (Vector3.new(k.at.X - mate.x, 0, k.at.Z - mate.z)).Magnitude)
	end
	check("xích hiện, nối từ con này tới con kia", #links >= 20 and far0 < 4 and far1 < 4, ("%d mắt, cách %.1f và %.1f"):format(#links, far0, far1))
	local own, other = mate.own, b.own
	cutBody(ask, d, mate)
	check("chém con sau: chỉ con sau mất máu, thanh máu là tổng", mate.own < own and b.own == other and math.abs(b.hp - b.own - mate.own) < 0.01, ("%.0f"):format(own - mate.own))
	mate.x, mate.z = mate.x + 16, mate.z
	own = mate.own
	cutBody(ask, d, b)
	check("chém con đầu: chỉ con đầu mất máu, thanh máu là tổng", b.own < other and mate.own == own and math.abs(b.hp - b.own - mate.own) < 0.01, ("%.0f"):format(other - b.own))
	b.own = 5
	b.hp = b.own + mate.own
	Fight.refill(p)
	cutBody(ask, d, b)
	check("con đầu ngã, trận vẫn tiếp", b.fallen == true and b.state ~= "dead" and select(4, Fight.debug()) == "fight")
	check("client còn thấy một con", ask("figures") == 1, ask("figures"))
	local lie = Vector3.new(b.x, 0, b.z)
	b.untilT = Fight.clock()
	check("con kia gầm rồi sang pha 2", until_(function() return b.phase == 2 end, 4), b.phase)
	Fight.refill(p)
	Fight.lastResult = nil
	check("con kia vẫn đánh trúng người", until_(function() return Fight.lastResult ~= nil end, 15), Fight.lastResult and Fight.lastResult.attack)
	check("con đã ngã nằm yên một chỗ", (Vector3.new(b.x, 0, b.z) - lie).Magnitude < 0.01)
	Fight.refill(p)
	freeze()
	task.wait(0.5)
	links = drawn(ask, "MatXich")
	check("một con ngã: xích vẫn còn trên cổ con kia", #links >= 20, #links)
	mate.own, b.hp = 5, 5
	Fight.refill(p)
	cutBody(ask, d, mate)
	check("hạ nốt con kia thì thắng", until_(function() return select(4, Fight.debug()) == "won" end, 2), select(4, Fight.debug()))
end

-- Mẹ Đầm Lầy: vũng nước nằm lại, đứng trong thì mất máu, bước ra là hết
function A.pool(check, until_, ask, Fight, p, d, boss)
	Fight.hold()
	Fight.refill(p)
	task.wait(1)
	Fight.force(p, "DangNuoc", 12)
	check("dâng nước để lại vũng", until_(function() return #boss().zones > 0 end, 4))
	local b = boss()
	b.state, b.untilT = "roar", Fight.clock() + 999 -- đứng im cho dễ đo
	table.clear(b.later)
	local z = b.zones[1]
	z.till += 30
	until_(function() return Fight.clock() > z.from end, 3)
	Fight.refill(p)
	local h0, t0 = d.f.hp, Fight.clock()
	task.wait(2)
	local rate = (h0 - d.f.hp) / d.f.hpMax / (Fight.clock() - t0)
	check("đứng trong nước mất máu dần, đúng tốc độ", rate > b.cfg.BURN * 0.6 and rate < b.cfg.BURN * 1.4, ("%.3f mỗi giây, bảng số %.3f"):format(rate, b.cfg.BURN))
	local seen = drawn(ask, "NuocSau")
	check("client vẽ đủ vũng nước", #seen == #z.spots, #seen .. "/" .. #z.spots)
	local fits = #seen > 0
	for _, k in seen do
		fits = fits and math.abs(k.size.Y - 2 * b.cfg.ATTACKS.DangNuoc.radius) < 0.1 and k.at.Y < 1
	end
	check("vũng nước đúng cỡ vùng mất máu, nằm sát đất", fits)
	local q = d.root.Position - workspace.SanDau.TamSan.Position
	local out = nil
	for i = 0, 23 do -- chỗ khô gần nhất
		for _, r in { 8, 11, 14, 18 } do
			local x, zz = q.X + math.sin(i / 24 * 6.283) * r, q.Z + math.cos(i / 24 * 6.283) * r
			local dry = x * x + zz * zz < 38 ^ 2
			for _, s in z.spots do
				dry = dry and (x - s.x) ^ 2 + (zz - s.z) ^ 2 > 7.5 ^ 2
			end
			if dry and (not out or r < out.r) then out = { x = x, z = zz, r = r } end
		end
	end
	d.root.Parent:PivotTo(CFrame.new(workspace.SanDau.TamSan.Position + Vector3.new(out.x, d.restY + 0.2, out.z)))
	task.wait(0.8)
	h0 = d.f.hp
	task.wait(1.5)
	check("bước ra khỏi nước là hết mất máu", d.f.hp >= h0 and d.f.hp > 0, h0 - d.f.hp)
	Fight.hold()
	task.wait(0.5)
	check("hết trận thì nước rút", #b.zones == 0 and #drawn(ask, "NuocSau") == 0)
end

-- Vua Sương: đứng yên thì dính cả tiếng vọng, bước ngang ra thì không. Có dấu báo nằm lại chỗ cũ
function A.echo(check, until_, ask, Fight, p, d, boss)
	local E = boss().cfg.ECHO
	local function swing(name: string, leave: boolean)
		Fight.hold()
		Fight.refill(p)
		task.wait(1)
		Fight.force(p, name, 8)
		until_(function() return Fight.lastResult ~= nil end, 4)
		local first = Fight.lastResult and Fight.lastResult.result
		Fight.lastResult = nil
		Fight.refill(p)
		boss().x, boss().z = boss().x, boss().z - 30 -- vua đi chỗ khác, tiếng vọng vẫn ở đây
		boss().untilT = Fight.clock() + 99
		task.wait(0.25)
		local drawn = ask("echoes")
		if leave then
			local q = d.root.Position
			d.root.Parent:PivotTo(d.root.CFrame + Vector3.new(q.X > workspace.SanDau.TamSan.Position.X and -12 or 12, 0, 0))
		end
		until_(function() return Fight.lastResult ~= nil end, E.delay + 0.6)
		local r = Fight.lastResult
		return first, r and r.result or "không chạm", drawn
	end
	local a, b, drawn = swing("ChemXuong", false)
	check("đứng yên: trúng nhát thật rồi trúng tiếng vọng", a == "hit" and b == "hit", a .. " / " .. b)
	check("có dấu báo tiếng vọng nằm dưới đất", drawn == 1, drawn)
	a, b = swing("ChemXuong", true)
	check("bước ngang ra: tiếng vọng trượt", a == "hit" and b == "không chạm", a .. " / " .. b)
	a, b = swing("CamKiem", false)
	check("cắm kiếm: vòng sóng vọng lại", a == "hit" and b == "hit", a .. " / " .. b)
	Fight.hold()
	task.wait(0.4)
	check("hết đòn thì dấu tan hết", ask("echoes") == 0, ask("echoes"))
end

-- dựng cảnh trận để chụp hình: tools\autotest.ps1 -Phan anhCX rồi node tools/xem-canh.mjs anhCX
function A.album(only: string, ask, until_, Fight, p, d, boss)
	local function shot(name: string)
		local json = ask("scene")
		local n = math.ceil(#json / 900)
		for i = 1, n do
			print(("[CANH] %s %d/%d %s"):format(name, i, n, json:sub((i - 1) * 900 + 1, i * 900)))
		end
		task.wait(0.2)
	end
	local function hit(name: string, dist: number, wait_: number, tag: string?) -- ép ra đòn rồi chụp sau wait_ giây
		Fight.hold()
		Fight.refill(p)
		task.wait(0.8)
		if boss().cfg.PAIR and not boss().fallen then
			local q = d.root.Position - workspace.SanDau.TamSan.Position
			boss().clones[1].x, boss().clones[1].z = q.X + (name == "GiatXich" and 0 or 7), q.Z + 10
		end
		Fight.force(p, name, dist)
		if boss().clones and boss().fallen then
			local q = d.root.Position - workspace.SanDau.TamSan.Position
			boss().clones[1].x, boss().clones[1].z = q.X, q.Z - dist
		end
		task.wait(wait_)
		shot(name .. (tag or ""))
	end
	Fight.hold()
	Fight.refill(p)
	task.wait(1.5)
	shot("Dung")
	if boss().cfg.id == "QuyDaBao" then
		hit("Cao", 9, 0.75)
		hit("BoNhao", 9, 2.15)
		hit("VoCanh", 12, 1.3)
		hit("GoiSet", 10, 1.3)
		hit("TiaSet", 14, 1.2)
	elseif boss().cfg.ECHO then
		hit("ChemXuong", 9, 1.05)
		hit("ChemXuong", 9, 1.7, "Vong")
		hit("QuetKiem", 9, 0.95)
		hit("CamKiem", 12, 1.3)
		hit("XeSuong", 14, 1.15)
	elseif boss().cfg.PAIR then
		hit("Ngoam", 9, 0.5)
		hit("Vo", 14, 0.7)
		hit("GiatXich", 10, 0.85)
		local b = boss()
		Fight.hold()
		b.own = 1
		local q = d.root.Position - workspace.SanDau.TamSan.Position
		b.x, b.z = q.X - 9, q.Z - 8
		task.wait(0.5)
		b.own = 0
		b.fallen, b.phase = true, 2
		Fight.toAll("boss", { type = "fallen" })
		hit("QuayXich", 9, 0.8)
	else
		hit("QuatTay", 10, 0.8)
		hit("DapBun", 10, 0.95)
		hit("SongBun", 14, 1.55)
		hit("PhunDoc", 16, 1.25)
		hit("DangNuoc", 11, 1.1)
		task.wait(1.4)
		shot("NuocSau")
		boss().hp = 5
		boss().state = "roar"
		boss().untilT = Fight.clock() + 99
		cutBody(ask, d, boss())
		task.wait(1.2)
		shot("Nga")
	end
end

-- Nữ Hoàng tách hình: chém hình giả thì vỡ, chém hình thật thì các hình tan
function A.split(check, until_, ask, Fight, p, d, boss)
	local function cut(k)
		cutBody(ask, d, k)
	end
	Fight.hold()
	Fight.refill(p)
	task.wait(1)
	Fight.force(p, "TachHinh", 14)
	check("tách ra 2 hình giả", until_(function() return boss().clones ~= nil and #boss().clones == 2 end, 4))
	boss().untilT = Fight.clock() + 60 -- đứng yên cho dễ chém
	task.wait(0.6)
	check("client thấy đủ 3 hình", ask("figures") == 3, ask("figures"))
	local turns = threat(check, until_, ask, Fight, p, d, { boss(), boss().clones[1], boss().clones[2] }, "ChemNgang")
	check("mũi tên báo hình thật và hình giả như nhau", math.abs(math.abs(turns[1]) - math.abs(turns[2])) <= 6 and math.abs(math.abs(turns[1]) - math.abs(turns[3])) <= 6, table.concat(turns, ", "))
	boss().untilT = Fight.clock() + 60
	local hp, k = boss().hp, boss().clones[1]
	cut(k)
	check("chém hình giả: vỡ, boss không mất máu", k.gone == true and boss().hp == hp, boss().hp - hp)
	task.wait(2)
	Fight.refill(p)
	if boss().clones then
		boss().untilT = Fight.clock() + 60
		cut(boss())
		check("chém hình thật: các hình tan, boss mất máu", boss().clones == nil and boss().hp < hp, boss().hp - hp)
	else
		check("chém hình thật: các hình tan, boss mất máu", false, "các hình tan trước khi thử")
	end
end

return A
