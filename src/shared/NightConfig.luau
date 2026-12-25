-- Đêm nào gặp boss nào. hp: nhân vào máu gốc của boss (sau đó mới nhân theo số người).
-- who: chỉ số người farm vừa phải lúc vào đêm đó. Boss cân theo số này (tests/boss.spec.luau), kinh tế trận nhắm tới số này (tests/tran.spec.luau).
return {
	{ boss = "KeGacChuong", hp = 1.15, who = { hpMax = 417, dmg = 1.33, flasks = 4 } },
	{ boss = "CoThuTro", hp = 1, who = { hpMax = 510, dmg = 1.9, flasks = 5 } },
	{ boss = "NuHoangGuong", hp = 1, who = { hpMax = 590, dmg = 2.4, flasks = 5 } },
}
