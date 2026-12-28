-- CHỈ có trong place test chayDong: tự nặn động tác, nhét vào game đang chạy rồi đo khối thật trên người, quái, boss
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local me = game:GetService("Players").LocalPlayer
local rf = ReplicatedStorage:WaitForChild("ThuDong", 60)
local Shared = ReplicatedStorage.Shared
local DT, Poses, MP, ArtNames, B, C = require(Shared.DongTacLogic), require(Shared.Poses), require(Shared.MobPoses), require(Shared.ArtNames), require(Shared.BossConfig), require(Shared.CombatConfig)
local Client = me:WaitForChild("PlayerScripts"):WaitForChild("Client")
local View, MobView, Boss = require(Client.PlayerView), require(Client.MobView), require(Client.BossView)
local LogService = game:GetService("LogService")
local cmd = {}

-- số dòng cảnh báo động tác từ đầu tới giờ
local function keu(): number
	local n = 0
	for _, m in LogService:GetLogHistory() do n += (m.messageType == Enum.MessageType.MessageWarning and m.message:find("[DO HOA] art/DongTac", 1, true)) and 1 or 0 end
	return n
end
cmd.keu = function() return keu(), DT.so end

local function A(x, y, z) return CFrame.Angles(math.rad(x or 0), math.rad(y or 0), math.rad(z or 0)) end
-- frames = { { giây, "Trung"?, { [bộ phận] = CFrame } } }
local function seq(name: string, frames, loop: boolean?)
	local s = Instance.new("KeyframeSequence")
	s.Name, s.Loop = name, loop == true
	for _, f in frames do
		local k = Instance.new("Keyframe")
		k.Time, k.Name = f[1], f[2] or "Keyframe"
		local goc = Instance.new("Pose")
		goc.Name, goc.Weight, goc.Parent = "HumanoidRootPart", 0, k
		for part, cf in f[3] do
			local p = Instance.new("Pose")
			p.Name, p.CFrame, p.Parent = part, cf, goc
		end
		k.Parent = s
	end
	return s
end
-- vung tới góc rồi giữ một đoạn quanh lúc trúng, để độ trễ làm mượt không lẫn vào phép đo
local function don(name: string, poses, trung: boolean?)
	local dau = {}
	for part in poses do dau[part] = CFrame.identity end
	return seq(name, { { 0, nil, dau }, { 0.2, nil, poses }, { 0.5, trung ~= false and "Trung" or nil, poses }, { 0.7, nil, poses }, { 1, nil, dau } })
end
local function kho(list)
	local f = Instance.new("Folder")
	f.Name = "DongTac"
	for id, seqs in list do
		local d = Instance.new("Folder")
		d.Name, d.Parent = id, f
		for _, s in seqs do s.Parent = d end
	end
	return View.napDongTac(f)
end
local function lech(a: CFrame, b: CFrame): (number, number)
	local d = a:ToObjectSpace(b)
	local _, g = d:ToAxisAngle()
	return math.deg(math.abs(g)), d.Position.Magnitude
end
local function cho(secs: number)
	local t = os.clock()
	while os.clock() - t < secs do RunService.Heartbeat:Wait() end
end

-- ===== người =====
-- khớp thật đang xoay thế nào: đo bằng hai điểm nối trên khối, không đọc Transform
local function khopThat(name: string): CFrame
	for _, d in me.Character:GetDescendants() do
		if d.Name == name and d:IsA("AnimationConstraint") then
			return d.Attachment0.WorldCFrame:ToObjectSpace(d.Attachment1.WorldCFrame)
		elseif d.Name == name and d:IsA("Motor6D") then
			return (d.Part0.CFrame * d.C0):ToObjectSpace(d.Part1.CFrame * d.C1)
		end
	end
	return CFrame.new(0, -999, 0)
end
-- đứng hình ở u rồi đo mấy khớp
local function dung(act, u: number, khop)
	local now = workspace:GetServerTimeNow()
	act.startAt, act.hitAt, act.freeAt = now - 0.4 * math.min(u, 1), now + 0.4 * (1 - math.min(u, 1)), now + 5
	if u > 1 then act.hitAt, act.freeAt = now - (u - 1) * 0.4, now + (2 - u) * 0.4 end
	View.fixed = now
	View.play(me, act)
	cho(0.6)
	local out = {}
	for _, n in khop do out[n] = khopThat(n) end
	View.stop(me)
	View.fixed = nil
	return out
end
local function goc3(v) return A(v[1], v[2], v[3]) end
function cmd.nguoi()
	local out = {}
	local function ghi(name, ok, x) table.insert(out, { name, ok, x }) end
	local k = me.Character:FindFirstChildOfClass("Humanoid").HipHeight / 2
	local truoc = dung({ kind = "light", step = 1 }, 1, { "Waist", "RightShoulder" })
	local cu = Poses.eval(Poses.NGUOI.light1, 1)
	local e1, e2 = lech(truoc.Waist, goc3(cu.Waist)), lech(truoc.RightShoulder, goc3(cu.RightShoulder))
	ghi("file trống: light1 đúng dáng cũ", e1 < 2 and e2 < 2, ("lệch %.2f, %.2f độ"):format(e1, e2))
	local n0 = keu()
	local chung = { LowerTorso = CFrame.new(0, -0.5, 0) * A(0, 0, 8), UpperTorso = A(0, 50, 10), RightUpperArm = A(100, 0, 20) }
	local loi = kho({ NGUOI = { don("light1", chung), don("light2", { UpperTorso = A(0, -33, 0) }), don("light2_GuomDai", { UpperTorso = A(0, 61, 0) }), don("heavy", { UpperTorso = A(0, 80, 0) }, false), don("light3", { UpperTorso = A(0, 80, 0) }, false), seq("guard", { { 0, nil, { UpperTorso = A(0, 0, 25) } } }) } })
	cho(0.3) -- sổ log ghi chậm một nhịp
	ghi("2 đòn thiếu Trung: kêu đúng 1 dòng, kể đủ tên", #loi == 2 and keu() - n0 == 1, (keu() - n0) .. " dòng | " .. table.concat(loi, " | "))
	local m = dung({ kind = "light", step = 1 }, 1, { "Root", "Waist", "RightShoulder" })
	local a, b, c = lech(m.Waist, chung.UpperTorso), lech(m.RightShoulder, chung.RightUpperArm), lech(m.Root, chung.LowerTorso)
	ghi("light1 mới: lúc trúng đúng dáng mới", a < 2 and b < 2 and c < 2, ("lệch %.2f, %.2f, %.2f độ"):format(a, b, c))
	ghi("hạ người theo chiều cao chân", math.abs(m.Root.Y + 0.5 * k) < 0.08, ("%.3f, cần %.3f"):format(m.Root.Y, -0.5 * k))
	local h = dung({ kind = "heavy" }, 1, { "Waist" })
	ghi("heavy thiếu Trung: về dáng cũ", lech(h.Waist, goc3(Poses.eval(Poses.NGUOI.heavy, 1).Waist or { 0, 0, 0 })) < 2, "")
	-- vũ khí: thay món đồ trên máy mình
	local char = me.Character
	local was = char:FindFirstChild("VuKhi")
	local l2 = dung({ kind = "light", step = 2 }, 1, { "Waist" })
	ghi("light2 cầm chùy: bản chung", lech(l2.Waist, A(0, -33, 0)) < 2, was and tostring(was:GetAttribute("Ten")) or "không có VuKhi")
	local src = ReplicatedStorage.DoHoa.VuKhiMoi:FindFirstChild("GuomDai")
	local g = src and src:Clone()
	if g then
		for _, x in g:GetDescendants() do if x:IsA("BasePart") then x.Anchored, x.CanCollide, x.CanQuery = true, false, false end end
		g:SetAttribute("Ten", "GuomDai") -- như giveWeapon ở server
		was.Parent, g.Name, g.Parent = nil, "VuKhi", char
		l2 = dung({ kind = "light", step = 2 }, 1, { "Waist" })
		ghi("light2 cầm gươm: bản riêng của gươm thắng bản chung", lech(l2.Waist, A(0, 61, 0)) < 2, "")
		local l1 = dung({ kind = "light", step = 1 }, 1, { "Waist" })
		ghi("cầm gươm mà chưa có bản riêng: dùng bản chung", lech(l1.Waist, chung.UpperTorso) < 2, "")
		g:Destroy()
		was.Parent = char
	end
	-- dáng giữ
	local hold = View.hold -- Main gọi hold mỗi khung hình theo nút bấm: chặn lại lúc đo
	hold(me, "guard")
	View.hold = function() end
	cho(0.5)
	View.hold = hold
	ghi("guard một mốc: giữ được", lech(khopThat("Waist"), A(0, 0, 25)) < 2, ("lệch %.2f"):format((lech(khopThat("Waist"), A(0, 0, 25)))))
	hold(me, nil)
	-- chạy theo giờ thật: tới dáng đúng lúc trúng, mượt trước sau, xong thì trả hết
	local now = workspace:GetServerTimeNow()
	local hit = now + 0.45
	View.play(me, { kind = "light", step = 1, startAt = now, hitAt = hit, freeAt = hit + 0.4 })
	local luc, nhay, last, n = 99, 0, khopThat("Waist"), 0
	while workspace:GetServerTimeNow() < hit + 0.9 do
		local dt = RunService.Heartbeat:Wait()
		local cf = khopThat("Waist")
		nhay = math.max(nhay, lech(last, cf) / math.max(dt, 1 / 60) / 60)
		last = cf
		n += 1
		if math.abs(workspace:GetServerTimeNow() - hit) < 0.03 then luc = math.min(luc, (lech(cf, chung.UpperTorso))) end
	end
	ghi("theo giờ thật: đúng dáng lúc trúng", luc < 4, ("lệch %.2f độ, %d khung hình"):format(luc, n))
	ghi("theo giờ thật: không giật", nhay < 30, ("nhanh nhất %.1f độ mỗi 1/60 giây"):format(nhay))
	ghi("xong đòn: trả hết khớp cho hoạt ảnh đi đứng", next(View.list[me].cur) == nil, "")
	return out
end

-- cách đường vung của dáng cũ bao xa (dáng cũ luôn trễ vài khung hình nên so với cả đoạn quanh lúc trúng)
local function xaDangCu(cf: CFrame, track, part: string): number
	local best = 999
	for i = 0, 60 do
		best = math.min(best, (lech(cf.Rotation, goc3(Poses.eval(track, 0.4 + i / 60)[part] or { 0, 0, 0 }))))
	end
	return best
end

-- ===== quái, boss: tính ngược khung của bộ phận từ khối thật =====
local function khungTu(parts, offs) return parts[1].CFrame * offs[1]:Inverse() end
local quai = { Than = CFrame.new(0, 0.3, 0) * A(0, 35, 0), TayPhai = A(110, 0, 0), CaNguoi = CFrame.new(0, 0.8, 0) }
function cmd.napQuai()
	return #kho({ LinhDaoNgu = { don("ChemDon", quai), don("BoManh", { Than = A(0, 70, 0) }, false) } })
end
-- rình con id đánh: ở lúc trúng, từng bộ phận lệch dáng cần bao nhiêu
function cmd.rinhQuai(id: number, name: string, secs: number)
	local t0, best, r = os.clock(), nil, nil
	while os.clock() - t0 < secs and not (best and r.atk == nil) do
		RunService.Heartbeat:Wait()
		local now = workspace:GetServerTimeNow()
		if not r then
			local _, x = MobView.nextHit(now)
			if x and x.atk and x.id == id then r = x end
		end
		local a = r and r.atk
		if a and a.name == name and r.body and r.body.world and math.abs(now - a.hitAt) < 0.035 and now >= r.freezeTill then
			local world, got, big = {}, {}, r.elite and require(Shared.MobConfig).ELITE.scale or 1
			local base = CFrame.new(r.pos) * CFrame.Angles(0, r.yaw, 0)
			for i, g in r.body.proto.groups do
				world[i] = khungTu(r.body.parts[i], g.offs)
				got[g.name] = (g.dad and world[g.dad] or base) * g.link
				got[g.name] = got[g.name]:ToObjectSpace(world[i])
			end
			local than = lech(got.Than.Rotation, quai.Than.Rotation)
			local cao = got.Than.Y / big
			local tay = lech(got.TayPhai, quai.TayPhai)
			if not best or math.abs(now - a.hitAt) < best.gan then best = { gan = math.abs(now - a.hitAt), than = than, tay = tay, cao = cao, big = big, cu = xaDangCu(got.TayPhai, MP[r.set][name], "TayPhai"), moi = lech(got.Than.Rotation, A(0, 70, 0)) } end
		end
	end
	return best
end

local function bossKhop(id: string, tam: CFrame) -- [bộ phận] = khung xoay quanh Khop, và khung thế giới
	local moi = ReplicatedStorage.DoHoa:FindFirstChild("Map1_Trum")
	local art, src, model = ArtNames.BOSS[id], moi and moi:FindFirstChild(id) or ReplicatedStorage.DoHoa[id], workspace:FindFirstChild("Boss")
	local out, world, pivot = {}, {}, {}
	for _, n in art.BO_PHAN do
		local g, s = model:FindFirstChild(n), src:FindFirstChild(n)
		if g and s then
			local khop = s:FindFirstChild(ArtNames.KHOP)
			pivot[n] = CFrame.new(khop.Position)
			local p, q
			for i, x in s:GetDescendants() do if x:IsA("BasePart") then p, q = x, g:GetDescendants()[i] break end end
			world[n] = q.CFrame * pivot[n]:ToObjectSpace(p.CFrame):Inverse()
			local dad = art.CHA[n]
			out[n] = (dad and world[dad] and world[dad] * pivot[dad]:ToObjectSpace(pivot[n]) or tam * pivot[n]):ToObjectSpace(world[n])
		end
	end
	return out, world, pivot
end
function cmd.boss()
	local out = {}
	local function ghi(name, ok, x) table.insert(out, { name, ok, x }) end
	local at = me.Character.HumanoidRootPart.Position - Boss.origin()
	local x, z = at.X, at.Z - 24
	local function goi(id)
		Boss.reset(100, id)
		local now = workspace:GetServerTimeNow()
		Boss.beat(now, x, z, 0, "chase", 100, 100, false, {})
		Boss.state = "chase"
		cho(0.6)
	end
	local function danh(name, truoc: number)
		local now = workspace:GetServerTimeNow()
		Boss.event({ type = "attack", name = name, t = now, x = x, z = z, yaw = 0, startAt = now, hitAt = now + truoc, endAt = now + truoc + 0.5 })
		return now + truoc
	end
	local function toi(t) while workspace:GetServerTimeNow() < t do RunService.Heartbeat:Wait() end end
	local moi = { CaNguoi = CFrame.new(0, 1.5, 0) * A(0, 0, 6), Than = A(0, 40, 0), TayPhai = CFrame.new(0, 0.4, 0) * A(120, 0, 0) }
	kho({ KeGacChuong = { don("BoChuy", moi), don("QuetVong", moi, false) }, MeDamLay = { seq("Dung", { { 0, nil, { CaNguoi = CFrame.new(0, 2, 0), Than = A(0, 0, 0) } }, { 2, nil, { CaNguoi = CFrame.new(0, 2, 0) } } }, true) } })
	goi("KeGacChuong")
	local function tam() return CFrame.new(Boss.pos) * CFrame.Angles(0, Boss.yaw, 0) end
	local hit = danh("BoChuy", 0.6)
	toi(hit)
	local g = bossKhop("KeGacChuong", tam() * moi.CaNguoi)
	local a, d1 = lech(g.Than, moi.Than)
	local b, d2 = lech(g.TayPhai, moi.TayPhai)
	ghi("boss BoChuy mới: lúc trúng đúng dáng mới, cả người nghiêng theo", a < 3 and b < 3 and d1 < 0.12 and d2 < 0.12, ("lệch %.2f, %.2f độ, %.3f, %.3f stud"):format(a, b, d1, d2))
	-- khựng hình khi trúng đòn
	hit = danh("BoChuy", 0.8)
	toi(hit - 0.65)
	Boss.freezeUntil = workspace:GetServerTimeNow() + 0.3
	cho(0.05)
	local w1 = bossKhop("KeGacChuong", tam()).Than
	cho(0.15)
	local w2 = bossKhop("KeGacChuong", tam()).Than
	ghi("khựng hình vẫn chạy: đứng im lúc khựng", lech(w1, w2) < 0.05, ("lệch %.3f độ"):format((lech(w1, w2))))
	toi(hit + 1.6)
	g = bossKhop("KeGacChuong", tam())
	local dung0 = Poses.eval(Poses.KeGacChuong.Dung, 0)
	ghi("xong đòn: êm về dáng đứng cũ", lech(g.TayPhai.Rotation, goc3(dung0.TayPhai or { 0, 0, 0 })) < 4, ("lệch %.2f độ"):format((lech(g.TayPhai.Rotation, goc3(dung0.TayPhai or { 0, 0, 0 })))))
	hit = danh("QuetVong", 0.6)
	toi(hit)
	g = bossKhop("KeGacChuong", tam())
	local gan = xaDangCu(g.Than, Poses.KeGacChuong.QuetVong, "Than")
	ghi("QuetVong thiếu Trung: đánh bằng dáng cũ", gan < 3 and lech(g.Than.Rotation, moi.Than) > 12, ("cách đường vung cũ %.1f độ, dáng mới %.1f độ"):format(gan, (lech(g.Than.Rotation, moi.Than))))
	-- Mẹ Đầm Lầy: nhấc cả người mà gốc cây vẫn bám đất
	goi("MeDamLay")
	cho(0.8)
	local _, world, pivot = bossKhop("MeDamLay", tam())
	local dy, goc = world.Than.Y - pivot.Than.Y - Boss.pos.Y, world.Goc.Y - pivot.Goc.Y - Boss.pos.Y
	ghi("Mẹ Đầm Lầy: người nhấc 2 stud, gốc bám đất", math.abs(dy - 2) < 0.1 and math.abs(goc) < 0.02, ("người %.2f, gốc %.3f"):format(dy, goc))
	-- vòng gương xoay trọn vòng: dáng cũ, không quay ngược lúc nối về
	goi("NuHoangGuong")
	hit = danh("TachHinh", 0.8)
	local last, nguoc, xa = nil, 0, 0
	while workspace:GetServerTimeNow() < hit + 0.45 do
		RunService.Heartbeat:Wait()
		local v = bossKhop("NuHoangGuong", tam()).Vong
		if last then
			local _, _, s = last:ToObjectSpace(v):ToEulerAnglesXYZ()
			xa += math.deg(s)
			nguoc = math.min(nguoc, math.deg(s))
		end
		last = v
	end
	ghi("vòng gương xoay trọn vòng, không quay ngược", xa > 300 and nguoc > -8, ("%.0f độ, ngược nhất %.1f"):format(xa, nguoc))
	Boss.clear()
	return out
end
rf.OnClientInvoke = function(name, ...) return cmd[name](...) end
