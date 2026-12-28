-- Gợi ý cho người mới: lúc nào hiện câu nào, làm được thì thôi. Hàm thuần, client/HuongDan vẽ, KinhLogic lưu những câu đã học.
-- s (tình hình lúc này, HuongDan đo) = { stage, busy = đang có thứ khác che, dead, foe = khoảng cách địch gần nhất, boss = boss còn sống,
--   threat = có đòn đang nhắm vào mình, hp = phần máu còn, flasks, stagger = boss đang choáng, fogOut = đang ở ngoài vòng sắp tới (nil = chưa có vòng),
--   mate = có đồng đội đang gục, skill, ult = dùng được ngay, level = đủ Đốm Sáng lên cấp, forge = đủ đá rèn, key = có chìa và cửa lối tắt gần đó còn cài then,
--   item = có món đồ dùng bấm được, crate = có thùng gần mình, castle = đang trên nền tháp chuông mà cấp còn thấp (nil = không ở đó),
--   spied = lính canh đang nghi ngờ mình, trap = có bàn đạp bẫy tên chưa tắt ngay gần }
-- st (trí nhớ) = xem H.new
local H = {}

H.HOLD = 3.5 -- đã hiện thì ở lại ít nhất chừng này giây cho kịp đọc, dù tình hình đã qua
H.LONG = 14 -- hiện lâu nhất chừng này
H.COOL = 35 -- rồi nghỉ chừng này mới nhắc lại câu đó
H.GAP = 1.5 -- giữa 2 câu khác nhau
H.TIMES = 4 -- nhắc chừng này lần mà vẫn chưa làm thì thôi, trận sau nhắc tiếp
H.FAR = 18 -- địch trong khoảng này mới tính là sắp đánh nhau

local FARM = { day = true }
local FIGHT = { day = true, night = true }
local TRY = { day = true, night = true, lobby = true } -- ở sảnh thì thử với người rơm
local REST = { day = true, camp = true }
local function close(s): boolean
	return s.foe ~= nil and s.foe <= H.FAR
end

-- đứng trước thì được ưu tiên. gap: chen ngang câu đang hiện | nut: tên hành động trong Controls ("Mo" = lời nhắc trên đồ vật)
-- after: học xong câu kia mới nhắc | auto: hết tình hình (false, không phải nil) là coi như làm được
H.TIPS = {
	{ id = "cuu", nut = { "Danh" }, gap = true, stage = FIGHT, when = function(s) return s.mate end },
	{ id = "binh", nut = { "Binh" }, gap = true, stage = FIGHT, when = function(s) return s.hp < 0.45 and s.flasks > 0 end },
	{ id = "ketlieu", nut = { "Danh" }, gap = true, stage = FIGHT, when = function(s) return s.stagger end },
	{ id = "suong", nut = {}, gap = true, auto = true, stage = FARM, when = function(s) return s.fogOut end },
	{ id = "laudai", nut = {}, gap = true, auto = true, stage = FARM, when = function(s) return s.castle end },
	{ id = "canh", nut = {}, gap = true, stage = FARM, when = function(s) return s.spied end },
	{ id = "ne", nut = { "Ne" }, gap = true, stage = FIGHT, when = function(s) return s.threat end },
	{ id = "do", nut = { "Do" }, after = "ne", stage = FIGHT, when = function(s) return s.threat end },
	{ id = "chieucuoi", nut = { "ChieuCuoi" }, after = "danh", stage = TRY, when = function(s) return s.ult and close(s) end },
	{ id = "kynang", nut = { "KyNang" }, after = "danh", stage = TRY, when = function(s) return s.skill and close(s) end },
	{ id = "danh", nut = { "Danh" }, stage = TRY, when = close },
	{ id = "phathe", nut = {}, after = "ne", stage = { night = true }, when = function(s) return s.boss and not s.stagger end },
	{ id = "dodung", nut = { "DungDo" }, after = "ne", stage = FIGHT, when = function(s) return s.item and close(s) end },
	{ id = "thung", nut = { "Danh" }, stage = FARM, when = function(s) return s.crate and not close(s) end },
	{ id = "tru", nut = { "Mo" }, stage = REST, when = function(s) return s.level and not close(s) end },
	{ id = "lo", nut = { "Mo" }, stage = FARM, when = function(s) return s.forge and not close(s) end },
	{ id = "chia", nut = { "Mo" }, stage = FARM, when = function(s) return s.key and not close(s) end },
	{ id = "bay", nut = {}, stage = FARM, when = function(s) return s.trap and not close(s) end },
	{ id = "cong", nut = {}, stage = { lobby = true }, when = function() return true end },
}
H.BY = {}
for rank, t in H.TIPS do
	t.rank = rank
	H.BY[t.id] = t
end

function H.new(learned)
	local st = { learned = {}, count = {}, coolAt = {}, cur = nil, since = 0, seenAt = 0, quietTill = 0 }
	for id in learned or {} do
		if H.BY[id] then
			st.learned[id] = true
		end
	end
	return st
end

local function stop(st, now: number, cool: boolean)
	if st.cur then
		if cool then
			st.coolAt[st.cur] = now + H.COOL
		end
		st.cur, st.quietTill = nil, now + H.GAP
	end
end

-- vừa làm được. Trả về đúng nếu trước giờ chưa học
function H.done(st, id: string, now: number): boolean
	if not H.BY[id] or st.learned[id] then
		return false
	end
	st.learned[id] = true
	if st.cur == id then
		stop(st, now, false)
	end
	return true
end

function H.forget(st)
	table.clear(st.learned)
	table.clear(st.count)
	table.clear(st.coolAt)
	st.cur, st.quietTill = nil, 0
end

local function fits(st, t, s, now: number): boolean
	return not st.learned[t.id] and t.stage[s.stage] == true and (not t.after or st.learned[t.after] == true)
		and (st.count[t.id] or 0) < H.TIMES and now >= (st.coolAt[t.id] or 0) and t.when(s) and true or false
end

-- mỗi nhịp: trả về câu phải hiện (nil = không hiện gì), và câu vừa tự coi là học xong
function H.step(st, s, now: number): (string?, string?)
	local cur = st.cur and H.BY[st.cur]
	if s.busy or s.dead then
		if cur and now - st.since < 2 then
			st.count[cur.id] -= 1 -- chưa kịp đọc đã bị che: không tính lần này
		end
		stop(st, now, false)
		return nil, nil
	end
	local learned = nil
	if cur then
		if cur.when(s) then
			st.seenAt = now
		elseif cur.auto and cur.when(s) == false then
			learned = cur.id
			H.done(st, cur.id, now)
			cur = nil
		end
		if cur and (not cur.stage[s.stage] or now - st.since >= H.LONG or now - st.since >= H.HOLD and now - st.seenAt > 0.5) then
			stop(st, now, true)
			cur = nil
		end
	end
	for _, t in H.TIPS do
		if cur and (t.rank >= cur.rank or not t.gap or now - st.since < 1) then
			break
		end
		if (cur or t.gap or now >= st.quietTill) and fits(st, t, s, now) then
			if cur then
				stop(st, now, false)
			end
			st.cur, st.since, st.seenAt = t.id, now, now
			st.count[t.id] = (st.count[t.id] or 0) + 1
			break
		end
	end
	return st.cur, learned
end

-- ===== tên nút theo thiết bị =====
-- "phim" | "cham" | "tay". name: tên UserInputType vừa dùng. Loại không nói lên gì (cảm biến, đổi cửa sổ, rê chuột) thì giữ nguyên
function H.device(name: string, was: string): string
	if name:match("^Gamepad") then
		return "tay"
	elseif name == "Touch" then
		return "cham"
	elseif name == "Keyboard" or name:match("^MouseButton") or name == "MouseWheel" then
		return "phim"
	end
	return was
end

-- tay Xbox, tay PlayStation
H.PAD = {
	ButtonA = { "A", "PHIM_CHEO" }, ButtonB = { "B", "PHIM_TRON" }, ButtonX = { "X", "PHIM_VUONG" }, ButtonY = { "Y", "PHIM_TAMGIAC" },
	ButtonL1 = { "LB", "L1" }, ButtonR1 = { "RB", "R1" }, ButtonL2 = { "LT", "L2" }, ButtonR2 = { "RT", "R2" }, ButtonL3 = { "LS", "L3" }, ButtonR3 = { "RS", "R3" },
	DPadUp = { "PHIM_LEN", "PHIM_LEN" }, DPadDown = { "PHIM_XUONG", "PHIM_XUONG" }, DPadLeft = { "PHIM_TRAI", "PHIM_TRAI" }, DPadRight = { "PHIM_PHAI", "PHIM_PHAI" },
}
local KEY = { LeftShift = "Shift", MouseLeftButton = "PHIM_CHUOT", One = "1" }
-- tên phím để ghi trong câu. Bắt đầu bằng PHIM_ thì là tên chữ trong Lang
function H.key(code: string, ps: boolean): string
	local p = H.PAD[code]
	return p and p[ps and 2 or 1] or KEY[code] or code
end

return H
