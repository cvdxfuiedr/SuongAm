-- Autotest âm thanh: mọi id tải được, đúng nhạc từng chặng, không chồng nhạc, số Sound không phình, chỉnh âm lượng, thiếu file vẫn chạy.
-- Chạy: tools\autotest.ps1 -Phan tranAm -TimeoutSec 240. Studio test bị câm (AutotestMute) nên chỉ biết tiếng CÓ kêu, không biết nghe có hay không.
local Shared = game:GetService("ReplicatedStorage").Shared
local ArtNames = require(Shared.ArtNames)
local BossConfig = require(Shared.BossConfig)
local R = require(Shared.RunConfig)
local Fog = require(script.Parent.Fog)
local art = game:GetService("ReplicatedStorage").DoHoa

return function(t)
	local check, until_, ask, Fight, Run, p = t.check, t.until_, t.ask, t.Fight, t.Run, t.p
	local function me() return (Fight.debug())[p] end
	local function boss() local _, b = Fight.debug() return b end
	local function stage(name: string, secs: number): boolean
		return until_(function() return Run.stage == name end, secs)
	end
	local function heard(name: string, secs: number): (boolean, string)
		local d
		local ok = until_(function()
			d = ask("am")
			return d.cur == name and d.vol > 0.05 and #d.nhac == 1
		end, secs)
		return ok, ("%s, đang kêu: %s"):format(tostring(d.cur), table.concat(d.nhac, " + "))
	end
	local function music(what: string, name: string, secs: number?)
		check(("nhạc %s: %s"):format(what, name), heard(name, secs or 5))
	end
	local function kill(): boolean
		Fight.refill(p)
		local b, at = boss(), me().root.Position - workspace.SanDau.TamSan.Position
		Fight.setBoss({ hp = 5, state = "recover", untilT = Fight.clock() + 99, x = at.X, z = at.Z - (b.cfg or BossConfig).RADIUS - 3 })
		task.wait(0.6)
		for _ = 1, 4 do
			ask("tap", "Danh")
			if until_(function() return boss() == nil or boss().state == "dead" end, 1.2) then
				return true
			end
		end
		return false
	end
	local function night(id: string)
		Run.forceBoss = id
		Run.toNight()
		check("tới đêm, boss " .. id, stage("night", 5) and until_(function() return ask("status").boss ~= "none" end, 3))
	end
	R.DAWN_SECS, R.RESULT_SECS = 6, 7 -- cho nhanh

	check("vào game thì ở sảnh", stage("lobby", 15), Run.stage)
	-- ===== mọi tiếng tải được =====
	local lib = art:FindFirstChild("AmThanh")
	check("đủ tên trong art/AmThanh.rbxm", lib and #ArtNames.missing(lib.Nhac, ArtNames.AM_THANH.NHAC) == 0 and #ArtNames.missing(lib.Tieng, ArtNames.AM_THANH.TIENG) == 0)
	local list, bad, mute = ask("amTai"), {}, {}
	for _, r in list do
		print(("[AUTOTEST] TIENG %s %s tải %s %s dài %.2f to %.0f vol %.2f"):format(r.name, r.id, tostring(r.loaded), r.status, r.len, r.loud, r.vol))
		if not r.loaded or r.len <= 0 or r.status ~= "Success" then
			table.insert(bad, r.name)
		elseif r.loud <= 0 then
			table.insert(mute, r.name)
		end
	end
	check(("mọi tiếng tải được, dài > 0 (%d id)"):format(#list), #list > 60 and #bad == 0, table.concat(bad, ", "))
	check("phát lên thì có tiếng thật (độ to > 0)", #mute == 0, table.concat(mute, ", "))
	ask("amTheo")
	music("ở sảnh", "NhacSanh")
	-- ===== chỉnh âm lượng =====
	check("phím N mở bảng âm thanh, bấm nữa thì đóng", ask("key", "MoAm") == "am" and ask("key", "MoAm") == nil)
	check("tay cầm: chạm cần trái thì không mở, giữ thì mở", ask("key", "MoAmTayCam", 0.1) == nil and ask("key", "MoAmTayCam", 0.6) == "am")
	local vols = ask("amKeo")
	check("kéo thanh thì âm lượng nhóm Nhạc, Tiếng đổi theo", vols == "0.00 0.50 1.00 1.00 0.00 0.50 1.00 1.00", vols)
	local out, foot = ask("amNgoai")
	check("mọi Sound đều thuộc nhóm Nhạc hoặc Tiếng", out == 0, ("%d ngoài nhóm, %d tiếng bước chân"):format(out, foot))
	t.shot("1-bang-am")
	ask("bag", nil)
	local where, okBtn, seen = ask("amNut")
	check("nút ÂM THANH nằm trên thanh đầu màn, không đụng giao diện game", okBtn, where)
	check("chuột bấm vào nút đó thì game biết là bấm nút, không phải đánh", seen)
	for _, s in { { 568, 262 }, { 667, 317 }, { 780, 332 }, { 844, 332 }, { 1024, 710 } } do
		for _, code in { "vi", "en" } do
			local miss, n = ask("amPhone", s[1], s[2], code)
			check(("bảng âm thanh ở màn %dx%d %s"):format(s[1], s[2], code), miss == "" and n == 14, miss .. " " .. n)
		end
	end
	ask("small", 667, 317)
	ask("bag", "am")
	t.shot("2-bang-am-dien-thoai")
	ask("bag", nil)
	ask("phone", 667, 317, "vi") -- trả màn về cỡ thường
	-- ===== ban ngày =====
	Run.startMatch(7)
	check("vào ngày 1", stage("day", 2))
	music("ban ngày", "NhacNgay")
	ask("amLog", true)
	for _ = 1, 3 do ask("tap", "Danh") task.wait(0.7) end
	ask("tap", "Nang") task.wait(1.3)
	ask("tap", "Ne") task.wait(0.8)
	me().f.hp *= 0.5 -- đầy máu thì không uống được
	Fight.sync(p)
	task.wait(0.3)
	ask("tap", "Binh") task.wait(1.5)
	ask("tap", "KyNang") task.wait(1.2)
	local log = ask("amLog", false)
	local id = me().f.mods.hero
	check("có tiếng vung nhẹ, vung nặng, né, uống bình, kỹ năng", log.VungNhe and log.VungNang and log.Ne and log.UongBinh and log["KN_" .. id], ("nhẹ %s nặng %s né %s bình %s kỹ năng %s"):format(tostring(log.VungNhe), tostring(log.VungNang), tostring(log.Ne), tostring(log.UongBinh), tostring(log["KN_" .. id])))
	-- loa dựng dần tới mức đầy rồi thôi: nếu mỗi lần phát một Sound mới thì con số dưới đây phải tăng cả trăm
	local top = ask("amDon", 12)
	task.wait(4.5)
	local n1, d1 = ask("amCount"), ask("am")
	top = math.max(top, ask("amDon", 30))
	task.wait(4.5)
	local n2, d2 = ask("amCount"), ask("am")
	check("phát thêm rất nhiều tiếng mà số Sound không phình", d2.played - d1.played > 250 and n2 - n1 < (d2.played - d1.played) * 0.05, ("thêm %d lần phát: %d -> %d Sound"):format(d2.played - d1.played, n1, n2))
	check("số loa không vượt mức đã định", d2.loa <= d2.day, ("%d / %d"):format(d2.loa, d2.day))
	check("không quá 18 tiếng cùng lúc", top <= 18, top)
	-- sương thu
	local at0 = ask("amSo", "NhacNgay")
	Run.startAt = Fight.clock() - R.DAY[2].at - 0.5
	Fog.start(Run.plan, Run.startAt)
	music("sương báo thu", "NhacSuong")
	Run.startAt = Fight.clock() - R.DAY[3].till - 1
	Fog.start(Run.plan, Run.startAt)
	music("sương thu xong", "NhacNgay")
	check("nhạc ngày nghe tiếp chỗ cũ, không phát lại từ đầu", ask("amSo", "NhacNgay") >= at0, ("%.1f -> %.1f"):format(at0, ask("amSo", "NhacNgay")))
	local lost0 = ask("keysLost")
	Fight.knock(p, true)
	check("gục ban ngày rồi dậy", until_(function() return me().f.dead end, 2) and until_(function() return not me().f.dead end, 9))
	music("sau khi hồi sinh", "NhacNgay")
	out, foot = ask("amNgoai")
	check("nhân vật mới: tiếng bước chân vẫn vào nhóm Tiếng", out == 0, ("%d ngoài nhóm, %d tiếng bước chân"):format(out, foot))
	check("trước khi có nhân vật mới thì đủ phím, sau đó vẫn đủ phím", lost0 == "" and ask("keysLost") == "", ("mất lúc đầu: %s | mất sau hồi sinh: %s"):format(lost0, ask("keysLost")))
	check("nhân vật mới: phím Đánh vẫn ăn", (ask("binding", "Danh")))
	-- ===== đêm =====
	ask("amLog", true)
	night("KeGacChuong")
	music("đánh boss", "NhacBoss")
	local need = { "Gam_KeGacChuong", "Gio_KeGacChuong", "BaoDon" }
	check("boss gầm lúc hiện ra, giơ đòn có tiếng báo", until_(function()
		Fight.refill(p)
		local l = ask("amLog", true)
		for i = #need, 1, -1 do
			if l[need[i]] then table.remove(need, i) end
		end
		task.wait(0.3)
		return #need == 0
	end, 14), "thiếu: " .. table.concat(need, ", "))
	ask("key", "MoAm")
	task.wait(0.7)
	check("đang đánh boss vẫn mở được bảng âm thanh", ask("seen", "Bang_am"))
	ask("bag", nil)
	local t1 = ask("amSo", "NhacBoss")
	Fight.setBoss({ hp = boss().maxHp * 0.45 })
	music("boss pha 2", "NhacBoss2")
	check("nhạc pha 2 nối đúng chỗ", ask("amSo", "NhacBoss2") >= t1, ("%.1f -> %.1f"):format(t1, ask("amSo", "NhacBoss2")))
	ask("amVao")
	music("người vào giữa đêm, boss đang pha 2", "NhacBoss2")
	Fight.refill(p)
	Fight.knock(p)
	task.wait(1)
	music("đang gục giữa đêm", "NhacBoss2", 2)
	check("tự dậy", until_(function() return not me().f.dead end, 8))
	music("dậy rồi", "NhacBoss2", 2)
	check("hạ boss", kill())
	check("bình minh", stage("dawn", 5))
	music("bình minh", "NhacTrai")
	check("sang ngày 2", stage("day", R.DAWN_SECS + 3))
	music("ngày 2", "NhacNgay")
	night("CoThuTro")
	music("đánh boss đêm 2", "NhacBoss")
	check("hạ boss đêm 2", kill())
	check("tới trại", stage("camp", R.DAWN_SECS + 8))
	music("trại nghỉ", "NhacTrai")
	night("NuHoangGuong")
	music("trùm cuối", "NhacBoss")
	check("hạ trùm cuối", kill() and stage("result", 6), Run.stage)
	music("thắng", "NhacThang")
	check("về sảnh", stage("lobby", R.RESULT_SECS + 3))
	music("về sảnh", "NhacSanh")
	-- ===== thua =====
	Run.startMatch(9)
	stage("day", 2)
	night("CapChoXich")
	music("cặp chó", "NhacBoss")
	task.wait(0.5)
	Fight.knock(p)
	until_(function() return not me().f.dead end, 8)
	task.wait(1.8)
	Fight.knock(p)
	check("thua", stage("result", 6), Run.stage)
	music("thua", "NhacThua")
	local s = ask("amSeq")
	check("cả trận không lúc nào 2 bài cùng kêu", s.most == 1, ("nhiều nhất %d"):format(s.most))
	check("bài mới lên từ im lặng", s.soft < 0.08, ("%.3f"):format(s.soft))
	print("[AUTOTEST] thứ tự nhạc: " .. s.seq)
	-- ===== thiếu file =====
	local err, loa, nhac = ask("amMat")
	check("không có thư mục AmThanh: im lặng, không lỗi", err == "" and loa == 0 and nhac == 0, err)
	check("có lại thì kêu lại", until_(function() return ask("am").cur ~= nil end, 4))
end
