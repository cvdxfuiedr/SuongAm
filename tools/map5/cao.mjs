// Cao mặt đất thật của khối thô (đất Terrain). Khác hinh.mjs/dat ở chỗ: phường luôn là hố thật, cát vùi là tấm riêng dâng lên; dưới dốc đất lõm để khối dốc phủ lên;
// quanh map là vách cát; ngoài phường có gợn cát nhẹ. cao.luau là bản Luau của đúng hàm này, kiem-cao.mjs so hai bản.
import { xaMep, trong, xaDuong, xaDoan } from './hinh.mjs'
export const MATCAT = -.5
export function H(m, x, z) {
  for (const p of m.phuong) { if (Math.abs(x - p.x) > 385 || Math.abs(z - p.z) > 365) continue
    for (const d of p.doc) { const [a, b] = d.diem, u = b[0] - a[0], v = b[1] - a[1], l = Math.hypot(u, v), t = ((x - a[0]) * u + (z - a[1]) * v) / l, n = Math.abs((z - a[1]) * u - (x - a[0]) * v) / l; if (t > 0 && t < l && n < d.rong / 2 + 2) return Math.max(p.cao, p.cao * t / l - 1.4) }
    const k = trong(x, z, p.vien); if (k || xaMep(x, z, p.vien) < 2) { let c = p.cao; if (p.kenh) { const d = xaDuong(x, z, p.kenh.diem); if (d < p.kenh.rong / 2) c -= p.kenh.sau * Math.min(1, (p.kenh.rong / 2 - d) / 10) } return c } }
  const e = xaMep(x, z, m.vien); if (!trong(x, z, m.vien)) return Math.min(64, 10 + e * 3) + 7 * Math.sin(x / 61) * Math.sin(z / 47)
  let c = 0; for (const g of m.go) { const d = g.vuong ? Math.max(Math.abs(x - g.x), Math.abs(z - g.z)) : g.doan ? xaDoan(x, z, ...g.doan) : Math.hypot(x - g.x, z - g.z); if (d < g.ngoai) { const t = Math.min(1, (g.ngoai - d) / (g.ngoai - g.trong)); c += g.cao * (g.em ? (1 - Math.cos(t * Math.PI)) / 2 : t) } }
  return c
}
