// Trước khi gop-be-mat: đá vụn, cọc nhọn của Map 4 là khối gọt LỒI nên một hộp nhỏ hơn chút là vừa, khỏi chép cả nhà.   node tools/map4/manh-loi.mjs <manh.json>
import fs from 'node:fs'; const f = process.argv[2], a = JSON.parse(fs.readFileSync(f, 'utf8')); let n = 0;
const sua = m => { if (m.l === 'UnionOperation' && Math.max(...m.s) <= 12 && Math.min(...m.s) <= 4.5) { n++; const { g, ...k } = m; return { ...k, l: 0, s: m.s.map(v => v * 0.86) }; } return m; };
fs.writeFileSync(f, JSON.stringify(a.map(m => m.xoa ? { ...m, them: m.them.map(sua) } : sua(m)))); console.log('mảnh lồi đổi ra hộp', n, '/', a.length);
