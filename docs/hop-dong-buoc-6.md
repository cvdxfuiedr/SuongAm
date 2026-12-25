# Hợp đồng bước 6: âm thanh, chống hack, chạy nhẹ

Hình ảnh do bạn của chủ dự án làm (`art/*.rbxm` có sẵn và `art/NhanVat.rbxm`): **không sửa, không vẽ thay**.
Bước 6 bên code chia 2 phần, mỗi phần một người, file không trùng nhau.

## A. Âm thanh
- `src/client/AmThanh.luau` (mới): nhạc nền theo chặng (sảnh, ngày, sương thu, đêm đánh boss, pha 2, trại nghỉ, thắng, thua), chuyển nhạc êm; tiếng đòn, tiếng boss, tiếng quái, tiếng nút; nhóm Nhạc và nhóm Tiếng riêng.
- `art/AmThanh.rbxm` (mới): mọi `Sound` nằm ở đây để đổi tiếng không cần sửa code. Thiếu file thì game im, không lỗi.
- Thanh chỉnh âm lượng Nhạc / Tiếng trong game, chữ Việt + Anh, dùng được trên điện thoại.
- **Giữ:** `src/client/{AmThanh,Main.client,Fx,Hud,SanhView,RunView,BossView,NhanVatView,BagUi,Controls,AutoTestClient}.luau`, `src/shared/{ArtNames,Lang,Theme,TouchLayout}.luau`, `src/shared/Chu/*`, `default.project.json`, `docs/huong-dan-do-hoa.md`, `src/server/AutoTest_tranAm.luau`, `tools/tao-am-thanh.mjs`.

## B. Chống hack dịch chuyển, chạy nhẹ
- `src/shared/DiChuyenLogic.luau` (mới, luật thuần) + `src/server/ChongHack.luau` (mới): server phát hiện dịch chuyển, chạy quá nhanh, bay, xuyên tường và kéo về chỗ hợp lệ cuối. **Không được kéo oan** người mạng trễ, đang né, bị đẩy, được server dời chỗ, vừa hồi sinh.
- Soát mọi tin client gửi lên: sai kiểu, NaN, dồn dập, ngoài tầm.
- Đo và giảm tải: thời gian mỗi khung của server và client, số tin gửi, số khối, thứ gì tạo rồi hủy liên tục.
- **Giữ:** `src/server/*` (trừ `AutoTest_tranAm`), `src/client/{MobView,FogView,LootView,MateView,PlayerView,Net}.luau`, `src/shared/*` còn lại, `src/server/{AutoTest_chayHack,AutoTest_chayNang}.luau`, `tools/autotest.ps1`.

## Bài test
`tools/autotest.ps1 -Phan <tên>` tự gọi `src/server/AutoTest_<tên>.luau` nếu có, truyền `t = { check, until_, ask, Fight, Run, Mobs, Loot, p, rf, shot }`. Module trả về một hàm nhận `t`. Tên bắt đầu bằng `tran` thì vào từ sảnh, bằng `chay` thì vào thẳng ngày 1.
