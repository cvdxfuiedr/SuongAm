-- CƠ QUAN trong Map 1: chỉ đặt mốc gắn thẻ, luật và hình tạm do game lo (docs/hop-dong-co-quan.md, nhánh co-quan).
-- Chạy SAU mọi phần dựng khác: nó dò chỗ trống bằng tia, nên sửa nhà cửa rồi thì chạy lại. Mốc tàng hình, không chặn, nằm trong Map1.CoQuan.
-- Muốn thay hình tạm: làm Model cùng cỡ, cùng hướng, chép thẻ và thuộc tính sang rồi xóa mốc.
local CS = game:GetService("CollectionService")
local g = MOI("CoQuan")
local tia, hop = RaycastParams.new(), OverlapParams.new() tia.RespectCanCollide, hop.RespectCanCollide = true, true
local dem, loi = {}, {}
local function MOC(loai, ten, cf, co, tt) local p = Instance.new("Part") p.Name, p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow, p.Transparency = loai.."_"..ten, true, false, false, false, false, 1
	p.Size, p.CFrame = co, cf for k, v in tt or {} do p:SetAttribute(k, v) end p.Parent = g CS:AddTag(p, "CoQuan_"..loai) dem[loai] = (dem[loai] or 0)+1 return p end
local function XA(p, d) local r = W:Raycast(p, d, tia) return r and r.Distance or 999 end
local function DAT(x, z, y) local r = W:Raycast(V(x,y+12,z), V(0,-60,0), tia) return r and r.Position.Y end -- mặt đi được, y = độ cao áng chừng
local function NHIN(x, z, tx, tz) return CFrame.lookAt(V(0,0,0), V(tx-x,0,tz-z)).Rotation end
-- khối chắn đường (lỗ tên, đèn) phải đứng ngoài lòng đường lát và cách rương, trụ, chỗ người bán ít nhất 9
local function KHUAT(x, z) for _, d in BC.duong do if d.kieu == "lat" then for j = 1, #d.diem-1 do local a, b = V(d.diem[j][1],0,d.diem[j][2]), V(d.diem[j+1][1],0,d.diem[j+1][2]) local u = b-a local k = math.clamp((V(x,0,z)-a):Dot(u)/math.max(u:Dot(u),1e-6),0,1) if (V(x,0,z)-a-u*k).Magnitude < d.rong/2+1 then return false end end end end
	for _, l in {BC.diem, BC.diemThem or {}} do for _, d in l do if d.loai ~= "Trai" and d.loai ~= "BossNho" and (d.x-x)^2+(d.z-z)^2 < 81 then return false end end end return true end
-- chỗ trống gần (x, z) nhất cho khối co, đất phẳng; hop_ = thêm điều kiện
local function TRONG(x, z, y, co, xa, them) for r = 0, xa or 30, 3 do for i = 0, r == 0 and 0 or 15 do local a = i*pi/8 local px, pz = x+cos(a)*r, z+sin(a)*r local d = DAT(px, pz, y)
	if d and math.abs(d-y) < 5 then local ok = true for _, s in {{1,1},{1,-1},{-1,1},{-1,-1}} do local e = DAT(px+s[1]*co.X/2, pz+s[2]*co.Z/2, y) if not e or math.abs(e-d) > 0.8 then ok = false end end
		if ok and #W:GetPartBoundsInBox(CF(px,d+co.Y/2+1.1,pz), co, hop) == 0 and (not them or them(px, d, pz)) then return V(px,d,pz) end end end end end

---------------------------------------------------------------- cửa lối tắt: khóa từ ngoài, trong mở không mất gì
MOC("CuaTat", "ThapBac", CF(0,56,-69), V(20.4,28.4,1.6)) -- gian thờ (ngoài) vào lòng tháp (trong)
-- cổng phụ tây bắc: ngoài là phía tây bắc, trong là nghĩa địa. Tim lối và bề rộng đo lại mỗi lần dựng
do local ra = V(-1,0,-1).Unit local ngang = V(-ra.Z,0,ra.X) local p = V(-430,3,-378) local a, b = XA(p,-ngang*40), XA(p,ngang*40) local cao = XA(p,V(0,60,0))+3
	if a+b < 26 and cao < 40 then local t = p+ngang*(b-a)/2 MOC("CuaTat", "CongPhu", CFrame.lookAt(V(t.X,cao/2,t.Z), V(t.X,cao/2,t.Z)+ra), V(a+b+0.4,cao,1.6)) else table.insert(loi, "cổng phụ: rộng "..a+b.." cao "..cao) end end

---------------------------------------------------------------- Đồn Canh: cổng nam đóng, cần gạt bên trong; vào bằng đoạn tường vỡ phía tây
MOC("Cua", "DonCanh", CF(1014,9.5,-1460), V(17,19,1.2), {Id="don"})
do local p = TRONG(1031, -1474, 0, V(4,6,4), 14) if p then MOC("CanGat", "DonCanh", CF(p.X,p.Y+2.5,p.Z)*NHIN(p.X,p.Z,1014,-1500), V(2,5,2), {Noi="don"}) else table.insert(loi, "cần gạt đồn") end end

---------------------------------------------------------------- bẫy tên: {tên, x, z phiến đá, độ cao, hướng ưa thích của lỗ tên (độ), giây báo trước}. Kèm một đèn trụ soi được bẫy
for i, q in {{"PhoChinh",0,474,0,0},{"NghiaDia",-262,-262,0,200},{"SanTap",300,-318,0,300},{"GianTho",0,-138,41,200},{"DonCanh",1000,-1545,0,180},{"MoDa",930,-655,-28,0},{"GoTreoCo",-905,-120,24,90},{"TraiVay",-812,742,0,160},{"CauDanNuoc",-215,-930,0,40},{"CauThuPhi",700,1300,0,0}} do
	local p = TRONG(q[2], q[3], q[4], V(5,5,5), 24) local ten
	if p then for k = 0, 15 do local a = rad(q[5]+(k%2 == 0 and 1 or -1)*math.ceil(k/2)*22.5) for _, r in {24,30,18,14} do if ten then break end local x, z = p.X+cos(a)*r, p.Z+sin(a)*r
		local d = DAT(x, z, p.Y) if d and math.abs(d-p.Y) < 1.2 and KHUAT(x, z) and #W:GetPartBoundsInBox(CF(x,d+4,z), V(5,5.6,5), hop) == 0 then local o = V(x,d+3.4,z) local h = V(p.X-x,0,p.Z-z).Unit
			local thong = true for _, s in {-1.6,0,1.6} do if XA(o+V(-h.Z,0,h.X)*s, h*(r+14)) < r+13 then thong = false end end if thong then ten = {o, h} end end end end end
	if not ten then table.insert(loi, "bẫy "..q[1]) continue end
	MOC("LoTen", q[1], CFrame.lookAt(ten[1]+V(0,-0.2,0), ten[1]+V(0,-0.2,0)+ten[2]), V(4,6.4,2.6), {Id="ten"..i}) MOC("BanDap", q[1], CF(p.X,p.Y+0.15,p.Z)*CFrame.lookAt(V(0,0,0),ten[2]).Rotation, V(5,0.3,5), {Id="bay"..i, Noi="ten"..i})
	local n = V(-ten[2].Z,0,ten[2].X) local d = TRONG(p.X+n.X*20, p.Z+n.Z*20, p.Y, V(3,10,3), 30, function(x, _, z) return (V(x,0,z)-V(p.X,0,p.Z)).Magnitude > 9 and KHUAT(x, z) end)
	if d then MOC("DenTru", q[1], CF(d.X,d.Y+4.5,d.Z), V(2,9,2)) else table.insert(loi, "đèn "..q[1]) end end

---------------------------------------------------------------- tường nứt: bịt ngõ hẹp giữa phố, ngõ nào cũng còn đường vòng. {x, z, hướng ngõ (độ)}
for i, q in {{36,513,0},{-180,-468,45},{252,414,90},{387,-9,0},{54,-459,0},{-189,324,90},{396,72,45},{-468,63,0}} do local a = rad(q[3]) local d, y = V(cos(a),0,sin(a)), DAT(q[1], q[2], 0) or 0 local n = V(-d.Z,0,d.X) local p = V(q[1],y+4,q[2])
	local l, r = XA(p,-n*20), XA(p,n*20) if l+r > 16 then table.insert(loi, "ngõ "..i) continue end local t = p+n*(r-l)/2 MOC("TuongNut", "Ngo"..i, CFrame.lookAt(V(t.X,y+6,t.Z), V(t.X,y+6,t.Z)+d), V(l+r+0.6,13,1.8)) end

---------------------------------------------------------------- lính canh báo động: {tên, x, z, độ cao, nhìn về x, z, tầm hú}
for _, q in {{"PhoChinh",14,452,0,0,560,90},{"SanTap",392,-228,0,440,-60,100},{"DonCanh",1014,-1428,0,1014,-1300,120},{"MoDa",915,-478,0,890,-300,130},{"GoTreoCo",-915,-92,24,-915,20,90},{"TraiVay",-690,800,0,-500,800,120},{"LangChay",-900,1420,0,-780,1330,110},{"CauDanNuoc",-250,-900,0,-120,-960,90},{"CauThuPhi",738,1330,0,640,1330,100}} do
	local p = TRONG(q[2], q[3], q[4], V(4,6.5,4), 27, function(x, d, z) local h = V(q[5]-x,0,q[6]-z).Unit return XA(V(x,d+4,z), h*32) > 31 end)
	if p then MOC("BaoDong", q[1], CF(p.X,p.Y+3,p.Z)*NHIN(p.X,p.Z,q[5],q[6]), V(3,6,3), {Tam=q[7]}) else table.insert(loi, "lính canh "..q[1]) end end

---------------------------------------------------------------- trời, tiếng theo khu: khối nhỏ hơn thắng khi chồng nhau
MOC("Khu", "TrongThanh", CF(0,75,0), V(1130,170,1130), {Mau="pho", Ten="TrongThanh"})
MOC("Khu", "Thap", CF(0,205,-20), V(410,334,410), {Mau="thap", Ten="Thap"})
MOC("Khu", "MoDa", CF(930,-19,-640), V(330,26,290), {Mau="ham", Ten="MoDa"})
for _, q in {{"DoiTro",-88,1402,340},{"LangChay",-970,1485,250},{"TraiVay",-800,760,310}} do MOC("Khu", q[1], CF(q[2],45,q[3]), V(q[4],120,q[4]), {Mau="tro", Ten=q[1]}) end

local s = "" for k, n in dem do s ..= k.." "..n.."  " end print(s) for _, x in loi do print("CHƯA ĐẶT ĐƯỢC:", x) end
for _, p in g:GetChildren() do print(p.Name, string.format("%.0f, %.1f, %.0f | cỡ %.1f x %.1f x %.1f", p.Position.X, p.Position.Y, p.Position.Z, p.Size.X, p.Size.Y, p.Size.Z)) end
