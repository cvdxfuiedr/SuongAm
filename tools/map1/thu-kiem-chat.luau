-- Thử chính bài kiem-chat: cài sáu lỗi tạm vào map, chạy, rồi trả lại. Phải báo hỏng Rương 5, Đường Nam, Sân boss đêm 1, một tường giả, viền, và KẸT ở -644,1196
--   node tools/map1/dung.mjs XemMap1 thu-kiem-chat     (không lưu place ngay lúc đang chạy)
local tam, sua = {}, {} local function K0(s, cf) local p = Instance.new("Part") p.Anchored, p.Size, p.CFrame = true, s, cf p.Parent = W tam[#tam+1] = p end
local CS0 = game:GetService("CollectionService")
-- 1 hố bốn vách cao 12 ở đồng trống; 2 vách chắn ngang đường tại điểm giữa một con đường; 3 bỏ chặn một tường giả; 4 bỏ một tường viền; 5 khối trong sân boss 1; 6 khối đè rương 5
local hx, hz = -650, 1200 local hy = H(hx, hz) for i = 0, 3 do K0(V(22,12,2), CF(hx,hy+6,hz)*CFrame.Angles(0,i*math.pi/2,0)*CF(0,0,-10)) end K0(V(8,2,8), CF(hx+15,hy+5,hz)) K0(V(8,2,8), CF(hx+22,hy+1,hz))
local dg for _, q in BC.duong do if q.ten == "Đường Nam" then dg = q.diem end end local a, b = dg[1], dg[2] local mx, mz = (a[1]+b[1])/2, (a[2]+b[2])/2 K0(V(40,30,40), CF(mx,H(mx,mz)+10,mz))
local g = CS0:GetTagged("PhongAn_TuongGia")[1].PrimaryPart g.CanCollide = false sua[1] = function() g.CanCollide = true end
local tv = {} for _, p in KHO.DatPhu:GetChildren() do if p.Name == "TuongVien" and p.Position.X > 1700 then tv[#tv+1] = p end end print("tường viền đông", #tv) for _, p in tv do p.CanCollide = false end sua[2] = function() for _, p in tv do p.CanCollide = true end end
for _, q in BC.diem do if q.ten == "Sân boss đêm 1" then K0(V(50,20,50), CF(q.x+40,H(q.x,q.z)+10,q.z)) end if q.ten == "Rương 5" then K0(V(20,14,20), CF(q.x,(q.cao or H(q.x,q.z))+7,q.z)) end end
local ok, e = pcall(function()
--@nap kiem-chat.luau
end) for _, p in tam do p:Destroy() end for _, f in sua do f() end print("trả lại xong", ok, e)
