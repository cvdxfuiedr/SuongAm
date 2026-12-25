-- Chữ trong game, 2 thứ tiếng. Máy để tiếng Việt thì hiện tiếng Việt, còn lại hiện tiếng Anh.
-- Thêm chữ mới: thêm 1 dòng ở đây rồi gọi Lang.get("TEN"). tests/lang.spec.luau kiểm đủ 2 thứ tiếng.
local M = { code = "en" }

M.TEXT = {
	BOSS_NAME = { vi = "KẺ GÁC CHUÔNG", en = "THE BELL WARDEN" },
	BTN_Danh = { vi = "ĐÁNH", en = "ATTACK" },
	BTN_Ne = { vi = "NÉ", en = "DODGE" },
	BTN_Do = { vi = "ĐỠ", en = "GUARD" },
	BTN_Khoa = { vi = "KHÓA", en = "LOCK" },
	BTN_Binh = { vi = "BÌNH", en = "FLASK" },
	BTN_Doi = { vi = "ĐỔI", en = "SWAP" },
	FLASKS = { vi = "Bình máu: %d", en = "Flasks: %d" },
	KEYS = {
		vi = "Chuột trái: đánh (giữ: đòn nặng)  ·  Shift: né (giữ: chạy)  ·  F: đỡ  ·  R: bình  ·  Q: khóa  ·  X: đổi vũ khí  ·  E: mở, nhặt  ·  M: bản đồ",
		en = "Left click: attack (hold: heavy)  ·  Shift: dodge (hold: run)  ·  F: guard  ·  R: flask  ·  Q: lock  ·  X: swap weapon  ·  E: use  ·  M: map",
	},
	DEV_LAG = { vi = "Trễ giả: %d ms", en = "Fake lag: %d ms" },
	DEV_AGAIN = { vi = "Đánh lại", en = "Restart" },
	DEV_BOSS = { vi = "Tới boss", en = "Skip to boss" },
	B_day = { vi = "NGÀY THỨ NHẤT", en = "THE FIRST DAY" },
	B_night = { vi = "ĐÊM XUỐNG. CHUÔNG GỌI NGƯỜI VÀO SÂN", en = "NIGHT FALLS. THE BELL CALLS YOU IN" },
	B_respawn = { vi = "TRỤ CHUÔNG GỌI HỒN DẬY", en = "THE BELL CALLS YOU BACK" },
	KQ_won = { vi = "QUA ĐƯỢC ĐÊM NAY", en = "YOU OUTLIVED THE NIGHT" },
	KQ_lost = { vi = "SƯƠNG NUỐT CẢ ĐỘI", en = "THE FOG TAKES YOU ALL" },
	KQ_level = { vi = "Cấp %d", en = "Level %d" },
	KQ_kills = { vi = "Hạ %d quái", en = "%d foes slain" },
	KQ_time = { vi = "Trận dài %d:%02d", en = "Run time %d:%02d" },
	KQ_next = { vi = "Trận mới sau %d giây", en = "New run in %d s" },
	R_dodge = { vi = "NÉ!", en = "DODGED!" },
	R_parry = { vi = "ĐỠ CHUẨN!", en = "PARRY!" },
	R_block = { vi = "ĐỠ", en = "BLOCKED" },
	R_guardbreak = { vi = "VỠ THẾ!", en = "GUARD BROKEN!" },
	B_stagger = { vi = "BOSS CHOÁNG! LẠI GẦN ĐÁNH", en = "STAGGERED! MOVE IN AND STRIKE" },
	B_roar = { vi = "TIẾNG CHUÔNG NỨT VANG LÊN...", en = "THE CRACKED BELL TOLLS..." },
	B_dead = { vi = "HỒN LÌA KHỎI XÁC", en = "YOUR SOUL SLIPS AWAY" },
	B_won = { vi = "ĐÃ HẠ KẺ GÁC CHUÔNG!", en = "THE BELL WARDEN FALLS!" },
}

-- chữ của từng phần nằm ở Chu/*.luau
for _, part in script and { require(script.Parent.Chu.Suong), require(script.Parent.Chu.Quai), require(script.Parent.Chu.Do), require(script.Parent.Chu.Doi), require(script.Parent.Chu.Boss), require(script.Parent.Chu.Sanh) } or { require("./Chu/Suong"), require("./Chu/Quai"), require("./Chu/Do"), require("./Chu/Doi"), require("./Chu/Boss"), require("./Chu/Sanh") } do
	for k, t in part do
		assert(M.TEXT[k] == nil, "trùng tên chữ: " .. k)
		M.TEXT[k] = t
	end
end

function M.pick(...: string?): string
	for _, id in { ... } do
		if string.lower(string.sub(id, 1, 2)) == "vi" then
			return "vi"
		end
	end
	return "en"
end

function M.get(key: string, ...): string
	local t = M.TEXT[key]
	local s = t and (t[M.code] or t.en) or key
	return select("#", ...) > 0 and string.format(s, ...) or s
end

return M
