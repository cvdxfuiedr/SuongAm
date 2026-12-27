-- trời ngày u ám của mẫu D. Cổng thành nhìn về nam (+Z) nên lật nắng theo trục Z
for _, e in L:GetChildren() do e:Destroy() end for _, e in T:GetChildren() do e:Destroy() end
L.FogEnd, L.FogStart = 100000, 0
local px = "rbxasset://textures/AvatarEditorImages/LightPixel.png"
HIEUUNG("Sky", {SkyboxBk = px, SkyboxDn = px, SkyboxFt = px, SkyboxLf = px, SkyboxRt = px, SkyboxUp = px, CelestialBodiesShown = false})
TRANGSANG({ClockTime = 15.4, GeographicLatitude = -4, Brightness = 7, ColorShift_Top = C3(20, 12, 0), Ambient = C3(84, 86, 94), OutdoorAmbient = C3(82, 86, 98), EnvironmentDiffuseScale = 0.5, EnvironmentSpecularScale = 0.7, ExposureCompensation = -0.28, ShadowSoftness = 0.3})
local goc = L:GetSunDirection() local muon, tot, lat = V(goc.X, goc.Y, math.abs(goc.Z)), -2, -4
for l = -90, 90 do L.GeographicLatitude = l local d = L:GetSunDirection():Dot(muon) if d > tot then tot, lat = d, l end end L.GeographicLatitude = lat print("nắng", goc, "->", L:GetSunDirection(), "vĩ độ", lat)
HIEUUNG("Atmosphere", {Density = 0.27, Offset = 0.15, Color = C3(142, 140, 138), Decay = C3(92, 92, 97), Glare = 0.1, Haze = 1.65})
HIEUUNG("Clouds", {Cover = 0.76, Density = 0.7, Color = C3(80, 80, 84)}, T)
HIEUUNG("ColorCorrectionEffect", {Brightness = 0.012, Contrast = 0.15, Saturation = -0.16, TintColor = C3(255, 250, 243)})
HIEUUNG("BloomEffect", {Intensity = 0.35, Size = 20, Threshold = 1.4})
-- tải theo khoảng cách: bỏ hẳn phần ngoài tầm 400, không thì càng chạy càng nặng (đo: 683k thành 1.157k tam giác)
W.StreamOutBehavior = Enum.StreamOutBehavior.Opportunistic print("streaming", W.StreamingEnabled, W.StreamingMinRadius, W.StreamingTargetRadius, W.StreamOutBehavior)
