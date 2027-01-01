// Mặt bằng Map 5: node tools/map5/mat-bang.mjs [--hong=san|doc|lang|trai|trong|da|bai|duong|dungdoc|chan|noc|leo|mai|giong|rong]
// Sinh bo-cuc.json, mat-bang.luau (cho can-bang.mjs). Còn lỗi thì mã thoát 1. --hong cố tình làm hỏng để thử máy kiểm, không ghi gì.
import fs from 'node:fs'; import path from 'node:path'
import { boTri } from './bo-tri.mjs'; import { trong, xaMep, xaVat } from './hinh.mjs'; import { kiem } from './kiem.mjs'
const DAY = import.meta.dirname, hong = (process.argv.find(a => a.startsWith('--hong=')) || '').slice(7), m = boTri(hong)
// ---- đường lát: nối từng chỗ vào mạng gần nhất bằng đường rẻ nhất trên lưới 20, tránh phường, Bãi Sâu, vật chặn, lòng sân, bãi trại
const O = 20, S = 172, at = i => i * O - 1710, o = v => Math.round((v + 1710) / O), gia = new Float32Array(S * S)
for (let i = 0; i < S; i++) for (let j = 0; j < S; j++) { const x = at(i), z = at(j); let g = 1
  if (!trong(x, z, m.vien) || xaMep(x, z, m.vien) < 30) g = 0
  for (const p of m.phuong) if (trong(x, z, p.vien) || xaMep(x, z, p.vien) < 26) g = 0
  for (const c of m.go) if (c.cao < 0 && c.ten !== 'Giếng Bậc' && xaVat(x, z, c.doan ? { doan: c.doan, r: c.ngoai } : { x: c.x, z: c.z, w: c.ngoai * 2, d: c.ngoai * 2 }) < 14) g = 0
  for (const b of m.bai) if (Math.hypot(b.x - x, b.z - z) < b.r + 28) g = 0
  for (const c of m.chan) if (!c.di && !c.tren && xaVat(x, z, c) < (c.r < 9 ? 13 : 20)) g = 0
  for (const l of m.leo) for (let k = 1; k < l.diem.length; k++) if (xaVat(x, z, { doan: [l.diem[k - 1], l.diem[k]], r: l.rong / 2 }) < 10) g = 0
  if (g) for (const d of m.diem) { const k = Math.hypot(d.x - x, d.z - z); if (d.loai === 'SanBoss' && k < 150) g = 5; if (d.loai === 'Trai' && d.ph == null && k < 44) g = 6 }
  gia[i * S + j] = g }
const mang = new Set(), B = [[1, 0], [-1, 0], [0, 1], [0, -1], [1, 1], [1, -1], [-1, 1], [-1, -1]]
const noiVao = (ten, x, z, rong, dich) => { const D = new Map(), cha = new Map(), q = [[]]; let s = o(x) * S + o(z); if (!gia[s]) { let t = 1e9, k = s; for (let u = 0; u < S * S; u++) if (gia[u]) { const d = Math.hypot(at(Math.floor(u / S)) - x, at(u % S) - z); if (d < t) { t = d; k = u } } s = k }
  D.set(s, 0); q[0].push(s); for (let b = 0; b < q.length; b++) for (const u of q[b] || []) { if (D.get(u) !== b) continue; if (dich ? u === dich : mang.has(u)) { const d = []; for (let v = u; v != null; v = cha.get(v)) { d.push([at(Math.floor(v / S)), at(v % S)]); mang.add(v) } const g = d.filter((p, i) => !i || i === d.length - 1 || (d[i + 1][0] - p[0]) * (p[1] - d[i - 1][1]) !== (d[i + 1][1] - p[1]) * (p[0] - d[i - 1][0])); if (d.length > 1) m.duong.push({ ten, rong, diem: g }); return s }
    const i = Math.floor(u / S), j = u % S; for (const [a, e] of B) { const v = (i + a) * S + j + e; if (i + a < 0 || j + e < 0 || i + a >= S || j + e >= S || !gia[v]) continue; if (a && e && (!gia[(i + a) * S + j] || !gia[i * S + j + e])) continue; const c = b + Math.round((a && e ? 14 : 10) * gia[v] * (mang.has(v) ? .6 : 1)); if (c < (D.get(v) ?? 1e9)) { D.set(v, c); cha.set(v, u); (q[c] ??= []).push(v) } } }
  mang.add(s); return s }
const nut = new Map(); { const k = m.khu, ne = (a, b, t) => { const q = k[b]; const s = o(q.x + (b ? 0 : 100)) * S + o(q.z); let d = s; if (!gia[s]) { let g = 1e9; for (let u = 0; u < S * S; u++) if (gia[u]) { const e = Math.hypot(at(Math.floor(u / S)) - q.x, at(u % S) - q.z); if (e < g) { g = e; d = u } } } noiVao(t, k[a].x, k[a].z, 24, d) }
  ne(7, 0, 'Đường Rước Vua'); ne(6, 0, 'Đường Giếng'); ne(5, 0, 'Đường Chiến Trường'); ne(1, 0, 'Đường Vách Mộ'); ne(2, 7, 'Đường Ốc Đảo'); ne(3, 6, 'Đường Chợ'); ne(4, 5, 'Đường Xương') }
for (const p of m.phuong) for (const h of ['bắc', 'nam', 'đông', 'tây']) { const d = p.doc.filter(e => e.huong === h); if (!d.length) continue; const q = d[0].diem[0], r = d.at(-1).diem[0], x = (q[0] + r[0]) / 2, z = (q[1] + r[1]) / 2, l = 30 / Math.hypot(x - p.x, z - p.z); noiVao(`Lối ${h} ${p.ten}`, x + (x - p.x) * l, z + (z - p.z) * l, 18) }
for (const d of m.diem) if (['SanBoss', 'XuatPhat', 'LoRen', 'LaiBuon'].includes(d.loai)) noiVao(`Lối ${d.ten}`, d.x, d.z, 18)
for (const c of m.canh) noiVao(`Lối ${c.ten}`, c.x, c.z + c.r * .5, 12)
if (hong === 'duong') m.duong.splice(m.duong.findIndex(d => d.ten === 'Đường Chợ'), 1)
if (hong === 'noc') { const t = m.diem.find(d => d.khi === 'vui'); m.phuong[0].nho.push({ t: 'thap', x: t.x, z: t.z, w: 30, d: 30, cao: 12 }) }
if (hong === 'giong') m.phuong[1].doc = m.phuong[0].doc.map(d => ({ ...d, diem: d.diem.map(([x, z]) => [x - m.phuong[0].x + m.phuong[1].x, z - m.phuong[0].z + m.phuong[1].z]) }))
if (hong === 'rong') m.chan = m.chan.filter(c => c.cho !== 'Chợ Lữ Hành')
if (hong === 'mai') m.phuong[2].leo.splice(1)
if (hong === 'dungdoc') m.phuong[3].doc[0].diem[1] = m.phuong[3].doc[0].diem[0].map((v, i) => v + (i ? 20 : 0))
if (hong === 'chan') m.chan.push({ ten: 'x', x: 96, z: 172, r: 34, cao: 9 })
const { loi, so } = kiem(m)
if (!hong) { m.do = so; fs.writeFileSync(path.join(DAY, 'bo-cuc.json'), '{\n' + Object.entries(m).map(([k, v]) => `${JSON.stringify(k)}: ` + (Array.isArray(v) && !Array.isArray(v[0]) ? '[\n' + v.map(e => '  ' + JSON.stringify(e)).join(',\n') + '\n]' : JSON.stringify(v))).join(',\n') + '\n}\n')
  const lua = e => '{ ' + Object.entries(e).filter(([, v]) => v !== undefined).map(([k, v]) => `${k} = ${JSON.stringify(v)}`).join(', ') + ' }', ph = d => ({ ph: d.ph ?? -1, noc: d.khi === 'vui' || undefined })
  const D = m.diem.filter(d => ['Trai', 'BossNho', 'BossMap', 'NhaNguyen'].includes(d.loai)).map((d, i) => ({ id: 'P' + i, loai: d.loai, x: d.x, z: d.z, bac: d.bac, ngay: d.ngay, ...ph(d) }))
  fs.writeFileSync(path.join(DAY, 'mat-bang.luau'), `-- tự sinh từ mat-bang.mjs, đừng sửa tay\nreturn { diem = {\n${D.map(d => '\t' + lua(d)).join(',\n')} },\nruong = {\n${m.ruong.map(r => '\t' + lua({ x: r.x, z: r.z, bac: r.bac, kieu: r.kieu, ...ph(r) })).join(',\n')} },\nxuatPhat = { ${m.diem.filter(d => d.loai === 'XuatPhat').map(d => `{ x = ${d.x}, z = ${d.z} }`).join(', ')} } }\n`) }
console.log(JSON.stringify(so, null, 1)); for (const s of loi.slice(0, 25)) console.log('LỖI', s); console.log(loi.length ? `${loi.length} lỗi` : 'ĐẠT'); process.exit(loi.length ? 1 : 0)
