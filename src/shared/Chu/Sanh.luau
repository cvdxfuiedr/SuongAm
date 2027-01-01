-- Chữ của sảnh, trại nghỉ, lái buôn, mảnh kính, phần thưởng cuối trận.
local TEXT = {
	-- thông báo to giữa màn (B_...), B_day và B_night nằm ở Lang.luau
	B_day2 = { vi = "NGÀY THỨ HAI. QUÁI DỮ HƠN, ĐỒ TỐT HƠN", en = "THE SECOND DAY. FIERCER FOES, FINER LOOT" },
	B_night2 = { vi = "ĐÊM THỨ HAI. CÓ KẺ KHÁC ĐANG CHỜ", en = "THE SECOND NIGHT. ANOTHER ONE AWAITS" },
	B_night3 = { vi = "ĐÊM CUỐI. ĐỪNG NGOẢNH LẠI", en = "THE LAST NIGHT. DO NOT LOOK BACK" },
	B_camp = { vi = "TRẠI NGHỈ TRƯỚC ĐÊM CUỐI", en = "THE LAST CAMP" },
	-- dòng trên đầu màn
	S_MOI = { vi = "Bước vào vòng sáng trước cổng để lên đường", en = "Step into the glowing ring at the gate to set out" },
	S_TRONG = { vi = "%d/%d người đã vào vòng, lên đường sau %d giây", en = "%d/%d in the ring, setting out in %d s" },
	S_CHO = { vi = "%d/%d người đã vào vòng, chờ thêm %d giây", en = "%d/%d in the ring, waiting %d s more" },
	S_BINH_MINH = { vi = "Bình minh, đi tiếp sau %d giây", en = "Dawn breaks, moving on in %d s" },
	S_TRAI = { vi = "Đêm cuối bắt đầu sau %d giây", en = "The last night begins in %d s" },
	S_TRAI_NHOM = { vi = "Đêm cuối sau %d giây, sẵn sàng %d/%d", en = "Last night in %d s, ready %d/%d" },
	S_DI = { vi = "ĐI LUÔN", en = "GO NOW" },
	S_DI_PHIM = { vi = "ĐI LUÔN [G]", en = "GO NOW [G]" },
	S_THOI = { vi = "ĐÃ SẴN SÀNG", en = "READY" },
	-- biển trong sảnh
	S_BIEN_CONG = { vi = "LÊN ĐƯỜNG", en = "SET OUT" },
	S_BIEN_LO = { vi = "LÒ KÍNH", en = "GLASS FURNACE" },
	S_BIEN_ROM = { vi = "TẬP ĐÁNH", en = "TRAINING DUMMY" },
	S_BIEN_BIA = { vi = "KỶ LỤC", en = "RECORDS" },
	P_LO = { vi = "Xem mảnh kính", en = "View glass shards" },
	P_LO_TEN = { vi = "Lò Kính", en = "Glass Furnace" },
	P_BIA = { vi = "Đọc", en = "Read" },
	P_BIA_TEN = { vi = "Bia Đá", en = "Stone Stele" },
	P_BUON = { vi = "Xem hàng", en = "Browse" },
	P_BUON_TEN = { vi = "Lái Buôn", en = "Pedlar" },
	-- lò kính
	T_LO = { vi = "LÒ KÍNH", en = "GLASS FURNACE" },
	XU = { vi = "%d Xu Cổ", en = "%d Old Coins" },
	KINH_do = { vi = "Kính Đỏ", en = "Red Glass" },
	KINH_lam = { vi = "Kính Lam", en = "Blue Glass" },
	KINH_luc = { vi = "Kính Lục", en = "Green Glass" },
	KINH_vang = { vi = "Kính Vàng", en = "Amber Glass" },
	LO_DEO = { vi = "Đang đeo %d/%d, bấm để tháo", en = "Worn %d/%d, tap to remove" },
	LO_O_TRONG = { vi = "Ô kính trống", en = "Empty glass slot" },
	LO_THOI = { vi = "THỔI MẢNH MỚI (%d xu)", en = "BLOW A NEW SHARD (%d coins)" },
	LO_THIEU = { vi = "Thổi mảnh mới: thiếu %d xu", en = "New shard: %d coins short" },
	LO_DAY = { vi = "Kho đầy %d mảnh, nấu bớt đi", en = "All %d spaces full, melt some" },
	LO_CHUA_CO = { vi = "Chưa có mảnh kính nào. Đi hết trận để nhận mảnh và xu, thua vẫn có xu.", en = "No glass shards yet. Finish a run to earn shards and coins, even a loss pays coins." },
	LO_DANG_TAI = { vi = "Đang đọc dữ liệu của bạn...", en = "Loading your save..." },
	LO_TAM = { vi = "Chưa lưu được, đồ lần này chỉ dùng tạm", en = "Save offline, changes are temporary" },
	N_DEO = { vi = "Đeo", en = "Wear" },
	N_THAO = { vi = "Tháo", en = "Remove" },
	N_DU = { vi = "Đủ %d", en = "Full (%d)" },
	N_NAU = { vi = "Nấu +%d", en = "Melt +%d" },
	N_NAU_CHAC = { vi = "Nấu thật?", en = "Melt it?" },
	TB_KINH = { vi = "Thổi được %s: %s", en = "Blew %s: %s" },
	TB_NAU = { vi = "Nấu mảnh kính, +%d Xu Cổ", en = "Shard melted, +%d Old Coins" },
	-- bia đá
	T_BIA = { vi = "KỶ LỤC VÀ ĐỘ KHÓ", en = "RECORDS AND DIFFICULTY" },
	KL_TRAN = { vi = "Số trận đã đi", en = "Runs finished" },
	KL_XA = { vi = "Qua nhiều nhất", en = "Most nights survived" },
	KL_XA_SO = { vi = "%d/3 đêm", en = "%d/3 nights" },
	KL_TRUM = { vi = "Hạ trùm cuối", en = "Final boss slain" },
	KL_LAN = { vi = "%d lần", en = "%d times" },
	-- lái buôn
	T_BUON = { vi = "LÁI BUÔN", en = "THE PEDLAR" },
	BUON_MAI = { vi = "Đá mài: %s", en = "Whetstone: %s" },
	BUON_MAI_MOTA = { vi = "%s  >  %s", en = "%s  >  %s" },
	BUON_MAI_HET = { vi = "Vũ khí đang cầm đã ở bậc cao nhất", en = "Your weapon is already at the top tier" },
	BUON_BINH = { vi = "Bình máu", en = "Flask" },
	BUON_BINH_MOTA = { vi = "Thêm 1 bình cho đêm cuối (đang có %d, tối đa %d)", en = "One more flask for the last night (you have %d, limit %d)" },
	N_MUA = { vi = "MUA (%d)", en = "BUY (%d)" },
	N_DA_MUA = { vi = "Đã mua", en = "Bought" },
	N_DU_BINH = { vi = "Đã đủ bình", en = "Flasks full" },
	N_HET_BAC = { vi = "Hết bậc", en = "Top tier" },
	N_THIEU_NGAN = { vi = "Thiếu %d", en = "%d short" },
	TB_MUA = { vi = "Đã mua, chúc sống sót", en = "Sold. Try to stay alive" },
	TB_THIEU = { vi = "Chưa đủ Đốm Sáng", en = "Not enough Glimmers" },
	-- tổng kết
	KQ_dem = { vi = "Qua %d/3 đêm  ·  Trận dài %d:%02d", en = "%d/3 nights  ·  Run time %d:%02d" },
	KQ_xu = { vi = "+%d xu", en = "+%d coins" },
	KQ_xu_manh = { vi = "+%d xu, %d mảnh kính", en = "+%d coins, %d shards" },
	KQ_nhan = { vi = "Bạn nhận: %s", en = "You found: %s" },
	KQ_khong = { vi = "Qua được 1 đêm là có mảnh kính mang về", en = "Survive 1 night to bring home a glass shard" },
}

-- chữ của độ khó chọn ở bia đá: file riêng, đi nhờ qua đây
for k, t in script and require(script.Parent.DoKho) or require("./DoKho") do
	assert(TEXT[k] == nil, "trùng tên chữ: " .. k)
	TEXT[k] = t
end
for _, them in script and { require(script.Parent.TranNgan), require(script.Parent.VaoLai) } or { require("./TranNgan"), require("./VaoLai") } do
	for k, t in them do
		assert(TEXT[k] == nil, "trùng tên chữ: " .. k)
		TEXT[k] = t
	end
end

return TEXT
