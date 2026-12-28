# Mốc và chỗ nối của map lớn (bước 9)

Dựng bởi `server/BoCuc.luau` theo `shared/BoCucLogic.luau`. Hình ở `art/BanDoLon.rbxm` (cố định) và `art/CongTrinh.rbxm` (công trình), sinh bằng `node tools/tao-map-lon.mjs`.

## API
```lua
BoCucLogic.plan(seed)  -- { seed, xuatPhat = {i,x,z,yaw}, sanBoss = {{i,x,z,yaw} x3}, lauDai = {san = 1..3, ham = 0..1, noc = 0..1},
                       --   o = {{id, loai, x, z, yaw, vung, kieu, quan?, ngay?}}, khoBau = {{x,z,o}}, bo = {{x,z,o}} }
BoCuc.build(seed)      -- Run gọi 1 lần đầu trận, TRƯỚC Loot.start / Mobs.start. Trả về workspace.BanDo.Moc
BoCuc.plan             -- bố cục đang dựng
BoCuc.marks(oId)       -- mọi mốc của một ô
BoCuc.state(oId), BoCuc.setState(oId, "xong")   -- đặt "xong" thì mọi mốc của ô có Attribute Xong = true, bản đồ mờ biểu tượng đi
```
- **`x`, `z` trong plan đo từ mốc `TamBanDo`**, không phải toạ độ thế giới. Cần toạ độ thế giới thì đọc `Position` của mốc.
- `workspace:GetAttribute("BoCuc")` = seed của bố cục đang dựng (client dùng để tính lại plan).
- Địa hình để dò mặt đất, tầm nhìn: `workspace.BanDo.Hinh` **và** `workspace.BanDo.CongTrinh` (thư mục này bị dựng lại mỗi trận, đừng giữ tham chiếu cũ).
- Chân mốc nằm đúng mặt sàn (hầm: y = -18 hoặc -20, nóc: 22 hoặc 44). **Đừng dò mặt đất từ trên trời xuống** cho mốc trong nhà, trong hầm: dò từ y mốc + 3 xuống.

## Attribute chung của mọi mốc công trình
`O` = id ô (`N5`, `L1`, `LD` là lâu đài) | `DiaDiem` = mã loại | `Vung` = rung / dam / nui / dong / thanh | `Khu` = san / ham / noc (chỉ lâu đài) | `Xong` = true khi đã dọn.

## Mốc cố định (BanDoLon, có từ lúc mở game)
| Tên | Số | Ghi chú |
|---|---|---|
| `TamBanDo` | 1 | (0, 0, 2000) |
| `SanBoss1-6` | 6 | y = 0,2, nền 160 x 160 trống |
| `XuatPhat1-8` | 8 | mặt nhìn vào giữa map |
| `CotGio1-12`, `DayGio1-6a/b` | 12, 12 | MAP tự dùng |

## Mốc theo trận (đánh số liền từ 1, số thật trên 200 seed)
| Tên | Số | Attribute riêng, ghi chú |
|---|---|---|
| `BossNho<n>` | 12-13 | boss nhỏ. `Khu`=ham có `Co`=vua, `Khu`=noc có `Co`=lon. Nhà thờ, pháo đài (trên nóc y=22), phế tích, mỏ (con giữ đá mài), lâu đài |
| `Trai<n>` | 29-32 | bãi quái: `Bac, Linh, Cho, Xa, Qua, TinhNhue` (`Qua`: số Quạ Chân Sắt). Gồm cả quân gác trong pháo đài, nhà thờ, phế tích, mỏ và 7 nhóm trong lâu đài |
| `Ruong<n>` | 39-46 | `Bac` 1-3, `Kieu` = go / quy / laudai / kho. `Kieu`=kho nằm trong hầm phế tích (sau boss) và trong tháp ấn (sau `CuaThap`) |
| `Thung<n>` | 80-96 | thùng, bình vỡ được |
| `GiaVuKhi<n>` | 8 |  |
| `LoRen<n>` | 3 | 1 trong lâu đài (`O`=LD) |
| `Nguc<n>` | 5 | hầm mộ khóa của bước 7, mặt trước -Z |
| `NhaNguyen<n>` | 3-4 |  |
| `TruChuong<n>` | 10-12 |  |
| `LaiBuon<n>` | 4-5 | `Hiem`=true ở thị trấn (0-1) |
| `BanDoKho<n>` | 2 | trong pháo đài. Đọc xong thì gọi `BoCuc.reveal(mốc)`, xem dưới |
| `KhoBau<n>` | 2 | gần pháo đài, `O` = id pháo đài chỉ tới nó |
| `Bo<n>` | 2-3 | bọ đeo bùa, `O` = id pháo đài chỉ tới nó |
| `BossMap<n>` | 7-8 | `Ngay`=1: có từ ngày 1 (2-3 con), `Ngay`=2: chỉ hiện từ ngày 2 |
| `An<n>` | 9 | 3 ấn quanh mỗi tháp, cùng `O` |
| `CuaThap<n>` | 3 | cửa tháp 6 x 9 |
| `TuongGia<n>` | 4 | tường giả 8 x 10 của phòng giấu trong phế tích |
| `CuaKho<n>` | 1 | cửa kho bùa trong hầm lâu đài 10 x 12 |
| `KhoBua<n>` | 1 | trong hầm lâu đài, sau `CuaKho` |
| `Quang<n>` | 14-21 | quặng, 7 mỗi mỏ, mặt trước nhìn ra lòng hầm |

Mốc **có kích thước thật của tấm chắn** (đặt khối đúng `Size` và `CFrame` của mốc là kín cửa): `CuaThap`, `TuongGia`, `CuaKho`. Chưa dựng tấm thì cửa để ngỏ.

## Ô trống
Ô không được chọn thì chỉ là bãi đất. Sân boss không dùng tới vẫn là nền đá trống.

## Bản đồ trong pháo đài
`BoCuc.reveal(oId)` (server): kho báu và bọ của pháo đài đó hiện trên bản đồ cả đội (đặt Attribute `Lo` = true trên các mốc `KhoBau`, `Bo` có cùng `O`).
Boss ngoài map ngày 2, kho báu: xong thì đặt `mốc:SetAttribute("Xong", true)` cho riêng mốc đó.

## Nhịp ngày
`RunConfig.DAY` đã chia cho `R.NHANH`. Giờ ghi trong luật nào tính theo nhịp ngày thì đọc từ `R.DAY`, đừng ghi cứng.

## Đi lại (server/DiChuyenMap, client/DiChuyenMap, số ở DiChuyenLogic: GIO, DAY, TREO)
- Client tự bay cho mượt, server chỉ kiểm. Kênh `DiChuyen`: `("day", i, "a"|"b")` xin bám dây gió, `("treo", Vector3)` xin trèo gờ, `("dau", x, z)` cắm dấu, `("dau")` nhổ dấu. Server gửi lại `"vuc"` khi vừa cứu người rơi vực.
- `ChongHack.grant(p, g)`: cho phép một kiểu đi lạ (`gio`, `day`, `treo`) để khỏi bị kéo về. **Kiểu đi mới nào làm người bay, lướt nhanh hơn 40 stud/giây thì phải cấp phép kiểu này.** Server tự dời người thì vẫn gọi `ChongHack.place`.
- `ChongHack.floor(p)`: độ cao mặt đất người đó đứng gần nhất.
- Rơi vực: về mép, mất 15% máu, không chết vì rơi.

## Dấu trên bản đồ
Attribute `Dau` (Vector3, toạ độ thế giới) trên Player. Mỗi người 1 dấu, cả đội thấy (ghim trên bản đồ, biển ở xa, mũi tên mép màn). Đầu trận tự xóa.

## Bản đồ (client/BanDoView, luật ở BanDoLogic)
- Biểu tượng mờ đi khi mọi mốc của ô có `Xong`; nhà nguyện mờ theo từng người (`LootView.usedChapel`).
- `BossMap` chỉ hiện từ ngày 2, `KhoBau` và `Bo` chỉ hiện khi mốc có `Lo`.

## Xem và đo
- `node tests/map-lon.mjs [seed]`: đi được tới mọi mốc, trong giới hạn khối, không lọt ra ngoài.
- `D:\tools\Blender\blender.exe -b -P tools/xem-anh-map-lon.py -- [seed=1] [tren] [cheo] [laudai] [ham] [mau] [mat]`: ảnh ra `tmp/map/`.
- `tools\autotest.ps1 -Phan chayMap -TimeoutSec 700`, rồi `node tools/xem-canh.mjs chayMap`: chạy thật trong Studio và dựng lại hình.
- `-Phan chayNap`: máy khách giữ bao nhiêu khối ở 14 chỗ, khung nào khựng và vì sao, về sảnh có đủ hình không.
- `-Phan chayDuong`: chạy bộ từ 8 chỗ xuất phát tới sân boss, có kẹt ở đâu không. `-Phan chayTui`: chết ở hầm, lầu, nóc, vực thì túi Đốm Sáng nằm đúng tầng.
- Sửa tay `art/BanDoLon.rbxm`, `art/CongTrinh.rbxm` thì chạy lại `map-lon.mjs`. `node tools/tao-map-lon.mjs --lam-lai BanDoLon,CongTrinh` **ghi đè, mất hết đồ sửa tay**.

## Map nạp dần: máy khách KHÔNG có đủ map
- Bán kính nạp 400 stud (tối thiểu 192). Luôn giữ: nền đất, viền map, bộ khung lâu đài (`LauDai.Khung`: mảng tường, tháp to). Còn lại, kể cả **mốc, sảnh, sân boss**, ở xa thì máy khách không có.
- Code client đừng đọc `BanDo.Moc`: tâm map ở Attribute `Tam` của `BanDo`, chỗ đứng của ô tính từ `BoCucLogic.plan(workspace:GetAttribute("BoCuc"))`, đã dọn hay đã lộ thì đọc thư mục `BanDo.TrangThai` (Attribute `tên mốc = "id ô|x|l"`, x = xong, l = lộ). Server cứ `SetAttribute("Xong")` trên mốc như cũ, BoCuc tự chép sang.
- Đồ nạp lại thì đổi của riêng máy khách (chữ lời nhắc, độ trong) có thể mất: nghe `ChildAdded` rồi điền lại.
- Vào trận, sang ngày: `Run` chia việc dựng ra nhiều nhịp (`Run.loading`). Gọi thẳng `Run.startMatch` thì vẫn xong ngay.
