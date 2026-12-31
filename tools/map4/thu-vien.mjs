// Thư viện Luau cho các phần khối thô của Map 4: bố cục + độ cao + hàm đặt khối. Mỗi phần chạy ngay sau đoạn này.
import fs from 'node:fs'; import path from 'node:path'; import { xaDoan } from './hinh-hoc.mjs';
const doc = f => fs.readFileSync(path.join(import.meta.dirname, f), 'utf8').replace(/\r\n/g, '\n');
// bỏ điểm thừa trên đường cong, lệch tối đa e stud
const gon = (p, e) => { if (p.length < 3) return p; let m = 0, k = 0; for (let i = 1; i < p.length - 1; i++) { const d = xaDoan(...p[i], p[0], p.at(-1)); if (d > m) { m = d; k = i; } } return m <= e ? [p[0], p.at(-1)] : [...gon(p.slice(0, k + 1), e).slice(0, -1), ...gon(p.slice(k), e)]; };
export const boCuc = () => { const { do: _, moc, ...bc } = JSON.parse(doc('bo-cuc.json')); bc.cong = JSON.parse(doc('cong.json')); if (fs.existsSync(path.join(import.meta.dirname, 'pho.json'))) bc.pho = JSON.parse(doc('pho.json'));
  for (const t of bc.tang) { const h = t.vung.length >> 1; t.vung = [...gon(t.vung.slice(0, h + 1), 1.2).slice(0, -1), ...gon([...t.vung.slice(h), t.vung[0]], 1.2).slice(0, -1)]; } for (const d of bc.duong) d.diem = gon(d.diem, 1.5);
  return bc; };
export const thuVien = () => { const bc = boCuc();
  return `--!nocheck
local LOG = {} local function print(...) local o = {} for i, v in {...} do o[i] = tostring(v) end LOG[#LOG + 1] = table.concat(o, " ") end
local W, L, T, M, V, CF = workspace, game:GetService("Lighting"), workspace.Terrain, Enum.Material, Vector3.new, CFrame.new
local function C3(r, g, b) return Color3.fromRGB(r, g, b) end
local KHO = W:FindFirstChild("Map4") if not KHO then KHO = Instance.new("Model") KHO.Name = "Map4" KHO.Parent = W end
local BC = game:GetService("HttpService"):JSONDecode([==[${JSON.stringify(bc)}]==])
${doc('cao.luau')}
local function MOI(ten, cls) local c = KHO:FindFirstChild(ten) if c then c:Destroy() end c = Instance.new(cls or "Folder") c.Name = ten return c end
local function P(cha, s, cf, mau, vl, khong) local p = Instance.new("Part") p.Anchored, p.Size, p.CFrame, p.Color, p.Material = true, s, cf, mau, vl p.TopSurface, p.BottomSurface = 0, 0 p.CanCollide, p.CanQuery, p.CanTouch = not khong, not khong, false p.Parent = cha return p end
-- khối nối hai điểm a, b, dày rộng cao
local function THANH(cha, a, b, r, c, mau, vl, khong) return P(cha, V(r, c, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b, if math.abs((b - a).Unit.Y) > 0.99 then V(1, 0, 0) else V(0, 1, 0)), mau, vl, khong) end
`; };
