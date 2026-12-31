-- Làm nhẹ khi nhìn xa: LocalScript XaGan trong StarterPlayerScripts, cùng cách với Map 1 (phần đồ lặt vặt gom ô)
-- Đồ nhỏ ở xa thì ẩn, đèn và khói ở xa thì tắt. Máy cảm ứng cắt gần hơn và bớt bóng đổ. Khối chặn người không bị đụng tới Đèn của trại, lò rèn, thuyền tang cũng tắt khi xa
-- So sánh: workspace:SetAttribute("XaGan", false). Thử bản điện thoại trên máy tính: SetAttribute("XaGanNhe", true) trước khi vào chơi
local NGUON = [==[
local W, UIS = workspace, game:GetService("UserInputService") local NHE = W:GetAttribute("XaGanNhe") if NHE == nil then NHE = UIS.TouchEnabled and not UIS.MouseEnabled or UIS.PreferredInput == Enum.PreferredInput.Touch end
local TAMNHO, TAMVUA, TAMBONG, TAMDEN = NHE and 140 or 230, NHE and 200 or 330, 115, NHE and 130 or 260 -- đồ dưới 8 stud | dưới 14 | bóng đổ của đồ dưới 45 (chỉ máy nhẹ) | đèn, khói
local KHO, O, CUA = W:WaitForChild("Map3"), {}, {}
local function OO(p) local x, z = p.X // 80, p.Z // 80 local k = x * 1000 + z local o = O[k] if not o then o = {x = x * 80 + 40, z = z * 80 + 40, ds = {}, den = {}} O[k] = o end return o end
local function AP(o, p, d) if d.co < 14 then p.Transparency = if (d.co < 8 and o.xa1) or o.xa2 then 1 else d.trong end if NHE and d.bong then p.CastShadow = not o.xa3 end end
local function THEM(p) if CUA[p] then return end
	if p:IsA("Light") or p:IsA("ParticleEmitter") then local c = p.Parent if not c or not c:IsA("BasePart") then return end local o = OO(c.Position) o.den[p], CUA[p] = true, o if o.xa4 then p.Enabled = false end return end
	if not p:IsA("BasePart") or p.Transparency >= 1 then return end local co = p.Size.Magnitude if co >= (NHE and 45 or 14) then return end
	local o = OO(p.Position) local d = {co = co, trong = p.Transparency, bong = p.CastShadow} o.ds[p], CUA[p] = d, o if o.xa1 or o.xa2 or o.xa3 then AP(o, p, d) end end
local function BOT(p) local o = CUA[p] if not o then return end CUA[p] = nil if o.den[p] then o.den[p] = nil p.Enabled = true return end local d = o.ds[p] o.ds[p] = nil if d then p.Transparency, p.CastShadow = d.trong, d.bong end end
KHO.DescendantAdded:Connect(THEM) KHO.DescendantRemoving:Connect(BOT) for i, p in KHO:GetDescendants() do THEM(p) end
local function QUA(cu, x, tam) return x > tam + (if cu then -15 else 15) end
while true do local c, n = W.CurrentCamera.CFrame.Position, 0 local tat = W:GetAttribute("XaGan") == false
	for _, o in O do local x = if tat then 0 else Vector2.new(c.X - o.x, c.Z - o.z).Magnitude local a1, a2, a3, a4 = QUA(o.xa1, x, TAMNHO), QUA(o.xa2, x, TAMVUA), NHE and QUA(o.xa3, x, TAMBONG), QUA(o.xa4, x, TAMDEN)
		if a4 ~= (o.xa4 or false) then o.xa4 = a4 for p in o.den do p.Enabled = not a4 end end
		if a1 ~= (o.xa1 or false) or a2 ~= (o.xa2 or false) or a3 ~= (o.xa3 or false) then o.xa1, o.xa2, o.xa3 = a1, a2, a3 for p, d in o.ds do AP(o, p, d) end n += 1 if n >= 8 then n = 0 task.wait() end end end
	task.wait(0.2) end
]==]
local sp = game:GetService("StarterPlayer").StarterPlayerScripts local cu = sp:FindFirstChild("XaGan") if cu then cu:Destroy() end
local s = Instance.new("LocalScript") s.Name, s.Source, s.Parent = "XaGan", NGUON, sp print("xa gần xong", #NGUON)
