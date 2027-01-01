-- Trại lớn và quân thêm theo số người, cho cả ba map. Hàm thuần: server (CanhGac) và bài thử dùng chung.
-- Map 3 ghi thẳng ở mốc (tools/map3/moc-game.json, thuộc tính Lon). Map 1, Map 2: mốc nằm trong file hình nên ghi đè ở đây theo số trại.
local M = script and require(script.Parent.MobConfig) or require("./MobConfig")
local T = {}

-- [map][số trại] = { lon = trại lớn, linh, cho, xa, qua, khien, ken } (Map 1) hoặc { lon, so1, so2 } (Map 2). Không ghi thì giữ như mốc
-- khien, ken: Lính Khiên Tháp, Kẻ Thổi Kèn. Trại nhỏ thì THAY lính thường, tổng số con không đổi
T.BANG = {
	[1] = {
		[5] = { lon = true, linh = 3, xa = 2, khien = 1, ken = 1 },
		[7] = { lon = true, linh = 3, xa = 1, khien = 2, ken = 1 },
		[16] = { lon = true, linh = 3, cho = 2, qua = 1, ken = 1 },
		[29] = { lon = true, linh = 3, cho = 2, xa = 1, khien = 1 },
		[31] = { lon = true, linh = 3, cho = 2, xa = 1, khien = 1, ken = 1 },
		[4] = { linh = 2, ken = 1 }, [6] = { linh = 1, khien = 1 }, [10] = { linh = 2, khien = 1 }, [12] = { linh = 2, ken = 1 }, [15] = { linh = 1, khien = 1 },
		[18] = { linh = 2, khien = 1 }, [25] = { linh = 2, ken = 1 }, [26] = { linh = 2, khien = 1 }, [28] = { linh = 1, ken = 1 }, [32] = { linh = 1, khien = 1 },
		[33] = { linh = 1, ken = 1 }, [35] = { linh = 1, khien = 1 }, [36] = { linh = 2, ken = 1 },
	},
	[2] = {
		[1] = { lon = true, so1 = 3, so2 = 4 }, [7] = { lon = true, so1 = 4, so2 = 3 }, [14] = { lon = true, so1 = 4, so2 = 4 },
		[28] = { lon = true, so1 = 4, so2 = 4 }, [33] = { lon = true, so1 = 4, so2 = 3 },
	},
}

-- c: { linh, cho, xa, qua, captain, loai } đọc từ mốc. Trả về bảng mới, lon = có phải trại lớn không
function T.sua(map: number, i: number, c, lon: any)
	local o, d = table.clone(c), T.BANG[map] and T.BANG[map][i]
	o.lon = lon == true
	if not d then
		return o
	end
	o.lon = d.lon == true
	for _, key in { "linh", "cho", "xa", "qua" } do
		o[key] = d[key] or c[key]
	end
	if c.loai then
		o.loai = {}
		for k, one in c.loai do
			o.loai[k] = { kind = one.kind, so = d["so" .. k] or one.so }
		end
	end
	o.them = {}
	for key, kind in { khien = "LinhKhienThap", ken = "KeThoiKen" } do
		if d[key] then
			table.insert(o.them, { kind = kind, so = d[key] })
		end
	end
	table.sort(o.them, function(a, b)
		return a.kind > b.kind
	end)
	return o
end

-- loại lính được thêm khi đội đông: loại đông nhất của trại, không bao giờ là con to
function T.loaiThem(c, linh: string): string
	if (c.linh or 0) > 0 or not c.loai then
		return linh
	end
	local best = c.loai[1]
	for _, one in c.loai do
		if one.so > best.so then
			best = one
		end
	end
	return best.kind
end

-- đội mấy người thì mỗi trại thêm mấy con
function T.so(team: number): number
	return math.clamp(team - 1, 0, 2)
end

-- Đốm Sáng mỗi con quái trại, theo số người: trại đông thêm mà mỗi người vẫn nhận đủ từng con, nên chia lại. Cân ở tests/nhip.spec.luau
T.DOM = { 1, 0.8, 0.68 }

return T
