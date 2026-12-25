// Sinh art/AmThanh.rbxm: nhạc nền + tiếng. File đã có thì BỎ QUA; cờ --lam-lai thì ghi đè (mất hết đồ sửa tay).
// Chạy: node tools/tao-am-thanh.mjs [--lam-lai] [--ra <file khác>]      Tên khai ở ArtNames.AM_THANH, cách dùng ở src/client/AmThanh.luau.
// Mọi id là âm thanh miễn phí, công khai của đối tác Roblox trong Creator Store: APM Music (nhạc), Pro Sound Effects (tiếng). Nguồn từng id: docs/am-thanh.md.
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
const root = path.resolve(import.meta.dirname, '..'), tmp = path.join(root, 'tmp', 'am-thanh'), arg = process.argv.slice(2);
const out = arg.includes('--ra') ? path.resolve(arg[arg.indexOf('--ra') + 1]) : path.join(root, 'art', 'AmThanh.rbxm');
if (fs.existsSync(out) && !arg.includes('--lam-lai')) { console.log('BỎ QUA (đã có):', out); process.exit(0); }

// độ to gốc của từng id, đo bằng PlaybackLoudness trong Studio (dòng TIENG của autotest tranAm). Âm lượng = độ to muốn nghe / độ to gốc, để tiếng nào cũng đúng tầm
const DO_TO = {
  1836741977: 67, 1841595210: 111, 1837925624: 93, 1838626031: 305, 1838623501: 267, 1837990471: 62, 1837460339: 112, 1838822368: 279, 9114161835: 47, 9114161032: 98,
  9119750035: 74, 9120742716: 379, 9114162620: 55, 9119746592: 614, 9119746598: 495, 9119746751: 460, 9119028721: 592, 9119073329: 245, 9116669163: 138, 9119072660: 700,
  9119072674: 428, 9113157481: 357, 9113525391: 290, 9113530386: 109, 9113470178: 351, 9120770377: 340, 9120771062: 204, 9114171955: 113, 9125635426: 176,
  9125635430: 288, 9116224196: 166, 9113161146: 605, 9114036511: 693, 9116673915: 781, 9118720383: 488, 9113161857: 570, 9114447022: 116, 9116427328: 287,
  9113716768: 150, 9119076600: 373, 9117986194: 530, 9119076604: 214, 9113804189: 180, 9120826764: 470, 9120123414: 112, 9120790555: 179, 9125467848: 118,
  9114352428: 87, 9113985604: 122, 9114590297: 168, 9120788662: 85, 9113980319: 196, 9116477065: 352, 9116476844: 304, 9113764330: 621, 9125434858: 95, 9125703162: 112,
  9114592102: 174, 9117988736: 210, 9120802003: 218, 9113169562: 141, 9114630421: 151, 9125484367: 389, 9116312246: 118, 9113470969: 286, 9113482032: 87,
  9120881884: 216, 9113803218: 78, 9113849011: 141, 9113157070: 728, 9125641284: 177, 15675032796: 46, 9118835414: 78,
};
const am = (n, muon) => Math.min(3.5, Math.max(0.05, Math.round(muon / (DO_TO[n] ?? 150) * 100) / 100));

// tên: [ id, độ to muốn nghe ]
export const NHAC = {
  NhacSanh: [1836741977, 35], NhacNgay: [1841595210, 35], NhacSuong: [1837925624, 45], NhacBoss: [1838626031, 70],
  NhacBoss2: [1838623501, 85], NhacTrai: [1837990471, 35], NhacThang: [1837460339, 60], NhacThua: [1838822368, 55],
};
// tên: [ id hoặc [id, id...] (nhiều id thì mỗi lần phát bốc một), độ to muốn nghe, tốc độ, tầm nghe ]. Trùng tên hiệu ứng trong art/HieuUng*.rbxm thì thay tiếng của hiệu ứng đó
export const TIENG = {
  // đòn của người chơi
  VungNhe: [[9114161835, 9114161032, 9119750035], 45, 1, 70], VungNang: [[9120742716, 9114162620], 80, 0.9, 80],
  TrungDon: [[9119746592, 9119746598, 9119746751], 160, 1, 90], KetLieu: [9119028721, 260, 0.9, 130],
  DoThuong: [[9119073329, 9116669163], 130, 1, 90], DoChuan: [[9119072660, 9119072674], 260, 1.1, 120], VoThe: [9113157481, 220, 0.9, 90],
  TrungMinh: [[9113525391, 9113530386], 170, 1, 70], NgaXuong: [9113470178, 170, 1, 80], Ne: [[9120770377, 9120771062], 70, 1.1, 50],
  UongBinh: [9114171955, 80, 1, 40], HoiMau: [9125635426, 70, 1.1, 60], CuuDay: [9125635430, 110, 1, 90], ChieuDay: [9116224196, 120, 0.8, 40], BanCung: [9113161146, 110, 1.15, 100],
  // kỹ năng (KN) và chiêu cuối (CC) của 4 nhân vật
  KN_TienPhong: [9114036511, 140, 1.1, 120], CC_TienPhong: [9116673915, 220, 0.8, 140], KN_ThoSan: [9118720383, 140, 1.1, 80], CC_ThoSan: [9113161857, 220, 0.85, 140],
  KN_ThoKhacAn: [9114447022, 140, 1, 90], CC_ThoKhacAn: [9116427328, 220, 0.9, 140], KN_KichSi: [9113716768, 90, 1.3, 80], CC_KichSi: [9119076600, 220, 0.8, 140],
  NoAn: [9117986194, 200, 1.1, 120],
  // boss: Gio_ lúc bắt đầu giơ đòn, BaoDon 0,45 giây trước khi trúng, Gam_ lúc hiện ra và sang pha
  BaoDon: [9119076604, 260, 1.5, 200],
  Gio_KeGacChuong: [9113804189, 170, 0.7, 180], Gio_CoThuTro: [9120826764, 170, 0.7, 180], Gio_NuHoangGuong: [9120123414, 170, 1.2, 180], Gio_CapChoXich: [9120790555, 170, 0.9, 180], Gio_MeDamLay: [9125467848, 170, 0.8, 180],
  Gam_KeGacChuong: [9114352428, 260, 1, 260], Gam_CoThuTro: [9113985604, 260, 0.8, 260], Gam_NuHoangGuong: [9114590297, 260, 0.7, 260], Gam_CapChoXich: [9120788662, 260, 0.85, 260], Gam_MeDamLay: [9113980319, 260, 0.8, 260],
  SongDat: [[9116477065, 9116476844], 220, 1, 180], TuXich: [[9113764330, 9125434858], 150, 1, 150], BunNo: [9125703162, 180, 0.7, 150], GuongVo: [9114592102, 150, 1, 150], LuaRoi: [9117988736, 170, 0.9, 150], ReNo: [9120802003, 190, 0.8, 150],
  BossChem: [9120742716, 170, 0.65, 150], HienRa: [9120123414, 100, 0.8, 150], TanBien: [9113169562, 90, 0.8, 150], Choang: [9114630421, 160, 1.2, 160], BossChet: [9125484367, 320, 0.9, 260],
  // quái, đồ, giao diện
  QuaiGio: [9116312246, 110, 1.2, 80], QuaiChet: [[9113470969, 9113482032], 90, 1, 80],
  MoRuong: [9120881884, 110, 1, 70], CauNguyen: [9113803218, 80, 1.2, 90], ThapChuong: [9113803218, 110, 0.8, 200], MuaDo: [9113849011, 80, 1, 60], NhatDo: [9113157070, 70, 1.3, 60], LenCap: [9125641284, 120, 1, 90],
  NutBam: [15675032796, 45, 1, 0], MoBang: [9118835414, 40, 1, 0],
};
const id = n => `rbxassetid://${n}`;
const nhac = ([n, v]) => ({ $className: 'Sound', $properties: { SoundId: id(n), Volume: am(n, v), Looped: true } });
const mot = (n, v, sp, far) => ({ $className: 'Sound', $properties: { SoundId: id(n), Volume: am(n, v), PlaybackSpeed: sp, RollOffMode: 'InverseTapered', RollOffMinDistance: 12, RollOffMaxDistance: far || 100 } });
const tieng = ([n, ...o]) => Array.isArray(n) ? Object.assign({ $className: 'Folder' }, ...n.map((x, i) => ({ [i + 1]: mot(x, ...o) }))) : mot(n, ...o);
const each = (t, f) => Object.assign({ $className: 'Folder' }, ...Object.entries(t).map(([k, v]) => ({ [k]: f(v) })));

const src = fs.readFileSync(path.join(root, 'src/shared/ArtNames.luau'), 'utf8');
for (const [k, t] of [['NHAC', NHAC], ['TIENG', TIENG]]) {
  const names = src.match(new RegExp(`\\n\\t${k} = \\{([^}]*)\\}`))[1].match(/\w+/g);
  const lech = names.filter(n => !t[n]).concat(Object.keys(t).filter(n => !names.includes(n)));
  if (lech.length) throw new Error('Tên lệch với ArtNames.AM_THANH: ' + lech.join(', '));
}
fs.mkdirSync(tmp, { recursive: true });
const pj = path.join(tmp, 'AmThanh.project.json');
fs.writeFileSync(pj, JSON.stringify({ name: 'AmThanh', tree: { $className: 'Folder', Nhac: each(NHAC, nhac), Tieng: each(TIENG, tieng) } }));
execFileSync('D:/tools/rojo/rojo.exe', ['build', pj, '-o', out], { stdio: 'inherit' });
console.log(Object.keys(NHAC).length, 'bản nhạc,', Object.keys(TIENG).length, 'tiếng ->', out);
