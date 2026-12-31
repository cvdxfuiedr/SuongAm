// Đổi một file project của Rojo sang chơi trên Map 3 (bỏ Map 1, thêm đất, cảnh, script, ánh sáng, MapSo = 3):
//   node tools/ghep-map3.mjs <vào.project.json> <ra.project.json> <thư mục chứa Map3_*.rbxm, tính từ gốc repo>
import fs from 'node:fs';
const [vao, ra, dir] = process.argv.slice(2), j = JSON.parse(fs.readFileSync(vao, 'utf8').replace(/^\uFEFF/, '')), w = j.tree.Workspace, f = n => ({ $path: `${dir}/Map3_${n}.rbxm` });
for (const n of ['Dat', 'Canh', 'NuocDep', 'XaGan']) if (!fs.existsSync(`${dir}/Map3_${n}.rbxm`)) throw Error(`thiếu ${dir}/Map3_${n}.rbxm`);
delete w.BanDo; delete w.Map1; w.Terrain = f('Dat'); w.Map3 = f('Canh');
// place bài thử (có AutoTestRequest): gắn phần máy khách của bài. Đặt biến môi trường NHANH cho ngày trôi nhanh
const phan = j.tree.ServerStorage?.AutoTestRequest?.$attributes?.Phan ?? '', nhanh = +(process.env.NHANH || 0);
if (/^chayMap3/.test(phan)) j.tree.StarterPlayer.StarterPlayerScripts.AutotestRieng ??= { $path: 'tools/Autotest_chayMap2.client.luau' };
w.$attributes = { ...w.$attributes, MapSo: 3, TenMap: 'Dam Chuong Chim', ...(nhanh ? { NHANH: nhanh } : {}) };
w.$properties = { ...w.$properties, StreamingEnabled: true, ModelStreamingBehavior: 'Improved', StreamingMinRadius: 192, StreamingTargetRadius: 400, StreamOutBehavior: 'Opportunistic' };
const s = j.tree.StarterPlayer.StarterPlayerScripts; delete s.ThoiTiet; s.NuocDep = f('NuocDep'); s.XaGan = f('XaGan');
for (const n of ['ThoiTiet', 'TiengMap']) if (fs.existsSync(`${dir}/Map3_${n}.rbxm`)) s[n] = f(n); // mưa mù, tiếng nền
// như tools/map3/troi.luau. Mây nằm trong file đất
const px = 'rbxasset://textures/AvatarEditorImages/LightPixel.png', m = (...c) => c.map(v => v / 255);
j.tree.Lighting = {
  $properties: { Technology: 'Future', LightingStyle: 'Realistic', PrioritizeLightingQuality: true, GlobalShadows: true, ClockTime: 15.4, GeographicLatitude: -4, Brightness: 6, ColorShift_Top: m(10, 14, 6), Ambient: m(88, 84, 84), OutdoorAmbient: m(92, 88, 90), EnvironmentDiffuseScale: 0.5, EnvironmentSpecularScale: 0.4, ExposureCompensation: -0.2, ShadowSoftness: 0.3, FogStart: 0, FogEnd: 100000 },
  Sky: { $className: 'Sky', $properties: { ...Object.fromEntries(['Bk', 'Dn', 'Ft', 'Lf', 'Rt', 'Up'].map(k => ['Skybox' + k, px])), CelestialBodiesShown: false } },
  Atmosphere: { $className: 'Atmosphere', $properties: { Density: 0.27, Offset: 0.15, Color: m(134, 142, 134), Decay: m(80, 92, 86), Glare: 0.1, Haze: 1.7 } },
  ColorCorrection: { $className: 'ColorCorrectionEffect', $properties: { Contrast: 0.12, Saturation: -0.1, TintColor: m(255, 249, 241) } },
};
fs.writeFileSync(ra, JSON.stringify(j, null, 2)); console.log('Map 3 ->', ra);
