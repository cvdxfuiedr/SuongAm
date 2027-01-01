-- bật cất hình gốc của khuôn, chạy trước các phần ve-*, rồi bấm Play chạy dam-thu.luau. Phần giao sẽ dọn
W:SetAttribute("SanThu", true)
-- dọn rác của lần dựng bị ngắt giữa chừng: khuôn đang gộp còn nằm lại ở gốc tọa độ
for _, m in W:GetChildren() do if m:IsA("Model") and m.Name == "Model" or m.Name:sub(1, 3) == "KX_" then print("dọn rác", m.Name, #m:GetChildren()) m:Destroy() end end
-- bỏ khối vá cũ trước khi dựng: phần xếp đồ ngoài phố dò chỗ trống theo khối chặn, còn khối vá thì mọi thứ bị xếp sang chỗ khác. Vì vậy sửa gì cũng dựng lại từ san-thu, đừng dựng lẻ ve-ngoai
for _, c in KHO:GetChildren() do for _, n in {"ChanHinh", "ChanMau"} do local e = c:FindFirstChild(n) if e then e:Destroy() end end end
