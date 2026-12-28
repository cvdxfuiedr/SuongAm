# Hợp đồng nối Map 1 vào game (nhánh buoc-11)

Bàn giao gốc của người vẽ: `docs/ban-giao-map1.md`. File này là phần hai bên code phải theo để ghép vào nhau.

## Nền chung (đã có)
- `workspace.Map1` (hình, va chạm) và `workspace.Terrain` nằm thẳng trong workspace. Script `XaGan` của map tìm đúng `workspace.Map1`, đừng chuyển chỗ, đừng đổi tên.
- `workspace.BanDo` giờ là Model rỗng: chỉ giữ `Moc` (mốc dựng lúc chạy), `TrangThai`, thuộc tính `Tam`.
- `Shared.Map1Data`: tự sinh từ `tools/map1/bo-cuc.json` (`node tools/map1/xuat-bo-cuc.mjs`). `DIEM[loại]`, `KHU`, `NOI`, `VIEN`, `TANG`, `NUOC`, `TUONG`, `DUONG`, `CAU_DAN`, `LOI_TAT`, `MOC_NHIN`, `HALF` = 1800.
- `Shared.MatDat.list(them)`: danh sách vật tính là đất, tường. Tia dò đất, dò vách nào cũng lấy ở đây, đừng liệt kê tay.
- Đất không phẳng: phố 0, nền tháp 39, đáy mỏ -28, gò 24, nóc tháp 198, ngọn tháp 345. Tia từ trên trời xuống phải bắt đầu cao hơn 345 và không được tưởng mái nhà là đất.

## Mốc trong `BanDo.Moc`
- Part tàng hình, neo, không va chạm, tên = loại + `i` trong `Map1Data.DIEM` (`Trai27`, `SanBoss1`), riêng `TamBanDo` không số.
- `TamBanDo`, `SanBoss`, `XuatPhat` có ngay từ đầu (trước `Run.init`). Các mốc khác dựng ở `BoCuc.build`.
- Thuộc tính: mọi trường viết hoa của điểm; `O` = id ô; `DiaDiem` = loại ô.

## `BoCucLogic.plan(seed)`: giữ nguyên dạng cũ, thêm `y`
`{ seed, xuatPhat = { i, x, z, yaw }, sanBoss = { { i, x, z, yaw } x3 }, o = { { id, loai, x, y, z, vung, ten, quan?, ngay?, khu? } }, khoBau = {}, bo = {} }`
- `loai`: `Trai`, `BossNho`, `LaiBuon`, `TruChuong`, `NhaNguyen`, `LoRen`, `BossMap`. Rương không nằm trong `o`.
- `id`: `T`+i, `BN`+i, `LB`+i, `TC`+i, `NN`+i, `LR`+i, `BM`+i.
- `BoCucLogic.vung(x, z)` trả về vùng màu nền: `thanh` | `dong` | `nui` | `rung` | `lang`.
- Bản đồ vẽ địa hình, đường, tường, nước thẳng từ `Map1Data`, còn dấu địa điểm thì từ `plan`.
- `BanDo.TrangThai`: như cũ (tên mốc = `id`, thêm `|x` là đã dọn).

- Mỗi trận chỉ 4 trong 7 `NhaNguyen` còn đèn (có trong `plan`, có mốc, cầu nguyện được); 3 cái kia chỉ là cảnh. `BoCucLogic.NHA_NGUYEN`.
- Ô có thêm: `i` (số trong `Map1Data.DIEM`), `yaw`, `chat` (6 boss nhỏ mang 6 chất). `quan.Doi` = quân của thành (T1, T2, T23, T24).
- `BossMap` chọn trong `BoCucLogic.BAI` (21 chỗ đã đo trống trong Studio), tránh 3 sân boss của trận và chỗ xuất phát.

## Sân boss, sảnh
- `workspace.SanDau` lúc chạy chỉ còn `TamSan`, `DiemBoss`, `DiemNguoi` và `VongSuong` (server/VongSan: vòng chặn bán kính 56, thuộc tính `Dong`). Cảnh sân là của Map 1.
- Sảnh dời tới (0, 0, -5000) lúc nạp (server/Sanh), file art vẫn để nguyên.
- Mốc `TruChuong`, `NhaNguyen`, `LoRen` dùng hình có sẵn của map, code chỉ gắn lời nhắc.

## Chia việc
| Bên A (máy chủ, luật) | Bên B (máy khách, hình) |
|---|---|
| `shared/`: BoCucLogic, RunConfig, FogLogic, BossMapLogic, SuKienLogic, DiaDiemLogic, LootLogic, ArtNames, NightConfig | `shared/`: BanDoLogic, HuongDanLogic, Theme, TouchLayout, `Chu/*` |
| mọi file `server/` trừ Main và AutoTest của B | `client/*`, `server/Main.server.luau` |
| bài thử `chayM1*` trong `server/AutoTest_chayM1*.luau` | bài thử `chayBD*`, `anhM1*` |
| test tính toán của các file mình giữ | test tính toán của các file mình giữ, `docs/co-che-game.md`, README |
