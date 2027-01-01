-- Autotest phần nhìn của Map 1: ánh sáng, bản đồ, tường sương, máy quay, nặng nhẹ. tools\autotest.ps1 -Phan chayBD -TimeoutSec 600
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local D = require(Shared.Map1Data)
local B = require(Shared.BoCucLogic)
local MatDat = require(Shared.MatDat)

local M = {}
-- chỗ đứng để thử: { tên, x, z, dò đất từ độ cao này xuống }
M.CHO = {
	{ "phố", 8, 420, 12 }, { "chân tháp", 0, 60, 60 }, { "nóc tháp", 11, -18, 215 }, { "mỏ đá", 930, -640, 10 }, { "sân boss", 0, 0, 30 }, { "ngoài đồng", -500, 1150, 60 },
}

-- bộ đồ nghề dùng chung với anhM1
function M.nghe(t)
	local p = t.p
	local rf = Instance.new("RemoteFunction")
	rf.Name, rf.Parent = "ThuBD", ReplicatedStorage
	local function may(...) return rf:InvokeClient(p, ...) end
	local ray = RaycastParams.new()
	ray.FilterType, ray.RespectCanCollide, ray.FilterDescendantsInstances = Enum.RaycastFilterType.Include, true, MatDat.list()
	local function dat(x: number, z: number, tu: number?): Vector3
		local hit = workspace:Raycast(Vector3.new(x, tu or 60, z), Vector3.new(0, -160, 0), ray)
		return hit and hit.Position or Vector3.new(x, 0, z)
	end
	local function dung(x: number, z: number, tu: number?): Vector3
		local foot = dat(x, z, tu)
		pcall(p.RequestStreamAroundAsync, p, foot, 8)
		t.Fight.revive(p, CFrame.new(foot))
		task.wait(2)
		return foot
	end
	return may, dung, dat, ray
end

M.run = function(t)
	local check, until_, Run, p = t.check, t.until_, t.Run, t.p
	local Fog = require(script.Parent.Fog)
	local may, dung, _, ray = M.nghe(t)
	check("vào ngày 1", until_(function() return Run.stage == "day" end, 60), Run.stage)
	task.wait(3)
	require(script.Parent.CanhGac).NEAR = 0
	t.Mobs.clear()

	-- ánh sáng
	local s = may("sang")
	check("trời của Map 1: không nhân đôi", s.n.Atmosphere == 1 and s.n.Sky == 1 and s.n.BloomEffect == 1, ("Atmosphere %s, Sky %s, Bloom %s, chỉnh màu: %s"):format(tostring(s.n.Atmosphere), tostring(s.n.Sky), tostring(s.n.BloomEffect), s.lop))
	check("giờ, độ sáng đúng cấu hình", math.abs(s.gio - 15.4) < 0.01 and s.sang == 7 and math.abs(s.phoi + 0.28) < 0.01, ("%.1f %.1f %.2f"):format(s.gio, s.sang, s.phoi))

	-- bản đồ
	local plan, co = B.plan(Run.seed), {}
	for _, o in plan.o do co[o.loai] = (co[o.loai] or 0) + 1 end
	local nho = may("banDo", false)
	print(("[AUTOTEST] bản đồ nhỏ: %d khung, %d/%d nét đang hiện"):format(nho.khung, nho.hien, nho.net))
	local to = may("banDo", true)
	local sai = {}
	for loai, n in co do
		if loai ~= "BossMap" and to.loai[loai] ~= n then table.insert(sai, ("%s %s/%d"):format(loai, tostring(to.loai[loai]), n)) end
	end
	check("bản đồ to: đủ dấu mọi địa điểm", #sai == 0, table.concat(sai, ", "))
	check("bản đồ to: có tên khu", #to.ten >= 8, #to.ten .. " tên: " .. table.concat(to.ten, ", "))
	check("bản đồ nhẹ: dưới 900 khung", to.khung < 900, ("%d khung, %d/%d nét"):format(to.khung, to.hien, to.net))
	local gan = may("banDo", true, 3)
	check("phóng gần: vẫn vẽ nét, có tên", gan.hien > 5, ("%d nét"):format(gan.hien))
	may("banDo", false)
	local v1, v2 = may("veLai", false, 200), may("veLai", true, 100)
	print(("[AUTOTEST] vẽ lại bản đồ: nhỏ %.2f ms (lâu nhất %.2f), to đang phóng %.2f ms (lâu nhất %.2f)"):format(v1.tb, v1.dai, v2.tb, v2.dai))
	check("vẽ lại bản đồ nhỏ dưới 2 ms", v1.tb < 2, v1.tb)
	for _, z in { { 667, 317, "vi" }, { 667, 317, "en" }, { 844, 332, "vi" }, { 844, 332, "en" } } do
		local r = may("dienThoai", z[1], z[2], z[3])
		check(("bản đồ to trên điện thoại %dx%d %s"):format(z[1], z[2], z[3]), r.xau == "" and r.n1 >= 4, ("%s khung nhìn %dx%d, %d tên, phóng 3 lần %d tên"):format(r.xau, r.w, r.h, r.n1, r.n2))
	end
	may("coMan", nil, nil, false)

	-- tường sương: chân không hở, đỉnh đủ cao, dò trên đất thật của server
	Fog.stop()
	task.wait(0.5)
	for _, v in { { "ngày bắt đầu", 0, 0, 2600 }, { "qua mỏ đá", 300, -640, 640 }, { "qua nền tháp", 200, 0, 170 }, { "qua gò", -700, -150, 200 }, { "thu nửa", 0, 0, 990 } } do
		local tam, ms = may("suong", v[2], v[3], v[4])
		local ho, thap, noi, n = 0, 0, "", 0
		for _, w in tam do
			for _, k in { -0.45, 0, 0.45 } do
				local x, z = w.x + w.dx * w.wide * k, w.z + w.dz * w.wide * k
				local hit = math.abs(x) < 1790 and math.abs(z) < 1790 and workspace:Raycast(Vector3.new(x, 400, z), Vector3.new(0, -460, 0), (function()
					local r = RaycastParams.new()
					r.FilterType, r.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
					return r
				end)())
				if hit then
					n += 1
					if w.low > hit.Position.Y then ho += 1 noi = ("%.0f, %.0f đất %.0f chân %.0f"):format(x, z, hit.Position.Y, w.low) end
					if w.top < hit.Position.Y + 35 then thap += 1 noi = ("%.0f, %.0f đất %.0f đỉnh %.0f"):format(x, z, hit.Position.Y, w.top) end
				end
			end
		end
		check(("tường sương %s (r %d): không hở chân, đủ cao"):format(v[1], v[4]), ho == 0 and thap == 0, ("%d điểm dò, %d hở, %d thấp, %.2f ms. %s"):format(n, ho, thap, ms, noi))
	end

	-- máy quay + nặng nhẹ ở 6 chỗ
	local san = plan.sanBoss[1]
	for _, c in M.CHO do
		local x, z = c[2], c[3]
		if c[1] == "sân boss" then x, z = san.x, san.z end
		local foot = dung(x, z, c[4])
		local q = may("quay", 13)
		check(("máy quay ở %s: không xuyên tường"):format(c[1]), q.xau == 0, ("đứng %.0f, %.0f, %.0f; %d/%d khung xấu, gần nhất %.1f, xa nhất %.1f, %d khung bị ép. %s"):format(foot.X, foot.Y, foot.Z, q.xau, q.khung, q.gan, q.xa, q.vuong, q.noi))
		-- chế độ nhẹ (điện thoại) phải đặt từ trước khi vào chơi: thêm thuộc tính XaGanNhe = true cho Workspace trong default.project.json rồi chạy lại bài này
		task.wait(2)
		local r = may("nang", 3)
		print(("[AUTOTEST] NANG %s%s: %d khối trên máy khách (%d hiện), khung %.1f ms, lâu nhất %.1f, bộ nhớ %.0f MB%s"):format(c[1], workspace:GetAttribute("XaGanNhe") and " (chế độ nhẹ)" or "", r.khoi, r.hien, r.tb, r.dai, r.ram, r.them))
	end
	-- từ chỗ hẹp ra chỗ trống: máy quay trở lại đủ xa
	dung(-500, 1150, 60)
	local xa, near = may("raLai", 13)
	check("ra chỗ trống máy quay về đủ xa", xa > 12 and near == nil, ("%.1f"):format(xa))
	may("quayXong")

	-- lưng sát màn sương chặn sân ở cả 6 sân: máy quay phải ở trong, thấy chỗ boss
	local VongSan, sanDau = require(script.Parent.VongSan), workspace.SanDau
	local cu = sanDau:GetPivot()
	for _, d in D.DIEM.SanBoss do
		local nen = dung(d.x, d.z, 60)
		sanDau:PivotTo(sanDau:GetPivot() + (nen - sanDau.TamSan.Position))
		VongSan.set(true)
		task.wait(1)
		local ngoai, chan, khuat = 0, "", 0
		for k = 0, 7 do
			local a = k * math.pi / 4 + 0.2
			local x, z = nen.X + math.cos(a) * (VongSan.R - 1.6), nen.Z + math.sin(a) * (VongSan.R - 1.6)
			t.Fight.revive(p, CFrame.new(x, nen.Y, z))
			task.wait(0.8)
			local at, che, thay = may("lung", nen, 13)
			if ((at - nen) * Vector3.new(1, 0, 1)).Magnitude > VongSan.R then ngoai += 1 end
			if che ~= "" then chan = che end
			if not thay then khuat += 1 end
		end
		check(("sân %d: lưng sát màn sương, máy quay ở trong, thấy boss"):format(d.i), ngoai == 0 and chan == "" and khuat == 0, ("%d lần ở ngoài, %d lần boss ngoài khung, bị chắn bởi: %s"):format(ngoai, khuat, chan))
	end
	VongSan.set(false)
	sanDau:PivotTo(cu)
	may("quayXong")

	-- đêm boss
	workspace:SetAttribute("CoBoss", true)
	task.wait(3.6)
	s = may("sang")
	check("đêm boss: màu ngả xanh, không tối quá", s.dem ~= nil and s.dem.R > 0.7 and s.dem.B > 0.9, tostring(s.dem))
	workspace:SetAttribute("CoBoss", nil)
	task.wait(3.6)
	check("hết boss thì trả màu", may("sang").dem == nil)
	check("còn trong trận", p.Parent ~= nil)
	check("mốc sân boss nằm trong viền map", (function()
		for _, x in D.DIEM.SanBoss do if math.abs(x.x) > 1700 or math.abs(x.z) > 1700 then return false end end
		return true
	end)())
end

return setmetatable(M, { __call = function(_, t) return M.run(t) end })
