-- Tay chân của autotest trên máy khách. Chỉ chạy trong place test.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local B = require(ReplicatedStorage.Shared.BossConfig)
local T = {}

function T.start(c)
	local cmd = {}
	local fps, n = 0, 0
	RunService.RenderStepped:Connect(function(dt)
		n += 1
		fps = fps * 0.95 + 0.05 / math.max(dt, 1e-3)
	end)
	function cmd.tap(name, hold)
		c.press(name)
		task.wait(hold or 0.03)
		c.release(name)
		return true
	end
	-- báo khi nhân vật trôi: đang không né, không bấm đi mà vẫn chạy nhanh, hoặc lực đẩy bật quá lâu
	local slideAt, pushAt, said = nil, nil, 0
	local slides = 0
	RunService.Heartbeat:Connect(function()
		local ch = game:GetService("Players").LocalPlayer.Character
		local hum, r = ch and ch:FindFirstChildOfClass("Humanoid"), ch and ch:FindFirstChild("HumanoidRootPart")
		if not hum or not r then
			return
		end
		local lv = r:FindFirstChild("DayNguoi")
		local v = r.AssemblyLinearVelocity
		local fast, pushing, now = Vector2.new(v.X, v.Z).Magnitude, lv ~= nil and lv.Enabled, os.clock()
		pushAt = pushing and (pushAt or now) or nil
		slideAt = (not pushing and fast > 5 and hum.MoveDirection.Magnitude < 0.05) and (slideAt or now) or nil
		local bad = pushAt and now - pushAt > 0.8 and "ĐẨY QUÁ LÂU" or slideAt and now - slideAt > 0.25 and "TRÔI" or nil
		if bad and now - said > 0.5 then
			said = now
			slides += 1
			local f = c.f()
			print(("[AUTOTEST] %s tốc độ %.0f hướng (%.0f, %.0f, %.0f) y %.1f | %s | sàn %s | act %s đỡ %s choáng %s | WalkSpeed %.0f | up %.2f"):format(bad, fast, v.X, v.Y, v.Z, r.Position.Y, hum:GetState().Name, hum.FloorMaterial.Name, f.act and f.act.kind or "-", tostring(f.guard), tostring(c.Net.now() < f.stunUntil), hum.WalkSpeed, r.CFrame.UpVector.Y))
		end
	end)
	-- phần tử giao diện tên này có đang hiện không
	function cmd.seen(name)
		local d = c.Hud.gui:FindFirstChild(name, true)
		while d and d:IsA("GuiObject") do
			if not d.Visible then
				return false
			end
			d = d.Parent
		end
		return d ~= nil
	end
	-- tự chơi: đuổi quái / boss mà đánh, thỉnh thoảng né, đỡ, uống bình; thấy đồng đội gục thì chạy tới đánh dậy
	function cmd.play(secs)
		local me = game:GetService("Players").LocalPlayer
		local t0, saw = os.clock(), { hits = 0, rescues = 0, crawls = 0 }
		while os.clock() - t0 < secs do
			local r = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
			local f = c.f()
			if not r then
				task.wait(0.2)
				continue
			end
			local goal, near, aid = nil, 6, false
			for _, p in game:GetService("Players"):GetPlayers() do
				local o = p ~= me and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				if o and (p:GetAttribute("ChoCuu") or f.dead) then
					goal, near, aid = o.Position, 5, not f.dead
				end
			end
			if not goal and c.Boss.state ~= "none" and c.Boss.state ~= "dead" then
				goal, near = c.Boss.pos, 7
			elseif not goal then
				local m = c.MobView.nearest(r.Position, 400)
				goal = m and m.pos
			end
			if goal and (Vector3.new(goal.X, 0, goal.Z) - Vector3.new(r.Position.X, 0, r.Position.Z)).Magnitude > near then
				cmd.runTo(goal, 0.6, near)
			end
			if f.dead then
				saw.crawls += 1
				task.wait(0.1)
			else
				local roll = math.random()
				local name = aid and "Danh" or f.hp < f.hpMax * 0.4 and f.flasks > 0 and roll < 0.5 and "Binh" or roll < 0.12 and "Ne" or roll < 0.22 and "Do" or roll < 0.35 and "Nang" or roll < 0.38 and "Doi" or roll < 0.42 and "Khoa" or "Danh"
				cmd.tap(name, name == "Do" and 0.4 or nil)
				saw.hits += 1
				saw.rescues += aid and 1 or 0
				task.wait(0.15)
			end
		end
		saw.fps = fps
		saw.slides = slides
		return saw
	end
	function cmd.lockBoss(on)
		c.lock(on)
		return true
	end
	function cmd.leave()
		task.delay(0.3, function()
			game:GetService("StudioTestService"):LeaveTest()
		end)
		return true
	end
	function cmd.slideCount()
		return slides
	end
	function cmd.status()
		local f = c.f()
		return { hp = f.hp, hpMax = f.hpMax, weapon = f.mods.weapon, stamina = f.stamina, dead = f.dead, flasks = f.flasks, boss = c.Boss.state, bossHp = c.Boss.hp, built = c.Boss.built, fps = fps, frames = n }
	end
	function cmd.lag(s)
		c.Net.setLag(s)
	end
	-- chờ đòn kế của boss, bấm nút trước lúc nó tới người chừng `lead` giây
	function cmd.react(name, lead, dist)
		local t0, old = c.Net.now(), c.Boss.attack()
		while c.Net.now() - t0 < 4 do
			local a = c.Boss.attack()
			if a and a ~= old then
				local cfg = (c.Boss.cfg or B).ATTACKS[a.name]
				-- đòn lao: thân boss (mép trước) chạm người trước khi tâm tới nơi
				local reach = cfg.shape == "lane" and dist - 4 or cfg.shape == "rays" and dist - 2 or dist
				local due = a.hitAt + (cfg.speed and reach / cfg.speed or 0) - lead
				while c.Net.now() < due do
					RunService.Heartbeat:Wait()
				end
				local late = c.Net.now() - due
				c.press(name)
				task.wait(0.3)
				c.release(name)
				return late
			end
			RunService.Heartbeat:Wait()
		end
		return nil
	end
	function cmd.binding(name)
		local got = false
		local a = c.Controls.actions[name]
		local con = a.Pressed:Connect(function()
			got = true
		end)
		local b = Instance.new("InputBinding") -- Roblox chỉ cho script bắn loại Scriptable
		b.Type = Enum.InputBindingType.Scriptable
		b.Parent = a
		task.wait(0.1)
		local ok, err = pcall(function()
			b:Fire(true)
			task.wait(0.15)
			b:Fire(false)
		end)
		task.wait(0.1)
		con:Disconnect()
		b:Destroy()
		return got, ok and "" or tostring(err), c.Controls.mouse ~= nil
	end
	function cmd.lang()
		return require(ReplicatedStorage.Shared.Lang).code
	end
	function cmd.phone(w, h, code)
		local H = c.Hud
		local Lang = require(ReplicatedStorage.Shared.Lang)
		local wasLang = Lang.code
		H.setLang(code)
		local was = H.touch
		H.touch = true
		H.root.Size = UDim2.fromOffset(w, h)
		task.wait(0.15)
		H.layout(w, h)
		task.wait(0.1)
		local bad = {}
		-- mọi câu thông báo giữa màn
		for key in Lang.TEXT do
			if key:sub(1, 2) == "B_" then
				H.banner((Lang.get(key):gsub("%%s", "NguoiChoiTenRatDai20")), 0.3)
				task.wait(0.05)
				if not H.bannerLabel.TextFits then
					table.insert(bad, "thông báo tràn: " .. key)
				end
			end
		end
		local function shown(d)
			while d and d ~= H.root do
				if d:IsA("GuiObject") and not d.Visible then
					return false
				end
				d = d.Parent
			end
			return true
		end
		-- ô cuộn được thì phần thò ra ngoài khung là bình thường
		local function scrolls(d)
			return d:FindFirstAncestorWhichIsA("ScrollingFrame") ~= nil
		end
		-- khung cha tự cắt (bản đồ nhỏ) thì phần thò ra không hiện
		local function clipped(d)
			d = d.Parent
			while d and d ~= H.root do
				if d:IsA("GuiObject") and d.ClipsDescendants then
					return true
				end
				d = d.Parent
			end
			return false
		end
		local function scan(where)
			for _, d in H.root:GetDescendants() do
				if d:IsA("GuiObject") and shown(d) then
				if d:IsA("GuiButton") and math.min(d.AbsoluteSize.X, d.AbsoluteSize.Y) < 43.5 then
					table.insert(bad, where .. d.Name .. " nhỏ")
				end
				if (d:IsA("TextButton") or d:IsA("TextLabel")) and d.Text ~= "" and d.TextTransparency < 1 and not d.TextFits and d.TextTruncate == Enum.TextTruncate.None then
					table.insert(bad, where .. "chữ tràn: " .. d.Text)
				end
				local p, r = d.AbsolutePosition - H.root.AbsolutePosition, d.AbsoluteSize
				if scrolls(d) or clipped(d) or d.AbsoluteSize.X == 0 or d.Name == "VienSuong" or d:FindFirstAncestor("VienSuong") then
					continue
				end
				if p.X < -1 or p.Y < -1 or p.X + r.X > w + 1 or p.Y + r.Y > h + 1 then
					table.insert(bad, where .. d:GetFullName():sub(-60) .. " ra ngoài màn")
				end
			end
		end
		end
		scan("")
		c.MateView.demo(true)
		task.wait(0.3)
		scan("đồng đội: ")
		-- bảng gục, khung đồng đội không được đè nút cảm ứng
		for _, name in { "DongDoi1", "DongDoi2", "MinhGuc", "MuiTenGuc1", "MuiTenGuc2" } do
			local d = H.root:FindFirstChild(name, true)
			if not d then
				table.insert(bad, "thiếu " .. name)
			elseif shown(d) then
				for bn, b in H.buttons do
					local pa, sa, pb, sb = d.AbsolutePosition, d.AbsoluteSize, b.AbsolutePosition, b.AbsoluteSize
					if b.Visible and pa.X < pb.X + sb.X - 1 and pb.X < pa.X + sa.X - 1 and pa.Y < pb.Y + sb.Y - 1 and pb.Y < pa.Y + sa.Y - 1 then
						table.insert(bad, name .. " đè " .. bn)
					end
				end
			end
		end
		c.MateView.demo(false)
		-- mũi tên báo đòn: hướng nào cũng nằm trong màn, không chạm nút (kể cả nút Nhảy của Roblox)
		local keys, jump = require(ReplicatedStorage.Shared.TouchLayout).layout(w, h)
		keys.Nhay = jump
		local arrow = H.root.MuiTenDon
		for deg = 0, 357, 3 do
			H.threat(math.rad(deg), 0)
			local x, y, r = arrow.Position.X.Offset, arrow.Position.Y.Offset, arrow.Size.X.Offset / 2
			if not arrow.Visible or x < r or y < r or x > w - r or y > h - r then
				table.insert(bad, "mũi tên báo đòn ra ngoài màn ở " .. deg)
			end
			for bn, b in keys do
				if math.abs(x - b.x) < r + b.size / 2 - 1 and math.abs(y - b.y) < r + b.size / 2 - 1 then
					table.insert(bad, ("mũi tên báo đòn đè %s ở %d"):format(bn, deg))
				end
			end
		end
		H.threat(nil, 0)
		-- nút bấm không được đè lên nhau (2 nút tròn thì đo theo tâm)
		local list = {}
		for _, d in H.root:GetDescendants() do
			if d:IsA("GuiButton") and shown(d) and not scrolls(d) then
				table.insert(list, d)
			end
		end
		for i, a in list do
			for j = i + 1, #list do
				local b = list[j]
				local pa, sa, pb, sb = a.AbsolutePosition, a.AbsoluteSize, b.AbsolutePosition, b.AbsoluteSize
				local hit = pa.X < pb.X + sb.X - 1 and pb.X < pa.X + sa.X - 1 and pa.Y < pb.Y + sb.Y - 1 and pb.Y < pa.Y + sa.Y - 1
				if hit and H.buttons[a.Name] == a and H.buttons[b.Name] == b then
					hit = ((pa + sa / 2) - (pb + sb / 2)).Magnitude < (sa.X + sb.X) / 2 - 1
				end
				if hit then
					table.insert(bad, a.Name .. " đè " .. b.Name)
				end
			end
		end
		if c.roaming then
			c.RunView.demo(true)
			task.wait(0.1)
			scan("tổng kết: ")
			c.RunView.demo(false)
			for _, name in { "lobby", "camp", "dawn" } do
				c.SanhView.demo(name)
				task.wait(0.15)
				scan(name .. ": ")
			end
			c.SanhView.demo(nil)
			c.SuKienView.demo(true)
			task.wait(0.1)
			scan("sự kiện: ")
			local line = H.root:FindFirstChild("SuKien")
			for _, o in { H.bannerLabel, H.root:FindFirstChild("DongHo") or false, H.buttons.Danh } do
				if o then
					local pa, sa, pb, sb = line.AbsolutePosition, line.AbsoluteSize, o.AbsolutePosition, o.AbsoluteSize
					if pa.X < pb.X + sb.X - 1 and pb.X < pa.X + sa.X - 1 and pa.Y < pb.Y + sb.Y - 1 and pb.Y < pa.Y + sa.Y - 1 then
						table.insert(bad, "dòng sự kiện đè " .. o.Name)
					end
				end
			end
			c.SuKienView.demo(false)
			for _, name in { "tui", "tru", "thuong", "thay", "buon", "lo", "bia", "am" } do
				c.BagUi.demo(name)
				task.wait(0.15)
				scan(name .. ": ")
				c.BagUi.close()
			end
			for _, id in require(ReplicatedStorage.Shared.NhanVat).ORDER do
				c.BagUi.demo("nhanvat")
				c.SanhView.view(id)
				task.wait(0.15)
				scan("nhân vật " .. id .. ": ")
				c.BagUi.close()
			end
			c.SanhView.view(nil)
		end
		-- nút kỹ năng, chiêu cuối: có hiện, chữ nào cũng vừa
		for _, name in c.f().mods.hero and { "KyNang", "ChieuCuoi" } or {} do -- trận boss riêng thì không có nhân vật
			local b = H.buttons[name]
			if not shown(b) then
				table.insert(bad, name .. " không hiện")
			else
				for _, key in { "BTN_" .. name, "AN_lua", "AN_gio", "AN_troi", "MAT_do", "MAT_trang" } do
					local was, size = b.Chu.Text, b.Chu.TextSize
					b.Chu.Text, b.Chu.TextSize = Lang.get(key), 13
					if not b.Chu.TextFits then
						table.insert(bad, name .. " chữ tràn: " .. Lang.get(key))
					end
					b.Chu.Text, b.Chu.TextSize = was, size
				end
			end
		end
		H.touch = was
		H.setLang(wasLang)
		H.root.Size = UDim2.fromScale(1, 1)
		task.wait(0.1)
		H.layout(H.root.AbsoluteSize.X, H.root.AbsoluteSize.Y)
		return table.concat(bad, "; ")
	end
	-- chạy bằng chân tới chỗ đích, trả về tốc độ cao nhất, còn bao xa, mất mấy giây
	local controls
	function cmd.runTo(goal: Vector3, secs: number, near: number?)
		local me = game:GetService("Players").LocalPlayer
		controls = controls or require(me:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetControls()
		controls:Disable()
		local char = me.Character
		local hum, r = char.Humanoid, char.HumanoidRootPart
		local t0, top, last, stuckAt = os.clock(), 0, r.Position, os.clock()
		local side = 1
		local over, frames, why = 0, 0, nil -- số khung chạy nhanh hơn tốc độ cho phép
		local function left()
			return Vector3.new(goal.X - r.Position.X, 0, goal.Z - r.Position.Z)
		end
		while os.clock() - t0 < secs and left().Magnitude > (near or 4) do
			local dir = left().Unit
			local v = r.AssemblyLinearVelocity
			local flatV = Vector2.new(v.X, v.Z).Magnitude
			if flatV > hum.WalkSpeed * 1.7 then
				over += 1
				why = why or ("lúc %.2f giây: %.1f, WalkSpeed %.0f, %s"):format(os.clock() - t0, flatV, hum.WalkSpeed, hum:GetState().Name)
			end
			frames += 1
			top = math.max(top, flatV)
			if (r.Position - last).Magnitude > 5 then
				last, stuckAt = r.Position, os.clock()
			end
			-- vướng thì nhảy, vướng lâu thì đi vòng như người chơi thật
			local stuck = os.clock() - stuckAt
			if stuck > 0.5 then
				hum.Jump = true
			end
			if stuck > 1 then
				side = -side
				local turn = CFrame.Angles(0, side * 1.4, 0):VectorToWorldSpace(dir)
				local till = os.clock() + 1.2
				while os.clock() < till do
					hum:Move(turn)
					task.wait()
				end
				stuckAt, last = os.clock(), r.Position
			end
			hum:Move(dir)
			RunService.RenderStepped:Wait()
		end
		hum:Move(Vector3.zero)
		controls:Enable()
		return { top = top, left = left().Magnitude, secs = os.clock() - t0, over = over, frames = frames, why = why }
	end
	-- tìm đường rồi chạy theo từng chặng
	function cmd.walk(goal: Vector3, secs: number)
		local r = game:GetService("Players").LocalPlayer.Character.HumanoidRootPart
		local path = game:GetService("PathfindingService"):CreatePath({ AgentRadius = 2.5, AgentHeight = 6, AgentCanJump = true, WaypointSpacing = 24 })
		path:ComputeAsync(r.Position, goal)
		local t0 = os.clock()
		for _, w in path:GetWaypoints() do
			local left = secs - (os.clock() - t0)
			if left <= 0 then
				break
			end
			cmd.runTo(w.Position, left, 5)
		end
		return { left = Vector3.new(goal.X - r.Position.X, 0, goal.Z - r.Position.Z).Magnitude, secs = os.clock() - t0, found = path.Status.Name }
	end
	function cmd.mobSeen(id)
		return c.MobView.get(id) ~= nil
	end
	-- áp sát con quái rồi bấm Đánh như người chơi
	function cmd.chase(id)
		local m = c.MobView.get(id)
		local char = game:GetService("Players").LocalPlayer.Character
		if m and char then
			local r = char.HumanoidRootPart
			local v = Vector3.new(m.pos.X - r.Position.X, 0, m.pos.Z - r.Position.Z)
			if v.Magnitude > 9 then
				cmd.runTo(m.pos, 0.5, 6)
			end
			if v.Magnitude > 0.1 then
				r.CFrame = CFrame.lookAt(r.Position, r.Position + v)
			end
		end
		cmd.tap("Danh")
		task.wait(0.25)
	end
	-- chờ quái báo đòn rồi bấm nút
	-- back: quay lưng lại con sắp đánh rồi mới bấm. Trả thêm góc lệch (độ) lúc bấm và 0,15 giây sau
	function cmd.mobReact(name, back)
		local r = game:GetService("Players").LocalPlayer.Character.HumanoidRootPart
		local function off(who)
			local to = who and (who.out and who.out.pos or who.pos)
			if not to then return -1 end
			to = (to - r.Position) * Vector3.new(1, 0, 1)
			local look = r.CFrame.LookVector * Vector3.new(1, 0, 1)
			return math.deg(math.acos(math.clamp(to.Unit:Dot(look.Unit), -1, 1)))
		end
		local t0 = c.Net.now()
		while c.Net.now() - t0 < 6 do
			local due, who
			if c.MobView.nextHit then due, who = c.MobView.nextHit(c.Net.now()) end
			if due and due - c.Net.now() < 0.2 then
				local early = due - c.Net.now()
				if back and who then
					local p = who.out and who.out.pos or who.pos
					r.CFrame = CFrame.lookAt(r.Position, r.Position - (p - r.Position) * Vector3.new(1, 0, 1))
				end
				local a0 = off(who)
				c.press(name)
				task.wait(0.15)
				local a1 = off(who)
				task.wait(0.2)
				c.release(name)
				return ("%.2f, máy mình lệch %.0f độ rồi %.0f"):format(early, a0, a1)
			end
			RunService.Heartbeat:Wait()
		end
		return false
	end
	-- dừng ở 1 dáng, máy quay nhìn ngang
	function cmd.pose(kind, step, u)
		local me = game:GetService("Players").LocalPlayer
		local C = require(ReplicatedStorage.Shared.CombatConfig)
		local r = me.Character.HumanoidRootPart
		local now = c.Net.now()
		c.View.hold(me, kind == "guard" and "guard" or nil)
		if kind == "guard" then
			c.f().guard = true
			c.View.stop(me)
		else
			local m = kind == "light" and C.LIGHT[step] or C[string.upper(kind)]
			local hit = m.hit or 0.5
			c.View.play(me, { kind = kind, step = step, startAt = now - hit * u, hitAt = now + hit * (1 - u), freeAt = now + 1 })
		end
		c.View.fixed = now
		local cam = workspace.CurrentCamera
		RunService:UnbindFromRenderStep("ThuDang")
		RunService:BindToRenderStep("ThuDang", Enum.RenderPriority.Camera.Value + 9, function()
			cam.CFrame = CFrame.lookAt((r.CFrame * CFrame.new(8, 2, -5)).Position, r.Position + Vector3.new(0, 0.8, 0))
		end)
	end
	function cmd.aim(at)
		local cam = workspace.CurrentCamera
		local r = game:GetService("Players").LocalPlayer.Character.HumanoidRootPart
		local d = Vector3.new(at.X - r.Position.X, 0, at.Z - r.Position.Z).Unit
		cam.CFrame = CFrame.lookAt(r.Position - d * 13 + Vector3.new(0, 5, 0), r.Position + d * 10)
	end
	function cmd.bag(name)
		if name then
			c.BagUi.demo(name)
		else
			c.BagUi.close()
		end
	end
	function cmd.bagOpen()
		return c.BagUi.isOpen()
	end
	function cmd.level()
		c.Net.channel("DoCap").send("len")
	end
	-- bấm lời nhắc của món đồ tên đó
	function cmd.prompt(name)
		local m = workspace.DoTranDau:FindFirstChild(name)
		local pr = m and m:FindFirstChildWhichIsA("ProximityPrompt", true)
		if not pr or not pr.Enabled then
			return pr ~= nil
		end
		pr:InputHoldBegin()
		task.wait(pr.HoldDuration + 0.25)
		pr:InputHoldEnd()
		return true
	end
	function cmd.small(w, h)
		c.Hud.touch = true
		c.Hud.root.Size = UDim2.fromOffset(w, h)
		task.wait(0.1)
		c.Hud.layout(w, h)
	end
	-- sảnh, trại: đang hiện gì
	function cmd.sanh()
		local v = c.SanhView.debug()
		local function up(name)
			local g = c.Hud.root:FindFirstChild(name, true)
			while g and g ~= c.Hud.root do
				if not g.Visible then return false end
				g = g.Parent
			end
			return g ~= nil
		end
		return { strip = v.strip.Visible, hint = v.hint.Text, coins = v.coins.Visible, shown = v.coins.Text, kinh = #v.kho.kinh, boss = c.Boss.state, bag = up("DoCap"), map = up("BanDoNho") }
	end
	-- nhân vật: máy này đang nghĩ gì, đang vẽ gì
	function cmd.hero()
		local f, V = c.f(), c.NhanVatView
		local kinds, n = {}, 0
		for _, t in V.debug() do
			kinds[t.z.type] = (kinds[t.z.type] or 0) + 1
			n += 1
		end
		local b = c.Hud.buttons
		return { id = f.mods.hero, hp = f.hp, hpMax = f.hpMax, weapon = f.mods.weapon, skillAt = f.skillAt, ult = f.ult, mask = f.mask, seal = f.seal, focus = f.focus, shield = f.shield, haste = f.haste, firm = f.firm, regen = f.regen,
			kinds = kinds, live = n, drawn = V.drawn, shots = V.shots, casts = V.casts, buttons = b.KyNang.Visible and b.ChieuCuoi.Visible, word = b.KyNang.Chu.Text, word2 = b.ChieuCuoi.Chu.Text }
	end
	-- mở trang của một nhân vật trong bảng đang mở, trả chữ trên nút chọn
	function cmd.heroPage(id)
		c.SanhView.view(id)
		task.wait(0.15)
		local b = c.Hud.root:FindFirstChild("ChonNhanVat", true)
		return b and b.Text or nil
	end
	-- người kia đang làm dáng gì
	function cmd.posing(userId)
		local p = game:GetService("Players"):GetPlayerByUserId(userId)
		return p and c.View.doing(p)
	end
	function cmd.fire(ch, ...)
		c.Net.channel(ch).send(...)
	end
	function cmd.promptAt(name)
		local pr = workspace:FindFirstChild(name) and workspace[name]:FindFirstChildOfClass("ProximityPrompt")
		if not pr then return false end
		pr:InputHoldBegin()
		task.wait(pr.HoldDuration + 0.25)
		pr:InputHoldEnd()
		return true
	end
	function cmd.echoes()
		return c.Boss.echoes()
	end
	function cmd.figures()
		return #c.Boss.targets()
	end
	-- mũi tên báo đòn ngoài khung nhìn, thân đang giơ đòn, thân đang khóa
	function cmd.threat()
		local a, e, root = c.Hud.root.MuiTenDon, c.Boss.attack(), game:GetService("Players").LocalPlayer.Character.HumanoidRootPart
		local cam = workspace.CurrentCamera.CFrame.LookVector
		return { on = a.Visible, turn = a.Rotation, by = e and (e.by or 0) or -1, left = e and e.hitAt - c.Net.now() or 0, look = Vector3.new(cam.X, 0, cam.Z).Unit, face = root.CFrame.LookVector }
	end
	-- đo khớp của các hình đang hiện, mỗi khung hình một lần: khớp con cách chỗ nó cắm trên bộ phận cha tối đa bao nhiêu stud (0 = liền),
	-- và khối trong cùng một bộ phận có xô lệch nhau không. ten: tên quái, bỏ trống là boss
	local doKhop = nil
	function cmd.khop(ten)
		cmd.khopXong()
		local MP, A = require(ReplicatedStorage.Shared.MobPoses), require(ReplicatedStorage.Shared.ArtNames)
		local id, src = ten or c.Boss.id, nil
		local dam = require(ReplicatedStorage.Shared.RunConfig).MAP == 3 or id == "LaoLaiDoChim"
		for _, kit in { dam and "Map3_Quai" or "", dam and "Map3_Trum" or "", "Map1_BossVo", "Map1_Quai", "Map1_Quai2", "Map1_Trum", "Map2_Quai", "Map2_Trum", "Quai", "SuKien", "QuaiMoi", "CoQuan" } do
			local k = ReplicatedStorage.DoHoa:FindFirstChild(kit)
			src = src or k and k:FindFirstChild(id)
		end
		src = src or ReplicatedStorage.DoHoa:FindFirstChild(id)
		local names, cha = nil, nil
		if ten then names, cha = MP.boPhan(MP.BO[ten]) else names, cha = A.BOSS[id].BO_PHAN, A.BOSS[id].CHA end
		local function mauCua(src)
		local goc = {} -- [bộ phận] = { khop, lech = { khung của từng khối tính từ khớp } }
		for _, n in names do
			local g = src and src:FindFirstChild(n)
			local k = g and g:FindFirstChild("Khop")
			if k then
				local o = { khop = CFrame.new(k.Position), lech = {} }
				for _, p in g:GetDescendants() do
					if p:IsA("BasePart") and p.Name ~= "Khop" and not p:GetAttribute("Hien") then table.insert(o.lech, o.khop:ToObjectSpace(p.CFrame)) end
				end
				goc[n] = o
			end
		end
		return goc
		end
		local that = mauCua(src)
		local bongId = not ten and A.BOSS[id].BONG
		local bong = bongId and mauCua(src.Parent:FindFirstChild(bongId)) -- hình của bóng thiếu vài bộ phận, đo theo mẫu riêng của nó
		local out = { khung = 0, khop = 0, dau = "", khoi = 0, thua = 0, so = 0 }
		local con = RunService.Heartbeat:Connect(function()
			for _, m in (ten and workspace.QuaiTam or workspace):GetChildren() do
				if m.Name ~= (ten or "Boss") or not m:IsA("Model") then continue end
				local w = {}
				local goc = bong and not m:FindFirstChild("ChanTrai") and bong or that
				if goc == bong then out.bong = true end
				for n, o in goc do
					local g, list = m:FindFirstChild(n), {}
					for _, p in g and g:GetDescendants() or {} do
						if p:IsA("BasePart") and p.Name ~= "Khop" and not p:GetAttribute("Hien") then table.insert(list, p) end
					end
					if list[1] and list[1].Position.Y < -100 then continue end -- đang cất đi
					if #list ~= #o.lech then out.thua = math.max(out.thua, math.abs(#list - #o.lech)) out.dau = ("%s có %d khối, mẫu %d"):format(n, #list, #o.lech) end
					if not list[1] then continue end
					w[n] = list[1].CFrame * o.lech[1]:Inverse()
					for i = 2, math.min(#list, #o.lech) do
						out.khoi = math.max(out.khoi, (list[i].Position - (w[n] * o.lech[i]).Position).Magnitude)
					end
				end
				for n in w do
					local dad = cha[n]
					local cho = dad and w[dad] and w[dad] * goc[dad].khop:ToObjectSpace(goc[n].khop)
					local xa = 0
					if cho then
						xa = (cho.Position - w[n].Position).Magnitude
					elseif not dad and w.Than and n ~= "Than" then -- chân, thân cùng gắn vào gốc: khoảng cách không đổi
						xa = math.abs((w[n].Position - w.Than.Position).Magnitude - (goc[n].khop.Position - goc.Than.khop.Position).Magnitude)
					end
					if xa > out.khop then out.khop, out.dau = xa, n end
				end
				if next(w) then out.khung += 1 end -- boss nhỏ có hình vỡ giáp: cả thân là khối Hien nên không có w.Than
			end
		end)
		for _, o in that do out.so += #o.lech end
		doKhop = { con = con, out = out }
		return out.so
	end
	function cmd.khopXong()
		local d = doKhop
		doKhop = nil
		if d then d.con:Disconnect() end
		return d and d.out
	end
	-- những bộ phận của boss đang hiện, và hình dựng có đúng file mới không (số khối)
	function cmd.bossHien()
		local m, out = workspace:FindFirstChild("Boss"), {}
		for _, g in m and m:GetChildren() or {} do
			for _, p in g:GetDescendants() do
				if p:IsA("BasePart") and p.Position.Y > -100 then table.insert(out, g.Name) break end
			end
		end
		table.sort(out)
		return table.concat(out, " ")
	end
	-- độ cao của điểm thấp nhất và của thân boss (chỉ tính bộ phận đang hiện)
	function cmd.bossCao()
		local m, lo, ai = workspace.Boss, math.huge, ""
		for _, p in m:GetDescendants() do
			if p:IsA("BasePart") and p.Name ~= "Khop" and p.Position.Y > -100 then
				local cf, s = p.CFrame, p.Size / 2
				local y = cf.Y - math.abs(cf.RightVector.Y) * s.X - math.abs(cf.UpVector.Y) * s.Y - math.abs(cf.LookVector.Y) * s.Z
				if y < lo then lo, ai = y, p.Parent.Name end
			end
		end
		local than = nil
		for _, p in m.Than:GetDescendants() do than = than or p:IsA("BasePart") and p.Position.Y > -100 and p or nil end
		return { chan = lo, ai = ai, than = than.Position.Y }
	end
	function cmd.bossName()
		return c.Boss.id or "KeGacChuong"
	end
	function cmd.openPending()
		if not c.BagUi.isOpen() then c.BagUi.open("thuong") end
	end
	function cmd.resultFits()
		local bad, g = {}, c.Hud.root:FindFirstChild("TongKet")
		if not g.Visible then return "chưa hiện" end
		for _, d in g:GetDescendants() do
			if d:IsA("TextLabel") and d.Text ~= "" and not d.TextFits and d.TextTruncate == Enum.TextTruncate.None then table.insert(bad, d.Text) end
		end
		return table.concat(bad, "; ")
	end
	function cmd.result()
		c.RunView.demo(true)
	end

	-- ===== âm thanh =====
	local Am = c.AmThanh
	-- tải và nghe thử từng id: tải được không, dài bao nhiêu, có tiếng thật không (đo độ to lúc đang phát, chưa tính âm lượng)
	function cmd.amTai()
		local out, list, wait_ = {}, {}, {}
		for _, s in ReplicatedStorage.DoHoa.AmThanh:GetDescendants() do
			if s:IsA("Sound") then
				local k = s:Clone()
				k.Name, k.Looped, k.PlaybackSpeed, k.Parent = "ThuTieng", false, 1, game:GetService("SoundService")
				local up = s.Parent and s.Parent.Name or ""
				local rec = { name = tonumber(s.Name) and up .. "." .. s.Name or s.Name, id = s.SoundId, vol = s.Volume, s = k, status = "?", loud = 0 }
				table.insert(out, rec)
				table.insert(list, k)
				wait_[s.SoundId] = rec
			end
		end
		game:GetService("ContentProvider"):PreloadAsync(list, function(id, status)
			for _, r in out do
				if r.id == id then
					r.status = status.Name
				end
			end
		end)
		local t0 = os.clock()
		while os.clock() - t0 < 25 do
			local all = true
			for _, r in out do
				all = all and r.s.IsLoaded
			end
			if all then
				break
			end
			task.wait(0.1)
		end
		for turn = 0, #out * 3 - 1, 12 do -- mỗi tiếng đo 3 lượt, lấy lượt to nhất
			local from = turn % #out + 1
			for i = from, math.min(#out, from + 11) do
				local s = out[i].s
				s.TimePosition = s.TimeLength > 30 and s.TimeLength * 0.3 or 0
				s:Play()
			end
			local t1 = os.clock()
			while os.clock() - t1 < 0.9 do
				for i = from, math.min(#out, from + 11) do
					out[i].loud = math.max(out[i].loud, out[i].s.PlaybackLoudness)
				end
				RunService.Heartbeat:Wait()
			end
			for i = from, math.min(#out, from + 11) do
				out[i].s:Stop()
			end
		end
		for _, r in out do
			r.loaded, r.len = r.s.IsLoaded, r.s.TimeLength
			r.s:Destroy()
			r.s = nil
		end
		return out
	end
	function cmd.am()
		return Am.debug()
	end
	function cmd.amLog(on)
		local was = Am.log
		Am.log = on and {} or nil
		return was or {}
	end
	-- theo dõi từng khung: bài nào kêu, có lúc nào 2 bài cùng kêu không
	local most, seq, soft = 0, {}, 0
	local function track()
		local d = Am.debug()
		most = math.max(most, #d.nhac)
		if d.cur ~= seq[#seq] then
			if d.cur then
				soft = #seq > 0 and math.max(soft, d.vol) or 0 -- âm lượng ở khung đầu của bài mới: phải gần 0
				table.insert(seq, d.cur)
			elseif seq[#seq] ~= "-" and #seq > 0 then
				table.insert(seq, "-")
			end
		end
	end
	function cmd.amTheo()
		RunService.RenderStepped:Connect(track)
	end
	function cmd.amSeq()
		local s = table.concat(seq, " ")
		return { seq = s, most = most, soft = soft }
	end
	function cmd.amCount()
		local n = 0
		for _, root in { workspace, game:GetService("SoundService") } do
			for _, d in root:GetDescendants() do
				n += d:IsA("Sound") and 1 or 0
			end
		end
		return n
	end
	-- dội mọi hiệu ứng và mọi tiếng, nhiều vòng liền. Trả về số tiếng kêu cùng lúc nhiều nhất
	function cmd.amDon(rounds)
		local names, r = require(ReplicatedStorage.Shared.ArtNames), game:GetService("Players").LocalPlayer.Character.HumanoidRootPart
		local top = 0
		for _ = 1, rounds do
			for _, set in { names.HIEU_UNG, names.HIEU_UNG_MOI, names.HIEU_UNG_BOSS, names.HIEU_UNG_NHAN_VAT, names.AM_THANH.TIENG } do
				for i, name in set do
					if set == names.AM_THANH.TIENG then
						Am.play(name, i % 9 ~= 0 and r.Position + Vector3.new(i % 7, 0, i % 5) or nil)
					elseif c.Fx.template(name) and c.Fx.template(name):IsA("BasePart") then
						c.Fx.play(name, r.Position)
					end
					top = math.max(top, Am.debug().keu)
				end
				task.wait(0.06)
			end
			task.wait(0.2)
		end
		return top
	end
	-- bấm phím của một InputAction trong PlayerGui (script chỉ được bắn loại Scriptable)
	function cmd.key(name, hold)
		local ctx = game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild(name, true)
		local a = ctx and ctx:FindFirstChildOfClass("InputAction")
		if not a then
			return "mất phím " .. name
		end
		local b = Instance.new("InputBinding")
		b.Type, b.Parent = Enum.InputBindingType.Scriptable, a
		task.wait(0.1)
		b:Fire(true)
		task.wait(hold or 0.1)
		b:Fire(false)
		task.wait(0.15)
		b:Destroy()
		return c.BagUi.showing()
	end
	-- các bộ phím còn sống không (nằm sai chỗ thì Roblox xóa lúc nạp lại nhân vật)
	function cmd.keysLost()
		local gui, lost = game:GetService("Players").LocalPlayer.PlayerGui, {}
		for _, name in { "ChienDau", "MoTui", "DongBang", "SanSang", "MoAm", "MoAmTayCam" } do
			if not gui:FindFirstChild(name, true) then
				table.insert(lost, name)
			end
		end
		return table.concat(lost, ", ")
	end
	-- kéo thanh tới 3 chỗ, đọc âm lượng của nhóm. AutotestMute ép nhóm thật về 0 nên mượn nhóm rời để đo
	function cmd.amKeo()
		local real, out = table.clone(Am.groups), {}
		local was = table.clone(Am.to)
		for _, which in { "Nhac", "Tieng" } do
			local g = Instance.new("SoundGroup")
			Am.groups[which] = g
			local track = c.Hud.root:FindFirstChild(which .. "Thanh", true)
			for _, k in { 0, 0.5, 1, 1.4 } do
				Am.pull(which, track.AbsolutePosition.X + track.AbsoluteSize.X * k)
				table.insert(out, ("%.2f"):format(g.Volume))
			end
			Am.groups[which] = real[which]
			Am.set(which, was[which])
		end
		return table.concat(out, " ")
	end
	-- mọi tiếng, mọi bài (kể cả bước chân của Roblox) có đi qua đúng nhóm không
	function cmd.amNgoai()
		local real, bad, foot = Am.groups, 0, 0
		local char = game:GetService("Players").LocalPlayer.Character
		for _, root in { workspace, game:GetService("SoundService") } do
			for _, d in root:GetDescendants() do
				if d:IsA("Sound") and d.SoundGroup ~= real.Nhac and d.SoundGroup ~= real.Tieng then
					bad += 1
					print("[AUTOTEST] ngoài nhóm: " .. d:GetFullName())
				end
				foot += d:IsA("Sound") and char and d:IsDescendantOf(char) and 1 or 0
			end
		end
		return bad, foot
	end
	-- bảng âm lượng ở một cỡ màn: chữ vừa, nút đủ to, trong màn, không đè nhau
	function cmd.amPhone(w, h, code)
		local H, bad = c.Hud, {}
		local was, touch = cmd.lang(), H.touch
		H.setLang(code)
		H.touch = true
		H.root.Size = UDim2.fromOffset(w, h)
		task.wait(0.1)
		H.layout(w, h)
		c.BagUi.demo("am")
		task.wait(0.15)
		local p, list = H.root:FindFirstChild("Bang_am"), {}
		for _, d in p:GetDescendants() do
			if d:IsA("GuiObject") then
				local at, size = d.AbsolutePosition - H.root.AbsolutePosition, d.AbsoluteSize
				if at.X < -1 or at.Y < -1 or at.X + size.X > w + 1 or at.Y + size.Y > h + 1 then
					table.insert(bad, d.Name .. " ra ngoài màn")
				end
				if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" and not d.TextFits then
					table.insert(bad, "chữ tràn: " .. d.Text)
				end
				if d:IsA("GuiButton") then
					if math.min(size.X, size.Y) < 43.5 then
						table.insert(bad, d.Name .. " nhỏ")
					end
					for _, o in list do
						local a, b = o.AbsolutePosition - H.root.AbsolutePosition, o.AbsoluteSize
						if at.X < a.X + b.X - 1 and a.X < at.X + size.X - 1 and at.Y < a.Y + b.Y - 1 and a.Y < at.Y + size.Y - 1 then
							table.insert(bad, d.Name .. " đè " .. o.Name)
						end
					end
					table.insert(list, d)
				end
			end
		end
		c.BagUi.close()
		-- nút mở bảng: trên thanh đầu màn, không thò xuống phần của game
		local b = Am.button
		if not b.TextFits then
			table.insert(bad, "chữ tràn: " .. b.Text)
		end
		if math.min(b.AbsoluteSize.X, b.AbsoluteSize.Y) < 43.5 then
			table.insert(bad, "NutMoAm nhỏ")
		end
		H.touch = touch
		H.setLang(was)
		H.root.Size = UDim2.fromScale(1, 1)
		task.wait(0.05)
		H.layout(H.root.AbsoluteSize.X, H.root.AbsoluteSize.Y)
		return table.concat(bad, "; "), #list
	end
	function cmd.amNut()
		local b, g = Am.button, Am.button.Parent
		local top = c.Hud.root.AbsolutePosition.Y
		return ("nút y %d..%d x %d..%d, thanh %dx%d ở (%d, %d), phần của game bắt đầu ở y %d"):format(b.AbsolutePosition.Y, b.AbsolutePosition.Y + b.AbsoluteSize.Y, b.AbsolutePosition.X, b.AbsolutePosition.X + b.AbsoluteSize.X, g.AbsoluteSize.X, g.AbsoluteSize.Y, g.AbsolutePosition.X, g.AbsolutePosition.Y, top),
			b.AbsolutePosition.Y + b.AbsoluteSize.Y <= top + 1 and b.AbsolutePosition.X >= g.AbsolutePosition.X - 1,
			table.find(g.Parent:GetGuiObjectsAtPosition(b.AbsolutePosition.X + b.AbsoluteSize.X / 2, b.AbsolutePosition.Y + b.AbsoluteSize.Y / 2), b) ~= nil
	end
	-- coi như art/AmThanh.rbxm không có: phát đủ thứ, mở bảng, đợi vài khung
	function cmd.amMat()
		Am.load(nil)
		local ok, err = pcall(function()
			cmd.amDon(1)
			c.BagUi.demo("am")
			cmd.amKeo()
			c.BagUi.close()
			task.wait(0.5)
		end)
		local d = Am.debug()
		Am.load(ReplicatedStorage.DoHoa.AmThanh)
		return ok and "" or tostring(err), d.loa, #d.nhac
	end
	-- như người vừa vào giữa trận: quên hết, dựng lại từ trạng thái server gửi
	function cmd.amVao()
		local B = c.Boss
		if B.state ~= "none" then
			B.reset(B.maxHp, B.id)
		end
		Am.load(ReplicatedStorage.DoHoa.AmThanh)
	end
	function cmd.amSo(name)
		return Am.cur == name and game:GetService("SoundService").AmThanh[name].TimePosition or -1
	end
	-- ===== gợi ý, cài đặt =====
	function cmd.goiY()
		local i = c.HuongDan.info()
		local learned = {}
		for id in i.st.learned do
			learned[id] = true
		end
		return { cur = i.cur, visible = i.visible, text = i.label.Text, device = i.device, learned = learned, log = table.clone(c.HuongDan.log) }
	end
	function cmd.goiYQuen()
		table.clear(c.HuongDan.log)
		c.CaiDat.set("goiY", true)
		c.CaiDat.forget()
	end
	function cmd.goiYHoc(list)
		for _, id in list do
			c.HuongDan.did(id)
		end
	end
	function cmd.tinhHinh()
		return c.HuongDan.look()
	end
	-- trả màn về cỡ thường, kiểu PC (sau cmd.small)
	function cmd.manThuong()
		local H = c.Hud
		H.touch = false
		H.root.Size = UDim2.fromScale(1, 1)
		task.wait(0.05)
		H.layout(H.root.AbsoluteSize.X, H.root.AbsoluteSize.Y)
	end
	function cmd.tieng(code)
		c.Hud.setLang(code)
	end
	function cmd.thietBi(name)
		c.HuongDan.device = name
	end
	-- mọi câu, mọi thiết bị ở một cỡ màn: chữ vừa khung, khung trong màn, không đè thứ gì đang hiện
	function cmd.goiYPhone(w, h, code, touch)
		local H, V, bad = c.Hud, c.HuongDan, {}
		local wasLang, wasTouch, wasDev = cmd.lang(), H.touch, V.device
		H.setLang(code)
		H.touch = touch
		H.root.Size = UDim2.fromOffset(w, h)
		H.banner("", 0)
		task.wait(0.1)
		H.layout(w, h)
		for _, where in { "sanh", "thuong", "boss" } do -- ở sảnh khung nằm trùm dòng của sảnh nên hẹp hơn, chỉ có mấy câu ở sảnh
			if where == "sanh" and c.RunView.stage ~= "lobby" then
				continue
			end
			V.boss = where == "boss"
			if where == "sanh" then
				V.boss = nil
			end
			c.SuKienView.demo(where == "thuong")
			for _, dev in touch and { "cham" } or { "phim", "tay" } do
				V.device = dev
				for _, t in require(ReplicatedStorage.Shared.HuongDanLogic).TIPS do
					if where == "sanh" and not t.stage.lobby then
						continue
					end
					V.force = t.id
					task.wait(0.2)
					local i = V.info()
					if not i.visible or not i.label.TextFits then
						table.insert(bad, ("%s %s %s: %s"):format(where, dev, t.id, i.label.Text))
					end
				end
			end
			local f = V.info().frame
			local a, s = f.AbsolutePosition - H.root.AbsolutePosition, f.AbsoluteSize
			if a.X < 0 or a.Y < 0 or a.X + s.X > w or a.Y + s.Y > h then
				table.insert(bad, "khung ra ngoài màn")
			end
			for _, d in H.root:GetChildren() do
				local e = where == "thuong" and H.root.SuKien
				if e and d ~= e and d:IsA("GuiButton") and d.Visible then
					local p, q, b, o = e.AbsolutePosition, e.AbsoluteSize, d.AbsolutePosition, d.AbsoluteSize
					if p.X < b.X + o.X and b.X < p.X + q.X and p.Y < b.Y + o.Y and b.Y < p.Y + q.Y then
						table.insert(bad, d.Name .. " che dòng sự kiện")
					end
				end
				if e and d == e and not e.TextFits then
					table.insert(bad, "dòng sự kiện tràn chữ")
				end
				if d ~= f and d:IsA("GuiObject") and d.Visible and (d:IsA("GuiButton") or d.Name == "DoCap" or d.Name == "BanDoNho" or d.Name == "SuKien") then
					local b, o = d.AbsolutePosition - H.root.AbsolutePosition, d.AbsoluteSize
					if a.X < b.X + o.X and b.X < a.X + s.X and a.Y < b.Y + o.Y and b.Y < a.Y + s.Y then
						table.insert(bad, "đè " .. d.Name)
					end
				end
			end
		end
		c.SuKienView.demo(false)
		V.force, V.boss, V.device = nil, nil, wasDev
		H.touch = wasTouch
		H.setLang(wasLang)
		H.root.Size = UDim2.fromScale(1, 1)
		task.wait(0.05)
		H.layout(H.root.AbsoluteSize.X, H.root.AbsoluteSize.Y)
		return table.concat(bad, "; ")
	end
	function cmd.goiYEp(id)
		c.HuongDan.force = id
	end
	-- ở sảnh: dòng "bước vào vòng sáng" có đang ló ra ngoài khung gợi ý không
	function cmd.sanhMotCau()
		local strip, i = c.Hud.root:FindFirstChild("DongSanh"), c.HuongDan.info()
		local a, s, b, o = i.frame.AbsolutePosition, i.frame.AbsoluteSize, strip.AbsolutePosition, strip.AbsoluteSize
		local over = a.X <= b.X + 1 and a.Y <= b.Y + 1 and a.X + s.X >= b.X + o.X - 1 and a.Y + s.Y >= b.Y + o.Y - 1
		return { tip = i.visible, strip = strip.Visible, over = over and i.frame.BackgroundTransparency == 0 and i.frame.ZIndex > strip.ZIndex, why = ("%s %s / %s %s, trong %s z %d %d"):format(tostring(a), tostring(s), tostring(b), tostring(o), tostring(i.frame.BackgroundTransparency), i.frame.ZIndex, strip.ZIndex) }
	end
	-- mũi tên mép màn thật, mọi hướng, lúc có cả dòng sự kiện lẫn khung gợi ý. Trả về những thứ bị đè
	function cmd.muiTenPhone(w, h, code, touch)
		local H, V, bad = c.Hud, c.HuongDan, {}
		local wasLang, wasTouch = cmd.lang(), H.touch
		H.setLang(code)
		H.touch = touch
		H.root.Size = UDim2.fromOffset(w, h)
		task.wait(0.1)
		H.layout(w, h)
		c.SuKienView.demo(true)
		V.force = "danh"
		local a = H.root:FindFirstChild("MuiTenThu") or H.arrow("MuiTenThu", require(ReplicatedStorage.Shared.Theme).DIEM_TRU, 4)
		for _, boss in { false, true } do
			V.boss = boss
			task.wait(0.25)
			for deg = 0, 350, 10 do
				H.point(a, math.rad(deg), 0)
				local at = a.Position
				local x, y, r = at.X.Offset, at.Y.Offset, a.Size.X.Offset / 2 -- không đọc AbsolutePosition: nó đang xoay
				for _, d in { H.root.SuKien, V.info().frame } do
					local b, o = d.AbsolutePosition - H.root.AbsolutePosition, d.AbsoluteSize
					if d.Visible and x + r > b.X and x - r < b.X + o.X and y + r > b.Y and y - r < b.Y + o.Y then
						table.insert(bad, ("%d độ đè %s"):format(deg, d.Name))
					end
				end
			end
		end
		H.point(a, nil, 0)
		c.SuKienView.demo(false)
		V.force, V.boss = nil, nil
		H.touch = wasTouch
		H.setLang(wasLang)
		H.root.Size = UDim2.fromScale(1, 1)
		task.wait(0.05)
		H.layout(H.root.AbsoluteSize.X, H.root.AbsoluteSize.Y)
		return table.concat(bad, "; ")
	end
	-- mở bản đồ to, đổi tiếng: chữ chú thích vừa ô không
	function cmd.chuThichSuKien()
		local was, out = cmd.lang(), {}
		c.FogView.toggleMap()
		for _, code in { "vi", "en" } do
			c.Hud.setLang(code)
			task.wait(0.25)
			local key = c.FogView.info().map:FindFirstChild("ChuSuKien", true)
			table.insert(out, { text = key.Text, fits = key.TextFits and key.Text ~= "" })
		end
		c.Hud.setLang(was)
		c.FogView.toggleMap()
		return out
	end
	-- cắm dấu (nil = nhổ), rồi xem máy này đang thấy dấu của những ai
	function cmd.camDau(x: number?, z: number?)
		c.Net.channel("DiChuyen").send("dau", x, z)
	end
	function cmd.dauDoi()
		local out = {}
		for p, r in require(game:GetService("Players").LocalPlayer.PlayerScripts:FindFirstChild("BanDoView", true)).debug().flags do
			out[p.Name] = r.pin.Visible and (r.arrow.Visible or r.bill.Enabled)
		end
		return out
	end
	-- dấu của sự kiện trên bản đồ nhỏ
	function cmd.dauSuKien()
		local m = c.Hud.root:FindFirstChild("BanDoNho", true)
		local cart, prey, key = m:FindFirstChild("DauXeTang", true), m:FindFirstChild("DauBiSan", true), m:FindFirstChild("ChuSuKien", true)
		local at = c.SuKienView.cartAt(c.Net.now())
		local map, got = c.FogView.info().plan.map, cart.Position
		local want = at and UDim2.fromScale((at.X - map.x) / (2 * map.half) + 0.5, (at.Z - map.z) / (2 * map.half) + 0.5)
		return {
			cart = cart.Visible, prey = prey.Visible, key = key.Visible and key.Text or "", fits = key.TextFits,
			off = want and Vector2.new(got.X.Scale - want.X.Scale, got.Y.Scale - want.Y.Scale).Magnitude,
			inside = got.X.Scale > 0 and got.X.Scale < 1 and got.Y.Scale > 0 and got.Y.Scale < 1,
		}
	end
	function cmd.caiDat(key, v)
		if key then
			c.CaiDat.set(key, v)
		end
		return table.clone(c.CaiDat.to), c.CaiDat.sent
	end
	function cmd.bamCaiDat(name)
		c.BagUi.open("am")
		local b = c.Hud.root:FindFirstChild("Bang_am"):FindFirstChild(name)
		return b and b.Text
	end
	-- kéo thanh Nhạc qua lại n nhịp trong một giây rưỡi
	function cmd.keoNhanh(n)
		c.BagUi.open("am")
		local track = c.Hud.root:FindFirstChild("NhacThanh", true)
		local was = c.CaiDat.sent
		for i = 1, n do
			Am.pull("Nhac", track.AbsolutePosition.X + track.AbsoluteSize.X * (i % 11) / 10)
			task.wait(1.5 / n)
		end
		Am.pull("Nhac", track.AbsolutePosition.X + track.AbsoluteSize.X * 0.3)
		task.wait(1)
		c.BagUi.close()
		return c.CaiDat.sent - was, c.CaiDat.to.nhac
	end
	-- số sát thương và rung: đếm số đang bay, độ rung sau một cú
	function cmd.soVaRung()
		local n = 0
		c.Fx.shake = 0
		c.Fx.kick(0.9)
		local shake = c.Fx.shake
		c.Fx.shake = 0
		local size = {}
		for _, t in { "123", "-45", "ĐỠ CHUẨN" } do
			c.Fx.number(Vector3.new(0, 50, 0), t)
		end
		for _, p in workspace.HieuUngTam:GetChildren() do
			local g = p.Name == "So" and p:FindFirstChildOfClass("BillboardGui")
			if g and g.Enabled then
				n += 1
				size[g.TextLabel.Text] = g.TextLabel.TextSize
			end
		end
		return shake, size
	end
	function cmd.dangKhoa()
		return c.locked()
	end
	function cmd.dev()
		return c.Hud.dev ~= nil
	end
	function cmd.where()
		local r = game:GetService("Players").LocalPlayer.Character.HumanoidRootPart
		return r.Position
	end
	function cmd.fx()
		local bad = {}
		for _, name in require(ReplicatedStorage.Shared.ArtNames).HIEU_UNG do
			local ok, e = pcall(c.Fx.play, name, Vector3.new(0, 5, 0))
			if not ok then
				table.insert(bad, name .. ": " .. tostring(e))
			end
		end
		return table.concat(bad, "; ")
	end
	-- ===== kẻ canh mộ, sự kiện (chayCanh, chaySK) =====
	-- đếm vòng báo đang nằm dưới đất, chữ giữa màn đã hiện
	local most, banners = 0, {}
	local function watch()
		local n = 0
		for _, p in workspace.HieuUngTam:GetChildren() do
			if p:IsA("BasePart") and p:GetAttribute("Mau") == "VongDay" and p.Position.Y > -200 then n += 1 end
		end
		most = math.max(most, n)
		local b = c.Hud.bannerLabel
		if b.TextTransparency < 1 and b.Text ~= "" then banners[b.Text] = true end
	end
	function cmd.skWatch() -- chỉ hai bài đó gọi, bài đo tải khỏi tốn
		RunService.Heartbeat:Connect(watch)
	end

	function cmd.skRings() -- nhiều nhất từ lần hỏi trước
		local n = most
		most = 0
		return n
	end
	function cmd.skMob(id, kind)
		local r = c.MobView.get(id)
		if not r then return nil end
		local best, far = nil, 6
		for _, m in workspace.QuaiTam:GetChildren() do
			if m.Name == kind and m:FindFirstChild("Than") then
				local d = ((m.Than:FindFirstChildWhichIsA("BasePart").Position - r.pos) * Vector3.new(1, 0, 1)).Magnitude
				if d < far then best, far = m, d end
			end
		end
		if not best then return { pos = r.pos } end
		local n = 0
		for _, p in best:GetDescendants() do if p:IsA("BasePart") then n += 1 end end
		local label = best:FindFirstChildWhichIsA("TextLabel", true)
		return { pos = r.pos, parts = n, weapon = best:FindFirstChild("VuKhi") ~= nil, name = label and label.Text, fits = label and label.TextBounds.X > 0 and label.TextBounds.X <= label.Parent.Size.X.Offset }
	end
	function cmd.skBodies()
		return #workspace.QuaiTam:GetChildren()
	end
	function cmd.skBanner(key)
		local want = require(ReplicatedStorage.Shared.Lang).get(key)
		local a = want:gsub("%%s", "") -- có tên người ở giữa thì so phần đầu
		for text in banners do
			if text == want or a ~= want and text:sub(1, 12) == a:sub(1, 12) then
				banners[text] = nil
				return true
			end
		end
		return false
	end
	function cmd.sk()
		local at = c.SuKienView.cartAt(c.Net.now())
		local line = c.Hud.root:FindFirstChild("SuKien")
		local cart, orbs = workspace.SuKienTam:FindFirstChild("XeTang"), 0
		for _, m in workspace.SuKienTam:GetChildren() do
			if m.Name == "DomLua" or m.Name == "DomDa" then orbs += 1 end
		end
		return { kind = c.SuKienView.state and c.SuKienView.state.kind, line = line.Visible and line.Text or "", fits = line.TextFits, at = at, now = c.Net.now(), cart = cart and cart:GetPivot().Position, embers = c.SuKienView.embers, orbs = orbs, state = c.SuKienView.state }
	end
	function cmd.skReask()
		c.SuKienView.state = nil
		c.Net.channel("SuKienTin").send("san sang")
	end
	function cmd.skLook(from, to)
		if not from then
			RunService:UnbindFromRenderStep("NhinSK")
			return
		end
		RunService:UnbindFromRenderStep("NhinSK")
		RunService:BindToRenderStep("NhinSK", Enum.RenderPriority.Camera.Value + 9, function()
			workspace.CurrentCamera.CFrame = CFrame.lookAt(from, to)
		end)
	end
	-- Studio chạy ẩn không vẽ 3D: gửi máy quay + mọi khối động + giao diện để tools/xem-canh.mjs dựng lại thành ảnh
	function cmd.scene()
		local Players, Http = game:GetService("Players"), game:GetService("HttpService")
		local cam = workspace.CurrentCamera
		local function r(v, k)
			return math.round(v * (k or 100)) / (k or 100)
		end
		local function col(x)
			return { math.round(x.R * 255), math.round(x.G * 255), math.round(x.B * 255) }
		end
		local function cf(x)
			local l = { x:GetComponents() }
			for i, v in l do
				l[i] = r(v, 1000)
			end
			return l
		end
		local out = { cam = cf(cam.CFrame), fov = cam.FieldOfView, view = { cam.ViewportSize.X, cam.ViewportSize.Y }, parts = {}, beams = {}, gui = {} }
		local still = not workspace:GetAttribute("BoCuc") and workspace:FindFirstChild("BanDo") -- map lớn mỗi seed một kiểu: gửi luôn hình map quanh máy quay
		out.lon = not still
		for _, d in workspace:GetDescendants() do
			if still and d:IsDescendantOf(still) then
				continue
			end
			if d:IsA("BasePart") and not d:IsA("Terrain") then
				local t = 1 - (1 - d.Transparency) * (1 - d.LocalTransparencyModifier)
				if t < 0.97 and (d.Position - cam.CFrame.Position).Magnitude < 330 then
					local kind = d:IsA("Part") and d.Shape.Value or 1
					table.insert(out.parts, { d.ClassName, cf(d.CFrame), { r(d.Size.X), r(d.Size.Y), r(d.Size.Z) }, col(d.Color), r(t), kind, d.Material == Enum.Material.Neon and 1 or 0, d:FindFirstChildOfClass("PointLight") and r(d:FindFirstChildOfClass("PointLight").Range) or 0 })
				end
			elseif d:IsA("Beam") and d.Enabled and d.Attachment0 and d.Attachment1 then
				local a, b = d.Attachment0.WorldPosition, d.Attachment1.WorldPosition
				if (a - cam.CFrame.Position).Magnitude < 330 then
					local k = d.Transparency.Keypoints
					table.insert(out.beams, { { r(a.X), r(a.Y), r(a.Z) }, { r(b.X), r(b.Y), r(b.Z) }, r(d.Width0), r(d.Width1), col(d.Color.Keypoints[1].Value), r(k[math.ceil(#k / 2)].Value) })
				end
			end
		end
		-- đất Terrain: lát ô vuông quanh máy quay cho ảnh dựng lại có nền
		local soi = RaycastParams.new()
		soi.FilterType, soi.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
		local cx, cz = math.floor(cam.CFrame.X / 12) * 12, math.floor(cam.CFrame.Z / 12) * 12
		for x = cx - 216, cx + 216, 12 do
			for z = cz - 216, cz + 216, 12 do
				local hit = workspace:Raycast(Vector3.new(x, cam.CFrame.Y + 120, z), Vector3.new(0, -420, 0), soi)
				if hit then
					local ok, mau = pcall(workspace.Terrain.GetMaterialColor, workspace.Terrain, hit.Material)
					table.insert(out.parts, { "Part", cf(CFrame.new(x, hit.Position.Y - 0.5, z)), { 12, 1, 12 }, col(ok and mau or Color3.fromRGB(90, 86, 78)), 0, 1, 0, 0 })
				end
			end
		end
		local inset = game:GetService("GuiService"):GetGuiInset()
		local function walk(o, off: Vector2)
			local list = {}
			for _, x in o:GetChildren() do
				if x:IsA("GuiObject") and x.Visible then
					table.insert(list, x)
				end
			end
			table.sort(list, function(a, b)
				return a.ZIndex < b.ZIndex
			end)
			for _, x in list do
				local p, s = x.AbsolutePosition + off, x.AbsoluteSize
				local g = { x = r(p.X, 10), y = r(p.Y, 10), w = r(s.X, 10), h = r(s.Y, 10), bg = col(x.BackgroundColor3), bt = r(x.BackgroundTransparency), rot = r(x.AbsoluteRotation) }
				local round, line = x:FindFirstChildOfClass("UICorner"), x:FindFirstChildOfClass("UIStroke")
				if round then
					g.r = round.CornerRadius.Scale * math.min(s.X, s.Y) + round.CornerRadius.Offset
				end
				if line and line.Enabled and line.ApplyStrokeMode == Enum.ApplyStrokeMode.Border then
					g.line = { col(line.Color), r(line.Transparency), line.Thickness }
				end
				if (x:IsA("TextLabel") or x:IsA("TextButton")) and x.Text ~= "" and x.TextTransparency < 1 then
					g.text, g.tc, g.tt = x.Text, col(x.TextColor3), r(x.TextTransparency)
					g.ts = x.TextScaled and math.min(x.TextBounds.Y, x:FindFirstChildOfClass("UITextSizeConstraint") and x:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize or 100) or x.TextSize
					g.ax, g.ay, g.wrap = x.TextXAlignment.Name, x.TextYAlignment.Name, x.TextWrapped
				end
				if x.ClipsDescendants then
					g.clip = 1
				end
				table.insert(out.gui, g)
				walk(x, off)
				if x.ClipsDescendants then
					table.insert(out.gui, { stop = 1 })
				end
			end
		end
		local screens = {}
		for _, s in Players.LocalPlayer.PlayerGui:GetChildren() do
			if s:IsA("ScreenGui") and s.Enabled and s.Name ~= "TouchGui" then
				table.insert(screens, s)
			end
		end
		table.sort(screens, function(a, b)
			return a.DisplayOrder < b.DisplayOrder
		end)
		-- bảng treo trên đầu (BillboardGui): vẽ trước, giao diện đè lên
		for _, s in game:GetDescendants() do
			local ok, is = pcall(s.IsA, s, "BillboardGui")
			local on = ok and is and s.Enabled and (s.Adornee or s.Parent)
			if on and (on:IsA("BasePart") or on:IsA("Attachment")) then
				local at = (on:IsA("Attachment") and on.WorldPosition or on.Position) + s.StudsOffsetWorldSpace + cam.CFrame:VectorToWorldSpace(s.StudsOffset)
				local v, seen = cam:WorldToViewportPoint(at)
				if seen and v.Z <= s.MaxDistance then
					local size = Vector2.new(s.Size.X.Offset + s.Size.X.Scale * cam.ViewportSize.Y / (2 * v.Z * math.tan(math.rad(cam.FieldOfView / 2))), s.Size.Y.Offset + s.Size.Y.Scale * cam.ViewportSize.Y / (2 * v.Z * math.tan(math.rad(cam.FieldOfView / 2))))
					walk(s, Vector2.new(v.X, v.Y) - size / 2)
				end
			end
		end
		for _, s in screens do
			walk(s, inset)
		end
		local root = c.Hud.root
		out.root = { root.AbsolutePosition.X + inset.X, root.AbsolutePosition.Y + inset.Y, root.AbsoluteSize.X, root.AbsoluteSize.Y }
		return (Http:JSONEncode(out):gsub("[\194-\244][\128-\191]*", function(ch)
			local n = utf8.codepoint(ch)
			return n < 65536 and ("\\u%04x"):format(n) or "?"
		end))
	end
	local rf = ReplicatedStorage:WaitForChild("ThuNghiem", 20)
	if rf then
		rf.OnClientInvoke = function(name, ...)
			return cmd[name](...)
		end
		rf:SetAttribute("San", true)
		ReplicatedStorage:WaitForChild("Mang").HanhDong:FireServer("testReady")
	end
end

return T
