-- Client: bấm nút -> chạy luật ngay tại máy cho mượt -> gửi server. Server trả kết quả thật.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local C = require(Shared.CombatConfig)
local L = require(Shared.CombatLogic)
local Rung = require(Shared.RungLogic)
local B = require(Shared.BossConfig)
local D = require(Shared.DownLogic)
local Theme = require(Shared.Theme)
local Chat = require(Shared.ChatLogic)
local Lang = require(Shared.Lang)
local Net = require(script.Parent.Net)
local Fx = require(script.Parent.Fx)
local Boss = require(script.Parent.BossView)
local View = require(script.Parent.PlayerView)
local Hud = require(script.Parent.Hud)
local RunView = require(script.Parent.RunView)
local FogView = require(script.Parent.FogView)
local MobView = require(script.Parent.MobView)
local LootView = require(script.Parent.LootView)
local BagUi = require(script.Parent.BagUi)
local MateView = require(script.Parent.MateView)
local SanhView = require(script.Parent.SanhView)
local SuKienView = require(script.Parent.SuKienView)
local CoQuanView = require(script.Parent.CoQuanView)
local MayQuay = require(script.Parent.MayQuay)
local TranView = require(script.Parent.TranView)
local CoQuanRungView = require(script.Parent.CoQuanRungView)
local CoQuanDamView = require(script.Parent.CoQuanDamView)
local DoiDat = require(script.Parent.DoiDat)
local BuaLuat = require(game:GetService("ReplicatedStorage").Shared.BuaLuat)
local DiChuyen = require(game:GetService("ReplicatedStorage").Shared.DiChuyenLogic)
local BuonRongView = require(script.Parent.BuonRongView)
local NuocView = require(script.Parent.NuocView)
local NhanVatView = require(script.Parent.NhanVatView)
local Controls = require(script.Parent.Controls)
local AmThanh = require(script.Parent.AmThanh)
local CaiDat = require(script.Parent.CaiDat)
local HuongDan = require(script.Parent.HuongDan)
local DiChuyenMap = require(script.Parent.DiChuyenMap)
local MucHinh = require(script.Parent.MucHinh)

L.WEAPONS = require(Shared.Weapons)
L.HEROES = require(Shared.NhanVat).TABLE

local me = Players.LocalPlayer
local f = L.new(Net.now())
local buffer = nil -- { kind, till }
local held = {}
local locked = CaiDat.to.tuKhoa -- khóa boss
local mobId = nil -- con quái đang khóa
local running, movingSince, sprintSent = false, 0, false
local dash = nil -- { dir, startAt, till, speed }
local heavyFor = nil
local canJump, jumpHum = true, nil
local aid = nil -- đang vung để cứu ai: { root, pos, radius, act }. Còn vung thì còn quay về họ
local wonAt = -1e9 -- chữ thắng trận đang hiện thì đừng đè chữ khác lên
local figId = nil -- boss đang tách hình: đang nhắm hình nào (số thứ tự của BossView, không nói hình đó thật hay giả)
local roaming = false -- có chạy cả trận (map, sảnh) hay chỉ trận boss riêng
local BOSS_NEAR, MOB_LOCK, MOB_LOSE = 15, 48, 62
local AID = 9.5 -- đồng đội gục trong tầm này thì bấm Đánh là quay sang cứu

local function parts()
	local c = me.Character
	local r, h = c and c:FindFirstChild("HumanoidRootPart"), c and c:FindFirstChildOfClass("Humanoid")
	return r, h
end
-- tắt trạng thái ngã: lăn mạnh vào tường mà bị ngã là văng đi, mất điều khiển
local function steady(char: Model)
	local hum = char:WaitForChild("Humanoid", 10)
	if hum and hum:IsA("Humanoid") then
		hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
		hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
	end
end
me.CharacterAdded:Connect(steady)
DoiDat.start()
MucHinh.start()
-- nút Reset của Roblox hồi đầy máu mà không bị phạt: tắt. Danh sách người chơi che bản đồ nhỏ: tắt
task.spawn(function()
	local sg = game:GetService("StarterGui")
	sg:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
	while not pcall(sg.SetCore, sg, "ResetButtonCallback", false) do
		task.wait(0.5)
	end
end)
if me.Character then
	task.spawn(steady, me.Character)
end
-- khung chat của Roblox nằm đè lên thanh máu: PC dời xuống góc dưới, điện thoại thì chỉ để bong bóng chat trên đầu
task.spawn(function()
	local win = game:GetService("TextChatService"):WaitForChild("ChatWindowConfiguration", 20)
	if win and win:IsA("ChatWindowConfiguration") then
		win.VerticalAlignment = Enum.VerticalAlignment.Bottom
		win.HeightScale = 0.7
		win.Enabled = not Hud.touch
	end
end)

-- lực đẩy khi né / nhích tới: dùng LinearVelocity để đi đúng quãng đường ở mọi mức khung hình
local pusher: LinearVelocity? = nil
local dayLuc = nil -- quái đang đẩy hay hút mình: { v, till, hut }
local function push(root: BasePart, v: Vector3?, manh: boolean?)
	if not pusher or pusher.Parent ~= root then
		local lv = Instance.new("LinearVelocity")
		lv.Name = "DayNguoi"
		lv.Attachment0 = root:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", root)
		lv.RelativeTo = Enum.ActuatorRelativeTo.World
		lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
		lv.PrimaryTangentAxis, lv.SecondaryTangentAxis = Vector3.xAxis, Vector3.zAxis
		lv.MaxForce, lv.Enabled, lv.Parent = root.AssemblyMass * 1200, false, root -- đủ để bật đi ngay, không đủ để húc văng khi vướng tường
		pusher = lv
	end
	local lv = pusher :: LinearVelocity
	if v then
		-- bị đẩy lúc đang đứng yên thì chân Humanoid ghì lại rất khỏe, phải mạnh hơn hẳn lúc né mới đi đủ quãng
		lv.MaxForce = root.AssemblyMass * (manh and 12000 or 1200)
		lv.PlaneVelocity = Vector2.new(v.X, v.Z)
	end
	lv.Enabled = v ~= nil
end

local function bossUp()
	return Boss.state ~= "none" and Boss.state ~= "dead"
end
local function flat(root, pos: Vector3): Vector3
	return Vector3.new(pos.X - root.Position.X, 0, pos.Z - root.Position.Z)
end
-- mục tiêu đang khóa: { pos, radius, boss = true? }
local BOSS = { pos = Vector3.zero, radius = B.RADIUS, boss = true }
-- boss, hoặc lúc tách hình là hình đang nhắm. Chưa nhắm hình nào, hình đó tan, hoặc đang bỏ khóa: lấy hình gần nhất
local function bossFoe()
	BOSS.pos, BOSS.radius = Boss.pos, Boss.cfg.RADIUS
	local list, root = Boss.targets(), parts()
	if #list < 2 or not root then
		figId = nil
		return BOSS
	end
	local best, gap = nil, math.huge
	for _, k in list do
		local d = flat(root, k.pos).Magnitude
		if locked and k.id == figId then
			best = k
			break
		elseif d < gap then
			best, gap = k, d
		end
	end
	figId, BOSS.pos = best.id, best.pos
	return BOSS
end
-- nút KHÓA lúc tách hình: đang bỏ khóa thì khóa hình gần nhất, đang khóa thì chuyển sang hình kế theo chiều xoay quanh mình
local function nextFigure(root)
	local at = bossFoe().pos
	if not locked then
		locked = true
		return
	end
	local from = math.atan2(at.X - root.Position.X, at.Z - root.Position.Z)
	local best, turn = figId, math.huge
	for _, k in Boss.targets() do
		local a = (math.atan2(k.pos.X - root.Position.X, k.pos.Z - root.Position.Z) - from) % (2 * math.pi)
		if k.id ~= figId and a < turn then
			best, turn = k.id, a
		end
	end
	figId = best
end
-- đang gục, chờ cứu: bò được, máy quay tự do. f.dead mà không phải thế này là chết hẳn
local function crawling(): boolean
	return f.dead and me:GetAttribute("ChoCuu") == true
end
local function focus()
	if crawling() then
		return nil
	end
	if bossUp() then
		return locked and bossFoe() or nil
	end
	local m = mobId and MobView.get(mobId)
	return m and not m.dead and m or nil
end
-- boss có từ 2 thân: thân đang giơ đòn mà nằm ngoài khung nhìn thì cho mũi tên chỉ về nó, máy quay giữ nguyên.
-- Trả về hướng trên màn (0 = lên) tính từ chỗ mình đứng. Chỉ dò trong Boss.targets(): thân đã tan thì thôi,
-- đừng dùng Boss.bodyPos vì nó trả về chỗ hình thật, lộ mất Nữ Hoàng
local function threat(root, now: number): number?
	local e, list = Boss.attack(), Boss.targets()
	if not e or not root or f.dead or #list < 2 or now >= e.hitAt then
		return nil
	end
	for _, k in list do
		if k.id == (e.by or 0) + 1 then
			local cam = workspace.CurrentCamera
			local _, seen = cam:WorldToViewportPoint(k.pos + Vector3.new(0, Boss.cfg.DOT, 0))
			if seen then
				return nil
			end
			local to, right = flat(root, k.pos), cam.CFrame.RightVector
			return math.atan2(to:Dot(right), to:Dot(Vector3.yAxis:Cross(right)))
		end
	end
	return nil
end
-- đánh vào ai: con đang khóa, boss, hoặc con quái gần nhất phía đang đi / đang nhìn
local function prey(root, hum)
	local t = focus()
	if t or bossUp() then
		return t or bossFoe()
	end
	local dir = hum.MoveDirection.Magnitude > 0.1 and hum.MoveDirection or root.CFrame.LookVector
	local hero = L.hero(f)
	local straw = RunView.stage == "lobby" and roaming and SanhView.straw() -- người rơm ở sảnh
	if straw then
		local to = flat(root, straw.pos)
		local cam = workspace.CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)
		local seen = to.Magnitude > 0.1 and cam.Magnitude > 0.1 and to.Unit:Dot(cam.Unit) > 0.7
		return (to.Magnitude < 13 or hero and hero.shot and seen and to.Magnitude < hero.Ban.range) and straw or nil
	end
	if hero and hero.shot then -- cung: nhắm theo hướng máy quay, xa hơn nhiều
		local far = MobView.nearest(root.Position, 8) or MobView.nearest(root.Position, hero.Ban.range, workspace.CurrentCamera.CFrame.LookVector)
		if far then
			return far
		end
	end
	local near = MobView.nearest(root.Position, 13, dir) or MobView.nearest(root.Position, 8)
	return near
end
local function lockMob(root, range: number, look: Vector3?)
	local m = MobView.nearest(root.Position, range, look)
	mobId = m and m.id or nil
end

local LEARN = { light = "danh", heavy = "danh", shot = "danh", finish = "ketlieu", dodge = "ne", heal = "binh", skill = "kynang", ult = "chieucuoi" } -- làm việc nào thì khỏi gợi ý việc đó
local function try(kind: string): boolean
	local root, hum = parts()
	if not root or not hum then
		return false
	end
	local now = Net.now()
	local foe = prey(root, hum)
	local away = foe and flat(root, foe.pos) or Vector3.zero
	local ally = nil
	local thick = bossUp() and Boss.cfg.RADIUS - B.RADIUS or 0 -- tầm vũ khí đo với thân dày B.RADIUS
	if kind == "light" or kind == "heavy" then
		if bossUp() and Boss.state == "stagger" and not Boss.finished and away.Magnitude <= C.RANGE.finish + thick then
			kind = "finish"
		else
			-- đồng đội gục nằm gần hơn địch thì đánh về phía họ, dù đang khóa ai
			local kit = L.kit(f)
			local mate, gap = MateView.nearestDown(root.Position, math.max(AID, D.reach(kit.range[kind] or C.RANGE[kind]) - 0.5))
			if mate and (not foe or gap < away.Magnitude) then
				ally = { root = mate, pos = mate.Position, radius = 1 }
				foe, away = ally, flat(root, mate.Position)
			end
			-- Thợ Săn: địch ở ngoài tầm tay thì nút Đánh thành bắn cung
			local hero = L.hero(f)
			local edge = foe and away.Magnitude - foe.radius or 0
			if hero and hero.shot and foe and not ally and edge > hero.Ban.near and edge <= hero.Ban.range + 4 then
				kind = "shot"
			end
		end
	end
	local act, why = L.start(f, kind, now)
	if not act then
		if why == "charge" and root then
			Fx.number(root.Position + Vector3.new(0, 4, 0), Lang.get("R_charge"), Theme.VIEN)
		end
		return why ~= "busy" and why ~= "stun"
	end
	running, sprintSent = false, false
	if ally then
		ally.act = act
	end
	aid = ally
	HuongDan.did(ally and "cuu" or LEARN[kind])
	View.hold(me, nil)
	View.play(me, act)
	AmThanh.act(me, act)
	if kind == "dodge" then
		local dir = hum.MoveDirection
		if dir.Magnitude < 0.1 then
			dir = -root.CFrame.LookVector
		end
		dir = Vector3.new(dir.X, 0, dir.Z).Unit
		dash = { dir = dir, startAt = now, till = now + 0.45, speed = C.DODGE.distance / 0.45 }
		Fx.play("NeBui", root.Position - Vector3.new(0, 2.5, 0), false)
	elseif act.move.damage and foe and foe.id and not mobId and Hud.touch and CaiDat.to.tuKhoa then
		mobId = foe.id -- điện thoại: bắt đầu đánh là tự khóa
	end
	local cast = kind == "skill" or kind == "ult"
	if (kind == "shot" or cast and away.Magnitude < 46) and foe and away.Magnitude > 0.05 then
		root.CFrame = CFrame.lookAt(root.Position, root.Position + away)
	elseif act.move.damage and foe and away.Magnitude < BOSS_NEAR + thick and away.Magnitude > 0.05 then
		-- tự hướng về boss, nhích tới một chút nếu còn xa
		root.CFrame = CFrame.lookAt(root.Position, root.Position + away)
		local stop = foe.radius + 2.5
		if away.Magnitude > stop + 0.5 then
			dash = { dir = away.Unit, startAt = now, till = act.hitAt, speed = math.min(ally and 26 or 18, (away.Magnitude - stop) / math.max(0.1, act.hitAt - now)) }
		end
	end
	local look = root.CFrame.LookVector
	Net.send("act", kind, now, math.atan2(-look.X, -look.Z)) -- gửi hướng đánh: chờ nhân vật xoay tới server thì trễ mất
	return true
end

local function press(kind: string)
	if not try(kind) then
		buffer = { kind = kind, till = Net.now() + C.BUFFER }
	end
end

-- giơ đỡ thì quay về ai. Không khóa ai: con sắp đánh mình, không thì con gần nhất
local function guardFoe(root, hum, now: number)
	local foe = focus()
	if not foe and not bossUp() then
		local _, who = MobView.nextHit(now)
		foe = who or prey(root, hum)
	end
	return foe
end

local function guard(down: boolean)
	local now = Net.now()
	if down then
		if L.guardDown(f, now) then
			View.stop(me)
			View.hold(me, "guard")
			HuongDan.did("do")
			local root, hum = parts()
			local foe = root and hum and guardFoe(root, hum, now)
			local to = foe and flat(root, foe.pos) or root and root.CFrame.LookVector
			Net.send("guard", true, now, to and to.Magnitude > 0.1 and math.atan2(-to.X, -to.Z) or nil) -- gửi hướng sắp xoay tới, như lúc đánh
			return true
		end
		return false
	end
	if f.guard then
		L.guardUp(f, now)
	end
	Net.send("guard", false, now) -- luôn báo: có lúc máy mình đã thôi đỡ mà server còn tưởng đang đỡ
	View.hold(me, nil)
	return true
end

-- PC: bấm chuột trúng nút trên màn thì không phải là đánh
local uis, gs = game:GetService("UserInputService"), game:GetService("GuiService")
local function onButton(): boolean
	if uis:GetLastInputType() == Enum.UserInputType.Touch then
		return false -- hỏi thứ vừa bấm: laptop màn cảm ứng vẫn dùng chuột
	end
	local at = uis:GetMouseLocation() - gs:GetGuiInset()
	for _, g in me.PlayerGui:GetGuiObjectsAtPosition(at.X, at.Y) do
		if g.Visible and (g:IsA("GuiButton") or g.Active) then
			return true
		end
	end
	return false
end

local chatBar = game:GetService("TextChatService"):FindFirstChildOfClass("ChatInputBarConfiguration")
local function typing(): boolean
	return uis:GetFocusedTextBox() ~= nil or chatBar ~= nil and chatBar.IsFocused
end

local function onDown(name: string, fake: boolean?)
	if not fake and typing() then
		return
	end
	if name == "Danh" and not fake and onButton() then
		return
	end
	if BagUi.isOpen() and name ~= "Ne" and name ~= "Do" then
		return -- đang mở túi: chỉ còn né và đỡ
	end
	held[name] = Net.now()
	if name == "Danh" then
		press("light")
		heavyFor = Net.now() -- còn giữ khi đòn nhẹ xong thì nối đòn nặng
	elseif name == "Nang" then
		press("heavy")
	elseif name == "KyNang" then
		press("skill")
	elseif name == "ChieuCuoi" then
		press("ult")
	elseif name == "Ne" then
		press("dodge")
	elseif name == "Binh" then
		press("heal")
	elseif name == "Khoa" then
		if bossUp() then
			local root = parts()
			if root and #Boss.targets() > 1 then
				nextFigure(root)
			else
				locked = not locked
			end
		elseif mobId then
			mobId = nil
		else
			local root = parts()
			if root then
				lockMob(root, MOB_LOCK, workspace.CurrentCamera.CFrame.LookVector)
			end
		end
	elseif name == "Doi" then
		Net.send("swap", nil, Net.now())
	end
end
local function onUp(name: string)
	held[name] = nil
	if name == "Danh" then
		heavyFor = nil
	elseif name == "Do" then
		guard(false)
	end
end
Controls.start(Hud.gui, Hud.buttons, onDown, onUp)
-- chuyển cửa sổ hoặc gõ chat lúc đang giữ nút thì coi như đã nhả
local function releaseAll()
	for name in table.clone(held) do
		onUp(name)
	end
end
uis.WindowFocusReleased:Connect(releaseAll)
uis.TextBoxFocused:Connect(releaseAll)

-- bảng thử: server chỉ gắn Dev cho người được dùng (trong Studio, hoặc chủ game)
local function devPanel()
	if not Hud.dev and me:GetAttribute("Dev") == true then
		Hud.devPanel(Net.setLag, function()
			Net.send("again")
		end, function()
			Net.send("toboss")
		end)
	end
end
me:GetAttributeChangedSignal("Dev"):Connect(devPanel)
devPanel()
CaiDat.listen(function(key, v)
	if key == "tuKhoa" then
		locked = v
		mobId = v and mobId or nil
	end
end)
local ctx = {
	Net = Net, Hud = Hud, Fx = Fx, Theme = Theme, Lang = Lang, me = me, now = Net.now,
	root = function()
		return (parts())
	end,
}
RunView.start(ctx)
local mateCtx = table.clone(ctx)
mateCtx.Fx = AmThanh.fx(Fx, { DoChuan = "CuuDay" })
MateView.start(mateCtx)
roaming = ReplicatedStorage:WaitForChild("Mang"):GetAttribute("ChaySuong") == true
if roaming then
	-- vài hiệu ứng dùng chung hình nhưng phải kêu khác: quái giơ đòn khác boss, đồ nhặt được khác đỡ chuẩn
	local own = {
		[MobView] = { BaoDon = "QuaiGio", BossChet = "QuaiChet", TanTro = "QuaiChet", NeBui = "QuaiChet" },
		[LootView] = { other = false }, -- AmThanh tự nghe kênh DoCap
		[SuKienView] = { HienRa = "SK_KeSan" },
	}
	-- quái đẩy, hút: cộng thêm một lực trong giay giây, đang lăn thì thôi
	ctx.day = function(dir: Vector3, nhanh: number, giay: number)
		dayLuc = { v = dir * nhanh, till = Net.now() + giay + 0.06, hut = giay > 0.5 }
	end
	for _, v in { FogView, MobView, LootView, BagUi, SanhView, SuKienView, DiChuyenMap, CoQuanView, CoQuanRungView, CoQuanDamView, BuonRongView, NuocView, TranView } do
		local c = table.clone(ctx)
		c.Fx = own[v] and AmThanh.fx(Fx, own[v]) or Fx
		v.start(c)
	end
end
do
	local c = table.clone(ctx)
	c.Boss, c.RunView, c.FogView, c.BagUi, c.roaming = Boss, RunView, FogView, BagUi, roaming
	c.MobView, c.MateView, c.SanhView, c.CoQuanView, c.Controls = MobView, MateView, SanhView, CoQuanView, Controls
	AmThanh.start(c)
	if roaming then
		c.f = function()
			return f
		end
		c.hero = function()
			return L.hero(f)
		end
		HuongDan.start(c)
	end
end

-- vừa hết máu: gục (chờ cứu) hay chết hẳn thì cũng bỏ mọi thứ đang làm dở
local function fall(d)
	f.act, f.guard, f.sprint, buffer, dash, heavyFor, aid, mobId = nil, false, false, nil, nil, nil, nil, nil
	local hum = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = 0 -- hạ ngay, đợi khung sau thì còn trượt một khung bằng tốc độ đi thường
	end
	View.stop(me)
	if BagUi.isOpen() then
		BagUi.close()
	end
	local root = parts()
	if root then
		AmThanh.play("NgaXuong", root.Position)
	end
	if d.died or not (d.down or crawling()) then
		Hud.banner(Lang.get("B_dead"), 2.5, Theme.MAU_CHU)
	else
		Hud.banner(Lang.get(#Players:GetPlayers() > 1 and "B_DOI_MINH_GUC" or "B_DOI_MOT_MINH"), 2.5, Theme.MAU_CHU)
	end
end

-- được gọi dậy tại chỗ: giữ chỉ số và số bình, máu server đã gửi kèm
local function rise(d, root: BasePart?)
	L.wake(f, Net.now(), D.WAKE_HP, D.WAKE_INVULN)
	f.hp, f.stamina, f.flasks = d.hp, d.stamina, d.flasks
	buffer, dash, heavyFor, aid, running, sprintSent = nil, nil, nil, nil, false, false
	View.stop(me)
	View.hold(me, nil)
	if root then
		Fx.play("HoiMau", root.Position)
	end
	if Net.now() - wonAt > 6 then
		Hud.banner(Lang.get("B_DOI_MINH_DAY"), 2, Theme.KET_LIEU)
	end
end

-- phần nhân vật server gửi kèm mỗi tin "me". Vừa bấm xong mà tin cũ tới thì giữ con số của mình
local function takeHero(nv, force: boolean?)
	local now, hero = Net.now(), L.hero(f)
	local root = parts()
	if not hero then
		return
	end
	local fresh = not force and f.act ~= nil and now - f.act.startAt < 0.6 and f.act.kind or nil
	if fresh ~= "skill" then
		f.skillAt, f.mask, f.seal = nv.skillAt, nv.mask, nv.seal
	end
	if fresh ~= "ult" then
		if nv.ult >= 100 and f.ult < 100 and RunView.stage ~= "lobby" and root then
			Fx.number(root.Position + Vector3.new(0, 5, 0), Lang.get("TB_CC_DAY"), Theme.KET_LIEU)
			AmThanh.play("ChieuDay", root.Position)
		end
		f.ult = nv.ult
	end
	if nv.ambush > now and f.ambush < now and root then
		Fx.number(root.Position + Vector3.new(0, 5.5, 0), Lang.get("R_ambush"), Theme.KET_LIEU)
	end
	if hero.shot and nv.focus >= hero.Ban.need and f.focus < hero.Ban.need and root then
		Fx.number(root.Position + Vector3.new(0, 5, 0), Lang.get("R_focus"), Theme.KET_LIEU)
	end
	f.focus, f.ambush, f.shield, f.haste, f.firm = nv.focus, nv.ambush, nv.shield, nv.haste, nv.firm
	if f.regen ~= nv.regen then
		L.settle(f, now)
		f.regen = nv.regen
	end
end

-- trúng điểm yếu: số tô màu của chất, thêm mũi tên lên. Bị kháng: số xám, mũi tên xuống
local function hitText(n: number, yeu: number?): string
	return n .. (yeu == 1 and " ▲" or yeu == -1 and " ▼" or "")
end
local function hitColor(h)
	return h.yeu == 1 and Chat.MAU[h.chat] or h.yeu == -1 and Theme.VIEN or nil
end
-- trạng thái vừa phát tác: chữ to, số sát thương cùng màu, hiệu ứng Chat_<tên>
local function burst(chat: string, dealt: number, at: Vector3)
	Fx.number(at + Vector3.new(0, 2, 0), Lang.get("CHN_" .. chat), Chat.MAU[chat], true)
	if dealt > 0 then
		Fx.number(at, tostring(dealt), Chat.MAU[chat], true)
	end
	Fx.play("Chat_" .. chat, at - Vector3.new(0, 3, 0))
end

local RESULT = { dodge = "R_dodge", parry = "R_parry", block = "R_block", guardbreak = "R_guardbreak" }
Net.onEvent(function(name, d)
	local root = parts()
	if name == "boss" then
		Boss.event(d)
		if d.type == "stagger" then
			HuongDan.did("phathe")
			Hud.banner(Lang.get("B_stagger"), 1.6, Theme.KET_LIEU)
		elseif d.type == "roar" then
			Hud.banner(Lang.get("B_ROAR_" .. Boss.id .. (d.phase > 2 and d.phase or "")), 1.6, Theme.KET_LIEU)
		elseif d.type == "split" then
			Hud.banner(Lang.get("B_TACH"), 2, Theme.CHU)
		elseif d.type == "reveal" then
			Hud.banner(Lang.get("B_LO_HINH"), 1.6, Theme.KET_LIEU)
		elseif d.type == "shatter" then
			Fx.number(Boss.origin() + Vector3.new(d.x, 9, d.z), Lang.get("R_VO"), nil, true)
		end
	elseif name == "fight" then
		mobId = nil
		figId = nil
		Boss.reset(d.maxHp, d.boss)
	elseif name == "bossMax" then
		Boss.maxHp = d
	elseif name == "roam" then
		mobId, locked = nil, CaiDat.to.tuKhoa
		Boss.clear()
	elseif name == "run" then
		RunView.event(d)
	elseif name == "me" then
		local swapped = d.mods ~= nil and d.mods.hero ~= f.mods.hero -- vừa đổi nhân vật: đòn, giờ hồi của người cũ bỏ hết
		if d.mods and not d.reset then
			L.setMods(f, d.mods)
			if swapped and f.act then
				f.act = nil
				View.stop(me)
			end
		end
		f.hp, f.flasks, f.dead = d.hp, d.flasks, d.dead
		if d.reset then
			f = L.new(Net.now(), d.mods, f)
			f.hp, f.flasks, f.dead = d.hp, d.flasks, d.dead -- nạp lại nhân vật lúc đang gục thì vẫn gục
			running, sprintSent, mobId, aid, heavyFor = false, false, nil, nil, nil
			View.stop(me)
			View.hold(me, nil)
			buffer, dash = nil, nil
		elseif d.rejected then
			f.stamina = d.stamina
			if d.rejected == "guard" then
				f.guard = false
				View.hold(me, nil)
			else
				f.act = nil
				View.stop(me)
			end
		elseif d.result then
			f.stamina = d.stamina
			if root then
				local word = RESULT[d.result]
				if word then
					Fx.number(root.Position + Vector3.new(0, 4, 0), Lang.get(word), d.result == "parry" and Theme.KET_LIEU or Theme.CHU, d.result == "parry")
				end
				local hitFx = d.result == "parry" and "DoChuan" or d.result == "block" and "DoThuong" or nil
				if hitFx then
					Fx.play(hitFx, root.Position + root.CFrame.LookVector * 2)
				elseif d.result ~= "dodge" then
					AmThanh.play(d.result == "guardbreak" and "VoThe" or "TrungMinh", root.Position)
				end
			end
			if d.result == "dodge" then
				BuaLuat.neSat(f, Net.now()) -- Răng Sói: né sát thì chân nhanh
			end
			if d.result == "parry" then
				Fx.kick(0.4)
				Boss.freezeUntil = Net.now() + 0.08
			elseif d.result == "tough" then -- mất máu mà không bị ngắt
				f.sprint = false
				Fx.kick(0.35)
				if root then
					Fx.number(root.Position + Vector3.new(0, 3, 0), "-" .. d.dealt, Theme.DIEM_TRU)
				end
			elseif d.result == "hit" or d.result == "guardbreak" or d.result == "dead" then
				f.act, f.guard, buffer, dash, f.stunUntil = nil, false, nil, nil, math.max(d.stunUntil, Net.now() + 0.1)
				View.stop(me)
				Fx.kick(0.7)
				if root then
					Fx.number(root.Position + Vector3.new(0, 3, 0), "-" .. d.dealt, Theme.MAU)
				end
			end
		elseif d.healed and root then
			Fx.play("HoiMau", root.Position)
		elseif (d.drain == "lua" or d.drain == "nuoc" or d.drain == "doc") and root then
			Fx.number(root.Position + Vector3.new(0, 3, 0), "-" .. d.dealt, Theme.MAU_CHU)
			Fx.kick(0.2)
		end
		if d.nv then
			takeHero(d.nv, d.reset or swapped or d.rejected ~= nil)
		end
		-- cờ down / died / wake đi kèm bất kỳ tin nào ở trên
		if d.wake then
			rise(d, root)
		elseif d.dead and (d.down or d.died or d.result == "dead" or d.drain) then
			fall(d)
		end
	elseif name == "phep" then
		NhanVatView.event(d, Net.now())
	elseif name == "bossHit" and d.kind == "tick" then
		if d.dealt > 0 then
			Fx.number(Boss.bodyPos(d.by) + Vector3.new(0, 5, 0), tostring(d.dealt), Chat.MAU[d.chat] or Theme.VIEN)
		end
	elseif name == "chat" then -- trạng thái phát tác trên boss
		Boss.setChat(d.chat, Net.now(), d.by)
		burst(d.chat, d.dealt, Boss.bodyPos(d.by) + Vector3.new(0, 7, 0))
	elseif name == "bossHit" then
		local foePos = Boss.bodyPos(d.by)
		local at = foePos + Vector3.new(0, 6, 0)
		Fx.number(at, hitText(d.dealt, d.yeu), d.kind == "finish" and Theme.KET_LIEU or hitColor(d), d.kind == "finish")
		local toward = root and (root.Position - foePos) or Vector3.zero
		toward = toward.Magnitude > 0.1 and toward.Unit * (Boss.cfg.RADIUS - 1) or Vector3.zero
		Fx.play(d.kind == "finish" and "KetLieu" or "TrungDon", at + toward - Vector3.new(0, 2, 0))
		if d.userId == me.UserId then
			Boss.freezeUntil = Net.now() + ((d.kind == "light" or d.kind == "shot") and 0.03 or 0.07)
			Fx.kick(d.kind == "finish" and 0.9 or d.kind == "heavy" and 0.35 or 0.12)
		end
	elseif name == "mobHit" then
		local mine = d.userId == me.UserId
		for _, h in d.hits do
			local m = MobView.get(h.id)
			local at = Vector3.new(h.x, h.y + 3, h.z)
			Fx.number(at + Vector3.new(0, 2, 0), hitText(math.floor(h.dealt + 0.5), h.yeu), h.dead and Theme.KET_LIEU or d.kind == "tick" and Chat.MAU[h.chat] or hitColor(h), h.dead)
			if h.no then
				burst(h.no, h.noDau, at + Vector3.new(0, 1, 0))
				MobView.setChat(h.id, h.no, Net.now())
			end
			if d.kind ~= "tick" then
				Fx.play("TrungDon", at)
			end
			if m then
				MobView.flinch(h.id, Net.now())
			end
		end
		if mine and d.kind ~= "tick" then
			Fx.kick(d.kind == "heavy" and 0.35 or 0.12)
		end
	elseif name == "act" then
		local p = Players:GetPlayerByUserId(d.userId)
		if p then
			View.play(p, { kind = d.kind, step = d.step, startAt = d.startAt, hitAt = d.hitAt, freeAt = d.freeAt })
			if p ~= me then
				AmThanh.act(p, d)
			end
		end
	elseif name == "hurt" then
		local p = Players:GetPlayerByUserId(d.userId)
		if p and p ~= me and (d.result == "hit" or d.result == "guardbreak" or d.result == "dead") then
			View.stop(p)
			AmThanh.hush(p)
		end
	elseif name == "rescue" then
		MateView.rescued(d, f.act and f.act.kind, Net.now() - wonAt < 6)
	elseif name == "won" then
		wonAt = Net.now()
		Hud.banner(Lang.get("B_WON_" .. Boss.id), 6, Theme.KET_LIEU)
	elseif name == "wiped" then
		Boss.event({ type = "calm" })
	end
end)
Net.onBeat(Boss.beat)

-- người khác đang đỡ / đã gục
local function watch(p: Player)
	if p ~= me then
		local function show()
			View.hold(p, p:GetAttribute("Guc") and (p:GetAttribute("ChoCuu") and "guc" or "dead") or p:GetAttribute("Do") and "guard" or nil)
		end
		p:GetAttributeChangedSignal("Do"):Connect(show)
		p:GetAttributeChangedSignal("Guc"):Connect(show)
		p:GetAttributeChangedSignal("ChoCuu"):Connect(show)
		p.CharacterAdded:Connect(show)
		show()
	end
end
Players.PlayerAdded:Connect(watch)
for _, p in Players:GetPlayers() do
	watch(p)
end

local function step(dt: number)
	local now = Net.now()
	L.settle(f, now)
	if buffer then
		if now > buffer.till or try(buffer.kind) then
			buffer = nil
		end
	end
	if held.Do and not f.guard and not f.dead then
		guard(true)
	end
	if heavyFor and held.Danh and now - heavyFor > 0.3 and not L.block(f, "heavy", now) then
		heavyFor = nil
		if try("heavy") and f.act and f.act.kind == "shot" then
			heavyFor = now -- giữ nút là bắn liên tục
		end
	end
	local stunned = now < f.stunUntil
	local crawl = crawling()
	if f.dead then
		View.hold(me, crawl and "guc" or "dead")
	elseif stunned then
		View.hold(me, "stun")
	elseif not f.guard then
		View.hold(me, nil)
	end

	local root, hum = parts()
	if root and hum then
		local a = f.act
		local moving = hum.MoveDirection.Magnitude > 0.1
		movingSince = moving and (movingSince > 0 and movingSince or now) or 0
		local free = not (a and now < a.freeAt) and not f.guard and not stunned and not f.dead and moving
		local fighting = me:GetAttribute("GiaoTranh") == true or bossUp()
		-- giữ nút né: đang giao tranh thì chạy nhanh, không ai đánh thì chạy bứt, đều tốn thể lực. Không giữ: ngoài giao tranh đi một lúc là tự chạy
		local paid = free and held.Ne ~= nil and now - held.Ne > 0.35 and (f.sprint or f.stamina >= 15)
		if paid ~= sprintSent then
			sprintSent = paid
			L.setSprint(f, paid, now)
			Net.send("sprint", paid, now)
		elseif paid and not f.sprint then
			sprintSent, held.Ne = false, nil -- hết hơi
		end
		running = free and (f.sprint or not fighting and now - movingSince > C.RUN_AFTER)
		local speed = (running and (f.sprint and not fighting and C.BURST_SPEED or C.RUN_SPEED) or C.WALK_SPEED) * f.mods.speed * BuaLuat.chan(f, now)
		if crawl then
			speed = D.CRAWL
		elseif f.dead or stunned then
			speed = 0
		elseif a and now < a.freeAt then
			speed = a.kind == "heal" and C.HEAL_SPEED or a.kind == "shot" and 9 or a.kind == "skill" and 8 or 4
		elseif f.guard then
			speed = DiChuyen.guardSpeed(f)
		end
		if now < (me:GetAttribute("Cham") or 0) then
			speed *= Rung.HO.k -- sụp hố lá
		end
		hum.WalkSpeed = speed
		local can = not f.dead and not stunned
		if canJump ~= can or jumpHum ~= hum then
			canJump, jumpHum = can, hum
			hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, can)
		end
		if mobId then
			local m = MobView.get(mobId)
			if not m or m.dead then
				mobId = nil
				if CaiDat.to.tuKhoa then
					lockMob(root, 26) -- con này xong thì chuyển sang con gần nhất
				end
			elseif flat(root, m.pos).Magnitude > MOB_LOSE then
				mobId = nil
			end
		end
		local foe = focus()
		if aid and (aid.act ~= f.act or now >= aid.act.freeAt or not aid.root.Parent) then
			aid = nil
		end
		if aid then
			aid.pos = aid.root.Position
			foe = aid -- đang vung để cứu: giữ hướng về đồng đội, không quay lại con đang khóa
		elseif not foe and f.guard and not bossUp() then
			foe = guardFoe(root, hum, now)
		end
		local away = foe and flat(root, foe.pos) or Vector3.zero
		local rolling = a and a.kind == "dodge" and now < a.freeAt
		local swinging = a and a.move.damage and now < a.freeAt -- đang vung thì giữ hướng, không xoay theo cần
		local flying = roaming and DiChuyenMap.step(now, dt, root, hum, not f.dead and not stunned and not rolling)
		local face = foe ~= nil and not f.dead and not rolling and not running and not flying
		hum.AutoRotate = crawl or not face and not f.dead and not stunned and not swinging
		if face and away.Magnitude > 1 then
			local goal = CFrame.lookAt(root.Position, root.Position + away)
			root.CFrame = root.CFrame:Lerp(goal, 1 - math.exp(-16 * dt))
		elseif rolling and dash then
			root.CFrame = CFrame.lookAt(root.Position, root.Position + dash.dir)
		end
		if dash then
			if now >= dash.till then
				dash = nil
			end
		end
		if dayLuc and (now >= dayLuc.till or rolling or f.dead) then
			dayLuc = nil
		end
		if dayLuc and dayLuc.hut then -- hút: kéo lê từ từ, vẫn đi được
			root.CFrame += dayLuc.v * dt
		end
		if dayLuc and not dayLuc.hut then
			push(root, dayLuc.v, true)
		elseif dash then
			push(root, dash.dir * dash.speed)
		elseif pusher and pusher.Enabled then
			push(root, nil)
			root.AssemblyLinearVelocity *= Vector3.new(0.3, 1, 0.3)
		end
		-- thân boss đẩy nhẹ ra (lúc né thì lách qua được)
		if bossUp() and not rolling then
			local wide = Boss.cfg.RADIUS + 0.6
			for _, k in Boss.targets() do
				local body = flat(root, k.pos)
				if body.Magnitude < wide and body.Magnitude > 0.05 then
					root.CFrame += -body.Unit * math.min(wide - body.Magnitude, 24 * dt)
				end
			end
		end
	end
	Boss.step(now, dt)
	NhanVatView.step(now)
	if roaming then
		FogView.step(now, dt)
		MobView.step(now, dt)
		LootView.step(now, dt)
		SanhView.step(now, dt)
		TranView.step(now)
		SuKienView.step(now, dt)
		CoQuanView.step(now, dt)
		CoQuanRungView.step(now, dt)
		CoQuanDamView.step(now, dt)
		BuonRongView.step(now, dt)
		NuocView.step(now, dt)
		HuongDan.step(now)
	end
	RunView.step()
	MateView.step(now, dt)
	AmThanh.step(now, dt, f.act)
	local foe = focus()
	Hud.lock(foe and foe.pos + Vector3.new(0, foe.boss and Boss.cfg.DOT or 3.4, 0) or nil)
	Hud.threat(threat(root, now), now)
	Hud.update(f, Boss)
	Hud.hero(f, L.hero(f), now)
end
RunService:BindToRenderStep("SuongAmLuat", Enum.RenderPriority.Character.Value - 1, step)

-- Boss tách hình: máy quay lùi xa cho thấy chân cả ba. Máy quay của Roblox mỗi khung đều kéo về khoảng cách cũ,
-- nên chỗ đứng xa phải tự nhớ ở farCam rồi trộn vào (pull 0..1), trộn thẳng vào cam.CFrame thì lùi không tới nơi.
local farCam: CFrame?, pull = nil, 0
RunService:BindToRenderStep("SuongAmMay", Enum.RenderPriority.Camera.Value + 1, function(dt)
	local cam = workspace.CurrentCamera
	local root = parts()
	local foe = focus()
	local wide = false
	if root and foe then
		local away = flat(root, foe.pos)
		if away.Magnitude > 1 then
			local dir = away.Unit
			local side = dir:Cross(Vector3.yAxis)
			local head = root.Position + Vector3.new(0, 2.5, 0)
			wide = foe.boss and #Boss.targets() > 1
			local want = -dir * (wide and 24 or 13) + side * 2.2 + Vector3.new(0, wide and 10.5 or 4.5, 0)
			local at = head + want -- vướng tường thì MayQuay lo
			local goal = CFrame.lookAt(at, root.Position:Lerp(foe.pos + Vector3.new(0, foe.boss and Boss.cfg.LOOK or 1.5, 0), foe.boss and 0.55 or 0.45))
			if wide then
				farCam = (farCam or cam.CFrame):Lerp(goal, 1 - math.exp(-8 * dt))
			end
			cam.CFrame = cam.CFrame:Lerp(goal, 1 - math.exp((foe.boss and Boss.hidden and -5 or -10) * dt)) -- boss biến mất: xoay từ từ sang chỗ sắp hiện
		end
	end
	pull = math.clamp(pull + (wide and 3 or -3) * dt, 0, 1)
	if farCam and pull > 0 then
		cam.CFrame = cam.CFrame:Lerp(farCam, pull * pull * (3 - 2 * pull))
	else
		farCam = nil
	end
	if root then
		MayQuay.block(cam, root, dt)
	end
	if Fx.shake > 0.01 then
		local s = Fx.shake * Fx.shake * 0.6
		cam.CFrame *= CFrame.new((math.random() - 0.5) * s, (math.random() - 0.5) * s, 0)
		Fx.shake = math.max(0, Fx.shake - dt * 2.4)
	end
end)

if ReplicatedStorage:WaitForChild("Mang"):GetAttribute("AutoTest") then
	require(script.Parent.AutoTestClient).start({
		press = function(name)
			onDown(name, true)
		end, release = onUp, Net = Net, Boss = Boss, Hud = Hud, Controls = Controls, View = View, Fx = Fx,
		f = function() return f end,
		RunView = RunView, FogView = FogView, MobView = MobView, LootView = LootView, BagUi = BagUi, MateView = MateView, SanhView = SanhView, SuKienView = SuKienView, CoQuanView = CoQuanView, CoQuanRungView = CoQuanRungView, MayQuay = MayQuay, NhanVatView = NhanVatView, AmThanh = AmThanh, CaiDat = CaiDat, HuongDan = HuongDan, roaming = roaming,
		mob = function() return mobId end,
		lock = function(v) locked = v end,
		locked = function() return locked end,
	})
end
