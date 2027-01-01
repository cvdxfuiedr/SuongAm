-- Nước lên xuống của Map 3 phía server. Công thức mực nước ở shared/NuocLogic, máy khách tự tính theo giờ chung.
-- Ở đây: đặt bảng giờ cho từng chặng, và mấy luật khi nước ngập: người sống dạt vào bờ mất máu, người gục được đưa lên bờ, túi Đốm Sáng nổi lên bờ, quái lội dưới đó thì ẩn.
-- Run gọi doi / ngay / step. CanhGac hỏi Nuoc.ngap() để ẩn quái và boss đứng dưới đáy. Map khác thì mọi hàm đều không làm gì.
local CollectionService = game:GetService("CollectionService")
local Shared = game:GetService("ReplicatedStorage").Shared
local N = require(Shared.NuocLogic)
local K = require(Shared.DamKieu)
local Troi = require(Shared.TroiKieu)
local MAP = require(Shared.RunConfig).MAP
local Dat = require(script.Parent.DatDung)
local ChongHack = require(script.Parent.ChongHack)
local Fog = require(script.Parent.Fog)
local FogLogic = require(Shared.FogLogic)
local Loot = require(script.Parent.Loot)
local Mobs = require(script.Parent.Mobs)

local Nuoc = { co = MAP == 3, onDat = nil, onDoi = nil, dam = nil :: string?, epDam = nil :: string?, epTroi = nil :: string? } -- onDat(player, máu mất): vừa đưa người này lên bờ, cho bài thử
local EVERY = 0.2
local kieu, tu = "cao", 0
local nextAt = 0
local datLo -- độ cao lần cuối đặt mặt nước
local lanTruoc = {} -- [player] = lần trước bị dạt vào bờ
local api, remote
local daCo = {} -- [thẻ] = map có món này

local function gio(): number
	return api and api.clock() or workspace:GetServerTimeNow()
end

function Nuoc.muc(now: number?): number
	return N.muc(kieu, (now or gio()) - tu)
end

-- chỗ thấp dưới đáy đầm đang ngập (hoặc chuông đã báo sắp ngập thì chưa tính)
function Nuoc.ngap(): boolean
	return Nuoc.co and N.sau(Nuoc.muc(), N.RUT - 1)
end

function Nuoc.sau(y: number): boolean
	return Nuoc.co and N.sau(Nuoc.muc(), y)
end

function Nuoc.kieu(): (string, number)
	return kieu, tu
end

-- server chỉ đặt mặt nước ở mực đứng yên: lúc đang chảy thì máy khách tự vẽ, server khỏi gửi từng nhịp
local function datMat(now: number)
	local d, con = N.sap(kieu, now - tu)
	local y = (d and con <= 0) and d.den or Nuoc.muc(now)
	if y ~= datLo then
		datLo = y
		for _, p in CollectionService:GetTagged(N.THE.mat) do
			p.Position = Vector3.new(p.Position.X, y - p.Size.Y / 2, p.Position.Z)
		end
	end
end

-- đổi bảng giờ. from: giây bắt đầu (giờ chung), bỏ trống là từ lúc này
function Nuoc.doi(moi: string, from: number?)
	if not Nuoc.co then
		return
	end
	kieu, tu = moi, from or gio()
	workspace:SetAttribute(N.TU, tu)
	workspace:SetAttribute(N.KIEU, kieu)
	Dat.KHO = N.kho(kieu, gio() - tu)
	datMat(gio())
end

local function moCua(mo: boolean)
	for _, p in CollectionService:GetTagged(N.THE.cua) do
		p.CanCollide, p.CanQuery, p.Transparency = not mo, not mo, mo and 1 or 0
	end
end

-- đầu trận: bốc kiểu đầm, giữ tới hết trận. thu: place thử ghim seed thì không đổi kiểu, bài nào cần thì tự ép bằng Nuoc.epDam. Trả về số nhân Đốm Sáng
function Nuoc.tran(seed: number, thu: boolean): number
	Nuoc.dam = Nuoc.epDam or Nuoc.co and not thu and K.pick(seed, function(the)
		daCo[the] = daCo[the] or #CollectionService:GetTagged(the) > 0 -- CoQuan đang chạy thì cất bản gốc đi, nên nhớ lại
		return daCo[the]
	end) or nil
	workspace:SetAttribute(K.THUOC_TINH, Nuoc.dam)
	workspace:SetAttribute(Troi.THUOC_TINH, Nuoc.epTroi or not thu and Troi.pick(MAP, seed) or nil) -- Map 1, Map 2: chỉ đổi trời
	return Nuoc.dam and K.BANG[Nuoc.dam].dom or 1
end

-- quái của một trại theo kiểu đầm của trận
function Nuoc.trai(loai, ngap: boolean, x: number, z: number)
	return K.trai(Nuoc.dam, loai, ngap, x, z)
end

-- đầu ngày. startAt: đầu ngày theo giờ của trận
function Nuoc.ngay(day: number, ngan: boolean, startAt: number)
	if not Nuoc.co then
		return
	end
	table.clear(lanTruoc)
	moCua(N.moCua(day, ngan))
	Nuoc.doi(N.ngay(day, ngan), startAt)
end

-- đứng yên hết đêm: giữ mực của cuối ngày
function Nuoc.dem(day: number, ngan: boolean)
	Nuoc.doi((ngan or day <= 1) and "cao" or "rut")
end

-- trận vừa đứng yên dt giây (cả đội vắng): dời theo
function Nuoc.dich(dt: number)
	if Nuoc.co then
		Nuoc.doi(kieu, tu + dt)
	end
end

-- chỗ khô gần nhất, tránh quái đang đứng sát, và nằm trong vòng sáng: đẩy người ra ngoài sương thì khác gì giết họ
local function bo(x: number, z: number, tranh: boolean?): Vector3?
	local function thoang(px: number, pz: number): boolean
		for _, m in Mobs.list() do
			if (m.x - px) ^ 2 + (m.z - pz) ^ 2 < 14 * 14 then
				return false
			end
		end
		return true
	end
	local vong = tranh and Fog.state(gio())
	local trong = vong and (Dat.gan(x, z, function(px: number, pz: number): boolean
		return FogLogic.outside(vong, px, pz) < -8 and thoang(px, pz)
	end, 0, 320, 5) or Dat.gan(x, z, function(px: number, pz: number): boolean
		return FogLogic.outside(vong, px, pz) < -2
	end, 0, nil, 5))
	return trong or tranh and Dat.gan(x, z, thoang, 0, 500, 5) or Dat.gan(x, z, nil, 0, nil, 5)
end
Nuoc.bo = bo

local function vaoBo(e, now: number)
	local p = e.player
	local guc = p:GetAttribute("ChoCuu") == true
	if e.dead and not guc then
		return -- chết hẳn rồi, sắp dậy ở trụ chuông
	end
	local at = bo(e.x, e.z, true)
	if not at then
		return
	end
	ChongHack.place(p, CFrame.new(at.X, at.Y + 3.2, at.Z))
	if e.root then
		e.root.AssemblyLinearVelocity = Vector3.zero
	end
	local mat = 0
	if not guc then
		mat = N.mat(e.f.hp, e.f.hpMax, lanTruoc[p] and now - lanTruoc[p])
		lanTruoc[p] = now
		if mat > 0 then
			api.hurt(p, mat, "nuoc")
		end
		e.f.invulnUntil = math.max(e.f.invulnUntil, now + N.LEN_BO)
	end
	remote:FireClient(p, "bo", mat)
	if Nuoc.onDat then
		Nuoc.onDat(p, mat)
	end
end

function Nuoc.step(now: number)
	if not Nuoc.co or now < nextAt and nextAt < now + 5 then
		return
	end
	nextAt = now + EVERY
	Dat.KHO = N.kho(kieu, now - tu)
	datMat(now)
	local muc = Nuoc.muc(now)
	for _, e in api.players() do
		if N.sau(muc, e.y) and not (e.y < Dat.DAY) then -- lọt hẳn khỏi map thì DiChuyenMap lo
			vaoBo(e, now)
		end
	end
	Loot.noiTui(function(y: number): boolean
		return N.sau(muc, y)
	end, bo)
	for _, m in Mobs.list() do
		if m.state ~= "dead" and not m.nuoc and N.sau(muc, m.y) then
			if m.onNgap then -- quái trại, boss trại: CanhGac tự cất
				m.onNgap(m)
			else -- quái gọi riêng (kẻ săn, lính sự kiện): lên bờ
				local at = bo(m.x, m.z)
				if not (at and Mobs.jump(m, at.X, at.Y, at.Z)) then
					m.nuoc = true -- không có chỗ thì để yên, khỏi dò lại mỗi nhịp
				end
			end
		end
	end
end

function Nuoc.init(a)
	if not Nuoc.co then
		return
	end
	api = a
	remote = Instance.new("RemoteEvent")
	remote.Name = "Nuoc"
	remote.Parent = api.net
	remote.OnServerEvent:Connect(function() end) -- không ai được gửi lên đây
	Loot.ngap = function(y: number): boolean
		return Nuoc.sau(y)
	end
	Loot.uot = function(y: number): boolean
		return Nuoc.co and y < Nuoc.muc() - 2 -- nước nông 1,5 stud, hay đáy đầm lúc cạn xâm xấp 1 stud, thì hòm cứ nằm đó
	end
	Loot.bo = bo
	Nuoc.doi("cao")
end

return Nuoc
