-- Map 3, "Đầm mỗi trận một kiểu": đầu trận bốc một kiểu, báo một câu, giữ tới hết trận. Hàm thuần, cùng seed thì cùng kiểu.
-- Chỉ đổi quái ở trại, sự kiện, độ mù. Không đụng giờ nước, mặt bằng, boss. Server hỏi qua server/Nuoc, máy khách đọc thuộc tính THUOC_TINH của workspace (NuocView).
local D = script and require(script.Parent.DamMap) or require("./DamMap")
local K = {}

K.THUOC_TINH = "DamKieu"
-- can: thẻ phải có trên map thì kiểu này mới được bốc
K.ORDER = { "tang", "dia", "trong" }
K.BANG = {
	tang = { can = "Map3_ThuyenTang", bao = "B_KIEU_TANG", dom = 1, mu = 1.5 }, -- Đêm Đưa Tang: chắc chắn có Thuyền Tang Không Người
	dia = { bao = "B_KIEU_DIA", dom = 1.25 }, -- Mùa Đỉa: trại sát nước đổi bớt quái sang Đỉa Bùn, Đốm Sáng nhân lên
	trong = { bao = "B_KIEU_TRONG", dom = 1, mu = 0.45, nuoc = 0.62 }, -- Nước Trong: mù còn chừng này phần, mặt nước trong hơn, trại dưới đáy thêm quái
}
K.GAN = 160 -- trại khô có nước sâu trong khoảng này là trại sát nước

-- co(thẻ): map đang có thẻ đó không
function K.pick(seed: number, co: (string) -> boolean): string
	local list = {}
	for _, ten in K.ORDER do
		if not K.BANG[ten].can or co(K.BANG[ten].can) then
			table.insert(list, ten)
		end
	end
	local h = (math.floor(math.abs(seed)) % 1000003 * 48271 + 90173) % 2147483647
	for _ = 1, 6 do
		h = h * 16807 % 2147483647
	end
	return list[h % #list + 1]
end

-- quanh (x, z) có nước không, sâu hay nông đều tính (mặt nước lúc đầy cao 4)
function K.satNuoc(x: number, z: number): boolean
	for _, r in { K.GAN * 0.5, K.GAN } do
		for i = 1, 16 do
			local a = i * math.pi / 8
			if D.cao(x + math.cos(a) * r, z + math.sin(a) * r) < 4 then
				return true
			end
		end
	end
	return false
end

-- đổi danh sách quái của một trại. loai: { { kind, so } } như MobLogic.loai. Trả về bảng mới, không sửa bảng cũ
function K.trai(kieu: string?, loai, ngap: boolean, x: number, z: number)
	if not loai or kieu ~= "dia" and kieu ~= "trong" then
		return loai
	end
	local list, dong, dia = {}, nil, nil
	for i, one in loai do
		list[i] = { kind = one.kind, so = one.so }
		if one.kind == "DiaBun" then
			dia = list[i]
		elseif not dong or one.so > dong.so then
			dong = list[i]
		end
	end
	if kieu == "trong" then
		if ngap then -- thêm một con của loại đông nhất
			local nhieu = dia and (not dong or dia.so > dong.so) and dia or dong
			nhieu.so += 1
		end
	elseif not ngap and dong and dong.so >= 2 and K.satNuoc(x, z) then -- hai con thành hai đỉa thì vẫn để lại một con loại cũ
		local n = math.max(1, dong.so // 2)
		dong.so -= n
		if dia then
			dia.so += n
		else
			table.insert(list, { kind = "DiaBun", so = n })
		end
	end
	return list
end

return K
