-- Tường tàng hình chạy theo chân núi quanh map. Không có nó thì leo được lên lưng núi ở đông bắc và phía tây rồi ra ngoài mép map
local g, ra, n = MOI("Vien"), 16, #BC.vien
local function Q(i) return BC.vien[(i - 1) % n + 1] end
local d = {} for i = 1, n do local a, b, c = Q(i - 1), Q(i), Q(i + 1) local function phap(p, q) local v = V(q[2] - p[2], 0, p[1] - q[1]).Unit return if v:Dot(V(p[1], 0, p[2])) < 0 then -v else v end
	local u, w = phap(a, b), phap(b, c) local m = (u + w).Unit d[i] = V(b[1], 0, b[2]) + m * (ra / math.max(0.5, m:Dot(u))) end
-- game coi ra ngoài ô vuông 1.700 quá 6 stud là lọt map rồi kéo về, nên mặt trong tường không được quá 1.700
for i, p in d do d[i] = V(math.clamp(p.X, -1704, 1704), 0, math.clamp(p.Z, -1704, 1704)) end
for i = 1, n do local a, b = d[i], d[i % n + 1] local p = Instance.new("Part") p.Name, p.Anchored, p.Transparency, p.CastShadow, p.CanTouch, p.Locked = "TuongVien", true, 1, false, false, true p.Material = Enum.Material.SmoothPlastic
	p.Size, p.CFrame = V(8, 440, (b - a).Magnitude + 6), CFrame.lookAt((a + b) / 2, b) * CF(0, 120, 0) p.Parent = g end
g.Parent = KHO print("tường viền", #g:GetChildren())
