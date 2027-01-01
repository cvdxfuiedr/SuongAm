-- Trận đấu: server quyết định sát thương, máu, thể lực, boss. Client chỉ gửi ý định + mốc giờ bấm.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage.Shared
local C = require(Shared.CombatConfig)
local L = require(Shared.CombatLogic)
local B = require(Shared.BossConfig)
local BL = require(Shared.BossLogic)
local D = require(Shared.DownLogic)
local DoKho = require(Shared.DoKhoLogic)
local CoQuan = require(Shared.CoQuanLogic)
local Dung = require(Shared.DoDungLogic)
local Luat = require(Shared.BuaLuat)
local Chat = require(Shared.ChatLogic)
local ArtNames = require(Shared.ArtNames)
local Phep = require(script.Parent.PhepNhanVat)
local ChongHack = require(script.Parent.ChongHack)
local TrangPhuc = require(script.Parent.TrangPhuc)
local KhoHinh = require(script.Parent.KhoHinh)

local Fight = {
	DEV = true, -- có bảng thử (trễ giả, chơi lại, tới boss). Ai dùng được thì xem Fight.canDev: Studio ai cũng được, ngoài Studio chỉ chủ game
	bac = 0, -- bậc Sương Đặc của trận đang chạy, Run gán. Ở sảnh = 0
	paused = false,
	auto = true, -- tự vào trận boss và tự đánh lại. Run tắt cái này để tự cầm nhịp
	autoBoss = nil, -- trận tự động đánh boss nào (thuộc tính Boss trên ServerStorage.AutoTestRequest)
	-- Run gán vào:
	mobs = nil, -- server/Mobs
	onDeath = nil, -- (player, vị trí): chết hẳn ban ngày. Gục chờ cứu thì không gọi
	inFog = nil, -- (x, z) -> bool: chỗ này có đang chìm trong sương không
	onEnd = nil, -- ("won" | "wiped")
	onDev = nil, -- (player, lệnh)
	onSwap = nil, -- (player)
	onSwing = nil, -- ban ngày vừa vung hay bắn: (player, { x, y, z, lx, lz, reach, dot, kind }, now). server/KhamPha dùng để đập thùng, quặng, ấn, tường giả
	selfCharm = nil, -- (player) -> bool: còn bùa tự hồi sinh thì xài luôn 1 cái (server/DoDung)
	onJoin = nil, onLeave = nil, -- (player)
	spawnAt = nil, -- (player) -> CFrame?
	beforePlayers = nil, -- tạo remote của các phần khác, trước khi nhận người chơi
}
local KINDS = { light = true, heavy = true, finish = true, dodge = true, heal = true, shot = true, skill = true, ult = true }
L.HEROES = require(Shared.NhanVat).TABLE
local Weapons = Shared:FindFirstChild("Weapons")
if Weapons then
	L.WEAPONS = require(Weapons)
end

-- [player] = { f, root, hum, restY, lag, tokens, tokenAt, deadAt, ready = nhân vật dựng xong, seen = lần cuối còn nhân vật,
--   downs = số lần gục trong trận, down = bảng DownLogic khi đang chờ cứu, selfAt = lúc tự dậy, selfUsed = đêm nay đã tự dậy }
local fighters = {}
local away = {} -- [UserId] = { f?, down?, downs, selfUsed } của người vừa rời. Đêm xuống hoặc sang trận mới thì xóa
local LOADING = 15 -- chờ nhân vật nạp lại tối đa chừng này giây, quá thì coi như không còn đứng
local TICK = 0.2 -- nhịp đếm giờ chờ cứu và gửi thanh cứu
local BURN_TICK = 0.5 -- nhịp trừ máu khi đứng trong lửa của boss
local strikes = {}
local nearBody
local boss, state, stateAt = nil, "wait", 0 -- wait | roam (farm ban ngày) | dusk (sắp tối, ngừng mọi đòn) | fight | won | wiped
local origin, bossMark, playerMark
local evAction, evEvent, evBeat
local rng = Random.new()
Fight.rand = function()
	return rng:NextNumber()
end

local function clock(): number
	return workspace:GetServerTimeNow()
end
Fight.clock = clock

-- ===== bảng thử: server hỏi từng người, thuộc tính Dev chỉ để máy họ hiện nút =====
local devs = {} -- [player] = true
local function findDev(p: Player)
	local rank, byGroup = nil, game.CreatorType == Enum.CreatorType.Group
	if byGroup and game.CreatorId > 0 and not RunService:IsStudio() then
		for _ = 1, 3 do -- hỏi web, có lúc hỏng
			local ok, r = pcall(function()
				return p:GetRankInGroup(game.CreatorId)
			end)
			if ok then
				rank = r
				break
			end
			task.wait(3)
		end
	end
	if p.Parent and DoKho.dev(RunService:IsStudio(), byGroup, game.CreatorId, p.UserId, rank) then
		devs[p] = true
		p:SetAttribute("Dev", true)
	end
end

function Fight.canDev(p: Player): boolean
	return Fight.DEV and devs[p] == true
end

local function mark(name: string, fallback: Vector3): CFrame
	local san = workspace:FindFirstChild("SanDau")
	local p = san and san:FindFirstChild(name, true)
	return p and p:IsA("BasePart") and p.CFrame or CFrame.new(fallback)
end

local function toAll(...)
	evEvent:FireAllClients(...)
end

function Fight.toAll(...)
	evEvent:FireAllClients(...)
end
function Fight.to(p: Player, ...)
	evEvent:FireClient(p, ...)
end

local function sync(p: Player, d, extra)
	local f = d.f
	local msg = extra or {}
	msg.hp, msg.stamina, msg.flasks, msg.stunUntil, msg.dead = f.hp, f.stamina, f.flasks, f.stunUntil, f.dead
	if f.mods.hero then
		msg.nv = { skillAt = f.skillAt, ult = f.ult, mask = f.mask, seal = f.seal, focus = f.focus, ambush = f.ambush, shield = f.shield, haste = d.rain == true, firm = f.firm, regen = f.regen }
	end
	if d.note then -- "down" | "died": báo đúng 1 lần, kèm tin kế tiếp
		msg[d.note], d.note = true, nil
	end
	evEvent:FireClient(p, "me", msg)
	p:SetAttribute("Mau", f.hp)
	p:SetAttribute("MauMax", f.hpMax)
	p:SetAttribute("Guc", f.dead)
	p:SetAttribute("ChoCuu", d.down ~= nil)
	if not d.down then
		p:SetAttribute("CuuDiem", 0)
		p:SetAttribute("CuuHet", 0)
	end
end

-- đồ dùng đang có tác dụng: thuộc tính Dung_<món> = lúc hết, máy ai cũng thấy (hào quang, đồng hồ)
local function showBuffs(p: Player, d)
	for _, id in Dung.BUFFS do
		p:SetAttribute("Dung_" .. id, d.dung and d.dung[id] or nil)
	end
end

-- hồi sinh / vào trận: người mới tinh theo chỉ số đang có
local function renew(p: Player, d)
	d.f = L.new(clock(), d.mods, d.f)
	d.deadAt, d.dodgeX, d.down, d.selfAt, d.note, d.wantRun, d.dung = nil, nil, nil, nil, nil, false, nil
	showBuffs(p, d)
	sync(p, d, { reset = true, mods = d.mods })
end

-- ===== gục và cứu (docs/hop-dong-buoc-3.md) =====
local function hasBody(d): boolean
	return d.root ~= nil and d.root.Parent ~= nil and d.ready == true and d.hum.Health > 0
end

-- còn ai đứng không? Người đang nạp lại nhân vật vẫn tính là đứng, trừ khi nạp quá lâu
local function anyUp(now: number): boolean
	for _, d in fighters do
		if not d.f.dead and (d.root and d.root.Parent or now - d.seen < LOADING) then
			return true
		end
	end
	return false
end

-- thanh cứu và mốc hết giờ: chỉ gửi khi đổi thật
local function showDown(p: Player, d, now: number, fog: boolean)
	p:SetAttribute("CuuDiem", math.floor(D.frac(d.down) * 100 + 0.5) / 100)
	local till = d.down.left and now + math.max(0, d.down.left) / (fog and D.FOG_MULT or 1) or 0
	if math.abs(till - (p:GetAttribute("CuuHet") or 0)) > 0.3 then
		p:SetAttribute("CuuHet", till)
	end
end

local function fogAt(d): boolean
	return Fight.inFog ~= nil and d.root ~= nil and Fight.inFog(d.root.Position.X, d.root.Position.Z)
end

-- chết hẳn (chỉ có ban ngày): Run lo tụt cấp, rơi Đốm Sáng và giờ dậy. Gọi xong phải sync
local function kill(p: Player, d)
	d.down = nil
	if Fight.onDeath and d.root then
		Fight.onDeath(p, d.root.Position)
	end
	d.note = "died"
end

-- ban ngày không còn ai đứng: người đang chờ cứu chết hẳn theo
local function sweep(now: number)
	if state ~= "roam" or anyUp(now) then
		return
	end
	for p, d in fighters do
		if d.down and not d.selfAt then -- đang chờ bùa tự hồi sinh thì khoan
			kill(p, d)
			sync(p, d)
		end
	end
end

-- mọi đường hết máu đều qua đây (d.f.dead đã bật). gone: mất luôn nhân vật (Reset, rơi khỏi map). Gọi xong phải sync
local function die(p: Player, d, now: number, gone: boolean?)
	d.deadAt = now
	p:SetAttribute("Do", false)
	if Fight.auto or (state ~= "roam" and state ~= "fight") then
		return
	end
	local day = state == "roam"
	if day and (gone or not anyUp(now)) and not (not gone and next(fighters, (next(fighters))) == nil and Fight.selfCharm and Fight.selfCharm(p)) then
		kill(p, d)
	else
		d.downs += 1
		d.down = D.new(d.downs, now, day)
		if d.f.mods.luat == "cucdo" then
			d.down.need *= Luat.KINDS.cucdo.cuu
		end
		d.note = "down"
		d.selfAt = day and not anyUp(now) and now + D.SELF_WAKE or nil -- một mình mà còn nằm chờ được là nhờ bùa tự hồi sinh
		showDown(p, d, now, day and fogAt(d))
	end
	sweep(now)
end

-- by = 0: tự dậy
local function wakeUp(p: Player, d, now: number, by: number)
	d.down, d.deadAt, d.selfAt, d.dodgeX, d.note, d.wantRun = nil, nil, nil, nil, nil, false
	L.wake(d.f, now, D.WAKE_HP, D.WAKE_INVULN)
	sync(p, d, { wake = true })
	toAll("rescue", { userId = p.UserId, by = by, done = true })
end

-- ban đêm chỉ còn một mình: mỗi đêm 1 lần tự dậy. true = đang chờ tự dậy, chưa tính là thua
local function waitSelf(now: number): boolean
	if Fight.auto then
		return false
	end
	for p, d in fighters do
		if d.selfAt then
			if now >= d.selfAt and hasBody(d) then
				wakeUp(p, d, now, 0)
			elseif now > d.selfAt + LOADING then
				d.selfAt = nil -- nhân vật không nạp lại được
				return false
			end
			return true
		end
	end
	local p, d = next(fighters)
	if not d or next(fighters, p) or not d.down or d.selfUsed and not (Fight.selfCharm and Fight.selfCharm(p :: Player)) then
		return false
	end
	d.selfUsed, d.selfAt = true, now + D.SELF_WAKE
	return true
end

-- đếm giờ chờ cứu, gửi thanh cứu
local function tickDowns(now: number)
	for p, d in fighters do
		if d.root and d.root.Parent then
			d.seen = now
		end
		if d.down and d.selfAt and state == "roam" then -- bùa tự hồi sinh. Ban đêm thì waitSelf lo
			if now >= d.selfAt and hasBody(d) then
				wakeUp(p, d, now, 0)
			elseif now > d.selfAt + LOADING then
				d.selfAt = nil
			end
		elseif d.down and (state == "roam" or state == "fight") then
			local fog = state == "roam" and fogAt(d)
			if D.step(d.down, now, fog) then
				kill(p, d)
				sync(p, d)
			elseif D.frac(d.down) >= 1 and hasBody(d) then
				wakeUp(p, d, now, 0) -- đủ điểm từ lúc nhân vật còn đang nạp
			else
				showDown(p, d, now, fog)
			end
		end
	end
	sweep(now) -- người đang đứng vừa rời game
end

-- đêm xuống / trận mới: ai cũng về 0 lần gục. Người đang mất nhân vật thì nạp xong là đứng dậy bình thường
local function cleanSlate()
	local now = clock()
	table.clear(away)
	for p, d in fighters do
		d.downs, d.selfUsed, d.back = 0, false, nil
		if not (d.root and d.root.Parent and d.hum.Health > 0) then
			d.root, d.seen = nil, now
			renew(p, d)
		end
	end
end

function Fight.clearDowns(p: Player)
	if fighters[p] then
		fighters[p].downs = 0
	end
end

function Fight.count(): number
	local n = 0
	for _ in fighters do
		n += 1
	end
	return n
end

function Fight.hasBody(p: Player): boolean
	return fighters[p] ~= nil and hasBody(fighters[p])
end

function Fight.stage(): string -- wait | roam | dusk | fight | won | wiped
	return state
end

function Fight.idle(): boolean
	return state == "wait"
end

local function place(p: Player, d, i: number)
	if d.root and d.root.Parent then
		ChongHack.place(p, playerMark * CFrame.new((i - 1) * 5, 3.2, 0))
	end
end

local function living()
	local out = {}
	for _, z in Phep.decoys(clock()) do
		table.insert(out, { x = z.x - origin.X, z = z.z - origin.Z, decoy = true })
	end
	for _, d in fighters do
		if d.root and d.root.Parent and not d.f.dead and d.root.Position == d.root.Position then -- NaN thì bỏ
			local pos = d.root.Position
			table.insert(out, { x = pos.X - origin.X, z = pos.Z - origin.Z })
		end
	end
	return out
end

-- có người vào / rời giữa trận: máu boss đổi theo số người, giữ nguyên phần trăm
local function rescale()
	if not boss or state ~= "fight" or boss.state == "dead" then
		return
	end
	local n = 0
	for _, d in fighters do
		n += d.root and 1 or 0
	end
	local mult = boss.cfg.HP_MULT
	n = math.clamp(n, 1, #mult)
	local k = mult[n] / mult[math.clamp(boss.team, 1, #mult)]
	if k ~= 1 then
		BL.scale(boss, k)
		boss.team = n
		toAll("bossMax", boss.maxHp)
	end
end

-- bossId: tên trong BossConfig.LIST, không truyền thì Kẻ Gác Chuông
-- te: đội đã dâng Vật Tế, boss trâu và đau hơn
function Fight.start(hpMult: number?, bossId: string?, te: boolean?)
	local n, now = 0, clock()
	if not Fight.auto then
		cleanSlate()
	end
	for p, d in fighters do
		if d.root and d.root.Parent then
			n += 1
			renew(p, d)
			place(p, d, n)
		end
	end
	if n == 0 and (Fight.auto or not next(fighters)) then
		state = "wait"
		return
	end
	Phep.clear()
	n = math.max(1, n) -- cả đội đang nạp lại nhân vật: boss vẫn ra, đứng chờ
	table.clear(strikes)
	local m = bossMark.Position - origin
	local cfg = DoKho.boss(B.get(bossId or Fight.auto and Fight.autoBoss or nil), Fight.bac, n)
	boss = BL.new(m.X, m.Z, math.pi, n, now, te and CoQuan.offered(cfg, n) or cfg)
	boss.team = n
	BL.scale(boss, (hpMult or 1) * DoKho.at(Fight.bac).bossMau * (te and CoQuan.TE.mau or 1))
	workspace:SetAttribute("CoBoss", true)
	KhoHinh.can(boss.cfg.id)
	state, stateAt = "fight", now
	toAll("fight", { maxHp = boss.maxHp, boss = boss.cfg.id })
end

local function setState(s: string)
	state, stateAt = s, clock()
	Phep.clear()
	if boss then
		BL.calm(boss) -- cả đội gục lúc boss đang biến mất hay tách hình: hiện lại một mình, tắt lửa
	end
	toAll(s)
	for p, d in fighters do
		if d.down and s == "won" and hasBody(d) then
			wakeUp(p, d, stateAt, 0) -- thắng rồi thì ai cũng đứng dậy
		elseif d.down then
			d.down = nil -- hết trận: thôi chờ cứu, sang trận mới mới dậy
			sync(p, d)
		end
	end
	if Fight.onEnd and (s == "won" or s == "wiped") then
		task.defer(Fight.onEnd, s)
	end
end

-- ban ngày: không có boss, đánh quái tự do
function Fight.roam()
	boss = nil
	Phep.clear()
	table.clear(strikes)
	state, stateAt = "roam", clock()
	workspace:SetAttribute("CoBoss", false)
	cleanSlate()
	toAll("roam")
end

-- màn hình đang tối dần để sang đêm: không ai mất máu, giờ chờ cứu đứng yên
function Fight.dusk()
	Phep.clear()
	table.clear(strikes)
	state, stateAt = "dusk", clock()
end

function Fight.revive(p: Player, cf: CFrame?)
	local d = fighters[p]
	if d and d.root and d.root.Parent then
		renew(p, d)
		if cf then
			ChongHack.place(p, cf * CFrame.new(0, 3.2, 0))
		end
	end
end

local function bossEvents(list)
	for _, e in list do
		if e.type == "strike" then
			local s = table.clone(e)
			s.cfg = boss.cfg.ATTACKS[e.name]
			local b, keo = boss, s.cfg.keo -- móc trúng thì lôi lại gần
			table.insert(strikes, { s = s, damage = BL.damageOf(boss, e), done = {}, prev = {}, onHit = keo and function(p)
				if Fight.onKeo then
					Fight.onKeo(p, { x = b.x + origin.X, z = b.z + origin.Z }, -keo)
				end
			end or nil })
		elseif e.type == "bossDead" then
			table.clear(strikes)
			setState("won")
		end
		toAll("boss", e)
	end
end

-- cách tâm một hình của boss (không nói thì hình thật). Tầm vũ khí đo với thân dày B.RADIUS nên boss to hơn thì trừ bớt phần dư
local function flatDist(d, o: any?): number
	local pos, k = d.root.Position, o or boss
	return math.sqrt((pos.X - origin.X - k.x) ^ 2 + (pos.Z - origin.Z - k.z) ^ 2) - (boss.cfg.RADIUS - B.RADIUS)
end

local GUARD_TURN = 0.4 -- vừa giơ đỡ chừng này giây thì tính cả hướng máy người chơi đang xoay tới
local function facing(d, x: number, z: number, need: number, dir: Vector3?): boolean -- x, z thế giới
	local pos, look = d.root.Position, dir or d.root.CFrame.LookVector
	local dx, dz = x - pos.X, z - pos.Z
	local m = math.sqrt(dx * dx + dz * dz)
	local lm = math.sqrt(look.X * look.X + look.Z * look.Z)
	return m < 0.5 or lm < 0.01 or (dx * look.X + dz * look.Z) / (m * lm) >= need
end

-- tới thân gần nhất của boss
function nearBody(d): number
	local best = math.huge
	for _, k in BL.bodies(boss) do
		best = math.min(best, flatDist(d, k))
	end
	return best
end

-- ===== cho PhepNhanVat =====
-- mọi địch đang đánh được, toạ độ thế giới
function Fight.foes(): { any }
	if boss and state == "fight" then
		local out = {}
		if boss.state ~= "dead" then
			for _, k in BL.bodies(boss) do
				table.insert(out, { x = k.x + origin.X, y = origin.Y, z = k.z + origin.Z, radius = boss.cfg.RADIUS, ref = k, boss = true })
			end
		end
		return out
	end
	return state == "roam" and Fight.mobs and Fight.mobs.foes() or {}
end

-- chỉ cần đếm địch quanh người khi có Tiên Phong
function Fight.foesNear(allies): { any }
	for _, m in allies do
		if m.f.mods.hero == "TienPhong" then
			return Fight.foes()
		end
	end
	return {}
end

function Fight.allies(): { any }
	local out = {}
	for p, d in fighters do
		if d.root and d.root.Parent and not d.f.dead and d.f.mods.hero then
			local pos = d.root.Position
			table.insert(out, { key = p, f = d.f, x = pos.X, y = pos.Y - d.restY, z = pos.Z })
		end
	end
	return out
end

function Fight.fighter(p: Player)
	return fighters[p]
end

function Fight.sync(p: Player)
	if fighters[p] then
		sync(p, fighters[p])
	end
end

function Fight.see(x: number, y: number, z: number, foe): boolean
	return foe.boss == true or Fight.mobs.see(x, y, z, foe.x, foe.y, foe.z)
end

-- trừ máu một thân của boss: tính điểm yếu, tích trạng thái, báo cho cả đội. ch = { chat, diem, dmg }
local function hitBoss(p: Player, o, damage: number, poise: number, kind: string, now: number, ch)
	local id, chat = boss.cfg.id, ch.chat
	local b = boss
	local chiu = BL.chiu(b, o) -- chém vào bóng của Chúa Nai thì ăn ít hơn
	local dealt = math.floor(damage * chiu * Chat.mult(id, chat) * Chat.extra(o.chat, now) + 0.5)
	bossEvents(BL.hurt(b, dealt, poise * chiu, now, o))
	toAll("bossHit", { userId = p.UserId, dealt = dealt, kind = kind, by = o.id, yeu = Chat.sign(id, chat), chat = chat })
	if ch.diem and dealt > 0 and Chat.NO[chat] and boss == b and state == "fight" and b.state ~= "dead" and not o.fallen then
		o.chat = o.chat or Chat.new()
		local no, n = Chat.add(o.chat, id, "boss", chat, ch.diem, now, p, ch.dmg)
		if no then
			toAll("chat", { chat = no, dealt = n, by = o.id })
			if n > 0 then
				bossEvents(BL.hurt(b, n, 0, now, o))
			end
		end
	end
end

-- độc trên người boss. Đang biến mất hay tách hình thì hoãn, không thì số bay ra chỉ đúng hình thật
local function poison(now: number)
	if boss.state == "dead" or boss.state == "hidden" or boss.clones and boss.cfg.SPLIT then
		return
	end
	for _, o in BL.bodies(boss) do
		if o.chat and o.chat.doc and state == "fight" then
			local n, by = Chat.tick(o.chat, now)
			if n > 0 then
				bossEvents(BL.hurt(boss, n, 0, now, o, true))
				toAll("bossHit", { userId = by.UserId, dealt = n, kind = "tick", by = o.id, chat = "doc" })
			end
		end
	end
end

-- chất của đòn: đang bôi mỡ thì theo lọ mỡ, không thì theo món đang cầm. Điểm tích theo đòn dài hay ngắn
function Fight.chatOf(d, a, now: number)
	local _, mo = Dung.grease(d.dung, now)
	return { chat = mo or a.chat, diem = Chat.points(a.freeAt - a.startAt, a.kit and a.kit.tich, Fight.count()), dmg = d.f.mods.dmg }
end

-- h = { foe, damage, poise, kind, slow, stun, chat, diem, dmg }. Trả về true (boss), bảng trúng (quái), nil (trượt)
function Fight.strikeFoe(p: Player, h, now: number): any
	local foe = h.foe
	if foe.boss then
		if not boss or state ~= "fight" or boss.state == "dead" or boss.state == "hidden" then
			return nil
		end
		if h.slow then
			boss.slowTill = math.max(boss.slowTill or 0, now + h.slow)
		end
		if foe.ref ~= boss and boss.cfg.SPLIT then
			if h.kind == "tick" or foe.ref.gone then
				return nil -- mưa tên, ấn cháy không tự vạch mặt hình giả
			end
			bossEvents(BL.shatter(boss, foe.ref.id, now))
			return true
		end
		if h.damage > 0 or h.poise > 0 then
			hitBoss(p, foe.ref, h.damage, h.poise, h.kind, now, h)
		end
		return true
	end
	local d = fighters[p]
	local from = d and d.root and d.root.Position or Vector3.new(foe.x, foe.y, foe.z)
	return Fight.mobs.strike(p, foe.ref, h, now, from.X, from.Z)
end

function Fight.setCharge(n: number)
	for p, d in fighters do
		d.f.ult, d.f.skillAt = n, 0
		sync(p, d)
	end
end

-- ở sảnh: chiêu cuối luôn đầy để thử với người rơm
function Fight.topUp()
	local now = clock()
	for p, d in fighters do
		if d.f.mods.hero and d.f.ult < 100 and not (d.f.act and now < d.f.act.freeAt) then
			d.f.ult = 100
			sync(p, d)
		end
	end
end

function Fight.act(p: Player, kind: string, t: number, yaw: any)
	local d = fighters[p]
	if not d or not d.root or state == "wait" then
		return
	end
	if kind == "finish" then
		if not boss or boss.state ~= "stagger" or boss.finished or nearBody(d) > C.RANGE.finish + 2 then
			kind = "light"
		end
	end
	local act, why = L.start(d.f, kind, t)
	if not act then
		sync(p, d, { rejected = kind, why = why })
		return
	end
	-- hướng đánh do máy người chơi gửi: nhắm vào đâu là quyền của họ, tầm đánh vẫn đo ở server
	if type(yaw) == "number" and yaw == yaw and math.abs(yaw) < 10 then
		act.look = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
	end
	if kind ~= "dodge" and kind ~= "heal" then
		Fight.unveil(p)
	end
	d.wantRun = false -- máy người chơi cũng thôi chạy khi ra đòn, muốn chạy tiếp thì gửi lại
	act.kit, act.hero, act.chat = L.kit(d.f), d.f.mods.hero, d.f.mods.chat -- đổi vũ khí, đổi nhân vật giữa lúc vung thì đòn này vẫn theo cái cũ
	p:SetAttribute("Do", false)
	if kind == "dodge" then
		d.dodgeX, d.dodgeZ = d.root.Position.X, d.root.Position.Z
	end
	if kind == "finish" then
		boss.finished = true
		boss.untilT = math.max(boss.untilT, act.freeAt)
	end
	for other in fighters do
		if other ~= p then
			evEvent:FireClient(other, "act", { userId = p.UserId, kind = kind, step = act.step, startAt = act.startAt, hitAt = act.hitAt, freeAt = act.freeAt })
		end
	end
end

function Fight.guard(p: Player, down: boolean, t: number, yaw: any)
	local d = fighters[p]
	if not d then
		return
	end
	if down then
		local ok, why = L.guardDown(d.f, t)
		if not ok then
			sync(p, d, { rejected = "guard", why = why })
			return
		end
		-- máy người chơi đang xoay về đâu: chờ nhân vật xoay tới server thì trễ mất, đỡ đúng nhịp mà vẫn ăn đòn vào lưng
		local fine = type(yaw) == "number" and yaw == yaw and math.abs(yaw) < 10
		d.guardLook = fine and Vector3.new(-math.sin(yaw), 0, -math.cos(yaw)) or nil
	else
		L.guardUp(d.f, t)
	end
	p:SetAttribute("Do", down)
end

local function onAction(p: Player, name: any, a: any, t: any, yaw: any)
	local d = fighters[p]
	if not d then
		return
	end
	local now = clock()
	d.tokens = math.min(C.ACTIONS_PER_SEC, d.tokens + (now - d.tokenAt) * C.ACTIONS_PER_SEC)
	d.tokenAt = now
	d.lateRaw = type(t) == "number" and now - t or 0 -- bấm xong bao lâu thì tới server
	if d.tokens < 1 then
		return
	end
	d.tokens -= 1
	if name == "act" and type(a) == "string" and KINDS[a] then
		Fight.act(p, a, L.clampTime(t, now), yaw)
	elseif name == "guard" and type(a) == "boolean" then
		Fight.guard(p, a, L.clampTime(t, now), yaw)
	elseif name == "sprint" and type(a) == "boolean" then
		d.wantRun = a
		L.setSprint(d.f, a, L.clampTime(t, now))
	elseif name == "swap" then
		if Fight.onSwap and not d.f.dead and not L.block(d.f, "guard", now) then
			Fight.onSwap(p)
		end
	elseif (name == "toboss" or name == "again") and Fight.onDev and Fight.canDev(p) then
		Fight.onDev(p, name)
	elseif name == "again" and Fight.auto and (state ~= "fight" or Fight.canDev(p)) then
		if now - stateAt > 1 then
			Fight.start()
		end
	elseif name == "lag" and Fight.canDev(p) and type(a) == "number" and a == a then
		d.lag = math.clamp(a, 0, 0.4)
	end
end

-- đang nhảy? đo từ mặt đất ngay dưới chân (map có gò cao thấp)
local down = RaycastParams.new()
down.FilterType = Enum.RaycastFilterType.Exclude
local function offGround(d): boolean
	local pos = d.root.Position
	down.FilterDescendantsInstances = { d.root.Parent }
	return workspace:Raycast(pos, Vector3.new(0, -(d.restY + 1.2), 0), down) == nil
end

-- đòn của quái. rec = { s, test, damage, world = true, onParry }
function Fight.addStrike(rec)
	rec.done, rec.prev = {}, {}
	table.insert(strikes, rec)
end

local function resolveStrikes(now: number)
	for i = #strikes, 1, -1 do
		local rec = strikes[i]
		local s, waiting = rec.s, false
		local ox, oz = rec.world and 0 or origin.X, rec.world and 0 or origin.Z
		local test = rec.test or BL.testStrike
		for p, d in fighters do
			if not rec.done[p] and d.root and d.root.Parent and not d.f.dead then
				-- lùi theo độ trễ: chờ nút né / đỡ bấm đúng lúc trên máy người chơi kịp tới server
				local evalT = now - L.grace(p:GetNetworkPing() + d.lag)
				local pos = d.root.Position
				local air
				if rec.world then
					air = s.cfg ~= nil and s.cfg.shape == "ring" and offGround(d) -- chỉ sóng đất mới nhảy qua được
				else
					air = pos.Y - origin.Y > d.restY + 1.2
				end
				local far = s.y ~= nil and math.abs(pos.Y - d.restY - s.y) > 7 -- khác tầng cao thấp thì không trúng
				local rolling = d.dodgeX and evalT >= d.f.dodgeAt and evalT <= d.f.dodgeAt + C.DODGE.iframe
				local r, t = test(s, evalT, pos.X - ox, pos.Z - oz, air, rec.prev[p], rolling and d.dodgeX - ox or nil, rolling and d.dodgeZ - oz or nil)
				rec.prev[p] = evalT
				if rolling then
					t = math.max(t, d.f.dodgeAt)
				end
				if r == "hit" and far then
					r = s.cfg and s.cfg.speed and "wait" or "miss"
				end
				if r == "wait" then
					waiting = true
				else
					rec.done[p] = true
					if r == "hit" then
						local front = s.cfg ~= nil and s.cfg.anyDir == true or facing(d, s.x + ox, s.z + oz, 0.1)
							or d.guardLook ~= nil and t - d.f.guardAt <= GUARD_TURN and facing(d, s.x + ox, s.z + oz, 0.1, d.guardLook)
						local res, dealt = L.takeHit(d.f, rec.damage, t, front)
						d.hitAt = now
						if res == "parry" then
							L.charge(d.f, "parry")
							if rec.onParry then
								rec.onParry(p, now)
							elseif boss and not rec.world then
								bossEvents(BL.hurt(boss, 0, C.PARRY_POISE, now))
							end
						end
						if res == "dead" then
							die(p, d, now)
						elseif res == "hit" or res == "guardbreak" then
							p:SetAttribute("Do", false)
						end
						if rec.onHit and dealt > 0 then
							rec.onHit(p, now)
						end
						sync(p, d, { result = res, dealt = dealt })
						toAll("hurt", { userId = p.UserId, result = res, dealt = dealt })
						Fight.lastResult = { sx = s.x + ox, sz = s.z + oz, look = d.root.CFrame.LookVector, at = d.root.Position, player = p, result = res, attack = s.name, dealt = dealt, lateRaw = d.lateRaw, facing = front, guardAgo = t - d.f.guardAt, waited = now - t, hitch = evalT - t }
					end
				end
			end
		end
		if not waiting or now - s.t > 3 then
			table.remove(strikes, i)
		end
	end
end

-- ===== đồ dùng (server/DoDung) =====
local tonic = 0
-- bật tác dụng của món vừa dùng. Món ném (bom, dao) thì DoDung tự lo
function Fight.buff(p: Player, id: string)
	local d, now, k = fighters[p], clock(), Dung.KINDS[id]
	if not d or not k then
		return
	end
	d.dung = d.dung or {}
	for _, old in k.chat and Dung.MO or {} do
		d.dung[old] = nil
	end
	if k.secs then
		d.dung[id] = now + k.secs
	end
	if id == "theluc" then
		L.settle(d.f, now)
		d.f.stamina, d.f.restUntil = C.STAMINA, now
	elseif id == "bui" then
		d.f.ult = math.min(100, d.f.ult + k.ult)
	end
	showBuffs(p, d)
	sync(p, d)
end

-- đi chậm lại tới lúc till (sụp hố lá)
function Fight.cham(p: Player, till: number)
	local d = fighters[p]
	if d then
		d.chamTill = math.max(d.chamTill or 0, till)
		p:SetAttribute("Cham", d.chamTill)
	end
end

-- ra đòn thì hết kẹo lặng
function Fight.unveil(p: Player)
	local d = fighters[p]
	if d and d.dung and d.dung.keo then
		d.dung.keo = nil
		showBuffs(p, d)
	end
end

-- Dây Buộc Đôi: người vừa uống bình chia máu cho đồng đội đứng gần
local function share(p: Player, d)
	local k = Luat.KINDS.daydoi
	for q, e in d.f.mods.luat == "daydoi" and d.root and fighters or {} do
		if q ~= p and e.root and e.root.Parent and not e.f.dead and e.f.hp < e.f.hpMax and (e.root.Position - d.root.Position).Magnitude <= k.tam then
			e.f.hp = math.min(e.f.hpMax, e.f.hp + e.f.hpMax * k.chia)
			sync(q, e, { healed = true })
		end
	end
end

-- thuốc thể lực: rót thêm từ từ
local function tonics(now: number)
	for p, d in fighters do
		local till = d.dung and d.dung.theluc
		if till and now < till and not d.f.dead then
			L.settle(d.f, now)
			if d.f.stamina < C.STAMINA then
				d.f.stamina = math.min(C.STAMINA, d.f.stamina + Dung.KINDS.theluc.regen * 0.5)
				sync(p, d)
			end
		end
	end
end

-- đang có mỡ bôi vũ khí thì đòn đánh thường mạnh thêm
local function greased(d, now: number): number
	return (Dung.grease(d.dung, now))
end

local function swung(p: Player, d, a, reach: number, dot: number, now: number)
	if Fight.onSwing and state == "roam" and d.root and d.root.Parent then
		local pos, look = d.root.Position, a.look or d.root.CFrame.LookVector
		Fight.onSwing(p, { x = pos.X, y = pos.Y - d.restY, z = pos.Z, lx = look.X, lz = look.Z, reach = reach, dot = dot, kind = a.kind }, now)
	end
end

-- lửa của boss: không né, không đỡ được, đi ra là hết
local function burn(now: number)
	for p, d in fighters do
		if d.root and d.root.Parent and not d.f.dead and now >= d.f.invulnUntil then
			local pos = d.root.Position
			local frac = BL.burning(boss, pos.X - origin.X, pos.Z - origin.Z, now)
			if frac > 0 then
				local n = math.max(1, math.floor(d.f.hpMax * frac * BURN_TICK + 0.5))
				if L.drain(d.f, n) then
					die(p, d, now)
				end
				sync(p, d, { drain = "lua", dealt = n })
			end
		end
	end
end

-- cú vung của p có chạm đồng đội đang nằm không. Người đứng không bao giờ bị tính
local function rescue(p: Player, d, a, kit, dot: number, now: number)
	local pos = d.root.Position
	for q, e in fighters do
		if q ~= p and e.down and e.root and e.root.Parent then
			local at = e.root.Position
			local dx, dz = at.X - pos.X, at.Z - pos.Z
			local high = math.abs((at.Y - e.restY) - (pos.Y - d.restY))
			local reach = D.reach(kit.range[a.kind] or C.RANGE[a.kind])
			if dx * dx + dz * dz <= reach * reach and high <= D.HIGH and facing(d, at.X, at.Z, dot, a.look) then
				if D.hit(e.down, a.kind, now) and hasBody(e) then
					L.charge(d.f, "rescue")
					wakeUp(q, e, now, p.UserId)
				else
					toAll("rescue", { userId = q.UserId, by = p.UserId, done = false })
				end
			end
		end
	end
end

local function resolveAttacks(now: number)
	for p, d in fighters do
		local a = d.f.act
		local kit = a and a.kit or L.kit(d.f)
		if L.tickHeal(d.f, now) then
			sync(p, d, { healed = true })
			share(p, d)
		elseif a and (a.kind == "skill" or a.kind == "ult" or a.kind == "shot") then
			if not a.done and now >= a.hitAt and d.root and d.root.Parent then
				a.done = true
				if a.kind == "shot" then
					a.damage *= greased(d, now)
				end
				if a.kind ~= "ult" then
					swung(p, d, a, a.kind == "shot" and 60 or 11, a.kind == "shot" and 0.995 or 0.2, now)
				end
				if state == "roam" or state == "fight" then
					Phep[a.kind == "shot" and "shoot" or "cast"](p, d, a, now)
				end
			end
		elseif a and a.move.damage and not a.done and now >= a.hitAt then
			a.done = true
			local dot = kit.dot and kit.dot[a.kind] or C.FACING_DOT
			if boss and state == "fight" and boss.state ~= "dead" and d.root and d.root.Parent then
				-- đang tách hình: trúng hình gần nhất trong tầm vung
				local o, gap = nil, (kit.range[a.kind] or C.RANGE[a.kind]) + 0.5
				for _, k in BL.bodies(boss) do
					local far = flatDist(d, k)
					if far <= gap and facing(d, k.x + origin.X, k.z + origin.Z, dot, a.look) then
						o, gap = k, far
					end
				end
				if o and (o == boss or not boss.cfg.SPLIT) then
					local dealt = math.floor(a.damage * L.power(d.f, now) * greased(d, now) + 0.5)
					L.charge(d.f, a.kind)
					hitBoss(p, o, dealt, a.poise, a.kind, now, Fight.chatOf(d, a, now))
					sync(p, d)
				elseif o then
					bossEvents(BL.shatter(boss, o.id, now))
				end
				local bx, bz = BL.bell(boss, now)
				if bx and state == "fight" then
					local pos = d.root.Position
					local reach = (kit.range[a.kind] or C.RANGE[a.kind]) - B.RADIUS + 0.5 + boss.cfg.CHUONG.r
					if math.sqrt((pos.X - origin.X - bx) ^ 2 + (pos.Z - origin.Z - bz) ^ 2) <= reach and facing(d, bx + origin.X, bz + origin.Z, dot, a.look) then
						local list = BL.ringBell(boss, now)
						list[1].x, list[1].z = bx, bz
						bossEvents(list)
					end
				end
			elseif state == "roam" and Fight.mobs and d.root and d.root.Parent then
				-- tầm của vũ khí đo tới tâm boss (thân dày 3,5), với quái thì tính từ mép thân
				local pos, look = d.root.Position, a.look or d.root.CFrame.LookVector
				local reach = (kit.range[a.kind] or C.RANGE.light) - B.RADIUS
				swung(p, d, a, reach + 0.5, dot, now)
				local was = d.f.ambush
				local dealt = math.floor(a.damage * L.power(d.f, now) * greased(d, now) + 0.5)
				local hits = Fight.mobs.hit(p, pos.X, pos.Y - d.restY, pos.Z, look.X, look.Z, reach + 0.5, dot, dealt, a.poise, now, kit.targets[a.kind] or 1, Fight.chatOf(d, a, now))
				if #hits == 0 then
					d.f.ambush = was -- vung hụt thì đòn mạnh vẫn còn
				else
					L.charge(d.f, a.kind)
					sync(p, d)
					toAll("mobHit", { userId = p.UserId, kind = a.kind, hits = hits })
				end
			end
			if (state == "roam" or state == "fight") and d.root and d.root.Parent then
				rescue(p, d, a, kit, dot, now)
			end
		end
	end
end

-- hình giả gửi kèm nhịp boss: { x, z, yaw, x, z, yaw }. Hình đã vỡ vẫn gửi cho đủ chỗ, client tự bỏ
local function figures()
	if not boss.clones then
		return nil
	end
	local out = {}
	for _, k in boss.clones do
		table.insert(out, k.x)
		table.insert(out, k.z)
		table.insert(out, k.yaw)
	end
	return out
end

local beat, slow, downBeat, burnBeat = 0, 0, 0, 0
local function step(dt: number)
	if Fight.paused then
		return
	end
	local now = clock()
	ChongHack.step()
	slow += dt
	if slow >= 0.25 then
		slow = 0
		for p, d in fighters do
			p:SetAttribute("GiaoTranh", Fight.inCombat(p))
			if d.root and d.root.Parent and d.root.Position.Y < origin.Y - 60 then -- lọt khỏi map
				local cf = Fight.spawnAt and Fight.spawnAt(p)
				if cf then
					d.root.AssemblyLinearVelocity = Vector3.zero
					ChongHack.place(p, cf * CFrame.new(0, 3.2, 0))
				else
					place(p, d, 1)
				end
			end
		end
	end
	if state == "wait" then
		if Fight.auto and next(fighters) and now - stateAt > 1 then
			Fight.start()
		end
		return
	end
	if state == "roam" then
		resolveStrikes(now)
		Phep.step(now)
	elseif state == "fight" then
		local alive = living()
		bossEvents(BL.step(boss, alive, now, math.min(dt, 0.1), Fight.rand))
		resolveStrikes(now)
		burnBeat += dt
		if burnBeat >= BURN_TICK then
			burnBeat = 0
			burn(now)
		end
		poison(now)
		Phep.step(now)
		local waiting = waitSelf(now)
		if not waiting and not anyUp(now) then
			setState("wiped")
		elseif Fight.auto then
			for p, d in fighters do
				if d.f.dead and d.deadAt and now - d.deadAt > C.RESPAWN + 5 then
					renew(p, d)
					place(p, d, 1)
				end
			end
		end
	elseif Fight.auto and state == "wiped" and now - stateAt > C.RESPAWN then
		Fight.start()
	elseif Fight.auto and state == "won" and now - stateAt > 12 then
		Fight.start()
	end
	resolveAttacks(now)
	tonic += dt
	if tonic >= 0.5 then
		tonic = 0
		tonics(now)
	end
	-- sau khi chấm đòn: cú đánh cứu trúng ngay lúc hết giờ thì vẫn kịp
	downBeat += dt
	if downBeat >= TICK then
		downBeat = 0
		tickDowns(now)
	end
	beat += dt
	if boss and beat >= 0.05 then
		beat = 0
		evBeat:FireAllClients(now, boss.x, boss.z, boss.yaw, boss.state, boss.hp, boss.poise, boss.finished == true, figures())
	end
end

local function giveWeapon(char: Model, id: string)
	local art, src = ReplicatedStorage.DoHoa, nil
	for _, name in { id, ArtNames.VU_KHI[1] } do
		for _, file in ArtNames.VU_KHI_FILE do
			local kit = art:FindFirstChild(file)
			src = src or (kit and kit:FindFirstChild(name))
		end
	end
	local hand = char:WaitForChild("RightHand", 10) or char:FindFirstChild("Right Arm")
	if not src or not hand then
		return
	end
	local old = char:FindFirstChild("VuKhi")
	if old then
		old:Destroy()
	end
	local w = src:Clone()
	w.Name = "VuKhi"
	w:SetAttribute("Ten", id) -- client chọn động tác theo vũ khí (DongTacLogic)
	local cam = w:FindFirstChild(ArtNames.CAM, true) or w:FindFirstChildWhichIsA("BasePart", true)
	if not cam then
		return
	end
	for _, x in w:GetDescendants() do
		if x:IsA("BasePart") then
			x.Anchored, x.CanCollide, x.CanQuery, x.CanTouch, x.Massless = false, false, false, false, true
			if x ~= cam then
				local j = Instance.new("WeldConstraint")
				j.Part0, j.Part1, j.Parent = cam, x, cam
			end
		end
	end
	local grip = Instance.new("Weld")
	grip.Part0, grip.Part1 = hand, cam
	grip.C0 = CFrame.new(0, -0.15, 0) * CFrame.Angles(math.rad(-90), 0, 0)
	grip.Parent = cam
	w.Parent = char
end

local function onCharacter(p: Player, char: Model)
	local hum = char:WaitForChild("Humanoid", 10)
	local root = char:WaitForChild("HumanoidRootPart", 10)
	if not hum or not root then
		return
	end
	hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
	local d = fighters[p]
	if not d then
		return
	end
	-- đang gục mà nạp lại nhân vật thì vẫn gục, không được đầy máu miễn phí
	local live = not Fight.auto and (state == "roam" or state == "fight")
	if live and d.root and d.root ~= root and not d.f.dead then -- mất nhân vật mà không qua hum.Died
		L.drain(d.f, math.huge)
		die(p, d, clock(), true)
	elseif d.down and state == "roam" then
		kill(p, d)
	end
	local keep = live and (d.f.dead or d.back == true)
	d.hum, d.root, d.ready, d.back = hum, root, false, nil
	if not keep then
		d.f = L.new(clock(), d.mods, d.f)
	end
	-- nhân vật chết kiểu Roblox (reset, rơi khỏi map) cũng tính là gục, không thì được hồi đầy máu miễn phí
	hum.Died:Connect(function()
		if fighters[p] ~= d or d.root ~= root then
			return
		end
		if not d.f.dead then
			L.drain(d.f, math.huge)
			die(p, d, clock(), true)
			sync(p, d, { drain = "reset" })
		elseif d.down and state == "roam" then -- đang chờ cứu mà mất nhân vật: chết hẳn
			kill(p, d)
			sync(p, d)
		end
	end)
	task.spawn(giveWeapon, char, d.mods.weapon)
	TrangPhuc.wear(char, d.mods.hero)
	TrangPhuc.watch(char, function()
		return d.mods.hero
	end)
	-- ngoại hình tải xong thì Roblox thay cả bàn tay: bàn tay cũ mất, vũ khí hàn vào đó rơi xuống đất
	char.ChildAdded:Connect(function(x)
		if x.Name == "RightHand" then
			task.defer(giveWeapon, char, d.mods.weapon)
		end
	end)
	task.wait(0.2)
	if fighters[p] ~= d or d.root ~= root then
		return
	end
	d.restY = hum.HipHeight + root.Size.Y / 2
	ChongHack.watch(p, d)
	local cf = Fight.spawnAt and Fight.spawnAt(p)
	if cf then
		ChongHack.place(p, cf * CFrame.new(0, 3.2, 0))
	else
		place(p, d, 1)
	end
	d.ready = true
	if keep or d.f.dead then
		local note = d.down and "down" or d.note
		d.note = nil
		sync(p, d, { reset = true, mods = d.mods })
		d.note = note
		sync(p, d) -- máu, bình thật và trạng thái gục
	else
		renew(p, d)
	end
	Phep.show(p)
	if boss and state ~= "wait" then
		rescale()
		evEvent:FireClient(p, "fight", { maxHp = boss.maxHp, boss = boss.cfg.id })
		if state == "fight" then -- vào giữa trận: thấy luôn hình giả và lửa đang có
			if boss.clones then
				evEvent:FireClient(p, "boss", BL.splitEvent(boss))
			end
			for _, z in boss.zones do
				evEvent:FireClient(p, "boss", z)
			end
		end
	end
end

-- rời game: nhớ máu, bình, số lần gục để vào lại không được làm mới
local function forget(p: Player)
	local d = fighters[p]
	if not d then
		return
	end
	local phat = Fight.onGone and Fight.onGone(p, d) -- VaoLai: rời ra để né chết quá nhiều lần
	if (d.down or phat) and state == "roam" then
		d.f.dead = true
		kill(p, d) -- bỏ đi lúc đang chờ cứu ban ngày: tính là chết hẳn
	end
	if not Fight.auto then
		-- đã chết hẳn ban ngày thì vào lại là dậy luôn, chỉ nhớ số lần gục
		local keep = state == "fight" or (state == "roam" and not d.f.dead)
		d.f.act, d.f.guard, d.f.sprint = nil, false, false
		away[p.UserId] = { f = keep and d.f or nil, down = d.down, downs = d.downs, selfUsed = d.selfUsed, selfAt = d.selfAt }
	end
	fighters[p], devs[p] = nil, nil
	ChongHack.leave(p)
	if Fight.onLeave then
		Fight.onLeave(p)
	end
	if not next(fighters) then
		if Fight.onEmpty and Fight.onEmpty() then
			Fight.paused = true -- VaoLai giữ trận chờ họ vào lại
			return
		end
		state, boss = "wait", nil
		table.clear(away)
	end
	rescale()
end

-- VaoLai: thôi giữ trận
function Fight.drop()
	state, boss, Fight.paused = "wait", nil, false
	table.clear(away)
end

-- VaoLai: có người trong đội vào lại, trận chạy tiếp sau dt giây đứng yên. Mọi giờ hồi dời theo để rời ra không được lợi
function Fight.resume(_p: Player, dt: number, secs: number)
	Fight.paused = false
	table.clear(strikes)
	stateAt += dt
	local function doi(f)
		if f then
			f.skillAt += dt
		end
	end
	for _, d in fighters do
		doi(d.f)
	end
	for _, o in away do
		doi(o.f)
	end
	if boss then
		Fight.calm(boss, clock(), secs)
	end
end

local function onPlayer(p: Player)
	for q in fighters do
		if q ~= p and q.UserId == p.UserId then
			forget(q) -- vào lại nhanh quá, bản cũ chưa kịp rời
		end
	end
	local now, old = clock(), away[p.UserId] or {}
	away[p.UserId] = nil
	fighters[p] = {
		f = old.f or L.new(now), mods = old.f and old.f.mods or C.MODS, back = old.f ~= nil, down = old.down, downs = old.downs or 0, selfUsed = old.selfUsed, selfAt = old.selfAt and now + D.SELF_WAKE or nil,
		root = nil, hum = nil, restY = 3, lag = 0, tokens = C.ACTIONS_PER_SEC, tokenAt = now, seen = now,
	}
	if old.f then
		sync(p, fighters[p])
	end
	stateAt = state == "wait" and clock() or stateAt
	task.spawn(findDev, p)
	p.CharacterAdded:Connect(function(c)
		onCharacter(p, c)
	end)
	if p.Character then
		task.spawn(onCharacter, p, p.Character)
	end
	if Fight.onJoin then
		Fight.onJoin(p)
	end
end

Fight.leave, Fight.enter = forget, onPlayer -- bài test giả làm rớt mạng

function Fight.inCombat(p: Player): boolean
	local d = fighters[p]
	if not d or d.f.dead then
		return false
	end
	return state == "fight" or clock() - (d.hitAt or -1e9) < C.COMBAT_HOLD or (state == "roam" and Fight.mobs ~= nil and Fight.mobs.engaged(p))
end

-- các hàm cho Fog, Mobs, Loot dùng (xem docs/hop-dong-buoc-2.md)
function Fight.api(net: Folder)
	local api = { net = net, trust = ChongHack.trust, clock = clock, rand = Fight.rand, addStrike = Fight.addStrike, inCombat = Fight.inCombat, decoys = Phep.decoys }
	function api.players()
		local out = {}
		for p, d in fighters do
			if d.root and d.root.Parent and d.root.Position == d.root.Position then
				local pos = d.root.Position
				table.insert(out, { player = p, root = d.root, x = pos.X, y = pos.Y - d.restY, z = pos.Z, dead = d.f.dead, f = d.f, kin = d.dung and Dung.hidden(d.dung.keo, clock()) })
			end
		end
		return out
	end
	function api.fighter(p)
		return fighters[p] and fighters[p].f
	end
	function api.hurt(p, amount: number, why: string?)
		local d = fighters[p]
		if d and not d.f.dead then
			if why == "fog" then -- bùa trốn sương
				amount = math.ceil(amount * Dung.fogCut(d.dung and d.dung.suong, clock()))
			end
			if L.drain(d.f, amount) then
				die(p, d, clock())
			end
			sync(p, d, { drain = why or "suong", dealt = (why == "nuoc" or why == "doc") and amount or nil })
		end
	end
	function api.heal(p, amount: number)
		local d = fighters[p]
		if d and not d.f.dead then
			d.f.hp = math.min(d.f.hpMax, d.f.hp + amount)
			sync(p, d)
		end
	end
	function api.setFlasks(p, n: number)
		local d = fighters[p]
		if d then
			d.f.flasks = n
			sync(p, d)
		end
	end
	function api.setMods(p, mods)
		local d = fighters[p]
		if d then
			local was, hero = d.mods.weapon, d.mods.hero
			mods.flasks = DoKho.flasks(mods.flasks, Fight.bac) -- sửa thẳng vào bảng của Loot, để Trụ Chuông cũng hiểu là chừng này đã đầy
			d.mods = mods
			if p:GetAttribute("NhanVat") ~= mods.hero then -- vào lại giữa trận: người vẫn thế nhưng Player là bản mới
				p:SetAttribute("NhanVat", mods.hero)
			end
			if hero ~= mods.hero then
				d.f.skillAt, d.f.mask, d.f.seal, d.f.told = 0, "do", 0, nil
				if p.Character then
					TrangPhuc.wear(p.Character, mods.hero)
				end
			end
			L.setMods(d.f, mods)
			sync(p, d, { mods = mods })
			if was ~= mods.weapon and p.Character then
				task.spawn(giveWeapon, p.Character, mods.weapon)
			end
		end
	end
	return api
end

function Fight.debug()
	return fighters, boss, strikes, state
end

function Fight.setBoss(fields)
	for k, v in fields do
		boss[k] = v
	end
end

-- cho autotest: ép 1 người hết máu (gone = mất cả nhân vật), đọc trạng thái gục
function Fight.knock(p: Player, gone: boolean?)
	local d = fighters[p]
	if d and gone and d.hum then
		d.hum.Health = 0
	elseif d and L.drain(d.f, math.huge) then
		die(p, d, clock())
		sync(p, d, { drain = "test" })
	end
end

function Fight.status(p: Player)
	local d = fighters[p]
	local r = d and d.down
	return d and {
		state = state, dead = d.f.dead, down = r ~= nil, out = d.f.dead and r == nil, downs = d.downs, hp = d.f.hp, flasks = d.f.flasks,
		points = r and r.points, need = r and r.need, left = r and r.left, selfAt = d.selfAt, selfUsed = d.selfUsed == true,
	}
end

-- cho autotest: hồi đầy, đứng yên, ép ra đúng 1 đòn
function Fight.refill(p: Player)
	local d = fighters[p]
	renew(p, d)
	return d.f
end

function Fight.hold()
	BL.calm(boss)
	boss.state, boss.untilT, boss.splitAt = "recover", clock() + 999, 0
	boss.poise, boss.finished = boss.cfg.POISE, false
	table.clear(strikes)
	toAll("boss", { type = "calm" })
end

function Fight.force(p: Player, name: string, dist: number)
	local pos = fighters[p].root.Position - origin
	BL.calm(boss)
	boss.x, boss.z, boss.yaw = pos.X, pos.Z - dist, BL.yawTo(0, 1)
	Fight.lastResult = nil
	bossEvents({ BL.begin(boss, name, clock(), nil, living(), Fight.rand) })
end

function Fight.clearStrikes()
	table.clear(strikes)
end

-- sân boss vừa được dời chỗ thì gọi lại
function Fight.setArena()
	origin = mark("TamSan", Vector3.zero).Position
	bossMark = mark("DiemBoss", Vector3.new(0, 0, -18))
	playerMark = mark("DiemNguoi", Vector3.new(0, 0, 26))
	workspace:SetAttribute("TamSan", origin)
end

function Fight.init()
	Phep.init(Fight)
	Fight.setArena()
	local net = Instance.new("Folder")
	net.Name = "Mang"
	evAction, evEvent, evBeat = Instance.new("RemoteEvent"), Instance.new("RemoteEvent"), Instance.new("UnreliableRemoteEvent")
	evAction.Name, evEvent.Name, evBeat.Name = "HanhDong", "SuKien", "NhipBoss"
	evAction.Parent, evEvent.Parent, evBeat.Parent = net, net, net
	evAction.OnServerEvent:Connect(onAction)
	-- kênh chỉ để server gửi xuống: vẫn phải có người nghe, không thì tin hacker gửi lên nằm chờ trong bộ nhớ
	evEvent.OnServerEvent:Connect(function() end)
	evBeat.OnServerEvent:Connect(function() end)
	local req = RunService:IsStudio() and game:GetService("ServerStorage"):FindFirstChild("AutoTestRequest")
	net:SetAttribute("AutoTest", req ~= nil and req ~= false)
	Fight.autoBoss = req and req:GetAttribute("Boss") or nil
	net:SetAttribute("ChaySuong", Fight.beforePlayers ~= nil)
	if Fight.beforePlayers then
		Fight.beforePlayers(net)
	end
	ChongHack.init(Fight) -- sau khi các phần khác dựng xong đồ vật của mình
	net.Parent = ReplicatedStorage
	Players.PlayerAdded:Connect(onPlayer)
	Players.PlayerRemoving:Connect(forget)
	Fight.step = step -- bài đo tải bọc lại để tính giờ
	RunService.Heartbeat:Connect(function(dt)
		Fight.step(dt)
	end)
	for _, p in Players:GetPlayers() do
		onPlayer(p)
	end
end

return Fight
