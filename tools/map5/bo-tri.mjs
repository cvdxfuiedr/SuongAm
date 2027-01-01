// Map 5, bước 2: đặt mốc, phường, dốc, bãi, đường. Trả về bố cục toàn số (bo-cuc.json). Trục: x sang đông, z xuống nam.
export const xa = (a, b) => Math.hypot(a.x - b.x, a.z - b.z)
export const trong = (x, z, v) => { let t = false; for (let i = 0, j = v.length - 1; i < v.length; j = i++) { const [a, b] = v[i], [c, d] = v[j]; if (b > z !== d > z && x < (c - a) * (z - b) / (d - b) + a) t = !t } return t }
export const xaDoan = (x, z, [a, b], [c, d]) => { const u = c - a, v = d - b, t = Math.max(0, Math.min(1, ((x - a) * u + (z - b) * v) / (u * u + v * v || 1))); return Math.hypot(x - a - u * t, z - b - v * t) }
export const xaMep = (x, z, v) => Math.min(...v.map((p, i) => xaDoan(x, z, p, v[(i + 1) % v.length])))
export const xaHop = (x, z, h) => Math.hypot(Math.max(0, Math.abs(x - h.x) - h.w / 2), Math.max(0, Math.abs(z - h.z) - h.d / 2))
export const SAU = 24, DOC = 64, RONG = 30 // phường thấp 24, dốc dài 64, rộng 30

// bốn phường, toạ độ trong phường tính từ tâm. Cạnh bắc, nam, đông, tây đều có đoạn phẳng để đặt hai dốc cách tâm 90
const DANG = [
  { ten: 'Phường Thợ Vàng', ma: 'ThoVang', x: -860, z: -820, vien: [[-320, -230], [-240, -300], [240, -300], [320, -230], [320, 230], [240, 300], [-240, 300], [-320, 230]],
    boss: ['Người Canh Kho Vàng', 0, -40], lang: [0, -228, 'N'], trai: [[-215, 195], [215, -195], [-205, -185], [205, 190], [-150, 10], [150, -10], [0, 140]], co: [[74, 46], [52, 52], [44, 74]], so: 18, cao: 30 },
  { ten: 'Phường Vũ Nữ', ma: 'VuNu', x: 860, z: -780, vien: [[-132, -318], [132, -318], [318, -132], [318, 132], [132, 318], [-132, 318], [-318, 132], [-318, -132]],
    boss: ['Hai Chị Em Múa Đao', 0, 0], lang: [-246, 0, 'W'], trai: [[175, 180], [-175, -180], [-175, 180], [180, -175], [0, -160], [0, 165], [165, 0]], co: [[42, 42], [34, 60], [60, 34]], so: 18, cao: 34 },
  { ten: 'Phường Lăng Mộ', ma: 'LangMo', x: 840, z: 840, vien: [[-180, -310], [180, -310], [310, -180], [310, 250], [250, 310], [-250, 310], [-310, 250], [-310, -180]],
    boss: ['Kẻ Nện Huyệt', 0, 55], lang: [0, 238, 'S'], trai: [[-205, -165], [205, 205], [-205, 205], [205, -165], [0, -150], [-145, 45], [145, 45]], co: [[26, 38], [38, 26], [30, 30]], so: 30, cao: 26 },
  { ten: 'Phường Kênh Ngọc', ma: 'KenhNgoc', x: -840, z: 820, vien: [[-350, -140], [-220, -285], [220, -285], [350, -140], [350, 140], [220, 285], [-220, 285], [-350, 140]],
    boss: ['Bọ Cạp Ngọc', 25, 0], lang: [278, 0, 'E'], trai: [[-195, 175], [195, -175], [-195, -175], [195, 175], [0, -150], [0, 150], [-155, 0]], co: [[92, 28], [64, 30], [40, 40]], so: 18, cao: 28 }]

export function boTri(hong = '') {
  let h = 20270102; const rnd = () => (h = h * 48271 % 2147483647) / 2147483647, R = Math.round
  const vien = [[-1180, -1700], [-380, -1712], [420, -1700], [1160, -1690], [1690, -1170], [1712, -400], [1700, 420], [1690, 1180], [1170, 1690], [380, 1712], [-420, 1700], [-1190, 1695], [-1695, 1170], [-1712, 380], [-1700, -420], [-1690, -1190]]
  const diem = [], giu = [] // giu: chỗ đã có người, { x, z, r }
  const them = (loai, ten, x, z, o = {}) => { const d = { loai, ten, x: R(x), z: R(z), ...o }; diem.push(d); return d }
  const cam = (x, z, r) => giu.push({ x, z, r })
  // ---- khu luôn có
  const khu = [['Vua Nửa Người', 0, 0, 190, 'rất khó'], ['Vách Mộ Đá', 30, -1420, 170, 'khó'], ['Ốc Đảo Ngọc', -40, 1430, 170, 'dễ'], ['Chợ Lữ Hành', -1430, 30, 160, 'dễ'], ['Bãi Xương Khổng Lồ', 1430, 60, 170, 'vừa'], ['Chiến Trường Ma', 520, 60, 130, 'vừa'], ['Giếng Bậc', -480, 0, 120, 'vừa'], ['Hàng Cột Nghìn Bước', 0, 480, 120, 'vừa']].map(([ten, x, z, r, doKho]) => ({ ten, x, z, r, doKho }))
  const san = [['Sân Bóng Vách', 0, -830], ['Sân Gió Đông', 1440, -470], ['Sân Xương Trắng', 1440, 560], ['Sân Chân Vua', 0, 980], ['Sân Lều Cháy', -1440, 500], ['Sân Cồn Tây', -1440, -430]]
  san.forEach(([ten, x, z], i) => { if (hong === 'san' && i === 0) z = -330; them('SanBoss', ten, x, z); cam(x, z, 165) })
  // ---- vật chặn và chỗ cao thấp ngoài trời
  const chan = [{ ten: 'Tượng vua', x: 0, z: 0, r: 62 }, { ten: 'Vách đá', x: 30, z: -1555, w: 400, d: 90 }]
  const go = [{ ten: 'Bệ tượng', x: 0, z: 0, trong: 125, ngoai: 165, cao: 10 }, { ten: 'Giếng Bậc', x: -480, z: 0, trong: 22, ngoai: 104, cao: -18 }]
  cam(0, 0, 170); cam(-480, 0, 110); cam(30, -1555, 210)
  const phuong = DANG.map((g, i) => {
    const o = { ten: g.ten, ma: g.ma, x: g.x, z: g.z, cao: -SAU, noc: g.cao, vien: g.vien.map(([a, b]) => [a + g.x, b + g.z]), doc: [], nha: [] }
    for (const [hx, hz, ten] of [[0, -1, 'bắc'], [0, 1, 'nam'], [1, 0, 'đông'], [-1, 0, 'tây']]) for (const l of [-90, 90]) {
      let m = 0; while (trong(hx * (m + 1) + (hx ? 0 : l), hz * (m + 1) + (hz ? 0 : l), g.vien)) m++
      const p = k => [g.x + hx * k + (hx ? 0 : l), g.z + hz * k + (hz ? 0 : l)]
      if (hong === 'doc' && i === 1 && ten !== 'bắc') continue
      o.doc.push({ huong: ten, rong: RONG, diem: [p(m + 2), p(m - DOC)], caoDau: 0, caoCuoi: -SAU })
    }
    const [lx, lz, lh] = g.lang, v = { N: [0, 1], S: [0, -1], W: [1, 0], E: [-1, 0] }[lh]
    o.lang = { x: g.x + lx, z: g.z + lz, w: 64, d: 64, cua: [g.x + lx + v[0] * 44, g.z + lz + v[1] * 44] }
    if (hong === 'lang' && i === 2) o.lang.cua = [o.lang.x, o.lang.z]
    them('BossNho', g.boss[0], g.x + g.boss[1], g.z + g.boss[2], { ph: i, khi: 'lo' })
    g.trai.forEach(([a, b], k) => them('Trai', `${g.ten} trại ${k + 1}`, g.x + a, g.z + b, { ph: i, khi: 'lo', bac: k < 2 ? 1 : k < 5 ? 2 : 3 }))
    ;[[-130, 110, 1], [140, -120, 2]].forEach(([a, b, bac], k) => them('Trai', `${g.ten} trại nóc ${k + 1}`, g.x + a, g.z + b, { ph: i, khi: 'vui', bac }))
    // nhà: thử rải, chừa bãi đánh, dốc, chân dốc, cửa lăng và ngõ rộng 22
    const day = diem.filter(d => d.ph === i && d.khi === 'lo')
    for (let t = 0; o.nha.length < g.so && t < 9000; t++) {
      const [w, d] = g.co[R(rnd() * 99) % g.co.length], n = { x: g.x + R((rnd() * 2 - 1) * 33) * 10, z: g.z + R((rnd() * 2 - 1) * 33) * 10, w, d }
      const goc = [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(([a, b]) => [n.x + a * w / 2, n.z + b * d / 2])
      if (goc.some(([x, z]) => !trong(x, z, o.vien) || xaMep(x, z, o.vien) < 20)) continue
      if (day.some(e => xaHop(e.x, e.z, n) < (e.loai === 'Trai' ? 40 : 53))) continue
      if (o.doc.some(e => { const [p, q] = e.diem; for (let k = 0; k <= 1.5; k += 0.1) if (xaHop(p[0] + (q[0] - p[0]) * k, p[1] + (q[1] - p[1]) * k, n) < RONG / 2 + 8) return true })) continue
      if (Math.abs(n.x - o.lang.x) < (w + 64) / 2 + 22 && Math.abs(n.z - o.lang.z) < (d + 64) / 2 + 22 || xaHop(...o.lang.cua, n) < 26) continue
      if (o.nha.some(e => Math.abs(n.x - e.x) < (w + e.w) / 2 + 22 && Math.abs(n.z - e.z) < (d + e.d) / 2 + 22)) continue
      o.nha.push(n)
    }
    const vui = diem.filter(d => d.ph === i && d.khi === 'vui')
    o.nha.filter(n => vui.every(e => xaHop(e.x, e.z, n) > 48)).slice(0, 7).forEach(n => n.nho = true) // nóc còn nhô khi vùi
    // phòng ẩn: dựa lưng một căn nhà xa lăng nhất
    const n = [...o.nha].sort((a, b) => xa(b, o.lang) - xa(a, o.lang))[0], s = Math.sign(g.z - n.z) || 1
    them('PhongAn', `Hầm kín ${g.ten}`, n.x, n.z + s * (n.d / 2 + 9), { ph: i, khi: 'lo' })
    return o
  })
  const tuPhuong = (x, z) => Math.min(...phuong.map(p => trong(x, z, p.vien) ? -1 : xaMep(x, z, p.vien)))
  const duoc = (x, z, r, le = 0) => trong(x, z, vien) && xaMep(x, z, vien) > r + 25 && tuPhuong(x, z) > r + 30 && giu.every(g => Math.hypot(g.x - x, g.z - z) > g.r + r + le)
  const tim = (x, z, r, le = 0) => { for (let q = 0; q < 500; q += 10) for (let a = 0; a < 24; a++) { const X = x + Math.cos(a * Math.PI / 12) * q, Z = z + Math.sin(a * Math.PI / 12) * q; if (duoc(X, Z, r, le)) return [X, Z]; if (!q) break } throw Error(`không có chỗ gần ${x},${z}`) }
  const datGan = (loai, ten, x, z, r, o) => { const p = tim(x, z, r); cam(...p, r); return them(loai, ten, ...p, o) }
  datGan('BossNho', 'Thầy Gọi Cát', 30, -1360, 45); datGan('BossNho', 'Tướng Cờ Gãy', 540, 100, 45)
  ;[[1180, 30], [-1180, -60], [-60, 1260], [330, -560], [-330, 470], [330, 620]].forEach(([x, z], i) => datGan('BossMap', `Boss ngoài trời ${i + 1}`, x, z, 45, { ngay: i < 3 ? 1 : 2 }))
  ;[[430, 1600], [-430, -1600], [1580, 1000], [-1580, -950], [1120, -1490], [-1150, 1480]].forEach(([x, z], i) => datGan('XuatPhat', `Xuất phát ${i + 1}`, x, z, 30))
  ;[[-420, -1400], [460, -1200], [1500, 850], [480, 1380], [-500, 1250], [-1500, -800], [-300, -280]].forEach(([x, z], i) => datGan('NhaNguyen', `Miếu ${i + 1}`, x, z, 20))
  ;[[-1400, 90]].forEach(([x, z]) => datGan('LoRen', 'Lò rèn', x, z, 20)); datGan('LaiBuon', 'Lái buôn', 30, 1450, 20)
  ;[[300, -1330], [1250, 200], [700, 1330], [-760, 1330], [-1240, 150], [160, 260]].forEach(([x, z], i) => datGan('TruChuong', `Trụ chuông ${i + 1}`, x, z, 12))
  them('DongHo', 'Đồng Hồ Cát Lớn', 0, 92); them('PhongAn', 'Hầm Vách Mộ', 30, -1496); them('PhongAn', 'Hầm vai tượng', -72, -30); them('SuKien', 'Trống Cờ Vàng và Cờ Ngọc', 470, 20); cam(470, 20, 40)
  // ---- Bãi Sâu: sáu bãi trải đều, phiến đá xếp tổ ong
  const DA = 10, CACH = hong === 'da' ? 190 : 104, bai = []
  ;[[1330, -1160], [1230, 1290], [-420, 850], [-950, 300], [-1330, -1250], [470, -280]].forEach(([x, z], i) => {
    let r = 190, p; for (; !p; r -= 10) { try { p = tim(x, z, r, 48) } catch { continue } if (r > 130 && Math.hypot(p[0] - x, p[1] - z) > 130) p = null; if (p) break }
    if (hong === 'bai' && i === 0) p = [1390, -700]
    const b = { ten: `Bãi Sâu ${i + 1}`, x: R(p[0]), z: R(p[1]), r, da: [] }
    for (let j = -4; j <= 4; j++) for (let k = -4; k <= 4; k++) { const q = [b.x + (k + (j & 1) / 2) * CACH, b.z + j * CACH * Math.sqrt(3) / 2]; if (Math.hypot(q[0] - b.x, q[1] - b.z) < r) b.da.push(q.map(R)) }
    bai.push(b); cam(b.x, b.z, r + 15)
  })
  // ---- 26 trại ngoài trời, bậc theo độ xa chỗ xuất phát
  const xp = diem.filter(d => d.loai === 'XuatPhat'), nt = []
  const taiTrai = (x, z) => duoc(x, z, 34, 20) && bai.every(b => Math.hypot(b.x - x, b.z - z) > b.r + 82) && xp.every(p => Math.hypot(p.x - x, p.z - z) > 170)
  for (let g = 330, t = 0; nt.length < 26; t++) { if (t > 3000) { g -= 10; t = 0 } const p = { x: R(rnd() * 3300 - 1650), z: R(rnd() * 3300 - 1650) }; if (taiTrai(p.x, p.z) && nt.every(q => xa(p, q) > g)) nt.push(p) }
  if (hong === 'trai') { const p = phuong[0].vien[3]; nt[0] = { x: p[0] + 12, z: p[1] } }
  nt.map(p => ({ ...p, g: Math.min(...xp.map(q => xa(p, q))) })).sort((a, b) => a.g - b.g).forEach((p, i) => { them('Trai', `Trại ${i + 1}`, p.x, p.z, { bac: i < 13 ? 1 : i < 21 ? 2 : 3 }); cam(p.x, p.z, 40) })
  // ---- gờ đá: che tầm nhìn, làm mốc
  for (let t = 0, n = 0; n < 9 && t < 20000; t++) { const a = rnd() * Math.PI, l = 70 + rnd() * 50, x = rnd() * 3200 - 1600, z = rnd() * 3200 - 1600, u = [Math.cos(a) * l, Math.sin(a) * l]; if ([-1, -.5, 0, .5, 1].every(k => duoc(x + u[0] * k, z + u[1] * k, 24, 14)) && chan.every(c => !c.doan || Math.hypot(c.x - x, c.z - z) > 550)) { chan.push({ ten: `Gờ đá ${++n}`, x: R(x), z: R(z), r: 20, doan: [[R(x - u[0]), R(z - u[1])], [R(x + u[0]), R(z + u[1])]] }); for (const k of [-1, 0, 1]) cam(x + u[0] * k, z + u[1] * k, 36) } }
  // ---- chỗ nhỏ: lấp lỗ trống lớn nhất, tính cho mọi cặp phường
  const TEN = ['Giếng cạn', 'Cột gãy', 'Lều rách', 'Xe lật', 'Bia mòn', 'Cờ cắm cát', 'Đống vò', 'Tượng cụt'], noi = [], GIOI = hong === 'trong' ? 430 : 264
  const moc = lo => [...diem.filter(d => !['XuatPhat', 'SanBoss'].includes(d.loai) && (d.ph == null || (d.khi === 'lo') === lo.includes(d.ph))), ...noi]
  const o4 = []; for (let x = -1680; x <= 1680; x += 40) for (let z = -1680; z <= 1680; z += 40) if (trong(x, z, vien) && san.every(s => Math.hypot(s[1] - x, s[2] - z) > 150)) o4.push([x, z])
  for (let n = 0; n < 90; n++) {
    let t = [0]; for (const lo of CAP) { const M = moc(lo); for (const [x, z] of o4) { const g = Math.min(...M.map(m => Math.hypot(m.x - x, m.z - z))); if (g > t[0]) t = [g, x, z] } }
    if (t[0] <= GIOI) break
    let p; for (let q = 0; q < 240 && !p; q += 10) for (let a = 0; a < 16 && !p; a++) { const x = t[1] + Math.cos(a * Math.PI / 8) * q, z = t[2] + Math.sin(a * Math.PI / 8) * q, b = bai.find(b => Math.hypot(b.x - x, b.z - z) < b.r); if (b ? true : duoc(x, z, 14)) { p = [x, z, b]; if (b) { const d = b.da.reduce((u, v) => Math.hypot(u[0] - x, u[1] - z) < Math.hypot(v[0] - x, v[1] - z) ? u : v); p = [...d, b] } } }
    noi.push({ ten: TEN[noi.length % 8], x: R(p[0]), z: R(p[1]), r: 14, ...(p[2] ? { da: true } : {}) }); cam(p[0], p[1], 14)
  }
  // ---- rương: y hệt số bản phác. Ngoài trời 30 (14/14/2), phường lộ 13 (5/6/2), phường vùi 1
  const ruong = [], lap = (n, b) => Array(n).fill(b), chia = (ds, bs) => bs.forEach((bac, i) => { const d = ds[i % ds.length]; ruong.push({ x: d.x + 20, z: d.z + 12, bac, kieu: bac === 3 ? 'quy' : 'go', ...(d.ph == null ? {} : { ph: d.ph, khi: d.khi }) }) })
  const coRuong = d => ['Trai', 'BossNho', 'NhaNguyen'].includes(d.loai)
  chia(diem.filter(d => d.ph == null && coRuong(d)).sort((a, b) => (a.bac || 2) - (b.bac || 2)), [...lap(14, 1), ...lap(14, 2), 3, 3]); phuong.forEach((_, i) => { chia(diem.filter(d => d.ph === i && d.khi === 'lo' && coRuong(d)), [...lap(5, 1), ...lap(6, 2), 3, 3]); chia(diem.filter(d => d.ph === i && d.khi === 'vui'), [2]) })
  return { so: 5, ten: 'Kinh Thành Cát Vùi', canh_map: 3600, cao: { cat: 0, phuong: -SAU }, vien, khu, phuong, diem, noi, bai, chan, go, ruong, duong: [] }
}
export const CAP = [[0, 1], [0, 2], [0, 3], [1, 2], [1, 3], [2, 3]]
