# Map 1: boss đổi hình theo trạng thái

Làm 29/12/2026. Ảnh trong `docs/anh-map1/`: `66-ke-gac-chuong-pha-2.jpg`, `67-chuong-nut.jpg`, `68-boss-nho-vo-giap.jpg`.

**Chưa nối vào game.** Hình nằm ở file mới `art/Map1_BossVo.rbxm` (6,5 MB), không đè file cũ. Chưa nối thì game vẫn dùng hình cũ, không hỏng gì. Không đổi máu, sát thương hay chiêu.

## Có những gì

| Con | Trạng thái | Đổi thế nào |
|---|---|---|
| `KeGacChuong` | `pha1`, `pha2` | Pha 2: choàng rách cháy, vạt trước cháy, giáp ngực toác lộ than |
| `KeGacChuong` | `chuong0` đến `chuong3` | Chuông trên lưỡi hái: lành, một vết nứt mỗi mặt, nứt to và mẻ miệng, vỡ toác |
| `VuaGiaSat` | `lanh`, `vo` | Gãy vương miện, vỡ vai trái, ngực thủng, rách choàng |
| `KySiGiao` | `lanh`, `vo` | Mất cánh tay trái, vỡ mũ và nửa mặt nạ, nứt ngực, mẻ vai |
| `CaiNgucXich` | `lanh`, `vo` | Lồng trên đầu bung nửa, cửa ngục gãy song ngoài, rách áo |
| `KhongLoDa` | `lanh`, `vo` | Gãy cột đá trên lưng, mẻ đầu và vai, ngực nứt đỏ, vỡ cẳng tay phải |
| `DoTe` | `lanh`, `vo` | Rách nửa bao trùm đầu, rách tay áo và tạp dề |
| `CanhMoBua` | `lanh`, `vo` | Gãy bia mộ sau lưng, mất đá vai trái, lộ nửa mặt |

## Quy ước

- Tên bộ phận và `Khop` giống hệt file cũ, nên dáng và chiêu không phải sửa.
- Khối có thuộc tính `Hien` (chuỗi) chỉ hiện khi đúng trạng thái đó. Khối không có `Hien` thì luôn hiện.
- Kẻ Gác Chuông có hai nhóm chạy riêng: `pha…` và `chuong…`. Lúc nào cũng có đúng một trạng thái của mỗi nhóm.
- **Phải lọc `Hien` rồi mới dùng file này.** Không lọc thì bản lành và bản vỡ hiện chồng lên nhau.

## Bên code cần nối

1. `default.project.json`: thêm mục `Map1_BossVo` cạnh `Map1_Trum`, kiểu `optional` như các file kia.
2. `BossView`: tìm hình ở `Map1_BossVo` trước `Map1_Trum`. Trong `newBody`, lưu `p:GetAttribute("Hien")` cạnh `g.offs`. Ở vòng đặt khối, khối có `Hien` khác trạng thái hiện tại thì đưa ra `AWAY`, như cách `LaoTuong` cất binh khí.
   - Nhóm pha: `"pha" .. V.pha`.
   - Nhóm chuông: bắt đầu `chuong0`; sự kiện `chuong` có `n` thì đổi sang `"chuong" .. n`.
   - Gõ đủ ba lần, máy chủ đếm lại từ 0 và chuông còn ngân được lần nữa (`lan = 2`). Lần đầu nên để `chuong3` suốt lúc choáng rồi về `chuong0`. Lần thứ hai nên giữ `chuong3` tới hết trận, để người chơi biết đánh chuông không còn tác dụng.
   - Trận mới, boss mới: về `pha1` và `chuong0`.
3. `MobView.protoOf`: thêm `Map1_BossVo` vào đầu danh sách thư mục. `makeBody` lưu `Hien` theo từng khối, vòng đặt khối cất khối sai trạng thái ra xa.
   - `vo` khi `r.hp <= 0.5`, còn lại `lanh`. `r.hp` ở máy khách đã là tỉ lệ 0 đến 1. Mức 0,5 là số tạm.
   - Dùng cách dời khối, đừng dùng `Transparency`: `body.clear` đang giữ độ trong để làm mờ lúc chết.
4. Nên có một tiếng vỡ và ít mảnh bay lúc đổi hình. `VoSanh`, `ReNo` có sẵn, dùng tạm được.

## Đã kiểm và chưa kiểm

- `kiem-boss-vo`: 1.612 mục, không hỏng. Đủ bộ phận, `Khop` trùng, bản lành trùng bản gốc (cả khối lượng), bản vỡ không phình ra ngoài, không khối nào chặn người, 368 khối gộp đều có lưới.
- Đã xem ảnh từng con trước và sau.
- **Chưa thử:** trong trận thật, trên điện thoại, và lúc boss đang ra đòn.

## Dựng lại

Place nhẹ, không cần mở `XemMap1`. Tạo `tmp/XemBoss1.project.json` có `ServerStorage.Map1_Trum` và `ServerStorage.Map1_Quai2` trỏ vào hai file `art/` cùng tên. **Lấy `Map1_Quai2` của nhánh `map1-ban-cuoi`**, bản ở `do-hoa` thiếu bốn con.

    rojo build tmp/XemBoss1.project.json -o XemBoss1.rbxlx
    LUU=1 node tools/map1/dung.mjs XemBoss1 boss-vo,kiem-boss-vo
    node tools/tach-quai.mjs XemBoss1.rbxlx Map1_BossVo art/Map1_BossVo.rbxm

Xem từng con: đặt thuộc tính `XemVo` cho `workspace.Map1` rồi chạy phần `boss-vo-xem`, cách ghi nằm ở đầu file đó. Sửa hình boss gốc thì phải chạy lại phần này, vì bản vỡ được cắt từ bản gốc.
