-- kiểm khối thô bằng khối thật (tia chiếu, không phải trên giấy): loang từ Cửa nam qua mọi sàn đứng được, hai tầng, dốc tối đa 45 độ
local B, N, G0 = 8, 430, -1720 local rp = RaycastParams.new() rp.RespectCanCollide, rp.IgnoreWater = true, true
local san, t0 = {}, os.clock() -- san[i*N+k] = danh sách độ cao sàn có khoảng trống trên đầu >= 6
for i = 0, N - 1 do for k = 0, N - 1 do local x, z = G0 + i * B, G0 + k * B local v = CACH(x, z) local ds, y, tran = {}, 520, 520
	for _ = 1, 4 do local r = W:Raycast(V(x, y, z), V(0, -y - 80, 0), rp) if not r then break end if tran - r.Position.Y >= 6 and r.Normal.Y > 0.6 then ds[#ds + 1] = r.Position.Y end
		if r.Instance == T then break end -- xuống tới mặt dưới của khối này rồi dò tiếp
		local e = OverlapParams.new() local d = r.Position.Y - 0.5 tran = d for _ = 1, 40 do d -= 2 local pt = W:GetPartBoundsInBox(CF(x, d, z), V(0.2, 0.2, 0.2)) local co = false for _, q in pt do if q.CanCollide then co = true end end if not co then break end end tran, y = d + 1, d if d < -70 then break end end
	san[i * N + k] = ds end if i % 20 == 0 then task.wait() end end
print("dò", math.floor(os.clock() - t0), "giây")
local function o(x, z) return math.floor((x - G0) / B + 0.5), math.floor((z - G0) / B + 0.5) end
local toi, hang = {}, {} do local i, k = o(-280, 1580) for n in san[i * N + k] do hang[1] = {i, k, n} toi[(i * N + k) * 8 + n] = true end end
local d = 1 while d <= #hang do local c = hang[d] d += 1 local y = san[c[1] * N + c[2]][c[3]] for a = -1, 1 do for b = -1, 1 do if a == 0 and b == 0 then continue end local i, k = c[1] + a, c[2] + b if i < 0 or k < 0 or i >= N or k >= N then continue end
	local L = B * math.sqrt(a * a + b * b) for n, h in san[i * N + k] do local ma = (i * N + k) * 8 + n if not toi[ma] and math.abs(h - y) <= L then toi[ma] = true hang[#hang + 1] = {i, k, n} end end end end if d % 60000 == 0 then task.wait() end end
print("ô tới được", #hang)
local function coToi(x, z, ycan, r) local i, k = o(x, z) local R = math.ceil((r or 16) / B) for a = -R, R do for b = -R, R do local e = san[(i + a) * N + k + b] if e then for n, h in e do if toi[((i + a) * N + k + b) * 8 + n] and (not ycan or math.abs(h - ycan) < 9) then return true end end end end end return false end
local hong, tong = {}, 0 local function K(ten, ok) tong += 1 if not ok then hong[#hong + 1] = ten end end
for _, q in BC.diem do K(q.loai .. " " .. q.ten, coToi(q.x, q.z, H(q.x, q.z))) end for _, q in BC.khu do K("Khu " .. q.ten, coToi(q.x, q.z, H(q.x, q.z))) end for _, q in BC.noi do K("Nơi " .. q.ten, coToi(q.x, q.z)) end
for _, q in BC.duong do local p = q.diem local a, b = p[1], p[#p] if q.cau or q.doc then K(q.ten .. " đầu", coToi(a[1], a[2], q.caoDau, 24)) K(q.ten .. " cuối", coToi(b[1], b[2], q.caoCuoi, 24)) end if q.cau and q.caoDau > 10 then local x, z = (a[1] + b[1]) / 2, (a[2] + b[2]) / 2 K(q.ten .. " mặt trên", coToi(x, z, 42, 8)) K(q.ten .. " chui dưới", coToi(x, z, 2, 24)) elseif q.cau then K(q.ten .. " giữa", coToi((a[1] + b[1]) / 2, (a[2] + b[2]) / 2, 0, 8)) end if q.tren then local e = p[#p // 2] K(q.ten, coToi(e[1], e[2], 42, 24)) end end
for _, q in {{"Chảng ba", -306, -494, 120}, {"Đỉnh sọ", -962, -1076, 122}} do K("Ngắm " .. q[1], coToi(q[2], q[3], q[4], 48)) end
for _, q in {{"Tổ Quạ", 950, -1080, 86, 120, 200}, {"Miệng lò", -1000, 1100, 55, 100, 190}} do local ok = false local i, k = o(q[2], q[3]) local R = q[6] // B for a = -R, R do for b = -R, R do local m = (i + a) * N + k + b for n, h in san[m] or {} do if toi[m * 8 + n] and h > q[4] and h < q[5] then ok = true end end end end K("Ngắm " .. q[1], ok) end
for _, p in KHO.Moc:GetChildren() do if p:GetAttribute("Ten") then K(p:GetAttribute("Ten"), coToi(p.Position.X, p.Position.Z, p.Position.Y - 1, 12)) end end
-- chỗ đánh: tỉ lệ sàn trống bằng phẳng trong lòng sân, bãi
for _, q in BC.diem do local r = ({SanBoss = 136, BossNho = 38, Trai = 18})[q.loai] if r then local c, t, y = 0, 0, H(q.x, q.z) for a = -r, r, B do for b = -r, r, B do if a * a + b * b <= r * r then t += 1 local i, k = o(q.x + a, q.z + b) for _, h in san[i * N + k] do if math.abs(h - y) < 3 then c += 1 break end end end end end K(("Chỗ đánh %s %d%%"):format(q.ten, c / t * 100), c / t >= (if q.loai == "SanBoss" then 0.97 else 0.85)) end end
print("ĐẠT", tong - #hong, "/", tong) for i, h in hong do if i <= 40 then print("  HỎNG", h) end end
