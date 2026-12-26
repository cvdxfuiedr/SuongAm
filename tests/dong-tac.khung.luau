-- CFrame và cây Instance giả, đủ cho src/shared/DongTacLogic chạy ngoài Studio. Quy ước y như Roblox: Angles = X * Y * Z, Lerp xoay đều đường ngắn
local G, C = {}, {}
C.__index = function(s, k)
	if k == "Rotation" then
		return G.moi(0, 0, 0, s.m)
	end
	return C[k]
end
local I = { 1, 0, 0, 0, 1, 0, 0, 0, 1 }
function G.moi(x, y, z, m)
	return setmetatable({ X = x, Y = y, Z = z, m = m or I }, C)
end
G.new = G.moi
function G.tuBang(n) -- { x, y, z, r00..r22 }
	local m = {}
	for i = 1, 9 do m[i] = n[i + 3] end
	return G.moi(n[1], n[2], n[3], m)
end
function G.Angles(a, b, c)
	local s1, c1, s2, c2, s3, c3 = math.sin(a), math.cos(a), math.sin(b), math.cos(b), math.sin(c), math.cos(c)
	return G.moi(0, 0, 0, { c2 * c3, -c2 * s3, s2, c1 * s3 + s1 * s2 * c3, c1 * c3 - s1 * s2 * s3, -s1 * c2, s1 * s3 - c1 * s2 * c3, s1 * c3 + c1 * s2 * s3, c1 * c2 })
end
C.__mul = function(a, b)
	local p, q, m = a.m, b.m, {}
	for i = 0, 2 do
		for j = 1, 3 do m[i * 3 + j] = p[i * 3 + 1] * q[j] + p[i * 3 + 2] * q[3 + j] + p[i * 3 + 3] * q[6 + j] end
	end
	return G.moi(a.X + p[1] * b.X + p[2] * b.Y + p[3] * b.Z, a.Y + p[4] * b.X + p[5] * b.Y + p[6] * b.Z, a.Z + p[7] * b.X + p[8] * b.Y + p[9] * b.Z, m)
end
function C:Inverse()
	local m = self.m
	local t = { m[1], m[4], m[7], m[2], m[5], m[8], m[3], m[6], m[9] }
	return G.moi(0, 0, 0, t) * G.moi(-self.X, -self.Y, -self.Z)
end
function C:ToObjectSpace(o)
	return self:Inverse() * o
end
function C:Orthonormalize()
	return self
end
function C:quat()
	local m = self.m
	local w = math.sqrt(math.max(0, 1 + m[1] + m[5] + m[9])) / 2
	local x, y, z = math.sqrt(math.max(0, 1 + m[1] - m[5] - m[9])) / 2, math.sqrt(math.max(0, 1 - m[1] + m[5] - m[9])) / 2, math.sqrt(math.max(0, 1 - m[1] - m[5] + m[9])) / 2
	if w > 1e-4 then
		x, y, z = m[8] < m[6] and -x or x, m[3] < m[7] and -y or y, m[4] < m[2] and -z or z
	elseif x >= y and x >= z then
		y, z = m[2] + m[4] < 0 and -y or y, m[3] + m[7] < 0 and -z or z
	else
		x, z = m[2] + m[4] < 0 and -x or x, m[6] + m[8] < 0 and -z or z
	end
	return w, x, y, z
end
function G.tuQuat(w, x, y, z)
	return G.moi(0, 0, 0, { 1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w), 2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w), 2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y) })
end
function C:ToAxisAngle()
	local w, x, y, z = self:quat()
	local n = math.sqrt(x * x + y * y + z * z)
	if n < 1e-9 then
		return { X = 1, Y = 0, Z = 0 }, 0
	end
	return { X = x / n, Y = y / n, Z = z / n }, 2 * math.atan2(n, w)
end
function G.quay(x, y, z, goc)
	local s = math.sin(goc / 2)
	return G.tuQuat(math.cos(goc / 2), x * s, y * s, z * s)
end
function C:Lerp(o, t)
	local w1, x1, y1, z1 = self:quat()
	local w2, x2, y2, z2 = o:quat()
	local d = w1 * w2 + x1 * x2 + y1 * y2 + z1 * z2
	if d < 0 then
		w2, x2, y2, z2, d = -w2, -x2, -y2, -z2, -d
	end
	local a, b, g = 1 - t, t, math.acos(math.min(1, d))
	if g > 1e-6 then
		a, b = math.sin(g * (1 - t)) / math.sin(g), math.sin(g * t) / math.sin(g)
	end
	local r = G.tuQuat(w1 * a + w2 * b, x1 * a + x2 * b, y1 * a + y2 * b, z1 * a + z2 * b)
	r.X, r.Y, r.Z = self.X + (o.X - self.X) * t, self.Y + (o.Y - self.Y) * t, self.Z + (o.Z - self.Z) * t
	return r
end
-- lệch giữa hai khung: độ, stud
function G.lech(a, b)
	local d = a:ToObjectSpace(b)
	local _, g = d:ToAxisAngle()
	return math.abs(math.deg(g)), math.sqrt(d.X ^ 2 + d.Y ^ 2 + d.Z ^ 2)
end
-- G.cay("Folder", "Ten", { thuộc tính }, { con })
local Cay = {}
Cay.__index = Cay
function Cay:GetChildren()
	return self.kids
end
function G.cay(cls, name, props, kids)
	local t = setmetatable({ ClassName = cls, Name = name, kids = kids or {} }, Cay)
	for k, v in props or {} do t[k] = v end
	return t
end
function G.pose(name, cf, kids, kieu, huong, weight)
	return G.cay("Pose", name, { CFrame = cf or G.new(0, 0, 0), Weight = weight or 1, EasingStyle = { Value = kieu or 0 }, EasingDirection = { Value = huong or 0 } }, kids)
end
return G
