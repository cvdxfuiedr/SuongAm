-- Autotest động tác làm trong Animation Editor: tools\autotest.ps1 -Phan chayDong -TimeoutSec 420
-- Người, quái, boss diễn đúng dáng mới lúc trúng đòn, thiếu mốc Trung thì về dáng cũ, bản riêng của vũ khí thắng bản chung.
-- Khung mẫu (art/mau không vào game): muốn so với Animator thật thì trong BẢN SAO thêm "KhungThu": { "$path": "art/mau/KhungDongTac.rbxm" } vào ReplicatedStorage của default.project.json
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local KP = game:GetService("KeyframeSequenceProvider")
local DT = require(ReplicatedStorage.Shared.DongTacLogic)

local function lech(a: CFrame, b: CFrame): (number, number)
	local d = a:ToObjectSpace(b)
	local _, g = d:ToAxisAngle()
	return math.deg(math.abs(g)), d.Position.Magnitude
end

-- Animator thật diễn seq trên rig, so từng Motor6D với DT.mau ở mấy thời điểm
local function so(rig, animator, motors, seq, khop, clip, luc, ghi)
	local anim = Instance.new("Animation")
	anim.AnimationId = KP:RegisterKeyframeSequence(seq)
	local track = animator:LoadAnimation(anim)
	local t0 = os.clock()
	while track.Length == 0 and clip.dai > 0 and os.clock() - t0 < 5 do task.wait() end
	track.Priority = Enum.AnimationPriority.Action4
	track:Play(0, 1, 0)
	for _, t in luc do
		track.TimePosition = t
		task.wait() task.wait() task.wait()
		local pose = DT.mau(clip, t)
		for name, m in motors do
			local g, d = lech(m.Transform, pose[khop[name]] or CFrame.identity)
			local ho = (m.Part0.CFrame * m.C0 * m.Transform):ToObjectSpace(m.Part1.CFrame * m.C1).Position.Magnitude
			ghi(g, d, ho, ("%s/%s %s t=%.2f"):format(rig.Name, seq.Name, name, t))
		end
	end
	track:Stop(0)
	track:Destroy()
	task.wait(0.4) -- vệt mờ của track cũ còn vài khung hình
end
local function motorsOf(rig)
	local out = {}
	for _, m in rig:GetDescendants() do
		if m:IsA("Motor6D") then out[m.Part1.Name] = m end
	end
	return out
end

return function(t)
	local check, until_, Fight, Run, Mobs, p = t.check, t.until_, t.Fight, t.Run, t.Mobs, t.p
	local errors = {}
	game:GetService("LogService").MessageOut:Connect(function(msg, kind)
		if kind == Enum.MessageType.MessageError then table.insert(errors, msg) end
	end)
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "ThuDong", ReplicatedStorage
	local function goi(...) return rf:InvokeClient(p, ...) end
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 70), Run.stage)
	task.wait(1.5)
	require(script.Parent.CanhGac).NEAR = 0
	Mobs.clear()
	local site = Run.site.Position
	pcall(p.RequestStreamAroundAsync, p, site, 6)
	local function put(x, z) p.Character:PivotTo(CFrame.new(x, site.Y + 3.2, z)) task.wait(0.4) end
	put(site.X, site.Z + 8)
	task.wait(1)
	local n, co = goi("keu")
	check("art/DongTac.rbxm đang trống: không kêu, không động tác nào", n == 0 and co == 0, ("%d dòng, %d động tác"):format(n, co))
	for _, x in goi("nguoi") do check(x[1], x[2], x[3]) end
	for _, x in goi("boss") do check(x[1], x[2], x[3]) end

	-- quái: đòn thật từ server, con thường rồi con tinh anh
	check("quái: BoManh thiếu Trung bị bỏ", goi("napQuai") == 1)
	for _, elite in { false, true } do
		for _, name in { "ChemDon", "BoManh" } do
			Mobs.clear()
			Fight.refill(p)
			put(site.X, site.Z + 6)
			local m = Mobs.spawn("LinhDaoNgu", site.X, site.Y, site.Z, { bac = 1, leash = 62, target = p, elite = elite })
			m.k = table.clone(m.k)
			m.k.attacks = { [name] = 1 }
			local xong = false
			task.spawn(function() while not xong do Fight.refill(p) task.wait(0.2) end end)
			local r = goi("rinhQuai", m.id, name, 14)
			xong = true
			local ten = (elite and "quái tinh anh " or "quái ") .. name
			if name == "ChemDon" then
				check(ten .. ": lúc trúng đúng dáng mới, nhấc người đúng cỡ", r ~= nil and r.than < 4 and r.tay < 4 and math.abs(r.cao - 1.1) < 0.05, r and ("lệch %.2f, %.2f độ, thân dời %.2f, cỡ %.2f, cách lúc trúng %.3f giây"):format(r.than, r.tay, r.cao, r.big, r.gan) or "không thấy đòn")
			else
				check(ten .. " thiếu Trung: đánh bằng dáng cũ", r ~= nil and r.cu < 8 and r.moi > 20, r and ("cách đường vung cũ %.2f độ, dáng mới %.1f độ"):format(r.cu, r.moi) or "không thấy đòn")
			end
		end
	end
	Mobs.clear()

	-- khung mẫu với Animator thật
	local goc = ReplicatedStorage:FindFirstChild("KhungThu")
	if not goc then
		print("[AUTOTEST] không có KhungThu trong place này, bỏ phần so với Animator thật")
	else
		goc = goc:Clone()
		local dem, te, teO, xa, hoNhat, hoO, dangDo, hong = 0, 0, "", 0, 0, "", 0, {}
		local function ghi(g, d, ho, o)
			dem += 1
			if g > te then te, teO = g, o end
			xa = math.max(xa, d)
			if ho > hoNhat then hoNhat, hoO = ho, o end
		end
		local rigs = {}
		for _, rig in goc:GetChildren() do
			if rig:IsA("Model") then table.insert(rigs, rig) end
		end
		goc.Parent = workspace
		task.wait(1)
		local dt = 0
		for i, rig in rigs do
			rig:PivotTo(rig:GetPivot() + Vector3.new(site.X, site.Y + 200, site.Z))
			local noi = rig.AnimSaves.Value
			local id = noi.Name:match("^NGUOI") or noi.Name
			local animator = rig:FindFirstChildWhichIsA("Animator", true)
			local motors = motorsOf(rig)
			if noi.Value ~= rig then table.insert(hong, rig.Name .. ": AnimSaves") end
			dangDo += 1
			task.spawn(function()
				local ok, err = pcall(function()
					for _, seq in noi:GetChildren() do
						local clip, vi = DT.doc(seq, DT.BO[id].khop)
						if not clip then table.insert(hong, rig.Name .. "/" .. seq.Name .. ": " .. vi) continue end
						dt += 1
						local hit = clip.trung or clip.dai / 2
						so(rig, animator, motors, seq, DT.BO[id].khop, clip, clip.dai == 0 and { 0 } or { hit * 0.45, hit, hit + (clip.dai - hit) * 0.55 }, ghi)
					end
				end)
				if not ok then table.insert(hong, rig.Name .. ": " .. tostring(err)) end
				dangDo -= 1
			end)
		end
		until_(function() return dangDo == 0 end, 120)
		check("Animator thật diễn mọi động tác trong khung y như game", dangDo == 0 and #hong == 0 and dt >= 200 and te < 0.5 and xa < 0.01, ("%d khung, %d động tác, %d phép so, lệch nhất %.3f độ (%s), %.4f stud %s"):format(#rigs, dt, dem, te, teO, xa, table.concat(hong, " | ", 1, math.min(4, #hong))))
		check("khung không văng khối", hoNhat < 0.05, ("hở nhất %.4f stud %s"):format(hoNhat, hoO))
		-- mọi kiểu đường cong
		local rig = goc:FindFirstChild("LinhDaoNgu")
		local animator, motors, khop = rig:FindFirstChildWhichIsA("Animator", true), motorsOf(rig), DT.BO.LinhDaoNgu.khop
		dem, te, teO, xa = 0, 0, "", 0
		for _, kieu in Enum.PoseEasingStyle:GetEnumItems() do
			for _, huong in Enum.PoseEasingDirection:GetEnumItems() do
				local s = Instance.new("KeyframeSequence")
				s.Name = kieu.Name .. " " .. huong.Name
				for i, cf in { CFrame.identity, CFrame.new(1, 0.5, 0) * CFrame.Angles(0, 0, math.rad(100)), CFrame.new(0, 1, 0) * CFrame.Angles(math.rad(70), 0, 0) } do
					local k = Instance.new("Keyframe")
					local dad: Instance = k
					for _, n in { "HumanoidRootPart", "CaNguoi", "Than", "TayPhai" } do -- Animator chỉ nhận Pose nằm đúng cây cha con của khung
						local b = Instance.new("Pose")
						b.Name, b.Weight, b.Parent = n, n == "TayPhai" and 1 or 0, dad
						dad = b
					end
					local b = dad :: Pose
					k.Time, b.CFrame, b.EasingStyle, b.EasingDirection = (i - 1) * 0.5, cf, kieu, huong
					k.Parent = s
				end
				local clip = DT.doc(s, khop)
				so(rig, animator, { TayPhai = motors.TayPhai }, s, khop, clip, { 0.1, 0.2, 0.3, 0.45, 0.6, 0.8, 0.95 }, ghi)
			end
		end
		check("mọi kiểu Easing ra y như Animator", te < 0.5 and xa < 0.01, ("%d phép so, lệch nhất %.3f độ (%s), %.4f stud"):format(dem, te, teO, xa))
		goc:Destroy()
	end
	check("không có lỗi đỏ nào", #errors == 0, table.concat(errors, " || ", 1, math.min(3, #errors)))
end
