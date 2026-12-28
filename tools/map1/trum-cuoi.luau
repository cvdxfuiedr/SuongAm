-- TRÙM MAP 1: LÃO TƯỚNG BA BINH KHÍ, bộ D, chia khớp. Dựng vào ServerStorage.LaoTuong rồi tách ra art/LaoTuong.rbxm bằng tools/tach-quai.mjs (game nạp mỗi trùm một file).
-- Chân ở y = 0, mặt -Z, tay buông thẳng, vũ khí dựng đứng ở tay PHẢI (+X). Bộ phận thay đổi theo pha, code ẩn hiện theo tên:
--   pha 1 gươm: Guom, GiaoLung, Choang | pha 2 giáo: Giao, Choang | pha 3 tay không: GangTrai, GangPhai (vứt áo lông, lộ lưng giáp nứt cháy)
--@chep trum.luau | do local NON, TON | local function GIAP2
NGAU = Random.new(37) local SS = game:GetService("ServerStorage") local cu = SS:FindFirstChild("LaoTuong") if cu then cu:Destroy() end local kho = Instance.new("Folder")
--@chep linh.luau | local THEP, THEP2 | ---------------------------------------------------------------- 1. LÍNH
--@chep trum-khop.luau | local SANG, XUONG | ---------------------------------------------------------------- 1. KẺ
local BAC, BAC2, LONG1, LONG2, LONG3 = C3(206,200,188), C3(168,162,152), C3(122,102,82), C3(94,79,67), C3(144,124,102) -- râu tóc bạc, lông sói
local LUOIT = C3(172,166,156)

local lq = {day=0.6,ban=1.32,lot=TOI,tren=THEP2,duoi=THEP,bao=SANG,khuyu=DONG,gang=SATDEN, them=function(b, s, S0, E, H)
	local X = TAMVAI(b, s, 2.12, 7.72, 20, s == 1 and 4 or 3, 0.66, 0.17, 0.46, THEP, THEP2, 0.11)
	if s == 1 then P(b.m, V(0.6,0.6,0.16), X*CF(0.1,0.3,-1)*G(0,0,45), DONG, ME) TAMG(b.m, X*CF(-0.42,0.75,0)*G(0,90,0), 0.62, 1.15, 0.14, THEP2, ME) b.n((X*CF(-0.42,0.8,-0.62)).Position, (X*CF(-0.42,1.92,0)).Position, {0.18,0.12}, DONG) end -- gờ chắn cổ bên phải
	for i = 0, 2 do local C = E:Lerp(H,0.18+i*0.2) P(b.m, V(0.98-i*0.06,0.16,0.98-i*0.06), CF(C)*G(0,45,0), i == 1 and DONG or DAY, i == 1 and ME or LE) end
	b.t(b.p(s*1.8,6.9,0.55), b.p(s*2.9,6.7,0.4), b.p(s*2.55,4.9,0.8), 0.08, DO2) end}
local la, lb, lc, ld = TAYCHAN({2.0,7.75}, {2.36,3.95,-0.08}, 0.9, 4.3, lq, {day=0.62,tren=THEP2,duoi=THEP,giay=THEP2,vlg=ME,goi=DONG})
local TAY_CAM = V(2.36,3.79,-0.1)

-- gươm một lưỡi hơi cong, sống dày, lưỡi quay ra trước (-Z). F: chỗ tay nắm, Y dọc gươm
local function GUOM(b, F) local function f(x,y,z) return (F*CF(x,y,z)).Position end
	b.n(f(0,-1.7,0), f(0,0.9,0), {0.3,0.36}, NAU2, LE) for i = 0, 5 do P(b.m, V(0.36,0.1,0.42), F*CF(0,-1.4+i*0.38,0)*G(i%2 == 0 and 14 or -14,0,0), i%2 == 0 and DAY or NAU, LE) end
	P(b.m, V(0.46,0.42,0.56), F*CF(0,-1.86,0), DONG, ME) VANH(b.m, F*CF(0,-2.2,0)*G(0,90,0), 0.24, 0.12, 0.16, 6, DONG, ME)
	P(b.m, V(0.56,0.24,1.5), F*CF(0,1.02,0), DONG, ME) for s = -1, 1, 2 do b.n(f(0,1,s*0.7), f(0,1.36-s*0.5,s*1.02), {0.34,0.24}, DONG) end P(b.m, V(0.42,0.62,0.62), F*CF(0,1.36,0), SATDEN, ME)
	local r = 19 local L = F*G(0,90,0)*CF(-r-0.36,1.5,0) HA.LUOICONG(b.m, L, r, 0, 21.5, 14, function(t) return t < 0.84 and 0.82+t*0.24 or 1.02*(1-((t-0.84)/0.17)^1.5)+0.05 end, 0.26, MAU(LUOIT,ME), ME)
	for i = 0, 9 do local function v(e, x) return (L*G(0,0,e)*CF(r+x,0,0)).Position end b.n(v(i*2.02,-0.05), v((i+1)*2.02,-0.05), {0.34,0.24}, THEP2) end -- sống gươm
	for s = -1, 1, 2 do local q = {{3,0.42},{5,0.3},{6.5,0.46},{8.6,0.32}} for i = 1, #q-1 do local function v(e) return (L*G(0,0,e[1])*CF(r+e[2],0,s*0.13)).Position end b.n(v(q[i]), v(q[i+1]), {0.06,0.06}, LUA, M.Neon) end end
	b.t(f(0.05,-2.35,0.1), f(0.05,-2.35,-0.2), f(0.2,-3.5,0.3), 0.07, DO1) b.t(f(-0.05,-2.35,0.2), f(-0.05,-2.35,-0.1), f(-0.2,-3.2,-0.3), 0.07, DO2) end
-- giáo cánh: lưỡi lá dài, hai cánh chặn, ngù lông đỏ dưới lưỡi
local function GIAO(b, F) local function f(x,y,z) return (F*CF(x,y,z)).Position end
	b.n(f(0,-3.3,0), f(0,6.3,0), {0.27,0.27}, NAU2, WD) non(b, F*CF(0,-3.2,0)*G(180,0,0), 0.42, 0.04, 0.9, THEP2) for i, y in {-2.9,-1.1,1.1,3.6,5.6} do P(b.m, V(0.38,0.2,0.38), F*CF(0,y,0)*G(0,45*(i%2),0), DONG, ME) end for i = 0, 4 do P(b.m, V(0.33,0.13,0.33), F*CF(0,-0.75+i*0.36,0)*G(0,20*i,8), DAY, LE) end
	for i = 0, 7 do local a = i*pi/4 local x, z = cos(a), sin(a) HA.NEP(b.m, f(x*0.14,6.05,z*0.14), f(x*0.42,5.0-(i%3)*0.22,z*0.42), 0.2, MAU(i%2 == 0 and DO1 or DO2, FB), 45, FB) end
	vo(b, F*CF(0,5.95,0), {{0.2,0},{0.34,0.3},{0.2,0.95}}, 6, 0.1, 1, THEP2)
	for s = -1, 1, 2 do non(b, F*CF(s*0.12,6.55,0)*G(0,0,s*-62), 0.36, 0.03, 1.05, THEP, ME, 0.2, 0.03) end
	HA.NON(b.m, F*CF(0,6.75,0), 0.3, 0.22, 0.95, 0.24, 0.6, MAU(LUOIT,ME), ME) HA.LUOI(b.m, F*CF(0,7.3,0), 1.15, 0.98, 0.26, MAU(LUOIT,ME), ME, 1.7) for s = -1, 1, 2 do P(b.m, V(0.1,1.5,0.04), F*CF(0,7.95,s*0.15), LUA, M.Neon) end end

-- găng pha 3: tấm đồng nung đỏ trên nắm tay, bốn vấu, khe than chạy dọc cẳng tay
local function GANG(b, s) local F = b.B*CF(s*2.36,3.79,-0.1) local p = b.p
	P(b.m, V(0.86,0.5,0.98), F*CF(0,-0.12,-0.02), DONG, ME) P(b.m, V(0.92,0.14,1.04), F*CF(0,0.16,-0.02), SATDEN, ME) for i = -1, 2 do non(b, F*CF(0,-0.34,(i-0.5)*0.25)*G(180,0,0), 0.2, 0.02, 0.42, SATDEN) end
	for i = 0, 3 do local X = CFrame.lookAt(p(s*2.42,5.8,0.1), p(s*2.36,4,-0.08))*G(0,0,i*90+45) b.n((X*CF(0,0.5,-0.25)).Position, (X*CF(0.08,0.44,-0.95)).Position, {0.1,0.08}, LUA, M.Neon) b.n((X*CF(0.08,0.44,-0.95)).Position, (X*CF(-0.06,0.52,-1.6)).Position, {0.1,0.08}, LUA, M.Neon) end
	for i = -1, 1 do P(b.m, V(0.08,0.1,0.5), F*CF(s*0.44,-0.1+i*0.14,0), LUA, M.Neon) end end

CON("LaoTuong", {
	{"Than", V(0,4.3,0), GAN(function(b) local n = 10 local p = b.p
		b.l({b.v(4.6,1.12,0.92,n), b.v(5.35,1.3,1.1,n,0,-0.03), b.v(6.6,1.68,1.34,n,0,-0.06), b.v(7.65,1.66,1.16,n), b.v(8.25,0.78,0.7,n)}, 0.12, THEP, ME) b.k(2,3.4,1.5,0,6.2,0,SATDEN,ME)
		-- ngực: sống giữa bằng đồng, gờ chéo, ba vết cào cũ còn than
		b.n(p(0,4.8,-1.02), p(0,6.5,-1.42), {0.2,0.2}, DONG) b.n(p(0,6.5,-1.42), p(0,7.75,-1.18), {0.2,0.2}, DONG) for s = -1, 1, 2 do b.n(p(s*0.1,5.2,-1.14), p(s*1.42,6.5,-0.86), {0.15,0.14}, DONG) b.n(p(s*0.1,7.45,-1.3), p(s*1.35,7.7,-0.82), {0.2,0.16}, DONG) end
		for i = 0, 2 do local x = 0.42+i*0.3 b.n(p(x+0.16,7.2,-1.24+i*0.09), p(x-0.12,5.95,-1.38+i*0.1), {0.13,0.1}, SATDEN) b.n(p(x+0.12,7.05,-1.3+i*0.09), p(x-0.08,6.1,-1.44+i*0.1), {0.055,0.06}, LUA, M.Neon) end
		-- lưng: giáp nứt toác cháy than, ba mũi tên gãy. Chỉ lộ khi vứt áo lông
		local q = {V(-0.75,7.75,1.12),V(-0.3,7.1,1.3),V(-0.5,6.6,1.36),V(0.1,6,1.3),V(-0.1,5.3,1.14)} for i = 1, #q-1 do b.n(p(q[i].X,q[i].Y,q[i].Z-0.02), p(q[i+1].X,q[i+1].Y,q[i+1].Z-0.02), {0.3,0.12}, SATDEN) b.n(p(q[i].X,q[i].Y,q[i].Z+0.05), p(q[i+1].X,q[i+1].Y,q[i+1].Z+0.05), {0.12,0.08}, LUA, M.Neon) end
		for _, c in {{V(-0.3,7.1,1.34),V(0.7,7.45,1.2)},{V(-0.5,6.6,1.4),V(-1.15,6.2,1.08)},{V(0.1,6,1.34),V(0.8,5.6,1.02)}} do b.n(p(c[1].X,c[1].Y,c[1].Z), p(c[2].X,c[2].Y,c[2].Z), {0.09,0.08}, LUA, M.Neon) end
		for i, c in {{0.75,6.7,20},{-0.95,7.2,-14},{0.5,5.9,8}} do local X = b.B*CF(c[1],c[2],1.1)*G(64+i*6,0,c[3]) P(b.m, V(0.1,1.3-i*0.15,0.1), X*CF(0,0.65,0), NAU, WD) if i < 3 then for k = 0, 1 do P(b.m, V(0.34,0.4,0.03), X*CF(0,1.12,0)*G(0,k*90,0), BAC2, FB) end end end
		-- thắt lưng, khóa hình chuông, tấm hông bốn lớp, váy tro, vạt đỏ
		b.l({b.v(4.35,1.2,1,n), b.v(4.75,1.2,1,n)}, 0.12, DAY, LE) b.l({b.v(4.98,1.24,1.04,n), b.v(5.14,1.24,1.04,n)}, 0.1, NAU, LE) vo(b, b.B*CF(0,4.32,-1.06), {{0.46,0},{0.36,0.24},{0.26,0.52},{0.08,0.62}}, 6, 0.1, 0.5, DONG)
		HONG(b, 4.05, 1.2, 1.04, 8, 4, 0.94, 0.62, THEP, THEP2, 0.02)
		b.vay(4,{1.12,0.96},1.35,{1.75,1.55},n,0.12,{0.9,0.3,1.2,0.5,0.75}, TRO, TRO2) for i = 0, 1 do PAN(b.m, p(-0.5,4.1-i*1.2,-1.28-i*0.22), p(0.5,4.1-i*1.2,-1.28-i*0.22), p(-0.55,2.9-i*1.2,-1.5-i*0.22), p(0.55,2.9-i*1.2,-1.5-i*0.22), 0.08, i == 0 and DO1 or DO2, FB) end b.t(p(-0.57,1.75,-1.72), p(0.05,1.75,-1.72), p(-0.3,0.75,-1.78), 0.08, DO1) b.t(p(0,1.75,-1.72), p(0.57,1.75,-1.72), p(0.36,1.1,-1.76), 0.08, DO2)
		VANH(b.m, b.B*CF(0,2.85,-1.6)*G(-10,0,0), 0.3, 0.09, 0.08, 8, DONG, ME) b.n(p(0,3.4,-1.48), p(0,2.2,-1.72), {0.1,0.08}, DONG)
		-- vỏ gươm bên hông trái
		b.n(p(-1.42,4.75,-0.75), p(-1.86,1.1,1.0), {0.22,0.5}, NAU2, LE) for _, t in {0.04,0.35,0.97} do local c = p(-1.42,4.75,-0.75):Lerp(p(-1.86,1.1,1.0),t) P(b.m, V(0.32,0.26,0.62), CFrame.lookAt(c, p(-1.86,1.1,1.0)+V(0,-1,0.5))*G(-90,0,0), DONG, ME) end
		VANH(b.m, b.B*CF(0,8.25,0)*G(90,0,0), 0.82, 0.14, 0.5, 8, THEP2, ME) end)},
	{"Dau", V(0,8.35,0), GAN(function(b) local n = 8 local p = b.p
		local D = b.B*CF(0,8.4,-0.12)*G(-6,0,0) local d = BO(b.m, D) local o = d.p
		d.l({d.v(0.05,0.6,0.62,n), d.v(0.75,0.76,0.86,n,0,-0.04), d.v(1.35,0.74,0.84,n), d.v(1.85,0.42,0.5,n,0,0.05)}, 0.1, THEP, ME) d.k(0.8,0.1,0.9,0,1.86,0.05,THEP2,ME) d.k(0.9,0.95,0.95,0,0.62,0,TOI,FB)
		-- vành mũ rộng xòe che gáy, lưỡi trai nhô
		for i = 0, 6 do local a = rad(60+i*40) local X = D*CF(0,0.95,0)*G(0,-math.deg(a),0) P(b.m, V(0.78,0.09,0.62), X*CF(0,-0.2,-1.08)*G(-30,0,0), i%2 == 0 and THEP or THEP2, ME) P(b.m, V(0.8,0.1,0.1), X*CF(0,-0.36,-1.35), DONG, ME) end
		for s = -1, 1, 2 do d.t(o(0,1.42,-1.42), o(0,1.5,-0.8), o(s*0.98,1.18,-0.45), 0.1, SANG, ME) d.n(o(0,1.4,-1.42), o(s*0.98,1.16,-0.45), {0.14,0.14}, DONG)
			-- mặt nạ sắt ông già: gò má, mày bạc, hốc mắt than
			d.t(o(s*0.1,0.98,-1.02), o(s*0.74,1.0,-0.55), o(s*0.5,0.3,-0.82), 0.1, THEP2, ME) d.t(o(s*0.1,0.98,-1.02), o(s*0.5,0.3,-0.82), o(s*0.08,0.35,-1.06), 0.1, THEP, ME) d.k(0.24,0.09,0.06,s*0.3,1.06,-0.98,THAN,M.Neon,G(0,s*-24,s*8))
			HA.NEP(b.m, o(s*0.1,1.14,-1.14), o(s*0.78,1.24,-0.7), 0.2, MAU(BAC,FB), 45, FB) HA.NEP(b.m, o(s*0.06,0.52,-1.18), o(s*0.62,0.18,-1.06), 0.24, MAU(BAC,FB), 45, FB) HA.NEP(b.m, o(s*0.62,0.2,-1.06), o(s*0.82,-0.42,-1.1), 0.17, MAU(BAC2,FB), 45, FB) end
		d.k(0.16,0.55,0.2,0,0.8,-1.12,THEP2,ME,G(-8,0,0))
		-- râu bạc dài tới thắt lưng, thắt hai vòng đồng
		for i = -2, 2 do local h = 1-math.abs(i)*0.2 local a, c, e = o(i*0.2,0.3,-0.98+math.abs(i)*0.08), o(i*0.17,-0.85*h-0.1,-1.36+math.abs(i)*0.06), o(i*0.1,-2.1*h-0.15,-1.6+math.abs(i)*0.05) HA.NEP(b.m, a, c, 0.34, MAU(i%2 == 0 and BAC or BAC2,FB), 45, FB) HA.NEP(b.m, c, e, 0.27, MAU(i%2 == 0 and BAC2 or BAC,FB), 45, FB) end
		d.k(0.56,0.16,0.36,0,-1.5,-1.5,DONG,ME) non(d, D*CF(0,-2.15,-1.62)*G(174,0,0), 0.34, 0.03, 1, BAC2, FB) for s = -1, 1, 2 do for i = 0, 1 do HA.NEP(b.m, o(s*(0.62+i*0.1),0.35,0.1+i*0.35), o(s*(0.86+i*0.05),-1.05-i*0.3,0.05+i*0.5), 0.24, MAU(i == 0 and BAC2 or BAC,FB), 45, FB) end end -- tóc hai bên
		-- mào lông ngang như tướng cổ, bên trái bị chém cụt
		local function mao(a, r, z) return o(sin(rad(a))*r, 1.0+cos(rad(a))*r, z) end
		for i = -7, 6 do local a, e = i*11, (i+1)*11 local r = 2.02-math.abs(i+0.5)*0.035-(i%3)*0.05 if i == -3 then r = 1.5 elseif i == -4 then r = 1.3 elseif i == -5 then r = 1.68 end -- vết chém bên trái
			local c = i%4 == 0 and DO2 or i%2 == 0 and BAC or BAC2 for t = -1, 1, 2 do PAN(b.m, mao(a,r-t*0.05,0.1+t*0.12), mao(e,r-t*0.05,0.1+t*0.12), mao(a,0.86,0.1+t*0.12), mao(e,0.86,0.1+t*0.12), 0.2, c, FB) end
			PAN(b.m, mao(a,1,0.1), mao(e,1,0.1), mao(a,0.76,0.1), mao(e,0.76,0.1), 0.6, DONG, ME) end end)},
	la, lb, lc, ld,
	{"Choang", V(0,4.3,0), GAN(function(b) local p = b.p
		b.choang(function(u) return u*2.05,8.25,1.35-u*u*0.75 end, function(u) return u*3.2+0.15,0.2,3.7-u*u*0.6 end, 10, 4, TRO, TRO2, {0,0.7,0.15,1.6,0.3,1.1,0,2,0.4,1.3,0.1})
		-- cổ lông sói: ba hàng túm lông rủ quanh vai và lưng, hở phía trước
		for h = 0, 2 do local n = 20-h for i = 0, n do local rx, rz = 1.35+h*0.72, 1.0+h*0.42 local y = 9.0-h*0.34 -- a tính từ chính diện vòng ra sau
			local k = rad(28+(i*304/n)) local x, z = -sin(k)*rx, -cos(k)*rz+0.12 local w, l = 0.33+h*0.06, 1.15+((i*7+h*3)%4)*0.2 local ra = V(x/rx,0,z/rz).Unit local tt = V(-ra.Z,0,ra.X)
			local c = V(x,y,z) local function g(q) return p(q.X,q.Y,q.Z) end b.t(g(c-tt*w), g(c+tt*w), g(c+ra*(0.62+h*0.2)-V(0,l,0)), 0.24, ({LONG1,LONG2,LONG3})[(i+h)%3+1]) end end
		-- đầu sói trên vai trái
		local X = b.B*CF(-2.2,9.0,-0.75)*G(-14,14,8) local W = X*G(-90,0,0) local d = BO(b.m, W) d.l({d.v(-0.75,0.5,0.4,6), d.v(-0.1,0.68,0.55,6), d.v(0.5,0.44,0.42,6,0,-0.04), d.v(1.35,0.27,0.24,6,0,-0.14), d.v(1.5,0.14,0.14,6,0,-0.14)}, 0.1, LONG2, FB) d.k(0.7,1.7,0.5,0,0.3,-0.06,LONG1,FB) P(b.m, V(0.24,0.18,0.18), X*CF(0,-0.04,-1.52), TOI, LE)
		for s = -1, 1, 2 do TAMG(b.m, X*CF(s*0.4,0.36,0.12)*G(18,s*20,s*-16), 0.22, 0.62, 0.12, LONG1, FB) P(b.m, V(0.2,0.12,0.1), X*CF(s*0.36,0.24,-0.48)*G(0,s*-30,s*-14), TOI, FB) for i = 0, 2 do non(b, X*CF(s*(0.24-i*0.01),-0.24,-1.36+i*0.26)*G(180,0,0), 0.1, 0.01, i == 0 and 0.42 or 0.24, XUONG) end end
		-- chân sói vắt chéo ngực, khóa đồng; xích đeo giáo
		HA.NEP(b.m, p(-1.5,8.3,-1.05), p(-0.1,7.2,-1.6), 0.42, MAU(LONG2,FB), 45, FB) HA.NEP(b.m, p(1.5,8.2,-1.05), p(0.1,7.3,-1.6), 0.42, MAU(LONG1,FB), 45, FB) VANH(b.m, b.B*CF(0,7.2,-1.72), 0.26, 0.13, 0.16, 8, DONG, ME) for i = -1, 1 do non(b, b.B*CF(0.1+i*0.13,7,-1.66)*G(180,0,i*8), 0.1, 0.01, 0.4, XUONG) end end)},
	{"GiaoLung", V(0,4.3,0), GAN(function(b) GIAO(b, b.B*CF(0.1,6.1,2.05)*G(-8,0,0)*G(0,0,-38)) end)},
	{"Guom", TAY_CAM, GAN(function(b) GUOM(b, b.B*CF(TAY_CAM)) end)},
	{"Giao", TAY_CAM, GAN(function(b) GIAO(b, b.B*CF(TAY_CAM)) end)},
	{"GangTrai", V(-2,7.75,0), GAN(function(b) GANG(b, -1) end)}, {"GangPhai", V(2,7.75,0), GAN(function(b) GANG(b, 1) end)}})
local con = kho.LaoTuong con.Parent = SS kho:Destroy()
do local a = Instance.new("Attachment") a.Name = "Den" a.Parent = con.Than:FindFirstChildWhichIsA("PartOperation") a.WorldPosition = V(1,10.5,4) DEN(a, C3(168,188,214), 12, 0.9) end -- viền lạnh sau lưng
for _, x in bao do print(x) end
-- dọn mẩu vụn sót ở chỗ dựng nháp trên cao
for _, p in KHO:GetChildren() do if p:IsA("BasePart") and p.Position.Y > 690 then p:Destroy() end end
