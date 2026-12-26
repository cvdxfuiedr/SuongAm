// Mặt đất Map 1: đồi, đồng, đường, núi bằng Terrain của Roblox. tools/tao-map1.mjs gọi file này, không chạy riêng.
// cao(x, z) = độ cao mặt đất; vatLieu = loại đất; ghiLuoi() = byte SmoothGrid để Rojo ghi vào Terrain / TerrainRegion.
const VL = { Grass: 2, Slate: 3, Sand: 6, Rock: 8, Mud: 12, Basalt: 13, Ground: 14, Cobblestone: 17, LeafyGrass: 19, Limestone: 21, Pavement: 22 };
export const MAU_DAT = { Grass: [126, 122, 84], LeafyGrass: [136, 120, 80], Ground: [90, 80, 68], Mud: [66, 56, 48], Rock: [46, 38, 33], Slate: [44, 37, 33], Basalt: [36, 31, 29], Cobblestone: [98, 95, 94], Sand: [112, 102, 88], Limestone: [56, 47, 41], Pavement: [132, 116, 104] };
const kep = (v, a = 0, b = 1) => Math.max(a, Math.min(b, v)), em = (a, b, v) => { const t = kep((v - a) / (b - a)); return t * t * (3 - 2 * t); };
const bam = (i, j, s) => { let h = Math.imul(i, 374761393) + Math.imul(j, 668265263) + Math.imul(s, 1274126177) | 0; h = Math.imul(h ^ h >>> 13, 1274126177); return ((h ^ h >>> 16) >>> 0) / 4294967296; };
const on = (x, z, s) => { const i = Math.floor(x), j = Math.floor(z), u = x - i, v = z - j, a = u * u * (3 - 2 * u), b = v * v * (3 - 2 * v); return (bam(i, j, s) * (1 - a) + bam(i + 1, j, s) * a) * (1 - b) + (bam(i, j + 1, s) * (1 - a) + bam(i + 1, j + 1, s) * a) * b; }; // 0..1
const nhieu = (x, z, s, n = 3) => { let t = 0, w = 1, c = 0; for (let k = 0; k < n; k++) { t += on(x, z, s + k) * w; c += w; w *= 0.5; x *= 2.03; z *= 2.03; } return t / c; };
const doanXa = (x, z, [a, b, w]) => { const u = b[0] - a[0], v = b[1] - a[1], t = kep(((x - a[0]) * u + (z - a[1]) * v) / (u * u + v * v)); return Math.hypot(a[0] + u * t - x, a[1] + v * t - z) - w / 2; };

// duong, pho: [[a, b, rộng]...]; phang: [[x, z, bán kính]...] giữ cao 0; san: sân boss [[x, z]...]; chay: làng cháy [x, z, bán kính]
export function taoDat({ duong, pho, phang, san, chay, xaTuong, trongThanh }) {
  const doi = []; // [x, z, bán kính, cao]
  const ngoaiRia = (x, z) => Math.max(Math.abs(x) - 1275, Math.abs(z) - 1275, Math.hypot(x, z) - 1555); // núi quanh rìa: > -92 là chân núi
  const gan = l => { const o = new Map(), C = 100; l.forEach(e => { const [a, b, w] = e, q = w / 2 + 60; for (let i = Math.floor((Math.min(a[0], b[0]) - q) / C); i <= (Math.max(a[0], b[0]) + q) / C; i++) for (let j = Math.floor((Math.min(a[1], b[1]) - q) / C); j <= (Math.max(a[1], b[1]) + q) / C; j++) { const k = i * 1000 + j; o.has(k) ? o.get(k).push(e) : o.set(k, [e]); } }); return (x, z) => { let m = 60; for (const e of o.get(Math.floor(x / C) * 1000 + Math.floor(z / C)) || []) m = Math.min(m, doanXa(x, z, e)); return m; }; };
  const xaDuong = gan(duong), xaPho = gan(pho);
  // 0 = phải phẳng, 1 = được nhấp nhô
  const mem = (x, z) => { if (trongThanh(x, z)) return 0; let m = em(26, 80, xaTuong(x, z)) * (0.12 + 0.88 * em(2, 34, xaDuong(x, z))); if (!m) return 0; for (const [a, b, q] of phang) { const d = Math.hypot(a - x, b - z); if (d < q + 45) m *= em(q, q + 45, d); } return m; };
  const tinh = (x, z) => {
    const e = ngoaiRia(x, z); let h = 0; const k = mem(x, z);
    if (k) { h = k * (nhieu(x / 95, z / 95, 11) * 7 + nhieu(x / 26, z / 26, 21, 2) * 1.6); }
    if (k > 0.01) for (const [a, b, q, c] of doi) { const d = Math.hypot(a - x, b - z); if (d > q * 1.25) continue; const f = d / (q * (0.8 + 0.4 * nhieu(x / 40, z / 40, 31, 2))); if (f < 1) h = Math.max(h, h * 0.5 + c * Math.min(1, k * 1.4) * (1 - em(0, 1, f)) + 0.6 * nhieu(x / 12, z / 12, 41, 2) * (1 - f)); }
    if (e > -100) { // vách núi: dốc đứng ngay sau tường chặn vô hình, đỉnh lởm chởm
      const lech = (nhieu(x / 60, z / 60, 51) - 0.5) * 34, t = e + 92 + lech, ph = phang.reduce((m, [a, b, q]) => Math.min(m, em(q - 2, q + 22, Math.hypot(a - x, b - z))), 1), gay = 1 - Math.abs(nhieu(x / 120, z / 120, 61, 4) * 2 - 1), dinh = 55 + 175 * gay ** 1.6 + 70 * nhieu(x / 300, z / 300, 71, 2), bac = nhieu(x / 22, z / 22, 81, 2);
      if (t > 0) h = Math.max(h, ph * (em(0, 34, t) * (34 + 30 * bac) + em(24, 165, t) * dinh * (0.72 + 0.5 * bac)));
    }
    return h;
  };
  const nho = new Map(), cao = (x, z) => tinh(x, z);
  const luoiCao = (i, j) => { const k = i * 100000 + j; let v = nho.get(k); if (v === undefined) nho.set(k, v = tinh(i * 4, j * 4)); return v; };
  const doc = (x, z) => { const i = Math.round(x / 4), j = Math.round(z / 4); return Math.hypot(luoiCao(i + 1, j) - luoiCao(i - 1, j), luoiCao(i, j + 1) - luoiCao(i, j - 1)) / 8; };
  const vatLieu = (x, z, h, s) => {
    const e = ngoaiRia(x, z), n = nhieu(x / 70, z / 70, 101), m = nhieu(x / 17, z / 17, 111, 2), lon = (m - 0.5) * 9;
    if (e > -84 && (h > 5 || s > 0.8)) return s > 1.1 ? (m > 0.6 ? 'Basalt' : 'Rock') : h < 40 ? 'Ground' : m > 0.55 ? 'Ground' : 'Rock';
    for (const [a, b] of san) { const d = Math.hypot(a - x, b - z) + lon; if (d < 92) { const g = Math.hypot(a - x, b - z); return d > 84 && m > 0.5 ? 'Ground' : g < 15 ? 'Pavement' : Math.abs(g - 56) < 4 ? 'Pavement' : m > 0.68 ? 'Mud' : 'Cobblestone'; } }
    if (chay && Math.hypot(chay[0] - x, chay[1] - z) + lon * 2 < chay[2]) return m > 0.55 ? 'Basalt' : 'Mud';
    if (trongThanh(x, z)) { const p = xaPho(x, z); if (p + lon * 0.3 < 3.5) return m > 0.74 ? 'Mud' : 'Cobblestone'; if (p + lon < 8) return 'Mud'; if (Math.hypot(x, z) < 200 + lon) return m > 0.6 ? 'Ground' : 'Cobblestone'; return n > 0.55 ? 'Mud' : m > 0.6 ? 'Grass' : 'Ground'; }
    const p = xaDuong(x, z); if (p + lon * 0.5 < -2) return m > 0.42 ? 'Ground' : 'Mud'; if (p + lon < 3) return m > 0.5 ? 'Mud' : 'Ground';
    if (s > 0.62) return 'Rock'; const t = xaTuong(x, z); if (t + lon * 2 < 26) return m > 0.55 ? 'Mud' : 'Ground';
    if (h > 14 && m > 0.45) return 'Ground'; return n > 0.6 ? 'Ground' : n > 0.5 ? (m > 0.5 ? 'Ground' : 'Ground') : n > 0.36 ? 'Grass' : m > 0.55 ? 'Ground' : 'Grass';
  };
  // ô 4 stud, khối 32 ô. Mặt đất Roblox dựng cao hơn mức ghi 2 stud (đo trong Studio), nên ghi thấp xuống 2
  const DAY = -16, NUA = 12;
  function ghiLuoi() {
    const N = NUA * 64, H = new Float32Array(N * N), S = new Float32Array(N * N), M = new Uint8Array(N * N); let dinh = 0, dem = {};
    const at = i => (i - N / 2) * 4 + 2;
    for (let i = 0; i < N; i++) for (let j = 0; j < N; j++) { const x = at(i), z = at(j); H[i * N + j] = ngoaiRia(x, z) > 112 ? DAY - 9 : tinh(x, z); }
    for (let i = 0; i < N; i++) for (let j = 0; j < N; j++) { const k = i * N + j, h = H[k]; if (h < DAY) continue; const a = H[Math.min(N - 1, i + 1) * N + j], b = H[Math.max(0, i - 1) * N + j], c = H[i * N + Math.min(N - 1, j + 1)], d = H[i * N + Math.max(0, j - 1)]; S[k] = Math.min(4, Math.hypot(Math.max(a, DAY) - Math.max(b, DAY), Math.max(c, DAY) - Math.max(d, DAY)) / 8); const v = vatLieu(at(i), at(j), h, S[k]); M[k] = VL[v]; dem[v] = (dem[v] || 0) + 1; dinh = Math.max(dinh, h); }
    const ra = [Buffer.from([1, 5])], cu = [0, 0, 0], o = (X, Y, Z) => { const h = H[X * N + Z] - 2; if (h < DAY - 6) return 0; const y = Y * 4; if (y < DAY) return 0; const f = kep((h - y - 2) / (4 * Math.sqrt(1 + S[X * N + Z] ** 2)) + 0.5), q = Math.round(Math.round(f * 32) * 255 / 32); return q ? q << 8 | (h - y > 8 + S[X * N + Z] * 8 ? VL.Rock : M[X * N + Z]) : 0; }; // chôn sâu thì một loại đá: không ai thấy, file nhẹ hơn nhiều
    for (let cx = -NUA; cx < NUA; cx++) for (let cy = -1; cy <= Math.floor(dinh / 128); cy++) for (let cz = -NUA; cz < NUA; cz++) {
      const b = []; let truoc = -1, n = 0, co = false; const xa = () => { if (!n) return; const m = truoc & 255, q = truoc >> 8, day = truoc === 0 || q === 255; b.push(m | (day ? 0 : 64) | (n > 1 ? 128 : 0)); if (!day) b.push(q); if (n > 1) b.push(n - 1); };
      for (let y = 0; y < 32; y++) for (let z = 0; z < 32; z++) for (let x = 0; x < 32; x++) { const v = o((cx + NUA) * 32 + x, cy * 32 + y, (cz + NUA) * 32 + z); if (v) co = true; if (v === truoc && n < 256) n++; else { xa(); truoc = v; n = 1; } } xa(); if (!co) continue;
      const d = Buffer.alloc(12), p = [cx, cy, cz]; p.forEach((v, i) => { const t = Buffer.alloc(4); t.writeInt32BE(v - cu[i]); for (let k = 0; k < 4; k++) d[k * 3 + i] = t[k]; cu[i] = v; }); ra.push(d, Buffer.from(b)); }
    return { luoi: Buffer.concat(ra), dem, dinh };
  }
  return { doi, cao, ngoaiRia, doc, mem, vatLieu, xaDuong, ghiLuoi };
}
