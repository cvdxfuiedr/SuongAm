-- Vào lại sau rớt mạng, trong cùng một server. Fight giữ máu, bình, số lần gục; Loot giữ cấp, đồ, Đốm Sáng (đều theo UserId, client không gửi gì).
-- File này lo phần còn lại: cả đội vắng thì cho trận đứng yên, chỗ đứng lúc vào lại, chống rời ra để né chết, cất thưởng cho người đang vắng.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage").Shared
local V = require(Shared.VaoLaiLogic)
local BL = require(Shared.BossLogic)
local Kho = require(script.Parent.Kho)
local Loot = require(script.Parent.Loot)
local SuKien = require(script.Parent.SuKien)
local ChonTran = require(script.Parent.ChonTran)

-- onBack(player, số giây vắng, cả đội cùng vắng): DoLuong nghe
local VaoLai = { onBack = nil }
local Fight, Run
local vang = {} -- [UserId] = { luc, x, z, phat } của người đang vắng trong trận này
local lan = {} -- [UserId] = số lần rời lúc nguy hiểm trong trận này
local cho = {} -- [UserId] = { luc, a }: thưởng của trận xong lúc họ đang vắng
local dung = nil -- lúc trận bắt đầu đứng yên, nil = trận đang chạy
local ve = {} -- [player] = { x, z }: vừa vào lại, nhân vật chưa đặt chỗ

local function bao(p: Player, key: string, ...: any)
	local a = table.pack(...)
	task.delay(2, function() -- chờ màn hình của họ sẵn sàng
		if p.Parent then
			Loot.say(p, key, table.unpack(a, 1, a.n))
		end
	end)
end

-- trận mới, hoặc trận bị xóa: quên hết người vắng. Thưởng đang cất thì vẫn giữ
function VaoLai.moi()
	table.clear(vang)
	table.clear(lan)
	table.clear(ve)
	dung = nil
end

-- Fight gọi trước khi cất người vừa rời. Trả về đúng = tính như chết
local function roi(p: Player, d): boolean
	local uid = p.UserId
	ve[p] = nil
	if not V.CHANG[Run.stage] then
		return false
	end
	local root = d.root
	local pos = root and root.Position
	if not pos or pos ~= pos then
		pos = nil
	end
	local nguy = Run.stage == "day" and not d.f.dead and (Fight.inCombat(p) or pos ~= nil and Fight.inFog(pos.X, pos.Z))
	local n, phat = V.roi(lan[uid], nguy)
	lan[uid] = n
	vang[uid] = { luc = Fight.clock(), x = pos and pos.X, z = pos and pos.Z, nguy = nguy, phat = phat }
	return phat
end

-- Fight gọi khi không còn ai. Trả về đúng = giữ trận lại
local function trong(): boolean
	if not V.CHANG[Run.stage] or Run.loading then
		return false
	end
	dung = Fight.clock()
	return true
end

function VaoLai.bo()
	if dung then
		VaoLai.moi()
		Fight.drop()
	end
end

-- Run hỏi mỗi nhịp lúc không có ai: trận có đang được giữ không. Hết hạn thì thôi giữ
function VaoLai.giu(now: number): boolean
	if dung and not V.conHan(dung, now) then
		VaoLai.bo()
	end
	return dung ~= nil
end

-- gọi ĐẦU Fight.onJoin: trận chạy tiếp, hoặc bỏ nếu người vào là người lạ. Trả về đúng = trận cũ vừa bị bỏ
function VaoLai.vao(p: Player): boolean
	local v, now = vang[p.UserId], Fight.clock()
	vang[p.UserId] = nil
	if dung and not v then
		VaoLai.bo()
		return true
	end
	if not v then
		return false
	end
	local dt = dung and Run.doi(function(stageAt)
		return V.vang(dung, stageAt, now)
	end) or 0
	if dung then
		dung = nil
		Fight.resume(p, dt, V.BOSS_CHO)
		Loot.doi(dt)
		SuKien.doi(dt)
		ChonTran.doi(dt)
	end
	ve[p] = Run.stage == "day" and v.x and { x = v.x, z = v.z } or nil
	if v.phat then
		bao(p, "TB_VAO_LAI_PHAT")
	elseif v.nguy then
		bao(p, "TB_VAO_LAI_NHAC", math.max(0, V.THA - lan[p.UserId]))
	else
		bao(p, "TB_VAO_LAI")
	end
	if VaoLai.onBack then
		VaoLai.onBack(p, now - v.luc, dt > 0)
	end
	return false
end

-- gọi SAU Sanh.join (kho của người này đã có sổ): trả thưởng của trận kết thúc lúc họ vắng
function VaoLai.nhan(p: Player)
	local c = cho[p.UserId]
	cho[p.UserId] = nil
	if c and V.conHan(c.luc, Fight.clock()) then
		Kho.award(p, c.a)
		bao(p, "TB_VAO_LAI_THUONG", c.a.xu, #c.a.kinh)
	end
end

-- hết trận: ai đang vắng mà còn hạn thì cất thưởng đúng số đêm họ đã qua. thuong(UserId) = gói thưởng
function VaoLai.cat(thuong: (number) -> any)
	local now = Fight.clock()
	for uid, v in vang do
		if V.conHan(v.luc, now) then
			cho[uid] = { luc = v.luc, a = thuong(uid) }
		end
	end
	for uid, c in cho do
		if not V.conHan(c.luc, now) then
			cho[uid] = nil
		end
	end
	table.clear(vang)
end

-- chỗ vừa rời đi, chỉ dùng một lần. Run tìm chỗ an toàn gần đó
function VaoLai.choCu(p: Player): (number?, number?)
	local c = ve[p]
	ve[p] = nil
	if c then
		return c.x, c.z
	end
	return nil, nil
end

function VaoLai.init(fight, run)
	Fight, Run = fight, run
	Fight.onGone, Fight.onEmpty = roi, trong
	Fight.calm = function(boss, now: number, secs: number)
		BL.calm(boss)
		if boss.state ~= "dead" then
			boss.state, boss.untilT = "recover", now + secs
		end
	end
end

-- cho autotest
function VaoLai.debug()
	return { vang = vang, lan = lan, cho = cho, dung = dung }
end
function VaoLai.luiGio(secs: number) -- coi như đã vắng thêm chừng này giây. Chỉ lùi giờ của Run: chiêu, trụ chuông, sự kiện, giờ có mặt thì bài thử tự lùi
	if dung then
		dung -= secs
		Run.doi(function()
			return -secs
		end)
	end
	for _, v in vang do
		v.luc -= secs
	end
	for _, c in cho do
		c.luc -= secs
	end
end

return VaoLai
