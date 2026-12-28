# Đo người chơi, trận ngắn, vào lại sau rớt mạng

Nhánh `tran-ngan`, cắt từ `co-quan` (57d8810). Ba món, mỗi món một commit. Trận đủ không đổi số nào.

## 1. Đo người chơi

- Code: `src/server/DoLuong.luau` (nghe tin và gửi), `DoLuongLogic.luau` (bước nào, tên gì). Dùng AnalyticsService của Roblox.
- Xem số ở Creator Hub, mục Analytics. **Trong Studio thì Roblox không ghi**, chỉ game đã đăng mới có số.
- Đã đăng rồi thì đừng đổi tên hay số thứ tự các bước, chỉ thêm vào cuối.

| Tên trên bảng | Đo gì |
|---|---|
| Người mới (onboarding) | Vào sảnh, bắt đầu trận, hạ quái đầu, mở rương đầu, qua đêm đầu. Mỗi người chỉ tính lần đầu |
| Phễu `TranDu` | Bắt đầu, quái đầu, rương đầu, qua đêm 1, qua đêm 2, hạ trùm |
| Phễu `TranNgan` | Bắt đầu, quái đầu, rương đầu, hạ trùm |
| `KetTran` | Trận dài mấy phút; thắng, hay thua đêm mấy trước boss nào |
| `RoiGame` | Thoát ở phút mấy, chặng nào |
| `VaoLai` | Vắng mấy giây, cả đội cùng vắng hay còn đồng đội |

Kèm theo: loại trận, cỡ đội, bậc Sương Đặc. Không gửi tên, mã người chơi hay chữ người chơi gõ. Gửi hỏng thì chỉ in một dòng cảnh báo, trận chạy tiếp.

## 2. Trận ngắn

Ở sảnh có hai nút TRẬN ĐỦ, TRẬN NGẮN ngay dưới dòng "bước vào vòng sáng". Ai bấm cũng được, cả đội dùng chung. Cổng còn 5 giây thì khóa. Lựa chọn giữ qua các trận.

Mọi số ở `src/shared/TranNganLogic.luau`:

| Số | Trận ngắn | Trận đủ |
|---|---|---|
| Một ngày | 780 giây | 900 giây |
| Vòng 1: báo, thu, xong | 180, 210, 390 | 240, 270, 450 |
| Vòng 2: báo, thu, xong | 540, 570, 720 | 630, 660, 840 |
| Đốm Sáng | nhân 1,6 | 1 |
| Rương | tốt hơn 1 bậc (tối đa 3) | theo ngày |
| Trùm, hệ số máu | Kẻ Gác Chuông 2,4; Cặp Chó Xích 2,4; Cổ Thụ Tro 1,15; Quỷ Đá Gọi Bão 1,1 | theo đêm |
| Thắng | 55 xu, 75% có 1 mảnh kính (dâng Vật Tế thì chắc chắn) | 150 xu, 2 mảnh |
| Thua | 8 xu | 10 xu trở lên |

- Trùm chọn ở bia đá không ra ở trận ngắn. Thắng trận ngắn không mở bậc Sương Đặc, không tính là hạ trùm cuối. Bậc Sương Đặc đang chọn vẫn có tác dụng.
- Có mặt chưa tới nửa trận thì chỉ nhận mức thua, để khỏi vào ké lúc boss sắp chết.
- Mỗi trận nhiều nhất một sự kiện, dời về lúc sương đứng yên.

Mô phỏng (đánh khá):

| Đội | Vào đêm | Đánh trùm | Thắng |
|---|---|---|---|
| 1 người | cấp 9, máu 457 | 78 tới 95 giây | 100% |
| 2 người | cấp 10, máu 473 | 91 tới 105 giây | 98 tới 100% |
| 3 người | cấp 10, máu 481 | 97 tới 116 giây | 98 tới 100% |

Trận khoảng 15 phút, thêm 4 phút ở sảnh là 19 phút. Xu và mảnh kính mỗi phút đều thấp hơn trận đủ ở cả 6 bậc (`tests/tran-ngan.spec.luau` so từng mục).

## 3. Vào lại sau rớt mạng

Chỉ trong **cùng một server**. Luật ở `src/shared/VaoLaiLogic.luau`, server ở `src/server/VaoLai.luau`. Client không gửi gì, server tự nhớ theo mã người chơi.

- Còn đồng đội: trận chạy tiếp, vào lại có đủ cấp, đồ, Đốm Sáng, máu, bình như lúc rời.
- Cả đội vắng: trận đứng yên tối đa 300 giây. Vào lại thì giờ của ngày, chiêu, trại nghỉ dời theo. Đang đánh boss thì boss giữ nguyên máu, đứng yên 4 giây.
- Đứng ở trụ chuông gần chỗ cũ, trong vòng sáng. Ban đêm thì trong sân boss.
- Trận xong lúc đang vắng: thưởng của những đêm đã qua được cất, vào lại trong 300 giây thì nhận.
- Quá hạn, hoặc người ngoài đội vào lúc trận đang giữ: bỏ trận cũ, về sảnh.

Chống lợi dụng: máu, bình không hồi. Rời lúc quái đang đuổi hoặc trong sương thì tha 2 lần mỗi trận, từ lần 3 tính như chết (tụt cấp, rơi Đốm Sáng). Rời lúc đang gục ban ngày thì tính là chết như trước.

### Chưa làm được: người chơi một mình

Roblox tự chọn server khi bấm Chơi lại, và có thể tắt server trống. Nên chơi một mình mà rớt mạng thì **không chắc** về lại được server cũ. Phương án, chưa làm, cần sếp và bạn code duyệt:

1. Lúc rời, ghi vào MemoryStore: mã người chơi, mã server (`game.JobId`), hạn 5 phút.
2. Lúc vào game, thấy còn hạn mà đang ở server khác thì hỏi "Về trận cũ?", đồng ý thì `TeleportService:TeleportAsync` với `TeleportOptions.ServerInstanceId`. Server cũ đầy hoặc đã tắt thì ở lại sảnh.
3. Muốn chắc cho cả người chơi một mình thì phải lưu cả trận (cấp, đồ, ngày, giờ, boss) ra ngoài server rồi dựng lại. Việc này lớn, nên để sau.

Chỉ thử được trên game đã đăng, Studio không dịch chuyển được.

## File cũ đã sửa, nhờ bạn code duyệt

Xem từng dòng: `git diff 57d8810 tran-ngan -- <file>`.

| File | Sửa gì |
|---|---|
| `src/server/Run.luau` | `setStage` báo cho DoLuong và gửi cờ `ngan`; `startDay` đổi nhịp sương; `startMatch` chốt loại trận; `night` chọn trùm; `result` tách hàm `thuong`; `finish` thắng sau đêm 1; thêm `xoa`, `Run.doi`; `step` lấy giờ tối từ kế hoạch sương và giữ trận khi vắng người; `onJoin`, `spawnAt` gọi VaoLai |
| `src/server/Fight.luau` | `forget` hỏi VaoLai trước khi cất người và khi hết người; thêm `Fight.drop`, `Fight.resume`; `onPlayer` nhớ `selfAt`; mở `Fight.leave`, `Fight.enter` cho bài thử |
| `src/server/Loot.luau` | `Loot.dom`, `Loot.ruong` (trận đủ là 1 và 0); `Loot.onOpen`; cờ `back` và `Loot.back` |
| `src/server/Sanh.luau` | Đọc xong kho thì không đổi nhân vật của người vừa vào lại (đổi là mất đồ); `given` đưa ra ngoài hàm |
| `src/server/SuKien.luau` | Giờ tối lấy từ kế hoạch sương; lọc sự kiện cho trận ngắn; thêm `SuKien.doi` |
| `src/server/Main.server.luau` | 1 dòng bật DoLuong |
| `src/client/Main.client.luau` | 3 dòng gắn `TranView` |
| `src/client/RunView.luau` | 3 dòng: chữ bảng tổng kết của trận ngắn |
| `src/shared/Chu/Sanh.luau` | Gộp chữ từ `Chu/TranNgan`, `Chu/VaoLai` |
| `tests/lib/sim-nhip.luau` | Tham số `ngan`, bỏ trống thì như cũ |

## Cách thử

- Luật: `tests/do-luong`, `tran-ngan`, `tran-ngan-boss`, `vao-lai` (`.spec.luau`), hoặc chạy hết bằng `tools\build.ps1`.
- Studio: `tools\autotest.ps1 -Phan tranDoLuong`, `-Phan tranNgan`, `-Phan tranVaoLai`, đều `-TimeoutSec 240`.

Đã chạy trên bản cuối: 70 bài luật đều qua; `tranDoLuong` 18/18, `tranNgan` 40/40, `tranVaoLai` 29/29. Bài cũ `tranKho`, `tranB`, `tranC`, `tranMoi`, `chaySK`, `chayNap`, `chayDo9` đều qua ở bản gần cuối, trước lần sửa sự kiện, trụ chuông và giờ có mặt.

Chưa thử được:

- **Hai người thật** (`-Nguoi 2`): máy khách thứ hai không vào được trên máy này, bản gốc `co-quan` cũng vậy. Phần còn đồng đội trong trận lúc mình rớt mạng mới chỉ soi code.
- Điện thoại thật, rớt mạng thật, và số đo trên Creator Hub (cần game đã đăng).
- `chayUi` có 2 mục hỏng, bản gốc `co-quan` hỏng y hệt.
