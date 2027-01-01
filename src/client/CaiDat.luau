-- Cài đặt của mình (âm lượng, rung, tự khóa, số sát thương, gợi ý, bản đồ nhỏ, mức hình) và những gợi ý đã học. Server cất giùm (CaiDatKho), luật ở KinhLogic.
-- Nơi khác chỉ đọc S.to.<tên>, hoặc S.listen để biết lúc đổi. Bảng cài đặt do AmThanh mở (phím N), phần nút của bảng vẽ ở S.rows.
local Shared = game:GetService("ReplicatedStorage").Shared
local K = require(Shared.KinhLogic)
local Lang = require(Shared.Lang)

local S = { to = table.clone(K.CAI_DAT), learned = {}, sent = 0 } -- sent: số tin đã gửi, autotest xem
local LATER = 0.5 -- yên tay chừng này giây mới gửi: kéo thanh âm lượng chỉ tốn 1 tin
local channel = nil
local pend, turn = {}, 0 -- pend: [tên] = giá trị chưa gửi
local mine = {} -- [tên] = true: mình đã tự chỉnh từ lúc vào, gói cài đặt cũ từ server tới trễ không được đè lên
local listeners = {}
local onLearned = nil -- gọi khi danh sách gợi ý đã học thay đổi từ phía server

local function send(...)
	if channel then
		S.sent += 1
		channel.send(...)
	end
end

local function flush()
	turn += 1
	if channel and next(pend) then
		local list = pend
		pend = {}
		send("dat", list)
	end
end

local function apply(key: string, v: any)
	if S.to[key] ~= v then
		S.to[key] = v
		for _, fn in listeners do
			fn(key, v)
		end
	end
end

-- fn(tên, giá trị): mỗi lần một món đổi, dù mình bấm hay server gửi về
function S.listen(fn)
	table.insert(listeners, fn)
end

function S.set(key: string, v: any)
	v = K.setting(key, v)
	if v == nil or S.to[key] == v then
		return
	end
	apply(key, v)
	pend[key], mine[key] = v, true
	turn += 1
	local now = turn
	task.delay(LATER, function()
		if now == turn then
			flush()
		end
	end)
end

function S.learn(id: string)
	S.learned[id] = true
	send("hoc", id)
end

function S.forget()
	table.clear(S.learned)
	send("quen")
	if onLearned then
		onLearned()
	end
end

function S.start(ctx, learned)
	onLearned = learned
	if not ctx.roaming then
		return -- place chỉ có trận boss: không có kho
	end
	local c = ctx.Net.channel("CaiDat")
	c.on(function(what, to, had)
		if what ~= "co" then
			return
		end
		for key, v in to do
			if not mine[key] then
				apply(key, v)
			end
		end
		for id in had do
			S.learned[id] = true
		end
		if onLearned then
			onLearned()
		end
	end)
	channel = c
	send("san sang")
	flush()
end

-- ===== phần nút của bảng: 2 hàng, bắt đầu ở y =====
local function word(key: string): string
	if key == "so" then
		return Lang.get("CD_SO_" .. S.to.so)
	elseif key == "doHoa" then
		return Lang.get("CD_DH_" .. S.to.doHoa)
	end
	return Lang.get(S.to[key] and "CD_BAT" or "CD_TAT")
end
local ROWS = { { "rung", "tuKhoa", "so" }, { "goiY", "banDo", "doHoa", "LAI" } }
function S.rows(U, panel: Frame, w: number, y: number, step: number)
	for i, row in ROWS do
		local wide = math.floor((w - 28 - 8 * (#row - 1)) / #row)
		for j, key in row do
			local x, at = 14 + (j - 1) * (wide + 8), y + (i - 1) * step
			if key == "LAI" then
				U.btn(panel, "CaiDatLai", x, at, wide, 44, Lang.get("CD_LAI"), "thuong", function()
					S.set("goiY", true)
					S.forget()
					U.toast(Lang.get("TB_CD_LAI"))
					U.refresh()
				end)
			else
				local on = key == "doHoa" or S.to[key] ~= false and S.to[key] ~= 0
				U.btn(panel, "CaiDat_" .. key, x, at, wide, 44, Lang.get("CD_" .. key, word(key)), on and "chinh" or "thuong", function()
					if key == "so" then
						S.set("so", (S.to.so + 1) % (K.SO + 1))
					elseif key == "doHoa" then
						S.set("doHoa", (S.to.doHoa + 1) % (K.DO_HOA + 1))
					else
						S.set(key, not S.to[key])
					end
					U.refresh()
				end)
			end
		end
	end
end
-- đổi thì bảng phải vẽ lại. Âm lượng không tính: AmThanh tự vẽ, dựng lại bảng thì đứt tay kéo
function S.sign(): string
	return ("%s|%s|%s|%s|%d|%d"):format(tostring(S.to.rung), tostring(S.to.tuKhoa), tostring(S.to.goiY), tostring(S.to.banDo), S.to.so, S.to.doHoa)
end

return S
