// Máy kiểm mặt bằng Map 5: dựng lưới 10 stud từ bố cục, mỗi cặp phường lộ một lưới. Không dùng lại phép tính nào của bo-tri ngoài hình học cơ bản.
import { xa, trong, xaDoan, xaMep, xaVat, cach, vien as mepVat, dat, CAP } from './hinh.mjs'
const O = 10, S = 344, at = i => i * O - 1715, o = v => Math.max(0, Math.min(S - 1, Math.round((v + 1715) / O))), id = (x, z) => o(x) * S + o(z), CHAY = 28, DI = 18
export const coMat = (d, lo) => d.ph == null || (d.khi === 'lo') === lo.includes(d.ph)
export function luoi(m, lo) { // độ cao, NaN = bị chặn hoặc ngoài map
  const H = new Float32Array(S * S).fill(NaN); for (let i = 0; i < S; i++) for (let j = 0; j < S; j++) if (trong(at(i), at(j), m.vien)) H[i * S + j] = dat(m, at(i), at(j), lo)
  const che = v => { if (v.di || v.tren) return; const P = mepVat(v), r = v.r || 0, xs = P.map(p => p[0]), zs = P.map(p => p[1]); for (let i = o(Math.min(...xs) - r - O); i <= o(Math.max(...xs) + r + O); i++) for (let j = o(Math.min(...zs) - r - O); j <= o(Math.max(...zs) + r + O); j++) if (xaVat(at(i), at(j), v) <= (v.r && v.r < 8 ? 2 : 0)) H[i * S + j] = NaN }
  const bac = (l, nen) => { for (let i = 1; i < l.diem.length; i++) { const [a, b] = [l.diem[i - 1], l.diem[i]], n = Math.ceil(Math.hypot(b[0] - a[0], b[1] - a[1]) / 5); for (let k = 0; k <= n; k++) { const t = k / n, c = a[2] + (b[2] - a[2]) * t; if (c > 6) che({ x: a[0] + (b[0] - a[0]) * t, z: a[1] + (b[1] - a[1]) * t, r: Math.max(l.rong / 2, 8) }) } } }
  m.chan.forEach(che); m.leo.forEach(bac); m.phuong.forEach((p, n) => { if (lo.includes(n)) { p.vat.forEach(che); che(p.lang); p.leo.forEach(bac) } else p.nho.forEach(che) })
  return H
}
export function loang(H, nguon) { // xô theo quãng đường, đi được hai chiều
  const D = new Float64Array(S * S).fill(Infinity), q = [[]]; for (const u of nguon) if (H[u] === H[u]) { D[u] = 0; q[0].push(u) }
  const B = [[1, 0], [-1, 0], [0, 1], [0, -1], [1, 1], [1, -1], [-1, 1], [-1, -1]]
  for (let b = 0; b < q.length; b++) for (const u of q[b] || []) { if (D[u] !== b) continue; const i = Math.floor(u / S), j = u % S
    for (const [a, e] of B) { if (i + a < 0 || j + e < 0 || i + a >= S || j + e >= S) continue; const v = (i + a) * S + j + e, l = a && e ? 14 : 10; if (!(Math.abs(H[v] - H[u]) <= l * .55)) continue; if (a && e && !(Math.abs(H[(i + a) * S + j] - H[u]) <= 6 && Math.abs(H[i * S + j + e] - H[u]) <= 6)) continue; if (b + l < D[v]) { D[v] = b + l; (q[b + l] ??= []).push(v) } } }
  return D
}
const gan = (H, d, r = 12) => { const k = []; for (let a = -r; a <= r; a += O) for (let b = -r; b <= r; b += O) { const u = id(d.x + a, d.z + b); if (H[u] === H[u]) k.push(u) } return k }
export function kiem(m) {
  const loi = [], so = {}, L = s => loi.push(s), loc = t => m.diem.filter(d => d.loai === t), san = loc('SanBoss'), g1 = v => Math.round(v * 10) / 10
  if (m.vien.some(p => Math.max(...p.map(Math.abs)) > 1717)) L('viền quá 1.717')
  for (const [t, n] of [['SanBoss', 6], ['BossNho', 6], ['BossMap', 6], ['XuatPhat', 6], ['Trai', 62], ['NhaNguyen', 7], ['TruChuong', 6], ['LoRen', 1], ['LaiBuon', 1], ['DongHo', 1], ['PhongAn', 6], ['ViecCat', 4]]) if (loc(t).length !== n) L(`${t}: có ${loc(t).length}, cần ${n}`)
  if (m.khu.length + m.phuong.length !== 12) L('cần 12 khu')
  // không sơ sài: khu và chỗ trên cát phải có hình bên trong, có việc; bốn phường phải khác nhau thật
  for (const k of m.khu) if (m.chan.filter(c => c.cho === k.ten).length < 4) L(`${k.ten}: bên trong còn trống`)
  if (m.canh.length < 8 || m.canh.length > 12) L('chỗ trên cát phải từ 8 tới 12'); for (const c of m.canh) { if (!c.viec) L(`${c.ten}: chưa có việc`); if (m.chan.filter(v => v.cho === c.ten).length + m.go.filter(v => v.cho === c.ten).length < 3) L(`${c.ten}: còn trống`); if (!loc('Trai').some(t => xa(t, c) < c.r)) L(`${c.ten}: không có trại`) }
  { const dang = m.phuong.map(p => p.doc.map(d => d.huong[0] + Math.round((d.huong === 'bắc' || d.huong === 'nam' ? d.diem[0][0] - p.x : d.diem[0][1] - p.z) / 30) + '/' + d.rong).join(' ')); if (new Set(dang).size < 4) L('có hai phường cùng kiểu dốc'); const loai = m.phuong.map(p => [...new Set(p.vat.filter(v => !['nha', 'thap'].includes(v.t)).map(v => v.t))].sort().join()); if (new Set(loai).size < 4) L('có hai phường cùng bộ công trình'); m.phuong.forEach(p => { if (p.vat.filter(v => v.lon).length !== 1) L(`${p.ten}: cần đúng một công trình lớn`); if (!p.vat.some(v => v.mai) && !p.vat.some(v => v.t === 'thapbac')) L(`${p.ten}: không có mái đi được`) }) }
  if (m.ruong.length !== 86) L(`rương ${m.ruong.length}, cần 86`)
  const G = CAP.map(lo => ({ lo, H: luoi(m, lo) }))
  // sân boss: phẳng, trống 150, xa nhau, bão không đụng
  san.forEach((s, i) => { for (const { H } of G) { let xau; for (let x = -150; x <= 150; x += O) for (let z = -150; z <= 150; z += O) if (Math.hypot(x, z) <= 150 && H[id(s.x + x, s.z + z)] !== 0) xau = [s.x + x, s.z + z]; if (xau) { L(`${s.ten}: vướng ở ${xau}`); break } } for (const t of san.slice(i + 1)) if (xa(s, t) < 400) L(`${s.ten}, ${t.ten}: gần nhau`); for (const p of m.phuong) if (xaMep(s.x, s.z, p.vien) < 260) L(`${s.ten}: gần ${p.ten}, tâm sân phải cách chỗ đổi cát từ 260`); for (const k of m.khu) if (xa(s, k) < 150 + k.r) L(`${s.ten}: lấn ${k.ten}`) })
  so.sanToiPhuong = Math.round(Math.min(...san.flatMap(s => m.phuong.map(p => xaMep(s.x, s.z, p.vien) - 150))))
  // bãi đánh phẳng, trống
  for (const d of m.diem) if (['Trai', 'BossNho', 'BossMap'].includes(d.loai)) { const r = d.loai === 'Trai' ? 34 : 45; for (const { lo, H } of G) { if (!coMat(d, lo)) continue; const c = H[id(d.x, d.z)]; let xau = !(c === c); for (let x = -r; x <= r; x += 5) for (let z = -r; z <= r; z += 5) if (Math.hypot(x, z) <= r && !(Math.abs(H[id(d.x + x, d.z + z)] - c) < 1)) xau = true; if (xau) { L(`${d.ten}: bãi đánh bán kính ${r} vướng`); break } } }
  for (const d of loc('Trai')) for (const e of m.diem) if (e !== d && ['Trai', 'BossNho', 'BossMap', 'XuatPhat'].includes(e.loai) && (d.ph == null || e.ph == null || d.khi === e.khi) && xa(d, e) < (e.loai === 'XuatPhat' ? 150 : 84)) L(`${d.ten} gần ${e.ten}`)
  // phường: dốc đủ bốn phía, không đứng, chân dốc trống; bốn phường ngang nhau
  for (const p of m.phuong) {
    for (const h of ['bắc', 'nam', 'đông', 'tây']) if (!p.doc.some(e => e.huong === h)) L(`${p.ten}: phía ${h} không có dốc`); if (p.doc.length < 5) L(`${p.ten}: chỉ có ${p.doc.length} dốc`)
    for (const d of p.doc) { const l = Math.hypot(d.diem[0][0] - d.diem[1][0], d.diem[0][1] - d.diem[1][1]); if (Math.abs(d.caoDau - d.caoCuoi) / l > .45) L(`${p.ten}: dốc ${d.huong} quá đứng`); if (d.rong < 24) L(`${p.ten}: dốc hẹp`); if (trong(...d.diem[0], p.vien)) L(`${p.ten}: đầu dốc ${d.huong} không lên tới mặt cát`) }
    const nha = p.vat.filter(n => n.t === 'nha' || n.t === 'thap'); if (nha.length < 16) L(`${p.ten}: chỉ có ${nha.length} nhà`); if (p.nho.length < 5) L(`${p.ten}: lúc vùi chỉ còn ${p.nho.length} nóc`)
    nha.forEach((u, i) => { for (const v of p.vat) if (v !== u && !v.di && nha.indexOf(v) < i) { const g = cach(u, v); if (g < -3) L(`${p.ten}: ${v.t} cắn vào nhà ở ${u.x},${u.z}`); else if (g > 3 && g < 15) L(`${p.ten}: khe hẹp ${Math.round(g)} cạnh nhà ở ${u.x},${u.z}`) } })
    const c = p.lang.cua, k = p.lang; if (k.w !== m.phuong[0].lang.w || k.d !== m.phuong[0].lang.d) L(`${p.ten}: lăng khác cỡ`)
    for (const [a, b] of [[-1, -1], [1, -1], [1, 1], [-1, 1]]) if (!trong(k.x + a * k.w / 2, k.z + b * k.d / 2, p.vien)) L(`${p.ten}: lăng thò khỏi phường`)
    if (xaVat(...c, k) < 8 || p.vat.some(n => !n.di && xaVat(...c, n) < 16)) L(`${p.ten}: cửa lăng bị chặn`)
    for (const n of p.vat) if (!n.di && cach(n, k) < 14) L(`${p.ten}: nhà dính lăng`)
  }
  // đi bộ, cả sáu cặp phường
  const xp = loc('XuatPhat'); let trongNhat = 0, toi = 1, raKhoi = 0, veSan = [0], dh = [1e9, 0], lanTrong = ''
  const vong = []; { let h = 77; const r = () => (h = h * 48271 % 2147483647) / 2147483647; for (let n = 0; n < 240; n++) { const s = san[n % 6]; for (;;) { const a = r() * 7, d = Math.sqrt(r()) * 850, x = s.x + Math.cos(a) * d, z = s.z + Math.sin(a) * d; if (Math.abs(x) <= 810 && Math.abs(z) <= 810) { vong.push({ s, x, z }); break } if (r() < .02) { vong.push({ s, x: Math.max(-810, Math.min(810, s.x)), z: Math.max(-810, Math.min(810, s.z)) }); break } } } }
  so.vongSuongTrumDongHo = Math.round(vong.filter(v => Math.hypot(v.x, v.z - 92) < 990).length / vong.length * 100) + '%'
  for (const { lo, H } of G) {
    const ten = lo.map(i => m.phuong[i].ma).join('+'), D = loang(H, gan(H, xp[0])), cho = [...m.diem, ...m.noi].filter(d => coMat(d, lo))
    for (const d of cho) if (!gan(H, d).some(u => D[u] < 1e9)) L(`${ten}: không tới được ${d.ten}`)
    for (const [l, nen] of [...m.leo.map(l => [l, null]), ...lo.flatMap(i => m.phuong[i].leo.map(l => [l, -24]))]) if (l.diem[0][2] < 6 && !gan(H, { x: l.diem[0][0], z: l.diem[0][1] }, 15).some(u => D[u] < 1e9)) L(`${ten}: chân bậc ở ${l.diem[0]} không tới được`)
    for (const r of m.ruong) if (coMat(r, lo) && !gan(H, r).some(u => D[u] < 1e9)) L(`${ten}: không tới được rương ở ${r.x},${r.z}`)
    for (const i of lo) { const c = m.phuong[i].lang.cua; if (!(D[id(...c)] < 1e9)) L(`${ten}: không tới được cửa lăng ${m.phuong[i].ten}`) }
    let c = 0, g = 0, vd; for (let u = 0; u < S * S; u++) if (H[u] === H[u]) { c++; D[u] < 1e9 ? g++ : vd ??= [at(Math.floor(u / S)), at(u % S)] } toi = Math.min(toi, g / c); if (g / c < .97) L(`${ten}: chỉ đi tới ${Math.round(g / c * 100)}% mặt đất, ví dụ ${vd}`)
    const M = loang(H, cho.filter(d => !['XuatPhat', 'SanBoss'].includes(d.loai)).flatMap(d => gan(H, d)))
    for (let u = 0; u < S * S; u++) if (D[u] < 1e9 && M[u] > trongNhat) { const x = at(Math.floor(u / S)), z = at(u % S); if (san.every(s => Math.hypot(s.x - x, s.z - z) > 150)) { trongNhat = M[u]; lanTrong = `${ten} ở ${x},${z}` } }
    const mep = []; for (let u = 0; u < S * S; u++) { const x = at(Math.floor(u / S)), z = at(u % S); if (H[u] === 0 && lo.some(i => { const p = m.phuong[i]; return !trong(x, z, p.vien) && Math.abs(x - p.x) < 380 && Math.abs(z - p.z) < 360 })) mep.push(u) }
    const E = loang(H, mep); for (const i of lo) { const p = m.phuong[i]; for (let x = p.x - 350; x < p.x + 350; x += O) for (let z = p.z - 320; z < p.z + 320; z += O) if (trong(x, z, p.vien) && E[id(x, z)] < 1e9) raKhoi = Math.max(raKhoi, E[id(x, z)]) }
    for (const s of san) { const V = loang(H, [id(s.x, s.z)]), vs = vong.filter(v => v.s === s); for (let u = 0; u < S * S; u += 3) if (V[u] < 1e9 && V[u] > veSan[0]) { const x = at(Math.floor(u / S)), z = at(u % S); if (vs.some(v => Math.hypot(v.x - x, v.z - z) < 990)) veSan = [V[u], `${ten}, ${s.ten} từ ${x},${z}`] } }
    const K = loang(H, gan(H, loc('DongHo')[0])); for (const p of xp) { const t = K[id(p.x, p.z)] / CHAY; dh = [Math.min(dh[0], t), Math.max(dh[1], t)] }
  }
  so.datDiToi = Math.round(toi * 1000) / 10 + '%'; so.choTrong = [g1(trongNhat / CHAY) + ' giây', lanTrong]; if (trongNhat / CHAY > 12) L(`chỗ trống ${g1(trongNhat / CHAY)} giây, ${lanTrong}`)
  so.raKhoiPhuong = g1(raKhoi / CHAY) + ' giây'; if (raKhoi / CHAY > 20) L('từ giữa phường ra quá lâu')
  so.chayVeSan = [Math.round(veSan[0] / CHAY) + ' giây', veSan[1]]; if (veSan[0] / CHAY > 100) L(`về sân quá xa ${veSan}`)
  so.toiDongHo = dh.map(v => Math.round(v) + ' giây')
  // Bãi Sâu
  let bo = 0; for (const b of m.bai) {
    for (let x = -b.r; x <= b.r; x += 4) for (let z = -b.r; z <= b.r; z += 4) { const d = Math.hypot(x, z); if (d < b.r) bo = Math.max(bo, Math.min(b.r - d, ...b.da.map(e => Math.hypot(e[0] - b.x - x, e[1] - b.z - z) - 10))) }
    for (const d of m.diem) { const le = xa(d, b) - b.r; if (['Trai', 'BossNho', 'BossMap', 'SuKien'].includes(d.loai) && le < (d.loai === 'Trai' ? 80 : 50) || d.loai === 'SanBoss' && le < 150 + 60 || d.loai === 'XuatPhat' && le < 30) L(`${b.ten}: sát ${d.ten}`) }
    for (const p of m.phuong) if (trong(b.x, b.z, p.vien) || xaMep(b.x, b.z, p.vien) < b.r + 25) L(`${b.ten}: sát ${p.ten}`)
    for (const e of m.duong) for (let i = 1; i < e.diem.length; i++) if (xaDoan(b.x, b.z, e.diem[i - 1], e.diem[i]) < b.r) { L(`${b.ten}: đường ${e.ten} chạy qua`); break }
  }
  so.toiNenDa = `${Math.round(bo)} stud, đi bộ ${g1(bo / DI)} giây`; if (bo / DI > 3.5) L(`Bãi Sâu: đi bộ ${g1(bo / DI)} giây mới tới đá, sâu lao sau 4,2 giây`)
  if (m.bai.length !== 6) L('cần 6 Bãi Sâu'); for (const [a, b] of [[1, 1], [1, -1], [-1, 1], [-1, -1]]) if (!m.bai.some(k => k.x * a > 0 && k.z * b > 0)) L('có góc map không có Bãi Sâu')
  for (const n of m.noi) { const b = m.bai.find(k => xa(k, n) < k.r); if (b && !b.da.some(e => Math.hypot(e[0] - n.x, e[1] - n.z) < 11)) L(`${n.ten} trong ${b.ten} không nằm trên đá`) }
  // bậc leo: không quá dốc, chân chạm đất hoặc nối bậc khác, đầu chạm vật cao đúng bằng nó; mái đi được nào cũng có lối lên
  const moiVat = [...m.chan, ...m.phuong.flatMap(p => p.vat)], LEO = [...m.leo, ...m.phuong.flatMap(p => p.leo)]; so.bacLeo = LEO.length
  const len = new Set(); for (const l of LEO) { for (let i = 1; i < l.diem.length; i++) { const [a, b] = [l.diem[i - 1], l.diem[i]]; if (Math.abs(a[2] - b[2]) / Math.hypot(a[0] - b[0], a[1] - b[1]) > .72) L(`bậc ở ${a} quá đứng`) } const a = l.diem[0], b = l.diem.at(-1); if (a[2] > 0 && !LEO.some(k => k !== l && Math.abs(k.diem.at(-1)[2] - a[2]) < 3) ) L(`bậc ở ${a} không chạm đất`); const v = moiVat.find(v => xaVat(b[0], b[1], v) < 12 && (v.cao >= b[2] - 3)); if (!v) L(`bậc ở ${a} không dẫn tới đâu`); else len.add(v) }
  for (let n = -1; n !== len.size;) { n = len.size; for (const v of moiVat) if (v.mai && !len.has(v) && [...len].some(u => u.mai && u.cao === v.cao && cach(u, v) < 3)) len.add(v) } for (const v of moiVat) if (v.mai && !len.has(v)) L(`mái ${v.t} ở ${v.x ?? v.vung[0]} không có lối lên`); so.maiDiDuoc = m.phuong.map(p => p.vat.filter(v => v.mai).length).join(' ')
  // đường lát: liền một mạng, không đâm vật chặn hay phường, không dài mà trống
  const nut = m.duong.map((_, i) => i), tim = i => nut[i] === i ? i : nut[i] = tim(nut[i]), rai = e => e.diem.slice(1).flatMap((q, i) => { const p = e.diem[i], n = Math.max(1, Math.round(Math.hypot(q[0] - p[0], q[1] - p[1]) / 10)); return Array.from({ length: n + 1 }, (_, k) => [p[0] + (q[0] - p[0]) * k / n, p[1] + (q[1] - p[1]) * k / n]) }), RA = m.duong.map(rai)
  m.duong.forEach((e, i) => { for (let j = 0; j < i; j++) if (tim(i) !== tim(j) && RA[i].some(p => m.duong[j].diem.some((q, k, a) => k && xaDoan(...p, a[k - 1], q) < 18))) nut[tim(i)] = tim(j) }); const manh = new Set(nut.map((_, i) => tim(i))).size; if (manh !== 1) L(`đường rời thành ${manh} mảnh`)
  let dai = 0, dt = ''; m.duong.forEach((e, i) => { let s = 0; for (const p of RA[i]) { if (G.every(({ H }) => !(H[id(...p)] === H[id(...p)]))) { L(`đường ${e.ten} đâm vật chặn ở ${p.map(Math.round)}`); break } if (m.phuong.some(q => trong(...p, q.vien))) { L(`đường ${e.ten} chạy vào phường`); break } const co = [...m.diem.filter(d => d.ph == null), ...m.noi, ...m.khu, ...m.canh].some(d => Math.hypot(d.x - p[0], d.z - p[1]) < (d.doKho ? d.r : 0) + 130); s = co ? 0 : s + 10; if (s > dai) { dai = s; dt = e.ten } } })
  so.duongTrong = dai; if (dai > 560) L(`đường ${dt} chạy ${dai} không gặp gì`)
  for (const k of [...m.khu, ...xp, ...san, ...m.canh]) { const r = k.r || 20; if (!RA.flat().some(p => Math.hypot(p[0] - k.x, p[1] - k.z) < r + 30)) L(`${k.ten}: không có đường tới`) }
  for (const p of m.phuong) { const n = p.doc.filter(d => RA.flat().some(q => Math.hypot(q[0] - d.diem[0][0], q[1] - d.diem[0][1]) < 110)).length; if (n < 2) L(`${p.ten}: đường chỉ tới ${n} dốc`) }
  so.choNho = m.noi.length; so.nha = m.phuong.map(p => p.vat.filter(v => v.t === 'nha' || v.t === 'thap').length).join(' '); so.noc = m.phuong.map(p => p.nho.length).join(' '); so.goDa = m.chan.filter(c => c.t === 'goda').length; so.con = m.go.filter(c => c.con).length; so.vatNgoaiTroi = m.chan.length; so.canh = m.canh.length; so.bai = m.bai.map(b => b.r).join(' '); so.duong = m.duong.length
  return { loi, so }
}
