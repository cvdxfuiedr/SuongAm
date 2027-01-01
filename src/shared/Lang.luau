-- Chữ trong game, 2 thứ tiếng. Máy để tiếng Việt thì hiện tiếng Việt, còn lại hiện tiếng Anh.
-- Thêm chữ mới: thêm 1 dòng ở đây rồi gọi Lang.get("TEN"). tests/lang.spec.luau kiểm đủ 2 thứ tiếng.
local M = { code = "en" }

M.TEXT = {
	BTN_Danh = { vi = "ĐÁNH", en = "ATTACK" },
	BTN_Ne = { vi = "NÉ", en = "DODGE" },
	BTN_Do = { vi = "ĐỠ", en = "GUARD" },
	BTN_Khoa = { vi = "KHÓA", en = "LOCK" },
	BTN_Binh = { vi = "BÌNH", en = "FLASK" },
	BTN_Doi = { vi = "ĐỔI", en = "SWAP" },
	FLASKS = { vi = "Bình máu: %d", en = "Flasks: %d" },
	KEYS = {
		vi = "Chuột trái: đánh (giữ: đòn nặng)  ·  Shift: né (giữ: chạy)  ·  F: đỡ  ·  C: kỹ năng  ·  Z: chiêu cuối  ·  R: bình  ·  Q: khóa  ·  X: đổi vũ khí  ·  1-4: đồ dùng  ·  E: mở, nhặt  ·  M: bản đồ  ·  N: cài đặt",
		en = "Left click: attack (hold: heavy)  ·  Shift: dodge (hold: run)  ·  F: guard  ·  C: skill  ·  Z: ultimate  ·  R: flask  ·  Q: lock  ·  X: swap weapon  ·  1-4: items  ·  E: use  ·  M: map  ·  N: settings",
	},
	DEV_LAG = { vi = "Trễ giả: %d ms", en = "Fake lag: %d ms" },
	DEV_AGAIN = { vi = "Đánh lại", en = "Restart" },
	DEV_BOSS = { vi = "Tới boss", en = "Skip to boss" },
	B_day = { vi = "NGÀY THỨ NHẤT", en = "THE FIRST DAY" },
	B_night = { vi = "ĐÊM XUỐNG. CHUÔNG GỌI NGƯỜI VÀO SÂN", en = "NIGHT FALLS. THE BELL CALLS YOU IN" },
	B_respawn = { vi = "TRỤ CHUÔNG GỌI HỒN DẬY", en = "THE BELL CALLS YOU BACK" },
	KQ_won = { vi = "SƯƠNG TAN, CẢ ĐỘI SỐNG SÓT", en = "THE FOG LIFTS. YOU SURVIVED" },
	KQ_lost = { vi = "SƯƠNG NUỐT CẢ ĐỘI", en = "THE FOG TAKES YOU ALL" },
	KQ_level = { vi = "Cấp %d", en = "Level %d" },
	KQ_kills = { vi = "Hạ %d quái", en = "%d foes slain" },
	KQ_next = { vi = "Đi tiếp sau %d giây", en = "Moving on in %d s" },
	R_dodge = { vi = "NÉ!", en = "DODGED!" },
	R_parry = { vi = "ĐỠ CHUẨN!", en = "PARRY!" },
	R_block = { vi = "ĐỠ", en = "BLOCKED" },
	R_guardbreak = { vi = "VỠ THẾ!", en = "GUARD BROKEN!" },
	B_stagger = { vi = "BOSS CHOÁNG! LẠI GẦN ĐÁNH", en = "STAGGERED! MOVE IN AND STRIKE" },
	B_dead = { vi = "HỒN LÌA KHỎI XÁC", en = "YOUR SOUL SLIPS AWAY" },
}

-- chữ của từng phần nằm ở Chu/*.luau
for _, part in script and { require(script.Parent.Chu.Suong), require(script.Parent.Chu.Quai), require(script.Parent.Chu.Do), require(script.Parent.Chu.Doi), require(script.Parent.Chu.Boss), require(script.Parent.Chu.Sanh), require(script.Parent.Chu.NhanVat), require(script.Parent.Chu.Am), require(script.Parent.Chu.DiaDiem), require(script.Parent.Chu.SuKien), require(script.Parent.Chu.HuongDan), require(script.Parent.Chu.BanDo), require(script.Parent.Chu.DoDung), require(script.Parent.Chu.DiaDiem9), require(script.Parent.Chu.Chat), require(script.Parent.Chu.CoQuan), require(script.Parent.Chu.Rung), require(script.Parent.Chu.Dam) } or { require("./Chu/Suong"), require("./Chu/Quai"), require("./Chu/Do"), require("./Chu/Doi"), require("./Chu/Boss"), require("./Chu/Sanh"), require("./Chu/NhanVat"), require("./Chu/Am"), require("./Chu/DiaDiem"), require("./Chu/SuKien"), require("./Chu/HuongDan"), require("./Chu/BanDo"), require("./Chu/DoDung"), require("./Chu/DiaDiem9"), require("./Chu/Chat"), require("./Chu/CoQuan"), require("./Chu/Rung"), require("./Chu/Dam") } do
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

-- tên món vũ khí kèm chất: "Rìu Lớn Lửa", "Fire Greataxe"
function M.mon(item): string
	local name = M.get("VK_" .. item.id)
	if not item.chat then
		return name
	end
	local chat = M.get("CH_" .. item.chat)
	return M.code == "vi" and name .. " " .. chat or chat .. " " .. name
end

return M
