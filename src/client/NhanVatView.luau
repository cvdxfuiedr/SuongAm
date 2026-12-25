-- Hình của kỹ năng nhân vật: khiên, dây bẫy, mưa tên, ấn, bóng múa, mũi tên. Server gửi tin "phep" (xem NhanVatLogic.show).
-- Mẫu lấy theo tên trong art/HieuUngNhanVat.rbxm, thiếu thì Fx dựng khối trơn. Màu ở bảng dưới.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HL = require(ReplicatedStorage.Shared.NhanVatLogic)
local H = require(ReplicatedStorage.Shared.NhanVat)
local ArtNames = require(ReplicatedStorage.Shared.ArtNames)
local Fx = require(script.Parent.Fx)

local V = { drawn = 0, shots = 0, casts = 0 } -- đếm cho autotest
local things = {} -- [id] = { z, parts, step(now) }
local flying = {} -- mũi tên đang bay
local FLAT = CFrame.Angles(0, 0, math.rad(90))
local AWAY = CFrame.new(0, -300, 0)
local COLOR = { khien = { 214, 176, 96 }, day = { 206, 196, 170 }, mua = { 126, 190, 140 }, lua = { 255, 120, 50 }, gio = { 130, 220, 200 }, troi = { 176, 130, 240 }, bong = { 226, 86, 84 } }

local function rgb(c)
	return Color3.fromRGB(c[1], c[2], c[3])
end
local function take(t, name: string, color)
	local p = Fx.take(name)
	if color then
		p.Color = rgb(color)
	end
	table.insert(t.parts, p)
	return p
end

-- vòng tròn mảnh trên đất
local function ring(t, z, r: number, color)
	local n, out = 20, {}
	for i = 1, n do
		local p = take(t, "VienBao", color)
		local a = i / n * 2 * math.pi
		p.Size = Vector3.new(2 * math.pi * r / n * 1.04, p.Size.Y, p.Size.Z)
		p.CFrame = CFrame.new(z.x, z.y + 0.2, z.z) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -r)
		out[i] = p
	end
	return out
end

local make = {}

function make.khien(t, z)
	ring(t, z, z.r, COLOR.khien)
	local list = {}
	for i = 1, 10 do
		list[i] = take(t, "KhienSat")
	end
	t.step = function(now)
		local up = math.clamp((now - z.from) / 0.25, 0, 1) * math.clamp((z.till - now) / 0.4, 0, 1)
		for i, p in list do
			local a = i / #list * 2 * math.pi
			p.CFrame = CFrame.new(z.x, z.y + p.Size.Y * (up - 0.55), z.z) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -z.r) * CFrame.Angles(math.rad(-8), 0, 0)
		end
	end
end

function make.day(t, z)
	local base = CFrame.new(z.x, z.y, z.z) * CFrame.Angles(0, z.yaw, 0)
	for _, k in { -1, 1 } do
		local p = take(t, "CocDay")
		p.CFrame = base * CFrame.new(k * z.r, p.Size.Y / 2 - 0.4, 0) * CFrame.Angles(0, 0, math.rad(k * -14))
	end
	for i = 1, 2 do
		local p = take(t, "SoiDay", COLOR.day)
		p.Size = Vector3.new(z.r * 2, p.Size.Y, p.Size.Z)
		p.CFrame = base * CFrame.new(0, 0.5 + i * 0.6, 0)
	end
end

function make.mua(t, z)
	ring(t, z, z.r, COLOR.mua)
	local list = {}
	for i = 1, 22 do
		local a = i * 2.4
		list[i] = { p = take(t, "TenRoi"), x = math.sin(a) * z.r * math.sqrt(i / 22), z = math.cos(a) * z.r * math.sqrt(i / 22), off = (i * 0.37) % 0.7 }
	end
	t.step = function(now)
		for _, k in list do
			local u = ((now - z.from + k.off) % 0.7) / 0.7
			-- nửa đầu rơi, nửa sau cắm trên đất
			local h = u < 0.45 and 34 * (1 - u / 0.45) or 0
			k.p.CFrame = CFrame.new(z.x + k.x, z.y + h + k.p.Size.Y * 0.4, z.z + k.z) * CFrame.Angles(math.rad(7), 0, math.rad(5))
		end
	end
end

function make.an(t, z)
	local c = COLOR[z.kind]
	local nest = z.kind == "gio" and 1 or z.kind == "troi" and 2 or 0 -- đặt chồng một chỗ vẫn thấy đủ 3 vòng
	local rim = ring(t, z, z.r - nest * 0.55, c)
	local disc, core = take(t, "DauAn", c), {}
	local wide = z.r * (1.1 - nest * 0.3)
	disc.Size, disc.CFrame = Vector3.new(disc.Size.X, wide, wide), CFrame.new(z.x, z.y + 0.14 + nest * 0.06, z.z) * FLAT
	for i = 1, 3 do
		core[i] = take(t, "VienBao", c)
		core[i].Size = Vector3.new(z.kind == "gio" and 3.2 or 2.2, 0.3, 0.35)
	end
	t.step = function(now)
		local s = now - z.from
		-- lửa nhọn dần lên, gió xoay nhanh, trói khép thành tam giác nằm sát đất
		for i, p in core do
			local a = i / 3 * 2 * math.pi + s * (z.kind == "gio" and 4 or z.kind == "lua" and 1.2 or 0.4)
			local tilt = z.kind == "lua" and 62 or z.kind == "gio" and 18 or 0
			p.CFrame = CFrame.new(z.x, z.y + (z.kind == "troi" and 0.6 or 1.9 + math.sin(s * 2) * 0.3), z.z) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -1.3) * CFrame.Angles(0, 0, math.rad(tilt))
		end
		local fade = math.clamp((z.till - now) / 2, 0, 1)
		for _, p in rim do
			p.Transparency = 0.85 - 0.6 * fade
		end
	end
end

-- bóng múa: bộ đồ Kịch Sĩ rỗng ruột, ráp ở tư thế dang tay
local STAND = {
	Head = CFrame.new(0, 4.6, 0), UpperTorso = CFrame.new(0, 3.2, 0), LowerTorso = CFrame.new(0, 2.2, 0),
	LeftUpperArm = CFrame.new(-1.6, 3.7, 0) * CFrame.Angles(0, 0, math.rad(-70)), RightUpperArm = CFrame.new(1.6, 3.7, 0) * CFrame.Angles(0, 0, math.rad(70)),
	LeftLowerArm = CFrame.new(-2.7, 4, 0) * CFrame.Angles(0, 0, math.rad(-80)), RightLowerArm = CFrame.new(2.7, 4, 0) * CFrame.Angles(0, 0, math.rad(80)),
}
local function ghost(t)
	local art = ReplicatedStorage.DoHoa:FindFirstChild("NhanVat")
	local src = art and art:FindFirstChild("KichSi")
	local g = { parts = {}, offs = {} }
	for name, at in STAND do
		local m = src and src:FindFirstChild(name)
		local khop = m and m:FindFirstChild(ArtNames.KHOP)
		for _, x in khop and m:GetDescendants() or {} do
			if x:IsA("BasePart") and x ~= khop and x.Name ~= ArtNames.NGUOI_MAU and not x:FindFirstAncestor(ArtNames.NGUOI_MAU) then
				local c = x:Clone()
				c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch, c.CastShadow = true, false, false, false, false
				c.Transparency = math.max(0.25, c.Transparency)
				c.Parent = workspace
				table.insert(g.parts, c)
				table.insert(g.offs, at * khop.CFrame:ToObjectSpace(x.CFrame))
			end
		end
	end
	if #g.parts == 0 then
		local p = take(t, "BongMua", COLOR.bong)
		g.parts, g.offs = { p }, { CFrame.new(0, 3, 0) }
	else
		t.own = t.own or {}
		table.move(g.parts, 1, #g.parts, #t.own + 1, t.own)
	end
	return g
end

function make.bong(t, z)
	ring(t, z, z.r, COLOR.bong)
	local list = {}
	for i = 1, H.LIST.KichSi.Bong.count do
		list[i] = ghost(t)
	end
	t.step = function(now)
		for i, at in HL.dancers(z, now) do
			local g, s = list[i], now * 5 + i * 2
			local base = CFrame.new(at.x, at.y + 0.4 + math.abs(math.sin(s)) * 0.9, at.z) * CFrame.Angles(0, at.yaw + s * 0.9, math.rad(math.sin(s) * 10))
			local cfs = {}
			for k, off in g.offs do
				cfs[k] = base * off
			end
			workspace:BulkMoveTo(g.parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end
end

local function remove(id: number)
	local t = things[id]
	if t then
		things[id] = nil
		for _, p in t.parts do
			Fx.give(p)
		end
		for _, p in t.own or {} do
			p:Destroy()
		end
	end
end

local function handOf(userId: number): Vector3?
	local p = Players:GetPlayerByUserId(userId)
	local c = p and p.Character
	local hand = c and (c:FindFirstChild("LeftHand") or c:FindFirstChild("HumanoidRootPart"))
	return hand and hand.Position
end

local function shoot(e, now: number)
	local from = handOf(e.userId)
	if not from then
		return
	end
	V.shots += 1
	local to = Vector3.new(e.x, e.y, e.z)
	local p = Fx.take(e.xuyen and "MuiTenXuyen" or "MuiTen")
	table.insert(flying, { p = p, from = from, to = to, at = now, secs = math.max(0.05, (to - from).Magnitude / (e.xuyen and 260 or 190)) })
	Fx.play("BanCung", from)
end

local CAST = { TienPhong_skill = "QuatDat", KichSi_skill = "DoiMatNa" }
function V.event(e, now: number)
	if e.op == "dat" then
		remove(e.id)
		local t = { z = e, parts = {} }
		things[e.id] = t
		V.drawn += 1
		if make[e.type] then
			make[e.type](t, e)
		end
	elseif e.op == "mat" then
		remove(e.id)
	elseif e.op == "xoa" then
		for id in table.clone(things) do
			remove(id)
		end
	elseif e.op == "no" then
		if things[e.id] then
			things[e.id].z.till = e.till -- ấn mọc lại: nằm thêm trọn thời gian
		end
		Fx.play("NoAn", Vector3.new(e.x, e.y + 1.5, e.z))
		Fx.kick(0.6)
	elseif e.op == "ban" then
		shoot(e, now)
	elseif e.op == "cast" then
		V.casts += 1
		local fx, fz = -math.sin(e.yaw), -math.cos(e.yaw)
		local front = e.id == "TienPhong" and e.what == "skill" and 5 or 0
		Fx.play(CAST[e.id .. "_" .. e.what] or "TungChieu", Vector3.new(e.x + fx * front, e.y + 1.5, e.z + fz * front), (e.what == "ult" and "CC_" or "KN_") .. e.id)
		if e.what == "ult" or front > 0 then
			Fx.kick(0.5)
		end
	end
end

function V.step(now: number)
	for id, t in things do
		if now > t.z.till + 0.5 then
			remove(id) -- tin "mat" lạc thì tự dọn
		elseif t.step then
			t.step(now)
		end
	end
	for i = #flying, 1, -1 do
		local a = flying[i]
		local u = (now - a.at) / a.secs
		if u >= 1 then
			Fx.give(a.p)
			table.remove(flying, i)
		else
			local at = a.from:Lerp(a.to, u)
			a.p.CFrame = (a.to - a.from).Magnitude > 0.1 and CFrame.lookAt(at, a.to) or AWAY
		end
	end
end

function V.debug()
	return things
end

return V
