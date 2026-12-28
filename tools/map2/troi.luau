-- trời xám tro, cùng bộ số với Map 1 nhưng ấm và mù hơn
for _, e in L:GetChildren() do e:Destroy() end for _, e in T:GetChildren() do e:Destroy() end
local function A(c, t, cha) local e = Instance.new(c) for k, v in t do e[k] = v end e.Parent = cha or L end
local px = "rbxasset://textures/AvatarEditorImages/LightPixel.png"
A("Sky", {SkyboxBk = px, SkyboxDn = px, SkyboxFt = px, SkyboxLf = px, SkyboxRt = px, SkyboxUp = px, CelestialBodiesShown = false})
for k, v in {FogStart = 0, FogEnd = 100000, ClockTime = 15.4, GeographicLatitude = -4, Brightness = 6, ColorShift_Top = C3(24, 12, 0), Ambient = C3(88, 84, 84), OutdoorAmbient = C3(92, 88, 90), EnvironmentDiffuseScale = 0.5, EnvironmentSpecularScale = 0.4, ExposureCompensation = -0.2, ShadowSoftness = 0.3} do (L :: any)[k] = v end
A("Atmosphere", {Density = 0.27, Offset = 0.15, Color = C3(146, 138, 130), Decay = C3(98, 88, 82), Glare = 0.1, Haze = 1.7})
A("Clouds", {Cover = 0.8, Density = 0.7, Color = C3(84, 78, 74)}, T)
A("ColorCorrectionEffect", {Contrast = 0.12, Saturation = -0.1, TintColor = C3(255, 249, 241)})
W.StreamOutBehavior = Enum.StreamOutBehavior.Opportunistic
print("xong trời")
