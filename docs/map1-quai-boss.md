# Map 1 "Thành Chuông Câm": bổ sung quái và boss nhỏ

Làm 28/12/2026. Ảnh: `docs/anh-map1/65-quai-dot-4.jpg`. Mọi thứ nằm trong `art/Map1_Quai2.rbxm` và `tools/map1/bo-cuc.json`, **không đổi file map, không sửa code**.

## Đã thiếu gì

- 31 trong 37 trại chỉ có mức mặc định 2 lính, 1 chó. Xạ thủ, Hiệp Sĩ Sắt, Kẻ Ném Vạc, Vệ Binh Lễ và đội trưởng có hình, có code nhưng không ra ở trại nào.
- Bốn trong sáu chỗ boss nhỏ chưa ghi con nào đứng.
- Bốn con có thể gặp ở Map 1 vẫn dùng hình cũ, lạc kiểu với phần còn lại.

## Bốn hình vẽ lại

| Tên trong code | Tên | Hình | Khối | Tam giác |
|---|---|---|---|---|
| `KhongLoDa` | Khổng Lồ Đá | Chồng khối cột đẽo dở, đai sắt, nêm và móc cẩu còn trên người, lưng mọc khúc cột và cây chết | 29 | 4.840 |
| `DoTe` | Đồ Tể | Bụng phệ, bao trùm đầu hở một mắt, thòng lọng đeo cổ, móc thịt quanh hông, dao phay to bằng người | 25 | 6.680 |
| `CaiNgucXich` | Cai Ngục | Đầu nhốt trong lồng khóa ngoài, chùm chìa, tay trái đeo cửa ngục, quả tạ xích | 28 | 4.884 |
| `KeSan` | Kẻ Săn | Mũ rộng vành, mặt nạ một khe, áo choàng rách, dây chuông nhỏ, đao móc dài | 21 | 6.624 |

- Giữ nguyên tên, bộ phận và điểm xoay của bản cũ. `MobView` tìm `Map1_Quai2` trước `SuKien`, `QuaiMoi` nên game tự lấy hình mới.
- Bốn con này nằm chung file với bảy con đợt ba. Xuất lại `Map1_Quai2` từ `XemMap1` thì **mất bốn con**, phải ghép lại.

Dựng lại (cần `tools/map2`, có ở nhánh `map2-ban-cuoi`; place `XemQuaiMap2` theo `docs/map2-quai-boss.md`): `LUU=1 node tools/map2/dung.mjs XemQuaiMap2 ../map1/quai-3`, rồi tách thư mục `Map1_Quai3` bằng `tools/tach-quai.mjs`.

## Boss nhỏ: sáu chỗ, sáu con khác nhau

Tên con ghi ở trường mới `Con` của mốc `BossNho`.

| Mốc | Chỗ | `Con` |
|---|---|---|
| `BossNho1` | Nóc tháp | `VuaGiaSat` |
| `BossNho2` | Sân duyệt binh | `KySiGiao` |
| `BossNho3` | Đồn canh | `CaiNgucXich` |
| `BossNho4` | Mỏ đá | `KhongLoDa` |
| `BossNho5` | Gò giá treo | `DoTe` |
| `BossNho6` | Trại vây thành | `CanhMoBua` |

**Bên code cần làm:** `CanhGac` chưa đọc `Con`. Ở nhánh `kind == "BossNho"`, lấy `mark:GetAttribute("Con")` trước, không có mới gọi `B.small(...)`. Chưa sửa thì boss vẫn ra, nhưng bốc ngẫu nhiên.

## Quái ở 37 trại

Số tạm, chưa chơi thử. Cộng cả đội trưởng là **152 con** (trước là 119): 84 lính, 20 chó, 27 xạ thủ, 12 quạ, 9 đội trưởng. Trại đông nhất 6 con. Sáu trại có quạ giữ đúng số đã duyệt.

- `Linh`, `Cho`, `Xa`, `Qua`, `TinhNhue`, `DiaDiem` đều là thuộc tính `CanhGac` đọc sẵn, chỉ cần chép từ `bo-cuc.json` sang mốc.
- `TinhNhue` là thêm một đội trưởng.
- `DiaDiem` = `LauDai` ở tám trại trong thành: mỗi trận bốc một đội quân (giáp sắt, ném vạc hoặc vệ binh lễ) thay cho lính thường.

| Mốc | Chỗ | Bậc | Lính, chó, xạ thủ, quạ | Đội trưởng | Đội quân |
|---|---|---|---|---|---|
| `Trai1` | Lính giữ phố và nền tháp | 2 | 2, 0, 1, 0 | có | quân thành |
| `Trai2` | Lính giữ phố và nền tháp | 2 | 3, 0, 1, 0 |  | quân thành |
| `Trai3` | Đống rơm cháy | 1 | 2, 1, 0, 0 |  |  |
| `Trai4` | Lều lính đào ngũ bên ruộng bỏ hoang | 1 | 3, 0, 0, 0 |  |  |
| `Trai5` | Chốt chặn đường | 1 | 2, 0, 1, 0 |  |  |
| `Trai6` | Đá chắn gió | 2 | 2, 2, 0, 0 |  |  |
| `Trai7` | Lán tiều phu | 2 | 3, 0, 1, 0 |  |  |
| `Trai8` | Lều dưới chân cầu dẫn nước phía bắc | 1 | 2, 0, 1, 0 |  |  |
| `Trai9` | Bãi tập bắn cũ | 2 | 1, 0, 3, 0 |  |  |
| `Trai10` | Trại trên đường về làng | 1 | 3, 1, 0, 0 |  |  |
| `Trai11` | Chốt lính canh lối vào sân boss phía nam | 1 | 2, 0, 1, 0 |  |  |
| `Trai12` | Bãi lều quân vây thành | 1 | 3, 1, 1, 0 |  |  |
| `Trai13` | Lán thợ mỏ dưới đáy hố | 3 | 3, 0, 1, 0 | có |  |
| `Trai14` | Trại chặn Đường Tây Bắc | 3 | 2, 1, 2, 0 | có |  |
| `Trai15` | Trại giữa vườn quả chết | 2 | 2, 0, 0, 2 |  |  |
| `Trai16` | Bãi mộ lính mới đắp | 1 | 2, 1, 0, 1 |  |  |
| `Trai17` | Trại sát rìa sương phía đông nam | 1 | 1, 2, 0, 0 |  |  |
| `Trai18` | Lính cướp trong sân giếng làng cháy | 2 | 3, 0, 1, 0 | có |  |
| `Trai19` | Lính giữ phố và nền tháp | 1 | 2, 1, 1, 0 |  | quân thành |
| `Trai20` | Lính giữ phố và nền tháp | 1 | 3, 0, 0, 0 |  | quân thành |
| `Trai21` | Lính giữ phố và nền tháp | 1 | 2, 0, 2, 0 |  | quân thành |
| `Trai22` | Lính giữ phố và nền tháp | 2 | 2, 1, 1, 0 | có | quân thành |
| `Trai23` | Lính giữ phố và nền tháp | 3 | 2, 0, 2, 0 | có | quân thành |
| `Trai24` | Lính giữ phố và nền tháp | 3 | 3, 1, 0, 0 | có | quân thành |
| `Trai25` | Lều tướng của quân vây thành | 2 | 3, 0, 1, 0 | có |  |
| `Trai26` | Lán thợ đẽo đá | 2 | 3, 1, 0, 0 |  |  |
| `Trai27` | Chỗ ở của đao phủ: lều da | 2 | 2, 0, 0, 3 |  |  |
| `Trai28` | Lính cướp chặn cầu | 1 | 2, 0, 2, 0 |  |  |
| `Trai29` | Lán lính dưới vòm cầu dẫn nước | 2 | 2, 1, 1, 0 |  |  |
| `Trai30` | Trại nhỏ người mới: hai lều | 1 | 2, 0, 0, 0 |  |  |
| `Trai31` | Xe công thành cháy trước đoạn tường vỡ phía đông | 2 | 3, 1, 1, 0 |  |  |
| `Trai32` | Đoàn xe lương đổ | 2 | 2, 1, 0, 1 |  |  |
| `Trai33` | Hố thiêu xác | 2 | 2, 0, 0, 3 |  |  |
| `Trai34` | Chòi gác trong rừng cây khô | 1 | 2, 0, 0, 2 |  |  |
| `Trai35` | Bến gỗ bên sông cạn | 2 | 2, 0, 2, 0 |  |  |
| `Trai36` | Miệng hầm công thành chống gỗ | 3 | 3, 2, 0, 0 | có |  |
| `Trai37` | Trạm dịch cháy | 1 | 1, 2, 0, 0 |  |  |

## Đã thử trong game

Chạy bài `chayLinh2` cho bốn con mới, trên map cũ: đứng, đi, đánh trúng người, ngã, biến mất đều đúng, khớp không hở. 34/38 mục đạt. Bốn mục trượt cũng trượt y hệt với hình cũ: ba con to không hiện thanh máu sau cú đánh nhẹ, Kẻ Săn đứng chùng gối nên chân lún 0,79 stud.

## Chưa thử

- Chưa chơi thử số quái mới, vì Map 1 chưa nối vào trận.
- Chưa đo trên điện thoại thật.
