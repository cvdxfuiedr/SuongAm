// Dựng XemMap1.rbxlx: chỉ có Map 1 và ánh sáng của nó, để xem màu trong Roblox Studio. Không đụng tới SuongAm.rbxlx.
// Chạy: node tools/mo-map1.mjs        Bấm Play trong Studio để đi bộ. Ánh sáng chỉnh ở SANG dưới đây.
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process'; import { MAU_DAT } from './map1-dat.mjs';
const root = path.resolve(import.meta.dirname, '..'), rgb = (...c) => c.map(v => v / 255);
// canh khi đã tải xong (đứng yên chừng 10 giây): mấy giây đầu Play chưa có đủ bóng đổ nên sáng hơn thật
export const SANG = { // đêm trăng: trăng là nguồn sáng chính, đèn lửa cam điểm thêm. Trăng nằm phía sau bên phải tháp chuông khi nhìn từ cổng; đổi ClockTime hoặc GeographicLatitude là trăng đổi chỗ
  $properties: { Technology: 'Future', LightingStyle: 'Realistic', PrioritizeLightingQuality: true, ClockTime: 21.3, GeographicLatitude: -22, Brightness: 5.5, Ambient: rgb(56, 54, 60), OutdoorAmbient: rgb(108, 108, 122), ColorShift_Top: rgb(205, 205, 222), EnvironmentDiffuseScale: 0.1, EnvironmentSpecularScale: 0, ExposureCompensation: 1.45, GlobalShadows: true, ShadowSoftness: 0.2 },
  Troi: { $className: 'Sky', $properties: { ...Object.fromEntries(['Bk', 'Dn', 'Ft', 'Lf', 'Rt', 'Up'].map(k => ['Skybox' + k, ''])), CelestialBodiesShown: true, StarCount: 5000, MoonAngularSize: 10 } }, // trăng và sao có sẵn của Roblox, không cần tải ảnh
  KhongKhi: { $className: 'Atmosphere', $properties: { Density: 0.2, Offset: 0, Color: rgb(175, 172, 185), Decay: rgb(112, 110, 124), Glare: 0, Haze: 0 } },
  Quang: { $className: 'BloomEffect', $properties: { Intensity: 0.35, Size: 26, Threshold: 1.6 } },
  ChinhMau: { $className: 'ColorCorrectionEffect', $properties: { Contrast: 0.08, Saturation: -0.14, Brightness: 0.045, TintColor: rgb(255, 246, 236) } },
};
const May = { $className: 'Clouds', $properties: { Cover: 0.58, Density: 0.12, Color: rgb(245, 242, 245) } };
const o = p => ({ $path: path.join(root, p).replaceAll('\\', '/') }), pj = path.join(root, 'tmp', 'map1', 'xem.project.json'), out = path.join(root, 'XemMap1.rbxlx');
// nhân vật Tiên Phong để bấm Play chạy thử: chỉ có trong XemMap1.rbxlx
const nv = 'art/NhanVat.rbxm', T = 'tools/map1-chay-thu/', coNv = fs.existsSync(path.join(root, nv)), NGUOI = {
  Players: { $properties: { CharacterAutoLoads: false } }, StarterPlayer: { $properties: { CharacterWalkSpeed: 28, EnableMouseLockOption: false, GameSettingsAvatar: 'R15' }, StarterPlayerScripts: { ChayThu: o(T + 'ChayThu.client.luau') } },
  ReplicatedStorage: { Shared: o('src/shared'), DoHoa: { $className: 'Folder', ...(coNv ? { NhanVat: o(nv) } : {}) } }, ServerScriptService: { ChayThu: { $className: 'Folder', MacDo: o(T + 'MacDo.server.luau'), TrangPhuc: o('src/server/TrangPhuc.luau') } } };
fs.mkdirSync(path.dirname(pj), { recursive: true });
fs.writeFileSync(pj, JSON.stringify({ name: 'XemMap1', tree: { $className: 'DataModel', ...(process.env.THU ? { ServerStorage: { DiaHinh: o('art/Map1_DiaHinh.rbxm') } } : {}), Lighting: SANG, ...NGUOI,
  Workspace: { $properties: { StreamingEnabled: true, ModelStreamingBehavior: 'Improved', StreamingMinRadius: 192, StreamingTargetRadius: +(process.env.VUNG || 400), StreamOutBehavior: 'Opportunistic' }, $attributes: { Rojo_Target_CurrentCamera: 'cam' }, Camera: { $id: 'cam', $className: 'Camera', $properties: { FieldOfView: 65, CFrame: { CFrame: { position: [62, 9, 690], orientation: [[0.986, -0.036, 0.165], [0, 0.976, 0.217], [-0.169, -0.214, 0.962]] } } } }, Terrain: { $className: 'Terrain', $properties: { SmoothGrid: { BinaryString: fs.readFileSync(path.join(root, 'tmp', 'map1', 'dat.b64'), 'utf8') }, MaterialColors: { MaterialColors: MAU_DAT } }, May }, Map1: o('art/Map1_BanDo.rbxm'), DiemVao: { $className: 'SpawnLocation', $properties: { Size: [12, 1, 12], CFrame: { CFrame: { position: [10, 1.2, 640], orientation: [[1, 0, 0], [0, 1, 0], [0, 0, 1]] } }, Anchored: true, Transparency: 1, CanCollide: false, Neutral: true, Duration: 0 } } } } }));
const rojo = (a, b) => execFileSync('D:/tools/rojo/rojo.exe', ['build', a, '-o', b], { stdio: 'inherit' }); rojo(pj, out);
// art/Map1_AnhSang.rbxm: cùng kiểu với art/AnhSang.rbxm (attribute + hiệu ứng), thông số Lighting còn lại nằm trong attribute
const { $properties: P, ...hieuUng } = SANG, pa = pj.replace('xem.', 'sang.');
fs.writeFileSync(pa, JSON.stringify({ name: 'Map1_AnhSang', tree: { $className: 'Folder', $attributes: { GioTrongNgay: P.ClockTime, DoSang: P.Brightness, MauMoiTruong: { Color3: P.OutdoorAmbient }, MauTrongNha: { Color3: P.Ambient }, MauNang: { Color3: P.ColorShift_Top }, ViDo: P.GeographicLatitude, PhoiSang: P.ExposureCompensation, KieuSang: P.LightingStyle }, ...hieuUng, May } })); rojo(pa, path.join(root, 'art', 'Map1_AnhSang.rbxm'));
