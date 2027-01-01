# Map 1 "Thành Chuông Câm", bản mới (phong cách mẫu D)

Đã dựng: địa hình cả map 3.600, khu cổng chính, đầu phố, bốn cầu thang lên nền tháp, tháp chuông gãy (vào trong và leo lên nóc được), gian thờ, xác tháp đổ, toàn bộ phố trong thành, trọn vòng tường thành (cổng phụ tây bắc, chỗ tường vỡ phía đông, sáu thang lên mặt tường, ba nỏ lớn), sân tập và lò rèn, nghĩa địa và nhà nguyện, đủ sáu sân boss, và toàn bộ ngoài thành: năm khu lớn, cầu dẫn nước, bốn cầu qua nước, trại lính, nhà nguyện, trụ chuông, lái buôn, cối xay, 29 chỗ ghé, cây đá lấp khoảng trống. Rương không dựng, chỉ chừa chỗ.

Dựng trong Roblox Studio (cần Studio mở file có tên cửa sổ là XemMap1, MCP bật):

    rojo build tools/map1/xem.project.json -o XemMap1.rbxlx
    node tools/map1/kiem-bo-cuc.mjs
    node tools/map1/dung.mjs XemMap1 troi,dat,dat2,cong,pho-cong,thap-xa,thap,bac-nen,pho,tuong,cau-thap,san-tap,nghia-dia,san-boss,san-nam
    node tools/map1/dung.mjs XemMap1 ngoai-khu,cau,cho-nho,cay-da,trum,giap,choi,thoi-tiet,xa-gan
    node tools/map1/dung.mjs XemMap1 co-quan,phong-an,co-quan-hinh,chuong-lon

Xuất map để ghép vào game (`xuat.mjs`, `dem.luau`, `map1.project.json`): xem `docs/ban-giao-map1.md`.

Phố: `node tools/map1/xep-pho.mjs` xếp nhà, đèn, đồ vật ra `pho-cho.json` (đừng sửa tay), rồi `pho.luau` dựng theo. Kiểm sau khi dựng: `node tools/map1/dung.mjs XemMap1 kiem-pho`.
Quét lớn sau mỗi lần sửa map: `kiem-chat` (6 giây, chỉ đọc: đường, mốc, chỗ đánh, phòng ẩn, viền, hố kẹt) rồi `node tools/map1/chay-thu.mjs XemMap1` (90 giây, tự bấm và dừng Play: người máy đi mọi đường hai chiều, thang tháp, tường giả). Sửa chính bài kiểm thì chạy `thu-kiem-chat`, nó cài sáu lỗi tạm và phải bắt đủ sáu.

Kiểm vật lơ lửng, vật đi xuyên được, khối chặn cắn nhau: `kiem-vat` (thêm tên phần mới vào `PHAN`; cụm nến đi xuyên được là cố ý, tường gối vào tường ở đầu nối là bình thường). Xem khuôn nào nặng: `kiem-nang`.
`tuong` dựng cả khúc 6 của đoạn tường 11, `cong` chừa chỗ đó cho thang. Khuôn dùng lại nhiều nên gộp với `k=4`: bớt khoảng một phần ba tam giác.
`san-nam` dựng năm sân boss đêm 1 tới 5 bằng khuôn của `san-boss`: 1 đấu trường xích, 2 vòng tượng hiệp sĩ, 3 sân tu viện, 4 xưởng đúc chuông, 5 sân ngai vàng. Lòng sân bán kính 140 trống trên 99%; `CUC(góc, bán kính)` đặt đồ quanh tâm, `CUCD` đặt theo mặt đất thật (dùng cho đồ ngoài bán kính 152).
Ngoài thành: khuôn nằm ở `khuon-ngoai` và `khuon-ngoai2` (không chạy một mình, phần khác nạp bằng `--@nap tệp`). `AN` đặt đồ có tránh đường, chỗ rương, chỗ boss, nước, dốc; vướng thì xê dịch, hết cách thì bỏ và in ra. Phải chạy đúng thứ tự `ngoai-khu,cau,cho-nho,cay-da`, vì phần sau tránh phần trước. Kiểm đường thông, chỗ đánh rộng, khoảng trống: `kiem-duong`. Ước lượng nặng từng vùng, không cần màn hình: `kiem-nang-vung`.
`cau-thap` là lối gỗ ôm lưng chín tháp góc, nhờ đó đi được trọn mặt tường (trừ hai chỗ tường vỡ, phải leo thang).
Trong một phần, dòng `--@chep tệp | từ | tới` chép mã của phần khác, `--@json tệp | tên` nạp bảng số.

Map tải theo khoảng cách và bỏ phần ngoài tầm 400 (`StreamOutBehavior`, đặt trong `troi`). Game thật cũng phải bật như vậy, không thì càng chạy càng nặng. `thap-xa` luôn hiện để nhìn thấy tháp từ xa.

`dat` xóa sạch Terrain trước khi dựng, nên luôn chạy trước các phần khác. Các phần `trum`, `giap`, `choi` chỉ để đi thử, không phải code của game.

Hình trang trí không va chạm. Va chạm nằm ở khối riêng trong các thư mục `Loi`, `VaCham`, `Chan`: đừng xóa.
Chế độ chơi làm chỗ kín tối hơn nhiều so với lúc dựng, nên phải xem ánh sáng khi đang chơi.

## Làm nhẹ khi nhìn xa

`xa-gan` đặt LocalScript `XaGan` vào StarterPlayerScripts. Chạy sau `pho`, `thap`, `thap-xa`; dựng lại một trong ba phần đó thì chạy lại `xa-gan`. Ghép vào game thì chép script này theo, thiếu nó map vẫn đúng hình nhưng nặng như cũ.

`co-quan` đặt mốc cơ quan (bản gốc ở nhánh `co-quan`), `co-quan-hinh` thay mốc bằng Model thật: cửa then, song sắt, cần gạt, tấm bẫy, khối lỗ tên, tường nứt, đèn trụ. Luôn chạy `co-quan,phong-an,co-quan-hinh`, đúng thứ tự, sau cùng. Chạy riêng `co-quan` thì hình thật mất, còn mốc. Khối `Khung` tàng hình trong mỗi Model giữ hộp bao đúng bằng mốc, đừng xóa. Trong place xem thử không có luật game nên cửa đi xuyên được.

`chuong-lon` dựng chuông lớn ở ngã ba tây bắc (-820, -770), nhóm riêng `Map1.ChuongLon`, chạy lại lúc nào cũng được. Quanh nó 45 stud phải trống. Quả chuông là Model con `Chuong`, pivot ở chỗ treo.

## Phòng ẩn

`phong-an` dựng chỗ giấu rương, không chỗ nào nằm trên đường bắt buộc. Ảnh: `docs/anh-map1/59-phong-an.jpg`.

| Chỗ | Cách vào | Rương |
|---|---|---|
| Buồng kéo chuông, gầm cầu thang tháp chuông | tường giả `TuongGia_BuongChuong` | bậc 3, `quy` |
| Hầm mộ sau nhà nguyện nghĩa địa | tường nứt `TuongNut_HamMo` cạnh bàn thờ | bậc 2, `quy` |
| Lòng chóp tháp đổ | khe ở đáy chóp, có quái canh | bậc 2, `go` |
| Kho vũ khí trong tháp góc cạnh sân tập | tường giả `TuongGia_KhoVuKhi` | bậc 3, `quy` |
| Ba ngõ kín trong phố | tường nứt `TuongNut_NgoKin1..3` hoặc tường nứt cũ ở đầu kia | bậc 1, 1, 2, `go` |

- Dấu hiệu của tường buồng kéo chuông: ba vệt đá miết hình cung trên sàn trước tường và hai mẩu sáng mờ ở khe bên phải. Cố ý nhẹ, đừng làm sáng thêm.
- Thẻ cho code: `PhongAn_TuongGia` (Model, khối `Chan` là PrimaryPart chặn thật, xóa Model là mở), `PhongAn_Ruong` (mốc 4×3×3, thuộc tính `Bac`, `Kieu`, mặt trước là -Z), `PhongAn_Quai` (`Bac`). Tường nứt mới dùng chung thẻ `CoQuan_TuongNut`.
- Map chỉ có mốc; mở rương, phá tường, thả quái là việc của code game.
- Kho cần tháp góc số 4 rỗng ruột (`tuong`: `THAPKHO`, `CHANKHO`, `TUONGCAT`), hầm mộ cần lỗ ở vách nhà nguyện (`nghia-dia`), lòng chóp cần chóp rỗng (`thap`).
- `xa-gan` tách `XacThap` ra khỏi `Thap` để tính tầm ẩn riêng. Dựng lại `thap` mà quên `xa-gan` thì có hai xác tháp chồng nhau.

**Lính** (`art/Map1_Quai.rbxm`: `LinhDaoNgu`, `XaThu`, `HiepSiSat`; `LinhCanh` nằm ở `art/CoQuan.rbxm`), làm lại theo thứ tự:

    LUU=1 node tools/map1/dung.mjs XemMap1 linh
    node tools/tach-quai.mjs XemMap1.rbxlx Map1_Quai art/Map1_Quai.rbxm
    node tools/tach-quai.mjs XemMap1.rbxlx LinhCanh tmp/tach/LinhCanh.rbxm

`linh` dựng vào ServerStorage, `xem-linh` bày ra `workspace.XemLinh` cạnh hiệp sĩ (xóa trước khi lưu). Muốn sinh lại `art/CoQuan.rbxm` thì xóa file cũ trước. Nhánh `co-quan` đã nối cả hai file.

**Boss** (`art/Map1_Trum.rbxm`: `KeGacChuong`, `VuaGiaSat`, `KySiGiao`; ảnh `docs/anh-map1/58-boss-dot-2.jpg`), làm lại:

    LUU=1 node tools/map1/dung.mjs XemMap1 trum-khop
    node tools/tach-quai.mjs XemMap1.rbxlx Map1_Trum art/Map1_Trum.rbxm

`xem-trum` ráp khớp như game rồi bày ra `workspace.XemLinh`: `Map1:SetAttribute("XemTrum", "hang" | "san" | "don")`; `don` bày bốn dáng của con `XemTrumCon` (giơ, bổ, quét, ngã). Xóa `XemLinh` trước khi lưu.
- Kẻ Gác Chuông lật trái phải so với hình đứng yên `Map1.TrumLai`, vì code cầm vũ khí ở tay phải; cán lưỡi hái ngắn hơn, quả tạ treo ngắn. Cao 17,5 (tính cả vương miện), gấp khoảng 1,4 lần bản cũ. `trum` vẫn là hình trưng bày, không dùng cho game.
- Vua và Kỵ Sĩ giữ đúng từng điểm xoay của `art/QuaiMoi.rbxm`.
- Đã nối vào game ở nhánh `co-quan`.

**Lính và boss nhỏ đợt ba** (`art/Map1_Quai2.rbxm`, `art/Map1_CapCho.rbxm`; ảnh `docs/anh-map1/62-linh-dot-3.jpg`), làm lại:

    LUU=1 node tools/map1/dung.mjs XemMap1 linh-2
    node tools/tach-quai.mjs XemMap1.rbxlx Map1_Quai2 tmp/Map1_Quai2_bay-con.rbxm     # ĐỪNG xuất đè art/Map1_Quai2.rbxm: file đó còn bốn con vẽ ở place khác, cách gộp ở docs/map1-quai-boss.md (nhánh map1-ban-cuoi)
    node tools/tach-quai.mjs XemMap1.rbxlx CapChoXich art/Map1_CapCho.rbxm

| Con | Tam giác | Khối |
|---|---|---|
| `VeBinhLe` | 9.388 | 26 |
| `KeNemVac` | 10.880 | 30 |
| `ChoTro` | 7.832 | 22 |
| `CanhMoBua` (Kẻ Nện Huyệt) | 8.552 | 29 |
| `CanhMoKiem` (Kẻ Gác Quan Tài) | 9.326 | 26 |
| `CanhMoDen` (Kẻ Cầm Đèn Tang) | 8.738 | 27 |
| `QuaChanSat` (Quạ Chân Sắt) | 10.092 | 22 |
| `CapChoXich` (một con, code nhân đôi) | 10.536 | 24 |

- Bảy con có sẵn trong code giữ tên, bộ phận và điểm xoay `Khop` của file cũ (`Quai`, `QuaiMoi`, `SuKien`, `CapChoXich`). File mới phải đứng trước file cũ thì game mới lấy hình mới.
- `QuaChanSat` đã có code ở nhánh `co-quan`, chỗ đặt ghi trong `docs/ban-giao-map1.md`. Khớp: `Than, Dau, CanhTrai, CanhPhai, CanhTraiNgoai, CanhPhaiNgoai, ChanTrai, ChanPhai, Duoi`. Cha: đầu, đuôi, hai cánh theo `Than`; đốt cánh ngoài theo đốt trong. Cánh vẽ dang ngang; góc gập khi đậu và góc bổ nhào nằm trong bảng `DANG` của `xem-linh-2`.
- Lính Khiên Tháp trong kế hoạch chính là `HiepSiSat` ở `art/Map1_Quai.rbxm`, không cần vẽ thêm.
- Đã nối vào game ở nhánh `co-quan`.

**Trùm cuối** (`art/LaoTuong.rbxm`: Model `LaoTuong`; ảnh `docs/anh-map1/60-lao-tuong.jpg`), làm lại:

    LUU=1 node tools/map1/dung.mjs XemMap1 trum-cuoi
    node tools/tach-quai.mjs XemMap1.rbxlx LaoTuong art/LaoTuong.rbxm

Lão Tướng Ba Binh Khí: người cao 10,3, tính cả mào khoảng 11,4 stud, 22.572 tam giác tính mọi bộ phận. Thân, đầu, tay, chân luôn hiện; bộ phận còn lại hiện theo pha:

| Pha | Hiện | Ẩn |
|---|---|---|
| 1 gươm | `Guom`, `GiaoLung` (giáo đeo lưng), `Choang` | `Giao`, `GangTrai`, `GangPhai` |
| 2 giáo | `Giao`, `Choang` | `Guom`, `GiaoLung`, hai găng |
| 3 tay không | `GangTrai`, `GangPhai` (găng cháy than) | `Guom`, `Giao`, `GiaoLung`, `Choang` |

- Cha của khớp: `Choang`, `GiaoLung` theo `Than`; `Guom`, `Giao`, `GangPhai` theo `TayPhai`; `GangTrai` theo `TayTrai`.
- `xem-trum-cuoi` bày ra `workspace.XemLinh` (`XemTrum` = "hang" | "don" | "san"). Bảng `DANG` trong đó có chín dáng đề xuất, chép được sang `Poses.luau`.
- Đã có code ở nhánh `co-quan`, chưa cho vào `NightConfig` (số còn tạm).

`node tools/tao-co-quan.mjs` sinh `art/CoQuan.rbxm` (`LinhCanh` cầm tù và, `SuongCua`) và thêm `Du_sanh`, `Du_keo`, `Du_dau` vào `art/DoVat9.rbxm`. `CoQuan.rbxm` đã nối ở nhánh `co-quan`.
- Nhà trong phố: mỗi nhà là một Model `Nha` có `Gan` (đủ chi tiết) và `Xa` (chỉ mảng lớn, khung gỗ, cửa sổ; mặc định trong suốt). Quá 200 stud thì đổi bản.
- Tháp chuông: quá 450 stud thì mờ dần rồi ẩn, còn `ThapXa` và các tấm lấp ô cửa.
- Đồ có đường chéo dưới 8 stud: ẩn khi quá 230 stud.
- `workspace:SetAttribute("XaGan", false)` tắt hết để so sánh.
- Bảng giữ độ trong gốc phải là bảng thường. Dùng bảng yếu thì bị dọn mất, nhà ẩn rồi không hiện lại.

Đo cùng chỗ đứng, có mưa, tắt rồi bật (nghìn tam giác/lượt vẽ, đều khoảng 60 khung/giây trên máy này):

| Góc | Trước | Sau |
|---|---|---|
| Sân tập nhìn vào thành | 986/1.050 | 589/789 |
| Cổng phụ nhìn vào thành | 1.085/1.037 | 666/794 |
| Tường vỡ nhìn vào thành | 1.048/890 | 699/714 |
| Mặt tường 5 | 760/783 | 478/637 |
| Thang 11 nhìn vào | 796/845 | 498/647 |
| Quảng trường | 881/823 | 499/640 |
| Nóc tháp nhìn nam | 816/824 | 604/768 |
| Gian thờ | 738/744 | 551/698 |
| Đầu bậc nam | 655/616 | 558/610 |
| Nghĩa địa | 507/499 | 481/485 |
| Sân tập nhìn ra | 377/487 | 369/461 |

Tam giác đạt mức 720 nghìn ở mọi góc. Lượt vẽ còn vượt mức 585 ở chín góc: riêng mặt đất đã 360–394 lượt ở ba góc đo tách, do Roblox tự chia, làm nhẹ nhà không giảm được phần này.
Đo thì phải khóa máy quay từng khung hình: Studio tự trả máy quay về sau mỗi lệnh.

### Máy nhẹ (điện thoại, máy tính bảng)

`XaGan` tự nhận máy cảm ứng và cắt thêm; máy tính giữ nguyên như cũ. Thử trên máy tính: `workspace:SetAttribute("XaGanNhe", true)` trước khi vào chơi. Ảnh trước, sau: `docs/anh-map1/63-may-nhe-truoc-sau.jpg`.

- Nhà đổi sang bản xa ở 140 stud (máy tính 200). Đồ dưới 8 stud ẩn ở 145 (máy tính 230), đồ dưới 14 stud ẩn ở 185.
- Đồ dưới 40 stud ngoài nhà thôi đổ bóng khi cách quá 70. Đồ trong buồng kín của phòng ẩn (thuộc tính `ChiNhe`) ẩn khi đứng xa. Dựng lại `phong-an` thì chạy lại `xa-gan`.

Giả lập Galaxy A06, 6 GB, đồ họa mức 6, có mưa, máy quay di chuyển (nghìn tam giác/lượt vẽ, đã tải nhiều nhất trong các lần đo):

| Góc | Trước | Sau |
|---|---|---|
| Sân tập nhìn vào thành | 582/625 | 471/578 |
| Cổng phụ nhìn vào thành | 597/670 | 515/606 (đứng yên) |
| Tường vỡ nhìn vào thành | 672/603 | 624/561 |
| Nóc tháp nhìn nam | 328/550 | 281/517 |

Mức muốn 720/585: cổng phụ còn vượt khoảng 4%, riêng mặt đất ở đó đã 268 lượt. Số đo thay đổi theo lượng map đã tải. Chưa đo trên điện thoại thật.

## Độ nặng đo khi chơi

Máy này giữ 60 khung/giây ở mọi góc. Trong thành: xem bảng trên.
Năm sân boss mới: 242–304 nghìn tam giác, 317–355 lượt vẽ khi đứng ở lối vào nhìn sang.
Ngoài thành, tính mọi vật trong bán kính tải 400 (chưa trừ phần khuất): nặng nhất khoảng 400 nghìn tam giác, thường khoảng 170 nghìn.
Đo thật khi chơi ở 12 góc ngoài thành, có thời tiết: 60 khung/giây, 108–527 nghìn tam giác, 89–452 lượt vẽ. Nặng nhất là Đường Nam nhìn vào thành, rồi tới lối vào sân boss 6. Chỉ đo trên máy này, chưa thử điện thoại thật.
Chưa thử trên điện thoại thật. Nếu cần nhẹ hơn: giảm tầm đổi bản (thuộc tính `Xa`), hoặc giảm tầm tải.

## Thời tiết

`thoi-tiet` đặt một LocalScript tên `ThoiTiet` vào StarterPlayerScripts: mưa phùn, tro bay theo gió, chớp ở xa (28–70 giây một lần). Chạy riêng trên máy từng người, máy cảm ứng còn nửa số hạt. Tiếng mưa kêu suốt, vào chỗ có mái thì nhỏ và đục đi; sấm nổ sau chớp 1,6–3,6 giây. Tiếng lấy của Pro Sound Effects trên Creator Store (mưa 9112857054; sấm 9120021541, 9113169432), tự vào SoundGroup `Tieng` của game nếu có. Ghép vào game thì chép script này theo.

- Lúc chơi: `workspace:SetAttribute("Mua", 0..1)` chỉnh độ nặng mưa (0 là tạnh, bỏ trống thì tự lúc nặng lúc nhẹ), `SetAttribute("Chop", false)` tắt chớp.
- Script này tự đổi `workspace.GlobalWind`. Phần khác muốn chỉnh gió thì bỏ dòng đó.
- Chỗ có mái: dò tia lên trời; mái không có hộp chặn (nhà nguyện, tháp Cầu Thu Phí) thì ghi tay vào bảng `MAI`. Dời hay thêm nhà nguyện thì sửa bảng này.

**Hai lính mới** (`art/Map1_Quai3.rbxm`: `LinhKhienThap`, `KeThoiKen`; ảnh `docs/anh-map1/66-linh-khien-thap-ke-thoi-ken.jpg`), làm lại:

    D:/tools/rojo/rojo.exe build tools/map3/quai-xem.project.json -o XemLinhMoi.rbxlx     # mở bằng Studio
    LUU=1 node tools/map1/dung.mjs XemLinhMoi giap,linh,linh-moi,xem-linh-moi
    node tools/tach-quai.mjs XemLinhMoi.rbxlx Map1_Quai3 art/Map1_Quai3.rbxm

- Dáng đề nghị ở `linh-moi-dang.luau`: `Dung`, `Dam`, `Huc` cho lính khiên; `Dung`, `Thoi` cho kẻ thổi kèn. Khiên gắn vào `TayTrai`, chỉ đứng thẳng khi tay trái ở góc 46 độ như dáng `Dung`.
- Khác `HiepSiSat` (khiên bên hông) và `LinhCanh` (tù và nhỏ, trùm mũ đỏ). Hai con cũ giữ nguyên.
- Chưa có trong `default.project.json` và `MobPoses`.
