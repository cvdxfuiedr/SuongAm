// Vẽ hình mặt cắt Map 5. Chạy: node docs/anh-map5/ve-mat-cat.mjs (ra mat-cat.svg cùng thư mục)
import { writeFileSync } from 'node:fs'
const W = 1600, H = 1290, o = []
const a = s => o.push(s)
const T = (x, y, s, size = 17, c = '#e9e4da', an = 'start', b = false) => a(`<text x="${x}" y="${y}" font-size="${size}" fill="${c}" text-anchor="${an}"${b ? ' font-weight="700"' : ''}>${s}</text>`)
const P = (p, f, st = 'none', w = 0) => a(`<polygon points="${p.map(q => q.map(v => Math.round(v)).join()).join(' ')}" fill="${f}" stroke="${st}" stroke-width="${w}"/>`)
const L = (x1, y1, x2, y2, c, w = 2, ex = '') => a(`<line x1="${x1}" y1="${y1}" x2="${x2}" y2="${y2}" stroke="${c}" stroke-width="${w}" ${ex}/>`)
const R = (x, y, w, h, f, ex = '') => a(`<rect x="${x}" y="${y}" width="${w}" height="${h}" fill="${f}" ${ex}/>`)
const MAU = ['#9fb0c0', '#e0ad45', '#e0702f', '#c2393b', '#58a6d8'], DA = '#2f2c31', NET = '#57525a', XAM = '#a9a39a', SANG = '#e9e4da'
let h0 = 4; const rnd = (u, v) => { h0 = h0 * 48271 % 2147483647; return u + (v - u) * h0 / 2147483647 }
a(`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${W} ${H}" width="${W}" height="${H}" font-family="Segoe UI, Arial, sans-serif">`)
R(0, 0, W, H, '#15151a')
T(40, 46, 'Map 5: Mỏ Đáy Lửa, hướng A nhìn cắt ngang', 28, SANG, 'start', true)
T(40, 74, 'Hình phác để dễ hình dung, không phải mặt bằng. Chiều cao kéo giãn gần 4 lần so với chiều ngang.', 16, XAM)
// --- mặt cắt: s = stud tính từ tâm hố, h = độ cao
const X = s => 690 + s * 0.36, Y = h => 330 - h * 1.35
const bac = [[0, -1700, -1130], [-50, -1130, -720], [-100, -720, -320], [-150, -320, 320], [-100, 320, 720], [-50, 720, 1130], [0, 1130, 1300]]
P([[X(-1700), Y(-262)], ...bac.flatMap(([h, u, v]) => [[X(u), Y(h)], [X(v), Y(h)]]), [X(1330), Y(70)], [X(1560), Y(165)], [X(1850), Y(120)], [X(2130), Y(180)], [X(2420), Y(60)], [X(2420), Y(-262)]], DA, NET, 2)
L(X(318), Y(-150), X(1295), Y(-200), '#9fd0f0', 4, 'stroke-dasharray="12 7"') // đáy khe nứt từ Đáy vào hang
P([[X(1290), Y(-200)], [X(1290), Y(-100)], [X(1420), Y(-75)], [X(1700), Y(-56)], [X(2000), Y(-60)], [X(2260), Y(-85)], [X(2330), Y(-200)]], '#10202f', '#3d6f93', 2)
for (let i = 0; i < 46; i++) {
  const s = rnd(1450, 2240), t = -60 - Math.abs(s - 1850) / 400 * 20 - rnd(1, 7), l = rnd(5, 16)
  P([[X(s) - 3, Y(t)], [X(s) + 3, Y(t)], [X(s), Y(t - l)]], ['#8fd4ff', '#b9a6ff', '#d8f1ff'][i % 3])
}
for (const [h, u, v] of bac) L(X(u), Y(h), X(v), Y(h), MAU[-h / 50], 6)
L(X(1290), Y(-200), X(2330), Y(-200), MAU[4], 6)
for (const s of [-160, 160]) R(X(s - 45), Y(-150) - 3, 32, 16, '#ff7a1e')
P([[X(-95), Y(-150)], [X(-70), Y(-40)], [X(-38), Y(20)], [X(-38), Y(95)], [X(38), Y(95)], [X(38), Y(20)], [X(70), Y(-40)], [X(95), Y(-150)]], '#4a3a38', '#8a5a46', 2)
R(X(-26), Y(-122), 19, 24, '#ffb04a'); R(X(-20), Y(-50), 14, 16, '#ff8a3a')
T(X(0), Y(95) - 28, 'Lò Rèn Mẹ', 17, '#ffc58a', 'middle', true); T(X(0), Y(95) - 9, 'thấy từ mọi bậc', 14, '#c9a58a', 'middle')
for (const [x, h] of [[1130, 0], [720, -50], [320, -100]]) for (const d of [-1, 1]) L(X(d * x), Y(h), X(d * (x - 115)), Y(h - 50), SANG, 4)
// thang dài
const xt = X(1400)
R(xt - 9, Y(0) - 6, 18, Y(-75) - Y(0) + 6, '#0c0c10', 'stroke="#58a6d8" stroke-width="1.5"')
P([[X(1300), Y(0) - 3], [X(1300), Y(32)], [X(1450), Y(32)], [X(1450), Y(0) - 3]], '#15151a', '#58a6d8', 1.5)
L(xt, Y(-75), xt, Y(-200), '#58a6d8', 2, 'stroke-dasharray="5 5"'); R(xt - 12, Y(-130), 24, 18, '#d8b070', 'stroke="#fff"')
T(X(1190), Y(0) - 92, 'Thang dài', 16, '#9fd0f0', 'middle', true); T(X(1190), Y(0) - 73, 'khoảng 11 giây', 14, '#9fd0f0', 'middle')
L(X(1230), Y(0) - 64, X(1330), Y(20), '#9fd0f0', 1.5)
// sân boss
const san = (s, h, c = '#fff') => L(X(s - 150), Y(h) + 11, X(s + 150), Y(h) + 11, c, 5)
san(-1400, 0); san(-925, -50); san(520, -100); san(1900, -200, '#ffd54a')
L(X(1900), Y(-78), X(1900), Y(-112), '#ff8a3a', 3); P([[X(1880), Y(-110)], [X(1920), Y(-110)], [X(1900), Y(-132)]], '#ff8a3a')
T(X(1930), Y(-120), 'trùm rơi như sao', 14, '#ffb27a')
T(X(-1690), Y(0) - 14, '1. Miệng Hố', 18, MAU[0], 'start', true)
T(X(-985), Y(-50) - 14, '2. Bậc Ray', 18, MAU[1], 'start', true)
T(X(-580), Y(-100) - 14, '3. Bậc Lò', 18, MAU[2], 'start', true)
T(X(0), Y(-150) + 40, '4. Đáy Lửa', 18, '#e8696b', 'middle', true)
T(X(1810), Y(-200) + 42, '5. Trời Dưới Đáy: hang rộng, trần tinh thể', 18, MAU[4], 'middle', true)
for (const h of [0, -50, -100, -150, -200]) T(66, Y(h) + 5, h, 14, XAM, 'end')
T(20, Y(40), 'cao (stud)', 13, XAM)
T(X(1845), Y(50), 'núi rỗng, không ai lên được', 15, XAM, 'middle')
T(X(800), Y(-150) + 68, 'Khe Nứt hở trời, đi bộ vào hang', 14, '#9fd0f0', 'middle')
let y = 722
R(40, y - 11, 34, 5, '#fff'); T(84, y - 3, 'sân boss', 15); R(180, y - 11, 34, 5, '#ffd54a'); T(224, y - 3, 'sân trùm', 15)
L(325, y - 2, 355, y - 16, SANG, 4); T(365, y - 3, 'dốc đi bộ', 15); R(470, y - 17, 30, 14, '#ff7a1e'); T(510, y - 3, 'rãnh dung nham: chỉ ở đáy, không chắn đường chính', 15)
L(40, 745, W - 40, 745, '#3a363d', 1)
// --- nhìn từ trên
T(40, 780, 'Hướng A nhìn từ trên', 19, SANG, 'start', true)
const k = 0.113, U = x => 262 + x * k, V = z => 1012 + z * k
R(U(-1800), V(-1800), 3600 * k, 3600 * k, '#4a525b', `stroke="${MAU[0]}" stroke-width="2"`)
for (const [r, c] of [[1130, MAU[1]], [720, MAU[2]], [320, MAU[3]]]) a(`<circle cx="${U(-300)}" cy="${V(300)}" r="${r * k}" fill="${c}" stroke="#15151a" stroke-width="2"/>`)
a(`<circle cx="${U(-300)}" cy="${V(300)}" r="9" fill="#3a2a28" stroke="#ffb04a" stroke-width="2"/>`)
P([[U(520), V(-1620)], [U(1640), V(-1680)], [U(1720), V(-700)], [U(1100), V(-560)], [U(560), V(-720)]], MAU[4], '#d8f1ff', 2)
L(U(-60), V(90), U(640), V(-760), '#15151a', 15); L(U(-60), V(90), U(640), V(-760), '#9fd0f0', 10)
T(U(1120), V(-1080), 5, 26, '#0d1c29', 'middle', true)
T(U(-1500), V(-1400), 1, 26, '#fff', 'middle', true); T(U(-1225), V(370), 2, 24, '#15151a', 'middle', true); T(U(-820), V(370), 3, 24, '#15151a', 'middle', true); T(U(-300), V(540), 4, 20, '#fff', 'middle', true)
T(262, 1246, 'Không tầng nào nằm đè tầng nào,', 15, XAM, 'middle'); T(262, 1266, 'nên bản đồ nhỏ vẫn đọc được', 15, XAM, 'middle')
// --- B, C
const khung = (x, t, d) => { R(x, 765, 500, 505, '#1b1b21', 'stroke="#3a363d"'); T(x + 20, 800, t, 19, SANG, 'start', true); d.forEach((s, i) => T(x + 20, 1226 + i * 22, s, 15, '#c9c3b9')) }
khung(540, 'Hướng B: Ba Tầng Chồng', ['Ba sàn đè lên nhau. Cảm giác sâu nhất,', 'nhưng dễ lạc và phải viết lại nhiều code nhất.'])
;[[MAU[0], 880], [MAU[1], 1010], [MAU[3], 1140]].forEach(([c, h], i) => {
  R(570, h, 440, 6, c); R(570, h + 6, 440, 14, DA)
  T(585, h - 12, ['Tầng trên', 'Tầng giữa', 'Tầng đáy'][i], 15, i == 2 ? '#e8696b' : c)
  if (i < 2) for (const x of [600, 980]) R(x, h + 20, 12, 110, NET)
  if (i < 2) { R(720 + i * 120, h - 1, 60, 22, '#1b1b21'); L(720 + i * 120, h + 2, 780 + i * 120, h + 128, SANG, 4) }
})
khung(1065, 'Hướng C: Chuỗi Hang', ['Các hang nằm cạnh nhau, nối bằng hầm ray.', 'Dễ làm nhất, nhưng kín bức và ít thấy độ sâu.'])
L(1206, 1002, 1250, 1020, SANG, 9); L(1356, 1020, 1400, 1002, SANG, 9)
;[[1090, 1010], [1240, 1028], [1390, 1010]].forEach(([x, q], i) => { P([[x, q], [x + 8, q - 70], [x + 45, q - 115], [x + 85, q - 105], [x + 112, q - 60], [x + 126, q]], '#10202f', NET, 2); R(x, q - 3, 126, 6, [MAU[1], MAU[2], MAU[4]][i]) })
T(1315, 1080, 'Hầm ray hẹp: cả đội và vòng sương', 15, XAM, 'middle'); T(1315, 1102, 'cùng dồn vào một chỗ', 15, XAM, 'middle')
a('</svg>')
writeFileSync(new URL('mat-cat.svg', import.meta.url), o.join('\n'))
