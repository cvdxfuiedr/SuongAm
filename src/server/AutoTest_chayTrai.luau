-- Autotest trại lớn, quân thêm theo số người, Lính Khiên Tháp, Kẻ Thổi Kèn trên Map 1. Chạy: tools\autotest.ps1 -Phan chayTrai -TimeoutSec 260
local Shared = game:GetService("ReplicatedStorage").Shared
local M = require(Shared.MobConfig)
local TL = require(Shared.TraiLon)
local MatDat = require(Shared.MatDat)

return function(t)
	local check, until_, ask, Fight, Run, Mobs, Loot, p = t.check, t.until_, t.ask, t.Fight, t.Run, t.Mobs, t.Loot, t.p
	local CanhGac, Fog = require(script.Parent.CanhGac), require(script.Parent.Fog)
	local function me() return (Fight.debug())[p] end
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 30), Run.stage)
	task.wait(1)
	Run.startAt = Fight.clock() + 9e4
	Fog.stop()
	local moc = workspace.BanDo.Moc
	local ray, over = RaycastParams.new(), OverlapParams.new()
	ray.FilterType, ray.RespectCanCollide = Enum.RaycastFilterType.Include, true
	ray.FilterDescendantsInstances = MatDat.list()
	over.FilterType, over.RespectCanCollide = Enum.RaycastFilterType.Include, true
	over.FilterDescendantsInstances = MatDat.list()
	local function dat(x, z, y) local h = workspace:Raycast(Vector3.new(x, y + 6, z), Vector3.new(0, -24, 0), ray) return h and h.Position.Y end
	local function go(x, y, z)
		Fight.revive(p, CFrame.new(x, y, z))
		Fight.refill(p)
		me().f.invulnUntil = math.huge
		task.wait(0.3)
	end
	local function trai(i) for _, g in CanhGac.debug() do if g.id == "Trai" .. i then return g end end return nil end
	local function ra(g) for _, o in g.men do if not o.m and not o.dead then return false end end return true end
	local function quanhDay(g, r) -- chỗ người đứng quanh trại
		for i = 1, 16 do
			local a = i * math.pi / 8
			local x, z = g.x + math.cos(a) * r, g.z + math.sin(a) * r
			local y = dat(x, z, g.y)
			if y and math.abs(y - g.y) < 5 and #workspace:GetPartBoundsInBox(CFrame.new(x, y + 3.8, z), Vector3.new(4, 5, 4), over) == 0 then return x, y, z end
		end
		return g.x, g.y, g.z
	end
	local function ha(g) for _, o in g.men do if o.m then Mobs.strike(p, o.m, { damage = 1e7, poise = 0 }, Fight.clock(), o.m.x, o.m.z) end end end

	-- ===== trại lớn =====
	for i, d in TL.BANG[1] do
		if not d.lon then continue end
		local g = trai(i)
		local x, y, z = quanhDay(g, 24)
		go(x, y + 3.2, z)
		local du = until_(function() return ra(g) end, 5)
		local ket = {}
		for lan = 1, 2 do -- đang chạy sượt qua gốc cây thì không tính: hỏng mới xem lại lần nữa
		if lan == 2 then if #ket == 0 then break end table.clear(ket) task.wait(1.5) end
		for _, o in g.men do
			local m = o.m
			local h = m and dat(m.x, m.z, m.y)
			if m and (not h or math.abs(h - m.y) > 1.3 or #workspace:GetPartBoundsInBox(CFrame.new(m.x, m.y + 4, m.z), Vector3.new(1.4, 3, 1.4), over) > 0) then local vat = workspace:GetPartBoundsInBox(CFrame.new(m.x, m.y + 4, m.z), Vector3.new(1.4, 3, 1.4), over)[1]
				table.insert(ket, ("%s %s cách tâm %.1f, đất %s, chân %.1f, vướng %s"):format(m.kind, m.state, math.sqrt((m.x - g.x) ^ 2 + (m.z - g.z) ^ 2), tostring(h), m.y, vat and vat:GetFullName() .. " " .. tostring(vat.Size) or "không")) end
		end
		end
		check(("Trai%d: trại lớn ra đủ 7 hoặc 8 con, không kẹt, không lơ lửng"):format(i), du and #g.men >= 7 and #g.men <= 8 and #ket == 0, #g.men .. " " .. table.concat(ket, ","))
		local st = Loot.debug and Loot.debug()[p]
		local truoc = st and #st.pending or 0
		ha(g)
		check(("Trai%d: dọn sạch thì được chọn thưởng"):format(i), until_(function() return st and #st.pending > truoc end, 3), st and #st.pending)
		if st then table.clear(st.pending) end
	end

	-- ===== quân thêm theo số người =====
	local that = Loot.team
	local function doi(n) Loot.team = function() local mot = that() local out = {} for k = 1, n do out[k] = mot[1] end return out end end
	for n, i in { [2] = 8, [3] = 34 } do
		doi(n)
		local g = trai(i)
		local goc = #g.men
		local x, y, z = quanhDay(g, 24)
		go(x, y + 3.2, z)
		check(("đội %d người: trại thêm %d con, ra đủ"):format(n, n - 1), until_(function() return #g.men == goc + n - 1 and ra(g) end, 5), goc .. " > " .. #g.men)
		doi(1)
		task.wait(1.2)
		check("giữa chừng còn một người: trại đang đánh không đổi số con", #g.men == goc + n - 1, #g.men)
		ha(g)
		check("dọn hết cả quân thêm thì trại mới tính là xong", until_(function() local _, dead = CanhGac.debug() return dead[g.id] and dead[g.id].xong end, 3))
	end
	Loot.team = that

	-- ===== Lính Khiên Tháp =====
	local site = Run.site.Position
	go(site.X, site.Y + 3.2, site.Z)
	local function goi(kind, xa) return Mobs.spawn(kind, site.X, site.Y, site.Z - xa, { bac = 1, target = p }) end
	local m = goi("LinhKhienThap", 14)
	check("khiên tháp: gọi ra được, máy khách có hình", m and until_(function() return ask("skMob", m.id, "HiepSiSat") ~= nil end, 4))
	if m then
		m.k = table.clone(m.k)
		m.k.attacks, m.k.run, m.k.strafe = {}, 0, 0
		task.wait(1.2)
		local mau = m.hp
		local fx, fz = require(Shared.BossLogic).forward(m.yaw)
		Mobs.strike(p, m, { damage = 20, poise = 5 }, Fight.clock(), m.x + fx * 6, m.z + fz * 6)
		local truoc = mau - m.hp
		task.wait(0.6)
		mau = m.hp
		Mobs.strike(p, m, { damage = 20, poise = 5 }, Fight.clock(), m.x - fx * 6, m.z - fz * 6)
		check("khiên tháp: đánh trước mặt gần như không ăn, đánh sau lưng ăn đủ", truoc > 0 and truoc <= 4 and mau - m.hp >= 16, truoc .. " / " .. mau - m.hp)
		Mobs.remove(m)
	end

	-- ===== Kẻ Thổi Kèn =====
	local g4 = trai(4)
	local x, y, z = quanhDay(g4, 22)
	go(x, y + 3.2, z)
	until_(function() return ra(g4) end, 5)
	local ken
	for _, o in g4.men do if o.kind == "KeThoiKen" then ken = o.m end end
	check("trại nhỏ: một lính thường thành Kẻ Thổi Kèn, số con như cũ", ken ~= nil and #g4.men == 3, #g4.men)
	if ken then
		for _, o in g4.men do if o.m and o.m ~= ken then Mobs.strike(p, o.m, { damage = 1e7, poise = 0 }, Fight.clock(), o.m.x, o.m.z) end end
		local truoc = {}
		for _, o in Mobs.list() do truoc[o] = true end
		if ken.state == "idle" then Mobs.strike(p, ken, { damage = 1, poise = 1 }, Fight.clock(), me().root.Position.X, me().root.Position.Z) end
		check("kèn: đưa kèn lên miệng", until_(function() return ken.state == "windup" and ken.atk.name == "ThoiKen" end, 8), ken.state)
		check("kèn: thổi trọn một hơi", until_(function() return ken.daThoi end, 6))
		local gan, them = 999, 0
		until_(function()
			them = 0
			for _, o in Mobs.list() do if not truoc[o] and o.kind == "LinhDaoNgu" then them += 1 end end
			return them >= 2
		end, 5)
		for _, o in Mobs.list() do if not truoc[o] and o.kind == "LinhDaoNgu" then gan = math.min(gan, math.sqrt((o.x - me().root.Position.X) ^ 2 + (o.z - me().root.Position.Z) ^ 2)) end end
		check("kèn: hai lính kéo tới, không hiện ngay trước mặt", them == 2 and gan > 14, them .. " con, gần nhất " .. math.floor(gan))
	end
end
