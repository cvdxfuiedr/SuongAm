-- Autotest đo người chơi: từ sảnh tới hết trận gửi đủ bước, đúng một lần; không lộ tên; hàm gửi hỏng thì trận vẫn chạy.
-- Chạy: tools\autotest.ps1 -Phan tranDoLuong -TimeoutSec 200
return function(t)
	local check, until_, Fight, Run, Loot, p = t.check, t.until_, t.Fight, t.Run, t.Loot, t.p
	local DoLuong = require(script.Parent.DoLuong)
	local log = {}
	local that = table.clone(DoLuong.gui)
	-- lúc tới đây thì người chơi đã vào từ lâu: đo lại từ lúc vào
	DoLuong.gui.nguoiMoi = function(_, i, _, map) table.insert(log, "M" .. i .. (map == "Map thu" and "" or " thiếu map")) end
	DoLuong.gui.pheu = function(_, ten, ma, i, _, o) table.insert(log, ("%s%d|%s|%s|%s|%s"):format(ten, i, ma, o[1], o[2], o[3])) end
	DoLuong.gui.suKien = function(_, ten, so, o) table.insert(log, ("%s|%s|%s|%s|%s"):format(ten, tostring(so), o[1], o[2], o[3])) end
	workspace.BanDo:SetAttribute("TenMap", "Map thu")
	local function dem(mau: string): number
		local n = 0
		for _, s in log do n += s:match(mau) and 1 or 0 end
		return n
	end
	local function stage(s, secs) return until_(function() return Run.stage == s end, secs) end
	local function boss() local _, b = Fight.debug() return b end
	local function win()
		until_(function() return Run.stage == "night" and boss() ~= nil end, 6)
		task.wait(0.5)
		Fight.strikeFoe(p, { foe = { boss = true, ref = boss(), x = 0, y = 0, z = 0 }, damage = 1e7, poise = 0, kind = "light" }, Fight.clock())
	end
	check("vào game thì ở sảnh", stage("lobby", 15), Run.stage)
	Fight.onLeave(p)
	check("rời lúc ở sảnh: ghi chỗ và 0 phút", dem("^RoiGame|0|Tran du %- Map thu|Sanh|Doi %d %- Bac 0$") == 1, log[1])
	Fight.onJoin(p)
	check("vào sảnh: bước 1 của người mới, chưa có phễu trận", dem("^M1$") == 1 and dem("^Tran") == 0, table.concat(log, "  "))
	task.wait(1)
	Run.startMatch(7)
	check("bắt đầu trận", stage("day", 5) and dem("^M2$") == 1 and dem("^TranDu1|") == 1, log[#log])
	Loot.onOpen(p)
	check("mở rương trước: chờ bước quái", dem("^TranDu3|") == 0)
	local Mobs = t.Mobs
	local me = (Fight.debug())[p].root.Position
	local m = Mobs.spawn("LinhDaoNgu", me.X + 4, me.Y - 3, me.Z, { bac = 1, thuong = true })
	Mobs.strike(p, m, { damage = 1e6, poise = 0, kind = "light" }, Fight.clock(), me.X, me.Z)
	check("hạ quái đầu: gửi bước quái rồi bước rương", until_(function() return dem("^TranDu2|") == 1 and dem("^TranDu3|") == 1 end, 3), log[#log])
	-- hàm gửi hỏng giữa chừng
	local giu = table.clone(DoLuong.gui)
	for k in giu do DoLuong.gui[k] = function() error("mạng hỏng (cố tình)") end end
	Run.toNight()
	win()
	check("gửi hỏng: vẫn thắng đêm 1, sang bình minh", stage("dawn", 6), Run.stage)
	task.wait(0.3)
	Loot.moHom(p)
	local cho = 0
	for _, w in (Loot.debug())[p].pending do cho += w.dem == 1 and 1 or 0 end
	check("gửi hỏng: thưởng đêm 1 vẫn tới tay", cho == 1, cho)
	for k, f in giu do DoLuong.gui[k] = f end
	check("gửi hỏng: vẫn sang ngày 2", stage("day", 25) and Run.day == 2, Run.stage .. Run.day)
	Run.toNight()
	win()
	check("qua đêm 2", stage("dawn", 6) and dem("^TranDu5|") == 1, log[#log])
	check("tới trại nghỉ", stage("camp", 25), Run.stage)
	Run.toNight()
	win()
	check("hạ trùm, ghi kết trận một lần", stage("result", 6) and dem("^TranDu6|") == 1 and dem("^KetTran|[%d%.]+|Tran du %- Map thu|Thang|") == 1, log[#log])
	check("về sảnh", stage("lobby", 25))
	Run.startMatch(8)
	stage("day", 5)
	Run.toNight()
	stage("night", 6)
	task.wait(1.5)
	local toi = (Fight.debug())[p]
	toi.selfUsed = true
	Fight.knock(p)
	check("thua: ghi đúng đêm, đúng boss", stage("result", 10) and dem("^KetTran|[%d%.]+|Tran du %- Map thu|Thua Dem 1 %- " .. Run.boss .. "|") == 1, log[#log])
	local ma, lan = {}, 0
	for _, s in log do
		local x = s:match("^TranDu1|([^|]+)")
		if x and not ma[x] then ma[x], lan = true, lan + 1 end
	end
	check("mỗi trận một mã riêng", lan == 2, lan)
	local lo = false
	for _, s in log do lo = lo or s:find(p.Name, 1, true) ~= nil or s:find(tostring(p.UserId), 1, true) ~= nil end
	check("không có tên hay mã người chơi trong số đo", not lo and #log > 8, #log .. " tin")
	-- gọi thật một lượt: chữ và kiểu dữ liệu Roblox phải nhận
	for k, f in that do DoLuong.gui[k] = f end
	local ok, err = pcall(function()
		that.nguoiMoi(p, 1, "Vao sanh", "Map thu")
		that.pheu(p, "TranDu", "thu", 1, "Bat dau tran", { "Tran du", "Ngay 1", "Doi 1 - Bac 0" })
		that.suKien(p, "KetTran", 1.5, { "Tran du", "Thang", "Doi 1 - Bac 0" })
	end)
	check("AnalyticsService nhận đủ ba kiểu tin", ok, err)
end
