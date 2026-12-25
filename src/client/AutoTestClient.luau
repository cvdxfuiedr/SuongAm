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
	function cmd.slideCount()
		return slides
	end
	function cmd.status()
		local f = c.f()
		return { hp = f.hp, stamina = f.stamina, flasks = f.flasks, boss = c.Boss.state, bossHp = c.Boss.hp, built = c.Boss.built, fps = fps, frames = n }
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
				local cfg = B.ATTACKS[a.name]
				-- đòn lao: thân boss (mép trước) chạm người trước khi tâm tới nơi
				local reach = cfg.shape == "lane" and dist - 4 or dist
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
				H.banner(Lang.get(key), 0.3)
				task.wait(0.05)
				if not H.bannerLabel.TextFits then
					table.insert(bad, "thông báo tràn: " .. key)
				end
			end
		end
		for _, d in H.root:GetDescendants() do
			if d:IsA("GuiObject") and d.Visible then
				if d:IsA("TextButton") and math.min(d.AbsoluteSize.X, d.AbsoluteSize.Y) < 43.5 then
					table.insert(bad, d.Name .. " nhỏ")
				end
				if (d:IsA("TextButton") or d:IsA("TextLabel")) and d.Text ~= "" and d.TextTransparency < 1 and not d.TextFits then
					table.insert(bad, "chữ tràn: " .. d.Text)
				end
				local p, r = d.AbsolutePosition - H.root.AbsolutePosition, d.AbsoluteSize
				if p.X < -1 or p.Y < -1 or p.X + r.X > w + 1 or p.Y + r.Y > h + 1 then
					table.insert(bad, d.Name .. " ra ngoài màn")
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
