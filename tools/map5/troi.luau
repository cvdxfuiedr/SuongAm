-- trời Map 5: hoàng hôn đỏ u ám. Kiểu trời đổi theo trận làm ở bước sau
for _, e in L:GetChildren() do e:Destroy() end for _, e in T:GetChildren() do e:Destroy() end
local function A(c, t, cha) local e = Instance.new(c) for k, v in t do e[k] = v end e.Parent = cha or L end
local px = "rbxasset://textures/AvatarEditorImages/LightPixel.png"
A("Sky", {SkyboxBk = px, SkyboxDn = px, SkyboxFt = px, SkyboxLf = px, SkyboxRt = px, SkyboxUp = px, CelestialBodiesShown = true, StarCount = 1500, SunAngularSize = 14, MoonAngularSize = 12})
for k, v in {FogStart = 0, FogEnd = 100000, ClockTime = 16.9, GeographicLatitude = 24, Brightness = 3.2, Ambient = C3(112, 88, 82), OutdoorAmbient = C3(150, 116, 102), EnvironmentDiffuseScale = 0.5, EnvironmentSpecularScale = 0.3, ExposureCompensation = 0, GlobalShadows = true, ShadowSoftness = 0.3} do (L :: any)[k] = v end
A("Atmosphere", {Density = 0.27, Offset = 0.1, Color = C3(196, 104, 66), Decay = C3(120, 46, 36), Glare = 0.3, Haze = 1.8}) A("Clouds", {Cover = 0.74, Density = 0.8, Color = C3(112, 62, 54)}, T)
A("ColorCorrectionEffect", {Contrast = 0.12, Saturation = 0, TintColor = C3(255, 240, 226)}) A("BloomEffect", {Intensity = 0.3, Size = 20, Threshold = 1.6})
W.StreamOutBehavior = Enum.StreamOutBehavior.Opportunistic print("xong trời")
