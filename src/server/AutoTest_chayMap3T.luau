-- Đo tầm hình so với tầm trúng của quái, boss nhỏ, boss đêm Map 3: xếp đúng dáng lúc trúng trên mẫu thật rồi đo phần thân, vũ khí vươn tới đâu. Không cần máy khách vẽ.
-- Chạy: tools\autotest.ps1 -Phan chayMap3T -TimeoutSec 120. In mỗi đòn một dòng "TAM"
local RS = game:GetService("ReplicatedStorage")
local Shared = RS.Shared
local M, MP, DT, Poses, B, ArtNames = require(Shared.MobConfig), require(Shared.MobPoses), require(Shared.DongTacLogic), require(Shared.Poses), require(Shared.BossConfig), require(Shared.ArtNames)
local NGUOI = 1 -- nửa bề ngang người chơi: mép hình cách tâm người chừng này là đã chạm
local QUAI = { "DiaBun", "KeThoiPhiTieu", "NamDiBo", "KeGiuCong", "NguoiChetDuoi", "CuaMangMo", "LinhCheoThuyen", "LinhKhienThap", "KeThoiKen", "XaThu", "KhongLoDa", "CanhMoDen", "MuLuoiChim", "CaNuotChuong", "ThoLanNang", "ThoLanNhe" }

local function mau(kind)
	for _, f in { "Map3_Quai", "Map3_Trum", "Map1_BossVo", "Map1_Quai", "Map1_Quai2", "Map1_Quai3", "Map1_Trum", "Quai", "SuKien", "QuaiMoi", "CoQuan" } do
		local kit = RS.DoHoa:FindFirstChild(f)
		local x = kit and kit:FindFirstChild(kind)
		if x and x:FindFirstChild("Than") then
			return x, f
		end
	end
	return nil
end
local function xuong(src, names, dads)
	local groups, index = {}, {}
	for _, name in names do
		local m = src:FindFirstChild(name)
		if m then
			local khop = m:FindFirstChild(ArtNames.KHOP)
			local pivot = CFrame.new(khop and khop.Position or m:GetPivot().Position)
			local g = { name = name, pivot = pivot, dad = dads[name] and index[dads[name]], link = pivot, parts = {} }
			if g.dad then
				g.link = groups[g.dad].pivot:ToObjectSpace(pivot)
			end
			for _, p in m:GetDescendants() do
				if p:IsA("BasePart") and p ~= khop and p.Transparency < 0.9 then
					table.insert(g.parts, { cf = pivot:ToObjectSpace(p.CFrame), s = p.Size / 2 })
				end
			end
			table.insert(groups, g)
			index[name] = #groups
		end
	end
	return groups
end
-- các góc khối ở tầm người (cao 0 tới 6), dáng ở u. fn(cách tâm, góc so với trước mặt, tên bộ phận)
local function quet(groups, pose, fn)
	local base = pose.CaNguoi and DT.khung(pose.CaNguoi, 1) or CFrame.new(0, pose.cao or 0, 0)
	local world = {}
	for i, g in groups do
		local c = pose[g.name] or { 0, 0, 0 }
		if pose.dongTac and pose[g.name] == nil then c = CFrame.identity end
		world[i] = (g.dad and world[g.dad] or base) * g.link * (typeof(c) == "CFrame" and c or DT.khung(c, 1))
		for _, p in g.parts do
			local cf = world[i] * p.cf
			for a = -1, 1 do for b = -1, 1 do for c2 = -1, 1 do
				local v = cf * Vector3.new(p.s.X * a, p.s.Y * b, p.s.Z * c2)
				if v.Y > -1 then
					fn(math.sqrt(v.X * v.X + v.Z * v.Z), math.deg(math.atan2(-v.X, -v.Z)), v.Y)
				end
			end end end
		end
	end
end
local function dang(id, set, name, u)
	local clip = DT.lay(id, name)
	return clip and DT.theoU(clip, u) or set[name] and Poses.eval(set[name], u), clip ~= nil
end
local function do_(ten, id, groups, set, name, a, r)
	local tam, cao, hcao, trai, phai, co, moi, luc = 0, 0, 0, 0, 0, false, false, 0
	for i = 0, 14 do -- từ hơi trước lúc trúng tới lúc vung hết
		local u = 0.86 + i * 0.03
		local pose, m = dang(id, set, name, u)
		if not pose then break end
		co, moi = true, m
		quet(groups, pose, function(d, goc, y)
			if a.sau then goc = goc > 0 and goc - 180 or goc + 180 end
			if a.lech then goc -= math.deg(a.lech) end
			if math.abs(goc) <= math.max(30, math.deg(a.half or 0)) then
				if y < 6.5 and d > tam then tam, luc = d, u end
				if d > cao then cao, hcao = d, y end
			end
			if y < 6.5 and d > r + 2 and d > (a.range or 0) * 0.55 then trai, phai = math.max(trai, goc), math.min(phai, goc) end
		end)
	end
	local toi = a.shape == "dash" and (a.front or 0) or a.range or 0
	print(("[AUTOTEST] TAM | %s | %s | %s | hình %.1f (cao %.0f thì %.1f) | trúng %.1f | dư %.1f | quét %d..%d | quạt %d | u %.2f%s%s"):format(ten, name, a.shape, tam, hcao, cao, toi, toi - tam - NGUOI, phai, trai, a.half and a.shape == "cone" and math.deg(a.half) or 0, luc, moi and " | động tác" or "", co and "" or " | KHÔNG CÓ DÁNG"))
	return toi - tam - NGUOI
end

return function(t)
	local root = RS.DoHoa:FindFirstChild("DongTac")
	if root and DT.so == 0 then DT.nap(root) end
	local xau = {}
	for _, kind in QUAI do
		local k, src, f = M.KINDS[kind], mau(kind)
		if not src then print("[AUTOTEST] TAM | " .. kind .. " | thiếu mẫu") continue end
		local groups = xuong(src, MP.boPhan(MP.BO[kind]))
		local ds, thay = {}, {}
		for name in k.attacks do table.insert(ds, name) end
		for _, name in ds do -- cả đòn nối
			local a = M.ATTACKS[name]
			if thay[name] then continue end
			thay[name] = true
			if a.next then table.insert(ds, a.next) end
			if a.shape == "cone" or a.shape == "dash" then
				local du = do_(kind .. "/" .. f, kind, groups, MP[MP.BO[kind]], name, a, k.radius)
				if a.shape == "cone" and math.abs(du) > 1.5 then table.insert(xau, ("%s.%s %.1f"):format(kind, name, du)) end
			end
		end
	end
	for _, id in { "LaoLaiDoChim", "MeDamLay" } do
		local cfg, art, src = B.get(id), ArtNames.BOSS[id], nil
		src = RS.DoHoa.Map3_Trum:FindFirstChild(id)
		local groups = xuong(src, art.BO_PHAN, art.CHA)
		for name, a in cfg.ATTACKS do
			if a.shape == "cone" or a.shape == "lane" then
				local g = {}
				for _, x in groups do -- mỗi dạng hiện một bộ phận khác nhau
					local only = art.HIEN and art.HIEN[x.name]
					local y = table.clone(x)
					if only and a.pha and not only[a.pha] then y.parts = {} end
					table.insert(g, y)
				end
				local du = do_(id, id, g, Poses[id], name, a, cfg.RADIUS)
				if a.shape == "cone" and math.abs(du) > 1.5 then table.insert(xau, ("%s.%s %.1f"):format(id, name, du)) end
			end
		end
	end
	t.check("tầm trúng của mọi đòn chém Map 3 lệch hình không quá 1,5 stud", #xau == 0, table.concat(xau, ", "))
end
