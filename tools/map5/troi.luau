-- trời Map 5: hoàng hôn đỏ u ám. Kiểu trời đổi theo trận làm ở bước sau
for _, e in L:GetChildren() do e:Destroy() end for _, e in T:GetChildren() do e:Destroy() end
local function A(c, t, cha) local e = Instance.new(c) for k, v in t do e[k] = v end e.Parent = cha or L end
for k, v in {FogStart = 0, FogEnd = 100000, ClockTime = 17.35, GeographicLatitude = 24, Brightness = 2.6, Ambient = C3(78, 56, 54), OutdoorAmbient = C3(104, 74, 66), EnvironmentDiffuseScale = 0.5, EnvironmentSpecularScale = 0.3, ExposureCompensation = 0, GlobalShadows = true, ShadowSoftness = 0.3} do (L :: any)[k] = v end
A("Atmosphere", {Density = 0.33, Offset = 0.1, Color = C3(178, 96, 66), Decay = C3(92, 40, 34), Glare = 0.2, Haze = 2.2}) A("Clouds", {Cover = 0.72, Density = 0.7, Color = C3(104, 62, 58)}, T)
A("ColorCorrectionEffect", {Contrast = 0.12, Saturation = 0, TintColor = C3(255, 240, 226)}) A("BloomEffect", {Intensity = 0.3, Size = 20, Threshold = 1.6})
W.StreamOutBehavior = Enum.StreamOutBehavior.Opportunistic print("xong trời")
