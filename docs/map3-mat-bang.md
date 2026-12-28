# Map 3: Đầm Chuông Chìm, mặt bằng

**Chờ sếp duyệt.** Ngày 2026-12-29. Bản trên giấy, chưa dựng khối. Ý tưởng: [map3-y-tuong.md](map3-y-tuong.md), hướng A. Cỡ 3.600 stud.

![Mặt bằng Map 3](anh-map3/01-mat-bang.png)

## Ý chính
- **Đê Lớn** uốn chữ S từ tây sang đông, cao 26, rộng 72. Đường nhanh, nhìn xa.
- **Năm lòng chìm** chiếm 24% map: lòng lớn ở giữa lệch đông nam có Phố Chìm, Nhà Thờ Chìm, Hố Chuông; bốn lòng nhỏ ở tây bắc, bắc, đông, tây nam.
- **Ngày 1** đi quanh bờ hoặc băng ngang bằng cầu và mái nhà. **Ngày 2** xuống tận đáy, có 16 trại và 3 boss nhỏ chỉ gặp được lúc nước rút.
- **Cống Đê** nối Rừng Cột Buồm với Phố Chìm, **Lạch Tang** nối Phố Chìm với Nghĩa Địa Thuyền Tang. Nước rút thì thành lối tắt chui dưới đê.
- **Rãnh Sâu** phía đông và **Cửa Xả** phía nam luôn sâu, phải qua cầu.

## Độ cao
| Mặt | Cao | Nước cao (4) | Nước rút (-29) |
|---|---|---|---|
| Đê | 26 | Khô | Khô |
| Đất, cồn, mái nhà | 8 | Khô | Khô |
| Đáy lòng chìm | -30 | Sâu 34 | Tới mắt cá, chạy bình thường |
| Rãnh Sâu, Cửa Xả | -60 | Sâu | Vẫn sâu |

## Khác Map 1 và Map 2
| | Map 1 | Map 2 | Map 3 |
|---|---|---|---|
| Nhìn từ trên | Thành có tường ở giữa | Ba rễ xoáy | Đê chữ S, năm lòng nước |
| Đi lại | Phố và cổng | Hai tầng cố định | Đường đổi theo ngày |

## Đã kiểm trên giấy
Chạy `node tools/map3/mat-bang.mjs`: **ĐẠT**. Mỗi mực nước kiểm riêng.

| Mục | Nước cao | Nước rút | Mức cho phép |
|---|---|---|---|
| Khu, trại, sân, chỗ nhỏ đi tới được | 109/109 chỗ khô | 132/132 | Tất cả |
| Mặt đất đi tới được | 100% | 100% | Từ 97% |
| Chạy từ xa nhất trong vòng 1 về sân boss | 64 giây | 54 giây | 100 giây |
| Chỗ xa mọi thứ nhất | 277 stud | 245 stud | 280 stud |
| Đường dài nhất không gặp gì | 350 stud | 240 stud | 560 stud |

- Sáu sân boss khô ở cả hai mực nước, phẳng và trống trong bán kính 150 stud, không cầu hay dốc nào chen vào.
- Nước dâng: đứng chỗ xa nhất dưới đáy, chạy 11,3 giây là tới chỗ khô. Chuông báo trước 20 giây.
- Bãi trại bán kính 34 stud, bãi boss nhỏ 45, không vướng mép hay cầu.
- Máy kiểm đã thử bằng bảy bản cố tình làm hỏng (`--hong=cau`, `doc`, `san`, `sanngap`, `trai`, `dungdoc`, `trong`), bắt được cả bảy.

## Chưa kiểm được trên giấy
- Đánh nhau trên cầu rộng 20 stud và mái nhà có chật không.
- Nhìn từ dưới đáy có lạc không.
- Mặt nước lớn có nặng máy điện thoại không.

Ba việc này thử ở bước khối thô. Chạy nhanh lấy số 28 stud mỗi giây như Map 2.

## Ba chỗ sếp chọn
1. **Lòng chìm bao nhiêu?**
   - **A (đề xuất):** 24% như hình. Ngày 1 vẫn nhiều đất để chạy và đánh.
   - B: khoảng 35%. Hai ngày khác nhau mạnh hơn, nhưng ngày 1 chật.
2. **Ngày 2 nước rút thế nào?**
   - **A (đề xuất):** rút hẳn, giữa ngày dâng lại khoảng 2 phút.
   - B: rút hẳn, không dâng lại. Dễ chơi hơn, bớt hồi hộp.
3. **Nhà Thờ Chìm ở đâu?**
   - **A (đề xuất):** trên gò giữa lòng lớn, lệch đông nam, ngày 1 vào được bằng cầu mái.
   - B: chìm hẳn, ngày 2 mới vào được.

## Tệp
| Tệp | Là gì |
|---|---|
| `tools/map3/bo-tri.mjs` | Đất, nước, khu, cầu, dốc, đường, trại |
| `tools/map3/kiem.mjs` | Máy kiểm hai mực nước |
| `tools/map3/ve.mjs` | Vẽ hình |
| `tools/map3/bo-cuc.json` | Kết quả, dùng cho bước khối thô |
