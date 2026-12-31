-- Map 1, Map 2: đầu trận bốc một kiểu trời, giữ tới hết trận. Chỉ đổi trời (script ThoiTiet trong art đọc workspace.TroiKieu), không đụng quái, đồ, sương.
-- Map 3 có kiểu riêng, xem DamKieu. Hàm thuần, cùng seed thì cùng kiểu.
local K = {}

K.THUOC_TINH = "TroiKieu"
K.ORDER = { [1] = { "giong", "hoang", "trang" }, [2] = { "lua", "am", "thoang" } }

function K.pick(map: number, seed: number): string?
	local list = K.ORDER[map]
	if not list then
		return nil
	end
	local h = (math.floor(math.abs(seed)) % 1000003 * 48271 + 52361) % 2147483647
	for _ = 1, 6 do
		h = h * 16807 % 2147483647
	end
	return list[h % #list + 1]
end

return K
