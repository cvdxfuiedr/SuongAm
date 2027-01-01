// Lưới độ cao đất từ bài chayCao -> src/shared/Map1Cao.luau. node tools/map1/xuat-cao.mjs tmp/autotestchayCao.txt
import fs from 'node:fs';
const hang = [];
for (const l of fs.readFileSync(process.argv[2], 'utf8').split(/\r?\n/)) {
	const m = l.match(/\[AUTOTEST\] CAO (\d+) (.+)$/);
	if (m) hang[+m[1]] = m[2];
}
const n = hang.length;
if (n !== 91 || hang.some((h) => h.length !== n)) throw new Error('lưới thiếu: ' + n + ' hàng, ' + hang.filter((h) => !h || h.length !== 91).length + ' hàng hỏng');
fs.writeFileSync(new URL('../../src/shared/Map1Cao.luau', import.meta.url), `-- TỰ SINH: tools/map1/xuat-cao.mjs. Đừng sửa tay.
-- Độ cao đất Map 1, lưới ${n} x ${n} điểm cách nhau 40 stud từ góc (-1800, -1800). Mỗi ký tự là 1 điểm: mã ký tự - GOC = độ cao. Hàng đi theo z, cột đi theo x.
return { N = ${n}, BUOC = 40, GOC = 70, HANG = {
${hang.map((h) => '\t' + JSON.stringify(h) + ',').join('\n')}
} }
`);
console.log('xong', n);
