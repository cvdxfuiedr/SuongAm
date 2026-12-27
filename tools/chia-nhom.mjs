// Chia các khối của một công trình thành K nhóm sao cho khối trong cùng nhóm ít cắm vào nhau nhất.
// Lý do: gộp hai khối cắm vào nhau thì Roblox cắt vụn mặt ở chỗ giao (khoảng 30 tam giác một khối), không chạm nhau thì chỉ 12. Hình nhìn không đổi.
const tr = (k, a) => [0, 1, 2].map(i => k.R[i][a]), dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2], cr = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
export function cham(p, q, e = 0.004) { const d = q.p.map((v, i) => v - p.p[i]), A = [0, 1, 2].map(i => tr(p, i)), B = [0, 1, 2].map(i => tr(q, i)), tach = L => { const n = Math.hypot(...L); if (n < 1e-6) return false; let r = 0; for (let i = 0; i < 3; i++) r += Math.abs(dot(A[i], L)) * p.s[i] / 2 + Math.abs(dot(B[i], L)) * q.s[i] / 2; return Math.abs(dot(d, L)) >= r - e * n; };
  for (let i = 0; i < 3; i++) if (tach(A[i]) || tach(B[i])) return false; for (const a of A) for (const b of B) if (tach(cr(a, b))) return false; return true; }
export function chiaNhom(khoi, K) { const n = khoi.length, ke = khoi.map(() => []), bk = khoi.map(k => Math.hypot(...k.s) / 2); let canh = 0;
  for (let i = 0; i < n; i++) for (let j = i + 1; j < n; j++) if (Math.hypot(...khoi[i].p.map((v, a) => v - khoi[j].p[a])) < bk[i] + bk[j] && cham(khoi[i], khoi[j])) { ke[i].push(j); ke[j].push(i); canh++; }
  const nh = new Array(n).fill(-1), dem = i => { const c = new Array(K).fill(0); for (const j of ke[i]) if (nh[j] >= 0) c[nh[j]]++; return c; }, thu = [...khoi.keys()].sort((a, b) => ke[b].length - ke[a].length || a - b);
  for (const i of thu) { const c = dem(i); nh[i] = c.indexOf(Math.min(...c)); }
  for (let v = 0; v < 40; v++) { let doi = 0; for (const i of thu) { const c = dem(i), m = Math.min(...c); if (c[nh[i]] > m) { nh[i] = c.indexOf(m); doi++; } } if (!doi) break; }
  return { nh, canh, con: ke.reduce((s, l, i) => s + l.filter(j => nh[j] === nh[i]).length, 0) / 2 }; }
