-- Hình boss trên máy người chơi: ráp từ art/<tên boss>.rbxm theo tên bộ phận, diễn dáng theo Poses, vẽ dấu báo đòn dưới đất.
-- Boss tách hình thì có thêm vài thân giống hệt; chỉ thân số 1 (hình thật) có bóng tròn dưới chân.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local ArtNames = require(Shared.ArtNames)
local Poses = require(Shared.Poses)
local DT = require(Shared.DongTacLogic) -- động tác trong art/DongTac.rbxm, có thì thắng Poses
local B = require(Shared.BossConfig)
local BL = require(Shared.BossLogic)
local DoKho = require(Shared.DoKhoLogic)
local MAP = require(Shared.RunConfig).MAP
local Kho = require(Shared.KhoHinhLogic)
local Chat = require(Shared.ChatLogic)
local Fx = require(script.Parent.Fx)
local AmThanh = require(script.Parent.AmThanh)

local V = { id = B.id, cfg = B, state = "none", hp = 1, maxHp = 1, poise = B.POISE, finished = false, hidden = false, pha = 1, pos = Vector3.zero, yaw = 0, freezeUntil = 0, built = 0 }
local art = ArtNames.BOSS[B.id]
local bodies = {} -- thân 1 = hình thật, 2.. = hình giả { id, on, pos, yaw, tx, tz, tyaw, cur, model, groups, order, parts, cfs }
local attack, warned = nil, false
local marks = {} -- thứ đang vẽ dưới đất / trên không: { tag, parts, step(now) -> còn vẽ không }
V.marks = marks
local chain = nil -- xích nối hai con: { các mắt xích }, tail = chỗ đầu xích kéo lê khi một con đã ngã
local tail = Vector3.zero
local shadow = nil -- bóng tròn của hình thật { bóng, viền }, rộng hơn vạt váy để nhìn xa vẫn thấy
local walk = 0
local since = 0 -- nhịp boss gửi trước mốc này là cũ (lúc vừa tách hình), bỏ
local FLAT = CFrame.Angles(0, 0, math.rad(90)) -- đĩa tròn: khối trụ nằm dọc trục X, lật xuống mặt đất
local AWAY = CFrame.new(0, -300, 0)
local VONG_DI = { nguoi = 5.7, thu = 8.4 } -- động tác Di: đi được chừng này stud thì hết 1 vòng bước

V.chuong, V.chuongTill, V.vang = 0, math.huge, 0 -- chuông trên lưỡi hái: nứt mấy nấc, hết lúc nào, đã ngân mấy lần
V.chat = {} -- [trạng thái] = hết lúc nào, để hiện trên thanh máu
function V.setChat(chat: string, now: number, _by: number?)
	V.chat[chat] = now + (Chat.NO[chat].secs or 1.5)
end

function V.origin(): Vector3
	return workspace:GetAttribute("TamSan") or Vector3.zero
end

-- ===== thân =====
local function newBody(id: number, src: Instance?)
	local model = src and src:Clone() or Instance.new("Model")
	model.Name = "Boss"
	if not src then -- thiếu file: khối xám để vẫn chơi được
		local m = Instance.new("Model")
		m.Name = art.BO_PHAN[1]
		local p = Instance.new("Part")
		local w = V.cfg.RADIUS * 1.4
		p.Size, p.CFrame, p.Parent, m.Parent = Vector3.new(w, 11, w * 0.6), CFrame.new(0, 5.5, 0), m, model
	end
	local b = { id = id, on = id == 1 or V.cfg.PAIR ~= nil, walk = 0, pos = Vector3.zero, yaw = 0, tx = 0, tz = 0, tyaw = 0, cur = {}, model = model, groups = {}, order = {}, parts = {}, cfs = {} }
	for _, name in art.BO_PHAN do
		local m = model:FindFirstChild(name)
		if m then
			local khop = m:FindFirstChild(ArtNames.KHOP)
			local pivot = khop and CFrame.new(khop.Position) or CFrame.new(m:GetPivot().Position)
			local g = { name = name, pivot = pivot, from = #b.parts, offs = {}, hien = {} }
			for _, p in m:GetDescendants() do
				if p:IsA("BasePart") then
					p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
					p.CastShadow = p.CastShadow and V.cfg.SPLIT == nil -- bóng dưới chân là dấu nhận ra hình thật: không để bóng đèn gây nhầm
					table.insert(b.parts, p)
					table.insert(b.cfs, AWAY)
					table.insert(g.offs, pivot:ToObjectSpace(p.CFrame))
					g.hien[#g.offs] = p:GetAttribute("Hien") -- khối chỉ có ở một trạng thái: pha1, pha2, chuong0..3 (docs/map1-boss-vo.md)
				end
			end
			b.groups[name] = g
			table.insert(b.order, name)
		end
	end
	model.Parent = workspace
	return b
end

local function park(b)
	for i in b.cfs do
		b.cfs[i] = AWAY
	end
	workspace:BulkMoveTo(b.parts, b.cfs, Enum.BulkMoveMode.FireCFrameChanged)
end

local function unbuild()
	for _, b in bodies do
		b.model:Destroy()
	end
	table.clear(bodies)
	for _, p in chain or {} do
		Fx.give(p)
	end
	chain = nil
	if shadow then
		Fx.give(shadow[1])
		Fx.give(shadow[2])
		shadow = nil
	end
end

function V.build()
	unbuild()
	local function tim(name: string): Instance? -- bản vẽ lại thắng bản cũ
		for _, kho in Kho.boss(MAP, name) do
			local moi = ReplicatedStorage.DoHoa:FindFirstChild(kho)
			local m = moi and moi:FindFirstChild(name)
			if m then
				return m
			end
		end
		return ReplicatedStorage.DoHoa:FindFirstChild(name)
	end
	local src = tim(V.id)
	local bong = V.cfg.BONG and (tim(art.BONG) or src)
	for i = 1, 1 + (V.cfg.SPLIT and V.cfg.SPLIT.count or V.cfg.BONG and V.cfg.BONG.count or V.cfg.PAIR and 1 or 0) do
		bodies[i] = newBody(i, i > 1 and bong or src)
		if i > 1 and bong then -- bóng hơi trong: cùng với tim đỏ là dấu nhận ra con thật
			for _, p in bodies[i].parts do
				p.Transparency = math.max(p.Transparency, 0.22)
			end
		end
		park(bodies[i])
	end
	V.built += #bodies[1].parts
	if V.cfg.PAIR then
		chain = {}
		for i = 1, 26 do
			chain[i] = Fx.take("MatXich")
		end
	end
	if V.cfg.SPLIT then
		shadow = { Fx.take("BongDen"), Fx.take("VienBong") }
	end
end

local function put(b, x: number, z: number, yaw: number) -- đặt thẳng vào chỗ mới, không trượt tới
	b.tx, b.tz, b.tyaw = x, z, yaw
	b.pos, b.yaw = V.origin() + Vector3.new(x, 0, z), yaw
	if b.id == 1 then
		V.pos, V.yaw = b.pos, yaw
	end
end

local function puff(b)
	Fx.play("TanBien", b.pos + Vector3.new(0, 5, 0))
end

-- thân còn đứng (cặp chó: con đầu ngã thì là con kia)
local function lead()
	return bodies[1].fallen and bodies[2] or bodies[1]
end

local function dropFakes(het: boolean?)
	if V.cfg.PAIR or V.cfg.BONG and not het then -- bóng của Chúa Nai ở lại tới hết trận
		return
	end
	for i = 2, #bodies do
		if bodies[i].on then
			bodies[i].on = false
			puff(bodies[i])
			park(bodies[i])
		end
	end
end

-- các thân đang thấy được: { id, pos }. Đang biến mất thì rỗng
local seen = {}
function V.targets()
	table.clear(seen)
	if not V.hidden then
		for _, b in bodies do
			if b.on and not b.fallen then
				table.insert(seen, b)
			end
		end
	end
	return seen
end

-- chỗ của thân số by (nil = hình thật), để hiện số sát thương
function V.bodyPos(by: number?): Vector3
	local b = bodies[(by or 0) + 1]
	return b and b.on and b.pos or V.pos
end

-- số dấu tiếng vọng đang nằm dưới đất (autotest đọc)
function V.echoes(): number
	local n = 0
	for _, m in V.marks do
		n += m.tag == "vong" and 1 or 0
	end
	return n
end

function V.attack()
	return attack
end

-- đã sang pha sau chưa (nhạc dồn hơn). Suy từ máu, vào giữa trận cũng đúng. Cặp chó: một con ngã
function V.late(): boolean
	if V.cfg.PAIR then
		return #bodies > 1 and (bodies[1].fallen or bodies[2].fallen) == true
	end
	local at = V.cfg.PHASE_AT[1]
	return at ~= nil and V.hp / V.maxHp <= at
end

function V.beat(t, x, z, yaw, st, hp, poise, finished, figs)
	local b = bodies[1]
	if not b or t < since - 0.01 then
		return -- chưa vào trận boss, hoặc gói tới muộn sau khi đã hết trận
	end
	b.tx, b.tz, b.tyaw = x, z, yaw
	local first = V.state == "none"
	if first then
		for _, at in V.cfg.PHASE_AT do -- vào giữa trận: suy pha từ máu
			V.pha += hp <= at * V.maxHp and (st ~= "roar" or V.cfg.DOI_DANG ~= nil) and 1 or 0
		end
		put(b, x, z, yaw)
		V.chuaGam = st == "wake"
	end
	if V.chuaGam then -- nhịp đầu máy quay còn ở chỗ cũ, cách sân cả nghìn stud: đợi nó tới nơi rồi mới gầm, không thì chẳng ai nghe thấy
		local cam = workspace.CurrentCamera
		if st ~= "wake" then
			V.chuaGam = false
		elseif cam and (cam.CFrame.Position - b.pos).Magnitude < 200 then
			V.chuaGam = false
			AmThanh.play("Gam_" .. V.id, b.pos)
		end
	end
	for i = 2, #bodies do
		local at = figs and (i - 2) * 3
		if at and figs[at + 3] then
			if first and (V.cfg.PAIR or V.cfg.BONG) then
				put(bodies[i], figs[at + 1], figs[at + 2], figs[at + 3])
			end
			bodies[i].tx, bodies[i].tz, bodies[i].tyaw = figs[at + 1], figs[at + 2], figs[at + 3]
		end
	end
	V.state, V.hp, V.poise, V.finished = st, hp, poise, finished
end

-- ===== dấu báo đòn =====
-- tag: "don" báo đòn đang giơ (đòn mới hoặc mất đòn thì xóa) | "bay" thứ đã phóng ra | "lua" vệt lửa
local function draw(tag: string, step)
	local m = { tag = tag, parts = {}, step = step }
	table.insert(marks, m)
	return m
end
local function wipe(tag: string?)
	for i = #marks, 1, -1 do
		if not tag or marks[i].tag == tag then
			for _, p in marks[i].parts do
				Fx.give(p)
			end
			table.remove(marks, i)
		end
	end
end
-- mượn n khối, tô màu dấu báo của boss
local function some(m, name: string, n: number, paint: boolean?)
	local out, c = {}, V.cfg.MARK
	for i = 1, n do
		local p = Fx.take(name)
		if paint then
			p.Color = Color3.fromRGB(c[1], c[2], c[3])
		end
		out[i] = p
		table.insert(m.parts, p)
	end
	return out
end
local function ground(x: number, z: number, up: number): Vector3
	return V.origin() + Vector3.new(x, up, z)
end
local function disc(p: BasePart, at: Vector3, r: number)
	p.Size, p.CFrame = Vector3.new(p.Size.X, r * 2, r * 2), CFrame.new(at) * FLAT
end
local function strip(p: BasePart, at: Vector3, yaw: number, from: number, to: number, wide: number)
	p.Size = Vector3.new(wide, p.Size.Y, math.max(0.05, to - from))
	p.CFrame = CFrame.new(at) * CFrame.Angles(0, yaw, 0) * CFrame.new(0, 0, -(from + to) / 2)
end
-- xếp các khối thành cung tròn bán kính r, từ yaw - half tới yaw + half
local function arc(list, at: Vector3, yaw: number, half: number, r: number)
	local n = #list
	for i, p in list do
		local a = yaw - half + (i - 0.5) / n * 2 * half
		p.Size = Vector3.new(2 * half / n * r * 1.04, p.Size.Y, p.Size.Z)
		p.CFrame = CFrame.new(at) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -r)
	end
end

local function grow(e, now: number): number -- 0 lúc bắt đầu báo, 1 đúng lúc đòn ra
	return math.clamp((now - e.startAt) / (e.hitAt - e.startAt), 0, 1)
end

-- sóng / vòng mảnh sắp bung ra từ một điểm: vòng tròn bán kính edge + các nan chạy dần từ from tới to
local function tellBurst(tag: string, e, x: number, z: number, edge: number, from: number, to: number)
	local m
	local rim, bars
	m = draw(tag, function(now)
		local at = ground(x, z, 0.25)
		arc(rim, at, 0, math.pi, edge)
		for i, p in bars do
			strip(p, at, i / #bars * 2 * math.pi, from, from + 0.5 + (to - from - 0.5) * grow(e, now), 0.6)
		end
		return now < e.hitAt + 0.1
	end)
	rim, bars = some(m, "VienBao", 18, true), some(m, "VienBao", 10, true)
end

-- dấu báo dưới đất lúc boss giơ đòn. Phần nhạt là cả vùng trúng, phần đậm lớn dần: đầy là trúng
local function tell(e, b)
	local a = V.cfg.ATTACKS[e.name]
	if e.yaws then
		local m, back, fill
		m = draw("don", function(now)
			local at, g = ground(e.x, e.z, 0.16), grow(e, now)
			for i, yaw in e.yaws do
				strip(back[i], at, yaw, 0, e.len or a.range, a.half * 2)
				strip(fill[i], at + Vector3.new(0, 0.05, 0), yaw, 0, (e.len or a.range) * g, a.half * 2 * 0.7)
			end
			return now < e.hitAt + 0.15
		end)
		back, fill = some(m, "VachBao", #e.yaws, true), some(m, "VachDay", #e.yaws, true)
	elseif e.spots then
		local m, back, fill
		m = draw("don", function(now)
			local g = grow(e, now)
			for i, p in e.spots do
				disc(back[i], ground(p.x, p.z, 0.14 + i * 0.012), a.radius)
				disc(fill[i], ground(p.x, p.z, 0.26 + i * 0.012), math.max(0.3, a.radius * g))
			end
			return now < e.hitAt + 0.1
		end)
		back, fill = some(m, "VongBao", #e.spots, true), some(m, "VongDay", #e.spots, true)
	elseif a.shape == "ring" and a.inner then
		tellBurst("don", e, b.tx, b.tz, a.inner, a.inner, a.inner + 9)
	elseif a.shape == "lane" then
		local m, back, fill
		m = draw("don", function(now)
			local at = b.pos + Vector3.new(0, 0.12, 0)
			strip(back[1], at, b.yaw, 0, a.range, a.half * 2)
			if fill then
				strip(fill[1], at + Vector3.new(0, 0.06, 0), b.yaw, 0, a.range * grow(e, now), a.half * 1.4)
			end
			return now < e.hitAt
		end)
		back = V.id == B.id and some(m, "VachLao", 1) or some(m, "VachBao", 1, true)
		fill = V.id ~= B.id and some(m, "VachDay", 1, true) or nil
	elseif a.fan and a.half >= math.pi then
		local m, back, fill
		m = draw("don", function(now)
			disc(back[1], b.pos + Vector3.new(0, 0.16, 0), a.range)
			disc(fill[1], b.pos + Vector3.new(0, 0.24, 0), math.max(V.cfg.RADIUS, a.range * grow(e, now)))
			return now < e.hitAt + 0.1
		end)
		back, fill = some(m, "VongBao", 1, true), some(m, "VongDay", 1, true)
	elseif a.fan then
		local m, edge, rim, wave
		m = draw("don", function(now)
			local at = b.pos + Vector3.new(0, 0.2, 0)
			strip(edge[1], at, b.yaw - a.half, V.cfg.RADIUS, a.range, 0.6)
			strip(edge[2], at, b.yaw + a.half, V.cfg.RADIUS, a.range, 0.6)
			arc(rim, at, b.yaw, a.half, a.range)
			arc(wave, at, b.yaw, a.half, V.cfg.RADIUS + (a.range - V.cfg.RADIUS) * grow(e, now))
			return now < e.hitAt + 0.1
		end)
		edge, rim, wave = some(m, "VienBao", 2, true), some(m, "VienBao", 9, true), some(m, "VienBao", 9, true)
	end
end

-- tiếng vọng: vùng của nhát vừa rồi sáng lại, viền khép dần tới lúc đánh lần nữa. Boss đi đâu thì dấu vẫn nằm chỗ cũ
local function tellEcho(e)
	local a = V.cfg.ATTACKS[e.name]
	local m, line, rim, wave
	m = draw("vong", function(now)
		if now < e.startAt then
			return true -- tiếng vọng thứ hai: chưa tới lượt
		end
		local at, g = ground(e.x, e.z, 0.3), grow(e, now)
		if e.yaws then
			for i, yaw in e.yaws do
				strip(line[i], at, yaw, 0, a.range, a.half * 2)
				strip(rim[i], at + Vector3.new(0, 0.06, 0), yaw, 0, a.range * g, a.half)
			end
		elseif a.shape == "ring" then
			arc(rim, at, 0, math.pi, math.max(1, 9 * g))
			arc(wave, at, 0, math.pi, 9)
		else
			strip(line[1], at, e.yaw - a.half, 1, a.range, 0.6)
			strip(line[2], at, e.yaw + a.half, 1, a.range, 0.6)
			arc(rim, at, e.yaw, a.half, a.range)
			arc(wave, at, e.yaw, a.half, math.max(1, a.range * g))
		end
		return now < e.hitAt + 0.05
	end)
	if e.yaws then
		line, rim = some(m, "VachBao", #e.yaws, true), some(m, "VachDay", #e.yaws, true)
	else
		line = a.shape == "ring" and {} or some(m, "VienBao", 2, true)
		rim, wave = some(m, "VienBao", 12, true), some(m, "VienBao", 12, true)
	end
end

-- một con khác lao tới hay nổi gạc cùng lúc với đòn chính: vạch nằm yên, đầy dần tới lúc ra đòn
local function tellPhu(e)
	local a = V.cfg.ATTACKS[e.name]
	local m, back, fill
	m = draw("phu", function(now)
		local at = ground(e.x, e.z, 0.2 + (e.by or 0) * 0.07)
		strip(back[1], at, e.yaw, 0, a.range, a.half * 2)
		strip(fill[1], at + Vector3.new(0, 0.03, 0), e.yaw, 0, a.range * grow(e, now), a.half * 1.4)
		return now < e.hitAt + 0.1
	end)
	back, fill = some(m, "VachBao", 1, true), some(m, "VachDay", 1, true)
end

-- chỗ boss sắp hiện ra: vòng tròn khép dần, dấu thập ở giữa. Đòn bổ xuống trúng cả vòng thì vẽ đúng cỡ vùng trúng, giữ tới lúc chạm đất
local function tellSpot(e, till: number)
	local m, back, fill, cross
	local a = e.name and V.cfg.ATTACKS[e.name]
	if a and a.half == math.pi then
		local hitAt, from = e.showAt + V.cfg.SHOW_BEFORE, e.showAt + V.cfg.SHOW_BEFORE - V.cfg.MARK_BEFORE
		m = draw("don", function(now)
			local g = math.clamp((now - from) / (hitAt - from), 0, 1)
			disc(back[1], ground(e.x, e.z, 0.14), a.range)
			disc(fill[1], ground(e.x, e.z, 0.24), math.max(0.5, a.range * g))
			return now < hitAt + 0.1
		end)
		back, fill = some(m, "VongBao", 1, true), some(m, "VongDay", 1, true)
		return
	end
	local born = till - 0.65
	m = draw("don", function(now)
		local g = math.clamp((now - born) / 0.65, 0, 1)
		disc(back[1], ground(e.x, e.z, 0.14), 3.6)
		disc(fill[1], ground(e.x, e.z, 0.24), 3.6 - 3 * g)
		for i, p in cross do
			strip(p, ground(e.x, e.z, 0.34), now * 2 + i * math.pi / 2, 2.6, 5, 0.5)
		end
		return now < till
	end)
	back, fill, cross = some(m, "VongBao", 1, true), some(m, "VongDay", 1, true), some(m, "VienBao", 4, true)
end

-- ===== đòn đã ra =====
-- vòng sóng chạy ra: đất nứt, rễ hoặc mảnh gương
local function wave(e, a)
	local kind = V.id == B.id and "VongSong" or art.HINH and art.HINH.song or V.cfg.SPLIT and "ManhBay" or V.cfg.POOL and "SongBun" or "SongRe"
	local m, list
	m = draw("bay", function(now)
		local r = (now - e.t) * a.speed
		if r > a.range then
			return false
		end
		local at = ground(e.x, e.z, kind == "ManhBay" and 1.6 or (kind == "SongRe" or kind == "SongBun" or kind == "SongGio") and 0.8 or 0.4)
		for i, p in list do
			local yaw = i / #list * math.pi * 2
			if r < (a.inner or 0) then
				p.CFrame = AWAY
			else
				p.CFrame = CFrame.new(at) * CFrame.Angles(0, yaw, 0) * CFrame.new(0, 0, -math.max(1, r))
			end
			if kind ~= "ManhBay" then
				p.Size = Vector3.new(math.max(0.5, r * 0.2), p.Size.Y, p.Size.Z)
			end
		end
		return true
	end)
	list = some(m, kind, kind == "ManhBay" and 18 or 28)
end

-- đòn chạy theo vạch: gương thì mảnh bay, cây thì rễ nhọn trồi lên lần lượt rồi thụt xuống
local function shoot(e, a)
	local m, list
	if art.HINH then
		m = draw("bay", function(now)
			local r = (now - e.t) * a.speed
			for i, yaw in e.yaws do
				list[i].CFrame = CFrame.new(ground(e.x, e.z, 2.2)) * CFrame.Angles(0, yaw, 0) * CFrame.new(0, 0, -math.max(1, r))
			end
			return r < a.range
		end)
		list = some(m, art.HINH.tia, #e.yaws)
		return
	end
	if V.cfg.SPLIT or V.cfg.POOL then
		m = draw("bay", function(now)
			local r = (now - e.t) * a.speed
			-- bãi độc phun từ miệng: rơi dần xuống sát đất
			local up = V.cfg.SPLIT and 3 or 2.4 + 5 * math.max(0, 1 - r / 16)
			for i, yaw in e.yaws do
				list[i].CFrame = CFrame.new(ground(e.x, e.z, up)) * CFrame.Angles(0, yaw, 0) * CFrame.new(0, 0, -math.max(1, r)) * CFrame.Angles(0, 0, r * 0.4)
			end
			return r < a.range
		end)
		list = some(m, V.cfg.SPLIT and "ManhBay" or "DocBay", #e.yaws)
		return
	end
	local GAP, HOLD, first = 5.5, 0.55, V.cfg.RADIUS + 1.5
	local each = math.floor((a.range - first) / GAP) + 1
	m = draw("bay", function(now)
		for i, p in list do
			local yaw, k = e.yaws[(i - 1) // each + 1], (i - 1) % each
			local far = first + k * GAP
			local t = now - e.t - far / a.speed
			local up = t < 0 and 0 or t < 0.07 and t / 0.07 or t < HOLD and 1 or math.max(0, 1 - (t - HOLD) / 0.25)
			local h = p.Size.Y
			p.CFrame = up <= 0 and AWAY or CFrame.new(ground(e.x, e.z, h * (up - 0.55))) * CFrame.Angles(0, yaw, 0) * CFrame.new(k % 2 == 0 and 0.5 or -0.5, 0, -far) * CFrame.Angles(math.rad(-18), 0, 0)
		end
		return now < e.t + a.range / a.speed + HOLD + 0.3
	end)
	list = some(m, "ReNhon", #e.yaws * each)
end

-- lửa nằm lại trên đất: mờ là sắp cháy, đậm là đang cháy
local function burn(z)
	local a, m, list = V.cfg.ATTACKS[z.name], nil, nil
	m = draw("lua", function(now)
		local tr = now < z.from and 0.75 or now > z.till - 0.6 and 0.75 or 0.3 + 0.1 * math.sin(now * 9)
		for _, p in list do
			p.Transparency = tr
		end
		return now < z.till
	end)
	if z.yaws then
		list = some(m, "LuaVach", #z.yaws)
		for i, yaw in z.yaws do
			strip(list[i], ground(z.x, z.z, 0.1), yaw, 0, a.range, a.half * 2)
		end
	else
		list = some(m, V.cfg.POOL and "NuocSau" or "LuaVong", #z.spots)
		for i, p in z.spots do
			disc(list[i], ground(p.x, p.z, 0.1 + i * 0.012), a.radius)
		end
	end
end

-- sét đánh xuống giữa vòng: hai khúc gãy, loé rất nhanh
local function bolt(x: number, z: number, t: number)
	local m, list
	m = draw("bay", function(now)
		for i, p in list do
			p.Size = Vector3.new(0.9, 0.9, 21)
			p.CFrame = CFrame.new(ground(x, z, 0)) * CFrame.new(i == 1 and 0.9 or 2.4, i * 20 - 10, 0) * CFrame.Angles(math.rad(90), i == 1 and 0.1 or -0.1, 0)
		end
		return now < t + 0.18
	end)
	list = some(m, art.HINH.tia, 2)
end

-- vệt chém trên không của Nữ Hoàng, Vua Sương
local function slash(e, a)
	local m, list
	m = draw("bay", function(now)
		local g = math.clamp((now - e.t) / 0.2, 0, 1)
		arc(list, ground(e.x, e.z, 3.4), e.yaw, a.half * (0.4 + 0.6 * g), a.range * (0.75 + 0.2 * g))
		return now < e.t + 0.24
	end)
	list = some(m, "VienBao", 9, true)
end

local function strike(e)
	local a, at = V.cfg.ATTACKS[e.name], ground(e.x, e.z, 0)
	if a.shape == "ring" then
		if e.name == "VoGuong" then
			Fx.play("GuongVo", at + Vector3.new(0, 1.5, 0))
			Fx.kick(0.4)
		else
			Fx.play("SongDat", at + Vector3.new(0, 0.5, 0))
			Fx.kick(0.9)
		end
		wave(e, a)
	elseif a.toMate then -- sợi xích giật căng: tia lửa dọc cả sợi
		local fx, fz = BL.forward(e.yaws[1])
		for i = 0, 3 do
			local far = e.len * i / 3
			Fx.play("TuXich", at + Vector3.new(fx * far, 2.2, fz * far))
		end
		Fx.kick(0.7)
	elseif e.yaws then
		if art.HINH then
			Fx.play(art.HINH.no, at + Vector3.new(0, 4, 0))
			Fx.kick(0.4)
			shoot(e, a)
			return
		elseif V.cfg.POOL then
			Fx.play("BunNo", at + Vector3.new(0, 7, 0))
			shoot(e, a)
			return
		end
		if not V.cfg.SPLIT then
			local fx, fz = BL.forward(e.yaw)
			Fx.play("ReNo", at + Vector3.new(fx * 7, 1, fz * 7))
			Fx.kick(0.8)
		else
			Fx.play("GuongVo", at + Vector3.new(0, 4, 0))
		end
		shoot(e, a)
	elseif e.spots then
		for _, p in e.spots do
			Fx.play(art.HINH and art.HINH.no or V.cfg.POOL and "BunNo" or "LuaRoi", ground(p.x, p.z, 1))
			if art.HINH then
				bolt(p.x, p.z, e.t)
			end
		end
		Fx.kick(0.6)
	elseif e.echo then -- tiếng vọng: chỉ có vệt chém trong sương, không có người
		slash(e, a)
		Fx.play(art.HINH.no, at + Vector3.new(0, 2, 0))
		Fx.kick(0.3)
	elseif V.cfg.ECHO or a.half == math.pi and a.hide then
		if a.half < math.pi then
			slash(e, a)
			Fx.play("NeBui", at + Vector3.new(0, 0.5, 0), "BossChem")
		else
			Fx.play("SongDat", at + Vector3.new(0, 0.5, 0))
		end
		Fx.kick(a.half < 1 and 0.6 or a.half == math.pi and 0.9 or 0.3)
	elseif e.name == "BoChuy" or a.fan then
		local fx, fz = BL.forward(e.yaw)
		local far = a.half >= math.pi and 0 or 8
		Fx.play(V.cfg.POOL and "BunNo" or V.cfg.PAIR and "TuXich" or "SongDat", at + Vector3.new(fx * far, V.cfg.PAIR and 1.5 or 0.5, fz * far))
		Fx.kick(0.8)
	elseif a.glide or a.hide then
		slash(e, a)
		Fx.play("NeBui", at + Vector3.new(0, 0.5, 0), "BossChem")
		Fx.kick(e.name == "ChemBo" and 0.6 or 0.25)
	else
		AmThanh.play("BossChem", at)
	end
end

-- ===== sự kiện từ server =====
function V.reset(maxHp: number, id: string?)
	V.cfg = DoKho.boss(B.get(id), workspace:GetAttribute("BacKho")) -- cùng bảng số với server, kể cả mốc đổi pha
	V.id, V.pha, V.doiAt = V.cfg.id, 1, nil
	art = ArtNames.BOSS[V.id]
	V.maxHp, V.hp, V.poise, V.state, attack, V.freezeUntil, V.hidden, since = maxHp, maxHp, V.cfg.POISE, "none", nil, 0, false, 0
	V.chuong, V.chuongTill, V.vang = 0, math.huge, 0
	table.clear(V.chat)
	wipe()
	V.build()
end

-- ban ngày: cất boss đi
function V.clear()
	V.state, attack, V.hidden, V.chuaGam = "none", nil, false, false
	wipe()
	unbuild()
end

function V.event(e)
	local me = bodies[1]
	if not me then
		return
	end
	if e.type == "attack" then
		local b = bodies[(e.by or 0) + 1]
		attack, warned = e, false
		wipe("don")
		tell(e, b)
		AmThanh.play("Gio_" .. V.id, b.pos + Vector3.new(0, V.cfg.DOT, 0)) -- nghe là biết có đòn, dù đang quay lưng
		if V.cfg.ATTACKS[e.name].hide then
			puff(me)
		end
	elseif e.type == "strike" then
		strike(e)
	elseif e.type == "echo" then
		tellEcho(e)
	elseif e.type == "phu" then
		bodies[(e.by or 0) + 1].phu = e
		tellPhu(e)
	elseif e.type == "bong" then -- hai bóng bước ra (hoặc vào giữa trận)
		V.pha = math.max(V.pha, V.cfg.BONG.tu)
		for i, k in e.figs do
			local b = bodies[i + 1]
			b.on = true
			put(b, k.x, k.z, k.yaw)
			table.clear(b.cur)
			puff(b)
		end
	elseif e.type == "fire" then
		burn(e)
	elseif e.type == "mark" then
		put(me, e.x, e.z, e.yaw) -- đang vô hình: dời sẵn, máy quay hướng tới chỗ sắp hiện
		tellSpot(e, e.showAt)
	elseif e.type == "split" then
		attack, since = nil, e.t
		wipe("don")
		puff(me)
		put(me, e.x, e.z, e.yaw)
		puff(me) -- cả ba hình hiện ra y như nhau
		table.clear(me.cur)
		for i, k in e.figs do
			local b = bodies[i + 1]
			if b then
				b.on = not k.gone
				put(b, k.x, k.z, k.yaw)
				table.clear(b.cur)
				if b.on then
					puff(b)
				end
			end
		end
	elseif e.type == "pair" then -- vào giữa trận
		put(me, e.x, e.z, e.yaw)
		me.fallen = e.fallen
		for i, k in e.figs do
			put(bodies[i + 1], k.x, k.z, k.yaw)
			bodies[i + 1].fallen = k.fallen
		end
	elseif e.type == "fallen" then
		local b = bodies[(e.id or 0) + 1]
		b.fallen = true
		tail = b.pos
		if attack and ((attack.by or 0) == (e.id or 0) or attack.len) then -- giật xích cần đủ hai con
			attack = nil
			wipe("don")
		end
		Fx.play("BossChet", b.pos + Vector3.new(0, 2, 0))
		Fx.kick(1)
	elseif e.type == "shatter" then
		local b = bodies[e.id + 1]
		if attack and attack.by == e.id then
			attack = nil
			wipe("don")
		end
		if b and b.on then
			b.on = false
			park(b)
		end
		Fx.play("GuongVo", ground(e.x, e.z, 5))
		Fx.kick(0.5)
		local a = V.cfg.ATTACKS.VoGuong
		tellBurst("bay", { startAt = e.hitAt - a.windup, hitAt = e.hitAt }, e.x, e.z, a.range, 2, a.range)
	elseif e.type == "chuong" then -- gõ trúng quả chuông trên lưỡi hái
		local at = ground(e.x, e.z, 6)
		Fx.play("DoChuan", at)
		V.chuong, V.chuongTill = math.min(e.n, 3), math.huge
		if e.vang then
			-- ngân xong lần đầu thì chuông lành lại, lần cuối thì vỡ luôn tới hết trận: đánh nữa vô ích
			V.vang += 1
			V.chuong = 3
			if V.vang < V.cfg.CHUONG.lan then
				V.chuongTill = e.untilT
			end
			attack = nil
			wipe("don")
			AmThanh.play("Gam_" .. V.id, at)
			Fx.play("Choang", V.pos + Vector3.new(0, V.cfg.DOT + 3, 0))
			Fx.kick(0.6)
		end
	elseif e.type == "merge" then
		dropFakes()
	elseif e.type == "calm" then -- hết trận giữa chừng: dọn sạch, boss đứng lại một mình
		attack = nil
		for _, b in bodies do
			b.phu = nil
		end
		wipe()
		dropFakes()
	elseif e.type == "stagger" or e.type == "reveal" then
		attack = nil
		wipe("don")
		wipe("vong")
		wipe("phu")
		for _, b in bodies do
			b.phu = nil
		end
		dropFakes()
		Fx.play("Choang", V.pos + Vector3.new(0, V.cfg.DOT + 3, 0))
		Fx.kick(0.6)
	elseif e.type == "roar" then
		attack = nil
		if V.cfg.DOI_DANG then -- gục xuống đã, lúc dậy mới đổi hình
			V.doiAt = e.untilT - V.cfg.ROAR
		else
			V.pha = e.phase
		end
		wipe("don")
		dropFakes()
		Fx.play("SongDat", V.pos + Vector3.new(0, 1, 0), "Gam_" .. V.id)
		Fx.kick(1.1)
	elseif e.type == "bossDead" then
		attack = nil
		V.state = "dead"
		wipe()
		dropFakes(true)
		Fx.play("BossChet", V.pos + Vector3.new(0, 5, 0))
		Fx.kick(1.2)
	end
end

-- ===== mỗi khung hình =====
-- dáng giữ: động tác mới thì chạy từ lúc vào dáng rồi đứng ở mốc cuối
local function held(b, name: string, now: number)
	local clip = DT.lay(V.id, name)
	if b.heldName ~= name then
		b.heldName, b.heldAt = name, now
	end
	return clip and DT.theoGiay(clip, now - b.heldAt) or Poses.eval(Poses[V.id][name], 0)
end
local function wantPose(b, now: number)
	local set = Poses[V.id]
	if b.fallen then
		return held(b, "Nga", now), 5
	end
	local phu = b.phu
	if phu and now > phu.endAt then
		b.phu, phu = nil, nil
	end
	if phu then
		b.heldName = nil
		local u = now < phu.hitAt and (now - phu.startAt) / (phu.hitAt - phu.startAt) or 1 + (now - phu.hitAt) / math.max(0.01, phu.endAt - phu.hitAt)
		local clip = DT.lay(V.id, phu.name)
		return clip and DT.theoU(clip, math.clamp(u, 0, 2)) or Poses.eval(set[phu.name], math.clamp(u, 0, 2)), 34
	end
	if attack and ((attack.by or 0) + 1 == b.id or attack.len) and now <= attack.endAt then -- giật xích: cả hai con cùng ghì
		local u
		if now < attack.hitAt then
			u = (now - attack.startAt) / (attack.hitAt - attack.startAt)
		else
			u = 1 + (now - attack.hitAt) / math.max(0.01, attack.endAt - attack.hitAt)
		end
		b.heldName = nil
		local clip = DT.lay(V.id, attack.name)
		return clip and DT.theoU(clip, math.clamp(u, 0, 2)) or Poses.eval(set[attack.name], math.clamp(u, 0, 2)), 34
	end
	if b.id == 1 or V.cfg.PAIR or V.cfg.BONG then
		if V.state == "stagger" then
			return held(b, "Choang", now), 9
		elseif V.state == "daze" then
			return held(b, set.Loang and "Loang" or "Choang", now), 9
		elseif V.doiAt and now < V.doiAt + V.cfg.ROAR then
			b.heldName = nil
			local gio = now - V.doiAt
			return Poses.eval(set.DoiDang, math.clamp(gio < V.cfg.DOI_DANG and gio / V.cfg.DOI_DANG or 1 + (gio - V.cfg.DOI_DANG) / (V.cfg.ROAR - V.cfg.DOI_DANG), 0, 2)), 14
		elseif V.state == "roar" or V.state == "wake" then
			return held(b, "Gam", now), 8
		elseif V.state == "dead" then
			return held(b, "Nga", now), 5
		end
	end
	b.heldName = nil
	if DT.co(V.id) then
		local di, dung = DT.lay(V.id, "Di"), DT.lay(V.id, "Dung")
		if di and b.pace > 0.15 then
			return DT.theoVong(di, b.walk / (b.groups.ChanTT and VONG_DI.thu or VONG_DI.nguoi)), 12
		elseif dung then
			local p = DT.theoGiay(dung, now + b.id * 0.86, true) -- hai con chó lệch nhịp nhau
			if not di then -- chưa có động tác đi thì mượn nhịp chân cũ, đứng lại là hết
				if b.groups.ChanTT then
					local s = math.sin(b.walk * 0.75) * b.pace
					DT.themGoc(p, { ChanTT = { s * 34, 0, 0 }, ChanSP = { s * 30, 0, 0 }, ChanTP = { -s * 34, 0, 0 }, ChanST = { -s * 30, 0, 0 }, cao = math.abs(s) * 0.35 })
				elseif b.groups.ChanTrai then
					local s = math.sin(walk * 1.1) * b.pace
					DT.themGoc(p, { ChanTrai = { s * 26, 0, 0 }, ChanPhai = { -s * 26, 0, 0 }, cao = math.abs(s) * 0.25 })
				end
			end
			return p, 12
		end
	end
	if set["Dung" .. V.pha] then -- mỗi pha một thế đứng
		set = { Dung = set["Dung" .. V.pha] }
	end
	local p = Poses.eval(set.Dung, #set.Dung > 1 and (now * 0.7 + b.id * 0.6) % 2 or 0)
	if b.groups.ChanTT then -- bốn chân: chéo nhau từng đôi, đứng yên thì chân thẳng
		local s = math.sin(b.walk * 0.75) * b.pace
		p.ChanTT, p.ChanSP = { s * 34, 0, 0 }, { s * 30, 0, 0 }
		p.ChanTP, p.ChanST = { -s * 34, 0, 0 }, { -s * 30, 0, 0 }
		p.cao = (p.cao or 0) + math.abs(s) * 0.35
	end
	if b.groups.ChanTrai then
		local s = math.sin(walk * 1.1)
		p.ChanTrai, p.ChanPhai = { s * 26, 0, 0 }, { -s * 26, 0, 0 }
		p.cao = math.abs(s) * 0.25
	end
	return p, 12
end

-- khung cả người: chỗ đứng, hướng quay, nhấc lên hạ xuống (động tác mới thì nghiêng được cả người)
local function baseOf(b): CFrame
	if b.cur.CaNguoi then
		return CFrame.new(b.pos) * CFrame.Angles(0, b.yaw, 0) * b.cur.CaNguoi.cf
	end
	return CFrame.new(b.pos + Vector3.new(0, b.cur.cao or 0, 0)) * CFrame.Angles(0, b.yaw, 0)
end

-- dựng một thân tại chỗ của nó, trả về khung của từng bộ phận
local function pose(b, now: number, dt: number)
	local cur = b.cur
	if now >= V.freezeUntil then
		local want, rate = wantPose(b, now)
		local a = 1 - math.exp(-rate * dt)
		for _, n in b.order do
			local w, c = want[n], cur[n] or { 0, 0, 0 }
			if want.dongTac or c.cf then
				DT.khop(c, w, want.dongTac, a) -- CFrame luôn đi đường ngắn, vòng gương cũng vậy
				cur[n] = c
			else
				w = w or { 0, 0, 0 }
				local turns = n == "Vong" and 360 * math.round((w[3] - c[3]) / 360) or 0 -- vòng gương xoay tròn: đi đường ngắn, khỏi quay ngược
				cur[n] = { c[1] + (w[1] - c[1]) * a, c[2] + (w[2] - c[2]) * a, c[3] + turns + (w[3] - c[3] - turns) * a }
			end
		end
		DT.caNguoi(cur, want, a)
	end
	local base = baseOf(b)
	local foot = CFrame.new(b.pos) * CFrame.Angles(0, b.yaw, 0) -- gốc cây, ụ bùn bám đất: thân nhấp nhô, gốc thì không
	local world = {}
	if now >= V.chuongTill then
		V.chuong, V.chuongTill = 0, math.huge
	end
	local pha, chuong = "pha" .. math.min(V.pha, 2), "chuong" .. V.chuong
	for _, n in b.order do
		local g, r = b.groups[n], cur[n] or { 0, 0, 0 }
		local dad = art.CHA[n]
		local up = dad and world[dad]
		local cf = (up and up * b.groups[dad].pivot:ToObjectSpace(g.pivot) or (n == "Goc" and foot or base) * g.pivot) * DT.khung(r)
		world[n] = cf
		local only = art.HIEN and art.HIEN[n] -- binh khí của pha khác thì cất đi
		local cat = only and not only[V.pha]
		for i, off in g.offs do
			local h = g.hien[i]
			b.cfs[g.from + i] = (cat or h and h ~= pha and h ~= chuong) and AWAY or cf * off
		end
	end
	workspace:BulkMoveTo(b.parts, b.cfs, Enum.BulkMoveMode.FireCFrameChanged)
	return world, base
end

-- sợi xích: võng giữa hai cổ, giật thì căng thẳng. Một con ngã thì con kia kéo lê đầu xích, quay xích là vung tròn quanh người
local function drawChain(now: number)
	local n, one = #chain, lead()
	local neck = art.CO
	local function at(b): Vector3
		return (baseOf(b) * CFrame.new(neck[1], neck[2], neck[3])).Position
	end
	local from, to, sag = at(one), nil, 0
	local other = bodies[one.id == 1 and 2 or 1]
	if other.fallen then
		local a = attack and V.cfg.ATTACKS[attack.name].alone and attack or nil
		if a and now > a.startAt + 0.25 and now < a.hitAt + 0.5 then
			local spin = (now - a.startAt) * (now < a.hitAt and 9 or 15)
			tail = one.pos + Vector3.new(math.sin(spin), 0, math.cos(spin)) * V.cfg.ATTACKS[a.name].range * (now < a.hitAt and 0.55 or 0.95) + Vector3.new(0, 2.4, 0)
		else
			local d = (tail - one.pos) * Vector3.new(1, 0, 1)
			if d.Magnitude > 10 then
				d = d.Unit * 10
			end
			tail = one.pos + d + Vector3.new(0, 0.25, 0)
			sag = 2.4
		end
		to = tail
	else
		to = at(other)
		local taut = attack and attack.len and now > attack.startAt + 0.35 and now < attack.hitAt + 0.35
		sag = taut and 0.15 or math.clamp(V.cfg.PAIR.chain + 4 - (to - from).Magnitude, 1, 12) * 0.3
	end
	local floor = V.origin().Y + 0.2
	local function point(i: number): Vector3
		local u = i / n
		local p = from:Lerp(to, u) - Vector3.new(0, sag * 4 * u * (1 - u), 0)
		return Vector3.new(p.X, math.max(floor, p.Y), p.Z)
	end
	for i, p in chain do
		local a, b = point(i - 1), point(i)
		local gap = (b - a).Magnitude
		p.Size = Vector3.new(p.Size.X, p.Size.Y, math.max(0.3, gap * 1.15))
		p.CFrame = gap > 0.01 and CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, 0, i % 2 * math.pi / 2) or AWAY
	end
end

function V.step(now: number, dt: number)
	local real = bodies[1]
	if not real or V.state == "none" then
		return
	end
	if V.doiAt and V.pha == 1 and now >= V.doiAt + V.cfg.DOI_DANG then
		V.pha = 2
		Fx.play("SongDat", V.pos + Vector3.new(0, 1, 0), "Gam_" .. V.id)
		Fx.kick(0.9)
	end
	local origin, k = V.origin(), 1 - math.exp(-18 * dt)
	for _, b in bodies do
		if b.on then
			local before = b.pos
			b.pos = before:Lerp(origin + Vector3.new(b.tx, 0, b.tz), k)
			b.yaw += BL.angleDiff(b.yaw, b.tyaw) * k
			local moved = (b.pos - before).Magnitude
			b.walk += moved
			b.pace = (b.pace or 0) + (math.clamp(moved / math.max(dt, 1e-3) / 8, 0, 1) - (b.pace or 0)) * math.min(1, dt * 10)
			if b == real then
				walk += moved
			end
		end
	end
	V.pos, V.yaw = lead().pos, lead().yaw

	-- giờ hiện hình tính theo đồng hồ chung, không chờ gói tin
	local gone
	if attack then
		gone = V.cfg.ATTACKS[attack.name].hide == true and now < attack.hitAt - V.cfg.SHOW_BEFORE
	else
		gone = V.state == "hidden"
	end
	if gone ~= V.hidden then
		V.hidden = gone
		if gone then
			park(real)
		else
			table.clear(real.cur)
			Fx.play("HienRa", real.pos + Vector3.new(0, 4, 0))
		end
	end
	if shadow then
		local off = gone or V.state == "dead"
		disc(shadow[2], real.pos + Vector3.new(0, off and -300 or 0.06, 0), 5.6)
		disc(shadow[1], real.pos + Vector3.new(0, off and -300 or 0.1, 0), 5.1)
	end
	local who = attack and bodies[(attack.by or 0) + 1]
	for _, b in bodies do
		if b.on and not (gone and b == real) then
			local world, base = pose(b, now, dt)
			-- sắp trúng: mắt loé + tiếng
			if b == who and not warned and now < attack.hitAt and attack.hitAt - now < 0.45 then
				warned = true
				local mat = MAP == 3 and art.MAT_3 or art.MAT
				Fx.play("BaoDon", ((world[mat[1]] or base) * CFrame.new(mat[2], mat[3], mat[4])).Position)
			end
		end
	end
	if chain then
		drawChain(now)
	end
	for i = #marks, 1, -1 do
		local m = marks[i]
		if not m.step(now) then
			for _, p in m.parts do
				Fx.give(p)
			end
			table.remove(marks, i)
		end
	end
end

return V
