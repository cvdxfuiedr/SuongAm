# Map 2 "Rừng Tro Tàn": hình quái và boss

Hình xem ở `docs/anh-map2/05-quai.jpg` và `docs/anh-map2/06-boss.jpg`. Luật chơi của từng con ở `docs/map2-net-rieng.md`.

- `art/Map2_Quai.rbxm`: thư mục `Map2_Quai` có `GocCayRinh`, `NaiSo`, `ThoDotThan`, `KeGaiBay`, đồ rời `BaySat`.
- `art/Map2_Trum.rbxm`: thư mục `Map2_Trum` có `LonThan`, `ThoSanCutSung`, `NguoiGanhThan`, `ChuaNaiBaBong`, `BongNai`, đồ rời `TenGac`.

## Cách ráp (giống bộ quái Map 1)

- Mỗi con là một `Model`. Mỗi bộ phận là một `Model` con, trong có `Khop` (khối vô hình) đặt đúng tâm xoay.
- Bàn chân ở y = 0, mặt nhìn về -Z, tay phải ở +X. Đơn vị là stud, tọa độ khớp dưới đây tính từ điểm giữa hai chân.
- Người: `Than, Dau, TayTrai, TayPhai, ChanTrai, ChanPhai, VuKhi`. `VuKhi` gắn vào `TayPhai`, các phần khác gắn vào `Than`.
- Bốn chân: `Than, Dau, ChanTT, ChanTP, ChanST, ChanSP, Duoi`, tất cả gắn vào `Than`.
- Góc: tay chân x dương là đưa ra trước; thân và đầu x âm là cúi ra trước; `cao` nhấc cả người.
- Mọi khối đã neo, không va chạm. Vùng trúng đòn do code tự đặt.
- Góc mẫu cho từng dáng nằm ở `tools/map2/quai-dang.luau`, chép sang bảng dáng của game được.

**Bên code cần thêm:** `MobView` hiện xóa mọi bộ phận không có tên trong bộ xương chuẩn. Ba con có phần riêng nên phải khai thêm:

| Con | Phần riêng | Gắn vào |
|---|---|---|
| `NguoiGanhThan` | `SotTrai`, `SotPhai` | `Than` |
| `ChuaNaiBaBong` | `Ao`, `Gay`, `MatTrai`, `MatPhai` | `Than`, `TayPhai`, `Dau`, `Dau` |
| `BongNai` | `Ao`, `Gay`, không có chân | `Than`, `TayPhai` |

## Bốn quái

### Gốc Cây Rình (`GocCayRinh`)
- **Hình:** gốc cây cháy gãy ngang. Khúc trên là đầu, bản lề ở gáy, mở ra là miệng đầy răng gỗ. Tay rễ dài, vuốt nhạt màu.
- **Khớp:** Than (0; 2,2; 0), Dau (0; 4,75; 0,8), tay (±0,95; 4,25; 0), chân (±0,5; 2,3; 0). Không có `VuKhi`.
- **Dấu hiệu nhận ra khi rình:** một khe nứt dọc còn than, mảnh vải đỏ và xương mắc ở gốc, không phủ rêu. Gốc cây thật của map không có mấy thứ này.
- **Dáng `Rinh`:** hạ cả người 1,75 stud cho chân chìm xuống đất. Khi hạ, code phải bỏ qua việc chân xuyên nền.
- **Đòn gợi ý:** vồ thẳng (đầu ngửa há miệng rồi mới lao, báo trước 0,6 giây); quét tay rễ vòng trước mặt.

### Nai Sọ (`NaiSo`)
- **Hình:** nai cháy gầy trơ sườn, sọ trắng, gạc như cây cháy, than đỏ giữa kẽ sườn. Đỉnh gạc cao khoảng 9,8.
- **Khớp:** Than (0; 4; 0,2), Dau (0; 4,7; -1,6), chân trước (±0,48; 4; -1,1), chân sau (±0,45; 4,1; 1,4), Duoi (0; 4,5; 2,2).
- **Đòn gợi ý:** cúi đầu cào đất (`Hu`) rồi húc thẳng từ xa (`Lao`); trúng cây thì choáng 2 giây; đá hậu khi có người đứng sau.

### Thợ Đốt Than (`ThoDotThan`)
- **Hình:** lò than biết đi. Thân là đống củi bó đai sắt, bụng là cửa lò có chấn song, nón vỏ cây, ống khói sau lưng, cào than cán dài.
- **Khớp:** Than (0; 2,7; 0), Dau (0; 5,35; -0,15), tay (±1; 4,9; 0), chân (±0,48; 2,75; 0), VuKhi (1,5; 2,45; -0,45).
- **Đòn gợi ý:** bổ cào kéo người lại gần; ưỡn bụng hất than từ cửa lò ra một vệt cháy trước mặt; chết thì để lại đống than nóng vài giây.

### Kẻ Gài Bẫy (`KeGaiBay`)
- **Hình:** người gù khoác áo lá úa, mặt nạ gỗ dài, bẫy sắt há răng sau gáy như vầng sáng, câu liêm cán dài.
- **Khớp:** Than (0; 2,5; 0,1), Dau (0; 4,95; -0,4), tay (±0,8; 4,6; -0,05), chân (±0,42; 2,5; 0,1), VuKhi (1,32; 2,05; -0,55).
- **Đòn gợi ý:** vừa lùi vừa thả bẫy; móc câu liêm kéo người vào bẫy; bẫy dính cả quái.
- **`BaySat`:** gồm `Goc`, `HamTrai`, `HamPhai` (hai hàm gắn vào `Goc`). Mở là để nguyên; sập thì xoay z hàm trái -82, hàm phải 82. Đường kính khoảng 3 stud.

## Ba boss nhỏ

### Lợn Than (`LonThan`)
- **Hình:** lợn lòi khổng lồ, mào than vỡ dọc lưng, lửa ở kẽ. Nanh trái cong quá mắt, nanh phải gãy, lưng cắm ba ngọn giáo gãy. Dài khoảng 13, mào cao khoảng 9.
- **Khớp:** Than (0; 4,2; 0), Dau (0; 4,7; -3,4), chân trước (±1,2; 4,4; -2,35), chân sau (±1,05; 4,1; 2,6), Duoi (0; 4,6; 4,2).
- **Đòn gợi ý:** húc thẳng đường dài, trúng tường nứt thì mở phòng, trúng võng thì vướng; hất nanh trái (né sang bên nanh gãy là an toàn); rùng mình văng than quanh người.

### Thợ Săn Cụt Sừng (`ThoSanCutSung`)
- **Hình:** thợ săn cao gầy đội sọ nai, một gạc còn nguyên, một gạc cưa cụt bịt sắt, áo choàng đuôi én, cung ghép từ hai nhánh gạc. Đầu cao khoảng 9,8, đỉnh gạc khoảng 12,8.
- **Khớp:** Than (0; 4,4; 0), Dau (0; 7,88; -0,07), tay (±1,11; 7,38; 0), chân (±0,51; 4,26; 0), VuKhi (1,82; 3,55; -0,64).
- **Cung:** dựng đứng, bụng cung về -Z. Khi giương, tay phải x = 90 và `VuKhi` x = -90 để cung vẫn đứng.
- **Đòn gợi ý:** bắn một tên mạnh, tên cắm lại đất; bắn ba tên hình quạt; đổi chỗ giữa các chân vòm; tự gài bẫy và có thể bị dụ lùi vào bẫy của mình.
- **`TenGac`:** mũi tên rời, mũi về -Z, dài khoảng 5,4, chỉ có `Than`.

### Người Gánh Than (`NguoiGanhThan`)
- **Hình:** khổng lồ da nứt như than, trùm bao tải, đòn gánh ngang lưng treo hai sọt than đỏ, xẻng xúc than. Đầu cao khoảng 12,5.
- **Khớp:** Than (0; 4,55; 0,09), Dau (0; 9,8; -0,53), tay (±1,84; 9,1; 0), chân (±0,96; 4,38; 0), VuKhi (2,84; 3,85; -1,05), SotTrai và SotPhai (±4,11; 9,84; 2,01).
- **Phá sọt:** khớp sọt nằm ở móc treo nên sọt đung đưa được. Sọt vỡ thì ẩn hoặc thả rơi cả `SotTrai` hay `SotPhai`; đòn gánh vẫn còn trên lưng. Dáng `MatSot` là lệch người khi mất sọt trái.
- **Đòn gợi ý:** bổ xẻng; xúc than hất hình quạt; xoay người quật hai sọt. Mất sọt nào thì bên đó hết đòn quật, nhưng sân có thêm lửa.

## Trùm: Chúa Nai Ba Bóng

### Bản chính (`ChuaNaiBaBong`)
- **Hình:** chúa nai đứng hai chân móng, tim than trong lồng ngực, áo choàng ba vạt kéo lê, đao gạc. Hai bên đầu đeo hai mặt sọ phụ, một trắng tro, một cháy đen. Đầu cao khoảng 14, đỉnh gạc khoảng 19.
- **Khớp:** Than (0; 6,24; 0,2), Ao (0; 11,12; 0,68), Dau (0; 11,31; 0,23), MatTrai và MatPhai (±0,59; 13,16; 0,1), tay (±1,76; 10,63; 0,2), chân (±0,7; 6,05; 0,2), Gay (2,93; 4,88; -0,94).
- **Tách bóng:** dang tay (dáng `Tach`), ẩn `MatTrai` và `MatPhai`, cùng lúc cho hiện hai `BongNai` ở hai bên. Nhập lại thì hiện hai mặt lên.

### Bản bóng (`BongNai`)
- **Hình:** cùng dáng và cùng khớp với bản chính nhưng không có tim than, mặt phụ và chân; dưới là vạt khói rách. Nhẹ hơn nhiều nên hai bóng cùng lúc vẫn ổn.
- **Cách phân biệt trong lúc đánh:** con nào có tim đỏ là con thật.
- Muốn bóng mờ thì code đặt độ trong khoảng 0,2 đến 0,3. File để đặc cho nhẹ máy.

**Đòn gợi ý:** chém đao vòng rộng; giậm móng nổi gạc nhọn thành hàng; ba con cùng lao chéo qua giữa sân. Đánh một mình thì hai bóng đứng ngoài, thay phiên vào.

## Độ nặng

| Tên | Khối | Tam giác |
|---|---|---|
| `GocCayRinh` | 25 | 4.390 |
| `NaiSo` | 20 | 5.466 |
| `ThoDotThan` | 31 | 6.524 |
| `KeGaiBay` | 25 | 6.828 |
| `BaySat` | 3 | 1.054 |
| `LonThan` | 29 | 5.028 |
| `ThoSanCutSung` | 33 | 5.310 |
| `TenGac` | 3 | 406 |
| `NguoiGanhThan` | 35 | 10.626 |
| `ChuaNaiBaBong` | 41 | 9.040 |
| `BongNai` | 12 | 5.558 |

Mức của sổ phong cách: quái dưới 50 khối, trùm không quá 50.000 tam giác. Trùm có 41 khối, nhiều hơn mốc gợi ý 30, vì có thêm áo, đao và hai mặt phụ là phần rời.

## Dựng lại

```
rojo build tools/map2/quai-xem.project.json -o XemQuaiMap2.rbxlx
node tools/map1/dung.mjs XemQuaiMap2 giap
node tools/map2/dung.mjs XemQuaiMap2 quai-san,quai-goc-cay,quai-nai-so,quai-tho-dot-than,quai-ke-gai-bay
node tools/map2/dung.mjs XemQuaiMap2 boss-lon-than,boss-tho-san,boss-ganh-than,boss-chua-nai
node tools/tach-quai.mjs XemQuaiMap2.rbxlx Map2_Quai art/Map2_Quai.rbxm
node tools/tach-quai.mjs XemQuaiMap2.rbxlx Map2_Trum art/Map2_Trum.rbxm
```

Mở file place bằng Studio trước lệnh thứ hai. Trước khi xuất phải lưu place: thêm `LUU=1` vào lệnh dựng cuối. `quai-do-nghe.luau` là đồ nghề chung, `quai-xem.luau` để bày quái ra xem dáng.

## Chưa thử

- Chưa chạy với code game: mới ráp khớp trong place xem riêng, theo cùng công thức.
- Chưa đo trên điện thoại thật.
- Chưa có hoạt ảnh, chỉ có góc mẫu của vài dáng.
