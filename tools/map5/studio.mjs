// Nối với cửa sổ Studio của Map 5 qua StudioMCP: dùng chung cho thu-cat, do-nang, chay-thu, dam-thu, chup
import { spawn, execFileSync } from 'node:child_process'; import fs from 'node:fs'; import path from 'node:path'
export const ngu = s => new Promise(r => setTimeout(r, s)), doc = f => fs.readFileSync(path.join(import.meta.dirname, f), 'utf8').replace(/\r\n/g, '\n'), V = a => `Vector3.new(${a})`
export async function noi(CUA) {
  try { execFileSync('powershell', ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', path.join(import.meta.dirname, '../map1/hien.ps1'), CUA], { stdio: 'ignore' }) } catch {}
  const goc = process.env.LOCALAPPDATA + '\\Roblox\\Versions\\', exe = fs.readdirSync(goc).map(v => goc + v + '\\StudioMCP.exe').find(f => fs.existsSync(f)), p = spawn(exe, [], { stdio: ['pipe', 'pipe', 'ignore'] }); let buf = '', id = 0, S; const cho = new Map()
  p.stdout.on('data', d => { buf += d; let i; while ((i = buf.indexOf('\n')) >= 0) { const l = buf.slice(0, i); buf = buf.slice(i + 1); try { const m = JSON.parse(l); cho.get(m.id)?.(m) } catch {} } })
  const goi = (method, params) => new Promise((ok, ko) => { const n = ++id; cho.set(n, ok); setTimeout(() => ko(new Error('hết giờ ' + (params.name || method))), 110000); p.stdin.write(JSON.stringify({ jsonrpc: '2.0', id: n, method, params }) + '\n') })
  const th = async (name, a) => (await goi('tools/call', { name, arguments: { studio_id: S, ...a } })).result?.content, chu = c => c?.map(e => e.text || '').join('\n')
  await goi('initialize', { protocolVersion: '2025-03-26', capabilities: {}, clientInfo: { name: 'map5', version: '1' } }); p.stdin.write('{"jsonrpc":"2.0","method":"notifications/initialized"}\n')
  for (let i = 0; i < 25 && !S; i++) { await ngu(400); try { S = JSON.parse(chu(await th('list_roblox_studios', {}))).studios.find(e => e.file === CUA + '.rbxlx')?.id } catch {} } if (!S) { p.kill(); throw Error('không thấy cửa sổ ' + CUA) }
  const may = async (m, code) => chu(await th('execute_luau', { datamodel_type: m, code }))
  return { th, chu, may, choi: async () => { await th('start_stop_play', { is_start: true }); await ngu(7000) }, thoi: async () => { try { await th('start_stop_play', { is_start: false }) } catch {} },
    chup: async (f, mat, nhin, dm = 'Client') => { const c = (await th('screen_capture', { capture_id: 'ScreenCapture_1', datamodel_type: dm, camera_position: mat, look_at_position: nhin }))?.find(e => e.type === 'image'); if (c) { fs.mkdirSync(path.dirname(f), { recursive: true }); fs.writeFileSync(f, Buffer.from(c.data, 'base64')) } return !!c }, xong: () => p.kill() }
}
