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

**Dựng lại cả map:** `node tools/map4/dung.mjs XemMap4 san-thu,troi,dat,cong,khoi,ve-pho,ve-xe,ve-hat,ve-tuong,ve-sao,ve-cong,ve-diem,ve-ngoai,thoi-tiet,kiem-duong`. Giữ thứ tự này, vì phần sau tránh chỗ phần trước.

Kiểm 2027-01-01 trên bản dựng lại từ `cong`: `kiem-duong` 1963/1963; người máy 529/529 mỗi chiều; cổng 8/8; khối chặn và vật lơ lửng sạch. Nặng nhất: máy thường 522 nghìn tam giác, 531 lượt vẽ (giữa hồ nhìn dọc, mức 585); giả lập 4 GB 433 nghìn, 226.

**Còn hở:** Chưa thử điện thoại thật. Cửa phòng ẩn, lái buôn, lò rèn mới có hình, chưa có cơ chế.

## Kiểu mới cho cả map (sếp duyệt mẫu phố, "Duyệt, áp hết")
Mọi khu đã vẽ lại. Ảnh `75` tới `86` là mẫu phố, `87` tới `104` là bốn cặp khu, `105` tới `133` là sân boss, boss nhỏ, trại, miếu, Cung Gương, cầu, hồ. Ảnh `31` tới `74` là bản cũ, giữ để so.

| Nơi | Món nhận ra từ xa |
|---|---|
| Xe Trượt | Nhà ga vòm sắt có tháp đồng hồ, bánh cáp kéo xe |
| Nhà Hát | Mặt nạ lớn, nhà hát tròn |
| Vườn Tượng | Tượng Nữ Hoàng cầm gương tròn, nhà kính |
| Đài Sao | Vòng sao, cột đá canh sao, nhà tám cạnh |
| Sáu sân boss | Vòng trăng, tường cửa sổ hoa hồng, cổng chiêng ba tầng; viền sân có vách, hành lang, khán đài. Lòng sân phẳng, rộng |
| Năm chỗ boss nhỏ | Lăng đổ, xương cá voi, giàn cắt băng, gương đứng lớn, cọc săn |

| Tệp trong `tools/map4` | Việc |
|---|---|
| `nha-moi.luau` | Bộ nhà: cửa vòm, trụ góc, mạch đá, mái ngói, nhà đổ. Có sẵn bản đơn giản của mỗi nhà để dùng khi ở xa |
| `khu-moi.luau`, `xep-khu.luau` | Quảng trường, mặt tiền, đèn, vành ngoài của mỗi khu |
| `san-moi.luau`, `diem-moi.luau`, `cung-moi.luau` | Sân boss; boss nhỏ, trại, miếu; Cung Gương |
| `soi-mat.luau` | Lúc dựng, so bề mặt với khối chặn rồi tự chỉnh. Còn lệch thì in tên khuôn |
| `dam-thu.luau` | Nhân vật thật đâm vào từng khuôn từ 12 phía, có nhảy. `DamNhom = "1/8"` để chạy từng phần |
| `thoi-tiet.luau` | Đặt hai script máy người chơi: `ThoiTiet` và `NhaXa` |
| `thu-may-quay.mjs` | Thử máy quay có chui tường không |
| `do-nang.mjs` | Đo nặng. `YEN=1`: đứng thêm 11 giây rồi đo lại |

**Bên code lưu ý:** ghép map thì mang theo `StarterPlayerScripts.NhaXa`. Nó giữ máy quay không chui vào tường (khối chặn trong suốt nên máy quay mặc định của Roblox bỏ qua), và đổi nhà ở xa hơn 420 stud sang bản đơn giản theo nhãn `NhaGan`, `NhaXa`. Thiếu nó thì nhà vẫn hiện đủ nhưng nặng hơn và máy quay chui tường. Script chỉ chạy khi `CameraType` là `Custom`.

### Đã kiểm 2027-01-01, sau khi dựng lại cả map
| Bài | Kết quả |
|---|---|
| `kiem-duong` | 1963/1963 |
| Người máy chạy mọi đường | 529/529 mỗi chiều |
| Qua cổng | 16/16, không ai rơi |
| Vật lơ lửng | không còn |
| Nhân vật thật đâm vào đủ 308 khuôn | 54.648 lượt, 343 lượt lún hơn 1 stud, không lần nào bị tường tàng hình chặn. Sau đó vá các khuôn lún ở tầm chân rồi thử lại riêng chúng. Phần còn lại đa số là đầu chạm gờ mái lúc nhảy |
| Máy quay (`thu-may-quay.mjs`) | 40 bức tường, không lần nào chui. Trước khi sửa là 40/40 lần chui |
| Nặng nhất, máy thường | 689 nghìn tam giác; 571 lượt vẽ lúc vừa tới giữa hồ, 551 khi đứng yên |
| Nặng nhất, giả lập 4 GB | 549 nghìn tam giác, 215 lượt vẽ |

- Trần là 720 nghìn và 585 lượt. Mức mong muốn 480 lượt chỉ còn góc giữa hồ chưa đạt, vì riêng nền đất đã tốn khoảng 350.
- Số nặng nhất lấy ở tám góc nặng (`do-goc-nang.json`). 27 góc đo đủ ở bản ngay trước đó, đều dưới trần tam giác.

**Chưa thử:** điện thoại thật; nhiều người cùng qua một cổng; vật đặt lẻ không qua khuôn (dây đèn, mặt cầu) trong bài soi bề mặt; mang `NhaXa` vào game thật cùng máy quay khóa mục tiêu.

## Trời
Bờ Thật là ngày xám, Bờ Gương là đêm trăng. Đi bộ qua hồ thì mặt trời lặn dần; qua cổng thì đổi ngay. Trận đang là đêm thì hai bờ đều đêm.

Server đặt `workspace:SetAttribute("TroiKieu", tên)` lúc vào trận, bỏ trống thì tuyết lất phất.

| `TroiKieu` | Trời |
|---|---|
| `quang` | Trăng Quang: tạnh, trong nhất, bụi tuyết lấp lánh, Bờ Gương có cực quang |
| `lang` | Tuyết Lặng: bông to rơi thẳng, dày, êm |
| `bao` | Bão Băng: tuyết tạt ngang dọc hồ, trời sẫm |
