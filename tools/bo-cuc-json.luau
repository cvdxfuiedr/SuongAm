-- In bố cục các seed và mốc của map (D) ra JSON cho các bài tests/*.mjs đọc. Chạy: luau tools/bo-cuc-json.luau -a 1 7 42
local B = require("../src/shared/BoCucLogic")
local D = require("../src/shared/Map1Data")
local function json(v)
	if type(v) == "table" then
		local out = {}
		if #v > 0 or next(v) == nil then
			for _, x in v do table.insert(out, json(x)) end
			return "[" .. table.concat(out, ",") .. "]"
		end
		for k, x in v do table.insert(out, `"{k}":{json(x)}`) end
		return "{" .. table.concat(out, ",") .. "}"
	end
	return type(v) == "string" and `"{v}"` or tostring(v)
end
local plans = {}
for _, s in { ... } do table.insert(plans, json(B.plan(tonumber(s) :: number))) end
local t = {}
for k, v in B do if type(v) ~= "function" then t[k] = v end end
print(`\{"B":{json(t)},"D":{json(D.DIEM)},"plans":[{table.concat(plans, ",")}]}`)
