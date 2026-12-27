// Xếp nhà, đèn, đồ phố cho cả khu trong thành: đọc bo-cuc.json, né đường, nền tháp, tường, trại, rương... rồi ghi pho-cho.json
//   node tools/map1/xep-pho.mjs        Vẽ thêm tmp/map1/pho.svg để xem trước. Sửa đường hay điểm trong bo-cuc.json thì chạy lại
import fs from 'node:fs'; import path from 'node:path';
const D = import.meta.dirname, b = JSON.parse(fs.readFileSync(path.join(D, 'bo-cuc.json'), 'utf8'));
let hat = 20261228; const rnd = () => { hat = (hat * 1664525 + 1013904223) >>> 0; return hat / 4294967296; }, R = (a, c) => a + (c - a) * rnd();
// kiểu nhà: [tên, rộng mặt phố, sâu, cao]. Khớp với KIEU trong pho-cong.luau và pho.luau
const KIEU = { 1: ['nhada', 26, 28, 30], 2: ['nhago', 25.4, 28.4, 34], 3: ['nhachay', 25, 27, 26], 4: ['nhacao', 19, 26, 44], 5: ['nhathap', 28, 22, 15] };
const doan = (p, a, c) => { const dx = c[0] - a[0], dz = c[1] - a[1], t = Math.max(0, Math.min(1, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / (dx * dx + dz * dz || 1))); return Math.hypot(p[0] - a[0] - dx * t, p[1] - a[1] - dz * t); };
const trong = d => d.diem.every(p => Math.hypot(p[0], p[1]) < 600);
const DUONG = []; for (const d of b.duong) for (let i = 1; i < d.diem.length; i++) { const p = d.diem[i - 1], q = d.diem[i]; if (Math.min(Math.hypot(...p), Math.hypot(...q)) < 620) DUONG.push({ ten: d.ten, a: p, c: q, r: d.rong / 2, doc: !!d.doc, pho: trong(d) && !d.doc && !/^Lối/.test(d.ten) }); }
DUONG.push({ ten: 'phố cổng', a: [0, 588], c: [0, 440], r: 14 });
const TUONG = b.tuong.filter(t => /Tường thành/.test(t.ten)).map(t => t.diem), GOC = TUONG.flat();
const CHUA = { Trai: 30, LaiBuon: 15, TruChuong: 14, Ruong: 9, LoRen: 24, NhaNguyen: 40, BossNho: 0 };
const NE = b.diem.filter(d => Math.hypot(d.x, d.z) < 640 && CHUA[d.loai] && d.cao < 5).map(d => [d.x, d.z, CHUA[d.loai]]);
for (const k of b.khu) if (/Duyệt Binh|Nghĩa Địa/.test(k.ten)) NE.push([k.x, k.z, k.r + 4]);
NE.push([0, 384, 52], [-372, 0, 36], [-350, 22, 30]); // quảng trường trước bậc thang, chóp tháp đổ
const DOTHAP = [[-338, 40], [-196, 3], 40]; // xác tháp đổ
const goc4 = (n, k = 0) => { const co = Math.cos(n.g), si = Math.sin(n.g); return [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(([u, v]) => { const x = u * (n.w / 2 + k), z = v * (n.d / 2 + k); return [n.x + x * co + z * si, n.z - x * si + z * co]; }); };
const cat = (A, B) => { for (const [P, Q] of [[A, B], [B, A]]) for (let i = 0; i < 2; i++) { const nx = P[i + 1][1] - P[i][1], nz = P[i][0] - P[i + 1][0]; const h = X => X.map(p => p[0] * nx + p[1] * nz), a = h(P), c = h(Q); if (Math.max(...a) <= Math.min(...c) || Math.max(...c) <= Math.min(...a)) return false; } return true; };
const NHA = []; // nhà có sẵn trong pho-cong.luau
const them = (k, x, z, do_, cu, ti = 1) => { const [, w, d] = KIEU[k]; const n = { k, x, z, g: do_ * Math.PI / 180, do: do_, w: w * ti, d: d * ti, cu, ti }; return n; };
for (const [k, x, z, g] of [[2, -31.5, 524, -90], [1, -31.5, 494, -90], [3, -31.5, 463, -90], [3, 31.5, 525, 90], [2, 31.5, 494.5, 90], [1, 31.5, 464, 90], [1, -76, 516, 180], [2, 78, 514, 180]]) NHA.push(them(k, x, z, g, true));
function duoc(n, kc = 2.5) {
  const ds = []; const co = Math.cos(n.g), si = Math.sin(n.g); for (let i = 0; i <= 4; i++) for (let j = 0; j <= 4; j++) { const x = (i / 4 - 0.5) * n.w, z = (j / 4 - 0.5) * n.d; ds.push([n.x + x * co + z * si, n.z - x * si + z * co]); }
  for (const p of ds) {
    if (Math.hypot(...p) < 232) return false;
    for (const d of DUONG) if (doan(p, d.a, d.c) < d.r + (d.doc ? 9 : kc)) return false;
    for (const t of TUONG) if (doan(p, t[0], t[1]) < 25) return false;
    for (const g of GOC) if (Math.hypot(p[0] - g[0], p[1] - g[1]) < 36) return false;
    for (const q of NE) if (Math.hypot(p[0] - q[0], p[1] - q[1]) < q[2]) return false;
    if (doan(p, DOTHAP[0], DOTHAP[1]) < DOTHAP[2]) return false;
  }
  const a = goc4(n, 0.25); for (const m of NHA) if (Math.hypot(m.x - n.x, m.z - n.z) < 45 && cat(a, goc4(m))) return false;
  return true;
}
// 1. dãy sát phố
const TT = ['Phố Chính', 'Phố Vòng', 'Phố 4', 'Phố 5', 'Phố 2', 'Phố 3', 'Phố 11', 'Phố 12'], uu = d => { const i = TT.indexOf(d.ten); return i < 0 ? 50 : i; };
let xoay = 0; const DAY = [1, 2, 4, 2, 3, 1, 2, 1, 4, 3, 2, 5];
for (const d of DUONG.filter(d => d.pho).sort((x, y) => uu(x) - uu(y))) {
  const L = Math.hypot(d.c[0] - d.a[0], d.c[1] - d.a[1]), u = [(d.c[0] - d.a[0]) / L, (d.c[1] - d.a[1]) / L];
  for (const s of [-1, 1]) { const n = [-u[1] * s, u[0] * s], g = Math.atan2(n[0], n[1]) * 180 / Math.PI; let t = 4, lien = 0; // -Z của nhà nhìn ra đường
    while (t < L - 4) { let ok = false; for (let q = 0; q < 5 && !ok; q++) { const k = DAY[(xoay + q) % DAY.length], ti = 0.96 + ((xoay * 7) % 5) * 0.02, [, w, sau] = KIEU[k]; if (t + w * ti > L + 6) continue;
      const lui = d.r + 5 + sau * ti / 2 + ((xoay * 3) % 4) * 0.5, x = d.a[0] + u[0] * (t + w * ti / 2) + n[0] * lui, z = d.a[1] + u[1] * (t + w * ti / 2) + n[1] * lui, m = them(k, x, z, +g.toFixed(2), false, +ti.toFixed(2));
      if (duoc(m)) { NHA.push(m); t += w * ti + 0.6; lien++; ok = true; } }
      xoay++; if (!ok) t += 3; else if (lien % 4 === 0) t += 11; } } // cứ bốn nhà chừa một ngõ
}
const so1 = NHA.length;
// 2. nhà thấp, nhà cháy ở sân sau cho bớt trống, thưa
for (let i = 0; i < 2600 && NHA.length < so1 + 26; i++) { const a = R(0, 6.283), r = R(240, 545), x = Math.cos(a) * r, z = Math.sin(a) * r; let g = null, m = 1e9; for (const h of NHA) { const e = Math.hypot(h.x - x, h.z - z); if (e < m) { m = e; g = h.do; } } if (m < 34 || m > 75) continue; const n = them(rnd() < 0.7 ? 5 : 3, x, z, +(g + (rnd() < 0.5 ? 90 : 0)).toFixed(2), false, 0.95); n.w += 10; n.d += 10; if (duoc(n, 7)) { n.w -= 10; n.d -= 10; n.sau = true; NHA.push(n); } }
// 3. đồ: đèn mép phố, đống đồ trước nhà, cây và tường sân ở chỗ trống
const xa = (x, z, k) => NHA.every(h => { const co = Math.cos(h.g), si = Math.sin(h.g), dx = x - h.x, dz = z - h.z, u = Math.abs(dx * co - dz * si), v = Math.abs(dx * si + dz * co); return u > h.w / 2 + k || v > h.d / 2 + k; });
const kd = (x, z) => Math.min(...DUONG.map(d => doan([x, z], d.a, d.c) - d.r)), kt = (x, z) => Math.min(...TUONG.map(t => doan([x, z], t[0], t[1]))), kn = (x, z) => Math.min(...NE.map(q => Math.hypot(x - q[0], z - q[1]) - q[2]), doan([x, z], DOTHAP[0], DOTHAP[1]) - DOTHAP[2]);
const DEN = [], DO = [], CAY = [], co = (x, z, k, ds) => ds.every(q => Math.hypot(q.x - x, q.z - z) > k);
const coDen = [[-15.6, 511], [15.6, 480], [-15.4, 449]].map(([x, z]) => ({ x, z }));
let le = 0; for (const d of DUONG.filter(d => d.pho && d.ten !== 'Phố Chính')) { const L = Math.hypot(d.c[0] - d.a[0], d.c[1] - d.a[1]), u = [(d.c[0] - d.a[0]) / L, (d.c[1] - d.a[1]) / L]; for (let t = 14; t < L - 8; t += 4) { const s = le % 2 ? 1 : -1, n = [-u[1] * s, u[0] * s], x = d.a[0] + u[0] * t + n[0] * (d.r + 2.6), z = d.a[1] + u[1] * t + n[1] * (d.r + 2.6); if (kd(x, z) > 2 && xa(x, z, 1.2) && kn(x, z) > -12 && Math.hypot(x, z) > 236 && co(x, z, 62, [...DEN, ...coDen])) { DEN.push({ x, z, do: Math.atan2(n[0], n[1]) * 180 / Math.PI }); le++; } } }
for (const h of NHA) if (!h.cu && rnd() < 0.62) { const s = rnd() < 0.5 ? -1 : 1, lx = s * (h.w / 2 - 3.2), lz = -(h.d / 2 + 2.2), x = h.x + lx * Math.cos(h.g) + lz * Math.sin(h.g), z = h.z - lx * Math.sin(h.g) + lz * Math.cos(h.g); if (kd(x, z) > 1.6 && co(x, z, 6, DEN) && co(x, z, 8, DO) && xa(x, z, 0.4)) DO.push({ x, z, do: h.do, l: Math.floor(R(1, 5)) }); }
for (let i = 0; i < 5000 && CAY.length < 60; i++) { const a = R(0, 6.283), r = R(238, 560), x = Math.cos(a) * r, z = Math.sin(a) * r; if (kd(x, z) > 9 && kt(x, z) > 20 && kn(x, z) > 4 && xa(x, z, 9) && Math.hypot(x, z) > 238 && co(x, z, 30, CAY)) CAY.push({ x, z, do: R(0, 360), l: 1 + CAY.length % 5 }); }
// 4. vòm đá bắc ngang phố (hai chân ở ngõ) và dây vải (hai đầu ở mặt nhà)
const VOM = [], DAY2 = [];
for (const d of DUONG.filter(d => d.pho && d.ten !== 'Phố Chính')) { const L = Math.hypot(d.c[0] - d.a[0], d.c[1] - d.a[1]), u = [(d.c[0] - d.a[0]) / L, (d.c[1] - d.a[1]) / L], n = [-u[1], u[0]], g = Math.atan2(u[0], u[1]) * 180 / Math.PI, khac = DUONG.filter(e => e !== d);
  for (let t = 12; t < L - 12; t += 2) { const x = d.a[0] + u[0] * t, z = d.a[1] + u[1] * t, o = { x, z, do: g, r: d.r }; if (kn(x, z) < 6 || Math.hypot(x, z) < 240 || khac.some(e => doan([x, z], e.a, e.c) < e.r + 16)) continue;
    const ch = [-1, 1].map(s => [x + n[0] * s * (d.r + 3.4), z + n[1] * s * (d.r + 3.4)]);
    if (ch.every(p => xa(p[0], p[1], 2.6) && co(p[0], p[1], 5, DEN) && co(p[0], p[1], 6, DO)) && co(x, z, 150, VOM) && ch.some(p => !xa(p[0], p[1], 14))) VOM.push(o);
    else if ([-1, 1].every(s => !xa(x + n[0] * s * (d.r + 7.5), z + n[1] * s * (d.r + 7.5), 0)) && co(x, z, 46, DAY2) && co(x, z, 26, VOM)) DAY2.push(o); } }
const lam = v => Math.round(v * 100) / 100, gon = ds => ds.map(o => Object.fromEntries(Object.entries(o).filter(([k]) => !['g', 'w', 'd', 'cu'].includes(k)).map(([k, v]) => [k, typeof v === 'number' ? lam(v) : v])));
fs.writeFileSync(path.join(D, 'pho-cho.json'), JSON.stringify({ ghiChu: 'SINH TỰ ĐỘNG bởi xep-pho.mjs', nha: gon(NHA.filter(h => !h.cu)), den: gon(DEN), do: gon(DO), cay: gon(CAY), vom: gon(VOM), day: gon(DAY2) }).replace(/\},\{/g, '},\n{') + '\n');
const MAUK = ['', '#8a8', '#c96', '#444', '#86c', '#cc7']; let s = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="-620 -620 1240 1240" width="1240" height="1240"><rect x="-620" y="-620" width="1240" height="1240" fill="#eee"/><circle r="212" fill="#cba"/>`;
for (const d of DUONG) s += `<line x1="${d.a[0]}" y1="${d.a[1]}" x2="${d.c[0]}" y2="${d.c[1]}" stroke="${d.doc ? '#b88' : '#999'}" stroke-width="${d.r * 2}" stroke-linecap="round"/>`;
for (const t of TUONG) s += `<line x1="${t[0][0]}" y1="${t[0][1]}" x2="${t[1][0]}" y2="${t[1][1]}" stroke="#333" stroke-width="20"/>`;
for (const q of NE) s += `<circle cx="${q[0]}" cy="${q[1]}" r="${q[2]}" fill="none" stroke="#c33"/>`;
for (const h of NHA) s += `<polygon points="${goc4(h).map(p => p.join(',')).join(' ')}" fill="${MAUK[h.k]}" stroke="${h.cu ? 'red' : '#000'}"/>`;
for (const q of DEN) s += `<circle cx="${q.x}" cy="${q.z}" r="4" fill="orange"/>`; for (const q of CAY) s += `<circle cx="${q.x}" cy="${q.z}" r="5" fill="green"/>`; for (const q of VOM) s += `<circle cx="${q.x}" cy="${q.z}" r="7" fill="red"/>`; for (const q of DAY2) s += `<circle cx="${q.x}" cy="${q.z}" r="4" fill="cyan"/>`; for (const q of DO) s += `<circle cx="${q.x}" cy="${q.z}" r="2.5" fill="blue"/>`;
fs.mkdirSync(path.join(D, '../../tmp/map1'), { recursive: true }); fs.writeFileSync(path.join(D, '../../tmp/map1/pho.svg'), s + '</svg>');
console.log('nhà mới', NHA.length - 8, 'sát phố', so1 - 8, 'theo kiểu', [1, 2, 3, 4, 5].map(k => NHA.filter(h => h.k === k && !h.cu).length).join('/'), 'đèn', DEN.length, 'đồ', DO.length, 'cây/sân', CAY.length, 'vòm', VOM.length, 'dây', DAY2.length);
