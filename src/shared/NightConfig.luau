-- Đêm nào gặp boss nào. hp: nhân vào máu gốc của boss (sau đó mới nhân theo số người).
-- who: chỉ số người farm vừa phải lúc vào đêm đó. Boss cân theo số này (tests/boss.spec.luau), kinh tế trận nhắm tới số này (tests/tran.spec.luau).
-- Map lớn (bước 9): đi được nhiều chỗ hơn nên đồ tốt sớm hơn, sát thương vào đêm cao hơn bản cũ 25-45%. Máu boss nhân đúng chừng đó, trận vẫn dài và khó như cũ.
-- list: những boss có thể gặp đêm đó, boss là con mặc định (mô phỏng và kinh tế trận dùng con này).
-- MAP: map khác Map 1 (thuộc tính MapSo của workspace) có danh sách riêng cho đêm nào thì ghi ở đây, không ghi thì dùng danh sách chung.
local N = {
	{ boss = "KeGacChuong", list = { "KeGacChuong", "CapChoXich" }, hp = 1.6, who = { hpMax = 417, dmg = 1.85, flasks = 4 } },
	{ boss = "CoThuTro", list = { "CoThuTro", "QuyDaBao" }, hp = 1.47, who = { hpMax = 510, dmg = 2.8, flasks = 5 } },
	{ boss = "NuHoangGuong", list = { "NuHoangGuong", "MeDamLay", "VuaSuong", "LaoTuong" }, hp = 1.27, who = { hpMax = 590, dmg = 3.05, flasks = 5 } },
}

N.MAP = { [2] = { [3] = { "ChuaNaiBaBong" } }, [3] = { [2] = { "LaoLaiDoChim" }, [3] = { "MeDamLay" } } }
function N.listOf(n: number, map: number?): { string }
	return N.MAP[map or 1] and N.MAP[map or 1][n] or N[n].list
end

-- đêm n gặp ai. want: trùm cả đội chọn ở sảnh (chỉ có tác dụng nếu nằm trong danh sách đêm đó)
function N.pick(n: number, seed: number, want: string?, map: number?): string
	local list = N.listOf(n, map)
	if not list then
		return N[n].boss
	end
	if want and table.find(list, want) then
		return want
	end
	return list[(seed * 7 + n * 13) // 5 % #list + 1]
end

return N
