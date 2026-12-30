-- tìm chỗ trống gần (x, z) cho vật bán kính r: tránh đường, sân boss, nước, dốc, vật đã đặt (cả của phần khác, trừ rừng vì rừng chạy sau)
local boqua, TRONG = 0, {} for _, d in BC.diem do local r = ({SanBoss = 142, BossNho = 40, Trai = 15})[d.loai] if r then TRONG[#TRONG + 1] = {d.x, d.z, r} end end
local TREN = {} for _, d in BC.duong do if d.tren then for _, q in d.diem do TREN[#TREN + 1] = q end end end -- lưng rễ phải chừa lối giữa
local VATDA = OverlapParams.new() VATDA.FilterType, VATDA.RespectCanCollide = Enum.RaycastFilterType.Include, true
local function VATCHO(...) local bo, l = {Rung = true}, {} for _, t in {...} do bo[t] = true end for _, c in KHO:GetChildren() do if not bo[c.Name] then l[#l + 1] = c end end VATDA.FilterDescendantsInstances = l end
local function TIM(x, z, r, xa, bo)
	for k = 0, (xa or 60) // 4 do for a = 0, if k == 0 then 0 else 15 do
		local u, w = x + math.cos(a * math.pi / 8) * k * 4, z + math.sin(a * math.pi / 8) * k * 4
		local dd, _, v, dt, tg, dn, dr = CACH(u, w) local ok = dd > r + 2 and dn > r + 3 and dr > r + 3 and v < -r and math.abs(dt) > r + (if tg and tg.loai == "re" then 13 else 6)
		if ok then for _, t in TRONG do if t ~= bo and (u - t[1]) ^ 2 + (w - t[2]) ^ 2 < (t[3] + r) ^ 2 then ok = false break end end end
		if ok and tg and tg.loai == "re" and dt < 0 then for _, q in TREN do if (u - q[1]) ^ 2 + (w - q[2]) ^ 2 < (r + 9) ^ 2 then ok = false break end end end
		if ok and #W:GetPartBoundsInRadius(V(u, H(u, w) + 3, w), r, VATDA) > 0 then ok = false end
		if ok then TRONG[#TRONG + 1] = {u, w, r} return u, H(u, w), w end
	end end boqua += 1 if boqua <= 12 then print("chật", x // 1, z // 1, r) end return nil end
local function goc(x, z, u, w) return math.atan2(u - x, w - z) end -- quay mặt +Z về (u, w)
-- đặt khuôn ở chỗ trống gần (x, z), quay mặt về (u0, w0) hoặc góc g
local function CHO(cha, ten, x, z, r, xa, u0, w0, tl, ha) local u, y, w = TIM(x, z, r, xa) if not u then return end local c = CF(u, y - (ha or 0), w) * CFrame.Angles(0, if w0 then goc(u, w, u0, w0) else u0 or 0, 0) DAT(cha, ten, c, tl) return c end
