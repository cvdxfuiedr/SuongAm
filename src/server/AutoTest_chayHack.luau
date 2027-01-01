-- Autotest chống hack: client giả làm hacker (tools/Autotest_chayHack.client.luau), xem server có bắt, và chơi thường thì có bị kéo oan không.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LogService = game:GetService("LogService")
local C = require(ReplicatedStorage.Shared.CombatConfig)

return function(t)
	local check, until_, ask, Fight, Run, Mobs, Loot, p = t.check, t.until_, t.ask, t.Fight, t.Run, t.Mobs, t.Loot, t.p
	local ChongHack = require(script.Parent.ChongHack)
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "ThuHack", ReplicatedStorage
	local function hack(...) return rf:InvokeClient(p, ...) end
	local errors = {}
	LogService.MessageOut:Connect(function(msg, kind)
		if kind == Enum.MessageType.MessageError then table.insert(errors, msg) end
	end)
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 12), Run.stage)
	task.wait(1.5)
	local moc = workspace.BanDo.Moc
	local function me() return (Fight.debug())[p] end
	local function at() return me().root.Position end
	local function flat(a, b) return ((a - b) * Vector3.new(1, 0, 1)).Magnitude end
	local pulls, why = 0, {}
	ChongHack.onPull = function(_, w)
		pulls += 1
		why[w] = (why[w] or 0) + 1
	end
	local function said()
		local out = {}
		for k, v in why do table.insert(out, k .. " x" .. v) end
		return table.concat(out, ", ")
	end
	local function reset()
		task.wait(1.6) -- qua hết lúc vừa bị kéo
		pulls = 0
		table.clear(why)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = require(game:GetService("ReplicatedStorage").Shared.MatDat).list()
	params.RespectCanCollide = true
	-- PivotTo thẳng, cố ý không báo ChongHack: như các bài test cũ
	-- top: dò đất từ độ cao này xuống, đúng chỗ (x, z). Bỏ trống: chỗ trống gần đó nhất trên mặt đất
	local function put(x, z, top)
		local hit = top and workspace:Raycast(Vector3.new(x, top, z), Vector3.new(0, -400, 0), params)
		local spot = hit and hit.Position or require(script.Parent.DatDung).gan(x, z) or Vector3.new(x, 0, z)
		pcall(p.RequestStreamAroundAsync, p, spot, 5)
		p.Character:PivotTo(CFrame.new(spot + Vector3.new(0, 3.2, 0)))
		task.wait(0.4)
	end
	local fired = 0
	local function listen()
		return me().root:GetPropertyChangedSignal("CFrame"):Connect(function() fired += 1 end)
	end
	Mobs.clear()
	Fight.refill(p)
	print(("[AUTOTEST] độ trễ đo được %.3f giây"):format(p:GetNetworkPing()))

	-- ===== chơi thường: không được kéo lần nào =====
	local mid = moc["XuatPhat" .. require(script.Parent.BoCuc).plan.xuatPhat.i].Position -- giữa map là tháp chuông, không chạy xuyên được
	local site = Run.site.Position
	local con = listen()
	put(mid.X, mid.Z)
	check("server tự PivotTo thì có tín hiệu", fired >= 1, fired)
	reset()
	fired = 0
	local r = ask("walk", mid + ((site - mid) * Vector3.new(1, 0, 1)).Unit * 300, 20)
	check("chạy bộ xuyên map: không bị kéo", pulls == 0, ("%s còn %.0f"):format(said(), r.left))
	for _ = 1, 8 do ask("tap", "Ne") task.wait(0.55) end
	check("né liên tục: không bị kéo", pulls == 0, said())
	local camps = {}
	for _, m in moc:GetChildren() do
		if m.Name:match("^Trai%d+$") and m:GetAttribute("DiaDiem") == "Trai" then table.insert(camps, m) end
	end
	for i = 1, 3 do
		local m = camps[i].Position
		put(m.X, m.Z)
		ask("runTo", m + Vector3.new(30, 0, 20), 2.5)
	end
	check("server dời đi nhiều nơi bằng PivotTo rồi chạy tiếp: không bị kéo", pulls == 0, said())
	for i = 1, 4 do
		put(site.X + i * 3, site.Z, site.Y + 25)
		p.Character:PivotTo(p.Character:GetPivot() + Vector3.new(i % 2 == 0 and 30 or -30, 0, 0))
		task.wait(0.05)
		p.Character:PivotTo(p.Character:GetPivot() + Vector3.new(0, 0, 25))
	end
	task.wait(1.5)
	check("server dời dồn dập: không bị kéo", pulls == 0, said())
	-- nhảy liên tục lúc chạy
	put(site.X, site.Z, site.Y + 25)
	for i = 1, 4 do
		task.spawn(ask, "runTo", site + Vector3.new(i % 2 == 0 and 30 or -30, 0, 0), 1.2)
		for _ = 1, 6 do hack("jump") task.wait(0.2) end
	end
	check("vừa chạy vừa nhảy: không bị kéo", pulls == 0, said())
	-- thả từ trên cao
	p.Character:PivotTo(CFrame.new(site.X, site.Y + 90, site.Z))
	task.wait(3)
	check("rơi từ trên cao: không bị kéo", pulls == 0 and at().Y < site.Y + 12, ("%s y %.0f"):format(said(), at().Y))
	-- trễ giả + đánh quái thật
	ask("lag", 0.2)
	Run.startMatch(7)
	task.wait(1.2)
	local n, t0 = 0, os.clock()
	while os.clock() - t0 < 16 do
		Fight.refill(p)
		ask("play", 3)
		n += 1
	end
	ask("lag", 0)
	check("tự chơi với quái, trễ giả 200 ms: không bị kéo", pulls == 0, said())
	local seen = fired
	check("máy người chơi tự đi, né, đánh thì server không nhận nhầm là mình dời", seen < 40, seen) -- chỉ gồm các lần PivotTo ở trên
	con:Disconnect()
	Mobs.clear()
	Fight.refill(p)
	-- gục, dậy
	reset()
	task.spawn(ask, "runTo", mid, 1.5)
	task.wait(0.6)
	Fight.knock(p)
	until_(function() return not me().f.dead end, 8)
	task.wait(1)
	check("chết lúc đang chạy rồi dậy ở chỗ khác: không bị kéo", pulls == 0 and not me().f.dead, said())

	-- ===== hack =====
	con = listen()
	local function base()
		put(site.X, site.Z, site.Y + 25)
		reset()
		fired = 0
		return at()
	end
	local home = base()
	hack("blink", Vector3.new(0, 0, 45))
	-- gói đang bay giữa đường có thể được nhận trong quỹ (~26 stud), nên về được chỗ cách nhà dưới 30 là đúng
	check("nhảy cóc 45 stud: bị kéo về", until_(function() return pulls > 0 end, 1.5) and until_(function() return flat(at(), home) < 30 end, 2), ("%s, cách %.0f"):format(said(), flat(at(), home)))
	task.wait(0.8)
	check("máy người chơi và server cùng một chỗ", flat(hack("where"), at()) < 3, flat(hack("where"), at()))
	check("client tự gán CFrame thì server không nhận nhầm", fired <= pulls, ("%d tín hiệu, %d lần kéo"):format(fired, pulls))
	home = base()
	hack("pace", 56, 12, 4)
	check("chạy nhanh gấp đôi: bị kéo", (why.nhanh or 0) > 0, said())
	home = base()
	hack("hover", 6, 3.2)
	check("treo lơ lửng: bị kéo xuống", (why.bay or 0) > 0, said())
	home = base()
	hack("climb", 30, 1.5)
	check("bay lên: bị kéo xuống", (why.bay or 0) > 0, said())
	-- vừa bị server dời xa, đất chưa tải: máy đó tự neo giữa trời (client/DoiDat) thì không kéo; nhưng mượn cớ đó bay tiếp thì vẫn kéo
	base()
	ChongHack.place(p, CFrame.new(home + Vector3.new(0, 60, 0)))
	hack("neo", home + Vector3.new(0, 60, 0), 3)
	check("đứng chờ đất tải sau khi bị dời: không bị kéo", pulls == 0, said())
	base()
	ChongHack.place(p, CFrame.new(home + Vector3.new(0, 60, 0)))
	hack("neo", home + Vector3.new(0, 60, 0), 0.5)
	hack("climb", 30, 1.5)
	check("vừa bị dời mà bay lên tiếp: vẫn bị kéo", (why.bay or 0) > 0, said())
	-- tường thành cạnh cổng nam: ban ngày sân boss không có tường nào
	local out, dir, wall = require(script.Parent.DatDung).gan(-111, 610, nil, 0, 10) or Vector3.new(-111, 0, 610), -Vector3.zAxis, nil
	for x = -12, 36, 6 do
		local hit = workspace:Raycast(out + Vector3.new(-x, 5, 0), dir * 60, params)
		if hit and hit.Instance:IsA("BasePart") and hit.Instance.Size.Y > 14 and math.abs(hit.Normal.Y) < 0.1 then
			wall = hit.Position
			break
		end
	end
	check("tìm được tường thành", wall ~= nil, wall)
	if wall then
		local near = wall - dir * 12
		put(near.X, near.Z, out.Y + 8)
		reset()
		hack("noclip", dir * 16, 1.6)
		check("đi xuyên tường: bị kéo về", until_(function() return (why.tuong or 0) > 0 and (at() - wall):Dot(dir) < 0 end, 3), ("%s, lệch %.0f"):format(said(), (at() - wall):Dot(dir)))
	end
	-- đòn xuyên tường vừa rồi có thể còn đang bị khóa: lúc khóa thì toạ độ gửi lên bị bỏ qua sẵn, chẳng thử được gì
	until_(function() return not ChongHack.debug()[p].lockTill end, 20)
	home = base()
	hack("bad", "xa")
	check("toạ độ 1 tỉ: về chỗ cũ, trận vẫn chạy", until_(function() return flat(at(), home) < 12 end, 6) and (why.so or 0) > 0 and Run.stage == "day", ("%s %s"):format(said(), tostring(at())))
	until_(function() return not ChongHack.debug()[p].lockTill end, 14)
	local log = {} -- mỗi nửa giây ai cầm nhân vật: c = client, k = đang khóa, s = server
	for _ = 1, 16 do
		task.wait(0.5)
		table.insert(log, me().root:GetNetworkOwner() == p and "c" or ChongHack.debug()[p].lockTill and "k" or "s")
	end
	local r1 = ask("walk", home + Vector3.new(20, 0, 0), 4)
	check("sau đó máy người chơi lại đi được", me().root:GetNetworkOwner() == p and r1.left < 8, ("%s còn %.0f, %s"):format(table.concat(log), r1.left, said()))
	home = base()
	local away = home + Vector3.new(50, 0, 0)
	task.spawn(hack, "stubborn", away, 12)
	local bad, all, first = 0, 0, nil
	local s0 = os.clock()
	while os.clock() - s0 < 12 do
		all += 1
		if flat(at(), home) > 30 then bad += 1 end
		first = first or ChongHack.debug()[p].lockTill and os.clock() - s0
		task.wait(0.05)
	end
	check("lì, kéo mấy lần cũng cãi: server giữ luôn nhân vật", first ~= nil and bad / all < 0.35, ("%s, khóa lần đầu lúc %.1f giây, %.0f%% thời gian đứng ở chỗ hack"):format(said(), first or -1, bad / all * 100))
	until_(function() return not ChongHack.debug()[p].lockTill end, 14)
	task.wait(1)
	check("hết hack thì được trả lại quyền điều khiển", me().root:GetNetworkOwner() == p and flat(hack("where"), at()) < 3)
	-- gục mà chạy
	home = base()
	local d = me()
	d.f.dead, d.down = true, require(ReplicatedStorage.Shared.DownLogic).new(1, Fight.clock(), false)
	Fight.sync(p)
	task.wait(0.8)
	hack("pace", 18, 12, 3)
	check("đang gục mà chạy như thường: bị kéo", (why.nhanh or 0) > 0, said())
	d.f.dead, d.down = false, nil
	Fight.refill(p)
	con:Disconnect()

	-- ===== lệnh từ client =====
	Run.startMatch(7)
	task.wait(1.2)
	Mobs.clear()
	reset()
	local world = workspace.DoTranDau
	local function guns() return #Loot.summary(p).weapons end
	local g0 = guns()
	local box, near -- rương gần nhất mà vẫn ngoài tầm bấm: xa quá thì máy khách chưa nạp, không có gì để bấm
	local here = p.Character.HumanoidRootPart.Position
	for _, m in moc:GetChildren() do
		local d = m.Name:match("^Ruong%d+$") and world:FindFirstChild(m.Name) and (m.Position - here).Magnitude
		if d and d > 60 and (not near or d < near) then box, near = world[m.Name], d end
	end
	pcall(p.RequestStreamAroundAsync, p, box.Neo.Position, 6)
	task.wait(1.5)
	hack("prompt", box)
	task.wait(0.6)
	check("bấm rương từ xa: không mở", guns() == g0, guns())
	local neo = box.Neo.Position
	hack("snatch", neo + Vector3.new(0, 0, 4), box, 3)
	task.wait(0.8)
	check("nhảy cóc tới rương, bấm rồi về trong nháy mắt: không mở", guns() == g0, ("%d món, %s"):format(guns(), said()))
	task.wait(1.5)
	Loot.give(p, 9999)
	local lv = Loot.summary(p).level
	hack("fire", "DoCap", "len")
	hack("fire", "DoCap", "mua", "bua", 1)
	hack("fire", "Sanh", "thoi")
	hack("fire", "Sanh", "nv", "KichSi")
	task.wait(0.5)
	check("lên cấp, mua, thổi kính, đổi người từ xa: không được", Loot.summary(p).level == lv and me().f.mods.hero ~= "KichSi" and Loot.summary(p).souls >= 9999)
	hack("fire", "DoCap", "cam", 3)
	hack("fire", "HanhDong", "act", "shot", Fight.clock())
	hack("fire", "HanhDong", "act", "ult", Fight.clock())
	task.wait(0.4)
	check("dùng món không có, chiêu của người khác, chiêu chưa đầy: không được", me().f.act == nil or (me().f.act.kind ~= "shot" and me().f.act.kind ~= "ult"))
	-- đang chết mà gửi lệnh
	Fight.refill(p)
	d = me()
	d.f.dead, d.down = true, require(ReplicatedStorage.Shared.DownLogic).new(1, Fight.clock(), false)
	d.f.hp = 0
	for _, k in { "light", "heavy", "dodge", "heal", "skill", "finish" } do hack("fire", "HanhDong", "act", k, Fight.clock()) end
	hack("fire", "HanhDong", "guard", true, Fight.clock())
	hack("fire", "HanhDong", "sprint", true, Fight.clock())
	task.wait(0.4)
	check("đang gục mà gửi lệnh đánh, né, uống, đỡ, chạy: bỏ hết", d.f.act == nil and not d.f.guard and not d.f.sprint and d.f.hp == 0)
	d.f.dead, d.down = false, nil
	Fight.refill(p)
	-- rác
	table.clear(errors)
	local souls = Loot.summary(p).souls
	local sent = hack("garbage")
	task.wait(1.5)
	check(("%d tin rác: server không lỗi, trận vẫn chạy"):format(sent), #errors == 0 and Run.stage == "day" and Loot.summary(p).level == lv and me().f.hp == me().f.hp and me().f.hp > 0, errors[1])
	check("đồ, Đốm Sáng không đổi vì tin rác", Loot.summary(p).souls == souls, Loot.summary(p).souls)
	task.wait(1)
	local acts, old = 0, Fight.act
	Fight.act = function(...) acts += 1 return old(...) end
	hack("flood", "HanhDong", 600, "act", "light", Fight.clock())
	task.wait(1)
	Fight.act = old
	check("600 tin dồn dập: chỉ nhận chừng 25 mỗi giây", acts <= C.ACTIONS_PER_SEC * 2, acts)

	-- ===== lệnh thử khi đã tắt DEV =====
	ask("lag", 0) -- đống rác ở trên có thể đã đặt trễ giả (DEV đang bật thì được phép)
	task.wait(1)
	local dev, began, devs = Fight.DEV, Run.beganAt, 0
	Fight.DEV = false
	local onDev = Fight.onDev
	Fight.onDev = function(...) devs += 1 return onDev(...) end
	task.wait(1)
	hack("fire", "HanhDong", "toboss")
	hack("fire", "HanhDong", "again")
	hack("fire", "HanhDong", "lag", 0.4)
	task.wait(1)
	check("DEV tắt: tới boss, trận mới, trễ giả đều bị từ chối", devs == 0 and Run.stage == "day" and Run.beganAt == began and me().lag == 0, ("%d %s lag %s"):format(devs, Run.stage, tostring(me().lag)))
	Fight.DEV, Fight.onDev = dev, onDev
	check("DEV vẫn đang bật trong code", dev == true)

	-- ===== ban đêm: boss đẩy, né quanh boss =====
	reset()
	Run.toNight()
	until_(function() return Run.stage == "night" end, 5)
	t0 = os.clock()
	while os.clock() - t0 < 14 do
		Fight.refill(p)
		local _, boss = Fight.debug()
		if boss then boss.hp = boss.maxHp end
		ask("play", 3)
	end
	check("đánh boss 14 giây: không bị kéo", pulls == 0, said())
	-- để cuối cùng: gửi NaN xong thì nhân vật trên chính máy hacker hỏng luôn, có lần engine xóa hẳn thân: server phải tự nạp lại
	-- pcall: máy hacker mất thân thì lệnh bên đó lỗi, lỗi ấy dội về đây chứ không phải lỗi của server
	local before, body = at(), p.Character
	local lost = false
	task.spawn(function()
		local ok, why = pcall(hack, "bad", "nan")
		if not ok then print("[AUTOTEST] máy hacker tự lỗi sau khi gửi NaN: " .. tostring(why)) end
	end)
	local function whole(): boolean -- có thân nằm trong map, chỗ đứng hợp lệ
		local r = me().root
		local ok = r ~= nil and r.Parent ~= nil and r:IsDescendantOf(workspace)
		lost = lost or not ok
		return ok and r.Position == r.Position and flat(r.Position, before) < 200 and math.abs(r.Position.Y - before.Y) < 60
	end
	local t1 = os.clock()
	while os.clock() - t1 < 3 do whole() task.wait() end -- xem 3 giây coi thân có bị xóa không
	-- lần nào engine không tự xóa thì đẩy xuống đúng chỗ nó từng đưa nhân vật tới (y = -1000000), để nhánh "mất thân" lần nào cũng được thử
	local self = not lost
	if self then
		p.Character:PivotTo(CFrame.new(0, -1e6, 0))
		until_(function() whole() return lost end, 5)
	end
	check("vị trí NaN: thử được cảnh engine xóa thân", lost, self and "bài tự đẩy xuống vực" or "engine tự xóa")
	t1 = os.clock()
	local back = until_(function() return whole() and not me().f.dead end, 14)
	print(("[AUTOTEST] NaN: thân %s, nhân vật %s, đứng lại sau %.1f giây"):format(lost and "bị xóa" or "còn nguyên", p.Character == body and "cũ" or "nạp mới", os.clock() - t1))
	check("vị trí NaN: người đó lại có chỗ đứng hợp lệ", back, tostring(at()))
	local _, foe = Fight.debug()
	check("vị trí NaN: trận vẫn chạy, máu là số thật", Run.stage == "night" and foe ~= nil and me().f.hp == me().f.hp and me().f.hp >= 0, ("%s máu %s"):format(Run.stage, tostring(me().f.hp)))
	check("cả bài: server không có lỗi nào", #errors == 0, errors[1])
	ChongHack.onPull = nil
end
