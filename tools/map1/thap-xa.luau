-- Bóng xa của tháp chuông gãy: vỏ mỏng, một tông đá, không bóng, không chặn, luôn có trong máy (Persistent).
-- Mọi tấm nằm CHÌM giữa bề dày vách của thap.luau và chừa đúng lỗ cửa sổ, nên tới gần thì bản chi tiết phủ kín, trong lòng tháp vẫn rỗng
local g = MOI("ThapXa")
local O = {bong=false,va=false}
for _, k in {"tuong","nga","sang","chan","dong"} do S[k] = DO(S[k],0.72) end -- sương làm nhạt đi nhiều nên pha đậm sẵn
local C0 = CF(0,0,-32) local function K(x1, x2, y1, y2, F, c, day) return P(g, V(x2-x1,y2-y1,day or 2), F*CF((x1+x2)/2,(y1+y2)/2,0), c or S.tuong, LM, O) end
-- một mảng vách rộng x1..x2, cao y1..y2, trừ các lỗ {tim, nửa rộng, đáy, đỉnh}, lỗ xếp từ trái qua phải
local function MANG(F, x1, x2, y1, y2, lo) local x = x1 for _, l in lo do K(x,l[1]-l[2],y1,y2,F) if l[3] > y1 then K(l[1]-l[2],l[1]+l[2],y1,l[3],F) end if l[4] < y2 then K(l[1]-l[2],l[1]+l[2],l[4],y2,F) end x = l[1]+l[2] end K(x,x2,y1,y2,F) end
for f = 0, 3 do local F = C0*G(0,90*f,0)*CF(0,0,-36.6) local nb = f%2 == 0
	MANG(F, -37, 37, 42, 76, nb and {{0,18,42,75}} or {{-17,7.4,50,71},{17,7.4,50,71}})
	MANG(F, -37, 37, 78, 120, {{-17,7,83,112},{17,7,83,112}})
	if nb then local hd = f == 2 and 1 or -1 -- khe nứt: mép đông rộng hơn mép tây
		local w, d = hd == 1 and 12 or 5, hd == 1 and 5 or 12 K(-37,-28.6,121,198,F) K(28.6,37,121,198,F) for s = -1, 1, 2 do local a, b = s < 0 and -28.6 or 17.4, s < 0 and -17.4 or 28.6 K(a,b,121,130.4,F) K(a,b,179,198,F) end K(-17.4,-w,121,198,F) K(d,17.4,121,198,F) K(-w,d,121,149,F)
	else MANG(F, -37, 37, 121, 198, {{-17,6.6,130.4,182},{17,6.6,130.4,182}}) end
	for s = -1, 1, 2 do P(g, V(5.4,155,1.4), C0*G(0,90*f,0)*CF(s*36.8,120,-39.6), S.nga, LM, O) end end
for _, y in {{77,81},{120.6,80},{198.2,80}} do for f = 0, 3 do if not (y[1] > 190 and f%2 == 0) then P(g, V(y[2],0.8,3), C0*G(0,90*f,0)*CF(0,y[1],-38.8), S.sang, LM, O) end end end
-- nửa tây vươn tới đỉnh
local T = C0*G(0,90,0)*CF(0,0,-36.8) MANG(T, -37, 37, 199, 287, {{-17,7.2,209,268},{17,7.2,209,268}})
for _, z in {-36.6,36.6} do local F = C0*CF(0,0,z) K(-37,-33.6,199,286,F) K(-22.4,-20,199,276,F) K(-33.6,-22.4,199,212,F) K(-33.6,-22.4,265,286,F) K(-20,-14.4,199,255,F) K(-14.4,-11.4,199,236,F) end
P(g, V(17,34,30), C0*CF(-28,308,0), S.tuong, LM, O) P(g, V(12,1.4,72), C0*CF(-35,287.4,0), S.sang, LM, O) HA.NON(g, C0*CF(-28,326,0)*G(0,0,0), 15.4, 15.4, 0, 0, 56, MAU(S.dong,M.Concrete), M.Concrete, O) HA.NON(g, C0*CF(-37,304,37), 4.6, 4.6, 0, 0, 23, MAU(S.nga,LM), LM, O) HA.NON(g, C0*CF(-37,304,-37), 4.6, 4.6, 0, 0, 23, MAU(S.nga,LM), LM, O)
P(g, V(1.4,20,30), C0*CF(-28,334,0)*G(0,0,0), S.tuong, LM, O)
-- nửa đông gãy
K(11,37,199,205.6,C0*CF(0,0,36.6)) K(13,37,199,205.6,C0*CF(0,0,-36.6)) K(-36,36,199,205.6,C0*CF(36.6,0,0)*G(0,90,0)) K(33,38,205,226,C0*CF(0,0,36.6)) P(g, V(5,57,5), C0*CF(36.8,227.5,36.8), S.nga, LM, O) P(g, V(5,42,5), C0*CF(36.8,220,-36.8), S.nga, LM, O)
-- gian thờ bắc
for s = -1, 1, 2 do for i = 0, 5 do local vo = (i == 3 and s == 1) or (i == 4 and s == -1) or (i == 2 and s == 1) MANG(CF(s*33,0,-71-18*(i+0.5))*G(0,90,0), -9, 9, 41, vo and 80 or 96, {{0,6.4,48.4,vo and 76 or 86}}) end
	local l, goc = math.sqrt(37*37+32*32), math.deg(math.atan2(32,37)) P(g, V(l-3,0.4,30), CF(0,129.6,0)*G(0,0,-s*goc)*CF(s*(l/2-0.6),0.3,-87), S.dong, M.Concrete, O)
	P(g, V(8,s < 0 and 64 or 47,8), CF(s*33,41+(s < 0 and 32 or 23.5),-179), S.tuong, LM, O) end
HA.NON(g, CF(-33,107.6,-179), 7.6, 7.6, 0, 0, 30, MAU(S.dong,M.Concrete), M.Concrete, O)
MANG(CF(0,0,-179), -31, 31, 41, 84, {{0,14,41,73}}) for s = -1, 1, 2 do K(s < 0 and -29 or 13,s < 0 and -13 or 29,84,s < 0 and 90 or 86,CF(0,0,-179)) end
XONG(g, 3000) g.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
for _, p in g:GetDescendants() do if p:IsA("BasePart") then p.CastShadow = false p.CanCollide = false p.CanTouch = false p.CanQuery = false end end
