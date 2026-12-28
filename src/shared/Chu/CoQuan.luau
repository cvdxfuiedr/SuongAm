-- Chữ của cơ quan trong map và bùa có luật riêng. Mỗi dòng đủ vi và en.
return {
	-- lời nhắc cạnh đồ vật
	P_CUATAT = { vi = "Rút then", en = "Unbar" },
	P_CUATAT_TEN = { vi = "Cửa Lối Tắt", en = "Shortcut Door" },
	P_CUATAT_CHIA = { vi = "Mở bằng 1 chìa (còn %d)", en = "Use 1 key (%d left)" },
	P_CUATAT_KHOA = { vi = "Then cài phía bên kia", en = "Barred from the other side" },
	P_GAT = { vi = "Gạt cần", en = "Pull" },
	P_GAT_TEN = { vi = "Cần Gạt", en = "Lever" },
	P_DEN = { vi = "Thắp đèn", en = "Light" },
	P_DEN_TEN = { vi = "Đèn Trụ", en = "Lamp Post" },
	-- dòng báo nhỏ
	CQ_CUA_KHOA = { vi = "Then cài phía bên kia, tìm đường vòng vào", en = "Barred from the other side, find a way round" },
	CQ_CUA_THIEU = { vi = "Then cài phía bên kia. Có 1 chìa thì mở được", en = "Barred from the other side. A key would open it" },
	CQ_CUA_MO = { vi = "Lối tắt đã mở tới hết trận", en = "Shortcut open for the whole run" },
	CQ_GAT_MO = { vi = "Có tiếng xích kéo ở gần đây", en = "Chains rattle somewhere near" },
	CQ_GAT_TAT = { vi = "Bẫy đã khóa", en = "The trap is locked" },
	CQ_GAT_BAT = { vi = "Bẫy đã mở lại", en = "The trap is armed again" },
	CQ_NUT = { vi = "Tường nứt: đòn nặng, bom hoặc dụ boss húc mới vỡ", en = "Cracked wall: heavy blows, bombs or a charging boss break it" },
	CQ_NUT_VO = { vi = "Tường vỡ, phía sau có lối", en = "The wall gives way" },
	CQ_DEN = { vi = "Đèn sáng: bẫy và lính canh quanh đây lộ ra", en = "The lamp shows traps and sentries nearby" },
	CQ_BAO = { vi = "Lính canh báo động, cả trại kéo tới!", en = "The alarm sounds, the camp is coming!" },
	-- bùa có luật riêng (BuaLuat). LUATM_: luật ghi trên lá bùa
	LUAT_cucdo = { vi = "Cục Đỏ", en = "Red Ember" },
	LUATM_cucdo = { vi = "Đánh mạnh thêm 12%, đang vung không bị ngắt. Bùa Hồi Sinh không cháy, đồng đội cứu lâu hơn", en = "+12% damage, swings can't be interrupted. No Second Breath, slower to be revived" },
	LUAT_daydoi = { vi = "Dây Buộc Đôi", en = "Twin Cord" },
	LUATM_daydoi = { vi = "Uống bình: bạn hồi 40%, đồng đội đứng gần hồi 25%", en = "Flask heals you 40% and nearby allies 25%" },
	LUAT_vokiem = { vi = "Vỏ Kiếm Rỗng", en = "Hollow Scabbard" },
	LUATM_vokiem = { vi = "Đỡ chuẩn trả 15 thể lực. Đỡ thường tốn thêm 20%", en = "Perfect guard gives 15 stamina. Normal guard costs 20% more" },
	LUAT_THAY = { vi = "Thay cho %s", en = "Replaces %s" },
	LUAT_LAY = { vi = "Đang đeo %s", en = "Now wearing %s" },
	B_BAODONG = { vi = "BÁO ĐỘNG", en = "ALARM" },
}
