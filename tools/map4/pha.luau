-- bản cố tình hỏng để thử bài kiểm: năm chỗ phá, kiem-duong phải bắt đủ. Chạy lại khoi, cong để trả về; KHÔNG lưu sau phần này
local m = MOI("Pha", "Model") m.Parent = KHO local van for _, p in KHO.Cau:GetChildren() do if p.Name == "Van" and p.Position.Y > 60 then van = p break end end P(m, V(60, 30, 4), van.CFrame * CF(0, 12, 0), C3(255, 0, 0), M.Slate)
local c = BC.cong[3] P(m, V(12, 12, 12), CF(c.x + c.fx * 29, H(c.x, c.z) + 4, c.z + c.fz * 29), C3(255, 0, 0), M.Slate) -- vật trong vòng trống
local t = KHO.Khu.DaiSao_guong.LoiLen.Chieu1 t:Destroy() -- mất một chiếu nghỉ
local s for _, d in BC.diem do if d.loai == "SanBoss" then s = d break end end P(m, V(90, 14, 90), CF(s.x + 40, H(s.x, s.z) + 5, s.z), C3(255, 0, 0), M.Slate) -- sân boss vướng
for i = 0, 3 do P(m, V(40, 16, 3), CF(-60, H(-60, 300) + 5, 300) * CFrame.Angles(0, i * math.pi / 2, 0) * CF(0, 0, 18.5), C3(255, 0, 0), M.Slate) end print("đã phá 5 chỗ")
