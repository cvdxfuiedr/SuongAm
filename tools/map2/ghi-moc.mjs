// chạy phần moc trong Studio rồi ghi danh sách rương, chuông, lái buôn ra tools/map2/moc.json:  node tools/map2/ghi-moc.mjs [tên cửa sổ]
import { execFileSync } from 'node:child_process'; import { writeFileSync } from 'node:fs'; import { join } from 'node:path';
const ra = execFileSync(process.execPath, [join(import.meta.dirname, 'dung.mjs'), process.argv[2] ?? 'XemMap2', 'moc'], { encoding: 'utf8', maxBuffer: 1e8 });
const js = ra.match(/@MOC@([^@]+)@HET@/)?.[1]; if (!js) { console.log(ra); process.exit(1); } // bản gọn, vì Studio cắt chữ in ra quá dài
const dem = {}, TEN = { L: ['LaiBuon', 'Lái buôn'], G: ['LaiBuonRong', 'Lái buôn đi rong'], C: ['TruChuong', 'Trụ chuông'], R: ['Ruong', 'Rương'] };
const ds = js.trim().split(/\s+/).map(s => { const [l, x, z, cao, bac, k] = s.split(','); dem[l] = (dem[l] ?? 0) + 1; const d = { loai: TEN[l][0], ten: TEN[l][1] + ' ' + dem[l], x: +x, z: +z, cao: +cao }; if (l === 'R') { d.Bac = +bac; d.Kieu = k === 'q' ? 'quy' : 'go'; } return d; });
writeFileSync(join(import.meta.dirname, 'moc.json'), '[\n' + ds.map(d => '  ' + JSON.stringify(d)).join(',\n') + '\n]\n'); console.log(ra.replace(/@MOC@[^@]+@HET@/, '')); console.log('đã ghi', ds.length, 'mốc', JSON.stringify(dem));
