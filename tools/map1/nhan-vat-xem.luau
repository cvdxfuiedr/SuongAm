-- Bày bốn nhân vật ra để chụp: trước (y 0), sau (y 40), nghiêng (y 80), cạnh người mẫu xám và vũ khí thật. Chạy sau nhan-vat.luau, không xuất ra game
local W0 = workspace for _, n in {"Bay","Truoc","San","Nen"} do local c = W0:FindFirstChild(n) if c then if n == "Truoc" then c.Parent = game:GetService("ServerStorage") else c:Destroy() end end end
for _, n in {"VK","VKM"} do local c = W0:FindFirstChild(n) if c then c.Parent = game:GetService("ServerStorage") end end
local SS, bay = game:GetService("ServerStorage"), Instance.new("Folder") bay.Name = "Bay"
local VK = {TienPhong="ChuyDai", ThoSan="GuomDai", ThoKhacAn="GiaoDai", KichSi="GuomDai"}
for h, goc in {0, 180, 48, 62} do local y = (h-1)*40 P(bay, V(44,0.4,14), CF(0,y-0.2,0), C3(74,72,70), M.Slate) P(bay, V(90,40,0.5), CF(0,y+10,16), C3(150,146,140), M.SmoothPlastic, {bong=false})
	for i, t in {"TienPhong","ThoSan","ThoKhacAn","KichSi"} do local x = (2.5-i)*7 local g = W0.KhungNhanVat[t]:Clone() local vk = (SS.VK:FindFirstChild(VK[t], true) or SS.VKM:FindFirstChild(VK[t], true)):Clone()
		for _, m in g:GetChildren() do local nm = SS.Truoc[t][m.Name].NguoiMau P(m, nm.Size, m.Khop.CFrame, C3(200,165,140), M.SmoothPlastic).Name = "NguoiMau" if m.Name == "Head" then m.NguoiMau.Shape = Enum.PartType.Cylinder m.NguoiMau.CFrame *= G(0,0,90) end end
		local cam = vk:FindFirstChild("Cam", true) local dich = CF((i-2.5)*7+1.5,2.34,0)*G(-78,0,0) local z = vk:GetDescendants() local c0 = cam.CFrame for _, p in z do if p:IsA("BasePart") then p.CFrame = dich*c0:ToObjectSpace(p.CFrame) end end vk.Parent = g
		if h == 4 then -- dáng chạy: xem đồ có đâm vào nhau không
			local function xoay(ds, tam, X) local F = CF((i-2.5)*7,0,0)*CF(tam) local M0 = F*X*F:Inverse() for _, n in ds do for _, p in (n == "VK" and vk or g[n]):GetDescendants() do if p:IsA("BasePart") then p.CFrame = M0*p.CFrame end end end end
			for s, k in {Left=-1, Right=1} do xoay({s.."LowerArm",s.."Hand",k > 0 and "VK" or nil}, V(k*1.5,3.54,0), G(50,0,0)) xoay({s.."UpperArm",s.."LowerArm",s.."Hand",k > 0 and "VK" or nil}, V(k*1.5,4.5,0), G(k*40,0,0))
				xoay({s.."LowerLeg",s.."Foot"}, V(k*0.5,1.49,0), G(k > 0 and -55 or -15,0,0)) xoay({s.."UpperLeg",s.."LowerLeg",s.."Foot"}, V(k*0.5,2.71,0), G(k > 0 and -25 or 45,0,0)) end end
		local X = CF(x,y,0)*G(0,goc,0) for _, p in g:GetDescendants() do if p:IsA("BasePart") then p.Anchored = true p.CFrame = X*CF((i-2.5)*7,0,0):ToObjectSpace(p.CFrame) end end g.Parent = bay end
	for i = -1, 1 do local d = P(bay, V(0.2,0.2,0.2), CF(i*13+4,y+11,-13), S.toi, M.Slate, {trong=1,bong=false}) DEN(d, C3(255,240,220), 30, 1.5, i == 0) end end
bay.Parent = W0 W0.KhungNhanVat.Parent = SS W0.CurrentCamera.FieldOfView = 20 L.Brightness = 1.2 L.Ambient, L.OutdoorAmbient = C3(104,106,114), C3(104,106,114) L.ClockTime = 12 L.GlobalShadows = true
