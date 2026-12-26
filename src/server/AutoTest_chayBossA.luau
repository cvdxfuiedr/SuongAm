-- Autotest quái và boss mới của map lớn (bước 9): từng con đứng ở sân trống, từng đòn phải trúng người đứng yên, né được, có hình thật, chết thì báo đúng.
-- chayBossA: 4 boss ngoài map và bọ. chayBossB: boss nhỏ, boss lâu đài. Chạy: tools\autotest.ps1 -Phan chayBossA -TimeoutSec 420
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LogService = game:GetService("LogService")
local Shared = ReplicatedStorage.Shared
local M = require(Shared.MobConfig)
local B = require(Shared.BossMapLogic)

local SOLDIER = { HiepSiSat = true, KeNemVac = true, VeBinhLe = true } -- quân thường: không có tên trên đầu

return function(t, kinds)
	local check, until_, ask, Fight, Run, Mobs, p = t.check, t.until_, t.ask, t.Fight, t.Run, t.Mobs, t.p
	local CanhGac, ChongHack = require(script.Parent.CanhGac), require(script.Parent.ChongHack)
	local errors = {}
	LogService.MessageOut:Connect(function(msg, kind)
		if kind == Enum.MessageType.MessageError then table.insert(errors, msg) end
	end)
	local function me() return (Fight.debug())[p] end
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 70), Run.stage)
	task.wait(1.5)
	ask("skWatch")
	CanhGac.NEAR = 0
	Mobs.clear()
	local site = Run.site.Position
	pcall(p.RequestStreamAroundAsync, p, site, 6)
	local function put(x, z, look)
		local at = Vector3.new(x, site.Y + 3.2, z)
		p.Character:PivotTo(CFrame.lookAt(at, look and Vector3.new(look.x, at.Y, look.z) or at + Vector3.new(0, 0, -1)))
		task.wait(0.35)
	end
	put(site.X, site.Z + 8)
	task.wait(1)
	local pulls0 = ChongHack.debug()[p].total
	for _, kind in kinds or { B.NGOAI[1], B.NGOAI[2], B.NGOAI[3], B.NGOAI[4], "BoDeoBua" } do
		Mobs.clear()
		put(site.X, site.Z + 6)
		Fight.refill(p)
		local info
		local m = Mobs.spawn(kind, site.X, site.Y, site.Z - 8, { bac = 1, leash = 62, target = kind ~= "BoDeoBua" and p or nil, onDead = function(_, i) info = i end })
		check(kind .. ": gọi được", m ~= nil)
		if not m then continue end
		local seen
		check(kind .. ": hình thật, tên trên đầu", until_(function() seen = ask("skMob", m.id, kind); return seen and seen.parts end, 5) and seen.parts > 15 and (seen.name and seen.fits or SOLDIER[kind]), seen and ("%s khối, %s"):format(tostring(seen.parts), tostring(seen.name)))
		if kind == "BoDeoBua" then
			-- bọ: thấy người thì chạy, không đánh
			local x0, z0 = m.x, m.z
			local top = 0
			local hp = me().f.hp
			until_(function()
				local d = math.sqrt((m.x - x0) ^ 2 + (m.z - z0) ^ 2)
				top = math.max(top, d)
				return false
			end, 5)
			check("bọ đeo bùa: thấy người thì chạy trốn, không đánh", top > 18 and me().f.hp == hp, ("%.0f stud"):format(top))
		else
			m.k = table.clone(m.k)
			local all = m.k.attacks
			ask("skRings")
			local round = false -- có đòn vòng thì phải có vòng báo dưới đất
			for name in all do
				local n = name
				while n do local a = M.ATTACKS[n]; round = round or a.shape == "ring" or a.shape == "lua" or a.shape == "cone" and a.half >= 3; n = a.next end
			end
			local bad, got, secs = {}, {}, {}
			for name in all do
				local spare = {}
				local n = name
				while n do
					local a = M.ATTACKS[n]
					spare[n] = { a.from, a.to, a.every }
					n = a.next
				end
				local a = M.ATTACKS[name]
				a.from, a.every = nil, nil -- giữ a.to: đòn áp sát thì bài này phải đứng sát
				m.k.attacks = { [name] = 1 }
				local want, left = {}, 0
				for k in spare do want[k] = true; left += 1 end
				Fight.lastResult = nil
				local t0, log = os.clock(), {}
				until_(function()
					if me().f.hp < 200 then Fight.refill(p) end
					m.hp = m.maxHp
					if m.state == "chase" and (me().root.Position - Vector3.new(m.x, m.y, m.z)).Magnitude > (a.to and a.to - 1 or 16) then put(m.x, m.z + (a.inner and a.inner + 4 or m.radius + 5), m) end
					local r = Fight.lastResult
					if r then
						Fight.lastResult = nil
						table.insert(log, r.attack .. "=" .. r.result)
						if want[r.attack] and (r.result == "hit" or r.result == "tough" or r.result == "guardbreak") then want[r.attack] = nil; got[r.attack] = r.dealt end
					end
					return next(want) == nil
				end, 13)
				secs[name] = os.clock() - t0
				for k in want do table.insert(bad, k) end
				if next(want) then print(("[AUTOTEST] %s %s: %s, quái đang %s, cách %.0f"):format(kind, name, table.concat(log, " "), m.state, (me().root.Position - Vector3.new(m.x, m.y, m.z)).Magnitude)) end -- hụt vì sao
				for k, s in spare do local b = M.ATTACKS[k]; b.from, b.to, b.every = s[1], s[2], s[3] end
			end
			m.k.attacks = all
			local text = {}
			for n, v in got do table.insert(text, ("%s %.0f"):format(n, v)) end
			check(kind .. ": đòn nào cũng trúng người đứng yên", #bad == 0, (#bad > 0 and "HỤT: " .. table.concat(bad, " ") .. " | " or "") .. table.concat(text, ", "))
			local rings = ask("skRings")
			check(kind .. ": đòn vòng có vòng báo dưới đất", not round or rings >= 1, round and rings or "không có đòn vòng")
			local tally = {}
			for _ = 1, 6 do
				if m.state == "dead" then break end
				Fight.refill(p)
				m.hp = m.maxHp
				if (me().root.Position - Vector3.new(m.x, m.y, m.z)).Magnitude > 16 then put(m.x, m.z + m.radius + 5, m) end
				Fight.lastResult = nil
				ask("mobReact", "Ne")
				until_(function() return Fight.lastResult ~= nil end, 0.9)
				local r = Fight.lastResult and Fight.lastResult.result or "thoát"
				tally[r] = (tally[r] or 0) + 1
			end
			text = {}
			for k, v in tally do table.insert(text, k .. " x" .. v) end
			check(kind .. ": né được", (tally.dodge or 0) + (tally["thoát"] or 0) >= 4, table.concat(text, ", "))
			if t.shot then put(m.x + 4, m.z + 12, m) end
		end
		for _ = 1, 60 do
			if m.state == "dead" or not Mobs.has(m) then break end
			Mobs.hit(p, m.x, m.y, m.z + 3, 0, -1, 14, -1, 1e6, 0, Fight.clock(), 9)
			task.wait(0.05)
		end
		check(kind .. ": hạ thì báo đúng người", info ~= nil and info.by == p and info.kind == kind)
		check(kind .. ": client cất hình", until_(function() return ask("skMob", m.id, kind) == nil end, 6))
	end
	Mobs.clear()
	check("không bị chống hack kéo oan", ChongHack.debug()[p].total == pulls0, ChongHack.debug()[p].total - pulls0)
	check("không có lỗi đỏ nào", #errors == 0, table.concat(errors, " || ", 1, math.min(3, #errors)))
end
