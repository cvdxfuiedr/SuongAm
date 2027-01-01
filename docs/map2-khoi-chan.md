# Map 2: khối chặn khớp với hình (01/01/2027)

Sửa lỗi nhân vật đi xuyên vật thể. **Chưa xong**: `art/` và `map/Map2.rbxl` chưa xuất lại, còn các mục ở cuối trang. Chưa gộp vào bản cuối.

## Số đo

Soi tĩnh: mọi chỗ người chơi tới được, 8 hướng. Số ngoài là đi bộ, trong ngoặc tính cả nhảy và rơi.

| | Bản gốc (thước cũ) | Nay (thước chặt hơn) |
|---|---|---|
| Đứng dưới đất: vật lún quá 1 stud | 835 (1.153) | 3 (3) |
| Đứng dưới đất: khối cản cách hình quá 1,5 stud | 231 (254) | 9 (18) |
| Đang nhảy, cao 3 stud: lún / cản | chưa đo | 0 (0) / 11 (19) |
| Đang nhảy, cao 6 stud: lún / cản | 1.203 (1.324) / 71 (82) | 2 (2) / 10 (19), đo trước vòng vá cuối |

Thước cũ coi thân người chặn tới cao 4,5 stud; thước nay tới 4,0 vì đầu không va chạm. Bản gốc chưa đo lại bằng thước nay.

Nhân vật thật đâm mọi khuôn cứng, 8 hướng, chạy, nhảy, lăn, thêm 100 chỗ ngẫu nhiên:

| | Bản gốc | Nay, trước vòng vá cuối |
|---|---|---|
| Số lượt đâm | 29.360 | 32.572 (thêm 228 chỗ từng lọt) |
| Vật bị lọt | 245 | 62 |
| Trong đó lọt quá 10 khung hình | 167 | 13 |
| Rơi xuyên sàn | 26, do bài đo đặt người dưới lòng đất, không phải lỗi map | 0 |
| Vật máy quay chui qua | 159 | 67 |

Bài đo bản gốc là bản trước khi sửa lỗi đặt người dưới lòng đất, nên hai cột chỉ so được gần đúng. 348 khuôn không có chỗ đứng quanh nên không đâm được, 729 khuôn thiếu hướng.

Đường đi, đo ở vòng vá áp chót: `kiem-chat` 1.575/1.575 và 96/96; người máy 213/213 mỗi chiều, không ai kẹt; phòng ẩn 6/6.

Số khối trong map: 49.395, trong đó chặn người 24.267 (trước các vòng vá: 37.395 và 12.770). Chưa đo bộ nhớ và tốc độ sau khi vá.

## Lỗi tìm thấy thêm và đã sửa trong mã dựng

- Lò Ba: sau tường giả là vách đá đặc, phá tường xong người chơi đi xuyên đá. Đã đục cửa thật.
- Hầm Bụng Rễ Nam và Dưới Hốc Cây: cột đá đứng giữa lối vào. Đã xoay vòng cột nửa nhịp.
- Đỉnh Sọ Nai: gốc gạc phải chắn lối lên. Đã dời.

## Điều cần nhớ

- Đầu người chơi không va chạm, chỉ thân và hông chặn (đo trong game `buoc-11`, cả máy chủ lẫn máy khách). Vật nhô ra ngang đầu thì `va-be-mat` đặt thêm một bản hạ 1,3 stud. Người máy thử đường phải tắt va chạm ở đầu (`mau-nguoi.luau`).
- Đồ phá được (`CoQuan_TuongNut`, `PhongAn_TuongGia`): không đặt khối chặn cố định, code tự đặt và tự bỏ. Đồ rơi được: khối chặn nằm trong chính cụm đó.

## Được miễn

| Lý do | Đứng | Nhảy 3 stud |
|---|---|---|
| Thấp dưới 2 stud, bước qua được | 1.115 | 125 |
| Vải, tấm mỏng dưới 0,2 stud | 147 | 112 |
| Que mảnh dưới 0,5 stud | 50 | 53 |
| Vụn dưới 1,6 stud | 39 | 7 |

Bỏ qua cả loại: cỏ `co` 1.894, dương xỉ `dx` 1.475, cành khô `que` 872, lớp `tro` 1.648, lửa 42, tán lá và rêu `reu` (LeafyGrass) 1.124, lưới `luoi` 16, rễ khô `ReKho` 54, `TuongGia` 57.

Cản xa cố ý: `Vien.TuongVien` (tường viền vô hình), `PhongAn.HangVachNut` (bịt kẽ cho hầm kín). Hai khối ở `Khu.NhaCua` và một ở `PhongAn.HamSoNai` đã có trong bảng sửa, chưa dựng thử.

## Dựng lại

    node tools/map2/dung.mjs <cửa sổ> khu,diem,phong-an
    node tools/map2/dung.mjs <cửa sổ> va-be-mat      # luôn chạy cuối cùng
    node tools/map2/dung.mjs <cửa sổ> kiem-chat

Đo: `tools/kiem-be-mat.mjs` (soi tĩnh), `tools/gop-be-mat.mjs` (gộp vào `be-mat.json`), `tools/kiem-dam-het.mjs` (nhân vật đâm).

## Còn phải làm

1. Dựng bảng sửa mới nhất, chạy lại `kiem-chat`, người máy, phòng ẩn, soi tĩnh, đâm đủ trên bản đó.
2. Cửa, tường nứt, cơ quan, quái và boss đuổi trong trận thật (`chayMap2A` tới `E`, `N`).
3. Máy quay: 67 vật còn chui, chưa rõ do map hay do cách tính của máy quay.
4. Đo bộ nhớ, tốc độ; xuất `art/Map2_*` và `map/Map2.rbxl`.
