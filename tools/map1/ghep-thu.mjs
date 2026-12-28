// Ghép Map 1 (đất + Map1, đã chạy phần co-quan và lưu) vào place test để chơi thử cơ quan với code game thật:
//   node tools/map1/ghep-thu.mjs <place Map 1.rbxlx> <place test.rbxlx>        ghi đè place test
import fs from 'node:fs';
const [map, test] = process.argv.slice(2), m = fs.readFileSync(map, 'utf8'); let t = fs.readFileSync(test, 'utf8');
const lay = dau => { const i = m.indexOf(dau); if (i < 0) throw Error('không thấy ' + dau.trim()); return m.slice(i, m.indexOf('\n\t\t</Item>', i) + 11); };
if (!m.includes('CoQuan_CuaTat')) console.log('CHÚ Ý: thẻ cơ quan không thấy ở dạng chữ, chắc nằm trong Tags mã hóa');
const vat = lay('\n\t\t<Item class="Terrain"') + lay('\n\t\t<Item class="Model"'), chuoi = m.slice(m.indexOf('\t<SharedStrings>'), m.indexOf('</SharedStrings>') + 16);
const w = t.indexOf('\n  </Item>', t.indexOf('<Item class="Workspace"')); if (w < 0) throw Error('place test lạ');
t = t.slice(0, w) + vat + t.slice(w);
// script thời tiết của map (phần thoi-tiet) nằm trong StarterPlayerScripts, chép theo để thử chung
const tt = m.match(/\n\t*<Item class="LocalScript"[^>]*>(?:(?!<\/Item>)[\s\S])*?<string name="Name">ThoiTiet<\/string>[\s\S]*?<\/Item>/);
if (tt) { const i = t.indexOf('<Item class="StarterPlayerScripts"'), j = t.indexOf('</Properties>', i) + 13; t = t.slice(0, j) + tt[0] + t.slice(j); } console.log('thời tiết:', tt ? 'có' : 'không');
if (t.includes('<SharedStrings>')) throw Error('place test đã có SharedStrings');
fs.writeFileSync(test, t.replace(/<\/roblox>\s*$/, () => chuoi + '\n</roblox>\n')); console.log('đã ghép', (t.length / 1e6).toFixed(0), 'MB');
