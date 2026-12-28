-- Autotest lính đợt ba của Map 1 (art/Map1_Quai2.rbxm): bảy con vẽ lại và Quạ Chân Sắt. Từng con đứng, đi, đánh trúng, trúng đòn, ngã, khớp luôn liền.
-- Chạy: tools\autotest.ps1 -Phan chayLinh2 -TimeoutSec 400. Cặp Chó Xích thử ở don0CX, Lão Tướng ở don0LT.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
-- cách người bao xa lúc chờ nó ra đòn; bộ phận phải vung
local CON = {
	{ "VeBinhLe", 9, "VuKhi" }, { "KeNemVac", 24, "VuKhi" }, { "ChoTro", 10, "Dau" }, { "CanhMoBua", 7, "VuKhi" },
	{ "CanhMoKiem", 7, "VuKhi" }, { "CanhMoDen", 18, "VuKhi" }, { "QuaChanSat", 16, "CanhTraiNgoai" },
}

return function(t)
	local check, until_, ask, Fight, Run, Mobs, p = t.check, t.until_, t.ask, t.Fight, t.Run, t.Mobs, t.p
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "ThuLinh2", ReplicatedStorage
	local function may(...) return rf:InvokeClient(p, ...) end
	local cham = game:GetService("ServerStorage").AutoTestRequest:GetAttribute("Cham")
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 70), Run.stage)
	task.wait(1.5)
	local at = p.Character.HumanoidRootPart.Position + Vector3.new(0, 90, 0)
	local san = Instance.new("Part")
	san.Anchored, san.Size, san.Position, san.Parent = true, Vector3.new(160, 2, 160), at - Vector3.new(0, 1, 0), workspace.BanDo.Hinh
	local function chup(name)
		if cham then
			print("[AUTOTEST] CHUP " .. name)
			task.wait(cham)
		end
	end
	local function f() return (Fight.debug())[p].f end
	for _, row in CON do
		local ten, xa, vung = row[1], row[2], row[3]
		Mobs.clear()
		Fight.revive(p, CFrame.lookAt(at + Vector3.new(0, 0, 40), at))
		task.wait(0.6)
		local so = ask("khop", ten)
		local m = Mobs.spawn(ten, at.X, at.Y, at.Z, { quiet = true, yaw = math.pi })
		m.senseAt, m.untilT = math.huge, math.huge -- đứng yên cho xem
		task.wait(1)
		local a = may("do_", ten)
		check(ten .. ": dựng từ file mới, đủ khối", a and a.moi and a.khoi == so and so >= 18, a and ("%d khối, file %d, đúng file %s"):format(a.khoi, so, tostring(a.moi)))
		-- Vệ Binh Lễ rình chùng gối, mẫu cũ cũng lún 0,79 stud: dáng cũ giữ nguyên
		check(ten .. ": đứng thì chân chạm đất, mặt nhìn đúng hướng", a and math.abs(a.chan - at.Y) < (ten == "VeBinhLe" and 1 or 0.6) and a.huong > 0.7, a and ("chân %.2f hướng %.2f cao %.1f"):format(a.chan - at.Y, a.huong, a.cao - at.Y) .. " | thấp nhất " .. a.ai)
		chup(ten .. "-dung")
		m.senseAt, m.untilT, m.target = 0, 0, p
		local x0, z0 = m.x, m.z
		local di = may("theo", ten, ten == "QuaChanSat" and 0.95 or 1.5, vung)
		check(ten .. ": đi được, bộ phận đi cử động", di and di.di > 0.5 and (Vector3.new(m.x - x0, 0, m.z - z0)).Magnitude > math.min(3, m.k.strafe * 0.4), di and ("cử động %.2f, dời %.1f"):format(di.di, (Vector3.new(m.x - x0, 0, m.z - z0)).Magnitude))
		if ten == "QuaChanSat" then check("QuaChanSat: đi là bay khỏi mặt đất", di and di.thap > at.Y + 0.8, di and di.thap - at.Y) end
		Fight.revive(p, CFrame.lookAt(Vector3.new(m.x, at.Y, m.z + xa), Vector3.new(m.x, at.Y, m.z)))
		local hp0 = f().hp
		local danh = until_(function() return m.state == "windup" end, 12)
		local v = may("theo", ten, 1.6, vung)
		check(ten .. ": ra đòn thì vung", danh and v and v.vung > 1.2, v and v.vung)
		local dau = Vector3.new(m.x, 0, m.z)
		check(ten .. ": đòn trúng người", until_(function() return f().hp < hp0 end, 12), hp0 - f().hp)
		if ten == "QuaChanSat" then
			check("QuaChanSat: vọt lên cao rồi mới bổ", v and v.cao > at.Y + 6, v and v.cao - at.Y)
			Fight.refill(p)
			local function cach()
				local r = p.Character.HumanoidRootPart.Position
				return (Vector3.new(m.x - r.X, 0, m.z - r.Z)).Magnitude
			end
			check("QuaChanSat: bổ xong thì bay lùi ra xa", until_(function() return m.state == "chase" and m.backing > 0 end, 14) and until_(function() return cach() >= 11 end, 4), ("cách %.1f, dời %.1f"):format(cach(), (Vector3.new(m.x, 0, m.z) - dau).Magnitude))
		end
		chup(ten .. "-danh")
		Fight.refill(p)
		local mau = m.hp
		Mobs.strike(p, m, { damage = 5, poise = 3 }, Fight.clock(), m.x, m.z)
		task.wait(0.15)
		check(ten .. ": trúng đòn thì mất máu, thanh máu hiện", m.hp < mau and until_(function() return may("thanh", ten) end, 1))
		m.senseAt = math.huge
		Mobs.strike(p, m, { damage = 1e6, poise = 0 }, Fight.clock(), m.x, m.z)
		task.wait(1.1)
		local b = may("do_", ten)
		check(ten .. ": chết thì ngã xuống, không chìm hẳn dưới đất", b and b.dau < a.dau - 0.8 and b.cao > at.Y + 0.8, b and ("đầu %.1f -> %.1f, đỉnh %.1f"):format(a.dau - at.Y, b.dau - at.Y, b.cao - at.Y))
		chup(ten .. "-nga")
		check(ten .. ": rồi biến mất", until_(function() return may("do_", ten) == nil end, 8))
		local k = ask("khopXong")
		check(ten .. ": khớp liền suốt lúc đứng, đi, đánh, ngã", k.khung > 200 and k.khop < 0.05 and k.khoi < 0.05 and k.thua == 0, ("%d khung, hở %.3f (%s), xô %.3f, thừa thiếu %d khối"):format(k.khung, k.khop, k.dau, k.khoi, k.thua))
	end
	san:Destroy()
end
