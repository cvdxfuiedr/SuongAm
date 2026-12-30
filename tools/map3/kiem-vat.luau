-- vật nhìn đặc phải chặn người: khối thấy được, không chặn, dày trên 2,2 stud, ngang tầm người mà quanh tâm không có khối chặn. Không sửa gì trong map
-- MEM: thứ mềm hoặc rỗng, đã xem bằng mắt là đi qua được
local MEM = {} for _, t in {"coua1", "coua2", "say1", "say2", "rongday", "lasen", "vannoi", "Bot"} do MEM[t] = true end
local rp = OverlapParams.new() rp.RespectCanCollide = true local tong, hong, n = 0, {}, 0
for _, p in KHO:GetDescendants() do if not p:IsA("BasePart") or MEM[p.Name] or p.CanCollide or p.Transparency >= 1 or p.Name:find("MatNuoc") or p.Material == M.Neon or math.min(p.Size.X, p.Size.Y, p.Size.Z) < 2.2 then continue end
	n += 1 if n % 2500 == 0 then task.wait() end local c = p.Position local san = H(c.X, c.Z) local a, s = p.CFrame, p.Size local hy = (math.abs(a.XVector.Y) * s.X + math.abs(a.YVector.Y) * s.Y + math.abs(a.ZVector.Y) * s.Z) / 2
	if c.Y - hy > san + 5 or c.Y + hy < san + 2 then continue end tong += 1 local y = math.clamp(c.Y, san + 1, san + 5) if #W:GetPartBoundsInBox(CF(c.X, y, c.Z), V(3, 1, 3), rp) == 0 then local g = p.Parent.Name .. "/" .. p.Name hong[g] = hong[g] or {0, c} hong[g][1] += 1 end end
local t = 0 for k, v in hong do t += v[1] print("  ĐI XUYÊN", k, v[1], "vd", v[2].X // 1, v[2].Y // 1, v[2].Z // 1) end print("vật đặc ngang tầm người", tong, "đi xuyên được", t)
