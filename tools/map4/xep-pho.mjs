// Xếp phố ngoài Studio:  node tools/map4/xep-pho.mjs   ghi pho.json và tmp/map4/pho.svg (năm khu, nhìn từ trên)
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process'; import { boCuc } from './thu-vien.mjs';
const D = import.meta.dirname, doc = f => fs.readFileSync(path.join(D, f), 'utf8'), bc = boCuc(); delete bc.pho;
const bang = v => v === null || v === undefined ? 'nil' : Array.isArray(v) ? '{' + v.map(bang).join(',') + '}' : typeof v === 'object' ? '{' + Object.entries(v).map(([k, e]) => `[${JSON.stringify(k)}]=${bang(e)}`).join(',') + '}' : JSON.stringify(v);
fs.mkdirSync('tmp/map4', { recursive: true }); fs.writeFileSync('tmp/map4/xep.luau', `local BC = ${bang(bc)}\n${doc('cao.luau')}\n${doc('xep-pho.luau')}`);
const ra = execFileSync('D:/tools/luau/luau.exe', ['tmp/map4/xep.luau'], { encoding: 'utf8', maxBuffer: 1e8 }), p = JSON.parse(ra); fs.writeFileSync(path.join(D, 'pho.json'), ra.replace(/\r\n/g, '\n'));
for (const k of p.khu) console.log(k.khu, 'nhà', k.n - k.lo - k.ga, 'lò', k.lo, 'ga', k.ga);
const g = -bc.goc * Math.PI / 180, nx = Math.sin(g), nz = Math.cos(g), BK = { SanBoss: 150, BossNho: 46, Trai: 30, CongGuong: 5, LoRen: 16 }; let o = '', i = 0;
for (const k of p.khu) { const K = bc.khu.find(e => e.ten === k.khu), X = i % 3 * 500 + 250, Y = Math.floor(i / 3) * 500 + 250; i++; const gan = d => Math.hypot(d.x - K.x, d.z - K.z) < 260;
  o += `<svg x="${X - 245}" y="${Y - 245}" width="490" height="490" viewBox="-245 -245 490 490"><rect x="-245" y="-245" width="490" height="490" fill="#dfe3e8"/>`; for (const d of bc.duong) o += `<polyline points="${d.diem.map(q => (q[0] - K.x) + ',' + (q[1] - K.z)).join(' ')}" fill="none" stroke="${d.cau ? '#c70' : d.doc ? '#965' : '#a99'}" stroke-width="${d.rong}"/>`;
  for (const d of bc.diem.filter(gan)) o += `<circle cx="${d.x - K.x}" cy="${d.z - K.z}" r="${BK[d.loai] || 20}" fill="#c33" fill-opacity=".35"/>`; for (const c of bc.cong.filter(gan)) o += `<circle cx="${c.x + c.fx * 27 - K.x}" cy="${c.z + c.fz * 27 - K.z}" r="25" fill="#b5e" fill-opacity=".4"/>`;
  for (const d of [...bc.noi, ...bc.diemThem].filter(gan)) o += `<circle cx="${d.x - K.x}" cy="${d.z - K.z}" r="7" fill="#28c"/>`;
  for (const n of p.nha.filter(n => n.khu === k.khu)) o += `<g transform="translate(${n.x - K.x} ${n.z - K.z}) rotate(${-n.g * 180 / Math.PI})"><rect x="${-n.r / 2}" y="${-n.d / 2}" width="${n.r}" height="${n.d}" fill="${{ nha: '#456', lo: '#d62', ga: '#263' }[n.loai]}" stroke="#fff" stroke-width=".8"/><path d="M-4 ${-n.d / 2 + 5}h8" stroke="#fd8" stroke-width="3"/></g>`;
  o += `<text x="-235" y="-222" font-size="18">${k.khu}: ${k.n}</text></svg>`; }
fs.writeFileSync('tmp/map4/pho.svg', `<svg xmlns="http://www.w3.org/2000/svg" width="1500" height="1000">${o}</svg>`);
