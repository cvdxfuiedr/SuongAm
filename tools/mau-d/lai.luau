-- Bản ghép lần 2: giáp dựng bằng tấm phẳng (một hộp thay bốn nêm), khớp bằng khối vát thay khối cầu
local function PAN(cha, a, b, c, d, day, mau, vl) -- a-b cạnh trên, c-d cạnh dưới
	local w1, w2 = (b-a).Magnitude, (d-c).Magnitude local to, be = math.max(w1,w2), math.min(w1,w2)
	if be < to*0.3 then TRI(cha, a, b, c, day, mau, vl) if w2 > 0.05 then TRI(cha, b, d, c, day, mau, vl) end return end
	local p1, p2 = (a+b)/2, (c+d)/2 local l = (p2-p1).Magnitude if l < 0.02 then return end
	local up = (p1-p2).Unit local x = (b-a)+(d-c) x = (x-up*x:Dot(up)).Unit
	return P(cha, V((to*0.78+be*0.22)*(vl == FB and 1.12 or 1)+day*0.3, l+day*0.5, day), CFrame.fromMatrix((p1+p2)/2, x, up, x:Cross(up)), mau, vl)
end
local function LOFTN(cha, vs, day, mau, vl) for i = 1, #vs-1 do local a, b, n = vs[i], vs[i+1], #vs[i] for j = 1, n do local k = j%n+1 PAN(cha, a[j], a[k], b[j], b[k], day, mau, vl) end end end
local function TRONN(cha, a, b, d, mau, vl) return THANH(cha, a, b, d*0.88, mau, vl) end
local function CAU(cha, sz, cf, mau, vl) P(cha, sz*0.8, cf*G(45,0,0), mau, vl) P(cha, sz*0.8, cf*G(0,0,45), mau, vl) end
--GIAP2
local function TRUMLAI()
	local s, B = 1.2, CF(0,0.15,23)
	local g, E, n, t, k = GIAP2(B, s, {ten="TrumLai", c=8, dai=true, kl=C3(170,160,144), kl2=C3(92,88,83), vg=C3(150,108,62), vai=C3(58,82,82), vai2=C3(62,62,62), truoc=1, vaito=1, cui=-17, mat=C3(122,84,58), mien=true, lech=0.9,
		ku={[1]={4.2,9,-0.2},[-1]={-3.9,9.5,-0.5}}, tay={[1]={4.5,6.2,-1.7},[-1]={-4.4,8.1,-2.5}}, ao={7,12,12.5,5.2,5.6}})
	local THAN, SAT1, GI, KM, XUONG = C3(122,84,58), C3(72,69,66), C3(92,62,46), M.Metal, C3(150,140,120)
	local function vo(cf, pr, sl, a0, a1, day, ez, m, vl) local q = {} for i, v in pr do q[i] = {v[1]*s, v[2]*s} end HA.VO(g, cf, q, sl, a0, a1, day*s, ez, m, vl or KM) end
	local function non(cf, w1, d1, w2, d2, h, m, vl) HA.NON(g, cf, w1*s, d1*s, w2*s, d2*s, h*s, m, vl or KM) end
	local function cu(x, y, z) return B*CF(x*s,y*s,z*s) end
	-- lồng ngực nứt: khe dọc và ba cặp xương sườn cháy than
	for d = -1, 1, 2 do n(E(d*0.24,8.7,-1.52), E(d*0.24,12.2,-1.74), {0.2,0.3}, SAT1)
		for i = 0, 2 do n(E(d*0.36,9.42+i*0.85,-1.5-i*0.1), E(d*(1.3-i*0.08),10.32+i*0.76,-1.27-i*0.04), {0.1,0.1}, THAN, M.Neon) end end
	n(E(0,8.9,-1.58), E(0,12,-1.82), {0.17,0.2}, THAN, M.Neon)
	-- mũ: khe dọc, hàm răng sắt
	local D = B*CF(0,12.8*s,-0.15*s)*G(-17,0,0) local function dc(x,y,z) return D*CF(x*s,y*s,z*s) end
	P(g, V(0.1,1.7,0.1)*s, dc(0,1.75,-1.34)*G(14,0,0)*CF(0,-0.15*s,-0.14*s), THAN, M.Neon)
	for i = -3, 3 do local x = i*0.2 non(dc(x*1.05,0.42,-1.62+math.abs(i)*0.2)*G(184,0,0), 0.2, 0.2, 0.03, 0.03, i%2 == 0 and 0.95 or 0.62, XUONG, M.Slate) end
	-- hai sừng cong: bên trái nguyên, bên phải gãy
	for _, q in {{-1,6,1},{1,3,0.92}} do local d, dot, to = q[1], q[2], q[3] local p, a, w = V(d*0.95,1.75,0.05), 18, 0.62*to
		for i = 1, dot do local l = 0.98*to local r = rad(a) local h = V(d*cos(r),sin(r),-0.16+i*0.07).Unit local e = p+h*l local w2 = i == 6 and 0.03 or w*0.83
			non(HA.TRUC((D*CF(p*s)).Position, (D*CF(e*s)).Position), w, w, w2, w2, l*1.06, i%2 == 0 and C3(58,52,47) or C3(70,62,55), M.Slate) p, w, a = e, w2, a+19 end end
	for i, l in {1.5,2.6,1.9,3.2,2.7,1.3} do local a = rad(8 + (i-1)*33) non(dc(cos(a)*1.15,2.2,sin(a)*1.15+0.15)*G(sin(a)*13,0,-cos(a)*13)*G(0,-math.deg(a),0), 0.28, 0.46, 0.04, 0.04, l, SAT1) end
	-- vai phải ba lớp, gai
	for i = 3, 1, -1 do local q = cu(2.45+i*0.5, 11.95-i*0.8, 0)*G(0,0,-(18+i*15)) local f = 1.3*(1-i*0.06)
		vo(q, {{1.4*f,-0.5},{1.26*f,0.15},{0.85*f,0.62}}, 9, 0, 360, 0.16, 1.1, i%2 == 0 and C3(134,125,112) or SAT1) vo(q, {{1.46*f,-0.64},{1.46*f,-0.42}}, 9, 0, 360, 0.2, 1.1, C3(118,84,50)) end
	for i = 0, 4 do non(cu(2.6,12.9,0)*G(0,0,-20)*G(-48+i*24,0,0)*CF(0,0.35*s,0), 0.46, 0.46, i == 3 and 0.24 or 0.04, i == 3 and 0.24 or 0.04, ({1.5,2.3,3,0.9,1.7})[i+1], SAT1) end
	-- hai thanh kiếm gãy của người đi trước còn cắm trên lưng và vai
	HA.KIEM(g, cu(-1.5,14.6,1.3)*G(24,30,14)*G(180,0,0), 4.6*s, 0.52*s) HA.KIEM(g, cu(1.1,14.9,1.7)*G(34,-20,-22)*G(180,0,0), 4.2*s, 0.48*s)
	-- mũ của hiệp sĩ bại trận treo bên hông
	for _, q in {{-1.95,7,-1,-24},{2.05,6.5,-0.75,30}} do local X = cu(q[1],q[2],q[3])*G(8,-q[4],12) for i = 0, 2 do P0(g, V(0.26,0.38,0.1)*s, X*CF(0,(1.15+i*0.28)*s,0)*G(0,i*90,0), SAT1, KM) end
		vo(X, {{0.5,-0.1},{0.56,0.45},{0.4,0.85},{0.08,1.05}}, 7, 0, 360, 0.12, 1.1, C3(120,112,101)) P0(g, V(0.7,0.12,0.12)*s, X*CF(0,0.45*s,-0.58*s), S.toi, M.Slate) P0(g, V(0.1,0.7,0.12)*s, X*CF(0,0.25*s,-0.62*s), S.toi, M.Slate) end
	-- dấu ấn đồng trên vạt trước
	VANH(g, cu(0,5.6,-1.95)*G(-10,0,0), 0.42*s, 0.12*s, 0.1*s, 8, C3(160,118,66), ME) n(E(0,6.3,-1.86), E(0,4.4,-2.2), {0.13,0.1}, C3(160,118,66)) n(E(-0.5,4.95,-2.1), E(0.5,4.95,-2.1), {0.12,0.1}, C3(160,118,66))
	-- lưỡi hái chuông, mép mẻ, vệt than dọc sống
	local hx, hz = -4.62, -3.05 local p0, p1 = E(hx-0.1,0.05,hz), E(hx,14.4,hz) THANH(g, p0, p1, 0.4*s, C3(74,58,44), WD) local f = HA.TRUC(p0, p1)
	non(f*CF(0,0.9*s,0)*G(180,0,0), 0.75, 0.75, 0.1, 0.1, 0.85, SAT1)
	for i = 0, 7 do P0(g, V(0.54,0.24,0.54)*s, f*CF(0,(5.6+i*0.6)*s,0)*G(0,25*i,6), C3(62,50,41), M.Leather) end
	local kf = CF(E(hx,12.5,hz)) vo(kf, {{0.46,0},{0.62,0.3},{0.5,1.6},{0.66,2.2},{0.3,2.8}}, 7, 0, 360, 0.2, 1, SAT1) for _, y in {0.1,1.9} do vo(kf, {{0.66,y},{0.66,y+0.24}}, 7, 0, 360, 0.2, 1, C3(118,86,50)) end
	local me = {[8]=0.84,[17]=0.7,[18]=0.86,[27]=0.88} local luoi = kf*CF(5.4*s,2.5*s,0)
	HA.LUOICONG(g, luoi, 5.6*s, 205, 98, 36, function(x) return s*(x < 0.12 and 0.9+x*9 or 2.45*(1-((x-0.25)/0.78)^2)+0.15)*(me[math.floor(x*36)] or 1) end, 0.36*s, C3(138,133,124), KM)
	-- vết nứt than chạy ngoằn ngoèo dọc sống lưỡi
	local pt = {{196,5.9},{188,6.3},{183,5.95},{174,6.45},{169,6.15},{159,6.6},{155,6.1},{146,6.4},{141,6.05}}
	for i = 1, #pt-1 do for d = -1, 1, 2 do local function vt(q) return (luoi*G(0,0,q[1])*CF(q[2]*s,0,d*0.185*s)).Position end n(vt(pt[i]), vt(pt[i+1]), {0.055,0.06}, THAN, M.Neon) end end
	P0(g, V(1.7,0.3,0.3)*s, kf*CF(-0.9*s,0.35*s,0), SAT1, KM) P0(g, V(0.12,0.9,0.12)*s, kf*CF(-1.6*s,-0.1*s,0), SAT1, KM)
	vo(kf*CF(-1.6*s,-0.5*s,0), {{0.2,0},{0.45,-0.2},{0.55,-1.1},{0.85,-1.75}}, 9, 0, 360, 0.12, 1, C3(116,94,60)) P0(g, V(0.24,0.5,0.24)*s, kf*CF(-1.6*s,-2.1*s,0), SAT1, KM)
	for i = 0, 2 do t(E(hx,12.3,hz-0.3), E(hx+0.3,11.9,hz-0.3), E(hx+0.2+i*0.35,8.8+i*0.9,hz-0.6), 0.08, S.vai, FB) end
	-- xích và quả tạ gai ở tay phải
	for i = 0, 9 do P0(g, V(0.34,0.5,0.13)*s, cu(4.62,5.1-i*0.42,-2.25)*G(0,i*90,0), SAT1, KM) end
	vo(cu(4.62,0,-2.25), {{0.5,0},{0.8,0.42},{0.58,0.95},{0.2,1.2}}, 8, 0, 360, 0.2, 1, GI, M.Slate) for i = 0, 4 do non(cu(4.62,0.55,-2.25)*G(0,i*72+20,0)*G(0,0,-78)*CF(0,0.62*s,0), 0.3, 0.3, 0.03, 0.03, 0.7, SAT1) end
	-- đèn: than hồng ở ngực, viền lạnh sau lưng để tách người khỏi nền; tàn lửa và khói mỏng
	local function dd(x,y,z) return P0(g, V(0.2,0.2,0.2), cu(x,y,z), S.toi, M.Slate, {trong=1,bong=false,va=false}) end
	DEN(dd(0,10.8,-3.4), C3(240,140,76), 9, 0.7) DEN(dd(1,9.5,-9), C3(226,214,198), 17, 0.75) DEN(dd(-1.5,15,6.5), C3(168,188,214), 15, 1.1)
	local Kp = NumberSequenceKeypoint.new local tan = dd(0,10.4,-1.9) tan.Size = V(1.6,3,0.4)*s
	HIEUUNG("ParticleEmitter", {Texture="rbxasset://textures/particles/sparkles_main.dds", Rate=7, Lifetime=NumberRange.new(1.4,2.6), Speed=NumberRange.new(0.6,1.6), Acceleration=V(0.3,1.2,0), Size=NumberSequence.new(0.16,0.03), Color=ColorSequence.new(C3(255,140,60)), LightEmission=0.8, LightInfluence=0, SpreadAngle=Vector2.new(40,40), Transparency=NumberSequence.new({Kp(0,0.2),Kp(1,1)})}, tan)
	local khoi = dd(0,1.2,2) khoi.Size = V(6,1,5)*s
	HIEUUNG("ParticleEmitter", {Texture="rbxasset://textures/particles/smoke_main.dds", Rate=3, Lifetime=NumberRange.new(3,5), Speed=NumberRange.new(0.2,0.7), Size=NumberSequence.new(3.5,6), Color=ColorSequence.new(C3(44,40,40)), Rotation=NumberRange.new(0,360), RotSpeed=NumberRange.new(-10,10), LightInfluence=1, SpreadAngle=Vector2.new(60,60), Transparency=NumberSequence.new({Kp(0,1),Kp(0.35,0.72),Kp(1,1)})}, khoi)
end
--@@
	if lai then -- chùm lông đỏ, khiên có dấu ấn, kiếm lớn, huy hiệu, vải quấn, xích cổ
		local moc = #g:GetChildren() local function ghi(ten) for i, p in g:GetChildren() do if i > moc then p:SetAttribute("Phan", ten) end end moc = #g:GetChildren() end
		local D, do2, DO3, SM, DG = CF(0,12.8*s,-0.15*s), C3(76,29,33), C3(56,22,26), C3(66,64,62), C3(150,110,64)
		for i = 0, 5 do HA.NEP(g, (D*CF((i%3-1)*0.17*s,(3.35-i*0.12)*s,(0.1+i*0.17)*s)).Position, (D*CF((i%3-1)*0.36*s,(0.7-i*0.5)*s,(1.95+i*0.24)*s)).Position, 0.5*s, i%2 == 0 and do2 or DO3, 45, FB) end
		n(E(0,16.1,-0.7), E(0,15.8,0.95), {0.13,0.3}, DG) -- sống mũ, hai cánh mũ
		for i = -2, 2 do HA.NON(g, D*CF(i*0.2*s,0.3*s,(-1.42+math.abs(i)*0.13)*s)*G(186,0,0), 0.15*s, 0.16*s, 0.03*s, 0.03*s, 0.4*s, SM, ME) end ghi("dau")
		VANH(g, CF(E(0,10.95,-2.36))*G(12,0,0), 0.42*s, 0.12*s, 0.12*s, 8, DG, ME) n(E(0,11.7,-2.2), E(0,9.9,-2.58), {0.13,0.12}, DG) n(E(-0.42,10.35,-2.5), E(0.42,10.35,-2.5), {0.12,0.12}, DG) ghi("than")
		HA.NON(g, CF(E(-1.55,7.4,-0.9))*G(180,0,8), 0.36*s, 0.22*s, 0.12*s, 0.1*s, 2.6*s, C3(58,46,38), M.Leather) P0(g, V(0.7,0.14,0.2)*s, CF(E(-1.55,7.5,-0.9)), DG, ME) P0(g, V(0.2,0.8,0.2)*s, CF(E(-1.55,7.95,-0.9)), C3(58,46,38), M.Leather) P0(g, V(0.75,0.7,0.45)*s, CF(E(1.35,7.55,-1.25))*G(0,-24,0), C3(70,54,42), M.Leather) ghi("hong")
		for i = 0, 3 do P0(g, V(1.22,0.24,1.22)*s, CFrame.lookAt(E(3.05,8.9-i*0.5,0),E(3.2,7,-0.3))*G(90,0,0)*G(0,i*31,i%2*9-4), i%2 == 0 and do2 or DO3, FB) end ghi("tay")
		local kc = CF(E(-4.25,8.1,-0.2))*G(0,80,0) local r = 2.45*s
		for i = -2, 2 do local x = i*r*0.4 P0(g, V(r*0.39, math.sqrt(math.max(0.05,r*r*0.98-x*x))*2, r*0.1), kc*CF(x,0,i*i*r*0.03)*G(0,-i*4,0), i%2 == 0 and C3(84,68,53) or C3(70,56,44), WD) end
		for i = 0, 13 do P0(g, V(r*0.48,r*0.15,r*0.2), kc*G(0,0,i*360/14)*CF(0,r*0.97,r*0.06), i%2 == 0 and C3(104,99,92) or C3(88,84,79), ME) end
		HA.NON(g, kc*CF(0,0,-r*0.05)*G(-90,0,0), r*0.5, r*0.5, r*0.12, r*0.12, r*0.26, C3(126,120,110), ME) for i = 0, 3 do HA.NON(g, kc*CF(0,0,-r*0.06)*G(0,0,i*90)*CF(0,r*0.2,0), r*0.2, r*0.09, r*0.05, r*0.06, r*0.68, DG, ME) end ghi("khien")
		HA.KIEM(g, CF(E(3.2,6.35,-1))*G(-94,0,0), 8.4*s, 1.12*s) ghi("kiem")
	end
	--@@
	if XEMTRUOC then local m = NHOM("MauGiap") for i, x in {{-3.4,0},{3.6,150}} do for _, u in game:GetService("ReplicatedStorage").GiapThu:GetChildren() do local p = u:Clone() p.CFrame = CF(x[1],0.12,2)*G(0,x[2],0)*u:GetAttribute("Cho") p.CanCollide = false p.Parent = m end end end
