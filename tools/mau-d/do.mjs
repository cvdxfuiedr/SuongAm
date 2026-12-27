// đo tam giác / lượt vẽ khi cảnh đã ổn định: CUA=D node do.mjs [dựng.luau] (có tệp: dựng lại trước)
import { spawn } from 'node:child_process'; import fs from 'node:fs'; const D = import.meta.dirname + '/', ngu = s => new Promise(r => setTimeout(r, s)), tep = process.argv[2];
const goc = process.env.LOCALAPPDATA + '\\Roblox\\Versions\\', exe = fs.readdirSync(goc).map(v => goc + v + '\\StudioMCP.exe').find(f => fs.existsSync(f));
const p = spawn(exe, [], { stdio: ['pipe', 'pipe', 'ignore'] }); let buf = '', id = 0; const cho = new Map();
p.stdout.on('data', d => { buf += d; let i; while ((i = buf.indexOf('\n')) >= 0) { const l = buf.slice(0, i); buf = buf.slice(i + 1); try { const m = JSON.parse(l); cho.get(m.id)?.(m); } catch {} } });
const goi = (method, params) => new Promise(ok => { const n = ++id; cho.set(n, ok); p.stdin.write(JSON.stringify({ jsonrpc: '2.0', id: n, method, params }) + '\n'); });
await goi('initialize', { protocolVersion: '2025-03-26', capabilities: {}, clientInfo: { name: 'do', version: '1' } }); p.stdin.write('{"jsonrpc":"2.0","method":"notifications/initialized"}\n');
let S; for (let i = 0; i < 20 && !S; i++) { await ngu(500); const t = await goi('tools/call', { name: 'list_roblox_studios', arguments: {} }); try { S = JSON.parse(t.result.content[0].text).studios.find(e => e.file === `XemMau${process.env.CUA || ''}.rbxlx`)?.id; } catch {} }
const cc = async (n, a) => { const r = await goi('tools/call', { name: n, arguments: { studio_id: S, ...a } }); return (r.result?.content || []).map(c => c.text).join(' '); };
if (tep) { await cc('start_stop_play', { is_start: false }); await ngu(1500); console.log((await cc('execute_luau', { datamodel_type: 'Edit', timeout: 75, code: doc('chung.luau') + '\ndo\n' + doc(tep) + '\nend' })).split('\n').filter(l => /gộp|LỖI|rror/.test(l)).join('\n')); }
function doc(f) { return fs.readFileSync(D + f, 'utf8'); }
await cc('start_stop_play', { is_start: true }); await ngu(2500); console.log(await cc('execute_luau', { datamodel_type: 'Client', code: doc('do.luau') })); p.kill(); process.exit(0);
