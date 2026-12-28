// Hàm hình học dùng chung cho mặt bằng Map 3. Điểm là [x, z], x sang đông, z xuống nam.
export const kc = (a, b) => Math.hypot(a[0] - b[0], a[1] - b[1]);
export const trong = (x, z, p) => { let c = false; for (let i = 0, j = p.length - 1; i < p.length; j = i++) { const [a, b] = p[i], [u, v] = p[j]; if (b > z !== v > z && x < (u - a) * (z - b) / (v - b) + a) c = !c; } return c; };
export const xaDoan = (x, z, a, b) => { const u = b[0] - a[0], v = b[1] - a[1], L = u * u + v * v, t = L ? Math.max(0, Math.min(1, ((x - a[0]) * u + (z - a[1]) * v) / L)) : 0; return Math.hypot(a[0] + u * t - x, a[1] + v * t - z); };
export const xaDuong = (x, z, p) => { let m = 1e9; for (let i = 0; i + 1 < p.length; i++) m = Math.min(m, xaDoan(x, z, p[i], p[i + 1])); return m; };
export const dai = p => p.slice(1).reduce((s, q, i) => s + kc(q, p[i]), 0);
export const tron = p => p.map(q => q.map(Math.round));
export const uon = (p, n = 8, kin = false) => { const N = p.length, o = [], g = i => kin ? p[(i + N) % N] : p[Math.max(0, Math.min(N - 1, i))]; for (let i = 0; i < (kin ? N : N - 1); i++) { const a = g(i - 1), b = g(i), c = g(i + 1), d = g(i + 2); for (let k = 0; k < n; k++) { const t = k / n; o.push([0, 1].map(e => 0.5 * (2 * b[e] + (c[e] - a[e]) * t + (2 * a[e] - 5 * b[e] + 4 * c[e] - d[e]) * t * t + (3 * b[e] - a[e] - 3 * c[e] + d[e]) * t ** 3))); } } if (!kin) o.push(p.at(-1)); return o; };
export const rai = (p, b) => { const o = [p[0]]; for (let i = 0; i + 1 < p.length; i++) { const n = Math.max(1, Math.ceil(kc(p[i], p[i + 1]) / b)); for (let k = 1; k <= n; k++) o.push([0, 1].map(e => p[i][e] + (p[i + 1][e] - p[i][e]) * k / n)); } return o; };
export const vong = (x, z, r, meo = 0, k = 5, n = 24) => tron(Array.from({ length: n }, (_, i) => { const a = i * 2 * Math.PI / n, R = r + meo * Math.sin(k * a + x); return [x + Math.cos(a) * R, z + Math.sin(a) * R]; }));
// dải rộng w quanh đường cong
export const dai2 = (p, w) => { const c = uon(p, 10), L = [], R = []; c.forEach((q, i) => { const a = c[Math.max(0, i - 1)], b = c[Math.min(c.length - 1, i + 1)], l = kc(a, b) || 1, u = (b[0] - a[0]) / l, v = (b[1] - a[1]) / l; L.push([q[0] + v * w / 2, q[1] - u * w / 2]); R.push([q[0] - v * w / 2, q[1] + u * w / 2]); }); return { tam: tron(c), vung: tron([...L, ...R.reverse()]) }; };
