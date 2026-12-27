# Phong cách đồ họa Sương Âm

**Chốt 2026-12-28** với người phụ trách đồ họa: **map mẫu D**, cùng **boss và hiệp sĩ bản ghép (lần 2)**. Mọi map, công trình, vật phẩm, quái và boss từ nay theo bộ này. Bản này thay toàn bộ phong cách cũ (khối Plaster phẳng của Map 1). Cách lưu file, tên phải giữ: xem [huong-dan-do-hoa.md](huong-dan-do-hoa.md).

| Map | Boss và hiệp sĩ |
|---|---|
| ![](anh-phong-cach/map-1.jpeg) | ![](anh-phong-cach/boss.jpeg) |
| ![](anh-phong-cach/map-3.jpeg) | ![](anh-phong-cach/hiep-si.jpeg) |

Ảnh khác nằm trong [anh-phong-cach](anh-phong-cach/).

## Một câu
Dark fantasy Gothic hoang tàn: trời u ám, đá xám lạnh có vân thật, công trình nhiều lớp sâu, giáp cạnh sắc viền đồng, vải đỏ rượu. Nhìn tối nhưng địch và người chơi luôn nổi khỏi nền.

Chỉ học không khí của dòng Souls và Nightreign. Không chép nhân vật, boss, công trình, biểu tượng của game khác.

## Công trình
- **Một tông đá cho cả công trình.** Đậm nhạt đổi theo lớp, không đổi ngẫu nhiên từng viên. Thứ tự từ sáng tới tối: gờ viền, trụ, tường lõm, chân đế, khe bóng.
- **Tường ít nhất bốn lớp sâu:** chân đế, trụ chống giật ba cấp, tường lõm có cửa thật, gờ ngang (một phiến sáng trên một phiến tối), rồi tháp nhọn.
- **Vòm nhọn** ghép từ đá nêm xoay. Cửa chính lùi vào năm lớp vòm.
- **Hỏng phải có lý do:** góc tháp vỡ thì gạch vụn nằm ngay dưới chân, mái thủng thì lộ rui. Không rải vết vỡ khắp nơi.
- **Mái** dốc đứng, xám xanh. **Đồng** chỉ ở chóp, viền, bản lề, hoa văn sàn.
- **Tượng** bằng đá Slate, áo xếp nếp, đứng trên bệ ba bậc.
- **Cảnh xa** là tháp khối rất thô, một màu, để sương lo phần còn lại.

## Đất, cây, lối đi
- Đất là Terrain, dựng từ hàm độ cao. Mặt nhìn thấy cao hơn mức ghi khoảng 2 stud.
- **Lá cỏ là thứ nặng nhất.** Chỉ để cỏ mọc lá (`Grass`) thành cụm gần lối chơi. Xa hơn dùng `LeafyGrass` cùng màu, không có lá.
- Lối đi là phiến đá mòn, thiếu khoảng 30 %, nhô tối đa 0,2 stud. Sân đấu phẳng, trống, chỉ có vòng đá chìm.
- Cây trụi lá, thân nhiều thớ xoắn.

## Boss
- Cao khoảng 17 đến 20 stud. Giáp là **tấm phẳng cạnh sắc xếp lớp**, không bo tròn, không dùng khối cầu.
- Tấm sáng xen tấm tối, mép có viền đồng. Vai hai bên lệch nhau.
- Một dáng riêng nhận ra từ xa: sừng, vương miện gãy, vũ khí to.
- Than hồng chỉ ở một nhóm vết nứt trên thân và vũ khí. Màu Neon phải chọn tối, ví dụ RGB 122, 84, 58, vì Roblox hiện sáng hơn nhiều.
- Có đèn viền lạnh sau lưng để tách khỏi nền.

## Hiệp sĩ
- Giáp thép sáng, viền đồng, áo choàng và chùm lông **đỏ rượu**, khăn vai nâu. Nhìn từ sau lưng vẫn nhận ra ngay.
- Vải cỡ người dùng `Plaster`, vì vân của `Fabric` quá to. Vải boss dùng `Fabric` cũng được.

## Bảng màu (RGB)
| Tên | RGB | Dùng cho |
|---|---|---|
| Thép sáng | 166, 163, 156 | Giáp hiệp sĩ |
| Thép boss | 170, 160, 144 | Tấm sáng của boss |
| Thép tối | 92, 88, 83 | Tấm xen kẽ |
| Sắt đen | 72, 69, 66 | Gai, xích, khớp |
| Đồng cũ | 150, 108, 62 | Viền giáp |
| Đỏ rượu | 76, 29, 33 | Chùm lông, vải quấn |
| Gỗ | 74, 58, 44 | Cán, khiên |
| Đá nền lối đi | 84, 81, 77 | `Cobblestone` |
| Đất | 76, 68, 57 | `Ground` |
| Cỏ | 68, 70, 46 | `Grass` |

Đá, vải và kim loại của công trình đi qua hàm `MAU` trong `choi-d.mjs`: nó đổi màu gốc sang tông xám lạnh. Muốn sáng tối cả công trình thì chỉnh `HESO` (đang là 0,57).

**Màu nhấn, mỗi màu một nghĩa**

| Màu | RGB | Nghĩa |
|---|---|---|
| Cam than | 255, 128, 52 | Vạch, vòng dưới đất là **nguy hiểm, né ngay** |
| Xanh ấn | 120, 190, 220 | Phép và kỹ năng của phe mình |
| Vàng sáng | 255, 210, 120 | Đồ nhặt, chỗ tương tác |

## Năm luật dễ nhìn
1. **Bóng dáng trước, chi tiết sau.** Tô đen cả hình vẫn phải biết là con gì. Mỗi nhân vật, quái có 1 nét riêng thật to: vai, mũ, vạt áo, vũ khí.
2. **Địch có mảng sáng.** Thân tối thì đầu, vai và vũ khí phải có màu viền sáng, tương phản với đất và đá từ 3 trở lên.
3. **Mỗi màu nhấn một nghĩa** (bảng dưới). Không dùng màu báo đòn để trang trí ngay sân boss.
4. **Báo đòn bằng hình lẫn màu.** Vạch, vòng có viền đậm, người mù màu vẫn nhận ra.
5. **Thử ở cỡ điện thoại.** Thu ảnh còn rộng khoảng 800 điểm, vẫn thấy rõ địch và vạch báo đòn thì mới đạt.

## Ánh sáng (cảnh ngày u ám)
| Mục | Số |
|---|---|
| Lighting | `ClockTime` 15,4; `GeographicLatitude` -4; `Brightness` 7; `ExposureCompensation` -0,28; `ShadowSoftness` 0,3 |
| Ambient / OutdoorAmbient | 58, 61, 71 / 82, 86, 98 |
| Môi trường | `EnvironmentDiffuseScale` 0,5; `EnvironmentSpecularScale` 0,7 |
| Atmosphere | Density 0,33; Offset 0,15; Haze 2,1; Glare 0,1; Color 142, 140, 138; Decay 92, 92, 97 |
| Clouds | Cover 0,76; Density 0,7; Color 80, 80, 84 |
| ColorCorrection | Contrast 0,18; Saturation -0,16; Brightness 0,01; Tint 255, 250, 243 |
| Bloom | Intensity 0,35; Size 20; Threshold 1,4 |

- Trời dùng nền trắng trơn, để sương và mây quyết định màu. Trời mặc định của Roblox làm chân trời ngả xanh.
- Đèn ít, nhỏ, cam nhạt, không đổ bóng. Vùng tối nhất vẫn phải thấy hình.
- Cảnh đêm, mưa và trong bo sương **chưa làm lại** theo bộ này. Mã mưa và đổi cảnh trời để dùng lại: `tools/CanhTroi.luau`.

## Độ nặng
Đo ngày 2026-12-28, chờ cảnh tải xong mới đọc số. **Mới đo trên PC, chưa đo trên điện thoại.**

| Thứ | Tam giác | Lượt vẽ |
|---|---|---|
| Map D, góc nặng nhất | 716.000 | 585 |
| Boss | 50.000 | 30 |
| Giáp hiệp sĩ | 32.000 | 5 |

- Gộp khối theo vật liệu bằng `UnionAsync`, giữ màu từng khối (`UsePartColor = false`). Ô gộp to thì ít lượt vẽ hơn mà số tam giác không đổi.
- Một hộp mỏng thay cho bốn khối nêm khi làm tấm giáp.
- Đồ trang trí nhỏ tắt đổ bóng. Quanh một người (400 stud) không quá 1,3 triệu tam giác.

## Chỗ đánh nhau (áp dụng cho cả 6 map)
Đây là map đánh nhau, cảnh vật phải chừa chỗ chạy, né, đánh. Đồ trang trí dồn ra rìa.
| Chỗ | Phải trống |
|---|---|
| Sân boss, bán kính 80 | từ 98% |
| Vòng bo cuối ngày 1 và 2, bán kính 140 (`RunConfig.R2`) | từ 90%, đất gần phẳng, không hố, không vực |
| Boss nhỏ, bán kính 40 | từ 70% |
| Trại quái, bán kính 28 | từ 75% |

Đường chính rộng ít nhất 14 stud. Mỗi map phải có bộ kiểm tra tự báo lỗi nếu thiếu.

## Đi tới đâu tải tới đó
- **Gần (400 stud):** bản đầy đủ, chia ô 256 stud, Roblox tự tải và tự bỏ theo người chơi.
- **Xa:** vài khối thô đúng dáng đúng màu, luôn có trong máy, nằm lọt trong bản chi tiết. Làm bằng `tools/bong-xa.mjs`.
- **Bên code cần đổi** `ModelStreamingBehavior` từ `Legacy` sang `Improved` trong `default.project.json` rồi thử lại.

## Dựng lại bản mẫu
Mã nằm ở `tools/mau-d/`. Không tải gì lên tài khoản, không cần cấp quyền.

| Tệp | Là gì |
|---|---|
| `chung.luau` | Hàm dựng khối dùng chung |
| `A.luau` | Nguồn đất, trời, cây, lối đi |
| `C.luau` | Nguồn công trình, tượng, vật phẩm |
| `lai.luau` | Boss và hiệp sĩ bản ghép |
| `choi-d.mjs` | Ghép tất cả, nhuộm màu |
| `chup.mjs`, `do.mjs` | Dựng rồi chụp; đo độ nặng |

1. Mở trong Studio một file tên `XemMauE.rbxlx` (tạo từ `xem.project.json` bằng Rojo).
2. Đặt biến môi trường `LAI=1` rồi chạy `node tools/mau-d/choi-d.mjs`, ra `choi-e.luau`.
3. Đặt `CUA=E` rồi chạy `node tools/mau-d/chup.mjs tools/mau-d/choi-e.luau anh tools/mau-d/e.json`.

Boss và hiệp sĩ mới là mẫu hình: boss đứng yên, chưa tách khớp, chưa có khối `Khop` theo mốc của bên code.

## Làm chung không đè nhau
- Đồ họa làm trên nhánh **`do-hoa`**, tách từ `buoc-9`. Không đẩy thẳng lên `buoc-*` hay `master`.
- Đồ họa chỉ sửa `art/`, tài liệu đồ họa và tool dựng hình của mình. Không sửa `src/`, `tests/`, `default.project.json`. Cần đổi code thì nhắn bên code.
- **File `.rbxm` không gộp được.** Trước khi sửa một file có sẵn, báo tên file cho bên kia và chỉ một người giữ.
- Trước khi sửa và trước khi đẩy: `git fetch`, xem bên kia có đổi file mình đang giữ không.
- Bên code sang nhánh mới thì gộp nhánh đó vào `do-hoa`. Không dùng `push --force`.
- Xong một món thì mở pull request, bên code xem rồi mới gộp.

## Một món được coi là xong khi
- [ ] Tô đen vẫn nhận ra
- [ ] Đầu, vai, vũ khí nổi trên cả đất, cỏ và đá
- [ ] Nhìn rõ ở cỡ màn điện thoại, cả ngày lẫn đêm
- [ ] Đúng giới hạn khối, đủ tên và khối `Khop`
- [ ] Mở trong Studio không có dòng `[DO HOA]` báo thiếu món đó
- [ ] Không giống nhân vật hay boss cụ thể của game khác
