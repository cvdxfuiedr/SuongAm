// Chỉ giữ một hồ sâu (Lòng Phố Chìm, có Nhà Thờ Chìm và Hố Chuông). Bạn sếp chơi thử thấy nhiều hồ quá, chạy nhanh là rơi (31/12/2026).
// Chạy trên kết quả bo-tri.mjs: đổi tầng đất, bỏ cầu và dốc thừa, thêm lối lội thẳng. Giữ nguyên chỗ mọi trại, khu, sân.
import { kc, trong, xaDoan, xaDuong, tron, rai, vong, dai } from './hinh-hoc.mjs';
import { id, at, o, S, CAO } from './bo-tri.mjs';
export const HO = 'Lòng Phố Chìm', CO_CAU = 26; // cầu qua hồ rộng thêm
// vat: chỗ xác thuyền, nhà, nấm đã đặt sẵn (cho.json), lối lội phải tránh
export function motHo(m, cao, V, vat = []) {
  const cu = new Map(m.tang.map(t => [t.ten, t])), nong = [], de = [], con = [], ho = cu.get(HO), trongHo = (x, z) => trong(x, z, ho.vung);
  const tenHo = m.tang.filter(t => ['long', 'sau'].includes(t.loai) && t !== ho).map(t => t.ten);
  for (const t of m.tang) { if (t === ho) continue; if (t.loai === 'de') de.push(t); else if (t.loai === 'con') con.push(/Mạn Tàu|Quan Tài/.test(t.ten) ? { ...t, cao: CAO.go } : t); else nong.push({ ten: t.ten === 'Rãnh Sâu' ? 'Lạch Đông' : t.ten, cao: CAO.nong, loai: 'nong', vung: t.vung }); }
  const trongNong = (x, z) => nong.some(t => trong(x, z, t.vung)) && !trongHo(x, z), gan = (x, z) => con.some(t => trong(x, z, t.vung));
  // ngưỡng: gờ đất khô ở miệng lạch chỗ giáp hồ sâu, để người đang lội biết mà dừng
  const mep = rai([...ho.vung, ho.vung[0]], 8), nguong = []; let chuoi = []; const dong = () => { if (chuoi.length > 3) nguong.push(chuoi); chuoi = []; };
  mep.forEach((q, i) => { const a = mep[Math.max(0, i - 1)], b = mep[Math.min(mep.length - 1, i + 1)], l = kc(a, b) || 1; let n = [-(b[1] - a[1]) / l, (b[0] - a[0]) / l]; if (trongHo(q[0] + n[0] * 8, q[1] + n[1] * 8)) n = n.map(v => -v); const r = [q[0] + n[0] * 15, q[1] + n[1] * 15]; if (nong.some(t => xaDuong(...r, [...t.vung, t.vung[0]]) < 14 || trong(...r, t.vung))) chuoi.push([q, n]); else dong(); }); dong();
  const go = nguong.map((c, i) => ({ ten: 'Ngưỡng ' + (i + 1), cao: CAO.bai, loai: 'go', vung: tron([...c.map(([q, n]) => [q[0] + n[0], q[1] + n[1]]), ...c.map(([q, n]) => [q[0] + n[0] * 26, q[1] + n[1] * 26]).reverse()]) }));
  // trại, chỗ nhỏ, cửa hầm trong vùng nông nằm trên bãi đất ẩm khô chân
  const bai = [...m.diem.filter(d => d.loai === 'Trai').map(d => [d, 42]), ...m.noi.filter(d => !d.mai).map(d => [d, 30])].filter(([d]) => trongNong(d.x, d.z) && !gan(d.x, d.z)).map(([d, r]) => ({ ten: 'Bãi ' + d.ten, cao: CAO.bai, loai: 'go', vung: vong(d.x, d.z, r, r * 0.05) }));
  for (const [x, z] of [[-836, -768], [-866, 786]]) bai.push({ ten: 'Bãi cửa hầm ' + x, cao: CAO.bai, loai: 'go', vung: vong(x, z, 26, 1) });
  const ng = m.diem.find(d => d.ten === 'Trại Nồi Gang'); // trại sát mép: nới mép hồ ra cho đủ bãi đánh
  m.tang = [...de, ...nong, ...go, ho, { ten: HO, cao: CAO.day, loai: 'long', vung: vong(ng.x, ng.z, 41, 0) }, ...bai, ...con];
  // cầu và dốc
  const quaNong = d => rai(d.diem, 8).some(q => trongNong(...q)), boCau = m.duong.filter(d => d.cau && d.caoDau < 20 && quaNong(d) && !rai(d.diem, 8).some(q => trongHo(...q)));
  m.duong = m.duong.filter(d => !boCau.includes(d));
  for (const d of m.duong) if (d.cau && d.caoDau < 20) d.rong = CO_CAU;
  const mat = q => { const t = [...m.tang].reverse().find(t => trong(...q, t.vung)); return t ? t.cao : m.nen; };
  m.duong = m.duong.filter(d => { if (!d.doc) return true; const [a, b] = d.diem; if (/^Dốc (Mạn Tàu Lớn|Cồn Quan Tài)/.test(d.ten)) { d.caoDau = CAO.go; d.caoCuoi = mat(b); return true; } return mat(a) === d.caoDau && mat(b) === d.caoCuoi; });
  // đường dưới đáy: khúc nào giờ là nước nông thì thành lối lội
  const docTen = new Set(m.duong.filter(d => d.doc).map(d => 'Nối ' + d.ten)), cauTen = new Set(boCau.map(d => 'Nối ' + d.ten));
  m.duong = m.duong.flatMap(d => { if (!d.mat) return [d]; if (/^Nối Dốc/.test(d.ten) && !docTen.has(d.ten)) return []; if (cauTen.has(d.ten) && d.diem.some(q => gan(...q))) return [];
    // đường khô trước đi qua cầu: khúc trên cồn cao để riêng, khúc còn lại có chỗ nông thì gọi là lối lội
    if (d.mat === 'dat') { const p = rai(d.diem, 5), h = p.map(mat); if (h.every(v => v === CAO.dat)) return [d]; const kh = []; let c = [], l = null; p.forEach((q, i) => { if (h[i] !== CAO.go && con.some(t => t.cao === CAO.go && xaDuong(...q, [...t.vung, t.vung[0]]) < 20)) return; /* sườn cồn: vách đứng, lên bằng dốc */ const g = h[i] === CAO.go ? 'go' : 'nong'; if (g !== l) { if (c.length > 6) kh.push([l, c]); c = []; l = g; } c.push(q); }); if (c.length > 6) kh.push([l, c]); return kh.map(([g, q], i) => ({ ...d, ten: d.ten + (i ? ' ' + 'abcdef'[i] : ''), mat: g === 'nong' && q.every(e => mat(e) === CAO.dat) ? 'dat' : g, diem: tron(q.filter((_, k) => k % 6 === 0 || k === q.length - 1)) })); }
    if (d.mat !== 'day') return [d];
    const kh = []; let c = []; let l = null; for (const q of rai(d.diem, 10)) { if (xaDuong(...q, [...ho.vung, ho.vung[0]]) < 24 && rai(d.diem, 10).some(e => !trongHo(...e))) continue; /* vách hồ: xuống bằng dốc */ const g = trongHo(...q) ? 'day' : 'nong'; if (g !== l) { if (c.length > 2) kh.push([l, c]); c = []; l = g; } c.push(q); } if (c.length > 2) kh.push([l, c]);
    if (kh.length === 1 && kh[0][0] === 'day') return [d]; return kh.map(([g, p], i) => ({ ...d, ten: g === 'nong' ? d.ten.replace('Phố đáy', 'Lối lội') + (i ? ' b' : '') : d.ten, mat: g, diem: tron(p.filter((_, k) => k % 3 === 0 || k === p.length - 1)) })); });
  // ---- lối lội mới: tìm đường ngắn nhất trên mọi mặt 2, 5, 8
  const H = new Float32Array(S * S); for (let i = 0; i < S; i++) for (let j = 0; j < S; j++) H[id(i, j)] = mat([at(i), at(j)]);
  const san = m.diem.filter(d => d.loai === 'SanBoss'), chan = new Uint8Array(S * S), doc = m.duong.filter(d => d.doc);
  for (let i = 2; i < S - 2; i++) for (let j = 2; j < S - 2; j++) { const x = at(i), z = at(j), k = id(i, j); let xau = !V[k]; for (let a = -2; a <= 2 && !xau; a++) for (let b = -2; b <= 2 && !xau; b++) { const h = H[id(i + a, j + b)]; if (h < 0 || h > 9 || !V[id(i + a, j + b)]) xau = true; } if (!xau && (vat.some(q => Math.hypot(q[0] - x, q[1] - z) < 26) || doc.some(d => xaDuong(x, z, d.diem) < d.rong / 2 + 12))) xau = true; chan[k] = xau ? 1 : 0; }
  const co = new Uint8Array(S * S); for (const d of m.duong) if (d.mat && d.mat !== 'day') for (const q of rai(d.diem, 5)) co[id(o(q[0]), o(q[1]))] = 1;
  const ganO = q => { let t = -1, x = 1e9; const i = o(q[0]), j = o(q[1]); for (let a = -5; a <= 5; a++) for (let b = -5; b <= 5; b++) if (!chan[id(i + a, j + b)] && a * a + b * b < x) { x = a * a + b * b; t = id(i + a, j + b); } return t; };
  const tim = (A, B, giam) => { const s = ganO(A), e = ganO(B); if (s < 0 || e < 0) return null; const D = new Map([[s, 0]]), T = new Map(), q = [[s]]; for (let b = 0; b < q.length; b++) for (const k of q[b] || []) { if (Math.floor(D.get(k)) !== b) continue; if (k === e) { const p = []; for (let u = k; u !== undefined; u = T.get(u)) p.push([at(Math.floor(u / S)), at(u % S)]); return p.reverse(); } const i = Math.floor(k / S), j = k % S; for (let a = -1; a <= 1; a++) for (let c = -1; c <= 1; c++) { if (!a && !c) continue; const n = id(i + a, j + c); if (chan[n]) continue; const v = D.get(k) + (a && c ? 14 : 10) * (co[n] ? giam : 1) * (san.some(t => Math.hypot(t.x - at(i), t.z - at(j)) < 150) ? 3 : 1); if (v < (D.get(n) ?? 1e9)) { D.set(n, v); T.set(n, k); (q[Math.floor(v)] ??= []).push(n); } } } return null; };
  const lua = m.diem.filter(d => d.loai === 'Trai'), ve = (ten, p) => { const g = p.filter(q => !lua.some(d => Math.hypot(d.x - q[0], d.z - q[1]) < 15)); if (g.length > 3) p = g; /* dừng trước đống lửa */ for (const [x, z] of p) co[id(o(x), o(z))] = 1; let r = p; for (let t = 0; t < 8; t++) r = r.map((q, i) => { if (!i || i === r.length - 1) return q; const n = [0, 1].map(e => (r[i - 1][e] + 2 * q[e] + r[i + 1][e]) / 4); return chan[id(o(n[0]), o(n[1]))] ? q : n; }); m.duong.push({ ten, rong: 22, mat: 'nong', diem: tron(r.filter((_, i) => i % 3 === 0 || i === r.length - 1)) }); };
  // chỗ cầu vừa bỏ: nối lại bằng lối lội
  for (const c of boCau) { const [a, b] = c.diem; if (gan(...a) || gan(...b)) continue; const p = tim(a, b, 1); if (p) ve('Lối lội ' + c.ten.replace(/^Cầu /, ''), p); else console.log('không nối lại được', c.ten); }
  // hai bên bờ mỗi hồ cũ, và trại này sang trại kế: đường có sẵn dài hơn 1,15 lần đường thẳng thì mở lối mới
  const nut = m.diem.filter(d => ['Trai', 'BossNho'].includes(d.loai)).map(d => ({ ten: d.ten, q: [d.x, d.z] })), cap = [];
  nut.forEach((a, i) => nut.slice(i + 1).forEach(b => { const l = kc(a.q, b.q); if (l < 620 && rai([a.q, b.q], 10).some(q => trongNong(...q))) cap.push([l, a, b]); })); cap.sort((a, b) => a[0] - b[0]); let n = 0;
  const L = p => p.slice(1).reduce((s, q, i) => s + kc(q, p[i]), 0);
  for (const [l, a, b] of cap) { const p = tim(a.q, b.q, 1); if (!p || L(p) > l * 1.35) continue; const e = tim(a.q, b.q, 0.6), moi = e.filter(q => !co[id(o(q[0]), o(q[1]))]).length * 10; if (moi < 70 || moi < l * 0.3) continue; ve(`Lối lội ${a.ten.replace('Trại ', '')} - ${b.ten.replace('Trại ', '')}`, e); if (++n >= 26) break; }
  // từ miệng Lạch Tang rẽ sang dốc xuống Phố Chìm; chân dốc hai cồn cao; rồi nối mọi mẩu đường còn rời
  { const p = tim([-310, 715], [-310, 622], 1); if (p) ve('Lối lội Lạch Tang - Phố Chìm', p); }
  for (let lan = 0; lan < 24; lan++) { const mat2 = d => d.mat === 'nong' ? [CAO.nong, 5, 8] : d.mat ? [CAO[d.mat]] : d.caoDau === CAO.go ? [CAO.go, CAO.nong, 5, 8] : [d.caoDau, d.caoCuoi], cha = m.duong.map((_, i) => i), goc = i => cha[i] === i ? i : cha[i] = goc(cha[i]), R = m.duong.map(d => rai(d.diem, 12));
    m.duong.forEach((a, i) => m.duong.forEach((b, j) => { if (i !== j && goc(i) !== goc(j) && mat2(a).some(h => mat2(b).includes(h)) && R[i].some(p => xaDuong(...p, b.diem) < 20)) cha[goc(i)] = goc(j); }));
    const g = {}; m.duong.forEach((d, i) => (g[goc(i)] ??= []).push(i)); const nh = Object.values(g).sort((a, b) => b.length - a.length); if (nh.length < 2) break; const nho = nh.at(-1), be = i => mat2(m.duong[i]).some(h => h > 0 && h < 9); let tot = null, xa = 1e9;
    for (const i of nho.filter(be)) { const d = m.duong[i], P = d.doc ? [d.caoDau > d.caoCuoi ? d.diem[1] : d.diem[0]] : R[i]; for (const p of P) for (const j of nh.slice(0, -1).flat().filter(j => m.duong[j].mat === 'nong' || m.duong[j].mat === 'dat')) for (const q of R[j]) if (kc(p, q) < xa) { xa = kc(p, q); tot = [p, q, d.ten]; } }
    const p = tot && tim(tot[0], tot[1], 1); if (!p) { console.log('mẩu đường rời', nho.map(i => m.duong[i].ten)); break; } ve('Nối ' + tot[2] + ' ' + lan, [tot[0], ...p, tot[1]]); }
  for (const d of [...m.diem, ...m.noi]) d.ngap = mat([d.x, d.z]) < 0; for (const k of m.khu) k.ngap = mat([k.x, k.z]) < 0;
  m.boDi = { ho: tenHo, cau: boCau.map(d => d.ten), loiMoi: n };
}
