// Mẫu D = đất, trời, cây, lối đi của A + công trình, tượng, boss, vật phẩm của C nhuộm màu theo A. Không sửa A.luau, C.luau
import fs from 'node:fs'; import { execFileSync } from 'node:child_process'; const D = import.meta.dirname + '/';
for (const f of ['choi-a.mjs', 'choi.mjs']) execFileSync('node', [D + f]);
const LAI = !!process.env.LAI; // LAI=1: thêm boss và hiệp sĩ lai, bày cạnh bản gốc -> choi-e.luau
const doc = f => fs.readFileSync(D + f, 'utf8').replace(/\r\n/g, '\n');
const R = (t, a, b) => { const n = t.split(a).length - 1; if (n !== 1) throw Error(n + ' lần: ' + a.slice(0, 90)); return t.replace(a, () => b); };
const cat = (t, a, b) => { const i = t.indexOf(a), j = t.indexOf(b, i); if (i < 0 || j < 0) throw Error('không thấy ' + a); return t.slice(0, i) + t.slice(j); };
// ---- phần A
let a = doc('choi-a.luau'); a = a.slice(a.indexOf('\n', a.indexOf(']==]\n', a.indexOf(']==], [==[') + 8)) + 1);
for (const [x, y] of [['-- ===== nhà nguyện cổng', '-- ===== đá vụn'], ['-- ===== ngôi nhà', '-- ===== cây cổ thụ'], [LAI ? '-- ===== vật phẩm trên' : '-- ===== boss: Kẻ', '-- ===== lối đi, sân']]) a = cat(a, x, y);
a = R(a, '	LEO(CF(-32.6, 6, 59.9)', '	if false then LEO(CF(-32.6, 6, 59.9)'); a = R(a, ', 2, 6.4)\n', ', 2, 6.4) end\n');
a = a.replace(/NHOM\("(\w+)"\)/g, 'NHOM("A$1")');
a = R(a, '13, 74, 0}', '13, 74, 1}'); a = R(a, '18, 90, 0}', '18, 90, 1}'); a = R(a, '12, 66, 0}', '12, 66, 1}');
a = R(a, 'P(xa, V(v[3], v[4] * 0.67, v[3]), f * CF(0, v[4] * 0.33, 0), X, M.Plaster, o)', 'P(xa, V(v[3], v[4] * 0.67 + 50, v[3]), f * CF(0, v[4] * 0.335 - 25, 0), X, M.Plaster, o)');
// cỏ chỉ mọc lá ở cụm gần lối chơi; xa hơn dùng LeafyGrass cùng màu, không có lá nên rất nhẹ
a = R(a, '			for j = 1, ny do\n				local yb', '			if v == M.Grass and (n1 + n2 * 0.6 < 0.16 or math.max(math.abs(x), math.abs(z + 10) * 0.85) > 100) then v = M.LeafyGrass end\n			for j = 1, ny do\n				local yb');
a = R(a, 'LeafyGrass = C3(78, 80, 54)', 'LeafyGrass = C3(64, 64, 45)');
a = R(a, 'if tc.phan then p.Reflectance', 'if tc.ti and tc.ti < 0.6 and tc.ti ~= 5.2 / 17.4 then p.CastShadow = false pcall(function() p.RenderFidelity = Enum.RenderFidelity.Performance end) end if tc.phan then p.Reflectance');
const k = a.lastIndexOf('do local s = {} for _, m in KHO:GetChildren()'); if (k < 0) throw Error('đuôi A'); a = a.slice(0, k);
if (LAI) {
	a = R(a, 'CF(14, YS, 18) * G(0, 10, 0)', 'CF(-17, YS, 21) * G(0, 2, 0)');
	a = a.replaceAll('"GiapThu"', '"GiapA"'); a = a.replace(/\n\tlocal d = P\(nil, V\(6, 1, 6\)[^\n]*/, '');
	a = R(a, '\nBOSS()\n', '\n');
	a += '\nHA = {VO = VO, NON = NON, LUOICONG = LUOICONG, NEP = NEP, TRON = TRON, TRUC = TRUC, KIEM = KIEM, KHIEN = KHIEN}\n';
}
// ---- phần C
let c = doc('choi.luau'); const m = c.indexOf('-- PHONG CÁCH C'); const dau = c.slice(0, m); c = c.slice(m);
c = `local P0 = P
local function TON2(c, k) return Color3.new(math.min(1, c.R * k), math.min(1, c.G * k), math.min(1, c.B * k)) end
local function MAU(c, vl) -- nhuộm bảng màu nắng vàng của C về đá xám lạnh của A, giữ đậm nhạt từng viên
	local h, s, v = c:ToHSV()
	if vl == M.Plaster then if h > 0.25 and h < 0.6 then return Color3.fromHSV(0.985, 0.55, math.clamp(v * 0.74, 0, 1)) end return Color3.fromHSV(h, s * 0.8, v * 0.85) end -- vải xanh thành đỏ rượu
	if vl == M.Metal or vl == M.CorrodedMetal then return Color3.fromHSV(h, s * 0.62, v * 0.82) end
	if vl == M.Sand then return Color3.fromHSV(0.17, 0.36, v * 0.5) end -- lá dây leo
	if vl == M.Concrete then return Color3.fromHSV(0.36, 0.1, v * 0.62) end -- mái đồng thành mái xám xanh
	if vl == M.Limestone or vl == M.Marble or vl == M.Sandstone or vl == M.Pavement or vl == M.Slate or vl == M.Rock then return Color3.fromHSV(0.092, s * 0.5, math.clamp(v * HESO, 0, 1)) end
	return Color3.fromHSV(h, s * 0.75, v * 0.85)
end
local function P(cha, s, cf, mau, vl, o) if cha and cha.Name == "Tuong" and vl == M.Limestone then return P0(cha, s, cf, TON2(MAU(mau, vl), 1.12), M.Slate, o) end return P0(cha, s, cf, vl == M.Neon and mau or MAU(mau, vl), vl, o) end
local function THANH(cha, a, b, day, mau, vl, o) local r, d = type(day) == "table" and day[1] or day, type(day) == "table" and day[2] or day local up = math.abs((b - a).Unit.Y) > 0.99 and V(1, 0, 0) or V(0, 1, 0) return P(cha, V(r, d, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b, up), mau, vl, o) end
` + c;
for (const x of ['{"đất",LAMDAT},', '{"nền",LATNEN},', '{"cây",CAY},', '{"xa",XA},', '{"cỏ",CODAI},', ',{"trời",KHITROI}']) c = R(c, x, '');
c = R(c, 'local DEM, SANG = 0, 0', 'for _, x in KHO.Deo:GetDescendants() do if x:IsA("BasePart") and x.Material ~= M.Plaster then x.CastShadow = false end end\nlocal DEM, SANG = 0, 0');
c = R(c, 'if H <= 12 then else end if H > 12 then', '		if H > 12 then for s = -1, 1, 2 do P(g, V(8.4, 0.85, 3), B * CF(0, 0.425, s * 3), S.chan, LM) P(g, V(7.4, 1.55, 2), B * CF(0, 0.775, s * 2.5), S.nga, LM) end end if H > 12 then');
c = R(c, 'for _, q in {{"ThapCao",11},{"ThapVo",11},{"Cong",9},{"Long",13},{"Nha",9},{"TuongGay",10}', 'for _, q in {{"ThapCao",22},{"ThapVo",22},{"Cong",20},{"Long",26},{"Nha",18},{"TuongGay",22}');
c = R(c, '{"Deo",12}', '{"Deo",26}'); c = R(c, 'then GOP(m, q[2], 45)', 'then GOP(m, q[2], 90)');
if (LAI) {
	const i2 = c.indexOf('local function GIAP(B, s, q)'), i3 = c.indexOf('\nend\n', i2) + 5; let g2 = c.slice(i2, i3).replace('GIAP(', 'GIAP2(').replaceAll('LOFT(g', 'LOFTN(g').replaceAll('TRON(g', 'TRONN(g').replace(/P\(g, (V\([^)]*\)\*s), ([^\n]*?), (kl2?), ME, \{hinh="Ball"\}\)/g, 'CAU(g, $1, $2, $3, ME)');
	if (g2.includes('Ball')) throw Error('còn khối cầu');
	g2 = R(g2, 't(A[i][j], A[i][j+1], A[i+1][j], 0.1, m, FB) t(A[i][j+1], A[i+1][j+1], A[i+1][j], 0.1, m, FB)', 'if i < H-1 then PAN(g, A[i][j], A[i][j+1], A[i+1][j], A[i+1][j+1], 0.1*s, m, FB) else t(A[i][j], A[i][j+1], A[i+1][j], 0.1, m, FB) t(A[i][j+1], A[i+1][j+1], A[i+1][j], 0.1, m, FB) end');
	g2 = R(g2, 't(Q[i][j], Q[i][j+1], Q[i+1][j], 0.1, m, FB) t(Q[i][j+1], Q[i+1][j+1], Q[i+1][j], 0.1, m, FB)', 'if i < 3 then PAN(g, Q[i][j], Q[i][j+1], Q[i+1][j], Q[i+1][j+1], 0.1*s, m, FB) else t(Q[i][j], Q[i][j+1], Q[i+1][j], 0.1, m, FB) t(Q[i][j+1], Q[i+1][j+1], Q[i+1][j], 0.1, m, FB) end');
	const lai = doc('lai.luau').replace('--GIAP2\n', () => g2).split('--@@');
	c = R(c, 'GIAP(CF(14,0.2,18)*G(0,17,0)', 'GIAP(CF(17,0.2,21)*G(0,8,0)');
	c = R(c, 'local function HIEPSI()', lai[0] + 'local function HIEPSI()'); c = R(c, '{"trùm",TRUM},', '{"trùm lai",TRUMLAI},'); c = R(c, '{"Trum",30}', '{"Trum",30},{"TrumLai",30}');
	// giáp người chơi: dựng hai lần, bản D và bản lai
	const i0 = c.indexOf('do\n	local s = 0.325'), i1 = c.indexOf('	for _, x in {{"ChuThu"', i0); if (i0 < 0 || i1 < 0) throw Error('giáp');
	let g = c.slice(i0 + 3, i1); g = g.replaceAll('"GiapThu"', 'tenKho'); g = R(g, 'vai=C3(80,56,47)', 'vai=lai and C3(58,82,82) or C3(80,56,47)'); g = R(g, 'GIAP(CF(), s,', '(lai and GIAP2 or GIAP)(CF(), s,'); g = R(g, 'khan=C3(64,48,42), kl=C3(128,126,120), kl2=C3(88,87,86), vg=C3(104,88,58)', 'khan=lai and C3(72,64,58) or C3(64,48,42), kl=lai and C3(166,163,156) or C3(128,126,120), kl2=C3(88,87,86), vg=lai and C3(146,110,66) or C3(104,88,58)');
	g = R(g, 'local a, b = E(3.2,6.3,-0.5), E(3.2,5.6,-9)', lai[1] + 'if not lai then local a, b = E(3.2,6.3,-0.5), E(3.2,5.6,-9)'); g = R(g, 'n(E(2.1,6.3,-0.7), E(4.3,6.3,-0.7), 0.4, S.thep2)', 'n(E(2.1,6.3,-0.7), E(4.3,6.3,-0.7), 0.4, S.thep2) end');
	g = R(g, 'if i > cu then p:SetAttribute("Phan","kiem") end', 'if i > cu and not p:GetAttribute("Phan") then p:SetAttribute("Phan","kiem") end'); g = R(g, 'or f == "kiem" and "RightHand"', 'or f == "kiem" and "RightHand" or f == "khien" and "LeftLowerArm"');
	c = c.slice(0, i0) + 'local function DONGGIAP(tenKho, lai)\n' + g + 'end\ndo DONGGIAP("GiapD", false) DONGGIAP("GiapThu", true)\n' + lai[2] + c.slice(i1);
}
if (process.env.NHANH) for (const x of ['{"tháp cao",THAPCAO},', '{"tháp vỡ",THAPVO},', '{"nhà",NHA},', '{"tường",TUONGGAY},', '{"tượng",TUONGLON},', '{"vật",VATPHAM},', ',{"treo",TRANGTRI}']) c = R(c, x, ''); // chỉ người và cổng, dựng nhanh khi chỉnh
if (process.env.NHANH) c = R(c, 'for _, x in KHO.Deo:GetDescendants()', 'for _, x in {}');
const khach = s => s.replace('"Đầu đường"', '"Đầu đường"');
let dau2 = dau; if (LAI) { dau2 = R(dau2, doc('may-chu.luau'), doc('may-chu-lai.luau')); dau2 = R(dau2, 'V(0, 5, -18), V(14, 8, 18)', 'V(0, 5, -20), V(0, 8, 20)'); dau2 = R(dau2, 'local giu, khoa = false, false', 'nut("8   Đổi giáp", function() game.ReplicatedStorage.DoiGiap:FireServer() end) local giu, khoa = false, false'); dau2 = R(dau2, 'if n then toi(n) end', 'if n then toi(n) end if i.KeyCode == Enum.KeyCode.Eight then game.ReplicatedStorage.DoiGiap:FireServer() end'); }
fs.writeFileSync(D + (LAI ? 'choi-e.luau' : 'choi-d.luau'), dau2 + (LAI ? 'local HA local XEMTRUOC = ' + !!process.env.NHANH + '\n' : '') + 'local HESO = 0.57\ndo\n' + a + '\nend\nKHO.Parent = W task.wait()\ndo\n' + c + '\nend\n');
