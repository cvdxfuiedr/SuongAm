-- Đo đỡ đòn quái: mỗi loại đứng một mình, đỡ nhiều lần, lần nào hụt thì in rõ vì sao. Chỉ dùng đòn vừa vung vừa bước tới của kẻ săn.
-- chayDoB: như trên mà lần nào cũng quay lưng rồi mới bấm đỡ.
-- Chạy: tools\autotest.ps1 -Phan chayDoA -TimeoutSec 330
return function(t, kinds, times, back)
	local check, until_, ask, Fight, Run, Mobs, p = t.check, t.until_, t.ask, t.Fight, t.Run, t.Mobs, t.p
	local function me() return (Fight.debug())[p] end
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 12), Run.stage)
	task.wait(1)
	local site = Run.site.Position
	for _, kind in kinds or { "KeSan" } do
		Mobs.clear()
		p.Character:PivotTo(CFrame.new(site.X, site.Y + 3.2, site.Z + 6))
		task.wait(0.4)
		local m = Mobs.spawn(kind, site.X, site.Y, site.Z - 8, { bac = 1, target = p, only = kind == "KeSan" and p or nil })
		local M = require(game:GetService("ReplicatedStorage").Shared.MobConfig)
		m.k.attacks = { SanChem = 1 }
		local good, bad = 0, 0
		for i = 1, times or 22 do
			Fight.refill(p)
			m.hp = m.hpMax or m.hp
			Fight.lastResult = nil
			local early = ask("mobReact", "Do", back)
			until_(function() return Fight.lastResult ~= nil end, 0.9)
			local r = Fight.lastResult
			local q = me().root.Position
			local lech = -1
			if r then
				local to = Vector3.new(r.sx - r.at.X, 0, r.sz - r.at.Z)
				lech = to.Magnitude > 0.1 and math.deg(math.acos(math.clamp(to.Unit:Dot((r.look * Vector3.new(1, 0, 1)).Unit), -1, 1))) or 0
				print(("[AUTOTEST] GÓC %s %s | máy chủ thấy lệch %.0f | %s"):format(r.attack, r.result, lech, tostring(early)))
			end
			if r and (r.result == "parry" or r.result == "block") then
				good += 1
			elseif r then
				bad += 1
				print(("[AUTOTEST] HỤT %s lần %d: %s %s | quay mặt %s, bấm đỡ trước %.2f, chờ %.2f khựng %.2f, máy bấm trước %s, cách %.1f, thể lực %.0f"):format(kind, i, r.attack, r.result, tostring(r.facing), r.guardAgo,
					r.waited, r.hitch, tostring(early), math.sqrt((q.X - m.x) ^ 2 + (q.Z - m.z) ^ 2), me().f.stamina))
			end
			task.wait(0.15)
		end
		check(kind .. ": đỡ đúng nhịp thì được", bad <= 1 and good >= 10, ("%d được, %d hụt"):format(good, bad))
	end
end
