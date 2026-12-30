-- Autotest cơ quan của rừng (Map 2). Chạy: tools\autotest.ps1 -Phan chayRung -TimeoutSec 300
-- Cần art/Map2_Canh.rbxm (hoặc chép vào tmp/): bài này bốc vài món thật trong NetRieng ra một sân thử trên cao, rồi gọi CoQuan đọc lại.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local C = require(ReplicatedStorage.Shared.CoQuanLogic)
local R = require(ReplicatedStorage.Shared.RungLogic)
local ChongHack = require(script.Parent.ChongHack)
local CoQuan = require(script.Parent.CoQuan)

local CHO = { -- món -> chỗ đặt trên sân
	MatThan1 = { -130, -130 }, MatThan2 = { -130, 0 }, MatThan3 = { -130, 130 }, NhuaSong1 = { 0, 140 },
	VongDayLeo1 = { 0, 0 }, ThanCayTreo1 = { 0, -70 }, HoLa1 = { 60, 0 }, HoLa2 = { 60, 40 },
	SanKeoDay1 = { 130, 100 }, ToQuaTreo1 = { 60, -80 }, ToQuaTreo2 = { 100, -80 }, HinhQua = { 130, -10 }, ReKho1 = { 60, 100 },
}

local function run(t)
	local check, until_, Fight, Run, Mobs, Loot, p = t.check, t.until_, t.Fight, t.Run, t.Mobs, t.Loot, t.p
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "ThuCoQuan", ReplicatedStorage
	local function may(...) return rf:InvokeClient(p, ...) end
	local function me() return (Fight.debug())[p] end
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 70), Run.stage)
	task.wait(1.5)
	local kho = ServerStorage:FindFirstChild("DoThu")
	local net = kho and kho:FindFirstChild("NetRieng", true)
	check("có mẫu cơ quan thật của map 2", net ~= nil)
	if not net then
		return
	end
	local dau = p.Character.HumanoidRootPart.Position
	local vao = (workspace.BanDo.Moc.TamBanDo.Position - dau) * Vector3.new(1, 0, 1)
	local at = dau + vao.Unit * 260 + Vector3.new(0, 260, 0) -- sân rộng 340 stud: phải cao hơn núi viền, và nằm trọn trong viền map kẻo bị kéo về
	local san = Instance.new("Folder")
	san.Name = "SanThuRung"
	local function box(x, y, z, sx, sy, sz)
		local b = Instance.new("Part")
		b.Anchored, b.Size, b.Position = true, Vector3.new(sx, sy, sz), at + Vector3.new(x, y, z)
		b.Material, b.Color, b.Parent = Enum.Material.Slate, Color3.fromRGB(84, 84, 92), san
		return b
	end
	box(0, -1, 0, 340, 2, 360)
	CoQuan.stop() -- cơ quan có thật trên map đang chạy: gỡ thẻ ra, bài này chỉ thử món của rừng
	for _, tag in C.THE do
		for _, x in CollectionService:GetTagged(tag) do
			if x:IsDescendantOf(workspace) then
				CollectionService:RemoveTag(x, tag)
			end
		end
	end
	local cu = {}
	for ten, xz in CHO do
		local m = net:FindFirstChild(ten)
		check("mẫu " .. ten, m ~= nil)
		if m then
			m = m:Clone()
			local goc = m:GetPivot()
			if ten == "HinhQua" then -- quạ và mốc của nó, cùng Id
				local moc
				for _, q in net:GetChildren() do
					if q.Name == "QuaCanh" and q:GetAttribute("Id") == m:GetAttribute("Id") then
						moc = q:Clone()
					end
				end
				local tam = m.Khung.CFrame
				local toi = CFrame.new(at + Vector3.new(xz[1], 10.8, xz[2])) * CFrame.Angles(0, math.pi / 2, 0) -- nhìn về -X
				local dich = toi * tam:Inverse()
				moc.CFrame = dich * moc.CFrame
				m:PivotTo(dich * goc)
				moc.Parent = san
			else
				local vung = m:FindFirstChild("Vung") -- có khối này thì gốc của Model nằm giữa nó
				local cao = ten == "ReKho1" and 5.5 or ten:match("^HoLa") and 1.6 or vung and vung.Size.Y / 2 or 0
				m:PivotTo(CFrame.new(at + Vector3.new(xz[1], cao + (ten:match("^SanKeo") and 0.6 or 0), xz[2])))
			end
			m.Parent = san
			cu[ten] = m
		end
	end
	local len = cu.SanKeoDay1:GetAttribute("Len")
	box(130, len + 0.6 - 1, 100 - 6 - 15, 40, 2, 30) -- sàn trên cao, sát mép -Z
	san.Parent = workspace.BanDo.Hinh
	kho:Destroy()
	CoQuan.start(1)
	local _, by, mem = CoQuan.debug()
	check("đọc đủ, không món nào sai", #CoQuan.bad == 0 and #by.MatThan == 3 and #by.NhuaSong == 1 and #by.Vong == 1 and #by.CayTreo == 1 and #by.HoLa == 2 and #by.SanKeo == 1 and #by.ToQua == 2 and #by.HinhQua == 1 and #by.BaoDong == 1 and #by.TuongNut == 1, table.concat(CoQuan.bad, "; "))
	local function go(x, z, lx, lz, y)
		local pos = at + Vector3.new(x, y or 0, z)
		Fight.revive(p, CFrame.lookAt(pos, at + Vector3.new(lx or x, y or 0, lz or z - 5)))
		task.wait(0.7)
	end
	local function clock() return Fight.clock() end
	local function feet() local r = p.Character.HumanoidRootPart.Position return r - at end
	local function heal() me().f.hp = me().f.hpMax end
	local function swing(x, z, lx, lz, kind, reach)
		local v = Vector3.new(lx, 0, lz).Unit
		Fight.onSwing(p, { x = at.X + x, y = at.Y, z = at.Z + z, lx = v.X, lz = v.Z, reach = reach or 9, dot = 0.4, kind = kind }, clock())
	end
	local function sach() -- dọn quái quanh sân thử
		for _, m in table.clone(Mobs.list()) do
			if math.abs(m.y - at.Y) < 40 then Mobs.remove(m) end
		end
	end
	local function chup(name, x, y, z, lx, ly, lz)
		may("cam", at + Vector3.new(x, y, z), at + Vector3.new(lx, ly, lz))
		task.wait(0.3)
		print("[AUTOTEST] CHUP " .. name)
		task.wait(1.2)
		may("quayve")
	end
	local keo = {}
	local cuKeo = ChongHack.onPull
	ChongHack.onPull = function(q, why)
		table.insert(keo, why)
		if cuKeo then cuKeo(q, why) end
	end

	-- ===== rễ khô =====
	local re = by.TuongNut[1]
	check("rễ khô: lấy đúng khối Khung, chặn người", (re.size - Vector3.new(10, 11, 3)).Magnitude < 0.1 and re.model.Chan.CanCollide, re.size)
	go(60, 110, 60, 100)
	swing(60, 105, 0, -1, "heavy")
	swing(60, 105, 0, -1, "heavy")
	check("hai đòn nặng thì rễ gãy", #by.TuongNut == 0)

	-- ===== võng =====
	go(0, 40, 0, 0)
	local vong = by.Vong[1]
	local to = Mobs.spawn("KySiGiao", at.X, at.Y, at.Z - 24, { target = p, bac = 1 })
	check("quái to lao qua võng: đứng im, võng rách", to ~= nil and until_(function() return mem[vong.key] and to.state == "stagger" end, 8), to and to.state)
	check("kẹt chừng 3 giây", to ~= nil and math.abs(to.untilT - clock() - 3) < 0.5, to and to.untilT - clock())
	check("lưới biến mất", vong.model.Hinh:FindFirstChild("Luoi") == nil)
	chup("1-vong", 20, 14, 26, 0, 4, 0)
	sach()

	-- ===== thân cây treo =====
	local cay = by.CayTreo[1]
	go(0, -60, 0, -70)
	heal()
	local nhe = Mobs.spawn("HiepSiSat", at.X, at.Y, at.Z - 74, { target = p, bac = 1 })
	nhe.k = table.clone(nhe.k)
	nhe.speed = 0
	local mau, minh = nhe.hp, me().f.hp
	task.spawn(function() -- giữ cả hai trong vùng quét
		local het = clock() + 2.2
		while clock() < het do
			nhe.x, nhe.z, nhe.cool = at.X, at.Z - 74, clock() + 9
			task.wait()
		end
	end)
	local d = cay.day
	local z0 = d.z - at.Z
	local t0 = clock()
	swing(d.x - at.X + 2, z0, -1, 0, "light")
	check("chém dây: báo trước 0,8 giây", cay.roi ~= nil and math.abs(cay.roi - t0 - 0.8) < 0.1, cay.roi and cay.roi - t0)
	task.wait(0.35)
	print("[AUTOTEST] CHUP 2-cay-bao")
	task.wait(0.3)
	check("chưa rơi thì chưa ai đau", nhe.hp == mau and me().f.hp == minh)
	check("thân cây quét: quái đau nặng", until_(function() return nhe.hp <= mau - 100 end, 2), mau - nhe.hp)
	check("người đứng trong vùng cũng dính", until_(function() return me().f.hp < minh end, 1.5), minh - me().f.hp)
	check("máy khách: thân cây đã lắc khỏi chỗ cũ", may("lech", cay.model.Name, "Than") > 4, may("lech", cay.model.Name, "Than"))
	local sau = nhe.hp
	swing(d.x - at.X + 2, z0, -1, 0, "light")
	task.wait(1.4)
	check("chỉ dùng một lần", nhe.hp == sau and cay.roi == nil)
	sach()

	-- ===== hố lá =====
	heal()
	local ho = by.HoLa[1].box.z < by.HoLa[2].box.z and by.HoLa[1] or by.HoLa[2]
	local ho2 = ho == by.HoLa[1] and by.HoLa[2] or by.HoLa[1]
	go(60, 12, 60, 0)
	minh = me().f.hp
	go(60, 0, 60, -5)
	check("giẫm hố: sụp, đau và chậm", until_(function() return me().f.hp < minh end, 2) and (p:GetAttribute("Cham") or 0) > clock(), minh - me().f.hp)
	check("máy khách đi chậm lại", until_(function() return may("nhanhcham") < 12 end, 1), may("nhanhcham"))
	chup("3-ho", 60, 12, 16, 60, 0, 0)
	check("hết 3 giây thì đi lại bình thường", until_(function() return may("nhanhcham") >= 15 end, 4), may("nhanhcham"))
	go(60, 62, 60, 40)
	local linh = Mobs.spawn("LinhDaoNgu", at.X + 60, at.Y, at.Z + 22, { target = p, bac = 1 })
	local ket = linh and until_(function() return mem[ho2.key] and linh.state == "stagger" and linh.untilT - clock() > 2.8 end, 8)
	check("quái đuổi qua hố: sụp, kẹt 4 giây", ket, linh and linh.state)
	sach()

	-- ===== tổ quạ =====
	local function doDung() local n = 0 for _, x in Loot.state(p).dung do n += x.n end return n end
	table.clear(Loot.state(p).dung)
	local to1, to2 = by.ToQua[1], by.ToQua[2]
	local bx, bz = to1.box.x - at.X, to1.box.z - at.Z
	go(bx, bz + 30, bx, bz)
	swing(bx + 9, bz + 30, 0, -1, "shot", 60)
	check("bắn trượt thì tổ còn", not mem[to1.key])
	swing(bx, bz + 30, 0, -1, "shot", 60)
	check("bắn trúng: tổ rơi, có đồ", mem[to1.key] == true and until_(function() return doDung() > 0 end, 2), doDung())
	task.wait(0.4)
	check("máy khách: tổ nằm dưới đất", may("lech", to1.model.Name, "To") > 10, may("lech", to1.model.Name, "To"))
	local co = doDung()
	Fight.onThrow(p, { x = to2.box.x, y = at.Y, z = to2.box.z + 20 }, { x = to2.box.x, z = to2.box.z }, 0.2)
	check("ném trúng cũng rơi", until_(function() return mem[to2.key] == true and doDung() > co end, 2))

	-- ===== quạ canh =====
	local qua = by.HinhQua[1]
	heal()
	go(105, -10, 130, -10)
	check("có hình quạ thì không thả lính canh", by.BaoDong[1].mob == nil and by.BaoDong[1].qua == qua)
	qua.g = nil -- lúc đứng ở chỗ tổ nó đã thấy rồi: cho canh lại từ đầu
	sach()
	check("đứng trước mặt quạ: nó nghi", until_(function() return qua.model:GetAttribute("Nghi") == true end, 4))
	task.wait(0.6)
	check("máy khách: có thanh nghi ngờ", may("thanh", qua.model.Name))
	chup("4-qua", 112, 8, 0, 130, 11, -10)
	check("đứng mãi thì nó kêu, quạ bay tới", until_(function()
		local n = 0
		for _, m in Mobs.list() do if m.kind == "QuaChanSat" and math.abs(m.y - at.Y) < 40 then n += 1 end end
		return n >= 2
	end, 5))
	sach()
	swing(105, -10, 1, 0, "shot", 60)
	check("bắn một phát là rơi", mem[qua.key] == true)
	task.wait(1)
	check("máy khách: quạ nằm dưới đất", may("lech", qua.model.Name) > 8, may("lech", qua.model.Name))

	-- ===== sàn kéo dây =====
	heal()
	local keoDay = by.SanKeo[1]
	local cf = keoDay.cf
	local function dung(x, y, z)
		local v = cf * Vector3.new(x, y, z) - at
		go(v.X, v.Z, v.X, v.Z - 5, v.Y)
	end
	dung(0, 0.2, 0)
	table.clear(keo)
	may("bam", keoDay.model.Name, "NeoDuoi")
	check("kéo dây: sàn chuẩn bị chạy", keoDay.di ~= nil and keoDay.di.den == len, keoDay.di and keoDay.di.den)
	for i = 1, 14 do
		local f, h = feet(), R.san(keoDay.di or { tu = len, den = len, luc = 0 }, clock())
		print(("[AUTOTEST] SAN %.2f nguoi %.1f %.1f %.1f may %s"):format(h, f.X, f.Y, f.Z, may("san", keoDay.model.Name)))
		task.wait(0.4)
	end
	check("lên tới nơi", until_(function() return keoDay.cao == len and not keoDay.di end, len / R.SAN.speed + 4), keoDay.cao)
	task.wait(0.5)
	check("người đứng trên lên theo", math.abs(feet().Y - 3 - len) < 3, feet().Y)
	check("chống hack không kéo ai về", #keo == 0, table.concat(keo, " "))
	may("di", Vector3.new(0, 0, -1), 1.2)
	check("bước sang sàn trên cao được", feet().Z < 92 and feet().Y > len, feet())
	check("không còn ai ở trên thì sàn tự xuống", (function() go(130, 130, 130, 100) return until_(function() return keoDay.cao == 0 and not keoDay.di end, R.SAN.doi + len / R.SAN.speed + 6) end)(), keoDay.cao)
	dung(4, 0.2, 10)
	may("bam", keoDay.model.Name, "NeoDuoi")
	until_(function() return keoDay.cao == len and not keoDay.di end, len / R.SAN.speed + 4)
	may("bam", keoDay.model.Name, "NeoDuoi")
	dung(0, -0.6, 0)
	table.clear(keo)
	check("đứng dưới sàn đang xuống: bị đẩy ra, không kẹt", until_(function() return keoDay.cao == 0 and not keoDay.di end, len / R.SAN.speed + 5) and (cf:PointToObjectSpace(p.Character.HumanoidRootPart.Position)).Z > 6 and #keo == 0, table.concat(keo, " "))

	-- ===== Mắt Than, Nhựa Sống =====
	local nhua = by.NhuaSong[1]
	check("chưa dập mắt nào: vỏ còn kín", nhua.model.Hinh:FindFirstChild("Vo") ~= nil and not nhua.open)
	local truoc = me().f.hpMax
	for i, e in table.clone(by.MatThan) do
		heal()
		go(e.box.x - at.X, e.box.z - at.Z + 17, e.box.x - at.X, e.box.z - at.Z)
		if i == 1 then
			chup("6-mat", -100, 22, e.box.z - at.Z + 34, e.box.x - at.X, 6, e.box.z - at.Z)
		end
		may("bam", e.model.Name, "Neo")
		check("dập mắt " .. i, mem[e.key] == true and e.model.Hinh:FindFirstChild("Lua") == nil)
		if i == 1 then
			local n = 0
			check("có đợt quái kéo tới", until_(function()
				n = 0
				for _, m in Mobs.list() do if math.abs(m.y - at.Y) < 20 then n += 1 end end
				return n >= 3
			end, 8), n)
			check("máy khách: tro mỏng đi ở vùng này", until_(function() return (may("tro") or 9) < 0.4 end, 3), may("tro"))
			chup("7-mat-tat", -100, 22, e.box.z - at.Z + 34, e.box.x - at.X, 6, e.box.z - at.Z)
			go(by.MatThan[2].box.x - at.X + 20, by.MatThan[2].box.z - at.Z + 20)
			check("sang vùng chưa dập: tro về như cũ", until_(function() return may("tro") == nil end, 3), may("tro"))
		end
		task.wait(1.5)
		sach()
	end
	check("đủ ba mắt: vỏ mở, ba trụ chờ chọn", nhua.open and nhua.model.Hinh:FindFirstChild("Vo") == nil and nhua.model:FindFirstChild("Nhua3") ~= nil)
	go(nhua.box.x - at.X, nhua.box.z - at.Z - 8, nhua.box.x - at.X, nhua.box.z - at.Z + 4)
	chup("8-nhua", 0, 12, 112, 0, 6, 140)
	may("bam", nhua.model.Name, "Nhua1")
	check("chọn Nhựa Đặc: máu tối đa thêm 15%", until_(function() return me().f.hpMax > truoc * 1.13 end, 2), me().f.hpMax / truoc)
	may("bam", nhua.model.Name, "Nhua2")
	check("chọn rồi thì thôi", mem[nhua.key] == "dac" and Loot.state(p).nhua == "dac")
	-- Gió Đổi Chiều: ép bắt đầu ngay
	sach()
	go(0, 100)
	local Rung = require(script.Parent.CoQuanRung)
	Rung.gio(Fight.clock())
	check("gió đổi: đặt giờ cho script thời tiết của map", until_(function() return typeof(workspace:GetAttribute("GioDoi")) == "number" end, 2))
	check("gió đổi: mới báo trước thì quái nhìn như thường", Mobs.mu({ y = 5 }) == 1)
	Rung.gio(Fight.clock() - R.GIO.bao)
	check("gió đổi: đứng trên cao thì quạ kéo tới", until_(function()
		for _, m in Mobs.list() do if m.kind == "QuaChanSat" and m.target == p then return true end end
		return false
	end, 5))
	check("gió đổi: dưới rừng thì quái nhìn gần lại, trên cao thì thường", Mobs.mu({ y = 5 }) == R.GIO.mu and Mobs.mu({ y = 42 }) == 1)
	Rung.gio(Fight.clock() - R.GIO.het)
	check("gió đổi: hết thì về như cũ", until_(function() return Mobs.mu({ y = 5 }) == 1 end, 2))
	sach()
	CoQuan.start(2)
	check("sang ngày thì bỏ giờ gió cũ", workspace:GetAttribute("GioDoi") == nil)
	_, by, mem = CoQuan.debug()
	check("sang ngày: vẫn nhớ hết", by.NhuaSong[1].open and mem[by.NhuaSong[1].key] == "dac" and by.MatThan[1].model.Hinh:FindFirstChild("Lua") == nil and by.NhuaSong[1].model:FindFirstChild("Nhua1") == nil)
	task.wait(1)
	check("máy khách ngày sau: thân cây, tổ, quạ vẫn ở chỗ đã rơi", may("lech", by.HinhQua[1].model.Name) > 8, may("lech", by.HinhQua[1].model.Name))
	ChongHack.onPull = cuKeo
	san:Destroy()
	CoQuan.start(2)
	check("bỏ sân thử: dọn sạch", next((CoQuan.debug())) == nil)
end

return run
