-- Bốn nhân vật: mọi con số. Luật ở NhanVatLogic, chữ ở Chu/NhanVat. Đổi số xong chạy tests/nhan-vat*.spec.luau.
-- skill, ult, shot: cùng kiểu bảng đòn với CombatConfig (hit = lúc có tác dụng, cancel = né được, free = rảnh tay)
local H = {}

H.ORDER = { "TienPhong", "ThoSan", "ThoKhacAn", "KichSi" }
H.DEFAULT = "TienPhong"
H.FULL = 100 -- chiêu cuối đầy
-- nạp chiêu cuối khi làm trúng
H.CHARGE = { light = 3, heavy = 6, shot = 2.2, finish = 10, parry = 12, rescue = 25, skill = 5 }

H.LIST = {
	-- chắn đòn. Nội tại: đứng gần 2 địch trở lên, hoặc đang vung đòn nặng, thì trúng đòn không bị ngắt
	TienPhong = {
		mods = { hpMax = 1.15, speed = 0.96 }, weapon = "ChuyDai",
		firm = { range = 14, count = 2 },
		cd = 12,
		skill = { cost = 0, hit = 0.38, cancel = 0.6, free = 0.8 },
		ult = { cost = 0, hit = 0.45, cancel = 0.7, free = 0.85 },
		Quat = { range = 10, dot = 0.2, damage = 45, poise = 40, targets = 3 }, -- quái thường thì choáng luôn
		Khien = { r = 11, secs = 8, cut = 0.6, damage = 40, poise = 25 },
	},
	-- bắn xa. Nội tại: 3 mũi trúng liền từ xa thì mũi thứ 4 xuyên cả hàng
	ThoSan = {
		mods = { hpMax = 0.92 }, weapon = "GuomDai",
		cd = 14,
		shot = { damage = 15, poise = 3.2, cost = 8, hit = 0.26, cancel = 0.34, free = 0.52 },
		Ban = { near = 13, range = 46, dot = 0.95, far = 16, need = 3, pierce = 1.8, wide = 2.5 },
		skill = { cost = 0, hit = 0.3, cancel = 0.42, free = 0.55 },
		ult = { cost = 0, hit = 0.5, cancel = 0.7, free = 0.9 },
		Day = { ahead = 8, half = 8, secs = 14, damage = 30, poise = 28, slow = 3, hits = 4 },
		Mua = { range = 46, ahead = 18, r = 12, secs = 5, tick = 0.5, damage = 14, poise = 2.5, haste = 0.8 },
	},
	-- khống chế. Nội tại: mỗi ấn đang đặt thì hồi thể lực nhanh hơn
	ThoKhacAn = {
		mods = { hpMax = 0.95 }, weapon = "GiaoDai",
		regen = 0.12,
		cd = 5,
		skill = { cost = 0, hit = 0.28, cancel = 0.4, free = 0.5 },
		ult = { cost = 0, hit = 0.4, cancel = 0.6, free = 0.75 },
		An = {
			max = 3, order = { "lua", "gio", "troi" }, ahead = 7, range = 16, r = 8, secs = 25, tick = 0.5,
			lua = { damage = 5, no = 95, poise = 12 },
			gio = { regen = 0.5, no = 40, poise = 32, stamina = 45 }, -- người đứng trong hồi thể lực nhanh, nổ thì hồi luôn một khúc
			troi = { slow = 0.7, no = 40, poise = 22, hold = 4 },
			wide = 1.35, -- lúc nổ rộng hơn vòng ấn
		},
	},
	-- cơ động. Nội tại: né sát đòn thì đòn kế mạnh hơn
	KichSi = {
		mods = { hpMax = 0.95, dodge = 0.9 }, weapon = "GuomDai",
		ambush = { mult = 1.4, secs = 5 },
		cd = 6,
		skill = { cost = 0, hit = 0.1, cancel = 0.15, free = 0.28 },
		ult = { cost = 0, hit = 0.45, cancel = 0.65, free = 0.8 },
		mask = { ["do"] = { dmg = 1.2 }, trang = { dodge = 0.55 } },
		Bong = { range = 30, ahead = 12, count = 3, ring = 7, spin = 0.9, secs = 6, tick = 0.6, damage = 18, poise = 2, reach = 12 },
	},
}

function H.get(id: any): any
	return id and H.LIST[id]
end

-- bảng nạp vào CombatLogic.HEROES
H.TABLE = table.clone(H.LIST) :: any
H.TABLE.CHARGE = H.CHARGE

return H
