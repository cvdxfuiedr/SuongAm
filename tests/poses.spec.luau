-- Bắt lỗi gõ nhầm trong Poses.luau: mỗi khớp đúng 3 số, tên khớp đúng, mốc u tăng dần và có u = 1, đòn nào của boss cũng có dáng.
local P = require("../src/shared/Poses")
local A = require("../src/shared/ArtNames")
local B = require("../src/shared/BossConfig")
local bad = {}
local R15 = { u = true }
for _, n in { "Root", "Waist", "Neck", "RightShoulder", "LeftShoulder", "RightElbow", "LeftElbow", "RightWrist", "LeftWrist", "RightHip", "LeftHip", "RightKnee", "LeftKnee" } do R15[n] = true end
local sets = { NGUOI = R15 }
for id, art in A.BOSS do
	local body = { cao = true, u = true }
	for i, n in art.BO_PHAN do
		body[n] = true
		local dad = art.CHA[n]
		if dad and (table.find(art.BO_PHAN, dad) or 99) > i then table.insert(bad, id .. "." .. n .. " đứng trước cha") end
	end
	if not body[art.MAT[1]] then table.insert(bad, id .. " MAT sai tên") end
	sets[id] = body
	for _, need in { "Dung", "Choang", "Gam", "Nga" } do
		if not P[id][need] then table.insert(bad, id .. " thiếu dáng " .. need) end
	end
	for name in B.get(id).ATTACKS do
		if not P[id][name] then table.insert(bad, id .. " thiếu dáng đòn " .. name) end
	end
end
for id in B.LIST do
	if not A.BOSS[id] or B.get(id).id ~= id then table.insert(bad, "ArtNames.BOSS thiếu " .. id) end
end
for set, names in sets do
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
