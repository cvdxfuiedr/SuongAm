-- Autotest giao diện tách ra art/GiaoDien.rbxm: mẫu gốc giống hệt trong code, mẫu lạ, mẫu thiếu, không có file. tools\autotest.ps1 -Phan chayUi -TimeoutSec 600
-- Dòng [ANH] trong log là ảnh chụp bằng chữ của từng khung, để so bản trước / sau (bản trước không có GiaoDien thì chỉ chụp).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

return function(t)
	local check, until_, ask, Run, p = t.check, t.until_, t.ask, t.Run, t.p
	require(script.Parent.CanhGac).NEAR = 0 -- quái canh địa điểm: tắt, đứng yên soi giao diện
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "ThuUi", ReplicatedStorage
	local function ui(...) return rf:InvokeClient(p, ...) end
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 40), Run.stage)
	t.Mobs.clear()
	task.wait(4) -- hết dòng báo đầu trận
	p.Character.HumanoidRootPart.Anchored = true -- đất Map 1 dốc, người trôi một chút là dấu trên bản đồ nhỏ nhích 1 điểm ảnh, so hình ra khác
	local moi = game:GetService("StarterPlayer").StarterPlayerScripts.Client:FindFirstChild("GiaoDien") ~= nil

	-- ảnh chụp bằng chữ
	local function chup(nhan: string, tu: number, toi: number)
		t.Run.startAt = t.Fight.clock() -- vặn đồng hồ sương về đầu ngày: bài dài gần hết ngày thì đồng hồ đổi màu
		require(script.Parent.Fog).start(t.Run.plan, t.Run.startAt)
		local tat, dong = {}, 0
		for i = tu, toi do
			for ten, d in ui("chup", i) do
				local khoa = i .. " " .. ten
				tat[khoa] = table.concat(d, "\n")
				dong += #d
				for k, x in nhan ~= "" and d or {} do print(("[ANH] %s|%s|%d|%s"):format(nhan, khoa, k, x)) end
				if nhan ~= "" then task.wait() end
			end
		end
		return tat, dong
	end
	local function soSanh(a, b)
		local sai = {}
		for k, x in a do
			if b[k] ~= x then
				local l, m = x:split("\n"), (b[k] or ""):split("\n")
				table.sort(l) -- thứ tự không tính: cái nào nằm trên do ZIndex, chỗ không chồng nhau thì sao cũng được
				table.sort(m)
				for i = 1, math.max(#l, #m) do
					if l[i] ~= m[i] then table.insert(sai, ("%s: [%s] / [%s]"):format(k, tostring(l[i]), tostring(m[i]))) break end
				end
			end
		end
		return sai
	end
	local dau, dong = chup("chup", 1, 5)
	check("chụp giao diện 5 cỡ màn", dong > 2000, dong .. " dòng")
	local n = ui("nang", "tui", 20)
	print(("[AUTOTEST] mở túi: %.2f ms, lâu nhất %.2f"):format(n.ms, n.lau))
	if not moi then -- bản trước: ghi lại chỗ máy nhỏ nhất đã không ổn sẵn, để khỏi đổ cho bản sau
		local s = ui("soi", 568, 262, true, "vi")
		print(("[AUTOTEST] bản trước 568x262 vi có sẵn %d chỗ: %s"):format(#s.xau, table.concat(s.xau, " || "):sub(1, 3000)))
		print("[AUTOTEST] bản trước, bài soi điện thoại chung 568x262 vi: " .. ask("phone", 568, 262, "vi"))
		return
	end
	check("mở đóng 20 lần không để lại rác", n.rac == 0 and n.so == 0, ("%d khung, %d mục nhớ"):format(n.rac, n.so))

	local coFile, loi = ui("coFile"), ui("loiHinh")
	if not coFile then -- place dựng thiếu hẳn file (xóa art/GiaoDien.rbxm rồi chạy)
		check("không có file: báo đúng 1 dòng", #loi == 1 and loi[1]:find("Thiếu art/GiaoDien.rbxm", 1, true) ~= nil, table.concat(loi, " | "))
		return
	end
	check("có file đủ mẫu: không báo gì", #loi == 0, table.concat(loi, " | "))
	local k = ui("khopGoc")
	check(("file khớp mẫu gốc trong code: %d mẫu, %d icon"):format(k.mau, k.icon), #k.sai == 0, table.concat(k.sai, "; "):sub(1, 600))

	local MAN = { { 1280, 662, false, "vi" }, { 667, 317, true, "vi" }, { 667, 317, true, "en" }, { 568, 262, true, "vi" }, { 568, 262, true, "en" }, { 844, 332, true, "vi" }, { 1024, 710, true, "en" } }
	local nen = {} -- [màn] = những chỗ mẫu gốc đã không ổn sẵn
	local function khoa(x: string): string return (x:match("^[^%(]+"):gsub("%d+x%d+", "")) end
	for _, m in MAN do
		local s = ui("soi", table.unpack(m))
		nen[m[1] .. m[4]] = s.xau
		print(("[AUTOTEST] cỡ thử %dx%d, khung nhìn của Studio %s"):format(m[1], m[2], s.nhin))
		if m[1] > 568 then
			check(("mẫu gốc %dx%d %s: bấm được, chữ vừa, nút từ 44"):format(m[1], m[2], m[4]), #s.xau == 0, #s.xau .. " chỗ. " .. table.concat(s.xau, " || "):sub(1, 900))
		else
			print(("[AUTOTEST] mẫu gốc %dx%d %s có sẵn %d chỗ: %s"):format(m[1], m[2], m[4], #s.xau, table.concat(s.xau, " || "):sub(1, 3000)))
		end
	end
	local nenPhone = {}
	for _, z in { { 568, 262, "vi" }, { 667, 317, "en" } } do nenPhone[z[1]] = ask("phone", z[1], z[2], z[3]) end
	check("mẫu gốc, bài soi điện thoại chung 667x317 en", nenPhone[667] == "", nenPhone[667])
	print("[AUTOTEST] mẫu gốc, bài soi điện thoại chung 568x262 vi có sẵn: " .. nenPhone[568])

	-- bỏ hẳn mẫu
	local r = ui("nap", "khong")
	check("bỏ hẳn mẫu: báo đúng 1 dòng", #r.loi == 1, table.concat(r.loi, " | "))
	local sai = soSanh(dau, (chup("", 1, 5)))
	check("bỏ hẳn mẫu: hình y như có file", #sai == 0, #sai .. " cảnh. " .. table.concat(sai, " || "):sub(1, 900))

	-- thiếu lẻ tẻ
	r = ui("nap", "thieu")
	local dongMau, dongAnh = 0, 0
	for _, x in r.loi do
		if x:find("thiếu mẫu", 1, true) then dongMau += 1 elseif x:find("ảnh không tải được", 1, true) then dongAnh += 1 end
	end
	local x = table.concat(r.loi, " | ")
	check("thiếu vài mẫu: báo 1 dòng, đủ tên", dongMau == 1 and x:find("Nut, ", 1, true) and x:find("ThanhMau", 1, true) and x:find("Bang", 1, true) and x:find("Du_dao", 1, true), x)
	check("ảnh hỏng: báo 1 dòng, đúng tên", dongAnh == 1 and x:find("Nut_Ne", 1, true) and #r.loi == 2, x)
	sai = soSanh(dau, (chup("", 1, 5)))
	check("thiếu vài mẫu: hình y như cũ", #sai == 0, #sai .. " cảnh. " .. table.concat(sai, " || "):sub(1, 900))

	-- mẫu lạ
	r = ui("nap", "la")
	print(("[AUTOTEST] đổi cả bộ mẫu cho %d khung: %.1f ms"):format(r.so, r.ms))
	check("mẫu lạ: tải được hết icon", r.anh == k.icon, r.anh .. "/" .. k.icon)
	check("mẫu lạ: báo 1 dòng về nút, script lẫn trong trang trí", #r.loi == 1 and r.loi[1]:find("bị bỏ qua", 1, true) ~= nil, table.concat(r.loi, " | "):sub(1, 200))
	for _, m in MAN do
		local s = ui("soi", table.unpack(m))
		local cu = {} -- chỗ mà mẫu gốc cũng đã vậy thì không phải lỗi của mẫu lạ, chỉ in ra
		for _, x in nen[m[1] .. m[4]] or {} do cu[khoa(x)] = true end
		for i = #s.xau, 1, -1 do
			if cu[khoa(s.xau[i])] then table.remove(s.xau, i) end
		end
		check(("mẫu lạ %dx%d %s: bấm được, chữ vừa, nút từ 44 (%d nút, %d chữ)"):format(m[1], m[2], m[4], s.nut, s.chu), #s.xau == 0 and s.nut > 100, #s.xau .. " chỗ. " .. table.concat(s.xau, " || "):sub(1, 1200))
	end
	for _, z in { { 568, 262, "vi" }, { 667, 317, "en" } } do
		local sanCo, moiCo = {}, {}
		for _, x in nenPhone[z[1]]:split("; ") do sanCo[x] = true end
		for _, x in ask("phone", z[1], z[2], z[3]):split("; ") do
			if x ~= "" and not sanCo[x] then table.insert(moiCo, x) end
		end
		local bad = table.concat(moiCo, "; ")
		check(("mẫu lạ, bài soi điện thoại chung %dx%d %s"):format(z[1], z[2], z[3]), bad == "", bad)
	end
	local s = ui("tinhTrang")
	check("mẫu lạ: đang hồi thì hiện số, xong thì chỉ còn icon", s.cho.so == "4" and s.cho.pt == "40%" and s.san.so == "" and s.san.pt == "" and s.san.icon, ("%s %s / %s %s"):format(s.cho.so, s.cho.pt, s.san.so, s.san.pt))
	check("mẫu lạ: đang hồi và bấm được khác hình, phần đầy theo điểm", s.cho.a ~= s.san.a and s.cho.b ~= s.san.b and s.cho.mo > 0.5 and s.san.mo == 0 and math.abs(s.cho.day - 0.4) < 0.03 and s.san.day == 1, s.cho.day)
	check("mẫu lạ: ô đồ dùng chờ thì mờ cả ảnh, xong về đúng như cũ", s.o[3] > s.o[1] and s.o[4] > s.o[2] and s.o[5] == s.o[1] and s.o[6] == s.o[2], table.concat(s.o, " "))
	check("mẫu lạ: nút tắt khác nút chính, thẻ vẫn mang màu bậc đồ, chữ nằm trên ảnh", s.tat ~= s.chinh and s.vien == Color3.fromRGB(10, 200, 30) and s.chuTren == true, s.vien)
	check("mẫu lạ: mẫu riêng Bang_tui, Nut_Ne chỉ đổi đúng chỗ đó", s.rieng == true)
	n = ui("nang", "tui", 20)
	print(("[AUTOTEST] mở túi với mẫu lạ: %.2f ms, lâu nhất %.2f"):format(n.ms, n.lau))
	check("mẫu lạ: mở đóng 20 lần không để lại rác", n.rac == 0 and n.so == 0, ("%d khung, %d mục nhớ"):format(n.rac, n.so))

	-- về lại
	ui("nap", "goc")
	sai = soSanh(dau, (chup("", 1, 5)))
	check("trả mẫu gốc: hình về đúng như đầu", #sai == 0, #sai .. " cảnh. " .. table.concat(sai, " || "):sub(1, 900))
end
