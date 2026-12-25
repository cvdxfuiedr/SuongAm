# Hợp đồng bước 4: một trận đủ (sảnh, 2 đêm, trùm cuối, phần thưởng)

Nối tiếp `hop-dong-buoc-2.md` (luật chung, api, toạ độ, chỗ trên màn) và `hop-dong-buoc-3.md` (gục và cứu). Thiết kế gốc: `thiet-ke.md` mục 2, 6, 9, 10.

## Nhịp một trận
| `Run.stage` | Là gì | Sang chặng sau khi |
|---|---|---|
| `wait` | server chưa có ai | có người |
| `lobby` | sảnh | mọi người đứng trong vòng cổng 5 giây (có người mà chưa đủ: 30 giây) |
| `day` (ngày 1, 2) | farm + sương thu | hết giờ |
| `dusk` | màn tối dần 0,7 giây | |
| `night` (đêm 1, 2, 3) | đánh boss của `NightConfig[đêm]` | thắng -> `dawn` (đêm 3 -> `result`), cả đội gục -> `result` |
| `dawn` | hạ boss xong, mỗi người chọn 1 trong 3 thưởng, 12 giây | hết giờ |
| `camp` (ngày 3) | trại nghỉ trước cổng sân trùm cuối: lái buôn + trụ chuông, không quái, không sương, 90 giây | hết giờ, hoặc mọi người bấm sẵn sàng |
| `result` | bảng tổng kết + thưởng mang về | 14 giây -> `lobby` |

- `Run.day` = 1..3 (đêm n thuộc ngày n). 3 ngày dùng 3 sân `SanBoss1..3` khác nhau, thứ tự theo seed.
- Cấp, đồ, bùa, bình thêm, Đốm Sáng đang cầm: **giữ qua ngày**. Số lần gục về 0 mỗi đêm (đã có). Rương, nhà nguyện, trại: làm mới mỗi ngày. Túi rơi chưa nhặt thì mất.
- Ngày 2: quái và rương lên bậc (`Bac` + 1, tối đa 3) và quái trâu, đau hơn thêm.
- Vào game giữa trận: vào thẳng trận như bước 3. Rời hết: về `wait`.
- Thời gian mỗi ngày vẫn 290 giây vì map mới có 600 stud. Cả trận khoảng 20 phút.
- Nút DEV: "Tới boss" = từ sảnh / ngày / bình minh / trại nhảy tới đêm kế; "Đánh lại" = về sảnh.
- `Run.skipLobby = true` (autotest cũ): vào thẳng ngày 1 như bước 3, hết trận thì vào trận mới luôn.

## Sự kiện `"run"` gửi client
`{ stage, day }` cho mọi chặng, thêm: `lobby` `{}` | `dawn` `{ boss, nextAt }` | `camp` `{ nextAt }` | `result` `{ won, day, night = số đêm đã qua 0..3, secs, rows = {{ name, level, kills, userId, xu, kinh = {mảnh}? }}, nextAt }`. `wake` như cũ.

## Boss
- Tên: `KeGacChuong` (đêm 1), `CoThuTro` (đêm 2), `NuHoangGuong` (trùm cuối). Bảng đêm ở `shared/NightConfig.luau`.
- `Fight.start(hpMult, bossId)`; không truyền tên thì là `KeGacChuong`. Client nhận `"fight", { maxHp, boss = bossId }`.
- `KeGacChuong` phải y như cũ: số, nhịp, kết quả mọi spec đang có không đổi.
- Chỉ số người chơi giả định lúc vào từng đêm: `NightConfig[i].who`. Bên Boss cân boss theo số này, bên Trận chỉnh kinh tế để người farm vừa phải đạt khoảng đó (±12%).
- Chữ: `BOSS_<id>` (tên), `B_WON_<id>` (hạ xong).

## Chia file
| Ai | File |
|---|---|
| **Boss** | `src/server/Fight.luau`; `src/shared/{BossConfig,BossLogic,NightConfig,CombatConfig,CombatLogic,DownLogic,Poses,ArtNames}.luau`, `src/shared/Boss/*` (mới), `src/shared/Chu/Boss.luau`; `src/client/{Main.client,BossView,PlayerView,Fx,Hud,MateView,Controls}.luau`; `tools/tao-boss.mjs` + `art/{CoThuTro,NuHoangGuong,HieuUngMoi}.rbxm` (mới); `tests/{combat,doi,poses}.spec.luau`, `tests/boss.spec.luau` (mới) |
| **Trận** | `src/server/{Run,Loot,Mobs,Fog,Main.server}.luau`, `src/server/{Sanh,Kho}.luau` (mới); `src/shared/{RunConfig,LootLogic,LevelLogic,MobConfig,MobLogic,FogLogic,Theme,TouchLayout,Lang}.luau`, `src/shared/KinhLogic.luau` (mới), `src/shared/Chu/{Do,Suong,Quai,Sanh}.luau`; `src/client/{SanhView,RunView,BagUi,LootView,FogView,MobView}.luau`; `tools/tao-sanh.mjs` + `art/{Sanh,DoVatMoi}.rbxm` (mới); `tests/{loot,mobs,fog,lang}.spec.luau`, `tests/{kinh,tran}.spec.luau` (mới) |
| **Tích hợp** | `AutoTest*.luau`, `docs/`, `default.project.json`, `tools/` còn lại |

Cần đổi file bên kia thì ghi vào báo cáo cuối, đừng tự sửa. Không ai sửa file đã có trong `art/`.

## Sảnh
- Model `workspace.Sanh` từ `art/Sanh.rbxm`: `Moc` (khối tàng hình) + `Hinh`. Tâm ở (0, 0, -900), mặt sân y = 0. Mốc: `TamSanh`, `DiemVao`, `CongTran` (vòng lên đường), `LoKinh` (lò kính), `NguoiRom` (người rơm tập đánh), `BiaDa` (bảng kỷ lục). Thiếu file thì tự dựng nền xám.
- Trong sảnh `Fight` ở trạng thái `roam`, `Fight.mobs` trỏ tạm vào người rơm (`hit`, `engaged` cùng kiểu với `Mobs`).

## Thưởng mang về (lưu DataStore, `server/Kho.luau`)
- **Xu Cổ** theo số đêm đã qua, thua vẫn có. **Mảnh Kính Màu**: 1-3 hiệu ứng nhỏ, đeo tối đa 3 mảnh, chỉ thay ở sảnh, có tác dụng từ đầu trận. Tổng 3 mảnh tốt nhất không quá khoảng 10-12% sức mạnh.
- Xu dùng thổi mảnh mới ở lò kính, mảnh thừa nấu lại thành xu. Xu không mua được bằng Robux.
- Giới hạn 40 mảnh. Không đọc được dữ liệu thì cho chơi nhưng KHÔNG ghi đè. Rời game, hết trận, đổi đồ thì lưu.
