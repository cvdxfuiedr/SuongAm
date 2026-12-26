# Hợp đồng bước 8: sẵn sàng cho người lạ

Mục tiêu: người chưa biết gì bấm Play là tự chơi hết ngày 1, người chơi giỏi có thứ để leo tiếp. Không bán gì, không đăng game.
Không sửa file nào có sẵn trong `art/`.

## Luật chơi
**Hướng dẫn lần đầu:** không khóa người chơi trong phòng tập, không bắt đọc. Mỗi lúc tối đa 1 gợi ý ngắn, đúng lúc cần, làm được thì tự tắt và nhớ luôn (lưu theo người). Các gợi ý: vào cổng; đánh; né khi địch giơ đòn; đỡ; uống bình khi máu thấp; phá thế rồi kết liễu; Trụ Chuông để lên cấp; sương sắp thu thì chạy vào vòng; bạn gục thì đánh vào để gọi dậy; kỹ năng và chiêu cuối khi sẵn; chìa khóa thì tới hầm mộ; đá mài thì tới lò. Gợi ý nói đúng nút của thiết bị đang dùng (phím, cảm ứng, tay cầm). Tắt hết và xem lại được trong Cài đặt.
**Cài đặt (lưu theo người):** âm lượng Nhạc, Tiếng; rung máy quay; tự khóa mục tiêu; cỡ số sát thương hoặc tắt; bật tắt gợi ý. Gộp vào bảng ÂM THANH đang có, đổi tên thành CÀI ĐẶT, giữ phím N.
**Độ khó "Sương Đặc":** bậc 0 tới 5, chọn ở bia đá cạnh chọn trùm. Bậc n+1 mở cho ai đã thắng trận ở bậc n (thắng = hạ trùm cuối). Cả đội dùng bậc do người trong đội đã mở; bậc cao nhất chọn được là bậc cao nhất có ít nhất 1 người đã mở. Mỗi bậc tăng máu, sát thương của quái và boss, và thêm một luật thấy rõ chứ không chỉ cộng số. Thưởng Xu Cổ và mảnh kính tăng theo bậc. Bậc 0 giữ nguyên y như hiện nay.
**Bảng thử (DEV):** trong Studio thì bật, ngoài Studio thì chỉ chủ game thấy và dùng được. Server kiểm từng người.
**Rớt mạng:** vào lại cùng server thì giữ mọi thứ như đang có, thêm đá mài, chìa, thưởng chờ. Tìm lại đúng server khi vào từ trang game cần game đã đăng, nên không làm ở bước này.

## Chia việc
**NGƯỜI MỚI** giữ: `src/client/{HuongDan,CaiDat,AmThanh,Fx,Hud,Main.client,RunView,LootView,FogView,BagUi,MateView,PlayerView,NhanVatView,Controls,AutoTestClient}.luau`, `src/server/{CaiDatKho,Loot,DiaDiem}.luau`, `src/shared/{KinhLogic,HuongDanLogic,Lang,ArtNames,TouchLayout,Theme}.luau`, `src/shared/Chu/{HuongDan,Am}.luau`, `src/server/Kho.luau`, `tests/{huong-dan,kinh}.spec.luau`, `src/server/AutoTest_tranMoi.luau`, `README.md`, `docs/huong-dan-do-hoa.md`.
**ĐỘ KHÓ** giữ: `src/server/{Sanh,Run,Fight,Mobs,SuKien,ChongHack,Main.server}.luau`, `src/client/{SanhView,BossView,MobView,SuKienView}.luau`, `src/shared/{DoKhoLogic,NightConfig,RunConfig,BossConfig,BossLogic,MobConfig,MobLogic,SuKienLogic}.luau`, `src/shared/Boss/*`, `src/shared/Chu/{DoKho,Sanh}.luau`, `tests/{do-kho,boss*,mobs*,su-kien}.spec.luau`, `src/server/AutoTest_tranKho.luau`.

## Chỗ nối
- Dữ liệu lưu thêm (NGƯỜI MỚI viết trong `KinhLogic`, dữ liệu cũ đọc vào vẫn đủ): `d.caiDat = { nhac, tieng, rung, tuKhoa, so, goiY }`, `d.daHoc = { [mã gợi ý] = true }`, `d.kho = bậc cao nhất đã thắng, -1 = chưa`.
- `Kho.get(p).kho` để ĐỘ KHÓ đọc; `K.award(...)` nhận thêm `bac` để tính thưởng và cập nhật `d.kho` (NGƯỜI MỚI viết, ĐỘ KHÓ truyền vào từ `Run`).
- `workspace:SetAttribute("BacKho", 0..5)`: ĐỘ KHÓ đặt, mọi nơi đọc.
- `Net` Attribute `Dev` bỏ; thay bằng `player:SetAttribute("Dev", true)` do `Fight` đặt, `Hud` đọc.
