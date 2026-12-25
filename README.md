# Sương Âm (tên tạm)

Game Roblox gốc: co-op chạy sương, đánh boss theo ván, bối cảnh trung cổ u tối. Thiết kế: [docs/thiet-ke.md](docs/thiet-ke.md).

**Đang ở bước 1:** Tiên Phong đấu Kẻ Gác Chuông, hình khối thô.

- Dựng game: `tools/build.ps1`, rồi mở `SuongAm.rbxlx`.
- Sửa đồ họa: [docs/huong-dan-do-hoa.md](docs/huong-dan-do-hoa.md). Hình ở `art/`, không nằm trong code.
- Chỉnh số: `src/shared/CombatConfig.luau` (người chơi), `src/shared/BossConfig.luau` (boss).
- Test Studio ẩn: `tools/autotest.ps1 -Phan danh`, `-Phan don0 -ChoSec 5`, `-Phan don150 -ChoSec 10` (chạy song song được, từ terminal). Thêm `lapA`, `lapB`, `lapC` để lặp né rồi đỡ, bắt lỗi lúc có lúc không.
- Chữ trong game (Việt + Anh): `src/shared/Lang.luau`.
- `Fight.DEV` trong `src/server/Fight.luau` bật bảng thử (trễ giả, đánh lại). **Tắt trước khi mở công khai.**
