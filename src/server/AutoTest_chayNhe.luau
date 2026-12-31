-- Autotest đo độ nhẹ của map: kho hình gửi xuống máy, số khối giữ, tam giác và lượt vẽ theo góc nhìn, thời gian tải lúc vào trận.
-- Map 1: tools\autotest.ps1 -Phan chayNhe | Map 2: chayMap2Y | Map 3: chayMap3Y
local ReplicatedStorage = game:GetService("ReplicatedStorage")

return function(t)
	local check, until_, Run, Mobs, Fight, p = t.check, t.until_, t.Run, t.Mobs, t.Fight, t.p
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "DoNhe", ReplicatedStorage
	local function tay(...) return rf:InvokeClient(p, ...) end
	local function so(...) print("[AUTOTEST] SO " .. string.format(...)) end
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 40), Run.stage)
	task.wait(3)
	local k = tay("kho")
	so("kho hình: %d vật, %d khối ghép", k.all, k.csg)

	-- vào trận từ sảnh như lúc chơi thật
	Run.toLobby()
	task.wait(6)
	tay("canh")
	Run.stage, Run.skipLobby = "wait", true
	until_(function() return tay("ghi") ~= nil end, 30)
	local v = tay("ghi")
	if v then
		so("vào trận: có đất sau %.2f giây, đủ hình sau %.2f giây, lúc tới giữ %d khối, sau 9 giây %d, khung lâu nhất %.0f ms", v.dat, v.du, v.dau, v.cuoi, v.khung)
		check("vào trận có đất dưới chân", v.dat >= 0 and v.dat < 6, v.dat)
	else
		check("vào trận đo được", false)
	end

	local moc, max = workspace.BanDo.Moc, math.min(128, tay("xa"))
	local tong, n = { 0, 0, 0, 0, 0, 0, 0 }, 0
	for _, ten in { "XuatPhat2", "SanBoss1", "SanBoss4", "Trai3", "Trai14", "Trai23", "NhaNguyen2" } do
		local m = moc:FindFirstChild(ten)
		if m then
			pcall(p.RequestStreamAroundAsync, p, m.Position, 6)
			p.Character:PivotTo(CFrame.new(m.Position + Vector3.new(0, 5, 0)))
			task.wait(3)
			Mobs.clear()
			Fight.refill(p)
			local gan, xa, giu = tay("nhin", 12.5), tay("nhin", max), tay("giu")
			so("%s: giữ %d khối | gần 12,5: %.0f nghìn tam giác, %.0f lượt vẽ (nặng nhất %.0f / %.0f) | lùi hết cỡ %.0f: %.0f nghìn, %.0f lượt vẽ (nặng nhất %.0f / %.0f)", ten, giu, gan[1] / 1000, gan[2], gan[3] / 1000, gan[4], max, xa[1] / 1000, xa[2], xa[3] / 1000, xa[4])
			n += 1
			for i, x in { giu, gan[1] / 1000, gan[2], xa[1] / 1000, xa[2], xa[3] / 1000, xa[4] } do
				tong[i] = i > 5 and math.max(tong[i], x) or tong[i] + x
			end
		end
	end
	so("TRUNG BÌNH %d chỗ: giữ %.0f khối | gần %.0f nghìn, %.0f lượt vẽ | lùi hết cỡ %.0f nghìn, %.0f lượt vẽ, nặng nhất %.0f nghìn, %.0f", n, tong[1] / n, tong[2] / n, tong[3] / n, tong[4] / n, tong[5] / n, tong[6], tong[7])
	local kho = require(script.Parent.KhoHinh)
	so("server cất %d vật, phải trả lại %d con", kho.soCat, kho.soTra)
	check("chơi bình thường không phải trả lại hình nào", kho.soCat > 0 and kho.soTra == 0, kho.soTra)
	local la = workspace:GetAttribute("MapSo") == 2 and "DiaBun" or "NaiSo" -- con của map khác
	local r = p.Character.HumanoidRootPart.Position
	local m = Mobs.spawn(la, r.X + 14, r.Y, r.Z, { bac = 1, target = p })
	check("gọi con đang cất: máy khách hiện hình thật, không phải khối xám", m ~= nil and until_(function() return tay("hinh", la) > 8 end, 6), la .. " " .. tay("hinh", la))
	k = tay("kho")
	so("bộ nhớ máy khách %.0f MB: %s", k.mb, k.tag)
	check("đo được độ nặng", n >= 4 and tong[2] > 0, n)
end
