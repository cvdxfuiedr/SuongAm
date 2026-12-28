-- trả về nước cao, đóng cửa Nhà Thờ (như ngày 1, cũng là lúc giao)
for _, p in KHO.Nuoc:GetChildren() do p.Position = V(p.Position.X, NUOC.cao - 0.5, p.Position.Z) end for _, p in game:GetService("CollectionService"):GetTagged("Map3_CuaNhaTho") do p.CanCollide, p.CanQuery, p.Transparency = true, true, 0 end print("nước cao")
