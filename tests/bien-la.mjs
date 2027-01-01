// Tìm biến dùng mà quên khai (kiểu Theme, Lang quên require): lỗi này biên dịch vẫn qua, chỉ chết lúc chạy trong game.
// Chạy: node tests/bien-la.mjs
import { execFileSync } from 'node:child_process';
import { readdirSync } from 'node:fs';
const LUAU = process.env.LUAU_COMPILE || 'D:/tools/luau/luau-compile.exe';
const CO = new Set(`game script workspace task math table string os Vector3 Vector2 CFrame Color3 UDim2 UDim Enum Instance print warn error pcall xpcall require ipairs pairs next select type typeof tostring tonumber setmetatable getmetatable assert debug coroutine bit32 buffer utf8 Random Ray RaycastParams OverlapParams TweenInfo NumberSequence NumberSequenceKeypoint ColorSequence ColorSequenceKeypoint NumberRange Rect Font tick time rawget rawset rawequal unpack _G shared Region3 DateTime PhysicalProperties BrickColor vector gcinfo UserSettings`.split(' '));
// tools/map1, map2, map3, tools/mau-d là mẩu lệnh dựng map, được dán chung với thư viện rồi mới chạy: đứng một mình thì chắc chắn thiếu biến, không phải code game
// kiem-be-mat, kiem-dam, kiem-dam-het, dam-tim-cho: cũng vậy, file .mjs cùng tên (hoặc người chạy) nối biến vào đầu
const MAU = /^tools\/(map\d|mau-d)\/|^tools\/(kiem-be-mat|kiem-dam|kiem-dam-het|dam-tim-cho)\.luau$/;
const files = ['src', 'tools'].flatMap(d => readdirSync(d, { recursive: true }).filter(f => f.endsWith('.luau')).map(f => `${d}/${f}`.replaceAll('\\', '/')).filter(f => !MAU.test(f)));
let hong = 0, dem = 0;
for (const f of files) {
	const out = execFileSync(LUAU, ['--text', '-O0', f], { encoding: 'utf8', maxBuffer: 1 << 28 });
	const la = new Set();
	for (const m of out.matchAll(/(?:GETGLOBAL|GETIMPORT)[^\n[]*\[['"]?([A-Za-z_]\w*)/g)) { dem++; if (!CO.has(m[1])) la.add(m[1]); }
	if (la.size) { hong++; console.log(`FAIL ${f}: chưa khai ${[...la].join(', ')}`); }
}
// không đọc được dòng nào thì bài này không kiểm gì cả
const ok = !hong && dem > 1000;
console.log(`${ok ? 'PASS' : 'FAIL'} ${files.length} file, ${dem} chỗ gọi biến chung, ${hong} file dùng biến chưa khai`);
process.exit(ok ? 0 : 1);
