-- Hợp đồng giữa CODE và ĐỒ HỌA: những tên code sẽ tìm trong các file art/*.rbxm.
-- Người làm đồ họa sửa hình thoải mái, chỉ cần giữ các tên này. Xem docs/huong-dan-do-hoa.md.
local A = {}

A.SAN = { "TamSan", "DiemBoss", "DiemNguoi" } -- art/SanDau.rbxm
A.VU_KHI = { "ChuyDai" } -- art/VuKhi.rbxm, mỗi món có khối "Cam" (chỗ tay cầm)
A.CAM = "Cam"

-- art/KeGacChuong.rbxm: mỗi bộ phận là 1 Model, trong đó có khối "Khop" (điểm xoay)
A.KHOP = "Khop"
A.BO_PHAN = { "Than", "Dau", "TayTrai", "TayPhai", "ChanTrai", "ChanPhai", "Chuy" }
A.CHA = { Dau = "Than", TayTrai = "Than", TayPhai = "Than", Chuy = "TayPhai" } -- còn lại gắn vào gốc

A.HIEU_UNG = { -- art/HieuUng.rbxm
	"TrungDon", "DoThuong", "DoChuan", "BaoDon", "SongDat", "NeBui", "HoiMau", "Choang", "KetLieu", "BossChet",
	"VongSong", "VachLao",
}

-- trả về danh sách tên bị thiếu
function A.missing(folder: Instance?, names: { string }): { string }
	local out = {}
	for _, n in names do
		if not folder or not folder:FindFirstChild(n, true) then
			table.insert(out, n)
		end
	end
	return out
end

return A
