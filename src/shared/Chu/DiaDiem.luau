-- Chữ của hầm mộ, lò rèn, chìa khóa, đá mài. Mỗi dòng đủ vi và en.
return {
	-- lời nhắc cạnh đồ vật
	P_HAM_TEN = { vi = "Hầm Mộ", en = "Tomb" },
	P_HAM = { vi = "Mở hầm (tốn 1 chìa, đội có %d)", en = "Open (costs 1 key, team has %d)" },
	P_HAM_THIEU = { vi = "Cần 1 chìa khóa", en = "Needs 1 key" },
	P_REN = { vi = "Rèn vũ khí (có %d đá mài)", en = "Forge (you have %d whetstones)" },
	P_REN_TEN = { vi = "Lò Rèn", en = "Forge" },
	P_RUONG_CHIA = { vi = "Rương có chìa khóa", en = "Chest with a key" },
	-- bảng rèn
	T_REN = { vi = "LÒ RÈN", en = "THE FORGE" },
	DD_DA = { vi = "Đá mài %d/%d", en = "Whetstones %d/%d" },
	DD_TE = { vi = "Vật Tế %d", en = "Tribute %d" },
	DD_DO = { vi = "Đá mài %d/%d  ·  Chìa của đội %d/%d", en = "Whetstones %d/%d  ·  Team keys %d/%d" },
	N_REN = { vi = "RÈN (%d đá)", en = "FORGE (stones: %d)" },
	N_REN_THIEU = { vi = "Cần %d đá, thiếu %d", en = "Costs %d, need %d more" },
	REN_LEN = { vi = "Lên %s", en = "Becomes %s" },
	-- dòng báo nhỏ
	TB_DA = { vi = "+%d đá mài (%d/%d), dùng ở Lò Rèn", en = "+%d whetstone (%d/%d), use at a Forge" },
	TB_DA_DU = { vi = "Đủ đá mài, đổi ra %d Đốm Sáng", en = "Whetstones full, got %d Glimmers" },
	TB_CHIA = { vi = "Đội có %d/%d chìa, dùng ở Hầm Mộ", en = "Team keys %d/%d, use at a Tomb" },
	TB_CHIA_DU = { vi = "Đủ chìa, mỗi người %d Đốm Sáng", en = "Keys full, %d Glimmers each" },
	TB_REN = { vi = "Đã rèn %s lên %s", en = "%s is now %s" },
	TB_HAM_MO = { vi = "Hầm mở, kẻ canh mộ tỉnh dậy", en = "The Tomb opens, its keeper wakes" },
	TB_HAM_XONG = { vi = "Kẻ canh mộ ngã, chọn phần thưởng", en = "Keeper down, choose a reward" },
	DD_GOI_Y = { vi = "Bản đồ có 6 boss nhỏ, 1 Lò Rèn", en = "6 lesser bosses, 1 Forge on the map" },
	DD_GOI_Y2 = { vi = "Chìa mở lối tắt: đội trưởng, rương", en = "Shortcut keys: captains, chests" },
	-- bấm mà không ăn thì nói rõ vì sao
	DD_CHET = { vi = "Đang gục, không dùng được", en = "You are down, can't use this" },
	DD_XA = { vi = "Xa quá, lại gần rồi bấm lại", en = "Too far, move closer and retry" },
	DD_VUA_DOI = { vi = "Vừa dịch chuyển, đợi rồi bấm lại", en = "Moved too fast, wait and retry" },
	DD_THIEU_CHIA = { vi = "Đội chưa có chìa khóa", en = "Your team has no key" },
	DD_HAM_DANH = { vi = "Hầm đã mở, hạ kẻ canh mộ trước", en = "Already open, beat the keeper" },
	DD_HAM_XONG = { vi = "Hầm này trống rồi", en = "This Tomb is empty" },
	DD_HAM_KET = { vi = "Đông quái quá, chưa mở (còn chìa)", en = "Too many foes, not opened (key kept)" },
	DD_REN_DOI = { vi = "Vũ khí vừa đổi, chọn lại (còn đá)", en = "Weapon changed, pick again" },
	DD_REN_MAX = { vi = "Vũ khí này hết bậc rồi", en = "Already at the top tier" },
	DD_REN_CAP = { vi = "Cần cấp %d mới rèn được", en = "Forging needs level %d" },
	DD_REN_THIEU = { vi = "Cần %d đá mài, đang có %d", en = "Needs %d whetstones, you have %d" },
	-- bản đồ
	DD_BD_HAM = { vi = "Hầm mộ", en = "Tomb" },
	DD_BD_LO = { vi = "Lò rèn", en = "Forge" },
}
