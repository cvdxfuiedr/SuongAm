-- Khung chung cho các map dựng sẵn, mốc đứng yên (Map 2 trở đi): thay các bảng của BoCucLogic bằng bảng của map đó. Hàm thuần.
-- D = bảng do tools/rung-moc.mjs, tools/dam-moc.mjs sinh ra (MOC, NET); vung(x, z) = tên màu trên bản đồ.
-- Mỗi trận chỉ bốc chỗ xuất phát và ba sân boss, mọi công trình đứng yên.
local O = { Trai = true, BossNho = true, NhaNguyen = true, LoRen = true, TruChuong = true, LaiBuon = true } -- mốc có mã ô riêng

return function(D, vung: (number, number) -> string)
	local G = { vung = vung }

	-- mọi mốc, đã đánh số: { { ten, loai, i, x, y, z, o = mã ô hay nil, at = thuộc tính, yaw = hướng (độ) hay nil } }
	function G.moc()
		local out, n = {}, {}
		for _, m in D.MOC do
			local k = m[1]
			n[k] = (n[k] or 0) + 1
			table.insert(out, { ten = k == "TamBanDo" and k or k .. n[k], loai = k, i = n[k], x = m[2], y = m[3], z = m[4], o = O[k] and k .. n[k] or nil, at = m[5] or {}, yaw = m[6] })
		end
		return out
	end

	function G.apply(B)
		B.HALF = 1800
		B.RIENG = G -- BoCuc.prepare đọc mốc ở đây
		B.SUOI, B.VUC, B.CAU, B.DUONG, B.COT_GIO, B.DAY_GIO, B.KHO = {}, {}, {}, {}, {}, {}, {}
		B.NET, B.vung = D.NET, G.vung
		B.SAN_BOSS, B.XUAT_PHAT = {}, {}
		local list = G.moc()
		for _, m in list do
			local to = m.loai == "SanBoss" and B.SAN_BOSS or m.loai == "XuatPhat" and B.XUAT_PHAT or nil
			if to then
				to[m.i] = { m.x, m.z }
			end
		end
		function B.plan(seed: number)
			local out: any = { seed = seed, o = {}, sanBoss = {}, khoBau = {}, bo = {}, lauDai = { san = 1, ham = 0, noc = 0 } }
			local rand = B.rng(seed, 1)
			local function int(n: number): number
				return math.min(n, 1 + math.floor(rand() * n))
			end
			local xp = int(#B.XUAT_PHAT)
			out.xuatPhat = { i = xp, x = B.XUAT_PHAT[xp][1], z = B.XUAT_PHAT[xp][2], yaw = 0 }
			local left = {}
			for i in B.SAN_BOSS do
				left[i] = i
			end
			for d = 1, 3 do
				local i = table.remove(left, int(#left)) :: number
				out.sanBoss[d] = { i = i, x = B.SAN_BOSS[i][1], z = B.SAN_BOSS[i][2], yaw = 0 }
			end
			for _, m in list do
				if m.o then
					table.insert(out.o, { id = m.o, loai = m.loai, x = m.x, z = m.z, y = m.y, yaw = 0, vung = G.vung(m.x, m.z), kieu = 1 })
				end
			end
			return out
		end
	end

	return G
end
