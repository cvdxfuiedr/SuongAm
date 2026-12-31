-- Sân bày quái trong place XemQuaiMap3: đất đầm, vũng nước nông, cọc gỗ, cột buồm gãy, sậy làm phông; cùng trời của Map 3 (phần troi). Chỉ để xem, không xuất.
local s = MOI("SanXem", "Model") s.Parent = KHO local r = Random.new(9) local function C(a, b, w, c) local l = (b-a).Magnitude P(s, V(w,w,l), CFrame.lookAt((a+b)/2, b, V(1,0,0.2)), c, M.Wood, true) end
W.Terrain:Clear() W.Terrain:FillBlock(CF(0,-4,60), V(420,8,420), M.Mud) for i = 1, 60 do local x, z = r:NextNumber(-150,150), r:NextNumber(-60,200) W.Terrain:FillBall(V(x,-7.4,z), r:NextNumber(7.6,9), i%3 == 0 and M.LeafyGrass or M.Ground) end
W.Terrain:SetMaterialColor(M.Ground, C3(92,84,66)) W.Terrain:SetMaterialColor(M.Mud, C3(84,82,68)) W.Terrain:SetMaterialColor(M.LeafyGrass, C3(68,76,50))
local n = P(s, V(420,0.2,150), CF(0,0.35,118), C3(74,98,92), M.SmoothPlastic, true) n.Transparency, n.Reflectance = 0.25, 0.12
for i = 1, 34 do local x, z = r:NextNumber(-150,150), r:NextNumber(48,165) local h = r:NextNumber(5,16) C(V(x,-1,z), V(x+r:NextNumber(-1.5,1.5),h,z), 1.3, C3(74,64,52)) if i%5 == 0 then C(V(x,-1,z), V(x+4,h+20,z), 1.6, C3(96,82,64)) C(V(x-7,h+9,z), V(x+12,h+13,z), 0.8, C3(96,82,64)) end end
for i = 1, 90 do local x, z = r:NextNumber(-140,140), r:NextNumber(40,120) C(V(x,-1,z), V(x+r:NextNumber(-1,1),r:NextNumber(4,8),z), 0.25, C3(136,124,84)) end print("xong sân")
