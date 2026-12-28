// Xem hình game mà không cần bật Studio lên màn hình.
// 1) tools\\autotest.ps1 -Phan xem1   (Studio chạy ẩn, in ra log: máy quay, khối động, giao diện)
// 2) node tools/xem-canh.mjs xem1     (Blender dựng 3D, Edge ẩn vẽ giao diện đè lên; ảnh ra tmp/canh/)
// Là ảnh dựng lại: ánh sáng, khói, áo quần nhân vật khác game thật. Vị trí, cỡ, màu, chữ thì đúng.
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync, execFile } from 'node:child_process'; import { promisify } from 'node:util';
const root = path.resolve(import.meta.dirname, '..'), [phan, ...only] = process.argv.slice(2), dir = path.join(root, 'tmp', 'canh'); fs.mkdirSync(dir, { recursive: true });
const logs = fs.readFileSync(path.join(root, 'tmp', `autotest${phan}.txt`), 'utf8').match(/LOG=(.+\.log)/)[1].split(/(?<=\.log) /), got = {}; // nhiều người: mỗi tiến trình 1 log
for (const m of logs.map(l => fs.readFileSync(l, 'utf8')).join('\n').matchAll(/\[CANH\] (\S+) (\d+)\/(\d+) (.*)/g)) (got[m[1]] ||= [])[+m[2] - 1] = m[4].replace(/\r$/, '');
const names = Object.keys(got).filter(n => !only.length || only.some(o => n.startsWith(o))), file = (n, e) => path.join(dir, `${phan}-${n}${e}`), data = {};
for (const n of names) { data[n] = JSON.parse(got[n].join('')); fs.writeFileSync(file(n, '.json'), JSON.stringify(data[n])); }
const go = promisify(execFile), half = Math.ceil(names.length / 2), t0 = Date.now();
await Promise.all([names.slice(0, half), names.slice(half)].filter(l => l.length).map(l => go('D:\\tools\\Blender\\blender.exe', ['-b', '-P', path.join(root, 'tools/xem-anh-map.py'), '--', 'canh', ...l.map(n => file(n, '.json'))], { maxBuffer: 1e8 })));
// chữ: đúng font Nunito của game, lấy trong thư mục Roblox (Georgia, Edge thiếu chữ hai dấu nên "CẤP" ra rời dấu)
const phienBan = 'D:/Roblox/Versions', ttf = fs.existsSync(phienBan) && fs.readdirSync(phienBan).map(v => `${phienBan}/${v}/content/fonts/Nunito-Regular.ttf`).find(p => fs.existsSync(p));
const font = ttf ? `<style>@font-face{font-family:Nunito;src:url(data:font/ttf;base64,${fs.readFileSync(ttf).toString('base64')})}</style>` : '';
const rgba = (c, t) => `rgba(${c},${1 - t})`, esc = s => s.replace(/<[^>]+>/g, '').replace(/&/g, '&amp;').replace(/</g, '&lt;');
for (const n of names) {
  const d = data[n], [w, h] = d.view; let html = '', base = [[0, 0]];
  for (const g of d.gui) {
    if (g.stop) { html += '</div>'; base.pop(); continue; }
    const [bx, by] = base.at(-1), al = { Left: 'flex-start', Right: 'flex-end', Center: 'center', Top: 'flex-start', Bottom: 'flex-end' };
    const box = `position:absolute;left:${g.x - bx}px;top:${g.y - by}px;width:${g.w}px;height:${g.h}px;border-radius:${g.r || 0}px;transform:rotate(${g.rot || 0}deg);`;
    html += `<div style="${box}background:${rgba(g.bg, g.bt)};${g.line ? `box-shadow:0 0 0 ${g.line[2]}px ${rgba(g.line[0], g.line[1])};` : ''}${g.clip ? 'overflow:hidden;' : ''}">`;
    if (g.text) html += `<div style="position:absolute;inset:0;display:flex;justify-content:${al[g.ax]};align-items:${al[g.ay]};text-align:${g.ax.toLowerCase()};color:${rgba(g.tc, g.tt)};font-size:${g.ts * 0.82}px;line-height:1.15;white-space:${g.wrap ? 'pre-wrap' : 'pre'}">${esc(g.text)}</div>`;
    if (g.clip) base.push([g.x, g.y]); else html += '</div>';
  }
  const img = fs.readFileSync(file(n, '-3d.png')).toString('base64');
  fs.writeFileSync(file(n, '.html'), `<meta charset=utf8>${font}<body style="margin:0;overflow:hidden;font-family:Nunito,'Segoe UI',sans-serif;font-weight:800"><div style="position:relative;width:${w}px;height:${h}px;background:url(data:image/png;base64,${img}) 0 0/100% 100%;overflow:hidden">${html}</div>`);
}
for (let i = 0; i < names.length; i += 3) await Promise.all(names.slice(i, i + 3).map((n, k) => { const [w, h] = data[n].view; return go('C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe', ['--headless=new', '--disable-gpu', '--mute-audio', '--no-first-run', '--hide-scrollbars', `--user-data-dir=D:\\tools\\tmp\\edge-an${k}`, `--window-size=${Math.ceil(w)},${Math.ceil(h)}`, `--screenshot=${file(n, '.png')}`, 'file:///' + file(n, '.html').replace(/\\/g, '/')]); }));
for (const n of names) for (const e of ['.html', '-3d.png']) fs.rmSync(file(n, e));
console.log(names.map(n => file(n, '.png')).join('\n'), `\n${((Date.now() - t0) / 1000).toFixed(0)} giây`);
