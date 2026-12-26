-- DongTacLogic: đọc KeyframeSequence, mốc Trung = lúc trúng đòn, đường cong giống Roblox (số đo trong Studio), chuyển qua lại với dáng góc cũ không giật, file trống thì y như cũ
local G = require("./dong-tac.khung")
local D = require("../src/shared/DongTacLogic")
local P, MP = require("../src/shared/Poses"), require("../src/shared/MobPoses")
D.dungCFrame(G, G.quay)
local function check(name, ok, extra) print((ok and "PASS | " or "FAIL | ") .. name .. " | " .. tostring(extra or "")) end
local function gan(a, b, e) return math.abs(a - b) < (e or 1e-3) end
local function R(x, y, z) return G.Angles(math.rad(x or 0), math.rad(y or 0), math.rad(z or 0)) end
local function kf(t, name, poses, them) local kids = { G.pose("HumanoidRootPart", nil, poses, 0, 0, 0) } for _, m in them or {} do table.insert(kids, m) end return G.cay("Keyframe", name, { Time = t }, kids) end
local function seq(name, frames, loop) return G.cay("KeyframeSequence", name, { Loop = loop or false }, frames) end
local function goc(cf) return select(1, G.lech(G.new(0, 0, 0), cf)) end
local boss = D.BO.KeGacChuong

-- mốc Trung
local c = D.doc(seq("BoChuy", { kf(0, "Keyframe", { G.pose("Than", R(0)) }), kf(0.3, "Trung", { G.pose("Than", R(60)) }), kf(1.3, "Keyframe", { G.pose("Than", R(0)) }) }), boss.khop, true)
check("u = 1 đúng mốc Trung", c.trung == 0.3 and gan(goc(D.theoU(c, 1).Than), 60), goc(D.theoU(c, 1).Than))
check("u 0,5 giữa vung, u 1,5 giữa thu", gan(goc(D.theoU(c, 0.5).Than), 30, 0.3) and gan(goc(D.theoU(c, 1.5).Than), 30, 0.3), "")
check("u ngoài 0..2 thì đứng ở đầu, cuối", goc(D.theoU(c, -1).Than) < 0.01 and goc(D.theoU(c, 5).Than) < 0.01)
local m = D.doc(seq("BoChuy", { kf(0, "Keyframe", { G.pose("Than", R(0)) }), kf(0.4, "Keyframe", { G.pose("Than", R(60)) }, { G.cay("KeyframeMarker", "Trung") }), kf(1, "Keyframe", {}) }), boss.khop, true)
check("sự kiện tên Trung cũng nhận", m and m.trung == 0.4)
local thieu, vi = D.doc(seq("BoChuy", { kf(0, "Keyframe", { G.pose("Than", R(0)) }), kf(1, "Keyframe", { G.pose("Than", R(9)) }) }), boss.khop, true)
check("đòn thiếu Trung: từ chối, nói lý do", thieu == nil and vi:find("Trung") ~= nil, vi)

-- đường cong: số đo từ Animator thật
local T = 0.25
for _, x in { { 1, 0, 1 }, { 1, 1, 0 }, { 1, 2, 0 }, { 3, 0, 1 - 0.75 ^ 3 }, { 3, 1, T ^ 3 }, { 3, 2, 4 * T ^ 3 }, { 5, 0, T ^ 3 }, { 5, 1, 1 - 0.75 ^ 3 }, { 4, 1, 7.5625 * T * T }, { 4, 2, 0.1171875 }, { 0, 0, T } } do
	check(("kiểu %d chiều %d"):format(x[1], x[2]), gan(D.cong(x[1], x[2], T), x[3]), D.cong(x[1], x[2], T))
end
check("Elastic Out như đo được", gan(D.cong(2, 1, 0.4), 1 + 2 ^ -4 * math.sin((0.4 - 0.075) * 2 * math.pi / 0.3)), D.cong(2, 1, 0.4))
for kieu = 0, 5 do
	for huong = 0, 2 do
		if D.cong(kieu, huong, 1) ~= 1 or kieu ~= 1 and D.cong(kieu, huong, 0) ~= 0 then check("đầu cuối đường cong", false, kieu .. " " .. huong) end
		if kieu ~= 1 and math.abs(D.cong(kieu, huong, 0.5 - 1e-7) - D.cong(kieu, huong, 0.5 + 1e-7)) > 1e-3 then check("đường cong không đứt giữa", false, kieu .. " " .. huong) end
	end
end
local l = D.doc(seq("Dung", { kf(0, "K", { G.pose("Than", R(0)) }), kf(1, "K", { G.pose("Than", R(90)) }) }), boss.khop)
check("Linear trộn quaternion như Animator (90 độ: 21,6 ở 0,25; 35,5 ở 0,4)", gan(goc(D.mau(l, 0.25).Than), 21.6, 0.1) and gan(goc(D.mau(l, 0.4).Than), 35.5, 0.1), goc(D.mau(l, 0.25).Than))

-- hai cách trộn góc của Animator: { a, b, kiểu, [w] = trục x, y, z, góc đo được }
for _, x in {
	{ "x60z30 sang x60z-60", R(60, 0, 30), R(60, 0, -60), { 0.25, 0.9894, -0.0727, 0.1259, 60.5263 }, { 0.9161, -0.2005, 0.3472, 63.6378 }, { 0.9920, -0.0632, 0.1095, 57.9222, 0.4 } },
	{ "x150z40 sang x-150z-20 (qua 180 độ)", R(150, 0, 40), R(-150, 0, -20), { 0.25, 0.9725, -0.2179, 0.0821, 165.6794 }, { 0.9436, -0.3188, 0.0897, 156.6615 }, { 0.9662, -0.2435, 0.0842, 170.8028, 0.4 } },
	{ "x100z60 sang x-60z-30", R(100, 0, 60), R(-60, 0, -30), { 0.25, 0.7142, -0.6057, 0.3506, 80.1963 }, { 0.7869, -0.4846, 0.3820, 102.2346 }, { 0.7223, -0.5939, 0.3542, 71.6521, 0.4 } },
	{ "z170 sang z340", R(0, 0, 170), R(0, 0, 340), { 0.25, 0, 0, -1, 154.2297 }, { 0, 0, -1, 179.3744 }, { 0, 0, -1, 146.48, 0.4 } },
} do
	local function chay(kieu, w)
		local q = D.doc(seq("Dung", { kf(0, "K", { G.pose("Than", x[2], nil, kieu, 2) }), kf(1, "K", { G.pose("Than", x[3], nil, kieu, 2) }) }), boss.khop)
		return D.mau(q, w).Than
	end
	local m, a, b = x[4], x[5], x[6]
	local function do_(v, i) local n = math.sqrt(v[i] ^ 2 + v[i + 1] ^ 2 + v[i + 2] ^ 2) return G.quay(v[i] / n, v[i + 1] / n, v[i + 2] / n, math.rad(v[i + 3])) end
	local e1, e2, e3 = G.lech(chay(0, 0.25), do_(m, 2)), G.lech(chay(5, 0.25), do_(a, 1)), G.lech(chay(5, 0.4), do_(b, 1))
	check("như số đo Animator: " .. x[1], e1 < 0.05 and e2 < 0.05 and e3 < 0.05, ("lệch %.3f, %.3f, %.3f độ"):format(e1, e2, e3))
end
local thua = D.doc(seq("Dung", { kf(0, "K", { G.pose("Than", R(0)) }), kf(0.5, "K", { G.pose("Dau", R(9)) }), kf(1, "K", { G.pose("Than", R(90)) }) }), boss.khop)
check("mốc không đủ khớp thì Linear xoay đều như Animator", gan(goc(D.mau(thua, 0.25).Than), 22.5, 0.01), goc(D.mau(thua, 0.25).Than))

-- khớp không nhắc tới, Weight 0, khớp vào muộn
local s = D.doc(seq("Dung", { kf(0, "K", { G.pose("Than", R(10), { G.pose("Dau", R(40), nil, 0, 0, 0) }) }), kf(1, "K", { G.pose("TayPhai", R(50)) }), kf(2, "K", { G.pose("Than", R(30)) }) }), boss.khop)
local p0, p1, p2 = table.clone(D.mau(s, 0.5)), table.clone(D.mau(s, 1.5)), table.clone(D.mau(s, 2))
check("Weight 0 coi như không có", p2.Dau == nil)
check("khớp vào muộn: trước mốc đầu của nó thì chưa đụng tới, sau đó giữ", p0.TayPhai == nil and gan(goc(p1.TayPhai), 50))
check("khớp vắng ở mốc giữa: đi thẳng qua", gan(goc(p0.Than), 15, 0.05) and gan(goc(p1.Than), 25, 0.05), goc(p0.Than))

-- cả thư mục
local function don(name, trung) return seq(name, { kf(0, "Keyframe", { G.pose("LowerTorso", nil, { G.pose("UpperTorso", R(0)), G.pose("Than", R(0)) }) }), kf(0.5, trung and "Trung" or "Keyframe", { G.pose("UpperTorso", R(20)), G.pose("Than", R(20)) }), kf(1, "Keyframe", {}) }) end
local rong = {}
for id in D.BO do table.insert(rong, G.cay("Folder", id)) end
local loi = D.nap(G.cay("Folder", "DongTac", nil, rong))
check("file trống: không lỗi, không bộ nào được dùng", #loi == 0 and D.so == 0 and not D.co("NGUOI") and not D.co("KeGacChuong"), #rong .. " thư mục")
loi = D.nap(G.cay("Folder", "DongTac", nil, {
	G.cay("Folder", "NGUOI", nil, { don("light1", true), don("light1_GuomDai", true), don("heavy", false), don("lihgt2", true), G.cay("CurveAnimation", "light3"), seq("guard", { kf(0, "Keyframe", { G.pose("UpperTorso", R(5)) }) }) }),
	G.cay("Folder", "CHO", nil, { don("Dung", false), don("Di", false) }), G.cay("Folder", "MeoTro", nil, { don("Dung", false) }), G.cay("Folder", "KeGacChuong", nil, { don("BoChuy", true), seq("Gam", { kf(0, "Keyframe", { G.pose("TayBa", R(5)) }) }), don("Automatic Save", false) }),
}))
local chu = table.concat(loi, " | ")
check("nhận đúng cái dùng được", D.so == 6 and D.lay("NGUOI", "light1") and D.lay("NGUOI", "light1_GuomDai") and D.lay("NGUOI", "guard") and D.lay("ChoTro", "Dung") and D.lay("ChoTro", "Di") and D.lay("KeGacChuong", "BoChuy") and true, D.so)
check("kể đủ 5 chỗ hỏng", #loi == 5 and chu:find("NGUOI/heavy: thiếu mốc Trung") and chu:find("NGUOI/lihgt2") and chu:find("CurveAnimation") and chu:find("MeoTro") and chu:find("KeGacChuong/Gam") and true, chu)
check("cái hỏng thì không có, để dùng dáng cũ", D.lay("NGUOI", "heavy") == nil and D.lay("KeGacChuong", "Gam") == nil)
check("Pose bộ phận người đổi sang tên khớp", D.theoU(D.lay("NGUOI", "light1"), 1).Waist ~= nil)

-- chuyển mượt: góc cũ -> động tác mới -> góc cũ, không giật, không xoay ngược vòng
local k = { 0, 0, 355 }
local truoc, giat = D.xoay(k), 0
for i = 1, 40 do
	D.khop(k, R(0, 0, 20), true, 0.3)
	local g = G.lech(truoc, D.khung(k))
	giat, truoc = math.max(giat, g), D.khung(k)
end
check("355 độ sang 20 độ: đi đường ngắn", giat < 10 and gan(goc(truoc), 20, 0.1), giat)
giat = 0
local buoc = 0
for i = 1, 60 do
	D.khop(k, { -70, 30, 10 }, nil, 0.3)
	local g = G.lech(truoc, D.khung(k))
	giat, truoc = math.max(giat, g), D.khung(k)
	if not k.cf and buoc == 0 then buoc = i end
end
check("trở về dáng góc: hết CFrame, đúng số cũ, không nhảy", buoc > 5 and k[1] == -70 and k[2] == 30 and k[3] == 10 and giat < 30, buoc .. " nhịp, nhịp lớn nhất " .. giat)
local cur = { cao = 0.6 }
D.caNguoi(cur, { dongTac = true, CaNguoi = G.new(0, -1, 0) }, 0.5)
local mot = cur.cao
for _ = 1, 40 do D.caNguoi(cur, { cao = 0.4 }, 0.5) end
check("cả người nối tiếp từ cao cũ rồi trả về số cũ", gan(mot, -0.2) and cur.CaNguoi == nil and cur.cao == 0.4, mot)
cur = { cao = 1 }
D.caNguoi(cur, { cao = 0 }, 0.25)
check("chưa dính động tác mới: công thức cũ y nguyên", cur.cao == 0.75 and cur.CaNguoi == nil)
check("phóng to chỉ phóng phần dời chỗ", D.coGian(G.new(0, 2, 0) * R(30), 1.5).Y == 3 and gan(goc(D.coGian(R(30), 1.5)), 30))
-- nhịp chân cũ cộng vào dáng mới = cộng góc x như MobPoses.gait
local base = { dongTac = true, ChanTrai = R(10, 0, 5) }
D.themGoc(base, MP.gait("NO", {}, 1, 0.5))
local want = MP.gait("NO", { ChanTrai = { 10, 0, 5 } }, 1, 0.5)
check("mượn nhịp chân cũ đúng như gait", G.lech(base.ChanTrai, D.xoay(want.ChanTrai)) < 0.01 and gan(base.CaNguoi.Y, want.cao), G.lech(base.ChanTrai, D.xoay(want.ChanTrai)))
-- lộn né chuyển vào Poses: đúng số viết cứng ngày trước
local ok = true
for i = 0, 20 do
	local u, d = i / 20, nil
	d = P.eval(P.NGUOI.dodge, u)
	ok = ok and gan(d.Root[1], -360 * u) and d.Waist[1] == -40 and d.Neck[1] == -20 and d.RightShoulder[1] == 70 and d.LeftShoulder[1] == 70 and d.cao == 0
end
check("lộn né như cũ", ok)
