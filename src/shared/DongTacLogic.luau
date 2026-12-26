-- Động tác làm trong Animation Editor (art/DongTac.rbxm): đọc KeyframeSequence thành bảng 1 lần, lấy mẫu theo u hoặc theo giây, chuyển mượt với dáng góc cũ.
-- Ra đúng như bộ diễn của Roblox (đo trong Studio 2026-12-26): góc xoay viết thành vectơ trục x góc rồi trộn thẳng ba số.
-- Riêng kiểu Linear mà mốc nào cũng có đủ mọi khớp thì Roblox trộn quaternion rồi chuẩn hóa. Pose có Weight 0 coi như không có.
-- u như Poses.luau: 0 bắt đầu, 1 ĐÚNG lúc trúng đòn (keyframe hoặc marker tên "Trung"), 2 xong. Cách làm, bảng tên: docs/moc-dong-tac.md
local P = script and require(script.Parent.Poses) or require("./Poses")
local MP = script and require(script.Parent.MobPoses) or require("./MobPoses")
local A = script and require(script.Parent.ArtNames) or require("./ArtNames")
local VK = script and require(script.Parent.Weapons) or require("./Weapons")

local D = { TRUNG = "Trung", CA_NGUOI = "CaNguoi", so = 0 } -- so: số động tác đang dùng (bài đo đọc)
local CF, YEN, quay = CFrame, nil, nil
-- chạy ngoài Studio (tests/): đưa bản CFrame giả vào. truc(x, y, z, góc): khung xoay quanh trục
function D.dungCFrame(lib, truc)
	CF, YEN, quay = lib, lib.new(0, 0, 0), truc
end
if CF then
	D.dungCFrame(CF, function(x, y, z, goc)
		return CFrame.fromAxisAngle(Vector3.new(x, y, z), goc)
	end)
end

-- ===== tên =====
-- Pose mang tên BỘ PHẬN, người chơi xoay theo tên KHỚP
D.KHOP_NGUOI = {
	LowerTorso = "Root", UpperTorso = "Waist", Head = "Neck",
	LeftUpperArm = "LeftShoulder", LeftLowerArm = "LeftElbow", LeftHand = "LeftWrist", RightUpperArm = "RightShoulder", RightLowerArm = "RightElbow", RightHand = "RightWrist",
	LeftUpperLeg = "LeftHip", LeftLowerLeg = "LeftKnee", LeftFoot = "LeftAnkle", RightUpperLeg = "RightHip", RightLowerLeg = "RightKnee", RightFoot = "RightAnkle",
}
-- dáng giữ hoặc lặp: không cần mốc Trung
D.GIU = { Dung = true, Di = true, Choang = true, Loang = true, Gam = true, Nga = true, Khung = true, Chet = true, Do = true, guard = true, stun = true, dead = true, guc = true, dodge = true }
D.BO = { NGUOI = { khop = D.KHOP_NGUOI, dang = P.NGUOI } } -- [tên thư mục] = { khop = [tên Pose] -> tên khớp, dang = bộ dáng cũ }
local TEN_CU = {} -- tên bộ trong MobPoses (NO, CHO...) cũng nhận, trừ NGUOI vì đó là người chơi
local function boPhan(list)
	local t = { [D.CA_NGUOI] = D.CA_NGUOI }
	for _, n in list do
		t[n] = n
	end
	return t
end
for id, b in A.BOSS do
	D.BO[id] = { khop = boPhan(b.BO_PHAN), dang = P[id], di = true }
end
for kind, set in MP.BO do
	D.BO[kind] = { khop = boPhan(MP.THU[set] and MP.PHAN_CHO or MP.PHAN_NGUOI), dang = MP[set], di = true }
	if set ~= "NGUOI" then
		TEN_CU[set] = kind
	end
end
-- light1_GuomDai -> light1
local function tenGoc(name: string): string
	for id in VK do
		if name:sub(-#id - 1) == "_" .. id then
			return name:sub(1, -#id - 2)
		end
	end
	return name
end

-- ===== đường cong giữa hai mốc, theo số của Enum.PoseEasingStyle / PoseEasingDirection =====
local function nay(t: number): number -- Bounce, chiều Out
	if t < 4 / 11 then
		return 7.5625 * t * t
	elseif t < 8 / 11 then
		return 7.5625 * (t - 6 / 11) ^ 2 + 0.75
	elseif t < 10 / 11 then
		return 7.5625 * (t - 9 / 11) ^ 2 + 0.9375
	end
	return 7.5625 * (t - 21 / 22) ^ 2 + 0.984375
end
local function thun(t: number): number -- Elastic, chiều In
	return -(2 ^ (10 * (t - 1))) * math.sin((t - 1.075) * 2 * math.pi / 0.3)
end
function D.cong(kieu: number, huong: number, t: number): number -- huong: 0 In, 1 Out, 2 InOut
	if t <= 0 and not (kieu == 1 and huong == 0) then
		return 0
	elseif t >= 1 then
		return 1
	elseif kieu == 1 then -- Constant
		return (huong == 0 or huong == 2 and t >= 0.5) and 1 or 0
	elseif kieu == 2 then
		if huong == 0 then
			return thun(t)
		elseif huong == 1 then
			return 1 - thun(1 - t)
		end
		local q = 2 * t - 1
		local s = math.sin((q - 0.1125) * 2 * math.pi / 0.45)
		return q < 0 and -0.5 * 2 ^ (10 * q) * s or 0.5 * 2 ^ (-10 * q) * s + 1
	elseif kieu == 3 or kieu == 5 then -- Cubic cũ ghi ngược chiều, CubicV2 mới đúng
		if huong == 2 then
			return t < 0.5 and 4 * t ^ 3 or 1 - 4 * (1 - t) ^ 3
		end
		return (huong == 0) == (kieu == 5) and t ^ 3 or 1 - (1 - t) ^ 3
	elseif kieu == 4 then
		if huong == 0 then
			return 1 - nay(1 - t)
		elseif huong == 1 then
			return nay(t)
		end
		return t < 0.5 and (1 - nay(1 - 2 * t)) / 2 or 1 - nay(2 - 2 * t) / 2 -- nửa sau cũng là chiều In, Roblox làm vậy
	end
	return t
end

-- ===== đọc 1 KeyframeSequence =====
-- khop: [tên Pose] -> tên khớp. canTrung: đòn đánh, bắt buộc có mốc. Trả về động tác, hoặc nil + lý do
function D.doc(seq, khop, canTrung: boolean?)
	if seq.ClassName == "CurveAnimation" then
		return nil, "là CurveAnimation, game không đọc được. Làm lại từ bản KeyframeSequence, đừng bấm Curve Editor hay Promote"
	elseif seq.ClassName ~= "KeyframeSequence" then
		return nil, "không phải KeyframeSequence"
	end
	local frames = {}
	for _, k in seq:GetChildren() do
		if k.ClassName == "Keyframe" then
			table.insert(frames, k)
		end
	end
	table.sort(frames, function(a, b)
		return a.Time < b.Time
	end)
	if #frames == 0 then
		return nil, "không có mốc nào"
	end
	local clip = { dai = frames[#frames].Time, lap = seq.Loop == true, trung = nil, khop = {}, ra = {} }
	if #frames == 1 then
		clip.dai = 0
	end
	for i, k in frames do
		local t = i == 1 and 0 or k.Time -- mốc đầu không nằm ở 0 thì Roblox cũng coi như ở 0
		if k.Name == D.TRUNG then
			clip.trung = clip.trung or t
		end
		local function xem(x)
			for _, c in x:GetChildren() do
				if c.ClassName == "KeyframeMarker" and c.Name == D.TRUNG then
					clip.trung = clip.trung or t
				elseif c.ClassName == "Pose" then
					local name = khop[c.Name]
					if name and c.Weight > 0 then
						local list = clip.khop[name] or {}
						clip.khop[name] = list
						local cf = c.CFrame
						table.insert(list, { t = t, r = cf.Rotation, x = cf.X, y = cf.Y, z = cf.Z, kieu = c.EasingStyle.Value, huong = c.EasingDirection.Value, goc = 0 })
					end
					xem(c)
				end
			end
		end
		xem(k)
	end
	if not next(clip.khop) then
		return nil, "không có bộ phận nào đúng tên"
	elseif canTrung and not clip.trung then
		return nil, "thiếu mốc " .. D.TRUNG
	end
	clip.deu = true -- mốc nào cũng có đủ mọi khớp
	for _, list in clip.khop do
		clip.deu = clip.deu and #list == #frames
		for i = 1, #list - 1 do
			local a, r2 = list[i], list[i + 1].r
			local _, g = a.r:ToObjectSpace(r2):ToAxisAngle()
			a.goc = math.abs(g)
			-- cùng một góc viết được nhiều cách (thêm bớt 360 độ): mốc trước lấy cách gần mốc sau nhất, nên luôn xoay đường ngắn
			local truc, goc = a.r:ToAxisAngle()
			local truc2, goc2 = r2:ToAxisAngle()
			local bx, by, bz = truc2.X * goc2, truc2.Y * goc2, truc2.Z * goc2
			goc += 2 * math.pi * math.round((truc.X * bx + truc.Y * by + truc.Z * bz - goc) / (2 * math.pi))
			a.v = { truc.X * goc, truc.Y * goc, truc.Z * goc, bx, by, bz }
		end
	end
	return clip
end

-- ===== lấy mẫu =====
-- dáng tại giây t: { dongTac = true, [khớp] = CFrame }. Bảng dùng lại cho lần sau, đừng cất
function D.mau(clip, t: number)
	local out = clip.ra
	table.clear(out)
	out.dongTac = true
	for name, list in clip.khop do
		if t >= list[1].t then -- trước mốc đầu của khớp nào thì khớp đó chưa bị đụng tới, như Roblox
			local i = 1
			while list[i + 1] and list[i + 1].t <= t do
				i += 1
			end
			local a, b = list[i], list[i + 1]
			if b then
				local w = D.cong(a.kieu, a.huong, (t - a.t) / (b.t - a.t))
				local r = a.r
				if a.kieu == 0 and clip.deu then
					if a.goc > 1e-4 then
						r = a.r:Lerp(b.r, 2 * math.atan2(w * math.sin(a.goc / 2), 1 - w + w * math.cos(a.goc / 2)) / a.goc)
					end
				else
					local v = a.v
					local x, y, z = v[1] + (v[4] - v[1]) * w, v[2] + (v[5] - v[2]) * w, v[3] + (v[6] - v[3]) * w
					local goc = math.sqrt(x * x + y * y + z * z)
					r = goc > 1e-6 and quay(x / goc, y / goc, z / goc, goc) or YEN
				end
				out[name] = CF.new(a.x + (b.x - a.x) * w, a.y + (b.y - a.y) * w, a.z + (b.z - a.z) * w) * r
			else
				out[name] = CF.new(a.x, a.y, a.z) * a.r
			end
		end
	end
	return out
end
function D.theoU(clip, u: number)
	local hit = clip.trung or clip.dai / 2
	return D.mau(clip, u < 1 and hit * math.max(0, u) or hit + (clip.dai - hit) * math.min(1, u - 1))
end
-- dáng giữ: chạy từ đầu theo giây rồi đứng ở mốc cuối, bật Loop (hoặc lap) thì quay vòng
function D.theoGiay(clip, s: number, lap: boolean?)
	return D.mau(clip, clip.dai <= 0 and 0 or (lap or clip.lap) and s % clip.dai or math.clamp(s, 0, clip.dai))
end
-- một vòng bước chân: f tăng 1 là hết 1 vòng
function D.theoVong(clip, f: number)
	return D.mau(clip, f % 1 * clip.dai)
end

-- ===== kho =====
local kho = nil -- [bộ][tên] = động tác
-- đọc cả thư mục DongTac, 1 lần lúc vào game. Trả về các chỗ hỏng để nơi gọi warn
function D.nap(root): { string }
	local loi, moi = {}, {}
	D.so = 0
	for _, dir in root:GetChildren() do
		local id = D.BO[dir.Name] and dir.Name or TEN_CU[dir.Name] or tenGoc(dir.Name) == "NGUOI" and "NGUOI" or nil
		local bo = id and D.BO[id]
		local seqs = dir:GetChildren()
		if not bo then
			table.insert(loi, dir.Name .. ": không có con nào tên này")
			continue
		end
		local list = moi[id] or {}
		moi[id] = list
		for _, seq in seqs do
			local name = seq.Name
			if name == "Automatic Save" then -- bản Animation Editor tự lưu
				continue
			end
			local goc = id == "NGUOI" and tenGoc(name) or name
			if not (bo.dang[goc] or bo.di and goc == "Di") then
				table.insert(loi, ("%s/%s: không có động tác tên này"):format(dir.Name, name))
				continue
			end
			if list[name] then
				table.insert(loi, ("%s/%s: có 2 cái trùng tên, chỉ dùng cái đầu"):format(dir.Name, name))
				continue
			end
			local ok, clip, vi = pcall(D.doc, seq, bo.khop, not D.GIU[goc])
			if ok and clip then
				D.so += 1
				list[name] = clip
			else
				table.insert(loi, ("%s/%s: %s"):format(dir.Name, name, tostring(ok and vi or clip)))
			end
		end
	end
	for id, list in moi do
		moi[id] = next(list) and list or nil
	end
	kho = moi
	return loi
end
function D.lay(id: string, name: string)
	local list = kho and kho[id]
	return list and list[name]
end
function D.co(id: string): boolean
	return kho ~= nil and kho[id] ~= nil
end

-- ===== chuyển mượt: khớp c = { x, y, z độ } như cũ, đang theo động tác mới thì thêm c.cf =====
function D.xoay(c)
	return CF.Angles(math.rad(c[1]), math.rad(c[2]), math.rad(c[3]))
end
-- nhích c về đích w một đoạn a. moi: w là CFrame, không thì là 3 góc + cao. Về sát dáng cũ rồi thì trả c về kiểu góc
function D.chuyen(c, w, moi: boolean?, a: number, cao: number?)
	local dich = moi and w or CF.new(0, cao or 0, 0) * D.xoay(w)
	c.cf = (c.cf or D.xoay(c)):Lerp(dich, a):Orthonormalize()
	if not moi then
		local d = c.cf:ToObjectSpace(dich)
		local _, goc = d:ToAxisAngle()
		if math.abs(goc) < 0.015 and math.abs(d.X) + math.abs(d.Y) + math.abs(d.Z) < 0.02 then
			c[1], c[2], c[3], c.cf = w[1], w[2], w[3], nil
		end
	end
end
local KHONG = { 0, 0, 0 }
-- boss, quái: khớp n theo dáng want. Khớp không nhắc tới thì đứng yên
function D.khop(c, w, moi: boolean?, a: number)
	D.chuyen(c, w or (moi and YEN or KHONG), moi, a)
end
-- boss, quái: cả người (cao kiểu cũ, CaNguoi kiểu mới)
function D.caNguoi(cur, want, a: number)
	local moi, c = want.dongTac, cur.CaNguoi
	if moi or c then
		c = c or { 0, 0, 0, cf = CF.new(0, cur.cao or 0, 0) }
		D.chuyen(c, moi and (want.CaNguoi or YEN) or KHONG, moi, a, want.cao)
		cur.CaNguoi = c.cf and c or nil
		cur.cao = c.cf and c.cf.Y or want.cao or 0
	else
		cur.cao = (cur.cao or 0) + ((want.cao or 0) - (cur.cao or 0)) * a
	end
end
-- khung của khớp để ráp hình. k: phóng to phần dời chỗ (quái tinh anh, người cao thấp)
function D.coGian(cf, k: number)
	return k == 1 and cf or CF.new(cf.X * k, cf.Y * k, cf.Z * k) * cf.Rotation
end
function D.khung(c, k: number?)
	return c.cf and D.coGian(c.cf, k or 1) or D.xoay(c)
end
-- cộng thêm nhịp chân kiểu cũ (góc x, cao) vào dáng mới, cho con chưa có động tác Di
function D.themGoc(pose, them)
	for name, v in them do
		if name == "cao" then
			pose.CaNguoi = CF.new(0, v, 0) * (pose.CaNguoi or YEN)
		else
			local cf = pose[name] or YEN
			pose[name] = CF.new(cf.X, cf.Y, cf.Z) * D.xoay(v) * cf.Rotation
		end
	end
end

return D
