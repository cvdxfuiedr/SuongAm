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
| `va-be-mat.luau`, `be-mat.json` | Đặt thêm khối chặn cho mảnh còn thò ra. **Chạy sau mọi phần dựng.** Đổi hình hay vị trí thứ gì thì phải lập lại bảng, xem "Lập lại bảng vá" |
| `tools/kiem-be-mat.mjs` | Soi cả map, kể cả vật đặt lẻ và mặt cầu: lún quá 1 stud, bị chặn cách hình quá 1,5 stud |
| `them.luau` | Món thêm: tường rào đá, mộ có tượng nằm, bia nhọn, gò tuyết |
| `thu-may-quay.mjs` | Thử máy quay có chui tường không |
| `do-nang.mjs` | Đo nặng. `YEN=1`: đứng thêm 11 giây rồi đo lại |

**Bên code lưu ý:** ghép map thì mang theo `StarterPlayerScripts.NhaXa`. Nó giữ máy quay không chui vào tường (khối chặn trong suốt nên máy quay mặc định của Roblox bỏ qua), và chỉ vẽ kỹ 14 nhà gần nhất (nhà dưới 200 stud luôn vẽ kỹ, trên 420 stud luôn là bản đơn giản) theo nhãn `NhaGan`, `NhaXa`. Thiếu nó thì nhà vẫn hiện đủ nhưng nặng hơn và máy quay chui tường. Script chỉ chạy khi `CameraType` là `Custom`.

### Lập lại bảng vá
Mở `XemMap4`, dựng đủ các phần, rồi lặp hai lượt:
```
MANH=tmp/manh.json node tools/kiem-be-mat.mjs XemMap4 4 tools/map4/bo-cuc.json
node tools/map4/manh-loi.mjs tmp/manh.json
node tools/gop-be-mat.mjs tmp/manh.json tools/map4/be-mat.json tools/map4/be-mat.json
node tools/map4/dung.mjs XemMap4 va-be-mat,kiem-duong
```
Lượt đầu xóa `be-mat.json` cũ. Xong phải chạy lại `kiem-duong`: khối vá có thể lấn vòng trống trước cổng.

### Đã kiểm 2027-01-01, trên đúng bản này
| Bài | Kết quả |
|---|---|
| `kiem-duong` sau khi vá | 1963/1963 |
| Người máy chạy mọi đường | 529/529 mỗi chiều |
| Qua cổng | 16/16, không ai rơi |
| Soi bề mặt cả map, có vật đặt lẻ và mặt cầu | Lún: 278 vật xuống 10, đều ở tầm ống chân, mỗi vật vài tia. Cách hình: còn 32 chỗ đi bộ gặp, gồm 16 gai băng nhỏ nhìn thấy được, 15 chỗ khối viền map đứng trước vách núi tới 7 stud, 1 chỗ mũi thuyền kẹt băng |
| Nhân vật thật đâm vào 117 chỗ từng lún | 101 chỗ bị chặn hoặc không có chỗ lấy đà, 16 chỗ thân còn chạm hình. Xem danh sách dưới |
| Máy quay | 0/40 bức tường bị chui |

| Nặng nhất trong 11 góc | Tam giác | Lượt vẽ |
|---|---|---|
| Khung 1920 × 1080 (mốc 480 lượt) | 472 nghìn | 331 |
| Khung dẹt của Studio (trần 720 nghìn, 585 lượt) | 537 nghìn | 519 |
| Giả lập máy yếu 4 GB | 429 nghìn | 210 |

Riêng góc giữa hồ: 264 nghìn / 331 lượt ở khung 1920 × 1080, 351 nghìn / 519 ở khung dẹt, 96 nghìn / 179 ở máy yếu.

**Còn chạm hình khi đâm thử:** chân tường `nhasao1_t` (hai chỗ), `nha3_t`, đầu tường `nha1_t`, gầm cầu `cau2` (đầu chạm dầm), xe trượt đổ `xetr2_t`, `vongsao_g`, `hanhlang1_t`; tám chỗ khác chỉ từ 1 tới 5 khung hình. Bài này đếm khung hình chạm, chưa đo sâu bao nhiêu. Riêng `nhasao1_t` và `nha3_t` đã so khối: khối chặn phủ tường, bệ cửa sổ nhô thêm chừng 0,3 stud.

**Chưa thử:** điện thoại thật; nhiều người cùng qua một cổng; đâm thử đủ mọi khuôn trên bản này (lượt 54.648 lần là của bản trước); mang `NhaXa` vào game thật cùng máy quay khóa mục tiêu.

## Trời
Bờ Thật là ngày xám, Bờ Gương là đêm trăng. Đi bộ qua hồ thì mặt trời lặn dần; qua cổng thì đổi ngay. Trận đang là đêm thì hai bờ đều đêm.

Server đặt `workspace:SetAttribute("TroiKieu", tên)` lúc vào trận, bỏ trống thì tuyết lất phất.

| `TroiKieu` | Trời |
|---|---|
| `quang` | Trăng Quang: tạnh, trong nhất, bụi tuyết lấp lánh, Bờ Gương có cực quang |
| `lang` | Tuyết Lặng: bông to rơi thẳng, dày, êm |
| `bao` | Bão Băng: tuyết tạt ngang dọc hồ, trời sẫm |
