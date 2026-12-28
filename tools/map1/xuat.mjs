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
fs.writeFileSync(ra, Buffer.from(o, 'latin1')); console.log(ra, (fs.statSync(ra).size / 1048576).toFixed(1) + ' MB');
