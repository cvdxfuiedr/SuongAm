// Map 5, bước 1: điểm PHÁC (chưa phải mặt bằng) để thử cân bằng, đo khoảng trống và vẽ sơ đồ.
// node tools/map5/phac.mjs      -> phac.json, phac.luau, in số đo
import { writeFileSync } from 'node:fs'
let h = 20270101; const rnd = () => (h = h * 48271 % 2147483647) / 2147483647
const xa = (a, b) => Math.hypot(a.x - b.x, a.z - b.z)
export const PHUONG = [{ ten: 'Phường Thợ Vàng', x: -860, z: -820 }, { ten: 'Phường Vũ Nữ', x: 860, z: -780 }, { ten: 'Phường Lăng Mộ', x: 840, z: 840 }, { ten: 'Phường Kênh Ngọc', x: -840, z: 820 }]
export const NUA = 320 // nửa cạnh một phường
export const KHU = [
  { ten: 'Vua Nửa Người', x: 0, z: 0, r: 190 }, { ten: 'Vách Mộ Đá', x: 30, z: -1420, r: 170 }, { ten: 'Ốc Đảo Ngọc', x: -40, z: 1430, r: 170 },
  { ten: 'Chợ Lữ Hành', x: -1430, z: 30, r: 160 }, { ten: 'Bãi Xương Khổng Lồ', x: 1430, z: 60, r: 170 },
  { ten: 'Chiến Trường Ma', x: 500, z: 60, r: 130 }, { ten: 'Giếng Bậc', x: -470, z: 0, r: 120 }, { ten: 'Hàng Cột Nghìn Bước', x: 0, z: 500, r: 120 }]
export const SAN = [{ x: 0, z: -830 }, { x: 1440, z: -470 }, { x: 1440, z: 560 }, { x: 0, z: 980 }, { x: -1440, z: 500 }, { x: -1440, z: -430 }]
const trongPhuong = (p, le) => PHUONG.findIndex(q => Math.abs(p.x - q.x) < NUA + le && Math.abs(p.z - q.z) < NUA + le)
const trai = []
const ok = (p, gian) => SAN.every(s => xa(s, p) > 200) && trai.every(t => xa(t, p) > (t.ph === p.ph ? gian : 150))
function rai(n, lam, gian, them) { for (let i = 0, g = gian, dem = 0; i < n;) { const p = { ...lam(), ...them }; if (ok(p, g)) { trai.push(p); i++; dem = 0 } else if (++dem > 800) { g -= 10; dem = 0 } } }
// 26 trại ngoài trời: luôn có. Mỗi phường 7 trại (chỉ khi lộ) và 2 trại trên mặt cát (chỉ khi vùi)
rai(26, () => { let p; do p = { x: rnd() * 3200 - 1600, z: rnd() * 3200 - 1600 }; while (trongPhuong(p, 60) >= 0 || Math.hypot(p.x, p.z) < 150); return p }, 300, { ph: -1, loai: 'Trai' })
PHUONG.forEach((q, i) => rai(7, () => ({ x: q.x + (rnd() * 2 - 1) * 285, z: q.z + (rnd() * 2 - 1) * 285 }), 175, { ph: i, loai: 'Trai' }))
const noc = []; PHUONG.forEach((q, i) => noc.push({ x: q.x - 130, z: q.z + 110, ph: i, noc: true, loai: 'Trai' }, { x: q.x + 140, z: q.z - 120, ph: i, noc: true, loai: 'Trai' }))
const nho = [...PHUONG.map((q, i) => ({ x: q.x, z: q.z, ph: i, loai: 'BossNho' })), { x: 30, z: -1340, ph: -1, loai: 'BossNho' }, { x: 560, z: 120, ph: -1, loai: 'BossNho' }]
const ngoai = [[1180, 30], [-1180, -60], [-60, 1250], [330, -560], [-330, 470], [330, 620]].map(([x, z], i) => ({ x, z, ph: -1, loai: 'BossMap', ngay: i < 3 ? 1 : 2 }))
const nguyen = [[-400, -1450], [420, -1180], [1560, 1100], [450, 1380], [-500, 1250], [-1580, -900], [-300, -260]].map(([x, z]) => ({ x, z, ph: -1, loai: 'NhaNguyen' }))
const nha = trai.filter(t => t.ph < 0)
const diem = [...trai, ...noc, ...nho, ...ngoai, ...nguyen].map((d, i) => ({ ...d, x: Math.round(d.x), z: Math.round(d.z), id: 'P' + i }))
// bậc trại: ngoài trời 15 / 8 / 3, phường 2 / 3 / 2, mặt cát 1 / 1. Bậc 3 có đội trưởng
const dem = {}; for (const d of diem) if (d.loai === 'Trai') { const k = d.ph + (d.noc ? 'n' : ''), i = dem[k] = (dem[k] ?? -1) + 1; d.bac = d.noc ? [1, 2][i] : d.ph < 0 ? (i < 15 ? 1 : i < 23 ? 2 : 3) : (i < 2 ? 1 : i < 5 ? 2 : 3) }
// rương: ngoài trời 30 (20 / 8 / 2), mỗi phường 13 (5 / 6 / 2), mặt cát mỗi phường 1 (bậc 2)
const ruong = [], dat = (d, bac, kieu) => ruong.push({ x: d.x + 20, z: d.z + 12, bac, kieu, ph: d.ph, noc: !!d.noc })
const chia = (ds, bacs) => bacs.forEach((b, i) => dat(ds[i % ds.length], b, b === 3 ? 'quy' : 'go'))
const lap = (n, b) => Array(n).fill(b)
chia(diem.filter(d => d.ph < 0 && d.loai !== 'BossMap'), [...lap(20, 1), ...lap(8, 2), 3, 3])
PHUONG.forEach((_, i) => { chia(diem.filter(d => d.ph === i && !d.noc), [...lap(5, 1), ...lap(6, 2), 3, 3]); chia(diem.filter(d => d.ph === i && d.noc), [2]) })
// chỗ nhỏ (giếng, cột gãy, lều): đặt vào đúng lỗ trống lớn nhất, tới khi đâu cũng cách chỗ đáng ghé không quá 12 giây chạy
const cap = [[0, 1], [0, 2], [0, 3], [1, 2], [1, 3], [2, 3]], luoi = []
for (let x = -1650; x <= 1650; x += 50) for (let z = -1650; z <= 1650; z += 50) if (SAN.every(s => xa(s, { x, z }) > 175)) luoi.push({ x, z }) // lòng sân boss cố ý để trống
const conCo = lo => [...diem.filter(d => d.ph < 0 || d.noc !== true === lo.includes(d.ph)), ...KHU, ...le]
const giay = (co, p) => Math.min(...co.map(c => xa(c, p))) * 1.1 / 28, le = []
for (;;) {
  let xn = [0]; for (const lo of cap) { const co = conCo(lo); for (const p of luoi) { const g = giay(co, p); if (g > xn[0]) xn = [g, p] } }
  if (xn[0] <= 12) break
  const q = xn[1]; le.push({ x: Math.max(-1560, Math.min(1560, q.x)), z: Math.max(-1560, Math.min(1560, q.z)) })
}
writeFileSync(new URL('phac.json', import.meta.url), JSON.stringify({ PHUONG, NUA, KHU, SAN, diem, ruong, le }))
const lua = o => '{ ' + Object.entries(o).map(([k, v]) => `${k} = ${JSON.stringify(v)}`).join(', ') + ' }'
writeFileSync(new URL('phac.luau', import.meta.url), `-- tự sinh từ phac.mjs, đừng sửa tay\nreturn { diem = {\n${diem.map(d => '\t' + lua(d)).join(',\n')} },\nruong = {\n${ruong.map(d => '\t' + lua(d)).join(',\n')} } }\n`)
// ===== đo =====
const tb = []
for (const lo of cap) {
  const co = conCo(lo), ds = luoi.map(p => giay(co, p))
  ds.sort((a, b) => a - b); tb.push([ds[ds.length >> 1], ds[Math.floor(ds.length * .9)], ds.at(-1)].map(v => +v.toFixed(1)))
}
console.log('giây chạy tới chỗ đáng ghé gần nhất [giữa, 90%, xa nhất] theo 6 cặp phường lộ:', JSON.stringify(tb))
let g = 9e9; SAN.forEach((a, i) => SAN.forEach((b, j) => { if (i < j) g = Math.min(g, xa(a, b)) })); console.log('hai sân gần nhau nhất', Math.round(g))
console.log('sân tới mép phường gần nhất', Math.round(Math.min(...SAN.flatMap(s => PHUONG.map(q => Math.hypot(Math.max(0, Math.abs(s.x - q.x) - NUA), Math.max(0, Math.abs(s.z - q.z) - NUA)))))), '| sân tới mép khu', Math.round(Math.min(...SAN.flatMap(s => KHU.map(k => xa(s, k) - k.r)))))
console.log('chỗ nhỏ phải thêm', le.length); console.log('mỗi ngày: trại', 26 + 14 + 4, 'rương', 30 + 26 + 2, 'boss nhỏ', 2 + 2, '| cả map: trại', diem.filter(d => d.loai === 'Trai').length, 'rương', ruong.length, 'boss nhỏ', nho.length)
