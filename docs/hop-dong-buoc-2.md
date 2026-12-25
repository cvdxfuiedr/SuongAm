# Hợp đồng bước 2: chạy sương

Bước 2 = 1 ngày farm trên map 600 stud, sương thu 2 lần về sân boss, rồi đánh Kẻ Gác Chuông. Thiết kế gốc: `docs/thiet-ke.md` mục 3, 5, 6, 8.
File này chốt tên, API và chỗ của từng phần để nhiều người làm song song.

## Luật chung
- Luau, tab, comment tiếng Việt ngắn. Không đưa tên riêng, hình, map, số liệu của game khác vào. Bối cảnh trung cổ u tối, **không** kiểu Việt Nam.
- Luật thuần để ở `src/shared/*Logic.luau`, `*Config.luau`, chạy được bằng luau CLI (`local X = script and require(script.Parent.X) or require("./X")`), có `tests/<tên>.spec.luau` theo kiểu `tests/combat.spec.luau`.
- Mốc giờ: `workspace:GetServerTimeNow()` ở cả server lẫn client.
- Chữ hiện ra màn hình: thêm vào file `src/shared/Chu/<phần>.luau` (đủ `vi`, `en`), lấy bằng `Lang.get(KEY, ...)`. Chữ cố định dùng `Hud.say(label, KEY)`. Thông báo giữa màn dùng `Hud.banner(chữ, giây, màu)`, tên KEY bắt đầu bằng `B_` để autotest đo tràn chữ.
- Màu: `Theme.luau`, cần màu mới thì báo tích hợp, tạm để trong file mình.
- Đồ họa lấy theo tên từ `ReplicatedStorage.DoHoa` / `workspace.BanDo` (xem `ArtNames.luau`), **thiếu thì vẫn chạy** (khối xám hoặc bỏ qua, `warn` 1 lần).
- Client không được quyết định máu, đồ, tiền. Server kiểm mọi thứ client gửi: kiểu dữ liệu, khoảng cách, tần suất.
- Điện thoại: màn nhỏ nhất 667×317 (đã trừ thanh trên). Nút ≥ 44 px, chữ vừa khung cả 2 thứ tiếng.
- Mục tiêu 30 khung/giây trên máy tầm trung: không tạo/hủy Instance mỗi khung, không Raycast hàng loạt mỗi khung.

## Toạ độ
- Mặt đất chung của map ở y = 0. Tâm map là khối `BanDo.Moc.TamBanDo`, đặt ở (0, 0, 700). Map vuông, nửa cạnh 300.
- Quái, sương, đồ: dùng **toạ độ thế giới** (x, z).
- `workspace.SanDau` (sân boss) được server dời tới 1 trong 3 mốc `SanBoss1..3` lúc bắt đầu trận.

## Mốc trong `BanDo.Moc` (khối tàng hình, tên không trùng)
| Tên | Là gì | Attribute |
|---|---|---|
| `TamBanDo` | tâm map | |
| `SanBoss1..3` | chỗ đặt sân boss, cần nền phẳng 160 × 150 (tâm lệch về -Z 10), mốc ở y = 0,2 | |
| `XuatPhat1..4` | chỗ đội bắt đầu, gần rìa map | |
| `TruChuong1..5` | trụ chuông (lên cấp, hồi bình) | |
| `NhaNguyen1..2` | nhà nguyện (+1 bình máu) | |
| `Trai1..8` | bãi quái | `Bac` 1-3, `Linh`, `Cho`, `Xa` = số con mỗi loại, `TinhNhue` = true nếu có đội trưởng |
| `Ruong1..14` | rương | `Bac` 1-3 |

Trụ, nhà nguyện, rương là **mẫu trong `art/DoVat.rbxm`**, server nhân bản tới mốc. Map không dựng sẵn mấy thứ đó.

## Server: mỗi phần là 1 module
`Fight.luau` (chiến đấu) và `Run.luau` (nhịp trận) do bên tích hợp viết. Các module kia chỉ được gọi, không tự nghe Heartbeat, không tự nghe PlayerAdded.

```lua
api = {
	net = Folder,                 -- ReplicatedStorage.Mang, tạo remote của mình trong này lúc init
	clock = function() -> number,
	players = function() -> { { player, root = BasePart, x, y, z, dead = bool, f = fighter } }, -- chỉ người có nhân vật
	fighter = function(player) -> f?,       -- f.hp, f.hpMax, f.flasks, f.dead, f.mods
	hurt = function(player, amount, why),   -- mất máu không né được (sương). Có thể làm chết
	heal = function(player, amount),
	setMods = function(player, mods),       -- thay toàn bộ chỉ số, tự gửi cho client
	setFlasks = function(player, n),
	addStrike = function({ s, test, damage, world = true, onParry = function(player, now) end }), -- đòn của quái, xem dưới
	inCombat = function(player) -> bool,
	rand = function() -> number,
}
```

### Sương: `server/Fog.luau` + `shared/FogLogic.luau` + `client/FogView.luau`
- `FogLogic.plan(seed, center{x,z}, bossSite{x,z}) -> plan` (2 vòng, vòng 1 chứa trọn vòng 2, nằm trong map; số ở `RunConfig`)
- `FogLogic.at(plan, t) -> { x, z, r, next = { x, z, r }?, stage = "open|warn|shrink|hold|night", till = giây còn tới mốc kế }` với t = giây từ đầu ngày
- `FogLogic.outside(state, x, z) -> khoảng cách ra ngoài (âm = trong)`, `FogLogic.pain(giây trong sương) -> tỉ lệ máu tối đa mỗi giây`
- `Fog.init(api)`, `Fog.start(plan, startAt)`, `Fog.stop()`, `Fog.step(now, dt)`: trừ máu 2 lần mỗi giây, gửi plan cho client (cả người vào sau: `Fog.sync(player)`), `Fog.state(now)`
- `FogView.start(ctx)`, `FogView.step(now, dt)`: tường sương, viền màn hình, mũi tên + khoảng cách, đồng hồ, bản đồ nhỏ, tiếng chuông báo

### Quái: `server/Mobs.luau` + `shared/MobConfig|MobLogic|MobPoses.luau` + `client/MobView.luau`
- `Mobs.init(api)`, `Mobs.start(seed, moc: Folder, teamSize)`, `Mobs.clear()`, `Mobs.step(now, dt)`, `Mobs.sync(player)`
- `Mobs.hit(player, x, y, z, lookX, lookZ, range, minDot, damage, poise, now, maxTargets) -> { { id, dealt, dead, x, y, z } }`: người chơi chém, server gọi
- `Mobs.onDead = function(info{ id, kind, elite, bac, x, y, z, by = player })` gán từ ngoài
- `Mobs.engaged(player) -> bool`: có con đang đuổi người này không
- `Mobs.list() -> { [id] = mob }` cho autotest
- Đòn quái: gọi `api.addStrike({ s = { name, t, x, z, yaw, y, cfg = { shape, range, half, speed } }, test = MobLogic.testStrike, damage = n, world = true })` đúng lúc đòn ra. `test(s, evalT, px, pz, airborne, prevT, fromX, fromZ) -> "wait|miss|jump|hit", lúc chạm` cùng kiểu `BossLogic.testStrike` (dùng lại được, nó nhận `s.cfg`). Fight tự lo né, đỡ, độ trễ.
- `MobView.start(ctx)`, `MobView.step(now, dt)`, `MobView.nearest(pos: Vector3, range: number, look: Vector3?) -> { id, pos: Vector3, radius }?`, `MobView.get(id) -> { pos, radius, dead }?`, `MobView.flinch(id, now)`

### Đồ và cấp: `server/Loot.luau` + `shared/Weapons|LootLogic|LevelLogic.luau` + `client/LootView.luau`, `client/BagUi.luau`
- `Loot.init(api)`, `Loot.join(player)`, `Loot.leave(player)`, `Loot.start(seed, moc: Folder)` (dựng rương, trụ, nhà nguyện; xóa đồ và cấp của trận cũ), `Loot.clear()`, `Loot.step(now, dt)`, `Loot.sync(player)`
- `Loot.mobDead(info)`, `Loot.died(player, x, y, z)`: tụt 1 cấp, rơi hết Đốm Sáng, nhặt lại được 1 lần
- `Loot.nextWeapon(player)`: đổi vũ khí đang cầm. `Loot.summary(player) -> { level, souls, kills, weapons }` cho bảng tổng kết
- `Loot.onWeapon = function(player, weaponId)` gán từ ngoài: Fight thay hình vũ khí trên tay
- Đứng gần trụ chuông: xem `Loot.nearestBell(x, z, ok?: (x, z) -> bool) -> { x, y, z }?` (chỗ hồi sinh)
- `mods = { hpMax = 300, dmg = 1, poise = 1, stamina = 1 (tốc độ hồi), dodge = 1 (giá né), cut = 0 (giảm sát thương nhận 0..0.5), heal = 0 (máu hồi mỗi mạng hạ), speed = 1, souls = 1, flasks = 3, weapon = "ChuyDai" }`. `LootLogic.mods(state) -> mods` là hàm thuần.
- `Weapons[id] = { LIGHT = { 3 đòn }, HEAVY = {...}, range = { light, heavy }, targets = { light, heavy } }`, trường mỗi đòn giống `CombatConfig.LIGHT`. `ChuyDai` phải **giữ nguyên** số trong `CombatConfig` (số đã cân với boss).
- `LootView.start(ctx)`, `LootView.step(now, dt)`, `BagUi.start(ctx)`

## Client
```lua
ctx = { Net, Hud, Fx, Theme, Lang, me = LocalPlayer, now = Net.now, root = function() -> HumanoidRootPart? }
```
- Nói chuyện với server: `Net.channel(tên)` trả về `{ send(...), on(fn) }`, tự giả lập trễ. Đừng nối thẳng RemoteEvent. Nối `on` **ngay trong `start`** rồi gửi `"san sang"` để server `sync`.
- `Hud.new, Hud.text, Hud.say, Hud.bar, Hud.rgb, Hud.root, Hud.banner`. Mọi thứ trên màn đặt trong `Hud.root`.

## Chỗ trên màn hình (điểm ảnh, gốc trên trái, màn nhỏ nhất 667×317)
| Vùng | Của ai |
|---|---|
| Trên trái, y 0-66, rộng 24% | Máu, thể lực, bình (có sẵn) |
| Trên trái, x 12, y 68-118 | Đồ và cấp: cấp + Đốm Sáng, nút TÚI 44 px |
| Trên giữa, rộng 42%, y 6-50 | Ngày: đồng hồ sương. Có boss: thanh máu boss (sương tự ẩn khi `workspace:GetAttribute("CoBoss")`) |
| Trên phải, 100×100, cách mép 8 | Bản đồ nhỏ |
| Dưới phải | Nút đánh, né... (có sẵn) |
| Dưới trái | Cần di chuyển của Roblox, để trống |
| Giữa màn | Banner (34% chiều cao), mũi tên sương quanh nhân vật |
| Bảng túi đồ, chọn thưởng, trụ chuông | Phủ giữa màn, chừa mép 8 px, luôn có nút đóng ≥ 44 px |

## Khi làm
- Chỉ sửa file của mình. Cần đổi file người khác thì ghi vào báo cáo cuối.
- **Không** mở Studio, không chạy `tools/build.ps1` hay `autotest.ps1`, không commit, không cài thêm gì. Kiểm bằng `D:\tools\luau\luau-compile.exe --binary <file>` (đổ ra null) và `D:\tools\luau\luau.exe tests/<của mình>.spec.luau`.
- Script đo/mô phỏng phải xong trong khoảng 1 phút. File tạm để ở `D:\RobloxGames\SuongAm\tmp\<phần>\`, không ghi ổ C.
