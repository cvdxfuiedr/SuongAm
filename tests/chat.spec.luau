-- Chất vũ khí: điểm yếu, tích trạng thái, độc, tỉ lệ rơi, và mức mạnh thêm khi đánh boss không được quá tay.
local T = require("../src/shared/ChatLogic")
local K = require("../src/shared/LootLogic")
local W = require("../src/shared/Weapons")
local B = require("../src/shared/BossConfig")
local M = require("../src/shared/MobConfig")
local BC = require("../src/shared/BoCucLogic")
local BL = require("../src/shared/BossLogic")
local N = require("../src/shared/NightConfig")
local Chu = require("../src/shared/Chu/Chat")
local pass, fail = 0, 0
local function check(name, ok, d)
	if ok then pass += 1 else fail += 1 end
	print(("%s | %s%s"):format(ok and "PASS" or "FAIL", name, d ~= nil and (" | " .. tostring(d)) or ""))
end

-- ===== bảng =====
for _, c in T.ORDER do
	check(c .. ": có loại, có màu, có chữ", T.known(c) and T.MAU[c] ~= nil and Chu["CH_" .. c] ~= nil and (T.HE[c] == true or Chu["CHN_" .. c] ~= nil))
end
for id in B.LIST do check("boss " .. id .. " có điểm yếu", T.DICH[id] ~= nil and #T.traits(id) > 0) end
for _, id in M.ORDER do check("quái " .. id .. " có dòng, hoặc là con thường", T.DICH[id] ~= nil or id == "BoDeoBua") end
for id in T.DICH do check("điểm yếu ghi đúng tên " .. id, B.LIST[id] ~= nil or M.KINDS[id] ~= nil) end
for i = 1, #N do
	local n = N[i]
	local once = {}
	for _, id in n.list or { n.boss } do for _, c in (T.traits(id)) do once[c] = true end end
	local k = 0
	for _ in once do k += 1 end
	check(("đêm %d: các boss không yếu cùng một thứ"):format(i), k >= 2, k)
end

-- ===== thuộc tính =====
check("trúng điểm yếu thì đau hơn, kháng thì ít hơn, trạng thái không nhân", T.mult("KeGacChuong", "set") == T.YEU and T.mult("KeGacChuong", "lua") == T.KHANG and T.mult("CapChoXich", "mau") == 1 and T.mult("KeGacChuong", nil) == 1 and T.mult(nil, "lua") == 1)
check("dấu yếu / kháng", T.sign("KeGacChuong", "set") == 1 and T.sign("KeGacChuong", "lua") == -1 and T.sign("KeGacChuong", "thanh") == nil)

-- ===== trạng thái =====
local st = T.new()
local no, n = T.add(st, "XaThu", "quai", "bang", 20, 0, "A", 2)
check("chưa đủ điểm thì chưa phát tác", no == nil and n == 0)
no, n = T.add(st, "XaThu", "quai", "bang", 20, 1, "A", 2)
check("đủ điểm: đóng băng, nổ một cú theo sức người đánh", no == "bang" and n == T.NO.bang.damage * 2, n)
check("đang đóng băng thì ăn thêm sát thương, hết giờ thì thôi", T.extra(st, 2) == 1 + T.NO.bang.them and T.extra(st, 1 + T.NO.bang.secs) == 1 and T.extra(nil, 0) == 1)
no = T.add(st, "XaThu", "quai", "bang", T.NGUONG.quai, 2, "A", 1)
check("lần sau cần nhiều điểm hơn", no == nil)
st = T.new()
T.add(st, "XaThu", "quai", "bang", 30, 0, "A", 1)
T.add(st, "XaThu", "quai", "bang", 0, 60, "A", 1)
check("ngừng đánh lâu thì điểm tụt hết", st.diem.bang == 0)
check("miễn nhiễm thì không bao giờ dính", (T.add(T.new(), "KeGacChuong", "boss", "mau", 1e6, 0, "A", 1)) == nil)
check("lửa, sét, thánh không tích gì", (T.add(T.new(), "XaThu", "quai", "lua", 1e6, 0, "A", 1)) == nil)
st = T.new()
no, n = T.add(st, "XaThu", "quai", "doc", 1000, 0, "A", 3)
check("độc: không nổ ngay", no == "doc" and n == 0)
check("đang trúng độc thì không tích thêm", (T.add(st, "XaThu", "quai", "doc", 1000, 0.5, "A", 3)) == nil and (st.diem.doc or 0) == 0)
local total, ticks, who = 0, 0, nil
for i = 1, 200 do
	local d, by = T.tick(st, i * 0.1)
	if d > 0 then total += d; ticks += 1; who = by end
end
check("độc rải đủ số máu rồi hết", total == T.NO.doc.damage * 3 and st.doc == nil and who == "A", ("%d trong %d nhịp"):format(total, ticks))
T.add(st, "XaThu", "quai", "doc", 1000, 30, "A", 1)
local a = T.tick(st, 40)
local b = T.tick(st, 40.1)
check("bị hoãn lâu thì không dồn cục", a > 0 and b == 0)
check("đông người thì mỗi người tích chậm lại, cả đội vẫn nhanh hơn một mình", T.points(1, 1, 2) * 2 > T.points(1, 1, 1) and T.points(1, 1, 3) * 3 > T.points(1, 1, 2) * 2 and T.points(1, 1, 3) < T.points(1, 1, 1))

-- ===== độc trên boss: không lộ hình thật, không chặn hồi trụ =====
local b1 = BL.new(0, 0, 0, 1, 0, B.get("KeGacChuong"))
b1.lastHitAt = -5
BL.hurt(b1, 10, 0, 3, nil, true)
check("độc không tính là vừa bị đánh", b1.lastHitAt == -5 and b1.hp == b1.maxHp - 10)

-- ===== mạnh thêm bao nhiêu khi đánh boss: vung liên tục, có hở như trận thật (đánh 55% thời gian) =====
local function gain(id: string, boss: string, chat: string): number
	local w, now, base, more, s = W[id], 0, 0, 0, T.new()
	while now < 150 do
		for _, m in { w.LIGHT[1], w.LIGHT[2], w.LIGHT[3], w.HEAVY } do
			base += m.damage
			more += m.damage * T.mult(boss, chat) * T.extra(s, now)
			local _, boom = T.add(s, boss, "boss", chat, T.points(m.free, w.tich, 1), now, "A", 1)
			more += boom + (T.tick(s, now))
			now += m.free / 0.55
		end
		for _ = 1, 3 do more += (T.tick(s, now)) end
	end
	return more / base - 1
end
print("\n  chất trên boss: " .. table.concat(T.ORDER, "      "))
local hi, best, sum, cnt = 0, "", 0, 0
for id in B.LIST do
	local row = {}
	for _, c in T.ORDER do
		local g, top = 0, 0
		for _, w in K.ORDER do
			local x = gain(w, id, c)
			g += x / #K.ORDER
			top = math.max(top, x)
		end
		if top > hi then hi, best = top, id .. " " .. c end
		sum += g; cnt += 1
		table.insert(row, ("%+4.0f%%"):format(g * 100))
	end
	print(("  %-13s %s"):format(id, table.concat(row, "   ")))
end
check("mạnh nhất không quá +35%", hi <= 0.35, ("%s %+.0f%%"):format(best, hi * 100))
check("trung bình các chất, các boss trong khoảng 0 tới +12%", sum / cnt >= 0 and sum / cnt <= 0.12, ("%+.1f%%"):format(sum / cnt * 100))

-- ===== rơi đồ =====
local got, noi, dung = {}, {}, {}
for i = 1, 6000 do
	local w = K.chest(i, "Ruong1", 7, 2, "go")
	local v = K.chest(i, "Ruong1", 7, 2, "go", "doc")
	got[w.tier] = got[w.tier] or { 0, 0 }
	got[w.tier][1] += w.chat and 1 or 0; got[w.tier][2] += 1
	noi[1] = (noi[1] or 0) + (v.chat and 1 or 0); dung[1] = (dung[1] or 0) + (v.chat == "doc" and 1 or 0)
	if v.id ~= w.id or v.tier ~= w.tier or v.fx ~= w.fx then fail += 1; print("FAIL | chất của địa điểm làm xáo món " .. i) break end
end
for t, g in got do
	check(("bậc %d: tỉ lệ có chất đúng bảng"):format(t), g[2] < 60 or math.abs(g[1] / g[2] - K.CHAT_ODDS[t]) < 0.07, ("%.0f%% / %.0f%%"):format(g[1] / g[2] * 100, K.CHAT_ODDS[t] * 100))
end
check("địa điểm mang chất: phần lớn ra đúng chất đó", dung[1] / noi[1] > 0.7, ("%.0f%%"):format(dung[1] / noi[1] * 100))
check("dấu món phân biệt được chất", K.mark({ id = "RiuLon", tier = 2, chat = "lua" }) ~= K.mark({ id = "RiuLon", tier = 2 }))
local s = K.new("TienPhong")
check("người mới cầm món không chất", K.mods(s).chat == nil)

-- ===== địa điểm =====
local bad, few = 0, 99
for seed = 1, 300 do
	local kinds, k = {}, 0
	for _, o in BC.plan(seed).o do
		if (o.chat ~= nil) ~= (BC.CHAT[o.loai] == true) or o.chat and not T.known(o.chat) then bad += 1 end
		if o.chat and not kinds[o.chat] then kinds[o.chat] = true; k += 1 end
	end
	few = math.min(few, k)
end
check("300 trận: chỗ nào cần có chất đều có, trận nào cũng đủ 6 chất", bad == 0 and few == 6, few)
print(("\nKẾT QUẢ: %d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then error("có test FAIL") end
