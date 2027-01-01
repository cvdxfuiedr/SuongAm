# Map 2: khối chặn khớp với hình (02/01/2027)

Sửa lỗi nhân vật đi xuyên vật thể. Mọi số ở cột "Nay" đo trên đúng bản đã xuất, trừ dòng ghi rõ khác.

## Số đo

Soi tĩnh: mọi chỗ người chơi tới được, 8 hướng. Số ngoài là đi bộ, trong ngoặc tính cả nhảy và rơi.

| | Bản gốc (thước cũ) | Nay (thước chặt hơn) |
|---|---|---|
| Đứng: vật lún quá 1 stud | 835 (1.153) | 3 (3): hai tổ quạ rơi và một bộ xương sườn, thấp ngang gối, đã nhìn tận mắt |
| Đứng: khối cản cách hình quá 1,5 stud | 231 (254) | 8 (17): 7 tường viền vô hình cố ý, 1 khối bịt kẽ hầm Khe Than |
| Nhảy cao 3 stud: lún / cản | chưa đo | 0 (0) / 8 (16), cùng loại |
| Nhảy cao 6 stud: lún / cản | 1.203 (1.324) / 71 (82) | 0 (0) / 9 (18), cùng loại |

Thước cũ coi thân người chặn tới cao 4,5 stud; thước nay tới 4,0 vì đầu không va chạm. Bản gốc chưa đo lại bằng thước nay.

Nhân vật thật đâm mọi khuôn cứng, 8 hướng, chạy, nhảy, lăn, thêm 100 chỗ ngẫu nhiên. Cột "Nay" đo trước vòng vá nhỏ cuối:

| | Bản gốc | Nay |
|---|---|---|
| Số lượt đâm | 29.360 | 32.583 (thêm 228 chỗ từng lọt) |
| Vật bị lọt | 245 | 57 |
| Trong đó lọt quá 10 khung hình | 167 | 5 |
| Rơi xuyên sàn | 26, do bài đo đặt người dưới lòng đất | 0 |
| Vật máy quay chui qua | 159 | 65 |

Vá thêm rồi đâm lại đúng 57 chỗ đó trên bản đã xuất: còn 17 vật, 7 vật quá 10 khung hình. Phần lớn là chạc cây lúc đang nhảy hoặc lăn; chỗ lâu nhất 38 khung ở cây O1_-5.sung2. Không đâm lại đủ mọi khuôn sau vòng vá này. 348 khuôn không có chỗ đứng quanh nên không đâm được, 728 khuôn thiếu hướng.

Thử công cụ: cố ý tắt khối chặn ở 15 chỗ thì bài đâm báo lọt 15 vật, trước khi tắt báo 0.

Đường đi: `kiem-chat` 1.575/1.575 và 96/96; người máy 213/213 mỗi chiều; phòng ẩn 6/6.

Trong game (nhánh `buoc-11` 6d6976f): chayMap2A 52, B 52, C 11, D 7, E 34, M 8, N 10, Y 6, chayRung 68, chayQuaiRung 103, chayNai 21, không bài nào trượt. Specs 113/113, chạy từ thư mục tên không dấu vì luau.exe không mở được file trong đường dẫn có dấu.

Độ nặng (`chayMap2Y`, trung bình 7 chỗ), so với `map2-ban-cuoi` 7c62c59:

| | Trước | Nay |
|---|---|---|
| Khối giữ trong máy | 4.773 | 5.205 |
| Tam giác, lượt vẽ khi nhìn gần | 219 nghìn, 204 | 208 nghìn, 177 |
| Bộ nhớ Instances | 247 MB | 309 MB |
| Khung lâu nhất lúc vào trận | 59 ms | 47 ms |

Chưa đo trên điện thoại thật. Khối chặn người trong map: 24.453 (trước các vòng vá 12.770).

## Gờ đứng trên cao và phòng ẩn (bản 695613d)

- Bài soi thường dùng lưới 4 stud nên bỏ sót gờ hẹp. Dò lưới 1 stud ở mọi tầng (`GO=1 GORUNG=1`): chìm 921 vật (86 ở công trình và rễ, còn lại chủ yếu là thân cây rừng). Sau khi vá: đi bộ 0, nhảy 1 (`Rung.O-1_1.than3`, 0,8 stud).
- Khuôn không có chỗ đứng quanh: 348, chép ra bãi trống đâm (`BAI=1`), 6.597 lượt, 171 khuôn thiếu hướng. Phần với tới được là 18 món trong bốn phòng ẩn (tường giả bịt kín nên bài soi không vào), đã chặn và soi lại sau khi mở tường giả. Phần còn lại là cành Cổ Thụ trên cao, Vòng Rễ Treo, mái Tổ Quạ, mái Sọ Nai: bài dò gờ không thấy chỗ nào người chơi đứng chạm được, để nguyên.
- 57 chỗ từng lọt, đâm lại 1.065 lượt: còn 13 vật, quá 10 khung hình 4, đều là cây rừng khi nhảy liên tục (12 đến 20 khung). Miễn.
- Cản rộng hơn hình khi soi cả phòng ẩn: 15 `Vien.TuongVien` và `PhongAn.HangVachNut.Chan` (chỉ nhảy mới chạm).
- Khối chặn 24.453 lên 26.251. Người máy 213/213 hai chiều, phòng ẩn 6/6, kiem-chat 1575/1575 và 96/96, 11 bài trong game 0 trượt, specs 0 trượt. Độ nặng trung bình bảy chỗ: giữ 5.359 khối, nhìn gần 152 lượt vẽ, Instances 318 MB.
- Chưa chạy lại trên bản này: đâm đủ mọi khuôn, soi tầm nhảy 3 và 6, máy quay. Chưa thử điện thoại thật.

## Lỗi tìm thấy thêm và đã sửa trong mã dựng

- Lò Ba: sau tường giả là vách đá đặc, phá tường xong người chơi đi xuyên đá. Đã đục cửa thật.
- Hầm Bụng Rễ Nam và Dưới Hốc Cây: cột đá đứng giữa lối vào. Đã xoay vòng cột nửa nhịp.
- Đỉnh Sọ Nai: gốc gạc phải chắn lối lên. Đã dời.

## Điều cần nhớ

- Đầu người chơi không va chạm, chỉ thân và hông chặn (đo trong game `buoc-11`, cả máy chủ lẫn máy khách). Vật nhô ra ngang đầu thì `va-be-mat` đặt thêm một bản hạ 1,3 stud. Người máy thử đường phải tắt va chạm ở đầu (`mau-nguoi.luau`).
- Đồ phá được (`CoQuan_TuongNut`, `PhongAn_TuongGia`): không đặt khối chặn cố định, code tự đặt và tự bỏ. Khối vá tên `ChanHinh`, đừng đặt `Chan`: code sàn kéo dây tìm theo tên đó. Đồ rơi được: khối chặn nằm trong chính cụm đó.

## Được miễn

| Lý do | Đứng | Nhảy 3 stud |
|---|---|---|
| Thấp dưới 2 stud, bước qua được | 1.115 | 125 |
| Vải, tấm mỏng dưới 0,2 stud | 147 | 112 |
| Que mảnh dưới 0,5 stud | 50 | 53 |
| Vụn dưới 1,6 stud | 39 | 7 |

Bỏ qua cả loại: cỏ `co` 1.894, dương xỉ `dx` 1.475, cành khô `que` 872, lớp `tro` 1.648, lửa 42, tán lá và rêu `reu` (LeafyGrass) 1.124, lưới `luoi` 16, rễ khô `ReKho` 54, `TuongGia` 57.

Cản xa cố ý: `Vien.TuongVien` (tường viền vô hình), `PhongAn.HangVachNut` (bịt kẽ cho hầm kín).

## Dựng lại

    node tools/map2/dung.mjs <cửa sổ> khu,diem,phong-an
    node tools/map2/dung.mjs <cửa sổ> va-be-mat      # luôn chạy cuối cùng
    node tools/map2/dung.mjs <cửa sổ> kiem-chat

Đo: `tools/kiem-be-mat.mjs` (soi tĩnh), `tools/gop-be-mat.mjs` (gộp vào `be-mat.json`), `tools/kiem-dam-het.mjs` (nhân vật đâm).

## Còn lại

1. Máy quay: 65 vật còn chui. `src/client/MayQuay.luau` cố ý bỏ qua khối mảnh dưới 2,5 stud, nên một phần không sửa được ở map. Chưa tách được phần nào do map.
2. Chưa thử trên điện thoại thật.
3. Mở place ở chế độ sửa, Studio không vẽ đất trong lối vào hầm Bụng Rễ Nam; lúc chơi thì hiện đủ.
