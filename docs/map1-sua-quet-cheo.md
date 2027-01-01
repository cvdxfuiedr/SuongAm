# Map 1: hai chỗ sửa sau lần quét chéo (31/12/2026)

Đổi `art/Map1_Canh.rbxm` và `map/Map1.rbxl`. Đất, mốc, `src/` giữ nguyên. So từng khối: chỉ khác 40 tường viền và thêm 3 khối đá.

| Chỗ | Đã sửa | Thử lại |
|---|---|---|
| Mép map | `DatPhu.TuongVien` lùi vào khoảng 23 stud, mặt trong trùng đường viền. Trước đó tường ở khoảng 1.740 còn game coi quá 1.723 là lọt map, nên chạy sát mép bị kéo về | Dò 25.576 tia quanh viền: không hở. Chạy ra viền ở 216 chỗ trong trận thật: không lần nào báo rơi vực |
| Khe cạnh cầu thang bắc nền tháp, quanh (17, -218) | Lấp bằng ba khối đá `DatPhu.DaLapKhe`, chặn đúng theo hình | Thả người vào khe cũ: đứng trên mặt đá cao khoảng 37, chạy ra được. Lên xuống cầu thang thông |

`kiem-chat` 374/374, người máy 435/435 chặng hai chiều.

Chưa nhìn bằng mắt: máy khóa lúc sửa. Cần xem ba khối đá có hợp vách nền tháp không, và viền ở các điểm xuất phát.

Dựng lại: `node tools/map1/dung.mjs <cửa sổ> va-quet-cheo`. Dựng từ đầu thì `dat2` đã có sẵn hai chỗ này.
