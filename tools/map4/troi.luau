-- trời Map 4: ngày đông xám lạnh. Đây là nền của Bờ Thật, phần đổi theo bờ và theo trận nằm ở thoi-tiet
for _, e in L:GetChildren() do e:Destroy() end for _, e in T:GetChildren() do e:Destroy() end
local function A(c, t, cha) local e = Instance.new(c) for k, v in t do e[k] = v end e.Parent = cha or L end
local px = "rbxasset://textures/AvatarEditorImages/LightPixel.png"
A("Sky", {SkyboxBk = px, SkyboxDn = px, SkyboxFt = px, SkyboxLf = px, SkyboxRt = px, SkyboxUp = px, CelestialBodiesShown = true, StarCount = 3000, MoonAngularSize = 15, SunAngularSize = 8})
for k, v in {FogStart = 0, FogEnd = 100000, ClockTime = 15.2, GeographicLatitude = 24, Brightness = 4.4, Ambient = C3(92, 92, 100), OutdoorAmbient = C3(108, 110, 120), EnvironmentDiffuseScale = 0.5, EnvironmentSpecularScale = 0.4, ExposureCompensation = -0.2, GlobalShadows = true, ShadowSoftness = 0.3} do (L :: any)[k] = v end
A("Atmosphere", {Density = 0.27, Offset = 0.15, Color = C3(160, 166, 176), Decay = C3(104, 110, 124), Glare = 0.1, Haze = 1.6}) A("Clouds", {Cover = 0.76, Density = 0.7, Color = C3(128, 130, 138)}, T)
A("ColorCorrectionEffect", {Contrast = 0.12, Saturation = -0.08, TintColor = C3(255, 251, 246)}) A("BloomEffect", {Intensity = 0.3, Size = 20, Threshold = 1.6})
W.StreamOutBehavior = Enum.StreamOutBehavior.Opportunistic print("xong trời")
