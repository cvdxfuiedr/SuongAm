// Đo độ cao thật trong Studio rồi ghi tools/map3/moc-game.json:  node tools/map3/ghi-moc.mjs [XemMap3]
// Giữ nguyên Quai1, So1, Quai2, So2 đã có trong tệp (phiên quái điền). Mốc thêm (hầm, ngắm cảnh, lái buôn) chưa có chỗ thật nên chưa xuất.
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process';
const D = import.meta.dirname, F = path.join(D, 'moc-game.json'), bc = JSON.parse(fs.readFileSync(path.join(D, 'bo-cuc.json'), 'utf8')), cu = fs.existsSync(F) ? JSON.parse(fs.readFileSync(F, 'utf8')) : [];
const ra = execFileSync(process.execPath, [path.join(D, 'dung.mjs'), process.argv[2] ?? 'XemMap3', 'moc'], { encoding: 'utf8', maxBuffer: 1e8 }), cao = ra.match(/@MOC@([^@]+)@HET@/)?.[1].trim().split(/\s+/).map(Number);
if (!cao || cao.length !== bc.diem.length || cao.some(v => !(v < 200))) { console.log(ra); process.exit(1); }
const LOAI = { 'Khổng Lồ Phủ Rêu': 'KhongLoDa', 'Mụ Lưới Chìm': 'MuLuoiChim', 'Kẻ Cầm Đèn Tang': 'CanhMoDen', 'Cá Nuốt Chuông': 'CaNuotChuong', 'Cặp Thợ Lặn': 'CapThoLan' };
const ds = bc.diem.map((d, i) => { const o = { loai: d.loai, ten: d.ten, x: d.x, z: d.z, cao: cao[i], ngap: !!d.ngap }; if (d.loai === 'BossNho' && !(o.Loai = LOAI[d.ten])) throw Error('boss lạ ' + d.ten); const c = cu.find(e => e.ten === d.ten && e.loai === d.loai); for (const k of ['Quai1', 'So1', 'Quai2', 'So2']) if (c?.[k] !== undefined) o[k] = c[k]; return o; });
fs.writeFileSync(F, '[\n' + ds.map(d => '  ' + JSON.stringify(d)).join(',\n') + '\n]\n'); console.log('đã ghi', ds.length, 'mốc'); console.log(ra.split('\n').filter(l => l.startsWith('lệch')).join('\n'));
