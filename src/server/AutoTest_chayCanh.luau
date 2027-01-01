-- Autotest quái gọi riêng (Mobs.spawn, Mobs.remove), 3 kẻ canh mộ và kẻ săn. Chạy: tools\autotest.ps1 -Phan chayCanh -TimeoutSec 330 (thêm -Chup để chụp hình).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local M = require(Shared.MobConfig)
local ChongHack = require(script.Parent.ChongHack)

return function(t)
	local check, until_, ask, Fight, Run, Mobs, Loot, p = t.check, t.until_, t.ask, t.Fight, t.Run, t.Mobs, t.Loot, t.p
	local function me() return (Fight.debug())[p] end
	local function count()
		local n = 0
		for _ in Mobs.list() do n += 1 end
		return n
	end
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 12), Run.stage)
	task.wait(1)
	ask("skWatch")
	local pulls0 = ChongHack.debug()[p].total

	-- ===== quái gọi riêng =====
	local site = Run.site.Position
	local function put(x, z, look)
		local at = Vector3.new(x, site.Y + 3.2, z)
		p.Character:PivotTo(CFrame.lookAt(at, look and Vector3.new(look.X, at.Y, look.Z) or at + Vector3.new(0, 0, -1)))
		task.wait(0.3)
	end
	put(site.X, site.Z)
	local top, extra = count(), {}
	for i = 1, 16 do
		local m = Mobs.spawn("LinhDaoNgu", site.X + (i % 4) * 5 - 8, site.Y, site.Z - 25 - (i // 4) * 5, { bac = 1 })
		if m then table.insert(extra, m) end
		top = math.max(top, count())
	end
	check("gọi thêm 16 con: không bao giờ quá 60 con", top <= M.MAX_TOTAL and #extra >= 8, ("%d con, gọi được %d"):format(top, #extra))
	task.wait(1)
	check("không quá 25 con thức", Mobs.awake() <= M.MAX_AWAKE, Mobs.awake())
	check("client thấy con vừa gọi", until_(function() return ask("skMob", extra[#extra].id, "LinhDaoNgu") ~= nil end, 3))
	Mobs.remove(extra[#extra])
	Mobs.remove(extra[#extra]) -- lần nữa thì thôi, không lỗi
	check("Mobs.remove: biến mất ở cả server và client", not Mobs.has(extra[#extra]) and until_(function() return ask("skMob", extra[#extra].id, "LinhDaoNgu") == nil end, 4))
	-- gọi vào giữa tường: phải đứng ra chỗ trống
	local stuck, tried = 0, 0
	for _, d in workspace.Map1:GetDescendants() do -- mấy khối nhà ở nửa nam thành
		if tried < 12 and d:IsA("BasePart") and d.CanCollide and d.Size.X > 2 and d.Size.Y > 7 and d.Size.Y < 30 and d.Size.X < 30 and d.Size.Z < 30 and math.abs(d.Position.X) < 300 and d.Position.Z > 330 and d.Position.Z < 620 and d.Position.Y < 16 then
			tried += 1
			local m = Mobs.spawn("CanhMoBua", d.Position.X, site.Y, d.Position.Z, { bac = 1, quiet = true })
			if m then
				if not Mobs.env.clear(m.x, m.y, m.z, m.radius * 0.8) then stuck += 1 end
				Mobs.remove(m)
			end
		end
	end
	check("gọi vào trong tường, tháp, nhà: không con nào kẹt", tried >= 8 and stuck == 0, ("%d chỗ, kẹt %d"):format(tried, stuck))
	check("loại lạ, toạ độ hỏng: trả về nil", Mobs.spawn("KhongCo", 0, 0, 0, {}) == nil and Mobs.spawn("KeSan", 0 / 0, 0, 0, {}) == nil)
	Mobs.clear()

	-- ===== 3 kẻ canh mộ và kẻ săn: từng đòn =====
	Fight.refill(p)
	local spare = {}
	for name, a in M.ATTACKS do spare[name] = { a.from, a.to, a.every } end
	local info
	for _, kind in { "CanhMoBua", "CanhMoKiem", "CanhMoDen", "KeSan" } do
		put(site.X, site.Z + 6)
		Fight.refill(p)
		info = nil
		local m = Mobs.spawn(kind, site.X, site.Y, site.Z - 8, { bac = 2, leash = 46, target = p, only = kind == "KeSan" and p or nil, onDead = function(_, i) info = i end })
		check(kind .. ": gọi được, đứng đúng chỗ", m ~= nil and math.abs(m.x - site.X) < 3)
		if not m then continue end
		local seen
		check(kind .. ": hình thật, có vũ khí, tên trên đầu", until_(function() seen = ask("skMob", m.id, kind); return seen and seen.parts end, 5) and seen.parts > (kind:sub(1, 6) == "CanhMo" and 20 or 18) and seen.parts <= 60 and seen.weapon and seen.name and seen.fits, seen and ("%s khối, %s"):format(tostring(seen.parts), tostring(seen.name)))
		-- từng đòn một: đứng yên thì trúng
		m.k = table.clone(m.k)
		local all = m.k.attacks
		ask("skRings")
		local bad, got = "", {}
		for name in all do
			local a = M.ATTACKS[name]
			a.from, a.to, a.every = nil, nil, nil
			m.k.attacks = { [name] = 1 }
			local want = {}
			local n = name
			while n do want[n] = true; n = M.ATTACKS[n].next end
			Fight.lastResult = nil
			local ok = until_(function()
				if me().f.hp < 160 then Fight.refill(p) end
				if m.state ~= "windup" and (me().root.Position - Vector3.new(m.x, m.y, m.z)).Magnitude > 8.5 then put(m.x, m.z + 7, m) end -- con cầm đèn cứ lùi: áp sát như người chơi
				local r = Fight.lastResult
				if r then
					Fight.lastResult = nil
					if want[r.attack] and (r.result == "hit" or r.result == "tough" or r.result == "guardbreak") then want[r.attack] = nil; got[r.attack] = r.dealt end
				end
				return next(want) == nil
			end, 11)
			if not ok then bad ..= name .. " " end
		end
		local text = {}
		for n, v in got do table.insert(text, ("%s %.0f"):format(n, v)) end
		check(kind .. ": đòn nào cũng trúng người đứng yên", bad == "", (bad ~= "" and "HỤT: " .. bad .. "| " or "") .. table.concat(text, ", "))
		check(kind .. ": đòn vòng có vòng báo dưới đất", ask("skRings") >= 1)
		for name in all do local a, s = M.ATTACKS[name], spare[name]; a.from, a.to, a.every = s[1], s[2], s[3] end
		m.k.attacks = all
		-- né, đỡ như người chơi: bấm nút trước lúc trúng 0,2 giây
		local tally = {}
		for _, how in { "Ne", "Do" } do
			for _ = 1, 4 do
				if m.state == "dead" then break end
				Fight.refill(p)
				if (me().root.Position - Vector3.new(m.x, m.y, m.z)).Magnitude > 16 then put(m.x, m.z + 7, m) end
				Fight.lastResult = nil
				ask("mobReact", how)
				until_(function() return Fight.lastResult ~= nil end, 0.9)
				local r = Fight.lastResult and Fight.lastResult.result or "thoát"
				tally[how .. " " .. r] = (tally[how .. " " .. r] or 0) + 1
			end
		end
		text = {}
		for k, v in tally do table.insert(text, k .. " x" .. v) end
		check(kind .. ": né được", (tally["Ne dodge"] or 0) + (tally["Ne thoát"] or 0) >= 3, table.concat(text, ", "))
		check(kind .. ": đỡ được", (tally["Do parry"] or 0) + (tally["Do block"] or 0) + (tally["Do thoát"] or 0) >= 3)
		if t.shot and kind ~= "KeSan" then
			put(m.x + 3, m.z + 8, m)
			t.shot("quai-" .. kind)
		end
		-- choáng rồi hạ
		m.state, m.untilT, m.poise = "chase", 0, 1
		Mobs.hit(p, m.x, m.y, m.z + 3, 0, -1, 12, -1, 1, 20, Fight.clock(), 9)
		check(kind .. ": hết điểm trụ thì choáng 3 giây", m.state == "stagger" and math.abs(m.untilT - Fight.clock() - M.BIG_STAGGER) < 0.2, m.state)
		for _ = 1, 40 do
			if m.state == "dead" then break end
			Mobs.hit(p, m.x, m.y, m.z + 3, 0, -1, 12, -1, 1e5, 0, Fight.clock(), 9)
			task.wait(0.05)
		end
		check(kind .. ": hạ thì báo onDead đúng người, đúng cờ riêng", info ~= nil and info.by == p and info.rieng == true and info.kind == kind)
		check(kind .. ": client cất hình", until_(function() return ask("skMob", m.id, kind) == nil end, 5))
	end
	Mobs.clear()

	check("không bị chống hack kéo oan lần nào", ChongHack.debug()[p].total == pulls0, ChongHack.debug()[p].total - pulls0)
end
