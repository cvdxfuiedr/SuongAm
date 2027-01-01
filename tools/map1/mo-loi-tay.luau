-- Bỏ đống đổ có cọc chéo ở (-545, -18), giữa lối tường sập phía tây, trên map đã dựng sẵn. Dựng lại từ đầu thì không cần: pho.luau đã bỏ qua chỗ này
--   node tools/map1/dung.mjs <cửa sổ> tuong,mo-loi-tay        Chạy lại bao nhiêu lần cũng được
local n = 0 for _, f in {KHO.Pho.NhanBan, KHO.Pho.VaCham} do for _, p in f:GetChildren() do if p:IsA("BasePart") and ((p.Position-V(-545,0,-18))*V(1,0,1)).Magnitude < 3 and (p.Name == "dongdo" or p.Parent == KHO.Pho.VaCham) then p:Destroy() n += 1 end end end print("bỏ khối", n)
