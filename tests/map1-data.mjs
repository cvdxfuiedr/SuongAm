// Map1Data.luau phải khớp bo-cuc.json
import { spawnSync } from 'node:child_process';
import path from 'node:path';
const r = spawnSync(process.execPath, [path.join(import.meta.dirname, '../tools/map1/xuat-bo-cuc.mjs'), '--kiem'], { encoding: 'utf8' });
console.log((r.stdout + r.stderr).trim()); process.exit(r.status);
