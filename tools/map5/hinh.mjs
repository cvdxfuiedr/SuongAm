// Hình học chung cho mặt bằng Map 5. Vật: { t: loại, x, z, w, d, g: góc } hoặc { x, z, r } hoặc { doan: [[x,z],[x,z]], r } hoặc { vung: [[x,z]...] }. cao tính từ nền. di = không chặn người.
export const xa = (a, b) => Math.hypot(a.x - b.x, a.z - b.z)
export const trong = (x, z, v) => { let t = false; for (let i = 0, j = v.length - 1; i < v.length; j = i++) { const [a, b] = v[i], [c, d] = v[j]; if (b > z !== d > z && x < (c - a) * (z - b) / (d - b) + a) t = !t } return t }
export const xaDoan = (x, z, [a, b], [c, d]) => { const u = c - a, v = d - b, t = Math.max(0, Math.min(1, ((x - a) * u + (z - b) * v) / (u * u + v * v || 1))); return Math.hypot(x - a - u * t, z - b - v * t) }
export const xaMep = (x, z, v) => Math.min(...v.map((p, i) => xaDoan(x, z, p, v[(i + 1) % v.length])))
export const xaDuong = (x, z, d) => Math.min(...d.slice(1).map((q, i) => xaDoan(x, z, d[i], q)))
export const goc4 = (h, le = 0) => { const c = Math.cos(h.g || 0), s = Math.sin(h.g || 0); return [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(([a, b]) => { const u = a * (h.w / 2 + le), v = b * (h.d / 2 + le); return [h.x + u * c - v * s, h.z + u * s + v * c] }) }
// khoảng cách từ điểm tới vật, 0 hoặc âm = nằm trong
export const xaVat = (x, z, h) => {
  if (h.doan) return xaDoan(x, z, ...h.doan) - h.r
  if (h.vung) return trong(x, z, h.vung) ? -1 : xaMep(x, z, h.vung)
  if (h.w) { const c = Math.cos(h.g || 0), s = Math.sin(h.g || 0), a = x - h.x, b = z - h.z; return Math.hypot(Math.max(0, Math.abs(a * c + b * s) - h.w / 2), Math.max(0, Math.abs(b * c - a * s) - h.d / 2)) }
  return Math.hypot(x - h.x, z - h.z) - h.r
}
export const vien = h => h.doan ? [[...h.doan[0]], [...h.doan[1]], [(h.doan[0][0] + h.doan[1][0]) / 2, (h.doan[0][1] + h.doan[1][1]) / 2]] : h.vung ? h.vung : h.w ? goc4(h).flatMap((p, i, a) => [p, [(p[0] + a[(i + 1) % 4][0]) / 2, (p[1] + a[(i + 1) % 4][1]) / 2]]) : Array.from({ length: 12 }, (_, i) => [h.x + Math.cos(i * Math.PI / 6) * h.r, h.z + Math.sin(i * Math.PI / 6) * h.r])
export const cach = (a, b) => Math.min(...vien(a).map(p => xaVat(...p, b)), ...vien(b).map(p => xaVat(...p, a)))
export const doi = (h, x, z) => ({ ...h, ...(h.x == null ? {} : { x: h.x + x, z: h.z + z }), ...(h.doan ? { doan: h.doan.map(p => [p[0] + x, p[1] + z]) } : {}), ...(h.vung ? { vung: h.vung.map(p => [p[0] + x, p[1] + z]) } : {}) })
export const tron = (r, n, x = 0, z = 0, lech = 0) => Array.from({ length: n }, (_, i) => { const a = (i + lech) / n * Math.PI * 2; return [x + Math.cos(a) * r, z + Math.sin(a) * r] })
export const cung = (r1, r2, a1, a2, n = 8) => { const k = (r, i) => { const a = (a1 + (a2 - a1) * i / n) * Math.PI / 180; return [Math.cos(a) * r, Math.sin(a) * r] }; return [...Array(n + 1).keys()].map(i => k(r1, i)).concat([...Array(n + 1).keys()].reverse().map(i => k(r2, i))) }
export const CAP = [[0, 1], [0, 2], [0, 3], [1, 2], [1, 3], [2, 3]]
// độ cao mặt đất ở một điểm, chưa tính vật. lo = hai phường đang lộ
export function dat(m, x, z, lo) {
  for (const i of lo) { const p = m.phuong[i]; if (Math.abs(x - p.x) > 365 || Math.abs(z - p.z) > 345 || !trong(x, z, p.vien)) continue
    let c = p.cao; if (p.kenh) { const d = xaDuong(x, z, p.kenh.diem); if (d < p.kenh.rong / 2) c -= p.kenh.sau * Math.min(1, (p.kenh.rong / 2 - d) / 10) }
    for (const d of p.doc) { const [a, b] = d.diem; if (xaDoan(x, z, a, b) > d.rong / 2) continue; const u = b[0] - a[0], v = b[1] - a[1], t = ((x - a[0]) * u + (z - a[1]) * v) / (u * u + v * v); if (t >= 0 && t <= 1) c = Math.max(c, d.caoDau + (d.caoCuoi - d.caoDau) * t) }
    return c }
  let c = 0
  for (const g of m.go) { const d = g.vuong ? Math.max(Math.abs(x - g.x), Math.abs(z - g.z)) : g.doan ? xaDoan(x, z, ...g.doan) : Math.hypot(x - g.x, z - g.z); if (d < g.ngoai) { const t = Math.min(1, (g.ngoai - d) / (g.ngoai - g.trong)); c += g.cao * (g.em ? (1 - Math.cos(t * Math.PI)) / 2 : t) } }
  return c
}
