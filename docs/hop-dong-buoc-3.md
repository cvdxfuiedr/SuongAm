# Hợp đồng bước 3: co-op 1-3 người, gục và cứu

Nối tiếp `docs/hop-dong-buoc-2.md` (luật chung, toạ độ, chỗ trên màn hình vẫn giữ nguyên). Thiết kế gốc: `docs/thiet-ke.md` mục 5.

## Luật
Số ở `src/shared/DownLogic.luau`.

| Lúc | Chuyện gì |
|---|---|
| Ban ngày, còn đồng đội đứng | Hết máu thì **gục**: bò chậm, chờ cứu 20 giây (nằm trong sương thì đếm nhanh gấp đôi) |
| Ban ngày, không còn ai đứng (chơi một mình, hoặc người cuối cùng vừa gục) | Cả đội **chết hẳn** ngay |
| Ban ngày, hết giờ chờ | Chết hẳn |
| Ban đêm | Gục, không đếm giờ. Cả đội cùng gục là thua |
| Ban đêm, chơi một mình | Mỗi đêm 1 lần: gục xong 3 giây tự dậy |

- Chết hẳn ban ngày = như bước 2: tụt 1 cấp, rơi Đốm Sáng, 4 giây sau dậy ở trụ chuông.
- Cứu: **đánh vào người đang gục**. Mỗi đòn trúng cộng điểm (`GAIN`), đủ `NEED` thì dậy với 50% máu, không trúng đòn trong 1,5 giây. Bình máu giữ nguyên số đang có.
- Đánh trúng cả địch lẫn đồng đội trong 1 cú vung thì tính cả hai. Đồng đội không bao giờ mất máu vì mình.
- Số lần gục đếm trong cả trận. Dùng trụ chuông thì về 0. Đêm xuống, trận mới: về 0.
- Nhân vật mất (Reset, rơi khỏi map) ban ngày: chết hẳn. Ban đêm: nạp lại xong thì ở trạng thái gục, không được đầy máu miễn phí.
- Rời game rồi vào lại trong cùng một trận: giữ cấp, đồ, Đốm Sáng, số lần gục. Đang gục mà thoát thì vào lại vẫn gục (ban đêm) hoặc tính là chết hẳn (ban ngày).
- Thắng boss thì người đang gục tự đứng dậy. Bạn rời game lúc mình đang gục ban đêm thì được dùng lượt tự dậy.
- Vào lại cùng trận giữ cả máu và số bình. Gục ban ngày mà thoát thì bị phạt như chết hẳn ngay lúc thoát.

## Trạng thái trên server
`f.dead = true` vẫn nghĩa là **không đứng** (gồm cả gục lẫn chết hẳn): boss, quái, sương, đồ bỏ qua người đó như cũ. Đang gục thì có thêm `d.down` (bảng của `DownLogic`) trong `fighters[p]`.

## Server báo cho client
Thuộc tính trên `Player` (ai cũng đọc được, người vào sau cũng thấy):

| Tên | Kiểu | Ý nghĩa |
|---|---|---|
| `Mau`, `MauMax` | số | máu, máu tối đa |
| `Cap` | số | cấp |
| `Guc` | bool | không đứng (gục hoặc chết hẳn). Đã có |
| `ChoCuu` | bool | đang gục, chờ cứu |
| `CuuDiem` | 0..1 | thanh cứu. Cập nhật tối đa 5 lần/giây |
| `CuuHet` | số | mốc giờ server sẽ chết hẳn. 0 = không đếm giờ. Nằm trong sương thì server đẩy mốc này lại gần |

Sự kiện qua `Net.onEvent`:
- `"me"` thêm trường: `down = true` lúc vừa gục | `died = true` lúc vừa chết hẳn | `wake = true` lúc được gọi dậy (kèm `hp, stamina, flasks`; `mods` giữ nguyên). Các trường cũ không đổi.
- `"rescue"`, `{ userId = người nằm, by = userId người đánh, done = bool }`: mỗi đòn cứu trúng. `by = 0` khi tự dậy.
- `"run"` chặng `"wake"` (dậy ở trụ chuông) giữ như cũ.

## Chia file
| Ai | File |
|---|---|
| **Server** | `src/server/{Fight,Run,Loot,Mobs,Fog}.luau`, `src/shared/{DownLogic,CombatLogic,RunConfig,BossConfig,MobConfig,MobLogic}.luau`, `tests/{combat,mobs,loot,doi}.spec.luau` |
| **Client** | `src/client/*.luau` trừ `AutoTestClient.luau`; `src/shared/{Poses,Theme,TouchLayout,Lang}.luau`, `src/shared/Chu/Doi.luau` (mới), `tests/{lang,poses}.spec.luau` |
| **Tích hợp** | `AutoTest*.luau`, `tools/`, `docs/` |

Cần đổi file của bên kia thì ghi vào báo cáo cuối, đừng tự sửa. Client chỉ `require` DownLogic để đọc số.

## Client phải có
- `client/MateView.luau`: `start(ctx)`, `step(now, dt)`, `demo(on: boolean)` (bật cảnh xấu nhất để test đo tràn chữ: 2 đồng đội tên dài 20 ký tự, 1 người đang gục, và mình đang gục).
- Khung đồng đội: bên trái, x 12, từ y 122 xuống, tối đa 2 dòng, không quá y 178, không nhận bấm (`Active = false`). Tên, máu, đang gục thì đổi màu và hiện giây còn lại + thanh cứu.
- Dấu trên đầu đồng đội đang gục: nhìn xuyên tường, thấy từ xa, có thanh cứu, giây còn lại. Ở ngoài màn hình thì có mũi tên chỉ hướng ở mép màn.
- Mình đang gục: chữ + thanh cứu + giây còn lại ở giữa màn, thấp hơn banner, không che nút. Bò được bằng cần di chuyển, tốc độ `DownLogic.CRAWL`, máy quay tự do.
- Đánh cứu: không cần nút mới. Bấm Đánh / Nặng gần người đang gục thì tự xoay về họ, kể cả lúc đang khóa boss hay khóa quái, miễn là họ gần hơn địch. Gửi `yaw` như cũ.
