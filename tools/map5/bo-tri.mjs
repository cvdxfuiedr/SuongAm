// Map 5, bước 2: đặt mẫu tay (mau.mjs) lên map, xếp nhà dọc phố, rải phần còn lại. Trả về bố cục toàn số (bo-cuc.json). Trục: x sang đông, z xuống nam.
import { xa, trong, xaMep, xaDoan, xaDuong, xaVat, cach, vien as mepVat, doi, goc4, CAP } from './hinh.mjs'
import { PHUONG, KHU, CANH } from './mau.mjs'
export const SAU = 24, DOC = 64 // phường thấp 24, dốc dài 64
export function boTri(hong = '') {
  let h = 20270103; const rnd = () => (h = h * 48271 % 2147483647) / 2147483647, R = Math.round, tu = ([a, b]) => a + rnd() * (b - a)
  const vien = [[-1180, -1700], [-760, -1660], [-380, -1712], [420, -1700], [800, -1655], [1160, -1690], [1500, -1480], [1690, -1170], [1660, -760], [1712, -400], [1700, 420], [1665, 800], [1690, 1180], [1470, 1490], [1170, 1690], [780, 1650], [380, 1712], [-420, 1700], [-800, 1650], [-1190, 1695], [-1500, 1480], [-1695, 1170], [-1650, 760], [-1712, 380], [-1700, -420], [-1655, -800], [-1690, -1190], [-1480, -1500]]
  const diem = [], giu = [], chan = [], go = [], leo = []
  const them = (loai, ten, x, z, o = {}) => { const d = { loai, ten, x: R(x), z: R(z), ...o }; diem.push(d); return d }, cam = (x, z, r) => giu.push({ x, z, r })
  const san = [['Sân Bóng Vách', 0, -830], ['Sân Gió Đông', 1440, -470], ['Sân Xương Trắng', 1440, 560], ['Sân Chân Vua', 0, 980], ['Sân Lều Cháy', -1440, 500], ['Sân Cồn Tây', -1440, -430]]
  san.forEach(([ten, x, z], i) => { if (hong === 'san' && i === 0) z = -330; them('SanBoss', ten, x, z); cam(x, z, 165) })
  const datMau = (q, ten) => { for (const v of q.vat) chan.push({ ...doi(v, q.x, q.z), cho: ten }); for (const g of q.go || []) go.push({ ...doi(g, q.x, q.z), cho: ten }); for (const l of q.leo || []) leo.push({ cho: ten, rong: l.rong, diem: l.diem.map(([a, b, c]) => [a + q.x, b + q.z, c]) }) }
  // rừng tay đá và cột vải liệm quanh tượng: có khối chặn, đường tự né
  for (const [x, z] of [[-54, 60], [52, 62], [104, 40], [-22, 200], [62, 236], [-98, 236], [196, 40], [-160, 190], [-196, -150], [120, -160]]) chan.push({ t: 'cumtay', x, z, r: 10, cao: 9, cho: 'Vua Nửa Người' }); for (const [x, z] of [[58, 136], [-24, 128], [132, 96]]) chan.push({ t: 'cotvai', x, z, r: 2, cao: 26, cho: 'Vua Nửa Người' })
  go.push({ ten: 'Bệ tượng', x: 0, z: 0, trong: 262, ngoai: 318, cao: 10 }, { ten: 'Giếng Bậc', x: -480, z: 0, trong: 18, ngoai: 92, cao: -18, vuong: true })
  const khu = KHU.map(k => { datMau(k, k.ten); cam(k.x, k.z, k.r); if (k.boss) them('BossNho', k.boss[0], k.x + k.boss[1], k.z + k.boss[2]); return { ten: k.ten, x: k.x, z: k.z, r: k.r, doKho: k.doKho, motCau: k.motCau } })
  // ---- phường
  const phuong = PHUONG.map((g, i) => {
    const o = { ten: g.ten, ma: g.ma, motCau: g.motCau, lon: g.lon, x: g.x, z: g.z, cao: -SAU, vien: g.vien.map(([a, b]) => [R(a + g.x), R(b + g.z)]), doc: [], pho: g.pho.map(p => ({ ten: p.ten, rong: p.rong, diem: p.diem.map(([a, b]) => [R(a + g.x), R(b + g.z)]) })), san: g.san.map(s => doi(s, g.x, g.z)), vat: [], nho: [], leo: g.leo.map(l => ({ rong: l.rong, diem: l.diem.map(([a, b, c]) => [a + g.x, b + g.z, c]) })) }
    if (g.kenh) o.kenh = { ...g.kenh, diem: g.kenh.diem.map(([a, b]) => [a + g.x, b + g.z]) }
    for (const [huong, l, rong] of g.doc) { const [hx, hz] = { bắc: [0, -1], nam: [0, 1], đông: [1, 0], tây: [-1, 0] }[huong]; if (hong === 'doc' && i === 1 && huong !== 'bắc') continue
      let m = 380; while (!trong(hx * m + (hx ? 0 : l), hz * m + (hz ? 0 : l), g.vien)) m--; const p = k => [g.x + hx * k + (hx ? 0 : l), g.z + hz * k + (hz ? 0 : l)]; o.doc.push({ huong, rong, diem: [p(m + 4), p(m - DOC)], caoDau: 0, caoCuoi: -SAU }) }
    const [lx, lz, lh] = g.lang, v = { N: [0, 1], S: [0, -1], W: [1, 0], E: [-1, 0] }[lh]; o.lang = { t: 'lang', x: g.x + lx, z: g.z + lz, w: 64, d: 64, cao: 20, cua: [g.x + lx + v[0] * 44, g.z + lz + v[1] * 44] }; if (i === 1) { o.lang.cua = [g.x + lx, g.z + lz - 44] }
    if (hong === 'lang' && i === 2) o.lang.cua = [o.lang.x, o.lang.z]
    them('BossNho', g.boss[0], g.x + g.boss[1], g.z + g.boss[2], { ph: i, khi: 'lo' }); g.trai.forEach(([a, b], k) => them('Trai', `${g.ten} trại ${k + 1}`, g.x + a, g.z + b, { ph: i, khi: 'lo', bac: k < 2 ? 1 : k < 5 ? 2 : 3 }))
    const day = diem.filter(d => d.ph === i && d.khi === 'lo'), trongPhuong = q => mepVat(q).every(([x, z]) => trong(x, z, o.vien) && xaMep(x, z, o.vien) > 9)
    const thoang = q => day.every(e => xaVat(e.x, e.z, q) > (e.loai === 'Trai' ? 39 : 50)) && o.doc.every(e => { const [a, b] = e.diem; for (let k = 0; k <= 1.5; k += .1) if (xaVat(a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k, q) < e.rong / 2 + 8) return false; return true }) && xaVat(...o.lang.cua, q) > 26 && cach(q, o.lang) > 20
    o.vat = g.vat.map(q => doi(q, g.x, g.z))
    // nhà xếp thành dãy hai bên phố: nhà liền nhau trong một dãy, cứ ba bốn nhà chừa một ngõ 24
    const N = g.nha, day2 = []; let stt = 0
    for (const p of o.pho) { if (g.pho[o.pho.indexOf(p)].trong) continue; for (const ben of [-1, 1]) {
      let nha = [], dem = 0; const het = () => { if (nha.length === 1) o.vat.pop(); else if (nha.length) day2.push(nha); nha = []; dem = 0 }
      for (let s = 1; s < p.diem.length; s++) { const [a, b] = [p.diem[s - 1], p.diem[s]], L = Math.hypot(b[0] - a[0], b[1] - a[1]), u = [(b[0] - a[0]) / L, (b[1] - a[1]) / L], n = [-u[1] * ben, u[0] * ben], gg = Math.atan2(u[1], u[0]), cung = g.pho[o.pho.indexOf(p)].cung
        if (!cung) het()
        for (let t = cung ? (L - 40) / 2 : 0; t < L - 20;) { const thap = ++stt % 6 === 0 && nha.length > 0, w = cung ? 42 : thap ? 28 : R(tu(N.rong)), sau = thap && !cung ? 30 : N.sau, k = p.rong / 2 + 2 + sau / 2
          const q = { t: thap ? 'thap' : 'nha', mau: N.mau, x: a[0] + u[0] * (t + w / 2) + n[0] * k, z: a[1] + u[1] * (t + w / 2) + n[1] * k, w, d: sau, cao: R(tu(thap ? N.thap : N.cao)), ...(Math.abs(Math.sin(2 * gg)) > .01 ? { g: gg } : {}), mat: [R(-n[0] * 100) / 100, R(-n[1] * 100) / 100] }
          if (Math.abs(u[1]) > .99) { [q.w, q.d] = [q.d, q.w] } q.x = R(q.x * 10) / 10; q.z = R(q.z * 10) / 10
          const duoc = t + w <= L + (cung ? 99 : 0) && trongPhuong(q) && thoang(q) && o.san.every(c => Math.min(...mepVat(q).map(e => Math.hypot(e[0] - c.x, e[1] - c.z))) > c.r + 3) && o.pho.every(e => mepVat(q).every(c => xaDuong(...c, e.diem) >= e.rong / 2 + 1)) && o.vat.every(e => e.di || cach(q, e) > (nha.includes(e) && nha.at(-1) === e ? -2 : 19))
          if (duoc) { q.day = day2.length; o.vat.push(q); nha.push(q); t += cung ? L : w; if (++dem >= 4) { t += cung ? L : 24; het() } } else { het(); t += cung ? L : 8 } } }
      het() } }
    // lấp phần còn lại bằng khối nhà liền vách: dãy dài trước, ngắn sau, có khối hai dãy quay lưng; cứ bốn khối có một khối lầu hai tầng cao 32, lúc vùi còn nhô mái
    const dem = () => o.vat.filter(q => q.t === 'nha' || q.t === 'thap').length; let khoi = 0
    for (const [n, doi] of [[4, 2], [3, 2], [5, 1], [4, 1], [2, 2], [3, 1], [2, 1], [1, 1]]) for (let t = 0; t < 2500 && dem() < (n === 1 ? N.so * .9 : N.so); t++) { const x = g.x + R((rnd() * 2 - 1) * 84) * 4, z = g.z + R((rnd() * 2 - 1) * 78) * 4, lau = khoi % 4 === 1, dung = rnd() < .5, goc = g.ma === 'VuNu' ? Math.atan2(z - g.z, x - g.x) + Math.PI / 2 : 0, ds = [], c = Math.cos(goc), k = Math.sin(goc), sau = N.sau - 6
      const W = [...Array(n)].map((_, e) => n > 1 && e === n - 1 && khoi % 2 === 0 ? 28 : R(tu(N.rong))), L = W.reduce((a, b) => a + b); for (let h = 0; h < doi; h++) { let u = -L / 2; for (let e = 0; e < n; e++) { const thap = W[e] === 28 && n > 1 && e === n - 1 && h === 0, a = u + W[e] / 2, b = (h - (doi - 1) / 2) * sau, m = doi === 2 ? h * 2 - 1 : goc ? -1 : (dung ? x > g.x : z > g.z) ? -1 : 1; u += W[e]
        const q = { t: thap ? 'thap' : 'nha', mau: N.mau, x: 0, z: 0, w: W[e], d: sau, cao: thap ? R(tu(N.thap)) : lau ? 32 : 18, mat: [] }; if (lau && !thap) q.lau = true
        if (goc) { q.x = x + a * c - b * k; q.z = z + a * k + b * c; q.g = goc; q.mat = [-k * m, c * m] } else if (dung) { q.x = x + b; q.z = z + a; [q.w, q.d] = [q.d, q.w]; q.mat = [m, 0] } else { q.x = x + a; q.z = z + b; q.mat = [0, m] } q.x = R(q.x * 10) / 10; q.z = R(q.z * 10) / 10; ds.push(q) } }
      if (ds.every(q => trongPhuong(q) && thoang(q) && o.san.every(c => Math.min(...mepVat(q).map(e => Math.hypot(e[0] - c.x, e[1] - c.z))) > c.r + 3) && o.pho.every(e => mepVat(q).every(c => xaDuong(...c, e.diem) >= Math.min(e.rong / 2, 24) + 1)) && o.vat.every(e => e.di || cach(q, e) > 17))) { ds.forEach(q => q.day = 100 + khoi); o.vat.push(...ds); khoi++; if (!lau) day2.push(ds) } }
    // mái đi được: dãy từ hai nhà thường trở lên, cùng cao 18, có bậc đá ở đầu dãy
    const daiNha = day2.map(d => d.filter(q => q.t === 'nha')).filter(d => d.length && !d[0].g).sort((a, b) => b.length - a.length); let co = 0
    for (const d of daiNha) { if (co >= 3) break; let cho
      for (const q of [d[0], d.at(-1)]) for (const mat of [[1, 0], [-1, 0], [0, 1], [0, -1]]) { if (cho || q.g) continue; const doc = mat[0] ? q.w / 2 : q.d / 2, a = [q.x + mat[0] * (doc + 36), q.z + mat[1] * (doc + 36)], b = [q.x + mat[0] * (doc - 2), q.z + mat[1] * (doc - 2)], k = { doan: [a, b], r: 7 }, k2 = { doan: [a, [q.x + mat[0] * (doc + 8), q.z + mat[1] * (doc + 8)]], r: 7 }
        if (trongPhuong(k) && thoang(k) && o.vat.every(e => e.di || e === q || cach(k2, e) > 14) && o.san.every(c => xaDoan(c.x, c.z, a, b) > c.r + 8)) cho = { rong: 14, diem: [[...a.map(R), 0], [...b.map(R), 18]] } }
      if (cho) { d.forEach(q => { q.cao = 18; q.mai = true }); o.leo.push(cho); co++ } }
    o.vat.forEach(q => { q.x != null && (q.x = R(q.x * 10) / 10) })
    if (hong === 'leo') o.leo.forEach(l => l.diem[0][2] = 9)
    // vùi rồi thì chỉ còn phần cao hơn mặt cát
    for (const q of o.vat) { const c = (q.tren || 0) + q.cao - SAU; if (q.di || q.tren || c < 4) continue; if (q.t === 'thapbac') for (let t = 2; t < 7; t++) o.nho.push({ ...q, t: 'bacthap', w: 148 - t * 20, d: 148 - t * 20, cao: R((t + 1) * 72 / 7 - SAU) }); else o.nho.push({ ...q, cao: c, ...(q.mai ? { mai: false } : {}) }) }
    for (const q of o.vat) if (q.tren) o.nho.push({ ...q, tren: Math.max(0, q.tren - SAU) })
    // hai trại trên mặt cát: chỗ thoáng quanh các nóc
    const noc = []; for (const [a, b, bac] of [[-170, 120, 1], [170, -60, 2]]) { let c; for (let q = 0; q < 200 && !c; q += 10) for (let k = 0; k < 16 && !c; k++) { const x = g.x + a + Math.cos(k * Math.PI / 8) * q, z = g.z + b + Math.sin(k * Math.PI / 8) * q; if (trong(x, z, o.vien) && o.nho.every(e => xaVat(x, z, e) > 44) && noc.every(e => Math.hypot(e[0] - x, e[1] - z) > 120)) c = [x, z] } noc.push(c); them('Trai', `${g.ten} trại nóc ${noc.length}`, ...c, { ph: i, khi: 'vui', bac }) }
    const [vt, vc, va, vb] = g.vui; let c; for (let q = 0; q < 160 && !c; q += 10) for (let k = 0; k < 16 && !c; k++) { const x = g.x + va + Math.cos(k * Math.PI / 8) * q, z = g.z + vb + Math.sin(k * Math.PI / 8) * q; if (trong(x, z, o.vien) && o.nho.every(e => xaVat(x, z, e) > 10)) c = [x, z] } them('ViecCat', vt, ...c, { ph: i, khi: 'vui', viec: vc })
    // phòng ẩn: áp lưng nhà xa lăng nhất, phía không có phố
    let pa; for (const n of o.vat.filter(q => q.t === 'nha').sort((a, b) => xa(b, o.lang) - xa(a, o.lang))) { const s = n.mat, k = n.g ? n.d : Math.abs(s[0]) > .9 ? n.w : n.d, x = n.x - s[0] * (k / 2 + 9), z = n.z - s[1] * (k / 2 + 9); if (trong(x, z, o.vien) && xaMep(x, z, o.vien) > 7 && o.vat.every(e => e.di || xaVat(x, z, e) > 6)) { pa = [x, z]; break } } if (!pa) throw Error('không có chỗ phòng ẩn ' + g.ten); them('PhongAn', `Hầm kín ${g.ten}`, ...pa, { ph: i, khi: 'lo' })
    return o
  })
  const tuPhuong = (x, z) => Math.min(...phuong.map(p => trong(x, z, p.vien) ? -1 : xaMep(x, z, p.vien)))
  const duoc = (x, z, r, le = 0) => trong(x, z, vien) && xaMep(x, z, vien) > r + 25 && tuPhuong(x, z) > r + 30 && giu.every(g => Math.hypot(g.x - x, g.z - z) > g.r + r + le)
  const tim = (x, z, r, le = 0, toi = 500) => { for (let q = 0; q < toi; q += 10) for (let a = 0; a < 24; a++) { const X = x + Math.cos(a * Math.PI / 12) * q, Z = z + Math.sin(a * Math.PI / 12) * q; if (duoc(X, Z, r, le)) return [X, Z]; if (!q) break } throw Error(`không có chỗ gần ${x},${z} cỡ ${r}`) }
  // ---- mười một chỗ trên cát
  const taiBai = [], canh = CANH.map(c => { const [x, z] = tim(c.x, c.z, c.r, 12).map(R); cam(x, z, c.r); datMau({ ...c, x, z }, c.ten); taiBai.push([c.ten, x + c.trai[0], z + c.trai[1]]); return { ten: c.ten, x, z, r: c.r, viec: c.viec } })
  for (const k of KHU) if (k.trai) taiBai.push([k.ten, k.x + k.trai[0], k.z + k.trai[1]])
  for (const [, x, z] of taiBai) cam(x, z, 40)
  const datGan = (loai, ten, x, z, r, o) => { const p = tim(x, z, r); cam(...p, r); return them(loai, ten, ...p, o) }
  ;[[1180, 30], [-1180, -60], [-250, 1260], [330, -620], [-330, 420], [330, 640]].forEach(([x, z], i) => datGan('BossMap', `Boss ngoài trời ${i + 1}`, x, z, 45, { ngay: i < 3 ? 1 : 2 }))
  ;[[430, 1600], [-430, -1600], [1580, 1000], [-1580, -950], [1120, -1490], [-1150, 1480]].forEach(([x, z], i) => datGan('XuatPhat', `Xuất phát ${i + 1}`, x, z, 30))
  ;[[-420, -1400], [460, -1260], [1500, 850], [480, 1380], [-600, 1400], [-1500, -800], [-300, -280]].forEach(([x, z], i) => datGan('NhaNguyen', `Miếu ${i + 1}`, x, z, 20))
  const KL = KHU.find(k => k.loRen), KB = KHU.find(k => k.laiBuon); them('LoRen', 'Lò rèn', KL.x + KL.loRen[0], KL.z + KL.loRen[1]); them('LaiBuon', 'Lái buôn', KB.x + KB.laiBuon[0], KB.z + KB.laiBuon[1])
  ;[[300, -1330], [1250, 200], [700, 1330], [-760, 1330], [-1240, 150], [200, 260]].forEach(([x, z], i) => datGan('TruChuong', `Trụ chuông ${i + 1}`, x, z, 12))
  them('DongHo', 'Đồng Hồ Cát Lớn', 96, 172); them('PhongAn', 'Hầm Vách Mộ', 30, -1492); them('PhongAn', 'Hầm vai tượng', 48, -112); them('SuKien', 'Trống Cờ Vàng và Cờ Ngọc', 520, 50)
  // ---- Bãi Sâu
  const DA = 10, CACH = hong === 'da' ? 190 : 104, bai = []
  ;[[1330, -1230], [1230, 1290], [-420, 850], [-950, 300], [-1330, -1250], [560, -330]].forEach(([x, z], i) => {
    let p, r = 190; for (; r >= 110; r -= 10) { try { p = tim(x, z, r, 48, r > 130 ? 140 : 320); break } catch { } } if (!p) throw Error('không đặt được bãi ' + i); if (hong === 'bai' && i === 0) p = [1390, -700]
    const b = { ten: `Bãi Sâu ${i + 1}`, x: R(p[0]), z: R(p[1]), r, da: [] }; for (let j = -4; j <= 4; j++) for (let k = -4; k <= 4; k++) { const q = [b.x + (k + (j & 1) / 2) * CACH, b.z + j * CACH * Math.sqrt(3) / 2]; if (Math.hypot(q[0] - b.x, q[1] - b.z) < r) b.da.push(q.map(R)) } bai.push(b); cam(b.x, b.z, r + 15) })
  // ---- trại ngoài trời: 11 ở chỗ trên cát, 5 trong khu, 10 đứng lẻ
  const xp = diem.filter(d => d.loai === 'XuatPhat'), nt = taiBai.map(([cho, x, z]) => ({ x, z, cho }))
  for (let g = 330, t = 0; nt.length < 26; t++) { if (t > 3000) { g -= 10; t = 0 } const p = { x: R(rnd() * 3300 - 1650), z: R(rnd() * 3300 - 1650) }; if (duoc(p.x, p.z, 34, 20) && bai.every(b => xa(b, p) > b.r + 82) && xp.every(q => xa(q, p) > 170) && nt.every(q => xa(p, q) > g)) { nt.push(p); cam(p.x, p.z, 40) } }
  if (hong === 'trai') { const p = phuong[0].vien[1]; Object.assign(nt[25], { x: p[0] + 12, z: p[1] }) }
  nt.map(p => ({ ...p, g: Math.min(...xp.map(q => xa(p, q))) })).sort((a, b) => a.g - b.g).forEach((p, i) => them('Trai', p.cho ? `Trại ${p.cho}` : `Trại lẻ ${i + 1}`, p.x, p.z, { bac: i < 13 ? 1 : i < 21 ? 2 : 3, cho: p.cho }))
  // ---- gờ đá và cồn cát
  for (let t = 0, n = 0; n < 7 && t < 20000; t++) { const a = rnd() * Math.PI, l = 50 + rnd() * 50, x = rnd() * 3200 - 1600, z = rnd() * 3200 - 1600, u = [Math.cos(a) * l, Math.sin(a) * l]; if ([-1, -.5, 0, .5, 1].every(k => duoc(x + u[0] * k, z + u[1] * k, 24, 14)) && chan.every(c => c.t !== 'goda' || Math.hypot(c.doan[0][0] - x, c.doan[0][1] - z) > 500)) { chan.push({ t: 'goda', ten: `Gờ đá ${++n}`, r: 18, cao: 26, doan: [[R(x - u[0]), R(z - u[1])], [R(x + u[0]), R(z + u[1])]] }); for (const k of [-1, 0, 1]) cam(x + u[0] * k, z + u[1] * k, 36) } }
  for (let t = 0, n = 0; n < 16 && t < 40000; t++) { const a = -.5 + rnd() * .5, l = 50 + rnd() * 90, x = rnd() * 3200 - 1600, z = rnd() * 3200 - 1600, r = t < 9000 ? 110 : 80, u = [Math.cos(a) * l, Math.sin(a) * l]; if ([-1, -.5, 0, .5, 1].every(k => duoc(x + u[0] * k, z + u[1] * k, r, 0)) && go.every(c => !c.con || Math.hypot(c.doan[0][0] - x, c.doan[0][1] - z) > 330)) { n++; go.push({ con: true, trong: 0, ngoai: r, cao: R(r / 9), em: true, doan: [[R(x - u[0]), R(z - u[1])], [R(x + u[0]), R(z + u[1])]] }) } }
  // ---- chỗ nhỏ lấp lỗ trống còn lại
  const TEN = ['Giếng cạn', 'Cột gãy', 'Lều rách', 'Xe lật', 'Bia mòn', 'Cờ cắm cát', 'Đống vò', 'Tượng cụt'], noi = [], GIOI = hong === 'trong' ? 430 : 248
  const moc = lo => [...diem.filter(d => !['XuatPhat', 'SanBoss'].includes(d.loai) && (d.ph == null || (d.khi === 'lo') === lo.includes(d.ph))), ...noi, ...canh], o4 = []; for (let x = -1680; x <= 1680; x += 40) for (let z = -1680; z <= 1680; z += 40) if (trong(x, z, vien) && san.every(s => Math.hypot(s[1] - x, s[2] - z) > 150)) o4.push([x, z])
  for (let n = 0; n < 90; n++) { let t = [0]; for (const lo of CAP) { const M = moc(lo); for (const [x, z] of o4) { const g = Math.min(...M.map(m => Math.hypot(m.x - x, m.z - z))); if (g > t[0]) t = [g, x, z] } } if (t[0] <= GIOI) break
    let p; for (let q = 0; q < 240 && !p; q += 10) for (let a = 0; a < 16 && !p; a++) { const x = t[1] + Math.cos(a * Math.PI / 8) * q, z = t[2] + Math.sin(a * Math.PI / 8) * q, b = bai.find(b => Math.hypot(b.x - x, b.z - z) < b.r); if (b ? true : duoc(x, z, 14)) { p = [x, z]; if (b) p = [...b.da.reduce((u, v) => Math.hypot(u[0] - x, u[1] - z) < Math.hypot(v[0] - x, v[1] - z) ? u : v), b] } } if (!p) break
    noi.push({ ten: TEN[noi.length % 8], x: R(p[0]), z: R(p[1]), r: 14, ...(p[2] ? { da: true } : {}) }); cam(p[0], p[1], 14) }
  // ---- rương: ngoài trời 30 (14/14/2), phường lộ 13 (5/6/2), phường vùi 1
  const ruong = [], lap = (n, b) => Array(n).fill(b), vuong = (x, z, d) => (d.ph == null ? chan : d.khi === 'lo' ? [...phuong[d.ph].vat, phuong[d.ph].lang] : phuong[d.ph].nho).some(c => !c.di && xaVat(x, z, c) < 4)
  const chia = (ds, bs) => bs.forEach((bac, i) => { const d = ds[i % ds.length]; let x = d.x + 20, z = d.z + 12; for (let a = 1; a < 24 && vuong(x, z, d); a++) { x = R(d.x + Math.cos(a * .8) * (14 + a)); z = R(d.z + Math.sin(a * .8) * (14 + a)) } ruong.push({ x, z, bac, kieu: bac === 3 ? 'quy' : 'go', ...(d.ph == null ? {} : { ph: d.ph, khi: d.khi }) }) }), coR = d => ['Trai', 'BossNho', 'NhaNguyen'].includes(d.loai)
  chia(diem.filter(d => d.ph == null && coR(d)).sort((a, b) => (a.bac || 2) - (b.bac || 2)), [...lap(14, 1), ...lap(14, 2), 3, 3]); phuong.forEach((_, i) => { chia(diem.filter(d => d.ph === i && d.khi === 'lo' && coR(d)), [...lap(5, 1), ...lap(6, 2), 3, 3]); chia(diem.filter(d => d.ph === i && d.khi === 'vui' && coR(d)), [2]) })
  // ---- vật đáng nhớ thêm sau cùng, không làm nhà, trại, rương đổi chỗ. Chỗ nào vướng thì bỏ
  const rong2 = (v, r, i) => { const d = diem.filter(e => i == null ? e.ph == null : e.ph === i && e.khi === 'lo'); return d.every(e => Math.hypot(e.x - v.x, e.z - v.z) > r + (e.loai === 'Trai' ? 35 : e.loai === 'BossNho' ? 46 : 14)) && ruong.every(e => (i == null ? e.ph != null : e.ph !== i || e.khi !== 'lo') || Math.hypot(e.x - v.x, e.z - v.z) > r + 5) }
  const themVat = (i, v, r) => { const p = phuong[i], q = doi(v, p.x, p.z), t = q.doan ? { x: (q.doan[0][0] + q.doan[1][0]) / 2, z: (q.doan[0][1] + q.doan[1][1]) / 2 } : q; const ok = rong2(t, r, i) && p.vat.every(e => e.di || e.tren || xaVat(t.x, t.z, e) > r + (e.t === 'nha' || e.t === 'thap' ? 15.5 : 0)) && p.doc.every(d => xaDoan(t.x, t.z, ...d.diem) > d.rong / 2 + r + 6) && p.leo.every(l => l.diem.every((e, k) => !k || xaDoan(t.x, t.z, l.diem[k - 1], e) > l.rong / 2 + r + 6)); if (ok) p.vat.push(q); return ok }
  for (const s of [-1, 1]) for (const z of [-1324, -1288, -1252, -1216]) { const v = { t: 'tuongthu', x: 30 + s * 42, z, r: 11, cao: 16, cho: 'Hàng thú cổng đền' }; if (rong2(v, 11)) chan.push(v) }
  { const cuc = (a, r) => [R(Math.cos(a * Math.PI / 180) * r * 10) / 10, R(Math.sin(a * Math.PI / 180) * r * 10) / 10], A = [-166, -106, -74, -14, ...[...Array(11)].map((_, k) => 14 + k * 15.2)], co = []; A.forEach((a, k) => { const [x, z] = cuc(a, 99); if (themVat(1, { t: k % 2 ? 'vunu' : 'cot', x, z, r: 3.4, cao: 20 }, 3.4)) co.push(a) }); co.forEach((a, k) => { const b = co[k + 1]; if (b && b - a < 20 && !(a < -70 && b > -110 && a < -100)) phuong[1].vat.push(doi({ t: 'xacot', doan: [cuc(a, 99), cuc(b, 99)], r: 2.6, tren: 20, cao: 3.4 }, phuong[1].x, phuong[1].z)) }) }
  for (const s of [-1, 1]) { themVat(1, { t: 'chantrang', x: s * 31, z: -152, w: 10, d: 8, cao: 22 }, 6); phuong[1].nho.push({ t: 'vongtrang', x: phuong[1].x + s * 38, z: phuong[1].z - 152, r: 5, cao: 30 }) } phuong[1].vat.push(doi({ t: 'vongtrang', doan: [[-38, -152], [38, -152]], r: 4, tren: 22, cao: 42 }, phuong[1].x, phuong[1].z))
  for (const s of [-1, 1]) for (const z of [64, 166]) themVat(2, { t: 'tuongthu', x: s * 64, z, r: 9, cao: 13 }, 9)
  for (const d of [[[-92, -21], [-60, -49]], [[-34, -58], [-2, -58]], [[52, -58], [86, -58]]]) themVat(3, { t: 'thuyentang', doan: d, r: 5.5, cao: 9 }, 5)
  for (const [x, z] of [[-112, 44], [-84, 20], [-20, -24], [-62, -92], [60, -24], [100, -20]]) themVat(3, { t: 'cotben', x, z, r: 2.6, cao: 19 }, 2.6)
  // đầu cầu phải thông: bỏ căn nhà nào xây bịt đầu cầu
  for (const p of phuong) for (const c of p.vat.filter(v => v.t === 'cau')) for (const s of [-1, 1]) { const q = [-Math.sin(c.g || 0) * s, Math.cos(c.g || 0) * s], o = { doan: [[c.x, c.z], [c.x + q[0] * (c.d / 2 + 2), c.z + q[1] * (c.d / 2 + 2)]], r: 11 }, chan = e => (e.t === 'nha' || e.t === 'thap') && cach(e, o) < 4; p.vat = p.vat.filter(e => !chan(e)); p.nho = p.nho.filter(e => !chan(e)) }
  // bậc nào cắt ngang tim phố thì xoay cho chạy dọc mặt nhà, chừa phố cho người đi
  for (const p of phuong) for (const l of p.leo) { if (l.rong !== 14 || l.diem.length !== 2) continue; const [a, b] = l.diem, f = p.pho.find(f => f.diem.length === 2 && xaDuong(a[0], a[1], f.diem) < f.rong / 2 && [0, .25, .5, .75].some(t => xaDuong(a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, f.diem) < 4)); if (!f) continue
    const u = [Math.sign(b[0] - a[0]), Math.sign(b[1] - a[1])], n = [-u[1], u[0]], w = [b[0] - u[0] * 9, b[1] - u[1] * 9]; for (const s of [-1, 1]) { const d = [w[0] + n[0] * s * 34, w[1] + n[1] * s * 34], k = { doan: [d, w], r: 7 }; if (p.vat.every(e => e.di || xaVat(...d, e) > 6.5) && diem.every(e => !(e.ph === phuong.indexOf(p) && e.khi === 'lo') || xaVat(e.x, e.z, k) > 32)) { l.diem = [[...d.map(R), 0], [...w.map(R), b[2]], [b[0], b[1], b[2]]]; break } } }
  return { so: 5, ten: 'Kinh Thành Cát Vùi', canh_map: 3600, cao: { cat: 0, phuong: -SAU }, vien, khu, canh, phuong, diem, noi, bai, chan, go, leo, ruong, duong: [] }
}
