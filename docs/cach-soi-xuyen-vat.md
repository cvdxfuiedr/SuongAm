# Bộ soi xuyên vật thể: cách dùng (bản 01/01/2027)
Bản chuẩn: nhánh `map2-sua-quet-cheo`, `tools/` (đổi số map cho hợp). Chép về nhánh của mình rồi chạy, đừng sửa chung thư mục này.
1. Mở place trong Studio, chờ hiện trong danh sách MCP rồi mới chạy. `<cs>` là tên cửa sổ không đuôi, `<n>` là số map.
2. Soi đứng: `MANH=a.json node tools/kiem-be-mat.mjs <cs> <n> tools/map<n>/bo-cuc.json`. Soi tầm nhảy: thêm `NHAY=3`, rồi `NHAY=6`. Mỗi lượt khoảng 8 phút.
3. Gộp vào bảng sửa: `MAP=<n> node tools/gop-be-mat.mjs a.json tools/map<n>/be-mat.json tools/map<n>/be-mat.json`.
4. Dựng: chép `tools/map2/va-be-mat.luau` vào `tools/map<n>/`, chạy `dung.mjs <cs> va-be-mat`, LUÔN sau cùng. Cần `timeout: 890` trong `tools/map1/dung.mjs`.
5. Nhân vật đâm mọi khuôn: `HAT=7 node tools/kiem-dam-het.mjs <cs> <n> ra.txt [chỗ.cho]`, 20 tới 30 phút. Mảnh lọt ra `ra-manh.json`, đưa lại vào bước 3.
6. Lặp 2 tới 5. Sau mỗi lần dựng chạy `kiem-chat`, người máy hai chiều, phòng ẩn: khối mới dễ bít lối.
7. `kiem-be-mat-bo-qua.json`: loại được bỏ qua kèm lý do. `kiem-be-mat-giu.json`: khối phải giữ (bậc thang, bịt kẽ hầm).
8. Đầu người chơi không va chạm; người máy phải tắt va chạm ở đầu (`tools/map2/mau-nguoi.luau`).
9. Đồ phá được không được có khối chặn cố định. `va-be-mat` nhận theo thẻ `CoQuan_`, `Map<n>_`, `PhongAn_`; map có thẻ khác thì thêm vào bảng `PHA`.
10. Giới hạn: khuôn không có chỗ đứng quanh thì không đâm được (đọc dòng đầu tệp ra); chưa thử công cụ đâm bằng lỗi cố tình.

Thêm sau khi đọc bẫy của Map 3: `mo.ps1` nay qua khóa SuongAmMoStudio, chờ RAM 9 GB và dưới ba cửa sổ; `ap.sh` chờ 110 giây rồi mới lưu; khối vá tên `ChanHinh` chứ không phải `Chan`; `bay1.luau` đếm chỗ trống bị code sinh quái coi là kín vì hộp bao rỗng (chạy trên bản gốc và bản vá rồi so).

Dò gờ trên cao (02/01/2027): `GO=1 MANH=go.json node tools/kiem-be-mat.mjs <cs> <n> ...`, khoảng 5 phút. Lưới 1 stud trên mọi công trình, mọi tầng, đẩy thân người sát tường theo 8 hướng. Thêm `GORUNG=1` để dò cả nhóm `Rung` (cây rừng Map 2). Bài soi thường dùng lưới 4 stud nên bỏ sót gờ hẹp: Map 2 soi thường báo 0 mà dò gờ ra 86 vật ở công trình, rễ, hàng rào và hơn 800 ở thân cây.

Khuôn không có chỗ đứng quanh: `BAI=1 node tools/dam-het.mjs <cs> <n> ra.txt` chép từng khuôn kèm khối chặn ra bãi trống trên trời (chỉ trong lúc chơi, không lưu) rồi đâm đủ kiểu, khoảng 3 phút. Phòng ẩn: xóa vật gắn nhãn `PhongAn_TuongGia` trên bản tạm rồi chạy bài soi thường, vì bài soi không tự vào phòng kín.
