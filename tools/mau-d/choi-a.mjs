// từ A.luau sinh ra choi-a.luau: cùng cảnh, thêm nhân vật chơi thử. Không sửa A.luau
import fs from 'node:fs'; const D = import.meta.dirname + '/', doc = f => fs.readFileSync(D + f, 'utf8').replace(/\r\n/g, '\n'); let s = doc('A.luau');
const R = (a, b, t = s) => { const n = t.split(a).length - 1; if (n !== 1) throw Error(n + ' ' + a); return t.replace(a, () => b); };
s = R('a:UnionAsync(t, Enum.CollisionFidelity.Box,', 'a:UnionAsync(t, (ma:find("^cay") or ma:find("^la") or ma:find("^bui") or ma:find("nguoi") or ma == "boss") and Enum.CollisionFidelity.Box or Enum.CollisionFidelity.PreciseConvexDecomposition,');
const i0 = s.indexOf('local function HIEPSI()'), i1 = s.indexOf('\nHIEPSI()\n', i0); let h = s.slice(i0, i1); const r = (a, b) => { h = R(a, b, h); };
r('local function HIEPSI()\n	local c, o0 = NHOM("HiepSi"), CF(3, YS, -62) * G(0, 180, 0)', 'do');
r('	GOP(c, "hiepsi", o0, function(m, g)\n', '	local m, g = Instance.new("Model"), CF(0, 700, 0) m.Parent = W local cu = 0\n	local function PHAN(t) local d = m:GetChildren() for i = cu + 1, #d do d[i]:SetAttribute("Phan", t) end cu = #d end\n	do\n');
r('-0.5 - s * 0.5), D(s * 1.7, 0.8, 0.1 - s * 0.7)', '-0.35), D(s * 1.7, 0.8, 0.1)'); r('0.55 - s * 0.7 - k * 0.75', '0.55 - k * 0.75');
r('		for i = 0, 17 do', '		PHAN("chan")\n		for i = 0, 17 do'); r('		local u = g * CF(0, 9, 0)', '		PHAN("hong")\n		local u = g * CF(0, 9, 0)');
r('G1, KM)\n		VO(m, u * CF(0, 4.1, 0)', 'G1, KM)\n		VO(m, u * CF(0, 4.1, 0)'); r('		for s = -1, 1, 2 do\n			for k = 2', '		PHAN("than")\n		for s = -1, 1, 2 do\n			for k = 2');
r('D(s * 3.35, 9.8, 0.6), D(s * 3.7, 7.3, -1.1)', 'D(s * 3.1, 9.9, 0.15), D(s * 3.35, 7.3, -0.3)');
r('		-- mũ nhọn', '		PHAN("tay")\n		-- mũ nhọn'); r('		-- áo choàng', '		PHAN("dau")\n		-- áo choàng');
r('		KIEM(m, CFrame.new(D(-3.7, 7.3, -1.2)) * g.Rotation * G(-14, 0, 158), 7.4, 1)', '		PHAN("than")\n		KIEM(m, CFrame.new(D(3.35, 7.2, -1.1)) * g.Rotation * G(-94, 0, 0), 7.4, 1) PHAN("kiem")');
r('KHIEN(m, CFrame.new(D(4.35, 7.8, -0.5)) * g.Rotation * G(0, -72, 0), 2.4, true)', 'KHIEN(m, CFrame.new(D(-4.35, 8.2, -0.2)) * g.Rotation * G(0, 80, 0), 2.4, true) PHAN("khien")');
r('	end, {ti = 5.2 / 17.4})\nend', `	end
	local ti = 5.2 / 17.4 local RSx = game:GetService("ReplicatedStorage") local cuK = RSx:FindFirstChild("GiapThu") if cuK then cuK:Destroy() end local kho = Instance.new("Folder") kho.Name = "GiapThu"
	local nh, hong = {}, 0 for _, p in m:GetDescendants() do if p:IsA("BasePart") then local q, f = p.Position - V(0, 700, 0), p:GetAttribute("Phan") local b = q.X > 0 and "Right" or "Left"
		local t = f == "chan" and (q.Y > 7.6 and "LowerTorso" or b .. (q.Y < 1 and "Foot" or q.Y < 5 and "LowerLeg" or "UpperLeg")) or f == "hong" and "LowerTorso" or f == "dau" and "Head" or f == "kiem" and "RightHand" or f == "khien" and "LeftLowerArm" or f == "tay" and b .. (q.Y > 10 and "UpperArm" or q.Y > 7.75 and "LowerArm" or "Hand") or "UpperTorso"
		local k = t .. "_" .. p.Material.Name nh[k] = nh[k] or {t, {}} table.insert(nh[k][2], p) end end
	for k, v in nh do for i = 1, #v[2], 60 do local l = {} for j = i, math.min(#v[2], i + 59) do table.insert(l, v[2][j]) end local a = table.remove(l, 1) local ra = {a}
		if #l > 0 then local ok, u = pcall(function() return a:UnionAsync(l, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic) end) if ok and u then u.UsePartColor = false u.Material = a.Material ra = {u} else hong += 1 table.insert(l, a) ra = l end end
		for _, u in ra do u = u:Clone() u.Name = k local f = CF(0, -700, 0) * u.CFrame u.Size *= ti u:SetAttribute("Khop", v[1]) u:SetAttribute("Cho", CF(f.Position * ti) * f.Rotation) u.Anchored = true u.Parent = kho end end end
	m:Destroy() kho.Parent = RSx print("giáp", #kho:GetChildren(), "hỏng", hong)
	for _, x in {{"ChuThu", "Script", game:GetService("ServerScriptService"), NGUON_CHU}, {"KhachThu", "LocalScript", game:GetService("StarterPlayer").StarterPlayerScripts, NGUON_KHACH}} do local c = x[3]:FindFirstChild(x[1]) if c then c:Destroy() end local i = Instance.new(x[2]) i.Name, i.Source, i.Parent = x[1], x[4], x[3] end
	game:GetService("Players").CharacterAutoLoads = false local sp = game:GetService("StarterPlayer") sp.EnableMouseLockOption = false pcall(function() sp.GameSettingsAvatar = Enum.GameAvatarType.R15 end)
	local d = P(nil, V(6, 1, 6), CF(0, 1, -96) * G(0, 180, 0), DA, M.Slate, {lop = "SpawnLocation", trong = 1, va = false, bong = false}) d.Duration = 0
end`);
s = s.slice(0, i0) + h + s.slice(i1 + '\nHIEPSI()'.length);
let kh = doc('may-khach.luau'); kh = R('	{ "Cổng lớn", V(0, 12, 46), V(0, 14, 100) }, { "Trong sảnh", V(0, 11, 74), V(0, 12, 110) },\n', '	{ "Trước cổng", V(0, 5, 26), V(0, 14, 60) }, { "Trên thềm cửa", V(0, 12, 55), V(0, 12, 70) },\n', kh);
s = `local NGUON_CHU, NGUON_KHACH = [==[${doc('may-chu.luau')}]==], [==[${kh}]==]\n` + s; fs.writeFileSync(D + 'choi-a.luau', s);
