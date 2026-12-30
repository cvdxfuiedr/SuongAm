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

	if phan == "N" then
		dungGio()
		-- ===== mốc =====
		local lech = {}
		for _, m in moc:GetChildren() do
			if m:IsA("BasePart") and m.Name ~= "TamBanDo" then
				local y = dat(m.Position.X, m.Position.Z, m.Position.Y)
				if not y or math.abs(y - m.Position.Y) > (m.Name:match("^Trai") and 3.6 or 2.5) then table.insert(lech, ("%s %.0f/%s"):format(m.Name, m.Position.Y, y and ("%.0f"):format(y) or "hụt")) end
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
			local hut, bac, y = 0, 0, nil
			for g = 0, S.length(d), 6 do
				local x, z = S.along(d, g)
				local ny = Mobs.env.ground(x, z, y or 8)
				if not ny then hut += 1 elseif y and math.abs(ny - y) > 4 then bac += 1 end
				y = ny or y
			end
			check(("xe tang đường %d: bám đất, không bậc, không xuống nước"):format(i), hut == 0 and bac == 0 and y > 4, ("%d hụt, %d bậc"):format(hut, bac))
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
		check("mất 15% máu", #datTin > 0 and datTin[1][2] == math.ceil(f.hpMax * 0.15) and f.hp <= f.hpMax - datTin[1][2] + 2, ("%s, còn %.0f/%.0f"):format(tostring(datTin[1] and datTin[1][2]), f.hp, f.hpMax))
		task.wait(1.5)
		check("đứng yên trên bờ, không bị kéo ngược xuống", at().Y - 3 > 4 and #datTin == 1 and keo == 0, ("%s, kéo %d"):format(tostring(at()), keo))
		v = nuocKhach()
		check("máy khách báo bị nước cuốn vào bờ", v.dat == 1, v.dat)
		go(sauKhong.X + 6, sauKhong.Y + 0.5, sauKhong.Z)
		until_(function() return #datTin >= 2 end, 3)
		check("lặn lại ngay thì mất 30%", datTin[2] and datTin[2][2] == math.ceil(f.hpMax * 0.3), datTin[2] and datTin[2][2])
		task.wait(0.5)
		me().f.hp = 5
		ChongHack.place(p, CFrame.new(sauKhong.X + 6, sauKhong.Y + 3.5, sauKhong.Z))
		until_(function() return #datTin >= 3 end, 3)
		check("sắp hết máu mà rơi xuống nước thì còn 1 máu, không chết", me().f.hp >= 1 and me().f.hp < 5 and not me().f.dead, me().f.hp)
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
		-- ===== Rãnh Sâu luôn ngập =====
		truoc = #datTin
		local ranh = workspace:Raycast(Vector3.new(560, 100, 1), Vector3.zero, ray)
		for x = -1500, 1500, 60 do
			for z = -1500, 1500, 60 do
				if not ranh then local h = workspace:Raycast(Vector3.new(x, 60, z), Vector3.new(0, -200, 0), ray) if h and h.Position.Y < -55 then ranh = h end end
			end
		end
		if check("tìm được Rãnh Sâu", ranh ~= nil) or ranh then
			ChongHack.place(p, CFrame.new(ranh.Position + Vector3.new(0, 4, 0)))
			check("nước rút mà xuống Rãnh Sâu thì vẫn bị cuốn lên", until_(function() return at().Y > -40 end, 4) and #datTin > truoc, at())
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
	end
	print(("[AUTOTEST] GHI | tổng %d điều cần xem"):format(ghi))
end
