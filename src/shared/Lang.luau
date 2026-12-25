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
	FLASKS = { vi = "Bình máu: %d", en = "Flasks: %d" },
	KEYS = {
		vi = "Chuột trái: đánh (giữ: đòn nặng)  ·  Shift: né  ·  F: đỡ  ·  R: bình máu  ·  Q: khóa mục tiêu  ·  Cách: nhảy",
		en = "Left click: attack (hold: heavy)  ·  Shift: dodge  ·  F: guard  ·  R: flask  ·  Q: lock on  ·  Space: jump",
	},
	DEV_LAG = { vi = "Trễ giả: %d ms", en = "Fake lag: %d ms" },
	DEV_AGAIN = { vi = "Đánh lại", en = "Restart" },
	R_dodge = { vi = "NÉ!", en = "DODGED!" },
	R_parry = { vi = "ĐỠ CHUẨN!", en = "PARRY!" },
	R_block = { vi = "ĐỠ", en = "BLOCKED" },
	R_guardbreak = { vi = "VỠ THẾ!", en = "GUARD BROKEN!" },
	B_stagger = { vi = "BOSS CHOÁNG! LẠI GẦN ĐÁNH", en = "STAGGERED! MOVE IN AND STRIKE" },
	B_roar = { vi = "TIẾNG CHUÔNG NỨT VANG LÊN...", en = "THE CRACKED BELL TOLLS..." },
	B_dead = { vi = "GỤC NGÃ", en = "YOU HAVE FALLEN" },
	B_won = { vi = "ĐÃ HẠ KẺ GÁC CHUÔNG!", en = "THE BELL WARDEN FALLS!" },
}

-- chữ của từng phần nằm ở Chu/*.luau
for _, part in script and { require(script.Parent.Chu.Suong), require(script.Parent.Chu.Quai), require(script.Parent.Chu.Do) } or { require("./Chu/Suong"), require("./Chu/Quai"), require("./Chu/Do") } do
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
