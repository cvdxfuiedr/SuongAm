# Cơ quan trong map, đồ dùng mới, bùa có luật riêng (đợt A)

Map nào cũng dùng được: người dựng map chỉ gắn **thẻ** (CollectionService) và **thuộc tính** lên mốc, không sửa code.
Luật: `src/shared/CoQuanLogic.luau`, `src/shared/BuaLuat.luau`, `src/shared/DoDungLogic.luau`. Server: `src/server/CoQuan.luau`. Hình động: `src/client/CoQuanView.luau`. Chữ: `src/shared/Chu/CoQuan.luau`.

## 1. Cách đặt vào map

- Mốc là **một Part** neo sẵn (`Anchored`). Cỡ của Part = cỡ cơ quan. Mặt trước của Part (hướng nhìn, -Z) = mặt trước cơ quan. Vào trận Part này tàng hình, code dựng hình tạm đúng chỗ đó.
- Có hình đẹp rồi thì gắn thẻ lên **Model** thay cho Part: game dùng chính hình đó. Riêng `BaoDong`, `SuongCua`, `Khu` chỉ nhận Part. Muốn chỗ nào nhúc nhích thì đặt tên con: `Can` (Model, tay gạt, xoay quanh pivot), `Lua` (Part, ngọn đèn).
- Đặt ở đâu trong `workspace` cũng được. Mốc nằm trong mẫu công trình (thư mục `Moc`) thì phải là Part, công trình xuất hiện mấy lần thì cơ quan có mấy bộ. Model thì để ngoài thư mục `Moc`.
- Nối hai thứ với nhau: bên được nối ghi `Id`, bên kia ghi `Noi = "id1, id2"`. `Id` chỉ cần khác nhau trong cùng một công trình.
- Đặt sai (nối tới Id không có, trùng Id, cần gạt không nối gì...) thì cửa sổ Output có dòng nhắc lúc vào ngày. Trận vẫn chạy.

| Thẻ | Là gì | Thuộc tính (đều không bắt buộc, trừ chỗ ghi rõ) |
|---|---|---|
| `CoQuan_CuaTat` | Cửa lối tắt. Mặt trước = phía bị khóa. Người ở mặt sau mở không mất gì, đứng phía trước thì tốn 1 chìa của đội. Mở rồi thì mở suốt trận | `KhongChia` = true: phía trước không mở được bằng chìa |
| `CoQuan_Cua` | Song sắt, cần gạt mới mở được | `Id` (bắt buộc), `MoSan` = true: lúc đầu đang mở |
| `CoQuan_CanGat` | Cần gạt: mở hoặc đóng cửa, bật hoặc tắt bẫy được nối | `Noi` (bắt buộc): Id của `Cua` hoặc `BanDap` |
| `CoQuan_BanDap` | Phiến đá giẫm lên thì lỗ tên bắn. Quái giẫm cũng bắn | `Noi` (bắt buộc): Id của `LoTen`. `Id`. `TreMs` báo trước, 500 tới 3000. `NghiMs` lên lại, mặc định 4000. `TatSan` = true: chờ cần gạt mới sống |
| `CoQuan_LoTen` | Khối đá bắn tên ra mặt trước. Đặt tâm cao khoảng 3 tới 4 stud | `Id` (bắt buộc), `SoTen` 1 tới 6 (mặc định 3), `Tam` 10 tới 160 (mặc định 90) |
| `CoQuan_TuongNut` | Tường chém vỡ: đòn nặng, kết liễu, kỹ năng 1 điểm, bom 2 điểm. Boss húc trúng thì vỡ ngay và boss lảo đảo | `DoBen` 1 tới 6 (mặc định 2) |
| `CoQuan_DenTru` | Đèn trụ. Thắp lên thì sáng suốt trận, viền sáng hiện quanh bẫy, tường nứt, kẻ báo động trong 70 stud | không có |
| `CoQuan_BaoDong` | Lính canh 1 máu. Thấy người liền 1,5 giây thì hú, lính quanh đó kéo tới. Mặt trước = hướng nó canh | `Tam` hú xa 30 tới 140 (mặc định 90), `Quai` tên loại lính, `Bac` 1 tới 3 |
| `CoQuan_SuongCua` | Màn sương che cổng sân boss lúc đang đánh. Mốc này chặn người thật, nên đặt vừa khít cổng. Tính các mốc trong 80 stud quanh sân; không có mốc nào thì sương phủ vừa khung `SongSat` của cổng, không chặn thêm | không có |
| `CoQuan_ChuongLon` | Chuông lớn, ai tới cũng rung được: giữ chuông 60 giây qua 3 đợt quái mạnh thì cả đội được thưởng (mục 13). Đáy mốc = mặt đất, nên cao 10 trở lên, rộng 8 trở lên | `Tam` bán kính vòng giữ, 18 tới 70 (mặc định 45). Gắn lên Model thì quả chuông là Model con tên `Chuong`, pivot ở chỗ treo |
| `CoQuan_BanTho` | Bàn thờ dâng Vật Tế (mục 13). **Không cần đặt**: code tự dựng cạnh sân boss mỗi trận | |
| `CoQuan_Khu` | Khối bao quanh một vùng: vào trong thì trời đổi màu, có tiếng riêng, chuyển trong 3 giây. Chỉ ở máy người chơi | `Mau` = `pho`, `thap`, `tro`, `ham`; hoặc tự pha `MauTroi` (Color3), `Suong` 0 tới 0,6. `Tieng` (mã âm thanh), `ToTieng` 0 tới 1, `Ten` |
| `PhongAn_TuongGia` | Tường giả. Đòn nào trúng cũng tan (đánh thường, tên bắn, bom), tan thì cả đội cùng thấy và mở suốt trận. Không có lời nhắc, đèn trụ cũng không soi ra | Model có PrimaryPart `Chan` thì lấy đúng khối đó làm chỗ chặn |
| `PhongAn_Ruong` | Rương phòng ẩn. Đáy mốc = sàn, mặt trước = mặt rương. Chỉ nhận Part | `Bac` 1 tới 3 (mặc định 1), `Kieu` = `go`, `quy`, `laudai`, `kho` (mặc định `go`) |
| `PhongAn_Quai` | Quái canh, có người tới gần thì hiện, hạ rồi thì thôi suốt trận. Chỉ nhận Part | `Bac` 1 tới 3, `Quai` tên loại (mặc định `HiepSiSat`) |

Gợi ý đặt:
- Cửa, tường nứt phải **lấp kín lỗ**, dày ít nhất 1 stud. Kho sau tường nứt chỉ để thưởng, đừng để đường bắt buộc đi qua.
- Bẫy tên đặt ở chỗ hay đánh nhau, để người chơi dụ quái vào. Đừng đặt ở chỗ hẹp không có đường né ngang.
- Kẻ báo động đặt chỗ cao hoặc đầu ngõ, có đường vòng ra sau lưng.

## 2. Luật giữ công bằng
- Bẫy nào cũng báo trước ít nhất 0,5 giây (ghi thấp hơn cũng bị kéo lên). Kẻ báo động có thanh vàng đầy dần trên đầu. Lăn né được tên. Trúng 1 mũi ngày 1 mất 45 máu.
- Cửa không sập khi có người hay quái đứng dưới. Không cơ quan nào đẩy người, nên `ChongHack` không phải sửa.
- Một người chơi vẫn dùng được hết.
- Server giữ trạng thái và kiểm mọi yêu cầu (khoảng cách, chìa, còn đóng hay không). Đã mở, đã vỡ, đã thắp, đã hạ thì nhớ suốt trận.

## 3. Đồ dùng mới
| Món | Tác dụng | Có ở |
|---|---|---|
| Mảnh Sành (tối đa 4) | Ném xa 28 stud, vỡ kêu. Quái đang rảnh trong 34 stud đi tới xem, kẻ báo động quay mặt sang | quái, thùng |
| Kẹo Lặng (2) | 20 giây: quái chỉ thấy từ 40% tầm nhìn, chỉ nghe trong 5 stud. Ra đòn, ném bom hay dao là hết | thùng, rương, lái buôn |
| Đầu Lâu Mồi (2) | 6 giây lính thường trong 40 stud bỏ người, vây lấy nó. Boss, đội trưởng, hiệp sĩ sắt không mắc | rương, lái buôn |

| Sáu lọ mỡ (mỗi loại 3) | Bôi vũ khí 30 giây: đòn mang chất của lọ thay cho chất vũ khí, đau thêm 20%. Bôi lọ mới thì thay lọ cũ. Loại: `mo` lửa, `mo_set` sét, `mo_thanh` thánh, `mo_mau` chảy máu, `mo_bang` băng, `mo_doc` độc | rương, quái; quầy lái buôn nào cũng luôn có 1 lọ, giá 110 |

Mảnh Sành, Kẹo Lặng, Đầu Lâu Mồi không dùng được trong trận boss đêm (bấm thì báo, không mất món).

## 4. Bùa có luật riêng
Mỗi người đeo 1 lá, lấy lá mới thì lá cũ mất. Là lựa chọn thứ 3 ở kho bùa (luôn có), tháp ấn và kho báu (35%).

| Lá | Được | Mất |
|---|---|---|
| Cục Đỏ | Đánh mạnh thêm 12%, đang vung không bị ngắt | Bùa Hồi Sinh không cháy, đồng đội cứu lâu gấp rưỡi |
| Dây Buộc Đôi | Uống bình thì đồng đội trong 20 stud hồi 25% | Mình hồi 40% thay vì 50%. Chơi một mình không ra lá này |
| Vỏ Kiếm Rỗng | Đỡ chuẩn trả 15 thể lực | Đỡ thường tốn thêm 20% thể lực |

## 5. Món đã bỏ hoặc gộp
| Món | Xử lý | Lý do |
|---|---|---|
| Chìa Lối Tắt | gộp vào chìa của đội | Đỡ thêm một loại chìa, và thành lựa chọn thật: mở lối tắt hay để dành mở hầm mộ |
| Nắm Tro | bỏ | Trùng Bom Lửa và Đầu Lâu Mồi. Túi chỉ có 4 ô |
| Đá Màu | bỏ | Đã có dấu cắm trên bản đồ và đèn trụ |
| Mắt Đèn | gộp vào đèn trụ | Đeo bùa để thấy bẫy thì nhạt, chạy đi thắp đèn hay hơn |
| Dây Buộc Đôi bản "giảm 10% đòn" | đổi luật | Cộng chỉ số thì không đổi cách chơi. Chia bình máu khiến hai người muốn đứng gần nhau |

## 6. Dòng đã thêm vào file cũ
| File | Thêm gì |
|---|---|
| `server/Run` | `CoQuan` trong danh sách `EXTRA`, gọi `CoQuan.start` lúc vào ngày, `CoQuan.gate` trong `setGate` |
| `server/Fight` | `unveil` (ra đòn là hết kẹo), `share` (chia bình máu), `kin` trong `api.players`, Cục Đỏ trong `die` |
| `server/Mobs` | `Mobs.bait`, ghép mồi vào danh sách người trong bước tính quái |
| `server/DoDung` | ba món mới trong `land`, `throw`, `use`; Cục Đỏ chặn Bùa Hồi Sinh |
| `server/Loot`, `server/KhamPha` | chọn được lá bùa có luật, gửi `luat` cho máy người chơi |
| `shared/MobLogic` | móc `m.gac` trong `think.idle`, tầm thấy theo `p.kin`, `fooled` (ai mắc mồi) |
| `shared/CombatLogic` | 4 chỗ đọc `mods.luat`: hồi máu, đỡ chuẩn, đỡ thường, không bị ngắt |
| `shared/LootLogic` | `withLuat`, `mods.luat`, hai món mới trong hàng lái buôn |
| `shared/DoDungLogic` | số liệu 3 món, tỉ lệ rơi, `hidden` |
| `shared/Lang`, `ArtNames`, `Theme`, `Chu/DoDung` | chữ, tiếng mượn tạm, 3 icon chờ vẽ |
| `client/Main`, `MobView`, `BagUi`, `DoDungView` | nạp `CoQuanView`; `MobView.model`; thẻ chọn bùa; hình 3 món |

## 7. Hình, tiếng cần làm sau
- **Hình cơ quan của Map 1**: đã vẽ, `tools/map1/co-quan-hinh.luau` (nhánh `do-hoa`) thay 42 mốc bằng Model, chạy ngay sau `co-quan`. Map khác chưa vẽ thì vẫn hiện khối tạm.
- **Lính canh, màn sương cổng**: đã nối, lấy từ `art/CoQuan.rbxm` (`LinhCanh`, `SuongCua`). Lính canh là loại quái `LinhCanh`, dáng `CANH` trong `MobPoses`: nghi và thổi thì đưa tù và lên miệng.
- **Lính vẽ lại cho Map 1** (`LinhDaoNgu`, `XaThu`, `HiepSiSat`): lấy từ `art/Map1_Quai.rbxm`. `MobView` tìm kit này trước `Quai`, nên mẫu trùng tên trong kit này thắng mẫu cũ. Bài thử: `chayLinhMoi` (đứng, đi, đánh, trúng đòn, ngã).
- **Trùm vẽ lại cho Map 1** (`KeGacChuong`, `VuaGiaSat`, `KySiGiao`): lấy từ `art/Map1_Trum.rbxm`, cũng thắng mẫu cũ cùng tên. Kẻ Gác Chuông hông cao gấp đôi bản cũ nên có bộ dáng riêng `Poses.KeGacChuong`. Bài thử: `chayGacChuong`.
- **Đồ dùng** `Du_sanh`, `Du_keo`, `Du_dau`: đã vẽ trong `art/DoVat9.rbxm` của nhánh `do-hoa`, ghép nhánh đó vào là có. Icon thì game tự chụp từ hình 3D, nên giữ `moi = true` ở `Theme.ICON`.
- **Tiếng** đang mượn: xem dòng `CQ_...`, `VoSanh`, `DauLau` trong `ArtNames`.
- **Tiếng nền khu**: 4 tiếng công khai của ProSoundEffects trong bảng `NEN` ở `CoQuanView` (`gio`, `Nen_Chuong`, `Nen_Tro`, `Nen_Ham`), chọn theo mô tả chứ chưa có người nghe. Đổi thì sửa mã ở đó, hoặc ghi thẳng mã vào thuộc tính `Tieng` trên mốc khu.

## 8. Kiểm
- `tests/co-quan.spec.luau`; Studio: `tools\autotest.ps1 -Phan chayCoQuan -TimeoutSec 200`, `-Phan chayDoLang -TimeoutSec 200`. Hai bài trên Map 1 (`chayMap1CQ`, `chayPhongAn`) dùng chung `tools/Autotest_chayCoQuan.client.luau`. Chạy `chayMap1CQ` một mình: có Studio nặng khác chạy cùng thì cần gạt Đồn Canh hỏng oan.
- **Màn hình máy phải đang mở khóa.** Khóa màn hình thì Studio ngừng vẽ khung, mọi bài cần bấm lời nhắc hay nhìn hình đều hỏng oan.

## 9. Đã gắn vào Map 1
- `tools/map1/co-quan.luau` là một phần dựng như các phần khác của Map 1, chạy SAU CÙNG (sau `cay-da`). Nó tự dò chỗ trống nên sửa nhà cửa rồi thì chạy lại. Chỗ nào không đặt được thì in ra `CHƯA ĐẶT ĐƯỢC`.
- Đang có: 2 cửa lối tắt (cửa bắc tháp chuông, cổng phụ tây bắc), cổng Đồn Canh và cần gạt, 10 bẫy tên kèm 10 đèn trụ, 12 tường nứt (8 bịt ngõ, 4 của phòng ẩn), 9 lính canh báo động, 6 khu trời.
- Sân boss của Map 1 hở nhiều lối nên chưa đặt `SuongCua`; ghép game mà vẫn dùng cổng của `SanDau` thì sương tự phủ cổng đó.
- Chơi thử với code game: `tools/map1/ghep-thu.mjs` ghép Map 1 vào place test, bài `chayMap1CQ` đi qua từng món. Lính vẽ lại là khối Union nên place test có sẵn `SharedStrings`; script tự gộp.
- Map 1 dùng đất Terrain: `Mobs`, `ChongHack`, `MobView` đã nhận Terrain là đất. `Run`, `DiChuyenMap`, `SuKienView` thì chưa, làm lúc ghép Map 1 vào game.

### Phòng ẩn
- 2 tường giả, 7 rương, 1 quái canh, 4 tường nứt thêm; mốc do `tools/map1/phong-an.luau` (nhánh `do-hoa`) đặt. Bài thử: `chayPhongAn`, place cũng phải ghép Map 1 trước.
- Rương dùng thẳng hệ rương của `Loot` (`Loot.hidden`): bảng `CHEST` theo `Kieu` và `Bac`, mỗi người mở một lần cả trận và nhận đồ riêng, ngày sau bậc tăng 1 như rương trên map.
- Máy chủ kiểm khoảng cách và kiểm có vách chắn không, nên không mở được từ xa hay từ phòng bên. Rương ẩn không có cột sáng, lời nhắc chỉ hiện khi nhìn thấy rương.
- **Bạn của sếp quyết giúp** (đang tạm chọn): quái canh là một Hiệp Sĩ Sắt thường, không phải tinh nhuệ; không cần hạ nó mới mở được rương; rương ẩn cũng có thể có chìa như rương cùng loại (`quy` 45%, `go` 4%), nên mỗi trận có thể dư thêm chìa; tường giả một cái là tan, bắn trúng cũng tan.

## 10. Chạy chung với thời tiết của map (`tools/map1/thoi-tiet.luau`, nhánh `do-hoa`)
Hai bên chạy cùng lúc được, không phải sửa script nào. Đã thử trên Map 1 bằng `chayMap1CQ`.

| Việc | Ai lo |
|---|---|
| `Lighting` (giờ, độ sáng, màu nền) | Không bên nào đụng. Lúc chơi do `server/Main` đặt theo cấu hình của game, đè lên số mà phần `troi` của map đã đặt. Muốn giữ trời của `troi` thì sửa cấu hình đó lúc ghép map |
| Màu theo khu | `CoQuanView`, lớp `KhuMau` trong `Lighting` |
| Màu sương dâng | `FogView`, lớp `SuongMau` và `Atmosphere` |
| Nháy chớp | `ThoiTiet`, lớp `ChopSang` trong Camera |
| Mưa, tro, gió (`GlobalWind`), tiếng mưa và sấm | `ThoiTiet` |
| Tiếng nền khu | `CoQuanView`, bảng `NEN` |

- Các lớp màu chồng lên nhau, không ghi đè nhau. Đừng đổi tên bốn thứ trên, đừng dùng chung một lớp.
- Tiếng khu là tiếng gió, tiếng vang, tiếng ù; đừng gắn tiếng mưa vào thuộc tính `Tieng` của khu, vì mưa đã có `ThoiTiet`. Cả hai đi chung nhóm âm lượng `Tieng`, nút chỉnh âm lượng ăn cả hai.
- Tiếng khu để nhỏ hơn mưa. Thêm tiếng mới thì chạy `chayMap1CQ` và xem dòng `DO TIENG`: khu nên bằng khoảng một phần tư tới một nửa mưa.
- Khu nào muốn tạnh mưa thì phải làm trong `ThoiTiet`: `workspace:SetAttribute("Mua", 0)` ở server là tạnh cả map, không riêng một khu.
- Ghép vào game: chép script `ThoiTiet` vào `StarterPlayerScripts`. `ghep-thu.mjs` tự chép script này nếu place Map 1 có.

## 11. Còn thiếu
- Chưa thử nhiều người thật: chia bình máu của Dây Buộc Đôi, Cục Đỏ cứu lâu hơn mới chỉ có luật và code.
- Chưa có người thật ngồi chơi để chỉnh số (sát thương tên, tầm nhìn lính canh, giá, tỉ lệ rơi).
- Map 1 đã gắn thẻ nhưng chưa ghép vào game chính.

## 12. Lính đợt ba, Quạ Chân Sắt, Lão Tướng (Map 1)
**Hình**
- `art/Map1_Quai2.rbxm`: `VeBinhLe`, `KeNemVac`, `ChoTro`, `CanhMoBua`, `CanhMoKiem`, `CanhMoDen`. `MobView` tìm kit này trước `Quai`, `SuKien`, `QuaiMoi`. Máu, sát thương, nhịp đòn giữ nguyên.
- Cặp Chó Xích: `default.project.json` trỏ `DoHoa.CapChoXich` sang `art/Map1_CapCho.rbxm`. Muốn về hình cũ thì trỏ lại `art/CapChoXich.rbxm`.
- Hình mới thắng ở mọi map, không riêng Map 1.

**Quạ Chân Sắt** (`QuaChanSat`): quái thường, vọt lên cao, bổ nhào xuyên qua người, đáp xuống hở khoảng 1 giây, rồi bay lùi ra xa.
- Đặt vào trại: ghi thuộc tính `Qua` (số con) trên mốc `Trai`, cạnh `Linh`, `Cho`, `Xa`. Chưa mốc nào ghi, nên chưa có con nào trên map.
- Bay chỉ là hình. Với luật nó vẫn đi trên mặt đất: đậu trên tường thành thì chỉ đánh người trên tường, không lao từ tường xuống phố.
- Dùng chung lượt đánh với xạ thủ, nên quạ và tên không vào cùng một người cùng lúc.

| Số đã duyệt 28/12/2026 | |
|---|---|
| Máu, trụ | 55, 12 (xạ thủ 60, 14) |
| Bổ nhào | 20 sát thương, báo trước 0,95 giây, đáp xuống nghỉ 1,1 giây, dài 23 stud |
| Nghỉ giữa hai lượt | 2,0 tới 3,4 giây |
| Đốm Sáng rơi | 26 |
| Chất | yếu sét, dễ chảy máu |

**Lão Tướng Ba Binh Khí** (`LaoTuong`): số ở `src/shared/Boss/LaoTuong.luau`, dáng ở `Poses.luau`, bộ phận hiện theo pha ở `ArtNames.BOSS.LaoTuong.HIEN`.
- Có trong `list` đêm cuối của `NightConfig`: cả đội chọn được ở bia đá trong sảnh, hoặc gặp ngẫu nhiên.
- Đòn ghi `pha = n` thì chỉ dùng ở pha đó (`BossLogic.choose`).

| Pha | Đòn |
|---|---|
| 1 gươm (trên 66% máu) | bổ, quét rồi nối bổ, lao gươm |
| 2 giáo (66% tới 33%) | đâm lao, quét rồi nối cắm giáo ra sóng đất |
| 3 tay không (dưới 33%) | đấm rồi nối vật, vật, nện đất |

| Số đã duyệt 28/12/2026 | |
|---|---|
| Máu | 7.700 một người; nhân 2,25 khi hai người, 3,65 khi ba người |
| Trụ | 110 (các trùm cuối khác 130), để đỡ chuẩn liên tục phá được thế |
| Sát thương | 85 tới 133 mỗi đòn |

Mô phỏng (người né đúng 70%, chỉ số đêm 3, `tests/boss-tuong-*.spec.luau`): một người thắng 58%, trận 161 giây; hai người 63–66%; ba người 72–77%.

**Bài thử**: `chayLinh2` (từng con lính và quạ), `don0CX` (Cặp Chó Xích), `don0LT` (Lão Tướng). Cả ba đo khớp từng khung hình, hở quá 0,05 stud là hỏng.

## 13. Chuông lớn, Vật Tế

Số ở `CoQuanLogic.CHUONG` và `CoQuanLogic.TE`, đã duyệt 28/12/2026.

**Chuông lớn**
- Rung xong 3 giây thì đợt đầu ra; đợt 2, 3 ở giây 20, 40. Giờ chỉ chạy khi có người đứng trong vòng cọc sáng.
- Bỏ trống vòng 10 giây liền thì hỏng, quái tan, 30 giây sau rung lại được. Giữ xong thì hết, mỗi chuông một lần một trận.
- Thưởng cả đội: bảng chọn bậc 4, 200 Đốm Sáng, 1 đá mài.
- **Người dựng map cần làm** (Map 1 đã đặt ở (-820, -770)): đặt 1 mốc `CoQuan_ChuongLon` ngoài trời, chỗ bằng, trống bán kính khoảng 45 stud, không sát vực hay cửa nhà. Map chưa có mốc nào thì code tự đặt một cái ở chỗ trống trong vòng 1.
- Mô phỏng một người, né đúng 50%: ngày 1 thắng 93%, ngày 2 thắng 77%.

**Vật Tế**
- Boss ngoài map (từ ngày 2) ngã thì đội được 1 Vật Tế, giữ tối đa 1, có thêm thì đổi ra 150 Đốm Sáng.
- Dâng ở bàn thờ cạnh sân boss, ban ngày hoặc trong trại nghỉ. Đêm đó boss thêm 12% máu, đau thêm 8%. Thua cũng mất.
- Thắng đêm 2 thì bảng thưởng có món thứ tư: một vũ khí bậc 3 hoặc 4. Thắng đêm 3 thì thêm 1 mảnh kính.
- Bàn thờ ở (-13, 82) so với tâm sân, cạnh trại nghỉ, ngoài vòng sương đêm (bán kính 61). Map vẽ sân boss xin chừa trống 6 x 4 stud chỗ đó.
- Mô phỏng một người, né đúng 70%: tỉ lệ thắng từ 58–71% xuống 24–43%; né đúng 80% thì 71–81% (`tests/vat-te.spec.luau`).

**Bài thử**: `chayBaMon` (mỡ, chuông lớn, Vật Tế).

## 14. Cơ quan của rừng (Map 2)

Code: `server/CoQuanRung`, `client/CoQuanRungView`, luật `shared/RungLogic`, chữ `Chu/Rung`. `CoQuan` đọc thẻ và gọi vào, nên map nào gắn thẻ cũng dùng được. Các thẻ `Map2_*` chỉ gắn trên Model, bên trong có khối tàng hình `Vung` (tổ quạ, hình quạ là `Khung`) bằng tầm tác dụng. **Mọi số dưới đây là số tạm, chưa chơi thử, chưa duyệt.** Món nào dùng rồi thì hết cả trận, trừ sàn kéo dây.

| Thẻ | Luật |
|---|---|
| `Map2_MatThan` | Giữ nút 3 giây. Quái rảnh trong 140 stud thức dậy, thêm một đợt 3–5 con cùng loại với trại gần nhất. Tro ở vùng đó (chỗ nào gần mắt này nhất) mỏng hẳn. Mỗi người 60 Đốm Sáng |
| `Map2_NhuaSong` | Dập đủ mọi mắt thì vỏ mở. Ba trụ là ba phúc lành: máu +15%, sát thương +10%, thêm 1 bình. Cả đội chỉ lấy được một, giữ tới hết trận |
| `Map2_VongDayLeo` | Con to hoặc tinh nhuệ đang rượt mà chạy qua thì đứng im 3 giây (ăn đau thêm như lúc choáng) |
| `Map2_ThanCayTreo` | Chém hoặc bắn `Day`, 0,8 giây sau thân cây quét. Người 42, quái 150 và 45 điểm trụ. Người lăn né, đỡ được |
| `Map2_HoLa` | Giẫm vào 0,5 giây thì sụp. Người 18 máu, chậm còn nửa tốc độ 3 giây. Quái đang rượt 30 máu, kẹt 4 giây |
| `Map2_SanKeoDay` | Bấm ở tay kéo: 1,2 giây sau chạy, 18 stud/giây. Đứng dưới hay trên đều gọi được. Hết người ở trên 8 giây thì tự xuống. Sắp đè ai thì đẩy người đó ra |
| `Map2_ToQuaTreo` | Bắn, ném trúng, hoặc đòn nặng, bom vào gốc cây thì rơi. Mỗi người trong 70 stud được đồ dùng một lần |
| `Map2_HinhQua` | Cùng `Id` với mốc `CoQuan_BaoDong` thì quạ này canh thay lính. Thấy người quá 1,5 giây thì kêu: quái trong `Tam` thức, 2–3 Quạ Chân Sắt bay tới. Bắn hay ném một phát là rơi |

- `CoQuan_TuongNut`: Model có khối con `Khung` thì lấy đúng khối đó làm cỡ. Có thuộc tính `Re` thì chữ nhắc là rễ khô.
- Sàn kéo dây chạy ở máy người chơi, server chỉ dời khối lúc tới nơi và cấp phép cho `ChongHack` trong lúc chạy.
- Tro: máy người chơi tự đặt `workspace.Tro` cho script thời tiết. `workspace.GioDoi` là giờ bắt đầu Gió Đổi Chiều (mục 15), lúc gió thì tro dày trở lại ở mọi vùng.
- Dùng lại được từ code khác: `Mobs.snare(m, giây, giờ)` làm quái đứng im; `Fight.cham(người, tới giờ)` làm người đi chậm; `addStrike{ onHit }` chạy khi đòn trúng thật.

**Bài thử**: `tests/rung.spec.luau`, `chayRung` (dùng mẫu thật trong `art/Map2_Canh.rbxm`).

## 15. Quái, boss và chơi thử Map 2

**Mốc**: `Trai` ghi `Quai1`, `So1`, `Quai2`, `So2`; `BossNho` ghi `Loai`. Tên game chưa có thì báo ở Output rồi dùng con thay trong `MobConfig.THAY` (hiện trống, con nào của Map 2 cũng có đòn riêng).

| Con | Nét riêng |
|---|---|
| Gốc Cây Rình | Nằm lẫn với gốc cây, tới gần mới bật dậy |
| Nai Sọ | Húc thẳng, hụt thì đứng khựng |
| Thợ Đốt Than | Hất than, để lại đốm cháy dưới đất |
| Kẻ Gài Bẫy | Lùi và thả bẫy sắt; quái khác giẫm phải cũng kẹt |
| Lợn Than | Húc trúng tường thì choáng 3 giây. Đánh trước mặt đủ 15% máu thì gãy nanh, mất đòn hất |
| Thợ Săn Cụt Sừng | Cung và rìu. Đánh trước mặt đủ 15% máu thì gãy gạc, mất cú bắn ba tên |
| Người Gánh Than | Hai sọt vỡ được, vỡ thì đổ than ra đất |
| Thợ Rừng Ném Rìu | Đứng xa ném rìu, ném xong tay không một lúc; áp sát thì chém |
| Rết Rễ | Nằm dưới đất, nghe bước chân thì trồi lên |
| Gấu Than | Giáng, tát, lao. Chết thì rơi vũ khí |
| Bà Mối Tổ Quạ | Gọi quạ; buộc tơ hồng vào người rồi chém lông ra trước mặt. Chết thì rơi vũ khí |

**Gió Đổi Chiều** (`RungLogic.GIO`): mỗi ngày một lần, bắt đầu ở giây 545–650. Báo trước 10 giây; gió tới giây 55 (tro dày, quái ở chỗ thấp dưới 16 nhìn còn nửa tầm, quạ kéo tới người đứng trên rễ cao quá 32); mưa tới giây 95; trời quang tới giây 185 (quái nhìn xa hơn 1,25 lần). Server ghi giờ bắt đầu vào `workspace.GioDoi` (theo `GetServerTimeNow`).

Gãy nanh hoặc gạc thì mỗi người ở gần được một vũ khí rơi riêng, bậc theo chỗ boss đứng (`Loot.gay`). Vỡ sọt thì không rơi đồ.

**Hình đổi theo trạng thái** (`art/Map1_BossVo.rbxm`, `docs/map1-boss-vo.md` ở nhánh `map1-ban-cuoi`): khối có thuộc tính `Hien` chỉ hiện đúng trạng thái đó. Boss nhỏ còn 50% máu trở xuống thì đổi `lanh` sang `vo`. Kẻ Gác Chuông đổi theo pha và theo số lần gõ chuông: ngân lần đầu xong chuông lành lại, ngân lần cuối thì vỡ tới hết trận. Mẫu tương tự cho boss khác thì chỉ cần gắn `Hien`.

**Chúa Nai Ba Bóng** (đêm cuối, `Boss/ChuaNaiBaBong`): dưới 70% máu có hai bóng bước ra và ở lại tới hết trận, chung máu, chém bóng ăn một nửa. Tim đỏ là con thật. Đánh một mình thì ba con thay phiên; hai người thì thêm một đòn phụ cùng lúc, ba người thêm hai. Dưới 35% có đòn ba con cùng lao lệch nhịp. Phá thế thì cả ba khựng.

**Số tạm, chờ chơi thử**: máu, sát thương mọi con ở mục này. Mô phỏng Chúa Nai, né đúng 70%: một người thắng 63%, trận 171 giây; hai người 68–75%; ba người 80–84%.

**Lái buôn đi rong** (`shared/BuonRongLogic`, `server/BuonRong`, `client/BuonRongView`): mỗi ngày một ông đi tới đi lui trên lưng một cái rễ, 5 stud mỗi giây. Ngày 1 rễ Nam, bắt đầu ở mốc `LaiBuonRong1`; ngày 2 rễ Đông hoặc rễ Tây tùy trận. Có người trên rễ trong 18 stud thì đứng lại bán, ra xa quá 25 stud thì đi tiếp; người đứng dưới rừng không gọi được. Mép sương còn cách 15 stud thì quay về phía vùng sáng. Hàng như lái buôn thị trấn. Bản đồ có chấm vàng. Server chỉ ghi thuộc tính `workspace.BuonRong` = `rễ;quãng;hướng;giờ` lúc đổi hướng, máy khách tự tính chỗ đứng.

**Xe tang Map 2**: dùng chung code với Map 1, khác bốn đường đi (`BanDoRung.XE`), lính (thợ đốt than, thợ ném rìu, chó tro) và hình.

**Hình của hai món trên**: `art/Map2_DoRong.rbxm`, vẽ bằng `tools/map2/do-rong.luau`. `LaiBuonRong` ráp khớp Than, Dau, TayTrai, Den, TayPhai, ChanTrai, ChanPhai; `XeTang` có bốn bánh `Banh*` quay riêng.

**Nanh, gạc gãy**: bộ phận vừa gãy văng ra, nằm dưới đất 20 giây rồi lún mất (`MobView`). Con vừa gãy khựng bằng dáng `Gay` trong `MobPoses`.

**Bật Map 2**: `workspace.MapSo = 2` trong file place. Khi đó mốc và đường trên bản đồ lấy từ `shared/BanDoRung` (sinh bằng `tools/rung-moc.mjs`), nửa cạnh map 1.800, sương mở 2.600 rồi về 990, không xáo công trình, sân boss cũ giấu hình.

Dựng place chơi thử (cần năm file `Map2_Dat, Canh, ThoiTiet, XaGan, Tieng.rbxm` của nhánh `map2-ban-cuoi` trong `art`):

    node tools/ghep-map2.mjs default.project.json choi-thu.project.json art
    rojo build choi-thu.project.json -o ChoiThuMap2.rbxl

**Bài thử**: `tests/quai-rung, boss-rung, boss-nai*, rung-map`; Studio: `chayQuaiRung`, `chayNai`, `don0CN`, `chayMap2A` tới `chayMap2E` (E: lái buôn đi rong, xe tang, nanh gạc gãy), `tests/buon-rong`. `chayMap2C` tự cho ngày trôi nhanh gấp 3 (khoảng 350 giây); đặt biến môi trường `NHANH=1` để thử ngày dài thật (khoảng 950 giây).
