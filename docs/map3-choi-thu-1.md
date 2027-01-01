# Map 3: sửa sau lần chơi thử 1 (31/12/2026)

Trên nhánh `map3-co-che`. Số dưới đây đo bằng mô phỏng, chưa phải người chơi thật.

## 1. Máu boss Map 3

Máu trong trận còn nhân theo đêm (đêm 1 ×1,6, đêm 2 ×1,47, đêm 3 ×1,27) và theo số người.

| Boss | Máu cũ, nhân 1/2/3 người | Máu mới |
|---|---|---|
| Kẻ Gác Chuông (đêm 1) | 2400, 1 / 2,2 / 4,2 | 1800, 1 / 1,95 / 3,2 |
| Cặp Chó Xích (đêm 1) | 2000, 1 / 2,65 / 4,9 | 1550, 1 / 2,2 / 3,5 |
| Lão Lái Đò Chìm (đêm 2) | 5000, 1 / 2,4 / 3,9 | 3500, 1 / 2,1 / 3,1 |
| Mẹ Đầm Lầy bản to (đêm 3) | 7600, 1,04 / 2,4 / 4,1 | 5300, 1,04 / 2,1 / 3,3 |
| Khổng Lồ Phủ Rêu | 2050 | 1450 |
| Mụ Lưới Chìm | 1650, 1 / 1,95 / 2,75 | 1200, 1 / 1,7 / 2,45 |
| Cá Nuốt Chuông | 1750 | 1200 |
| Thợ Lặn nặng / nhẹ | 1050 / 620 | 740 / 440 |
| Kẻ Cầm Đèn Tang | 900 | giữ, hạ trong 17 tới 29 giây |

Kẻ Gác Chuông, Cặp Chó Xích, Khổng Lồ giờ giảm ở mọi map, xem mục Map 1, Map 2 bên dưới. Lão Lái Đò ở trận ngắn nhân 1,25 thay vì 1,08 để trận ngắn không ngắn quá.

Giây để hạ, một / hai / ba người, né trúng 70%:

| Boss | Đủ đồ: cũ | Đủ đồ: mới | Đồ kém 40%: cũ | Đồ kém 40%: mới |
|---|---|---|---|---|
| Kẻ Gác Chuông | 78 / 92 / 105 | 57 / 60 / 60 | 128 / 151 / 190 | 98 / 102 / 102 |
| Cặp Chó Xích | 65 / 83 / 108 | 52 / 56 / 63 | 102 / 139 / 182 | 83 / 91 / 100 |
| Lão Lái Đò | 105 / 127 / 131 | 78 / 81 / 76 | 163 / 205 / 238 | 122 / 135 / 124 |
| Mẹ Đầm Lầy | 116 / 138 / 153 | 80 / 86 / 88 | 189 / 227 / 268 | 132 / 139 / 144 |

Boss nhỏ ngày 1, cấp 3, đồ bậc 1, né 50%:

| Boss | Cũ | Mới |
|---|---|---|
| Cá Nuốt Chuông | 57 / 60 / 42 | 36 / 32 / 27 |
| Khổng Lồ Phủ Rêu | 57 / 54 / 48 | 41 / 39 / 34 |
| Mụ Lưới Chìm | 43 / 54 / 44 | 32 / 30 / 25 |
| Cặp Thợ Lặn | 53 / 46 / 42 | 37 / 32 / 29 |

Đo lại: `luau tests/lib/do-mau.luau -a <con> <số đêm, hoặc nho> <số người> <nhân máu> <map>`.

### Map 1, Map 2 (đã sửa 01/01/2027)

Máu gộp chung một bảng cho cả ba map. Trận ngắn tăng hệ số máu riêng (`TranNganLogic.T.HP`) để boss vẫn 72 tới 85 giây.

| Boss | Cũ | Mới | Đồ kém 40%, giây: cũ | Mới |
|---|---|---|---|---|
| Kẻ Gác Chuông | 2400, 1 / 2,2 / 4,2 | như Map 3 | 128 / 151 / 190 | 98 / 102 / 102 |
| Cặp Chó Xích | 2000, 1 / 2,65 / 4,9 | như Map 3 | 102 / 139 / 182 | 83 / 91 / 100 |
| Cổ Thụ Tro | 5200, 1 / 2,45 / 3,95 | 3700, 1 / 2,1 / 3,2 | 141 / 196 / 222 | 102 / 121 / 123 |
| Quỷ Đá Gọi Bão | 5000, 1 / 2,15 / 3,45 | 3600, 1 / 1,95 / 2,9 | 168 / 206 / 208 | 125 / 135 / 118 |
| Nữ Hoàng Gương | 7400, 1 / 2,3 / 3,85 | 5300, 1 / 2 / 3,1 | 217 / 282 / 304 | 160 / 170 / 157 |
| Mẹ Đầm Lầy | 7600, 1 / 2,4 / 4,15 | 5400, 1 / 2,1 / 3,3 | 177 / 211 / 283 | 132 / 140 / 150 |
| Vua Sương | 6700, 1 / 2,6 / 4,5 | 4800, 1 / 2,2 / 3,5 | 189 / 246 / 291 | 138 / 161 / 157 |
| Lão Tướng | 7700, 1 / 2,25 / 3,65 | 5500, 1 / 1,95 / 2,95 | 180 / 232 / 264 | 126 / 139 / 141 |
| Chúa Nai Ba Bóng (Map 2) | 7700, 1 / 2,25 / 3,7 | 5500, 1 / 1,95 / 3 | 199 / 248 / 284 | 143 / 157 / 162 |

Boss nhỏ và boss ngoài map, chỉ giảm con đánh lâu (giây, cấp 3, đồ bậc 1). Nhân theo số người giữ nguyên.

| Boss | Máu: cũ → mới | Giây: cũ | Mới |
|---|---|---|---|
| Vị Vua Rỗng | 2400 → 1750 | 80 / 91 / 74 | 62 / 73 / 55 |
| Đại Tư Tế Tàn Lửa | 2900 → 2100 | 92 / 78 / 75 | 67 / 61 / 54 |
| Sói Đầu Đàn Ba Sẹo | 1500 → 1150 | 69 / 66 / 46 | 53 / 43 / 31 |
| Kỵ Sĩ Mất Ngựa | 1550 → 1150 | 73 / 68 / 46 | 59 / 42 / 32 |
| Cai Ngục Kéo Xích | 1750 → 1300 | 71 / 74 / 61 | 46 / 47 / 38 |
| Đồ Tể Hầm Rượu | 1600 → 1250 | 56 / 65 / 44 | 41 / 51 / 33 |
| Khổng Lồ Đá | 2050 → 1450 | 57 / 54 / 48 | 41 / 39 / 34 |
| Lợn Than (Map 2) | 1550 → 1150 | 75 / 57 / 54 | 46 / 42 / 34 |
| Bà Mối Tổ Quạ (Map 2) | 1650 → 1350 | 46 / 47 / 39 | 39 / 38 / 32 |

Vị Vua Rỗng và Đại Tư Tế Tàn Lửa còn quá khó với một người (thắng 34% và 25%, máu mới thì 62% và 56%). Đã giảm thêm sát thương, xem bảng dưới.

Sát thương hai con này (`MobConfig.KINDS`, số `dmg`), tỉ lệ thắng một người, cũ → mới, đo bằng `tests/lib/do-dmg.luau`:

| Boss | dmg | Cấp 3, đồ 1 | Cấp 4, đồ 2 | Nóc tháp (bậc 2): cấp 5, đồ 2 | Nóc tháp: cấp 8, đồ 3 |
|---|---|---|---|---|---|
| Vị Vua Rỗng | 1,95 → 1,75 | 70% → 81% | 86% → 91% | 66% → 70% | 92% → 95% |
| Đại Tư Tế Tàn Lửa | 2,2 → 1,75 | 56% → 82% | 76% → 91% | 54% → 79% | 88% → 95% |

### Sương Đặc, Vật Tế: giữ khó như cũ

Boss ít máu hơn thì hai chế độ này dễ đi, nên tăng sát thương và nhịp đòn, không tăng máu lại. Trận thường và trận ngắn không đổi theo.

- Sương Đặc bậc 1 tới 5: `bossDau` 1,08 / 1,16 / 1,24 / 1,32 / 1,4 thành 1,35 / 1,48 / 1,6 / 1,73 / 1,8 (`DoKhoLogic.luau` dòng 9 tới 13).
- Vật Tế: `dau` 1,08 thành 1,25; thêm `nghi` 0,5: nghỉ giữa hai đòn còn một nửa, hay đánh nối hơn. Giờ báo trước đòn không đổi (`CoQuanLogic.TE`).

Tỉ lệ thắng khi né 70%, trung bình 10 boss đêm:

| Chế độ | Một người: cũ → mới | Hai người | Ba người |
|---|---|---|---|
| Sương Đặc 1 | 96 → 99 | 99 → 99 | 100 → 100 |
| Sương Đặc 2 | 92 → 93 | 96 → 94 | 100 → 100 |
| Sương Đặc 3 | 83 → 83 | 90 → 90 | 96 → 99 |
| Sương Đặc 4 | 62 → 64 | 61 → 74 | 80 → 92 |
| Sương Đặc 5 | 41 → 43 | 40 → 58 | 53 → 79 |
| Vật Tế | 30 → 30 | 37 → 64 | 36 → 79 |

Đội hai, ba người ở Sương Đặc 4, 5 và Vật Tế vẫn dễ hơn cũ: hệ số không biết trận có mấy người, tăng nữa thì một người không qua nổi. Muốn khớp thì `Fight.luau` dòng 382 (code của bạn sếp) phải đưa số người vào `CoQuan.offered(cfg, n)`, Sương Đặc cũng vậy. Vật Tế một mình gặp Kẻ Gác Chuông khó hẳn: né 70% thắng 5% (cũ 12%), né 80% thắng 43% (cũ 83%).

Đòn nặng nhất: Sương Đặc 5 mất khoảng 48% máu, Vật Tế 33%, chồng cả hai khoảng 60%.

Đo lại: `luau tests/lib/do-che-do.luau -a kho <số người> <bậc>` hoặc `-a te <số người>`.

## 2. Vùng trúng đòn Map 3

Đo bằng `chayMap3T`: xếp từng con vào đúng dáng lúc trúng rồi so chỗ vươn xa nhất với tầm trúng. Trước khi sửa, 12 đòn chém lệch từ 2 tới gần 10 stud, phần lớn là **hình chạm người mà không mất máu**. Giờ mọi đòn chém lệch không quá 1,5 stud.

| Con | Đòn | Hình vươn tới | Tầm cũ → mới |
|---|---|---|---|
| Nấm Đi Bộ | `NamVung` | 4,1 | 8,8 → 6,4 (trước đây chưa chạm đã trúng) |
| Kẻ Thổi Kèn | `KenGo` | 9,8 | 7,4 → 9,6, chỉ Map 3 |
| Kẻ Cầm Đèn Tang | `DenQuat` | 10,9 | 10 → 11, chỉ Map 3 |
| Mụ Lưới Chìm | `LuoiQuet` | 15,2 | 12 → 15 |
| Thợ Lặn nặng | `LanQuet` | 13 | 12 → 13,2 |
| Thợ Lặn nhẹ | `NheQuet` | 13,7 | 10 → 13,4 |
| Lão Lái Đò | `SaoQuet` | 23,2 | 15 → 22,8. Sào quét qua trên đầu người, đã hạ dáng xuống ngang thân |
| Lão Lái Đò | `SaoMoc` | 24,1 | giữ 24. Móc cũng ở trên đầu, đã hạ xuống |
| Lão Lái Đò | `ChiPhaiCam`, `ChiTraiCam` | 13,5 | 12 → 13,6 |
| Lão Lái Đò | `XacQuet` | 24,6 | 16 → 24,2 |
| Mẹ Đầm Lầy bản to | `DapBun` | 18,5 | 15 → 18 |
| Mẹ Đầm Lầy bản to | `QuatTay`, `VaNguoc` | 17,7 | 17 → 17,8 |

Đòn lao: mũi vũ khí đi trước thân khá xa mà chỉ tính trúng khi thân tới gần. Đã kéo mép trúng ra tới mũi và rút quãng lao lại, tổng tầm gần như cũ.

| Con | Đòn | Mép trúng trước thân | Quãng lao | Lấy đà |
|---|---|---|---|---|
| Mụ Lưới Chìm | `LuoiDam` | 4 → 13 | 13 → 6 | 0,7 → 0,8 giây |
| Thợ Lặn nhẹ | `NheDam` | 3,4 → 11,5 | 13 → 6 | 0,55 → 0,65 giây |
| Cá Nuốt Chuông | `CaLao` | 7 → 13 | 30 → 25 | giữ |
| Người Chết Đuối | `DuoiVo` | 2,8 → 4,8 | 12 → 10,5 | giữ |
| Đỉa Bùn | `DiaPhong` | 2,6 → 3,8 | 12 → 11 | giữ |

Vạch báo đòn lao dưới đất (`MobView`) trước đây chỉ dài bằng quãng lao, thiếu đoạn mũi vũ khí. Giờ dài đúng tới chỗ còn trúng, áp dụng cho quái cả ba map.

### Lệch do luật chung: nhờ bạn sếp xem, chưa sửa

| Chỗ | Chuyện gì | Cách thấy | Đề xuất |
|---|---|---|---|
| `server/Fight.luau` dòng 735, 736 | Giờ thì lùi theo độ trễ (0,1 tới 0,15 giây) nhưng **chỗ đứng lại lấy lúc này**. Người chạy vào ngay sau khi đòn đã qua vẫn trúng, người chạy ra trễ một chút lại thoát. Chạy 16 stud mỗi giây thì lệch 1,6 tới 2,4 stud | Bật trễ giả 100 mili giây, đứng ngoài tầm 1,5 stud, bước vào đúng lúc vũ khí vừa đi qua | Nhớ chỗ đứng của mỗi người trong 0,25 giây gần nhất, xét bằng chỗ đứng lúc `evalT` |
| `shared/CombatConfig.luau` dòng 51, 52 | `MAX_REWIND` 0,15 giây: mạng trễ hơn khoảng 90 mili giây thì né, đỡ đúng lúc trên máy mình vẫn bị tính muộn | Trễ giả 150 mili giây, đỡ chuẩn sẽ hụt đều | Nâng lên 0,2 rồi thử lại, chưa nên cao hơn |
| `shared/BossLogic.luau` dòng 832 | Đòn lao của boss đêm luôn trúng từ 5 stud sau tới 4 stud trước thân, không theo hình. Lão Lái Đò `SaoChoc` có mũi sào cách thân 23,7, `ThuLao` cách 15,9 | Đứng cách 15 stud thẳng trước mặt: sào xuyên qua người rồi thân tới mới mất máu | Cho đòn khai `front`, `tail` như `MobLogic`, không khai thì giữ 4 và 5 |
| `client/BossView.luau`, vạch của đòn `lane` | Vạch dài bằng `range`, vùng trúng dài hơn 4 stud | Đứng ngay ngoài đầu vạch, vẫn trúng | Vẽ dài `range + 4` |
| `shared/BossLogic.luau` dòng 794 | Đứng cách tâm boss dưới 1,5 stud thì trúng dù ở sau lưng | Chỉ gặp với boss thân nhỏ | Bỏ, hoặc để trong bán kính thân |
| `shared/MobConfig.luau` dòng 614 | Quái xoay theo người tới 0,18 giây trước lúc trúng, nên bước ngang sớm vẫn bị bám | Đi vòng quanh Lính Chèo Thuyền lúc nó vung | Thử 0,25 cho đòn chậm |

## 3. Bản đồ nhỏ

Cạnh bản đồ: màn 1920 × 1000 từ 100 lên 240, 1366 × 720 từ 100 lên 216, máy tính bảng từ 100 lên 213. Điện thoại 844 × 350 từ 84 × 84 lên 152 × 105. Màn 4 inch hết chỗ nên giữ 64. Không đè đồng hồ, máu boss, thông báo, nút đánh (đo ở 11 cỡ màn).

Thêm nút **Bản đồ nhỏ: BẬT / TẮT** trong bảng cài đặt (phím N). Tắt thì còn một ô bé để chạm mở bản đồ to, phím M vẫn dùng được.

## 4. Hòm boss để lại

Áp dụng cho cả ba map, vì chung một luật thưởng.

- Boss nhỏ, boss trên nóc, boss ngoài map, boss đêm 1 và 2: chết thì để lại một **Hòm Chiến Lợi Phẩm** cạnh xác. Tới mở mới được chọn món, thay cho bảng tự hiện như trước.
- Mỗi người mở được đúng một lần, phần của ai người nấy. Người ở xa lúc hạ boss vẫn tới mở được.
- Ai có mặt lúc hạ mà quên mở thì hết ngày (hoặc hết bình minh) phần đó tự vào túi. Không mất, không trùng.
- Đốm Sáng, đá mài, Vật Tế vẫn vào tay ngay lúc hạ.
- Map 3: hòm không nằm dưới nước, nước dâng ngập thì nổi lên bờ.
- Boss cuối và trận ngắn: hạ xong là hết trận nên không có hòm.

## 5. Nước

Trước đây nước không trực tiếp giết ai, nhưng có hai đường gián tiếp:

- Mất 15%, lặn lại 30%, chừa đúng 1 máu, nên quái chạm một cái là chết.
- Chọn bờ gần nhất mà không xét sương, có thể đẩy người ra ngoài vòng sáng.

Giờ mất 8%, rơi lại trong 30 giây thì 12%, và **không bao giờ kéo máu xuống dưới 30%**. Bờ được chọn luôn nằm trong vòng sáng, vừa lên bờ thì 1,5 giây không ai đánh trúng.

Lọt khỏi đáy map thì được đưa về, không mất máu.

## 6. Chỉ còn một hồ sâu

Đã gộp đất mới của phiên địa hình (`map3-mot-ho`, 806c81a). Chỉ Lòng Phố Chìm còn sâu. Các hồ nhỏ, kênh, Rãnh Sâu (nay là Lạch Đông), Cửa Xả đều là nước nông 1,5 stud: đi, đánh, gục, cứu nhau bình thường, không bị cuốn, không mất máu.

- Kẻ Cầm Đèn Tang và 10 trại từ đáy hồ lên cạn, **đánh được từ đầu ngày 1**. Dưới đáy còn Cá Nuốt Chuông, Cặp Thợ Lặn và 6 trại. Người chơi có thêm chỗ kiếm Đốm Sáng ngày 1 nên có thể lên cấp nhanh hơn, cần để ý lúc chơi thử.
- **Nước Trong** chỉ thêm quái cho 6 trại dưới đáy (trước là 16). **Mùa Đỉa** tính cả trại cạnh nước nông.
- Bản đồ tô nước nông và bãi gò màu riêng.
- Rương Vó cất cá để ở (1120, -640), không theo chỗ mới (1133,7, -636,9): chỗ đó sát tay quay vó, trùng phím bấm. Sinh lại mốc thì giữ số này.
- Bài thử quét cả map theo ô 30 stud: ngoài hồ Phố Chìm không còn chỗ nào bị cuốn.
