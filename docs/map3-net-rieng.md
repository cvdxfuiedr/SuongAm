# Map 3 "Đầm Chuông Chìm": nét riêng

Ngày 2026-12-31. Nối tiếp [map3-y-tuong.md](map3-y-tuong.md) đã duyệt. **Hình, mốc, thời tiết, tiếng đã dựng trong map; luật chơi chưa có code.** Số trong bảng là số tạm, chơi thử rồi mới chốt.

![Sáu cơ quan](anh-map3/20-co-quan.jpg)
![Thuyền Tang và nước đang chảy](anh-map3/21-thuyen-tang-nuoc-chay.jpg)

## 1. Bảy cơ quan
Thẻ gắn trên Model, `WorldPivot` là gốc đặt món. Khối tàng hình: `Vung` là tầm tác dụng, `Chan` là chỗ chặn người. Khối con tên `Can` là chỗ bấm.

| Thẻ | Số | Khối con, thuộc tính | Luật đề nghị |
|---|---|---|---|
| `Map3_BeCong` | 3 | `Nuoc` tụt xuống `Rut` stud, rồi `Cua` kéo lên `MoLen` stud. `Voi`: hai miệng ống xả. `Ruong` có `Bac`, `Kieu`. Tên chỗ: `Cho` | Quay `Can` giữ 2 giây, nước xả 4 giây, cửa mở. Dùng một lần, mở suốt trận |
| `Map3_SanBanhXe` | 3 | `San` lên thẳng `Len` stud, `Banh` lăn quanh trục X của pivot, `Day` | Như `Map2_SanKeoDay`: gọi được từ dưới và trên, hết người 8 giây thì tự xuống |
| `Map3_BeKeoDay` | 4 | `Be` chạy từ `BenA` tới `BenB` (tâm bè), dài `Dai`. `GoiA`, `GoiB`: chỗ bấm gọi bè | Đứng trên bè bấm thì chạy 14 stud/giây. **Chỉ chạy lúc nước cao** |
| `Map3_CauVanMuc` | 6 | Ba nhịp `Van1..3` sẫm màu, hở kẽ | Giẫm lên `SapSau` 0,7 giây thì nhịp đó rơi, 60 giây sau liền lại. Rung và kêu răng rắc để báo |
| `Map3_ChuongThuyen` | 8 | `Chuong` (có `Khung` để bắn trúng). `Linh` mang thẻ `CoQuan_BaoDong`, cùng `Id` | Lính thấy người thì đánh chuông. Bắn hay ném trúng `Chuong` thì chuông câm |
| `Map3_ThungNoi` | 12 | `Khung` để bắn trúng, `Bac` | Vỡ thì mỗi người trong 70 stud được một món dùng một lần, như `Map2_ToQuaTreo` |
| `Map3_LongChuong` | 1 | `Long` lên thẳng `Len` stud, `Day` là xích kéo. `CanDuoi`, `CanTren`: chỗ bấm | Lúc đầu lồng nằm dưới đáy. Giữ `CanDuoi` `GiuGiay` 3 giây thì mở, chạy suốt trận, gọi được từ hai đầu |

**Lồng Chuông:** đáy (28, -29,3, 108) trong Phố Chìm, lên bờ khô (50, 7,1, 130). Không nối tới Bến Phà vì quá xa; đây là chỗ khô gần nhất, cách 31 stud, đi bộ thì vòng 192. Sân boss gần nhất cách hơn 1.000 stud. Lúc nước cao lồng ngập, nên `CanTren` phải kéo được lồng lên.

![Lồng Chuông và Bể Cống ở chỗ mới](anh-map3/22-long-chuong-be-cong.jpg)

Bể Cống ở Nhà Máy Nước, Đập Vỡ, Đê Lớn (hai bể ở Nhà Máy Nước và Đê Lớn đã dời khỏi đường chính, sang (715, -171) và (-119, -802)). Bốn bè và sáu cầu mục đều là đường tắt: từ 31/12 đều nằm trên hồ Phố Chìm (dò bằng `do-bang-ho`). Đường chính không cần món nào trong bảng.

**Theo mực nước.** Món mang thẻ `Map3_TheoNuoc` (bè, thùng nổi) phải lên xuống cùng nước: cao = mực nước + `Noi`, chạm đáy thì nằm lại. Làm ở server vì có người đứng trên bè và bắn thùng. Chưa có code này thì lúc nước rút chúng treo giữa trời.

## 2. Sự kiện: Thuyền Tang Không Người
`Map3_ThuyenTang` trôi vòng quanh Nhà Thờ Chìm theo `Map3_LoTrinhTang`: 17 mốc tên `1` tới `17`, nối vòng. Mốc có `Dung` là bến, thuyền đỗ chừng ấy giây: Bến Phố Chìm và Bến Bờ Đông.

1. Thuyền hiện ra lúc nước cao, đèn xanh, chạy `TocDo` stud/giây. Đáy thuyền cao bằng mực nước + `Noi`.
2. Nhảy lên từ bến, dập bốn đèn `Den1` tới `Den4` (mỗi đèn có `Vung`; tắt khối `Lua` và đèn trong đó).
3. Dập đủ thì giữ thuyền `GiuGiay` 45 giây: còn người trong `Vung` thì đồng hồ chạy, quái đáy đầm leo lên.
4. Xong thì `Nap` trượt ra, trong `Hom` là đồ hiếm.
5. **Nước sắp rút thì thuyền tan vào mù**, ẩn hẳn tới lúc nước cao. Không được để thuyền lơ lửng.

## 3. Nước đang dâng, đang rút
`NuocDep` tự nhìn độ cao `MatNuoc1`, server không phải báo gì thêm. Lúc nước chạy: vân sóng trôi nhanh, bọt trào đúng chỗ nước chạm bờ, tường, chân cọc; lá sen đi theo mặt nước. Tốc độ nước ghi ở `workspace.NuocChay` (stud/giây, âm là đang rút, chỉ có ở máy người chơi). Tắt bọt: `workspace.NuocTrao = false`.

## 4. Trời và tiếng
Hai LocalScript trong StarterPlayerScripts, máy cảm ứng còn nửa số hạt.

| Script | Có gì | Chỉnh |
|---|---|---|
| `ThoiTiet` | Mưa phùn (có mái thì tạnh), mù sát mặt nước. Nước rút thì mưa còn một phần tư, nắng ấm xiên yếu | `workspace.Mua` 0 tới 1, bỏ trống thì tự theo nước; `MuNuoc = false` tắt mù |
| `TiengMap` | Gió, sóng vỗ khi gần nước, ếch, nước nhỏ giọt trong hầm, gỗ rền, nước ào lúc đang chảy | `workspace.TiengMap = false` tắt |

Không script nào đụng Atmosphere, vì `FogView` giữ nó. Tiếng của Pro Sound Effects trên Creator Store, tự vào nhóm âm lượng `Tieng`.

## 5. Ba món đồ (chưa làm)
Búa Xích (qua khiên), Lọ Giải Độc, bùa Vỏ Ốc Chìm. Cần cả luật lẫn hình.

## 6. Quét lớn phần hình, 31/12/2026

**Sau khi còn một hồ (31/12, tối):** người máy 459 đoạn nước cao, 73 đoạn nước rút, mỗi đoạn hai chiều, không kẹt; `kiem-cao` 1564/1564, `kiem-rut` 1849/1849, `kiem-co-quan` 586/586, `kiem-ham` 48/48, sáu hầm 6/6, `quet-vien` 60/60, `kiem-ho` (đúng một vũng sâu) 2/2. `quet-bay` báo 16 chỗ XEM vì nó nhìn từ trên xuống, cầu và bè che đáy hồ; `kiem-rut` dò từng tầng thì không có hố kẹt. **Chưa nhìn bằng mắt và chưa đo nặng** vì máy khóa màn hình. Bảng dưới là số của bản năm hồ.

| Mục | Bài | Kết quả |
|---|---|---|
| Đi lại | Người máy chạy mọi đường, hai chiều, hai mực nước | 589 đoạn mỗi chiều, không kẹt |
| | `kiem-cao`, `kiem-rut` | 1386/1386, 2057/2057 |
| | Sáu hầm: húc tường, rồi phá tường vào lấy rương | 6/6 |
| | `quet-bay`, `quet-vien`, 48 người máy húc viền | Không ai ra ngoài. Hốc núi (123, -1563) leo ra được |
| Vật thể | `kiem-co-quan` | 586/586. Bản phá 9 chỗ bị bắt đủ |
| Đánh nhau | `quet-vien`: máy quay ở 59 sân boss và trại | Không sân nào bị che quá mức |
| Nội dung | `xuat.mjs` đếm nhóm, thẻ, script | Đủ |
| Nước chạy | `thu-nuoc-chay.mjs` | 18/18 |
| Nặng, máy tính | 42 lần đo, hai mực nước | Cao nhất 578 nghìn tam giác, 426 lượt vẽ |
| Nặng, trong game thật, 01/01/2027 | Sáu góc của `do-goc.json`, nước cao, mức Đẹp và Vừa, mức vẽ của Studio để tự động | Cao nhất 425 nghìn, 456 lượt vẽ. Bến Phà 314, Phố Chìm 420 |
| Nặng, bản mở tạm, 11 lần đo | Đặt `StreamOutBehavior` là `Opportunistic` như game | Cao nhất 569 nghìn, 411. Quên đặt thì máy giữ cả vật ở xa, số vọt lên 1.017 nghìn |
| Nặng, Galaxy A06 giả lập 6 GB, đồ họa 6 | 8 góc nặng nhất, hai mực nước | Cao nhất 494 nghìn, 324 |
| Nặng, Galaxy A06 giả lập 4 GB, đồ họa 1 | như trên | Cao nhất 346 nghìn, 160 |

Lỗi đã sửa: hai Bể Cống lấn đường chính (nặng); mái hiên đâm vào giếng Lồng Chuông (vừa).

Lỗi nhẹ còn để lại: vách núi sát viền leo lên được tới cao 128, nhìn ra chỉ thấy núi. Rãnh Sâu, Cửa Xả nay là lạch nông, tự đi lên được.

Chưa thử: hình mới cùng code game (có quái), điện thoại thật, nhiều người, người lạ chơi.

Xuất tệp cho game: `node tools/map3/xuat.mjs XemMap3.rbxlx` ra sáu tệp `art/Map3_{Dat,Canh,NuocDep,XaGan,ThoiTiet,TiengMap}.rbxm`.

Dựng lại: `node tools/map3/dung.mjs XemMap3 cay,ham,co-quan,nuoc,thoi-tiet,tieng`. Chạy lại `cay` thì phải chạy lại `ham` và `co-quan`.

## Ba kiểu trời theo trận

`ThoiTiet` đọc `workspace.DamKieu` do server đặt, đổi êm trong vài giây, chồng lên việc đổi trời theo nước. Bỏ trống thì như cũ.

| `DamKieu` | Trời |
|---|---|
| `tang` | Mù là là dày sát nước, gần như không mưa, mây kín, tối và lạnh nhất |
| `dia` | Mưa to, giọt nảy vòng trên mặt nước, sóng trôi nhanh, trời xanh xám |
| `trong` | Tạnh mưa, mây thưa, sáng nhất |

- `ThoiTiet` không đụng `Atmosphere`: FogView và NuocView giữ. Lúc chụp thử, độ mù xa được nhân 1,5 cho `tang`; muốn giống ảnh thì thêm `mu = 1.5` vào dòng `tang` của `DamKieu.luau`.
- `ThoiTiet` ghi `SongManh` (0 tới 1) vào workspace ở máy mình, `NuocDep` đọc để cho sóng nhanh hơn.
- Chụp và đo từng kiểu cùng góc: `node tools/map1/thu-troi.mjs XemMap3 DamKieu "-,tang,dia,trong" tmp/troi3 tools/map3/goc-troi.json`.

## Ba món riêng của map

`art/Map3_Do.rbxm` là một Folder có ba Model, sinh bằng `node tools/tao-do-map3.mjs --lam-lai`:

| Model | Món | Khối mốc |
|---|---|---|
| `BuaXich` | Vũ khí Búa Xích, 60 khối. Xích vẽ cứng, hơi võng; buông tay xuôi thì đầu búa vừa trên mặt đất | `Cam`, gắn tay như `VuKhi10` |
| `Du_giaidoc` | Lọ Giải Độc, 18 khối | `Goc` ở tâm, như các món `Du_` trong `DoVat9` |
| `Bua_vooc` | Bùa Vỏ Ốc Chìm, 29 khối | `Goc` ở tâm |

**Chưa nhìn được, chưa tính là đạt (31/12/2026, máy khóa màn hình):** ba kiểu trời trên điện thoại giả lập; ba món trong `Map3_Do` mới xem bằng ảnh vẽ ngoài Studio (`tmp/do-map3.png`), chưa thấy trong ánh sáng game và chưa thử động tác vung.

## Đồ riêng Map 1, Map 2 và script tải theo chỗ đứng (31/12/2026)

`art/VuKhiMap12.rbxm` là hình thật, **thay hẳn tệp tạm cùng tên ở `map3-co-che`** (gộp nhánh mà trùng tệp thì lấy bản này, bỏ `tools/tao-vu-khi-map12.mjs`). Làm lại: `node tools/tao-do-map12.mjs --lam-lai`, ảnh `tmp/do-map12.png`.

| Tên trong tệp | Món | Map |
|---|---|---|
| `KhienGuom` | Khiên Gươm | 1 |
| `Du_tuva` | Tù Và | 1 |
| `Bua_linhgia` | bùa Huy Hiệu Lính Già | 1 |
| `RiuDoi`, `RiuBay` | Rìu Đôi, chiếc rìu đang bay | 2 |
| `Du_phaotep` | Pháo Tép | 2 |
| `Bua_rangsoi` | bùa Răng Sói | 2 |

Code cần nối:
- `DoDungView.art()` đang chỉ tìm `Du_` trong `Map3_Do` và `DoVat9`: thêm `VuKhiMap12`.
- Cầm hai tay: `KhienGuom.Khien` và `RiuDoi.Riu2` là Model có khối `CamTrai`. Hàn `CamTrai` vào `LeftHand` với cùng `C0` như tay phải, các khối còn lại của Model đó hàn vào `CamTrai`. Chưa làm thì cả món theo tay phải, vẫn không chìm đất.
- `RiuBay` có tâm ở giữa cán; muốn rìu xoay khi bay thì trong `fly()` nhân thêm góc quay quanh trục X.

Khối trong `Map3` tải theo chỗ người đứng, có thể chưa tới hoặc bị dỡ khi đi xa. Đã sửa:
- `NuocDep`: không giữ sẵn `NuocTrangTri`, `BotCao`, `BotThap`, `NoiCao`; thiếu thì bỏ qua, tới thì theo đúng mực nước. Ẩn hiện bằng `LocalTransparencyModifier`, còn `Transparency` để cho `XaGan`. Bọt bờ lúc nước thấp trước đây không bao giờ hiện, nay hiện.
- `XaGan` Map 1: nhà bị dỡ rồi tải lại không còn bị kẹt ở trạng thái ẩn.
- `ThoiTiet` cả ba map: đợi `game.Loaded` rồi mới tìm mây.
- `TiengMap` và `XaGan` Map 2, Map 3 đã soi, không phải sửa.

Đưa script vào `art` không cần Studio: `node tools/xuat-script.mjs 3:nuoc --place XemMap3.rbxlx`.

**Chưa nhìn được:** sáu món mới xem bằng ảnh vẽ ngoài Studio. Bản sửa `NuocDep` đã thử bằng một máy khách (dỡ, đưa lại, đổi mực nước, đi qua ba chỗ), chưa chạy lại bài ba máy khách. `XaGan` Map 1 đã thử lúc chơi: dỡ một nhà lúc xa rồi tải lại lúc gần, hiện đủ.
