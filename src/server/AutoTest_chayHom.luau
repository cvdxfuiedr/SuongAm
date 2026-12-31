-- Autotest hòm boss để lại, chạy được cả ba map, không cần máy khách vẽ. chayHom (Map 1), chayMap2O, chayMap3O.
-- Chạy: tools\autotest.ps1 -Phan chayHom -TimeoutSec 150
local RS = game:GetService("ReplicatedStorage")
local MatDat = require(RS.Shared.MatDat)
local R = require(RS.Shared.RunConfig)

return function(t)
	local check, until_, Fight, Run, Mobs, Loot, p = t.check, t.until_, t.Fight, t.Run, t.Mobs, t.Loot, t.p
	local CanhGac, Fog, Nuoc = require(script.Parent.CanhGac), require(script.Parent.Fog), require(script.Parent.Nuoc)
	local function me() return (Fight.debug())[p] end
	local function st() return Loot.debug()[p] end
	local function homs() return select(4, Loot.debug()) end
	check("vào ngày 1", until_(function() return Run.stage == "day" and me() and me().root end, 40), Run.stage)
	task.wait(1)
	Run.startAt = Fight.clock() + 9e4
	Fog.stop()
	local ray = RaycastParams.new()
	ray.FilterType, ray.RespectCanCollide = Enum.RaycastFilterType.Include, true
	local function dat(h)
		ray.FilterDescendantsInstances = MatDat.list()
		local hit = workspace:Raycast(Vector3.new(h.x, h.y + 4, h.z), Vector3.new(0, -9, 0), ray)
		return hit and math.abs(hit.Position.Y - h.y) < 0.6
	end
	local function go(x, y, z)
		Fight.revive(p, CFrame.new(x, y + 3.2, z))
		Fight.refill(p)
		me().f.invulnUntil = math.huge
		task.wait(0.4)
	end
	-- hạ boss nhỏ của nhóm g, trả về hòm nó để lại
	local function ha(g)
		local n = #homs()
		go(g.x + 14, g.y, g.z)
		if not until_(function() for _, o in g.men do if not o.m and not o.dead then return false end end return true end, 6) then return nil, "không ra" end
		for _, o in g.men do
			if o.m then Mobs.strike(p, o.m, { damage = 1e7, poise = 0 }, Fight.clock(), o.m.x, o.m.z) end
		end
		until_(function() return #homs() > n end, 3)
		return #homs() == n + 1 and homs()[n + 1] or nil, #homs() - n
	end
	if Nuoc.co then -- ngày 1 đầm còn đầy, ba boss nằm dưới nước: rút trước cho đủ mặt
		Nuoc.doi("rut")
		task.wait(0.6)
	end
	local boss, loi, le = {}, {}, {}
	for _, g in CanhGac.debug() do
		if g.what ~= "trai" and #boss < 7 then table.insert(boss, g) end
	end
	check("map có boss nhỏ để thử", #boss >= 2, #boss)
	table.clear(st().pending)
	for i, g in boss do
		local h, sao = ha(g)
		if not h then table.insert(loi, g.id .. " " .. tostring(sao)) continue end
		if not dat(h) then table.insert(le, g.id .. " không nằm trên đất") end
		if Nuoc.co and h.y < Nuoc.muc() - 2.1 then table.insert(le, g.id .. " dưới nước") end
		if (h.x - g.x) ^ 2 + (h.z - g.z) ^ 2 > 90 ^ 2 then table.insert(le, g.id .. " văng xa") end
		if not (h.model.Parent and h.model.Neo:FindFirstChildOfClass("ProximityPrompt")) then table.insert(le, g.id .. " không có lời nhắc") end
	end
	check("boss nhỏ nào chết cũng để lại đúng một hòm", #loi == 0, #boss .. " boss " .. table.concat(loi, ", "))
	check("hòm nằm trên đất khô, gần chỗ boss, có lời nhắc", #le == 0, table.concat(le, ", "))
	check("chưa mở thì chưa có phần nào trong túi", #st().pending == 0, #st().pending)
	local dau = homs()[1]
	dau.mo(p, st())
	check("mở hòm: được đúng một lần chọn món", #st().pending == 1 and st().pending[1].tua == "D9_CHON_BOSS" and #st().pending[1].options >= 2, #st().pending)
	dau.mo(p, st())
	check("mở lần hai: không được thêm", #st().pending == 1, #st().pending)
	-- người khác trong đội (giả): vẫn còn phần riêng, của mình không mất
	local ban = { opened = {}, pending = {}, s = st().s }
	dau.mo(p, ban)
	check("người khác mở cùng hòm vẫn có phần của mình", #ban.pending == 1 and #st().pending == 1)
	if Nuoc.co then -- nước dâng ngập hòm thì hòm nổi lên bờ
		local chim = 0
		for _, h in homs() do chim += h.y < 0 and 1 or 0 end
		Nuoc.doi("cao")
		local function kho()
			for _, h in homs() do if h.y < Nuoc.muc() - 2.1 or not h.model.Parent or not dat(h) then return false end end
			return true
		end
		-- nước không giết người: lên bờ phải ở trong vòng sáng, đang yếu thì không mất thêm, vừa lên bờ thì không ai đánh trúng
		local FL, giu = require(RS.Shared.FogLogic), Fog.state
		local ngoai, thu = {}, 0
		for i = 1, 40 do
			local a = i * 2.4
			local x, z = workspace.BanDo:GetAttribute("Tam").X + math.cos(a) * i * 22, workspace.BanDo:GetAttribute("Tam").Z + math.sin(a) * i * 22
			local truoc = Nuoc.bo(x, z, true)
			local d = truoc and math.sqrt((truoc.X - x) ^ 2 + (truoc.Z - z) ^ 2) or 0
			if d > 16 then
				thu += 1
				local dx, dz = (truoc.X - x) / d, (truoc.Z - z) / d
				local vong = { x = x - dx * 200, z = z - dz * 200, r = 200 + d / 2 } -- bờ gần nhất nằm ngoài vòng
				Fog.state = function() return vong end
				local at = Nuoc.bo(x, z, true)
				Fog.state = giu
				if not at or FL.outside(vong, at.X, at.Z) > 0 then table.insert(ngoai, ("%.0f, %.0f"):format(x, z)) end
			end
		end
		check("bị cuốn lên bờ thì luôn ở trong vòng sáng", thu >= 5 and #ngoai == 0, ("%d chỗ, %s"):format(thu, table.concat(ngoai, " | ")))
		local sauKhong
		for _, o in workspace.BanDo.Moc:GetChildren() do
			if o:IsA("BasePart") and o.Name:match("^Ruong") and o.Position.Y < -20 then sauKhong = sauKhong or o.Position end
		end
		if sauKhong then
			go(sauKhong.X, sauKhong.Y, sauKhong.Z)
			until_(function() return me().root.Position.Y > 4 end, 3)
			local f = me().f
			f.invulnUntil = 0
			f.hp = math.floor(f.hpMax * 0.2)
			local hp = f.hp
			require(script.Parent.ChongHack).place(p, CFrame.new(sauKhong + Vector3.new(0, 3, 0)))
			local len = until_(function() return me().root.Position.Y > 4 end, 3)
			check("còn 20% máu mà rơi xuống hồ: lên bờ, không mất thêm, được miễn đòn một lúc", len and f.hp >= hp and f.invulnUntil > Fight.clock() and not f.dead, ("máu %.0f, trước %.0f"):format(f.hp, hp))
			f.invulnUntil = math.huge
		end
		check("nước dâng: hòm dưới đáy nổi lên bờ, còn mở được", chim > 0 and until_(kho, 4), chim .. " hòm dưới đáy")
	end
	-- hết ngày mà chưa mở: phần còn lại tự vào túi, hòm đã mở không phát nữa
	table.clear(st().pending)
	local con = #homs() - 1
	Run.toNight()
	local function boss1() return select(2, Fight.debug()) end
	check("vào đêm 1, có boss", until_(function() return Run.stage == "night" and boss1() ~= nil end, 12), Run.stage)
	check("hòm chưa mở thì phần đó vẫn còn", #homs() == con + 1 and #st().pending == 0, #homs())
	local tam = workspace:GetAttribute("TamSan")
	local b = boss1()
	go(tam.X + b.x + 10, tam.Y, tam.Z + b.z)
	local dom = st().s.souls
	Fight.strikeFoe(p, { foe = { boss = true, ref = b, x = 0, y = 0, z = 0 }, damage = 1e7, poise = 0, kind = "light" }, Fight.clock())
	task.wait(0.4)
	if Run.stage == "night" then -- boss đi cặp: hạ nốt con kia
		for _, k in boss1().clones or {} do
			Fight.strikeFoe(p, { foe = { boss = true, ref = k, x = 0, y = 0, z = 0 }, damage = 1e7, poise = 0, kind = "light" }, Fight.clock())
		end
	end
	check("hạ boss đêm: bình minh, có Đốm Sáng ngay", until_(function() return Run.stage == "dawn" end, 8) and st().s.souls > dom, Run.stage)
	local hd
	for _, h in homs() do if h.name == "HomDem1" then hd = h end end
	check("boss đêm để lại hòm trong sân, trên đất", hd ~= nil and dat(hd) and (hd.x - tam.X) ^ 2 + (hd.z - tam.Z) ^ 2 < 70 ^ 2, hd and ("%.0f %.1f %.0f"):format(hd.x - tam.X, hd.y - tam.Y, hd.z - tam.Z))
	check("sang ngày 2", until_(function() return Run.stage == "day" and Run.day == 2 end, R.DAWN_SECS + 20), Run.stage)
	local dem, nho = 0, 0
	for _, w in st().pending do
		if w.dem == 1 then dem += 1 elseif w.tua == "D9_CHON_BOSS" then nho += 1 end
	end
	check("chưa mở hòm nào thì đầu ngày sau tự vào túi, đủ và không trùng", dem == 1 and nho == con, ("đêm %d, boss nhỏ %d trên %d"):format(dem, nho, con))
	check("ngày mới không còn hòm cũ", #homs() == 0, #homs())
end
