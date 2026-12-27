// Dựng rồi chụp một mẫu trong Studio, có xếp hàng: node tools/mau-d/chup.mjs <file .luau> <tên ảnh> [góc máy .json]
// góc máy: [{"mat":[x,y,z],"nhin":[x,y,z]}, ...]. KHONGDUNG=1: chỉ chụp lại (cảnh của người khác có thể đã thay, nên thường cứ dựng lại)
import { spawn, execFileSync } from 'node:child_process'; import fs from 'node:fs'; import path from 'node:path';
const D = import.meta.dirname, [tep, ten, may] = process.argv.slice(2), KHOA = path.join(D, '.khoa'), ngu = s => new Promise(r => setTimeout(r, s));
const het = Date.now() + 480000; for (;;) { try { fs.mkdirSync(KHOA); break; } catch { try { if (Date.now() - fs.statSync(KHOA).mtimeMs > 170000) { fs.rmdirSync(KHOA); continue; } } catch {} if (Date.now() > het) { console.log('Studio bận quá lâu'); process.exit(1); } await ngu(1500); } }
let p; const xong = m => { try { p?.kill(); } catch {} try { fs.rmdirSync(KHOA); } catch {} process.exit(m); }; process.on('SIGINT', () => xong(1)); process.on('SIGTERM', () => xong(1));
try {
  try { execFileSync('powershell', ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', path.join(D, 'hien.ps1')], { stdio: 'ignore' }); } catch {}
  const goc = process.env.LOCALAPPDATA + '\\Roblox\\Versions\\', exe = fs.readdirSync(goc).map(v => goc + v + '\\StudioMCP.exe').find(f => fs.existsSync(f));
  p = spawn(exe, [], { stdio: ['pipe', 'pipe', 'ignore'] }); let buf = '', id = 0; const cho = new Map();
  p.stdout.on('data', d => { buf += d; let i; while ((i = buf.indexOf('\n')) >= 0) { const l = buf.slice(0, i); buf = buf.slice(i + 1); try { const m = JSON.parse(l); cho.get(m.id)?.(m); } catch {} } });
  const goi = (method, params) => new Promise((ok, ko) => { const n = ++id; cho.set(n, ok); setTimeout(() => ko(new Error('hết giờ ' + method + ' ' + (params.name || ''))), 80000); p.stdin.write(JSON.stringify({ jsonrpc: '2.0', id: n, method, params }) + '\n'); });
  await goi('initialize', { protocolVersion: '2025-03-26', capabilities: {}, clientInfo: { name: 'xem-mau', version: '1' } }); p.stdin.write('{"jsonrpc":"2.0","method":"notifications/initialized"}\n');
  let S; for (let i = 0; i < 25 && !S; i++) { await ngu(600); const t = JSON.stringify(await goi('tools/call', { name: 'list_roblox_studios', arguments: {} })); S = (JSON.parse(JSON.parse(t).result.content[0].text).studios || []).find(e => e.file === `XemMau${process.env.CUA || ''}.rbxlx`)?.id; }
  if (!S) throw new Error('không thấy cửa sổ XemMau');
  const chay = async code => { const r = await goi('tools/call', { name: 'execute_luau', arguments: { code, datamodel_type: 'Edit', studio_id: S, timeout: 75 } }); return (r.result?.content || []).map(c => c.text).join('\n') || JSON.stringify(r); };
  if (!process.env.KHONGDUNG) console.log((await chay(fs.readFileSync(path.join(D, 'chung.luau'), 'utf8') + '\ndo\n' + fs.readFileSync(tep, 'utf8') + '\nend\nKHO.Parent = W\nlocal u, k = 0, 0 for _, x in KHO:GetDescendants() do if x:IsA("BasePart") then k += 1 end end\nprint("khối", k)')).slice(0, 3000));
  const g = may ? JSON.parse(fs.readFileSync(may, 'utf8')) : [{ mat: [0, 6, -70], nhin: [0, 14, 0] }]; await ngu(2500);
  for (let i = 0; i < g.length; i++) { const lan = async () => { const r = await goi('tools/call', { name: 'screen_capture', arguments: { capture_id: 'ScreenCapture_' + (i + 1), datamodel_type: 'Edit', studio_id: S, camera_position: g[i].mat, look_at_position: g[i].nhin } }); return r.result?.content?.find(c => c.type === 'image') || console.log(JSON.stringify(r).slice(0, 300)); }; if (!i) { await lan(); await ngu(2500); } const c = await lan(); if (c) { const f = path.join(D, `${ten}_${i + 1}.${c.mimeType.split('/')[1]}`); fs.writeFileSync(f, Buffer.from(c.data, 'base64')); console.log('ảnh', f); } }
} catch (e) { console.log('LỖI', e.message); xong(1); } xong(0);
