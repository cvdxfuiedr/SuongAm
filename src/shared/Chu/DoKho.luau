-- Chữ của độ khó Sương Đặc: bảng ở bia đá, nhãn trong trận, dòng báo. Chu/Sanh.luau gộp bảng này vào nên Lang.luau không phải thêm gì.
return {
	KHO_CHON = { vi = "Sương Đặc: cả đội đang chọn bậc %d", en = "Dense Fog: the team is set to tier %d" },
	KHO_KHOA = { vi = "Hạ trùm cuối ở bậc %d để mở bậc %d", en = "Slay the final boss at tier %d to unlock tier %d" },
	KHO_NUT = { vi = "Bậc %d", en = "Tier %d" },
	KHO_NUT_KHOA = { vi = "Bậc %d (khóa)", en = "Tier %d (locked)" },
	KHO_SO = { vi = "Quái: máu +%d%%, đau +%d%%\nBoss: máu +%d%%, đau +%d%%", en = "Foes: health +%d%%, damage +%d%%\nBosses: health +%d%%, damage +%d%%" },
	KHO_THUONG = { vi = "Thưởng: xu x%s", en = "Reward: coins x%s" },
	KHO_THUONG_MANH = { vi = "Thưởng: xu x%s, thắng thêm %d mảnh kính", en = "Reward: coins x%s, shards +%d on a win" },
	KHO_0 = { vi = "Mức thường, không thêm luật nào", en = "The normal night, no extra rules" },
	KHO_THEM = { vi = "Luật bậc dưới, thêm: %s", en = "Lower rules, plus: %s" },
	-- mỗi bậc một luật, tên theo DoKhoLogic.LUAT
	KHO_LUAT_suong = { vi = "sương thu sớm hơn 20 giây", en = "the fog closes in 20 s sooner" },
	KHO_LUAT_tinhnhue = { vi = "trại nào cũng thêm một đội trưởng", en = "every camp has one more captain" },
	KHO_LUAT_sukien = { vi = "ngày nào cũng có sự kiện", en = "every day brings an event" },
	KHO_LUAT_binh = { vi = "bớt một bình máu", en = "one flask fewer" },
	KHO_LUAT_dienSom = { vi = "boss nổi điên sớm hơn", en = "bosses rage sooner" },
	-- trong trận
	KHO_TEN = { vi = "Sương Đặc %d", en = "Dense Fog %d" },
	KHO_GON = { vi = "Sương %d", en = "Fog %d" },
	-- dòng báo nhỏ chỉ rộng chừng 200 điểm trên điện thoại: giữ dưới 38 chữ cái, tests/do-kho.spec.luau kiểm
	TB_KHO = { vi = "Sương Đặc bậc %d, thêm luật:", en = "Dense Fog tier %d, new rule:" },
	TB_KHO_CHON = { vi = "Trận tới: Sương Đặc bậc %d", en = "Next run: Dense Fog tier %d" },
	TB_KHO_0 = { vi = "Trận tới: mức thường", en = "Next run: normal" },
	TB_KHO_MO = { vi = "Mở được Sương Đặc bậc %d ở bia đá", en = "Dense Fog tier %d open at the stele" },
}
