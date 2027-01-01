// Vẽ mặt bằng Map 3: hai ảnh cạnh nhau, nước cao và nước rút. Chữ to để đọc trên điện thoại.
import { kc } from './hinh-hoc.mjs';
export function ve({ m, cao }) {
  const N = 1700, W = N * 2, HT = 2330, T = 1620 / 3440, o = [], chu = (t, x, y, co, mau = '#efe6d2', them = '') => `<text x="${x}" y="${y}" font-size="${co}" fill="${mau}" ${them}>${t}</text>`;
  const VIEN = 'text-anchor="middle" font-weight="700" paint-order="stroke" stroke="#0e1210" stroke-width="8" stroke-linejoin="round"';
  o.push(`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${W} ${HT}" width="${W}" height="${HT}" font-family="Segoe UI,Arial,sans-serif"><rect width="${W}" height="${HT}" fill="#161a18"/>`, chu('Map 3: Đầm Chuông Chìm', 50, 84, 66, '#f0dca8', 'font-weight="700"'), chu('Cùng một map, hai mực nước. 3.600 x 3.600 stud, hướng bắc ở trên.', 50, 136, 36, '#b9c1b4'));
  const tam = (CX, thap) => { const CY = 1090, X = v => +(CX + v * T).toFixed(1), Z = v => +(CY + v * T).toFixed(1), P = (p, k) => 'M' + p.map(q => X(q[0]) + ' ' + Z(q[1])).join('L') + (k ? 'Z' : ''), I = 'vien' + thap;
    o.push(`<defs><clipPath id="${I}"><path d="${P(m.vien, 1)}"/></clipPath></defs>`, chu(thap ? 'NGÀY 2: nước rút' : 'NGÀY 1: nước cao', CX, 222, 56, thap ? '#e2c389' : '#8fc7cf', 'text-anchor="middle" font-weight="700"'));
    const MAU = { long: thap ? '#6b5a3c' : '#2c5a63', sau: '#143037', nong: thap ? '#5f5f47' : '#5b8a86', go: '#77755a', de: '#a39a7e', con: '#8d8468' };
    o.push(`<path d="${P(m.vien, 1)}" fill="#4d5a41" stroke="#0a0d0b" stroke-width="14"/><g clip-path="url(#${I})">`);
    for (const t of m.tang) o.push(`<path d="${P(t.vung, 1)}" fill="${MAU[t.loai]}" stroke="${t.loai === 'long' ? (thap ? '#3a2f1f' : '#1b3b42') : '#22271f'}" stroke-width="${t.loai === 'long' ? 0 : 4}"/>`);
    o.push('</g>');
    const duoi = d => d.mat ? d.mat === 'day' : Math.min(d.caoDau, d.caoCuoi) < 0;
    for (const d of m.duong) { if (d.cau || (!thap && duoi(d))) continue; o.push(d.doc ? `<path d="${P(d.diem)}" fill="none" stroke="${duoi(d) ? '#e6a65c' : '#d8cda9'}" stroke-width="${d.rong * T}"/>` : `<path d="${P(d.diem)}" fill="none" stroke="${d.mat === 'day' ? '#b59c6c' : d.mat === 'nong' ? '#dfe3c4' : d.mat === 'de' ? '#d6ccaa' : '#a9a184'}" stroke-width="${Math.max(4, d.rong * T * 0.7)}" stroke-linecap="round" stroke-linejoin="round" opacity="0.8"/>`); }
    for (const d of m.duong.filter(d => d.cau)) o.push(`<path d="${P(d.diem)}" stroke="#20160e" stroke-width="${d.rong * T + 5}"/><path d="${P(d.diem)}" stroke="#c98f52" stroke-width="${d.rong * T}" stroke-dasharray="5 2"/>`);
    o.push(`<path d="${P(m.nhaTho.vung, 1)}" fill="${thap ? '#8a8378' : '#3b6a73'}" stroke="${thap ? '#e8e0cf' : '#7fb0b8'}" stroke-width="4" ${thap ? '' : 'stroke-dasharray="9 7"'}/>`);
    for (const d of m.noi) if (thap || !d.ngap) o.push(`<circle cx="${X(d.x)}" cy="${Z(d.z)}" r="6" fill="${d.mai ? '#e58b8b' : '#d9d2bd'}" stroke="#161a18" stroke-width="2"/>`);
    for (const d of m.diem) { if (!thap && d.ngap) continue; const x = X(d.x), y = Z(d.z);
      if (d.loai === 'SanBoss') o.push(`<circle cx="${x}" cy="${y}" r="${150 * T}" fill="#7e2b2b" fill-opacity="0.55" stroke="#f0b7a0" stroke-width="5"/>`, chu(d.ten, x, y + 9, 27, '#ffe9dd', VIEN));
      if (d.loai === 'Trai') o.push(`<path d="M${x} ${y - 13}l13 23h-26Z" fill="${d.ngap ? '#ffb347' : '#e8d9a8'}" stroke="#161a18" stroke-width="3"/>`);
      if (d.loai === 'NhaNguyen') o.push(`<path d="M${x} ${y - 15}v30M${x - 10} ${y - 5}h20" stroke="#161a18" stroke-width="11"/><path d="M${x} ${y - 15}v30M${x - 10} ${y - 5}h20" stroke="#bfe3f2" stroke-width="6"/>`);
      if (d.loai === 'XuatPhat') o.push(`<circle cx="${x}" cy="${y}" r="15" fill="#6fcf7c" stroke="#161a18" stroke-width="4"/>`);
      if (d.loai === 'BossNho') o.push(`<path d="M${x} ${y - 18}l18 18-18 18-18-18Z" fill="#d6473c" stroke="#fff" stroke-width="3"/>`); }
    const cho = { 'Nhà Thờ Chìm': [0, 72], 'Phố Chìm': [0, -48], 'Hố Chuông': [-10, 52], 'Nghĩa Địa Thuyền Tang': [0, -52] };
    m.khu.forEach((k, i) => { const [a, b] = cho[k.ten] || [0, k.r * T * 0.75], x = X(k.x) + a, y = Z(k.z) + b; if (!cho[k.ten]) o.push(`<circle cx="${X(k.x)}" cy="${Z(k.z)}" r="${k.r * T}" fill="none" stroke="#efe6d2" stroke-width="3" stroke-dasharray="10 8" opacity="0.6"/>`); o.push(chu(k.ten, x, y, 32, '#fff4d8', VIEN)); }); };
  tam(N / 2, false); tam(N * 1.5, true);
  // chú giải
  const y0 = 1990, G = [['#4d5a41', 'Đất khô, cao 8'], ['#a39a7e', 'Đê, cao 26'], ['#8d8468', 'Cồn, mái nhà: khô cả hai ngày'], ['#2c5a63', 'Lòng chìm: ngày 1 ngập'], ['#6b5a3c', 'Lòng chìm: ngày 2 lộ ra'], [process.argv.includes('--cu') ? '#143037' : '#5b8a86', process.argv.includes('--cu') ? 'Rãnh sâu: luôn phải qua cầu' : 'Nước nông: lội qua được cả hai ngày'], ['#c98f52', 'Cầu gỗ, lối trên mái'], ['#e6a65c', 'Dốc lên xuống đáy']];
  G.forEach(([c, t], i) => { const x = 50 + (i % 4) * 830, y = y0 + Math.floor(i / 4) * 62; o.push(`<rect x="${x}" y="${y - 30}" width="44" height="36" rx="5" fill="${c}" stroke="#efe6d2" stroke-width="2"/>`, chu(t, x + 60, y, 34)); });
  const K = [[`<circle cx="22" cy="-12" r="19" fill="#7e2b2b" stroke="#f0b7a0" stroke-width="4"/>`, '6 sân boss'], [`<path d="M22 -30l18 18-18 18-18-18Z" fill="#d6473c" stroke="#fff" stroke-width="3"/>`, '5 boss nhỏ'], [`<path d="M22 -27l15 27h-30Z" fill="#e8d9a8"/>`, 'Trại quái'], [`<path d="M22 -27l15 27h-30Z" fill="#ffb347"/>`, 'Trại dưới đáy'], [`<path d="M22 -30v34M10 -18h24" stroke="#bfe3f2" stroke-width="7"/>`, 'Miếu'], [`<circle cx="22" cy="-12" r="15" fill="#6fcf7c"/>`, 'Chỗ xuất phát'], [`<circle cx="22" cy="-12" r="8" fill="#e58b8b"/>`, 'Ổ phi tiêu'], [`<circle cx="22" cy="-12" r="8" fill="#d9d2bd"/>`, 'Chỗ nhỏ']];
  K.forEach(([h, t], i) => { const x = 50 + (i % 4) * 830, y = y0 + 140 + Math.floor(i / 4) * 62; o.push(`<g transform="translate(${x} ${y})">${h}</g>`, chu(t, x + 60, y, 34)); });
  const s = m.do; o.push(chu(`Máy đo: lòng chìm chiếm ${s.phanTramNgap}% map. Nước dâng, chỗ xa nhất chạy ${s.leoKho[1].replace('.', ',')} là tới chỗ khô. Nhà Thờ Chìm: ngày 1 ngập hẳn (nét đứt), ngày 2 mới vào được.`, 50, y0 + 290, 34, '#b9c1b4'));
  o.push('</svg>'); return o.join('\n');
}
