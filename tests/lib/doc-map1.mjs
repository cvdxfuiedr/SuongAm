// Đọc cảnh Map 1 (art/Map1_Canh.rbxm) và lưới độ cao đất (Map1Cao), dựng lưới đi bộ. Dùng chung cho map-lon, ban-do, su-kien, dia-diem, sanh.mjs
// Terrain là voxel nên không đọc thẳng: lấy lưới 40 stud đã đo trong Studio, chỗ có mốc thì lấy đúng độ cao của mốc. Vách đất dốc chỉ đúng tương đối,
// phần đi bộ thật do bài Studio chayM1, chayMap kiểm. Khối Union không đọc được hình: chỉ có hộp bao, không tính là tường.
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
import { root, tmp, plans, ext, line, turn } from './doc-map.mjs';
const FILE = path.join(root, 'art', 'Map1_Canh.rbxm'), num = (s, k) => +s.match(new RegExp(`<${k}>([^<]*)<`))[1];
// danh sách khối: { name, cls, p, R, s, col, tr }. Lần đầu mất vài giây, sau đó đọc bản gọn trong tmp/map
export function canh() {
  const st = fs.statSync(FILE), gon = path.join(tmp, `map1-${st.size}-${Math.round(st.mtimeMs)}.json`); if (fs.existsSync(gon)) return JSON.parse(fs.readFileSync(gon, 'utf8'));
  const me = path.join(tmp, 'map1-' + process.pid), pj = me + '.project.json', xml = me + '.rbxmx'; fs.writeFileSync(pj, JSON.stringify({ name: 'Doc', tree: { $className: 'Folder', Map1: { $path: FILE } } }));
  execFileSync('D:\\tools\\rojo\\rojo.exe', ['build', pj, '-o', xml], { stdio: 'pipe' }); const t = fs.readFileSync(xml, 'latin1'), out = []; fs.rmSync(xml); fs.rmSync(pj);
  for (const m of t.matchAll(/<Item class="(Part|WedgePart|CornerWedgePart|UnionOperation|MeshPart|SpawnLocation)" referent="[^"]*">\s*<Properties>([\s\S]*?)<\/Properties>/g)) {
    const x = m[2], cf = x.match(/<CoordinateFrame name="CFrame">([\s\S]*?)<\/CoordinateFrame>/)[1], s = x.match(/<Vector3 name="[sS]ize">([\s\S]*?)<\/Vector3>/)?.[1]; if (!s) continue;
    out.push({ name: Buffer.from(x.match(/<string name="Name">([^<]*)</)[1], 'latin1').toString('utf8'), cls: m[1], p: ['X', 'Y', 'Z'].map(k => +num(cf, k).toFixed(3)), R: [0, 1, 2].map(i => [0, 1, 2].map(j => +num(cf, `R${i}${j}`).toFixed(5))), s: ['X', 'Y', 'Z'].map(k => +num(s, k).toFixed(3)), col: /name="CanCollide">true/.test(x), tr: +(x.match(/name="Transparency">([^<]*)</)?.[1] ?? 0), shape: +(x.match(/<token name="shape">(\d+)/i)?.[1] ?? 1) });
  }
  fs.writeFileSync(me + '.json', JSON.stringify(out)); fs.renameSync(me + '.json', gon); return out;
}
export const tuong = l => l.filter(p => p.col && p.cls !== 'UnionOperation' && p.cls !== 'MeshPart');
// độ cao đất tại (x, z) theo lưới Map1Cao
const LUOI = (() => { const t = fs.readFileSync(path.join(root, 'src/shared/Map1Cao.luau'), 'utf8'), so = k => +t.match(new RegExp(`\\b${k} = (\\d+)`))[1], h = [...t.matchAll(/^\t("(?:[^"\\]|\\.)*"),$/gm)].map(m => JSON.parse(m[1])); return { N: so('N'), B: so('BUOC'), G: so('GOC'), h }; })();
const nut = (i, k) => LUOI.h[Math.max(0, Math.min(LUOI.N - 1, k))].charCodeAt(Math.max(0, Math.min(LUOI.N - 1, i))) - LUOI.G;
export function dat(x, z) { const u = (x + 1800) / LUOI.B, v = (z + 1800) / LUOI.B, i = Math.floor(u), k = Math.floor(v), a = u - i, b = v - k; return (nut(i, k) * (1 - a) + nut(i + 1, k) * a) * (1 - b) + (nut(i, k + 1) * (1 - a) + nut(i + 1, k + 1) * a) * b; }
// mốc của một trận, giống BoCuc dựng: { name, kind, p, R, o hoặc d }. nen: hàm tra khối để chọn hướng rương quay ra chỗ trống
export function moc(plan, D, nen) {
  const out = [], add = (kind, i, x, y, z, yaw, more) => out.push({ name: kind + i, kind, p: [x, y, z], yaw, R: turn(yaw), ...more });
  for (const k of ['SanBoss', 'XuatPhat']) for (const d of D[k]) add(k, d.i, d.x, d.cao, d.z, 0, { d });
  for (const o of plan.o) add(o.loai, o.i, o.x, o.y, o.z, o.yaw, { o });
  for (const d of D.Ruong) { let best = -1, yaw = 0; for (let a = 0; a < 360; a += 45) { let g = 1; const dx = -Math.sin(a * Math.PI / 180), dz = -Math.cos(a * Math.PI / 180); while (g < 10 && !nen(d.x + dx * g, d.z + dz * g).some(p => { const c = line(p, d.x + dx * g, d.z + dz * g); return c && c[0] < d.cao + 4 && c[1] > d.cao + 1.5; })) g++; if (g > best) { best = g; yaw = a; } } add('Ruong', d.i, d.x, d.cao, d.z, yaw, { d, mo: best }); }
  return out;
}
// tra nhanh khối quanh một chỗ
export function tra(l, Z = 24, r = 2) { const m = new Map(); for (const p of l) { const e = ext(p); for (let i = Math.floor((p.p[0] - e[0] - r) / Z); i <= Math.floor((p.p[0] + e[0] + r) / Z); i++) for (let k = Math.floor((p.p[2] - e[2] - r) / Z); k <= Math.floor((p.p[2] + e[2] + r) / Z); k++) { const h = i * 10007 + k; (m.get(h) || m.set(h, []).get(h)).push(p); } } return (x, z) => m.get(Math.floor(x / Z) * 10007 + Math.floor(z / Z)) || []; }
export { root, tmp, plans, ext, line, turn };
