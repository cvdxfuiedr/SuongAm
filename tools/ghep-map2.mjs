// Đổi một file project của Rojo sang chơi trên Map 2 (bỏ Map 1, thêm đất, cảnh, script, ánh sáng, MapSo = 2):
//   node tools/ghep-map2.mjs <vào.project.json> <ra.project.json> <thư mục chứa Map2_*.rbxm, tính từ gốc repo>
import fs from 'node:fs';
const [vao, ra, dir] = process.argv.slice(2), j = JSON.parse(fs.readFileSync(vao, 'utf8').replace(/^\uFEFF/, '')), w = j.tree.Workspace, f = n => ({ $path: `${dir}/Map2_${n}.rbxm` });
for (const n of ['Dat', 'Canh', 'ThoiTiet', 'XaGan', 'Tieng']) if (!fs.existsSync(`${dir}/Map2_${n}.rbxm`)) throw Error(`thiếu ${dir}/Map2_${n}.rbxm`);
delete w.BanDo; delete w.Map1; w.Terrain = f('Dat'); w.Map2 = f('Canh');
// place bài thử (có AutoTestRequest): gắn phần máy khách của bài, bài C cho ngày trôi nhanh gấp 3. Đặt biến môi trường NHANH để chọn số khác
const phan = j.tree.ServerStorage?.AutoTestRequest?.$attributes?.Phan ?? '', nhanh = +(process.env.NHANH || (phan === 'chayMap2C' ? 3 : 0));
if (/^chayMap2/.test(phan)) j.tree.StarterPlayer.StarterPlayerScripts.AutotestRieng ??= { $path: `tools/Autotest_${fs.existsSync(`tools/Autotest_${phan}.client.luau`) ? phan : 'chayMap2'}.client.luau` };
w.$attributes = { ...w.$attributes, MapSo: 2, ...(nhanh ? { NHANH: nhanh } : {}) };
w.$properties = { ...w.$properties, StreamingEnabled: true, ModelStreamingBehavior: 'Improved', StreamingMinRadius: 192, StreamingTargetRadius: 400, StreamOutBehavior: 'Opportunistic' };
const s = j.tree.StarterPlayer.StarterPlayerScripts; s.ThoiTiet = f('ThoiTiet'); s.XaGan = f('XaGan'); s.TiengMap = f('Tieng');
// như tools/map2/map2.project.json của nhánh map2-ban-cuoi
const px = 'rbxasset://textures/AvatarEditorImages/LightPixel.png';
j.tree.Lighting = {
  $properties: { Technology: 'Future', LightingStyle: 'Realistic', PrioritizeLightingQuality: true, GlobalShadows: true, ClockTime: 15.4, GeographicLatitude: -4, Brightness: 6, ColorShift_Top: [0.0941176, 0.0470588, 0], Ambient: [0.345098, 0.329412, 0.329412], OutdoorAmbient: [0.360784, 0.345098, 0.352941], EnvironmentDiffuseScale: 0.5, EnvironmentSpecularScale: 0.4, ExposureCompensation: -0.2, ShadowSoftness: 0.3, FogStart: 0, FogEnd: 100000 },
  Sky: { $className: 'Sky', $properties: { ...Object.fromEntries(['Bk', 'Dn', 'Ft', 'Lf', 'Rt', 'Up'].map(k => ['Skybox' + k, px])), CelestialBodiesShown: false } },
  Atmosphere: { $className: 'Atmosphere', $properties: { Density: 0.27, Offset: 0.15, Color: [0.572549, 0.541176, 0.509804], Decay: [0.384314, 0.345098, 0.321569], Glare: 0.1, Haze: 1.7 } },
  ColorCorrectionEffect: { $className: 'ColorCorrectionEffect', $properties: { Contrast: 0.12, Saturation: -0.1, TintColor: [1, 0.976471, 0.945098] } },
};
fs.writeFileSync(ra, JSON.stringify(j, null, 2)); console.log('Map 2 ->', ra);
