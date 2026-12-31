# Map 4: danh sách phần vẽ

Theo [phong-cach-do-hoa.md](phong-cach-do-hoa.md). Nét riêng: **mỗi khuôn vẽ hai bản cùng khung**, đuôi `_g` còn nguyên (Bờ Gương), đuôi `_t` là chính nó đã đổ (Bờ Thật).

| Đợt | Phần | Trạng thái |
|---|---|---|
| 1 | Cặp Phố Thổi Kính / Phố Không Người: 4 kiểu nhà, lò kính, đồ thợ, đèn, dây đèn, cổng, vành ngoài phố | **Sếp đã duyệt** (ảnh 18 tới 27) |
| 1 | Trời: hai bờ hai trời, ba kiểu theo trận | **Sếp đã duyệt** (ảnh 28 tới 30) |
| 2 | Bến Xe Trượt, Nhà Hát, bảy cặp cổng còn lại | **Xong** (ảnh 31 tới 42) |
| 3 | Vườn Tượng, Đài Sao | **Xong** (ảnh 43 tới 54) |
| 4 | Cung Gương, hồ, cầu, sân boss, trại, miếu, lò rèn, lái buôn, phòng ẩn, nơi nhỏ, xóm, tháp, cây, đèn đường | **Xong** (ảnh 55 tới 74). Không còn khối thô |
| 5 | Quái, boss, cơ quan, đồ; soát món còn thiếu rồi khóa nội dung | |

## Đợt 1
| Tệp trong `tools/map4` | Việc |
|---|---|
| `kho.luau` | Khuôn vẽ, dùng chung cho các đợt |
| `ve-pho.luau` | Đặt nhà theo `pho.json`, đồ thợ, đèn, vành ngoài. Chạy sau `khoi` |
| `ve-cong.luau` | Vẽ phủ lên cổng. Bảng `DS` là tên các cổng đã vẽ |
| `troi.luau`, `thoi-tiet.luau` | Trời nền và script trời trên máy người chơi |
| `chup-choi.mjs` | Chụp lúc Play theo kiểu trời và giờ |

- Ngõ vẫn từ 20 stud: đồ thợ chỉ đặt khi trước mặt còn đủ 20.
- Đồ ngoài phố cách nhau và cách đồ cũ ít nhất khoảng 13 stud, tránh đường, cổng, trại, sân boss.
- Đồ đặc có khối chặn tàng hình tên `Chan`.

### Đã kiểm ngày 2027-01-01
| Bài | Kết quả |
|---|---|
| `kiem-duong` | 1963/1963 |
| Người máy chạy mọi đường | 529/529 mỗi chiều |
| Bấm nút qua cổng | 8/8 |
| Khối chặn khớp hình, vật lơ lửng (tự soi lúc vẽ khuôn, `BAOSOI` in ra) | sạch |
| Nặng nhất trong khu phố | 383 nghìn tam giác, 353 lượt vẽ |

- Chưa đo lại trên máy yếu giả lập.
- `kiem-vat` báo 108 chỗ "đi xuyên" ở `nha*_t` là báo nhầm: tâm khối gộp rơi vào lòng nhà đổ, chỗ đó đi vào được.
- Người máy và cổng chạy trước khi thả dây đèn đứt xuống mặt phố và sửa vài chi tiết hình; các thứ này không có khối chặn, `kiem-duong` chạy lại vẫn đạt.

## Đợt 2
| Tệp | Việc |
|---|---|
| `xep-khu.luau` | Xếp nhà, đồ, đèn, rìa quảng trường, vành ngoài cho mọi khu. Bảng màu nhà từng khu qua `MAUNHA` |
| `ve-xe.luau` | Kho gỗ đỏ có tời, ba nhà ga có tháp đồng hồ, xe trượt, đá lạnh, cần cẩu |
| `ve-hat.luau` | Nhà tròn 16 mảng, mái vòm đồng, sân khấu, khán giả đeo mặt nạ. Lòng nhà bán kính 28 để trống mà đánh |
| `goc-khu.mjs` | Sinh góc máy tầm mắt cho một cặp khu |

Kiểm 2027-01-01: `kiem-duong` 1963/1963; người máy 529/529 mỗi chiều; khối chặn và vật lơ lửng sạch. Nặng nhất: máy thường 406 nghìn tam giác, nhiều lượt vẽ nhất 417; giả lập 4 GB 346 nghìn, 181.

## Đợt 3
| Tệp | Việc |
|---|---|
| `ve-tuong.luau` | Xưởng tạc tượng có giàn hoa kính, ba dáng tượng, tượng Nữ Hoàng hơn 70 stud (bờ Thật còn hai ống chân và cái đầu), hàng rào cây, đài phun đóng băng |
| `ve-sao.luau` | Tháp thiên văn. Khối `ThanThap` ẩn hình nhưng vẫn chặn, `LoiLen` giữ nguyên chỗ, thêm lan can. Nhà có vòm nhỏ, kính viễn vọng, quả cầu hỗn thiên |

Kiểm 2027-01-01: `kiem-duong` 1963/1963; người máy 529/529 mỗi chiều, có leo cả hai tháp; khối chặn và vật lơ lửng sạch. Nặng nhất: máy thường 454 nghìn tam giác, nhiều lượt vẽ nhất 420; giả lập 4 GB 390 nghìn, 181.

## Đợt 4
| Tệp | Việc |
|---|---|
| `ve-diem.luau` | Ba kiểu cột sân boss, đồ riêng của năm boss nhỏ, lều ba màu, miếu, cửa xuất phát, lò rèn, bàn bản đồ, lái buôn, ba phòng ẩn, 30 cặp nơi nhỏ mỗi nơi một hình. Đặt đúng chỗ khối thô |
| `ve-ngoai.luau` | Cung Gương, mười cầu, băng, thuyền, xóm, tháp chuông, hải đăng, cây, đèn đường |
| `goc-dot4.json` | Góc chụp |

**Dựng lại cả map:** `node tools/map4/dung.mjs XemMap4 troi,dat,cong,khoi,ve-pho,ve-xe,ve-hat,ve-tuong,ve-sao,ve-cong,ve-diem,ve-ngoai,thoi-tiet,kiem-duong`. Giữ thứ tự này, vì phần sau tránh chỗ phần trước.

Kiểm 2027-01-01 trên bản dựng lại từ `cong`: `kiem-duong` 1963/1963; người máy 529/529 mỗi chiều; cổng 8/8; khối chặn và vật lơ lửng sạch. Nặng nhất: máy thường 522 nghìn tam giác, 531 lượt vẽ (giữa hồ nhìn dọc, mức 585); giả lập 4 GB 433 nghìn, 226.

**Còn hở:** giữa hồ chỉ còn dư 54 lượt vẽ cho quái và boss. Chưa thử điện thoại thật. Cửa phòng ẩn, lái buôn, lò rèn mới có hình, chưa có cơ chế.

## Trời
Bờ Thật là ngày xám, Bờ Gương là đêm trăng. Đi bộ qua hồ thì mặt trời lặn dần; qua cổng thì đổi ngay. Trận đang là đêm thì hai bờ đều đêm.

Server đặt `workspace:SetAttribute("TroiKieu", tên)` lúc vào trận, bỏ trống thì tuyết lất phất.

| `TroiKieu` | Trời |
|---|---|
| `quang` | Trăng Quang: tạnh, trong nhất, bụi tuyết lấp lánh, Bờ Gương có cực quang |
| `lang` | Tuyết Lặng: bông to rơi thẳng, dày, êm |
| `bao` | Bão Băng: tuyết tạt ngang dọc hồ, trời sẫm |
