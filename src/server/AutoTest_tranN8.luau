-- Autotest 2 người thật với Sương Đặc: một người đã mở bậc, một người mới. Mỗi lần chạy chỉ có một người thoát thật được nên chia 2 phần:
--   tools\autotest.ps1 -Phan tranN8 -Nguoi 2   : cùng chọn bậc, người mở bậc rời GIỮA TRẬN, người ở lại thắng thì mở bậc
--   tools\autotest.ps1 -Phan tranN8S -Nguoi 2  : người mở bậc rời lúc còn ở SẢNH thì bậc tự hạ
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage").Shared
local DoKho = require(Shared.DoKhoLogic)
local Night = require(Shared.NightConfig)
local Kho = require(script.Parent.Kho)

return function(t, leaveInLobby: boolean?)
	local check, until_, Fight, Run, rf = t.check, t.until_, t.Fight, t.Run, t.rf
	check("đủ 2 người vào", until_(function() return #Players:GetPlayers() >= 2 end, 40), #Players:GetPlayers())
	local fighters = Fight.debug()
	local function F(p) return fighters[p] end
	local function ask(p, ...) return rf:InvokeClient(p, ...) end
	local function at(name: string) return workspace:GetAttribute(name) end
	local function boss() local _, b = Fight.debug() return b end
	local function stage(name: string, secs: number): boolean
		return until_(function() return Run.stage == name end, secs)
	end
	local old, new = Players:GetPlayers()[1], Players:GetPlayers()[2] -- old: đã thắng bậc 2, new: người mới
	check("cả 2 ở sảnh, đọc xong dữ liệu", until_(function()
		return F(old) and F(new) and F(old).root and F(new).root and Run.stage == "lobby" and Kho.get(old) and Kho.get(new)
	end, 30), Run.stage)
	task.wait(3)
	local dOld, dNew = Kho.get(old), Kho.get(new) -- giữ lại bảng dữ liệu: người rời rồi vẫn xem được có bị cộng gì không
	local stele = workspace.Sanh.Moc.BiaDa.Position
	local function stand(p, off)
		p.Character:PivotTo(CFrame.new(stele + Vector3.new(off, 3.2, 0)))
	end
	local function want(p, bac: number): number
		ask(p, "fire", "Sanh", "bac", bac)
		task.wait(0.5)
		return at("BacKho")
	end
	stand(old, 3)
	stand(new, -3)
	task.wait(0.8)

	-- ===== một người đã mở, một người mới =====
	check("2 người mới: chỉ có bậc 0", at("BacKhoMo") == 0 and want(new, 1) == 0, at("BacKhoMo"))
	dOld.kho = 2
	Kho.touch(old)
	task.wait(0.4)
	check("một người đã thắng bậc 2: cả đội chọn được tới bậc 3", at("BacKhoMo") == 3 and dNew.kho == -1, at("BacKhoMo"))
	check("người mới cũng bấm chọn bậc 3 được", want(new, 3) == 3, at("BacKho"))
	check("xin quá bậc đã mở thì cả 2 đều không được", want(new, 4) == 3 and want(old, 4) == 3, at("BacKho"))

	if leaveInLobby then
		task.spawn(pcall, ask, old, "leave")
		check("người mở bậc thoát ở sảnh", until_(function() return #Players:GetPlayers() == 1 end, 12), #Players:GetPlayers())
		check("bậc tự hạ về mức người còn lại chọn được", until_(function() return at("BacKhoMo") == 0 and at("BacKho") == 0 end, 4), ("%s/%s"):format(tostring(at("BacKho")), tostring(at("BacKhoMo"))))
		check("người còn lại xin lại bậc 3 không được", want(new, 3) == 0, at("BacKho"))
		Run.startMatch(Run.forceSeed)
		check("lên đường ở bậc 0", stage("day", 6) and Run.bac == 0 and at("BacKho") == 0, Run.bac)
		return
	end

	-- ===== rời giữa trận =====
	Run.startMatch(Run.forceSeed)
	check("cả 2 vào trận bậc 3", stage("day", 6) and Run.bac == 3 and at("BacKho") == 3, Run.bac)
	task.wait(1.5)
	task.spawn(pcall, ask, old, "leave")
	check("người mở bậc thoát giữa trận", until_(function() return #Players:GetPlayers() == 1 end, 12), #Players:GetPlayers())
	task.wait(1)
	check("bậc của trận giữ nguyên, trận vẫn chạy", Run.stage == "day" and Run.bac == 3 and Fight.bac == 3 and at("BacKho") == 3, ("%s, bậc %d"):format(Run.stage, Run.bac))

	-- ===== người ở lại hạ trùm cuối =====
	Run.forceBoss = "NuHoangGuong"
	Run.day = 3 -- nhảy thẳng tới trùm cuối
	Run.toNight()
	check("vào đêm trùm cuối", stage("night", 8), Run.stage)
	task.wait(1)
	local b = boss()
	check("trùm cuối vẫn tính theo bậc 3", b.cfg.DAU == DoKho.at(3).bossDau and Night[3].boss == b.cfg.id, b.cfg.DAU)
	for _ = 1, 5 do
		Fight.refill(new)
		local pos = F(new).root.Position - workspace.SanDau.TamSan.Position
		Fight.setBoss({ hp = 5, state = "recover", untilT = Fight.clock() + 99, x = pos.X, z = pos.Z - b.cfg.RADIUS - 3 })
		new.Character:PivotTo(CFrame.lookAt(F(new).root.Position, F(new).root.Position - Vector3.zAxis))
		task.wait(0.8)
		ask(new, "tap", "Danh")
		if until_(function() return Run.stage == "result" end, 3) then break end
	end
	check("người ở lại thắng", Run.stage == "result", Run.stage)
	check("người ở lại nhớ đã thắng bậc 3", dNew.kho == 3 and dNew.kl.trum == 1, dNew.kho)
	check("người rời trước lúc thắng: không mở bậc, không có thưởng", dOld.kho == 2 and dOld.kl.trum == 0 and dOld.kl.tran == 0, ("bậc %d, %d trận"):format(dOld.kho, dOld.kl.tran))
	Run.toLobby()
	task.wait(1)
	check("về sảnh: người ở lại tự chọn được bậc 4", at("BacKhoMo") == 4 and (function() stand(new, 3) task.wait(0.8) return want(new, 4) == 4 end)(), at("BacKho"))
end
