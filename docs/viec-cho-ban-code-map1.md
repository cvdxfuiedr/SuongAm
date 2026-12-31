# Map 1: việc cho người làm code (31/12/2026)

**Đọc file này trước.** Phần hình của Map 1 đã đủ. Nhánh cần lấy: `map1-ban-cuoi`. Nhánh này nằm ngay sau `buoc-11` (đã gồm 0b74e1b), không sửa file nào trong `src/` ngoài hai file dữ liệu tự sinh ở mục 1.

Nhánh này đã có luôn bản mới nhất của Map 2 (từ `map2-ban-cuoi` 7c62c59: tường viền, nền Khe Than), không phải lấy riêng. Việc bên code của Map 2: `docs/ban-giao-map2.md` mục 8. Cách mở chơi thử: `docs/thu-choi-map1-map2.md`.

Lấy về, đứng ở nhánh `buoc-11`:

    git fetch
    git merge origin/map1-ban-cuoi

Nếu máy có sẵn `art/NhanVat.rbxm` chưa commit (bản nháp cũ ngày 26/12), git sẽ không cho gộp. Dời file đó đi chỗ khác rồi gộp lại.

## 1. Có gì mới so với `buoc-11`

| Thứ | File | Ghi chú |
|---|---|---|
| Bốn nhân vật | `art/NhanVat.rbxm` | Mới, chủ dự án đã duyệt. Code đang có tự nhận |
| Động tác boss | `art/DongTac.rbxm` | Thêm Quạ Chân Sắt, Lão Tướng; sửa tay Kẻ Gác Chuông. `docs/moc-dong-tac.md` |
| Sáu chỗ sửa map | `art/Map1_Canh.rbxm`, `art/Map1_Dat.rbxm`, `src/shared/Map1Data.luau`, `src/shared/Map1Cao.luau` | `docs/map1-sua-buoc-11.md`. Bốn file đi cùng nhau, đừng lấy lẻ |
| Ba icon bản đồ | `art/icon/*.png` | Chưa hiện trong game, xem mục 2 |

## 2. Việc cần làm

1. **Ba icon bản đồ** (`DiaDiem_Trai`, `DiaDiem_BossNho`, `DiaDiem_LaiBuon`). Không phải sửa code:
   - Tải ba ảnh trong `art/icon` lên bằng tài khoản hoặc nhóm sở hữu game.
   - Mở `art/GiaoDien.rbxm`, thư mục `Icon`, dán ID vào `Image` của đúng tên.
   - Xóa hết khối `Net` nằm trong ba icon đó, không thì hình vẽ chồng hai lần.
   - Đừng cho game vẽ icon bằng các khối `Net`: đã thử, bản đồ lên 1.129 khung, quá mức 900 của `chayBD`. Không có ảnh thì game vẫn vẽ ký hiệu cũ như bây giờ.
2. **Vá hai bài thử**: `git apply docs/va-bai-thu-map1.patch`. Game không sai, chỉ bài thử đo sai:
   - `chayLinh2`, Kẻ Nện Huyệt (`CanhMoBua`): cả thân là khối có thuộc tính `Hien` (lành, vỡ giáp) nên phép đo khớp không thấy thân. Phần dò trong `tools/Autotest_chayLinh2.client.luau` đã sửa sẵn trên nhánh.
   - `tranH`, bốn mục "có quái để thử": Map 1 thả quái theo chỗ người đứng nên lúc mới vào trận chưa có lính nào. Bản vá gọi một con ra để thử.
3. **`src/server/AutoTest_chayDong.luau` dòng 64** đòi `art/DongTac.rbxm` phải trống. File giờ đã có động tác, cần đổi mục này.
4. **Người có thể rơi khỏi map khi vào trại nghỉ**: `preload` trong `src/server/Run.luau` xin tải đất mà không đợi, rồi đưa người tới ngay. Gặp một lần ở trại của sân boss 3. Nên đợi tải xong hoặc neo người tới khi có đất.
5. **`tools/autotest.ps1`** ghi cứng `D:\Roblox\Versions` và `D:\Roblox\logs`. Máy cài Studio chỗ khác thì đổi thành `$env:LOCALAPPDATA\Roblox\...`.

## 3. Đã thử trên bản này

Studio chạy ẩn, 1 người, ngày 31/12/2026:

| Bài | Kết quả |
|---|---|
| `chayM1` (đi trọn trận) | 77/77 |
| `chayMap` | 32/32 |
| `chayMap1CQ` | 74/74. Lượt trước hỏng một mục ở `BaoDong_MoDa` lúc máy đang mở nhiều Studio, chạy riêng thì đạt |
| `chayBD` | 35/35, bản đồ 889 khung (sát mức 900) |
| `chayUi` | 35/35 |
| `tranH`, sau khi áp bản vá | 132/132. Chưa áp: hỏng 4 mục ghi ở trên |
| `chayLinh2`, sau khi áp bản vá | 68/68. Chưa áp: còn hỏng mục "khớp liền" |
| Tính toán (`tests/`) | 93/93 |

Nhìn bằng mắt: bốn bộ đồ giữa cú chém không lệch khớp. Điện thoại giả lập (iPhone 14, nằm ngang): vào trận được, nút không đè nhau, bản đồ đọc rõ.

Các lượt trên chạy trước khi gộp 0b74e1b của `buoc-11`, bản đó chỉ thêm `docs/huong-dan-ban-moi.html`. File đó ghi `art/DongTac.rbxm` "đang trống", giờ không còn đúng.

## 4. Chưa thử

- Điện thoại thật.
- Nhiều người chơi cùng lúc trên Map 1 đủ hình.
- `chayNap`: lúc vào trận còn khựng một nhịp, đã ghi ở `docs/viec-con-lai-buoc-11.md`.
