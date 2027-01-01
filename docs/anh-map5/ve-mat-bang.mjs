// Vẽ mặt bằng Map 5 từ tools/map5/bo-cuc.json. Chạy: node docs/anh-map5/ve-mat-bang.mjs, rồi chụp mat-bang.svg thành mat-bang.png bằng Chrome.
import { readFileSync, writeFileSync } from 'node:fs'
const m = JSON.parse(readFileSync(new URL('../../tools/map5/bo-cuc.json', import.meta.url))), W = 1600, H = 2590, o = [], a = s => o.push(s)
const SANG = '#f4ead5', VANG = '#e8b94f', NGOC = '#48c0ad', NEN = '#1a1712'
const T = (x, y, s, z = 16, c = SANG, an = 'start', v = '#2b2114', b = 700) => a(`<text x="${x}" y="${y}" font-size="${z}" fill="${c}" text-anchor="${an}" font-weight="${b}"${v ? ` stroke="${v}" stroke-width="4" paint-order="stroke"` : ''}>${s}</text>`)
const C = (x, y, r, f, e = '') => a(`<circle cx="${x}" cy="${y}" r="${r}" fill="${f}" ${e}/>`), R = (x, y, w, h, f, e = '') => a(`<rect x="${x}" y="${y}" width="${w}" height="${h}" fill="${f}" ${e}/>`)
const ve = (X, Y, k, lo, chiTiet) => {
  const P = v => v.map(([x, z]) => `${X(x).toFixed(1)},${Y(z).toFixed(1)}`).join(' ')
  const tam = (x, y, r) => a(`<polygon points="${x},${y - r} ${x + r},${y + r * .8} ${x - r},${y + r * .8}" fill="#f07a50" stroke="#2a1a12" stroke-width="1.5"/>`), thoi = (x, y, r, f) => a(`<polygon points="${x},${y - r} ${x + r},${y} ${x},${y + r} ${x - r},${y}" fill="${f}" stroke="#fff" stroke-width="1.5"/>`)
  if (!chiTiet) {
    a(`<polygon points="${P(m.vien)}" fill="#7d6338" stroke="#0c0a07" stroke-width="7"/>`)
    for (const d of m.duong) a(`<polyline points="${P(d.diem)}" fill="none" stroke="#c9b287" stroke-width="${Math.max(3, d.rong * k)}" stroke-linejoin="round" stroke-linecap="round"/>`)
    for (const b of m.bai) { C(X(b.x), Y(b.z), b.r * k, '#47341c', 'stroke="#d9783e" stroke-width="2" stroke-dasharray="5 5"'); for (const d of b.da) C(X(d[0]), Y(d[1]), 4, '#cfc8ba') }
    for (const g of m.go) C(X(g.x), Y(g.z), g.ngoai * k, g.cao > 0 ? '#a98a54' : '#4f6b62', 'stroke="#2b2114" stroke-width="1.5"')
    for (const c of m.chan) c.doan ? a(`<polyline points="${P(c.doan)}" stroke="#3a2c1b" stroke-width="${c.r * 2 * k}" stroke-linecap="round"/>`) : c.w ? R(X(c.x - c.w / 2), Y(c.z - c.d / 2), c.w * k, c.d * k, '#3a2c1b') : C(X(c.x), Y(c.z), c.r * k, VANG, 'stroke="#2b2114" stroke-width="2"')
    for (const q of m.khu.slice(1)) C(X(q.x), Y(q.z), q.r * k, 'none', `stroke="${SANG}" stroke-width="2" stroke-dasharray="7 6"`)
  }
  m.phuong.forEach((p, i) => {
    const mo = lo.includes(i); if (chiTiet && chiTiet !== p) return
    a(`<polygon points="${P(p.vien)}" fill="${mo ? '#1f5a55' : '#b08d56'}" stroke="${mo ? NGOC : '#e0c080'}" stroke-width="3" ${mo ? '' : 'stroke-dasharray="9 6"'}/>`)
    if (mo) for (const d of p.doc) { const [u, v] = d.diem; a(`<line x1="${X(u[0])}" y1="${Y(u[1])}" x2="${X(v[0])}" y2="${Y(v[1])}" stroke="#d8c08c" stroke-width="${d.rong * k}"/>`) }
    for (const n of p.nha) if (mo || n.nho) R(X(n.x - n.w / 2), Y(n.z - n.d / 2), n.w * k, n.d * k, mo ? (n.nho && chiTiet ? '#6fa79d' : '#3d7f77') : '#6d5330', 'stroke="#10201e" stroke-width="1"')
    if (mo) { R(X(p.lang.x - 32), Y(p.lang.z - 32), 64 * k, 64 * k, '#8a5bd0', 'stroke="#fff" stroke-width="1.5"'); C(X(p.lang.cua[0]), Y(p.lang.cua[1]), Math.max(2, 8 * k), '#fff') }
  })
  for (const n of m.noi) if (!chiTiet) C(X(n.x), Y(n.z), 3.5, '#fff3d6', 'stroke="#2b2114"')
  for (const d of m.diem) { if (d.ph != null && ((d.khi === 'lo') !== lo.includes(d.ph) || chiTiet && m.phuong[d.ph] !== chiTiet) || chiTiet && d.ph == null) continue; const x = X(d.x), y = Y(d.z)
    if (chiTiet && d.loai === 'Trai') C(x, y, 34 * k, '#f07a50', 'fill-opacity=".25"'); if (chiTiet && d.loai === 'BossNho') C(x, y, 45 * k, '#e2453c', 'fill-opacity=".3"')
    if (d.loai === 'SanBoss') { C(x, y, 150 * k, '#7c2f2b', 'fill-opacity=".85" stroke="#f3b59c" stroke-width="3"'); T(x, y + 5, d.ten, 14, SANG, 'middle') }
    else if (d.loai === 'Trai') tam(x, y, chiTiet ? 9 : 7); else if (d.loai === 'BossNho') thoi(x, y, chiTiet ? 12 : 10, '#e2453c'); else if (d.loai === 'BossMap') thoi(x, y, 9, d.ngay === 1 ? '#f0a030' : '#b9682a')
    else if (d.loai === 'XuatPhat') C(x, y, 9, '#5cc96a', 'stroke="#10201e" stroke-width="2"'); else if (d.loai === 'NhaNguyen') { R(x - 2, y - 9, 4, 18, '#fff'); R(x - 7, y - 5, 14, 4, '#fff') }
    else if (d.loai === 'LoRen' || d.loai === 'LaiBuon') R(x - 6, y - 6, 12, 12, d.loai === 'LoRen' ? '#ff8a2a' : '#63a8ff', 'stroke="#fff" stroke-width="1.5"'); else if (d.loai === 'TruChuong') C(x, y, 6, '#ffe37a', 'stroke="#2b2114" stroke-width="2"')
    else if (d.loai === 'PhongAn') R(x - 4, y - 4, 8, 8, '#111', 'stroke="#ffe37a" stroke-width="2"'); else if (d.loai === 'DongHo') a(`<path d="M${x - 9} ${y - 12} h18 l-18 24 h18 z" fill="#fff" stroke="#2b2114" stroke-width="2"/>`) }
}
a(`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${W} ${H}" width="${W}" height="${H}" font-family="Segoe UI, Arial, sans-serif">`); R(0, 0, W, H, NEN)
T(40, 52, 'Map 5: Kinh Thành Cát Vùi, mặt bằng', 34); T(40, 82, '3.600 x 3.600 stud, bắc ở trên. Ví dụ ngày 1: Phường Thợ Vàng và Phường Lăng Mộ lộ, hai phường kia vùi.', 17, '#c7b894', 'start', '', 400)
const k = .44, X = x => 800 + x * k, Y = z => 860 + z * k; ve(X, Y, k, [0, 2])
m.khu.forEach((q, i) => i ? T(X(q.x), Y(q.z) + (i === 1 ? -12 : i === 2 ? 52 : q.r * k + 16), q.ten, 16, SANG, 'middle') : T(X(0), Y(-175), q.ten, 19, VANG, 'middle'))
m.phuong.forEach((p, i) => { const y = Math.min(...p.vien.map(v => v[1])); T(X(p.x), Y(y) - 12, `${p.ten}: ${[0, 2].includes(i) ? 'LỘ' : 'VÙI'}`, 18, [0, 2].includes(i) ? '#9ff0e2' : '#ffe2a8', 'middle') })
// chú thích
const ct = [[(x, y) => a(`<polygon points="${x},${y - 7} ${x + 7},${y + 6} ${x - 7},${y + 6}" fill="#f07a50"/>`), '62 trại, mỗi ngày 44'], [(x, y) => C(x, y, 8, '#e2453c'), '6 boss nhỏ, mỗi ngày 4'], [(x, y) => C(x, y, 8, '#f0a030'), 'Boss ngoài trời (nâu: ngày 2)'], [(x, y) => C(x, y, 8, '#5cc96a'), '6 chỗ xuất phát'],
  [(x, y) => R(x - 8, y - 8, 16, 16, '#8a5bd0', 'stroke="#fff"'), 'Khuôn lăng, mỗi trận mở một'], [(x, y) => C(x, y, 9, '#47341c', 'stroke="#d9783e" stroke-width="2" stroke-dasharray="4 3"'), 'Bãi Sâu, chấm xám là đá'], [(x, y) => R(x - 9, y - 4, 18, 8, '#c9b287'), 'Đường lát đá, an toàn'], [(x, y) => R(x - 9, y - 4, 18, 8, '#3a2c1b', 'stroke="#a98a54"'), 'Gờ đá, vách, không leo được'],
  [(x, y) => C(x, y, 7, '#ffe37a'), 'Trụ chuông'], [(x, y) => { R(x - 2, y - 9, 4, 18, '#fff'); R(x - 7, y - 5, 14, 4, '#fff') }, 'Miếu'], [(x, y) => { R(x - 15, y - 6, 12, 12, '#ff8a2a'); R(x + 2, y - 6, 12, 12, '#63a8ff') }, 'Lò rèn, lái buôn'], [(x, y) => R(x - 5, y - 5, 10, 10, '#111', 'stroke="#ffe37a" stroke-width="2"'), 'Phòng ẩn (người chơi không thấy)']]
ct.forEach(([f, s], i) => { const x = 60 + i % 4 * 385, y = 1668 + Math.floor(i / 4) * 34; f(x, y); T(x + 22, y + 5, s, 16, SANG, 'start', '', 400) })
T(40, 1812, 'Bốn phường khi lộ, phóng to', 26); T(40, 1838, 'Ô sáng là bảy nhà còn nhô nóc khi bị vùi. Vạch vàng là dốc. Vòng đỏ, cam là bãi đánh trống.', 16, '#c7b894', 'start', '', 400)
m.phuong.forEach((p, i) => { const K = .5, x = 210 + i * 393, y = 2050; ve(u => x + (u - p.x) * K, v => y + (v - p.z) * K, K, [i], p); T(x, 2242, p.ten, 20, '#9ff0e2', 'middle') })
const d = m.do; ['Máy đo, cả sáu cặp phường:', `Chỗ trống xa nhất: ${d.choTrong[0]} chạy. Từ chỗ xa nhất trong vòng sương 1 về sân boss: ${d.chayVeSan[0]}.`, `Từ chỗ xuất phát tới Đồng Hồ Cát Lớn: ${d.toiDongHo[0]} tới ${d.toiDongHo[1]}. Từ giữa phường chạy ra mặt cát: lâu nhất ${d.raKhoiPhuong}.`, `Trong Bãi Sâu, chỗ xa đá nhất: ${d.toiNenDa}.`].forEach((s, i) => T(40, 2310 + i * 32, s, i ? 18 : 20, i ? '#d8ccb4' : SANG, 'start', '', i ? 400 : 700))
a('</svg>'); writeFileSync(new URL('mat-bang.svg', import.meta.url), o.join('\n').replace(/height="2590"/g, 'height="2440"').replace('0 0 1600 2590', '0 0 1600 2440'))
