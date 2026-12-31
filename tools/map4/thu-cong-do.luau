-- cài máy đo của bài thử cổng (chỉ file thử, không giao): ghi ở máy người chơi xem lúc chạm đầu bên kia đã có đất chưa, có tụt không
local NG = [==[
local do_ = game:GetService("ReplicatedStorage"):WaitForChild("ThuCongDo", 1e6) local p = game.Players.LocalPlayer local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Include rp.FilterDescendantsInstances = {workspace.Terrain}
local function dat(v) return workspace:Raycast(v + Vector3.new(0, 6, 0), Vector3.new(0, -14, 0), rp) ~= nil end local kq = {ho = false, thap = 0, cuoi = 0} local lan = 0
workspace:GetAttributeChangedSignal("BAM"):Connect(function() local g = workspace.Map4.CongGuong:FindFirstChild(workspace:GetAttribute("BAM") or "") local pr = g and g:FindFirstChildWhichIsA("ProximityPrompt", true) if pr then pr:InputHoldBegin() task.wait(1.2) pr:InputHoldEnd() end end)
do_.OnClientInvoke = function(l, b) if l == "dat" then return dat(b) elseif l == "kq" then return kq end lan += 1 local n = lan kq = {ho = false, thap = 0, cuoi = 0} local toi = false
	task.spawn(function() local t = os.clock() while lan == n and os.clock() - t < 16 do local c = p.Character local r = c and c:FindFirstChild("HumanoidRootPart") if r then local v = r.Position if (Vector3.new(v.X - b.X, 0, v.Z - b.Z)).Magnitude < 12 then if not toi then toi = true kq.ho = not dat(b) end kq.cuoi = v.Y - b.Y kq.thap = math.min(kq.thap, kq.cuoi) end end game:GetService("RunService").Heartbeat:Wait() end end) return true end
]==]
local sp = game:GetService("StarterPlayer").StarterPlayerScripts local c = sp:FindFirstChild("ThuCongDo") if c then c:Destroy() end local s = Instance.new("LocalScript") s.Name, s.Source, s.Parent = "ThuCongDo", NG, sp print("cài máy đo")
