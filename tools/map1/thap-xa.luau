-- Bóng xa của tháp chuông gãy đôi trên nền cao: khối rất thô, một tông đá, không bóng, không chặn. Bản chi tiết sẽ phủ ra ngoài.
local g = MOI("ThapXa")
local O = {bong=false,va=false}
for _, k in {"tuong","nga","sang","chan"} do S[k] = DO(S[k],0.72) end -- sương làm nhạt đi nhiều nên pha đậm sẵn
local cx, cz = 0, -32
local function K(sx, sy, sz, x, y, z, r, c) return P(g, V(sx,sy,sz), CF(cx+x,y,cz+z)*(r or CF()), c or S.tuong, LM, O) end
-- thân tháp: đế, tầng dưới liền khối, từ cao 120 nứt làm hai nửa có khe trời ở giữa
K(92,34,92,0,56,0,nil,S.chan) K(78,48,78,0,96,0) K(86,5,86,0,120,0,nil,S.sang) K(88,4,88,0,73,0,nil,S.sang)
for sx = -1, 1, 2 do for sz = -1, 1, 2 do K(15,sx < 0 and 178 or 142,15,sx*38,sx < 0 and 128 or 110,sz*38,nil,S.nga) HA.NON(g, CF(cx+sx*38,sx < 0 and 217 or 181,cz+sz*38), 15, 15, 0, 0, 34, MAU(S.nga,LM), LM, O) end end
K(34,80,76,-21,159,0,G(0,0,1.2)) K(33,66,76,22,151,0,G(0,0,-3)) K(38,5,82,-22,198,0,G(0,0,1.2),S.sang) K(14,14,70,6,124,0)
local function CUAXA(x, y, w, h, z) P(g, V(w,h,2), CF(cx+x,y+h/2,cz+z), S.toi, M.Slate, O) P(g, V(w*0.7071,w*0.7071,2), CF(cx+x,y+h,cz+z)*G(0,0,45), S.toi, M.Slate, O) end
for _, z in {-39,39} do CUAXA(-18,128,11,46,z) CUAXA(20,128,11,34,z) CUAXA(-17,80,12,24,z) CUAXA(17,80,12,24,z) end
-- nửa tây còn vươn tới đỉnh; nửa đông gãy xiên quanh cao 240
K(30,92,60,-22,244,0) CUAXA(-22,214,10,50,30.4) CUAXA(-22,214,10,50,-30.4) K(34,4,64,-22,290,0,nil,S.sang) K(22,34,44,-23,308,0) for s = -1, 1, 2 do K(8,96,8,-36,246,s*28,nil,S.nga) HA.NON(g, CF(cx-36,294,cz+s*28), 8, 8, 0, 0, 40, MAU(S.nga,LM), LM, O) end
P(g, V(44,26,22), CF(cx-23,338,cz)*G(0,90,0), S.tuong, LM, {lop="WedgePart",bong=false,va=false}) K(15,60,15,-27,350,0) HA.NON(g, CF(cx-27,380,cz), 17, 17, 0, 0, 41, MAU(S.dong,M.Concrete), M.Concrete, O)
P(g, V(74,44,32), CF(cx+23,205,cz)*G(0,0,-3)*G(0,90,0), S.tuong, LM, {lop="WedgePart",bong=false,va=false}) K(12,56,16,31,212,26) P(g, V(14,18,12), CF(cx+31,249,cz+26)*G(0,90,0), S.tuong, LM, {lop="WedgePart",bong=false,va=false})
-- gian thờ phía bắc và nửa trên đổ vắt sang tây
K(66,60,110,0,69,-92) for s = -1, 1, 2 do P(g, V(110,34,33), CF(cx+s*16.5,116,cz-92)*G(0,s*-90,0), S.dong, M.Concrete, {lop="WedgePart",bong=false,va=false}) end
XONG(g, 3000) g.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
for _, p in g:GetDescendants() do if p:IsA("BasePart") then p.CastShadow = false p.CanCollide = false p.CanTouch = false p.CanQuery = false end end
