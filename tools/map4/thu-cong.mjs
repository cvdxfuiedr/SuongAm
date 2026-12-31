// Bài thử Cổng Gương (đang bấm Play): đưa người chơi thật qua cả 8 cặp, hai chiều. In mã Luau máy chủ, kết quả ở thuộc tính KQ.  HONG=1: bỏ bước đợi đất, bài phải bắt được
// Đất dưới chân đo ở máy người chơi, bằng mã riêng, không tin câu trả lời của cổng
import fs from 'node:fs'; const n = +(process.env.SO || 16);
console.log(`local PL, CS, SSS, RS = game:GetService("Players"), game:GetService("CollectionService"), game:GetService("ServerScriptService"), game:GetService("ReplicatedStorage") local p = PL:GetPlayers()[1] or PL.PlayerAdded:Wait() workspace:SetAttribute("KQ", "0/${n}")
local s = SSS.CongGuong s:SetAttribute("BoDoi", ${!!process.env.HONG}) local thu = s:WaitForChild("Thu")
local do_ = RS:FindFirstChild("ThuCongDo") if not do_ then do_ = Instance.new("RemoteFunction") do_.Name = "ThuCongDo" do_.Parent = RS end
local ds = CS:GetTagged("Map4_CongGuong") table.sort(ds, function(a, b) local x, y = a:GetAttribute("Ben"), b:GetAttribute("Ben") if x ~= y then return x > y end return a:GetAttribute("Ten") < b:GetAttribute("Ten") end)
task.spawn(function() local c = p.Character or p.CharacterAdded:Wait() local hrp = c:WaitForChild("HumanoidRootPart") local roi, qua, ho, tg, dong = 0, 0, 0, {}, {}
	for i = 1, ${n} do local k = ds[i] local dich for _, q in ds do if q ~= k and q:GetAttribute("Ten") == k:GetAttribute("Ten") then dich = q end end
		local a, b = k.Parent.ChoRa.Position, dich.Parent.ChoRa.Position hrp.Anchored = true c:PivotTo(CFrame.new(a + Vector3.new(0, 3.2, 0))) local h0 = os.clock() while not do_:InvokeClient(p, "dat", a) and os.clock() - h0 < 15 do task.wait(0.1) end
		local h = os.clock() while do_:InvokeClient(p, "dat", b) and os.clock() - h < 12 do task.wait(0.3) end local lanh = not do_:InvokeClient(p, "dat", b) hrp.Anchored = false task.wait(0.3)
		task.spawn(function() do_:InvokeClient(p, "canh", b) end) task.wait(0.1) local ok, t, vi = thu:Invoke(p, k) task.wait(3) local r = do_:InvokeClient(p, "kq", b) if ok then tg[#tg + 1] = t end
		if not ok then qua += 1 end if ok and r.ho then ho += 1 end if ok and (r.thap < -3 or r.cuoi < -3) then roi += 1 end if not lanh then dong[#dong + 1] = k:GetAttribute("Ten") .. "/" .. k:GetAttribute("Ben") .. " đất còn sẵn" end
		dong[#dong + 1] = ("%s từ %s: %s %.2f giây, thấp nhất %.1f, lúc tới %s đất %s"):format(k:GetAttribute("Ten"), k:GetAttribute("Ben"), if ok then "sang" else vi, t, r.thap, if r.ho then "CHƯA CÓ" else "có", if lanh then "" else "(ấm)")
		if c.Parent == nil or c:FindFirstChildOfClass("Humanoid").Health <= 0 then c = p.CharacterAdded:Wait() hrp = c:WaitForChild("HumanoidRootPart") task.wait(1) end
		workspace:SetAttribute("KQ", i .. "/${n}\\n") end
	table.sort(tg) workspace:SetAttribute("KQ", ("${n}/${n}\\nrơi %d, tới khi chưa có đất %d, quá giờ %d, đợi giữa %.2f lâu nhất %.2f\\n"):format(roi, ho, qua, tg[#tg // 2 + 1] or 0, tg[#tg] or 0) .. table.concat(dong, "\\n")) end) return "chạy"`);
