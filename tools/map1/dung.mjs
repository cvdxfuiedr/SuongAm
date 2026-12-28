// Dựng một hay nhiều phần của Map 1 trong Studio rồi chụp:
//   node tools/map1/dung.mjs <cửa sổ> <phần,phần|-> [tên ảnh] [góc máy.json]        ví dụ: node tools/map1/dung.mjs XemMap1 troi,cong tmp/map1/cong tools/map1/cong.json
// Phần là tools/map1/<phần>.luau, chạy sau thư viện (thu-vien.mjs). "-" = chỉ chụp. LUU=1: lưu file place. Góc máy: [{"mat":[x,y,z],"nhin":[x,y,z]}]
import { spawn, execFileSync } from 'node:child_process'; import fs from 'node:fs'; import path from 'node:path'; import { pathToFileURL } from 'node:url';
// THU_MUC: thư mục phần của map khác (tools/map2/dung.mjs đặt sẵn), có thu-vien.mjs riêng
const GOC = process.env.THU_MUC || import.meta.dirname, { thuVien } = await import(pathToFileURL(path.join(GOC, 'thu-vien.mjs')).href);
// Trong một phần: "--@chep tệp | từ đâu | tới trước đâu" chép đoạn mã của phần khác; "--@json tệp | tên biến" đọc bảng số; "--@nap tệp" chèn cả tệp
const tep = f => fs.readFileSync(path.join(GOC, f), 'utf8').replace(/\r\n/g, '\n');
const docPhan = f => tep(f).replace(/^--@(chep|json|nap) (.+)$/gm, (_, k, t) => { if (k === 'nap') return docPhan(t.trim()); const [a, b, c] = t.split(' | ').map(x => x.trim()), s = tep(a);
  if (k === 'json') return 'local ' + b + ' = game:GetService("HttpService"):JSONDecode([==[' + JSON.stringify(JSON.parse(s)) + ']==])'; const i = s.indexOf(b), j = s.indexOf(c, i); if (i < 0 || j < 0) throw Error('không thấy đoạn ' + t); return s.slice(i, j); });
const D = import.meta.dirname, [CUA, phan, anh, may] = process.argv.slice(2), ngu = s => new Promise(r => setTimeout(r, s)), KHOA = path.join(D, '.khoa-' + CUA);
for (const het = Date.now() + 100000; ;) { try { fs.mkdirSync(KHOA); break; } catch { try { if (Date.now() - fs.statSync(KHOA).mtimeMs > 170000) { fs.rmdirSync(KHOA); continue; } } catch {} if (Date.now() > het) { console.log('cửa sổ đang bận'); process.exit(1); } await ngu(1000); } }
let p; const xong = m => { try { p?.kill(); } catch {} try { fs.rmdirSync(KHOA); } catch {} process.exit(m); };
try {
  try { execFileSync('powershell', ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', path.join(D, 'hien.ps1'), CUA], { stdio: 'ignore' }); } catch {}
  const goc = process.env.LOCALAPPDATA + '\\Roblox\\Versions\\', exe = fs.readdirSync(goc).map(v => goc + v + '\\StudioMCP.exe').find(f => fs.existsSync(f));
  p = spawn(exe, [], { stdio: ['pipe', 'pipe', 'ignore'] }); let buf = '', id = 0; const cho = new Map();
  p.stdout.on('data', d => { buf += d; let i; while ((i = buf.indexOf('\n')) >= 0) { const l = buf.slice(0, i); buf = buf.slice(i + 1); try { const m = JSON.parse(l); cho.get(m.id)?.(m); } catch {} } });
  const goi = (method, params) => new Promise((ok, ko) => { const n = ++id; cho.set(n, ok); setTimeout(() => ko(new Error('hết giờ ' + method + ' ' + (params.name || ''))), 110000); p.stdin.write(JSON.stringify({ jsonrpc: '2.0', id: n, method, params }) + '\n'); });
  await goi('initialize', { protocolVersion: '2025-03-26', capabilities: {}, clientInfo: { name: 'map1', version: '1' } }); p.stdin.write('{"jsonrpc":"2.0","method":"notifications/initialized"}\n');
  let S; for (let i = 0; i < 25 && !S; i++) { await ngu(500); try { S = JSON.parse((await goi('tools/call', { name: 'list_roblox_studios', arguments: {} })).result.content[0].text).studios.find(e => e.file === CUA + '.rbxlx')?.id; } catch {} }
  if (!S) throw new Error('không thấy cửa sổ ' + CUA);
  const chay = async code => { const r = await goi('tools/call', { name: 'execute_luau', arguments: { code, datamodel_type: 'Edit', studio_id: S, timeout: 100 } }); return (r.result?.content || []).map(c => c.text).join('\n') || JSON.stringify(r); };
  if (phan && phan !== '-') { const tv = thuVien(), n = tv.split('\n').length; for (const f of phan.split(',')) { const t = Date.now(); const kq = await chay(tv + '\ndo\n' + docPhan(f + '.luau') + '\nend\nreturn table.concat(LOG, "\\n")'); console.log(`[${f}] ${(Date.now() - t) / 1000}s (dòng 1 của phần = dòng ${n + 2} trong báo lỗi)\n${kq.slice(0, 3500)}`); } }
  if (may && anh) { const g = JSON.parse(fs.readFileSync(may, 'utf8')); await ngu(2000); fs.mkdirSync(path.dirname(path.resolve(anh)), { recursive: true });
    for (let i = 0; i < g.length; i++) { const lan = async () => { const r = await goi('tools/call', { name: 'screen_capture', arguments: { capture_id: 'ScreenCapture_' + (i + 1), datamodel_type: 'Edit', studio_id: S, camera_position: g[i].mat, look_at_position: g[i].nhin } }); return r.result?.content?.find(c => c.type === 'image') || console.log(JSON.stringify(r).slice(0, 300)); }; if (!i) { if (!await lan() && !await lan()) throw new Error('cửa sổ Studio không vẽ hình, bỏ chụp'); await ngu(2000); } const c = await lan(); if (c) { const f = path.resolve(`${anh}_${i + 1}.${c.mimeType.split('/')[1]}`); fs.writeFileSync(f, Buffer.from(c.data, 'base64')); console.log('ảnh', f); } } }
  if (process.env.LUU) console.log(JSON.stringify((await goi('tools/call', { name: 'save_place', arguments: { studio_id: S } })).result?.content?.[0]?.text).slice(0, 200));
} catch (e) { console.log('LỖI', e.message); xong(1); } xong(0);
