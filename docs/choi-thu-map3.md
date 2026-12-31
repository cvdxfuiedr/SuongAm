# Chơi thử Map 3: Đầm Chuông Chìm

**Sửa sau lần chơi thử 1** (máu boss, tầm trúng, bản đồ nhỏ, hòm boss, nước): `docs/map3-choi-thu-1.md`.

## Đọc trước khi ghép: bản nào đã thử đủ (31/12/2026)

| Bản | Tình trạng |
|---|---|
| `map1-ban-cuoi`, `map2-ban-cuoi` | Không đổi trong đợt này, xem báo cáo của từng map |
| `map3-co-che` ở `c330970` (**đã ghép vào `buoc-11`**) | **Chưa thử đủ.** Các bài cần máy khách tự đi, tự đánh chưa chạy lại trên bản này, vì máy khóa màn hình |
| `map3-co-che` sau `c330970` (đồ riêng và kiểu trời Map 1, Map 2, món cầm hai tay) | **Chưa thử đủ.** Mới đạt các bài chỉ cần server |
| `map3-ban-cuoi` | Hình đã đủ, **code chưa có** cơ quan, trại lớn, đồ riêng. Chờ thử đủ mới đẩy |

Bài nào đạt, bài nào còn chờ: `docs/map3-co-che-ban-giao.md`.

**File code dùng chung đã sửa, ghép thì xem kỹ:**

| File | Đã đổi gì | Có trong `c330970` chưa |
|---|---|---|
| `server/Run.luau` | Nối `Nuoc` (ngày, đêm, dậy lại, lúc đứng yên). Dòng `Loot.dom *= Nuoc.tran(...)`: bốc kiểu trời và nhân Đốm Sáng theo kiểu | Có |
| `server/Fight.luau` | Đòn có `keo` thì lôi người lại gần (`Fight.onKeo`); mất máu vì nước, vì độc thì gửi kèm số máu | Có |
| `client/Main.client.luau` | Lực đẩy, hút của quái (`ctx.day`), mất máu vì nước, vì độc, nối `NuocView`, `CoQuanDamView`, `DoiDat` | Có |
| `client/Main.client.luau` | Tốc độ chạy nhân `BuaLuat.chan`, tốc độ lúc giơ đỡ lấy từ `DiChuyenLogic.guardSpeed`, né sát thì gọi `BuaLuat.neSat` | Chưa |
| `shared/CombatLogic.luau` | Khiên Gươm: đỡ ít tốn sức hơn, đâm trả mạnh. Bùa đổi thể lực khi né, khi đỡ chuẩn | Chưa |
| `shared/DiChuyenLogic.luau` | Thêm `guardSpeed`, tính bùa chân nhanh | Chưa |
| `server/Mobs.luau`, `shared/MobLogic.luau` | Quái đẩy và hút, độc, luật báo động chung (có), Búa Xích xuyên khiên, Rìu Đôi không ném qua tường (chưa) | Một phần |
| `server/Loot.luau`, `shared/LootLogic.luau` | Bảng đồ riêng từng map | Map 3 có, Map 1, 2 chưa |
| `server/Loot.luau`, `server/CanhGac.luau`, `client/LootView.luau` | Hòm boss để lại (`Loot.hom`), thay cho bảng chọn tự hiện. Cả ba map | Chưa |
| `shared/TouchLayout.luau`, `client/BanDoView.luau`, `client/Hud.luau`, `client/CaiDat.luau`, `shared/KinhLogic.luau` | Bản đồ nhỏ to hơn (`mapSize` thay `mapSide`), nút ẩn, chỗ đặt thông báo né bản đồ | Chưa |
| `client/MobView.luau` | Vạch báo đòn lao dài đúng tới chỗ còn trúng, cả ba map | Chưa |
| `shared/BossConfig.luau`, `shared/MobConfig.luau` | Số riêng của Map 3 (`theoMap`), Map 1 và Map 2 giữ nguyên | Chưa |
| `server/ChongHack.luau` | Bị dời đi xa thì chờ đất tải, không coi là bay | Có |

`server/Sanh.luau` không sửa cho Map 3.

File: `D:\làm game\ChoiThuMap3.rbxl`. Mở bằng Roblox Studio, bấm **Play** (F5). Không cần mạng, đồ kiếm được không lưu vào kho thật.

Dựng lại khi code đổi: chạy `dung-map3.cmd` ở thư mục gốc của dự án (cần Rojo và Node.js).

## Vào trận

1. Ở sảnh, đi tới cổng, chọn trận đủ (3 đêm). Mỗi ngày dài 15 phút, rồi tới boss đêm.
2. Đêm 1 gặp Kẻ Gác Chuông hoặc Cặp Chó Xích, đêm 2 gặp **Lão Lái Đò Chìm**, đêm 3 gặp **Mẹ Đầm Lầy** bản to.
3. Trận ngắn thì gặp một trong các boss của đêm 1 và đêm 2.

## Nước

| Ngày | Lúc đầu | Đổi lần một | Đổi lần hai |
|---|---|---|---|
| 1 | Đầy | Rút lúc 7:20 | Dâng lại lúc 10:30 |
| 2 | Cạn, Nhà Thờ Chìm mở | Dâng lúc 7:30 | Rút lúc 9:30 |
| 3 | Cạn suốt | | |

- Chuông đổ trước 20 giây, có dòng đếm giờ trên màn hình.
- Nước cạn thì xuống được đáy đầm: ở đó có trại, boss nhỏ và rương tốt.
- Nước dâng mà còn ở dưới thì bị cuốn vào bờ, mất 8% máu. Lặn lại trong 30 giây thì mất 12%. Nước không bao giờ kéo máu xuống dưới 30%.
- Lúc nước đầy vẫn đi khô chân được tới mọi trại và sân boss trên cạn, qua cầu và đường đê.
- Túi Đốm Sáng rơi dưới đáy tự nổi lên bờ.

## Quái: cách đánh

| Con | Cần nhìn gì | Cách đánh |
|---|---|---|
| Đỉa Bùn | Nằm dưới bùn, một con thấy người là cả bầy trồi lên | Lăn ngang lúc nó phóng |
| Kẻ Thổi Phi Tiêu | Trúng ba mũi mới ngấm độc | Áp sát, nó yếu |
| Nấm Đi Bộ | Gục rồi còn tỏa bào tử 5 giây | Đánh xong lùi ra, hoặc dụ quái khác vào |
| Kẻ Giữ Cống | Quay cống 3 giây rồi xả sóng nước | Đánh trúng một cái là ngắt. Đừng đánh lưng, có cửa cống đỡ |
| Người Chết Đuối | Nằm sấp, tới gần mới dậy | Đánh ngay lúc nó đang lồm cồm |
| Cua Mang Mộ | Rụt vào mai 2 giây | Vòng ra sau, hoặc đánh nặng |
| Lính Chèo Thuyền | Quét mái chèo đẩy lùi 8 stud | Đừng đứng quay lưng ra mép |
| Lính Khiên Tháp | Khiên to che trước mặt | Vòng ra sau, đánh nặng, hoặc dùng Búa Xích |
| Kẻ Thổi Kèn | Đứng thổi kèn gọi cả trại | Hạ trước, đánh trúng lúc đang thổi là ngắt |

Có 6 trại lớn, mỗi trại 7 tới 8 con. Hai người thì mỗi trại thêm 1 con, ba người thêm 2 con, Đốm Sáng mỗi con chia bớt cho khỏi lên cấp quá nhanh.

Độc: trúng ba mũi phi tiêu, hoặc hai lần Nấm Đi Bộ vung, thì mất 9 máu mỗi giây trong 10 giây.

## Cơ quan và chuyện trong đầm

- Cơ quan nào cũng hiện dòng chữ khi tới gần: Bể Cống (xả nước, mở cửa), Bè Kéo Dây (chỉ chạy lúc nước đầy), Lồng Chuông (gỡ chốt từ dưới đáy, mở xong thành lối tắt), vó cất cá, chuông tàu.
- **Thuyền Tang Không Người** trôi quanh Nhà Thờ Chìm: dập đủ bốn đèn, giữ thuyền tới lúc quan tài mở thì có thưởng.
- Mỗi trận đầm có một kiểu, báo một câu lúc đầu trận: **Đêm Đưa Tang** (chắc có Thuyền Tang), **Mùa Đỉa** (nhiều đỉa hơn, Đốm Sáng nhiều hơn), **Nước Trong** (ít mù, quái dưới đáy đông hơn).

## Ba món chỉ có ở Map 3

| Món | Tác dụng | Bù lại | Ra ở đâu |
|---|---|---|---|
| Búa Xích | Đánh vòng qua khiên, mai cua, cửa cống | Vung lâu, chỉ trúng ít con, đánh con không khiên thì hơi kém món khác | Rương đáy đầm, boss nhỏ, trại lớn, boss đêm |
| Lọ Giải Độc | Hết độc ngay, 25 giây không ngấm lại | Chỉ mang được 3 lọ | Lái buôn, rương đáy đầm, thùng, quái rơi |
| Vỏ Ốc Chìm (bùa) | Đứng yên 3 giây thì hồi máu dần, tới 70% là dừng | Bình máu hồi ít hơn một chút | Rương đáy đầm, boss nhỏ, trại lớn, boss đêm |

## Boss nhỏ

- **Mụ Lưới Chìm:** trúng lưới thì chân chậm. Đánh vào lưng làm gãy hai cần, hết cần thì hết quăng.
- **Cá Nuốt Chuông:** há mồm thì hút người lại, chạy ngang để thoát. Đánh vào sườn ba lần thì chuông kêu, cá choáng. Ba lượt như vậy thì chuông rơi ra.
- **Cặp Thợ Lặn:** hai người nối một ống thở. Đánh vỡ bễ sau lưng người nhẹ thì ống đứt: người nặng gục 4 giây rồi yếu đi, người nhẹ thì nhanh hơn. Hạ đủ hai mới có thưởng.
- Con nào chết cũng để lại **Hòm Chiến Lợi Phẩm** cạnh xác, tới mở thì được chọn món. Mỗi người một phần.
- **Khổng Lồ Phủ Rêu** và **Kẻ Cầm Đèn Tang** có hình mới, đòn như cũ.

## Lão Lái Đò Chìm

- **Dạng một:** quét sào, chọc sào, móc kéo người lại rồi quét.
- **Nửa máu:** gục 2 giây, thứ bên trong chui ra trong 2,5 giây. Lúc đó đánh không ăn.
- **Dạng hai:** cắm chi từng bên, quăng xác quét ngang, lao tới, bổ mồm. Bổ mồm xong nó cúi 1,5 giây, đó là lúc đánh.

## Nhờ sếp để ý

- Nước dâng 25 giây có kịp chạy lên không.
- Đòn nào thấy oan: chưa thấy báo trước mà đã trúng, hay hình chạm mà không mất máu.
- Lưới, đẩy lùi, hút có làm khó chịu quá không.
- Máu và sát thương của mọi con mới đều là **số tạm**, chỉ mới cân bằng mô phỏng.

## Bỏ bớt so với bản gợi ý

- Đồng đội chém lưới để cứu nhau, kéo lưới từ xa.
- Mụ Lưới mạnh yếu theo mực nước.
- Cặp Thợ Lặn quét ngang bằng ống thở.
- Mái nhà riêng cho Kẻ Thổi Phi Tiêu.
- Kẻ Giữ Cống chỉ xả một đợt sóng nhảy qua được, không đổi mực nước chung của map.
