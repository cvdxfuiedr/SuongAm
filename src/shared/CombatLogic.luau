-- Luật của một người chơi: thể lực, nối đòn, né, đỡ, trúng đòn. Hàm thuần, server và client dùng CHUNG
-- (client chạy trước cho mượt, server chạy lại để quyết định).
local C = script and require(script.Parent.CombatConfig) or require("./CombatConfig")
local L = {}

function L.new(now: number)
	return {
		hp = C.HP, stamina = C.STAMINA, stAt = now, restUntil = 0, flasks = C.FLASKS,
		act = nil, combo = 0, comboUntil = 0, dodgeAt = -1e9, healed = true,
		guard = false, guardAt = -1e9, guardEnd = -1e9, parryOk = false,
		stunUntil = 0, invulnUntil = 0, dead = false,
	}
end

function L.settle(f, now: number)
	local from = math.max(f.stAt, f.restUntil)
	if now > from then
		local rate = C.REGEN * (f.guard and C.REGEN_GUARD_MULT or 1)
		f.stamina = math.min(C.STAMINA, f.stamina + (now - from) * rate)
	end
	f.stAt = math.max(f.stAt, now)
end

local function spend(f, n: number, now: number)
	f.stamina = math.max(0, f.stamina - n)
	if n > 0 then
		f.restUntil = math.max(f.restUntil, now + C.REGEN_DELAY)
	end
end

function L.moveOf(f, kind: string, now: number)
	if kind == "light" then
		local i = 1
		if now <= f.comboUntil + C.SLACK then
			i = f.combo % #C.LIGHT + 1
		end
		return C.LIGHT[i], i
	elseif kind == "heavy" then
		return C.HEAVY, 0
	elseif kind == "finish" then
		return C.FINISH, 0
	elseif kind == "dodge" then
		return C.DODGE, 0
	elseif kind == "heal" then
		return C.HEAL, 0
	end
	return nil, 0
end

-- làm được không? trả về lý do nếu không
function L.block(f, kind: string, now: number): string?
	if f.dead then
		return "dead"
	end
	if now < f.stunUntil - C.SLACK then
		return "stun"
	end
	local a = f.act
	if a then
		local gate = (kind == "dodge" or kind == "guard") and a.cancelAt or a.freeAt
		if now < gate - C.SLACK then
			return "busy"
		end
	end
	if kind == "heal" and f.flasks <= 0 then
		return "empty"
	end
	if kind == "heal" and f.hp >= C.HP then
		return "full"
	end
	-- còn chút thể lực là ra đòn được, chỉ né mới cần đủ
	if kind == "dodge" and f.stamina < C.DODGE.cost then
		return "tired"
	end
	if (kind == "light" or kind == "heavy") and f.stamina < 1 then
		return "tired"
	end
	return nil
end

function L.start(f, kind: string, now: number): (any, string?)
	L.settle(f, now)
	local m, i = L.moveOf(f, kind, now)
	if not m then
		return nil, "unknown"
	end
	local why = L.block(f, kind, now)
	if why then
		return nil, why
	end
	if f.guard then
		L.guardUp(f, now)
	end
	spend(f, m.cost, now)
	local act = {
		kind = kind, step = i, startAt = now, move = m, done = false,
		hitAt = now + (m.hit or 0), cancelAt = now + m.cancel, freeAt = now + m.free,
	}
	f.act = act
	if kind == "light" then
		f.combo, f.comboUntil = i, act.freeAt + C.COMBO_WINDOW
	else
		f.combo, f.comboUntil = 0, 0
	end
	if kind == "dodge" then
		f.dodgeAt = now
	elseif kind == "heal" then
		f.flasks -= 1
	elseif kind == "finish" then
		f.invulnUntil = math.max(f.invulnUntil, act.freeAt)
	end
	return act, nil
end

function L.guardDown(f, now: number): (boolean, string?)
	L.settle(f, now)
	if f.guard then
		return true, nil
	end
	local why = L.block(f, "guard", now)
	if why then
		return false, why
	end
	f.act = nil
	f.parryOk = now - f.guardAt >= C.PARRY_RETAP
	f.guard, f.guardAt = true, now
	return true, nil
end

function L.guardUp(f, now: number)
	if f.guard then
		L.settle(f, now)
		f.guard, f.guardEnd = false, math.max(now, f.guardAt)
	end
end

-- tới lúc uống xong thì hồi máu, trả về true đúng 1 lần
function L.tickHeal(f, now: number): boolean
	local a = f.act
	if a and a.kind == "heal" and not a.done and now >= a.hitAt then
		a.done = true
		f.hp = math.min(C.HP, f.hp + C.HP * C.HEAL.frac)
		return true
	end
	return false
end

-- đòn của địch chạm người ở mốc t. facing: đang quay mặt về phía địch
function L.takeHit(f, damage: number, t: number, facing: boolean): (string, number)
	if f.dead then
		return "none", 0
	end
	if t >= f.dodgeAt and t <= f.dodgeAt + C.DODGE.iframe then
		return "dodge", 0
	end
	if t < f.invulnUntil then
		return "invuln", 0
	end
	L.settle(f, t)
	local guarding = t >= f.guardAt and (f.guard or t <= f.guardEnd)
	local result, dealt = "hit", damage
	if guarding and facing then
		if f.parryOk and t - f.guardAt <= C.PARRY_WINDOW then
			return "parry", 0
		end
		local cost = damage * C.GUARD_COST
		if f.stamina >= cost then
			result, dealt = "block", damage * (1 - C.GUARD_CUT)
		else
			result, dealt = "guardbreak", damage * C.GUARDBREAK_MULT
		end
		spend(f, cost, t)
	end
	dealt = math.floor(dealt + 0.5)
	f.hp = math.max(0, f.hp - dealt)
	if result ~= "block" then
		f.act, f.combo, f.comboUntil = nil, 0, 0
		f.guard, f.guardEnd = false, t
		f.stunUntil = t + (result == "guardbreak" and C.GUARDBREAK_STUN or C.HIT_STUN)
		f.invulnUntil = t + C.HIT_INVULN
	end
	if f.hp <= 0 then
		f.dead, f.act, f.guard = true, nil, false
		return "dead", dealt
	end
	return result, dealt
end

-- mốc giờ client gửi lên: không tin quá khứ xa, không tin tương lai
function L.clampTime(t: any, now: number): number
	if type(t) ~= "number" or t ~= t then
		return now
	end
	return math.clamp(t, now - C.MAX_REWIND, now)
end

function L.grace(ping: number): number
	return math.clamp(ping + 0.06, C.MIN_GRACE, C.MAX_REWIND)
end

return L
