// Góc máy đúng tầm mắt người chơi (cao 5,5 stud trên đất) trong phố, hai bờ soi nhau. Ghi goc-pho.json, dùng với dung.mjs
import fs from 'node:fs'; import { boCuc } from './thu-vien.mjs';
const b = boCuc(), g = -b.goc * Math.PI / 180, nx = Math.sin(g), nz = Math.cos(g), lat = ([x, y, z]) => { const k = 2 * (x * nx + z * nz); return [x - k * nx, y, z - k * nz]; }, tron = p => p.map(e => +e.toFixed(1)), ra = [];
const them = (ten, k, y, a, c) => { const K = b.khu.find(e => e.ten === k), w = ([u, v], h) => [K.x + nz * u + nx * v, h, K.z - nx * u + nz * v], m = w(a, y + 5.5), n = w(c, y + (c[2] || 7)); ra.push({ ten: ten + ' (thật)', mat: tron(m), nhin: tron(n) }, { ten: ten + ' (gương)', mat: tron(lat(m)), nhin: tron(lat(n)) }); };
them('Phố Thổi Kính, phố chính', 'Phố Thổi Kính', b.cao.bo, [150, 0], [0, 0]); them('Phố Thổi Kính, ngõ', 'Phố Thổi Kính', b.cao.bo, [155, 45], [20, 45]);
them('Phố Thổi Kính, quảng trường', 'Phố Thổi Kính', b.cao.bo, [-8, -30], [10, 60, 12]); them('Đài Sao, phố', 'Đài Sao Mù', b.cao.dinh, [140, 0], [20, 0, 14]);
for (const e of ['that', 'guong']) { const c = b.cong.find(c => c.ten === 'Cổng Phố' && c.ben === e), y = b.cao.bo; ra.push({ ten: 'Cổng Phố ' + e, mat: tron([c.x + c.fx * 34, y + 5.5, c.z + c.fz * 34]), nhin: tron([c.x, y + 9, c.z]) }); }
fs.writeFileSync(new URL('./goc-pho.json', import.meta.url), '[\n' + ra.map(e => '  ' + JSON.stringify(e)).join(',\n') + '\n]\n'); console.log(ra.length, 'góc');
