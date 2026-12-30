# Sửa sáu chỗ hình của Map 1 theo ghi chú bước 11

Nhánh `map1-sua-buoc-11`, tách từ `buoc-11` (1e6ebfc). Ảnh trước và sau: `docs/anh-map1/70-sua-sau-cho-buoc-11.jpg`.

| Chỗ | Đã sửa | Đo lại |
|---|---|---|
| Sân boss 6 (637, 867) | Nới cả vành đổ nát ra 1,09 lần, dời chuông rơi và bốn tượng dẫn lối ra ngoài, nới bãi phẳng tới bán kính 178 | Trống 98,9 % tới bán kính 140 (tính cả hình nhìn thấy: 97,3 %). Vật gần nhất từ 104 lùi ra 128 |
| Sân boss 2 (1294, -1264) | Lùi các tượng gãy ra 9 stud | Trống 99,8 % tới 140, trong 136 không còn gì |
| (1125..1148, 1240) | Không phải cầu, là bồn cây và tượng của sân boss 3 lấn ra đường. Đã dời khỏi lòng đường | Hộp xe 7 x 7 x 7 đi qua, không chạm |
| Cầu thu phí (793, 1294), (876..899, 1280) | Khối chặn ở hai dốc là hình nêm, `GetPartBoundsInBox` tính cả hộp bao nên báo vướng. Thay bằng tấm nghiêng, hình cầu không đổi | Hộp xe đi trọn cầu. Người máy đi hai chiều được |
| Trụ (-250, -960) | Dời đỉnh gấp của cầu dẫn nước sang (-247,3, -949,3), đường chui giữa hai trụ | Đường gốc và đường né hiện có trong `S.DUONG` đều trống |
| Đồi viền | Lùi chân núi quanh hai điểm về sát viền | (1560, 1489): 80 còn 38. (-10, -1686): 138 còn 18. Tường viền vẫn kín cả vòng |
| Mỏ đá (930, -560) | Kéo mặt 55 khối chặn ra 1,5 tới 1,9 stud | Khớp mặt đá |

## Cần biết khi gộp

- Mốc và tên khối giữ nguyên, không dời mốc nào.
- Đã sinh lại `src/shared/Map1Data.luau` (chỉ đổi `CAU_DAN`) và `src/shared/Map1Cao.luau`. Không sửa file nào khác trong `src/`.
- `S.DUONG` chưa đổi. Giờ có thể bỏ đoạn né trụ và cho xe đi qua cầu thu phí nếu muốn.
- Đường "Vòng ngoài bắc" còn chỗ xe 7 stud vướng đồ của sân boss 5 và sân boss 1 (quanh (200, -1385), (-18, -1390), (-1100, -1210)). Người đi được, `S.DUONG` không dùng đường này nên chưa sửa.
- Chỗ khác quanh viền cũng có núi lấn vào trong vài chục stud. Mới sửa hai điểm được ghi.
- Chỉ sửa đất vài chỗ thì dùng `tools/map1/dat-lai.luau`, khỏi dựng lại cả Terrain.
