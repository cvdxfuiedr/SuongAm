// Đồ của phần ĐỒ đặt lên mốc của map lớn: không đâm vào cảnh, cửa chặn kín đúng lỗ, vẫn đi bộ tới bấm được. Và hình trong art có đủ khối code cần.
// Chạy: node tests/dia-diem.mjs [seed ...]     (bỏ trống = seed 1 và 7). Không cần mở Studio.
// (Trước bước 9 bài này kiểm toạ độ hầm, lò ghi cứng trên map cũ. Nay chỗ đặt là mốc của map nên kiểm theo mốc.)
import fs from 'node:fs'; import path from 'node:path';
import { root, plans, load, kid, all, place, ext, turn, assemble, walkGrid, line } from './lib/doc-map.mjs';
const seeds = process.argv.slice(2).filter(a => /^\d+$/.test(a)); if (!seeds.length) seeds.push('1', '7');
let bad = 0; const ok = (c, n, more = '') => { if (!c) bad++; console.log(`${c ? 'ĐẠT ' : 'HỎNG'}  ${n}${more ? '  ' + more : ''}`); }, list = l => l.slice(0, 8).join('; ') + (l.length > 8 ? ` ... (+${l.length - 8})` : '');
const files = ['BanDoLon', 'CongTrinh', 'DoVat', 'DoVatMoi', 'DiaDiem', 'DoVat9', 'QuaiMoi'], tree = load(files, 'dia-diem'), get = (f, n) => kid(kid(tree, f), n);

// ===== 1. hình =====
const loot = fs.readFileSync(path.join(root, 'src/server/Loot.luau'), 'utf8'), moi = [...loot.match(/for _, k in \{ ("RuongQuy"[^}]*)\} do\s*FILE/)[1].matchAll(/"(\w+)"/g)].map(m => m[1]);
const du = [...fs.readFileSync(path.join(root, 'src/shared/DoDungLogic.luau'), 'utf8').match(/ORDER = \{([^}]*)\}/)[1].matchAll(/"(\w+)"/g)].map(m => 'Du_' + m[1]), khoi = m => all(m, p => p.p && p.name !== 'Goc');
for (const [f, names, most] of [['DiaDiem', ['HamMo', 'LoRen', 'ChiaKhoa', 'DaMai'], 60], ['DoVat9', [...moi, ...du], 40]]) {
  const err = []; for (const n of names) { const m = get(f, n), g = kid(m, 'Goc'), l = khoi(m); if (!m) { err.push('thiếu ' + n); continue; } if (!g || g.p.some(v => Math.abs(v) > 0.01)) err.push(n + ' lệch Goc'); if (l.length > most) err.push(`${n} ${l.length} khối`); if (all(m, k => /Light$/.test(k.cls)).length > 1) err.push(n + ' nhiều đèn');
    const low = Math.min(...l.map(p => p.p[1] - ext(p)[1])); if (!n.startsWith('Du_') && !['ChiaKhoa', 'DaMai'].includes(n) && (low < -0.6 || low > 0.3)) err.push(`${n} chân ở y ${low.toFixed(2)}`); }
  ok(!err.length, `${f}: ${names.length} món đủ, chân ở y = 0, không quá ${most} khối`, list(err)); }
ok(['CanhTrai', 'CanhPhai', 'Xich'].every(n => khoi(kid(get('DiaDiem', 'HamMo'), n)).length), 'cửa hầm có 2 cánh và xích để game mở');
ok(['RuongQuy', 'RuongLauDai', 'RuongKho'].every(n => kid(kid(get('DoVat9', n), 'Nap'), 'Khop')), 'rương mới có nắp và bản lề');
{ const poses = fs.readFileSync(path.join(root, 'src/shared/MobPoses.luau'), 'utf8'), cfg = fs.readFileSync(path.join(root, 'src/shared/MobConfig.luau'), 'utf8'), err = []; let n = 0;
  for (const m of kid(tree, 'QuaiMoi').kids) { n++; const beast = /thu = true/.test(cfg.match(new RegExp(`\\n\\t${m.name} = \\{[\\s\\S]*?\\n\\t\\}`))?.[0] || ''), want = beast ? ['Than', 'Dau', 'ChanTT', 'ChanTP', 'ChanST', 'ChanSP'] : ['Than', 'Dau', 'TayTrai', 'TayPhai', 'ChanTrai', 'ChanPhai'], l = khoi(m).filter(p => p.name !== 'Khop'), body = l.filter(p => p.up.name !== 'VuKhi'), tall = +cfg.match(new RegExp(`\\n\\t${m.name} = \\{[\\s\\S]*?height = ([\\d.]+)`))[1], top = Math.max(...body.map(p => p.p[1] + ext(p)[1])), low = Math.min(...body.map(p => p.p[1] - ext(p)[1]));
    if (!poses.includes(m.name + ' =')) err.push(m.name + ' không có bộ dáng'); for (const w of want) if (!kid(kid(m, w), 'Khop')) err.push(`${m.name}.${w} thiếu Khop`); if (l.length > 50) err.push(`${m.name} ${l.length} khối`); if (top < tall * 0.85 || top > tall * 1.3) err.push(`${m.name} cao ${top.toFixed(1)}, luật ghi ${tall}`); if (low < -0.1 || low > 0.3) err.push(`${m.name} chân y ${low.toFixed(2)}`); }
  ok(!err.length && n === 12, `QuaiMoi: ${n} con đủ bộ phận, cỡ khớp luật`, list(err)); }

// ===== 2. đặt lên mốc =====
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2], col = (R, j) => [R[0][j], R[1][j], R[2][j]], half = p => p.shape === 2 ? [p.s[0] / 2, Math.min(p.s[1], p.s[2]) / 2 * 0.9, Math.min(p.s[1], p.s[2]) / 2 * 0.9] : p.shape === 0 ? p.s.map(() => Math.min(...p.s) / 2 * 0.8) : p.s.map(v => v / 2);
// hai hộp xoay lấn nhau hơn e không
const touch = (a, b, e) => { const t = a.p.map((v, i) => b.p[i] - v), A = [0, 1, 2].map(j => col(a.R, j)), B = [0, 1, 2].map(j => col(b.R, j)), ha = half(a), hb = half(b), C = [...A, ...B]; for (const u of A) for (const v of B) { const c = [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]], l = Math.hypot(...c); if (l > 1e-3) C.push(c.map(x => x / l)); }
  return C.every(n => Math.abs(dot(t, n)) <= A.reduce((s, x, i) => s + Math.abs(dot(x, n)) * ha[i], 0) + B.reduce((s, x, i) => s + Math.abs(dot(x, n)) * hb[i], 0) - e); };
const HINH = { Nguc: ['DiaDiem', 'HamMo'], LoRen: ['DiaDiem', 'LoRen'], Quang: ['DoVat9', 'QuangDa'], GiaVuKhi: ['DoVat9', 'GiaVuKhi'], LaiBuon: ['DoVat9', 'LaiBuon'], BanDoKho: ['DoVat9', 'BanDoKho'], An: ['DoVat9', 'An'], KhoBau: ['DoVat9', 'KhoBau'], KhoBua: ['DoVat9', 'BanThuong'], TruChuong: ['DoVat', 'TruChuong'], NhaNguyen: ['DoVat', 'NhaNguyen'], CuaThap: ['DoVat9', 'CuaThap'], CuaKho: ['DoVat9', 'CuaKho'], TuongGia: ['DoVat9', 'TuongGia'] };
// lấn được bao nhiêu: ống khói phải xuyên mái, mẻ quặng mọc ra từ vách, thùng kê sát ghế
const DAM = { OngKhoi: 9, Quang: +(process.env.SAU || 1.2), Thung: +(process.env.SAU || 0.6) };
const RUONG = { quy: 'RuongQuy', laudai: 'RuongLauDai', kho: 'RuongKho' }, CUA = ['CuaThap', 'CuaKho', 'TuongGia'], TRUOC = { Nguc: 9.5, LoRen: 7, GiaVuKhi: 3, LaiBuon: 5, BanDoKho: 4, KhoBua: 4, Ruong: 3, TruChuong: 6.5 };
for (const plan of plans(seeds).plans) { const { parts, marks, C } = assemble(tree, plan), solid = parts.filter(p => p.col), cell = new Map(), key = (x, z) => Math.floor(x / 24) + ',' + Math.floor(z / 24);
  for (const p of parts) { const e = ext(p); for (let i = Math.floor((p.p[0] - e[0]) / 24); i <= Math.floor((p.p[0] + e[0]) / 24); i++) for (let k = Math.floor((p.p[2] - e[2]) / 24); k <= Math.floor((p.p[2] + e[2]) / 24); k++) { const s = i + ',' + k; if (!cell.has(s)) cell.set(s, []); cell.get(s).push(p); } }
  const dam = {}, them = [], ho = []; let n = 0;
  for (const m of marks) { const h = m.kind === 'Ruong' ? (RUONG[m.at.Kieu] ? ['DoVat9', RUONG[m.at.Kieu]] : ['DoVat', 'Ruong']) : m.kind === 'Thung' ? ['DoVat9', 'ThungGo'] : HINH[m.kind]; if (!h) continue; n++;
    const yaw = Math.atan2(m.R[0][2], m.R[2][2]) * 180 / Math.PI, R = turn(yaw), mine = khoi(get(...h)).filter(p => p.name !== 'Khop').map(p => place(p, m.p, R)); them.push(...mine.filter(p => p.col).map(p => ({ ...p, kind: m.kind })));
    if (CUA.includes(m.kind)) { // lỗ cửa phải kín: lấy các điểm trong khung cửa, điểm nào ngoài tấm chắn mà cảnh cũng không che thì hở
      const [w, tall] = m.s, box = { p: [m.p[0], m.p[1] + tall / 2, m.p[2]], R, s: m.s }; for (let a = -w / 2 - 1; a <= w / 2 + 1; a += 0.5) for (let b = 0.5; b < tall + 1; b += 0.5) { const q = [m.p[0] + R[0][0] * a, m.p[1] + b, m.p[2] + R[2][0] * a], hit = Math.abs(a) <= w / 2 && b <= tall || solid.some(p => Math.hypot(p.p[0] - q[0], p.p[2] - q[2]) < 90 && touch({ p: q, R, s: [0.1, 0.1, 6] }, p, 0)); if (!hit) { ho.push(`${m.name} (${a}, ${b})`); break; } } continue; }
    const seen = new Set(); for (const a of mine) { const e = ext(a); for (const s of new Set([key(a.p[0] - e[0], a.p[2] - e[2]), key(a.p[0] + e[0], a.p[2] + e[2]), key(a.p[0] - e[0], a.p[2] + e[2]), key(a.p[0] + e[0], a.p[2] - e[2])])) for (const b of cell.get(s) || []) { if (seen.has(b) || b.tr >= 1 || b.p[1] + ext(b)[1] < m.p[1] + 0.7) continue; if (touch(a, b, DAM[a.name] ?? DAM[m.kind] ?? 0.35)) { seen.add(b); (dam[m.kind] ||= []).push(`${m.name}@${m.o?.loai}${m.o?.kieu ?? ''} ${a.name} ~ ${b.name}`); } } } }
  console.log(`--- seed ${plan.seed}: ${n} món`); ok(!Object.keys(dam).length, 'không món nào đâm vào cảnh', Object.entries(dam).map(([k, l]) => `${k}: ${list([...new Set(l)])}`).join(' || ')); ok(!ho.length, 'cửa tháp, cửa kho, tường giả kín lỗ', list(ho));
  // đặt hết đồ (trừ cửa chặn, thứ sẽ mở ra) rồi đi bộ từ chỗ xuất phát tới trước từng món
  const g = walkGrid([...solid, ...them.filter(p => !CUA.includes(p.kind))], C[0], C[2], 1190), x = marks.find(m => m.name === 'XuatPhat' + plan.xuatPhat.i), D = g.flood(g.near(x.p[0], 0, x.p[2], 2)), xa = [];
  for (const m of marks) { const d = TRUOC[m.kind]; if (!d) continue; const q = g.near(m.p[0] - m.R[0][2] * d, m.p[1], m.p[2] - m.R[2][2] * d, 2, 3); if (q < 0 || D[q] < 0) xa.push(`${m.name}@${m.o?.loai}${m.o?.kieu ?? ''}`); } ok(!xa.length, 'đi bộ tới được trước mặt mọi thứ phải bấm', list(xa));
}
console.log(bad ? `\n${bad} mục HỎNG` : '\nTẤT CẢ ĐẠT'); process.exit(bad ? 1 : 0);
