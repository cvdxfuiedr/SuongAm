-- trời khối thô: ngày đông nhiều mây. Trời riêng từng bờ để bước vẽ chi tiết
for _, e in L:GetChildren() do e:Destroy() end for _, e in T:GetChildren() do e:Destroy() end
local function A(c, t, cha) local e = Instance.new(c) for k, v in t do e[k] = v end e.Parent = cha or L end
for k, v in {FogStart = 0, FogEnd = 100000, ClockTime = 14.2, GeographicLatitude = 30, Brightness = 2.6, Ambient = C3(104, 108, 118), OutdoorAmbient = C3(116, 122, 134), EnvironmentDiffuseScale = 0.5, EnvironmentSpecularScale = 0.3, ExposureCompensation = -0.1, GlobalShadows = true, ShadowSoftness = 0.3} do (L :: any)[k] = v end
A("Atmosphere", {Density = 0.22, Offset = 0.2, Color = C3(176, 188, 204), Decay = C3(120, 134, 156), Glare = 0, Haze = 1.2}) A("Clouds", {Cover = 0.7, Density = 0.5, Color = C3(200, 208, 220)}, T)
W.StreamOutBehavior = Enum.StreamOutBehavior.Opportunistic print("xong trời")
