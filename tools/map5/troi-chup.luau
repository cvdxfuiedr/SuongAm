-- tạm bỏ mù và mây để chụp toàn cảnh cho rõ; chụp xong phải chạy lại phần troi
for _, e in L:GetChildren() do if e:IsA("Atmosphere") then e:Destroy() end end for _, e in T:GetChildren() do if e:IsA("Clouds") then e:Destroy() end end L.ClockTime, L.Brightness = 15.6, 3 print("bỏ mù để chụp")
