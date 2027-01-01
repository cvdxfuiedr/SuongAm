// Lọc place xem thử thành place sạch để giao: bỏ đồ đi thử, giáp thử, hình trưng bày, lính/boss đã có trong art/*.rbxm.
// node tools/map1/xuat.mjs <place vào.rbxlx> <file ra .rbxl>
// File ra còn là chữ (XML). Mở nó bằng Studio rồi lưu (Ctrl+S) thì thành nhị phân, nhỏ lại. Xem docs/ban-giao-map1.md.
import fs from 'node:fs';
const [vao, ra] = process.argv.slice(2); const s = fs.readFileSync(vao, 'latin1'), kho = s.indexOf('<SharedStrings>');
const BO = [/^Workspace\/Map1\/TrumLai$/, /^Workspace\/(Model|XemLinh|ThuNap|ThuCQ|ChayThu)$/, /^ReplicatedStorage\/GiapThu$/, /^ServerScriptService\/ChuThu$/, /^StarterPlayer\/StarterPlayerScripts\/KhachThu$/, /^ServerStorage\/[^/]+$/];
const ten = tu => { const a = s.indexOf('<string name="Name">', tu) + 20; return s.slice(a, s.indexOf('<', a)); };
const re = /<Item class="|<\/Item>/g, st = [], cat = []; let bo = null;
for (let m; (m = re.exec(s)) && m.index < kho;) {
  if (m[0] === '</Item>') { const x = st.pop(); if (x === bo) { cat.push([bo.tu, re.lastIndex, bo.duong]); bo = null; } continue; }
  const x = { tu: m.index, duong: '' }; st.push(x); if (bo || st.length > 4) continue;
  x.duong = (st.length > 1 ? st[st.length - 2].duong + '/' : '') + ten(m.index); if (BO.some(r => r.test(x.duong))) bo = x;
}
let o = '', tai = 0; for (const [a, b, d] of cat) { o += s.slice(tai, a); tai = b; console.log('bỏ', d, ((b - a) / 1024).toFixed(0) + ' KB'); } o += s.slice(tai);
// phần đi thử tắt tự sinh nhân vật; bản giao trả về như thường
o = o.replace('<bool name="CharacterAutoLoads">false</bool>', '<bool name="CharacterAutoLoads">true</bool>');
// Lược thuộc tính mặc định của khối thường: mỗi khối lưu thừa gần 3 KB, hơn bảy vạn khối thì file dựng ra vượt giới hạn chuỗi của Node (512 MB), bài thử không đọc nổi.
// Chỉ bỏ khi MỌI khối cùng lớp đều để đúng giá trị mặc định, vì file .rbxm lưu theo cột
const mat = ['Front', 'Back', 'Left', 'Right', 'Top', 'Bottom'], so0 = /^(<[XYZ]>-?0<\/[XYZ]>)+$/;
const MD = Object.fromEntries([...mat.flatMap(x => [[x + 'ParamA', /^-0\.5$/], [x + 'ParamB', /^0\.5$/], [x + 'SurfaceInput', /^0$/]]), ['AudioCanCollide', /^true$/], ['EnableFluidForces', /^true$/], ['CollisionGroupId', /^0$/], ['CustomPhysicalProperties', /^<CustomPhysics>false<\/CustomPhysics>$/], ['Locked', /^false$/], ['Massless', /^false$/], ['MaterialVariantSerialized', /^$/], ['PivotOffset', /^<X>0<\/X><Y>0<\/Y><Z>0<\/Z><R00>1<\/R00><R01>0<\/R01><R02>0<\/R02><R10>0<\/R10><R11>1<\/R11><R12>0<\/R12><R20>0<\/R20><R21>0<\/R21><R22>1<\/R22>$/], ['Reflectance', /^0$/], ['RootPriority', /^0$/], ['RotVelocity', so0], ['Velocity', so0], ['Capabilities', /^0$/], ['DefinesCapabilities', /^false$/], ['HistoryId', /^0+$/], ['SerializedOverrides', /^$/], ['SourceAssetId', /^-1$/], ['UniqueId', /./]]);
const reK = /<Item class="((?:Wedge|CornerWedge)?Part)" referent="[^"]*">\s*<Properties>([\s\S]*?)<\/Properties>/g, reT = /\s*<(\w+) name="(\w+)">([\s\S]*?)<\/\1>/g, khac = {};
for (const m of o.matchAll(reK)) { const g = khac[m[1]] ??= {}; for (const t of m[2].matchAll(reT)) if (MD[t[2]] && !g[t[2]] && !MD[t[2]].test(t[3].replace(/\s+/g, ''))) g[t[2]] = t[3].trim().slice(0, 30); }
let lop = 0; o = o.replace(reK, (x, l, p) => { lop++; return x.replace(p, () => p.replace(reT, (y, _, n) => MD[n] && !khac[l][n] ? '' : y)); }); console.log('lược', lop, 'khối, giữ lại vì có khối để khác mặc định:', JSON.stringify(khac));
fs.writeFileSync(ra, Buffer.from(o, 'latin1')); console.log(ra, (fs.statSync(ra).size / 1048576).toFixed(1) + ' MB');
