-- SINH TỰ ĐỘNG bởi tach-nguoi.mjs. Boss Kẻ Gác Chuông đứng giữa sân boss 6, mặt nhìn về lối vào phía tây
do local NON, TON, BI, TRU, TRON, LUOI = HA.NON, HA.TON, HA.BI, HA.TRU, HA.TRON, HA.LUOI local P = P0 local GO, GOD, SAT, RI = C3(52, 45, 39), C3(43, 36, 30), C3(50, 49, 50), C3(74, 56, 46)
local function KIEM(cha, cf, l, w) -- cf: chỗ chắn tay, Y dọc lưỡi
	LUOI(cha, cf, l, w, w * 0.26, C3(120, 118, 114), M.Metal)
	P(cha, V(w * 0.3, l * 0.5, w * 0.31), cf * CF(0, l * 0.3, 0), C3(70, 66, 62), M.Metal)
	for s = -1, 1, 2 do TRU(cha, (cf * CF(0, 0, 0)).Position, (cf * CF(s * w * 1.7, w * 0.35, 0)).Position, w * 0.45, w * 0.45, w * 0.26, w * 0.26, C3(70, 62, 55), M.Metal) end
	P(cha, V(w * 0.8, w * 0.7, w * 0.5), cf, SAT, M.Metal)
	TRON(cha, cf.Position, (cf * CF(0, -l * 0.3, 0)).Position, w * 0.32, GOD, M.Leather)
	for i = 1, 6 do P(cha, V(w * 0.38, w * 0.09, w * 0.38), cf * CF(0, -l * 0.045 * i, 0) * G(0, i * 30, 12), GO, M.Leather) end
	NON(cha, cf * CF(0, -l * 0.3, 0) * G(180, 0, 0), w * 0.3, w * 0.3, w * 0.62, w * 0.62, w * 0.02, C3(70, 62, 55), M.Metal) P(cha, V(w * 0.55, w * 0.55, w * 0.55), cf * CF(0, -l * 0.31, 0) * G(45, 0, 45), C3(70, 62, 55), M.Metal)
end
local function KHIEN(cha, cf, r, gon) -- cf: tâm, mặt -Z
	for i = -4, 4 do local x = i * r * 2 / 9 local hh = math.sqrt(math.max(0.05, r * r - (math.abs(x) - r * 0.03) ^ 2)) * 2 P(cha, V(r * 2 / 9 * 0.97, hh, r * 0.1), cf * CF(x, 0, (i * i) * r * 0.008) * G(0, -i * 2.4, 0), BI(TON(GO, 0.92), 0.13), M.Wood) end
	if gon then for i = 0, 13 do P(cha, V(r * 0.47, r * 0.15, r * 0.2), cf * G(0, 0, i * 360 / 14) * CF(0, r * 0.96, r * 0.06), SAT, M.Metal) end end
	for i = 0, gon and -1 or 21 do P(cha, V(r * 0.3, r * 0.13, r * 0.18), cf * G(0, 0, i * 360 / 22) * CF(0, r * 0.98, r * 0.06), BI(SAT, 0.08), M.Metal) if i % 2 == 0 then P(cha, V(r * 0.06, r * 0.06, r * 0.24), cf * G(0, 0, i * 360 / 22) * CF(0, r * 0.98, r * 0.06), RI, M.Metal) end end
	for i = 0, 2 do P(cha, V(r * 0.14, r * 1.9, r * 0.07), cf * G(0, 0, i * 60) * CF(0, 0, -r * 0.07), SAT, M.Metal) end
	NON(cha, cf * CF(0, 0, -r * 0.05) * G(-90, 0, 0), r * 0.62, r * 0.62, r * 0.16, r * 0.16, r * 0.26, TON(SAT, 1.15), M.Metal) NON(cha, cf * CF(0, 0, -r * 0.05) * G(-90, 45, 0), r * 0.62, r * 0.62, r * 0.16, r * 0.16, r * 0.24, SAT, M.Metal)
end
HA.KIEM, HA.KHIEN = KIEM, KHIEN end
local function GIAP2(B, s, q)
	local g = NHOM(q.ten) local kl, kl2, vg, vai, vai2 = q.kl, q.kl2, q.vg, q.vai, q.vai2
	local function E(x, y, z) return (B*CF(x*s,y*s,z*s)).Position end
	local function k(sx,sy,sz,x,y,z,c,vl,r,o) return P(g, V(sx,sy,sz)*s, B*CF(x*s,y*s,z*s)*(r or CF()), c, vl or ME, o) end
	local function v(y, rx, rz, n, cx, cz, gap) return VONG(B, y*s, rx*s, rz*s, n, (cx or 0)*s, (cz or 0)*s, gap) end
	local function t(a,b,c,d,m,vl) TRI(g, a, b, c, d*s, m, vl or ME) end
	local function n(a,b,d,m,vl) return THANH(g, a, b, type(d)=="table" and {d[1]*s,d[2]*s} or d*s, m, vl or ME) end
	local function ong(a, b, r1, r2, m, vl, c) local F = CFrame.lookAt(a, b, math.abs((b-a).Unit.Z)>0.9 and V(1,0,0) or V(0,0,1)) local L = (b-a).Magnitude local u, w = {}, {} for i = 1, c do local x = 2*pi*i/c u[i] = (F*CF(cos(x)*r1*s,sin(x)*r1*s,0)).Position w[i] = (F*CF(cos(x)*r2*s,sin(x)*r2*s,-L)).Position end LOFTN(g, {u,w}, 0.1*s, m, vl or ME) TRONN(g, a, b, math.min(r1,r2)*1.7*s, kl2, ME) end
	local c = q.c
	do local dau = #g:GetChildren() for i = (NHAN or 0) + 1, dau do g:GetChildren()[i]:SetAttribute("Phan", PHAN) end NHAN, PHAN = dau, "chan" end
	for d = -1, 1, 2 do local z = d == q.truoc and -0.55 or 0.45 local x = d*1.15
		do local ch = {} for i, r in {{0.75,0.5,0.8},{0.1,0.62,1.15},{-0.7,0.66,0.95},{-1.5,0.56,0.62},{-2.3,0.1,0.2}} do ch[i] = {} for j = 1, 8 do local a = 2*pi*(j-0.5)/8 ch[i][j] = E(x+cos(a)*r[2], math.max(0,r[3]*0.5+sin(a)*r[3]*0.62), z+r[1]) end end LOFTN(g, ch, 0.09*s, kl2, ME)
			for i = 2, 4 do for j = 1, 4 do n(ch[i][j], ch[i][j+1], {0.12,0.12}, vg) end end end
		do local r1, r2, r3, r4 = v(0.75,0.5,0.52,c,x,z), v(2.4,0.7,0.8,c,x,z*0.85+0.12), v(3.5,0.78,0.78,c,x,z*0.75), v(4.3,0.64,0.66,c,x,z*0.7) LOFTN(g, {r1,r2,r3,r4}, 0.1*s, kl, ME) for i = 1, c do n(r1[i], r1[i%c+1], {0.18,0.2}, vg) end TRONN(g, E(x,0.6,z), E(x,4.3,z*0.7), 0.95*s, kl2, ME) end n(E(x,1,z-0.52), E(x,4,z*0.75-0.8), {0.16,0.16}, vg)
		CAU(g, V(1.35,1.35,1.35)*s, CF(E(x,4.55,z*0.7-0.12)), kl, ME) TAMG(g, B*CF(x*s,4.5*s,(z*0.7-0.82)*s)*G(8,0,0), 0.42*s, 1.2*s, 0.16*s, vg, ME) ong(E(x,4.3,z*0.7), E(x*0.75,8,0), 0.75, 1, kl2, nil, c) end
	do local dau = #g:GetChildren() for i = (NHAN or 0) + 1, dau do g:GetChildren()[i]:SetAttribute("Phan", PHAN) end NHAN, PHAN = dau, "hong" end
	LOFTN(g, {v(8.2,1.4,1.1,10), v(5.6,2,1.7,10,0,0.1,0.09), v(3.2,2.5,2.2,10,0,0.25,0.15)}, 0.1*s, vai2, FB)
	for i = 0, 9 do local a = 2*pi*(i+0.5)/10 local x, z = cos(a), sin(a) local l = ({1.6,0.7,2.1,1.1,0.5,1.9,0.9,1.5,0.6,1.8})[i+1] t(E(x*2.9,3.3,0.25+z*2.5), E(cos(a+0.62)*2.3,3.3,0.25+sin(a+0.62)*1.95), E(cos(a+0.3)*2.8,3.3-l,0.25+sin(a+0.3)*2.4), 0.08, vai2, FB) end
	for i = 0, 2 do t(E(-0.75,7.8-i*1.9,-1.35-i*0.35), E(0.75,7.8-i*1.9,-1.35-i*0.35), E(0.85,5.9-i*1.9,-1.7-i*0.35), 0.09, vai, FB) t(E(-0.75,7.8-i*1.9,-1.35-i*0.35), E(0.85,5.9-i*1.9,-1.7-i*0.35), E(-0.85,5.9-i*1.9,-1.7-i*0.35), 0.09, vai, FB) end
	t(E(-0.85,2.1,-2.4), E(0,2.1,-2.4), E(-0.5,0.9,-2.5), 0.09, vai, FB) t(E(0.1,2.1,-2.4), E(0.85,2.1,-2.4), E(0.6,1.4,-2.45), 0.09, vai, FB)
	if q.dai then local Q = {} for i = 0, 4 do Q[i] = {} local tt = i/4 for j = 0, 18 do local a = rad(28+j*304/18) local r = 1.45+tt*1.75+(j%2==0 and 0.2 or -0.14)*tt local y = 7.9-tt*6.9 if i == 4 then y += ({0,0.8,0.2,1.5,0.4,1,0.1})[j%7+1] end Q[i][j] = E(-sin(a)*r*1.05, y, 0.15+tt*0.35-cos(a)*r*0.95) end end
		for i = 0, 3 do for j = 0, 17 do local m = DO(j%2==0 and vai2 or DO(vai2,0.8), 1.06-i*0.06) if i < 3 then PAN(g, Q[i][j], Q[i][j+1], Q[i+1][j], Q[i+1][j+1], 0.1*s, m, FB) else t(Q[i][j], Q[i][j+1], Q[i+1][j], 0.1, m, FB) t(Q[i][j+1], Q[i+1][j+1], Q[i+1][j], 0.1, m, FB) end end end for _, j in {0,18} do for i = 0, 3 do n(Q[i][j], Q[i+1][j], {0.16,0.16}, vg) end end end
	if q.khan then local K = {v(13.2,0.95,0.95,16), v(12.7,1.9,1.45,16,0,0.05,0.03), v(11.6,3.25,2,16,0,0.1,0.05), v(10.3,3.75,2.3,16,0,0.15,0.08)} LOFTN(g, K, 0.12*s, q.khan, FB)
		for i = 1, 16 do local a, b = K[4][i], K[4][i%16+1] t(a, b, a:Lerp(b,0.5)-V(0,({0.9,0.4,1.3,0.6})[i%4+1]*s,0), 0.1, DO(q.khan,0.9), FB) end end
	-- tấm hông xếp lớp
	for i = 0, 7 do local a = (i-3.5)*0.7+(i > 3 and 0.42 or -0.42)*1 for j = 0, 2 do local r = 1.55+j*0.26 local X = B*G(0,math.deg(a),0)*CF(0,(7.7-j*0.92)*s,-r*s*0.94)*G(-14,0,0) P(g, V(1.12+j*0.1,1.12,0.12)*s, X, j == 2 and kl2 or kl, ME) P(g, V(1.16+j*0.1,0.13,0.17)*s, X*CF(0,-0.52*s,0), vg, ME) end end
	do local dau = #g:GetChildren() for i = (NHAN or 0) + 1, dau do g:GetChildren()[i]:SetAttribute("Phan", PHAN) end NHAN, PHAN = dau, "than" end
	LOFTN(g, {v(8,1.35,1.05,c+2), v(9,1.6,1.25,c+2), v(10.8,2.15,1.65,c+2,0,-0.05), v(12.1,2.05,1.35,c+2), v(12.9,0.95,0.85,c+2)}, 0.14*s, kl, ME)
	TRONN(g, E(0,8,0), E(0,12.6,0), 1.9*s, kl2, ME)
	VANH(g, B*CF(0,8.1*s,0)*G(90,0,0), 1.5*s, 0.24*s, 0.5*s, 12, S.da, M.Leather) k(0.9,0.9,0.3,0,8.1,-1.5,vg,nil,G(0,0,45))
	n(E(0,8.5,-1.35), E(0,12.2,-1.62), {0.28,0.3}, vg) for d = -1, 1, 2 do for i = 0, 2 do n(E(d*0.12,9+i*0.85,-1.42-i*0.12), E(d*(1.5-i*0.1),10.2+i*0.75,-1.12-i*0.03), {0.16,0.14}, vg) end n(E(d*0.3,12.5,-1.25), E(d*1.6,12.35,-0.75), {0.2,0.24}, vg) end
	do local dau = #g:GetChildren() for i = (NHAN or 0) + 1, dau do g:GetChildren()[i]:SetAttribute("Phan", PHAN) end NHAN, PHAN = dau, "tay" end
	VANH(g, B*CF(0,12.95*s,0)*G(90,0,0), 1.08*s, 0.18*s, 0.9*s, 10, kl2, ME)
	for d = -1, 1, 2 do local to = d == q.vaito and 1.25 or 1
		local X = B*CF(d*2.25*s,11.75*s,0)*G(0,0,d*-20) local function w(y,rr) return VONG(X, y*s*to, rr*1.08*s*to, rr*1.12*s*to, 10) end
		LOFTN(g, {w(-1.55,1.12), w(-0.8,1)}, 0.1*s, kl2, ME) LOFTN(g, {w(-0.95,1.2), w(-0.2,1.06)}, 0.1*s, kl, ME) LOFTN(g, {w(-0.35,1.26), w(0.3,1.12), w(0.8,0.72), w(1,0.1)}, 0.1*s, kl, ME)
		for _, e in {{-1.55,1.12},{-0.95,1.2},{-0.35,1.26}} do local a = w(e[1],e[2]) for i = 1, 10 do n(a[i], a[i%10+1], {0.16,0.16}, vg) end end
		do local a = w(0.34,1.12) for i = 1, 10, 2 do n(a[i], (X*CF(0,1.02*s*to,0)).Position, {0.12,0.14}, vg) end end
		if to > 1 and q.mien then for i = 0, 2 do local h = ({1.9,1.5,0.5})[i+1] TAMG(g, X*CF(d*(-0.75+i*0.62)*s*to,(0.75-i*0.12)*s*to,0)*G(0,0,d*(4-i*13)), 0.3*s, h*s, 0.16*s, vg, ME) end end
		local vt, ku, tay = E(d*2.55,11.7,0), q.ku[d], q.tay[d] ku, tay = E(ku[1],ku[2],ku[3]), E(tay[1],tay[2],tay[3])
		ong(vt, ku, 0.72, 0.6, kl2, nil, c) ong(ku, tay, 0.66, 0.5, kl, nil, c) CAU(g, V(1.35,1.35,1.35)*s, CF(ku), kl, ME)
		local H = CFrame.lookAt(tay, tay+(tay-ku)) local function vh(z, r) local q = {} for i = 1, 10 do local a = 2*pi*i/10 q[i] = (H*CF(cos(a)*r*s,sin(a)*r*s,z*s)).Position end return q end
		local w1, w2 = vh(0.75,0.82), vh(-0.15,0.5) LOFTN(g, {w1,w2}, 0.1*s, kl, ME) for i = 1, 10 do n(w1[i], w1[i%10+1], {0.14,0.14}, vg) end CAU(g, V(1.12,1.12,1.12)*s, H*CF(0,0,-0.45*s), kl2, ME)
		for i = 0, 3 do for j = 0, 1 do TRONN(g, (H*CF((i-1.5)*0.27*s,(0.3-j*0.5)*s,(-0.86-j*0.12)*s)).Position, (H*CF((i-1.5)*0.27*s,(-0.2-j*0.25)*s,(-0.98+j*0.5)*s)).Position, 0.27*s, kl, ME) end end end
	do local dau = #g:GetChildren() for i = (NHAN or 0) + 1, dau do g:GetChildren()[i]:SetAttribute("Phan", PHAN) end NHAN, PHAN = dau, "dau" end
	local D = B*CF(0,12.8*s,-0.15*s)*G(q.cui or -6,0,0) local function dv(y,rx,rz,cz) return VONG(D, y*s, rx*s, rz*s, c+2, 0, (cz or 0)*s) end
	LOFTN(g, {dv(0.1,0.85,0.9), dv(1,1,1.12,-0.08), dv(2.1,0.98,1.1), dv(2.9,0.62,0.72,0.1), dv(3.35,0.08,0.1,0.25)}, 0.12*s, kl, ME)
	local function dk(sx,sy,sz,x,y,z,m,vl,r) return P(g, V(sx,sy,sz)*s, D*CF(x*s,y*s,z*s)*(r or CF()), m, vl or ME) end
	for d = -1, 1, 2 do TRI(g, (D*CF(0,0.05*s,-1.55*s)).Position, (D*CF(0,1.75*s,-1.5*s)).Position, (D*CF(d*0.98*s,1.2*s,-0.6*s)).Position, 0.12*s, kl, ME) TRI(g, (D*CF(0,0.05*s,-1.55*s)).Position, (D*CF(d*0.98*s,1.2*s,-0.6*s)).Position, (D*CF(d*0.8*s,0.1*s,-0.5*s)).Position, 0.12*s, kl, ME)
		THANH(g, (D*CF(d*0.05*s,2.1*s,-1.42*s)).Position, (D*CF(d*1.05*s,1.8*s,-0.55*s)).Position, {0.34*s,0.26*s}, vg, ME)
		local e = THANH(g, (D*CF(d*0.14*s,1.86*s,-1.36*s)).Position, (D*CF(d*0.8*s,1.6*s,-0.78*s)).Position, {0.09*s,0.12*s}, q.mat or S.toi, q.mat and M.Neon or M.Slate) if q.mat and d == 1 then DEN(e, C3(255,170,80), 6, 0.5) end
		for i = 0, 3 do dk(0.07,0.4,0.1,d*(0.2+i*0.13),0.75,-1.42+i*0.1,S.toi,M.Slate,G(0,0,d*8)) end end
	dk(0.16,2.6,0.3,0,1.9,-1.3,vg,ME,G(14,0,0))
	if q.mien then -- vương miện gãy
		VANH(g, D*CF(0,2.25*s,0)*G(90,0,0), 1.12*s, 0.16*s, 0.42*s, 14, vg, ME)
		for i, h in {2.6,1.5,2.2,0.5,0.3,1.3,2.4,1.6,2.9,0.6} do local X = D*CF(0,2.4*s,0)*G(0,36*(i-1)+18,0)*CF(0,0,-1.14*s)*G(9,0,0) TAMG(g, X, 0.3*s, h*s, 0.13*s, vg, ME) if h > 2 then P(g, V(0.4,0.4,0.16)*s, X*CF(0,h*0.55*s,0)*G(0,0,45), vg, ME) end end end
	do local dau = #g:GetChildren() for i = (NHAN or 0) + 1, dau do g:GetChildren()[i]:SetAttribute("Phan", PHAN) end NHAN, PHAN = dau, "than" end
	local H, C, A = q.ao[1], q.ao[2], {} for i = 0, H do A[i] = {} local tt = i/H for j = 0, C do local u = j/C*2-1 local w = 2.2+tt*q.ao[4] local y = 12.6-tt*q.ao[3]
		if i == H then y += ({0,1.9,0.5,2.6,0.2,1.4,0.1,2.2,0.7,1.6,0.3})[j%11+1]*0.8 end
		A[i][j] = E(u*w+(q.lech or 0)*tt*tt, math.max(y,0.12), 1.15+tt*1.6+tt*tt*q.ao[5]-u*u*(1.1-tt*0.7)+(j%2==0 and 0.3 or -0.22)*(0.4+tt)*(q.nep or 1)+sin(i*1.4+j)*0.1) end end
	for i = 0, H-1 do for j = 0, C-1 do local h = i*7+j*5 if not (i >= H-2 and h%11==3) and not (i == H-1 and h%7==2) then local m = j%2==0 and vai or DO(vai,0.86) if i < H-1 then PAN(g, A[i][j], A[i][j+1], A[i+1][j], A[i+1][j+1], 0.1*s, m, FB) else t(A[i][j], A[i][j+1], A[i+1][j], 0.1, m, FB) t(A[i][j+1], A[i+1][j+1], A[i+1][j], 0.1, m, FB) end end end end
	for d = -1, 1, 2 do k(0.8,0.8,0.35,d*1.75,12.6,-0.95,vg,nil,G(0,0,45)) end
	do local ds = g:GetChildren() for i = (NHAN or 0) + 1, #ds do ds[i]:SetAttribute("Phan", PHAN) end NHAN, PHAN = nil, nil end
	return g, E, n, t, k
end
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
local cuT = KHO:FindFirstChild("TrumLai") if cuT then cuT:Destroy() end NGAU = Random.new(341)
TRUMLAI() local m = KHO.TrumLai
local s6 for _, d in BC.diem do if d.loai == "SanBoss" and d.ten:find("6") then s6 = d end end
local dich = CF(s6.x, H(s6.x, s6.z) + 0.15, s6.z) * G(0, 90, 0) * CF(0, 0.15, 23):Inverse()
for _, p in m:GetDescendants() do if p:IsA("BasePart") then p.CFrame = dich * p.CFrame end end
XONG(m, 40)
