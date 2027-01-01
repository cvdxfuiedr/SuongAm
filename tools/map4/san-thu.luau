-- bật cất hình gốc của khuôn, chạy trước các phần ve-*, rồi bấm Play chạy dam-thu.luau. Phần giao sẽ dọn
W:SetAttribute("SanThu", true)
-- dọn rác của lần dựng bị ngắt giữa chừng: khuôn đang gộp còn nằm lại ở gốc tọa độ
for _, m in W:GetChildren() do if m:IsA("Model") and m.Name == "Model" or m.Name:sub(1, 3) == "KX_" then print("dọn rác", m.Name, #m:GetChildren()) m:Destroy() end end
