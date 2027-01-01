// Vẽ sơ đồ nhìn từ trên của Map 5. Chạy: node tools/map5/phac.mjs rồi node docs/anh-map5/ve-so-do.mjs
import { readFileSync, writeFileSync } from 'node:fs'
const M = JSON.parse(readFileSync(new URL('../../tools/map5/phac.json', import.meta.url)))
const W = 1600, H = 1400, o = [], a = s => o.push(s), SANG = '#f1e7d2', XAM = '#b3a78f', VANG = '#e2b454', NGOC = '#3fb5a3', CAT = '#8a6d43'
const T = (x, y, s, size = 16, c = SANG, an = 'start', b = false, v = '') => a(`<text x="${x}" y="${y}" font-size="${size}" fill="${c}" text-anchor="${an}"${b ? ' font-weight="700"' : ''}${v ? ` stroke="${v}" stroke-width="4" paint-order="stroke"` : ''}>${s}</text>`)
const R = (x, y, w, h, f, ex = '') => a(`<rect x="${x}" y="${y}" width="${w}" height="${h}" fill="${f}" ${ex}/>`)
const C = (x, y, r, f, ex = '') => a(`<circle cx="${x}" cy="${y}" r="${r}" fill="${f}" ${ex}/>`)
a(`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${W} ${H}" width="${W}" height="${H}" font-family="Segoe UI, Arial, sans-serif">`)
R(0, 0, W, H, '#1a1712')
T(40, 46, 'Map 5: Kinh Thành Cát Vùi, hướng A nhìn từ trên xuống', 28, SANG, 'start', true)
T(40, 74, 'Ví dụ một trận. Hai phường lộ ở ngày 1 thì ngày 2 bị vùi, hai phường kia trồi lên. Hình đồng hồ ở giữa: Đồng Hồ Cát Lớn. Hình phác, chưa phải mặt bằng.', 16, XAM)
function ban(px, ten, lo) {
  const k = 0.2, X = x => px + 360 + x * k, Y = z => 500 + z * k
  T(px + 360, 118, ten, 21, SANG, 'middle', true)
  R(X(-1800), Y(-1800), 720, 720, '#5c4a2f', `stroke="${CAT}" stroke-width="2"`)
  for (let i = 0; i < 15; i++) { const y = Y(-1700 + i * 240); a(`<path d="M${X(-1780)} ${y} q 90 -16 180 0 t 180 0 t 180 0 t 170 0" fill="none" stroke="#6b5737" stroke-width="2"/>`) }
  M.PHUONG.forEach((p, i) => {
    const mo = lo.includes(i), n = M.NUA * k, x = X(p.x) - n, y = Y(p.z) - n
    R(x, y, 2 * n, 2 * n, mo ? '#1f5a55' : '#a5834f', `stroke="${mo ? NGOC : '#c9a768'}" stroke-width="3" ${mo ? '' : 'stroke-dasharray="9 7"'}`)
    if (mo) for (let u = 1; u < 4; u++) { R(x + u * n / 2 - 2, y + 4, 4, 2 * n - 8, '#2f7a72'); R(x + 4, y + u * n / 2 - 2, 2 * n - 8, 4, '#2f7a72') }
    else for (const [u, v] of [[.3, .25], [1.6, .4], [.5, 1.65], [1.45, 1.6]]) R(x + u * n - 5, y + v * n - 5, 11, 11, '#6d5330', 'stroke="#d9bc84"')
  })
  for (const b of M.BAI) { C(X(b.x), Y(b.z), b.r * k, '#3f2f1b', 'stroke="#c8703a" stroke-width="2" stroke-dasharray="4 5"'); for (const d of b.da) C(X(d.x), Y(d.z), 2.6, '#b9b2a4') }
  for (const d of M.le) C(X(d.x), Y(d.z), 2.4, '#d9bc84')
  for (const d of M.diem) if (d.loai === 'Trai' && (d.ph < 0 || !d.noc === lo.includes(d.ph))) C(X(d.x), Y(d.z), 4.5, '#e46a4a', 'stroke="#2a1a12"')
  for (const s of M.SAN) C(X(s.x), Y(s.z), 30, 'none', 'stroke="#fff" stroke-width="2.5"')
  M.KHU.forEach((q, i) => C(X(q.x), Y(q.z), q.r * k, i ? '#7a6746' : VANG, `fill-opacity="${i ? .75 : 1}" stroke="${VANG}" stroke-width="2"`))
  M.PHUONG.forEach((p, i) => { const mo = lo.includes(i); T(X(p.x), Y(p.z) - 2, p.ten, 15, SANG, 'middle', true, mo ? '#12302d' : '#4a3819'); T(X(p.x), Y(p.z) + 17, mo ? 'LỘ' : 'VÙI', 14, mo ? '#9ff0e2' : '#ffe2a8', 'middle', true, mo ? '#12302d' : '#4a3819') })
  M.KHU.forEach((q, i) => T(X(q.x), i ? Y(q.z) + q.r * k + 15 : Y(q.z) - q.r * k - 8, q.ten, i ? 13 : 15, i ? SANG : VANG, 'middle', true, '#3a2e1c'))
  a(`<path d="M${X(0) - 10} ${Y(0) - 14} h20 l-20 28 h20 z" fill="#3a2e1c"/>`) // đồng hồ cát lớn dưới chân tượng vua
}
ban(40, 'Ngày 1', [0, 2]); ban(840, 'Ngày 2', [1, 3])
T(800, 492, '&#8594;', 44, VANG, 'middle', true); T(800, 522, 'bão', 15, VANG, 'middle', true); T(800, 540, 'đêm', 15, VANG, 'middle', true)
const y = 892
R(40, y - 14, 20, 16, '#1f5a55', `stroke="${NGOC}" stroke-width="2"`); T(68, y, 'phường lộ: vào được phố, đồ tốt', 15)
R(320, y - 14, 20, 16, '#a5834f', 'stroke="#c9a768" stroke-width="2" stroke-dasharray="5 3"'); T(348, y, 'phường vùi: chạy trên cát, mái nhà nhô lên', 15)
C(690, y - 6, 9, 'none', 'stroke="#fff" stroke-width="2.5"'); T(708, y, 'sân boss đêm', 15); C(840, y - 6, 5, '#e46a4a'); T(854, y, 'trại quái', 15)
C(945, y - 6, 8, '#7a6746', `stroke="${VANG}" stroke-width="2"`); T(962, y, 'khu không bao giờ đổi', 15); C(1150, y - 6, 3, '#d9bc84'); T(1162, y, 'chỗ nhỏ', 15); C(1245, y - 6, 9, '#3f2f1b', 'stroke="#c8703a" stroke-width="2" stroke-dasharray="4 3"'); T(1262, y, 'Bãi Sâu có Sâu Cát, chấm xám là phiến đá', 15)
// --- B, C
const khung = (x, t, d) => { R(x, 925, 750, 440, '#241f18', 'stroke="#4b4030"'); T(x + 22, 960, t, 20, SANG, 'start', true); d.forEach((s, i) => T(x + 22, 1320 + i * 23, s, 15, '#d8ccb4')) }
khung(40, 'Hướng B: Dòng Sông Chết', ['Lòng sông khô cắt ngang map, kinh thành trải dọc hai bờ. Cồn cát lấn từ tây sang đông.', 'Dễ hiểu nhất, nhưng trận nào cũng đi cùng một chiều.'])
R(270, 980, 290, 290, '#5c4a2f', `stroke="${CAT}" stroke-width="2"`)
a('<path d="M270 1190 C 340 1180 350 1090 420 1110 S 500 1060 560 1040" fill="none" stroke="#8fa39a" stroke-width="26"/>')
for (const [x, yy, mo] of [[285, 1100, 0], [300, 1215, 0], [380, 1020, 0], [375, 1160, 0], [455, 1000, 1], [460, 1140, 1], [500, 1075, 1]]) R(x, yy, 52, 46, mo ? '#1f5a55' : '#a5834f', `stroke="${mo ? NGOC : '#c9a768'}" stroke-width="2"`)
T(120, 1115, 'cồn cát', 16, VANG, 'start', true); a(`<line x1="120" y1="1130" x2="245" y2="1130" stroke="${VANG}" stroke-width="5"/><polygon points="245,1120 262,1130 245,1140" fill="${VANG}"/>`)
khung(810, 'Hướng C: Kinh Thành Liền Khối', ['Một thành phố lớn ở giữa, sáu phường sát nhau, mỗi ngày ba phường lộ.', 'Không lo trống, nhưng nặng nhất và dễ giống Map 1 công thành.'])
R(1040, 980, 290, 290, '#5c4a2f', `stroke="${CAT}" stroke-width="2"`)
for (let i = 0; i < 6; i++) { const mo = i % 2 === 0; R(1085 + (i % 3) * 68, 1050 + (i > 2 ? 78 : 0), 64, 74, mo ? '#1f5a55' : '#a5834f', `stroke="${mo ? NGOC : '#c9a768'}" stroke-width="2"`) }
a('</svg>'); writeFileSync(new URL('so-do.svg', import.meta.url), o.join('\n'))
