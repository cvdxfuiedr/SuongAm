-- Vòng sương quanh sân boss: sân của Map 1 hở nhiều lối nên đêm xuống thì dựng một vòng kín, chặn cả người lẫn boss (boss còn bị BossLogic giữ trong ARENA_RADIUS 44).
-- Ban ngày thì mở toang. Nằm trong workspace.SanDau nên dời sân là nó đi theo. Khối Tuong* chặn, tàng hình; phần nhìn thấy là dải sáng Beam và ít khói, nhẹ cho máy yếu.
local V = {
	R = 56, -- mặt trong. Sân cũ là hình vuông 96 x 96: vòng tròn này rộng gần bằng (9.850 so với 9.216 stud vuông), nên đòn boss, chỗ né không đổi cảm giác
	N = 28, -- số khúc
	CAO = 44, -- nhảy, trèo không qua được
	DAY = 5, -- bề dày
}
local MAU = Color3.fromRGB(150, 158, 205)
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"

local ring: Model? = nil

local function at(parent: Instance, pos: Vector3): Attachment
	local a = Instance.new("Attachment")
	a.Position = pos
	a.Parent = parent
	return a
end

-- san: Model SanDau, tam: khối TamSan (mặt đất ngay chân nó)
function V.build(san: Instance, tam: BasePart): Model
	local m = Instance.new("Model")
	m.Name, m.ModelStreamingMode = "VongSuong", Enum.ModelStreamingMode.Atomic
	local wide = 2 * (V.R + V.DAY) * math.tan(math.pi / V.N) + 0.6
	for i = 1, V.N do
		local cf = tam.CFrame * CFrame.Angles(0, i / V.N * math.pi * 2, 0) * CFrame.new(0, V.CAO / 2 - 4, -(V.R + V.DAY / 2))
		local p = Instance.new("Part")
		p.Name, p.Size, p.CFrame = "Tuong" .. i, Vector3.new(wide, V.CAO, V.DAY), cf
		p.Anchored, p.Transparency, p.CastShadow, p.CanTouch = true, 1, false, false
		-- hai lớp: lớp thấp đặc cho thấy rõ mép, lớp cao tan dần lên trời
		for k, row in { { 15, 0.12, wide }, { 38, 0.55, wide + 5 } } do
			local b = Instance.new("Beam")
			b.Name = "Man" .. k
			b.Attachment0, b.Attachment1 = at(p, Vector3.new(0, 4 - V.CAO / 2 - 0.5, k - 1.5)), at(p, Vector3.new(0, 4 - V.CAO / 2 + row[1], k - 1.5))
			b.Attachment0.Axis, b.Attachment1.Axis = Vector3.yAxis, Vector3.yAxis
			b.Attachment0.SecondaryAxis, b.Attachment1.SecondaryAxis = Vector3.xAxis, Vector3.xAxis
			b.Width0, b.Width1, b.Segments, b.FaceCamera = row[3], row[3], 1, false
			b.CurveSize0, b.CurveSize1 = 0, 0
			b.Texture, b.TextureMode, b.TextureLength, b.TextureSpeed = SMOKE, Enum.TextureMode.Stretch, 1, 0.03 + (i * 7 % 5) * 0.01
			b.Color, b.LightEmission, b.LightInfluence = ColorSequence.new(MAU), 0.35, 0.2
			b.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, row[2]), NumberSequenceKeypoint.new(0.5, row[2] + 0.2), NumberSequenceKeypoint.new(1, 1) })
			b.Parent = p
		end
		if i % 2 == 0 then
			local e = Instance.new("ParticleEmitter")
			e.Name, e.Texture, e.Rate, e.Lifetime = "Khoi", SMOKE, 1.6, NumberRange.new(3, 5)
			e.Size = NumberSequence.new(9, 16)
			e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.72), NumberSequenceKeypoint.new(1, 1) })
			e.Color, e.LightEmission, e.LightInfluence = ColorSequence.new(MAU), 0.2, 0.4
			e.Speed, e.SpreadAngle, e.Rotation, e.RotSpeed = NumberRange.new(1, 2.5), Vector2.new(20, 20), NumberRange.new(0, 360), NumberRange.new(-12, 12)
			local foot = at(p, Vector3.new(0, 4 - V.CAO / 2 + 2, 0))
			e.Parent = foot
		end
		p.Parent = m
	end
	m.Parent = san
	ring = m
	V.set(false)
	return m
end

-- shut = true: khép kín, false: mở toang
function V.set(shut: boolean)
	if not ring then
		return
	end
	ring:SetAttribute("Dong", shut)
	for _, d in ring:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide, d.CanQuery = shut, shut
		elseif d:IsA("Beam") or d:IsA("ParticleEmitter") then
			d.Enabled = shut
		end
	end
end

function V.shut(): boolean
	return ring ~= nil and ring:GetAttribute("Dong") == true
end

return V
