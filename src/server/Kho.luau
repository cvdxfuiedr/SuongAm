-- Lưu Xu Cổ, mảnh kính, kỷ lục của từng người. Luật ở shared/KinhLogic (K.open / K.save giữ khóa phiên).
-- Đọc hỏng thì cho chơi bằng dữ liệu tạm và không bao giờ ghi đè. Studio chưa publish: chỉ nhớ trong bộ nhớ.
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local K = require(game:GetService("ReplicatedStorage").Shared.KinhLogic)

-- memory = true: không đụng DataStore (autotest). onChange(player): dữ liệu vừa đọc xong hoặc vừa đổi
-- onReady(player): vừa đọc xong, gọi đúng 1 lần mỗi lần vào (CaiDatKho)
local Kho = { memory = false, onChange = nil, onReady = nil }

local STORE = "SuongAm_Kho"
local EVERY = 60 -- tự lưu, cũng là nhịp báo "server này còn sống" cho khóa phiên
local GAP = 7 -- Roblox chỉ cho ghi 1 khóa mỗi 6 giây
local store = nil
local fake = {} -- [khóa] = dữ liệu khi chạy bằng bộ nhớ
-- rec = { p, key, ma = mã phiên, d = dữ liệu (nil = đang đọc), state = "tai" | "luu" | "tam", queue = thưởng chờ, dirty, savedAt, busy, gone }
local recs = {} -- [player] = rec
local live = {} -- [rec] = true: chưa ghi xong lần cuối

local function useMemory(why: string)
	if not Kho.memory then
		Kho.memory = true
		warn("[KHO] không dùng được DataStore, chỉ nhớ tới khi tắt server: " .. why)
	end
end

local function update(key: string, fn: (any) -> any): (boolean, any)
	if Kho.memory then
		fake[key] = fn(fake[key]) or fake[key]
		return true, nil
	end
	local ok, err = pcall(function()
		store = store or DataStoreService:GetDataStore(STORE)
		store:UpdateAsync(key, fn)
	end)
	if not ok and RunService:IsStudio() then
		useMemory(tostring(err))
		return update(key, fn)
	end
	return ok, err
end

local function changed(rec)
	if recs[rec.p] == rec and Kho.onChange then
		Kho.onChange(rec.p)
	end
end

local function save(rec, release: boolean?): boolean
	while rec.busy do
		task.wait(0.1)
	end
	if rec.state ~= "luu" then
		return true
	end
	rec.busy = true
	local done = false
	for try = 1, release and 6 or 3 do
		rec.dirty = false
		local wrote = false
		local ok, err = update(rec.key, function(raw)
			local new = K.save(raw, rec.ma, rec.d, os.time(), release)
			wrote = new ~= nil
			return new
		end)
		if ok then
			rec.savedAt, done = os.clock(), true
			if not wrote and not (release and try > 1) then -- lần trước báo lỗi mà thật ra đã ghi thì thôi
				rec.state = "tam"
				warn("[KHO] server khác đã giữ dữ liệu, ngừng ghi: " .. rec.key)
				changed(rec)
			end
			break
		end
		rec.dirty = true
		warn(("[KHO] ghi %s hỏng lần %d: %s"):format(rec.key, try, tostring(err)))
		task.wait(try * 1.5)
	end
	rec.busy = false
	return done
end

local function close(rec)
	if rec.closing then
		return
	end
	rec.closing = true
	save(rec, true)
	live[rec] = nil
end

local function load(rec)
	local fails, waits = 0, 0
	while true do
		local d, why
		local ok, err = update(rec.key, function(raw)
			local new
			new, d, why = K.open(raw, rec.ma, os.time())
			return new
		end)
		if ok and d then
			rec.d, rec.state, rec.savedAt = d, "luu", os.clock()
			break
		elseif ok and why == "ban" then
			-- vừa ở server khác qua: chờ bên đó ghi xong. Bên đó sập thì khóa tự hết hạn
			waits += 1
			if rec.gone and #rec.queue == 0 then
				live[rec] = nil
				return
			end
			task.wait(waits <= 5 and 2 or 7)
		else
			fails += 1
			if ok or fails >= 5 then
				warn(("[KHO] không đọc được %s, chơi bằng dữ liệu tạm: %s"):format(rec.key, tostring(err or why)))
				rec.d, rec.state = K.new(), "tam"
				break
			end
			task.wait(2 ^ (fails - 1))
		end
	end
	for _, a in rec.queue do
		K.receive(rec.d, a)
		rec.dirty = true
	end
	table.clear(rec.queue)
	if rec.gone then
		close(rec)
	else
		if recs[rec.p] == rec and Kho.onReady then
			Kho.onReady(rec.p)
		end
		changed(rec)
	end
end

function Kho.join(p: Player)
	if recs[p] then
		return
	end
	local rec = { p = p, key = "u" .. p.UserId, ma = HttpService:GenerateGUID(false), d = nil, state = "tai", queue = {}, dirty = false, savedAt = 0, busy = false, gone = false, closing = false }
	recs[p], live[rec] = rec, true
	task.spawn(load, rec)
end

function Kho.leave(p: Player)
	local rec = recs[p]
	if rec then
		recs[p] = nil
		rec.gone = true
		if rec.d then
			task.spawn(close, rec)
		end -- còn đang đọc thì load tự đóng
	end
end

-- dữ liệu (nil = đang đọc), trạng thái "tai" | "luu" | "tam"
function Kho.get(p: Player): (any, string)
	local rec = recs[p]
	return rec and rec.d, rec and rec.state or "tai"
end

-- vừa sửa dữ liệu lấy từ Kho.get: ghi sớm và báo cho client.
-- Thứ không đáng ghi ngay (cài đặt, gợi ý đã học) thì đừng gọi: nhịp tự lưu EVERY giây và lần ghi lúc rời game mang theo luôn
function Kho.touch(p: Player)
	local rec = recs[p]
	if rec and rec.d then
		rec.dirty = true
		changed(rec)
	end
end

-- thưởng cuối trận (gói từ K.award). Còn đang đọc dữ liệu thì cất lại, đọc xong tự cộng
function Kho.award(p: Player, a)
	local rec = recs[p]
	if not rec then
		return
	end
	if rec.d then
		K.receive(rec.d, a)
		Kho.touch(p)
	else
		table.insert(rec.queue, a)
	end
end

function Kho.init()
	task.spawn(function()
		while true do
			task.wait(1)
			for _, rec in recs do
				local ago = os.clock() - rec.savedAt
				if rec.state == "luu" and not rec.busy and (rec.dirty and ago > GAP or ago > EVERY) then
					task.spawn(save, rec)
				end
			end
		end
	end)
	game:BindToClose(function()
		for rec in live do
			rec.gone = true
			if rec.d then
				task.spawn(close, rec)
			end
		end
		local till = os.clock() + 25 -- Roblox cho tối đa 30 giây
		while next(live) and os.clock() < till do
			task.wait(0.1)
		end
	end)
end

return Kho
