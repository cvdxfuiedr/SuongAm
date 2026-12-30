-- Sân bày quái trong place XemQuaiMap2: nền tro, vài cây cháy làm phông, cùng trời của Map 2 (phần troi). Chỉ để xem, không xuất.
local s = MOI("SanXem", "Model") s.Parent = KHO local r = Random.new(4) local function C(a, b, w1, c) local l = (b-a).Magnitude P(s, V(w1,w1,l), CFrame.lookAt((a+b)/2, b, V(1,0,0.2)), c, M.Wood) end
W.Terrain:Clear() W.Terrain:FillBlock(CF(0,-4,60), V(420,8,420), M.Ground) for i = 1, 60 do local x, z = r:NextNumber(-150,150), r:NextNumber(-60,200) W.Terrain:FillBall(V(x,-7.4,z), r:NextNumber(7.6,9), i%3 == 0 and M.LeafyGrass or M.Ground) end
W.Terrain:SetMaterialColor(M.Ground, C3(92,82,72)) W.Terrain:SetMaterialColor(M.Basalt, C3(72,66,62)) W.Terrain:SetMaterialColor(M.LeafyGrass, C3(82,82,60))
for i = 1, 46 do local x, z = r:NextNumber(-150,150), r:NextNumber(46,170) local h = r:NextNumber(14,30) local p = V(x,-1,z) local q = p+V(r:NextNumber(-2,2),h*0.55,r:NextNumber(-2,2)) C(p, q, h*0.1, C3(70,61,54)) for k = 1, 3 do local a = r:NextNumber(0,6.28) local e = q+V(math.cos(a)*h*0.24,h*r:NextNumber(0.1,0.25),math.sin(a)*h*0.24) C(q, e, h*0.05, C3(84,73,63)) C(e, e+V(math.cos(a)*h*0.05,h*0.24,0), h*0.028, C3(150,140,122)) end end
print("xong sân")
