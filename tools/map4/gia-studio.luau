-- Studio giả để chạy mã vẽ quái bằng luau.exe, không cần mở Roblox Studio. Chỉ đủ hàm mà quai-do-nghe.luau và quai-xem.luau dùng. Gọi qua xem-ngoai.mjs.
-- Khối CSG được cắt thật (khối lồi cắt bằng mặt phẳng). Gộp khối thì giữ nguyên từng mảnh, nên số tam giác ở đây THẤP hơn Studio (Studio cắt vụn chỗ giao nhau): đo trên ba con Map 3, số thật gấp 1,4 tới 1,7 lần.
local sqrt, abs, sin, cos = math.sqrt, math.abs, math.sin, math.cos
local VM = {} local function V3(x, y, z) return setmetatable({X = x or 0, Y = y or 0, Z = z or 0}, VM) end
VM.__add = function(a, b) return V3(a.X+b.X, a.Y+b.Y, a.Z+b.Z) end VM.__sub = function(a, b) return V3(a.X-b.X, a.Y-b.Y, a.Z-b.Z) end VM.__unm = function(a) return V3(-a.X, -a.Y, -a.Z) end
VM.__mul = function(a, b) if type(a) == "number" then return V3(a*b.X, a*b.Y, a*b.Z) elseif type(b) == "number" then return V3(a.X*b, a.Y*b, a.Z*b) end return V3(a.X*b.X, a.Y*b.Y, a.Z*b.Z) end
VM.__div = function(a, b) if type(b) == "number" then return V3(a.X/b, a.Y/b, a.Z/b) end return V3(a.X/b.X, a.Y/b.Y, a.Z/b.Z) end
local VF = {Dot = function(a, b) return a.X*b.X+a.Y*b.Y+a.Z*b.Z end, Cross = function(a, b) return V3(a.Y*b.Z-a.Z*b.Y, a.Z*b.X-a.X*b.Z, a.X*b.Y-a.Y*b.X) end, Lerp = function(a, b, t) return a+(b-a)*t end}
VM.__index = function(a, k) if k == "Magnitude" then return sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z) elseif k == "Unit" then return a/sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z) end return VF[k] end
VM.__eq = function(a, b) return a.X == b.X and a.Y == b.Y and a.Z == b.Z end
local Vector3 = {new = V3, zero = V3(0,0,0)}
local CM = {} local function MK(p, x, y, z) return setmetatable({Position = p, XVector = x, YVector = y, ZVector = z}, CM) end
local function R_(c, v) return c.XVector*v.X+c.YVector*v.Y+c.ZVector*v.Z end
CM.__mul = function(a, b) if getmetatable(b) == VM then return a.Position+R_(a, b) end return MK(a.Position+R_(a, b.Position), R_(a, b.XVector), R_(a, b.YVector), R_(a, b.ZVector)) end
CM.__add = function(a, v) return MK(a.Position+v, a.XVector, a.YVector, a.ZVector) end CM.__sub = function(a, v) return MK(a.Position-v, a.XVector, a.YVector, a.ZVector) end
local CFm = {} function CFm.Inverse(c) local x, y, z, p = c.XVector, c.YVector, c.ZVector, c.Position return MK(V3(-x:Dot(p), -y:Dot(p), -z:Dot(p)), V3(x.X,y.X,z.X), V3(x.Y,y.Y,z.Y), V3(x.Z,y.Z,z.Z)) end
function CFm.ToObjectSpace(a, b) return CFm.Inverse(a)*b end function CFm.PointToObjectSpace(a, v) return CFm.Inverse(a)*v end function CFm.PointToWorldSpace(a, v) return a*v end
function CFm.ToEulerAnglesXYZ(c) local X, Y, Z = c.XVector, c.YVector, c.ZVector return math.atan2(-Z.Y, Z.Z), math.asin(math.clamp(Z.X, -1, 1)), math.atan2(-Y.X, X.X) end
CM.__index = function(c, k) if k == "Rotation" then return MK(V3(), c.XVector, c.YVector, c.ZVector) elseif k == "X" or k == "Y" or k == "Z" then return c.Position[k] elseif k == "LookVector" then return -c.ZVector elseif k == "RightVector" then return c.XVector elseif k == "UpVector" then return c.YVector end return CFm[k] end
local CFrame = {} local I1, I2, I3 = V3(1,0,0), V3(0,1,0), V3(0,0,1)
function CFrame.new(a, b, c) if type(a) == "table" then return MK(a, I1, I2, I3) end return MK(V3(a, b, c), I1, I2, I3) end
function CFrame.Angles(x, y, z) local a, b, c, d, e, f = cos(x), sin(x), cos(y), sin(y), cos(z), sin(z) return MK(V3(), V3(c*e, a*f+b*d*e, b*f-a*d*e), V3(-c*f, a*e-b*d*f, b*e+a*d*f), V3(d, -b*c, a*c)) end
function CFrame.fromMatrix(p, x, y, z) return MK(p, x, y, z or x:Cross(y)) end
function CFrame.lookAt(p, q, up) local z = (p-q).Unit local x = (up or I2):Cross(z) if x.Magnitude < 1e-5 then x = I1:Cross(z) if x.Magnitude < 1e-5 then x = I3:Cross(z) end end x = x.Unit return MK(p, x, z:Cross(x), z) end
local Color3 = {new = function(r, g, b) return {R = r, G = g, B = b} end, fromRGB = function(r, g, b) return {R = r/255, G = g/255, B = b/255} end}
local UDim2 = {fromScale = function() return 0 end}
local Random = {new = function(s) local h = math.floor(s*9301+49297)%233280 local o = {} function o.NextNumber(_, a, b) h = (h*9301+49297)%233280 a, b = a or 0, b or 1 return a+(b-a)*h/233280 end function o.NextInteger(_, a, b) return math.floor(o.NextNumber(nil, a, b+0.999)) end return o end}
local Enum = setmetatable({}, {__index = function(t, k) local e = setmetatable({}, {__index = function(q, n) local v = {Name = n} rawset(q, n, v) return v end}) rawset(t, k, e) return e end})
local task = {wait = function() return 0 end, spawn = function(f, ...) f(...) end}
-- khối lồi: {v = đỉnh, f = mặt}. HOPL hộp, NEML nêm
local function HOPL(s) local v, h = {}, s/2 for i = 0, 7 do v[i+1] = V3(i%2 == 0 and -h.X or h.X, i//2%2 == 0 and -h.Y or h.Y, i//4 == 0 and -h.Z or h.Z) end return {v = v, f = {{1,2,4,3},{5,7,8,6},{1,5,6,2},{3,4,8,7},{1,3,7,5},{2,6,8,4}}} end
local HOP1, NEM1 = HOPL(V3(1,1,1)), {v = {V3(-.5,-.5,-.5), V3(.5,-.5,-.5), V3(-.5,-.5,.5), V3(.5,-.5,.5), V3(-.5,.5,.5), V3(.5,.5,.5)}, f = {{1,2,4,3},{3,4,6,5},{1,5,6,2},{1,3,5},{2,6,4}}}
local function CAT(k, q, n) local ra, map, moi, mep = {v = {}, f = {}}, {}, {}, {} local d = {} for i, v in k.v do d[i] = (v-q):Dot(n) end
	local function GIU(i) if not map[i] then ra.v[#ra.v+1] = k.v[i] map[i] = #ra.v end return map[i] end local function GIAO(i, j) local a, b = math.min(i,j), math.max(i,j) local t = a*1000+b if not moi[t] then ra.v[#ra.v+1] = k.v[a]:Lerp(k.v[b], d[a]/(d[a]-d[b])) moi[t] = #ra.v mep[#mep+1] = #ra.v end return moi[t] end
	for _, f in k.f do local g = {} for a = 1, #f do local i, j = f[a], f[a%#f+1] if d[i] <= 1e-6 then g[#g+1] = GIU(i) end if (d[i] < -1e-6 and d[j] > 1e-6) or (d[i] > 1e-6 and d[j] < -1e-6) then g[#g+1] = GIAO(i, j) end end if #g >= 3 then ra.f[#ra.f+1] = g end end
	for i, m in map do if abs(d[i]) <= 1e-6 then mep[#mep+1] = m end end if #mep >= 3 then local o = V3() for _, i in mep do o += ra.v[i] end o /= #mep local x = (ra.v[mep[1]]-o).Unit local y = n:Cross(x) table.sort(mep, function(a, b) local p, r = ra.v[a]-o, ra.v[b]-o return math.atan2(p:Dot(y), p:Dot(x)) < math.atan2(r:Dot(y), r:Dot(x)) end) ra.f[#ra.f+1] = mep end return ra end
-- vật giả
local OM, OF = {}, {} local function OBJ(lop, ten) return setmetatable({_c = {}, _a = {}, _p = {ClassName = lop, Name = ten or lop, Size = V3(1,1,1), CFrame = CFrame.new(0,0,0)}}, OM) end
local KHOI_ = {Part = true, WedgePart = true, UnionOperation = true}
OM.__index = function(o, k) if OF[k] then return OF[k] end local p = rawget(o, "_p") if p[k] ~= nil then return p[k] end if k == "Position" then return p.CFrame.Position elseif k == "TriangleCount" then return o:_TG() end for _, c in rawget(o, "_c") do if c._p.Name == k then return c end end return nil end
OM.__newindex = function(o, k, v) if k == "Parent" then local cu = o._p.Parent if cu then local i = table.find(cu._c, o) if i then table.remove(cu._c, i) end end o._p.Parent = v if v then table.insert(v._c, o) end elseif k == "Position" then local c = o._p.CFrame o._p.CFrame = c-c.Position+v else o._p[k] = v end end
function OF.Destroy(o) o.Parent = nil end function OF.GetChildren(o) return table.clone(o._c) end function OF.FindFirstChild(o, t) for _, c in o._c do if c._p.Name == t then return c end end return nil end
function OF.FindFirstChildWhichIsA(o, t) for _, c in o._c do if c:IsA(t) then return c end end return nil end function OF.GetDescendants(o, r) r = r or {} for _, c in o._c do r[#r+1] = c c:GetDescendants(r) end return r end
function OF.IsA(o, t) local l = o._p.ClassName return l == t or (t == "BasePart" and KHOI_[l] == true) or (t == "PartOperation" and l == "UnionOperation") or (t == "Model" and l == "Model") end
function OF.SetAttribute(o, k, v) o._a[k] = v end function OF.GetAttribute(o, k) return o._a[k] end
function OF.Clone(o) local n = OBJ(o._p.ClassName) for k, v in o._p do if k ~= "Parent" then n._p[k] = v end end for k, v in o._a do n._a[k] = v end rawset(n, "_hinh", rawget(o, "_hinh")) rawset(n, "_manh", rawget(o, "_manh")) rawset(n, "_goc", rawget(o, "_goc")) for _, c in o._c do c:Clone().Parent = n end return n end
-- mọi mảnh lồi của một khối, ra toạ độ thế giới: {v, f, mau, vl}
function OF._MANH(o, ra) local s, c = o.Size, o.CFrame local m = rawget(o, "_manh") if m then local k = s/rawget(o, "_goc") for _, q in m do local v = {} for i, p in q.v do v[i] = c*(p*k) end ra[#ra+1] = {v = v, f = q.f, mau = q.mau, vl = o.Material or q.vl, trong = o.Transparency or 0} end return ra end
	local h = rawget(o, "_hinh") or (o.ClassName == "WedgePart" and NEM1 or HOP1) local v = {} for i, p in h.v do v[i] = c*(p*s) end ra[#ra+1] = {v = v, f = h.f, mau = o.Color, vl = o.Material, trong = o.Transparency or 0} return ra end
function OF._TG(o) local n = 0 for _, q in o:_MANH({}) do for _, f in q.f do n += #f-2 end end return n end
function OF.SubtractAsync(o, ds) local k = HOPL(o.Size) for i, v in k.v do k.v[i] = o.CFrame*v end for _, q in ds do local n = q.CFrame.ZVector k = CAT(k, q.Position-n*q.Size.Z/2, n) end local a, b = V3(1e9,1e9,1e9), V3(-1e9,-1e9,-1e9) for _, v in k.v do a, b = V3(math.min(a.X,v.X),math.min(a.Y,v.Y),math.min(a.Z,v.Z)), V3(math.max(b.X,v.X),math.max(b.Y,v.Y),math.max(b.Z,v.Z)) end
	local s, t = b-a, (a+b)/2 for i, v in k.v do k.v[i] = (v-t)/s end local u = OBJ("UnionOperation") u.Size, u.CFrame, u.Color, u.Material = s, CFrame.new(t), o.Color, o.Material rawset(u, "_hinh", k) return u end
function OF.UnionAsync(o, ds) local m = o:_MANH({}) for _, q in ds do q:_MANH(m) end local a, b = V3(1e9,1e9,1e9), V3(-1e9,-1e9,-1e9) for _, q in m do for _, v in q.v do a, b = V3(math.min(a.X,v.X),math.min(a.Y,v.Y),math.min(a.Z,v.Z)), V3(math.max(b.X,v.X),math.max(b.Y,v.Y),math.max(b.Z,v.Z)) end end
	local t = (a+b)/2 for _, q in m do for i, v in q.v do q.v[i] = v-t end end local u = OBJ("UnionOperation") u.Size, u.CFrame, u.Color, u.Material = b-a, CFrame.new(t), o.Color, o.Material rawset(u, "_manh", m) rawset(u, "_goc", b-a) return u end
function OF.Raycast() return nil end function OF.GetService(o, t) local c = o:FindFirstChild(t) if not c then c = OBJ(t) c.Parent = o end return c end
local Instance = {new = function(l) return OBJ(l) end} local game = OBJ("DataModel") local workspace = game:GetService("Workspace")
-- xuất mọi khối đang hiện trong một nhóm ra chữ cho xem-ngoai.mjs đọc
local GOCIN = print local function XUAT(g) for _, p in g:GetDescendants() do if p:IsA("BasePart") and (p.Transparency or 0) < 0.95 then for _, q in p:_MANH({}) do local a, b = {}, {} for i, v in q.v do a[i] = string.format("%.3f,%.3f,%.3f", v.X, v.Y, v.Z) end for i, f in q.f do b[i] = table.concat(f, ",") end GOCIN("#K "..string.format("%.3f,%.3f,%.3f", q.mau.R, q.mau.G, q.mau.B).." "..(q.vl and q.vl.Name or "x").." "..table.concat(a, ";").." "..table.concat(b, ";")) end end end end
