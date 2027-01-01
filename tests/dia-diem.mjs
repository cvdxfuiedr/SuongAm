// Đồ của phần ĐỒ đặt lên mốc của Map 1: không đâm vào tường, vẫn đi bộ tới bấm được. Và hình trong art có đủ khối code cần.
// Chạy: node tests/dia-diem.mjs [seed ...]     (bỏ trống = seed 1 và 7). Không cần mở Studio.
// (Trước bước 9 bài này kiểm toạ độ hầm, lò ghi cứng trên map cũ. Nay chỗ đặt là mốc của map nên kiểm theo mốc.)
import fs from 'node:fs'; import path from 'node:path';
import { root, plans, load, kid, all, place, ext, turn, walkGrid } from './lib/doc-map.mjs'; import { canh, tuong, dat, moc, tra } from './lib/doc-map1.mjs';
const seeds = process.argv.slice(2).filter(a => /^\d+$/.test(a)); if (!seeds.length) seeds.push('1', '7');
let bad = 0; const ok = (c, n, more = '') => { if (!c) bad++; console.log(`${c ? 'ĐẠT ' : 'HỎNG'}  ${n}${more ? '  ' + more : ''}`); }, list = l => l.slice(0, 8).join('; ') + (l.length > 8 ? ` ... (+${l.length - 8})` : '');
const files = ['DoVat', 'DoVatMoi', 'DiaDiem', 'DoVat9', 'QuaiMoi', 'Map3_Do', 'VuKhiMap12'], tree = load(files, 'dia-diem'), get = (f, n) => kid(kid(tree, f), n) ?? (n.startsWith('Du_') ? kid(kid(tree, 'Map3_Do'), n) ?? kid(kid(tree, 'VuKhiMap12'), n) : undefined); // đồ dùng riêng từng map nằm ở file của map đó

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
// trụ chuông, nhà nguyện, lò rèn: cảnh vẽ sẵn trong map, code không đặt hình nên chỉ kiểm chỗ bấm
const RUONG = { quy: 'RuongQuy', laudai: 'RuongLauDai', kho: 'RuongKho' }, HINH = { LaiBuon: ['DoVat9', 'LaiBuon', 8.5] }, TRUOC = { LoRen: 2, LaiBuon: 13.5, Ruong: 3, TruChuong: 6.5, NhaNguyen: 0 };
const { D, plans: P } = plans(seeds), solid = tuong(canh()), nen = tra(solid);
for (const plan of P) { const ms = moc(plan, D, nen), dam = {}, them = []; let n = 0;
  for (const m of ms) { const h = m.kind === 'Ruong' ? (RUONG[m.d.Kieu] ? ['DoVat9', RUONG[m.d.Kieu]] : ['DoVat', 'Ruong']) : HINH[m.kind]; if (!h) continue; n++; const lui = h[2] ?? 0, at = [m.p[0] - m.R[0][2] * lui, m.p[1], m.p[2] - m.R[2][2] * lui];
    const mine = khoi(get(h[0], h[1])).filter(p => p.name !== 'Khop').map(p => place(p, at, m.R)); them.push(...mine.filter(p => p.col));
    const seen = new Set(); for (const a of mine) for (const b of nen(a.p[0], a.p[2])) if (!seen.has(b) && b.p[1] + ext(b)[1] > m.p[1] + 0.7 && touch(a, b, 0.6)) { seen.add(b); (dam[m.kind] ||= []).push(`${m.name} ${a.name} ~ ${b.name}(${b.p.map(Math.round)})`); } }
  console.log(`--- seed ${plan.seed}: ${n} món đặt thêm`); ok(!Object.keys(dam).length, 'không món nào đâm vào tường', Object.entries(dam).map(([k, l]) => `${k}: ${list(l)}`).join(' || '));
  // đặt hết đồ rồi đi bộ từ chỗ xuất phát tới trước từng món
  const g = walkGrid([...solid, ...them], 0, 0, 1790, 2, dat), x = ms.find(m => m.name === 'XuatPhat' + plan.xuatPhat.i), S = g.flood(g.near(x.p[0], x.p[1], x.p[2], 3, 4)), xa = [];
  for (const m of ms) { const d = TRUOC[m.kind]; if (d === undefined) continue; let toi = false; for (const [a, b] of [[0, 0], [2, 0], [-2, 0], [0, 2], [0, -2], ...(m.kind === 'Ruong' ? [[0, 6], [4, 3], [-4, 3], [0, -4]] : [])]) { const q = g.near(m.p[0] - m.R[0][2] * d + a, m.p[1], m.p[2] - m.R[2][2] * d + b, 2, 3); toi ||= q >= 0 && S[q] >= 0; } if (!toi) xa.push(m.name); } ok(!xa.length, 'đi bộ tới được trước mặt mọi thứ phải bấm', list(xa));
}
console.log(bad ? `\n${bad} mục HỎNG` : '\nTẤT CẢ ĐẠT'); process.exit(bad ? 1 : 0);
