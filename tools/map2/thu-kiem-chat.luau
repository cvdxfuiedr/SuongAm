-- Thử chính bài kiem-chat: cài sáu lỗi tạm vào map, chạy, rồi trả lại. Phải báo HỎNG: đường Lối Rừng Sừng, đường Lưng Rễ Nam 1, Sân boss 1, viền, một tường giả, và KẸT gần hố cài sẵn
--   node tools/map2/dung.mjs XemMap2 thu-kiem-chat     (không lưu place lúc đang chạy)
local tam, sua = {}, {} local function K0(s, cf) local p = Instance.new("Part") p.Anchored, p.Size, p.CFrame = true, s, cf p.Parent = W tam[#tam + 1] = p end
local s1 for _, q in BC.diem do if q.loai == "SanBoss" then s1 = q break end end
do local hx, hz = s1.x - 60, s1.z local hy = H(hx, hz) for i = 0, 3 do K0(V(26, 12, 2), CF(hx, hy + 6, hz) * CFrame.Angles(0, i * math.pi / 2, 0) * CF(0, 0, -12)) end K0(V(8, 10, 12), CF(hx + 17.5, hy + 5, hz)) K0(V(20, 1, 12), CF(hx + 29.5, hy + 4.6, hz) * CFrame.Angles(0, 0, -math.rad(32))) print("hố cài ở", hx, hz) end
K0(V(50, 20, 50), CF(s1.x + 50, H(s1.x, s1.z) + 10, s1.z))
for _, q in BC.duong do if q.ten == "Lối Rừng Sừng" or q.ten == "Lưng Rễ Nam 1" then local a = q.diem[#q.diem // 2] K0(V(24, 16, 24), CF(a[1], (if q.tren then 42 else H(a[1], a[2])) + 8, a[2])) end end
local g = game:GetService("CollectionService"):GetTagged("PhongAn_TuongGia")[1].PrimaryPart g.CanCollide = false sua[1] = function() g.CanCollide = true end
local tv = {} for _, p in KHO.Vien:GetChildren() do if p.Position.X > 1000 and p.Position.Z < -600 then tv[#tv + 1] = p end end for _, p in tv do p.CanCollide = false end sua[2] = function() for _, p in tv do p.CanCollide = true end end
local ok, e = pcall(function()
--@nap kiem-chat.luau
end) for _, p in tam do p:Destroy() end for _, f in sua do f() end print("trả lại xong", ok, e)
