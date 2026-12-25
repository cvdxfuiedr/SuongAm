-- Bắt lỗi gõ nhầm trong Poses.luau: mỗi khớp đúng 3 số, tên khớp đúng, mốc u tăng dần và có u = 1.
local P = require("../src/shared/Poses")
local A = require("../src/shared/ArtNames")
local bad = {}
local BODY = { cao = true, u = true }
for _, n in A.BO_PHAN do BODY[n] = true end
local R15 = { u = true }
for _, n in { "Root", "Waist", "Neck", "RightShoulder", "LeftShoulder", "RightElbow", "LeftElbow", "RightWrist", "LeftWrist", "RightHip", "LeftHip", "RightKnee", "LeftKnee" } do R15[n] = true end
for set, names in { BOSS = BODY, NGUOI = R15 } do
	for track, keys in P[set] do
		local last, hit = -1, #keys == 1
		for i, k in keys do
			local at = set .. "." .. track .. "[" .. i .. "]"
			if type(k.u) ~= "number" or k.u <= last then table.insert(bad, at .. " mốc u sai") end
			last = k.u or last
			hit = hit or k.u == 1
			for name, v in k do
				if set == "NGUOI" and name == "cao" then
					if not k.Root then table.insert(bad, at .. " có cao thì phải có Root") end
				elseif not names[name] then table.insert(bad, at .. " tên lạ: " .. tostring(name)) end
				if name ~= "u" and name ~= "cao" then
					local n = 0
					for key, x in v do n += (type(key) == "number" and type(x) == "number") and 1 or 100 end
					if n ~= 3 then table.insert(bad, at .. "." .. tostring(name) .. " phải đúng 3 số") end
				end
			end
		end
		if not hit then table.insert(bad, set .. "." .. track .. " thiếu mốc u = 1") end
	end
end
for _, b in bad do print("FAIL | " .. b) end
print(("DÁNG: %d lỗi"):format(#bad))
if #bad > 0 then error("Poses.luau có lỗi") end
