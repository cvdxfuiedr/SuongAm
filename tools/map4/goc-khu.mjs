// Sinh góc máy tầm mắt cho một cặp khu: node goc-khu.mjs "<khu bờ Thật>" 'JSON [[tên, [u,v,cao mắt], [u,v,cao nhìn], gio?, troi?]]' > goc.json. Mỗi góc ra hai bờ
import fs from 'node:fs'; const b = JSON.parse(fs.readFileSync(new URL('./bo-cuc.json', import.meta.url))), k = b.khu.find(q => q.ten === process.argv[2]), a = 20 * Math.PI / 180, nx = Math.sin(a), nz = Math.cos(a);
const Y = { 'Phố Thổi Kính': 12, 'Bãi Xe Trượt Gãy': 12 }[k.ten] ?? (k.ten === 'Đài Sao Mù' ? 72 : 40), T = (u, v, h) => [k.x + nz * u + nx * v, Y + h, k.z - nx * u + nz * v];
const L = p => { const d = p[0] * nx + p[2] * nz; return [p[0] - 2 * d * nx, p[1], p[2] - 2 * d * nz].map(x => Math.round(x * 10) / 10); }, r = p => p.map(x => Math.round(x * 10) / 10), o = [];
for (const [ten, m, n, gio, troi] of JSON.parse(process.argv[3])) { const p = T(...m), q = T(...n); o.push({ ten: ten + ' that', mat: r(p), nhin: r(q), gio: gio ?? 15.2, ...(troi ? { troi } : {}) }, { ten: ten + ' guong', mat: L(p), nhin: L(q), gio: gio ?? 15.2, ...(troi ? { troi } : {}) }); }
console.log('[\n  ' + o.map(x => JSON.stringify(x)).join(',\n  ') + '\n]');
