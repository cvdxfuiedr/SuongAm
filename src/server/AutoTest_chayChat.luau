-- Autotest chất vũ khí (bước 10b) trên server và client thật: màu số, điểm yếu, trạng thái phát tác trên quái và trên trùm, bản đồ ghi chất, bốn vũ khí mới cầm được.
-- Chạy: tools\autotest.ps1 -Phan chayChat -TimeoutSec 420. Phần đọc màn hình ở tools/Autotest_chayChat.client.luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Chat, Night, B, BC = require(Shared.ChatLogic), require(Shared.NightConfig), require(Shared.BossConfig), require(Shared.BoCucLogic)
local ArtNames = require(Shared.ArtNames)

return function(t)
	local check, until_, ask, Fight, Run, Mobs, Loot, p = t.check, t.until_, t.ask, t.Fight, t.Run, t.Mobs, t.Loot or require(script.Parent.Loot), t.p
	local view = Instance.new("RemoteFunction")
	view.Name, view.Parent = "ThuChat", ReplicatedStorage
	local function look(...) return view:InvokeClient(p, ...) end
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 70), Run.stage)
	require(script.Parent.CanhGac).NEAR = 0
	task.wait(1.5)
	Mobs.clear()
	local art = ReplicatedStorage.DoHoa
	check("đồ họa đủ tên: VuKhi10, HieuUng10", #ArtNames.missing(art:FindFirstChild("VuKhi10"), ArtNames.VU_KHI_10) == 0 and #ArtNames.missing(art:FindFirstChild("HieuUng10"), ArtNames.HIEU_UNG_10) == 0)
	local function me() return (Fight.debug())[p] end
	local function st() return Loot.debug()[p] end
	local function arm(id, chat)
		st().s.weapons[2] = { id = id, tier = 1, fx = "mau", val = 0.06, chat = chat }
		ask("fire", "DoCap", "cam", 1)
		task.wait(0.3)
		ask("fire", "DoCap", "cam", 2)
		return until_(function() return me().f.mods.weapon == id and me().f.mods.chat == chat end, 3)
	end

	-- ===== bản đồ =====
	local n = 0
	for _, m in workspace.BanDo.Moc:GetChildren() do n += m:GetAttribute("Chat") and 1 or 0 end
	local big, dots, bad = look("map", true)
	check("bản đồ to: địa điểm ghi chất, chữ vừa ô", big >= 6 and dots == big and bad == "", ("%d chữ, %d chấm, server %d mốc, tràn: %s"):format(big, dots, n, bad))
	local small = look("map", false)
	check("bản đồ nhỏ: chỉ có chấm màu", small == 0, small)

	-- ===== bốn vũ khí mới =====
	local site = Run.site.Position
	pcall(p.RequestStreamAroundAsync, p, site, 6)
	local function put(z) p.Character:PivotTo(CFrame.lookAt(Vector3.new(site.X, site.Y + 3.2, site.Z + z), Vector3.new(site.X, site.Y + 3.2, site.Z - 20))) end
	put(8)
	task.wait(0.6)
	local dummyNow
	local function dummy(kind)
		dummyNow = nil
		Mobs.clear()
		Fight.refill(p)
		put(2.4) -- dao găm với tới khoảng 5,7 stud, đứng cách 4,4 cho món nào cũng tới
		local m = Mobs.spawn(kind, site.X, site.Y, site.Z - 2, { bac = 1, leash = 62 })
		dummyNow = m
		m.k = table.clone(m.k)
		m.k.attacks, m.k.block = {}, nil
		m.hp, m.maxHp = 90000, 90000
		task.spawn(function() -- bia tập: đứng yên một chỗ, không giơ khiên
			while Mobs.list and not m.gone and m.hp > 0 and dummyNow == m do
				m.x, m.z = site.X, site.Z - 2
				if m.state == "guard" then m.state, m.untilT = "idle", 0 end
				task.wait()
			end
		end)
		task.wait(0.7)
		return m
	end
	for _, id in ArtNames.VU_KHI_10 do
		check(id .. ": cầm lên được", arm(id, nil), me().f.mods.weapon)
		local model = p.Character:FindFirstChild("VuKhi")
		local cam, hand = model and model:FindFirstChild("Cam", true), p.Character:FindFirstChild("RightHand")
		check(id .. ": có hình trong tay", cam and hand and (cam.Position - hand.Position).Magnitude < 1 and #model:GetDescendants() > 5, model and #model:GetDescendants())
		local m = dummy("LinhDaoNgu")
		local hp = m.hp
		ask("tap", "Danh")
		check(id .. ": chém trúng", until_(function() return m.hp < hp end, 2), (function() local c = me().root.CFrame; return ("mất %.0f, người (%.1f %.1f %.1f) nhìn (%.2f %.2f), bia (%.1f %.1f %.1f) %s, đang %s"):format(hp - m.hp, c.X - site.X, c.Y - site.Y, c.Z - site.Z, c.LookVector.X, c.LookVector.Z, m.x - site.X, m.y - site.Y, m.z - site.Z, m.state, tostring(me().f.act and me().f.act.kind)) end)())
	end

	-- ===== từng chất trên quái =====
	for _, chat in Chat.ORDER do
		-- con nào yếu chất này thì lấy con đó
		local kind = "LinhDaoNgu"
		for k in require(Shared.MobConfig).KINDS do
			if Chat.sign(k, chat) == 1 and not require(Shared.MobConfig).KINDS[k].big then kind = k break end
		end
		check("cầm GuomDai chất " .. chat, arm("GuomDai", chat))
		local m = dummy(kind)
		look("seen")
		local hp0 = m.hp
		for _ = 1, 22 do
			if Chat.NO[chat] == nil and _ > 6 then break end
			if m.chat and (chat == "bang" and m.chat.bangTill or chat == "doc" and m.chat.doc) then break end
			me().f.stamina = 100
			ask("tap", "Danh")
			task.wait(0.32)
		end
		task.wait(1.4)
		local texts = look("seen")
		local c, colored, word = Chat.MAU[chat], 0, false
		local want = Chat.NO[chat] and look("word", "CHN_" .. chat)
		for _, x in texts do
			if x[1]:match("^%d") and x[2] == c[1] and x[3] == c[2] and x[4] == c[3] then colored += 1 end
			if want and x[1] == want then word = true end
		end
		local list = {}
		for _, x in texts do table.insert(list, x[1]) end
		if Chat.sign(kind, chat) == 1 then
			check(chat .. " đánh " .. kind .. " (yếu): số tô màu chất", colored > 0, ("mất %.0f máu, %s, bia cách %.1f | %s"):format(hp0 - m.hp, m.state, (Vector3.new(m.x, 0, m.z) - me().root.Position * Vector3.new(1, 0, 1)).Magnitude, table.concat(list, " "):sub(1, 160)))
		end
		if want then check(chat .. ": đánh liên tục thì phát tác, có chữ trên đầu", word, table.concat(list, " "):sub(1, 160)) end
	end
	dummyNow = nil
	Mobs.clear()

	-- ===== trùm =====
	local errors = {}
	game:GetService("LogService").MessageOut:Connect(function(msg, kind) if kind == Enum.MessageType.MessageError then table.insert(errors, msg) end end)
	check("cầm RiuLon chất mau", arm("RiuLon", "mau"))
	Run.forceBoss = nil
	Run.toNight()
	check("vào đêm", until_(function() return Fight.stage() == "fight" end, 40), Fight.stage())
	for _, id in { "KeGacChuong", "CapChoXich", "CoThuTro", "QuyDaBao", "NuHoangGuong", "MeDamLay", "VuaSuong" } do
		Fight.start(Night[1].hp, id)
		until_(function() return Fight.stage() == "fight" end, 6)
		Fight.hold()
		task.wait(0.8)
		local w = look("weak")
		local weak = Chat.traits(id)
		local ok, text = false, ""
		for _, x in w do
			text ..= x.text .. "; "
			if x.text:find(look("word", "CH_" .. weak[1]), 1, true) and x.fits then ok = true end
		end
		check(id .. ": thanh trùm ghi điểm yếu, chữ vừa", ok, text)
	end
	Fight.start(Night[1].hp, "MeDamLay") -- con dễ chảy máu
	until_(function() return Fight.stage() == "fight" end, 6)
	Fight.hold()
	Fight.refill(p)
	local _, boss = Fight.debug()
	boss.hp, boss.maxHp = 90000, 90000
	boss.untilT = Fight.clock() + 999
	look("seen")
	local got, shown = false, false
	for _ = 1, 40 do
		me().f.stamina, boss.poise = 100, 999
		local q = me().root.Position - workspace:GetAttribute("TamSan")
		local v = me().root.CFrame.LookVector
		boss.x, boss.z = q.X + v.X * 6, q.Z + v.Z * 6
		ask("tap", "Danh")
		task.wait(0.45)
		for _, x in look("seen") do if x[1] == look("word", "CHN_mau") then got = true end end
		for _, x in look("weak") do if x.text:find(look("word", "CHN_mau"), 1, true) then shown = true end end
		if got then break end
	end
	check("trùm dính chảy máu: chữ bay lên và ghi trên thanh máu", got and shown, tostring(got) .. " " .. tostring(shown))
	check("không lỗi đỏ nào", #errors == 0, table.concat(errors, " | "):sub(1, 300))
end
