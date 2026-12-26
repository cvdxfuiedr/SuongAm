# Phong cách đồ họa Sương Âm

Hướng chung **đã chốt 2026-12-26** với người phụ trách đồ họa. Số liệu màu, ánh sáng còn chỉnh khi xem trong Studio. Cách lưu file, tên phải giữ: xem [huong-dan-do-hoa.md](huong-dan-do-hoa.md).

## Một câu
Dark fantasy trung cổ như dòng Souls và Nightreign: hoành tráng, tàn tạ, lạnh. Nhưng **hình khối gọn, sáng tối rõ**, liếc màn hình điện thoại là biết đâu là địch, đâu là đòn, đâu là đường.

Chỉ học không khí. Không chép nhân vật, boss, công trình, biểu tượng của game khác.

## Hướng đã chốt: kết hợp 3 nguồn
| Phần | Học theo | Cụ thể |
|---|---|---|
| Hình khối | [Synty Dark Fantasy](https://assetstore.unity.com/packages/3d/environments/fantasy/polygon-dark-fantasy-low-poly-3d-art-by-synty-264560) | Khối gọn, góc cạnh, gothic, tháp nhọn |
| Không khí | [Nightreign](https://www.rpgfan.com/gallery/elden-ring-nightreign-screenshots/) | Hoàng hôn lạnh, nhiều lớp sương, phế tích in bóng ở xa |
| Dễ nhìn | [Kill Knight](https://unity.com/en/blog/how-playside-studios-built-kill-knight-visual-identity) | Nền lạnh và trầm, quái có mảng sáng, đòn sáng rực |

Chỉ xem để học. Không lấy hình, mô hình hay thiết kế của họ. Trời không dùng đỏ cam rực, vì cam dành cho báo đòn.

## Lấy gì, đổi gì

| Lấy từ dòng Souls | Đổi để dễ nhìn |
|---|---|
| Công trình khổng lồ, đổ nát, gothic | Mỗi nơi một bóng dáng riêng, nhận ra từ xa |
| Giáp cũ, vải rách, kim loại gỉ | Ít chi tiết nhưng to. Không rải chi tiết vụn |
| Trời u ám, sương, tia sáng | U ám bằng **màu lạnh**, không bằng cách làm tối đen |
| Màu trầm | Nền trầm, còn địch, đồ nhặt, đòn đánh có màu nhấn riêng |
| Boss to, đáng sợ | Đầu, vũ khí và tay ra đòn luôn nổi hơn phần còn lại |

## Vấn đề của bản hiện tại
- **Cả trận là nửa đêm.** `AnhSang` đặt giờ 0,4, ngày và đêm dùng chung.
- **Quái chìm vào nền.** Đo tương phản màu gốc (1 là trùng nhau, chưa tính ánh sáng và sương):

| Màu | Trên đất | Trên cỏ | Trên đá |
|---|---|---|---|
| Sắt tối (đang dùng nhiều ở quái, boss) | 1,1 | 1,7 | 1,3 |
| Sắt (đang dùng) | 2,3 | 1,2 | 1,5 |
| Đỏ sẫm (đang dùng) | 1,0 | 1,9 | 1,5 |
| Sắt sáng (đề xuất làm viền) | 5,1 | 2,7 | 3,4 |
| Vàng đồng (đề xuất) | 5,5 | 2,9 | 3,7 |
| Xương (đề xuất) | 8,2 | 4,3 | 5,5 |

## Năm luật dễ nhìn
1. **Bóng dáng trước, chi tiết sau.** Tô đen cả hình vẫn phải biết là con gì. Mỗi nhân vật, quái có 1 nét riêng thật to: vai, mũ, vạt áo, vũ khí.
2. **Địch có mảng sáng.** Thân tối thì đầu, vai và vũ khí phải có màu viền sáng, tương phản với đất và đá từ 3 trở lên.
3. **Mỗi màu nhấn một nghĩa** (bảng dưới). Không dùng màu báo đòn để trang trí ngay sân boss.
4. **Báo đòn bằng hình lẫn màu.** Vạch, vòng có viền đậm, người mù màu vẫn nhận ra.
5. **Thử ở cỡ điện thoại.** Thu ảnh còn rộng khoảng 800 điểm, vẫn thấy rõ địch và vạch báo đòn thì mới đạt.

## Bảng màu (RGB)

**Nền, chiếm phần lớn màn hình**

| Tên | RGB | Dùng cho |
|---|---|---|
| Đất tro | 52, 42, 38 | Đất |
| Cỏ úa | 86, 88, 60 | Cỏ, đồng hoang |
| Đá lạnh | 68, 70, 79 | Tường, nền đá |
| Sắt tối | 50, 53, 62 | Mảng tối của giáp |

**Viền sáng, để nổi khỏi nền**

| Tên | RGB | Dùng cho |
|---|---|---|
| Sắt sáng | 150, 156, 166 | Mép giáp, lưỡi vũ khí |
| Vàng đồng | 196, 156, 84 | Viền giáp, đội trưởng, boss |
| Xương | 206, 198, 178 | Mặt nạ, sọ, vải cũ |

**Màu nhấn, mỗi màu một nghĩa**

| Màu | RGB | Nghĩa |
|---|---|---|
| Cam than | 255, 128, 52 | Lửa. Dạng vạch, vòng dưới đất là **nguy hiểm, né ngay** |
| Xanh ấn | 120, 190, 220 | Phép và kỹ năng của phe mình |
| Vàng sáng | 255, 210, 120 | Đồ nhặt, chỗ tương tác |
| Đỏ máu | 176, 44, 44 | Vải, dấu hiệu boss. Luôn đi kèm viền sáng vì đỏ dễ chìm |

## Ánh sáng
- **Ngày:** cuối chiều u ám, nắng thấp, bóng dài, sương lạnh ở xa. Thấy rõ địch cách 60 stud.
- **Đêm boss:** tối và tương phản hơn, nhưng sân boss phải có lửa hoặc trăng chiếu từ sau boss để lộ dáng.
- **Trong bo sương:** nhạt màu, lạnh, khác hẳn vùng an toàn. Bên code đã làm.
- Vùng tối nhất vẫn phải thấy hình, không đen kịt.
- Giữ Bloom nhẹ, không dùng mờ ảnh lúc đánh nhau.
- Ngày và đêm khác nhau thì **cần bên code thêm chỗ đổi ánh sáng**, vì hiện chỉ có một bộ số.

## Điện thoại và PC
- Dùng **chung một bộ hình** cho hai nền tảng, làm vừa sức điện thoại tầm trung: 30 khung/giây.
- Đẹp hơn trên PC nhờ bóng đổ và ánh sáng của Roblox, không nhờ thêm khối.
- Giới hạn khối: nhân vật khoảng 60, quái cũ 28, quái map lớn 50. Quanh một người tối đa 3.500 khối.
- Vật nhỏ tắt đổ bóng. Hạt ít mà to, không phủ kín nhân vật hay vạch báo đòn.
- Kính, vật trong suốt chồng nhiều lớp thì tránh.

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

## Mô hình 3D của Map 1 (từ 2026-12-27)

- Vật thể lớn (nhà, tháp, cổng, tượng, cây, đá, đồ lặt vặt) là MeshPart, không ghép bằng khối nữa. Bảng mã nằm ở `tools/mo-hinh-map1.json`.
- Mô hình tạo bằng công cụ AI của Roblox Studio, tải lên tài khoản **Donnie_1426**, để riêng tư.
- **Game ở tài khoản khác thì phải cấp quyền dùng các mã này cho game đó**, không thì mô hình không hiện.
- Mô hình không va chạm. Va chạm là khối ẩn đặt bên trong, tính cùng lúc trong `tools/tao-map1.mjs`.
- Màu nhuộm tối nằm ở `mau` trong bảng, áp qua SurfaceAppearance.

## Mặt đất, tường của Map 1

- Mặt đất, đồi, núi, đường là **Terrain**, nằm riêng ở `art/Map1_DiaHinh.rbxm` (một TerrainRegion). `Map1_BanDo.rbxm` không còn mặt đất: thiếu Terrain thì chỉ có tấm ẩn ở y = -12 đỡ người chơi.
- Khi vào Map 1, server dán địa hình (đo trong Studio: 0,44 giây), `v` là TerrainRegion đó:

```lua
local T = workspace.Terrain
T:PasteRegion(v, Vector3int16.new(-384, -32, -384), true)
for ten, mau in v:GetAttributes() do T:SetMaterialColor(Enum.Material[ten], mau) end
```

- Rời map thì gọi `T:Clear()`.
- Code: `tools/map1-dat.mjs` (đất), `tools/map1-tuong.mjs` (tường, cột sân boss). Chạy qua `tools/tao-map1.mjs`.
- Sương: Atmosphere tối (124, 114, 110). Màu sáng làm núi xa ngả xanh ngọc.
