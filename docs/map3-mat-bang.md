# Map 3: Đầm Chuông Chìm, mặt bằng

**Sếp đã duyệt ngày 2026-12-29**, Nhà Thờ Chìm đổi thành chìm hẳn ngày 1. Bản trên giấy, chưa dựng khối. Ý tưởng: [map3-y-tuong.md](map3-y-tuong.md), hướng A. Cỡ 3.600 stud.

![Mặt bằng Map 3](anh-map3/01-mat-bang.png)

## Sửa 31/12/2026: chỉ còn một hồ sâu
Bạn sếp chơi thử thấy nhiều hồ quá, chạy nhanh là rơi xuống chết. Giờ chỉ **Lòng Phố Chìm** (Nhà Thờ Chìm, Hố Chuông) là sâu. Bốn hồ nhỏ, hai kênh, Rãnh Sâu (nay là Lạch Đông) và Cửa Xả thành nước nông 1,5 stud, bờ thoải, tự đi lên được. Vá bằng `mot-ho.mjs` sau `bo-tri.mjs`, trại, sân, khu giữ nguyên chỗ. Mặt bằng cũ: `mat-bang.mjs --cu`.

![Trước và sau](anh-map3/08-truoc-sau-mot-ho.png)

| | Trước | Sau |
|---|---|---|
| Nước sâu | 26% map | 13% |
| Nước nông | 0 | 12% |
| Cặp trại gần nhau phải vòng hơn 1,4 lần đường thẳng, nước cao | 4/144 | 0/177 |
| Chạy xa nhất về sân boss (cao / rút) | 64 / 54 giây | 53 / 44 giây |

Bỏ 14 cầu trên hồ cũ, thêm 26 lối lội thẳng. Cầu còn lại trên hồ rộng 26 (trước 20), có lan can. Mười trại đáy nay nằm trên bãi đất ẩm cao 5, đánh được cả hai ngày; sáu trại và hai boss nhỏ còn dưới đáy hồ. Mạn Tàu Lớn, Cồn Quan Tài nâng lên 23, có hai dốc, hai hầm vẫn nằm trong lòng cồn.

## Ý chính
- **Đê Lớn** uốn chữ S từ tây sang đông, cao 26, rộng 72. Đường nhanh, nhìn xa.
- **Một hồ sâu** chiếm 13% map, ở giữa lệch đông nam: Phố Chìm, Nhà Thờ Chìm, Hố Chuông. Bốn đầm nông ở tây bắc, bắc, đông, tây nam.
- **Ngày 1** đi quanh bờ hoặc băng ngang bằng cầu và mái nhà. **Ngày 2** xuống tận đáy, có 6 trại và 2 boss nhỏ chỉ gặp được lúc nước rút.
- **Nhà Thờ Chìm** nằm dưới đáy, ngày 1 ngập hẳn, không cầu nào nối vào, chỉ thấy tháp nhô lên. Ngày 2 mới vào được, bốn cửa. Mọi đồ bên trong chỉ tính cho ngày 2.
- **Mái Dãy Đông** là mái nhà nổi cạnh Nhà Thờ: ngày 1 làm cầu sang bờ đông, ngày 2 là chỗ leo lên khi nước dâng.
- **Cống Đê** nối Rừng Cột Buồm với Phố Chìm, **Lạch Tang** nối Phố Chìm với Nghĩa Địa Thuyền Tang. Cả hai đều lội được, cống là lối tắt chui dưới đê ở cả hai ngày.
- **Lạch Đông** và **Cửa Xả** là lạch nông, băng qua chỗ nào cũng được.

## Độ cao
| Mặt | Cao | Nước cao (4) | Nước rút (-29) |
|---|---|---|---|
| Đê | 26 | Khô | Khô |
| Đất, cồn, mái nhà | 8 | Khô | Khô |
| Đáy lòng chìm | -30 | Sâu 34 | Tới mắt cá, chạy bình thường |
| Đầm nông, kênh, lạch | 2,5 | Ngập 1,5, chạy qua được | Bãi bùn lộ ra |
| Bãi trại, bờ ngăn miệng kênh | 5 | Khô | Khô |
| Mạn Tàu Lớn, Cồn Quan Tài | 23 | Khô | Khô |

## Khác Map 1 và Map 2
| | Map 1 | Map 2 | Map 3 |
|---|---|---|---|
| Nhìn từ trên | Thành có tường ở giữa | Ba rễ xoáy | Đê chữ S, một hồ sâu, bốn đầm nông |
| Đi lại | Phố và cổng | Hai tầng cố định | Đường đổi theo ngày |

## Đã kiểm trên giấy
Chạy `node tools/map3/mat-bang.mjs`: **ĐẠT**. Mỗi mực nước kiểm riêng.

| Mục | Nước cao | Nước rút | Mức cho phép |
|---|---|---|---|
| Khu, trại, sân, chỗ nhỏ đi tới được | 120/120 | 134/134 | Tất cả |
| Mặt đất đi tới được | 100% | 100% | Từ 97% |
| Chạy từ xa nhất trong vòng 1 về sân boss | 53 giây | 44 giây | 100 giây |
| Chỗ xa mọi thứ nhất | 245 stud | 245 stud | 280 stud |
| Đường dài nhất không gặp gì | 270 stud | 270 stud | 560 stud |

- Sáu sân boss khô ở cả hai mực nước, phẳng và trống trong bán kính 150 stud, không cầu hay dốc nào chen vào.
- Nước dâng: đứng chỗ xa nhất dưới đáy, chạy 12,8 giây là tới chỗ khô; từ trong Nhà Thờ là 11,9 giây, tính cả đường vòng qua cửa. Chuông báo trước 20 giây.
- Bãi trại bán kính 34 stud, bãi boss nhỏ 45, không vướng mép hay cầu.
- Máy kiểm đã thử bằng chín bản cố tình làm hỏng (`--hong=cau`, `doc`, `san`, `sanngap`, `trai`, `dungdoc`, `trong`, `cua`, `nhathokho`), bắt được cả chín.

## Khối thô (29/12/2026)
![Khối thô, trái là nước cao, phải là nước rút](anh-map3/02-khoi-tho.jpg)

Đất, đê, lòng chìm, cầu, dốc, mái, Nhà Thờ, 12 khu, sân boss, trại, miếu: đều là khối, chưa vẽ chi tiết.
- Dò bằng khối thật: nước cao đạt 1.385/1.385 chỗ, nước rút 2.056/2.056. Tính cả hố kẹt, leo ra ngoài viền, Nhà Thờ phải kín lúc nước cao và đủ bốn cửa lúc nước rút. Bản cố tình làm hỏng thì báo lỗi đúng chỗ.
- Người máy chạy thật hết mọi đường, đi và về: 422 đoạn lúc nước cao, 167 đoạn dưới đáy. Không ai kẹt.
- Bốn chỗ ngắm cảnh leo lên được. Tháp chuông chỉ leo được lúc nước rút.
- So với mặt bằng đã duyệt: bỏ một dốc thừa ở Nghĩa Địa Thuyền Tang (chân dốc chẹn cửa lạch), nắn vài đường đáy vòng qua chân dốc.
- Chưa thử trên điện thoại.

Dựng lại: mở `XemMap3.rbxlx` (Rojo build từ `tools/map3/xem.project.json`), rồi `node tools/map3/dung.mjs XemMap3 troi,dat,nuoc,khoi,toc-do`. Kiểm: thêm `kiem-cao,kiem-rut`. Người máy: `chay-thu.mjs` và `choi-thu.mjs`. Đổi mực nước để xem: `muc-cao`, `muc-rut`.

## Vẽ chi tiết (29/12/2026)
Mọi khu đã thay khối thô bằng hình thật, giữ nguyên chỗ đứng đã kiểm đường. Nét riêng: dưới mực nước cao thì tường, cọc có vệt rêu, rong, trai bám; phía trên khô và bạc màu. Mỗi sân boss có nền và hàng cọc riêng.

![Vẽ chi tiết, ngày 1 và ngày 2](anh-map3/03-chi-tiet.jpg)

**Nước.** Code nước vẫn chỉ đổi độ cao bốn tấm `MatNuoc1` tới `MatNuoc4`. LocalScript `NuocDep` (trong StarterPlayerScripts) tự lo lớp nước sâu, sóng trôi, bọt bờ, lá sen và ván nổi, cảnh mờ lục khi máy quay ở dưới nước. Bọt bờ và vật nổi nằm riêng ở `Map3.NuocTrangTri`, có hai bộ, chỉ hiện khi nước đứng yên ở đúng mực 4 hoặc -29; đang dâng hay rút thì ẩn.

Lái buôn: năm thuyền hàng. Hầm phong ấn: xem bảng dưới.

### Sáu hầm phong ấn (phòng ẩn)
Model `Map3.PhongAn`, thẻ y như Map 1 và Map 2 nên code cơ quan dùng luôn được: 6 `PhongAn_TuongGia`, 7 `PhongAn_Ruong`, 4 `PhongAn_Quai`. Hai hầm ở đáy chìm chỉ vào được lúc nước rút, bốn hầm kia vào được cả hai ngày; sàn hai hầm đáy ngang đáy lòng chìm (-30), không đào sâu hơn vì đứng sâu quá 3 stud dưới nước là bị kéo về bờ.

| Hầm | Cửa (x, z) | Vào được khi | Bên trong | Rương (bậc) | Quái |
|---|---|---|---|---|---|
| Hầm rượu Phố Chìm | -8, 180 | nước rút | vòm đá, thùng rượu, giá chai | 2 rương: 2 và 1 | có |
| Lòng quả chuông | 352, 798 | nước rút | chui vào dưới vành quả chuông nằm nghiêng | 3 | không |
| Khoang đáy Tàu Lớn | -829, -776 (cao 5) | luôn khô | sườn tàu, hòm hàng, võng | 3 | có |
| Quan tài hai đáy | -850, 795 (cao 5) | luôn khô | hầm mộ, quan tài mở nắp, nến xanh | 3 | có |
| Ruột Đê | 478, -468 | luôn khô | bánh răng cửa cống, bia đá | 2 | có |
| Buồng máy bánh xe | 957, -200 | luôn khô | nhà đá riêng cạnh nhà máy, bánh răng gỗ | 2 | không |

![Sáu hầm phong ấn](anh-map3/04-ham.jpg)

Kiểm: `kiem-ham` (cửa kín, hầm không thủng, rương và quái không kẹt đồ), `chay-ham.luau` chạy bằng `choi-thu.mjs` sau bài nước rút (người máy húc tường, phá tường, tới rương, đi ra).

Dựng lại cả map: `node tools/map3/dung.mjs XemMap3 troi,dat,nuoc,khoi,toc-do`, rồi `nha-tho,pho,cau`, `khu`, `diem`, `cay,xa-gan`, `ham,muc-giao`. Chạy lại `dat` hoặc `khu` thì phải chạy lại `ham`. Dựng lại `khoi` là mất hết phần chi tiết, phải chạy tiếp các phần sau. Đo nặng: `do-nang.mjs`. Kiểm đồ đặc đi xuyên: `kiem-vat`.

## Quái và boss
Hình 8 quái và 7 boss, khớp, đòn gợi ý: [map3-quai-boss.md](map3-quai-boss.md). Sếp đã duyệt (hai con vẽ lại đang chờ xem), đã điền vào 48 trại (số tạm).

## Chưa kiểm được trên giấy
- Đánh nhau trên cầu rộng 20 stud và mái nhà có chật không.
- Nhìn từ dưới đáy có lạc không.
- Mặt nước lớn có nặng máy điện thoại không.

Ba việc này chờ người chơi thử khối thô. Chạy nhanh lấy số 28 stud mỗi giây như Map 2.

## Đã chốt
1. Lòng chìm khoảng một phần tư map như hình.
2. Ngày 2 nước rút hẳn, giữa ngày dâng lại khoảng 2 phút, chuông báo trước 20 giây.
3. Nhà Thờ Chìm: ngày 1 ngập, ngày 2 mới vào được. Lúc nước rút cạn 3 phút giữa ngày 1 (luật trong trang ý tưởng), cửa Nhà Thờ vẫn đóng.

## Quy ước cho các phiên làm chung
Khối thô (đất, cầu, mốc) do phiên Map 3 giữ. Code nước do phiên cơ chế giữ. Quái, boss do phiên quái giữ. Cần đổi tên hay số ở đây thì báo nhau trước.

**Hai độ cao mặt nước** (mặt trên của nước, đơn vị stud): cao **4**, rút **-29**. Số gốc nằm ở `nuoc` trong `tools/map3/bo-cuc.json`.

**Giờ đổi nước** (giây tính từ đầu ngày, ngày dài 900 giây). Số tạm, chờ chơi thử:

| | Ngày 1 | Ngày 2 |
|---|---|---|
| Đầu ngày | Cao | Rút |
| Chuông báo sắp đổi | 420 | 430 |
| Bắt đầu đổi | 440, xuống trong 20 giây | 450, lên trong 25 giây |
| Giữ mực mới | 460 tới 630 | 475 tới 570 |
| Chuông báo sắp về | 610 | 550 |
| Trở lại | 630, lên trong 25 giây, đầy ở 655 | 570, xuống trong 20 giây, cạn ở 590 |

- Cả hai đợt đều xong trước giây 660, lúc sương bắt đầu thu lần cuối về sân boss.
- Trại nghỉ và đêm 3: nước rút. Sân boss khô ở cả hai mực nên không phụ thuộc nước.
- Đứng trong nước sâu quá 3 stud thì về chỗ khô gần nhất trong vòng sáng, mất 8% máu. Nông hơn thì đi bình thường, không chậm.

**Tên khối và thẻ.** Mọi thứ nằm trong `workspace.Map3`, bật map bằng `workspace.MapSo = 3`.

| Thứ | Tên | Thẻ | Ghi chú |
|---|---|---|---|
| Mặt nước | `Map3.Nuoc.MatNuoc1` tới `MatNuoc4` | `Map3_MatNuoc` | Bốn tấm phẳng 1.800 x 1.800, dày 1, không chặn người. Code chỉ đổi độ cao cả bốn cùng lúc. Lúc giao đang ở mực cao |
| Cửa Nhà Thờ | `Map3.NhaTho.Cua1` tới `Cua4` | `Map3_CuaNhaTho` | Chặn người suốt ngày 1, kể cả lúc nước rút. Mở từ đầu ngày 2 |
| Tường viền | `Map3.TuongVien` | | Vô hình, chặn người leo núi ra ngoài. Chặn người, không chặn tia (`CanQuery` tắt), như Map 1 |
| Chuông báo nước | `Map3.ChuongNuoc` | `Map3_ChuongNuoc` | Khối đánh dấu chỗ phát tiếng, trên tháp Nhà Thờ |

- Mặt nước và `ChuongNuoc` tắt cả `CanCollide`, `CanQuery`, `CanTouch`, để tia dò đất không đứng trên mặt nước. Cửa Nhà Thờ vẫn bật `CanQuery`.

**Mốc** là danh sách, không phải khối trong map, giống Map 2: `tools/map3/moc-game.json`, mỗi dòng có `loai, ten, x, z, cao`. Tệp **đã có**, 74 mốc, độ cao đo bằng tia trên khối thật. Từ lúc phiên quái nhận việc điền quái thì phiên đó giữ tệp này, phiên map không sinh đè; cần sửa tọa độ thì nhắn nhau.

| Loại | Số | Trường thêm |
|---|---|---|
| `SanBoss` | 6 | |
| `BossNho` | 5 | `Loai`: `KhongLoDa`, `MuLuoiChim` khô cả hai ngày; `CanhMoDen`, `CaNuotChuong`, `CapThoLan` ở dưới đáy |
| `Trai` | 48, trong đó 16 ở dưới đáy | `Quai1, So1, Quai2, So2`, đã điền bằng `dien-quai.mjs` |
| `XuatPhat`, `NhaNguyen`, `LoRen`, `TamBanDo` | 6, 7, 1, 1 | |

- `ngap: true` là chỗ dưới đáy: chỉ có quái, rương, boss lúc nước rút. Luật lúc nước dâng ở mục dưới.

**Luật lúc nước dâng** (phiên điều phối, cơ chế và map thống nhất 29/12/2026; số tạm, chờ chơi thử):
1. Quái ẩn đi và ngừng đuổi, nước rút thì hiện lại đủ máu, con đã chết thì thôi. Tính cả con thuộc mốc `ngap` lẫn con nào đang đứng chỗ nước sâu quá 3 stud.
2. Boss nhỏ dưới đáy cũng ẩn, kể cả khi bị dụ lên bờ. Hiện lại thì giữ nguyên máu và trạng thái gãy.
3. Rương, đồ rơi nằm yên tại chỗ. Đang ngập thì server không cho nhặt, không cho mở, không chỉ ẩn nút.
4. Túi Đốm Sáng của người chết dưới đáy nổi lên chỗ khô gần nhất.
5. Người đang gục được đưa lên chỗ khô gần nhất, tránh chỗ có quái đứng sát. Giữ nguyên giờ chờ cứu, không mất thêm máu.
6. Người còn sống ở chỗ sâu quá 3 stud: về chỗ khô trong vòng sáng, mất 8% máu. Lặp lại trong 30 giây thì mất 12%. Không bao giờ xuống dưới 30% vì nước.
7. Dời người phải đi qua đường server đang dùng cho rơi vực, không thì bộ chống gian lận kéo ngược lại.
8. Độ cao nước là một công thức theo giờ chung, server và máy khách cùng tính, server không gửi liên tục.
9. Quái và đạn không thấy tường viền, nên tường nằm ngoài chỗ quái tới được.

## Tệp
| Tệp | Là gì |
|---|---|
| `tools/map3/bo-tri.mjs` | Đất, nước, khu, cầu, dốc, đường, trại |
| `tools/map3/kiem.mjs` | Máy kiểm hai mực nước |
| `tools/map3/ve.mjs` | Vẽ hình |
| `tools/map3/bo-cuc.json` | Kết quả, dùng cho bước khối thô |
