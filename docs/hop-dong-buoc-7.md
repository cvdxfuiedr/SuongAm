# Hợp đồng bước 7: chạy bo đáng hơn

Mục tiêu: một ngày chỉ có 290 giây, người chơi phải thấy có lý do để rẽ khỏi đường ngắn nhất, và mỗi trận rẽ một kiểu.
Không sửa file nào có sẵn trong `art/` (kể cả `BanDo.rbxm`). Chỗ đặt nằm trong config, hình thô để ở file mới.

## Luật chơi
**Đá mài** (đồ cả trận): thủ lĩnh trại, rương bậc 2-3 và sự kiện cho. Tối đa giữ 5 viên. Mang tới **Lò Rèn** (2 chỗ mỗi ngày) nâng 1 vũ khí lên 1 bậc: lên Thép 1 viên, Bạc 2 viên, Hắc Kim 3 viên. Vẫn phải đủ cấp để dùng bậc đó (1 / 3 / 6 / 10). Mài ở lái buôn bằng Đốm Sáng giữ nguyên.
**Chìa khóa**: mỗi ngày có 2 chìa trên map (1 ở thủ lĩnh trại, 1 trong rương), tính theo CẢ ĐỘI, tối đa giữ 2. Lái buôn ở trại nghỉ không bán chìa vì ngày 3 không có hầm.
**Hầm Mộ** (3 cửa trên map, mỗi ngày mở 2): tốn 1 chìa, gọi ra 1 **kẻ canh mộ** ngay ở sân trước cửa. Hạ xong thì mỗi người trong tầm chọn 1 trong 3 phần thưởng (dùng lại bảng chọn thưởng đang có). Có 3 loại kẻ canh mộ, đòn khác nhau. Đánh khoảng 25-40 giây với người né đúng 70%, đi đúng tầm cấp của ngày đó.
**Sự kiện** (mỗi trận tối đa 1, rơi vào ngày 1 hoặc 2, tỉ lệ 70%, theo seed trận):
- *Đoàn xe tang*: xe đi ngang map theo đường định sẵn, có lính hộ tống. Đánh thì chúng đánh lại, hạ hết thì xe để lại rương bậc 3 + đá mài.
- *Mưa tàn lửa*: 45 giây, tàn lửa rơi có vòng báo trước dưới đất, mỗi chỗ rơi để lại Đốm Sáng, thỉnh thoảng đá mài.
- *Kẻ săn*: một thợ săn bóng tối nhắm 1 người, cả đội được báo trước 5 giây ai bị nhắm. Hạ thì có thưởng lớn, trụ được 60 giây hoặc tới đêm thì nó bỏ đi.

Mọi thứ phải: tắt sạch khi hết ngày, hết trận; chạy đúng khi có người chết, rời, vào giữa trận; 1 người cũng chơi được; không vượt 25 quái thức và 60 quái cả map; không nằm trong sương lúc vừa mở nếu còn kịp tới; mở map thấy được chỗ hầm mộ, lò rèn.

## Chia việc
**ĐỒ** giữ: `src/server/{DiaDiem,Loot,Kho}.luau`, `src/shared/{DiaDiemLogic,LootLogic,Weapons,ArtNames}.luau`, `src/shared/Chu/{DiaDiem,Do}.luau`, `src/shared/Lang.luau`, `src/client/{LootView,BagUi,FogView,AmThanh}.luau`, `default.project.json`, `art/DiaDiem.rbxm` (mới), `tools/tao-dia-diem.mjs`, `tests/{dia-diem,loot}.spec.luau`, `tests/dia-diem.mjs`, `src/server/AutoTest_chayMo.luau`, `docs/huong-dan-do-hoa.md`.
Làm: đá mài, chìa khóa, lò rèn, cửa hầm mộ, thưởng, chỗ đặt, dấu trên bản đồ, chữ, tiếng.

**QUÁI** giữ: `src/server/{SuKien,Mobs,Run,Fight,ChongHack}.luau`, `src/shared/{SuKienLogic,MobConfig,MobLogic,MobPoses,RunConfig}.luau`, `src/shared/Chu/{SuKien,Quai}.luau`, `src/client/{MobView,RunView,Hud,Main.client,AutoTestClient,SuKienView}.luau`, `art/SuKien.rbxm` (mới, gồm kẻ canh mộ, xe tang, kẻ săn), `tools/tao-su-kien.mjs`, `tests/{su-kien,mobs,mobs-de,mobs-kho}.spec.luau`, `src/server/AutoTest_chaySK.luau`.
Làm: 3 kẻ canh mộ, 3 sự kiện, gọi `DiaDiem` theo nhịp ngày.

## Chỗ nối (hai bên giữ đúng tên)
- `Mobs.spawn(kind: string, x, y, z, opt)` → `m | nil`. `opt = { bac = 1..3, elite = bool?, leash = số?, target = Player?, onDead = (m, info) -> ()? }`. Chết thì `Loot.mobDead(info)` vẫn chạy như thường; `info.rieng = true` với quái gọi bằng `spawn` để khỏi rơi đồ hai lần. (QUÁI viết)
- `Mobs.remove(m)`: xóa êm, không tính mạng. (QUÁI viết)
- Tên kẻ canh mộ: `CanhMoBua`, `CanhMoKiem`, `CanhMoDen`. (QUÁI viết, ĐỒ gọi)
- `DiaDiem.start(seed, day, teamSize)`, `DiaDiem.stop()`, `DiaDiem.step(now, dt)`: `Run` gọi. (ĐỒ viết, QUÁI cắm vào `Run`)
- `Loot.reward(players: {Player}, seed, bac: number)`: mở bảng chọn 1 trong 3. `Loot.stone(p, n)`: cho đá mài. `Loot.chest(x, y, z, bac)`: đặt rương mở được 1 lần, tự dọn khi hết ngày. `Loot.souls(p, n)`. (ĐỒ viết, QUÁI gọi)
- `SuKien.start(seed, day, teamSize)`, `SuKien.stop()`, `SuKien.step(now, dt)`. (QUÁI viết và cắm)
- Bên kia chưa có hàm thì tự làm hàm giả trong bản chép test của mình, đừng sửa file của nhau.
