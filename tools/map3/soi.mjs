// Soi lỗi cú pháp các phần trước khi gửi vào Studio:  node tools/map3/soi.mjs dat khoi ...
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process'; import { thuVien } from './thu-vien.mjs';
const D = import.meta.dirname, nap = f => fs.readFileSync(path.join(D, f), 'utf8').replace(/^--@nap (.+)$/gm, (_, t) => nap(t.trim())); fs.mkdirSync('tmp/map3', { recursive: true });
for (const f of process.argv.slice(2)) { fs.writeFileSync('tmp/map3/soi.luau', thuVien() + '\ndo\n' + nap(f + '.luau') + '\nend\nreturn table.concat(LOG, "\\n")'); try { execFileSync('D:/tools/luau/luau-compile.exe', ['--null', 'tmp/map3/soi.luau'], { stdio: 'pipe' }); console.log(f, 'ổn'); } catch (e) { console.log(f, String(e.stderr) + e.stdout); } }
