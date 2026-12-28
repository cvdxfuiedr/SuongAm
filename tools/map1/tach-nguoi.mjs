// Lấy boss và giáp hiệp sĩ đã chốt từ tools/mau-d ra hai phần dùng cho map: trum.luau, giap.luau. Chạy lại khi sửa tools/mau-d/lai.luau
import fs from 'node:fs'; import { execFileSync } from 'node:child_process'; const D = import.meta.dirname, M = D + '/../mau-d/';
execFileSync('node', [M + 'choi-d.mjs'], { env: { ...process.env, LAI: '1', NHANH: '' } });
const t = fs.readFileSync(M + 'choi-e.luau', 'utf8').replace(/\r\n/g, '\n'), A = fs.readFileSync(M + 'A.luau', 'utf8').replace(/\r\n/g, '\n');
const g = (s, a, b) => { const i = s.indexOf(a), j = s.indexOf(b, i); if (i < 0 || j < 0) throw Error(a); return s.slice(i, j); };
const kiem = 'do local NON, TON, BI, TRU, TRON, LUOI = HA.NON, HA.TON, HA.BI, HA.TRU, HA.TRON, HA.LUOI local P = P0 local GO, GOD, SAT, RI = C3(52, 45, 39), C3(43, 36, 30), C3(50, 49, 50), C3(74, 56, 46)\n' + g(A, 'local function KIEM(', 'local function HIEPSI()') + 'HA.KIEM, HA.KHIEN = KIEM, KHIEN end\n';
const giap2 = g(t, 'local function GIAP2(', 'local function TRUMLAI()'), trum = g(t, 'local function TRUMLAI()', 'local function HIEPSI()');
fs.writeFileSync(D + '/trum.luau', '-- SINH TỰ ĐỘNG bởi tach-nguoi.mjs. Boss Kẻ Gác Chuông đứng giữa sân boss 6, mặt nhìn về lối vào phía tây\n' + kiem + giap2 + trum + `local cuT = KHO:FindFirstChild("TrumLai") if cuT then cuT:Destroy() end NGAU = Random.new(341)
TRUMLAI() local m = KHO.TrumLai
local s6 for _, d in BC.diem do if d.loai == "SanBoss" and d.ten:find("6") then s6 = d end end
local dich = CF(s6.x, H(s6.x, s6.z) + 0.15, s6.z) * G(0, 90, 0) * CF(0, 0.15, 23):Inverse()
for _, p in m:GetDescendants() do if p:IsA("BasePart") then p.CFrame = dich * p.CFrame end end
XONG(m, 40)\n`);
let dg = g(t, 'local function DONGGIAP(', 'do DONGGIAP("GiapD"').replace('(lai and GIAP2 or GIAP)', 'GIAP2');
fs.writeFileSync(D + '/giap.luau', '-- SINH TỰ ĐỘNG bởi tach-nguoi.mjs. Bộ giáp hiệp sĩ, cất ở ReplicatedStorage.GiapThu\n' + kiem + giap2 + dg + 'NGAU = Random.new(341) DONGGIAP("GiapThu", true)\n');
// chơi thử: máy chủ mặc giáp, máy khách có nút tới từng chỗ
const chu = fs.readFileSync(M + 'may-chu.luau', 'utf8'); let khach = fs.readFileSync(M + 'may-khach.luau', 'utf8').replace(/\r\n/g, '\n');
const i0 = khach.indexOf('local KHU = {'), i1 = khach.indexOf('\n}\n', i0) + 3; khach = khach.slice(0, i0) + `local KHU = {
	{ "Đường lên thành", V(18, 40, 880), V(0, 20, 572) }, { "Trước cổng", V(0, 40, 680), V(0, 30, 572) },
	{ "Phố trong cổng", V(0, 14, 500), V(0, 30, 0) }, { "Lối vào sân boss", V(500, 40, 875), V(637, 10, 867) },
	{ "Trước mặt boss", V(600, 14, 867), V(637, 10, 867) }, { "Quảng trường", V(0, 9, 410), V(0, 30, 0) }, { "Trước tháp chuông", V(0, 46, 150), V(0, 60, 0) },
	{ "Trong lòng tháp", V(-20, 46, -20), V(-29, 60, -60) }, { "Sân nóc tháp", V(16, 203, -20), V(-30, 203, -40) }, { "Gian thờ", V(0, 45, -170), V(0, 50, -60) }, { "Xác tháp đổ", V(-338, 9, 70), V(-250, 9, 15) },
	{ "Phố đông", V(420, 9, 20), V(388, 9, -173) }, { "Sân tập", V(300, 9, -225), V(345, 9, -275) }, { "Nghĩa địa", V(-290, 9, -268), V(-355, 16, -313) },
	{ "Cổng phụ tây bắc", V(-409, 9, -357), V(-433, 16, -381) }, { "Tường vỡ phía đông", V(480, 9, -17), V(560, 16, -17) },
	{ "Sân boss 1", V(-1236, 9, -1178), V(-1264, 12, -1264) }, { "Sân boss 2", V(1270, 9, -1178), V(1294, 12, -1264) }, { "Sân boss 3", V(1202, 9, 1261), V(1264, 12, 1323) },
	{ "Sân boss 4", V(-1201, 9, 83), V(-1289, 12, 86) }, { "Sân boss 5", V(164, 9, -1440), V(88, 12, -1484) },
	{ "Đồi Tro, đầu map", V(-176, 80, 1640), V(0, 60, 0) }, { "Làng Cháy", V(-900, 12, 1430), V(-970, 14, 1485) }, { "Đồn Canh", V(1014, 12, -1400), V(1014, 30, -1520) }, { "Mỏ Đá", V(905, 8, -470), V(930, -20, -640) },
	{ "Gò Giá Treo Cổ", V(-905, 40, -90), V(-905, 30, -150) }, { "Trại Vây Thành", V(-720, 12, 770), V(-800, 12, 760) }, { "Cầu Dẫn Nước", V(-160, 12, -940), V(-250, 20, -960) }, { "Cầu Thu Phí", V(715, 12, 1305), V(835, 14, 1287) },
	{ "Vườn Quả Chết", V(905, 12, 170), V(928, 8, 328) }, { "Cối Xay Đông", V(1330, 12, 976), V(1420, 40, 976) }, { "Vòng Đá Cổ", V(-1230, 12, -530), V(-1165, 8, -560) }, { "Nhà Nguyện Nam", V(1000, 12, 1440), V(1010, 14, 1535) },
}
` + khach.slice(i1); khach = khach.replace("Chỉ để đi thử mẫu C", "Chỉ để đi thử Map 1").replace('workspace:Raycast(k[2] + V(0, 6, 0), V(0, -40, 0))', 'workspace:Raycast(k[2] + V(0, 6, 0), V(0, -200, 0))');
khach = khach.replace('	local c, k = me.Character, KHU[i]\n', '	local c, k = me.Character, KHU[i]\n	if k then pcall(function() me:RequestStreamAroundAsync(k[2], 5) end) end\n');
// nhiều chỗ quá một màn hình: bảng nút cuộn được
if (!khach.includes('local khung = Instance.new("Frame")')) throw Error('bảng nút đã đổi');
khach = khach.replace('local khung = Instance.new("Frame")', 'local khung = Instance.new("ScrollingFrame") khung.AutomaticCanvasSize, khung.CanvasSize, khung.ScrollBarThickness, khung.BorderSizePixel = Enum.AutomaticSize.Y, UDim2.new(), 5, 0').replace('UDim2.fromOffset(170, 0), UDim2.fromOffset(12, 60)', 'UDim2.new(0, 180, 1, -80), UDim2.fromOffset(12, 60)');
fs.writeFileSync(D + '/choi.luau', `-- SINH TỰ ĐỘNG bởi tach-nguoi.mjs. Đồ để đi thử map, không phải code của game
local NGUON_CHU, NGUON_KHACH = [==[${chu}]==], [==[${khach}]==]
for _, x in {{"ChuThu", "Script", game:GetService("ServerScriptService"), NGUON_CHU}, {"KhachThu", "LocalScript", game:GetService("StarterPlayer").StarterPlayerScripts, NGUON_KHACH}} do local c = x[3]:FindFirstChild(x[1]) if c then c:Destroy() end local i = Instance.new(x[2]) i.Name, i.Source, i.Parent = x[1], x[4], x[3] end
game:GetService("Players").CharacterAutoLoads = false local sp = game:GetService("StarterPlayer") sp.CharacterWalkSpeed = 28 sp.EnableMouseLockOption = false pcall(function() sp.GameSettingsAvatar = Enum.GameAvatarType.R15 end)
local g = MOI("DiemVao") local d = P0(g, V(6, 1, 6), CF(18, H(18, 880) + 1, 880), S.nga, M.Slate, {lop = "SpawnLocation", trong = 1, va = false, bong = false}) d.Duration = 0 print("chơi thử xong")\n`);
