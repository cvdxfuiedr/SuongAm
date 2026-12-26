-- Autotest sự kiện TỰ nổ: không ép, chỉ bắt đầu trận với seed có sự kiện ở ngày 1 rồi đứng đợi. Chạy: tools\autotest.ps1 -Phan chayTN -TimeoutSec 420
local S = require(game:GetService("ReplicatedStorage").Shared.SuKienLogic)
local SuKien = require(script.Parent.SuKien)
local Fog = require(script.Parent.Fog)

return function(t)
	local check, until_, ask, Fight, Run, Mobs, p = t.check, t.until_, t.ask, t.Fight, t.Run, t.Mobs, t.p
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 12), Run.stage)
	Run.forceSeed = nil -- từ đây trận chạy y như ngoài đời
	local function find(kind: string?, before: number)
		for seed = 1, 5000 do
			local e = S.pick(seed)
			if kind == nil and e == nil or e and e.kind == kind and e.day == 1 and e.at <= before then
				return seed, e
			end
		end
		return nil
	end
	for _, w in { { "xetang", 60 }, { "tanlua", 120 }, { "kesan", 500 } } do
		local seed, e = find(w[1], w[2])
		check("có seed cho " .. w[1], seed ~= nil, seed)
		if seed then
			Run.startMatch(seed)
			until_(function() return Run.stage == "day" end, 5)
			if e.at > 40 then -- ngày 15 phút: tua tới trước giờ hẹn 12 giây, khỏi ngồi đợi
				local skip = e.at - 12
				Run.startAt -= skip
				Fog.start(Run.plan, Run.startAt)
				SuKien.tua(skip)
			end
			local from = Run.startAt
			local early = false
			local on = until_(function()
				local d = Fight.debug()[p]
				if d and not d.f.dead then Fight.refill(p) end
				local cur = SuKien.debug()
				local live = cur ~= nil and cur.stage ~= "cho"
				early = early or live and Fight.clock() - from < e.at - 0.2
				return live
			end, e.at + 8)
			check(w[1] .. ": tự nổ đúng giờ của seed " .. seed, on and not early and SuKien.debug().kind == w[1], ("%.1f giây, hẹn %d"):format(Fight.clock() - from, e.at))
			check(w[1] .. ": máy khách thấy", until_(function() local s = ask("sk") return s.kind == w[1] and s.line ~= "" end, 4))
		end
	end
	local seed = find(nil, 0)
	Run.startMatch(seed)
	until_(function() return Run.stage == "day" end, 5)
	check("sang trận mới thì sự kiện cũ dọn sạch, seed không có sự kiện thì yên", until_(function() return SuKien.debug() == nil and ask("sk").kind == nil end, 4), seed)
end
