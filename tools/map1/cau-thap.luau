-- Lối gỗ ôm lưng chín tháp góc: tháp đặc chắn ngang mặt tường, lối này trèo qua lan can trong rồi vòng ra sau tháp, nhờ vậy đi được trọn mặt tường
--@nap khuon-ngoai.luau
local MT = 50.9 local TG = {{126,572},{414,450},{572,162},{558,-198},{342,-486},{36,-576},{-306,-512},{-558,-252},{-584,126},{-386,460},{-126,572}} local TIEP = {[4]=nil}
local SAN, RONG = 3.3, 7.4 -- sàn cao hơn mặt tường, bề rộng
local GOX, GOY = C3(74,58,44), C3(58,46,36)
KHU("LoiOmThap", function() for i = 2, #TG-1 do local p = V(TG[i][1],0,TG[i][2]) local w1, w2 = (V(TG[i-1][1],0,TG[i-1][2])-p).Unit, (V(TG[i+1][1],0,TG[i+1][2])-p).Unit
	if i == 3 then w2 = (V(568,0,36)-p).Unit end
	local trong = -(p.Unit) local function TRONGRA(w) local n = V(-w.Z,0,w.X) if n:Dot(trong) < 0 then n = -n end return n end local n1, n2 = TRONGRA(w1), TRONGRA(w2) local giua = (n1+n2).Unit
	local d1, d2 = w1*36+n1*14, w2*36+n2*14 local tim = giua*28 local chan = {} local y = MT+SAN
	-- các tấm sàn: hai tấm ngang qua lan can, hai tấm vòng sau tháp; dốc bậc gỗ từ mặt tường lên
	local tam = {{w1*36+n1*8.4,d1+n1*3.7},{w2*36+n2*8.4,d2+n2*3.7},{d1,tim},{tim,d2}} for j, q in tam do local a, b = q[1], q[2] local u, L = (b-a).Unit, (b-a).Magnitude if j > 2 then a, L = a-u*2, L+4 end table.insert(chan, {V(RONG,1,L),CFrame.lookAt(a+u*L/2,a+u*L)+V(0,y-0.5-(j%2)*0.02,0)}) end
	for _, q in {{w1,n1},{w2,n2}} do local a, b = q[1]*36-q[2]*4+V(0,MT-0.5,0), q[1]*36+q[2]*8.6+V(0,y-0.5,0) table.insert(chan, {V(RONG,1,(b-a).Magnitude+0.3),CFrame.lookAt((a+b)/2,b),{}}) end
	local RAO = {{d1+n1*3.4-w1*0,tim+giua*3.6},{tim+giua*3.6,d2+n2*3.4}} for _, q in {{w1,n1},{w2,n2}} do table.insert(RAO, {q[1]*39.8+q[2]*10.6,q[1]*39.8+q[2]*17.5}) table.insert(RAO, {q[1]*39.8+q[2]*17.5,q[1]*36+q[2]*17.6}) end
	for _, q in RAO do table.insert(chan, {V(0.7,5,(q[2]-q[1]).Magnitude+0.4),CFrame.lookAt((q[1]+q[2])/2+V(0,y+2.4,0),q[2]+V(0,y+2.4,0))}) end
	KHUON("omthap"..i, function(m, B) local function T(a, b, d, c) THANH(m, B*a, B*b, d, c or GOY, WD) end
		for j = 1, 6 do local c = chan[j] local L, doc = c[1].Z, j > 4 local n = math.floor(L/2.1) for k = 0, n-1 do if doc or (k*7+i+j)%11 ~= 3 then P(m, V(RONG+R(-0.8,0.5),0.5,L/n-0.14), B*c[2]*CF(R(-0.2,0.2),0.24+(k%2)*0.02,-L/2+(k+0.5)*L/n)*G(0,R(-1.6,1.6),0), DO(GOX,R(0.7,1.15)), WP) end end for s = -1, 1, 2 do P(m, V(0.8,1,L), B*c[2]*CF(s*(RONG/2-1.2),-0.5,0), GOY, WD) end end
		for _, q in RAO do local a, b = q[1]+V(0,y,0), q[2]+V(0,y,0) local L = (b-a).Magnitude local n = math.max(1,math.floor(L/6)) for k = 0, n do local e = a:Lerp(b,k/n) T(e-V(0,1.4,0), e+V(0,3.6+R(-0.2,0.5),0), 0.7) end for _, h in {1.7,3.2} do T(a+V(0,h,0), b+V(0,h+R(-0.2,0.2),0), 0.45, GOX) end end
		-- thanh chống từ chân tháp và mặt trong tường
		for _, q in {{d1,n1*8+w1*36},{d2,n2*8+w2*36},{tim,giua*18.6},{d1:Lerp(tim,0.55),d1:Lerp(tim,0.55).Unit*18.6},{d2:Lerp(tim,0.55),d2:Lerp(tim,0.55).Unit*18.6}} do local ra = (q[1]-q[2]).Unit T(q[1]+ra*2.6+V(0,y-1.2,0), q[2]+V(0,y-12,0), 1.1) T(q[1]+ra*3.2+V(0,y-1.5,0), q[2]+V(0,y-1.5,0), 0.9) end end, chan)
	DAT("omthap"..i, CF(p.X,0,p.Z)) end end)
BAY()
