// Thư viện Luau dùng chung cho mọi phần của Map 1: hàm dựng của mẫu D (tools/mau-d) + bố cục + độ cao mặt đất.
// Mỗi phần (<tên>.luau) chạy ngay sau đoạn này, xem dung.mjs
import fs from 'node:fs'; import path from 'node:path';
const D = import.meta.dirname, doc = f => fs.readFileSync(path.join(D, f), 'utf8').replace(/\r\n/g, '\n');
const giua = (t, a, b) => { const i = t.indexOf(a), j = t.indexOf(b, i); if (i < 0 || j < 0) throw Error('không thấy ' + a + ' | ' + b); return t.slice(i, j); };
export function thuVien() {
  let ch = doc('../mau-d/chung.luau');
  ch = ch.replace(/local cu = W:FindFirstChild\("Mau"\)[^\n]*\n[^\n]*\n/, 'local KHO = W:FindFirstChild("Map1") if not KHO then KHO = Instance.new("Model") KHO.Name = "Map1" KHO.Parent = W end\n');
  ch = ch.slice(0, ch.indexOf('for _, e in L:GetChildren() do e:Destroy() end')) + 'local NGAU = Random.new(7)\n';
  const A = doc('../mau-d/A.luau'), C = doc('../mau-d/C.luau'), dd = doc('../mau-d/choi-d.mjs'), lai = doc('../mau-d/lai.luau');
  const a = A.slice(0, A.indexOf('-- ===== mặt đất ====='));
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
