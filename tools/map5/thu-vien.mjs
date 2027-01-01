// Thư viện Luau cho các phần dựng khối thô Map 5. Mỗi phần chạy ngay sau đoạn này (xem tools/map1/dung.mjs).
import fs from 'node:fs'; import path from 'node:path'
const doc = f => fs.readFileSync(path.join(import.meta.dirname, f), 'utf8').replace(/\r\n/g, '\n')
export const boCuc = () => { const b = JSON.parse(doc('bo-cuc.json')); return { vien: b.vien, go: b.go, bai: b.bai, duong: b.duong, diem: b.diem, phuong: b.phuong.map(p => ({ ten: p.ten, x: p.x, z: p.z, cao: p.cao, vien: p.vien, doc: p.doc, pho: p.pho, san: p.san, kenh: p.kenh })) } }
export const thuVien = () => `--!nocheck
local LOG = {} local function print(...) local o = {} for i, v in {...} do o[i] = tostring(v) end LOG[#LOG + 1] = table.concat(o, " ") end
local W, L, T, M, V, CF = workspace, game:GetService("Lighting"), workspace.Terrain, Enum.Material, Vector3.new, CFrame.new
local function C3(r, g, b) return Color3.fromRGB(r, g, b) end
local KHO = W:FindFirstChild("Map5") if not KHO then KHO = Instance.new("Model") KHO.Name = "Map5" KHO.Parent = W end
local BC = game:GetService("HttpService"):JSONDecode([==[${JSON.stringify(boCuc())}]==])
${doc('cao.luau')}
local function MOI(ten, cls) local c = KHO:FindFirstChild(ten) if c then c:Destroy() end c = Instance.new(cls or "Folder") c.Name = ten return c end
`
