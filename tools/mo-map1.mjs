// Dựng XemMap1.rbxlx: chỉ có Map 1 và ánh sáng của nó, để xem màu trong Roblox Studio. Không đụng tới SuongAm.rbxlx.
// Chạy: node tools/mo-map1.mjs        Bấm Play trong Studio để đi bộ. Ánh sáng chỉnh ở SANG dưới đây.
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
const root = path.resolve(import.meta.dirname, '..'), rgb = (...c) => c.map(v => v / 255);
export const SANG = { // chốt trong Studio 2026-12-27: chiều tà nặng mây, đá lạnh, lửa ấm
  $properties: { Technology: 'Future', LightingStyle: 'Realistic', PrioritizeLightingQuality: true, ClockTime: 16.7, GeographicLatitude: 58, Brightness: 4.2, Ambient: rgb(112, 116, 134), OutdoorAmbient: rgb(134, 142, 168), ColorShift_Top: rgb(255, 150, 84), EnvironmentDiffuseScale: 0.3, EnvironmentSpecularScale: 0.3, ExposureCompensation: 0.35, GlobalShadows: true, ShadowSoftness: 0.25 },
  KhongKhi: { $className: 'Atmosphere', $properties: { Density: 0.38, Offset: 0, Color: rgb(96, 106, 124), Decay: rgb(70, 72, 88), Glare: 0.5, Haze: 2 } },
  Quang: { $className: 'BloomEffect', $properties: { Intensity: 0.45, Size: 26, Threshold: 1.6 } },
  ChinhMau: { $className: 'ColorCorrectionEffect', $properties: { Contrast: 0.08, Saturation: -0.04, Brightness: 0, TintColor: rgb(250, 249, 246) } },
};
const May = { $className: 'Clouds', $properties: { Cover: 0.82, Density: 0.85, Color: rgb(58, 64, 80) } };
const o = p => ({ $path: path.join(root, p).replaceAll('\\', '/') }), pj = path.join(root, 'tmp', 'map1', 'xem.project.json'), out = path.join(root, 'XemMap1.rbxlx');
fs.mkdirSync(path.dirname(pj), { recursive: true });
fs.writeFileSync(pj, JSON.stringify({ name: 'XemMap1', tree: { $className: 'DataModel', Lighting: SANG, StarterPlayer: { $properties: { CharacterWalkSpeed: 40 } },
  Workspace: { $properties: { StreamingEnabled: false }, Terrain: { $className: 'Terrain', May }, Map1: o('art/Map1_BanDo.rbxm'), DiemVao: { $className: 'SpawnLocation', $properties: { Size: [12, 1, 12], CFrame: { CFrame: { position: [10, 1.2, 640], orientation: [[1, 0, 0], [0, 1, 0], [0, 0, 1]] } }, Anchored: true, Transparency: 1, CanCollide: false, Neutral: true } } } } }));
const rojo = (a, b) => execFileSync('D:/tools/rojo/rojo.exe', ['build', a, '-o', b], { stdio: 'inherit' }); rojo(pj, out);
// art/Map1_AnhSang.rbxm: cùng kiểu với art/AnhSang.rbxm (attribute + hiệu ứng), thông số Lighting còn lại nằm trong attribute
const { $properties: P, ...hieuUng } = SANG, pa = pj.replace('xem.', 'sang.');
fs.writeFileSync(pa, JSON.stringify({ name: 'Map1_AnhSang', tree: { $className: 'Folder', $attributes: { GioTrongNgay: P.ClockTime, DoSang: P.Brightness, MauMoiTruong: { Color3: P.OutdoorAmbient }, MauTrongNha: { Color3: P.Ambient }, MauNang: { Color3: P.ColorShift_Top }, ViDo: P.GeographicLatitude, PhoiSang: P.ExposureCompensation, KieuSang: P.LightingStyle }, ...hieuUng, May } })); rojo(pa, path.join(root, 'art', 'Map1_AnhSang.rbxm'));
