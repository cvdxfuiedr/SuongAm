// từ C.luau sinh ra choi.luau: cùng cảnh, thêm nhân vật chơi thử và va chạm đúng hình. Không sửa C.luau
import fs from 'node:fs'; const D = import.meta.dirname + '/', doc = f => fs.readFileSync(D + f, 'utf8').replace(/\r\n/g, '\n'); let s = doc('C.luau');
const R = (a, b) => { const n = s.split(a).length - 1; if (n !== 1) throw Error(n + ' ' + a); s = s.replace(a, () => b); };
R('a:UnionAsync(n, Enum.CollisionFidelity.Hull,', 'a:UnionAsync(n, (m.Name == "ThapCao" or m.Name == "ThapVo" or m.Name == "Cong" or m.Name == "Long" or m.Name == "Nha" or m.Name == "TuongGay" or m.Name == "Nen") and Enum.CollisionFidelity.PreciseConvexDecomposition or m.Name == "Cay" and Enum.CollisionFidelity.Default or Enum.CollisionFidelity.Hull,');
for (const [c, t] of [['	-- chân\n', 'chan'], ['	-- váy dưới giáp và vạt trước\n', 'hong'], ['	-- thân\n', 'than'], ['	-- cổ, vai, tay\n', 'tay'], ['	-- mũ\n', 'dau'], ['	-- áo choàng rách\n', 'than']]) R(c, `	do local dau = #g:GetChildren() for i = (NHAN or 0) + 1, dau do g:GetChildren()[i]:SetAttribute("Phan", PHAN) end NHAN, PHAN = dau, "${t}" end\n`);
R('	return g, E, n, t, k\nend', '	do local ds = g:GetChildren() for i = (NHAN or 0) + 1, #ds do ds[i]:SetAttribute("Phan", PHAN) end NHAN, PHAN = nil, nil end\n	return g, E, n, t, k\nend');
R('{"hiệp sĩ",HIEPSI},', '');
R('local t1 = os.clock()\n', `do
	local s = 0.325
	local g, E, n = GIAP(CF(), s, {ten="NguoiChoi", c=8, nep=0.6, khan=C3(64,48,42), kl=C3(128,126,120), kl2=C3(88,87,86), vg=C3(104,88,58), vai=C3(80,56,47), vai2=C3(74,62,54), truoc=0, vaito=-1, cui=0, lech=0,
		ku={[1]={3,9.3,0.1},[-1]={-3,9.3,0.1}}, tay={[1]={3.2,7,-0.3},[-1]={-3.2,7,-0.3}}, ao={7,12,10.4,1.5,1.6}})
	local cu = #g:GetChildren() local a, b = E(3.2,6.3,-0.5), E(3.2,5.6,-9) n(a, b, {0.85,0.2}, C3(150,150,146)) n(a, a:Lerp(b,0.8), {0.25,0.3}, S.thep) n(E(3.2,6.35,1.2), a, 0.4, S.da, M.Leather) n(E(2.1,6.3,-0.7), E(4.3,6.3,-0.7), 0.4, S.thep2)
	for i, p in g:GetChildren() do if i > cu then p:SetAttribute("Phan","kiem") end end
	local RSx = game:GetService("ReplicatedStorage") local cuK = RSx:FindFirstChild("GiapThu") if cuK then cuK:Destroy() end local kho = Instance.new("Folder") kho.Name = "GiapThu"
	local nh = {} for _, p in g:GetChildren() do if p:IsA("BasePart") then local q, f = p.Position/s, p:GetAttribute("Phan") local b = q.X > 0 and "Right" or "Left"
		local t = f == "chan" and b..(q.Y < 0.95 and "Foot" or q.Y < 4.7 and "LowerLeg" or "UpperLeg") or f == "hong" and "LowerTorso" or f == "dau" and "Head" or f == "kiem" and "RightHand" or f == "tay" and (math.abs(q.X) < 1.2 and "UpperTorso" or b..(q.Y > 9.6 and "UpperArm" or q.Y > 7.3 and "LowerArm" or "Hand")) or "UpperTorso"
		local k = t.."_"..p.Material.Name nh[k] = nh[k] or {t, {}} table.insert(nh[k][2], p) end end
	local hong = 0 for k, v in nh do for i = 1, #v[2], 60 do local l = {} for j = i, math.min(#v[2], i+59) do table.insert(l, v[2][j]) end local a = table.remove(l, 1) local m = a.Material
		local ra = {} if #l > 0 then local ok, u = pcall(function() return a:UnionAsync(l, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic) end) if ok and u then u.UsePartColor = false u.Material = m ra = {u} else hong += 1 table.insert(l, a) ra = l end else ra = {a} end
		for _, u in ra do u = u:Clone() u.Name = k u:SetAttribute("Khop", v[1]) u:SetAttribute("Cho", u.CFrame) u.Anchored = true u.Parent = kho end end end
	g:Destroy() kho.Parent = RSx print("giáp", #kho:GetChildren(), "hỏng", hong)
	W:SetAttribute("GiapSo", #kho:GetChildren())
	for _, x in {{"ChuThu", "Script", game:GetService("ServerScriptService"), NGUON_CHU}, {"KhachThu", "LocalScript", game:GetService("StarterPlayer").StarterPlayerScripts, NGUON_KHACH}} do local c = x[3]:FindFirstChild(x[1]) if c then c:Destroy() end local i = Instance.new(x[2]) i.Name, i.Source, i.Parent = x[1], x[4], x[3] end
	game:GetService("Players").CharacterAutoLoads = false local sp = game:GetService("StarterPlayer") sp.CharacterWalkSpeed = 28 sp.EnableMouseLockOption = false pcall(function() sp.GameSettingsAvatar = Enum.GameAvatarType.R15 end)
	local d = P(nil, V(6,1,6), CF(0,1,-96)*G(0,180,0), S.nga, M.Slate, {lop="SpawnLocation",trong=1,va=false,bong=false}) d.Duration = 0
end
local t1 = os.clock()
`);
s = `local NHAN, PHAN\nlocal NGUON_CHU, NGUON_KHACH = [==[${doc('may-chu.luau')}]==], [==[${doc('may-khach.luau')}]==]\n` + s; fs.writeFileSync(D + 'choi.luau', s);
