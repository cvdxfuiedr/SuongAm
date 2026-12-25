-- Luật sương, hàm thuần. Bản kế hoạch (plan) chỉ gồm số nên gửi nguyên qua mạng được:
-- { seed, map = { x, z, half }, rings = { vòng mở, vòng 1, vòng 2 }, day = các mốc giờ }
local R = script and require(script.Parent.RunConfig) or require("./RunConfig")
local F = {}

-- số ngẫu nhiên tự viết: cùng seed thì server, client và luau CLI ra y hệt nhau
local function maker(seed: number)
	local s = type(seed) == "number" and seed == seed and math.abs(seed) < 2 ^ 52 and math.floor(math.abs(seed)) % 2147483646 + 1 or 1
	local function nextValue(): number
		s = s * 48271 % 2147483647
		return s / 2147483647
	end
	for _ = 1, 5 do
		nextValue()
	end
	return nextValue
end

-- Đi ngược từ vòng cuối (sân boss) ra: mỗi vòng chứa trọn vòng sau nó và cố nằm trong map.
-- Sân boss quá sát rìa thì ưu tiên chứa trọn vòng sau, chấp nhận lòi ra ngoài map.
function F.plan(seed: number, center, bossSite)
	local rand = maker(seed)
	local radii = { R.R1, R.R2 }
	local rings = {}
	rings[#radii + 1] = { x = bossSite.x, z = bossSite.z, r = radii[#radii] }
	for i = #radii - 1, 1, -1 do
		local r, inner = radii[i], rings[i + 2]
		local reach, box = math.max(0, r - inner.r), math.max(0, R.HALF - r)
		local x, z
		for _ = 1, 40 do
			local a, d = rand() * math.pi * 2, math.sqrt(rand()) * reach
			local tx, tz = inner.x + math.cos(a) * d, inner.z + math.sin(a) * d
			if math.abs(tx - center.x) <= box and math.abs(tz - center.z) <= box then
				x, z = tx, tz
				break
			end
		end
		if not x then
			x, z = math.clamp(inner.x, center.x - box, center.x + box), math.clamp(inner.z, center.z - box, center.z + box)
			local dx, dz = x - inner.x, z - inner.z
			local d = math.sqrt(dx * dx + dz * dz)
			if d > reach then
				x, z = inner.x + dx / d * reach, inner.z + dz / d * reach
			end
		end
		rings[i + 1] = { x = x, z = z, r = r }
	end
	rings[1] = { x = center.x, z = center.z, r = R.R0 }
	-- chép mốc giờ vào plan: server có chỉnh RunConfig lúc thử thì client vẫn khớp
	local day = {}
	for i, e in R.DAY do
		day[i] = { at = e.at, kind = e.kind, ring = e.ring, till = e.till }
	end
	return { seed = seed, map = { x = center.x, z = center.z, half = R.HALF }, rings = rings, day = day }
end

-- Trạng thái lúc t (giây từ đầu ngày). Thêm ngoài hợp đồng: ring = số thứ tự vòng đang nói tới (0 = lúc mở),
-- last = đó là vòng cuối, since = đã ở chặng này bao lâu.
function F.at(plan, t: number)
	local rings, day = plan.rings, plan.day
	local cur, going, stage, since, till, k = 0, nil, "open", t, 0, 0
	if day[1] and t < day[1].at then
		till = day[1].at - t
	end
	for i, e in day do
		if t < e.at then
			break
		end
		local nextAt = day[i + 1] and day[i + 1].at
		going, k, since, till = nil, 0, t - e.at, nextAt and nextAt - t or 0
		if e.kind == "warn" then
			stage, going = "warn", e.ring
		elseif e.kind == "shrink" then
			local done = math.min(e.till, nextAt or e.till)
			if t < done then
				stage, going, till, k = "shrink", e.ring, done - t, (t - e.at) / (done - e.at)
			else
				stage, cur, since = "hold", e.ring, t - done
			end
		else
			stage = e.kind
		end
	end
	local a, b = rings[cur + 1], going and rings[going + 1]
	local s = { x = a.x, z = a.z, r = a.r, stage = stage, till = math.max(0, till), since = since, ring = going or cur, last = (going or cur) + 1 >= #rings }
	if b then
		s.next = { x = b.x, z = b.z, r = b.r }
		if k > 0 then
			s.x, s.z, s.r = a.x + (b.x - a.x) * k, a.z + (b.z - a.z) * k, a.r + (b.r - a.r) * k
		end
	end
	return s
end

-- khoảng cách ra ngoài vòng (âm = đang ở trong). Nhận cả state lẫn state.next
function F.outside(ring, x: number, z: number): number
	local dx, dz = x - ring.x, z - ring.z
	return math.sqrt(dx * dx + dz * dz) - ring.r
end

-- phần máu tối đa mất mỗi giây khi đã đứng trong sương chừng này giây
function F.pain(secs: number): number
	for _, p in R.PAIN do
		if secs < p.upTo then
			return p.frac
		end
	end
	return R.PAIN[#R.PAIN].frac
end

-- Một nhịp dt giây trong sương: trả về số máu (nguyên) phải trừ, phần lẻ để dành nhịp sau.
-- rec = { secs, rest } của riêng từng người, bắt đầu bằng { secs = 0, rest = 0 }
function F.soak(rec, hpMax: number, dt: number): number
	local owed = F.pain(rec.secs) * hpMax * dt + rec.rest
	local whole = math.floor(owed + 1e-6)
	rec.secs += dt
	rec.rest = owed - whole
	return whole
end

return F
