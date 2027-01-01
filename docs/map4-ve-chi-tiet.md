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
| `tools/map4/kiem-be-mat.mjs` | Soi cả map, kể cả vật đặt lẻ và mặt cầu: lún quá 1 stud, bị chặn cách hình quá 1,5 stud |
| `vien.luau` | Đắp đá ở viền map chỗ vách núi lùi sau khối chặn |
| `mau-that.luau` | Lấy khuôn từ chính map đã vá cho `dam-thu`. Chạy lại tới khi in "còn 0" |
| `may-quay-game.mjs` | Đặt `MayQuay.luau` của game vào file đi thử |
| `them.luau` | Món thêm: tường rào đá, mộ có tượng nằm, bia nhọn, gò tuyết |
| `thu-may-quay.mjs` | Thử máy quay có chui tường không |
| `do-nang.mjs` | Đo nặng. `YEN=1`: đứng thêm 11 giây rồi đo lại |

**Bên code lưu ý:** xem "Khi ghép map" trong [map4-ban-giao.md](map4-ban-giao.md).

### Lập lại bảng vá
**Sửa gì cũng dựng lại từ `san-thu`, đừng dựng lẻ `ve-ngoai`.** Phần này dò chỗ trống theo khối chặn; còn khối vá cũ thì nhà quê và thuyền bị xếp sang chỗ khác, khối vá nằm lại giữa trời.

1. Cho `be-mat.json` về `{"nhom":[],"them":[],"xoa":[]}`, dựng đủ các phần theo thứ tự `san-thu,troi,dat,cong,khoi,vien,ve-pho,ve-xe,ve-hat,ve-tuong,ve-sao,ve-cong,ve-diem,ve-ngoai,thoi-tiet,kiem-duong`.
2. Lặp hai vòng, mỗi vòng ba độ cao: đi bộ, `NHAY=3`, `NHAY=6`:
```
NHAY=6 MANH=tmp/manh.json node tools/map4/kiem-be-mat.mjs XemMap4 4 tools/map4/bo-cuc.json
node tools/map4/manh-loi.mjs tmp/manh.json
node tools/map4/gop-be-mat.mjs tmp/manh.json tools/map4/be-mat.json tools/map4/be-mat.json
node tools/map4/dung.mjs XemMap4 va-be-mat
```
3. Chạy `kiem-duong`, rồi `mau-that` tới khi in "còn 0", rồi `dam-thu` đủ tám nhóm.
4. `dam-va.mjs` biến mảnh còn bị chạm thành khối chặn cho mọi bản của vật đó (`be-mat-mau.json`).

### Đã kiểm 2027-01-02, trên đúng bản này
| Bài | Bản trước (`1b72ccf`) | Bản này |
|---|---|---|
| Soi cả map lúc đi bộ, nhảy 3 và 6 stud: lún quá 1 stud | 0, 0, 0 | 0, 0, 0 |
| Bị chặn cách hình quá 1,5 stud | 0 chỗ thật khi đi bộ, 4 góc nhỏ khi nhảy | như trước |
| Nhân vật thật đâm đủ 306 khuôn, 12 phía: 88.260 lượt | 74 lượt chạm, 9 lượt từ 0,3 giây | **16 lượt, 0 lượt từ 0,3 giây** |
| Lăn đúng số của game (14 stud trong 0,45 giây) ở 200 chỗ ngẫu nhiên trên map: 1.600 lượt chạy, 5.800 cú lăn | chưa thử | **17 lượt báo ngập, chỉ 1 lượt thân lấn vào hình trên 10 % (11 %, một nhịp). Không có tường vô hình** |
| Chỗ sinh quái bị tính kín oan (hộp bao như `Mobs.luau`, lưới 8 stud cả map, bán kính 1,6) | chưa đo | 33 điểm lẻ do nêm nhỏ, không có khối to rỗng |
| `kiem-duong`; người máy; qua cổng | 1963/1963; 529/529 mỗi chiều; 16/16 | như trước |
| `MayQuay.luau` của game, lùi 13 và 40 stud | 39/40 | 40/40 |

Lượt đâm đủ 306 khuôn chạy trước vòng vá cuối (thêm 21 mảnh). Sau vòng đó chỉ đâm lại 18 khuôn liên quan, mỗi khuôn hai lượt; mọi bài khác chạy lại hết.

**Lỗi gốc đã sửa:** tầng trên của nhà phố bờ Gương nhô ra trước hơn khối chặn 0,7 stud, cộng cột gỗ 0,45, nên đứng trên gờ sát tường là chìm nửa người trở lên. `va-tang.mjs` dò mọi mặt thân nhà và cửa sổ lồi, hở thì thêm tấm chặn; giờ không còn mặt nào hở. Ảnh `141`.

**Ngoại lệ đã nhận (4 lượt, mỗi lượt khoảng 0,1 giây, cao trên 14 stud):** `nhaxe2_t` ba lượt (dầm gỗ, chìm 12 tới 15 %), `skhau_t` một lượt (khối đá, chìm 38 %). Còn nợ: đâm lại đủ 306 khuôn một lượt trên bản cuối.

**Lượt đâm còn chạm:** 18 khuôn đâm lại còn 8 lượt trong 15.528, lượt nào cũng chỉ một nhịp (0,1 giây): 4 ở `dalanh_g` là máy ước lượng, thân chìm 0 %; 4 ở dầm vỡ cao trên 14 stud của `nhaxe2_t`, `skhau_t`, thân chìm 12 tới 38 %. Mỗi lần thử rơi vào mảnh khác, nên vẫn có thể còn chỗ tương tự ở nhà đổ trên cao.

**17 lượt lăn còn báo ngập:** đều là chân lướt qua gờ thấp, trừ hai bệ đá `nhasao1_t` và một dầm `nhaque2_t`, mỗi chỗ một hai nhịp. Lâu nhất là mép bàn `do_ban_g`, 20 nhịp: thân ở ngoài, chỉ chân chạm mép bàn (ảnh `142`), vì chân nhân vật Roblox không va chạm.

**Nhìn lại một chỗ chạm:** bài đâm và bài lăn in mỗi lượt một dòng `#`; `xem-cham.mjs` dựng người đúng tư thế đó trên map rồi chụp gần.

**Các lượt "tàng hình" của bài đâm** (`nha2_g` 9, `giancat_t` 3, sáu khuôn khác mỗi khuôn 1) là báo nhầm: đã tra từng chỗ trên map thật, chỗ thì không có gì chặn, chỗ thì có lều, cọc, cây nhìn thấy được mà khuôn thử không chép theo.

**Vật lơ lửng:** `lo-lung.luau` dò mọi khuôn. Đã sửa sườn vòm mái ga, chân kèo nhà cháy, phiến tuyết ở cổng phố (ảnh `87`, `138`, `139`, `140`).

**Chỗ báo "chặn cách hình":** 16 chỗ ở Sân Bậc Đá là gai băng nhỏ nhìn thấy được, bài soi bỏ qua vì chất liệu phát sáng (ảnh `134`). Khi nhảy còn một gờ 1,5 stud ở Vườn Tượng Bờ Gương, góc hành lang Sân Mái Nguyên 2 stud (`135`), tháp sao (`136`), nhà dốc Bờ Thật (`137`).

**Được miễn ở tầm đi bộ:** 808 vật thấp dưới 2 stud, 128 vụn dưới 1,6 stud, 33 que dưới 0,5 stud, 357 vải và tấm mỏng dưới 0,2 stud. Ngoài ra bỏ qua tán lá cây và ánh đèn.

| Nặng nhất trong 11 góc | Tam giác | Lượt vẽ |
|---|---|---|
| Khung 1920 × 1080 (mốc 480 lượt) | 472 nghìn | 332 |
| Khung dẹt của Studio (trần 720 nghìn, 585 lượt) | 545 nghìn | 521 |
| Giả lập máy yếu 4 GB (đo ở bản chiều 01/01, khối chặn mới không thêm hình) | 457 nghìn | 250 |

**Chưa thử:** điện thoại thật; nhiều người cùng qua một cổng; máy quay khóa mục tiêu; lăn trong game đầy đủ (bài lăn dùng đúng số và đúng cách đẩy của `Main.client.luau`, nhưng chạy ở máy chủ với người máy); quái, boss, cửa và cơ quan vì map chưa có.

## Trời
Bờ Thật là ngày xám, Bờ Gương là đêm trăng. Đi bộ qua hồ thì mặt trời lặn dần; qua cổng thì đổi ngay. Trận đang là đêm thì hai bờ đều đêm.

Server đặt `workspace:SetAttribute("TroiKieu", tên)` lúc vào trận, bỏ trống thì tuyết lất phất.

| `TroiKieu` | Trời |
|---|---|
| `quang` | Trăng Quang: tạnh, trong nhất, bụi tuyết lấp lánh, Bờ Gương có cực quang |
| `lang` | Tuyết Lặng: bông to rơi thẳng, dày, êm |
| `bao` | Bão Băng: tuyết tạt ngang dọc hồ, trời sẫm |
