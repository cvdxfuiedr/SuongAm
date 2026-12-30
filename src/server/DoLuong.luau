-- Đo người chơi bằng AnalyticsService: vào sảnh, bắt đầu trận, quái đầu, rương đầu, qua đêm, hạ trùm, thua ở đâu, thoát lúc nào.
-- Chỉ nghe tin từ Run, Fight, Loot, Mobs, không quyết định gì trong trận. Lỗi ở đây chỉ in cảnh báo một lần, trận chạy tiếp.
-- Không gửi tên, mã người chơi hay chữ người chơi gõ. Studio thì Roblox không ghi gì. Xem số: Creator Hub, mục Analytics, Funnels và Custom.
local AnalyticsService = game:GetService("AnalyticsService")
local HttpService = game:GetService("HttpService")
local D = require(script.Parent.DoLuongLogic)
local Loot = require(script.Parent.Loot)
local Mobs = require(script.Parent.Mobs)
local VaoLai = require(script.Parent.VaoLai)
local ChonTran = require(script.Parent.ChonTran)

local F1, F2, F3 = Enum.AnalyticsCustomFieldKeys.CustomField01.Name, Enum.AnalyticsCustomFieldKeys.CustomField02.Name, Enum.AnalyticsCustomFieldKeys.CustomField03.Name

local DoLuong = {}
-- ba kiểu gửi. Bài test thay bằng hàm ghi lại
DoLuong.gui = {
	nguoiMoi = function(p: Player, i: number, ten: string, map: string)
		AnalyticsService:LogOnboardingFunnelStepEvent(p, i, ten, { [F1] = map })
	end,
	pheu = function(p: Player, pheu: string, ma: string, i: number, ten: string, o)
		AnalyticsService:LogFunnelStepEvent(p, pheu, ma, i, ten, { [F1] = o[1], [F2] = o[2], [F3] = o[3] })
	end,
	suKien = function(p: Player, ten: string, so: number, o)
		AnalyticsService:LogCustomEvent(p, ten, so, { [F1] = o[1], [F2] = o[2], [F3] = o[3] })
	end,
}

local Fight, Run
local moi = {} -- [player] = bước của người mới
local tran = {} -- [UserId] = { ma, rec, kieu }: phễu của trận đang chạy. Theo UserId để rớt mạng vào lại vẫn là lượt đó. Chỉ nằm trong bộ nhớ, không gửi đi
local daBao = false

local function thu(fn, ...)
	local ok, err = pcall(fn, ...)
	if not ok and not daBao then
		daBao = true
		warn("[DO] gửi số đo hỏng, trận vẫn chạy: " .. tostring(err))
	end
end

local function kieu(): string
	return Run.ngan and "ngan" or "du"
end

local function truong(): { string }
	return { (kieu() == "ngan" and "Tran ngan" or "Tran du") .. " - " .. ChonTran.map().ten, D.cho(Run.stage, Run.day, Run.boss), D.doi(Fight.count(), Run.bac) }
end

local function phut(): number
	local trong = Run.stage ~= "wait" and Run.stage ~= "lobby"
	return trong and math.floor(math.max(0, Fight.clock() - Run.beganAt) / 6) / 10 or 0
end

local function lam(p: Player, viec: string)
	local m = moi[p]
	if m then
		local v = (viec == "dem1" or viec == "trum") and "dem" or viec
		for _, i in D.lam(m, v) do
			DoLuong.gui.nguoiMoi(p, i, m.buoc[i].ten, ChonTran.map().ten)
		end
	end
	local t = tran[p.UserId]
	if t then
		for _, i in D.lam(t.rec, viec) do
			DoLuong.gui.pheu(p, D.PHEU[t.kieu].ten, t.ma, i, t.rec.buoc[i].ten, truong())
		end
	end
end

local function vaoTran(p: Player)
	if not tran[p.UserId] then
		local k = kieu()
		tran[p.UserId] = { ma = HttpService:GenerateGUID(false), kieu = k, rec = D.moi(D.PHEU[k].buoc) }
	end
	lam(p, "vao")
end

local function moiNguoi(fn, ...)
	for _, p in game:GetService("Players"):GetPlayers() do
		thu(fn, p, ...)
	end
end

local function chang(s: string, tin)
	if s == "lobby" then
		table.clear(tran)
	elseif s == "day" and Run.day == 1 then
		table.clear(tran)
		moiNguoi(vaoTran)
	elseif s == "dawn" then
		moiNguoi(lam, "dem" .. Run.day)
	elseif s == "result" then
		if tin.won then
			moiNguoi(lam, "trum")
		end
		local o = truong()
		o[2] = tin.won and "Thang" or "Thua " .. D.cho("night", Run.day, Run.boss)
		moiNguoi(function(p)
			DoLuong.gui.suKien(p, "KetTran", phut(), o)
		end)
	end
end

-- chen vào sau một tin có sẵn: việc cũ chạy trước, y như cũ
local function nghe(o, ten: string, fn)
	local cu = o[ten]
	o[ten] = function(...)
		if cu then
			cu(...)
		end
		thu(fn, ...)
	end
end

-- gọi sau Run.init, trước Fight.init
function DoLuong.init(fight, run)
	Fight, Run = fight, run
	nghe(Fight, "onJoin", function(p)
		moi[p] = D.moi(D.NGUOI_MOI)
		lam(p, "sanh")
		if Run.stage ~= "wait" and Run.stage ~= "lobby" and Run.stage ~= "result" then
			vaoTran(p) -- vào giữa trận
		end
	end)
	nghe(Fight, "onLeave", function(p)
		moi[p] = nil
		local o = truong()
		o[3] = D.doi(Fight.count() + 1, Run.bac) -- lúc này người đi đã bị trừ ra
		DoLuong.gui.suKien(p, "RoiGame", phut(), o)
	end)
	nghe(Run, "onStage", chang)
	nghe(VaoLai, "onBack", function(p, secs: number, caDoi: boolean) -- vắng mấy giây, có phải cả đội cùng vắng không
		local o = truong()
		o[3] = caDoi and "Ca doi vang" or "Con dong doi"
		DoLuong.gui.suKien(p, "VaoLai", math.floor(secs), o)
	end)
	nghe(Loot, "onOpen", function(p)
		lam(p, "ruong")
	end)
	nghe(Mobs, "onDead", function(info)
		if info.by then
			lam(info.by, "quai")
		end
	end)
end

return DoLuong
