-- Autotest mức hình cho máy yếu (client/MucHinh): đổi Nhẹ, Vừa, Đẹp thì nhẹ đi bao nhiêu, trả lại có đủ không, máy giật có tự hạ không.
-- Map 1: tools\autotest.ps1 -Phan chayYeu | Map 2: chayMap2L | Map 3: chayMap3L
return function(t)
	local check, until_, Run, Mobs, Fight, p = t.check, t.until_, t.Run, t.Mobs, t.Fight, t.p
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "DoYeu", game:GetService("ReplicatedStorage")
	local function tay(...) return rf:InvokeClient(p, ...) end
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 40), Run.stage)
	local tong = { { 0, 0 }, { 0, 0 }, { 0, 0 } }
	local lan = 0
	for _, ten in { "Trai23", "Trai14" } do
		local m = workspace.BanDo.Moc:FindFirstChild(ten)
		if m then
			lan += 1
			pcall(p.RequestStreamAroundAsync, p, m.Position, 6)
			p.Character:PivotTo(CFrame.new(m.Position + Vector3.new(0, 5, 0)))
			task.wait(3)
			Mobs.clear()
			Fight.refill(p)
			tay("dung")
			tay("muc", 3)
			if lan == 1 then
				for _ = 1, 8 do tay("do_") end -- mức vẽ của Studio tự leo dần, đợi nó đứng yên
			end
			for _ = 1, 4 do tay("do_") end
			tay("nho")
			local dau = tay("soi")
			for _, v in { 3, 2, 1, 3 } do
				check(ten .. ": đổi sang mức " .. v, tay("muc", v) == v)
				local r, s = tay("do_"), tay("soi")
				print(("[AUTOTEST] SO %s mức %d: %.0f lượt vẽ, %.0f nghìn tam giác | ẩn %d vật, gần nhất cách %.0f | đèn sáng %d, chùm hạt trời %d"):format(ten, v, r[1], r[2], s.an, s.gan, s.sang, s.hat))
				check(("%s mức %d: đồ cơ quan đang giấu vẫn giấu"):format(ten, v), s.khac == dau.khac, ("%d / %d"):format(s.khac, dau.khac))
				tong[v][1] += r[1] / (v == 3 and 2 or 1)
				tong[v][2] += r[2] / (v == 3 and 2 or 1)
				if v < 3 then
					check(("%s mức %d: có ẩn đồ xa, không ẩn gì trong 60 stud"):format(ten, v), s.an > 0 and s.gan > 60, ("%d vật, gần nhất %.0f"):format(s.an, s.gan))
					check(("%s mức %d: đèn không quá mức"):format(ten, v), s.sang <= (v == 1 and 6 or 16) + s.chua, s.sang)
				end
				if lan == 1 then
					tay("nhin", 0)
					task.wait(0.4)
					print("[AUTOTEST] CHUP muc" .. v)
					task.wait(1.6)
				end
			end
			local s = tay("soi")
			check(ten .. ": về mức đẹp thì trả lại đủ hình, đèn, hạt", s.an == 0 and s.mat == 0 and s.hat == dau.hat, ("ẩn %d, đèn chưa sáng lại %d (đang sáng %d), hạt %d/%d"):format(s.an, s.mat, s.sang, s.hat, dau.hat))
		end
	end
	print(("[AUTOTEST] SO TRUNG BÌNH đẹp %.0f lượt, %.0f nghìn | vừa %.0f lượt, %.0f nghìn | nhẹ %.0f lượt, %.0f nghìn"):format(tong[3][1] / lan, tong[3][2] / lan, tong[2][1] / lan, tong[2][2] / lan, tong[1][1] / lan, tong[1][2] / lan))
	check("mức nhẹ vẽ ít hơn mức đẹp: cả lượt vẽ lẫn tam giác, cộng hai phần bớt ít nhất 15%", tong[1][1] < tong[3][1] and tong[1][2] < tong[3][2] and 2 - tong[1][1] / tong[3][1] - tong[1][2] / tong[3][2] > 0.15, ("còn %.0f%% lượt vẽ, %.0f%% tam giác"):format(tong[1][1] / tong[3][1] * 100, tong[1][2] / tong[3][2] * 100))
	-- Studio chạy ẩn chỉ 15 khung: đúng là một máy yếu
	tay("muc", 0)
	Fight.refill(p)
	workspace:SetAttribute("MucHinhThu", true)
	check("để tự động mà máy giật thì tự hạ xuống mức nhẹ", until_(function() return tay("soi").muc == 1 end, 30), tay("soi").muc)
end
