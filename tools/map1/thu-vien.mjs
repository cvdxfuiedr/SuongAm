// Thư viện Luau dùng chung cho mọi phần của Map 1: hàm dựng của mẫu D (tools/mau-d) + bố cục + độ cao mặt đất.
// Mỗi phần (<tên>.luau) chạy ngay sau đoạn này, xem dung.mjs
import fs from 'node:fs'; import path from 'node:path';
const D = import.meta.dirname, doc = f => fs.readFileSync(path.join(D, f), 'utf8').replace(/\r\n/g, '\n');
const giua = (t, a, b) => { const i = t.indexOf(a), j = t.indexOf(b, i); if (i < 0 || j < 0) throw Error('không thấy ' + a + ' | ' + b); return t.slice(i, j); };
const CHONGNHAU = `local function CHONGNHAU(a, b) -- hai hộp xoay có lấn nhau hơn 0.02 không (trục tách)
	local r, d = a.CFrame:ToObjectSpace(b.CFrame), nil local A, B = a.Size/2-V(0.02,0.02,0.02), b.Size/2-V(0.02,0.02,0.02) d = r.Position
	local R = {{r.XVector.X,r.YVector.X,r.ZVector.X},{r.XVector.Y,r.YVector.Y,r.ZVector.Y},{r.XVector.Z,r.YVector.Z,r.ZVector.Z}} local T, X, Y = {d.X,d.Y,d.Z}, {A.X,A.Y,A.Z}, {B.X,B.Y,B.Z}
	for i = 1, 3 do if math.abs(T[i]) > X[i]+Y[1]*math.abs(R[i][1])+Y[2]*math.abs(R[i][2])+Y[3]*math.abs(R[i][3]) then return false end end
	for j = 1, 3 do if math.abs(T[1]*R[1][j]+T[2]*R[2][j]+T[3]*R[3][j]) > Y[j]+X[1]*math.abs(R[1][j])+X[2]*math.abs(R[2][j])+X[3]*math.abs(R[3][j]) then return false end end
	return true end`;
export function thuVien() {
  let ch = doc('../mau-d/chung.luau');
  ch = ch.replace(/local cu = W:FindFirstChild\("Mau"\)[^\n]*\n[^\n]*\n/, 'local KHO = W:FindFirstChild("Map1") if not KHO then KHO = Instance.new("Model") KHO.Name = "Map1" KHO.Parent = W end\n');
  ch = ch.slice(0, ch.indexOf('for _, e in L:GetChildren() do e:Destroy() end')) + 'local NGAU = Random.new(7)\n';
  const A = doc('../mau-d/A.luau'), C = doc('../mau-d/C.luau'), dd = doc('../mau-d/choi-d.mjs'), lai = doc('../mau-d/lai.luau');
  let a = A.slice(0, A.indexOf('-- ===== mặt đất ====='));
  // khối lấn nhau mà gộp chung thì mặt bị cắt vụn, tam giác tăng gần gấp đôi: xếp chúng vào các nhóm gộp khác nhau (tc.k nhóm; mặc định 1 vì mỗi nhóm thêm lượt vẽ, chỉ đáng với khuôn dùng lại nhiều như nhà)
  const thayA = (cu, moi) => { if (a.split(cu).length !== 2) throw Error('hàm gộp đã đổi: ' + cu.slice(0, 40)); a = a.replace(cu, () => moi); };
  thayA('local function GOP(cha, ma, cf, dung, tc)', CHONGNHAU + '\nlocal function GOP(cha, ma, cf, dung, tc)');
  thayA(`demn[n0] = (demn[n0] or 0) + 1
			local n = n0 .. demn[n0] // 70
			nhom[n] = nhom[n] or {} table.insert(nhom[n], p)`, `local tot, it = 1, 1e9 for i = 1, tc.k or 1 do local e = nhom[n0..i..'_'..(demn[n0..i] or 0) // 70] or {} local c = #e*0.001 for _, x in e do if CHONGNHAU(p, x) then c += 1 end end if c < it then tot, it = i, c end end
			local n1 = n0..tot local n = n1..'_'..(demn[n1] or 0) // 70 demn[n1] = (demn[n1] or 0) + 1
			nhom[n] = nhom[n] or {} table.insert(nhom[n], p)`);
  thayA('		for _, t in nhom do', `		for n0 in demn do if n0:sub(-1) ~= '1' then continue end local g = n0:sub(1, -2) for i = 2, tc.k or 1 do local e, d = nhom[g..i..'_0'], nhom[g..'1_0'] if e and #e < (tc.it or 14) and #e+#d < 90 then for _, p in e do table.insert(d, p) end nhom[g..i..'_0'] = nil end end end
		for _, t in nhom do`);
  const mau = giua(dd, 'local P0 = P\n', '` + c;');
  const mau2 = mau.replace('Color3.fromHSV(0.36, 0.1, v * 0.62)', 'Color3.fromHSV(0.58, 0.09, v * 0.6)').replace('local P0 = P\n', 'local P1, NHICH = P, 0 local function P(cha, s, cf, mau, vl, o) NHICH = (NHICH+1)%5 local j = (NHICH-2)*0.022 local function t(x) return x > 1.6 and x+j or x end return P1(cha, V(t(s.X),t(s.Y),t(s.Z)), cf, mau, vl, o) end\nlocal P0 = P\n');
  if (!mau2.includes('0.58, 0.09') || !mau2.includes('NHICH')) throw Error('màu mái');
  const c = C.slice(0, C.indexOf('local function LAMDAT()'));
  const lay = (dau, cuoi) => giua(C, dau, cuoi);
  const c2 = lay('local function TRU(cha, cf, w, ds)', 'local function THAPCAO()') + lay('local function VAIPHU(', 'local function CONG()') + lay('local function CONG3(', 'local LAMAU') + lay('local function VAICO(', 'local function TRANGTRI()');
  const pan = giua(lai, 'local function PAN(', '--GIAP2');
  return `--!nocheck
${ch}
local HA do
${a}
HA = {NON=NON, TRUC=TRUC, TRU=TRU, NEP=NEP, LUOI=LUOI, TRON=TRON, GOP=GOP, VO=VO, LUOICONG=LUOICONG, VOM=VOM, CUA=CUA, CHONG=CHONG, CHOP=CHOP, TUONG=TUONG, LONG=LONG, NEN=NEN, CO=CO, AN=AN, AN0=AN0, TON=TON, BI=BI}
end
local HESO = 0.57
${mau2}
${c}
${c2}
${pan}
local BC = game:GetService("HttpService"):JSONDecode([==[${JSON.stringify(JSON.parse(doc('bo-cuc.json')))}]==])
${doc('cao.luau')}
-- gộp một nhóm: o = cạnh ô gộp (stud). Gọi ở cuối phần, đợi xong mới trả về
local function XONG(m, o) for _, x in m:GetDescendants() do if x:IsA("Model") then GOP(x, o or 24, 90) end end GOP(m, o or 24, 90) local t = os.clock() while CHO > 0 and os.clock()-t < 60 do task.wait(0.1) end
	local k, d = 0, 0 for _, x in m:GetDescendants() do if x:IsA("BasePart") then x.Locked = true k += 1 elseif x:IsA("Light") then d += 1 end end print(m.Name, "khối", k, "đèn", d, "gộp", GOPOK, "hỏng", GOPHONG, "còn", CHO) end
-- mở lại một nhóm từ đầu: xóa bản cũ cùng tên
local function MOI(ten) local c = KHO:FindFirstChild(ten) if c then c:Destroy() end return NHOM(ten) end
`; }
if (process.argv[1] === import.meta.filename) console.log(thuVien().length);
