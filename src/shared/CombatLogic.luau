-- Luật của một người chơi: thể lực, nối đòn, né, đỡ, trúng đòn. Hàm thuần, server và client dùng CHUNG
-- (client chạy trước cho mượt, server chạy lại để quyết định).
local C = script and require(script.Parent.CombatConfig) or require("./CombatConfig")
local Luat = script and require(script.Parent.BuaLuat) or require("./BuaLuat") -- bùa có luật riêng (mods.luat)
-- WEAPONS, HEROES: bảng số vũ khí và nhân vật, Fight và Main nạp từ Weapons.luau, NhanVat.luau. Không nạp thì ai cũng như nhau
local L = { WEAPONS = {}, HEROES = {} }
local FULL = 100 -- chiêu cuối đầy
local BASE = { LIGHT = C.LIGHT, HEAVY = C.HEAVY, range = C.RANGE, targets = C.TARGETS }

function L.kit(f)
	return L.WEAPONS[f.mods.weapon] or BASE
end

function L.hero(f): any
	return L.HEROES[f.mods.hero]
end

-- old: trạng thái cũ của cùng người. Dựng lại nhân vật thì chiêu cuối, giờ hồi kỹ năng và mặt nạ vẫn giữ
function L.new(now: number, mods: any?, old: any?)
	local m = mods or C.MODS
	return {
		skillAt = old and old.skillAt or 0, ult = old and old.ult or 0, mask = old and old.mask or "do", seal = old and old.seal or 0,
		focus = 0, ambush = -1e9, shield = false, haste = false, firm = false, regen = 1,
		mods = m, hpMax = m.hpMax, sprint = false,
		hp = m.hpMax, stamina = C.STAMINA, stAt = now, restUntil = 0, flasks = m.flasks,
		act = nil, combo = 0, comboUntil = 0, dodgeAt = -1e9, healed = true,
		guard = false, guardAt = -1e9, guardEnd = -1e9, parryOk = false,
		stunUntil = 0, invulnUntil = 0, dead = false,
	}
end

-- đổi chỉ số giữa trận: máu tối đa và số bình tăng bao nhiêu thì được thêm bấy nhiêu
function L.setMods(f, m)
	local up, more = m.hpMax - f.hpMax, m.flasks - f.mods.flasks
	f.mods, f.hpMax = m, m.hpMax
	if not f.dead then
		f.hp = math.clamp(f.hp + math.max(0, up), 1, f.hpMax)
	end
	f.flasks = math.clamp(f.flasks + math.max(0, more), 0, m.flasks)
end

function L.settle(f, now: number)
	if f.sprint and now > f.stAt then
		f.stamina = math.max(0, f.stamina - (now - f.stAt) * C.RUN_COST)
		f.stAt, f.restUntil = now, math.max(f.restUntil, now + C.REGEN_DELAY)
		f.sprint = f.stamina > 0
		return
	end
	local from = math.max(f.stAt, f.restUntil)
	if now > from then
		local rate = C.REGEN * f.mods.stamina * f.regen * (f.guard and C.REGEN_GUARD_MULT or 1)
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

function L.dodgeCost(f): number
	local h = L.hero(f)
	return C.DODGE.cost * f.mods.dodge * Luat.ne(f.mods.luat) * (h and h.mask and h.mask[f.mask].dodge or 1)
end

function L.moveOf(f, kind: string, now: number)
	local kit = L.kit(f)
	if kind == "light" then
		local i = 1
		if now <= f.comboUntil + C.SLACK then
			i = f.combo % #kit.LIGHT + 1
		end
		return kit.LIGHT[i], i
	elseif kind == "heavy" then
		return kit.HEAVY, 0
	elseif kind == "finish" then
		return kit.FINISH or C.FINISH, 0
	elseif kind == "dodge" then
		return C.DODGE, 0
	elseif kind == "heal" then
		return C.HEAL, 0
	elseif kind == "shot" or kind == "skill" or kind == "ult" then
		local h = L.hero(f)
		return h and h[kind], 0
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
	if kind == "heal" and f.hp >= f.hpMax then
		return "full"
	end
	-- còn chút thể lực là ra đòn được, chỉ né mới cần đủ
	if kind == "dodge" and f.stamina < L.dodgeCost(f) then
		return "tired"
	end
	if (kind == "light" or kind == "heavy" or kind == "shot") and f.stamina < 1 then
		return "tired"
	end
	if kind == "skill" and now < f.skillAt - C.SLACK then
		return "cool"
	end
	if kind == "ult" and f.ult < FULL then
		return "charge"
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
	f.sprint = false
	spend(f, kind == "dodge" and L.dodgeCost(f) or m.cost, now)
	local hero = L.hero(f)
	local k = f.haste and m.damage and kind ~= "finish" and L.HEROES.ThoSan.Mua.haste or 1 -- đứng trong Mưa Tên thì vung nhanh hơn
	local act = {
		kind = kind, step = i, startAt = now, move = m, done = false,
		damage = m.damage and math.floor(m.damage * f.mods.dmg + 0.5), poise = m.poise and m.poise * f.mods.poise,
		hitAt = now + (m.hit or 0) * k, cancelAt = now + m.cancel * k, freeAt = now + m.free * k,
	}
	local khien = L.kit(f).khien
	if khien and (kind == "light" or kind == "heavy") then -- khiên gươm: đỡ xong đâm trả, một nhát
		if now < (f.traTill or 0) then
			act.damage, act.tra = math.floor(act.damage * khien.tra + 0.5), true
		end
		f.traTill = 0
	end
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
	elseif kind == "skill" then
		f.skillAt = now + hero.cd
		if hero.mask then
			f.mask = f.mask == "do" and "trang" or "do"
		end
	elseif kind == "ult" then
		f.ult = 0
		f.invulnUntil = math.max(f.invulnUntil, act.hitAt) -- không bị ngắt giữa lúc tung
	end
	return act, nil
end

-- làm trúng thì nạp chiêu cuối. what: khóa trong NhanVat.CHARGE
function L.charge(f, what: string, times: number?)
	local h = L.hero(f)
	if h then
		f.ult = math.min(FULL, f.ult + (L.HEROES.CHARGE[what] or 0) * (times or 1))
	end
end

-- cú đánh vừa trúng: nhân bao nhiêu nữa (mặt nạ đỏ, đòn sau khi né sát). Đòn sau khi né chỉ mạnh 1 lần
function L.power(f, now: number): number
	local h, k = L.hero(f), 1
	if h and h.mask then
		k *= h.mask[f.mask].dmg or 1
	end
	if h and h.ambush and now <= f.ambush then
		k *= h.ambush.mult
		f.ambush = -1e9
	end
	return k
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
	f.act, f.sprint = nil, false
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
		f.hp = math.min(f.hpMax, f.hp + f.hpMax * Luat.heal(f.mods.luat, C.HEAL.frac))
		return true
	end
	return false
end

-- chạy nhanh lúc giao tranh (tốn thể lực)
function L.setSprint(f, on: boolean, now: number): boolean
	L.settle(f, now)
	f.sprint = on and not f.dead and not f.guard and now >= f.stunUntil and f.stamina >= 5 and not (f.act and now < f.act.freeAt - C.SLACK)
	return f.sprint
end

-- mất máu không né được (sương). Trả về true nếu vừa gục
function L.drain(f, n: number): boolean
	if f.dead then
		return false
	end
	f.hp = math.max(0, f.hp - n)
	if f.hp <= 0 then
		f.dead, f.act, f.guard, f.sprint = true, nil, false, false
		return true
	end
	return false
end

-- được gọi dậy tại chỗ: giữ chỉ số và số bình đang có, xóa mọi thứ đang làm dở
function L.wake(f, now: number, frac: number, invuln: number)
	f.dead, f.hp = false, math.clamp(math.floor(f.hpMax * frac + 0.5), 1, f.hpMax)
	f.act, f.combo, f.comboUntil = nil, 0, 0
	f.guard, f.guardAt, f.guardEnd, f.parryOk = false, -1e9, -1e9, false
	f.sprint, f.dodgeAt, f.stunUntil = false, -1e9, 0
	f.stamina, f.stAt, f.restUntil = C.STAMINA, now, 0
	f.invulnUntil = now + invuln
end

-- đòn của địch chạm người ở mốc t. facing: đang quay mặt về phía địch
function L.takeHit(f, damage: number, t: number, facing: boolean): (string, number)
	if f.dead then
		return "none", 0
	end
	local hero = L.hero(f)
	if t >= f.dodgeAt and t <= f.dodgeAt + C.DODGE.iframe then
		if hero and hero.ambush then
			f.ambush = t + hero.ambush.secs
		end
		Luat.neSat(f, t)
		return "dodge", 0
	end
	if t < f.invulnUntil then
		return "invuln", 0
	end
	L.settle(f, t)
	local guarding = t >= f.guardAt and (f.guard or t <= f.guardEnd)
	local result, dealt = "hit", damage
	if guarding and facing then
		local khien = L.kit(f).khien
		if f.parryOk and t - f.guardAt <= C.PARRY_WINDOW then
			f.stamina = math.min(C.STAMINA, f.stamina + Luat.parry(f.mods.luat))
			f.traTill = khien and t + khien.secs or 0
			return "parry", 0
		end
		local cost = damage * C.GUARD_COST * Luat.guard(f.mods.luat) * (khien and khien.do_ or 1)
		if f.stamina >= cost then
			result, dealt = "block", damage * (1 - C.GUARD_CUT)
			f.traTill = khien and t + khien.secs or 0
		else
			result, dealt = "guardbreak", damage * C.GUARDBREAK_MULT
		end
		spend(f, cost, t)
	end
	if f.shield then
		dealt *= 1 - L.HEROES.TienPhong.Khien.cut
	end
	dealt = math.floor(dealt * (1 - f.mods.cut) + 0.5)
	f.sprint = false
	f.hp = math.max(0, f.hp - dealt)
	-- trong Vòng Khiên, hoặc Tiên Phong đứng giữa đám đông / đang vung đòn nặng: mất máu mà không bị ngắt
	local heavy = hero and hero.firm and f.act and f.act.kind == "heavy" and t < f.act.freeAt
	if result == "hit" and f.hp > 0 and (f.shield or f.firm or heavy or Luat.firm(f.mods.luat, f.act, t)) then
		f.invulnUntil = t + C.HIT_INVULN
		return "tough", dealt
	end
	if result ~= "block" then
		local a = f.act
		if a and a.kind == "skill" and t < a.hitAt and not (hero and hero.mask) then -- bị chém ngắt trước khi chiêu kịp ra: không bắt chờ hết giờ hồi
			f.skillAt = math.min(f.skillAt, t + C.SKILL_RETRY)
		end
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
