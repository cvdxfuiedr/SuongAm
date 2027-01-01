-- Autotest chơi thử Map 3 thật (tools/ghep-map3.mjs). Chạy: tools\autotest.ps1 -Phan chayMap3N -TimeoutSec 200
-- chayMap3N: mốc, sân boss, đường xe tang, nước lên xuống theo 9 luật. chayMap3A, B: mỗi phần nửa số trại và boss trại.
-- chayMap3C: một ngày 1 trọn (nước đổi hai lần) rồi đêm và sang ngày 2 (NHANH = 3). chayMap3D: trận Mẹ Đầm Lầy.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Shared = ReplicatedStorage.Shared
local M = require(Shared.MobConfig)
local MatDat = require(Shared.MatDat)
local R = require(Shared.RunConfig)
local N = require(Shared.NuocLogic)
local FogLogic = require(Shared.FogLogic)

return function(t)
	local check, until_, ask, Fight, Run, Mobs, Loot, p = t.check, t.until_, t.ask, t.Fight, t.Run, t.Mobs, t.Loot, t.p
	local phan = game:GetService("ServerStorage").AutoTestRequest:GetAttribute("Phan"):sub(-1)
	local CanhGac, Fog, ChongHack, Nuoc, Dat = require(script.Parent.CanhGac), require(script.Parent.Fog), require(script.Parent.ChongHack), require(script.Parent.Nuoc), require(script.Parent.DatDung)
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "ThuDuong", ReplicatedStorage
	local ghi = 0
	local function note(s: string) print("[AUTOTEST] GHI | " .. s) ghi += 1 end
	local function me() return (Fight.debug())[p] end
	local function boss() local _, b = Fight.debug() return b end
	local function flat(a, b) return ((a - b) * Vector3.new(1, 0, 1)).Magnitude end
	local function at() return me().root.Position end
	check("vào ngày 1 trên Map 3", until_(function() return Run.stage == "day" end, 90) and R.MAP == 3, Run.stage)
	task.wait(1)
	local moc = workspace.BanDo.Moc
	do
		local xp = moc["XuatPhat" .. require(script.Parent.BoCuc).plan.xuatPhat.i].Position
		check("đứng đúng chỗ xuất phát, trên mặt đất", flat(at(), xp) < 25 and math.abs(at().Y - 3 - xp.Y) < 3, at())
	end
	local ray, over, vat = RaycastParams.new(), OverlapParams.new(), {}
	ray.FilterType, ray.RespectCanCollide, ray.IgnoreWater = Enum.RaycastFilterType.Include, true, true
	ray.FilterDescendantsInstances = MatDat.list()
	over.FilterType, over.RespectCanCollide = Enum.RaycastFilterType.Include, true
	for _, x in MatDat.list() do if x ~= workspace.Terrain and x.Name ~= "SanDau" then table.insert(vat, x) end end
	over.FilterDescendantsInstances = vat
	local function dat(x, z, y) local h = workspace:Raycast(Vector3.new(x, y + 6, z), Vector3.new(0, -24, 0), ray) return h and h.Position.Y end
	local batTu = true
	local function go(x, y, z)
		pcall(p.RequestStreamAroundAsync, p, Vector3.new(x, y, z), 4)
		Fight.revive(p, CFrame.new(x, y, z))
		Fight.refill(p)
		me().f.invulnUntil = batTu and math.huge or 0
		task.wait(0.3)
	end
	local function nuocKhach() local ok, v = pcall(rf.InvokeClient, rf, p, "nuoc") return ok and type(v) == "table" and v or { mat = {}, chu = tostring(v), muc = 99, chuong = -1, dat = -1 } end
	local function dungGio() -- đứng giờ: sương không khép, trời không tối trong lúc thử
		Run.startAt = Fight.clock() + 9e4
		Fog.stop()
	end
	local gio = 0
	local function nuoc(kieu, giay) gio = Fight.clock() - giay Nuoc.doi(kieu, gio) end

	local hinh = {}
	-- vòng trống quanh một chỗ: ở 16 hướng, từ ngực người đi được bao xa mới đụng vật
	local function trong(x, y, z, far)
		local gan, tong = far, 0
		for i = 1, 16 do
			local a = i * math.pi / 8
			local h = workspace:Spherecast(Vector3.new(x, y + 3.5, z), 1, Vector3.new(math.cos(a), 0, math.sin(a)) * far, ray)
			local d = h and h.Distance or far
			gan, tong = math.min(gan, d), tong + d
		end
		return gan, tong / 16
	end
	local function trai(mark: BasePart, boss_: boolean)
		local q = mark.Position
		-- chỗ người đứng: cách tâm trại 26 stud, có đất cùng tầng, không kẹt trong vật
		local px, py, pz
		for r = 26, 10, -4 do
			for i = 1, 12 do
				local a = i * math.pi / 6
				local x, z = q.X + math.cos(a) * r, q.Z + math.sin(a) * r
				local y = dat(x, z, q.Y)
				if y and math.abs(y - q.Y) < 7 and #workspace:GetPartBoundsInBox(CFrame.new(x, y + 3.6, z), Vector3.new(4, 5, 4), over) == 0 and Mobs.see(q.X, q.Y, q.Z, x, y, z) then
					px, py, pz = x, y, z
					break
				end
			end
			if px then break end
		end
		if not px then
			check(mark.Name .. ": có chỗ đứng quanh trại", false, q)
			return
		end
		go(px, py, pz)
		local g
		until_(function()
			for _, x in CanhGac.debug() do if x.mark == mark then g = x end end
			if not g then return true end
			for _, o in g.men do if not o.m then return false end end
			return true
		end, 4)
		local n, lo, ket = 0, {}, {}
		for _, o in g and g.men or {} do
			local m = o.m
			if m then
				n += 1
				local y = dat(m.x, m.z, m.y)
				if not y or math.abs(y - m.y) > 1.2 then table.insert(lo, ("%s %.1f"):format(m.kind or "?", y and y - m.y or 99)) end
				if #workspace:GetPartBoundsInBox(CFrame.new(m.x, m.y + 4, m.z), Vector3.new(1.4, 3, 1.4), over) > 0 then table.insert(ket, m.kind or "?") end
			end
		end
		check(mark.Name .. ": quái ra đủ, đứng trên đất, không kẹt trong vật", g ~= nil and n == #g.men and #lo == 0 and #ket == 0, ("%d/%d con | lơ lửng %s | kẹt %s"):format(n, g and #g.men or 0, table.concat(lo, ","), table.concat(ket, ",")))
		if not g then return end
		-- hình trên máy khách: đủ bộ phận, chân không lơ lửng
		task.wait(0.4)
		local ids, sai = {}, {}
		for _, o in g.men do if o.m then table.insert(ids, o.m.id) end end
		local h
		until_(function() -- máy khách dựng mỗi khung vài con: chờ tới khi con nào cũng có hình
			h = rf:InvokeClient(p, "quai", ids)
			for _, id in ids do if not h[tostring(id)] or h[tostring(id)].phan == 0 then return false end end
			return true
		end, 3)
		for _, o in g.men do
			local v = o.m and h[tostring(o.m.id)]
			if v and (v.phan < 5 or v.khoi < 6 or v.thap > 0.8 and not o.m.k.rinh) then table.insert(sai, ("%s %d bộ phận, %d khối, thấp nhất %.1f"):format(o.kind, v.phan, v.khoi or 0, v.thap or 99)) end
			if v and v.khoi and not hinh[o.kind] then hinh[o.kind] = ("%s: %d bộ phận, %d khối, thấp %.1f, cao %.1f"):format(o.kind, v.phan, v.khoi, v.thap, v.cao) end
		end
		check(mark.Name .. ": máy khách vẽ đủ hình", #sai == 0, table.concat(sai, "; "))
		-- quái có tới được người không: con nào cũng phải từng ở trong tầm 16 stud (hoặc bắn, gài từ xa)
		local gan, t0 = {}, os.clock()
		local function du(kind) local k = M.KINDS[kind] return k.back and (k.far or 39) + 1 or k.startAt > 16 and 24 or 16 end
		until_(function()
			me().f.invulnUntil = math.huge
			local r = at()
			local xong = true
			for i, o in g.men do
				local m = o.m
				if m then
					if m.state == "idle" then m.target, m.state = p, "chase" end
					local d = math.sqrt((m.x - r.X) ^ 2 + (m.z - r.Z) ^ 2)
					gan[i] = math.min(gan[i] or 999, d)
				end
				xong = xong and (gan[i] or 0) < du(o.kind)
			end
			return xong
		end, 9)
		local xa = {}
		for i, o in g.men do
			if (gan[i] or 999) >= du(o.kind) then table.insert(xa, ("%s còn %.0f"):format(o.kind, gan[i] or 999)) end
		end
		check(mark.Name .. ": quái tới được người", #xa == 0, #xa == 0 and ("%.1f giây"):format(os.clock() - t0) or table.concat(xa, ", ") .. (" | người %.0f %.0f %.0f, trại %.0f %.0f %.0f"):format(px, py, pz, q.X, q.Y, q.Z))
		local hep, tb = trong(q.X, dat(q.X, q.Z, q.Y) or q.Y, q.Z, 40)
		if tb < (boss_ and 26 or 18) then note(("%s chật: trung bình %.0f stud, hẹp nhất %.0f (%.0f, %.0f)"):format(mark.Name, tb, hep, q.X, q.Z)) end
		for _, o in g.men do if o.m then Mobs.strike(p, o.m, { damage = 1e7, poise = 0 }, Fight.clock(), o.m.x, o.m.z) end end
	end

	if phan == "N" then
		dungGio()
		-- ===== mốc =====
		local lech = {}
		for _, m in moc:GetChildren() do
			if m:IsA("BasePart") and m.Name ~= "TamBanDo" then
				local y = dat(m.Position.X, m.Position.Z, m.Position.Y)
				if not y or math.abs(y - m.Position.Y) > (m.Name:match("^Trai") and 3.6 or m.Name:match("^LaiBuon") and 5.6 or 2.5) then table.insert(lech, ("%s %.0f/%s"):format(m.Name, m.Position.Y, y and ("%.0f"):format(y) or "hụt")) end
			end
		end
		check("mốc nào cũng có đất ngay dưới (tâm trại là đống lửa cao 3 stud)", #lech == 0, table.concat(lech, ", "))
		for i = 1, 6 do
			local s = moc["SanBoss" .. i].Position
			local thap, cao, vuong = 0, 0, {}
			for r = 0, 50, 10 do
				for k = 1, 16 do
					local a = k * math.pi / 8
					local y = dat(s.X + math.cos(a) * r, s.Z + math.sin(a) * r, s.Y)
					if not y then table.insert(vuong, "hụt đất") continue end
					thap, cao = math.min(thap, y - s.Y), math.max(cao, y - s.Y)
				end
			end
			for _, b in workspace:GetPartBoundsInBox(CFrame.new(s + Vector3.new(0, 6, 0)), Vector3.new(100, 9, 100), over) do table.insert(vuong, b.Name) end
			check(("SanBoss%d: bằng phẳng, không vướng gì trong ô 100 stud"):format(i), cao - thap < 1.6 and #vuong == 0, ("đất %.1f tới %.1f | %d vật: %s"):format(thap, cao, #vuong, table.concat(vuong, ",", 1, math.min(6, #vuong))))
		end
		local S = require(Shared.SuKienLogic)
		for i, d in S.DUONG do
			local hut, bac, thap, y = 0, 0, 99, nil
			for g = 0, S.length(d), 2 do
				local x, z = S.along(d, g)
				local ny = Mobs.env.ground(x, z, y or 8)
				if not ny then hut += 1 elseif y and math.abs(ny - y) > 2.5 then bac += 1 note(("xe tang %d: bậc %.1f ở %.0f, %.0f"):format(i, ny - y, x, z)) end
				y = ny or y
				thap = math.min(thap, y or 99)
			end
			check(("xe tang đường %d: bám đất, không bậc, không xuống nước sâu"):format(i), hut == 0 and bac == 0 and thap > 1.5, ("%d hụt, %d bậc"):format(hut, bac))
		end
		-- ===== mực nước, máy khách =====
		local v = nuocKhach()
		check("đầu ngày 1 nước đầy, máy khách vẽ đúng mực", math.abs(v.muc - N.CAO) < 0.01 and #v.mat == 4 and math.abs(v.mat[1] - N.CAO) < 0.05, ("%s, %d tấm"):format(tostring(v.mat[1]), #v.mat))
		local cua = CollectionService:GetTagged(N.THE.cua)
		check("cửa Nhà Thờ chặn suốt ngày 1", #cua == 4 and cua[1].CanCollide and cua[1].Transparency < 1, #cua)
		-- ===== rơi xuống nước =====
		local sauKhong -- một chỗ dưới đáy
		for _, m in moc:GetChildren() do if m.Name:match("^Ruong") and m:GetAttribute("Ngap") and m:GetAttribute("Bac") == 2 then sauKhong = m.Position break end end
		batTu = false
		local datTin = {}
		Nuoc.onDat = function(q, mat) table.insert(datTin, { q, mat }) end
		local keo = 0
		ChongHack.onPull = function(_, w) keo += 1 note("kéo về: " .. tostring(w)) end
		go(sauKhong.X + 6, sauKhong.Y + 0.5, sauKhong.Z)
		check("rơi xuống chỗ sâu thì được đưa lên bờ khô", until_(function() return at().Y - 3 > 4 end, 3) and #datTin == 1, at())
		local f = me().f
		check("mất 8% máu", #datTin > 0 and datTin[1][2] == math.ceil(f.hpMax * N.MAU) and f.hp <= f.hpMax - datTin[1][2] + 2, ("%s, còn %.0f/%.0f"):format(tostring(datTin[1] and datTin[1][2]), f.hp, f.hpMax))
		task.wait(1.5)
		check("đứng yên trên bờ, không bị kéo ngược xuống", at().Y - 3 > 4 and #datTin == 1 and keo == 0, ("%s, kéo %d"):format(tostring(at()), keo))
		v = nuocKhach()
		check("máy khách báo bị nước cuốn vào bờ", v.dat == 1, v.dat)
		go(sauKhong.X + 6, sauKhong.Y + 0.5, sauKhong.Z)
		until_(function() return #datTin >= 2 end, 3)
		check("lặn lại ngay thì mất 12%", datTin[2] and datTin[2][2] == math.ceil(f.hpMax * N.MAU_LAI), datTin[2] and datTin[2][2])
		task.wait(0.5)
		me().f.hp = 5
		ChongHack.place(p, CFrame.new(sauKhong.X + 6, sauKhong.Y + 3.5, sauKhong.Z))
		until_(function() return #datTin >= 3 end, 3)
		check("sắp hết máu mà rơi xuống nước thì không mất thêm, không chết", me().f.hp >= 5 and not me().f.dead, me().f.hp)
		-- ===== gục dưới nước =====
		go(sauKhong.X + 6, 40, sauKhong.Z)
		until_(function() return at().Y - 3 > 4 and at().Y < 20 end, 4)
		task.wait(1)
		local truoc = #datTin
		Fight.knock(p)
		until_(function() return p:GetAttribute("ChoCuu") end, 2)
		local left = me().down and me().down.left
		if left then
			local moc0 = Fight.clock()
			ChongHack.place(p, CFrame.new(sauKhong.X + 6, sauKhong.Y + 3.5, sauKhong.Z))
			until_(function() return #datTin > truoc end, 3)
			task.wait(0.3)
			local d = me().down
			check("người gục được đưa lên bờ, không mất gì, giờ chờ cứu chạy tiếp", d ~= nil and at().Y > 5 and datTin[#datTin][2] == 0 and math.abs(left - d.left - (Fight.clock() - moc0)) < 1.2, d and ("còn %.1f giây"):format(d.left))
		else
			note("chơi một mình thì gục là chết hẳn, không có chờ cứu: bỏ qua mục người gục")
		end
		-- ===== nước rút =====
		go(moc.TamBanDo.Position.X + 60, 12, 190)
		until_(function() return not me().f.dead end, 3)
		batTu = true
		nuoc("ngay1", 418)
		task.wait(0.4)
		local c0 = nuocKhach().chuong
		check("trước 20 giây thì đổ chuông, hiện đếm giờ", until_(function() v = nuocKhach() return v.chuong == c0 + 1 and v.chu ~= "" end, 4), v.chu)
		nuoc("ngay1", 449)
		task.wait(0.5)
		v = nuocKhach()
		check("đang rút: máy khách vẽ mực ở giữa, khớp server", v.muc < 0 and v.muc > -25 and math.abs(v.muc - Nuoc.muc()) < 2.5 and math.abs(v.mat[1] - v.muc) < 0.6, ("%.1f, server %.1f"):format(v.muc, Nuoc.muc()))
		nuoc("ngay1", 470)
		task.wait(0.6)
		v = nuocKhach()
		check("rút xong: mặt nước ở " .. N.RUT, math.abs(v.mat[1] - N.RUT) < 0.05 and v.chu == "", v.mat[1])
		truoc = #datTin
		go(sauKhong.X + 6, sauKhong.Y + 0.5, sauKhong.Z)
		task.wait(1)
		check("lúc rút thì đứng dưới đáy được", at().Y < -20 and #datTin == truoc, at())
		-- rương dưới đáy: rút thì mở được, ngập thì không
		local r = workspace.DoTranDau
		local hop
		for _, m in r:GetChildren() do if m.Name:match("^Ruong%d") and flat(m:GetPivot().Position, sauKhong) < 4 then hop = m end end
		local neo = hop and hop:FindFirstChild("Neo")
		check("rương dưới đáy có mặt đúng chỗ", neo ~= nil and math.abs(neo.Position.Y - 3 - sauKhong.Y) < 2, neo and neo.Position)
		check("rương đó đang mở được vì nước rút", neo and not Loot.ngap(neo.Position.Y - 3))
		-- túi Đốm Sáng dưới đáy
		local st = (Loot.debug())[p]
		st.s.souls = 500
		Loot.died(p, sauKhong.X + 4, sauKhong.Y, sauKhong.Z)
		task.wait(0.5)
		local function tui() return st.bag and st.bag.model.Neo.Position.Y - 3 end
		local so = st.bag and st.bag.souls
		check("nước rút thì túi rơi nằm dưới đáy", tui() and tui() < -25, tui())
		-- quái dưới đáy: chọn boss trại dưới đáy, làm nó bị thương
		local mark
		for i = 1, 9 do local b = moc:FindFirstChild("BossNho" .. i) if b and b:GetAttribute("Ngap") then mark = mark or b end end
		go(mark.Position.X + 40, dat(mark.Position.X + 40, mark.Position.Z, mark.Position.Y) or mark.Position.Y, mark.Position.Z)
		local g
		check("boss dưới đáy ra khi nước rút", until_(function() for _, x in CanhGac.debug() do if x.mark == mark then g = x end end return g and g.men[1].m ~= nil end, 6), mark.Name)
		local con = g and g.men[1].m
		local mau
		if con then
			Mobs.strike(p, con, { damage = con.maxHp * 0.3, poise = 0 }, Fight.clock(), con.x, con.z)
			task.wait(0.3)
			mau = con.hp / con.maxHp
		end
		local trai
		for i = 1, 48 do local b = moc["Trai" .. i] if b:GetAttribute("Ngap") and flat(b.Position, mark.Position) < 240 then trai = trai or b end end
		-- ===== nước dâng =====
		truoc = #datTin
		batTu = false
		nuoc("ngay1", 640)
		task.wait(0.2)
		check("nước dâng: người còn dưới đáy bị cuốn lên bờ", until_(function() return at().Y > 5 end, 6) and #datTin > truoc, at())
		batTu = true
		nuoc("ngay1", 660)
		check("túi Đốm Sáng nổi lên bờ, đủ số", until_(function() return tui() and tui() > 4 end, 4) and st.bag.souls == so, tui())
		if neo then check("rương dưới đáy đang ngập thì server không cho mở", Loot.ngap(neo.Position.Y - 3) and hop.Parent ~= nil) end
		local con2 = 0
		until_(function()
			con2 = 0
			for _, m in Mobs.list() do if m.y < N.CAO - 3.1 then con2 += 1 end end
			return con2 == 0
		end, 3)
		check("nước ngập thì dưới đáy không còn quái nào", con2 == 0, con2)
		if con then
			go(mark.Position.X + 120, 40, mark.Position.Z)
			task.wait(1.6)
			check("nước ngập thì boss dưới đáy không ra", g.men[1].m == nil and not g.men[1].dead)
			nuoc("ngay1", 470)
			go(mark.Position.X + 40, dat(mark.Position.X + 40, mark.Position.Z, mark.Position.Y) or mark.Position.Y, mark.Position.Z)
			check("nước rút lại: boss hiện lại, vẫn là con đó, giữ máu đã mất", until_(function() return g.men[1].m ~= nil end, 4) and g.men[1].m == con and Mobs.has(con) and math.abs(con.hp / con.maxHp - mau) < 0.02, ("%.2f so với %.2f"):format(con.hp / con.maxHp, mau))
		end
		-- ===== nước nông: lội được, không bị cuốn, không mất máu, kể cả lúc nước đầy =====
		do
			local le, thu, D = {}, 0, require(Shared.BanDoDam)
			batTu = false
			nuoc("cao", 60)
			task.wait(0.4)
			for _, t in D.TANG do
				if t.loai ~= "nong" then continue end
				local cho
				for _, v3 in t.vung do -- một chỗ nông thật, đất trống
					for k = 1, 6 do
						local x, z = v3[1] + math.cos(k) * 25, v3[2] + math.sin(k) * 25
						local h = not cho and workspace:Raycast(Vector3.new(x, 40, z), Vector3.new(0, -80, 0), ray)
						if h and h.Position.Y > 1 and h.Position.Y < 3.2 then cho = h.Position end
					end
				end
				if not cho then table.insert(le, t.ten .. " không thấy chỗ nông") continue end
				thu += 1
				Fight.revive(p, moc.SanBoss1.CFrame)
				task.wait(0.3)
				local hp, tin = me().f.hp, #datTin
				ChongHack.place(p, CFrame.new(cho + Vector3.new(0, 3.2, 0)))
				task.wait(1)
				if #datTin ~= tin or me().f.hp < hp or flat(at(), cho) > 6 then table.insert(le, t.ten) end
			end
			check("nước đầy: đứng ở chỗ nông nào cũng không bị cuốn, không mất máu", thu >= 8 and #le == 0, thu .. " chỗ, " .. table.concat(le, ", "))
			-- quét cả map: ngoài Lòng Phố Chìm không còn chỗ nào sâu quá đầu gối
			local G, sau = require(Shared.DamMap), {}
			local function xaHo(x: number, z: number): boolean -- cách mép hồ sâu ít nhất 36 stud, khỏi dính dốc bờ
				for k = 0, 7 do
					for r = 12, 36, 12 do if G.cao(x + math.cos(k * math.pi / 4) * r, z + math.sin(k * math.pi / 4) * r) < 0 then return false end end
				end
				return G.cao(x, z) > 0
			end
			for x = -1500, 1500, 30 do
				for z = -1500, 1500, 30 do
					local h = xaHo(x, z) and workspace:Raycast(Vector3.new(x, 200, z), Vector3.new(0, -400, 0), ray)
					if h and Nuoc.sau(h.Position.Y) then table.insert(sau, ("%d, %d cao %.0f"):format(x, z, h.Position.Y)) end
				end
			end
			check("ngoài hồ Phố Chìm không còn chỗ nào bị cuốn", #sau == 0, #sau .. ": " .. table.concat(sau, " | ", 1, math.min(8, #sau)))
			Fight.revive(p, moc.SanBoss1.CFrame)
			batTu = true
			-- hốc núi (123, -1563) leo ra ngoài được: luật viền phải kéo lại
			local ra = Vector3.new(123, 0, -1563).Unit
			local Di = require(script.Parent.DiChuyenMap)
			local ngoai
			for d = 1563, 1800, 6 do if not ngoai and Di.lost(ra.X * d, 60, ra.Z * d) then ngoai = d end end
			check("hốc núi: ra khỏi viền chừng nào thì bị kéo về", ngoai ~= nil, ngoai and ("cách tâm %d stud"):format(ngoai))
			if ngoai then
				local h = workspace:Raycast(Vector3.new(ra.X * (ngoai + 6), 300, ra.Z * (ngoai + 6)), Vector3.new(0, -400, 0), ray)
				ChongHack.place(p, CFrame.new(ra.X * (ngoai + 6), h and h.Position.Y + 3.2 or 60, ra.Z * (ngoai + 6)))
				check("hốc núi: đứng ngoài viền thì được đưa vào trong", until_(function() return not Di.lost(at().X, at().Y, at().Z) and at() * Vector3.new(1, 0, 1) ~= Vector3.zero and flat(at(), Vector3.zero) < ngoai - 10 end, 5), at())
			end
		end
		-- ===== quái lội xuống chỗ sâu =====
		nuoc("ngay1", 0)
		go(moc.SanBoss1.Position.X, moc.SanBoss1.Position.Y + 0.5, moc.SanBoss1.Position.Z)
		local q = Mobs.spawn("LinhDaoNgu", at().X + 10, at().Y - 3, at().Z, { quiet = true })
		if q then
			q.x, q.y, q.z = sauKhong.X, sauKhong.Y, sauKhong.Z
			check("quái gọi riêng lội xuống nước thì về bờ", until_(function() return q.y > 4 end, 3) and Mobs.has(q), q.y)
			Mobs.remove(q)
		end
		-- ===== ngày 2 =====
		Nuoc.ngay(2, false, Fight.clock())
		task.wait(0.5)
		v = nuocKhach()
		check("ngày 2 bắt đầu bằng nước rút, cửa Nhà Thờ mở", math.abs(v.mat[1] - N.RUT) < 0.05 and not cua[1].CanCollide and cua[1].Transparency == 1, v.mat[1])
		check("lao mình xuống đáy từ trên đê không bị coi là gian lận", keo == 0, keo)
		ChongHack.onPull, Nuoc.onDat = nil, nil
		-- ===== chỗ dậy sau khi chết: khô cả lúc nước đầy =====
		nuoc("ngay1", 0)
		task.wait(0.3)
		local uot = {}
		for i = 1, 16 do
			local b = moc:FindFirstChild("TruChuong" .. i)
			local g2 = b and Dat.gan(b.Position.X, b.Position.Z, nil, 14, 60)
			if not g2 or g2.Y < 5 then table.insert(uot, "TruChuong" .. i) end
		end
		check("cạnh trụ chuông nào cũng có chỗ khô để dậy", #uot == 0, table.concat(uot, ", "))
	elseif phan == "A" or phan == "B" or phan == "E" then -- 48 trại chia ba, 9 boss nhỏ chia ba
		dungGio()
		nuoc("ngay1", 470) -- nước rút: trại dưới đáy cũng ra
		task.wait(0.6)
		local le = phan == "A" and 0 or phan == "B" and 1 or 2
		for i = 1, 48 do if i % 3 == le then trai(moc["Trai" .. i], false) end end
		for i = 1, 9 do local b = moc:FindFirstChild("BossNho" .. i) if b and i % 3 == le then trai(b, true) end end
		for _, s in hinh do note(s) end
	elseif phan == "C" then
		-- thiếu phần máy khách thì InvokeClient chờ mãi: báo hỏng ngay, đừng treo
		local co = false
		task.spawn(function() co = rf:InvokeClient(p, "co") end)
		if not until_(function() return co end, 10) then
			check("place thử có gắn phần máy khách", false)
			return
		end
		if R.NHANH == 1 then note("ngày dài thật 15 phút: bài này cần khoảng 1.100 giây") end
		local ds, keo = {}, 0
		ChongHack.onPull = function(_, w) keo += 1 note("kéo về: " .. tostring(w) .. " ở " .. tostring(at())) end
		for i = 1, 48 do table.insert(ds, moc["Trai" .. i]) end
		local qua, ket, lui = 0, 0, {}
		-- suốt ngày: nước đổi mấy lần, máy khách vẽ lệch nhiều nhất, có con quái nào đứng trong nước không
		local lan, truocMuc, lechNuoc, uotQuai, datLan = {}, nil, 0, 0, 0
		Nuoc.onDat = function() datLan += 1 end
		local theo = task.spawn(function()
			while Run.stage == "day" do
				local muc = Nuoc.muc()
				local m = muc >= N.CAO - 0.1 and "cao" or muc <= N.RUT + 0.1 and "rut" or nil
				if m and m ~= truocMuc then
					truocMuc = m
					table.insert(lan, ("%s@%.0f"):format(m, Fight.clock() - Run.startAt))
				end
				local v = nuocKhach()
				if #v.mat > 0 then lechNuoc = math.max(lechNuoc, math.abs(v.mat[1] - Nuoc.muc())) end
				if muc >= N.CAO - 0.1 then
					local n = 0
					for _, q in Mobs.list() do n += q.state ~= "dead" and q.y < N.CAO - 3.5 and 1 or 0 end
					uotQuai = math.max(uotQuai, n)
				end
				task.wait(0.5)
			end
		end)
		local function song() return Run.stage == "day" end
		-- cho bộ tìm đường biết chỗ nào ngập: khối vô hình phủ mọi chỗ thấp hơn mức bị cuốn, nước đầy thì cấm đi qua
		local day0 = N.CAO - N.SAU
		for _, o in { { -1, -1 }, { -1, 1 }, { 1, -1 }, { 1, 1 } } do
			local k = Instance.new("Part")
			k.Anchored, k.CanCollide, k.CanQuery, k.CanTouch, k.Transparency = true, false, false, false, 1
			k.Size, k.Position = Vector3.new(1900, 100, 1900), Vector3.new(o[1] * 950, day0 - 50, o[2] * 950)
			local md = Instance.new("PathfindingModifier")
			md.Label, md.Parent, k.Parent = "Ngap", k, workspace
		end
		local function duongKho(a: Vector3, b: Vector3): (boolean, string, number)
			local path = game:GetService("PathfindingService"):CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 10, Costs = { Ngap = math.huge } })
			pcall(path.ComputeAsync, path, a, b)
			local ds2, thap = path:GetWaypoints(), 1e9
			for _, w in ds2 do thap = math.min(thap, w.Position.Y) end
			return path.Status == Enum.PathStatus.Success and thap >= day0 - 0.5, path.Status.Name, thap
		end
		local function chay(goal: Vector3, secs: number)
			local path = game:GetService("PathfindingService"):CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 10, Costs = { Ngap = Nuoc.muc() > N.RUT + 6 and math.huge or 1 } })
			local ok = pcall(path.ComputeAsync, path, at() - Vector3.new(0, 2.5, 0), goal + Vector3.new(0, 0.5, 0))
			local list = {}
			local uot = false
			for _, w in ok and path:GetWaypoints() or {} do
				table.insert(list, w.Position)
				uot = uot or N.sau(Nuoc.muc(), w.Position.Y + 3)
			end
			if uot then return nil, "nuoc" end -- bộ tìm đường không biết có nước: đường này lội qua đầm đang đầy
			if #list == 0 then return nil, "không tìm ra đường (" .. path.Status.Name .. ")" end
			return rf:InvokeClient(p, list, secs)
		end
		local canh = task.spawn(function() while true do if me() and me().f then me().f.invulnUntil = math.huge end task.wait(0.1) end end)
		do -- nước đầy: từ chỗ đứng đi bộ khô chân tới được các trại, sân boss gần đây (bộ tìm đường chỉ dò được quãng ngắn)
			local duoc, hong = 0, {}
			for _, m in moc:GetChildren() do
				if (m.Name:match("^Trai") or m.Name:match("^SanBoss") or m.Name:match("^TruChuong")) and not m:GetAttribute("Ngap") then
					local ke, xa = nil, 1e9 -- mốc khô gần nhất với nó
					for _, k in moc:GetChildren() do
						local d = flat(k.Position, m.Position)
						if k ~= m and d > 60 and d < xa and (k.Name:match("^Trai") or k.Name:match("^SanBoss")) and not k:GetAttribute("Ngap") then ke, xa = k, d end
					end
					local ok, why, thap = duongKho(m.Position + Vector3.new(7, 1, 0), ke.Position + Vector3.new(7, 1, 0))
					if ok then duoc += 1 else table.insert(hong, ("%s-%s %s %.0f"):format(m.Name, ke.Name, why, thap)) end
				end
			end
			note(("nước đầy, đường khô giữa hai mốc kề nhau: %d được, %d chưa ra: %s"):format(duoc, #hong, table.concat(hong, "; ")))
		end
		while song() and #ds > 0 do
			local s = Fog.state(Fight.clock())
			local vong = s and s.next or s
			local best, far = nil, 1e9
			for i, m in ds do
				local d = flat(m.Position, at())
				if d < far and (not vong or FogLogic.outside(vong, m.Position.X, m.Position.Z) < -30) then best, far = i, d end
			end
			if not best then
				if #lui == 0 then break end
				for _, m in lui do table.insert(ds, m) end -- các trại bị nước chặn: chờ một lúc rồi thử lại
				table.clear(lui)
				task.wait(8)
				continue
			end
			local m = table.remove(ds, best)
			local tu = at()
			local r, why = chay(m.Position + Vector3.new(6, 0, 0), math.min(40, far / 14 + 6))
			local con = flat(at(), m.Position)
			if why == "nuoc" then
				table.insert(lui, m)
			elseif song() then
				if con < 22 then qua += 1 elseif r then ket += 1 end
				if con >= 22 then note(("đi tới %s không trọn, còn %.0f stud: %s | từ %.0f %.0f %.0f"):format(m.Name, con, r and (r.stuck ~= "" and r.stuck or "hết giờ") or why, tu.X, tu.Y, tu.Z)) end
				task.wait(0.6)
				for _, q in Mobs.list() do if (q.x - at().X) ^ 2 + (q.z - at().Z) ^ 2 < 1600 then Mobs.strike(p, q, { damage = 1e7, poise = 0 }, Fight.clock(), q.x, q.z) end end
				if con >= 22 then go(m.Position.X + 5, m.Position.Y, m.Position.Z) end
			end
		end
		if song() then -- hết trại trong vòng: chạy tới sân
			local r, why = chay(Run.site.Position + Vector3.new(0, 0, 40), 60)
			if song() then if why ~= "nuoc" then check("chạy bộ tới được sân boss", flat(at(), Run.site.Position) < 70, r and r.stuck or why) end end
		end
		check("chạy bộ cả ngày qua được các trại", qua >= 5 and ket <= qua / 4, ("%d trại tới nơi, %d lần kẹt hoặc hết giờ"):format(qua, ket))
		note(("nước đổi: %s | người bị cuốn %d lần"):format(table.concat(lan, " "), datLan))
		check("đi lại bình thường không bị kéo về", keo == 0, keo)
		if song() then -- còn giờ: máy bị sửa lơ lửng trên đất Terrain thì phải bị kéo về
			local n = keo
			rf:InvokeClient(p, 6, 3)
			check("lơ lửng 6 stud trên đất thì bị kéo về", keo > n, keo - n)
		end
		-- chờ theo giờ thật còn lại của ngày (ngày thật 900 giây)
		if not check("hết giờ thì trời tối, vào trận đêm", until_(function() return Run.stage == "night" and boss() ~= nil end, R.DAY[#R.DAY].at + 30), ("%s, giây %.0f của ngày"):format(Run.stage, Fight.clock() - Run.startAt)) and boss() == nil then
			task.cancel(canh)
			ChongHack.onPull = nil
			return
		end
		check("trong ngày nước rút rồi dâng lại, đủ hai lần đổi", #lan >= 3 and lan[1]:match("^cao") ~= nil and lan[2]:match("^rut") ~= nil and lan[3]:match("^cao") ~= nil, table.concat(lan, " "))
		check("máy khách vẽ mặt nước theo kịp cả ngày", lechNuoc < 3, lechNuoc)
		check("nước đầy thì không con quái nào đứng dưới nước quá lâu", uotQuai <= 2, uotQuai)
		task.wait(2)
		check("đêm: người và boss đứng trong sân của map", flat(at(), Run.site.Position) < 50 and math.abs(at().Y - 3 - Run.site.Position.Y) < 3, at())
		boss().hp = 1
		until_(function() ask("play", 3) return Run.stage ~= "night" end, 25)
		check("thắng đêm 1 thì sang rạng sáng", Run.stage == "dawn", Run.stage)
		check("rồi sang ngày 2, đứng trên đất, quái vẫn ra", until_(function() return Run.stage == "day" and Run.day == 2 end, 40) and until_(function() return at().Y > -10 end, 3), Run.stage .. " " .. tostring(at()))
		task.cancel(canh)
		ChongHack.onPull = nil
	elseif phan == "G" then -- trận ngắn (chạy kèm NHANH = 3): nước đổi sớm hơn, cửa Nhà Thờ đóng, trùm đúng danh sách của map
		workspace:SetAttribute(require(Shared.TranNganLogic).CO, true)
		Run.forceBoss = nil
		Run.startMatch(7)
		check("trận ngắn trên Map 3 bắt đầu", until_(function() return Run.stage == "day" and Run.ngan end, 30), Run.stage)
		local canh = task.spawn(function() while true do if me() and me().f then me().f.invulnUntil = math.huge end task.wait(0.1) end end)
		local lan, truoc = {}, nil
		until_(function()
			local muc = Nuoc.muc()
			local m = muc >= N.CAO - 0.1 and "cao" or muc <= N.RUT + 0.1 and "rut" or nil
			if m and m ~= truoc and Run.stage == "day" then truoc = m table.insert(lan, ("%s@%.0f"):format(m, (Fight.clock() - Run.startAt) * R.NHANH)) end
			return Run.stage == "night" and boss() ~= nil
		end, R.DAY[#R.DAY].at + 40)
		check("trận ngắn: nước rút rồi dâng đúng giờ", #lan == 3 and lan[1]:match("^cao") ~= nil and lan[2]:match("^rut@3[67]%d") ~= nil and lan[3]:match("^cao@56%d") ~= nil, table.concat(lan, " "))
		local id = Run.boss
		local khai = require(script.Parent.ChonTran).map()
		check("trận ngắn: trùm nằm trong danh sách của map", table.find(khai.boss, id) ~= nil and table.find(khai.boss, "LaoLaiDoChim") ~= nil, table.concat(khai.boss, ", ") .. " | gặp " .. tostring(id))
		check("trận ngắn: người và trùm đứng trong sân", flat(at(), Run.site.Position) < 50 and math.abs(at().Y - 3 - Run.site.Position.Y) < 3, at())
		if boss() then boss().hp = 1 end
		until_(function() ask("play", 3) return Run.stage ~= "night" end, 25)
		check("thắng trùm thì trận ngắn kết thúc", until_(function() return Run.stage ~= "night" and Run.stage ~= "dawn" end, 20), Run.stage)
		task.cancel(canh)
	elseif phan == "K" then -- đầm mỗi trận một kiểu: ép từng kiểu, đếm quái thật ở trại, câu báo, độ mù, độ trong của nước
		local Loot2, K = Loot, require(Shared.DamKieu)
		local function dem(mark)
			go(mark.Position.X, mark.Position.Y + 3.2, mark.Position.Z + 60)
			local n, dia, truoc = 0, 0, -1
			until_(function()
				n, dia = 0, 0
				for _, m in Mobs.list() do
					if (m.hx - mark.Position.X) ^ 2 + (m.hz - mark.Position.Z) ^ 2 < 40 ^ 2 then n += 1 dia += m.kind == "DiaBun" and 1 or 0 end
				end
				local yen = n > 0 and n == truoc
				truoc = n
				task.wait(0.6)
				return yen
			end, 12)
			return n, dia
		end
		check("place thử ghim seed thì không bốc kiểu nào", Nuoc.dam == nil and workspace:GetAttribute(K.THUOC_TINH) == nil, Nuoc.dam)
		local bo, chim
		for i = 1, 48 do
			local b = moc["Trai" .. i]
			if b:GetAttribute("Ngap") then chim = chim or b elseif not bo and b:GetAttribute("Quai1") ~= "CuaMangMo" and K.satNuoc(b.Position.X, b.Position.Z) then bo = b end
		end
		ask("skWatch")
		local goc = nuocKhach()
		local so = {}
		for _, kieu in { "khong", "dia", "trong" } do
			Nuoc.epDam = kieu ~= "khong" and kieu or nil
			Run.startMatch(7)
			check(kieu .. ": vào trận", until_(function() return Run.stage == "day" end, 40) and Nuoc.dam == Nuoc.epDam, Nuoc.dam)
			if kieu ~= "khong" then
				check(kieu .. ": màn hình báo đúng câu", until_(function() return ask("skBanner", K.BANG[kieu].bao) end, 14))
				check(kieu .. ": Đốm Sáng nhân đúng số", math.abs(Loot2.dom - K.BANG[kieu].dom) < 0.001, Loot2.dom)
			end
			dungGio()
			Nuoc.doi("rut")
			task.wait(1.5)
			local a, b = dem(bo)
			local c = dem(chim)
			local k = nuocKhach()
			so[kieu] = { bo = a, dia = b, chim = c, trong = k.trong, mu = k.mu }
			note(("%s: %s %d con, %d đỉa | %s %d con | mặt nước %.2f, mù %.3f"):format(kieu, bo.Name, a, b, chim.Name, c, k.trong or -1, k.mu or -1))
		end
		local g, d, n = so.khong, so.dia, so.trong
		check("Mùa Đỉa: trại sát nước có đỉa thật, số con như cũ", d.dia > g.dia and d.bo == g.bo, d.dia)
		check("Mùa Đỉa: trại dưới đáy, nước, mù như thường", d.chim == g.chim and math.abs(d.trong - g.trong) < 0.01 and math.abs(d.mu - g.mu) < 0.01)
		check("Nước Trong: trại dưới đáy thêm đúng một con, trên bờ như cũ", n.chim == g.chim + 1 and n.bo == g.bo and n.dia == g.dia, n.chim)
		check("Nước Trong: mặt nước trong hơn, mù còn chưa tới một nửa", n.trong > g.trong + 0.2 and n.mu < g.mu * 0.5, ("%.2f, %.3f"):format(n.trong, n.mu))
		Nuoc.epDam = nil
		Run.startMatch(7)
		until_(function() return Run.stage == "day" end, 40)
		check("sang trận thường thì nước và mù trở lại như cũ", until_(function() local k = nuocKhach() return math.abs(k.trong - g.trong) < 0.01 and math.abs(k.mu - g.mu) < 0.01 end, 8))
	elseif phan == "W" then -- sáu cơ quan, Lồng Chuông, Thuyền Tang
		local CoQuan, Dam, C, K = require(script.Parent.CoQuan), require(script.Parent.CoQuanDam), require(Shared.CoQuanLogic), require(Shared.DamCoQuan)
		dungGio()
		nuoc("cao", 0)
		K.THUYEN.tre = 1e9 -- thuyền để cuối bài
		Dam.epThuyen = true
		CoQuan.start(1)
		local _, by, mem = CoQuan.debug()
		local function dem(k) return #(by[k] or {}) end
		local so = ("cống %d, bè %d, ván %d, chuông %d, thùng %d, thuyền %d, sàn %d, báo động %d"):format(dem("BeCong"), dem("BeKeo"), dem("CauMuc"), dem("ChuongTau"), dem("ThungNoi"), dem("ThuyenTang"), dem("SanKeo"), dem("BaoDong"))
		check("cơ quan: đọc đủ, không món nào sai", #CoQuan.bad == 0 and dem("BeCong") == 3 and dem("BeKeo") == 4 and dem("CauMuc") == 6 and dem("ChuongTau") == 8 and dem("ThungNoi") == 12 and dem("ThuyenTang") == 1 and dem("SanKeo") == 4 and dem("BaoDong") == 8, so .. " | " .. table.concat(CoQuan.bad, "; "))
		do -- nút cơ quan không được chen với nút rương, trụ chuông, lái buôn: cùng phím, cái gần hơn giành mất
			local chen = {}
			for _, list in by do
				for _, e in list do
					for _, pr in (e.model or game:GetService("Teams")):GetDescendants() do
						if pr:IsA("ProximityPrompt") and pr.Parent:IsA("BasePart") and e.kind ~= "ThuyenTang" and e.kind ~= "RuongAn" then
							for _, x in (workspace:WaitForChild("DoTranDau", 20) or workspace):GetDescendants() do
								if x:IsA("ProximityPrompt") and x.Parent:IsA("BasePart") then
									local d = (x.Parent.Position - pr.Parent.Position).Magnitude
									if d < 12 then table.insert(chen, ("%s ~ %s %.1f"):format(e.model.Name, x.Parent.Parent.Name, d)) end
								end
							end
						end
					end
				end
			end
			check("nút cơ quan không chen với nút khác", #chen == 0, table.concat(chen, "; "))
		end
		local keo = {}
		ChongHack.onPull = function(_, why) table.insert(keo, why) end
		local function bam(e, ten) local ok, v = pcall(rf.InvokeClient, rf, p, "bam", { e.model.Name, ten }) return ok and v or tostring(v) end
		local function xem(e, ten) local ok, v = pcall(rf.InvokeClient, rf, p, "xemCQ", { e.model.Name, ten }) return ok and type(v) == "table" and v or { cf = CFrame.new(0, -999, 0), an = -1, v = Vector3.zero, toi = Vector3.zero, loi = tostring(v) } end
		local function hinhCua(e) return e.model.Hinh end
		local function gan(v: Vector3, xa: number) -- chỗ đứng được gần v
			for r = 0, xa, 2 do
				for i = 1, 12 do
					local a = i * math.pi / 6
					local x, z = v.X + math.cos(a) * r, v.Z + math.sin(a) * r
					local y = dat(x, z, v.Y - 2)
					if y and math.abs(y + 3 - v.Y) < 6 and #workspace:GetPartBoundsInBox(CFrame.new(x, y + 3.8, z), Vector3.new(3, 5, 3), over) == 0 then return Vector3.new(x, y + 3.2, z) end
				end
			end
			return v + Vector3.new(0, 3, 0)
		end
		local function toi(v: Vector3) go(v.X, v.Y, v.Z) task.wait(0.4) end

		do -- bị đưa đi xa mà đất chưa tải kịp: phải đứng chờ, không lọt xuống lòng đất
			local lot, xa = {}, 0
			for i = 1, 9 do
				local san = moc:FindFirstChild("SanBoss" .. i) or moc:FindFirstChild("Trai" .. i * 5)
				local b = san.Position
				Fight.revive(p, CFrame.new(b))
				local thap = 1e9
				local t0 = os.clock()
				while os.clock() - t0 < 2.5 do
					thap = math.min(thap, at().Y - b.Y)
					task.wait()
				end
				if thap < 1.5 then table.insert(lot, ("sân %d thấp nhất %.1f"):format(i, thap)) end
			end
			local ok, v = pcall(rf.InvokeClient, rf, p, "nuoc")
			check("đưa đi xa chín lần, không lần nào lọt xuống đất", #lot == 0, table.concat(lot, "; ") .. " | máy khách phải chờ " .. tostring(ok and v.doiDat) .. " lần")
			-- giả như đất chưa tải: đưa lên lưng trời, dưới chân không có gì trong tầm dò. Phải neo lại, rồi hết giờ chờ thì thả
			ChongHack.on = false
			local b = moc.SanBoss1.Position + Vector3.new(0, 300, 0)
			Fight.revive(p, CFrame.new(b))
			task.wait(3)
			local y3 = at().Y - b.Y
			task.wait(5)
			check("dưới chân chưa có đất thì được neo lại, chờ quá lâu thì thả", y3 > 2 and at().Y - b.Y < -20, ("sau 3 giây %.1f, sau 8 giây %.1f"):format(y3, at().Y - b.Y))
			Fight.revive(p, CFrame.new(moc.SanBoss1.Position))
			task.wait(1)
			ChongHack.on = true
			table.clear(keo)
		end
		-- ===== Bể Cống =====
		for i, e in by.BeCong do
			local ten = "cống " .. i
			local neo = e.model.Neo.Position
			toi(gan(neo, 8))
			check(ten .. ": cửa đang đóng, chặn người", e.cua ~= nil and e.cua.CanCollide)
			local r0 = xem(e, "Nuoc").cf.Y
			local chu = bam(e, "Neo")
			check(ten .. ": quay tay thì nước xả rồi cửa mở", until_(function() return e.cua and not e.cua.CanCollide end, 8), chu)
			task.wait(2.6)
			local v, c = xem(e, "Nuoc"), xem(e, "Cua/Khung")
			check(ten .. ": hình nước tụt, cửa lên", r0 - v.cf.Y > e.o.rut - 1 and c.cf.Y - e.cua.Position.Y > e.o.len - 1.5, ("nước tụt %.1f, cửa lên %.1f"):format(r0 - v.cf.Y, c.cf.Y - e.cua.Position.Y))
			local r = e.ruong
			local rp = r and r:GetPivot().Position
			toi((e.cf * CFrame.new(0, 3.4, -4)).Position)
			check(ten .. ": vào trong được, rương nằm trong tầm với", rp and flat(at(), rp) < 14 and #keo == 0, rp and ("cách %.1f"):format(flat(at(), rp)) .. " " .. table.concat(keo, ","))
			table.clear(keo)
		end

		-- ===== sàn bánh xe, Lồng Chuông =====
		for i, e in by.SanKeo do
			local ten = e.o.long and "lồng chuông" or "sàn bánh xe " .. i
			if e.o.long then
				nuoc("rut", 60)
				task.wait(0.6)
				toi(gan(e.model.NeoTren.Position, 8))
				bam(e, "NeoTren")
				check("lồng: chưa mở từ dưới thì ở trên không gọi được", e.di == nil and not mem[e.key])
			end
			local chim = Nuoc.sau(e.cf.Y) -- chân sàn ở đáy chìm: nước đầy thì không dùng được
			if chim then
				note(ten .. (": chân sàn ở đáy chìm (cao %.1f), chỉ dùng lúc nước rút"):format(e.cf.Y))
				nuoc("rut", 60)
				task.wait(0.6)
			end
			local v = (e.model.NeoDuoi.Position - e.cf.Position) * Vector3.new(1, 0, 1)
			toi(e.cf.Position + Vector3.new(0, 3.4, 0) + v.Unit * 2.5) -- đứng trên sàn, phía tay quay (trại 14 có rương sát sàn, đứng giữa thì rương giành phím)
			local chu = bam(e, "NeoDuoi")
			if not e.di and e.cao == 0 then note(("%s: chưa chạy | người %s | nút %s | ngập %s | %s"):format(ten, tostring(at()), tostring(e.model.NeoDuoi.Position), tostring(Loot.ngap(e.model.NeoDuoi.Position.Y - 3)), tostring(select(2, Loot.reach(p, e.model.NeoDuoi.Position.X, e.model.NeoDuoi.Position.Y - 3, e.model.NeoDuoi.Position.Z, 15))))) end
			local dau = at().Y
			check(ten .. ": lên tới nơi, người lên theo", until_(function() return e.cao == e.o.len and not e.di end, e.o.len / 18 + 6) and (task.wait(0.3) or true) and at().Y - dau > e.o.len - 2, ("lên %.1f / %.1f | %s"):format(at().Y - dau, e.o.len, chu))
			check(ten .. ": không bị kéo về lúc đi", #keo == 0, table.concat(keo, ","))
			table.clear(keo)
			if chim and not e.o.long then nuoc("cao", 0) end
			if e.o.long then
				toi(gan(e.model.NeoTren.Position, 8))
				task.wait(10)
				check("lồng: không tự xuống, mở luôn hết trận", e.cao == e.o.len and mem[e.key] == true)
				bam(e, "NeoTren")
				check("lồng: gọi xuống từ trên được", until_(function() return e.cao == 0 and not e.di end, e.o.len / 18 + 6), e.cao)
				nuoc("cao", 0)
			end
		end

		-- ===== Bè Kéo Dây =====
		for i, e in by.BeKeo do
			local ten = "bè " .. i
			task.wait(0.3)
			toi(e.chan.Position + Vector3.new(0, 4.4, 0))
			local chu = bam(e, "NeoA")
			check(ten .. ": kéo dây thì chạy sang bờ kia, người đi theo", e.di ~= nil and until_(function() return e.f == 1 and not e.di end, e.o.dai / 14 + 5) and (task.wait(0.3) or true) and flat(at(), e.b.Position) < 8 and at().Y > 5, ("cách bến B %.1f, cao %.1f | %s"):format(flat(at(), e.b.Position), at().Y, chu))
			check(ten .. ": không bị kéo về", #keo == 0, table.concat(keo, ","))
			local v = xem(e, "Be/Chan")
			check(ten .. ": hình khớp chỗ thật", (v.cf.Position - e.chan.Position).Magnitude < 1.2, (v.cf.Position - e.chan.Position).Magnitude)
			table.clear(keo)
		end
		nuoc("rut", 60)
		task.wait(0.8)
		do
			local e = by.BeKeo[1]
			toi(gan(e.model.NeoB.Position, 10))
			bam(e, "NeoB")
			check("bè: nước rút thì không chạy, nằm sát đáy", e.di == nil and e.chan.Position.Y < 0, e.chan.Position.Y)
		end
		nuoc("cao", 0)

		-- ===== Cầu Ván Mục =====
		for i, e in by.CauMuc do
			local v = e.van[1]
			toi(v.chan.Position + Vector3.new(0, 3.6, 0))
			local t0 = os.clock()
			local bao = until_(function() return v.roi ~= nil end, 2)
			local roi = until_(function() return v.lai ~= nil end, 3)
			local rot = until_(function() return at().Y < v.chan.Position.Y end, 2)
			check(("ván %d: giẫm lên thì báo rồi mới sập, người rơi xuống"):format(i), bao and roi and rot and not v.chan.CanCollide, ("%.2f giây, đủ %d nhịp"):format(os.clock() - t0, #e.van))
			table.clear(keo)
			if i == 1 then
				toi(moc.SanBoss1.Position + Vector3.new(0, 3.2, 0))
				v.lai = Fight.clock() + 0.5
				check("ván: một lúc sau liền lại", until_(function() return v.chan.CanCollide end, 3) and e.model:GetAttribute("Roi1") == nil)
			end
		end

		-- ===== Chuông Thuyền =====
		do
			local e = by.ChuongTau[1]
			local bd
			for _, b in by.BaoDong do if b.id == e.id then bd = b end end
			check("chuông thuyền: có lính canh cùng tên", bd ~= nil, e.id)
			check("chuông còn thì lính canh hô được", bd and Dam.cam(bd) == false)
			local b = e.box
			Fight.onSwing(p, { x = b.x + 30, y = b.y - 8, z = b.z, lx = -1, lz = 0, reach = 60, dot = 0.9, kind = "shot" }, Fight.clock())
			check("bắn trúng thì chuông câm, lính canh hô không ai nghe", mem[e.key] == true and bd and Dam.cam(bd) == true)
			toi(gan(Vector3.new(b.x + 10, b.y - 10, b.z), 20))
			task.wait(0.4)
			local v = xem(e, "Chuong")
			check("chuông câm thì nhìn thấy vẹo hẳn", math.abs(v.cf.UpVector.Y) < 0.9 or math.abs(v.cf.RightVector.Y) > 0.3, v.loi)
		end

		-- ===== Thùng Nổi =====
		task.wait(0.5)
		for i, e in by.ThungNoi do
			local ten = "thùng " .. i
			local b = e.box
			local bo = Nuoc.bo(b.x, b.z)
			toi(bo + Vector3.new(0, 3.2, 0))
			local st = Loot.debug()[p]
			st.s.dung = {} -- túi trống thì mới thấy đồ vào
			local d = Vector3.new(b.x - at().X, 0, b.z - at().Z)
			local nam = ("bờ cách %.0f stud | %s cao %.1f, người %s, bờ %s"):format(d.Magnitude, e.model.Name, b.y, tostring(at()), tostring(bo))
			local noi = math.abs(e.khung.Position.Y - b.y) < 0.5 and math.abs(b.y - 4.6) < 0.6
			Fight.onSwing(p, { x = at().X, y = at().Y - 3, z = at().Z, lx = d.Unit.X, lz = d.Unit.Z, reach = d.Magnitude + 10, dot = 0.9, kind = "shot" }, Fight.clock())
			local vo = mem[e.key] == true
			task.wait(0.9)
			check(ten .. ": nổi ngang mặt nước, đứng trên bờ bắn trúng thì vỡ, được đồ", noi and vo and #st.s.dung > 0, nam .. " | món " .. #st.s.dung)
			if vo then check(ten .. ": hình biến mất", xem(e, "").an > 0.95, xem(e, "").loi) end
		end

		-- ===== Thuyền Tang =====
		do
			K.THUYEN.tre = 0
			local b
			check("thuyền: hiện ra lúc nước đầy", until_(function() b = Dam.thuyen() return b and b.stage == "di" and b.x ~= 0 end, 5), b and b.stage)
			if not b then return end
			local function boong(x, z) return CFrame.new(b.x, b.y, b.z) * CFrame.Angles(0, b.yaw, 0) * Vector3.new(x, K.THUYEN.san + 3.4, z) end
			local function tren() return K.trenThuyen(b.x, b.y, b.z, b.yaw, at().X, at().Y, at().Z, 1) end
			toi(boong(3.5, 2))
			task.wait(1)
			toi(boong(3.5, 2))
			table.clear(keo)
			check("thuyền: bước lên boong được", tren(), at())
			until_(function() return not b.do_ end, 16)
			local x0, z0 = b.x, b.z
			task.wait(6)
			check("thuyền đang trôi thì người đi theo, không rớt, không bị kéo", tren() and #keo == 0 and (b.x - x0) ^ 2 + (b.z - z0) ^ 2 > 40 ^ 2, ("trôi %.0f stud, lệch %.1f | %s"):format(math.sqrt((b.x - x0) ^ 2 + (b.z - z0) ^ 2), (at() - boong(3.5, 2)).Magnitude, table.concat(keo, ",")))
			local v = xem(b.e, "Chan")
			check("thuyền: hình khớp chỗ thật", (v.cf.Position - Vector3.new(b.x, b.y + 2.86, b.z)).Magnitude < 3, (v.cf.Position - Vector3.new(b.x, b.y + 2.86, b.z)).Magnitude)
			for i, q in { { -3.4, -11 }, { 3.4, -11 }, { -3.4, 11.5 }, { 3.4, 11.5 } } do
				toi(boong(q[1], q[2]))
				local chu = bam(b.e, "NeoDen" .. i)
				check(("thuyền: dập đèn %d"):format(i), until_(function() return b.den[i] == true end, 2), chu .. " " .. tostring(tren()))
				if i == 1 then check("dập đèn đầu tiên thì thuyền dừng lại", b.stage == "dung", b.stage) end
			end
			check("đủ bốn đèn thì phải giữ thuyền", b.stage == "giu", b.stage)
			local st, nhieu, tong, dom = Loot.debug()[p], 0, {}, 0
			dom = st.s.souls
			local cho = #st.pending
			toi(boong(3.5, 1))
			until_(function()
				me().f.invulnUntil = math.huge
				local n = 0
				for _, m in b.quan do
					tong[m] = true
					if Mobs.has(m) then n += 1 if m.state ~= "idle" and os.clock() % 5 < 0.2 then Mobs.strike(p, m, { damage = 1e7, poise = 0 }, Fight.clock(), m.x, m.z) end end
				end
				nhieu = math.max(nhieu, n)
				return b.stage == "xong"
			end, 60)
			local n = 0
			for _ in tong do n += 1 end
			check("giữ đủ giờ thì quan tài mở, có thưởng", b.stage == "xong" and st.s.souls > dom and #st.pending > cho, ("%s | quái leo lên %d, cùng lúc nhiều nhất %d"):format(b.stage, n, nhieu))
			check("một người thì ba đợt, mỗi đợt một con", n == 3, n)
			task.wait(2.5)
			nuoc("rut", 60)
			check("nước rút thì thuyền tan, người được đưa vào bờ", until_(function() return b.e.model:GetAttribute("Hien") == nil end, 4) and (task.wait(0.6) or true) and dat(at().X, at().Z, at().Y - 3) ~= nil, at())
		end
		ChongHack.onPull = nil
	elseif phan == "V" then -- đồ riêng của map: Búa Xích, Lọ Giải Độc, Vỏ Ốc Chìm
		Nuoc.epDam = "tang" -- trận thử ghim seed nên không tự bốc kiểu
		Nuoc.tran(7, false)
		dungGio()
		local san = moc.SanBoss1.Position
		local Do = require(Shared.DoDungLogic)
		local function dung(id) return Do.count(Loot.state(p), id) end
		go(san.X, san.Y + 0.5, san.Z)
		check("có hình Búa Xích trong game", game:GetService("ReplicatedStorage").DoHoa.Map3_Do:FindFirstChild("BuaXich") ~= nil and game:GetService("ReplicatedStorage").DoHoa.Map3_Do:FindFirstChild("Du_giaidoc") ~= nil)
		-- Búa Xích: qua khiên thật, trong Mobs.strike
		local function danh(kind, sau, loai)
			local x, y, z = at().X, at().Y - 3, at().Z
			local m = Mobs.spawn(kind, x, y, z - 6, { quiet = true })
			if not m then return -1 end
			m.x, m.z, m.yaw, m.state, m.untilT, m.blockAt = x, z - 6, sau and 0 or math.pi, "guard", Fight.clock() + 9, 0
			local hp = m.hp
			if loai then
				Mobs.strike(p, m, { damage = 30, poise = 5, kind = loai }, Fight.clock(), x, z)
			else -- đúng đường của một nhát vung thật (Fight gọi Mobs.hit)
				for _, o in table.clone(Mobs.list()) do if o ~= m then Mobs.remove(o) end end
				Mobs.hit(p, x, m.y, z, 0, -1, 14, 0, 30, 5, Fight.clock(), 1, nil)
			end
			local d = hp - m.hp
			Mobs.remove(m)
			return d
		end
		local s = Loot.state(p)
		s.weapons[1] = { id = "ChuyDai", tier = 1 }
		s.equip = 1
		Loot.changed(p)
		local cua1, cong1, khien1 = danh("CuaMangMo", false), danh("KeGiuCong", true), danh("LinhKhienThap", false)
		s.weapons[1] = { id = "BuaXich", tier = 2 }
		Loot.changed(p)
		until_(function() return me().f.mods.weapon == "BuaXich" end, 2)
		local cua2, cong2, khien2 = danh("CuaMangMo", false), danh("KeGiuCong", true), danh("LinhKhienThap", false)
		check("cầm Búa Xích trên tay thật", me().f.mods.weapon == "BuaXich" and p.Character:FindFirstChild("VuKhi") ~= nil and p.Character.VuKhi:GetAttribute("Ten") == "BuaXich" and #p.Character.VuKhi:GetChildren() > 40, me().f.mods.weapon)
		check("Búa Xích: mai cua, cửa cống, khiên tháp đều không cản được", cua2 > cua1 * 1.5 and cong2 > cong1 * 1.5 and khien2 > khien1 * 1.5, ("cua %d > %d, cống %d > %d, khiên %d > %d"):format(cua1, cua2, cong1, cong2, khien1, khien2))
		check("ném dao lúc cầm Búa Xích thì khiên vẫn cản", danh("LinhKhienThap", false, "nem") < khien2 * 0.6)
		-- Lọ Giải Độc: trúng phi tiêu thật
		local function trungDoc(uong)
			batTu = false
			p:SetAttribute("Dung_giaidoc", nil)
			me().f.hp = me().f.hpMax
			local docs, cu = 0, Mobs.onDoc
			local mat, truoc = 0, me().f.hp
			Mobs.onDoc = function(q) docs += 1 if cu then cu(q) end end
			local m = Mobs.spawn("KeThoiPhiTieu", at().X, at().Y - 3, at().Z - 20, { quiet = true, target = p })
			until_(function()
				me().f.invulnUntil = 0
				if me().f.hp < 120 then me().f.hp = me().f.hpMax end
				if uong and docs == 0 and not p:GetAttribute("Dung_giaidoc") then uong() end
				return docs > 0
			end, uong and 12 or 25)
			if m and Mobs.has(m) then Mobs.remove(m) end
			local n = docs
			task.wait(0.6)
			me().f.hp = me().f.hpMax
			truoc = me().f.hp
			return n, function(giay) task.wait(giay) mat = truoc - me().f.hp return mat end
		end
		local n1, do1 = trungDoc(nil)
		local mat1 = do1(4)
		check("trúng phi tiêu ba lần thì ngấm độc, đủ đau", n1 > 0 and mat1 >= 27, ("4 giây mất %d máu, cả cơn khoảng %d trên %d"):format(mat1, M.ATTACKS.ThoiTieu.tich.dau * M.ATTACKS.ThoiTieu.tich.lau, me().f.hpMax))
		local st = Loot.debug()[p]
		st.s.dung = {}
		Loot.use(p, "giaidoc", 2)
		check("túi nhận Lọ Giải Độc", dung("giaidoc") == 2, dung("giaidoc"))
		Do.take(st.s, "giaidoc")
		Fight.buff(p, "giaidoc")
		task.wait(1.2)
		me().f.hp = me().f.hpMax - 5
		local truoc = me().f.hp
		task.wait(3)
		check("uống vào thì hết độc ngay", me().f.hp >= truoc and (p:GetAttribute("Dung_giaidoc") or 0) > Fight.clock(), truoc - me().f.hp)
		local n2 = trungDoc(function() Fight.buff(p, "giaidoc") end)
		check("đang có thuốc thì không ngấm độc lại", n2 == 0, n2)
		-- Vỏ Ốc Chìm
		for _, m in table.clone(Mobs.list()) do Mobs.remove(m) end
		s.luat = "vooc"
		Loot.changed(p)
		batTu = true
		go(san.X, san.Y + 0.5, san.Z)
		me().f.hp = 100
		task.wait(2)
		local h1 = me().f.hp
		task.wait(5)
		local h2 = me().f.hp
		check("Vỏ Ốc: đứng yên thì hồi dần", h1 <= 104 and h2 - h1 > 6 and h2 - h1 < 25, ("%.0f > %.0f > %.0f"):format(100, h1, h2))
		me().f.hp = 100
		local t0 = os.clock()
		while os.clock() - t0 < 5 do ChongHack.place(p, CFrame.new(san.X + math.sin(os.clock()) * 12, san.Y + 3.4, san.Z)) task.wait(0.1) end
		check("Vỏ Ốc: đang đi thì không hồi", me().f.hp <= 104, me().f.hp)
		me().f.hp = me().f.hpMax * 0.7 - 2
		task.wait(7)
		check("Vỏ Ốc: tới 70% máu thì thôi", math.abs(me().f.hp - me().f.hpMax * 0.7) < 1.5, me().f.hp / me().f.hpMax)
		-- rớt mạng vào lại: còn nguyên
		local vk, du, kieu = s.weapons[1].id, dung("giaidoc"), workspace:GetAttribute("DamKieu")
		Fight.leave(p)
		task.wait(1)
		Fight.enter(p)
		local lai = until_(function() return me() ~= nil and me().ready and Loot.state(p) ~= nil end, 10)
		task.wait(1)
		local s2 = Loot.state(p)
		check("vào lại thì trời vẫn đúng kiểu của trận", kieu ~= nil and workspace:GetAttribute("DamKieu") == kieu and Nuoc.dam == kieu, kieu)
		check("rớt mạng vào lại: còn Búa Xích, bùa, thuốc", lai and s2.weapons[1].id == vk and vk == "BuaXich" and s2.luat == "vooc" and dung("giaidoc") == du and me().f.mods.weapon == "BuaXich" and me().f.mods.luat == "vooc", ("%s %s %d"):format(s2.weapons[1].id, tostring(s2.luat), dung("giaidoc")))
	elseif phan == "Q" then -- nét riêng của từng con, trên sân boss 1 cho phẳng
		dungGio()
		CanhGac.NEAR = 0
		local tam = moc.SanBoss1.Position
		local function sinh(kind, z, don, xa)
			Mobs.clear()
			go(tam.X, tam.Y + 0.5, tam.Z + xa)
			batTu = false
			me().f.invulnUntil = 0
			local m = Mobs.spawn(kind, tam.X, tam.Y, tam.Z + (z or 0), { quiet = true, yaw = math.pi })
			if don then
				m.k = table.clone(m.k)
				m.k.attacks, m.k.back, m.k.run, m.k.strafe = { [don] = 1 }, m.k.back and 0, 0, 0
				m.target, m.state, m.cool = p, "chase", 0
			end
			return m
		end
		local function khach(m) return (rf:InvokeClient(p, "quai", { m.id }))[tostring(m.id)] end
		local keo = 0
		ChongHack.onPull = function(_, w) keo += 1 note("kéo về: " .. tostring(w)) end
		for _, kind in { "DiaBun", "KeThoiPhiTieu", "NamDiBo", "KeGiuCong", "NguoiChetDuoi", "CuaMangMo", "LinhCheoThuyen", "XaThu", "KhongLoDa", "CanhMoDen", "MuLuoiChim", "CaNuotChuong", "ThoLanNang", "ThoLanNhe" } do
			for don in M.KINDS[kind].attacks do
				local cfg = M.ATTACKS[don]
				local xa = cfg.sau and -8 or cfg.from and cfg.from + 5 or cfg.shape == "arrow" and 20 or math.min(cfg.range - 2, 7 + M.KINDS[kind].radius)
				local m = sinh(kind, 0, don, xa)
				if cfg.sau then m.k.turn = 0 end
				local hp, bao, mat = me().f.hp, nil, nil
				until_(function()
					if m.atk and not bao then bao = m.atk.hitAt - m.atk.startAt end
					if me().f.hp < hp then mat = hp - me().f.hp end
					return mat ~= nil
				end, 8)
				check(("%s: đòn %s báo trước rồi trúng người đứng yên"):format(kind, don), bao and bao >= 0.5 and mat ~= nil, ("báo %s, mất %s"):format(tostring(bao), tostring(mat)))
			end
			local m = sinh(kind, 0, nil, 30)
			m.senseAt, m.untilT = math.huge, math.huge
			task.wait(0.8)
			local v = khach(m)
			check(kind .. ": hình đủ, đứng chạm đất", v.phan >= 6 and v.khoi >= 6 and (m.k.rinh or math.abs(v.thap) < 1.6), ("%d bộ phận, %d khối, thấp %.2f, cao %.1f"):format(v.phan, v.khoi or 0, v.thap or 99, v.cao or 0))
			if m.k.rinh then check(kind .. ": đang rình thì nằm thấp", v.cao < 4, v.cao) end
		end
		-- chèo đẩy lùi
		local m = sinh("LinhCheoThuyen", 0, "CheoQuet", 7)
		local z0, hp = at().Z, me().f.hp
		until_(function() return me().f.hp < hp end, 6)
		task.wait(0.7)
		check("chèo quét: trúng thì bị đẩy lùi chừng 8 stud", at().Z - z0 > 4.5 and at().Z - z0 < 12, at().Z - z0)
		-- lưới, cống: chân chậm
		m = sinh("MuLuoiChim", 0, "LuoiQuang", 18)
		check("mụ lưới: có tấm lưới bay ra", until_(function() return (rf:InvokeClient(p, "vat")).LuoiNem ~= nil end, 6))
		hp = me().f.hp
		until_(function() return me().f.hp < hp end, 6)
		check("mụ lưới: trúng thì chân chậm", (me().f.slowUntil or me().chamTill or 0) > Fight.clock() or (p:GetAttribute("Cham") ~= nil), tostring(me().f.slowUntil))
		-- phi tiêu: ba lần thì ngấm độc
		m = sinh("KeThoiPhiTieu", 0, "ThoiTieu", 18)
		local phat, luc, ngam, cu = 0, nil, false, Mobs.onDoc
		Mobs.onDoc = function(q) ngam = true if cu then cu(q) end end
		hp = me().f.hp
		until_(function()
			local h = me().f.hp
			if h < hp then
				phat += 1
				if ngam then luc = luc or phat end
			end
			hp = h
			return luc ~= nil or phat > 5
		end, 30)
		Mobs.onDoc = cu
		check("phi tiêu: trúng ba lần thì mới ngấm độc", luc == 3, ("độc sau %s mũi"):format(tostring(luc)))
		-- cá hút người
		m = sinh("CaNuotChuong", 0, "CaNuot", 15)
		z0 = at().Z
		until_(function() return m.atk ~= nil end, 5)
		task.wait(1)
		check("cá nuốt: đang há mồm thì hút người lại", z0 - at().Z > 2, z0 - at().Z)
		-- chuông trong bụng: đánh sườn ba lần
		m = sinh("CaNuotChuong", 0, nil, 30)
		m.senseAt = math.huge
		local yaw = m.yaw
		for i = 1, 9 do
			m.yaw, m.keuAt, m.state = yaw, 0, "chase"
			Mobs.strike(p, m, { damage = 5, poise = 0 }, Fight.clock(), m.x + 7, m.z)
			task.wait(0.15)
			if i % 3 == 0 then check(("cá: đủ ba tiếng chuông thì choáng (lượt %d)"):format(i // 3), m.state == "stagger", m.state) end
		end
		check("cá: chuông rơi ra ngoài", m.sot == 0 and until_(function() local v = rf:InvokeClient(p, "vat") return v.Chuong or v.ManhGay end, 2) ~= nil, m.sot)
		-- cặp thợ lặn: có ống nối, đánh vỡ bễ thì đứt
		Mobs.clear()
		go(tam.X, tam.Y + 0.5, tam.Z + 30)
		local a = Mobs.spawn("ThoLanNang", tam.X - 6, tam.Y, tam.Z, { quiet = true, yaw = math.pi })
		local b = Mobs.spawn("ThoLanNhe", tam.X + 6, tam.Y, tam.Z, { quiet = true, yaw = math.pi })
		a.ban, b.ban, a.senseAt, b.senseAt, a.untilT, b.untilT = b, a, math.huge, math.huge, math.huge, math.huge
		task.wait(1)
		check("thợ lặn: có ống thở nối hai người", until_(function() return (rf:InvokeClient(p, "vat").OngTho or 0) >= 10 end, 3), rf:InvokeClient(p, "vat").OngTho)
		Mobs.strike(p, b, { damage = b.maxHp * 0.2, poise = 0 }, Fight.clock(), b.x, b.z - 6)
		check("thợ lặn: vỡ bễ thì ống đứt, người nặng gục", until_(function() return a.state == "stagger" and rf:InvokeClient(p, "vat").OngTho == nil end, 2), a.state)
		check("bị đẩy, bị hút không bị coi là gian lận", keo == 0, keo)
		Mobs.clear()
		ChongHack.onPull = nil
	elseif phan == "X" then -- để người nhìn: mở place bằng tay, đặt workspace "Canh" = "trai Trai9", "nuoc cao", "nuoc rut", "di x y z", "boss MeDamLay", "don SongBun", "het"
		dungGio()
		local canh = task.spawn(function() while true do if me() and me().f then me().f.invulnUntil = math.huge end task.wait(0.1) end end)
		local xong = false
		local function lam(c)
			if c[1] == "nuoc" then
				Nuoc.doi(c[2], Fight.clock() - (tonumber(c[3]) or 0))
			elseif c[1] == "di" then
				go(tonumber(c[2]), tonumber(c[3]), tonumber(c[4]))
			elseif c[1] == "trai" then
				local m = moc[c[2]]
				go(m.Position.X, (dat(m.Position.X, m.Position.Z + 24, m.Position.Y) or m.Position.Y) + 0.5, m.Position.Z + 24)
			elseif c[1] == "boss" then
				Run.day = c[2] == "LaoLaiDoChim" and 2 or 3
				Run.site, Run.forceBoss = Run.sites[Run.day], nil
				go(Run.site.Position.X, Run.site.Position.Y, Run.site.Position.Z + 30)
				Run.toNight()
			elseif c[1] == "don" then
				Fight.force(p, c[2], tonumber(c[3]) or 14)
			elseif c[1] == "dung" then
				Fight.hold()
			elseif c[1] == "het" then
				xong = true
			end
		end
		until_(function()
			local c = workspace:GetAttribute("Canh")
			if c then
				workspace:SetAttribute("Canh", nil)
				local ok, loi = pcall(lam, c:split(" "))
				workspace:SetAttribute("CanhXong", ok and c .. " | " .. tostring(at()) or tostring(loi))
			end
			return xong
		end, 1500)
		task.cancel(canh)
	else -- D: Mẹ Đầm Lầy đêm 3. L: Lão Lái Đò Chìm đêm 2
		local id = phan == "L" and "LaoLaiDoChim" or "MeDamLay"
		dungGio()
		Run.forceBoss = nil
		Run.day = phan == "L" and 2 or 3
		local s = Run.sites[Run.day]
		go(s.Position.X, s.Position.Y, s.Position.Z + 30)
		Run.site = s
		Run.toNight()
		check("đêm này gặp " .. id, until_(function() local b = boss() return Run.stage == "night" and b and b.cfg.id == id end, 12), boss() and boss().cfg.id)
		local C = boss().cfg
		task.wait(1.5)
		local tam = workspace.SanDau.TamSan.Position
		local function dung(z)
			Fight.revive(p, CFrame.lookAt(tam + Vector3.new(0, 0, z), tam))
			Fight.refill(p)
			task.wait(0.4)
		end
		local keo = 0
		ChongHack.onPull = function(_, w) keo += 1 note("kéo về: " .. tostring(w)) end
		Fight.hold()
		dung(14)
		boss().x, boss().z, boss().yaw = 0, 0, math.pi
		task.wait(1)
		local v = rf:InvokeClient(p, "boss")
		check("hình mới của Map 3, chân chạm đất", v.khoi > 10 and v.thap < 0.8 and v.cao > 11, ("%d khối, thấp %.1f, cao %.1f"):format(v.khoi, v.thap, v.cao))
		if phan == "D" then check("cỡ mới của Mẹ Đầm Lầy", C.RADIUS == 6.5 and C.ATTACKS.DapBun.range == 18, C.RADIUS) end
		local function don(pha)
			for name, a in C.ATTACKS do
				if a.pha and a.pha ~= pha then continue end
				dung(a.inner and a.inner + 5 or a.keo and 18 or math.min(a.range or 14, 12))
				boss().x, boss().z, boss().yaw = 0, 0, math.pi
				me().f.invulnUntil = 0
				local hp, z0 = me().f.hp, at().Z - tam.Z
				Fight.force(p, name, a.inner and a.inner + 5 or a.keo and 18 or 9)
				local trung = until_(function() return me().f.hp < hp end, 3.5)
				if a.keo then
					task.wait(0.8)
					check(name .. ": móc trúng thì bị kéo lại gần", z0 - (at().Z - tam.Z) > 7, z0 - (at().Z - tam.Z))
				end
				Fight.hold()
				check(name .. ": đứng yên thì trúng", trung, ("mất %.0f, cách boss %.1f, cao %.1f"):format(hp - me().f.hp, flat(at() - tam, Vector3.new(boss().x, 0, boss().z)), at().Y - tam.Y))
			end
		end
		don(1)
		if phan == "L" then
			check("dạng một: có áo, chưa thấy con thú", v.hien.Ao and not v.hien.ConThu and not v.hien.ChiTrai)
			dung(14)
			me().f.invulnUntil = math.huge
			local b = boss()
			b.hp, b.roarDue, b.state, b.untilT = b.maxHp * 0.49, true, "recover", 0
			check("nửa máu thì đổi dạng", until_(function() return b.state == "roar" end, 3))
			task.wait(1)
			v = rf:InvokeClient(p, "boss")
			check("đang gục: vẫn là cái xác, nằm thấp", v.hien.Ao and not v.hien.ConThu, ("cao %.1f"):format(v.cao))
			local hp = b.hp
			dung(6)
			ask("tap", "Danh")
			task.wait(0.8)
			check("đang đổi dạng: chém không ăn", b.hp == hp and b.state == "roar", hp - b.hp)
			until_(function() return b.state ~= "roar" end, 5)
			task.wait(0.3)
			v = rf:InvokeClient(p, "boss")
			check("dạng hai: áo rơi mất, con thú và hai chi hiện ra", not v.hien.Ao and v.hien.ConThu and v.hien.ChiTrai and v.hien.ChiPhai, ("thấp %.1f, cao %.1f"):format(v.thap, v.cao))
			don(2)
			check("móc kéo không bị coi là gian lận", keo == 0, keo)
			b.hp, b.phase = b.maxHp, 1
		end
		-- đánh thật bằng nút tới thắng, máu người đầy lại khi sắp gục
		dung(14)
		boss().state, boss().untilT = "recover", 0
		local t0, pha, xaNhat, ngoai, chet, trung = os.clock(), {}, 0, 0, 0, 0
		boss().maxHp, boss().hp = boss().maxHp * 0.15, boss().maxHp * 0.15
		local mau = me().f.hp
		local canh = game:GetService("RunService").Heartbeat:Connect(function()
			local b, f = boss(), me() and me().f
			if b then
				pha[b.phase or 1] = pha[b.phase or 1] or os.clock() - t0
				xaNhat = math.max(xaNhat, math.abs(b.x), math.abs(b.z))
			end
			if f then
				if math.abs(at().Y - 3 - tam.Y) > 14 then ngoai += 1 end
				if f.hp < mau then trung += 1 end
				if f.dead then chet += 1 end
				if f.hp < f.hpMax then f.hp = f.hpMax end
				mau = f.hp
			end
		end)
		until_(function() ask("play", 5) return Run.stage ~= "night" end, 200)
		canh:Disconnect()
		check("đánh đủ các pha tới thắng", pha[2] ~= nil and (phan == "L" or pha[3] ~= nil) and Run.stage ~= "night" and chet == 0, ("pha 2 lúc %.0f giây, xong %.0f giây, dính %d đòn, gục %d"):format(pha[2] or -1, os.clock() - t0, trung, chet))
		check("boss và người không ra khỏi sân", xaNhat <= 52 and ngoai < 10, ("boss xa tâm nhất %.0f, người lạc tầng %d nhịp"):format(xaNhat, ngoai))
		check("thắng thì qua bước sau", until_(function() return Run.stage == (phan == "D" and "result" or "dawn") end, 6), Run.stage)
		ChongHack.onPull = nil
	end
	print(("[AUTOTEST] GHI | tổng %d điều cần xem"):format(ghi))
end
