-- mặt nước: bốn tấm phẳng, mặt trên đúng mực cao. Code nước chỉ đổi độ cao cả bốn cùng lúc (docs/map3-mat-bang.md, mục Quy ước)
local CS = game:GetService("CollectionService")
local m = MOI("Nuoc", "Model") m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
local i = 0 for _, x in {-900, 900} do for _, z in {-900, 900} do i += 1 local p = P(m, V(1800, 1, 1800), CF(x, NUOC.cao - 0.5, z), C3(46, 78, 78), M.SmoothPlastic, true) p.Name, p.Transparency, p.Reflectance, p.CastShadow = "MatNuoc" .. i, 0.25, 0.08, false CS:AddTag(p, "Map3_MatNuoc") end end
m.Parent = KHO print("mặt nước", i, "tấm, mực", NUOC.cao)
