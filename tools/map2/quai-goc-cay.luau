-- GỐC CÂY RÌNH: thân là gốc cây cháy gãy ngang, đầu là khúc trên của gốc, bản lề ở gáy. Rình: chân chìm xuống đất, đầu khép kín, chỉ hé một khe nứt dọc còn than, chạy ngoằn ngoèo từ ngọn xuống rễ (gốc cây thật không có than). Vồ: gốc há toác thành miệng.
--@nap quai-do-nghe.luau
local MAUV = {CHAY, C3(66,57,51), CHAY, C3(72,62,54), CHAY2, CHAY, C3(62,54,49)} local function VL(i) return i%3 == 1 and WD or BA end
local N = 13 local function GOCDO(i, lech) local a = rad(i*360/N+(lech or 0)) return V(sin(a),0,-cos(a)), a end
local function TAY() -- tay rễ dài quá gối: buông thẳng thì ôm sát thân như rễ bạnh, vuốt rễ cào đất
	DAI({V(0.95,4.35,0.05), V(1.5,3.4,0.2), V(1.62,2.4,0.12), V(1.5,1.4,-0.22)}, 0.36, 0.2, {CHAY2,VO1,CHAY2}, WD, {n=5}) DAI({V(1.1,4.5,0.25), V(1.72,3.3,0.38), V(1.55,2.2,0.2), V(1.62,1.5,-0.12)}, 0.2, 0.1, CHAY, BA, {n=5}) DAI({V(0.9,4.2,-0.2), V(1.4,3.0,-0.12), V(1.45,1.7,-0.3)}, 0.16, 0.08, VO1, BA, {n=5})
	for i = 0, 3 do local a = -0.7+i*0.48 local x, z = 1.52+sin(a)*0.2, -0.24-cos(a)*0.16 local l = ({0.9,1.15,1.05,0.8})[i+1] DAI({V(x,1.55,z), V(x+sin(a)*0.34,1.0,z-cos(a)*0.36), V(x+sin(a)*0.4,1.05-l,z-cos(a)*0.34)}, 0.13, 0.015, {CHAY2,XUONG3}, WD, {n=5}) end DAI({V(1.4,1.5,-0.05), V(1.14,1.05,-0.2), V(1.1,0.5,-0.36)}, 0.11, 0.015, {CHAY2,XUONG3}, WD, {n=5})
	for i = 0, 2 do LA(V(1.05+i*0.22,4.35-i*0.45,0.1), V(1.55+i*0.12,4.75-i*0.55,0.3+i*0.1), 0.22, 0.14, CHAY, BA, V(0,0,-1)) end end
local function CHAN() DAI({V(0.5,2.4,0), V(0.95,1.4,-0.4), V(0.85,0.3,0.08)}, 0.42, 0.24, {CHAY,CHAY2}, {BA,WD}, {n=5}) DAI({V(0.65,2.3,0.25), V(1.08,1.3,-0.1), V(0.95,0.3,0.2)}, 0.2, 0.12, VO1, WD, {n=5}) for i = 0, 3 do local a = rad(-60+i*50) DAI({V(0.87,0.42,0.02), V(0.87+sin(a)*0.45,0.2,-cos(a)*0.5), V(0.87+sin(a)*0.95,0.03,-cos(a)*1.1)}, 0.18, 0.02, {CHAY2,VO1}, WD, {n=5}) end end
CON(KHO_("Map2_Quai"), "GocCayRinh", {
	{"Than", V(0,2.2,0), function() CO(V(0,1.7,0), V(0,4.5,0), 0.86, 0.74, TOI, SL)
		for i = 0, N-1 do local d, a = GOCDO(i) local t = 4.7+((i*5)%7)*0.05 local r = 0.92+((i*3)%4)*0.045 -- vỏ: thớ dọc xoắn nhẹ, so le
			local e = V(sin(a+0.16),0,-cos(a+0.16)) CO(d*(r+0.16)+V(0,1.9,0), e*(r-0.08)+V(0,t,0), 0.31+(i%3)*0.05, 0.23, MAUV[i%7+1], VL(i), {n=5,h=d,x=i})
			if i%2 == 0 then DAI({d*0.98+V(0,2.9,0), d*1.36+V(e.X*0.1,1.95,e.Z*0.1), d*1.62+V(d.Z*0.3,1.0,-d.X*0.3)}, 0.3, 0.05, {MAUV[(i+2)%7+1],CHAY2}, VL(i+1), {n=5}) end if i%3 == 0 then LA(d*1.16+V(0,2.7+(i%4)*0.2,0), e*1.05+V(0,4.35,0), 0.42, 0.14, CHAY, BA, d, "manh") end end
		for i = 0, N-1 do local d = GOCDO(i, 12) if d.Z < 0.45 then local h = ({0.55,0.25,0.75,0.35,0.6})[i%5+1] LA(d*0.7+V(0,4.3,0), d*0.66+V(0,4.62+h,0), 0.2, 0.16, i%2 == 0 and XUONG3 or VO2, WD, d) end end -- răng gỗ gãy, nằm khuất khi khép
		BU(V(0,4.0,0), V(0,4.62,0), 0.6, LUA2, NE, {n=6}) for i = 0, 4 do local a = i*1.26+0.4 LA(V(cos(a)*0.1,4.4,sin(a)*0.1), V(cos(a)*0.42,4.78,sin(a)*0.42), 0.34, 0.2, TOI, SL) end
		-- dấu hiệu nhận ra: khe nứt còn than, vải rách và xương ống người mắc ở chân rễ
		local q = {V(0.16,4.5,-1.06), V(-0.08,3.95,-1.15), V(0.1,3.45,-1.21), V(-0.1,2.95,-1.27)} for i = 1, 3 do NOI(q[i], q[i+1], ({0.06,0.045,0.03})[i], 0.12, LUA, NE) end
		LA(V(0.75,3.3,-0.98), V(1.02,1.95,-1.3), 0.42, 0.08, DO1, FB, V(0.5,0,-1)) LA(V(0.55,3.25,-1.05), V(0.6,2.3,-1.4), 0.28, 0.08, DO2, FB) CO(V(0.35,3.2,-1.22), V(1.12,3.42,-0.72), 0.075, 0.055, XUONG, SL, {n=5}) CO(V(1.05,3.4,-0.86), V(1.2,3.46,-0.66), 0.12, 0.12, XUONG, SL, {n=5}) end, 3},
	{"Dau", V(0,4.75,0.8), function() CO(V(0,4.95,0), V(0,5.9,0.05), 0.72, 0.6, TOI, SL)
		for i = 0, N-1 do local d, a = GOCDO(i) local e = V(sin(a+0.12),0,-cos(a+0.12)) local sau = d.Z > 0.2 local t = ({6.0,5.75,6.15,6.4,6.9,7.7,8.35,7.5,7.0,6.35,6.6,5.9,6.2})[i+1] local r = 0.9+((i*3)%4)*0.045 -- khúc trên: gãy vát, cao dần ra sau
			local chan = d.Z < -0.3 and 4.62+((i*5)%3)*0.09 or 4.72 CO(d*r+V(0,chan,0), e*(r-0.12)+V(0,5.75,0), 0.29, 0.24, MAUV[(i+3)%7+1], VL(i+1), {n=5,h=d,x=i}) LA(e*(r-0.1)+V(0,5.5,0), e*(r-0.28)+V(0,t,sau and 0.12 or 0), 0.46, 0.3, i%2 == 0 and CHAY2 or VO1, i%2 == 0 and BA or WD, d, i%3 == 0 and "manh" or "la") end
		for i = 0, N-1 do local d = GOCDO(i, 20) if d.Z < 0.2 then local h = ({0.4,0.7,0.3,0.55})[i%4+1] LA(d*0.66+V(0,5.1,0), d*0.62+V(0,4.95-h*0.6,0), 0.19, 0.16, XUONG3, WD, d) end end
		-- khe nứt: than nằm sâu, hai mép vỏ vênh che bớt
		local k = {V(0.1,6.0,-0.92), V(0.3,5.6,-1.0), V(0.02,5.2,-1.08), V(0.2,4.82,-1.13)} for i = 1, 3 do NOI(k[i], k[i+1], ({0.04,0.085,0.05})[i], 0.14, LUA, NE) for t = -1, 1, 2 do LA(k[i]+V(t*0.2,0.12,0.03), k[i+1]+V(t*0.17,-0.1,-0.0), 0.26, 0.24, t > 0 and CHAY or CHAY2, BA, V(t*0.5,0,-1), "manh") end end
		DAI({V(0.6,5.8,0.45), V(1.1,6.7,0.7), V(0.95,7.6,1.0)}, 0.2, 0.02, {CHAY2,VO1}, WD, {n=5}) DAI({V(1.05,6.6,0.68), V(1.65,7.1,0.5), V(1.8,7.6,0.6)}, 0.11, 0.015, VO1, WD, {n=5}) DAI({V(-0.62,5.9,0.3), V(-1.15,6.3,0.5), V(-1.25,6.9,0.4)}, 0.13, 0.015, CHAY2, WD, {n=5}) end, 3},
	{"TayTrai", V(-0.95,4.25,0), function() GUONG = -1 TAY() end}, {"TayPhai", V(0.95,4.25,0), TAY}, {"ChanTrai", V(-0.5,2.3,0), function() GUONG = -1 CHAN() end}, {"ChanPhai", V(0.5,2.3,0), CHAN}})
