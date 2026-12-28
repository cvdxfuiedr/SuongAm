// Thư viện Luau cho các phần khối thô của Map 2: bố cục + độ cao + hàm đặt khối. Mỗi phần chạy ngay sau đoạn này.
import fs from 'node:fs'; import path from 'node:path';
const doc = f => fs.readFileSync(path.join(import.meta.dirname, f), 'utf8').replace(/\r\n/g, '\n');
export const thuVien = () => { const bc = JSON.parse(doc('bo-cuc.json'));
  // viền rễ dày điểm quá mức cần: giữ một phần ba, giữ nguyên bốn góc
  for (const t of bc.tang) if (t.vung.length > 40) { const n = t.vung.length / 2; t.vung = t.vung.filter((_, i) => i % n % 3 === 0 || i % n === n - 1); }
  return `--!nocheck
local LOG = {} local function print(...) local o = {} for i, v in {...} do o[i] = tostring(v) end LOG[#LOG + 1] = table.concat(o, " ") end
local W, L, T, M, V, CF = workspace, game:GetService("Lighting"), workspace.Terrain, Enum.Material, Vector3.new, CFrame.new
local function C3(r, g, b) return Color3.fromRGB(r, g, b) end
local KHO = W:FindFirstChild("Map2") if not KHO then KHO = Instance.new("Model") KHO.Name = "Map2" KHO.Parent = W end
local BC = game:GetService("HttpService"):JSONDecode([==[${JSON.stringify(bc)}]==])
${doc('cao.luau')}
local function MOI(ten, cls) local c = KHO:FindFirstChild(ten) if c then c:Destroy() end c = Instance.new(cls or "Folder") c.Name = ten return c end
local function P(cha, s, cf, mau, vl, khong) local p = Instance.new("Part") p.Anchored, p.Size, p.CFrame, p.Color, p.Material = true, s, cf, mau, vl p.TopSurface, p.BottomSurface = 0, 0 p.CanCollide, p.CanQuery, p.CanTouch = not khong, not khong, false p.Parent = cha return p end
-- khối nối hai điểm a, b, dày rộng cao
local function THANH(cha, a, b, r, c, mau, vl, khong) return P(cha, V(r, c, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b, if math.abs((b - a).Unit.Y) > 0.99 then V(1, 0, 0) else V(0, 1, 0)), mau, vl, khong) end
-- dốc xoắn quanh (x, z): góc g0 tới g1 (độ), cao y0 tới y1 tính ở mặt trên
local function XOAN(cha, x, z, r, g0, g1, y0, y1, rong, mau, vl) local n = math.max(3, math.ceil(math.abs(g1 - g0) / 12)) local function d(i) local g = math.rad(g0 + (g1 - g0) * i / n) return V(x + math.cos(g) * r, y0 + (y1 - y0) * i / n - 1.5, z + math.sin(g) * r) end
	for i = 0, n - 1 do local a, b = d(i), d(i + 1) local u = (b - a).Unit * (rong * 0.12 + 1) THANH(cha, a - u, b + u, rong, 3, mau, vl) end end
`; };
