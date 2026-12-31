-- 8 cặp Cổng Gương khối thô và luật qua cổng. Trước mỗi cổng chừa vòng trống bán kính 25, cạnh cổng có bệ đặt một rương
-- Luật: giữ nút 1 giây thì cổng mở 10 giây cho cả đội; ai bước vào gương thì ĐỢI CÓ ĐẤT ở đầu bên kia rồi mới sang; quá 8 giây thì hủy, không tính chờ; sang xong chờ 20 giây
local CS = game:GetService("CollectionService") local m = MOI("CongGuong", "Model") m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
local DAV, KHUNG, GUONG = C3(120, 112, 102), C3(58, 70, 100), C3(176, 214, 236)
for i, c in BC.cong do local that = c.ben == "that" local y = H(c.x, c.z) local g = Instance.new("Model") g.Name = "Cong" .. i
	local cf = CFrame.lookAt(V(c.x, y, c.z), V(c.x + c.fx, y, c.z + c.fz)) -- mặt trước là -Z
	if that then -- khung đá vỡ: một cột cụt, xà rơi nghiêng
		P(g, V(5, 26, 5), cf * CF(-10, 11, 0), DAV, M.Slate) P(g, V(5, 16, 5), cf * CF(10, 6, 0), DAV, M.Slate) P(g, V(5, 5, 5), cf * CF(14.5, 1.5, 3) * CFrame.Angles(0.3, 0.5, 0.2), DAV, M.Slate) P(g, V(26, 4, 5), cf * CF(-1, 21, 0) * CFrame.Angles(0, 0, 0.32), DAV, M.Slate)
	else -- khung còn nguyên: hai cột cao, mũi nhọn
		for s = -1, 1, 2 do P(g, V(5, 30, 5), cf * CF(s * 10, 13, 0), KHUNG, M.Slate) P(g, V(3, 10, 3), cf * CF(s * 10, 33, 0), KHUNG, M.Slate) P(g, V(14, 3, 4), cf * CF(s * 5.2, 32, 0) * CFrame.Angles(0, 0, -s * 0.75), KHUNG, M.Slate) end P(g, V(20, 3, 5), cf * CF(0, 26.5, 0), KHUNG, M.Slate) end
	P(g, V(16, 2, 7), cf * CF(0, -0.8, 0), if that then DAV else KHUNG, M.Slate)
	local k = P(g, V(15, if that then 15 else 25, 1), cf * CF(0, if that then 7.5 else 12.5, 0), GUONG, M.Glass) k.Name, k.Transparency, k.Reflectance = "Guong", 0.25, 0.2
	k:SetAttribute("Ten", c.ten) k:SetAttribute("Ben", c.ben) CS:AddTag(k, "Map4_CongGuong") g.PrimaryPart = k
	-- chỗ người sang đứng, chỗ rương
	local e = P(g, V(1, 1, 1), cf * CF(0, 0.5, -13), GUONG, M.Slate, true) e.Name, e.Transparency = "ChoRa", 1
	local r = P(g, V(7, 0.6, 7), cf * CF(19, 0.1, -4), if that then DAV else KHUNG, M.Slate) r.Name = "ChoRuong" CS:AddTag(r, "Map4_ChoRuong")
	local pr = Instance.new("ProximityPrompt") pr.ActionText, pr.ObjectText, pr.HoldDuration, pr.MaxActivationDistance, pr.RequiresLineOfSight = "Mở gương", c.ten, 1, 12, false local at = Instance.new("Attachment") at.Position = V(0, -k.Size.Y / 2 + 4, -1) at.Parent = k pr.Parent = at
	g.Parent = m end
m.Parent = KHO
local MAYCHU = [==[
-- Cổng Gương, máy chủ. Thuộc tính của script (chỉ để thử): BoDoi = true thì bỏ bước đợi đất
local RS, PL, CS = game:GetService("ReplicatedStorage"), game:GetService("Players"), game:GetService("CollectionService")
local MO, CHO, HET = 10, 20, 8 -- cổng mở bao lâu, mỗi người chờ bao lâu, đợi đất tối đa
local hoi = Instance.new("RemoteFunction") hoi.Name = "CongGuongHoi" hoi.Parent = RS local bao = Instance.new("RemoteEvent") bao.Name = "CongGuongBao" bao.Parent = RS
local doi, mo, cho, dang = {}, {}, {}, {}
for _, k in CS:GetTagged("Map4_CongGuong") do for _, q in CS:GetTagged("Map4_CongGuong") do if q ~= k and q:GetAttribute("Ten") == k:GetAttribute("Ten") then doi[k] = q end end end
local function than(p) local c = p.Character local h = c and c:FindFirstChildOfClass("Humanoid") return if h and h.Health > 0 then c else nil end
-- giữ thêm một tâm tải ở đầu bên kia. Không dùng RequestStreamAroundAsync: đo thấy gọi một lần có khi đất không bao giờ tới (5 trên 8 lần)
local giu = {}
local function GIU(p, e, n) local g = giu[p] if not g and n < 0 then return end if not g then g = {} giu[p] = g end local c = (g[e] or 0) + n if g[e] == nil and n > 0 then p:AddReplicationFocus(e) end if c <= 0 then g[e] = nil if p.Parent then p:RemoveReplicationFocus(e) end else g[e] = c end end
-- trả về: sang được không, đợi bao lâu, vì sao
local function qua(p, k)
	local e = doi[k].Parent.ChoRa local ra = e.CFrame local dich = ra * CFrame.new(0, 3.2, 0) local t0 = os.clock()
	if not script:GetAttribute("BoDoi") then
		local xong, co = false, false GIU(p, e, 1)
		task.spawn(function() local ok, r = pcall(hoi.InvokeClient, hoi, p, ra.Position, HET) co = ok and r == true xong = true end)
		while not xong and os.clock() - t0 < HET + 0.5 do task.wait() end
		task.delay(3, GIU, p, e, -1) -- sang rồi thì tâm chính là người, giữ thêm 3 giây cho chắc
		if not co then return false, os.clock() - t0, "quá giờ" end
	end
	local c = than(p) if not c then return false, os.clock() - t0, "đã ngã" end
	c:PivotTo(dich) return true, os.clock() - t0, ""
end
local function buoc(p, k) if dang[p] or (cho[p] or 0) > os.clock() then return end dang[p] = true
	local ok = qua(p, k) if ok then cho[p] = os.clock() + CHO else bao:FireClient(p, "Gương chưa mở được") cho[p] = os.clock() + 1 end dang[p] = nil end
for k, q in doi do local pr = k:FindFirstChildWhichIsA("ProximityPrompt", true) pr.Triggered:Connect(function() if mo[k] and mo[k] > os.clock() then return end mo[k] = os.clock() + MO k.CanCollide = false k.Transparency = 0.6
	for _, p in PL:GetPlayers() do local c = than(p) if c and (c:GetPivot().Position - k.Position).Magnitude < 60 then GIU(p, q.Parent.ChoRa, 1) task.delay(MO + 2, GIU, p, q.Parent.ChoRa, -1) end end -- tải sẵn cho người đứng gần
	task.delay(MO, function() k.CanCollide = true k.Transparency = 0.25 end) end) end
PL.PlayerRemoving:Connect(function(p) cho[p], dang[p], giu[p] = nil, nil, nil end)
local thu = Instance.new("BindableFunction") thu.Name = "Thu" thu.OnInvoke = qua thu.Parent = script -- cửa cho bài thử
while true do task.wait(0.1) for k, t in mo do if t < os.clock() then mo[k] = nil continue end
	for _, p in PL:GetPlayers() do local c = than(p) if c then local v = k.CFrame:PointToObjectSpace(c:GetPivot().Position) if math.abs(v.X) < k.Size.X / 2 and math.abs(v.Z) < 3.5 and math.abs(v.Y) < k.Size.Y / 2 + 2 then task.spawn(buoc, p, k) end end end end end
]==]
local MAYKHACH = [==[
-- Cổng Gương, máy người chơi: trả lời "đầu bên kia đã có đất thật chưa". Dò năm chỗ quanh nơi sẽ đứng
local RS = game:GetService("ReplicatedStorage") local hoi, bao = RS:WaitForChild("CongGuongHoi"), RS:WaitForChild("CongGuongBao")
local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Include rp.FilterDescendantsInstances = {workspace.Terrain} rp.IgnoreWater = true
local function coDat(v) for _, d in {Vector3.zero, Vector3.new(5, 0, 0), Vector3.new(-5, 0, 0), Vector3.new(0, 0, 5), Vector3.new(0, 0, -5)} do if not workspace:Raycast(v + d + Vector3.new(0, 8, 0), Vector3.new(0, -16, 0), rp) then return false end end return true end
hoi.OnClientInvoke = function(v, het) local t = os.clock() while not coDat(v) do if os.clock() - t > het then return false end task.wait() end return true end
bao.OnClientEvent:Connect(function(s) pcall(function() game:GetService("StarterGui"):SetCore("SendNotification", {Title = "Cổng Gương", Text = s, Duration = 3}) end) end)
]==]
local function CAI(cls, ten, cha, ma) local c = cha:FindFirstChild(ten) if c then c:Destroy() end local s = Instance.new(cls) s.Name, s.Source, s.Parent = ten, ma, cha end
CAI("Script", "CongGuong", game:GetService("ServerScriptService"), MAYCHU) CAI("LocalScript", "CongGuongMay", game:GetService("StarterPlayer").StarterPlayerScripts, MAYKHACH)
do local c = W:FindFirstChildOfClass("SpawnLocation") if c then c:Destroy() end local d for _, q in BC.diem do if q.ten == "Cửa tuyết giữa" then d = q end end local s = Instance.new("SpawnLocation") s.Anchored, s.Size, s.Position, s.Transparency, s.CanCollide = true, V(8, 1, 8), V(d.x, H(d.x, d.z) + 0.5, d.z), 1, false s.Parent = W end
print("cổng", #m:GetChildren())
