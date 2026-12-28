-- thử bài kiểm: cố tình làm hỏng khối thô rồi chạy kiem-cao, kiem-rut phải báo lỗi; xong thì dựng lại phần khoi
local n = 0 for _, d in BC.duong do if d.ten == "Cầu mái bắc" or d.ten == "Dốc Lòng Phố Chìm 1" then local a, b = d.diem[1], d.diem[2] P(KHO.Cau, V(40, 30, 40), CF((a[1] + b[1]) / 2, (d.caoDau + d.caoCuoi) / 2 + 8, (a[2] + b[2]) / 2), C3(200, 0, 0), M.Slate) n += 1 end end
for _, d in BC.diem do if d.ten == "Sân Bờ Sen" then for i = 0, 5 do P(KHO.Cau, V(24, 20, 24), CF(d.x + i * 26 - 65, 14, d.z), C3(200, 0, 0), M.Slate) n += 1 end end end
local c = game:GetService("CollectionService"):GetTagged("Map3_CuaNhaTho")[1] P(KHO.Cau, V(60, 30, 60), CF(c.Position), C3(200, 0, 0), M.Slate) KHO.TuongVien:Destroy() print("đã làm hỏng", n + 2)
