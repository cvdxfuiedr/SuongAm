// Gói dữ liệu gửi cho máy khách SAU khi cát đã đổi có đúng không: node tools/map5/thu-vao-muon.mjs XemMap5
// Cát phường 1 dâng xong (lượt a) hoặc đang dở (lượt b) thì rút cả nhóm khỏi máy khách rồi gửi lại từ đầu, sau đó mới đưa nhân vật tới phường (đồ vui1 lúc này mới được nạp). So mặt cát hai bên.
// Giới hạn: chưa phải người thứ hai vào thật, vì không mở thêm Studio.
import { noi, ngu, doc } from './studio.mjs'
const m = await noi(process.argv[2]), Q = 'local t = workspace.Map5.CatVui["1"]:GetChildren() local a, b = 1e9, -1e9 for _, p in t do a = math.min(a, p.Position.Y + 4) b = math.max(b, p.Position.Y + 4) end local v = workspace.Map5:FindFirstChild("vui1") v = v and v:FindFirstChildWhichIsA("BasePart", true) return ("%d tấm, mặt %.2f tới %.2f, vùi %s, đồ lúc vùi: %s"):format(#t, a, b, tostring(workspace.Map5.CatVui["1"]:GetAttribute("Vui")), if v then (if v.CanCollide then "hiện, chặn" else "ẩn") else "chưa nạp")'
const so = async ten => { const [s, k] = await Promise.all([m.may('Server', Q), m.may('Client', Q)]); console.log(`${ten}\n  máy chủ   ${s}\n  máy khách ${k}`) }
try { for (const giay of [1, 24]) { await m.choi(); await so(`== dâng trong ${giay} giây; trước khi dâng`)
  await m.may('Server', `task.spawn(function() local PHUONG, VUI, GIAY, NHIP = 1, true, ${giay}, 30\n${doc('doi-cat.luau')}\nend)`); await ngu(giay > 1 ? 9000 : 3000)
  console.log('gửi lại, máy khách đang có', await m.may('Client', 'return tostring(workspace.Map5:FindFirstChild("CatVui"))'), '-> rút ->', await m.may('Server', 'local c = workspace.Map5.CatVui c.Parent = game.ServerStorage task.wait(1) return "xong"') && await m.may('Client', 'return tostring(workspace.Map5:FindFirstChild("CatVui"))')); await m.may('Server', 'game.ServerStorage.CatVui.Parent = workspace.Map5 game.Players:GetPlayers()[1].Character:PivotTo(CFrame.new(860, 8, -690))'); await ngu(2500); await so('sau khi gửi lại'); if (giay > 1) { await ngu(14000); await so('dâng xong') }
  await m.thoi(); await ngu(3000) }
} catch (e) { console.log('LỖI', e.message); await m.thoi() } m.xong(); process.exit(0)
