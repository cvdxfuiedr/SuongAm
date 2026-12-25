# Hợp đồng bước 5: 4 nhân vật + 2 boss

## Nhân vật
- Số nằm ở `shared/NhanVat.luau`, luật ở `shared/NhanVatLogic.luau` (thuần, `tests/nhan-vat.spec.luau`). Server chạy trong `server/PhepNhanVat.luau`, client vẽ ở `client/NhanVatView.luau`.
- `mods.hero` = tên nhân vật (`LootLogic.mods` ghép vào). `CombatLogic.HEROES` nạp giống `WEAPONS`; không nạp thì mọi thứ như bước 4.
- Kiểu đòn mới trong `CombatLogic`: `shot` (bắn, chỉ Thợ Săn), `skill`, `ult`. Đi chung đường với `light`, `heavy`: client đoán trước, server chạy lại, tới `hitAt` mới có tác dụng.
- Trường thêm trong `f`: `skillAt` (lúc dùng lại được kỹ năng), `ult` 0..100, `mask` "do" | "trang", `focus` (số mũi trúng liền), `ambush` (hết giờ đòn mạnh), `shield`, `haste`, `firm`, `regen`. Server gửi kèm mọi tin "me" trong `d.nv`.
- Kết quả trúng đòn mới: `tough` = mất máu nhưng không bị ngắt (đứng trong Vòng Khiên, hoặc Tiên Phong đang vững).
- Thứ đặt dưới đất: `khien`, `day`, `mua`, `an`, `bong`. Sự kiện "phep" gửi mọi client: `op` = `cast | dat | mat | no | ban | xoa`.
- `bong` (Vở Cuối) thêm mục tiêu giả `{ decoy = true }` vào danh sách người cho boss và quái: có bóng thì chỉ nhắm bóng.
- Chọn nhân vật ở sảnh, kênh "Sanh" lệnh `nv <tên>`, lưu ở `Kho` trường `nv`. Mỗi người cầm vũ khí khởi đầu riêng.

| | Máu | Khác | Vũ khí đầu | Kỹ năng | Hồi |
|---|---|---|---|---|---|
| Tiên Phong | +15% | chạy chậm 4% | Chùy Dài | Quật | 12s |
| Thợ Săn | -8% | bắn khi địch ở xa | Gươm Dài | Dây Bẫy | 14s |
| Thợ Khắc Ấn | -5% | | Giáo Dài | Đặt Ấn | 5s |
| Kịch Sĩ | -5% | né rẻ 10% | Gươm Dài | Đổi Mặt Nạ | 6s |

## Boss
- Đêm 1 gặp Kẻ Gác Chuông hoặc Cặp Chó Xích theo seed của trận. Đêm 3: trùm do cả đội chọn ở bia đá trong sảnh, thuộc tính `workspace.TrumCuoi` (`""` = ngẫu nhiên).
- `NightConfig[n].boss` vẫn là boss mặc định; danh sách ở `NightConfig[n].list`. `NightConfig.pick(n, seed, want)` trả về dòng đang dùng.
- Cặp Chó Xích dùng lại đường hình phụ (`clones`) nhưng hình phụ là con thật: `cfg.PAIR`. Mỗi con một thanh máu, thanh trên màn là tổng.
- Mẹ Đầm Lầy: đòn `spots` có `burn` + `burnPhase = 1`: chỗ nổ thành vũng nước nằm lại, dùng chung `zones` với lửa. `cfg.POOL` đổi hình sang nước, `cfg.DRY` giữ một phần vòng quanh boss luôn khô.
- Boss có từ 2 thân: thân đang giơ đòn mà ở ngoài khung nhìn thì hiện mũi tên `MuiTenDon` ở mép màn, mọi thân như nhau (không lộ hình thật của Nữ Hoàng).
- Xem dáng boss không cần Studio: `node tools/xem-dang.mjs <TênBoss>`, ảnh ra `tmp/dang/`.
