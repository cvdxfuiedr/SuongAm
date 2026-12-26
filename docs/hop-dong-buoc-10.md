# Hợp đồng bước 10, phần tách đồ họa: giao diện và động tác

Chủ dự án (2026-12-26): bạn của chủ dự án làm hết phần hình (map, model, UI, ánh sáng, hiệu ứng, animation). Hai phần còn nằm trong code phải tách ra để bạn ấy sửa được mà không đụng code:
**UI** (nút, menu, shop, thanh máu, icon) và **động tác** (animation làm trong Studio hoặc Blender).

## Luật chung
- **Cách chơi không đổi.** Giờ trúng đòn, sát thương, chỗ đặt và cỡ nút vẫn do code giữ. File đồ họa hỏng, thiếu tên, thiếu cả file thì game vẫn chạy như hôm nay, `warn` đúng 1 lần, dòng bắt đầu bằng `[DO HOA]`.
- Bản đầu tiên của file mới phải cho hình **giống hệt hiện tại**. Không tự thiết kế lại cho đẹp: đẹp là việc của bạn ấy.
- Không sửa file có sẵn trong `art/`. Kiểm: `md5sum -c /d/tools/tmp/art-truoc-10.md5`. File mới sinh bằng `tools/tao-*.mjs`, đã có thì bỏ qua, muốn làm lại phải có `--lam-lai`.
- Điện thoại: nút ≥ 44, chữ vừa khung ở cả tiếng Việt và tiếng Anh, giờ như thế nào thì sau vẫn thế.
- Không thêm việc nặng mỗi khung hình: tra mẫu một lần rồi nhớ, không tìm theo tên mỗi khung.

## Phần UI (agent UI)
- File: `art/GiaoDien.rbxm`, gốc là 1 **ScreenGui** tên `GiaoDien` (để bạn ấy kéo vào `StarterGui` là nhìn thấy hết mẫu, xếp thành bảng dễ xem). Trong game nó nằm ở `ReplicatedStorage.DoHoa.GiaoDien`, chỉ dùng làm mẫu.
- 2 thư mục:
  - `Mau`: mỗi mẫu là 1 GuiObject, ví dụ `NutDanh`, `NutTron`, `Nut`, `NutChinh`, `NutTat`, `Bang`, `The`, `ThanhMau`, `ThanhTheLuc`, `ThanhBoss`, `ThanhTru`, `BanDoNho`... (agent chốt danh sách theo UI thật). Bạn ấy được đổi màu, độ trong, bo góc, viền, gradient, font, thêm ảnh con (`ImageLabel`, kể cả 9-slice). Code giữ chỗ đặt, cỡ, chữ, việc bấm.
  - `Icon`: `ImageLabel` theo tên (kỹ năng, đồ dùng, vũ khí, loại địa điểm trên bản đồ, bùa...). `Image` rỗng thì game dùng chữ hoặc hình cũ.
- Thanh máu: phần đầy là con tên `Day`, code đổi chiều dài. Ảnh trang trí thêm vào không được chặn bấm (`Active = false`, `Interactable` không đổi).
- Màu chung vẫn ở `Theme.luau`. Mẫu có màu riêng thì mẫu thắng; trạng thái (tắt, hồi chiêu, đầy) code vẫn báo được cho người chơi.
- Code chung: `src/client/GiaoDien.luau`. Hàm nhận diện mẫu dùng được từ file khác (thanh máu quái trong `MobView` sẽ nối sau).
- File được sửa: `src/client/{GiaoDien (mới),Hud,BagUi,RunView,SanhView,BanDoView,DoDungView,HuongDan,MateView,AmThanh,CaiDat,LootView,SuKienView,FogView,DiChuyenMap}.luau`, `src/shared/Theme.luau`, `tools/tao-giao-dien.mjs` (mới), `tests/giao-dien.*` (mới), `src/server/AutoTest_chayUi*.luau`, `tools/Autotest_chayUi*.client.luau` (mới), `docs/moc-giao-dien.md` (mới: bảng tên mẫu, tên icon, cách xem, cách thay ảnh, viết cho người không biết code).

## Phần động tác (agent DONGTAC)
- Dùng **KeyframeSequence đặt thẳng trong file**, không dùng `AnimationId`: khỏi tải lên, khỏi vướng chủ sở hữu, và giờ trúng đòn vẫn theo code.
- File: `art/DongTac.rbxm`, gốc là Folder `DongTac`, trong có Folder theo tên bộ dáng đang dùng: `NGUOI`, từng boss (`KeGacChuong`, `CoThuTro`, ...), từng bộ trong `MobPoses`. Trong đó mỗi `KeyframeSequence` mang đúng tên động tác đang có trong `Poses` / `MobPoses` (`light1`, `heavy`, `BoChuy`...).
- **Mốc trúng đòn:** keyframe tên `Trung` (hoặc có KeyframeMarker `Trung`) là u = 1. Từ đầu tới `Trung` là u 0 → 1, từ `Trung` tới hết là 1 → 2. Đòn đánh mà thiếu `Trung` thì dùng dáng cũ và `warn`. Dáng giữ nguyên hoặc lặp (`Dung`, `guard`, `guc`...) không cần `Trung`.
- Động tác riêng theo vũ khí cho người chơi: `light1_GuomDai` thắng `light1`. Vũ khí mới sau này chỉ cần thêm tên.
- Không bắt buộc, có thì dùng: `Di` (bước đi lặp theo quãng đường) cho quái và boss.
- Lấy mẫu theo u trên CFrame từng khớp, tôn trọng EasingStyle / EasingDirection của Pose. Phải ra đúng dáng như thấy trong Animation Editor. Bộ phận động tác không nhắc tới thì đứng yên như trong Editor.
- `CurveAnimation` thì `warn` và chỉ cách lưu lại thành KeyframeSequence.
- Khung để diễn: `art/mau/KhungDongTac.rbxm` (sinh bằng `tools/tao-khung-dong-tac.mjs`): người R15 cầm vũ khí, từng boss, từng quái, đã nối `Motor6D` đúng điểm `Khop`, có AnimationController hoặc Humanoid, mở bằng Animation Editor là diễn được ngay. Kèm **các động tác hiện có xuất thành KeyframeSequence** (có `Trung`) để bạn ấy sửa từ đó. File mẫu này không vào game.
- `art/DongTac.rbxm` ban đầu chỉ là các thư mục rỗng đúng tên.
- File được sửa: `src/shared/DongTacLogic.luau` (mới), `src/client/{PlayerView,MobView,BossView,NhanVatView}.luau`, `src/shared/{Poses,MobPoses}.luau` (chỉ khi thật cần, không đổi số), `tools/tao-khung-dong-tac.mjs` (mới), `tests/dong-tac.*` (mới), `src/server/AutoTest_chayDong*.luau`, `tools/Autotest_chayDong*.client.luau` (mới), `docs/moc-dong-tac.md` (mới: cách làm từng bước trong Studio và từ Blender, bảng tên động tác, viết cho người không biết code).

## File chung, hai agent KHÔNG sửa
`default.project.json` (đã thêm sẵn `GiaoDien`, `DongTac`), `src/shared/ArtNames.luau`, `src/client/Main.client.luau`, `src/client/AutoTestClient.luau`, `docs/huong-dan-do-hoa.md`, `README.md`. Cần đổi thì ghi trong báo cáo, người ghép lo.

## Chạy test
- Bản chép riêng: `bash /d/tools/tmp/xuat9.sh a` → `D:\tools\tmp\sb-9a` (UI), `... b` → `sb-9b` (DONGTAC). Không chạy autotest thẳng trên `D:\RobloxGames\SuongAm`.
- **Mỗi lúc chỉ 1 Studio cho cả hai agent** (RAM trống chừng 5 GB). Giữ khóa: `mkdir /d/tools/tmp/studio.khoa` được mới mở Studio, xong thì `rmdir`. Không được thì đợi, đừng xóa khóa của bên kia. Dưới 3 GB trống thì chưa mở.
- Chỉ chạy bài của phần mình và bài liên quan.
