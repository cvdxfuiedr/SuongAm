-- Làm nhẹ khi nhìn xa: LocalScript XaGan trong StarterPlayerScripts. Vật gắn thẻ "XaGan" có thuộc tính Tam (tâm) và Xa (tầm đổi):
-- gần thì hiện thư mục Gan, xa quá tầm thì ẩn Gan và hiện Xa. Tháp không có thư mục Xa vì bóng xa ThapXa luôn hiện sẵn, nằm chìm trong vách
local thap = KHO:FindFirstChild("Thap") if thap then thap:SetAttribute("Tam", V(0,0,-60)) thap:SetAttribute("Xa", 450) thap:AddTag("XaGan") end
-- xác tháp đổ cách tháp hơn 300 nên tính tầm riêng, không thì đứng ngay cạnh phía tây nó đã biến mất
local xacMoi = thap and thap:FindFirstChild("XacThap") if xacMoi then local cu = KHO:FindFirstChild("XacThap") if cu then cu:Destroy() end xacMoi.Parent = KHO xacMoi:SetAttribute("Tam", V(-300,0,20)) xacMoi:SetAttribute("Xa", 450) xacMoi:AddTag("XaGan") end
-- tấm lấp ô cửa của ThapXa: chỉ hiện khi tháp chi tiết đã ẩn, không thì nhìn xa tháp như bộ khung rỗng. Nằm trong ThapXa để luôn có trong máy
local tx = KHO:FindFirstChild("ThapXa") if tx then local cu = tx:FindFirstChild("LapThap") if cu then cu:Destroy() end
	local m = Instance.new("Model") m.Name = "LapThap" m:SetAttribute("Tam", V(0,0,-60)) m:SetAttribute("Xa", 450) local x = Instance.new("Folder") x.Name = "Xa" x.Parent = m local mau, dam = DO(S.tuong,0.62), DO(S.tuong,0.42)
	local function TAM(F, tim, nua, y1, y2, hep) local function k(a, b, c, d, q, day) if b > a and d > c then P(x, V(b-a,d-c,day or 1), F*CF((a+b)/2,(c+d)/2,0), q, LM, {va=false,bong=false}) end end
		k(tim-nua, tim+nua, y1, y2, mau) if hep then local w = nua*0.42 for s = -1, 1, 2 do k(tim+s*nua*0.5-w*0.5, tim+s*nua*0.5+w*0.5, y1+(y2-y1)*0.14, y2-(y2-y1)*0.16, dam, 1.5) end end end
	for f = 0, 3 do local F, nb = CF(0,0,-32)*G(0,90*f,0)*CF(0,0,-36.6), f%2 == 0 if nb then TAM(F,0,18,60,75) for s = -1, 1, 2 do TAM(F,s*13,5,42,60) end else for s = -1, 1, 2 do TAM(F,s*17,7.4,50,71,true) TAM(F,s*17,6.6,130.4,182,true) end end for s = -1, 1, 2 do TAM(F,s*17,7,83,112,true) end end
	for s = -1, 1, 2 do for i = 0, 5 do local vo = (i == 3 and s == 1) or (i == 4 and s == -1) or (i == 2 and s == 1) if not vo then TAM(CF(s*33,0,-71-18*(i+0.5))*G(0,90,0),0,6.4,48.4,86,true) end end end
	m.Parent = tx for _, p in x:GetDescendants() do if p:IsA("BasePart") then p.Transparency, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow, p.Locked = 1, false, false, false, false, true end end m:AddTag("XaGan") end
-- đồ trong buồng kín của phòng ẩn: chỉ máy nhẹ mới ẩn khi đứng xa
do local pa = KHO:FindFirstChild("PhongAn") for ten, tam in {VachThang=V(-24,0,-37), HamMo=V(-378,0,-334), KhoVuKhi=V(341,0,-482)} do local m = pa and pa:FindFirstChild(ten) if m then m:SetAttribute("Tam", tam) m:SetAttribute("Xa", ten == "HamMo" and 60 or 150) m:SetAttribute("ChiNhe", true) m:AddTag("XaGan") end end end
local NGUON = [==[
local CS, cam = game:GetService("CollectionService"), workspace.CurrentCamera
-- điện thoại, máy tính bảng: cắt gần hơn để bớt lượt vẽ. Thử trên máy tính: workspace:SetAttribute("XaGanNhe", true) trước khi vào chơi
local UIS = game:GetService("UserInputService") local NHE = workspace:GetAttribute("XaGanNhe") if NHE == nil then NHE = UIS.TouchEnabled and not UIS.MouseEnabled or UIS.PreferredInput == Enum.PreferredInput.Touch end
local TAMNHO, TAMVUA, TAMBONG, NHA = NHE and 145 or 230, 185, 70, NHE and 0.7 or 1 -- đồ dưới 8 stud | dưới 14 (chỉ máy nhẹ) | bóng đổ (chỉ máy nhẹ) | nhân tầm đổi bản của nhà
local DS = {} -- vật -> {tâm, tầm, đang xa?, độ trong gốc của từng khối gần}
local function AN(p, d, an) if p:IsA("BasePart") then if d.goc[p] == nil then d.goc[p] = p.Transparency end p.Transparency = an and 1 or d.goc[p] elseif p:IsA("Light") or p:IsA("ParticleEmitter") then p.Enabled = not an end end
local function LAXA(m, p) local x = m:FindFirstChild("Xa") return x and p:IsDescendantOf(x) end
-- vật không có bản Xa (tháp): mờ dần trong khoảng một giây cho khỏi biến mất đột ngột
local function MO(m, d, xa) d.xa, d.mo = xa, true task.spawn(function() local l = {} for _, p in m:GetDescendants() do if p:IsA("BasePart") and p.Parent.Name ~= "VaCham" then if d.goc[p] == nil then d.goc[p] = p.Transparency end table.insert(l, p) elseif p:IsA("Light") or p:IsA("ParticleEmitter") then p.Enabled = not xa end end
	for i = 1, 10 do local k = xa and i/10 or 1-i/10 for _, p in l do local g = d.goc[p] if g then p.Transparency = g+(1-g)*k end end task.wait(0.09) end d.mo = false end) end
local function DOI(m, d, xa) if not m:FindFirstChild("Xa") then MO(m, d, xa) return end d.xa = xa for _, p in m:GetDescendants() do if LAXA(m, p) then if p:IsA("BasePart") then p.Transparency = xa and 0 or 1 end elseif not (p.Parent and p.Parent.Name == "VaCham") then AN(p, d, xa) end end end
local function THEM(m) if m:GetAttribute("ChiNhe") and not NHE then return end local d = {tam = m:GetAttribute("Tam"), tam2 = m:GetAttribute("Xa")*(m:FindFirstChild("Xa") and m:FindFirstChild("Gan") and NHA or 1), xa = false, goc = {}} -- bảng thường: bảng yếu bị dọn mất độ trong gốc, nhà ẩn rồi không hiện lại 
	DS[m] = d d.di = m.DescendantRemoving:Connect(function(p) local g = d.goc[p] if g then p.Transparency = g d.goc[p] = nil end end)
	-- khối tải tới sau thì theo trạng thái hiện tại
	d.noi = m.DescendantAdded:Connect(function(p) if LAXA(m, p) then if p:IsA("BasePart") then p.Transparency = d.xa and 0 or 1 end elseif d.xa and not (p.Parent and p.Parent.Name == "VaCham") then AN(p, d, true) end end) end
for _, m in CS:GetTagged("XaGan") do THEM(m) end CS:GetInstanceAddedSignal("XaGan"):Connect(THEM)
CS:GetInstanceRemovedSignal("XaGan"):Connect(function(m) local d = DS[m] if d then d.noi:Disconnect() d.di:Disconnect() DS[m] = nil end end)
-- đồ lặt vặt gom theo ô 80 stud, ô ở xa quá tầm thì ẩn. Máy nhẹ: thêm đồ cỡ vừa, và tắt bóng của đồ dưới 40 stud
local KHO, O, CUA = workspace:WaitForChild("@KHO@"), {}, {}
local function AP(o, p, d) local an = d.co < 8 and o.xa1 or NHE and d.co < 14 and o.xa2 if d.co < 14 then p.Transparency = an and 1 or d.trong end if NHE and d.bong then p.CastShadow = not o.xa3 end end
local function NHO(p) if not p:IsA("BasePart") or p.Transparency >= 1 or CUA[p] then return end local co = p.Size.Magnitude if co >= (NHE and 40 or 8) then return end local m = p:FindFirstAncestorWhichIsA("Model") while m and m ~= KHO do if m:HasTag("XaGan") then return end m = m:FindFirstAncestorWhichIsA("Model") end
	local x, z = p.Position.X//80, p.Position.Z//80 local k = x*1000+z local o = O[k] if not o then o = {x = x*80+40, z = z*80+40, ds = {}} O[k] = o end local d = {co = co, trong = p.Transparency, bong = p.CastShadow} o.ds[p] = d CUA[p] = o if o.xa1 or o.xa2 or o.xa3 then AP(o, p, d) end end
KHO.DescendantAdded:Connect(NHO) KHO.DescendantRemoving:Connect(function(p) local o = CUA[p] if o then local d = o.ds[p] p.Transparency = d.trong p.CastShadow = d.bong o.ds[p] = nil CUA[p] = nil end end) for _, p in KHO:GetDescendants() do NHO(p) end
local function QUA(cu, x, tam) return x > tam+(cu and -15 or 15) end
while true do local c, n = cam.CFrame.Position, 0
	for _, o in O do local x = workspace:GetAttribute("XaGan") ~= false and Vector2.new(c.X-o.x, c.Z-o.z).Magnitude or 0 local a1, a2, a3 = QUA(o.xa1, x, TAMNHO), NHE and QUA(o.xa2, x, TAMVUA), NHE and QUA(o.xa3, x, TAMBONG)
		if a1 ~= (o.xa1 or false) or a2 ~= (o.xa2 or false) or a3 ~= (o.xa3 or false) then o.xa1, o.xa2, o.xa3 = a1, a2, a3 for p, d in o.ds do AP(o, p, d) end n += 1 if n >= 12 then n = 0 task.wait() end end end
	for m, d in DS do local x = Vector2.new(c.X-d.tam.X, c.Z-d.tam.Z).Magnitude local tat = workspace:GetAttribute("XaGan") == false
		local xa = not tat and x > d.tam2+(d.xa and -12 or 12) if xa ~= d.xa and not d.mo then DOI(m, d, xa) n += 1 if n >= 12 then n = 0 task.wait() end end end
	task.wait(0.2) cam = workspace.CurrentCamera end
]==]
local cha = game:GetService("StarterPlayer").StarterPlayerScripts local cu = cha:FindFirstChild("XaGan") if cu then cu:Destroy() end
local s = Instance.new("LocalScript") s.Name = "XaGan" s.Source = NGUON:gsub("@KHO@", KHO.Name) s.Parent = cha print("xa gần xong", #game:GetService("CollectionService"):GetTagged("XaGan"))
