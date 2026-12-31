-- đo độ cao thật của từng mốc bằng tia (đất và khối), in gọn để ghi-moc.mjs đọc: thứ tự bc.diem rồi bc.diemThem
local rp = RaycastParams.new() rp.RespectCanCollide, rp.IgnoreWater = true, true rp.FilterDescendantsInstances = {KHO.Diem} --[[ bỏ cọc chặn quanh đống lửa giữa trại ]]
local o, lech = {}, {}
for _, d in BC.diem do local h = H(d.x, d.z) local r = W:Raycast(V(d.x, h + 9, d.z), V(0, -30, 0), rp) local y = r and r.Position.Y or 999 o[#o + 1] = ("%.1f"):format(y) if math.abs(y - h) > 2.5 then lech[#lech + 1] = ("%s: đo %.1f, tính %.1f"):format(d.ten, y, h) end end
print("@MOC@" .. table.concat(o, " ") .. "@HET@") print("lệch", #lech, table.concat(lech, "; "))
