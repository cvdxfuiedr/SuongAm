-- khối thô của đợt mặt bằng đã được thay hết bằng khu.luau và diem.luau. Phần này chỉ còn dọn bản thô cũ nếu còn sót
for _, t in {"Khu", "Diem", "Cau"} do local m = KHO:FindFirstChild(t) if m then m:Destroy() end end print("đã dọn khối thô")
