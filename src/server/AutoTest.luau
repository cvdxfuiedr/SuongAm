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
			local miss = ArtNames.missing(art:FindFirstChild(id), set.BO_PHAN)
			check("đủ bộ phận " .. id, #miss == 0, table.concat(miss, ", "))
		end
		for file, names in { HieuUngMoi = ArtNames.HIEU_UNG_MOI, SanDau = ArtNames.SAN, KeGacChuong = ArtNames.BO_PHAN, VuKhi = ArtNames.VU_KHI, HieuUng = ArtNames.HIEU_UNG } do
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
			local late
			if button then
				task.spawn(function() late = ask("react", button, lead, DIST) end)
				task.wait(0.35)
			end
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
			if boss().cfg.id == "NuHoangGuong" then A.split(check, until_, ask, Fight, p, d, boss) end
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
		local p0 = ask("where"); ask("tap", "Ne"); task.wait(0.9)
		local gone = (ask("where") - p0).Magnitude
		check("né đi khoảng 14 stud", gone > 10 and gone < 18, gone)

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

-- Nữ Hoàng tách hình: chém hình giả thì vỡ, chém hình thật thì các hình tan
function A.split(check, until_, ask, Fight, p, d, boss)
	local function cut(k): boolean
		-- dời hình tới trước mặt người rồi bấm Đánh
		local q = d.root.Position - workspace.SanDau.TamSan.Position
		local look = d.root.CFrame.LookVector
		k.x, k.z = q.X + look.X * 6, q.Z + look.Z * 6
		task.wait(0.35)
		local cf = d.root.CFrame
		local at = Vector3.new(k.x, 0, k.z) + workspace.SanDau.TamSan.Position
		d.root.Parent:PivotTo(CFrame.lookAt(cf.Position, Vector3.new(at.X, cf.Position.Y, at.Z)))
		ask("tap", "Danh")
		task.wait(0.6)
		return true
	end
	Fight.hold()
	Fight.refill(p)
	task.wait(1)
	Fight.force(p, "TachHinh", 14)
	check("tách ra 2 hình giả", until_(function() return boss().clones ~= nil and #boss().clones == 2 end, 4))
	boss().untilT = Fight.clock() + 60 -- đứng yên cho dễ chém
	task.wait(0.6)
	check("client thấy đủ 3 hình", ask("figures") == 3, ask("figures"))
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
