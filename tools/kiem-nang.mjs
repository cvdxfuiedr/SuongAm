// Đo độ nặng của map ngay trên bản vẽ, chưa cần mở Studio: khối trong tầm tải, tam giác trong tầm nhìn, món nào nặng nhất.
// Chạy: node tools/kiem-nang.mjs [1]    thoát mã 1 nếu quá mức. Tam giác tính ở mức chi tiết đầy đủ nên cao hơn số máy vẽ thật.
import fs from 'node:fs'; import path from 'node:path';
const so = process.argv[2] || '1', log = console.log; console.log = () => {}; const M = await import(`./tao-map${so}.mjs`); console.log = log;
const KM = JSON.parse(fs.readFileSync(path.join(import.meta.dirname, `kit-map${so}`, 'muc-luc.json'), 'utf8')), TAM = 400, HAN = { khoi: 4000, tg: 1.3e6 };
const vat = [];
for (const p of M.parts) vat.push({ x: p.p[0], z: p.p[2], n: 1, tg: p.tr === 1 ? 0 : p.cls === 'Part' ? 12 : 8, ten: '(khối)', an: p.tr === 1 });
for (const m of M.luoi) { const k = KM[m.kit || m.ten]; vat.push({ x: m.p[0], z: m.p[2], n: k ? Object.keys(k.phan).length : 1, tg: k ? Object.values(k.phan).reduce((a, e) => a + e.tri, 0) : 0, ten: m.ten }); }
const O = 50, luoi = new Map(), kh = (x, z) => Math.floor(x / O) + ',' + Math.floor(z / O);
for (const v of vat) { const k = kh(v.x, v.z), o = luoi.get(k) || luoi.set(k, { x: 0, z: 0, n: 0, tg: 0 }).get(k); o.n += v.n; o.tg += v.tg; o.x += v.x * v.n; o.z += v.z * v.n; }
const os = [...luoi.values()].map(o => ({ ...o, x: o.x / o.n, z: o.z / o.n })), diem = [];
for (let x = -1150; x <= 1150; x += O) for (let z = -1150; z <= 1150; z += O) { let n = 0, tg = 0; for (const o of os) if ((o.x - x) ** 2 + (o.z - z) ** 2 < TAM * TAM) { n += o.n; tg += o.tg; } diem.push({ x, z, n, tg }); }
const giua = k => diem.map(d => d[k]).sort((a, b) => a - b)[diem.length >> 1], nhat = k => diem.reduce((a, b) => b[k] > a[k] ? b : a), a = nhat('n'), b = nhat('tg'), k = v => Math.round(v / 1000) + 'k';
console.log(`tổng ${vat.reduce((s, v) => s + v.n, 0)} khối, ${k(vat.reduce((s, v) => s + v.tg, 0))} tam giác`);
console.log(`trong ${TAM} stud: khối nhiều nhất ${a.n} ở ${a.x},${a.z} (giữa ${giua('n')}), tam giác nhiều nhất ${k(b.tg)} ở ${b.x},${b.z} (giữa ${k(giua('tg'))})`);
const loai = {}; for (const v of vat) if ((v.x - b.x) ** 2 + (v.z - b.z) ** 2 < TAM * TAM) { const l = loai[v.ten] ??= [0, 0]; l[0]++; l[1] += v.tg; }
console.log('nặng nhất ở đó:', Object.entries(loai).sort((p, q) => q[1][1] - p[1][1]).slice(0, 14).map(([t, l]) => `${t} ${l[0]}x=${k(l[1])}`).join(', '));
const loi = [a.n > HAN.khoi && `quá ${HAN.khoi} khối`, b.tg > HAN.tg && `quá ${k(HAN.tg)} tam giác`].filter(Boolean); console.log(loi.length ? 'CHƯA ĐẠT: ' + loi.join(', ') : 'ĐẠT'); process.exitCode = loi.length ? 1 : 0;
