-- bỏ hết màu và ánh sáng để xem riêng dáng hai bờ. Chạy lại troi,dat,cong,khoi để trả về; KHÔNG lưu file sau phần này
for _, m in {"Snow", "Ground", "Rock", "Cobblestone", "Glacier", "Limestone", "Pavement", "Ice", "Salt", "Slate"} do T:SetMaterialColor(M[m], C3(150, 150, 150)) end
for i, p in KHO:GetDescendants() do if p:IsA("BasePart") and p.Transparency < 1 then p.Color, p.Material, p.Reflectance, p.Transparency = C3(92, 92, 92), M.SmoothPlastic, 0, 0 end if i % 2500 == 0 then task.wait() end end
for _, e in L:GetChildren() do e:Destroy() end for _, e in T:GetChildren() do e:Destroy() end L.GlobalShadows, L.Ambient, L.OutdoorAmbient, L.Brightness, L.ClockTime = false, C3(150, 150, 150), C3(150, 150, 150), 1, 12
local e = Instance.new("ColorCorrectionEffect") e.Saturation, e.Parent = -1, L print("xám")
