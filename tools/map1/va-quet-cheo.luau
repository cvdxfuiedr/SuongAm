-- Sửa hai chỗ sau lần quét chéo mà không dựng lại cả dat2: dời tường viền về đúng đường viền, lấp khe cạnh cầu thang bắc nền tháp.
--   node tools/map1/dung.mjs <cửa sổ> va-quet-cheo       Chạy lại bao nhiêu lần cũng được
local g = KHO.DatPhu for _, p in g:GetChildren() do if p.Name == "TuongVien" or p.Name == "DaLapKhe" then p:Destroy() end end
local DA1, DA2, DA3, XAM = C3(90, 87, 84), C3(78, 76, 73), C3(64, 62, 60), C3(66, 65, 66)
--@chep dat2.luau | -- ===== tường chặn vô hình | -- ===== sương thấp
local n = {} for _, p in g:GetChildren() do if p.Name == "TuongVien" or p.Name == "DaLapKhe" then p.Locked = true n[p.Name] = (n[p.Name] or 0) + 1 end end print("tường viền", n.TuongVien, "đá lấp khe", n.DaLapKhe)
