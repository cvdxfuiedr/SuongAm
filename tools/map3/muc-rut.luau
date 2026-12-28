-- thử nước rút: hạ mặt nước, mở cửa Nhà Thờ (như ngày 2)
for _, p in KHO.Nuoc:GetChildren() do p.Position = V(p.Position.X, NUOC.thap - 0.5, p.Position.Z) end for _, p in game:GetService("CollectionService"):GetTagged("Map3_CuaNhaTho") do p.CanCollide, p.CanQuery, p.Transparency = false, false, 1 end print("nước rút")
