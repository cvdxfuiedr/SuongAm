// Sinh khung diễn động tác cho người làm đồ họa: art/mau/KhungDongTac.rbxm (người R15 cầm từng vũ khí, 5 boss, mọi quái, kèm động tác đang có) và art/DongTac.rbxm (thư mục rỗng đúng tên).
// Đồ của bước 10b (2 trùm, 4 vũ khí mới) nằm ở file riêng art/mau/KhungDongTac10.rbxm: thêm --10.
// Chạy: node tools/tao-khung-dong-tac.mjs      File đã có thì BỎ QUA. --lam-lai: vẽ lại KhungDongTac theo hình mới nhất trong art/ (không bao giờ ghi đè DongTac.rbxm). Cách dùng: docs/moc-dong-tac.md
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
const root = path.resolve(import.meta.dirname, '..'), tmp = path.join(root, 'tmp', 'khung-dt'), ROJO = 'D:/tools/rojo/rojo.exe', lamLai = process.argv.includes('--lam-lai'), b10 = process.argv.includes('--10'), MOI10 = ['QuyDaBao', 'VuaSuong', 'DaoGam', 'KiemBan', 'BuaTa', 'LuoiHai'], thuoc = n => MOI10.includes(n) === b10;
const ra = path.join(root, 'art', 'DongTac.rbxm'), khung = path.join(root, 'art', 'mau', b10 ? 'KhungDongTac10.rbxm' : 'KhungDongTac.rbxm');
fs.mkdirSync(tmp, { recursive: true }); fs.mkdirSync(path.dirname(khung), { recursive: true });
const rojo = (pj, out) => { const f = path.join(tmp, path.basename(out) + '.project.json'); fs.writeFileSync(f, JSON.stringify(pj)); execFileSync(ROJO, ['build', f, '-o', out], { stdio: ['ignore', 'ignore', 'inherit'] }); };

// ===== 1. lấy dáng cũ, tên bộ phận, thời lượng đòn từ code =====
fs.writeFileSync(path.join(tmp, 'xuat.luau'), `
local S = "../../src/shared/"
local D, P, MP, A = require("../../src/shared/DongTacLogic"), require("../../src/shared/Poses"), require("../../src/shared/MobPoses"), require("../../src/shared/ArtNames")
local C, NV, VK, M, B = require("../../src/shared/CombatConfig"), require("../../src/shared/NhanVat"), require("../../src/shared/Weapons"), require("../../src/shared/MobConfig"), require("../../src/shared/BossConfig")
local function json(v)
	if type(v) ~= "table" then return type(v) == "string" and '"' .. v .. '"' or tostring(v) end
	local out = {}
	if #v > 0 then for _, x in v do table.insert(out, json(x)) end return "[" .. table.concat(out, ",") .. "]" end
	for k, x in v do table.insert(out, '"' .. tostring(k) .. '":' .. json(x)) end
	return "{" .. table.concat(out, ",") .. "}"
end
local function gio(id, name, vk) -- { giây tới lúc trúng, giây thu đòn về }
	local a
	if id == "NGUOI" then
		local w = VK[vk or "ChuyDai"]
		local kind, hero = name:match("^(%a+)_(%w+)$")
		a = name:sub(1, 5) == "light" and w.LIGHT[tonumber(name:sub(6))] or name == "heavy" and w.HEAVY or name == "finish" and C.FINISH or name == "heal" and C.HEAL or name == "shot" and NV.LIST.ThoSan.shot or NV.LIST[hero] and NV.LIST[hero][kind]
		return a and { a.hit, a.free - a.hit }
	end
	a = A.BOSS[id] and B.get(id).ATTACKS[name] or M.ATTACKS[name]
	return a and { a.windup, a.recover or 0.6 }
end
local out = { bo = {}, cao = {}, vk = {} }
for id in VK do table.insert(out.vk, id) end
table.sort(out.vk)
for id, bo in D.BO do
	local boss, phan, cha = A.BOSS[id], MP.boPhan(MP.BO[id])
	local b = { ten = id, phan = boss and boss.BO_PHAN or id ~= "NGUOI" and phan or {}, cha = boss and boss.CHA or id ~= "NGUOI" and cha or {}, dang = {} }
	for name, track in bo.dang do
		b.dang[name] = { moc = track, giu = D.GIU[name] == true, gio = gio(id, name) or false }
	end
	if id == "NGUOI" then
		b.gioVk = {}
		for vk in VK do b.gioVk[vk] = {} for name in bo.dang do b.gioVk[vk][name] = gio(id, name, vk) end end
	end
	table.insert(out.bo, b)
end
table.sort(out.bo, function(a, b) return a.ten < b.ten end)
print(json(out))
`);
const code = JSON.parse(execFileSync('D:/tools/luau/luau.exe', [path.join(tmp, 'xuat.luau')], { encoding: 'utf8', maxBuffer: 1 << 28 }));
code.bo = code.bo.filter(b => b.ten === 'NGUOI' || thuoc(b.ten)); code.vk = code.vk.filter(thuoc);

// ===== 2. thư mục rỗng =====
if (fs.existsSync(ra)) console.log('BỎ QUA (đã có):', ra);
else { rojo({ name: 'DongTac', tree: { $className: 'Folder', ...Object.fromEntries(code.bo.map(b => [b.ten, { $className: 'Folder' }])) } }, ra); console.log('đã tạo', ra, '|', code.bo.length, 'thư mục rỗng'); }
if (fs.existsSync(khung) && !lamLai) { console.log('BỎ QUA (đã có):', khung); process.exit(0); }

// ===== 3. toán: ma trận 3x3 + dời chỗ. Dáng cũ trộn góc, Roblox trộn quaternion hoặc vectơ trục x góc: chỗ nào lệch quá SAI độ thì thêm mốc =====
const SAI = +(process.env.SAI || 0.5), RAD = Math.PI / 180;
const mul = (a, b) => a.map(r => [0, 1, 2].map(j => r[0] * b[0][j] + r[1] * b[1][j] + r[2] * b[2][j])), ap = (m, v) => m.map(r => r[0] * v[0] + r[1] * v[1] + r[2] * v[2]), T = m => [0, 1, 2].map(i => [0, 1, 2].map(j => m[j][i]));
const I = [[1, 0, 0], [0, 1, 0], [0, 0, 1]], cfMul = (a, b) => ({ R: mul(a.R, b.R), p: ap(a.R, b.p).map((v, i) => v + a.p[i]) }), inv = a => ({ R: T(a.R), p: ap(T(a.R), a.p).map(v => -v) }), at = (x, y, z) => ({ R: I, p: [x, y, z] });
const goc = ([x, y, z]) => { const [a, b, c] = [x, y, z].map(v => v * RAD), X = [[1, 0, 0], [0, Math.cos(a), -Math.sin(a)], [0, Math.sin(a), Math.cos(a)]], Y = [[Math.cos(b), 0, Math.sin(b)], [0, 1, 0], [-Math.sin(b), 0, Math.cos(b)]], Z = [[Math.cos(c), -Math.sin(c), 0], [Math.sin(c), Math.cos(c), 0], [0, 0, 1]]; return mul(mul(X, Y), Z); }; // = CFrame.Angles
const quat = e => { const [x, y, z] = e.map(v => v * RAD / 2), q = (a, b) => [a[0] * b[0] - a[1] * b[1] - a[2] * b[2] - a[3] * b[3], a[0] * b[1] + a[1] * b[0] + a[2] * b[3] - a[3] * b[2], a[0] * b[2] - a[1] * b[3] + a[2] * b[0] + a[3] * b[1], a[0] * b[3] + a[1] * b[2] - a[2] * b[1] + a[3] * b[0]]; return q(q([Math.cos(x), Math.sin(x), 0, 0], [Math.cos(y), 0, Math.sin(y), 0]), [Math.cos(z), 0, 0, Math.sin(z)]); };
const vec = q => { const n = Math.hypot(q[1], q[2], q[3]), g = 2 * Math.atan2(n, q[0]); return n < 1e-9 ? [0, 0, 0] : [1, 2, 3].map(i => q[i] / n * g); };
const lechVec = (a, b, w, m) => { const u = vec(b), v0 = vec(a), g = Math.hypot(...v0), t = v0.map(x => g < 1e-9 ? 0 : x / g), g2 = g + 2 * Math.PI * Math.round((t.reduce((s, x, i) => s + x * u[i], 0) - g) / (2 * Math.PI)), p = u.map((x, i) => t[i] * g2 + (x - t[i] * g2) * w), n = Math.hypot(...p), q = n < 1e-9 ? [1, 0, 0, 0] : [Math.cos(n / 2), ...p.map(x => x / n * Math.sin(n / 2))]; return 2 * Math.acos(Math.min(1, Math.abs(q.reduce((s, x, i) => s + x * m[i], 0)))) / RAD; };
const lech = (a, b, w, m) => { const d = a.reduce((s, v, i) => s + v * b[i], 0) < 0 ? -1 : 1, q = a.map((v, i) => v * (1 - w) + b[i] * d * w), n = Math.hypot(...q); return 2 * Math.acos(Math.min(1, Math.abs(q.reduce((s, v, i) => s + v * m[i], 0) / n))) / RAD; };
const cu = (moc, name, u) => { let a = moc[0], b = moc[0]; for (const k of moc) { b = k; if (k.u >= u) break; a = k; } const s = b.u - a.u, w = s > 0 ? Math.min(1, Math.max(0, (u - a.u) / s)) : 1, p = name === 'cao' ? [a.cao || 0] : a[name] || [0, 0, 0], q = name === 'cao' ? [b.cao || 0] : b[name] || [0, 0, 0]; return p.map((v, i) => v + (q[i] - v) * w); }; // = Poses.eval

// ===== 4. động tác -> KeyframeSequence =====
const esc = s => String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/"/g, '&quot;'); let so = 0, tag = 0;
const num = v => String(+v.toFixed(7)), cfXml = (n, c) => `<CoordinateFrame name="${n}"><X>${num(c.p[0])}</X><Y>${num(c.p[1])}</Y><Z>${num(c.p[2])}</Z>${[0, 1, 2].map(i => [0, 1, 2].map(j => `<R${i}${j}>${num(c.R[i][j])}</R${i}${j}>`).join('')).join('')}</CoordinateFrame>`;
const item = (cls, name, props = '', kids = '', ref = 'T' + ++tag) => `<Item class="${cls}" referent="${ref}"><Properties><string name="Name">${esc(name)}</string>${props}</Properties>${kids}</Item>`;
const FPS = 120, PHAN = { Root: 'LowerTorso', Waist: 'UpperTorso', Neck: 'Head' }; for (const [a, b] of [['Shoulder', 'UpperArm'], ['Elbow', 'LowerArm'], ['Wrist', 'Hand'], ['Hip', 'UpperLeg'], ['Knee', 'LowerLeg'], ['Ankle', 'Foot']]) for (const s of ['Left', 'Right']) PHAN[s + a] = s + b;
const CHA_NGUOI = { LowerTorso: 'HumanoidRootPart', UpperTorso: 'LowerTorso', Head: 'UpperTorso' }; for (const s of ['Left', 'Right']) Object.assign(CHA_NGUOI, { [s + 'UpperArm']: 'UpperTorso', [s + 'LowerArm']: s + 'UpperArm', [s + 'Hand']: s + 'LowerArm', [s + 'UpperLeg']: 'LowerTorso', [s + 'LowerLeg']: s + 'UpperLeg', [s + 'Foot']: s + 'LowerLeg' });
// số khung hình gần giây thật nhất mà mốc nào cũng rơi đúng khung (không thì Animation Editor báo lệch khung)
const khungHinh = (giay, us) => { let best = 0; for (let n = 1; n <= 480; n++) if (us.every(u => Math.abs(u * n - Math.round(u * n)) < 1e-6) && (!best || Math.abs(n - giay * FPS) < Math.abs(best - giay * FPS))) best = n; if (!best) throw new Error('mốc u lẻ quá: ' + us); return best; };
let mocCu = 0, mocMoi = 0;
function xuat(bo, name, d, tenRa = name, gio = d.gio) {
  const nguoi = bo.ten === 'NGUOI', moc = d.moc, het = moc.at(-1).u, vong = d.giu && moc.length > 1, us = moc.map(k => k.u), khop = [...new Set(moc.flatMap(k => Object.keys(k)))].filter(k => k !== 'u' && k !== 'cao'), coCao = moc.some(k => k.cao);
  const [g1, g2] = name === 'dodge' ? [0.5, 0] : name === 'guc' ? [0.5, 0.5] : vong ? [1 / 0.7, 1 / 0.7] : (gio || [0.6, 0.6]).map(g => Math.max(g, 0.25)); // đoạn ngắn hơn thì không đủ khung hình để chia mốc (game co giãn theo u nên dài ngắn không sao)
  const n1 = moc.length > 1 ? khungHinh(g1, us.filter(u => u <= 1)) : 0, n2 = het > 1 ? khungHinh(g2, us.filter(u => u >= 1).map(u => u - 1)) : 0, tuKhung = f => f <= n1 ? f / n1 : 1 + (f - n1) / n2, raKhung = u => Math.round(u <= 1 ? u * n1 : n1 + (u - 1) * n2);
  const goc0 = moc.length === 1 ? [0] : us.map(raKhung), frames = new Map(goc0.map(f => [f, {}])), dat = (f, part, c) => { if (!frames.has(f)) frames.set(f, {}); frames.get(f)[part] = c; };
  for (const k of khop) {
    const list = new Set(goc0), chia = (a, b) => { if (b - a < 2) return; const qa = quat(cu(moc, k, tuKhung(a))), qb = quat(cu(moc, k, tuKhung(b))); let te = 0; for (let i = 1; i < 16; i++) { const m = quat(cu(moc, k, tuKhung(a + (b - a) * i / 16))); te = Math.max(te, lech(qa, qb, i / 16, m), lechVec(qa, qb, i / 16, m)); } const xa = Math.max(...cu(moc, k, tuKhung(a)).map((v, i) => Math.abs(v - cu(moc, k, tuKhung(b))[i]))); if (te <= SAI && xa < 170) return; const m = a + b >> 1; list.add(m); chia(a, m); chia(m, b); };
    if (moc.length > 1) for (let i = 1; i < goc0.length; i++) chia(goc0[i - 1], goc0[i]);
    for (const f of list) dat(f, nguoi ? PHAN[k] : k, { R: goc(cu(moc, k, moc.length === 1 ? 0 : tuKhung(f))), p: [0, nguoi && k === 'Root' ? cu(moc, 'cao', moc.length === 1 ? 0 : tuKhung(f))[0] : 0, 0] });
  }
  if ((coCao || !khop.length) && !nguoi) goc0.forEach((f, i) => dat(f, 'CaNguoi', at(0, moc[i].cao || 0, 0)));
  mocCu += moc.length; mocMoi += frames.size; so++;
  const cha = p => nguoi ? CHA_NGUOI[p] : p === 'CaNguoi' || p === 'Goc' ? 'HumanoidRootPart' : bo.cha[p] || 'CaNguoi';
  const kf = [...frames].sort((a, b) => a[0] - b[0]).map(([f, poses]) => {
    const can = new Set(); for (let p of Object.keys(poses)) for (; p && p !== 'HumanoidRootPart'; p = cha(p)) can.add(p);
    const cay = p => item('Pose', p, `${cfXml('CFrame', poses[p] || { R: I, p: [0, 0, 0] })}<token name="EasingDirection">0</token><token name="EasingStyle">0</token><float name="Weight">${poses[p] ? 1 : 0}</float>`, [...can].filter(c => cha(c) === p).map(cay).join(''));
    return item('Keyframe', !d.giu && f === n1 ? 'Trung' : 'Keyframe', `<float name="Time">${f / FPS}</float>`, cay('HumanoidRootPart'));
  });
  return item('KeyframeSequence', tenRa, `<bool name="Loop">${vong && name !== 'dodge'}</bool><token name="Priority">2</token>`, kf.join(''));
}

// ===== 5. đọc hình trong art/ =====
const xml = path.join(tmp, 'hinh.rbxmx'), KIT = ['Quai', 'SuKien', 'QuaiMoi'], KIT_MOI = ['Map1_Quai', 'Map1_Quai2', 'Map1_Quai3', 'Map1_Trum', 'Map2_Quai', 'Map2_Trum', 'CoQuan'].filter(n => fs.existsSync(path.join(root, 'art', n + '.rbxm'))), FILE = [...KIT, ...KIT_MOI, 'VuKhi', 'VuKhiMoi', 'VuKhi10', ...code.bo.map(b => b.ten).filter(n => fs.existsSync(path.join(root, 'art', n + '.rbxm')))];
rojo({ name: 'Hinh', tree: { $className: 'Folder', ...Object.fromEntries(FILE.map(n => [n, { $path: path.join(root, 'art', n + '.rbxm') }])) } }, xml);
const text = fs.readFileSync(xml, 'utf8'), chung = text.match(/<SharedStrings>[\s\S]*?<\/SharedStrings>/)?.[0] || '', top = { kids: [] }, st = [top];
for (const m of text.matchAll(/<Item class="(\w+)" referent="([^"]*)">\s*<Properties>([\s\S]*?)<\/Properties>|<\/Item>/g)) {
  if (!m[1]) { st.pop(); continue; } const x = m[3], so1 = (s, k) => +s.match(new RegExp(`<${k}>([^<]*)<`))[1], it = { cls: m[1], ref: m[2], props: x, kids: [], name: x.match(/<string name="Name">([^<]*)</)?.[1] ?? '' };
  const c = x.match(/<CoordinateFrame name="CFrame">([\s\S]*?)<\/CoordinateFrame>/), s = x.match(/<Vector3 name="[sS]ize">([\s\S]*?)<\/Vector3>/);
  if (c && s) { it.cf = { p: ['X', 'Y', 'Z'].map(k => so1(c[1], k)), R: [0, 1, 2].map(i => [0, 1, 2].map(j => so1(c[1], `R${i}${j}`))) }; it.s = ['X', 'Y', 'Z'].map(k => so1(s[1], k)); it.mo = +(x.match(/<float name="Transparency">([^<]*)</)?.[1] ?? 0); }
  st.at(-1).kids.push(it); st.push(it);
}
const kid = (it, n) => it?.kids.find(k => k.name === n), khoi = (it, out = []) => { for (const k of it?.kids || []) { if (k.cf) out.push(k); khoi(k, out); } return out; }, hinh = n => kid(top.kids[0], n);

// ===== 6. dựng khung: khối to nhất của mỗi bộ phận mang tên bộ phận và nối Motor6D, khối còn lại hàn vào nó =====
let lan = 0;
const chepCon = (it, t) => it.kids.map(k => k.cf ? '' : `<Item class="${k.cls}" referent="${t}${k.ref}"><Properties>${k.props.replace(/(<Ref name="\w+">)(?!null)([^<]+)/g, `$1${t}$2`)}</Properties>${chepCon(k, t)}</Item>`).join('');
const PROP = o => `<bool name="Anchored">${!!o.neo}</bool><bool name="CanCollide">false</bool><bool name="Massless">true</bool>`;
function chepKhoi(p, name, cf, them = '') { // khối có sẵn trong art/, đổi tên + chỗ đứng
  const t = 'H' + ++lan + '_', ref = t + p.ref, props = p.props.replace(/<string name="Name">[^<]*<\/string>/, '').replace(/<bool name="(Anchored|CanCollide|Massless)">\w+<\/bool>/g, '').replace(/<CoordinateFrame name="CFrame">[\s\S]*?<\/CoordinateFrame>/, () => cfXml('CFrame', cf)) + PROP({});
  return { ref, xml: kids => item(p.cls, name, props, chepCon(p, t) + them + kids, ref) };
}
function khoiMoi(name, size, cf, o = {}) { const ref = 'M' + ++lan, props = `${cfXml('CFrame', cf)}<Vector3 name="size"><X>${size[0]}</X><Y>${size[1]}</Y><Z>${size[2]}</Z></Vector3><Color3uint8 name="Color3uint8">${(o.mau ?? 0x96969a) + 0xff000000}</Color3uint8><token name="shape">${o.tron ? 2 : 1}</token><token name="Material">272</token><token name="TopSurface">0</token><token name="BottomSurface">0</token><bool name="CastShadow">${!o.mo}</bool><float name="Transparency">${o.mo || 0}</float>` + PROP(o); return { ref, xml: kids => item('Part', name, props, kids, ref) }; }
const noi = (cls, name, p0, p1, cf0, cf1, tai) => item(cls, name, `${cfXml('C0', cfMul(inv(cf0), tai))}${cfXml('C1', cfMul(inv(cf1), tai))}<Ref name="Part0">${p0}</Ref><Ref name="Part1">${p1}</Ref>`);
const bang = (ten, cao) => item('BillboardGui', 'Ten', `<bool name="AlwaysOnTop">true</bool><UDim2 name="Size"><XS>0</XS><XO>220</XO><YS>0</YS><YO>28</YO></UDim2><Vector3 name="StudsOffsetWorldSpace"><X>0</X><Y>${cao}</Y><Z>0</Z></Vector3>`, item('TextLabel', 'Chu', `<float name="BackgroundTransparency">1</float><UDim2 name="Size"><XS>1</XS><XO>0</XO><YS>1</YS><YO>0</YO></UDim2><string name="Text">${ten}</string><float name="TextSize">20</float><Color3 name="TextColor3"><R>1</R><G>1</G><B>1</B></Color3><float name="TextStrokeTransparency">0</float>`));
// AnimSaves: chỗ Animation Editor tìm (menu Load) và cất (Save) động tác của khung này
const gan = (rigRef, khoRef) => item('ObjectValue', 'AnimSaves', `<Ref name="Value">${khoRef}</Ref>`);
const rigs = [], khos = [];
function xong(ten, khoTen, rigRef, noiDung, dieuKhien, rootRef, seqs) {
  const khoRef = 'KHO' + ++lan;
  rigs.push(item('Model', ten, `<Ref name="PrimaryPart">${rootRef}</Ref>`, noiDung + dieuKhien + gan(rigRef, khoRef), rigRef)); khos.push(item('ObjectValue', khoTen, `<Ref name="Value">${rigRef}</Ref>`, seqs, khoRef));
}
// Hình khối rời thì chép nguyên. Hình gộp (Union, bộ Map1_*, Map2_*) nặng mấy chục MB nên thay mỗi khối gộp bằng một hộp cùng cỡ, cùng chỗ: đủ để căn dáng.
// Con có cả hai bản: bản vẽ lại xoay cùng chỗ với bản cũ thì dùng bản cũ cho dễ nhìn, khác chỗ thì phải theo bản vẽ lại.
const cho = (it, n) => khoi(kid(it, n)).find(p => p.name === 'Khop')?.cf.p, cungKhop = (a, b, ds) => ds.every(n => { const p = cho(a, n), q = cho(b, n); return !p && !q || p && q && Math.hypot(...p.map((v, i) => v - q[i])) < 0.05; });
function hop(it) { for (const k of it.kids) hop(k); if (it.cls !== 'UnionOperation') return; it.cls = 'Part'; it.kids = it.kids.filter(k => k.cf); // MAU: màu mẫu theo độ to nhỏ, vì màu ghi trên khối gộp không phải màu nhìn thấy
  const m = it.s[0] * it.s[1] * it.s[2] > 1.5 ? 0x6e6a66 : 0xa8a196, V3 = (n, v) => `<Vector3 name="${n}"><X>${v[0]}</X><Y>${v[1]}</Y><Z>${v[2]}</Z></Vector3>`;
  it.props = `<CoordinateFrame name="CFrame"></CoordinateFrame>${V3('size', it.s)}<Color3uint8 name="Color3uint8">${m + 0xff000000}</Color3uint8><token name="shape">1</token><token name="Material">272</token><token name="TopSurface">0</token><token name="BottomSurface">0</token><float name="Transparency">${it.mo}</float>`; }
function timHinh(bo) {
  const cu = hinh(bo.ten) || KIT.map(f => kid(hinh(f), bo.ten)).find(Boolean), moi = KIT_MOI.map(f => kid(hinh(f), bo.ten)).find(Boolean), lay = moi && !(cu && cungKhop(cu, moi, bo.phan)) ? moi : cu;
  if (lay) hop(lay); if (lay && lay === moi) console.log('hình hộp theo bản vẽ lại:', bo.ten); return lay;
}
function conVat(bo, x0, z0) {
  const src = timHinh(bo); if (!src) throw new Error('art/ thiếu hình ' + bo.ten);
  const O = at(x0, 0, z0), doi = c => cfMul(O, c), phan = {}, rigRef = 'RIG' + ++lan, all = khoi(src).filter(p => p.name !== 'Khop'), cao = Math.max(...all.map(p => p.cf.p[1] + Math.hypot(...p.s) / 3)), rong = Math.max(3, ...all.map(p => Math.abs(p.cf.p[0]) + p.s[0] / 3));
  const goc = khoiMoi('HumanoidRootPart', [1, 1, 1], cfMul(O, at(0, 0.5, 0)), { neo: true, mo: 1 }), dia = khoiMoi('CaNguoi', [0.1, +(rong * 1.6).toFixed(2), +(rong * 1.6).toFixed(2)], { R: goc90, p: [x0, 0.06, z0] }, { mo: 0.6, tron: true, mau: 0xd6b060 });
  let ra = goc.xml(bang(bo.ten, cao + 1)) + dia.xml(noi('Motor6D', 'CaNguoi', goc.ref, dia.ref, cfMul(O, at(0, 0.5, 0)), { R: goc90, p: [x0, 0.06, z0] }, O)), seqs = '';
  const cha0 = { HumanoidRootPart: [goc.ref, cfMul(O, at(0, 0.5, 0))], CaNguoi: [dia.ref, { R: goc90, p: [x0, 0.06, z0] }] };
  for (const n of bo.phan) {
    const m = kid(src, n);
    if (!m) { // code có nhắc mà hình không có (Gốc Cây Rình không cầm gì): đặt một khối ẩn cho đủ khớp
      const cha = cha0[bo.cha[n] || 'CaNguoi']; if (cha && Object.values(bo.dang).some(d => d.moc.some(k => k[n]))) { const tai = { R: I, p: cha[1].p }, k = khoiMoi(n, [0.2, 0.2, 0.2], tai, { mo: 1 }); ra += k.xml(noi('Motor6D', n, cha[0], k.ref, cha[1], tai, tai)); cha0[n] = [k.ref, tai]; }
      continue; } const list = khoi(m), khop = list.find(p => p.name === 'Khop'), ve = list.filter(p => p !== khop); if (!khop) throw new Error(`${bo.ten}.${n} thiếu Khop`);
    const to = ve.filter(p => p.mo < 0.9).sort((a, b) => b.s[0] * b.s[1] * b.s[2] - a.s[0] * a.s[1] * a.s[2])[0] || khop, tai = doi(at(...khop.cf.p)), cf = doi(to.cf), cha = cha0[n === 'Goc' ? 'HumanoidRootPart' : bo.cha[n] || 'CaNguoi'];
    const chinh = chepKhoi(to, n, cf); cha0[n] = [chinh.ref, cf];
    const con = ve.filter(p => p !== to).map(p => { const c = doi(p.cf), k = chepKhoi(p, 'Hinh', c); return k.xml(noi('Weld', 'Han', chinh.ref, k.ref, cf, c, c)); }).join('');
    ra += chinh.xml(noi('Motor6D', n, cha[0], chinh.ref, cha[1], cf, tai) + con); phan[n] = 1;
  }
  for (const [n, d] of Object.entries(bo.dang).sort()) seqs += xuat(bo, n, d);
  xong(bo.ten, bo.ten, rigRef, ra, item('AnimationController', 'AnimationController', '', item('Animator', 'Animator')), goc.ref, seqs);
}
const goc90 = [[0, -1, 0], [1, 0, 0], [0, 0, 1]];
// người R15 khối vuông: [bộ phận, cha, khớp, cỡ, điểm nối trên cha, điểm nối trên mình], số của người mẫu R15 chuẩn, hông cao 2 stud
const R15 = [['LowerTorso', 'HumanoidRootPart', 'Root', [2, 0.4, 1], [0, -1, 0], [0, -0.2, 0]], ['UpperTorso', 'LowerTorso', 'Waist', [2, 1.6, 1], [0, 0.2, 0], [0, -0.8, 0]], ['Head', 'UpperTorso', 'Neck', [1.2, 1.2, 1.2], [0, 0.8, 0], [0, -0.6, 0]]];
for (const [s, k] of [['Left', -1], ['Right', 1]]) R15.push([s + 'UpperArm', 'UpperTorso', s + 'Shoulder', [1, 1.169, 1], [k, 0.563, 0], [-k * 0.5, 0.394, 0]], [s + 'LowerArm', s + 'UpperArm', s + 'Elbow', [1, 1.052, 1], [0, -0.334, 0], [0, 0.259, 0]], [s + 'Hand', s + 'LowerArm', s + 'Wrist', [1, 0.3, 1], [0, -0.501, 0], [0, 0.125, 0]],
  [s + 'UpperLeg', 'LowerTorso', s + 'Hip', [1, 1.217, 1], [k * 0.5, -0.2, 0], [0, 0.421, 0]], [s + 'LowerLeg', s + 'UpperLeg', s + 'Knee', [1, 1.193, 1], [0, -0.401, 0], [0, 0.379, 0]], [s + 'Foot', s + 'LowerLeg', s + 'Ankle', [1, 0.3, 1], [0, -0.547, 0], [0, 0.102, 0]]);
function nguoi(bo, vk, x0, z0) {
  const rigRef = 'RIG' + ++lan, c0 = at(x0, 3, z0), goc = khoiMoi('HumanoidRootPart', [2, 2, 1], c0, { neo: true, mo: 1 }), cho = { HumanoidRootPart: [goc.ref, c0] }; let ra = goc.xml(bang(vk, 4)), seqs = '';
  for (const [n, cha, j, s, a, b] of R15) { const tai = cfMul(cho[cha][1], at(...a)), cf = cfMul(tai, at(...b.map(v => -v))), p = khoiMoi(n, s, cf, { mau: /Lower|Hand/.test(n) ? 0x85858c : 0x9a9aa0 }); cho[n] = [p.ref, cf]; ra += p.xml(noi('Motor6D', j, cho[cha][0], p.ref, cho[cha][1], cf, tai)); }
  // vũ khí: cầm đúng như server/Fight.giveWeapon
  const list = khoi(kid(hinh('VuKhi'), vk) || kid(hinh('VuKhiMoi'), vk) || kid(hinh('VuKhi10'), vk)), cam = list.find(p => p.name === 'Cam'), tay = cho.RightHand, camCf = cfMul(cfMul(tay[1], at(0, -0.15, 0)), { R: [[1, 0, 0], [0, 0, 1], [0, -1, 0]], p: [0, 0, 0] });
  for (const p of list) { const c = cfMul(camCf, cfMul(inv(cam.cf), p.cf)), k = chepKhoi(p, 'VuKhi', c); ra += k.xml(noi('Weld', 'Han', tay[0], k.ref, tay[1], c, c)); }
  const goc0 = vk === 'ChuyDai'; for (const [n, d] of Object.entries(bo.dang).sort()) if (goc0) seqs += xuat(bo, n, d); else if (/^(light\d|heavy)$/.test(n)) seqs += xuat(bo, n, d, `${n}_${vk}`, bo.gioVk[vk][n]);
  xong(goc0 ? 'NguoiChoi' : 'NguoiChoi_' + vk, goc0 ? 'NGUOI' : 'NGUOI_' + vk, rigRef, ra, item('Humanoid', 'Humanoid', '<token name="RigType">1</token><float name="HipHeight">2</float><token name="DisplayDistanceType">2</token>', item('Animator', 'Animator')), goc.ref, seqs);
}
const boN = code.bo.find(b => b.ten === 'NGUOI'), con = code.bo.filter(b => b !== boN), boss = con.filter(b => hinh(b.ten)), quai = con.filter(b => !hinh(b.ten));
[...code.vk].sort((a, b) => (b === 'ChuyDai') - (a === 'ChuyDai')).forEach((v, i) => nguoi(boN, v, (i - 1.5) * 12, 0));
boss.forEach((b, i) => conVat(b, (i - (boss.length - 1) / 2) * 30, 40)); quai.forEach((b, i) => conVat(b, (i % 10 - 4.5) * 14, 75 + Math.floor(i / 10) * 20));
fs.writeFileSync(path.join(tmp, 'KhungDongTac.rbxmx'), `<roblox version="4">${item('Folder', 'KhungDongTac', '', item('Folder', 'DongTac', '', khos.join('')) + rigs.join(''))}${chung}</roblox>`);
rojo({ name: 'KhungDongTac', tree: { $path: path.join(tmp, 'KhungDongTac.rbxmx') } }, khung);
console.log(`đã tạo ${khung} | ${rigs.length} khung, ${so} động tác, ${mocCu} mốc cũ thành ${mocMoi} mốc (lệch cho phép ${SAI} độ), ${(fs.statSync(khung).size / 1024).toFixed(0)} KB`);
